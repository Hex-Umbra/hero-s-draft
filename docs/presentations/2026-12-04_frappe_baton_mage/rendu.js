/* Le moteur de la maquette de la Frappe du mage (2026-12-04) : la carte lachee sur l'ennemi brule de bas en haut, le
   baton du mage apparait a sa droite, sa flamme violette se charge, et un projectile de la meme couleur part du haut du
   baton et touche la cible dans un eclat arcanique. C'est la maquette de la Frappe du paladin
   (../2026-12-04_frappe_epee_paladin/) : la meme combustion, le meme impact a 1 s tout pile. Il compose une image de la scene de combat a l'instant t, pour une scene nommee :
   "propose" (la Frappe proposee), "actuel" (la Frappe d'aujourd'hui), "trois-propose" et "trois-actuel" (trois Frappes
   d'affilee). La page (index.html) et la table de montage de la video (video.html) le partagent. Les valeurs du jeu
   sont citees dans le pied de index.html ; le reste est propose. Une maquette. */
window.FrappeRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576], silhouette: [219, 270] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530], silhouette: [130, 180] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576], silhouette: [89, 120] },
];
const HERO = { left: 876, top: 606, center: [960, 775], feet: [960, 940] };

/* Le geste du joueur : la carte quitte la main, grossit a 1,25 fois sa taille en main (card_interaction_handler.dart)
   et se lache sur l'ennemi, un peu en bas a droite de son centre. */
const DRAG = 0.5, LIFT = 0.1, DROP = [30, 40], START = [905, 1012], CARD_W = 209, CARD_H = 291;

/* La Frappe proposee, en secondes depuis le lacher : les etapes de la Frappe du paladin, telles quelles. STEPS_V1 en
   garde les proportions de la premiere version, SLOW le facteur qui y met l'impact a 1 s tout pile (04/12). Le mage
   n'en garde que la combustion, l'apparition et l'effacement ; l'elan et le coup y deviennent la charge et le vol du
   projectile, CHARGE et FLIGHT, qui finit a IMPACT. */
const IMPACT = 1.0;
const STEPS_V1 = {
  burn: [0, 0.40],        // la carte brule de bas en haut, la ou elle a ete lachee
  appear: [0.22, 0.42],   // le baton apparait a droite du mage : un eclair blanc, puis ses couleurs
  wind: [0.42, 0.54],     // (le paladin : l'elan)
  swing: [0.54, 0.66],    // (le paladin : le coup)
  fade: [0.66, 0.88],     // il s'efface en poussiere violette
};
const SLOW = 1.55504;     // le facteur de la Frappe du paladin
const P = Object.fromEntries(Object.entries(STEPS_V1).map(([n, [a, b]]) => [n, [a * SLOW, b * SLOW]]));
P.charge = [0.62, 0.78];  // la flamme se charge : le baton se penche en arriere, une boule de lumiere y grossit
P.flight = [0.78, IMPACT];  // le tir : le baton pique vers la cible, le projectile part de la flamme et la touche
const GAP = 0.1;          // trois Frappes : le geste suivant part 0,1 s apres l'impact du precedent

/* Le baton (sprites/baton_mage.png, 48 x 232, la flamme en haut) tourne autour de la main, PIVOT. ORB : de la main au
   coeur de la flamme. STAFF_AT : ou flotte la main, en l'air au-dessus et a droite du mage, loin du baton qu'il tient
   deja. La trajectoire du projectile monte au-dessus de la ligne droite de ARC px, plus un cinquieme de sa longueur. */
const PIVOT = [24, 196], ORB = 166, STAFF_AT = [1130, 700], ARC = 50;

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const mix = (p, q, u) => [lerp(p[0], q[0], u), lerp(p[1], q[1], u)];
const add = (p, q) => [p[0] + q[0], p[1] + q[1]];
const seg = (t, a, d) => cl((t - a) / d);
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

