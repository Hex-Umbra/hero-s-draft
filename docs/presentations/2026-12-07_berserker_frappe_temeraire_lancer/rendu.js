/* Le moteur de la maquette du lancer (2026-12-07) : le Berserker lance la Frappe temeraire sur un ennemi. Il se
   penche en arriere, une lueur rouge nait sur la grande hache de son epaule ; il la lance : une copie rouge, spectrale,
   de cette hache s'arrache de son epaule et file en tournoyant jusqu'a la cible, s'y abat et se plante dans le sol a
   ses pieds ; puis elle se defait en braises qui s'eteignent sur place. Rien ne revient au Berserker (decision du
   proprietaire, 07/12). Scenes : "propose", et "actuel" (la signature aujourd'hui). Le Berserker garde son sprite
   livre, seulement deplace et incline ; la hache est dessinee par hache_double.py, et le moteur en tire la copie
   rouge. La page (index.html) et la table de montage de la video (video.html) le partagent. Les valeurs du jeu sont
   citees dans le pied de index.html ; le reste est propose. Une maquette. */
window.LancerRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576] },
];
const TARGET = 0;                                       // le Kobold, a gauche
const HERO = { left: 841, top: 606, feet: [960, 940] }; // le sprite livre, 239 x 346
const BUTTON = [1186, 820];                             // le medaillon de la Frappe temeraire, a droite du heros

/* La hache (sprites/hache_double.png, 216 x 76 : le pommeau a gauche, le fer a droite). Elle tourne autour de PIV, sur
   le manche, du cote du fer, la ou est son poids ; HEAD est le milieu de la douille. Sur l'epaule du sprite, la douille
   est au point SHOULDER du sprite et le manche a l'horizontale. */
const PIV = [150, 38], HEAD = [190, 38], ARM = HEAD[0] - PIV[0];
const SHOULDER = [192, 57];

/* La ligne de temps, en secondes depuis le toucher de la cible (la signature est jouee). */
const WIND = 0.28;                   // l'elan : il se penche en arriere, la lueur rouge monte sur la hache
const THROW = WIND;                  // le lancer : la copie rouge s'arrache de son epaule
const FLY = 0.26;                    // elle vole en tournoyant
const IMPACT = THROW + FLY;          // elle s'abat sur la cible et se plante dans le sol : les degats, le « -15 »
const HOLD = IMPACT + 0.56;          // plantee jusque-la, puis elle se defait en braises
const DISSOLVE = 0.45;
const ATTACK0 = 0.8;                 // dans la scene : l'appui sur le medaillon a 0,30 s, le toucher de la cible a 0,80 s
const PRESS = ATTACK0 - 0.5;
const CYCLE = 3.2;
const SHAKE = { amp: 6, dur: 0.16 }; // la secousse de l'ecran a l'impact

const RED = "255,64,40", HOT = "255,206,150", EMBER = ["255,226,160", "255,150,60", "255,84,40", "176,36,26"];

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const mix = (p, q, u) => [lerp(p[0], q[0], u), lerp(p[1], q[1], u)];
const add = (p, q) => [p[0] + q[0], p[1] + q[1]];
const seg = (t, a, d) => cl((t - a) / d);
const rad = (a) => a * Math.PI / 180;
const dir = (a) => [Math.cos(rad(a)), Math.sin(rad(a))];
const ease = {
  out: (u) => 1 - (1 - u) * (1 - u),
  in: (u) => u * u,
  inOut: (u) => u * u * (3 - 2 * u),
  outCubic: (u) => 1 - (1 - u) ** 3,
  elasticOut: (u) => (u <= 0 ? 0 : u >= 1 ? 1 : Math.pow(2, -10 * u) * Math.sin((u - 0.1) * 2 * Math.PI / 0.4) + 1),
  bounceOut: (u) => {
    const n = 7.5625, d = 2.75;
    if (u < 1 / d) return n * u * u;
    if (u < 2 / d) { u -= 1.5 / d; return n * u * u + 0.75; }
    if (u < 2.5 / d) { u -= 2.25 / d; return n * u * u + 0.9375; }
    u -= 2.625 / d; return n * u * u + 0.984375;
  },
};
function rng(seed) {
  let s = (seed * 2654435761) >>> 0 || 1;
  return () => { s = (s * 16807) % 2147483647; return s / 2147483647; };
}
function glow(ctx, x, y, r, color, a) {
  if (a <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + color + "," + a + ")");
  g.addColorStop(1, "rgba(" + color + ",0)");
  ctx.fillStyle = g;
  ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}

