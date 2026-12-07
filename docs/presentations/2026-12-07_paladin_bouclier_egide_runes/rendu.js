/* Le moteur de la maquette de l'Egide durable en runes bleues (2026-12-07) : la majeure du Bouclier sacre en couche
   sur la colonne divine validee, apres le retour du proprietaire (le dome de la premiere maquette est mis de cote).
   La sequence de base est recopiee telle quelle de la maquette de la lueur divine (le ciel, la colonne de 132 px,
   l'impact, le soin, le Paladin qui brille). La couche reprend l'element du cercle de runes de Consecration, avec
   d'autres parametres : un anneau bleu armure, a l'exterieur du cercle orange, qui tourne en sens inverse. Il s'ouvre
   a l'impact et reste tant que dure armor_regen ; au debut de chacun des deux tours suivants, ses runes flamboient,
   des grains bleus montent au Paladin et donnent +3 Armure ; apres le second, il se referme.
   Scenes : "base", "majeure", "tour1", "tour2", "cumul" (Consecration et l'Egide ensemble), "cumul_tour1".
   La page (index.html) et la table de montage de la video (video.html) le partagent. Les valeurs du jeu sont citees
   dans le pied de index.html ; le reste est propose. */
window.EgideRendu = (() => {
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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_apres", "hero_hud_tour0", "hero_hud_tour3",
  "hero_hud_puissance", "hero_hud_tour0_puissance", "hero_hud_tour3_puissance", "sprites/kobold", "sprites/gobelin",
  "sprites/rat", "sprites/paladin"];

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

/* ---- 5. Les cercles de runes au sol : UN element du moteur, runeCircle, parametre. Consecration le pose avec ses
   valeurs (validees le 07/12 : rayon 118 px, orange, sens horaire), l'Egide durable avec les siennes : un anneau
   exterieur, plus grand, bleu armure, qui tourne en sens inverse. Une ellipse en perspective (aplatie a 0,26, comme le
   cercle d'impact de la base), deux traits, des runes de pixels entre les deux (un pixel de rune fait 3 x 2 px), une
   lueur aplatie. Traits et runes peints (pas additifs), pour garder leur couleur sur l'herbe ; seule la lueur s'ajoute.
   Dessines avant le sprite du Paladin : ils ne masquent ni ses pieds ni son HUD. ---- */
const MIGHT = "255,150,46", MIGHT_HOT = "255,222,160";
const BLUE = "64,196,255", BLUE_HOT = "190,236,255";
const RY = 0.26, CY = FEET - 6;                  // l'aplatissement, le centre au sol
const SPIN = 2 * Math.PI / 24;                   // un tour en 24 s
const OPEN = 0.35, SETTLE = 0.9, CLOSE = 0.6;    // les temps du cercle de Consecration, repris tels quels
const RUNES = [
  ["..#..", ".###.", "..#..", "..#..", ".#.#."],
  ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
  ["###..", "#....", "###..", "..#..", "..###"],
  ["..#..", ".#.#.", "#...#", ".#.#.", "..#.."],
  ["#.#.#", "#.#.#", "#####", "..#..", "..#.."],
  [".###.", "#...#", "..#..", "..#..", ".###."],
];
/* Les deux jeux de parametres. r0 : le rayon d'ou il s'ouvre et ou il se referme ; wave : l'onde d'ouverture, en
   part du rayon. L'Egide s'ouvre et se referme au-dela du cercle de Consecration : elle ne le traverse jamais. */
const CIRCLES = {
  consecration: { rx: 118, r0: 20, spin: 1, runes: 12, glyph0: 0, line: MIGHT, inner: "255,214,120", hot: MIGHT_HOT,
    glow: MIGHT, wave: [0.6, 1.35] },
  aegis: { rx: 196, r0: 150, spin: -1, runes: 16, glyph0: 3, line: BLUE, inner: BLUE_HOT, hot: BLUE_HOT,
    glow: BLUE, wave: [0.82, 1.2] },
};
/* L'etat d'un cercle : open = temps depuis l'impact ; close = temps depuis la fin du statut (ou null) ; pulse (0..1)
   = l'eclat d'un debut de tour, quand le statut agit. */
function circleState(C, open, close, pulse) {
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
  return { C, rx: lerp(C.r0, C.rx, size), size, flare: Math.max(flare, 0.8 * (pulse || 0)), pulse: pulse || 0, lit, level };
}
function runePos(st, i, time) {
  const C = st.C, th = i / C.runes * 2 * Math.PI + C.spin * time * SPIN;
  return [X + Math.cos(th) * st.rx * 0.89, CY + Math.sin(th) * st.rx * RY * 0.89, th];
}
function runeAt(ctx, glyph, x, y, a, color) {
  ctx.fillStyle = "rgba(" + color + "," + a + ")";
  for (let r = 0; r < glyph.length; r++) {
    for (let c = 0; c < glyph[r].length; c++) {
      if (glyph[r][c] === "#") ctx.fillRect(Math.round(x + (c - 2) * 3 - 1), Math.round(y + (r - 2) * 2 - 1), 3, 2);
    }
  }
}
function drawCircle(ctx, st, time) {
  if (!st) return;
  const C = st.C, rx = st.rx, ry = rx * RY;
  const breath = 0.5 + 0.5 * Math.sin(time * 2 * Math.PI / 2.2);
  const rest = (0.55 + 0.12 * breath) * st.level;      // le repos : faible, il respire en 2,2 s
  const a = Math.min(1, rest + 0.45 * st.flare);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(X, CY); ctx.scale(1, RY * 1.15);
  glow(ctx, 0, 0, rx * 1.15, C.glow, (0.16 + 0.05 * breath) * st.level + 0.3 * st.flare);
  ctx.restore();
  if (st.pulse > 0) {                                  // le debut de tour : chaque rune flamboie
    for (let i = 0; i < C.runes; i++) {
      const [x, y] = runePos(st, i, time);
      glow(ctx, x, y - 4, 16, C.hot, 0.55 * st.pulse);
    }
  }
  ctx.globalCompositeOperation = "source-over";
  ctx.lineWidth = 2;
  ctx.strokeStyle = "rgba(" + C.line + "," + 0.9 * a + ")";
  ctx.beginPath(); ctx.ellipse(X, CY, rx, ry, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.strokeStyle = "rgba(" + C.inner + "," + 0.55 * a + ")";
  ctx.beginPath(); ctx.ellipse(X, CY, rx * 0.78, ry * 0.78, 0, 0, Math.PI * 2); ctx.stroke();
  for (let i = 0; i < C.runes; i++) {
    if (i / C.runes >= st.lit) continue;
    const [x, y, th] = runePos(st, i, time);
    const back = Math.sin(th) < 0 ? 0.6 : 1;           // celles du fond, derriere ses pieds, plus faibles
    const born = cl((st.lit - i / C.runes) * C.runes); // la rune qui vient de s'allumer est claire un instant
    const hot = born < 1 || st.flare > 0.5;
    runeAt(ctx, RUNES[(i + C.glyph0) % RUNES.length], x, y, Math.min(1, a * back + 0.5 * st.flare), hot ? C.hot : C.line);
    if (st.pulse > 0.15) {                             // la flamme de la rune : une colonne de pixels qui monte
      const h = Math.round(4 + 10 * st.pulse * (0.6 + 0.4 * Math.sin(i * 2.1 + time * 18)));
      ctx.fillStyle = "rgba(" + C.hot + "," + 0.8 * st.pulse + ")";
      ctx.fillRect(Math.round(x) - 1, Math.round(y) - 6 - h, 2, h);
    }
  }
  ctx.restore();
}
/* Quelques braises qui montent des runes, tant que le cercle tient, dans sa couleur. */
function drawEmbers(ctx, st, time, seed) {
  if (!st || st.flare > 0.6) return;
  const C = st.C;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 0; k < 5; k++) {
    const r = rng(seed + k), period = 1.6 + r() * 0.9, ph = r();
    const cyc = (time / period + ph), n = Math.floor(cyc), u = cyc - n;
    const r2 = rng(seed + 400 + k * 31 + n);
    const th = r2() * 2 * Math.PI + C.spin * time * SPIN;
    const x = X + Math.cos(th) * st.rx * 0.89, y0 = CY + Math.sin(th) * st.rx * RY * 0.89;
    ctx.fillStyle = "rgba(" + (k % 2 ? C.line : C.hot) + "," + Math.sin(Math.PI * u) * 0.8 * st.level + ")";
    ctx.fillRect(Math.round(x + Math.sin(u * 6 + k) * 2), Math.round(y0 - u * 34), 2, 2);
  }
  ctx.restore();
}
/* A l'ouverture : une onde qui part du cercle et s'ouvre, une seule fois. */
function drawOpenWave(ctx, C, open) {
  if (open < 0 || open > 0.5) return;
  const k = ease.outCubic(open / 0.5), rx = lerp(C.rx * C.wave[0], C.rx * C.wave[1], k);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + C.line + "," + 0.6 * (1 - ease.in(open / 0.5)) + ")";
  ctx.lineWidth = 3;
  ctx.beginPath(); ctx.ellipse(X, CY, rx, rx * RY, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* A la fermeture de l'Egide : un dernier eclat le long de l'anneau, la ou il s'eteint (au-dela du cercle orange). */
function drawCloseFlash(ctx, C, close) {
  const u = close - CLOSE * 0.7;
  if (close < 0 || u < 0 || u > 0.35) return;
  const k = ease.out(u / 0.35), rx = lerp(C.r0, C.r0 + 26, k);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + C.hot + "," + 0.75 * (1 - ease.in(u / 0.35)) + ")";
  ctx.lineWidth = 3;
  ctx.beginPath(); ctx.ellipse(X, CY, rx, rx * RY, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* Le debut de tour : des grains bleus montent des runes jusqu'a la poitrine du Paladin, ou l'Armure arrive. */
const TURN_AT = 0.5, PULSE_AT = 0.7, GAIN_AT = 0.82, BREAK_AT = 1.35;  // depuis le debut du tour
function pulseEnv(u) {
  if (u < 0) return 0;
  const up = GAIN_AT - PULSE_AT;
  if (u < up) return ease.out(u / up);
  return 1 - ease.inOut(cl((u - up) / 0.55));
}
function drawRise(ctx, st, rel, time) {
  if (!st || rel < PULSE_AT - 0.04 || rel > GAIN_AT + 0.05) return;
  const r = rng(23), chest = [X, CHEST + 20];
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 24; i++) {
    const [x0, y0] = runePos(st, i % st.C.runes, time);
    const delay = r() * 0.05, sz = r() < 0.4 ? 3 : 2, bend = (r() - 0.5) * 60;
    const u = seg(rel, PULSE_AT - 0.04 + delay, GAIN_AT - PULSE_AT + 0.04 - delay);
    if (u <= 0 || u >= 1) continue;
    const v = ease.in(u);
    const q = [lerp(x0, chest[0], v) + bend * Math.sin(Math.PI * u), lerp(y0, chest[1], v)];
    glow(ctx, q[0], q[1], 8, BLUE, 0.4);
    ctx.fillStyle = i % 4 ? "rgb(" + BLUE_HOT + ")" : "rgb(255,255,255)";
    ctx.fillRect(Math.round(q[0] - sz / 2), Math.round(q[1] - sz / 2), sz, sz);
  }
  glow(ctx, chest[0], chest[1], lerp(30, 90, ease.out(seg(rel, GAIN_AT, 0.25))), BLUE_HOT,
    rel >= GAIN_AT ? 0.35 * (1 - ease.in(seg(rel, GAIN_AT, 0.25))) : 0);
  ctx.restore();
}

/* ---- 6. Les languettes (status_tabs.dart) : sur le flanc gauche, ou vont les bonus ; 36 x 46 px, le panneau des
   ornements (#14141E, liseré or #766734 de 2 px, rayon 6), l'emoji en haut, la valeur dessous en vert ; une languette
   tous les 52 px (heroTabPitch). ---- */
const TAB = { x: 830, y: 680, w: 36, h: 46, pitch: 52 };
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
/* tin = temps depuis son apparition ; tout = temps depuis son depart (ou null) ; lit = l'eclat quand le statut agit. */
function drawTab(ctx, emoji, value, slot, color, tin, tout, lit) {
  if (tin < 0) return;
  let s = lerp(0.5, 1, ease.bounceOut(cl(tin / 0.25))), a = cl(tin / 0.08), dx = 0;
  if (tout !== null && tout >= 0) {
    const u = cl(tout / 0.3);
    a *= 1 - ease.in(u); dx = -14 * ease.in(u);
    if (u >= 1) return;
  }
  const cx = TAB.x + TAB.w / 2 + dx, cy = TAB.y + TAB.pitch * slot + TAB.h / 2;
  ctx.save();
  ctx.globalAlpha = a;
  ctx.translate(cx, cy); ctx.scale(s, s); ctx.translate(-TAB.w / 2, -TAB.h / 2);
  roundRect(ctx, 0, 0, TAB.w, TAB.h, 6);
  ctx.fillStyle = "rgba(20,20,30," + 235 / 255 + ")";
  ctx.fill();
  roundRect(ctx, 1, 1, TAB.w - 2, TAB.h - 2, 5);
  ctx.lineWidth = 2; ctx.strokeStyle = "#766734"; ctx.stroke();
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.font = "19px 'Segoe UI Emoji', 'Apple Color Emoji', 'Noto Color Emoji', sans-serif";
  ctx.fillStyle = "#fff";
  ctx.fillText(emoji, 18, 15);
  ctx.font = "bold 14px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 3; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(value, 18, 35);
  ctx.fillStyle = "#69F0AE";
  ctx.fillText(value, 18, 35);
  ctx.restore();
  const g = Math.max(tin < 0.3 ? 0.5 * (1 - tin / 0.3) : 0, lit || 0);
  if (g > 0) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    glow(ctx, cx, cy, 40, color, g);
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
/* Le HUD change : un bref eclat sur l'Armure ; a l'impact, sur la barre (le soin) ; avec Consecration, sur la Puissance. */
function drawHudFlash(ctx, u, bar, might) {
  if (u < 0 || u > 0.25) return;
  const a = 0.6 * (1 - u / 0.25);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.fillStyle = "rgba(160,230,255," + a + ")";
  ctx.fillRect(946, 539, 40, 22);
  if (bar) {
    ctx.fillStyle = "rgba(170,255,200," + a * 0.7 + ")";
    ctx.fillRect(853, 574, 214, 16);
  }
  if (might) {
    ctx.fillStyle = "rgba(255,200,120," + a + ")";
    ctx.fillRect(902, 539, 36, 22);
  }
  ctx.restore();
}

/* ---- Les scenes. "base" : la signature validee. "majeure" : avec l'Egide. "cumul" : avec Consecration et l'Egide.
   "tour1", "tour2" : les debuts de tour de l'Egide seule ; "cumul_tour1" : un debut de tour dans le cumul (seule
   l'Egide agit). Dans les debuts de tour, les cercles sont poses depuis longtemps : leur temps continue (LATER). ---- */
const CYCLES = { base: CYCLE, majeure: CYCLE, cumul: CYCLE, tour1: 2.6, tour2: 3.0, cumul_tour1: 2.6 };
const LATER = 6;
function renderTurn(ctx, key, rel) {
  const last = key === "tour2", cumul = key === "cumul_tour1";
  const time = rel + LATER;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  const env = pulseEnv(rel - PULSE_AT);
  const close = last ? rel - BREAK_AT : null;
  const aegis = circleState(CIRCLES.aegis, LATER, close, env);
  if (cumul) {
    const holy = circleState(CIRCLES.consecration, LATER, null, 0);
    drawCircle(ctx, holy, time); drawEmbers(ctx, holy, time, 300);
  }
  drawCircle(ctx, aegis, time); drawEmbers(ctx, aegis, time, 600);
  if (last) drawCloseFlash(ctx, CIRCLES.aegis, close);
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawRise(ctx, aegis, rel, time);
  const zero = rel >= TURN_AT && rel < GAIN_AT;
  const hud = cumul ? (zero ? IMG.hero_hud_tour0_puissance : IMG.hero_hud_tour3_puissance)
    : rel < TURN_AT && !last ? IMG.hero_hud_apres : zero ? IMG.hero_hud_tour0 : IMG.hero_hud_tour3;
  ctx.drawImage(hud, 0, 0);
  const lit = rel >= GAIN_AT ? 0.45 * (1 - ease.out(seg(rel, GAIN_AT, 0.3))) : 0;
  if (cumul) drawTab(ctx, "⚡", "2", 0, MIGHT, 9, null, 0);
  drawTab(ctx, "\u{1F6E1}\u{FE0F}", "3", cumul ? 1 : 0, BLUE, 9, last ? rel - BREAK_AT : null, lit);
  drawHudFlash(ctx, rel - GAIN_AT, false, false);
  ctx.drawImage(IMG.front, 0, 0);
  drawFloat(ctx, PILE_TOP, rel - GAIN_AT, "+3", ARMOR, last ? 3 : 2);
}

function render(ctx, key, t) {
  if (key === "tour1" || key === "tour2" || key === "cumul_tour1") { renderTurn(ctx, key, t); return; }
  const rel = t - ATTACK0, open = rel - IMPACT;
  const aegisOn = key !== "base", holyOn = key === "cumul";
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  drawSky(ctx, rel); drawRing(ctx, rel);
  if (holyOn) {
    const holy = circleState(CIRCLES.consecration, open, null, 0);
    drawCircle(ctx, holy, rel); drawEmbers(ctx, holy, rel, 300); drawOpenWave(ctx, CIRCLES.consecration, open);
  }
  if (aegisOn) {
    const aegis = circleState(CIRCLES.aegis, open, null, 0);
    drawCircle(ctx, aegis, rel); drawEmbers(ctx, aegis, rel, 600); drawOpenWave(ctx, CIRCLES.aegis, open);
  }
  drawShineBehind(ctx, rel);
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawShineOver(ctx, rel); drawBlessing(ctx, rel); drawColumn(ctx, rel);
  ctx.drawImage(rel < IMPACT ? IMG.hero_hud : holyOn ? IMG.hero_hud_puissance : IMG.hero_hud_apres, 0, 0);
  if (holyOn) drawTab(ctx, "⚡", "2", 0, MIGHT, open, null, 0);
  if (aegisOn) drawTab(ctx, "\u{1F6E1}\u{FE0F}", "3", holyOn ? 1 : 0, BLUE, open, null, 0);
  drawFallMotes(ctx, rel);
  drawBurst(ctx, rel);
  drawRising(ctx, rel);
  drawPress(ctx, rel);
  drawHudFlash(ctx, rel - IMPACT, true, holyOn);
  ctx.drawImage(IMG.front, 0, 0);
  drawFloat(ctx, PILE_TOP, rel - IMPACT, "+8", ARMOR, 0);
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
  open: OPEN, settle: SETTLE, close: CLOSE, turn: TURN_AT, pulse: PULSE_AT, gain: GAIN_AT, brk: BREAK_AT };
return { load, render, CYCLE, CYCLES, TIMES, CIRCLES };
})();
