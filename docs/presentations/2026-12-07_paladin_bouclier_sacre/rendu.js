/* Le moteur de la maquette du Bouclier sacre (2026-12-07) : le joueur lance la signature, le Paladin joue sa planche
   (l'hybride de l'essai du 07/12 : le bras monte, l'ecu leve montre sa croix au ciel) ; pendant que l'ecu est leve, le
   moteur dessine la lumiere : un rayon qui descend sur l'ecu, l'eclat de la croix, puis la benediction qui descend sur
   le Paladin, l'Armure et le soin. Il compose une image de la scene de combat a l'instant t, pour une scene nommee :
   "propose" ou "actuel" (la signature aujourd'hui). La page (index.html) et la table de montage de la video
   (video.html) le partagent. Les valeurs du jeu sont citees dans le pied de index.html ; le reste est propose. */
window.BouclierRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302 },
  { sprite: "gobelin", left: 891, top: 346 },
  { sprite: "rat", left: 1315, top: 452 },
];
/* Le Paladin livre (180 x 346) est a (870, 606) ; une image de la planche (268 x 452) porte le sprite a 44 px de son
   bord gauche et a son bas : elle se pose a (826, 500). */
const HERO = { left: 870, top: 606 };
const FRAME = { left: 826, top: 500, w: 268, h: 452 };
const PILE_TOP = [960, 530];   // le haut de la pile du heros, d'ou partent ses textes flottants
const BUTTON = [765, 820];     // le bouton de la signature, a gauche du heros

/* La planche (poses.json de l'essai), en secondes depuis l'appui ; le repos (f0) est l'image d'attente. */
const SHEET = [["f1_ecarte", 0.20], ["f2_monte", 0.09], ["f3_leve", 0.50], ["f4_redescend", 0.12]];
const RAISED = SHEET[0][1] + SHEET[1][1];        // 0,29 s : l'ecu est en haut
const LOWER = RAISED + SHEET[2][1];               // 0,79 s : il redescend
const SHEET_END = LOWER + SHEET[3][1];            // 0,91 s
const IMPACT = 0.45;                              // la benediction : l'Armure et le soin s'appliquent
/* L'ecu leve, dans l'image f3_leve : sa boite et le centre de sa croix. */
const SHIELD_BOX = [80, 4, 64, 74];
const CROSS = [FRAME.left + 115, FRAME.top + 36];
const ATTACK0 = 0.6;
const CYCLE = 2.7;

const GOLD = "255,226,140", GOLD_HOT = "255,246,214", ARMOR = "#40C4FF", HEAL = ["#86efac", "#4ade80", "#22c55e"];

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const seg = (t, a, d) => cl((t - a) / d);
const ease = {
  out: (u) => 1 - (1 - u) * (1 - u),
  in: (u) => u * u,
  inOut: (u) => u * u * (3 - 2 * u),
  outCubic: (u) => 1 - (1 - u) ** 3,
  outQuad: (u) => u * (2 - u),
  inQuad: (u) => u * u,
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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_apres", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/paladin", ...["f0_repos", ...SHEET.map((f) => f[0])].map((n) => "sprites/paladin_bouclier/" + n)];

function frameAt(rel) {
  if (rel < 0) return null;
  let s = 0;
  for (const [name, d] of SHEET) { s += d; if (rel < s) return name; }
  return null;
}

/* Une copie d'une image (ou d'une partie) remplie d'une couleur dans sa silhouette, pour l'eclat de l'ecu et la
   benediction ; band = [centre, demi-hauteur] la limite a une bande horizontale aux bords fondus. */
const TINT = document.createElement("canvas");
const TX = TINT.getContext("2d");
function tinted(img, color, box, band) {
  const [sx, sy, w, h] = box || [0, 0, img.width, img.height];
  TINT.width = w; TINT.height = h;
  TX.clearRect(0, 0, w, h);
  TX.drawImage(img, sx, sy, w, h, 0, 0, w, h);
  TX.globalCompositeOperation = "source-atop";
  TX.fillStyle = "rgb(" + color + ")";
  TX.fillRect(0, 0, w, h);
  if (band) {
    const [c, half] = band;
    const g = TX.createLinearGradient(0, c - half, 0, c + half);
    g.addColorStop(0, "rgba(0,0,0,0)"); g.addColorStop(0.5, "rgba(0,0,0,1)"); g.addColorStop(1, "rgba(0,0,0,0)");
    TX.globalCompositeOperation = "destination-in";
    TX.fillStyle = g;
    TX.fillRect(0, 0, w, h);
  }
  TX.globalCompositeOperation = "source-over";
  return TINT;
}