const IMG = {};
const NAMES = ["back_3", "front", "hero_hud", "sprites/kobold", "sprites/gobelin", "sprites/rat", "sprites/berserker",
  "sprites/hache_double"];

/* Une copie d'une image remplie d'une couleur dans sa silhouette. */
function tintedCopy(img, color, alpha) {
  const c = document.createElement("canvas");
  c.width = img.width; c.height = img.height;
  const x = c.getContext("2d");
  x.drawImage(img, 0, 0);
  x.globalCompositeOperation = "source-atop";
  x.fillStyle = "rgba(" + color + "," + (alpha === undefined ? 1 : alpha) + ")";
  x.fillRect(0, 0, img.width, img.height);
  return c;
}

/* ---- La hache de rage, precalculee une fois depuis l'image de la hache : un halo rouge flou (AURA), le corps (la
   hache desaturee, eclaircie et rougie, translucide) et un liseré chaud de 1 px (RIM), la meme en blanc (WHITE). C'est
   le principe de l'ether des epees du Paladin, en rouge sang. ---- */
const RAGE = { m: 18 };
function buildRage() {
  const img = IMG["sprites/hache_double"], m = RAGE.m, w = img.width + 2 * m, h = img.height + 2 * m;
  const mk = () => { const c = document.createElement("canvas"); c.width = w; c.height = h; return c; };
  const aura = mk(), ax = aura.getContext("2d");
  ax.filter = "blur(7px)";
  const red = tintedCopy(img, RED);
  for (const [dx, dy] of [[-3, 0], [3, 0], [0, -3], [0, 3]]) ax.drawImage(red, m + dx, m + dy);
  ax.filter = "none";
  const body = mk(), bx = body.getContext("2d");
  bx.filter = "grayscale(1) brightness(1.25) contrast(0.85)";
  bx.drawImage(img, m, m);
  bx.filter = "none";
  bx.globalCompositeOperation = "source-atop";
  bx.fillStyle = "rgba(" + RED + ",0.5)";
  bx.fillRect(0, 0, w, h);
  bx.globalCompositeOperation = "source-over";
  const rim = mk(), rx = rim.getContext("2d");
  const hot = tintedCopy(img, HOT);
  for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) rx.drawImage(hot, m + dx, m + dy);
  rx.globalCompositeOperation = "destination-out";
  rx.drawImage(img, m, m);
  const white = mk();
  white.getContext("2d").drawImage(tintedCopy(img, "255,246,236"), m, m);
  Object.assign(RAGE, { aura, body, rim, white });
}

/* La hache posee par son pivot : p, le pivot a l'ecran ; a, la direction du manche, du pommeau vers le fer (0 = vers
   la droite) ; s, son echelle ; clipY, le sol sous lequel elle est enfoncee. */
function drawAxe(ctx, s) {
  if (!s || s.alpha <= 0.01) return;
  const m = RAGE.m;
  ctx.save();
  if (s.clipY) { ctx.beginPath(); ctx.rect(0, 0, 1920, s.clipY); ctx.clip(); }
  ctx.translate(s.p[0], s.p[1]);
  ctx.rotate(rad(s.a));
  ctx.scale(s.s, s.s);
  ctx.translate(-PIV[0] - m, -PIV[1] - m);
  ctx.imageSmoothingEnabled = false;
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = s.alpha * (0.7 + 0.3 * (s.glow || 0));
  ctx.drawImage(RAGE.aura, 0, 0);
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = s.alpha * (s.body === undefined ? 0.8 : s.body);
  ctx.drawImage(RAGE.body, 0, 0);
  ctx.globalAlpha = s.alpha;
  ctx.drawImage(RAGE.rim, 0, 0);
  if (s.white > 0.01) {
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = s.alpha * s.white;
    ctx.drawImage(RAGE.white, 0, 0);
  }
  ctx.restore();
}
const headOf = (s) => add(s.p, [Math.cos(rad(s.a)) * ARM * s.s, Math.sin(rad(s.a)) * ARM * s.s]);

/* ---- Le Berserker : son sprite livre, deplace et incline autour de ses pieds. L'elan le penche en arriere (vers la
   droite, la hache armee), le lancer le jette en avant, puis il revient a sa place. ---- */
