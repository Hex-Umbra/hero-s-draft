/* Le moteur de la maquette de la lueur divine (2026-12-07) : le joueur lance le Bouclier sacre, le Paladin garde son
   sprite livre, et toute l'animation est dessinee par le jeu. Le ciel s'eclaire au-dessus de lui, puis une colonne de
   lumiere droite s'abat d'un coup du haut de l'ecran sur lui : un eclair, un cercle au sol, la colonne qui tient puis
   s'amincit et s'efface, des grains verts pour le soin, et l'Armure. Puis le Paladin brille, tant que le bonus tient :
   un halo, un liseré d'or, un reflet qui passe sur l'armure, des etincelles. Il compose une image de la scene de combat a
   l'instant t, pour une scene nommee : "propose" ou "actuel" (la signature aujourd'hui). La page (index.html) et la
   table de montage de la video (video.html) le partagent. Les valeurs du jeu sont citees dans le pied de index.html ;
   le reste est propose. */
window.LueurRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302 },
  { sprite: "gobelin", left: 891, top: 346 },
  { sprite: "rat", left: 1315, top: 452 },
];
const HERO = { left: 870, top: 606, w: 180, h: 346 };
const X = 960;                 // l'axe du Paladin
const CHEST = 712;             // le haut du dos
const FEET = 940;              // le sol sous ses pieds
const PILE_TOP = [960, 530];   // le haut de la pile du heros, d'ou partent ses textes flottants
const BUTTON = [765, 820];     // le bouton de la signature, a gauche du heros

/* La ligne de temps, en secondes depuis l'appui. */
const DROP = 0.06;             // la colonne part du haut de l'ecran
const IMPACT = 0.16;           // elle touche le sol sous le Paladin : l'Armure et le soin s'affichent
const HOLD = 0.14;             // elle tient, pleine, apres l'impact
const FADE = 0.45;             // puis s'amincit et s'efface
const END = 1.10;
const SHINE_IN = IMPACT + HOLD; // le Paladin se met a briller quand la colonne commence a s'effacer
const ATTACK0 = 0.5;
const CYCLE = 3.4;

const GOLD = "255,214,120", GOLD_HOT = "255,244,210", ARMOR = "#40C4FF", HEAL = ["#86efac", "#4ade80", "#22c55e"];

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
  "sprites/paladin"];

/* Une copie du sprite remplie d'une couleur dans sa silhouette ; band = [centre, demi-hauteur] la limite a une bande
   horizontale aux bords fondus. */
const TINT = document.createElement("canvas");
const TX = TINT.getContext("2d");
function tinted(img, color, band) {
  TINT.width = img.width; TINT.height = img.height;
  TX.clearRect(0, 0, img.width, img.height);
  TX.drawImage(img, 0, 0);
  TX.globalCompositeOperation = "source-atop";
  TX.fillStyle = "rgb(" + color + ")";
  TX.fillRect(0, 0, img.width, img.height);
  if (band) {
    const [c, half] = band;
    const g = TX.createLinearGradient(0, c - half, 0, c + half);
    g.addColorStop(0, "rgba(0,0,0,0)"); g.addColorStop(0.5, "rgba(0,0,0,1)"); g.addColorStop(1, "rgba(0,0,0,0)");
    TX.globalCompositeOperation = "destination-in";
    TX.fillStyle = g;
    TX.fillRect(0, 0, img.width, img.height);
  }
  TX.globalCompositeOperation = "source-over";
  return TINT;
}
function glow(ctx, x, y, r, color, a) {
  if (a <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + color + "," + a + ")");
  g.addColorStop(1, "rgba(" + color + ",0)");
  ctx.fillStyle = g;
  ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}

/* ---- 1. Le ciel s'eclaire : une lueur au bord haut de l'ecran, au-dessus du Paladin, des l'appui. ---- */
function drawSky(ctx, rel) {
  if (rel < 0 || rel > IMPACT + HOLD + FADE) return;
  const a = ease.out(seg(rel, 0, 0.06)) * (1 - ease.in(seg(rel, IMPACT + HOLD, FADE)));
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(X, 0); ctx.scale(2.4, 1);
  glow(ctx, 0, 0, 120, GOLD, 0.45 * a);
  ctx.restore();
  glow(ctx, X, 0, 60, GOLD_HOT, 0.5 * a);
  ctx.restore();
}