const IMG = {};
const NAMES = ["back_3", "front", "hero_hud", "card", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/mage", "sprites/baton_mage"];

/* ---- Le baton : ou est la main, ou pointe le baton (0 = vers la droite, 90 = vers le bas, 270 = vers le haut). Il
   flotte a droite du mage, la flamme en haut ; pendant la charge il se penche en arriere, au tir il pique vers la
   cible, puis il se redresse. ---- */
const aim = (e) => [e.center[0], e.center[1] - 0.1 * e.silhouette[1]];  // la ou le projectile touche
function aimAngle(e) {  // la direction de la flamme, baton droit, vers la cible
  const f = [STAFF_AT[0], STAFF_AT[1] - ORB], t = aim(e);
  return (Math.atan2(t[1] - f[1], t[0] - f[0]) * 180 / Math.PI + 360) % 360;
}
function staffPose(rel, e) {
  const toward = aimAngle(e) - 270;
  const lean = 270 - 0.12 * toward, cast = 270 + 0.30 * toward;
  const born = ease.out(seg(rel, P.appear[0], P.appear[1] - P.appear[0]));
  const p = add(STAFF_AT, [0, 20 * (1 - born)]);  // il monte un peu en apparaissant
  const f0 = P.flight[0];
  if (rel < P.charge[0]) return { p, a: 270 };
  if (rel < f0 - 0.02) return { p, a: lerp(270, lean, ease.inOut(seg(rel, P.charge[0], f0 - 0.02 - P.charge[0]))) };
  if (rel < f0 + 0.06) return { p, a: lerp(lean, cast, ease.out(seg(rel, f0 - 0.02, 0.08))) };
  return { p, a: lerp(cast, 270, ease.inOut(seg(rel, f0 + 0.06, P.fade[0] - f0 - 0.06))) };
}
const at = (q, r) => [q.p[0] + Math.cos(q.a * Math.PI / 180) * r, q.p[1] + Math.sin(q.a * Math.PI / 180) * r];

/* Le projectile part de la flamme au debut du tir et touche la cible a la fin, sur un arc, un peu plus vite a
   l'arrivee qu'au depart. */
function projPos(rel, e) {
  const from = at(staffPose(P.flight[0], e), ORB), to = aim(e);
  const lift = ARC + 0.2 * Math.hypot(to[0] - from[0], to[1] - from[1]);
  const mid = [(from[0] + to[0]) / 2, (from[1] + to[1]) / 2 - lift];
  const s = seg(rel, P.flight[0], P.flight[1] - P.flight[0]), u = 0.55 * s + 0.45 * s * s;
  return [lerp(lerp(from[0], mid[0], u), lerp(mid[0], to[0], u), u), lerp(lerp(from[1], mid[1], u), lerp(mid[1], to[1], u), u)];
}

/* L'impact tombe quand le projectile arrive sur la cible. Il est a IMPACT par construction ; impactOf le verifie. */
function impactOf(e) {
  const to = aim(e);
  for (let rel = P.flight[0]; rel <= P.fade[1]; rel += 0.00001) {
    const q = projPos(rel, e);
    if (Math.hypot(q[0] - to[0], q[1] - to[1]) < 0.01) return rel;
  }
  return P.fade[1];
}
const IMPACT_NOW = 0.30;  // aujourd'hui : 0,1 s de recul, 0,15 s de vol, 0,05 s pour retrecir (card_animator.dart)

/* ---- Les scenes : qui joue quoi, quand. ---- */
function sequence(kind, targets) {
  const plays = [];
  let release = 0.3 + DRAG;
  for (const i of targets) {
    const hit = kind === "propose" ? IMPACT : IMPACT_NOW;
    plays.push({ e: i, kind, release, ti: release + hit });
    release += hit + GAP + DRAG;
  }
  return plays;
}
const SC = {
  propose: { plays: sequence("propose", [1]) },
  actuel: { plays: sequence("actuel", [1]) },
  "trois-propose": { plays: sequence("propose", [0, 1, 2]) },
  "trois-actuel": { plays: sequence("actuel", [0, 1, 2]) },
};
const CYCLE = 3.2;
const CYCLE_TROIS = Math.ceil((SC["trois-propose"].plays[2].ti + 1.4) * 10) / 10;
const TIMES = {
  impactPropose: SC.propose.plays[0].ti - SC.propose.plays[0].release,
  impactActuel: IMPACT_NOW,
  release: SC.propose.plays[0].release,
  troisPropose: SC["trois-propose"].plays.map((p) => p.ti),
  troisActuel: SC["trois-actuel"].plays.map((p) => p.ti),
  steps: { burn: P.burn, appear: P.appear, charge: P.charge, flight: P.flight, fade: P.fade },
  slow: SLOW,
  check: impactOf(ENEMIES[0]),
};

/* ---- Le glisser de la carte. ---- */
function dragPos(t, p) {
  const e = ENEMIES[p.e], d = add(e.center, DROP);
  const ctrl = [(START[0] + d[0]) / 2 + 160, (START[1] + d[1]) / 2 + 40];
  const u = ease.inOut(seg(t, p.release - DRAG, DRAG));
  const a = mix(START, ctrl, u), b = mix(ctrl, d, u);
  return mix(a, b, u);
}
function cardInHand(t, p) {
  if (t < p.release - DRAG || t >= p.release) return null;
  const q = dragPos(t, p);
  const q0 = dragPos(t - 1 / 120, p), q1 = dragPos(t + 1 / 120, p);
  const perFrame = (q1[0] - q0[0]) * 60 / 60;  // le deplacement d'une image a 60 i/s
  const tilt = Math.max(-0.4, Math.min(0.4, perFrame * 0.08)) * 0.6 * (1 - seg(t, p.release - 0.15, 0.15));
  const s = lerp(0.5, 1.25, ease.out(seg(t, p.release - DRAG, LIFT)));
  return { x: q[0], y: q[1], s, angle: tilt };
}

/* ---- La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. ---- */
function hitFx(t, ti, seed) {
  const u = t - ti;
  if (u < 0) return null;
  const r = rng(seed + 11);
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
  const src = fx.a > 0.01 ? tinted(img, "255,82,82", fx.a) : img;
  ctx.drawImage(src, x, y, img.width * k, img.height * k);
}

/* La cible sous la carte : le contour ambre de 2 px et son halo, dilate de 4 et flou de 5 (silhouette_fx.dart). */
const HALO = {};
function haloOf(img) {
  if (HALO[img.src]) return HALO[img.src];
  const m = 24, c = document.createElement("canvas");
  c.width = img.width + 2 * m; c.height = img.height + 2 * m;
  const x = c.getContext("2d");
  const amber = tinted(img, "255,193,7", 1);
  const stamp = document.createElement("canvas");
  stamp.width = c.width; stamp.height = c.height;
  const sx = stamp.getContext("2d");
  for (let k = 0; k < 16; k++) {
    const a = k * Math.PI / 8;
    sx.drawImage(amber, m + Math.cos(a) * 4, m + Math.sin(a) * 4);
  }
  x.globalAlpha = 150 / 255;
  x.filter = "blur(5px)";
  x.drawImage(stamp, 0, 0);
  x.filter = "none";
  x.globalAlpha = 1;
  for (let k = 0; k < 8; k++) {
    const a = k * Math.PI / 4;
    x.drawImage(amber, m + Math.round(Math.cos(a) * 2), m + Math.round(Math.sin(a) * 2));
  }
  HALO[img.src] = { canvas: c, m };
  return HALO[img.src];
}

/* ---- La carte qui brule : une grille de 3 px, un front irregulier qui monte, un liseré de braises. ---- */
const CELL = 3;
const BURN = document.createElement("canvas");
BURN.width = CARD_W; BURN.height = CARD_H;
const BX = BURN.getContext("2d", { willReadFrequently: true });
let BASE = null, THR = null;
function burnSetup() {
  BX.clearRect(0, 0, CARD_W, CARD_H);
  BX.imageSmoothingQuality = "high";
  BX.drawImage(IMG.card, 0, 0, CARD_W, CARD_H);
  BASE = BX.getImageData(0, 0, CARD_W, CARD_H);
  const cols = Math.ceil(CARD_W / CELL), rows = Math.ceil(CARD_H / CELL), r = rng(7);
  THR = [];
  for (let cy = 0; cy < rows; cy++) {
    const row = [];
    for (let cx = 0; cx < cols; cx++) {
      const wave = 0.5 * Math.sin(cx * 0.37 + 1.3) + 0.3 * Math.sin(cx * 0.93 + 0.4) + 0.2 * Math.sin(cx * 2.1);
      row.push(1 - (cy + 0.5) / rows + 0.10 * wave + 0.05 * (r() - 0.5));
    }
    THR.push(row);
  }
}
const EMBER = [[255, 240, 160], [255, 176, 64], [217, 71, 31], [74, 28, 18]];
const burnProgress = (rel) => lerp(-0.16, 1.2, seg(rel, P.burn[0], P.burn[1] - P.burn[0]));
function drawBurning(ctx, x, y, rel) {
  const p = burnProgress(rel);
  const out = BX.createImageData(CARD_W, CARD_H), o = out.data, b = BASE.data;
  for (let py = 0; py < CARD_H; py++) {
    const row = THR[Math.floor(py / CELL)];
    for (let px = 0; px < CARD_W; px++) {
      const i = (py * CARD_W + px) * 4;
      if (b[i + 3] === 0) continue;
      const d = row[Math.floor(px / CELL)] - p;
      if (d < 0) continue;
      let c;
      if (d < 0.025) c = EMBER[0];
      else if (d < 0.05) c = EMBER[1];
      else if (d < 0.08) c = EMBER[2];
      else if (d < 0.11) c = EMBER[3];
      if (c) { o[i] = c[0]; o[i + 1] = c[1]; o[i + 2] = c[2]; o[i + 3] = 255; continue; }
      const k = d < 0.24 ? (1 - (d - 0.11) / 0.13) * 0.7 : 0;
      o[i] = lerp(b[i], 84, k); o[i + 1] = lerp(b[i + 1], 40, k); o[i + 2] = lerp(b[i + 2], 18, k); o[i + 3] = b[i + 3];
    }
  }
  BX.putImageData(out, 0, 0);
  const left = Math.round(x - CARD_W / 2), top = Math.round(y - CARD_H / 2);
  const u = seg(rel, P.burn[0], P.burn[1] - P.burn[0]);
  const frontY = top + CARD_H * (1 - cl(p));
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const g = ctx.createRadialGradient(x, frontY, 0, x, frontY, 170);
  g.addColorStop(0, "rgba(255,150,60," + (0.32 * Math.sin(Math.PI * u)) + ")");
  g.addColorStop(1, "rgba(255,150,60,0)");
  ctx.fillStyle = g;
  ctx.fillRect(x - 170, frontY - 170, 340, 340);
  ctx.restore();
  ctx.drawImage(BURN, left, top);
}

/* Les braises : elles partent du front, montent, ralentissent et passent du jaune au rouge sombre. */
function drawEmbers(ctx, x, y, rel, seed) {
  const r = rng(seed + 31), n = 46, left = x - CARD_W / 2, top = y - CARD_H / 2;
  for (let k = 0; k < n; k++) {
    const born = (0.02 + 0.40 * k / n + r() * 0.03) * SLOW, life = (0.35 + r() * 0.45) * SLOW;
    const ex = left + 6 + r() * (CARD_W - 12), vy = (70 + r() * 110) / SLOW, vx = (r() - 0.5) * 40 / SLOW, big = r() < 0.35, ph = r() * 6;
    const age = rel - born;
    if (age < 0 || age > life) continue;
    const ey0 = top + CARD_H * (1 - cl(burnProgress(born)));
    const a = age / life;
    const px = ex + vx * age + Math.sin(ph + age * 9 / SLOW) * 4;
    const py = ey0 - vy * (age - 0.5 * age * age / life);
    const c = a < 0.3 ? EMBER[0] : a < 0.6 ? EMBER[1] : a < 0.85 ? EMBER[2] : EMBER[3];
    const size = big ? 3 : 2;
    ctx.fillStyle = "rgb(" + c.join(",") + ")";
    ctx.fillRect(Math.round(px), Math.round(py), size, size);
  }
}

/* ---- Le baton, sa charge et le projectile. ---- */
function drawMage(ctx, p, t) {
  const rel = t - p.release, e = ENEMIES[p.e];
  if (rel < P.appear[0]) return;
  if (rel < P.fade[1]) drawStaff(ctx, p, rel, e);
  drawProjectile(ctx, rel, e, p.e);
  drawBurst(ctx, aim(e), rel - IMPACT, p.e);
}

function drawStaff(ctx, p, rel, e) {
  const pose = staffPose(rel, e);
  const img = IMG["sprites/baton_mage"];
  const born = seg(rel, P.appear[0], P.appear[1] - P.appear[0]);
  const scale = lerp(0.8, 1, ease.out(born));
  const alpha = cl((rel - P.appear[0]) / (0.1 * SLOW)) * (rel < P.fade[0] ? 1 : 1 - seg(rel, P.fade[0], 0.16 * SLOW));
  const white = rel < P.appear[0] + 0.06 * SLOW ? 1 : 1 - seg(rel, P.appear[0] + 0.06 * SLOW, 0.2 * SLOW);
  const orb = at(pose, ORB);
  const charge = rel < P.flight[0] ? ease.in(seg(rel, P.charge[0], P.flight[0] - P.charge[0])) : 0;
  const flicker = 0.85 + 0.15 * Math.sin(rel * 31) * Math.sin(rel * 17 + 1);
  const glow = (rel < P.appear[1] ? 0.30 * Math.sin(Math.PI * cl(born * 0.9 + 0.1)) + 0.22 * born
    : rel < P.fade[0] ? 0.26 : 0.26 * (1 - seg(rel, P.fade[0], 0.2 * SLOW))) * flicker + 0.35 * charge;
  const radius = 75 + 35 * charge;
  if (glow > 0.01) {  // la lueur violette de la flamme, qui enfle pendant la charge
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    const g = ctx.createRadialGradient(orb[0], orb[1], 0, orb[0], orb[1], radius);
    g.addColorStop(0, "rgba(170,90,255," + Math.min(0.8, glow) + ")");
    g.addColorStop(1, "rgba(170,90,255,0)");
    ctx.fillStyle = g;
    ctx.fillRect(orb[0] - radius, orb[1] - radius, 2 * radius, 2 * radius);
    ctx.restore();
  }
  if (alpha > 0.01) {
    ctx.save();
    ctx.globalAlpha = alpha;
    ctx.imageSmoothingEnabled = false;
    ctx.translate(pose.p[0], pose.p[1]);
    ctx.rotate((pose.a + 90) * Math.PI / 180);
    ctx.scale(scale, scale);
    ctx.drawImage(white > 0.01 ? tinted(img, "255,252,240", white) : img, -PIVOT[0], -PIVOT[1]);
    ctx.restore();
  }
  if (rel >= P.charge[0] && rel < P.flight[0]) {  // la charge : des eclats aspires par la flamme, une boule qui grossit
    const r = rng(p.e + 151);
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    for (let k = 0; k < 14; k++) {
      const th = r() * 2 * Math.PI, ph = r();
      const v = ((rel - P.charge[0]) * 3.2 + ph) % 1;
      const d = 75 * (1 - ease.in(v));
      ctx.fillStyle = "rgba(214,180,255," + (0.3 + 0.7 * v) + ")";
      ctx.fillRect(Math.round(orb[0] + Math.cos(th + v) * d), Math.round(orb[1] + Math.sin(th + v) * d), 2, 2);
    }
    ctx.restore();
    drawOrb(ctx, orb, 3 + 9 * charge, 0.6 + 0.4 * charge);
  }
  if (rel >= P.fade[0]) {  // la poussiere violette, le long du baton
    const r = rng(p.e + 71), u = seg(rel, P.fade[0], P.fade[1] - P.fade[0]);
    for (let k = 0; k < 16; k++) {
      const q = at(pose, ORB * (0.15 + r() * 0.95)), rise = 20 + r() * 40, drift = (r() - 0.5) * 16;
      ctx.fillStyle = "rgba(214,180,255," + (1 - u) + ")";
      ctx.fillRect(Math.round(q[0] + drift * u), Math.round(q[1] - rise * ease.out(u)), 2, 2);
    }
  }
}

/* Une boule de lumiere violette, au coeur blanc. */
function drawOrb(ctx, o, r, a) {
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const g = ctx.createRadialGradient(o[0], o[1], 0, o[0], o[1], r * 4);
  g.addColorStop(0, "rgba(190,120,255," + 0.7 * a + ")");
  g.addColorStop(1, "rgba(170,90,255,0)");
  ctx.fillStyle = g;
  ctx.fillRect(o[0] - r * 4, o[1] - r * 4, r * 8, r * 8);
  ctx.restore();
  ctx.fillStyle = "rgba(150,73,219," + a + ")";
  ctx.beginPath(); ctx.arc(o[0], o[1], r, 0, 2 * Math.PI); ctx.fill();
  ctx.fillStyle = "rgba(225,196,255," + a + ")";
  ctx.beginPath(); ctx.arc(o[0], o[1], r * 0.65, 0, 2 * Math.PI); ctx.fill();
  ctx.fillStyle = "rgba(255,255,255," + a + ")";
  ctx.beginPath(); ctx.arc(o[0], o[1], r * 0.32, 0, 2 * Math.PI); ctx.fill();
}

/* Le projectile : la boule, une queue de 12 echos qui pâlissent, et des etincelles qu'il seme et qui retombent. */
function drawProjectile(ctx, rel, e, seed) {
  const [f0, f1] = P.flight;
  if (rel < f0 || rel > f1 + 0.3) return;
  const r = rng(seed + 307);
  for (let k = 0; k < 20; k++) {  // les etincelles semees
    const b = f0 + (k + r()) / 20 * (f1 - f0), age = rel - b, life = 0.18 + r() * 0.12;
    const vx = (r() - 0.5) * 60, vy = 20 + r() * 50;
    if (age < 0 || age > life) continue;
    const o = projPos(b, e), a = 1 - age / life;
    ctx.fillStyle = "rgba(" + (a > 0.5 ? "214,180,255" : "150,73,219") + "," + a + ")";
    ctx.fillRect(Math.round(o[0] + vx * age), Math.round(o[1] + vy * age), 2, 2);
  }
  if (rel > f1) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 12; k >= 1; k--) {  // la queue
    const q = projPos(Math.max(f0, rel - k * 0.01), e), w = 1 - k / 13;
    ctx.fillStyle = "rgba(170,90,255," + 0.45 * w + ")";
    ctx.beginPath(); ctx.arc(q[0], q[1], 9 * w + 1, 0, 2 * Math.PI); ctx.fill();
  }
  ctx.restore();
  drawOrb(ctx, projPos(rel, e), 10, 1);
}