/* ---- La lumiere (propose) ---- */
/* Le rayon : une colonne de lumiere courte, qui descend sur l'ecu de BEAM_H px au-dessus de lui et s'efface vers le
   haut ; elle ne monte pas jusqu'au bord de l'ecran, ou elle traverserait l'ennemi du milieu de l'arc. Elle s'ouvre
   quand l'ecu arrive en haut, tient, puis s'eteint avant que le bras redescende. */
const BEAM_H = 230;
function beamAlpha(rel) {
  if (rel < RAISED || rel > LOWER + 0.05) return 0;
  return ease.out(seg(rel, RAISED, 0.08)) * (1 - ease.in(seg(rel, LOWER - 0.18, 0.23)));
}
function drawBeam(ctx, rel) {
  const a = beamAlpha(rel);
  if (a <= 0) return;
  const open = ease.outCubic(seg(rel, RAISED, 0.12));
  const [cx, cy] = CROSS;
  const top = cy - BEAM_H, wTop = 30 * open, wBot = 56 * open;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const [k, al] of [[1.0, 0.10], [0.6, 0.16], [0.28, 0.24]]) {
    const g = ctx.createLinearGradient(0, top, 0, cy);
    g.addColorStop(0, "rgba(" + GOLD + ",0)");
    g.addColorStop(0.6, "rgba(" + GOLD + "," + al * 0.7 * a + ")");
    g.addColorStop(1, "rgba(" + GOLD_HOT + "," + al * a + ")");
    ctx.fillStyle = g;
    ctx.beginPath();
    ctx.moveTo(cx - wTop * k, top); ctx.lineTo(cx + wTop * k, top);
    ctx.lineTo(cx + wBot * k, cy); ctx.lineTo(cx - wBot * k, cy);
    ctx.closePath(); ctx.fill();
  }
  ctx.restore();
}
/* Les grains de lumiere qui descendent dans le rayon, des carres de 2 et 3 px. */
function drawMotes(ctx, rel) {
  const a = beamAlpha(rel);
  if (a <= 0) return;
  const r = rng(41);
  const [cx, cy] = CROSS;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 22; i++) {
    const x0 = (r() - 0.5) * 2, speed = 220 + r() * 160, phase = r(), s = r() < 0.35 ? 3 : 2, tw = r() * 6;
    const d = ((rel - RAISED) * speed + phase * BEAM_H) % BEAM_H;
    const x = cx + x0 * lerp(30, 56, d / BEAM_H) * 0.7;
    ctx.globalAlpha = a * (d / BEAM_H) * (0.55 + 0.45 * Math.sin(rel * 18 + tw));
    ctx.fillStyle = i % 3 ? "rgb(" + GOLD + ")" : "rgb(" + GOLD_HOT + ")";
    ctx.fillRect(Math.round(x), Math.round(cy - BEAM_H + d), s, s);
  }
  ctx.restore();
}
/* L'eclat de l'ecu : sa face s'illumine d'or quand le rayon le touche, au plus fort a l'impact. */
function shieldShine(rel) {
  if (rel < RAISED || rel >= LOWER) return 0;
  const up = ease.out(seg(rel, RAISED, 0.1)) * 0.35;
  const peak = rel < IMPACT ? ease.in(seg(rel, RAISED + 0.04, IMPACT - RAISED - 0.04)) : 1 - ease.out(seg(rel, IMPACT, 0.2));
  return Math.max(up, 0.5 * peak) * (1 - seg(rel, LOWER - 0.1, 0.1));
}
function drawShieldShine(ctx, rel) {
  const a = shieldShine(rel);
  if (a <= 0) return;
  const img = IMG["sprites/paladin_bouclier/f3_leve"];
  const [bx, by, bw, bh] = SHIELD_BOX;
  ctx.save();
  ctx.globalAlpha = a;
  ctx.globalCompositeOperation = "lighter";
  ctx.drawImage(tinted(img, GOLD, SHIELD_BOX), FRAME.left + bx, FRAME.top + by, bw, bh);
  const [cx, cy] = CROSS;
  const g = ctx.createRadialGradient(cx, cy, 0, cx, cy, 70);
  g.addColorStop(0, "rgba(" + GOLD_HOT + ",0.4)");
  g.addColorStop(1, "rgba(" + GOLD + ",0)");
  ctx.fillStyle = g;
  ctx.fillRect(cx - 70, cy - 70, 140, 140);
  ctx.restore();
}
/* L'etincelle : une etoile a quatre branches, en pixels, sur le coin de l'ecu quand il arrive en haut. */
function drawGlint(ctx, rel) {
  const u = seg(rel, RAISED + 0.02, 0.2);
  if (u <= 0 || u >= 1) return;
  const s = Math.sin(u * Math.PI), len = Math.round(4 + 16 * s);
  const x = FRAME.left + 86, y = FRAME.top + 12;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.fillStyle = "rgba(" + GOLD_HOT + "," + s + ")";
  ctx.fillRect(x - len, y - 1, 2 * len + 1, 3);
  ctx.fillRect(x - 1, y - len, 3, 2 * len + 1);
  ctx.fillStyle = "rgba(255,255,255," + s + ")";
  ctx.fillRect(x - 2, y - 2, 5, 5);
  ctx.restore();
}
/* La benediction : une bande de lumiere aux bords fondus descend sur le Paladin, de l'ecu a ses pieds, puis il garde
   un leger voile d'or qui s'efface. Additive et faible : la cape blanche ne doit pas virer au blanc pur. */
