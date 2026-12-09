/* Le moteur de la maquette de Rayonnement (2026-12-07) : la majeure du Chatiment qui touche tous les ennemis, montree
   comme une couche posee sur l'animation validee des epees d'ether. La couche, "repeat": "perTarget", rejoue sur
   chaque cible ce qui est lie a la cible : l'eventail de trois epees, leur chute, l'impact, les degats. Ce qui revient au
   heros, les grains et l'Armure, n'arrive qu'une fois. Scenes : "base" (le Chatiment valide, sans majeure) et
   "majeure" (avec Rayonnement). Le Paladin garde son sprite livre ; l'epee est celle de la maquette de la Frappe (04/12),
   recoloree par le moteur. La page (index.html) et la table de montage de la video (video.html) le partagent. Les
   valeurs du jeu sont citees dans le pied de index.html ; le reste est propose. Une maquette. */
window.EtherRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576] },
];
const TOUCHED = 0;                                      // le joueur touche le Kobold, a gauche
const TARGETS = { base: [0], majeure: [0, 1, 2] };      // les cibles de chaque scene
const HERO = { left: 870, top: 606, w: 180, h: 346, chest: [960, 712] };
const PILE_TOP = [960, 530];                            // le haut de la pile du heros, d'ou partent ses textes
const BUTTON = [1156, 820];                             // le bouton du Chatiment, a droite du heros
const TIP = [30, 0], LEN = 205;                         // la pointe dans le sprite de l'epee (60 x 206), sa longueur

/* La ligne de temps, en secondes depuis le toucher de la cible (la signature est jouee) : celle du Chatiment valide,
   que la couche ne change pas. */
const APPEAR = 0.25;                 // les epees naissent : des grains se rassemblent, un eclair blanc, puis l'ether
const LAUNCH = 0.45;                 // toutes ensemble
const FLY = 0.09;                    // elles frappent 0,09 s apres leur depart
const IMPACT = LAUNCH + FLY;         // les degats, le « -6 », sur chaque cible
const PLANT = IMPACT + 0.26;         // plantees jusque-la, puis elles se defont en grains
const DISSOLVE = 0.3;
const ARMOR_AT = PLANT + 0.37;       // les grains rejoignent le Paladin : +4 Armure, une seule fois
const ATTACK0 = 0.8;                 // dans la scene : l'appui sur le bouton a 0,30 s, le toucher de la cible a 0,80 s
const PRESS = ATTACK0 - 0.5;
const CYCLE = 3.2;
const MOTES = { base: 18, majeure: 8 };                 // les grains par epee : 54 avec une cible, 72 avec trois

const GOLD = "255,214,120", GOLD_HOT = "255,244,210", ARMOR = "#40C4FF";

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
  inCubic: (u) => u * u * u,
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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_apres", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/paladin", "sprites/epee_paladin"];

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

/* ---- L'epee d'ether, precalculee une fois depuis le sprite de l'epee : un halo d'or flou (AURA), le corps (l'epee
   desaturee, eclaircie et doree, translucide) et un liseré clair de 1 px (BODY), la meme en blanc (WHITE). ---- */
const ETHER = { m: 16 };
function buildEther() {
  const img = IMG["sprites/epee_paladin"], m = ETHER.m, w = img.width + 2 * m, h = img.height + 2 * m;
  const mk = () => { const c = document.createElement("canvas"); c.width = w; c.height = h; return c; };
  const aura = mk(), ax = aura.getContext("2d");
  ax.filter = "blur(6px)";
  const gold = tintedCopy(img, GOLD);
  for (const [dx, dy] of [[-2, 0], [2, 0], [0, -2], [0, 2]]) ax.drawImage(gold, m + dx, m + dy);
  ax.filter = "none";
  const body = mk(), bx = body.getContext("2d");
  bx.filter = "grayscale(1) brightness(1.45) contrast(0.75)";
  bx.drawImage(img, m, m);
  bx.filter = "none";
  bx.globalCompositeOperation = "source-atop";
  bx.fillStyle = "rgba(" + GOLD + ",0.35)";
  bx.fillRect(0, 0, w, h);
  bx.globalCompositeOperation = "source-over";
  const rim = mk(), rx = rim.getContext("2d");
  const hot = tintedCopy(img, GOLD_HOT);
  for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) rx.drawImage(hot, m + dx, m + dy);
  rx.globalCompositeOperation = "destination-out";
  rx.drawImage(img, m, m);
  const white = mk();
  white.getContext("2d").drawImage(tintedCopy(img, "255,253,244"), m, m);
  Object.assign(ETHER, { aura, body, rim, white });
}