/* L'eclat arcanique, la ou la flamme touche : un eclair, un anneau qui s'ouvre, des etincelles qui s'ecartent. */
function drawBurst(ctx, o, u, seed) {
  if (u < 0 || u >= 0.5) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const flash = 1 - cl(u / 0.18);
  if (flash > 0) {
    const g = ctx.createRadialGradient(o[0], o[1], 0, o[0], o[1], 90);
    g.addColorStop(0, "rgba(240,220,255," + 0.75 * flash + ")");
    g.addColorStop(0.4, "rgba(170,90,255," + 0.45 * flash + ")");
    g.addColorStop(1, "rgba(170,90,255,0)");
    ctx.fillStyle = g;
    ctx.fillRect(o[0] - 90, o[1] - 90, 180, 180);
  }
  const k = cl(u / 0.32);
  if (k < 1) {
    ctx.strokeStyle = "rgba(203,163,233," + (1 - k) + ")";
    ctx.lineWidth = 7 * (1 - k) + 1;
    ctx.beginPath();
    ctx.arc(o[0], o[1], lerp(12, 95, ease.outCubic(k)), 0, 2 * Math.PI);
    ctx.stroke();
  }
  const r = rng(seed + 211), s = ease.outCubic(cl(u / 0.5));
  for (let i = 0; i < 16; i++) {
    const ang = r() * 2 * Math.PI, dist = 30 + r() * 70, big = r() < 0.4;
    const c = u < 0.2 ? "225,196,255" : "150,73,219";
    ctx.fillStyle = "rgba(" + c + "," + (1 - cl(u / 0.5)) + ")";
    ctx.fillRect(Math.round(o[0] + Math.cos(ang) * dist * s), Math.round(o[1] + Math.sin(ang) * dist * s), big ? 3 : 2, big ? 3 : 2);
  }
  ctx.restore();
}

