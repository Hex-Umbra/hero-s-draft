/* Le moteur de la maquette de l'Egide durable (2026-12-07) : la majeure du Bouclier sacre en couche sur la colonne
   divine validee. La sequence de base est recopiee telle quelle de la maquette de la lueur divine (le ciel, la colonne
   de 132 px, l'impact, le soin, le Paladin qui brille). La couche ajoute un etat du heros, lie au statut armor_regen :
   quand la colonne s'efface, une part de sa lumiere coule de part et d'autre du Paladin et reste en un dome
   translucide autour de son corps, bleu armure et un peu d'or, ouvert en bas. Au debut de chacun des deux tours
   suivants, le statut agit : le dome pulse et donne +3 Armure ; au second, il se fend et retombe en grains.
   Scenes : "base" (le Bouclier sacre valide), "majeure" (avec la couche), "tour1" et "tour2" (les debuts de tour).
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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_apres", "hero_hud_tour0", "hero_hud_tour3", "sprites/kobold",
  "sprites/gobelin", "sprites/rat", "sprites/paladin"];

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

/* ---- 5. La couche de l'Egide durable : le dome. Un etat du heros, lie au statut armor_regen, et non une etape de
   la sequence de base. Une demi-ellipse autour du corps du Paladin, ouverte en bas : son bord s'efface sur les 90
   derniers pixels, pour ne jamais toucher le sol. Un lisere net de 2 px bleu clair, un fil d'or en haut, un voile
   presque transparent, un reflet qui court le long du bord en 2,4 s, des scintillements sur sa surface. ---- */
const DOME = { cx: X, base: 948, rx: 132, ry: 350, m: 44 };
const BLUE = "64,196,255", BLUE_HOT = "190,236,255";
const FORM_AT = IMPACT + HOLD + 0.04;  // la colonne commence a s'effacer : sa lumiere coule de part et d'autre
const FORM = 0.36;                     // le dome est ferme a 0,70 s
const TURN_AT = 0.5, PULSE_AT = 0.7, GAIN_AT = 0.82, BREAK_AT = 1.35;  // les debuts de tour, depuis le debut du tour
const CYCLES = { base: CYCLE, majeure: CYCLE, tour1: 2.6, tour2: 3.0 };
const TAB = { x: 830, y: 680, w: 36, h: 46 };  // la languette : flanc gauche, 44 px avant la silhouette, 70 px sous le casque
const DC = document.createElement("canvas");
DC.width = 2 * (DOME.rx + DOME.m); DC.height = DOME.ry + 2 * DOME.m;
const DX = DC.getContext("2d");
const OX = DOME.rx + DOME.m, OY = DOME.ry + DOME.m;  // le pied du dome, dans DC
const TWINKLES = (() => {
  const r = rng(61), pts = [];
  for (let i = 0; i < 11; i++) {
    const phi = Math.PI * (1.12 + 0.76 * r()), k = 0.78 + 0.2 * r();
    pts.push([Math.cos(phi) * DOME.rx * k, Math.sin(phi) * DOME.ry * k, 1.3 + r() * 1.2, r()]);
  }
  return pts;
})();
const arcAt = (phi, s) => [DOME.cx + Math.cos(phi) * DOME.rx * (s || 1), DOME.base + Math.sin(phi) * DOME.ry * (s || 1)];
function arc(x, phi0, phi1, rx, ry) {
  x.beginPath(); x.ellipse(OX, OY, rx || DOME.rx, ry || DOME.ry, 0, phi0, phi1);
}
/* o : reveal (0..1, le bord qui coule depuis le sommet), level (0..1), bright (0..1, le pulse), ripple (0..1, l'onde du
   pulse), time (pour le reflet et les scintillements), scale (le resserrement du pulse). */
