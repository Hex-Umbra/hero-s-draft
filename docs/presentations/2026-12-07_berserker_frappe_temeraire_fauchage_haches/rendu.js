/* Le moteur de la maquette de Fauchage, une hache par ennemi (2026-12-07) : la Frappe temeraire du Berserker avec la
   couche de sa majeure Fauchage, `"repeat": "perTarget"`, le verbe de Rayonnement sur le Paladin. La sequence de base
   (le lancer valide le 07/12) se rejoue sur chaque cible, ensemble : a l'elan, trois copies rouges de la grande hache
   naissent en eventail sur l'epaule ; au lancer, elles s'arrachent ensemble et partent chacune en arc vers SON ennemi,
   s'y plantent au meme instant devant lui, puis s'eteignent en braises sur place. Rien ne revient au Berserker.
   Scenes : "base" (le lancer valide, a l'identique), "majeure" (avec Fauchage), "cumul" (Fauchage + Devastation : les
   trois haches embrasees, x1,4). Regles de continuite (07/12) : chaque hache garde la rotation de la base (un tour et
   demi et plus) et ralentit sa rotation sur la fin, le fer en avant ; son fer touche le sol devant la cible a
   l'instant de l'impact et pas avant, sans jamais recouvrir la cible avant ; aucun saut d'orientation ni de position
   entre la derniere image du vol et la premiere image plantee. Le Berserker garde son sprite livre, seulement deplace
   et incline ; la hache est dessinee par hache_double.py. La page (index.html) et la table de montage de la video
   (video.html) le partagent. Une maquette. */
window.FauchageRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576] },
];
const TARGET = 0;                                       // le joueur touche le Kobold, a gauche
const HERO = { left: 841, top: 606, feet: [960, 940] }; // le sprite livre, 239 x 346
const BUTTON = [1186, 820];                             // le medaillon de la Frappe temeraire, a droite du heros

/* La hache (sprites/hache_double.png, 216 x 76 : le pommeau a gauche, le fer a droite). Elle tourne autour de PIV, sur
   le manche, du cote du fer ; HEAD est le milieu de la douille. Sur l'epaule, la douille est au point SHOULDER. */
const PIV = [150, 38], HEAD = [190, 38], ARM = HEAD[0] - PIV[0];
const SHOULDER = [192, 57];

/* La ligne de temps, en secondes depuis le toucher de la cible : celle du lancer valide, que la couche ne change pas. */
const WIND = 0.28;
const THROW = WIND;
const FLY = 0.26;
const IMPACT = THROW + FLY;          // 0,54 s : les trois haches touchent le sol, ensemble
const HOLD = IMPACT + 0.56;
const DISSOLVE = 0.45;
const ATTACK0 = 0.8;                 // dans la scene : l'appui sur le medaillon a 0,30 s, le toucher du Kobold a 0,80 s
const PRESS = ATTACK0 - 0.5;
const CYCLE = 3.4;

/* Ce qui change d'une scene a l'autre. BASE reprend le lancer valide ; FAU, Fauchage ; CUM, Fauchage + Devastation (les
   valeurs de la maquette de Devastation : x1,4, le feu, le cratere, la secousse de 10 px, l'arret de 0,05 s, « -25 »). */
const BASE = { many: false, grow: 1, fire: 0, crater: 0, shake: { amp: 6, dur: 0.16 }, stop: 0, dmg: "-15", font: 26,
  wave: 190, sparks: 22, debris: 28 };
const FAU = { many: true, grow: 1, fire: 0, crater: 0, shake: { amp: 6, dur: 0.16 }, stop: 0, dmg: "-15", font: 26,
  wave: 190, sparks: 22, debris: 28 };
const CUM = { many: true, grow: 1.4, fire: 1, crater: 1, shake: { amp: 10, dur: 0.22 }, stop: 0.05, dmg: "-25", font: 38,
  wave: 280, sparks: 38, debris: 48 };
let K = BASE;

const RED = "255,64,40", HOT = "255,206,150", EMBER = ["255,226,160", "255,150,60", "255,84,40", "176,36,26"];
const ORANGE = "255,130,30", FLAME = ["255,250,222", "255,214,96", "255,140,40", "214,58,28"];

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const mix = (p, q, u) => [lerp(p[0], q[0], u), lerp(p[1], q[1], u)];
const add = (p, q) => [p[0] + q[0], p[1] + q[1]];
const mul = (p, k) => [p[0] * k, p[1] * k];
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

const bez3 = (P, u) => {
  const v = 1 - u;
  return [0, 1].map((k) => v * v * v * P[0][k] + 3 * v * v * u * P[1][k] + 3 * v * u * u * P[2][k] + u * u * u * P[3][k]);
};

const IMG = {};
const NAMES = ["back_3", "front", "hero_hud", "sprites/kobold", "sprites/gobelin", "sprites/rat", "sprites/berserker",
  "sprites/hache_double"];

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