function drawBlessing(ctx, rel, img) {
  const u = rel - IMPACT;
  if (u < 0 || u > 0.75) return;
  const band = lerp(20, 470, ease.inOut(cl(u / 0.32)));
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const veil = 0.16 * ease.out(cl(u / 0.15)) * (1 - ease.in(cl((u - 0.3) / 0.45)));
  if (veil > 0) {
    ctx.globalAlpha = veil;
    ctx.drawImage(tinted(img, GOLD), FRAME.left, FRAME.top);
  }
  if (u < 0.36) {
    ctx.globalAlpha = 0.5 * (1 - ease.in(cl((u - 0.24) / 0.12)));
    ctx.drawImage(tinted(img, GOLD_HOT, null, [band, 40]), FRAME.left, FRAME.top);
  }
  ctx.restore();
}
/* Le soin : des grains verts qui montent du Paladin. */
function drawHealMotes(ctx, rel) {
  const u = rel - IMPACT - 0.1;
  if (u < 0 || u > 0.9) return;
  const r = rng(77);
  ctx.save();
  for (let i = 0; i < 16; i++) {
    const x = HERO.left + 30 + r() * 120, y0 = HERO.top + 120 + r() * 170, delay = r() * 0.3, s = r() < 0.4 ? 3 : 2;
    const v = u - delay;
    if (v < 0 || v > 0.6) continue;
    ctx.globalAlpha = 1 - ease.in(v / 0.6);
    ctx.fillStyle = HEAL[i % 3];
    ctx.fillRect(Math.round(x + Math.sin(v * 9 + i) * 4), Math.round(y0 - v * 120), s, s);
  }
  ctx.restore();
}

/* ---- Aujourd'hui : EffectIcon 'defend' (effect_icon.dart) au haut de la pile : l'ecu bleu monte de 65 px en 1,1 s,
   grossit a 1,4 puis revient, et s'efface. ---- */