function drawDome(ctx, o) {
  if (o.level <= 0.01) return;
  const apex = 1.5 * Math.PI, th = (Math.PI / 2) * o.reveal, L = o.level, B = o.bright || 0;
  const x = DX;
  x.clearRect(0, 0, DC.width, DC.height);
  x.globalCompositeOperation = "lighter";
  x.lineCap = "round";
  if (o.reveal >= 1) {  // le voile, presque transparent
    const fill = 0.05 * L * (1 + 1.2 * B);
    arc(x, Math.PI, 2 * Math.PI); x.closePath();
    x.fillStyle = "rgba(" + BLUE + "," + fill + ")"; x.fill();
  }
  for (const [w, a] of [[20, 0.07], [9, 0.14]]) {  // la lueur douce du bord
    arc(x, apex - th, apex + th);
    x.strokeStyle = "rgba(" + BLUE + "," + Math.min(1, a * L * (1 + 1.6 * B)) + ")"; x.lineWidth = w; x.stroke();
  }
  arc(x, apex - th, apex + th);  // le lisere net
  x.strokeStyle = "rgba(" + BLUE_HOT + "," + Math.min(1, 0.85 * L * (1 + 0.6 * B)) + ")"; x.lineWidth = 2; x.stroke();
  const g = Math.min(th, 0.6);  // le fil d'or, en haut
  arc(x, apex - g, apex + g, DOME.rx - 4, DOME.ry - 4);
  x.strokeStyle = "rgba(" + GOLD + "," + 0.55 * L + ")"; x.lineWidth = 1; x.stroke();
  if (o.reveal >= 1) {
    const phi = Math.PI + Math.PI * (((o.time || 0) / 2.4) % 1);  // le reflet qui court le long du bord
    arc(x, phi - 0.1, phi + 0.1);
    x.strokeStyle = "rgba(255,255,255," + 0.55 * L + ")"; x.lineWidth = 3; x.stroke();
    const p = [OX + Math.cos(phi) * DOME.rx, OY + Math.sin(phi) * DOME.ry];
    glow(x, p[0], p[1], 18, BLUE_HOT, 0.4 * L);
    for (const [tx, ty, period, phase] of TWINKLES) {  // les scintillements
      const v = ((((o.time || 0) / period) + phase) % 1) / 0.35;
      if (v > 1) continue;
      const k = Math.sin(v * Math.PI) * L, len = Math.round(1 + 3 * k);
      x.fillStyle = "rgba(" + BLUE_HOT + "," + k + ")";
      x.fillRect(Math.round(OX + tx) - len, Math.round(OY + ty), 2 * len + 1, 1);
      x.fillRect(Math.round(OX + tx), Math.round(OY + ty) - len, 1, 2 * len + 1);
    }
  } else {
    for (const s of [-1, 1]) {  // les deux fronts de lumiere qui descendent
      const phi = apex + s * th, p = [OX + Math.cos(phi) * DOME.rx, OY + Math.sin(phi) * DOME.ry];
      glow(x, p[0], p[1], 24, GOLD_HOT, 0.8 * L);
      x.fillStyle = "rgba(255,255,255," + L + ")";
      x.fillRect(Math.round(p[0]) - 2, Math.round(p[1]) - 2, 4, 4);
    }
  }
  if (o.ripple > 0 && o.ripple < 1) {  // l'onde du pulse, qui s'ouvre et s'efface
    const k = ease.out(o.ripple);
    arc(x, Math.PI, 2 * Math.PI, DOME.rx * (1 + 0.14 * k), DOME.ry * (1 + 0.08 * k));
    x.strokeStyle = "rgba(" + BLUE_HOT + "," + 0.7 * (1 - k) + ")"; x.lineWidth = 3; x.stroke();
  }
  x.globalCompositeOperation = "destination-in";  // ouvert en bas : le bord s'efface avant le sol
  const fade = x.createLinearGradient(0, OY - 90, 0, OY);
  fade.addColorStop(0, "rgba(0,0,0,1)"); fade.addColorStop(1, "rgba(0,0,0,0)");
  x.fillStyle = fade; x.fillRect(0, 0, DC.width, DC.height);
  x.globalCompositeOperation = "source-over";
  const s = o.scale || 1, pivot = [DOME.cx, DOME.base - DOME.ry * 0.45];
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.translate(pivot[0], pivot[1]); ctx.scale(s, s); ctx.translate(-pivot[0], -pivot[1]);
  ctx.drawImage(DC, DOME.cx - OX, DOME.base - OY);
  ctx.restore();
}
/* La naissance du dome, dans la scene de la signature : sa lumiere coule du sommet de part et d'autre du Paladin,
   puis un bref eclat quand il se ferme. */
function domeAfterCast(ctx, rel) {
  if (rel < FORM_AT) return;
  const reveal = ease.inOut(seg(rel, FORM_AT, FORM));
  const flash = rel >= FORM_AT + FORM ? 1 - ease.out(seg(rel, FORM_AT + FORM, 0.35)) : 0;
  drawDome(ctx, { reveal, level: 0.6 + 0.4 * ease.out(seg(rel, FORM_AT, 0.12)), bright: 0.6 * flash, time: rel - FORM_AT - FORM });
}
/* Le pulse d'un debut de tour : le dome s'eclaire et se resserre, revient en oscillant ; une onde s'ouvre ; des grains
   bleus courent du bord a la poitrine du Paladin, ou l'Armure arrive. */