/* ---- Aujourd'hui : la carte recule de 40 px, file au centre de la cible, retrecit ; l'entaille rouge. ---- */
function cardNow(t, p) {
  const rel = t - p.release, e = ENEMIES[p.e];
  if (rel < 0 || rel >= IMPACT_NOW) return null;
  const d = add(e.center, DROP);
  const len = Math.hypot(DROP[0], DROP[1]);
  const back = [d[0] + DROP[0] / len * 40, d[1] + DROP[1] / len * 40];
  if (rel < 0.1) { const q = mix(d, back, ease.out(rel / 0.1)); return { x: q[0], y: q[1], s: 1.25, angle: 0 }; }
  if (rel < 0.25) { const q = mix(back, e.center, ease.in((rel - 0.1) / 0.15)); return { x: q[0], y: q[1], s: 1.25, angle: 0 }; }
  return { x: e.center[0], y: e.center[1], s: 1.25 * (1 - (rel - 0.25) / 0.05), angle: 0 };
}
function line(ctx, x0, y0, x1, y1, color, width) {
  ctx.strokeStyle = color; ctx.lineWidth = width; ctx.lineCap = "round";
  ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
}
function drawSlashNow(ctx, e, u) {  // SlashEffect, 0,3 s, a 1,5 fois la silhouette
  if (u < 0 || u >= 0.3) return;
  let sx, sy, op;
  if (u < 0.1) { sx = 1.2 * ease.out(u / 0.1); sy = 1; op = cl(u / 0.05); }
  else { const v = (u - 0.1) / 0.2; sx = lerp(1.2, 1.5, ease.in(v)); sy = lerp(1, 0, ease.in(v)); op = 1 - v; }
  if (sx <= 0 || sy <= 0) return;
  const w = e.silhouette[0] * 1.5, h = e.silhouette[1] * 1.5, c = e.center;
  ctx.save();
  ctx.translate(c[0], c[1]); ctx.scale(sx, sy);
  ctx.filter = "blur(8px)";
  line(ctx, -w / 2, -h / 2, w / 2, h / 2, "rgba(255,82,82," + (op * 100 / 255) + ")", 20);
  ctx.filter = "none";
  line(ctx, -w / 2, -h / 2, w / 2, h / 2, "rgba(255,82,82," + op + ")", 8);
  line(ctx, -0.4 * w, -0.4 * h, 0.4 * w, 0.4 * h, "rgba(255,255,255," + (op * 200 / 255) + ")", 2.4);
  ctx.restore();
}

