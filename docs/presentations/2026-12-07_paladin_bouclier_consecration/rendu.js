/* Le moteur de la maquette de la Consecration (2026-12-07) : le Bouclier sacre valide le 07/12 (la colonne divine de
   132 px, le Paladin qui brille tant que le bonus tient), plus la couche de la majeure Consecration, « Gagne 2 Puissance
   pendant 2 tours ». La couche ne remplace rien : quand la colonne touche le sol, un cercle de runes consacre s'ouvre
   au sol sous les pieds du Paladin et reste, faible, ses runes tournant lentement, tant qu'il a la Puissance ; la
   languette de la Puissance apparait sur son flanc gauche. Quand la Puissance expire, le cercle se referme et s'eteint.
   Scenes : "base" (la signature validee), "majeure" (avec la couche), "fin" (deux tours plus tard, la Puissance
   expire). La page (index.html) et la table de montage de la video (video.html) le partagent. La colonne et le brillant
   sont repris tels quels de la maquette de la lueur divine ; le cercle et la languette sont proposes. */
window.ConsecrationRendu = (() => {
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

/* La ligne de temps de la base, en secondes depuis l'appui (inchangee). */
const DROP = 0.06;             // la colonne part du haut de l'ecran
const IMPACT = 0.16;           // elle touche le sol sous le Paladin : l'Armure, le soin, et la Puissance
const HOLD = 0.14;             // elle tient, pleine, apres l'impact
const FADE = 0.45;             // puis s'amincit et s'efface
const END = 1.10;
const SHINE_IN = IMPACT + HOLD; // le Paladin se met a briller quand la colonne commence a s'effacer
/* La couche : le cercle s'ouvre a l'impact de la base, se dessine en OPEN, brille fort puis se pose en SETTLE. */
const OPEN = 0.35;
const SETTLE = 0.9;
const ATTACK0 = 0.5;
const CYCLE = 3.4;
/* La scene "fin" : deux tours plus tard, le cercle est pose ; la Puissance expire a EXPIRE, et le cercle se referme. */
const EXPIRE = 1.2;
const CLOSE = 0.6;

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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_apres", "hero_hud_puissance", "sprites/kobold", "sprites/gobelin", "sprites/rat",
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

/* ---- La couche Consecration : le cercle de runes au sol. Une ellipse en perspective (le rapport de l'ellipse du
   cercle d'impact de la base), deux traits, l'exterieur orange (orangeAccent, la couleur de la Puissance), l'interieur
   d'or chaud ; entre les deux, douze runes de pixels, posees a plat sur le sol (un pixel de rune fait 3 x 2 px), qui
   tournent lentement ; une lueur douce, aplatie. Les traits et les runes sont peints (pas additifs), pour garder leur
   orange sur l'herbe ; seule la lueur s'ajoute a la lumiere. Dessine avant le sprite du Paladin : il ne masque ni ses pieds ni son
   HUD. ---- */
const MIGHT = "255,150,46", MIGHT_HOT = "255,222,160";
const RX = 118, RY = 0.26, CY = FEET - 6;       // le rayon, l'aplatissement, le centre au sol
const SPIN = 2 * Math.PI / 24;                   // un tour en 24 s
const RUNES = [
  ["..#..", ".###.", "..#..", "..#..", ".#.#."],
  ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
  ["###..", "#....", "###..", "..#..", "..###"],
  ["..#..", ".#.#.", "#...#", ".#.#.", "..#.."],
  ["#.#.#", "#.#.#", "#####", "..#..", "..#.."],
  [".###.", "#...#", "..#..", "..#..", ".###."],
];
const N_RUNES = 12;
/* L'etat du cercle a l'instant : rayon (0..1), eclat (0..1, au-dessus du repos), part de runes allumees, et le repos
   (l'intensite posee). open = temps depuis l'impact ; close = temps depuis l'expiration (ou null). */
function circleState(open, close) {
  if (open < 0) return null;
  let size = ease.outCubic(cl(open / OPEN));
  let lit = cl(open / OPEN);                     // les runes s'allument une a une, quand le trait passe
  const flare = 1 - ease.inOut(seg(open, 0.15, SETTLE));
  let level = 1;
  if (close !== null && close >= 0) {
    const u = cl(close / CLOSE);
    size *= 1 - ease.in(u);
    lit = Math.min(lit, 1 - u * 1.4);
    level = 1 - ease.in(u);
    if (u >= 1) return null;
  }
  return { size, flare, lit, level };
}
function runeAt(ctx, glyph, x, y, a, hot) {
  ctx.fillStyle = "rgba(" + (hot ? MIGHT_HOT : MIGHT) + "," + a + ")";
  for (let r = 0; r < glyph.length; r++) {
    for (let c = 0; c < glyph[r].length; c++) {
      if (glyph[r][c] === "#") ctx.fillRect(Math.round(x + (c - 2) * 3 - 1), Math.round(y + (r - 2) * 2 - 1), 3, 2);
    }
  }
}
function drawCircle(ctx, st, time) {
  if (!st) return;
  const rx = lerp(20, RX, st.size), ry = rx * RY;
  const breath = 0.5 + 0.5 * Math.sin(time * 2 * Math.PI / 2.2);
  const rest = (0.55 + 0.12 * breath) * st.level;      // le repos : faible, il respire en 2,2 s
  const a = Math.min(1, rest + 0.45 * st.flare);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  /* la lueur aplatie */
  ctx.save();
  ctx.translate(X, CY); ctx.scale(1, RY * 1.15);
  glow(ctx, 0, 0, rx * 1.15, MIGHT, (0.16 + 0.05 * breath) * st.level + 0.3 * st.flare);
  ctx.restore();
  ctx.globalCompositeOperation = "source-over";
  /* les deux traits */
  ctx.lineWidth = 2;
  ctx.strokeStyle = "rgba(" + MIGHT + "," + 0.9 * a + ")";
  ctx.beginPath(); ctx.ellipse(X, CY, rx, ry, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.strokeStyle = "rgba(" + GOLD + "," + 0.55 * a + ")";
  ctx.lineWidth = 2;
  ctx.beginPath(); ctx.ellipse(X, CY, rx * 0.78, ry * 0.78, 0, 0, Math.PI * 2); ctx.stroke();
  /* les runes, entre les deux traits ; celles du fond (derriere ses pieds) plus faibles */
  const turn = time * SPIN;
  for (let i = 0; i < N_RUNES; i++) {
    if (i / N_RUNES >= st.lit) continue;
    const th = i / N_RUNES * 2 * Math.PI + turn;
    const x = X + Math.cos(th) * rx * 0.89, y = CY + Math.sin(th) * ry * 0.89;
    const back = Math.sin(th) < 0 ? 0.6 : 1;
    const born = cl((st.lit - i / N_RUNES) * N_RUNES);   // la rune qui vient de s'allumer est blanche un instant
    runeAt(ctx, RUNES[i % RUNES.length], x, y, Math.min(1, a * back + 0.5 * st.flare), born < 1 || st.flare > 0.5);
  }
  ctx.restore();
}
/* Quelques braises qui montent des runes, tant que le cercle tient : trois ou quatre a la fois, orange. */
function drawEmbers(ctx, st, time) {
  if (!st || st.flare > 0.6) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 0; k < 5; k++) {
    const r = rng(300 + k), period = 1.6 + r() * 0.9, ph = r();
    const cyc = (time / period + ph), n = Math.floor(cyc), u = cyc - n;
    const r2 = rng(700 + k * 31 + n);
    const th = r2() * 2 * Math.PI + time * SPIN;
    const x = X + Math.cos(th) * RX * st.size * 0.89, y0 = CY + Math.sin(th) * RX * RY * st.size * 0.89;
    ctx.fillStyle = "rgba(" + (k % 2 ? MIGHT : MIGHT_HOT) + "," + Math.sin(Math.PI * u) * 0.8 * st.level + ")";
    ctx.fillRect(Math.round(x + Math.sin(u * 6 + k) * 2), Math.round(y0 - u * 34), 2, 2);
  }
  ctx.restore();
}
/* A l'ouverture : un anneau orange qui part du cercle et s'ouvre, une seule fois. */
function drawOpenWave(ctx, open) {
  if (open < 0 || open > 0.5) return;
  const k = ease.outCubic(open / 0.5), rx = lerp(RX * 0.6, RX * 1.35, k);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + MIGHT + "," + 0.6 * (1 - ease.in(open / 0.5)) + ")";
  ctx.lineWidth = 3;
  ctx.beginPath(); ctx.ellipse(X, CY, rx, rx * RY, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* A la fermeture : un eclat au centre, quand le cercle se referme sur lui-meme. */
function drawCloseSpark(ctx, close) {
  const u = close - CLOSE * 0.75;
  if (close < 0 || u < 0 || u > 0.35) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(X, CY); ctx.scale(1, 0.4);
  glow(ctx, 0, 0, lerp(16, 46, ease.out(u / 0.35)), MIGHT_HOT, 0.6 * (1 - ease.in(u / 0.35)));
  ctx.restore();
  ctx.restore();
}

/* ---- La languette de la Puissance (status_tabs.dart) : sur le flanc gauche du heros, ou vont les bonus ; 36 x 46 px,
   le panneau des ornements (#14141E, liseré or #766734 de 2 px, rayon 6), l'emoji en haut, la valeur dessous, verte
   (le ton des bonus). Place : le bord gauche de la silhouette moins 44 px, 70 px sous le haut du casque. ---- */
const TAB = { x: 830, y: 680, w: 36, h: 46 };
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
/* in = temps depuis son apparition ; out = temps depuis l'expiration (ou null). */
function drawTab(ctx, tin, tout) {
  if (tin < 0) return;
  let s = lerp(0.5, 1, ease.bounceOut(cl(tin / 0.25))), a = cl(tin / 0.08), dx = 0;
  if (tout !== null && tout >= 0) {
    const u = cl(tout / 0.3);
    a *= 1 - ease.in(u); dx = -14 * ease.in(u);
    if (u >= 1) return;
  }
  const cx = TAB.x + TAB.w / 2 + dx, cy = TAB.y + TAB.h / 2;
  ctx.save();
  ctx.globalAlpha = a;
  ctx.translate(cx, cy); ctx.scale(s, s); ctx.translate(-TAB.w / 2, -TAB.h / 2);
  roundRect(ctx, 0, 0, TAB.w, TAB.h, 6);
  ctx.fillStyle = "rgba(20,20,30," + 235 / 255 + ")";
  ctx.fill();
  roundRect(ctx, 1, 1, TAB.w - 2, TAB.h - 2, 5);
  ctx.lineWidth = 2; ctx.strokeStyle = "#766734"; ctx.stroke();
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.font = "20px 'Segoe UI Emoji', 'Apple Color Emoji', sans-serif";
  ctx.fillStyle = "#fff";
  ctx.fillText("⚡", 18, 15);
  ctx.font = "bold 14px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 3; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText("2", 18, 35);
  ctx.fillStyle = "#69F0AE";
  ctx.fillText("2", 18, 35);
  ctx.restore();
  /* a l'apparition : un bref eclat ambre derriere elle */
  if (tin < 0.3) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    glow(ctx, cx, cy, 40, MIGHT, 0.5 * (1 - tin / 0.3));
    ctx.restore();
  }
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
/* Le HUD change a l'impact : un bref eclat sur l'Armure et sur la barre ; avec la couche, aussi sur la Puissance. */
function drawHudFlash(ctx, u, might) {
  if (u < 0 || u > 0.25) return;
  const a = 0.6 * (1 - u / 0.25);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.fillStyle = "rgba(160,230,255," + a + ")";
  ctx.fillRect(946, 539, 40, 22);
  ctx.fillStyle = "rgba(170,255,200," + a * 0.7 + ")";
  ctx.fillRect(853, 574, 214, 16);
  if (might) {
    ctx.fillStyle = "rgba(255,200,120," + a + ")";
    ctx.fillRect(902, 539, 36, 22);
  }
  ctx.restore();
}

function render(ctx, key, t) {
  const fin = key === "fin", layer = key !== "base";
  /* "fin" : deux tours plus tard ; tout est pose depuis longtemps, la Puissance expire a EXPIRE */
  const rel = fin ? 5 + t : t - ATTACK0;
  const close = fin ? t - EXPIRE : null;
  const open = rel - IMPACT;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  if (!fin) { drawSky(ctx, rel); drawRing(ctx, rel); }
  if (layer) {
    const st = circleState(open, close);
    drawCircle(ctx, st, rel);
    drawEmbers(ctx, st, rel);
    if (!fin) drawOpenWave(ctx, open);
    if (fin) drawCloseSpark(ctx, close);
  }
  drawShineBehind(ctx, rel);
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawShineOver(ctx, rel);
  if (!fin) { drawBlessing(ctx, rel); drawColumn(ctx, rel); }
  const mightOn = layer && rel >= IMPACT && !(fin && close >= 0.15);
  ctx.drawImage(rel < IMPACT ? IMG.hero_hud : mightOn ? IMG.hero_hud_puissance : IMG.hero_hud_apres, 0, 0);
  if (layer) drawTab(ctx, open, close);
  if (!fin) {
    drawFallMotes(ctx, rel);
    drawBurst(ctx, rel);
    drawRising(ctx, rel);
    drawPress(ctx, rel);
    drawHudFlash(ctx, rel - IMPACT, layer);
  }
  ctx.drawImage(IMG.front, 0, 0);
  if (!fin) drawFloat(ctx, PILE_TOP, rel - IMPACT, "+8", ARMOR, 0);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(buildShine);
}

const TIMES = { attack: ATTACK0, drop: DROP, impact: IMPACT, hold: HOLD, fade: FADE, end: END, shine: SHINE_IN,
  open: OPEN, settle: SETTLE, expire: EXPIRE, close: CLOSE };
return { load, render, CYCLE, TIMES };
})();