/* ---- La hache de rage (la base) et la hache embrasee (Devastation), precalculees une fois : un halo flou (AURA), le
   corps desature, eclairci et teinte, translucide (BODY), un lisere chaud de 1 px (RIM), la meme en blanc (WHITE). */
const RAGE = { m: 18 }, FIRE = { m: 18 };
function buildCopy(set, auraColor, auraBlur, spread, bodyFilter, bodyTint, bodyAlpha, rimColor) {
  const img = IMG["sprites/hache_double"], m = set.m, w = img.width + 2 * m, h = img.height + 2 * m;
  const mk = () => { const c = document.createElement("canvas"); c.width = w; c.height = h; return c; };
  const aura = mk(), ax = aura.getContext("2d");
  ax.filter = "blur(" + auraBlur + "px)";
  const tint = tintedCopy(img, auraColor);
  for (const [dx, dy] of [[-spread, 0], [spread, 0], [0, -spread], [0, spread]]) ax.drawImage(tint, m + dx, m + dy);
  ax.filter = "none";
  const body = mk(), bx = body.getContext("2d");
  bx.filter = bodyFilter;
  bx.drawImage(img, m, m);
  bx.filter = "none";
  bx.globalCompositeOperation = "source-atop";
  bx.fillStyle = "rgba(" + bodyTint + "," + bodyAlpha + ")";
  bx.fillRect(0, 0, w, h);
  bx.globalCompositeOperation = "source-over";
  const rim = mk(), rx = rim.getContext("2d");
  const hot = tintedCopy(img, rimColor);
  for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) rx.drawImage(hot, m + dx, m + dy);
  rx.globalCompositeOperation = "destination-out";
  rx.drawImage(img, m, m);
  const white = mk();
  white.getContext("2d").drawImage(tintedCopy(img, "255,246,236"), m, m);
  Object.assign(set, { aura, body, rim, white });
}
function drawAxe(ctx, s) {
  if (!s || s.alpha <= 0.01) return;
  const set = K.fire ? FIRE : RAGE, m = set.m;
  ctx.save();
  if (s.clipY) { ctx.beginPath(); ctx.rect(0, 0, 1920, s.clipY); ctx.clip(); }
  ctx.translate(s.p[0], s.p[1]);
  ctx.rotate(rad(s.a));
  ctx.scale(s.s, s.s);
  ctx.translate(-PIV[0] - m, -PIV[1] - m);
  ctx.imageSmoothingEnabled = false;
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = s.alpha * (0.7 + 0.3 * (s.glow || 0));
  ctx.drawImage(set.aura, 0, 0);
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = s.alpha * (s.body === undefined ? 0.8 : s.body);
  ctx.drawImage(set.body, 0, 0);
  ctx.globalAlpha = s.alpha;
  ctx.drawImage(set.rim, 0, 0);
  if (s.white > 0.01) {
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = s.alpha * s.white;
    ctx.drawImage(set.white, 0, 0);
  }
  ctx.restore();
}
const headOf = (s) => add(s.p, [Math.cos(rad(s.a)) * ARM * s.s, Math.sin(rad(s.a)) * ARM * s.s]);

