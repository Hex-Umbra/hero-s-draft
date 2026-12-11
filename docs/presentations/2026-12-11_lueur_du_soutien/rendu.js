/* Le moteur de la maquette de la lueur du soutien (B245, 2026-12-11, version 4 apres les corrections du proprietaire).
   Tant que le Chaman orc annonce un soutien, une lueur couve : rouge dans sa main pour un soin, violette sur son baton
   pour un renfort. A son tour, le soin : la lueur vole et frappe le corps de l'allie vise. Le renfort : son baton,
   en violet, monte droit puis retombe : son pied frappe le sol, sans bouger de cote ; l'onde court jusqu'a lui ; il pulse en
   grandissant, s'arrete, reprend sa taille, des fleches montant de ses pieds a sa tete. Scenes : "attente", "attente_renfort",
   "soin" (l'Ogre blesse, +113 PV), "renfort" (l'Elementaire de feu, Puissance +19), "sans" (le soin, avec ce que le jeu a
   aujourd'hui pour une intention qui n'est pas un coup : une icone qui monte). La page (index.html) et la table de montage
   de la video (video.html) le partagent. Une maquette, pas le jeu. */
window.LueurRendu = (() => {
const A0 = 1.0;               // le tour du Chaman commence
const CHARGE = 0.32;          // la paume se charge
const FLIGHT = 0.34;          // la lueur vole
const HIT = A0 + CHARGE + FLIGHT;
const TODAY = A0 + 0.2;       // aujourd'hui, le jeu resout l'intention 0,2 s apres l'icone
const WIND = 0.36;            // le renfort : le baton s'allume et monte
const SLAM = 0.12;            // il retombe, son pied frappe le sol
const STRIKE = A0 + WIND + SLAM;
const PULSE = STRIKE + 0.16;  // l'onde a couru jusqu'a l'allie
const BEATS = 4, BEAT_S = 0.11, STOP = 0.12, BACK = 0.22;   // quatre battements, l'arret, le retour a sa taille
const PEAK = PULSE + BEATS * BEAT_S;                        // l'arret : la Puissance est donnee ici
const REST = PEAK + STOP + BACK;
const GROW = 1.17;            // sa taille a l'arret
const BEAT = 1.2;             // le battement commun de la paume et de la marque
const CYCLES = { attente: 2 * BEAT, attente_renfort: 2 * BEAT, soin: 3.6, renfort: 4.2, sans: 3.6 };
const TIMES = { WIND, SLAM, STRIKE, PULSE, PEAK, REST, A0, CHARGE, FLIGHT, HIT, BEAT, TODAY };
const THEME = {
  soin: { rgb: "255,36,36", rune: "255,64,129", tones: ["#ffffff", "#ffd0c4", "#ff6a5c", "#ee1f2a", "#8f0c1c"], mark: "sprites/marque_soin" },
  renfort: { rgb: "190,70,255", rune: "224,64,251", tones: ["#ffffff", "#ecd0ff", "#cf8bff", "#a53df0", "#5c1a9c"], mark: "sprites/marque_renfort" },
};
const FOES = {
  ogre: { x: 263, y: 295, feet: [395, 629], crown: [395, 299], pile: [307, 152], bar: [307, 213, 176, 26], mark: [503, 226], heart: [395, 431] },
  chaman: { x: 640, y: 208, feet: [751, 542], crown: [751, 212], pile: [663, 65], palm: [842, 317], staff: [674, 221] },
  feu: { x: 1066, y: 208, feet: [1169, 542], crown: [1169, 212], pile: [1081, 65], bar: [1081, 126, 176, 26], mark: [1277, 139], heart: [1169, 344] },
};
/* Le trajet : il quitte la paume vers le haut, passe sous les barres de vie, arrive au corps de l'allie. */
const PATHS = {
  soin: [FOES.chaman.palm, [835, 130], [520, 150], FOES.ogre.heart],
};

const cl = (x) => Math.max(0, Math.min(1, x));
const seg = (t, a, d) => cl((t - a) / d);
const lerp = (a, b, u) => a + (b - a) * u;
const easeOut = (u) => 1 - (1 - u) ** 2;
const easeIn = (u) => u * u;
function hash(i, j) {
  let h = Math.imul(i, 374761393) + Math.imul(j, 668265263);
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
}
function bez(P, u) {
  const v = 1 - u, a = v * v * v, b = 3 * v * v * u, c = 3 * v * u * u, d = u * u * u;
  return [0, 1].map((i) => a * P[0][i] + b * P[1][i] + c * P[2][i] + d * P[3][i]);
}

const IMG = {}, EYES = [], TINT = {};
const NAMES = ["decor", "avant", ...["ogre", "chaman", "feu"].flatMap((n) => [n, n + "_ombre", n + "_pile"]),
  "ogre_pile_soigne", "ogre_pile_sain", "chaman_pile_renfort", "feu_pile_renfort", "marque_soin", "marque_renfort", "baton_halo", "baton_corps", "baton_lisere", "baton_blanc", "baton", "baton_main", "chaman_sans_baton"]
  .map((n) => (n === "decor" || n === "avant" ? n : "sprites/" + n));
function load() {
  return Promise.all(NAMES.map((n) => new Promise((ok, ko) => {
    const im = new Image(); im.onload = () => { IMG[n] = im; ok(); }; im.onerror = ko; im.src = n + ".png";
  }))).then(() => {                        // les pixels noirs des deux orbites
    const c = document.createElement("canvas"); c.width = 60; c.height = 60;
    for (const n of ["ogre", "feu"]) {      // la silhouette violette de l'allie qui pulse
      const im = IMG["sprites/" + n], k = document.createElement("canvas"); k.width = im.width; k.height = im.height;
      const kx = k.getContext("2d"); kx.drawImage(im, 0, 0); kx.globalCompositeOperation = "source-in"; kx.fillStyle = "#b44bff"; kx.fillRect(0, 0, k.width, k.height);
      TINT[n] = k;
    }
    const x = c.getContext("2d"); x.drawImage(IMG["sprites/chaman"], 0, 0);
    for (const [x0, y0, x1, y1] of [[21, 46, 27, 55], [45, 44, 50, 53]]) for (let j = y0; j < y1; j++) for (let i = x0; i < x1; i++) {
      const d = x.getImageData(i, j, 1, 1).data;
      if (d[3] > 200 && d[0] < 60) EYES.push([i, j]);
    }
  });
}
function glow(ctx, x, y, r, rgb, a) {
  if (a <= 0 || r <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + rgb + "," + Math.min(1, a) + ")"); g.addColorStop(0.45, "rgba(" + rgb + "," + Math.min(1, a) * 0.42 + ")"); g.addColorStop(1, "rgba(" + rgb + ",0)");
  ctx.fillStyle = g; ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}
/* Un disque de pixels, en anneaux de couleur franche du bord au coeur, sur la grille du sprite. */
function disc(ctx, x, y, r, tones) {
  x = Math.round(x); y = Math.round(y);
  for (let dy = -Math.ceil(r); dy <= r; dy++) for (let dx = -Math.ceil(r); dx <= r; dx++) {
    const d = Math.hypot(dx, dy);
    if (d > r) continue;
    const k = d / r;
    ctx.fillStyle = k < 0.45 ? tones[0] : k < 0.68 ? tones[1] : k < 0.87 ? tones[2] : tones[3];
    ctx.fillRect(x + dx, y + dy, 1, 1);
  }
}
function ring(ctx, x, y, r, w, color, a) {
  if (a <= 0) return;
  ctx.globalAlpha = a; ctx.strokeStyle = color; ctx.lineWidth = w;
  ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.stroke(); ctx.globalAlpha = 1;
}
const SHAPES = {
  soin: ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"],
  renfort: ["0001000", "0011100", "0111110", "1111111", "0011100", "0011100", "0011100"],
};
function shape(ctx, kind, x, y, s, color, a) {
  if (a <= 0) return;
  ctx.globalAlpha = a;
  for (const [o, col] of [[1, "rgba(20,6,16,.75)"], [0, color]]) {
    ctx.fillStyle = col;
    SHAPES[kind].forEach((row, j) => { for (let i = 0; i < 7; i++) if (row[i] === "1") ctx.fillRect(Math.round(x - 3.5 * s + i * s) - o, Math.round(y + j * s) - o, s + 2 * o, s + 2 * o); });
  }
  ctx.globalAlpha = 1;
}
function floating(ctx, u, str, x, y, color, size) {
  if (u < 0 || u > 1) return;
  ctx.save();
  ctx.globalAlpha = 1 - seg(u, 0.55, 0.45);
  ctx.font = "700 " + size + "px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.shadowColor = "rgba(0,0,0,.9)"; ctx.shadowBlur = 4; ctx.shadowOffsetX = 2; ctx.shadowOffsetY = 2;
  ctx.fillStyle = color; ctx.fillText(str, x, y - 56 * easeOut(u)); ctx.restore();
}

/* L'etat du soutien a l'instant t. */
function state(key, t) {
  const kind = key === "renfort" || key === "attente_renfort" ? "renfort" : "soin", glowing = key !== "sans", idle = key.startsWith("attente");
  const beat = 0.5 - 0.5 * Math.cos(t / BEAT * 2 * Math.PI);
  const might = kind === "renfort", at = might ? PEAK : glowing ? HIT : TODAY, fire = A0 + (might ? WIND : CHARGE);
  const live = !idle && glowing;
  return { kind, might, theme: THEME[kind], target: might ? "feu" : "ogre", glowing, idle, beat, at, fire,
    charge: live ? seg(t, A0, might ? WIND : CHARGE) : 0, flying: live && !might && t >= fire && t < HIT,
    u: live && !might ? seg(t, fire, FLIGHT) : 0, done: !idle && t >= at, marked: idle || t < (might ? PULSE : at) };
}

/* L'allie renforce : quatre battements de plus en plus hauts, l'arret, le retour a sa taille. */
function pulse(t) {
  const u = t - PULSE, top = (i) => 1 + (GROW - 1) * (i + 1) / BEATS, low = (i) => i <= 0 ? 1 : 1 + (GROW - 1) * (i - 0.45) / BEATS;
  if (u < 0 || t > REST) return 1;
  if (t < PEAK) {
    const i = Math.min(BEATS - 1, Math.floor(u / BEAT_S)), v = u / BEAT_S - i;
    if (i === BEATS - 1) return lerp(low(i), GROW, easeOut(v));
    return v < 0.55 ? lerp(low(i), top(i), easeOut(v / 0.55)) : lerp(top(i), low(i + 1), (v - 0.55) / 0.45);
  }
  if (t < PEAK + STOP) return GROW + 0.006 * Math.sin(t * 160);
  const v = seg(t, PEAK + STOP, BACK);
  return lerp(GROW, 1, v * v * (3 - 2 * v));
}

/* ---- Le baton spectral : il monte a la verticale, retombe, et son pied frappe le sol. ---- */
const FOOT = [702, 529], BM = 18, LOCAL = [62, 321], RISE = 62, DIG = 5;
const IMPACT = [FOOT[0], FOOT[1] + 5];
function staffPose(t) {
  const x = t - A0;
  if (x < 0 || t > STRIKE + 0.75) return null;
  if (x < WIND) { const u = 1 - (1 - x / WIND) ** 3; return { lift: -RISE * u, a: u, white: 0.5 * Math.max(0, 1 - x / 0.2) }; }
  if (x < WIND + SLAM) { const e = ((x - WIND) / SLAM) ** 2.2; return { lift: lerp(-RISE, DIG, e), a: 1, white: 0.35 }; }
  const u = t - STRIKE;
  return { lift: DIG * (1 - seg(u, 0.3, 0.2)) - 9 * Math.sin(Math.PI * seg(u, 0.03, 0.14)), a: 1 - seg(u, 0.3, 0.42), white: Math.max(0, 1 - u / 0.2) };
}
function drawStaff(ctx, o, fade) {
  ctx.save();
  ctx.translate(FOOT[0], FOOT[1] + Math.round(o.lift));
  const put = (n, a) => { if (a > 0.01) { ctx.globalAlpha = Math.min(1, a * o.a * fade); ctx.drawImage(IMG["sprites/baton_" + n], -LOCAL[0] - BM, -LOCAL[1] - BM); } };
  ctx.globalCompositeOperation = "lighter"; put("halo", 0.95);
  ctx.globalCompositeOperation = "source-over"; put("corps", 0.85); put("lisere", 0.95);
  ctx.globalCompositeOperation = "lighter"; put("blanc", o.white);
  ctx.restore();
}
const CRACKS = Array.from({ length: 9 }, (_, i) => {
  const ang = (i * 40 + (hash(i, 51) - 0.5) * 26) * Math.PI / 180, len = 55 + 75 * hash(i, 52), out = [[0, 0]];
  for (let k = 1; k <= 6; k++) { const d = len * k / 6, w = (hash(i * 9 + k, 53) - 0.5) * 14; out.push([Math.cos(ang) * d - Math.sin(ang) * w, (Math.sin(ang) * d + Math.cos(ang) * w) * 0.32]); }
  return out;
});
function crack(ctx, pts, grow, fade, hot) {
  const n = Math.max(1, Math.round((pts.length - 1) * grow));
  ctx.beginPath(); ctx.moveTo(Math.round(pts[0][0]), Math.round(pts[0][1]));
  for (let k = 1; k <= n; k++) ctx.lineTo(Math.round(pts[k][0]), Math.round(pts[k][1]));
  ctx.lineWidth = 5; ctx.strokeStyle = "rgba(20,10,26," + 0.85 * fade + ")"; ctx.stroke();
  ctx.globalCompositeOperation = "lighter"; ctx.lineWidth = 3; ctx.strokeStyle = "rgba(190,80,255," + hot + ")"; ctx.stroke();
  ctx.globalCompositeOperation = "source-over";
}
/* Ce que le coup fait au sol : sous les creatures. La fente qui court jusqu'a l'allie, les fentes, l'onde. */
function ground(ctx, t, th) {
  const u = t - STRIKE;
  if (u < 0 || u > 1.7) return;
  const fade = 1 - seg(u, 1.1, 0.6), hot = (1 - seg(u, 0.1, 0.9)), end = [FOES.feu.feet[0], FOES.feu.feet[1] + 2];
  ctx.save(); ctx.lineCap = "square";
  for (const pts of CRACKS) crack(ctx, pts.map(([x, y]) => [IMPACT[0] + x, IMPACT[1] + y]), seg(u, 0, 0.07), fade, hot);
  const run = Array.from({ length: 31 }, (_, k) => [lerp(IMPACT[0], end[0], k / 30), lerp(IMPACT[1], end[1], k / 30) + (k % 30 ? (hash(k, 61) - 0.5) * 18 : 0)]);
  const head = seg(u, 0, PULSE - STRIKE);
  crack(ctx, run, head, fade, hot);
  if (head < 1) {                          // la tete de l'onde, qui court au sol
    const q = run[Math.round(30 * head)];
    ctx.globalCompositeOperation = "lighter"; glow(ctx, q[0], q[1], 60, th.rgb, 0.9); glow(ctx, q[0], q[1], 20, "255,240,255", 0.9);
    ctx.globalCompositeOperation = "source-over";
  }
  ctx.globalCompositeOperation = "lighter";
  const wave = (x, y, v, max, w) => { if (v > 0 && v < 1) { ctx.strokeStyle = "rgba(" + th.rgb + "," + 0.9 * (1 - v) + ")"; ctx.lineWidth = w; const q = lerp(20, max, easeOut(v)); ctx.beginPath(); ctx.ellipse(x, y, q, q * 0.25, 0, 0, 7); ctx.stroke(); } };
  wave(IMPACT[0], IMPACT[1], seg(u, 0, 0.4), 210, 5); wave(IMPACT[0], IMPACT[1], seg(u, 0.06, 0.4), 140, 3);
  for (let i = 0; i < BEATS; i++) wave(end[0], end[1], seg(t, PULSE + i * BEAT_S, 0.3), 110 + 25 * i, 3 + i);
  ctx.restore();
}
/* Ce que le coup projette : devant les creatures. */
function debris(ctx, t, th) {
  const u = t - STRIKE, [x0, y0] = IMPACT;
  if (u < 0 || u > 1.1) return;
  ctx.save(); ctx.globalCompositeOperation = "lighter";
  glow(ctx, x0, y0 - 15, lerp(50, 200, easeOut(seg(u, 0, 0.2))), "240,215,255", 0.8 * (1 - seg(u, 0, 0.22)));
  glow(ctx, x0, y0 - 10, 150, th.rgb, 0.6 * (1 - seg(u, 0.05, 0.45)));
  for (let i = 0; i < 24; i++) {
    const an = (-172 + 164 * hash(i, 71)) * Math.PI / 180, v = 380 + 520 * hash(i, 72), life = 0.18 + 0.2 * hash(i, 73);
    if (u > life) continue;
    const d = v * u * (1 - 0.4 * u / life), x = x0 + Math.cos(an) * d, y = y0 - 8 + Math.sin(an) * d + 400 * u * u;
    ctx.strokeStyle = i % 3 ? th.tones[1] : "#ffffff"; ctx.globalAlpha = 1 - u / life; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(x - Math.cos(an) * 16, y - Math.sin(an) * 16); ctx.lineTo(x, y); ctx.stroke();
  }
  ctx.globalCompositeOperation = "source-over";
  for (let i = 0; i < 30; i++) {           // la terre et la pierre
    const an = (-165 + 150 * hash(i, 74)) * Math.PI / 180, v = 160 + 280 * hash(i, 75), life = 0.45 + 0.25 * hash(i, 76);
    if (u > life) continue;
    const y = y0 - 4 + Math.sin(an) * v * u + 900 * u * u;
    if (y > y0 + 18) continue;
    ctx.globalAlpha = 1 - (u / life) ** 2; ctx.fillStyle = ["#3a2a1e", "#543e2c", "#6e5c46", "#464a42"][i % 4];
    const sz = 3 + i % 3; ctx.fillRect(Math.round(x0 + Math.cos(an) * v * u), Math.round(y), sz, sz);
  }
  for (let i = 0; i < 10; i++) {           // la poussiere
    const k = easeOut(cl(u / (0.7 + 0.3 * hash(i, 77))));
    ctx.globalAlpha = 1; glow(ctx, x0 + (hash(i, 78) - 0.5) * 240 * k, y0 - 4 - 24 * k * hash(i, 79), 18 + 26 * k, "150,128,150", 0.3 * (1 - k));
  }
  for (let i = 0; i < 60; i++) {           // le violet quitte le baton en braises
    const b = STRIKE + 0.3 + 0.32 * hash(i, 81), age = t - b, life = 0.35 + 0.3 * hash(i, 82), f = hash(i, 83);
    if (age < 0 || age > life) continue;
    const w = (hash(i, 84) - 0.5) * (f > 0.8 ? 60 : 12), k = age / life;
    ctx.globalAlpha = 1 - k; ctx.fillStyle = th.tones[1 + Math.min(3, Math.floor(k * 4))];
    ctx.fillRect(Math.round(FOOT[0] - 27 * f + w + 14 * (hash(i, 85) - 0.5) * k), Math.round(FOOT[1] - 8 - 300 * f - 46 * easeOut(k)), 3, 3);
  }
  ctx.restore();
}

const off = document.createElement("canvas"); off.width = off.height = 400;
const ox = off.getContext("2d");
function foe(ctx, name, o) {
  const f = FOES[name], body = IMG["sprites/" + (o.img || name)], s = o.s || 1;
  ox.globalCompositeOperation = "source-over"; ox.clearRect(0, 0, 400, 400);
  ox.drawImage(body, 0, 0);
  ox.globalCompositeOperation = "source-atop";
  if (o.light) for (const [x, y, r, rgb, a] of o.light) glow(ox, x, y, r, rgb, a);
  if (o.eyes) {                           // les orbites du crane, au bout du baton
    ox.globalAlpha = o.eyes[1];
    for (const [x, y] of EYES) { ox.fillStyle = o.eyes[0][y % 10 > 6 || y % 10 < 1 ? 3 : 2]; ox.fillRect(x, y, 1, 1); }
    ox.globalAlpha = 1;
  }
  if (o.tint && o.tint[1] > 0) { ox.globalAlpha = o.tint[1]; ox.fillStyle = "rgb(" + o.tint[0] + ")"; ox.fillRect(0, 0, 400, 400); ox.globalAlpha = 1; }
  ctx.save();
  ctx.translate(f.feet[0], f.feet[1] + Math.round(o.dy || 0)); ctx.rotate((o.rot || 0) * Math.PI / 180); ctx.scale(s, s);
  ctx.drawImage(IMG["sprites/" + name + "_ombre"], f.x - f.feet[0], f.y - f.feet[1]);
  if (o.aura > 0) for (const q of [7, 4]) for (let i = 0; i < 12; i++) {
    const an = i / 12 * 2 * Math.PI;
    ctx.globalAlpha = Math.min(1, o.aura) * (q === 7 ? 0.14 : 0.5);
    ctx.drawImage(TINT[name], f.x - f.feet[0] + Math.cos(an) * q, f.y - f.feet[1] + Math.sin(an) * q);
  }
  ctx.globalAlpha = 1;
  ctx.drawImage(off, 0, 0, body.width, body.height, f.x - f.feet[0], f.y - f.feet[1], body.width, body.height);
  ctx.restore();
}
const pile = (ctx, name, img) => ctx.drawImage(IMG["sprites/" + img], FOES[name].pile[0], FOES[name].pile[1]);

function render(ctx, key, t) {
  const S = state(key, t), th = S.theme, T = FOES[S.target], after = t - S.at;
  const quake = S.might && t >= STRIKE ? 8 * Math.max(0, 1 - (t - STRIKE) / 0.18) : 0;
  const sh = Math.max(quake, S.glowing && S.done && after < 0.1 ? 3 * (1 - after / 0.1) : 0), k60 = Math.floor(t * 60);
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, Math.round((hash(k60, 1) - 0.5) * 2 * sh), Math.round((hash(k60, 2) - 0.5) * 2 * sh));
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.decor, 0, 0);
  if (S.might && !S.idle) ground(ctx, t, th);

  /* La paume : elle couve la lueur tant que le soutien est annonce, se charge, se vide. */
  const held = S.glowing && (S.idle || t < S.fire);
  const power = !held ? 0 : lerp(0.45 + 0.3 * S.beat, 1.5, easeOut(S.charge));
  const thrown = !S.idle && S.glowing ? t - S.fire : -1;
  const push = thrown >= 0 ? Math.max(0, 1 - thrown / 0.25) : 0;
  const dy = S.might && !S.idle ? -7 * easeOut(S.charge) * (1 - easeIn(seg(t, S.fire, SLAM))) : S.charge > 0 && thrown < 0 ? 6 * easeOut(S.charge) : -9 * Math.sin(Math.PI * push) * push;
  const burst = thrown >= 0 ? Math.max(0, 1 - thrown / 0.2) : 0;
  const lit = power + burst;
  const src = S.kind === "renfort" ? FOES.chaman.staff : FOES.chaman.palm;
  const pal = [src[0], src[1] + Math.round(dy)];
  const lp = [src[0] - FOES.chaman.x, src[1] - FOES.chaman.y], side = S.kind === "renfort" ? 30 : -30;

  const staff = S.might && !S.idle ? staffPose(t) : null;
  if (staff) pal[1] = src[1] + Math.round(staff.lift);
  const hit = S.done ? after : -1;
  const bump = S.might ? (S.idle ? 1 : pulse(t)) : hit >= 0 ? 1 + 0.07 * Math.sin(Math.PI * seg(hit, 0, 0.22)) : 1;
  for (const n of ["chaman", "feu", "ogre"]) {
    const o = {};
    if (n === "chaman") { o.dy = dy; if (staff) o.img = "chaman_sans_baton"; o.light = [[lp[0], lp[1], 46, th.rgb, 0.75 * lit], [lp[0] + side, lp[1] + (side > 0 ? 40 : -10), 130, th.rgb, 0.22 * lit]]; if (S.kind === "renfort") o.eyes = [th.tones, Math.min(1, lit)]; }
    if (n === S.target && S.glowing) {
      const hx = T.heart[0] - T.x, hy = T.heart[1] - T.y, q = seg(hit, 0, 0.4);
      o.s = bump;
      if (S.might) { const on = t >= PULSE && !S.idle ? 1 - seg(t, PEAK + STOP, BACK + 0.2) : 0, g = (bump - 1) / (GROW - 1); o.aura = on * (0.35 + 0.65 * g); o.light = [[hx, hy, 210, th.rgb, 0.75 * on * g]]; }
      else o.light = [[hx, hy, 40 + 190 * easeOut(q), th.rgb, hit >= 0 ? 1 - seg(hit, 0.12, 0.5) : 0]];
    }
    if (n === S.target && hit >= 0) { ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, T.heart[0], T.heart[1], 230, th.rgb, S.glowing ? 0.3 * (1 - seg(hit, 0.1, 0.8)) : 0); ctx.restore(); }
    foe(ctx, n, o);
  }

  /* Le renfort : le baton spectral, la trace de sa chute, ce qu'il projette. */
  if (S.might && !S.idle) {
    const now = staff;
    if (now) {                              // le baton lui-meme, puis la main qui le tient
      ctx.drawImage(IMG["sprites/baton"], FOOT[0] - LOCAL[0] - BM, FOOT[1] - LOCAL[1] - BM + Math.round(now.lift));
    }
    if (now && t > S.fire && t < STRIKE + 0.06) for (let i = 6; i >= 1; i--) { const g = staffPose(Math.min(STRIKE, t) - i * 0.011); if (g && g.lift < now.lift - 2) drawStaff(ctx, { ...g, white: 0 }, 0.3 * (1 - i / 7)); }
    if (now && t > S.fire && t < STRIKE + 0.1) {      // les traits de sa chute
      ctx.save(); ctx.globalCompositeOperation = "lighter"; ctx.strokeStyle = th.tones[2]; ctx.globalAlpha = 0.6 * (1 - seg(t, STRIKE, 0.1));
      for (const [x, top, w] of [[646, 236, 3], [664, 208, 4], [692, 206, 4], [716, 250, 3], [686, 330, 2], [712, 360, 2]]) {
        ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x, top - RISE * 0.6); ctx.lineTo(x, top + now.lift + 40); ctx.stroke();
      }
      ctx.restore();
    }
    if (now && t >= STRIKE && t < STRIKE + 0.22) {    // l'eclat du choc remonte le baton, du pied au crane
      const v = (t - STRIKE) / 0.22; ctx.save(); ctx.globalCompositeOperation = "lighter";
      glow(ctx, FOOT[0] - 27 * v, FOOT[1] - 280 * v, 70, "230,180,255", 0.9 * (1 - 0.4 * v)); ctx.restore();
    }
    if (now) { drawStaff(ctx, now, 1); ctx.drawImage(IMG["sprites/baton_main"], FOES.chaman.x, FOES.chaman.y + Math.round(dy)); }
    debris(ctx, t, th);
  }

  if (S.might && held) drawStaff(ctx, { lift: Math.round(dy), a: (0.2 + 0.2 * S.beat) * (1 - S.charge), white: 0 }, 1);

  /* Les piles : barre de vie, pastilles. La barre soignee s'eclaire sur ce qu'elle regagne. */
  pile(ctx, "chaman", S.kind === "renfort" ? "chaman_pile_renfort" : "chaman_pile");
  pile(ctx, "ogre", S.kind === "renfort" ? "ogre_pile_sain" : S.done ? "ogre_pile_soigne" : "ogre_pile");
  pile(ctx, "feu", S.kind === "renfort" && S.done ? "feu_pile_renfort" : "feu_pile");
  if (S.kind === "soin" && S.done) {
    const [bx, by, bw, bh] = T.bar, a = bx + bw * 254 / 564, b = bx + bw * 367 / 564 - 4;
    ctx.globalAlpha = 0.85 * (1 - seg(after, 0.05, 0.55)); ctx.fillStyle = "#ffe3ec"; ctx.fillRect(a, by + 4, b - a, bh - 8); ctx.globalAlpha = 1;
  }

  /* La marque de la cible : elle bat avec la paume ; l'arrivee la consomme. */
  const [mx, my] = T.mark;
  if (S.marked) {
    const b = S.glowing ? (held ? S.beat : 1) : 0;
    ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, mx, my, 38, th.rune, 0.5 * b + 0.3 * S.charge); ctx.restore();
    const m = 1 + 0.07 * b;
    ctx.save(); ctx.imageSmoothingEnabled = true; ctx.translate(mx, my); ctx.scale(m, m); ctx.drawImage(IMG[th.mark], -32, -32); ctx.restore();
  }

  /* La lueur dans la paume. */
  if (power > 0) {
    ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, pal[0], pal[1], 34 + 24 * power, th.rgb, 0.55 * power); ctx.restore();
    const r = 3.4 + 0.8 * S.beat + 5 * easeOut(S.charge);
    disc(ctx, pal[0], pal[1] - 2, r, th.tones);
    for (let i = 0; i < 4; i++) {          // les grains qui montent de la paume
      const life = 0.9 + 0.4 * hash(i, 3), q = (t + 5 + i * 0.37) / life, n = Math.floor(q), u = q - n;
      ctx.globalAlpha = (1 - u) * 0.9; ctx.fillStyle = th.tones[1 + Math.floor(u * 3)];
      ctx.fillRect(Math.round(pal[0] + (hash(n, i) - 0.5) * 20), Math.round(pal[1] - 4 - 30 * u), 2, 2);
    }
    if (S.charge > 0) for (let i = 0; i < 16; i++) {   // la charge : seize grains convergent
      const u = seg(S.charge, 0.35 * hash(i, 7), 0.6), an = hash(i, 8) * 6.283, R = (34 + 26 * hash(i, 9)) * (1 - easeIn(u));
      ctx.globalAlpha = u <= 0 || u >= 1 ? 0 : 1; ctx.fillStyle = th.tones[1 + i % 3];
      ctx.fillRect(Math.round(pal[0] + Math.cos(an) * R), Math.round(pal[1] + Math.sin(an) * R), 3, 3);
    }
    ctx.globalAlpha = 1;
  }
  if (burst > 0 && !S.might) { ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, pal[0], pal[1], 70, th.rgb, 0.8 * burst); ctx.restore(); ring(ctx, pal[0], pal[1], 8 + 26 * (1 - burst), 3, th.tones[1], burst); }

  /* Le vol, et sa trainee, qui s'eteint apres l'arrivee. */
  if (!S.might && thrown >= 0 && thrown < FLIGHT + 0.35) {
    const P = PATHS[S.kind], pos = (x) => bez(P, lerp(easeIn(x), x, 0.45));
    for (let i = 0; i < 44; i++) {
      const born = i / 44, age = (thrown / FLIGHT - born) * FLIGHT;
      if (age < 0 || age > 0.3) continue;
      const [x, y] = pos(born), f = age / 0.3, j = 10 * f;
      ctx.globalAlpha = 1 - f; ctx.fillStyle = th.tones[Math.min(4, Math.floor(f * 5))];
      const sz = f < 0.35 ? 4 : f < 0.7 ? 3 : 2;
      ctx.fillRect(Math.round(x + (hash(i, 4) - 0.5) * 2 * j), Math.round(y + (hash(i, 5) - 0.5) * 2 * j + 6 * f), sz, sz);
    }
    ctx.globalAlpha = 1;
    if (S.flying) {
      for (let i = 5; i >= 0; i--) { const uu = Math.max(0, S.u - i * 0.035), [x, y] = pos(uu); disc(ctx, x, y, 9 - i * 1.1, i ? th.tones.slice(1) : th.tones); }
      const [x, y] = pos(S.u);
      ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, x, y, 58, th.rgb, 0.85); ctx.restore();
    }
  }

  /* L'arrivee : l'eclair au corps, l'onde, les eclats, ce qui monte le long du corps, le nombre. */
  const [hx, hy] = T.heart;
  if (hit >= 0 && S.glowing) {
    ctx.save(); ctx.globalCompositeOperation = "lighter"; glow(ctx, hx, hy, 110, th.rgb, 1 - seg(hit, 0, 0.35)); ctx.restore();
    if (hit < 0.07 && !S.might) disc(ctx, hx, hy, 19, [th.tones[0], th.tones[0], th.tones[0], th.tones[1]]);
    ring(ctx, hx, hy, 16 + 46 * easeOut(seg(hit, 0, 0.3)), 4 - 3 * seg(hit, 0, 0.3), th.tones[1], 1 - seg(hit, 0.05, 0.28));
    if (!S.might) for (let i = 0; i < 26; i++) {
      const life = 0.35 + 0.35 * hash(i, 11); if (hit > life) continue;
      const an = hash(i, 12) * 6.283, v = 90 + 190 * hash(i, 13), u = hit / life;
      ctx.globalAlpha = 1 - u * 0.7; ctx.fillStyle = th.tones[Math.min(3, Math.floor(u * 4))];
      const sz = hash(i, 14) > 0.5 ? 4 : 3;
      ctx.fillRect(Math.round(hx + Math.cos(an) * v * hit), Math.round(hy + Math.sin(an) * v * hit + 260 * hit * hit), sz, sz);
    }
    ctx.globalAlpha = 1;
    if (!S.might) for (let i = 0; i < 9; i++) {
      const u = seg(hit, 0.06 + 0.05 * i, 0.75);
      if (u <= 0 || u >= 1) continue;
      const w = T.crown[0] + (hash(i, 15) - 0.5) * 170 + 6 * Math.sin(u * 6 + i);
      shape(ctx, S.kind, w, T.feet[1] - 60 - 150 * hash(i, 16) - 110 * easeOut(u), hash(i, 17) > 0.5 ? 3 : 2, th.tones[2 + (i % 2)], 1 - seg(u, 0.55, 0.45));
    }
  }
  if (S.might && !S.idle) for (let i = 0; i < 34; i++) {   // les fleches : des pieds a la tete
    const u = seg(t, PULSE - 0.04 + 0.75 * hash(i, 91), 0.55 + 0.25 * hash(i, 92));
    if (u <= 0 || u >= 1) continue;
    const x = T.feet[0] + (hash(i, 93) - 0.5) * 190 * (1 - 0.25 * u), top = T.crown[1] - 5, y = lerp(T.feet[1] - 6, top, u ** 0.85);
    shape(ctx, "renfort", x, y, hash(i, 94) > 0.6 ? 4 : hash(i, 94) > 0.25 ? 3 : 2, th.tones[1 + i % 3], Math.min(1, u * 8) * (1 - seg(u, 0.8, 0.2)));
  }
  if (key === "sans") {                     // aujourd'hui : l'icone du jeu, sur la pile du Chaman
    const u = seg(t, A0, 1.1);
    if (u > 0 && u < 1) shape(ctx, "renfort", FOES.chaman.crown[0], FOES.chaman.crown[1] - 160 - 65 * (1 - (1 - u) ** 3), u < 0.23 ? 6 : 5, "#ffab40", 1 - u * u);
  }
  if (hit >= 0) floating(ctx, hit / 1.1, S.kind === "soin" ? "+113" : "Puissance +19", T.crown[0], T.crown[1] + 60, S.kind === "soin" ? "#69f0ae" : "#ffab40", 32);

  ctx.drawImage(IMG.avant, 0, 0);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