function pulseEnv(u) {
  if (u < 0) return 0;
  const up = GAIN_AT - PULSE_AT;
  if (u < up) return ease.out(u / up);
  const v = (u - up) / 0.5;
  return v >= 1 ? 0 : Math.cos(v * Math.PI * 1.5) * (1 - v);
}
function drawInward(ctx, rel) {
  if (rel < PULSE_AT || rel > GAIN_AT + 0.05) return;
  const r = rng(23), chest = [X, CHEST];
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 18; i++) {
    const phi = Math.PI * (1.1 + 0.8 * r()), delay = r() * 0.04, sz = r() < 0.4 ? 3 : 2;
    const u = seg(rel, PULSE_AT + delay, GAIN_AT - PULSE_AT - delay);
    if (u <= 0 || u >= 1) continue;
    const q = [lerp(arcAt(phi)[0], chest[0], ease.in(u)), lerp(arcAt(phi)[1], chest[1], ease.in(u))];
    glow(ctx, q[0], q[1], 8, BLUE, 0.4);
    ctx.fillStyle = i % 4 ? "rgb(" + BLUE_HOT + ")" : "rgb(" + GOLD_HOT + ")";
    ctx.fillRect(Math.round(q[0] - sz / 2), Math.round(q[1] - sz / 2), sz, sz);
  }
  glow(ctx, chest[0], chest[1], lerp(30, 90, ease.out(seg(rel, GAIN_AT, 0.25))), BLUE_HOT,
    rel >= GAIN_AT ? 0.35 * (1 - ease.in(seg(rel, GAIN_AT, 0.25))) : 0);
  ctx.restore();
}
/* La fin de l'Egide : le dome se fend depuis le sommet, puis retombe en grains qui s'eteignent avant le sol. */
const CRACKS = (() => {
  const r = rng(47), out = [];
  for (const phi of [1.38, 1.5, 1.64, 1.27, 1.74]) {
    const pts = [arcAt(phi * Math.PI)];
    for (let k = 0; k < 4; k++) {
      const last = pts[pts.length - 1], toward = [X - last[0], (DOME.base - DOME.ry * 0.5) - last[1]];
      const n = Math.hypot(toward[0], toward[1]);
      pts.push([last[0] + toward[0] / n * 16 + (r() - 0.5) * 18, last[1] + toward[1] / n * 16 + (r() - 0.5) * 18]);
    }
    out.push(pts);
  }
  return out;
})();
function drawBreak(ctx, rel) {
  const u = rel - BREAK_AT;
  if (u < 0 || u > 1.2) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  if (u < 0.2) {
    const a = u < 0.04 ? u / 0.04 : 1 - ease.in((u - 0.04) / 0.16);
    ctx.strokeStyle = "rgba(255,255,255," + a + ")"; ctx.lineWidth = 2; ctx.lineJoin = "miter";
    for (const pts of CRACKS) {
      ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]);
      for (const p of pts.slice(1)) ctx.lineTo(p[0], p[1]);
      ctx.stroke();
    }
    glow(ctx, X, DOME.base - DOME.ry, 70, BLUE_HOT, 0.5 * a);
  }
  const r = rng(71);
  for (let i = 0; i < 54; i++) {
    const phi = Math.PI * (1.04 + 0.92 * r()), delay = 0.06 + 0.12 * Math.abs(phi / Math.PI - 1.5) / 0.5;
    const vx = (Math.cos(phi) >= 0 ? 1 : -1) * (10 + r() * 40), vy = -20 - r() * 40, life = 0.6 + r() * 0.3;
    const v = u - delay;
    if (v < 0 || v > life) continue;
    const p = arcAt(phi), x = p[0] + vx * v, y = p[1] + vy * v + 450 * v * v;
    const sz = r() < 0.35 ? 3 : 2;
    ctx.globalAlpha = 1 - ease.in(v / life);
    ctx.fillStyle = i % 4 ? "rgb(" + BLUE_HOT + ")" : "rgb(" + GOLD + ")";
    ctx.fillRect(Math.round(x), Math.round(y), sz, sz);
  }
  ctx.restore();
}
/* La languette du statut (status_tabs.dart) : 36 x 46 px, panneau sombre, bord d'or, l'emoji en haut, la valeur
   dessous en vert des bonus. */