/* ---- 2. La colonne : droite, de largeur constante, elle s'abat du haut de l'ecran jusqu'au sol en 0,10 s, en
   accelerant ; son front est un trait de lumiere blanche. Elle tient, pleine, puis s'amincit vers son axe et
   s'efface. Plus faible en haut, pour que l'ennemi du milieu de l'arc, au-dessus du Paladin, reste lisible. ---- */
const COLUMN = [[132, 0.14, GOLD], [77, 0.2, GOLD], [34, 0.34, GOLD_HOT]];  // 110 px de diametre, +20 %
function columnFront(rel) {
  return lerp(0, FEET, ease.in(seg(rel, DROP, IMPACT - DROP)));
}
function drawColumn(ctx, rel) {
  if (rel < DROP || rel > IMPACT + HOLD + FADE) return;
  const y = columnFront(rel);
  const after = seg(rel, IMPACT + HOLD, FADE);
  const a = 1 - ease.in(after), thin = 1 - 0.85 * ease.inOut(after);
  const burst = 1 + 0.35 * (1 - ease.out(seg(rel, IMPACT, 0.12))) * (rel >= IMPACT ? 1 : 0);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const [w, al, col] of COLUMN) {
    const ww = w * thin * burst;
    const g = ctx.createLinearGradient(0, 0, 0, FEET);
    g.addColorStop(0, "rgba(" + col + "," + al * 0.45 * a + ")");
    g.addColorStop(1, "rgba(" + col + "," + al * a + ")");
    ctx.fillStyle = g;
    ctx.fillRect(X - ww / 2, 0, ww, y);
  }
  if (rel < IMPACT) {
    /* le front qui tombe */
    ctx.save();
    ctx.translate(X, y); ctx.scale(1, 0.35);
    glow(ctx, 0, 0, 90, GOLD_HOT, 0.9);
    ctx.restore();
    ctx.fillStyle = "rgba(255,255,255,0.95)";
    ctx.fillRect(X - 17, y - 6, 34, 6);
  }
  ctx.restore();
}
/* Les grains qui tombent dans la colonne pendant sa chute, plus vite qu'elle ne s'efface. */
function drawFallMotes(ctx, rel) {
  if (rel < DROP || rel > IMPACT + HOLD + FADE) return;
  const r = rng(13);
  const a = 1 - ease.in(seg(rel, IMPACT + HOLD, FADE));
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 24; i++) {
    const x0 = (r() - 0.5) * 50, speed = 1800 + r() * 900, phase = r(), s = r() < 0.35 ? 3 : 2;
    const yy = ((rel - DROP) * speed + phase * FEET) % FEET;
    if (yy > columnFront(rel)) continue;
    ctx.globalAlpha = a * (0.4 + 0.6 * yy / FEET);
    ctx.fillStyle = i % 3 ? "rgb(" + GOLD + ")" : "rgb(" + GOLD_HOT + ")";
    ctx.fillRect(Math.round(X + x0), Math.round(yy), s, s * 3);
  }
  ctx.restore();
}