/* Une epee posee par sa pointe : tip, la direction ou pointe la lame (0 = droite, 90 = bas), alpha, part de blanc. */
function drawEther(ctx, s) {
  if (!s || s.alpha <= 0.01) return;
  const m = ETHER.m;
  ctx.save();
  ctx.translate(s.tip[0], s.tip[1]);
  ctx.rotate(rad(s.a - 270));
  ctx.scale(s.scale || 1, s.scale || 1);
  ctx.translate(-TIP[0] - m, -TIP[1] - m);
  ctx.imageSmoothingEnabled = false;
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = s.alpha * (0.75 + 0.25 * (s.glow || 0));
  ctx.drawImage(ETHER.aura, 0, 0);
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = s.alpha * 0.78;
  ctx.drawImage(ETHER.body, 0, 0);
  ctx.globalAlpha = s.alpha;
  ctx.drawImage(ETHER.rim, 0, 0);
  if (s.white > 0.01) {
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = s.alpha * s.white;
    ctx.drawImage(ETHER.white, 0, 0);
  }
  ctx.restore();
}
/* La trainee d'une epee qui file : un trait de lumiere derriere la pointe, et deux echos. */
function drawTrail(ctx, s, back, from) {
  if (!s || back <= 1) return;
  const d = dir(s.a), x0 = s.tip[0], y0 = s.tip[1];
  const len = Math.min(back, 260);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const g = ctx.createLinearGradient(x0, y0, x0 - d[0] * (len + LEN), y0 - d[1] * (len + LEN));
  g.addColorStop(0, "rgba(" + GOLD_HOT + ",0.55)");
  g.addColorStop(1, "rgba(" + GOLD + ",0)");
  ctx.strokeStyle = g;
  ctx.lineCap = "round";
  ctx.lineWidth = 14;
  ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x0 - d[0] * (len + LEN), y0 - d[1] * (len + LEN)); ctx.stroke();
  ctx.restore();
  for (const [k, al] of [[0.35, 0.3], [0.7, 0.14]]) {
    const q = mix(s.tip, from, k * cl(len / 160));
    drawEther(ctx, { tip: q, a: s.a, alpha: al * s.alpha });
  }
}

/* ---- La choregraphie. L'eventail valide, calcule pour chaque ennemi depuis son centre et ses pieds : la couche
   "repeat": "perTarget" n'invente rien, elle pose la meme salve au-dessus de chaque cible. Chaque epee i (0, 1, 2) :
   sa pose a l'instant rel, depuis le toucher. Nees au-dessus de la cible, pointes vers elle ; elles remontent un peu
   (l'elan), vibrent, puis s'abattent ensemble a travers elle. ---- */
function life(rel, i) {
  const born = ease.out(seg(rel, 0.08 + 0.03 * i, APPEAR - 0.08));
  const white = rel < 0.08 + 0.03 * i ? 0 : 1 - ease.out(seg(rel, 0.1 + 0.03 * i, 0.22));
  const gone = 1 - ease.in(seg(rel, PLANT, DISSOLVE));
  return { alpha: born * gone, white: white * born };
}
const SPREAD = 135, TILT = 14;       // l'eventail valide : l'ecart entre deux pointes (px), entre deux lames (degres)
const PATHS = ENEMIES.map((e) => [-1, 0, 1].map((k) => {
  const a = 90 + TILT * k;
  const hover = [e.center[0] + SPREAD * k, 226 + 20 * Math.abs(k)];
  const endY = e.feet[1] - (k === 0 ? 14 : 28);
  const d = dir(a), dist = (endY - hover[1]) / d[1];
  return { a, hover, end: add(hover, [d[0] * dist, d[1] * dist]) };
}));
function pose(rel, ti, i) {
  if (rel < 0.06 || rel > PLANT + DISSOLVE) return null;
  const p = PATHS[ti][i], l = life(rel, i);
  const settle = 1 - ease.out(seg(rel, 0, APPEAR));
  const pull = ease.out(seg(rel, APPEAR, LAUNCH - APPEAR));
  const shiver = rel > APPEAR && rel < LAUNCH ? Math.round(Math.sin(rel * 140 + i + 3 * ti) * 1.2) : 0;
  const ready = add(p.hover, [shiver, -16 * pull]);
  const base = { a: p.a, alpha: l.alpha, white: l.white, glow: pull, scale: lerp(0.92, 1, 1 - settle) };
  if (rel < LAUNCH) return { ...base, tip: add(ready, [0, -22 * settle]), from: ready, phase: "wait" };
  if (rel < IMPACT) {
    const u = ease.inCubic(seg(rel, LAUNCH, FLY));
    return { ...base, tip: mix(ready, p.end, u), from: ready, phase: "fly" };
  }
  const kick = 5 * (1 - ease.out(seg(rel, IMPACT, 0.12)));
  const d = dir(p.a);
  return { ...base, tip: add(p.end, [d[0] * kick, d[1] * kick]), from: p.end, phase: "plant", glow: 0 };
}