function drawTab(ctx, alpha, scale, glowA) {
  if (alpha <= 0.01) return;
  const cx = TAB.x + TAB.w / 2, cy = TAB.y + TAB.h / 2;
  ctx.save();
  ctx.globalAlpha = alpha;
  ctx.translate(cx, cy); ctx.scale(scale, scale); ctx.translate(-cx, -cy);
  ctx.beginPath(); ctx.roundRect(TAB.x, TAB.y, TAB.w, TAB.h, 6);
  ctx.fillStyle = "rgba(20,20,30," + 235 / 255 + ")"; ctx.fill();
  ctx.beginPath(); ctx.roundRect(TAB.x + 1, TAB.y + 1, TAB.w - 2, TAB.h - 2, 5);
  ctx.strokeStyle = "#766734"; ctx.lineWidth = 2; ctx.stroke();
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.font = "19px 'Segoe UI Emoji', 'Noto Color Emoji', sans-serif";
  ctx.fillText("\u{1F6E1}\u{FE0F}", TAB.x + 18, TAB.y + 15);
  ctx.font = "bold 14px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 3; ctx.strokeStyle = "#0A080E"; ctx.lineJoin = "round";
  ctx.strokeText("3", TAB.x + 18, TAB.y + 35);
  ctx.fillStyle = "#69F0AE"; ctx.fillText("3", TAB.x + 18, TAB.y + 35);
  if (glowA > 0) { ctx.globalCompositeOperation = "lighter"; glow(ctx, cx, cy, 40, BLUE, glowA); }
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
/* Le HUD change : un bref eclat sur l'Armure, et sur la barre quand le soin arrive. */
function drawHudFlash(ctx, u, bar) {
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
  ctx.restore();
}

/* Un debut de tour, le dome deja la : l'Armure retombe a 0 (sans animation, comme dans le jeu), puis le statut agit. */
function renderTurn(ctx, last, rel) {
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  const env = pulseEnv(rel - PULSE_AT);
  const gone = last ? 1 - ease.in(seg(rel, BREAK_AT + 0.06, 0.16)) : 1;
  drawDome(ctx, { reveal: 1, level: gone, bright: Math.max(0, env), scale: 1 - 0.05 * env,
    ripple: seg(rel, GAIN_AT, 0.45), time: rel + 1.1 });
  drawInward(ctx, rel);
  if (last) drawBreak(ctx, rel);
  const hud = rel < TURN_AT ? (last ? IMG.hero_hud_tour3 : IMG.hero_hud_apres) : rel < GAIN_AT ? IMG.hero_hud_tour0 : IMG.hero_hud_tour3;
  ctx.drawImage(hud, 0, 0);
  const tabGone = last ? seg(rel, BREAK_AT, 0.25) : 0;
  drawTab(ctx, 1 - ease.in(tabGone), 1 - 0.4 * ease.in(tabGone),
    rel >= GAIN_AT ? 0.45 * (1 - ease.out(seg(rel, GAIN_AT, 0.3))) : 0);
  drawHudFlash(ctx, rel - GAIN_AT, false);
  ctx.drawImage(IMG.front, 0, 0);
  drawFloat(ctx, PILE_TOP, rel - GAIN_AT, "+3", ARMOR, last ? 3 : 2);
}

function render(ctx, key, t) {
  if (key === "tour1" || key === "tour2") { renderTurn(ctx, key === "tour2", t); return; }
  const rel = t - ATTACK0;
  const layer = key === "majeure";
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  drawSky(ctx, rel); drawRing(ctx, rel); drawShineBehind(ctx, rel);
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawShineOver(ctx, rel); drawBlessing(ctx, rel); drawColumn(ctx, rel);
  if (layer) domeAfterCast(ctx, rel);
  ctx.drawImage(rel >= IMPACT ? IMG.hero_hud_apres : IMG.hero_hud, 0, 0);
  if (layer && rel >= IMPACT) drawTab(ctx, 1, lerp(0.4, 1, ease.bounceOut(seg(rel, IMPACT, 0.15))), 0);
  drawFallMotes(ctx, rel);
  drawBurst(ctx, rel);
  drawRising(ctx, rel);
  drawPress(ctx, rel);
  drawHudFlash(ctx, rel - IMPACT, true);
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
  form: FORM_AT, formed: FORM_AT + FORM, turn: TURN_AT, pulse: PULSE_AT, gain: GAIN_AT, brk: BREAK_AT };
return { load, render, CYCLE, CYCLES, TIMES };
})();