/* ---- 3. L'impact ---- */
/* Le cercle au sol : une ellipse doree qui s'ouvre sous les pieds, sous le Paladin. */
function drawRing(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 0.6) return;
  const k = ease.outCubic(u / 0.6), rx = lerp(30, 150, k), a = 1 - ease.in(u / 0.6);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + GOLD + "," + 0.8 * a + ")";
  ctx.lineWidth = 4;
  ctx.beginPath(); ctx.ellipse(X, FEET - 4, rx, rx * 0.22, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.save();
  ctx.translate(X, FEET - 4); ctx.scale(1, 0.25);
  glow(ctx, 0, 0, rx, GOLD, 0.35 * a);
  ctx.restore();
  ctx.restore();
}
/* Sur le Paladin : un eclair dore a l'impact, la bande qui descend de son casque a ses pieds, puis un leger voile. */
function drawBlessing(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 0.8) return;
  const img = IMG["sprites/paladin"];
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const flash = 0.32 * (1 - ease.out(cl(u / 0.14)));
  const veil = 0.14 * ease.out(cl(u / 0.15)) * (1 - ease.in(cl((u - 0.3) / 0.5)));
  if (flash + veil > 0) {
    ctx.globalAlpha = flash + veil;
    ctx.drawImage(tinted(img, GOLD), HERO.left, HERO.top);
  }
  if (u < 0.36) {
    const band = lerp(0, HERO.h + 40, ease.inOut(cl(u / 0.32)));
    ctx.globalAlpha = 0.45 * (1 - ease.in(cl((u - 0.24) / 0.12)));
    ctx.drawImage(tinted(img, GOLD_HOT, [band, 36]), HERO.left, HERO.top);
  }
  ctx.restore();
}
/* L'eclat au point d'impact, sur le dos du Paladin. */
function drawBurst(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 0.3) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, X, CHEST, lerp(40, 150, ease.out(u / 0.3)), GOLD_HOT, 0.4 * (1 - ease.in(u / 0.3)));
  ctx.restore();
}
/* Les grains qui montent : dores le long de la colonne, verts sur le Paladin (le soin). */
function drawRising(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 1.0) return;
  const r = rng(77);
  ctx.save();
  for (let i = 0; i < 26; i++) {
    const heal = i < 14;
    const x = X + (r() - 0.5) * (heal ? 130 : 200), y0 = heal ? HERO.top + 100 + r() * 200 : FEET - r() * 60;
    const delay = r() * 0.3, s = r() < 0.4 ? 3 : 2, life = 0.5 + r() * 0.2;
    const v = u - (heal ? 0.08 : 0) - delay;
    if (v < 0 || v > life) continue;
    ctx.globalAlpha = 1 - ease.in(v / life);
    ctx.globalCompositeOperation = heal ? "source-over" : "lighter";
    ctx.fillStyle = heal ? HEAL[i % 3] : (i % 2 ? "rgb(" + GOLD + ")" : "rgb(" + GOLD_HOT + ")");
    ctx.fillRect(Math.round(x + Math.sin(v * 9 + i) * 4), Math.round(y0 - v * (heal ? 120 : 200)), s, s);
  }
  ctx.restore();
}

/* ---- 4. Le Paladin brille, tant que le bonus tient : dans le jeu, un etat du heros, et non la sequence. Un halo
   d'or flou derriere lui, un liseré de 2 px autour de sa silhouette, qui respirent ; un reflet qui passe en diagonale sur
   l'armure toutes les 1,8 s ; quelques etincelles sur les eclats du metal. Precalcule une fois, a partir du sprite. ---- */