function heroPose(rel) {
  if (rel < 0) return { rot: 0, dx: 0, dy: 0 };
  if (rel < WIND) {
    const u = ease.inOut(rel / WIND);
    return { rot: 4 * u, dx: 6 * u, dy: 8 * u };
  }
  const k = ease.out(seg(rel, THROW, 0.07)), back = ease.inOut(seg(rel, THROW + 0.07, 0.36));
  const rot = lerp(lerp(4, -3, k), 0, back), dx = lerp(lerp(6, -8, k), 0, back), dy = lerp(lerp(8, -16, k), 0, back);
  return { rot, dx, dy };
}
function heroPoint(local, pose) {
  const f = HERO.feet, q = [HERO.left + local[0] - f[0], HERO.top + local[1] - f[1]];
  const c = Math.cos(rad(pose.rot)), s = Math.sin(rad(pose.rot));
  return [f[0] + q[0] * c - q[1] * s + pose.dx, f[1] + q[0] * s + q[1] * c + pose.dy];
}
function drawHero(ctx, pose, dash) {
  const f = HERO.feet;
  ctx.save();
  ctx.translate(f[0] + pose.dx, f[1] + pose.dy + dash);
  ctx.rotate(rad(pose.rot));
  ctx.translate(-f[0], -f[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG["sprites/berserker"], HERO.left, HERO.top);
  ctx.restore();
}

/* ---- La choregraphie de la hache. ---- */
const E = ENEMIES[TARGET];
const SCALE_END = 0.92;                              // elle s'eloigne : un peu plus petite en arrivant
const A_PLANT = 150;                                 // plantee : le manche monte vers la droite, un tranchant en terre
const BITE = [E.feet[0] + 14, E.feet[1] - 8];        // la ou la douille s'arrete, juste au-dessus du sol devant la cible
const GROUND = E.feet[1] + 8;                        // le sol, sous lequel le tranchant du bas s'enfonce de moitie
const P_END = add(BITE, [-Math.cos(rad(A_PLANT)) * ARM * SCALE_END, -Math.sin(rad(A_PLANT)) * ARM * SCALE_END]);
const A_START = 4, A_END = A_PLANT - 720;            // un tour et demi et un peu plus, a rebours
function startPose() {
  const hp = heroPose(THROW);
  return { p: heroPoint([SHOULDER[0] - ARM, SHOULDER[1]], hp), a: hp.rot };
}
function flightAt(u) {
  const S = startPose().p, C = [(S[0] + P_END[0]) / 2, Math.min(S[1], P_END[1]) - 230];
  const v = 0.82 * u + 0.18 * u * u;                 // elle accelere un peu en retombant
  return { p: mix(mix(S, C, v), mix(C, P_END, v), v), a: lerp(A_START, A_END, u), s: lerp(1, SCALE_END, u) };
}
function axePose(rel) {
  if (rel < 0 || rel > HOLD + DISSOLVE) return null;
  if (rel < THROW) {                                 // la lueur sur l'epaule, qui suit le sprite
    const hp = heroPose(rel), u = ease.in(rel / WIND);
    return { p: heroPoint([SHOULDER[0] - ARM, SHOULDER[1]], hp), a: hp.rot, s: 1, alpha: 0.8 * u, body: 0.3,
      white: 0, glow: u, phase: "wind" };
  }
  if (rel < IMPACT) {
    const u = (rel - THROW) / FLY;
    const f = flightAt(u);
    return { ...f, alpha: 1, white: 1 - ease.out(seg(rel, THROW, 0.12)), glow: 1, phase: "fly", u,
      clipY: u > 0.85 ? GROUND : 0 };
  }
  const kick = 7 * ease.out(seg(rel, IMPACT, 0.08));  // elle mord encore un peu le sol
  const d = dir(A_PLANT + 60);
  const gone = 1 - ease.in(seg(rel, HOLD, DISSOLVE));
  const white = 0.8 * (1 - ease.out(seg(rel, IMPACT, 0.16)));
  return { p: add(P_END, [d[0] * kick, d[1] * kick]), a: A_PLANT, s: SCALE_END, alpha: gone, white,
    glow: 1 - seg(rel, IMPACT, 0.5) * 0.6, phase: "plant", clipY: GROUND };
}

/* La trainee : des braises semees par le fer tout au long du vol, et les arcs de sa rotation (le sifflement). */
function drawTrail(ctx, rel) {
  if (rel < THROW || rel > IMPACT + 0.45) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const r = rng(7);
  for (let te = THROW + 0.004; te < Math.min(rel, IMPACT); te += 0.006) {
    const age = rel - te, life = 0.22 + r() * 0.2, jx = (r() - 0.5) * 22, jy = (r() - 0.5) * 22, vy = 30 + r() * 50;
    const k = Math.floor(r() * 3), sz = r() < 0.3 ? 4 : 3;
    if (age > life) continue;
    const f = flightAt((te - THROW) / FLY), h = headOf(f);
    const q = [h[0] + jx, h[1] + jy + vy * age];
    const a = 1 - age / life;
    glow(ctx, q[0], q[1], 8, RED, 0.25 * a);
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(" + EMBER[k] + ")";
    ctx.fillRect(Math.round(q[0]), Math.round(q[1]), sz, sz);
  }
  ctx.globalAlpha = 1;
  if (rel < IMPACT) {                                // les arcs : le fer et le pommeau balaient leur cercle
    const u = (rel - THROW) / FLY, f = flightAt(u);
    for (const [rr, w, al] of [[(ARM + 26) * f.s, 6, 0.5], [(PIV[0] - 4) * f.s, 3, 0.22]]) {
      for (let i = 0; i < 10; i++) {
        const a0 = f.a + i * 14, a1 = a0 + 14;
        ctx.strokeStyle = "rgba(" + HOT + "," + al * (1 - i / 10) + ")";
        ctx.lineWidth = w;
        ctx.beginPath(); ctx.arc(f.p[0], f.p[1], rr, rad(a0), rad(a1)); ctx.stroke();
      }
      for (let i = 0; i < 10; i++) {                 // l'autre bout du manche, a l'oppose
        const a0 = f.a + 180 + i * 14, a1 = a0 + 14;
        if (rr > 60) continue;
        ctx.strokeStyle = "rgba(" + HOT + "," + al * 0.6 * (1 - i / 10) + ")";
        ctx.beginPath(); ctx.arc(f.p[0], f.p[1], rr, rad(a0), rad(a1)); ctx.stroke();
      }
    }
  }
  ctx.restore();
}

/* ---- L'impact : l'eclair, l'onde au sol, les fentes, les eclats de terre, les etincelles, la poussiere. ---- */
const CRACKS = (() => {
  const r = rng(31), out = [];
  for (let i = 0; i < 8; i++) {
    const ang = rad(i * 45 + (r() - 0.5) * 30), len = 40 + r() * 70, pts = [[0, 0]];
    let x = 0, y = 0;
    const n = 5 + Math.floor(r() * 3);
    for (let k = 1; k <= n; k++) {
      const d = len * k / n, wob = (r() - 0.5) * 14;
      x = Math.cos(ang) * d - Math.sin(ang) * wob; y = (Math.sin(ang) * d + Math.cos(ang) * wob) * 0.32;
      pts.push([x, y]);
    }
    out.push(pts);
  }
  return out;
})();
const CRACK_AT = [BITE[0] + 4, GROUND - 2];
function drawCracks(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > HOLD + DISSOLVE + 0.6 - IMPACT) return;
  const grow = ease.out(cl(u / 0.07)), fade = 1 - ease.in(seg(rel, HOLD + DISSOLVE, 0.6));
  const hotA = (1 - ease.out(cl(u / 1.1))) * fade;
  ctx.save();
  ctx.lineCap = "square"; ctx.lineJoin = "miter";
  for (const pts of CRACKS) {
    const n = Math.max(1, Math.round((pts.length - 1) * grow));
    ctx.beginPath();
    ctx.moveTo(Math.round(CRACK_AT[0] + pts[0][0]), Math.round(CRACK_AT[1] + pts[0][1]));
    for (let k = 1; k <= n; k++) ctx.lineTo(Math.round(CRACK_AT[0] + pts[k][0]), Math.round(CRACK_AT[1] + pts[k][1]));
    ctx.strokeStyle = "rgba(24,14,12," + 0.85 * fade + ")"; ctx.lineWidth = 4; ctx.stroke();
    ctx.globalCompositeOperation = "lighter";
    ctx.strokeStyle = "rgba(" + RED + "," + 0.9 * hotA + ")"; ctx.lineWidth = 2; ctx.stroke();
    ctx.globalCompositeOperation = "source-over";
  }
  ctx.restore();
}
function drawImpact(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 1.0) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, BITE[0], BITE[1] - 20, lerp(40, 190, ease.out(cl(u / 0.2))), "255,236,220", 0.75 * (1 - ease.in(cl(u / 0.22))));
  glow(ctx, BITE[0], BITE[1] - 10, lerp(30, 140, ease.out(cl(u / 0.3))), RED, 0.6 * (1 - ease.in(cl(u / 0.45))));
  for (const [d0, dur, rx1, col, w] of [[0, 0.36, 190, HOT, 5], [0.05, 0.42, 130, RED, 3]]) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    const rx = lerp(24, rx1, ease.outCubic(v));
    ctx.strokeStyle = "rgba(" + col + "," + 0.85 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = w;
    ctx.beginPath(); ctx.ellipse(CRACK_AT[0], CRACK_AT[1], rx, rx * 0.24, 0, 0, Math.PI * 2); ctx.stroke();
  }
  const r = rng(53);                                 // les etincelles : des traits vifs qui jaillissent
  for (let i = 0; i < 22; i++) {
    const ang = rad(-170 + r() * 160), sp = 380 + r() * 520, life = 0.18 + r() * 0.18;
    if (u > life) continue;
    const k = u / life, d = sp * u * (1 - 0.4 * k);
    const q = [BITE[0] + Math.cos(ang) * d, BITE[1] - 8 + Math.sin(ang) * d + 400 * u * u];
    const tail = [q[0] - Math.cos(ang) * 16, q[1] - Math.sin(ang) * 16];
    ctx.strokeStyle = "rgba(" + (i % 3 ? HOT : "255,255,255") + "," + (1 - k) + ")";
    ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(tail[0], tail[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
  }
  ctx.restore();
  ctx.save();
  const rr = rng(77);                                // les eclats de terre et de pierre, qui retombent
  for (let i = 0; i < 28; i++) {
    const ang = rad(-165 + rr() * 150), sp = 160 + rr() * 260, life = 0.45 + rr() * 0.25, sz = 3 + Math.floor(rr() * 3);
    const col = ["58,42,30", "84,62,44", "110,92,70", "70,74,66"][Math.floor(rr() * 4)];
    if (u > life) continue;
    const x = BITE[0] + Math.cos(ang) * sp * u, y0 = BITE[1] - 4, y = y0 + Math.sin(ang) * sp * u + 900 * u * u;
    if (y > GROUND + 18) continue;
    ctx.globalAlpha = 1 - ease.in(u / life);
    ctx.fillStyle = "rgb(" + col + ")";
    ctx.fillRect(Math.round(x), Math.round(y), sz, sz);
  }
  const rd = rng(91);                                // la poussiere, qui s'etale et retombe
  for (let i = 0; i < 9; i++) {
    const side = (rd() - 0.5) * 2, life = 0.7 + rd() * 0.3;
    if (u > life) continue;
    const k = ease.out(u / life);
    const x = BITE[0] + side * 110 * k, y = GROUND - 6 - 22 * k * rd();
    ctx.globalAlpha = 0.32 * (1 - k);
    glow(ctx, x, y, 18 + 26 * k, "150,128,104", 0.9);
  }
  ctx.restore();
}

/* Plantee, elle fume de braises ; puis elle se defait en braises qui montent un peu et s'eteignent sur place. */
const DUST = (() => {
  const r = rng(19), out = [];
  for (let i = 0; i < 64; i++) out.push({ f: r(), off: (r() - 0.5) * 2, k: Math.floor(r() * 4), born: r(), rise: 26 + r() * 40, drift: (r() - 0.5) * 24, life: 0.4 + r() * 0.35, sz: r() < 0.3 ? 4 : 3 });
  return out;
})();
function axePoint(s, f, off) {                        // un point de la hache : f le long du manche (0 pommeau, 1 fer)
  const d = dir(s.a), n = [-d[1], d[0]];
  const along = (lerp(10, HEAD[0] + 10, f) - PIV[0]) * s.s, across = (f > 0.82 ? off * 30 : off * 3) * s.s;
  return [s.p[0] + d[0] * along + n[0] * across, s.p[1] + d[1] * along + n[1] * across];
}
function drawEmbers(ctx, rel) {
  if (rel < IMPACT || rel > HOLD + DISSOLVE + 0.8) return;
  const s = axePose(Math.min(rel, HOLD)) || axePose(HOLD);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  DUST.forEach((g, i) => {
    const smoking = i < 14;                          // quelques braises fument de la hache plantee
    const t0 = smoking ? IMPACT + 0.1 + g.born * (HOLD - IMPACT) : HOLD + g.born * DISSOLVE * 0.9;
    const age = rel - t0;
    if (age < 0 || age > g.life) return;
    const p0 = axePoint(s, g.f, g.off);
    if (p0[1] > GROUND) return;
    const k = age / g.life;
    const q = [p0[0] + g.drift * k, p0[1] - g.rise * ease.out(k) * (smoking ? 1.4 : 1)];
    const a = (smoking ? 0.6 : 1) * (1 - ease.in(k)) * (0.75 + 0.25 * Math.sin(age * 60 + i));
    glow(ctx, q[0], q[1], 9, RED, 0.3 * a);
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(" + EMBER[Math.min(3, g.k + Math.floor(k * 2))] + ")";
    ctx.fillRect(Math.round(q[0]), Math.round(q[1]), g.sz, g.sz);
  });
  ctx.restore();
}

/* ---- La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. ---- */
function hitFx(u) {
  if (u < 0 || u > 0.5) return null;
  const r = rng(11);
  let sx = 0, sy = 0;
  for (let i = 0; i < 5; i++) { sx += (r() - 0.5) * 18; sy += (r() - 0.5) * 18; }
  const tri = u < 0.025 ? u / 0.025 : u < 0.05 ? (0.05 - u) / 0.025 : 0;
  const scale = u < 0.08 ? lerp(1, 1.22, ease.out(u / 0.08)) : u < 0.43 ? lerp(1.22, 1, ease.elasticOut((u - 0.08) / 0.35)) : 1;
  const a = u < 0.1 ? 0.75 * u / 0.1 : u < 0.35 ? 0.75 * (1 - ease.in((u - 0.1) / 0.25)) : 0;
  return { dx: sx * tri, dy: sy * tri, scale, a };
}
const TINT = document.createElement("canvas");
const TX = TINT.getContext("2d");
function tinted(img, color, alpha) {
  TINT.width = img.width; TINT.height = img.height;
  TX.drawImage(img, 0, 0);
  TX.globalCompositeOperation = "source-atop";
  TX.fillStyle = "rgba(" + color + "," + alpha + ")";
  TX.fillRect(0, 0, img.width, img.height);
  TX.globalCompositeOperation = "source-over";
  return TINT;
}
function drawBody(ctx, img, e, fx) {
  if (!fx) { ctx.drawImage(img, e.left, e.top); return; }
  const k = fx.scale;
  const x = e.feet[0] + (e.left - e.feet[0]) * k + fx.dx;
  const y = e.feet[1] + (e.top - e.feet[1]) * k + fx.dy;
  ctx.drawImage(fx.a > 0.01 ? tinted(img, "255,82,82", fx.a) : img, x, y, img.width * k, img.height * k);
}

/* La cible sous le doigt : le contour ambre de 2 px et son halo, dilate de 4 et flou de 5 (silhouette_fx.dart). */
let HALO = null;
function buildHalo() {
  const img = IMG["sprites/" + E.sprite], m = 24, c = document.createElement("canvas");
  c.width = img.width + 2 * m; c.height = img.height + 2 * m;
  const x = c.getContext("2d");
  const amber = tintedCopy(img, "255,193,7");
  const stamp = document.createElement("canvas");
  stamp.width = c.width; stamp.height = c.height;
  const sx = stamp.getContext("2d");
  for (let k = 0; k < 16; k++) sx.drawImage(amber, m + Math.cos(k * Math.PI / 8) * 4, m + Math.sin(k * Math.PI / 8) * 4);
  x.globalAlpha = 150 / 255;
  x.filter = "blur(5px)";
  x.drawImage(stamp, 0, 0);
  x.filter = "none";
  x.globalAlpha = 1;
  for (let k = 0; k < 8; k++) x.drawImage(amber, m + Math.round(Math.cos(k * Math.PI / 4) * 2), m + Math.round(Math.sin(k * Math.PI / 4) * 2));
  HALO = { canvas: c, m };
}
let TARGET_HOT = null;

/* ---- Les suites d'un coup : particules (spawnDamageParticles) et nombres flottants (floating_text.dart). ---- */
function drawParticles(ctx, c, u, seed) {
  if (u < 0 || u >= 0.6) return;
  const r = rng(seed + 101), k = ease.outCubic(u / 0.6);
  ctx.fillStyle = "rgba(248,113,113,.95)";
  for (let i = 0; i < 15; i++) {
    const ang = r() * 2 * Math.PI, dist = 40 + r() * 60, rr = 1.5 + r() * 2;
    ctx.beginPath();
    ctx.arc(c[0] + Math.cos(ang) * dist * k, c[1] + Math.sin(ang) * dist * k, rr, 0, 2 * Math.PI);
    ctx.fill();
  }
}
function drawFloat(ctx, c, u, text, color, seed, down) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501 + seed);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = (down ? 1 : -1) * (60 + r() * 40);
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(c[0] + dx * k, c[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold 26px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(text, 2, 2);
  ctx.strokeText(text, 0, 0);
  ctx.fillStyle = color;
  ctx.fillText(text, 0, 0);
  ctx.restore();
}
/* Un appui du joueur : un anneau blanc qui s'ouvre. */
function drawTap(ctx, c, u, r0) {
  if (u < 0 || u > 0.35) return;
  const k = ease.out(u / 0.35);
  ctx.save();
  ctx.strokeStyle = "rgba(255,255,255," + (1 - k) + ")";
  ctx.lineWidth = 4;
  ctx.beginPath(); ctx.arc(c[0], c[1], r0 + 22 * k, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* Aujourd'hui : dashAnimation de combat_entity.dart, le heros monte de 50 px en 0,1 s puis revient en 0,15 s. */
function dash(u) {
  if (u < 0 || u > 0.25) return 0;
  return u < 0.1 ? -50 * ease.out(u / 0.1) : -50 + 50 * ease.bounceOut((u - 0.1) / 0.15);
}
/* La secousse de l'ecran, a l'impact : quelques pixels, tres courte. */
function shake(rel) {
  const u = (rel - IMPACT) / SHAKE.dur;
  if (u < 0 || u > 1) return [0, 0];
  const a = SHAKE.amp * (1 - u) * (1 - u);
  return [Math.round(a * Math.sin(rel * 197)), Math.round(a * 0.7 * Math.cos(rel * 233))];
}

function render(ctx, key, t) {
  const rel = t - ATTACK0;
  const now = key === "actuel";
  const dmgAt = now ? 0 : IMPACT;
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = "#000"; ctx.fillRect(0, 0, 1920, 1080);
  const sh = now ? [0, 0] : shake(rel);
  ctx.translate(sh[0], sh[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  if (!now) drawCracks(ctx, rel);
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    if (i === TARGET && rel >= -0.28 && rel < 0) ctx.drawImage(HALO.canvas, e.left - HALO.m, e.top - HALO.m);
    drawBody(ctx, img, e, i === TARGET ? hitFx(rel - dmgAt) : null);
  });
  if (!now && rel >= IMPACT && rel < IMPACT + 0.3) {  // le rouge vif de l'impact sur la cible
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = 0.4 * (1 - ease.out(cl((rel - IMPACT) / 0.3)));
    ctx.drawImage(TARGET_HOT, E.left, E.top);
    ctx.restore();
  }
  const dy = now ? dash(rel) : 0;
  drawHero(ctx, now ? { rot: 0, dx: 0, dy: 0 } : heroPose(rel), dy);
  ctx.drawImage(IMG.hero_hud, 0, dy);
  if (!now) {
    const s = axePose(rel);
    if (s && s.phase === "wind") {
      ctx.save(); ctx.globalCompositeOperation = "lighter";
      const h = headOf(s);
      glow(ctx, h[0], h[1], 90, RED, 0.6 * s.glow);
      ctx.restore();
    }
    drawTrail(ctx, rel);
    drawAxe(ctx, s);
    drawImpact(ctx, rel);
    drawEmbers(ctx, rel);
  }
  ctx.drawImage(IMG.front, 0, 0);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, E.center, rel, 50);
  drawParticles(ctx, E.center, rel - dmgAt, 0);
  drawFloat(ctx, E.center, rel - dmgAt, "-15", "#F87171", 0, true);
  ctx.restore();
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(() => {
    buildRage();
    buildHalo();
    TARGET_HOT = tintedCopy(IMG["sprites/" + E.sprite], RED);
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, wind: WIND, throw: THROW, fly: FLY, impact: IMPACT, hold: HOLD,
  dissolve: DISSOLVE, shake: SHAKE.dur };
return { load, render, CYCLE, TIMES, TARGET: E, BITE };
})();