/* ---- Le Berserker : son sprite livre, deplace et incline autour de ses pieds (le lancer valide, a l'identique). ---- */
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
function drawHero(ctx, pose) {
  const f = HERO.feet;
  ctx.save();
  ctx.translate(f[0] + pose.dx, f[1] + pose.dy);
  ctx.rotate(rad(pose.rot));
  ctx.translate(-f[0], -f[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG["sprites/berserker"], HERO.left, HERO.top);
  ctx.restore();
}

/* ---- Les lancers. Le lancer de la base (le Kobold seul) reprend a l'identique celui de la maquette validee : un arc
   en parabole, un tour et demi et plus, a vitesse constante. Avec Fauchage, une hache par ennemi : chacune part de
   l'epaule dans sa direction (dep, l'eventail du depart), monte en arc, puis arrive le long de son manche (l2), du cote
   du heros et a cote de sa cible. Elle tourne comme la base : a vitesse constante, un tour et demi et plus, et l'angle
   de la fin du vol est celui de la hache plantee. Son fer se plante au sol devant la cible (bite), jamais sur elle :
   le point de chute et l'arc ont ete cherches pour que le fer ne passe sur aucun ennemi avant l'impact. */
const VARIANTS = [
  // le Kobold : l'arc monte a gauche, puis retombe a sa droite, devant sa queue ; le manche plante monte vers la droite
  { e: 0, bite: [690, 626], a: 116, dep: -180, l1: 398, l2: 446, spin: -1, delay: 0.00, seed: 0 },
  // le Gobelin : une chandelle par la droite, qui retombe d'en haut a sa droite, au-dessus du HUD du heros
  { e: 1, bite: [1103, 541], a: 91, dep: -23, l1: 477, l2: 500, spin: -1, delay: 0.018, seed: 1 },
  // le Rat : l'arc file a droite, sous celui du Gobelin, puis retombe devant ses pattes ; le manche monte vers la gauche
  { e: 2, bite: [1345, 613], a: 51, dep: 14, l1: 476, l2: 455, spin: -1, delay: 0.036, seed: 2 },
];
/* Avec Devastation, la hache est 1,4 fois plus grosse : ses arcs et ses points de chute sont cherches a part, avec les
   memes regles. */
const VARIANTS_CUM = [
  { e: 0, bite: [672, 686], a: 124, dep: -168, l1: 351, l2: 424, spin: -1, delay: 0.00, seed: 0 },
  { e: 1, bite: [1086, 528], a: 96, dep: -44, l1: 500, l2: 500, spin: -1, delay: 0.018, seed: 1 },
  { e: 2, bite: [1286, 593], a: 46, dep: 15, l1: 425, l2: 376, spin: -1, delay: 0.036, seed: 2 },
];
const BASE_THROW = { e: 0, bite: [557 + 14, 576 - 8], a: 150, base: true, spin: -1, delay: 0, seed: 0 };
const throws = () => (K.many ? (K.fire ? VARIANTS_CUM : VARIANTS) : [BASE_THROW]);
const groundOf = (T) => T.bite[1] + 16 + 2 * K.crater;
const biteAt = (T) => add(T.bite, [0, -10 * K.crater]);       // plus grosse, la hache embrasee se plante un peu moins bas
const scaleEnd = () => 0.92 * K.grow;
const pEnd = (T) => add(biteAt(T), mul(dir(T.a), -ARM * scaleEnd()));
function startPose(T) {
  const hp = heroPose(THROW + T.delay);
  return { p: heroPoint([SHOULDER[0] - ARM, SHOULDER[1]], hp), a: hp.rot };
}
/* L'angle final : celui du manche plante, apres un tour et demi au moins dans le sens de la hache. */
function endAngle(T) {
  const a0 = startPose(T).a;
  let a1 = T.a;
  if (T.spin < 0) { while (a1 > a0 - 450) a1 -= 360; } else { while (a1 < a0 + 450) a1 += 360; }
  return T.base ? T.a - 720 : a1;
}
function flightAt(T, u) {
  const S = startPose(T).p, P = pEnd(T);
  const g = lerp(1, K.grow, ease.out(cl(u / 0.3)));
  const s = g * lerp(1, 0.92, u);
  const v = 0.82 * u + 0.18 * u * u;                   // elle accelere un peu en retombant
  if (T.base) {
    const C = [(S[0] + P[0]) / 2, Math.min(S[1], P[1]) - 230];
    return { p: mix(mix(S, C, v), mix(C, P, v), v), a: lerp(4, T.a - 720, u), s };
  }
  const pts = [S, add(S, mul(dir(T.dep), T.l1)), add(P, mul(dir(T.a + 180), T.l2)), P];
  const a0 = startPose(T).a, a1 = endAngle(T);
  return { p: bez3(pts, v), a: lerp(a0, a1, u), s };  // la rotation de la base : a vitesse constante
}
function axePose(T, rel) {
  if (rel < 0 || rel > HOLD + DISSOLVE) return null;
  const start = THROW + T.delay, fly = IMPACT - start;
  if (rel < start) {                                   // l'elan : la copie nait sur l'epaule ; avec Fauchage, en eventail
    const hp = heroPose(rel), u = ease.in(cl(rel / WIND));
    const fan = K.many ? (T.e - 1) * 9 * ease.out(cl(rel / WIND)) : 0;
    const lift = K.many ? -6 * Math.abs(T.e - 1) * ease.out(cl(rel / WIND)) : 0;
    return { p: add(heroPoint([SHOULDER[0] - ARM, SHOULDER[1]], hp), [0, lift]), a: hp.rot + fan, s: 1,
      alpha: 0.8 * u, body: 0.3, white: 0, glow: u, phase: "wind" };
  }
  if (rel < IMPACT) {
    const u = (rel - start) / fly;
    const f = flightAt(T, u);
    const back = 1 - ease.out(cl(u / 0.25));              // l'eventail de l'elan se referme au debut du vol
    const fanBack = K.many ? (T.e - 1) * 9 * back : 0, liftBack = K.many ? -6 * Math.abs(T.e - 1) * back : 0;
    return { ...f, p: add(f.p, [0, liftBack]), a: f.a + fanBack, alpha: 1, white: 1 - ease.out(seg(rel, start, 0.12)), glow: 1, phase: "fly", u,
      clipY: u > (T.base ? 0.85 : 0.7) ? groundOf(T) : 0 };
  }
  const kick = 7 * K.grow * ease.out(seg(rel, IMPACT, 0.08));  // elle mord encore un peu le sol, le long de son manche
  const d = T.base ? dir(T.a + 60) : dir(T.a);
  const gone = 1 - ease.in(seg(rel, HOLD, DISSOLVE));
  const white = 0.8 * (1 - ease.out(seg(rel, IMPACT, 0.16)));
  return { p: add(pEnd(T), [d[0] * kick, d[1] * kick]), a: T.a, s: scaleEnd(), alpha: gone, white,
    glow: 1 - seg(rel, IMPACT, 0.5) * 0.6, phase: "plant", clipY: groundOf(T) };
}
function axePoint(s, f, off) {                        // un point de la hache : f le long du manche (0 pommeau, 1 fer)
  const d = dir(s.a), n = [-d[1], d[0]];
  const along = (lerp(10, HEAD[0] + 10, f) - PIV[0]) * s.s, across = (f > 0.82 ? off * 30 : off * 3) * s.s;
  return [s.p[0] + d[0] * along + n[0] * across, s.p[1] + d[1] * along + n[1] * across];
}

/* ---- Le feu de Devastation : des langues de flamme en pixels qui lechent la hache (power de 0 a 1). ---- */
const FLAMES = (() => {
  const r = rng(63), out = [];
  for (let i = 0; i < 54; i++) {
    const onHead = r() < 0.72;
    out.push({ f: onHead ? 0.8 + r() * 0.2 : 0.1 + r() * 0.65, off: (r() - 0.5) * 2, life: 0.22 + r() * 0.22,
      phase: r(), rise: 22 + r() * 36, drift: (r() - 0.5) * 14, sz: r() < 0.35 ? 8 : 6 });
  }
  return out;
})();
function drawFire(ctx, s, rel, power, seed) {
  if (!s || power <= 0.01 || s.alpha <= 0.01) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const h = headOf(s);
  glow(ctx, h[0], h[1], 70 * s.s, ORANGE, 0.32 * power * s.alpha);
  const n = Math.round(FLAMES.length * power * 0.8);
  for (let i = 0; i < n; i++) {
    const g = FLAMES[(i + seed * 17) % FLAMES.length];
    const ph = (g.phase + seed * 0.37) % 1;
    const age = ((rel + ph * g.life) % g.life + g.life) % g.life, k = age / g.life;
    const p0 = axePoint(s, g.f, g.off);
    if (s.clipY && p0[1] > s.clipY) continue;
    const q = [p0[0] + g.drift * k + Math.sin(age * 26 + i) * 2, p0[1] - g.rise * s.s * ease.out(k)];
    const sz = Math.max(2, Math.round(lerp(g.sz, 2, k) * Math.min(1.2, s.s)));
    ctx.globalAlpha = s.alpha * power * (1 - ease.in(k));
    ctx.fillStyle = "rgb(" + FLAME[Math.min(3, Math.floor(k * 4))] + ")";
    ctx.fillRect(Math.round(q[0] / 2) * 2 - (sz >> 1), Math.round(q[1] / 2) * 2 - (sz >> 1), sz, sz);
  }
  ctx.restore();
}
function firePower(rel) {
  if (!K.fire || rel < 0) return 0;
  if (rel < THROW) return ease.in(rel / WIND);
  if (rel < IMPACT + 0.15) return 1;
  return lerp(1, 0.7, seg(rel, IMPACT + 0.15, HOLD - IMPACT - 0.15)) * (1 - ease.in(seg(rel, HOLD, DISSOLVE)));
}

/* La trainee : des braises semees par le fer tout au long du vol, et les arcs de sa rotation (le sifflement). */
function drawTrail(ctx, T, rel) {
  const start = THROW + T.delay, fly = IMPACT - start;
  if (rel < start || rel > IMPACT + 0.45) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const r = rng(7 + 13 * T.seed), step = K.fire ? 0.004 : 0.006;
  for (let te = start + 0.004; te < Math.min(rel, IMPACT); te += step) {
    const age = rel - te, life = 0.22 + r() * 0.2, jx = (r() - 0.5) * 22 * K.grow, jy = (r() - 0.5) * 22 * K.grow, vy = 30 + r() * 50;
    const k = Math.floor(r() * 3), sz = r() < 0.3 ? 4 : 3;
    if (age > life) continue;
    const f = flightAt(T, (te - start) / fly), h = headOf(f);
    const q = [h[0] + jx, h[1] + jy + vy * age];
    if (T.base || q[1] < groundOf(T)) {
      const a = 1 - age / life;
      glow(ctx, q[0], q[1], 8, RED, 0.25 * a);
      ctx.globalAlpha = a;
      ctx.fillStyle = "rgb(" + EMBER[k] + ")";
      ctx.fillRect(Math.round(q[0]), Math.round(q[1]), sz, sz);
    }
  }
  if (K.fire) {                                        // la trainee de flammes de Devastation
    const rf = rng(29 + 7 * T.seed);
    for (let te = start + 0.002; te < Math.min(rel, IMPACT); te += 0.006) {
      const age = rel - te, life = 0.14 + rf() * 0.14, jx = (rf() - 0.5) * 34, jy = (rf() - 0.5) * 34;
      if (age > life) { rf(); continue; }
      const f = flightAt(T, (te - start) / fly), h = headOf(f), k = age / life;
      const q = [h[0] + jx, h[1] + jy - 40 * age];
      glow(ctx, q[0], q[1], lerp(26, 10, k), ORANGE, 0.42 * (1 - k));
      const sz = Math.round(lerp(10, 3, k) * (0.7 + rf() * 0.5));
      ctx.globalAlpha = 1 - k;
      ctx.fillStyle = "rgb(" + FLAME[Math.min(3, Math.floor(k * 4))] + ")";
      ctx.fillRect(Math.round(q[0] / 2) * 2 - (sz >> 1), Math.round(q[1] / 2) * 2 - (sz >> 1), sz, sz);
    }
  }
  ctx.globalAlpha = 1;
  if (rel < IMPACT) {                                  // les arcs : le fer et le pommeau balaient leur cercle
    const u = (rel - start) / fly, f = axePose(T, rel);
    const fade = 1;
    const arcCol = K.fire ? "255,190,110" : HOT;
    const sweep = T.spin < 0 ? 14 : -14;
    if (fade > 0.01) {
      for (const [rr, w, al] of [[(ARM + 26) * f.s, 6, 0.5], [(PIV[0] - 4) * f.s, 3, 0.22]]) {
        for (let i = 0; i < 10; i++) {
          const a0 = f.a + i * sweep, a1 = a0 + sweep;
          ctx.strokeStyle = "rgba(" + arcCol + "," + al * fade * (1 - i / 10) + ")";
          ctx.lineWidth = w;
          ctx.beginPath(); ctx.arc(f.p[0], f.p[1], rr, rad(Math.min(a0, a1)), rad(Math.max(a0, a1))); ctx.stroke();
        }
        for (let i = 0; i < 10; i++) {
          const a0 = f.a + 180 + i * sweep, a1 = a0 + sweep;
          if (rr > 60 * K.grow) continue;
          ctx.strokeStyle = "rgba(" + arcCol + "," + al * 0.6 * fade * (1 - i / 10) + ")";
          ctx.beginPath(); ctx.arc(f.p[0], f.p[1], rr, rad(Math.min(a0, a1)), rad(Math.max(a0, a1))); ctx.stroke();
        }
      }
    }
  }
  ctx.restore();
}

/* ---- L'impact, devant chaque cible : l'eclair, l'onde au sol, les fentes, le cratere (Devastation), les eclats, les
   etincelles, la poussiere. ---- */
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
const crackAt = (T) => [T.bite[0] + 4, T.bite[1] + 16 - 2];
const END_ALL = HOLD + DISSOLVE + 0.6;
function drawCracks(ctx, T, rel) {
  const u = rel - IMPACT;
  if (u < 0 || rel > END_ALL + 0.6) return;
  const C = crackAt(T), rot = T.seed * 0.7;
  const grow = ease.out(cl(u / 0.07)), fade = 1 - ease.in(seg(rel, HOLD + DISSOLVE, 0.6 + 0.3 * K.crater));
  const hotA = (1 - ease.out(cl(u / (1.1 + 0.8 * K.crater)))) * fade;
  const lenK = (1 + 0.45 * K.crater) * (T.e === 2 ? 0.75 : 1);
  ctx.save();
  ctx.lineCap = "square"; ctx.lineJoin = "miter";
  for (const pts of CRACKS) {
    const n = Math.max(1, Math.round((pts.length - 1) * grow));
    const P = (q) => [Math.round(C[0] + (q[0] * Math.cos(rot) - q[1] * 3 * Math.sin(rot)) * lenK),
      Math.round(C[1] + ((q[0] * Math.sin(rot)) / 3 + q[1] * Math.cos(rot)) * lenK)];
    ctx.beginPath();
    const p0 = P(pts[0]); ctx.moveTo(p0[0], p0[1]);
    for (let k = 1; k <= n; k++) { const q = P(pts[k]); ctx.lineTo(q[0], q[1]); }
    ctx.strokeStyle = "rgba(24,14,12," + 0.85 * fade + ")"; ctx.lineWidth = 4 + K.crater; ctx.stroke();
    ctx.globalCompositeOperation = "lighter";
    ctx.strokeStyle = "rgba(" + (K.crater ? ORANGE : RED) + "," + 0.9 * hotA + ")"; ctx.lineWidth = 2; ctx.stroke();
    ctx.globalCompositeOperation = "source-over";
  }
  ctx.restore();
}
const CR = { rx: 74, ry: 18 };
const CLODS = (() => {
  const r = rng(47), out = [];
  for (let i = 0; i < 18; i++) {
    const a = rad(-180 + r() * 360), d = 1.0 + r() * 0.25;
    out.push({ x: Math.cos(a) * CR.rx * d, y: Math.sin(a) * CR.ry * d - (Math.sin(a) < 0 ? 3 : 0), sz: 3 + Math.floor(r() * 3),
      col: ["74,58,42", "98,78,56", "60,46,34", "120,98,72"][Math.floor(r() * 4)] });
  }
  return out;
})();
function drawCrater(ctx, T, rel) {
  if (!K.crater) return;
  const u = rel - IMPACT;
  if (u < 0 || rel > END_ALL + 0.6) return;
  const sz = T.e === 2 ? 0.72 : 1;
  const k = ease.outCubic(cl(u / 0.06)), fade = 1 - ease.in(seg(rel, HOLD + DISSOLVE, 0.9));
  const hot = cl(1 - u / 0.25) * 0.5 + (1 - ease.out(cl(u / 2.0))) * 0.6;
  const C = crackAt(T), cx = C[0], cy = C[1] + 2, rx = CR.rx * k * sz, ry = CR.ry * k * sz;
  ctx.save();
  ctx.globalAlpha = fade;
  ctx.fillStyle = "rgb(36,26,20)";
  ctx.beginPath(); ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2); ctx.fill();
  ctx.fillStyle = "rgb(22,15,12)";
  ctx.beginPath(); ctx.ellipse(cx, cy + 2, rx * 0.78, ry * 0.7, 0, 0, Math.PI * 2); ctx.fill();
  ctx.globalCompositeOperation = "lighter";
  const g = ctx.createRadialGradient(cx, cy + 2, 0, cx, cy + 2, Math.max(1, rx * 0.8));
  g.addColorStop(0, "rgba(255,170,70," + 0.85 * hot + ")");
  g.addColorStop(0.5, "rgba(230,70,30," + 0.6 * hot + ")");
  g.addColorStop(1, "rgba(120,20,10,0)");
  ctx.fillStyle = g;
  ctx.save(); ctx.translate(cx, cy + 2); ctx.scale(1, ry / Math.max(1, rx)); ctx.translate(-cx, -(cy + 2));
  ctx.fillRect(cx - rx, cy + 2 - rx, 2 * rx, 2 * rx);
  ctx.restore();
  ctx.globalCompositeOperation = "source-over";
  ctx.lineWidth = 6;
  ctx.strokeStyle = "rgb(104,82,58)";
  ctx.beginPath(); ctx.ellipse(cx, cy - 2, rx + 4, ry + 3, 0, Math.PI, Math.PI * 2); ctx.stroke();
  ctx.lineWidth = 2;
  ctx.strokeStyle = "rgb(140,114,84)";
  ctx.beginPath(); ctx.ellipse(cx, cy - 5, rx + 3, ry + 2, 0, Math.PI * 1.08, Math.PI * 1.92); ctx.stroke();
  ctx.strokeStyle = "rgb(30,22,16)";
  ctx.lineWidth = 3;
  ctx.beginPath(); ctx.ellipse(cx, cy, rx, ry, 0, 0.1, Math.PI - 0.1); ctx.stroke();
  for (const c of CLODS) {
    ctx.fillStyle = "rgb(" + c.col + ")";
    ctx.fillRect(Math.round(cx + c.x * k * sz), Math.round(cy + c.y * k * sz), c.sz, c.sz);
  }
  ctx.restore();
}
function drawImpact(ctx, T, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 1.0) return;
  const big = K.crater ? 1.35 : 1, small = T.e === 2 ? 0.8 : 1;
  const B = biteAt(T), C = crackAt(T);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, B[0], B[1] - 20, lerp(40, 190 * big * small, ease.out(cl(u / 0.2))), "255,236,220", 0.75 * (1 - ease.in(cl(u / 0.22))));
  glow(ctx, B[0], B[1] - 10, lerp(30, 140 * big * small, ease.out(cl(u / 0.3))), K.fire ? ORANGE : RED, 0.6 * (1 - ease.in(cl(u / 0.45))));
  const rings = [[0, 0.36, K.wave * small, HOT, 5], [0.05, 0.42, K.wave * 130 / 190 * small, RED, 3]];
  if (K.crater) rings.push([0.1, 0.5, K.wave * 1.25 * small, ORANGE, 3]);
  for (const [d0, dur, rx1, col, w] of rings) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    const rx = lerp(24, rx1, ease.outCubic(v));
    ctx.strokeStyle = "rgba(" + col + "," + 0.85 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = w;
    ctx.beginPath(); ctx.ellipse(C[0], C[1], rx, rx * 0.24, 0, 0, Math.PI * 2); ctx.stroke();
  }
  const r = rng(53 + 11 * T.seed);
  for (let i = 0; i < K.sparks; i++) {
    const ang = rad(-170 + r() * 160), sp = (380 + r() * 520) * (K.crater ? 1.2 : 1) * small, life = 0.18 + r() * 0.18;
    if (u > life) continue;
    const k = u / life, d = sp * u * (1 - 0.4 * k);
    const q = [B[0] + Math.cos(ang) * d, B[1] - 8 + Math.sin(ang) * d + 400 * u * u];
    const tail = [q[0] - Math.cos(ang) * 16, q[1] - Math.sin(ang) * 16];
    ctx.strokeStyle = "rgba(" + (i % 3 ? HOT : "255,255,255") + "," + (1 - k) + ")";
    ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(tail[0], tail[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
  }
  ctx.restore();
  ctx.save();
  const rr = rng(77 + 5 * T.seed), G = groundOf(T);
  for (let i = 0; i < K.debris; i++) {
    const ang = rad(-165 + rr() * 150), sp = (160 + rr() * 260) * (K.crater ? 1.45 : 1) * small, life = 0.45 + rr() * 0.25;
    const sz = 3 + Math.floor(rr() * 3) + (K.crater && i % 5 === 0 ? 2 : 0);
    const col = ["58,42,30", "84,62,44", "110,92,70", "70,74,66"][Math.floor(rr() * 4)];
    if (u > life) continue;
    const x = B[0] + Math.cos(ang) * sp * u, y0 = B[1] - 4, y = y0 + Math.sin(ang) * sp * u + 900 * u * u;
    if (y > G + 18) continue;
    ctx.globalAlpha = 1 - ease.in(u / life);
    ctx.fillStyle = "rgb(" + col + ")";
    ctx.fillRect(Math.round(x), Math.round(y), sz, sz);
  }
  const rd = rng(91 + 3 * T.seed);
  for (let i = 0; i < 9 + 5 * K.crater; i++) {
    const side = (rd() - 0.5) * 2, life = 0.7 + rd() * 0.3 + 0.3 * K.crater;
    if (u > life) continue;
    const k = ease.out(u / life);
    const x = B[0] + side * 110 * k * big * small, y = G - 6 - 22 * k * rd() * big;
    ctx.globalAlpha = 0.32 * (1 - k);
    glow(ctx, x, y, (18 + 26 * k) * big * small, "150,128,104", 0.9);
  }
  ctx.restore();
}

/* Plantee, elle fume de braises (et brule, avec Devastation) ; puis elle se defait en braises qui s'eteignent sur place. */
const DUST = (() => {
  const r = rng(19), out = [];
  for (let i = 0; i < 64; i++) out.push({ f: r(), off: (r() - 0.5) * 2, k: Math.floor(r() * 4), born: r(), rise: 26 + r() * 40, drift: (r() - 0.5) * 24, life: 0.4 + r() * 0.35, sz: r() < 0.3 ? 4 : 3 });
  return out;
})();
function drawEmbers(ctx, T, rel) {
  if (rel < IMPACT || rel > HOLD + DISSOLVE + 0.8) return;
  const s = axePose(T, Math.min(rel, HOLD)) || axePose(T, HOLD);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const n = K.many ? 48 : 64;
  for (let i = 0; i < n; i++) {
    const g = DUST[(i + T.seed * 21) % DUST.length];
    const smoking = i < 14;
    const t0 = smoking ? IMPACT + 0.1 + g.born * (HOLD - IMPACT) : HOLD + g.born * DISSOLVE * 0.9;
    const age = rel - t0;
    if (age < 0 || age > g.life) continue;
    const p0 = axePoint(s, g.f, g.off);
    if (p0[1] > groundOf(T)) continue;
    const k = age / g.life;
    const q = [p0[0] + g.drift * k, p0[1] - g.rise * ease.out(k) * (smoking ? 1.4 : 1) * (K.fire ? 1.3 : 1)];
    const a = (smoking ? 0.6 : 1) * (1 - ease.in(k)) * (0.75 + 0.25 * Math.sin(age * 60 + i));
    glow(ctx, q[0], q[1], 9, K.fire ? ORANGE : RED, 0.3 * a);
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(" + EMBER[Math.min(3, g.k + Math.floor(k * 2))] + ")";
    ctx.fillRect(Math.round(q[0]), Math.round(q[1]), g.sz, g.sz);
  }
  ctx.restore();
}

/* ---- La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. ---- */
function hitFx(u, seed) {
  if (u < 0 || u > 0.5) return null;
  const r = rng(11 + seed);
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

/* Les cibles sous le doigt : le contour ambre de 2 px et son halo (silhouette_fx.dart) ; avec Fauchage, les trois. */
const HALO = [], HOTC = [], WHITEC = [];
function buildHalo(img) {
  const m = 24, c = document.createElement("canvas");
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
  return { canvas: c, m };
}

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
function drawFloat(ctx, c, u, text, color, seed, down, size) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501 + seed);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = (down ? 1 : -1) * (60 + r() * 40);
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(c[0] + dx * k, c[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold " + (size || 26) + "px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5 + (size > 30 ? 2 : 0); ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(text, 2, 2);
  ctx.strokeText(text, 0, 0);
  ctx.fillStyle = color;
  ctx.fillText(text, 0, 0);
  ctx.restore();
}
function drawTap(ctx, c, u, r0) {
  if (u < 0 || u > 0.35) return;
  const k = ease.out(u / 0.35);
  ctx.save();
  ctx.strokeStyle = "rgba(255,255,255," + (1 - k) + ")";
  ctx.lineWidth = 4;
  ctx.beginPath(); ctx.arc(c[0], c[1], r0 + 22 * k, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* Une seule secousse de l'ecran pour les trois impacts, ensemble (temps reel : elle court aussi pendant l'arret). */
function shake(rel) {
  const u = (rel - IMPACT) / K.shake.dur;
  if (u < 0 || u > 1) return [0, 0];
  const a = K.shake.amp * (1 - u) * (1 - u);
  return [Math.round(a * Math.sin(rel * 197)), Math.round(a * 0.7 * Math.cos(rel * 233))];
}
/* L'arret de Devastation : pendant STOP secondes, tout se fige juste apres le choc ; puis tout reprend, en retard. */
function warp(rel) {
  if (!K.stop || rel <= IMPACT) return rel;
  if (rel < IMPACT + K.stop) return IMPACT + 0.012;
  return rel - K.stop;
}

function render(ctx, key, t) {
  K = key === "cumul" ? CUM : key === "majeure" ? FAU : BASE;
  const real = t - ATTACK0, rel = warp(real);
  const frozen = K.stop && real > IMPACT && real < IMPACT + K.stop;
  const TH = throws(), hit = new Set(TH.map((T) => T.e));
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = "#000"; ctx.fillRect(0, 0, 1920, 1080);
  const sh = shake(real);
  ctx.translate(sh[0], sh[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const T of TH) { drawCrater(ctx, T, rel); drawCracks(ctx, T, rel); }
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    if (hit.has(i) && real >= -0.28 && real < 0) ctx.drawImage(HALO[i].canvas, e.left - HALO[i].m, e.top - HALO[i].m);
    drawBody(ctx, img, e, hit.has(i) ? hitFx(rel - IMPACT, i) : null);
    if (hit.has(i) && rel >= IMPACT && rel < IMPACT + 0.3) {
      ctx.save();
      ctx.globalCompositeOperation = "lighter";
      ctx.globalAlpha = (frozen ? 0.7 : 0.4) * (1 - ease.out(cl((rel - IMPACT) / 0.3)));
      ctx.drawImage(frozen ? WHITEC[i] : HOTC[i], e.left, e.top);
      ctx.restore();
    }
  });
  drawHero(ctx, heroPose(rel));
  ctx.drawImage(IMG.hero_hud, 0, 0);
  const poses = TH.map((T) => axePose(T, rel));
  const w = poses.find((s) => s && s.phase === "wind");
  if (w) {                                             // l'elan : la lueur sur l'epaule
    ctx.save(); ctx.globalCompositeOperation = "lighter";
    const h = headOf(w);
    glow(ctx, h[0], h[1], 90 * (K.fire ? 1.3 : 1) * (K.many ? 1.2 : 1), K.fire ? ORANGE : RED, 0.6 * w.glow);
    ctx.restore();
  }
  TH.forEach((T) => drawTrail(ctx, T, rel));
  TH.forEach((T, i) => { drawAxe(ctx, poses[i]); drawFire(ctx, poses[i], rel, firePower(rel), T.seed); });
  TH.forEach((T) => { drawImpact(ctx, T, rel); drawEmbers(ctx, T, rel); });
  if (frozen) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    ctx.fillStyle = "rgba(255,236,214,0.16)";
    ctx.fillRect(-20, -20, 1960, 1120);
    ctx.restore();
  }
  ctx.drawImage(IMG.front, 0, 0);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, ENEMIES[TARGET].center, real, 50);
  TH.forEach((T) => {
    const c = ENEMIES[T.e].center;
    drawParticles(ctx, c, rel - IMPACT, T.e * 7);
    drawFloat(ctx, c, rel - IMPACT, K.dmg, "#F87171", T.e, true, K.font);
  });
  ctx.restore();
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(() => {
    buildCopy(RAGE, RED, 7, 3, "grayscale(1) brightness(1.25) contrast(0.85)", RED, 0.5, HOT);
    buildCopy(FIRE, ORANGE, 9, 4, "grayscale(1) brightness(1.3) contrast(0.9)", "255,120,40", 0.45, "255,236,170");
    ENEMIES.forEach((e, i) => {
      const img = IMG["sprites/" + e.sprite];
      HALO[i] = buildHalo(img);
      HOTC[i] = tintedCopy(img, RED);
      WHITEC[i] = tintedCopy(img, "255,240,220");
    });
  });
}

/* Pour les controles : la hache seule d'un lancer, dessinee a un instant (sans le decor). */
function drawAxeOnly(ctx, key, t, i) {
  K = key === "cumul" ? CUM : key === "majeure" ? FAU : BASE;
  const rel = warp(t - ATTACK0), T = throws()[i];
  if (!T) return;
  drawAxe(ctx, axePose(T, rel));
}

const TIMES = { attack: ATTACK0, press: PRESS, wind: WIND, throw: THROW, fly: FLY, impact: IMPACT, hold: HOLD,
  dissolve: DISSOLVE, stop: CUM.stop, delays: VARIANTS.map((T) => T.delay) };
const _dbg = { axePose, set: (key) => { K = key === "cumul" ? CUM : key === "majeure" ? FAU : BASE; }, VARIANTS, VARIANTS_CUM,
  PIV, groundOf, throws };
return { load, render, CYCLE, TIMES, ENEMIES, BASE, FAU, CUM, drawAxeOnly, _dbg };
})();