const SHINE = { m: 32 };
function buildShine() {
  const img = IMG["sprites/paladin"], m = SHINE.m, w = img.width + 2 * m, h = img.height + 2 * m;
  const aura = document.createElement("canvas");
  aura.width = w; aura.height = h;
  const ax = aura.getContext("2d");
  ax.filter = "blur(10px)";
  ax.drawImage(tinted(img, GOLD), m, m);
  ax.filter = "none";
  const rim = document.createElement("canvas");
  rim.width = w; rim.height = h;
  const rx = rim.getContext("2d");
  const gold = tinted(img, GOLD_HOT);
  for (const [dx, dy] of [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, -1], [-1, 1], [1, 1]]) rx.drawImage(gold, m + dx, m + dy);
  rx.globalCompositeOperation = "destination-out";
  rx.drawImage(img, m, m);
  /* les etincelles : des pixels clairs et gris (les eclats du metal), tires au sort et ecartes d'au moins 30 px */
  const c = document.createElement("canvas");
  c.width = img.width; c.height = img.height;
  const cx = c.getContext("2d");
  cx.drawImage(img, 0, 0);
  const d = cx.getImageData(0, 0, img.width, img.height).data;
  const cand = [];
  for (let y = 0; y < img.height; y += 2) {
    for (let x = 0; x < img.width; x += 2) {
      const i = (y * img.width + x) * 4;
      if (d[i + 3] > 200 && d[i] > 190 && Math.abs(d[i] - d[i + 2]) < 24 && Math.abs(d[i] - d[i + 1]) < 24
          && (x < 62 || x > 118 || y < 70)) cand.push([x, y]);
    }
  }
  const r = rng(29), sparks = [];
  for (let k = 0; k < 400 && sparks.length < 7; k++) {
    const p = cand[Math.floor(r() * cand.length)];
    if (p && sparks.every((q) => Math.hypot(q[0] - p[0], q[1] - p[1]) > 30)) sparks.push([p[0], p[1], 0.9 + r() * 0.9, r()]);
  }
  Object.assign(SHINE, { aura, rim, sparks });
}
function shineLevel(rel) {
  return ease.out(seg(rel, SHINE_IN, 0.4));
}
function drawShineBehind(ctx, rel) {
  const L = shineLevel(rel);
  if (L <= 0) return;
  const pulse = 0.5 + 0.5 * Math.sin((rel - SHINE_IN) * 2 * Math.PI / 1.5);
  const x = HERO.left - SHINE.m, y = HERO.top - SHINE.m;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = L * (0.65 + 0.35 * pulse);
  ctx.drawImage(SHINE.aura, x, y);
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = L * (0.55 + 0.35 * pulse);
  ctx.drawImage(SHINE.rim, x, y);
  ctx.restore();
}
const SHEEN = document.createElement("canvas");
function drawShineOver(ctx, rel) {
  const L = shineLevel(rel);
  if (L <= 0) return;
  const img = IMG["sprites/paladin"], w = img.width, h = img.height;
  const u = ((rel - SHINE_IN) % 1.8) / 0.7;
  if (u < 1) {
    SHEEN.width = w; SHEEN.height = h;
    const sx = SHEEN.getContext("2d");
    const g = sx.createLinearGradient(0, 0, w, h);
    const c = lerp(-0.1, 1.1, ease.inOut(u));
    const stop = (o, a) => { const k = c + o; if (k >= 0 && k <= 1) g.addColorStop(k, "rgba(" + GOLD_HOT + "," + a + ")"); };
    g.addColorStop(0, "rgba(" + GOLD_HOT + ",0)");
    stop(-0.08, 0); stop(0, 1); stop(0.08, 0);
    g.addColorStop(1, "rgba(" + GOLD_HOT + ",0)");
    sx.fillStyle = g;
    sx.fillRect(0, 0, w, h);
    sx.globalCompositeOperation = "destination-in";  // la bande, dans la seule silhouette
    sx.drawImage(img, 0, 0);
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = L * 0.55;
    ctx.drawImage(SHEEN, HERO.left, HERO.top);
    ctx.restore();
  }
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const [px, py, period, phase] of SHINE.sparks) {
    const v = (((rel - SHINE_IN) / period + phase) % 1) / 0.3;
    if (v < 0 || v > 1) continue;
    const k = Math.sin(v * Math.PI) * L, len = Math.round(3 + 7 * k), x = HERO.left + px, y = HERO.top + py;
    ctx.fillStyle = "rgba(" + GOLD_HOT + "," + k + ")";
    ctx.fillRect(x - len, y, 2 * len + 1, 2);
    ctx.fillRect(x, y - len, 2, 2 * len + 1);
    ctx.fillStyle = "rgba(255,255,255," + k + ")";
    ctx.fillRect(x - 1, y - 1, 3, 3);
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
/* Le HUD change a l'impact : un bref eclat sur l'Armure et sur la barre. */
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
  const p = key === "propose";
  const hit = p ? IMPACT : 0;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  if (p) { drawSky(ctx, rel); drawRing(ctx, rel); drawShineBehind(ctx, rel); }
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  if (p) { drawShineOver(ctx, rel); drawBlessing(ctx, rel); drawColumn(ctx, rel); }
  ctx.drawImage(rel >= hit ? IMG.hero_hud_apres : IMG.hero_hud, 0, 0);
  if (p) {
    drawFallMotes(ctx, rel);
    drawBurst(ctx, rel);
    drawRising(ctx, rel);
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
  }))).then(buildShine);
}

const TIMES = { attack: ATTACK0, drop: DROP, impact: IMPACT, hold: HOLD, fade: FADE, end: END, shine: SHINE_IN };
return { load, render, CYCLE, TIMES };
})();