/* ---- Les suites d'un coup, communes aux deux : particules (spawnDamageParticles) et nombre flottant. ---- */
function drawParticles(ctx, e, u, seed) {
  if (u < 0 || u >= 0.6) return;
  const r = rng(seed + 101), k = ease.outCubic(u / 0.6);
  ctx.fillStyle = "rgba(248,113,113,.95)";
  for (let i = 0; i < 15; i++) {
    const ang = r() * 2 * Math.PI, dist = 40 + r() * 60, rad = 1.5 + r() * 2;
    ctx.beginPath();
    ctx.arc(e.center[0] + Math.cos(ang) * dist * k, e.center[1] + Math.sin(ang) * dist * k, rad, 0, 2 * Math.PI);
    ctx.fill();
  }
}
function drawFloat(ctx, e, u, dmg, seed) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(seed + 501);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = 60 + r() * 40;
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(e.center[0] + dx * k, e.center[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold 26px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText("-" + dmg, 2, 2);
  ctx.strokeText("-" + dmg, 0, 0);
  ctx.fillStyle = "#F87171";
  ctx.fillText("-" + dmg, 0, 0);
  ctx.restore();
}

function drawCard(ctx, c) {
  const im = IMG.card;
  ctx.save();
  ctx.translate(c.x, c.y); ctx.rotate(c.angle);
  ctx.drawImage(im, -im.width * c.s / 2, -im.height * c.s / 2, im.width * c.s, im.height * c.s);
  ctx.restore();
}

function render(ctx, key, t) {
  const plays = SC[key].plays;
  ctx.drawImage(IMG.back_3, 0, 0);
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    const play = plays.find((p) => p.e === i);
    if (play && t >= play.release - 0.22 && t < play.release) {
      const h = haloOf(img);
      ctx.drawImage(h.canvas, e.left - h.m, e.top - h.m);
    }
    drawBody(ctx, img, e, play ? hitFx(t, play.ti, i) : null);
  });
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top);
  ctx.drawImage(IMG.hero_hud, 0, 0);
  for (const p of plays) {
    if (p.kind === "propose") drawMage(ctx, p, t);
    else drawSlashNow(ctx, ENEMIES[p.e], t - p.ti);
  }
  ctx.drawImage(IMG.front, 0, 0);
  for (const p of plays) {
    const held = cardInHand(t, p);
    if (held) { drawCard(ctx, held); continue; }
    const rel = t - p.release;
    if (p.kind === "actuel") { const c = cardNow(t, p); if (c && c.s > 0) drawCard(ctx, c); continue; }
    const d = add(ENEMIES[p.e].center, DROP);
    if (rel >= 0 && rel < P.burn[1]) drawBurning(ctx, d[0], d[1], rel);
    if (rel >= 0 && rel < 1.2 * SLOW) drawEmbers(ctx, d[0], d[1], rel, p.e);
  }
  for (const p of plays) {
    drawParticles(ctx, ENEMIES[p.e], t - p.ti, p.e);
    drawFloat(ctx, ENEMIES[p.e], t - p.ti, 6, p.e);
  }
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(burnSetup);
}

return { load, render, CYCLE, CYCLE_TROIS, TIMES };
})();