/* Les grains qui se rassemblent en epee, a sa naissance. */
function drawGather(ctx, rel, ti, i) {
  if (rel < 0 || rel > APPEAR) return;
  const s = pose(Math.max(rel, 0.061), ti, i);
  if (!s) return;
  const r = rng(40 + i + 10 * ti), d = dir(s.a);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 0; k < 16; k++) {
    const f = r(), ang = r() * Math.PI * 2, dist = 60 + r() * 90, delay = r() * 0.06, sz = r() < 0.35 ? 3 : 2;
    const goal = [s.tip[0] - d[0] * LEN * f, s.tip[1] - d[1] * LEN * f];
    const u = ease.in(seg(rel, delay, 0.18));
    if (u >= 1) continue;
    const q = mix(add(goal, [Math.cos(ang) * dist, Math.sin(ang) * dist]), goal, u);
    ctx.globalAlpha = Math.sin(Math.PI * cl(u * 1.1));
    ctx.fillStyle = k % 3 ? "rgb(" + GOLD + ")" : "rgb(" + GOLD_HOT + ")";
    ctx.fillRect(Math.round(q[0]), Math.round(q[1]), sz, sz);
  }
  ctx.restore();
}
/* L'impact : un eclat a chaque pointe, plus grand au centre, et un cercle d'or au sol sous la cible. */
function drawStrike(ctx, rel, s, i, e) {
  const u = rel - IMPACT;
  if (!s || u < 0 || u > 0.4) return;
  const big = i === 1;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, s.tip[0], s.tip[1], lerp(30, big ? 150 : 80, ease.out(cl(u / 0.25))), GOLD_HOT,
    (big ? 0.55 : 0.35) * (1 - ease.in(cl(u / 0.3))));
  if (big) {
    const k = ease.outCubic(cl(u / 0.4)), rx = lerp(30, 160, k), a = 1 - ease.in(cl(u / 0.4));
    ctx.strokeStyle = "rgba(" + GOLD + "," + 0.8 * a + ")";
    ctx.lineWidth = 4;
    ctx.beginPath(); ctx.ellipse(e.feet[0], e.feet[1] - 4, rx, rx * 0.22, 0, 0, Math.PI * 2); ctx.stroke();
  }
  ctx.restore();
}
/* Elles se defont en grains, qui volent jusqu'au Paladin : de toutes les epees, vers lui seul. */
function drawReturn(ctx, rel, targets, motes) {
  if (rel < PLANT || rel > ARMOR_AT + 0.1) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const ti of targets) {
    for (let i = 0; i < 3; i++) {
      const s = pose(PLANT, ti, i);
      if (!s) continue;
      const r = rng(90 + i + 10 * ti), d = dir(s.a);
      for (let k = 0; k < motes; k++) {
        const f = r(), born = PLANT + r() * DISSOLVE * 0.8, fly = ARMOR_AT - born - r() * 0.06;
        const u = seg(rel, born, fly);
        if (u <= 0 || u >= 1) continue;
        const p0 = [s.tip[0] - d[0] * LEN * f, s.tip[1] - d[1] * LEN * f];
        const p2 = add(HERO.chest, [(r() - 0.5) * 60, (r() - 0.5) * 80]);
        const p1 = [lerp(p0[0], p2[0], 0.3) + (r() - 0.5) * 120, Math.min(p0[1], p2[1]) - 60 - r() * 80];
        const v = ease.inOut(u);
        const q = mix(mix(p0, p1, v), mix(p1, p2, v), v);
        const a = 0.6 + 0.4 * Math.sin(Math.PI * u);
        glow(ctx, q[0], q[1], 9, GOLD, 0.35 * a);
        ctx.globalAlpha = a;
        ctx.fillStyle = k % 3 ? "rgb(" + GOLD + ")" : "rgb(" + GOLD_HOT + ")";
        const sz = k % 4 ? 3 : 4;
        ctx.fillRect(Math.round(q[0] - sz / 2), Math.round(q[1] - sz / 2), sz, sz);
        ctx.globalAlpha = 1;
      }
    }
  }
  ctx.restore();
}
/* Quand les grains l'atteignent : un leger eclat d'or sur le Paladin. */
function drawBlessing(ctx, rel) {
  const u = rel - ARMOR_AT;
  if (u < 0 || u > 0.4) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = 0.12 * (1 - ease.out(cl(u / 0.4)));
  ctx.drawImage(PALADIN_GOLD, HERO.left, HERO.top);
  glow(ctx, HERO.chest[0], HERO.chest[1], lerp(40, 120, ease.out(cl(u / 0.3))), GOLD_HOT, 0.3 * (1 - ease.in(cl(u / 0.3))));
  ctx.restore();
}
let PALADIN_GOLD = null;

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