function drawDefendIcon(ctx, u) {
  if (u < 0 || u >= 1.1) return;
  const y = PILE_TOP[1] - 65 * ease.outCubic(u / 1.1);
  const s = u < 0.25 ? lerp(1, 1.4, ease.outQuad(u / 0.25)) : u < 0.5 ? lerp(1.4, 1, ease.inQuad((u - 0.25) / 0.25)) : 1;
  const a = 1 - ease.in(u / 1.1);
  ctx.save();
  ctx.translate(PILE_TOP[0], y);
  ctx.scale(s, s);
  const path = new Path2D("M0 -14 L12 -14 Q14 5 0 16 Q-14 5 -12 -14 Z");
  ctx.globalAlpha = a;
  ctx.shadowColor = "rgba(24,255,255," + a + ")"; ctx.shadowBlur = 8;
  ctx.lineWidth = 5; ctx.strokeStyle = "rgba(24,255,255,0.8)"; ctx.stroke(path);
  ctx.shadowBlur = 0;
  ctx.fillStyle = "#0EA5E9"; ctx.fill(path);
  ctx.lineWidth = 2; ctx.strokeStyle = "#fff"; ctx.stroke(path);
  ctx.beginPath(); ctx.moveTo(0, -14); ctx.lineTo(0, 16); ctx.stroke();
  ctx.restore();
}

/* Le texte flottant (floating_text.dart) : il monte d'un heros. */
function drawFloat(ctx, c, u, text, color, seed) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501 + seed);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = -(60 + r() * 40);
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

/* L'appui du joueur sur le bouton de la signature : un anneau blanc qui s'ouvre. */
function drawPress(ctx, u) {
  if (u < 0 || u > 0.35) return;
  const k = ease.out(u / 0.35);
  ctx.save();
  ctx.strokeStyle = "rgba(255,255,255," + (1 - k) + ")";
  ctx.lineWidth = 4;
  ctx.beginPath(); ctx.arc(BUTTON[0], BUTTON[1], 40 + 22 * k, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* Le HUD change a l'impact : un bref eclat blanc sur l'Armure et sur la barre. */
function drawHudFlash(ctx, u) {
  if (u < 0 || u > 0.25) return;
  const a = 0.6 * (1 - u / 0.25);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.fillStyle = "rgba(160,230,255," + a + ")";
  ctx.fillRect(946, 539, 40, 22);
  ctx.fillStyle = "rgba(170,255,200," + a * 0.7 + ")";
  ctx.fillRect(853, 574, 214, 16);
  ctx.restore();
}

function render(ctx, key, t) {
  const rel = t - ATTACK0;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  const hit = key === "propose" ? IMPACT : 0;
  const after = rel >= hit;
  const name = key === "propose" ? frameAt(rel) : null;
  const img = name ? IMG["sprites/paladin_bouclier/" + name] : null;
  if (key === "propose") drawBeam(ctx, rel);
  if (!img) ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  ctx.drawImage(after ? IMG.hero_hud_apres : IMG.hero_hud, 0, 0);
  if (img) {
    /* Propose : pendant la planche, le heros passe devant sa pile, pour que l'ecu leve ne passe pas sous la barre. */
    ctx.drawImage(img, FRAME.left, FRAME.top);
    if (name === "f3_leve") drawShieldShine(ctx, rel);
    drawBlessing(ctx, rel, img);
  } else if (key === "propose") {
    drawBlessing(ctx, rel, IMG["sprites/paladin_bouclier/f0_repos"]);
  }
  if (key === "propose") {
    drawMotes(ctx, rel);
    drawGlint(ctx, rel);
    drawHealMotes(ctx, rel);
  } else {
    drawDefendIcon(ctx, rel);
  }
  drawPress(ctx, rel);
  drawHudFlash(ctx, rel - hit);
  ctx.drawImage(IMG.front, 0, 0);
  drawFloat(ctx, PILE_TOP, rel - hit, "+8", ARMOR, 0);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  })));
}

const TIMES = {
  attack: ATTACK0, raised: RAISED, lower: LOWER, sheetEnd: SHEET_END, impact: IMPACT,
  frames: SHEET.map(([n, d], i) => [n, SHEET.slice(0, i).reduce((s, f) => s + f[1], 0), d]),
};
return { load, render, frameAt, CYCLE, TIMES, CROSS, FRAME };
})();