/* Les cibles sous le doigt : le contour ambre de 2 px et son halo, dilate de 4 et flou de 5 (silhouette_fx.dart). Avec
   Rayonnement, la signature vise tous les ennemis : les trois s'allument quand le doigt touche le Kobold. */
const HALOS = [];
function buildHalo(e) {
  const img = IMG["sprites/" + e.sprite], m = 24, c = document.createElement("canvas");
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
const GOLDEN = [];                   // chaque ennemi dore, pour l'or de l'impact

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
function drawHudFlash(ctx, u) {
  if (u < 0 || u > 0.25) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.fillStyle = "rgba(160,230,255," + 0.6 * (1 - u / 0.25) + ")";
  ctx.fillRect(946, 539, 40, 22);
  ctx.restore();
}

function render(ctx, key, t) {
  const rel = t - ATTACK0;
  const targets = TARGETS[key];
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ENEMIES.forEach((e, i) => {
    const hit = targets.includes(i);
    if (hit && rel >= -0.28 && rel < 0) ctx.drawImage(HALOS[i].canvas, e.left - HALOS[i].m, e.top - HALOS[i].m);
    drawBody(ctx, IMG["sprites/" + e.sprite], e, hit ? hitFx(rel - IMPACT, i) : null);
    if (hit && rel >= IMPACT && rel < IMPACT + 0.3) {  // l'or de l'impact sur la cible
      ctx.save();
      ctx.globalCompositeOperation = "lighter";
      ctx.globalAlpha = 0.35 * (1 - ease.out(cl((rel - IMPACT) / 0.3)));
      ctx.drawImage(GOLDEN[i], e.left, e.top);
      ctx.restore();
    }
  });
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawBlessing(ctx, rel);
  ctx.drawImage(rel >= ARMOR_AT ? IMG.hero_hud_apres : IMG.hero_hud, 0, 0);
  for (const ti of targets) {
    for (let i = 0; i < 3; i++) {
      drawGather(ctx, rel, ti, i);
      const s = pose(rel, ti, i);
      if (s && s.phase === "fly") drawTrail(ctx, s, Math.hypot(s.tip[0] - s.from[0], s.tip[1] - s.from[1]), s.from);
      drawEther(ctx, s);
      drawStrike(ctx, rel, pose(IMPACT, ti, i), i, ENEMIES[ti]);
    }
  }
  drawReturn(ctx, rel, targets, MOTES[key]);
  ctx.drawImage(IMG.front, 0, 0);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, ENEMIES[TOUCHED].center, rel, 50);
  for (const ti of targets) {
    drawParticles(ctx, ENEMIES[ti].center, rel - IMPACT, 7 * ti);
    drawFloat(ctx, ENEMIES[ti].center, rel - IMPACT, "-6", "#F87171", 3 * ti, true);
  }
  drawHudFlash(ctx, rel - ARMOR_AT);
  drawFloat(ctx, PILE_TOP, rel - ARMOR_AT, "+4", ARMOR, 1, false);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(() => {
    buildEther();
    ENEMIES.forEach((e) => {
      HALOS.push(buildHalo(e));
      GOLDEN.push(tintedCopy(IMG["sprites/" + e.sprite], GOLD));
    });
    PALADIN_GOLD = tintedCopy(IMG["sprites/paladin"], GOLD);
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, appear: APPEAR, launch: LAUNCH, fly: FLY, impact: IMPACT, plant: PLANT,
  dissolve: DISSOLVE, armor: ARMOR_AT };
return { load, render, CYCLE, TIMES, ENEMIES };
})();
