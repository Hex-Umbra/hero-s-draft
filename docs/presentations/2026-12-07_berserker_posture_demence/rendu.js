/* Le moteur de la maquette de la Demence (2026-12-07) : une couche sur le cri de guerre valide le 07/12 (version 2, le
   cri a l'appui). La Demence donne 1 Puissance au debut du tour pendant 3 tours (le statut might_regen). Sa couche est un
   etat du heros lie a ce statut : un battement de coeur. Au cri, tout se passe comme dans la base ; puis un premier
   battement, double (« boum-boum ») : l'aura et les griffures pulsent, les bords de l'ecran palpitent en rouge sombre,
   la languette du statut sort. Entre les tours, les griffures gardent une braise sourde qui bat lentement. Au debut de
   chaque tour, le battement fort : +1 Puissance, et l'aura de la base revient pour ce tour (elle est liee a la
   Puissance). Apres le troisieme, un dernier battement faible et la braise s'eteint. Scenes : "base" (le cri valide),
   "majeure" (avec la couche), "tour1" (un debut de tour) et "tour3" (le dernier). La page (index.html) et la table de
   montage de la video (video.html) le partagent. Le Berserker garde son sprite livre. Une maquette. */
window.DemenceRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302 },
  { sprite: "gobelin", left: 891, top: 346 },
  { sprite: "rat", left: 1315, top: 452 },
];
const HERO = { left: 841, top: 606, w: 239, h: 346 };
const FEET = [960, 940];       // le milieu de ses pieds, d'ou partent les ondes au sol
const CHEST = [954, 712];      // le haut du dos, ou sont peintes les griffures
const PILE_TOP = [960, 530];   // le haut de la pile du heros, d'ou partent ses textes et ses icones
const BUTTON = [735, 820];     // le medaillon de la Posture de rage, a gauche du heros
const END_TURN = [1455, 1000]; // le bouton de fin de tour
const DRAW_FROM = [70, 1000], DRAW_TO = [1158, 1046];  // la pioche, et le bout droit de la main

/* La ligne de temps, en secondes depuis l'appui. Plus de montee : le cri part a l'appui (version 2, retour du 07/12). */
const CRY = 0.03;              // le cri, aussitot l'anneau de l'appui : griffures, ondes, secousse, braises ; la Puissance
const IGNITE = 0.05;           // les griffures passent de rien a leur pic en 0,05 s
const SETTLE = 0.6;            // puis redescendent a leur repos, a demi allumees
const SHAKE = 0.22, SHAKE_PX = 8;
const CARD = CRY + 0.12, CARD_FLY = 0.42;  // la carte piochee part de la pioche, et arrive dans la main
const AURA_IN = CRY + 0.12;    // l'aura de braises s'installe, et reste tant que dure la Puissance
const ATTACK0 = 0.5;
const CYCLE = 3.0;
/* La fin du tour (scene "fin") : l'appui sur Fin de tour, puis la Puissance expire. */
const END_PRESS = 0.6, EXPIRE = 0.85;
/* La couche. Un battement est double, « boum-boum » : le second coup GAP apres le premier, plus faible. */
const BEAT1 = 0.62;            // le premier battement, apres le cri (depuis l'appui) ; la languette du statut sort
const GAP = 0.17;
const CRY_BEAT = 0.7;          // sa force ; le battement fort d'un debut de tour vaut 1, le dernier 0,45
const SLOW = 1.5;              // entre les tours : un battement sourd toutes les 1,5 s, sur les griffures seules
const SMOULDER = 0.2;          // la braise sourde des griffures, entre deux battements
/* Les debuts de tour (scenes "tour1" et "tour3"), en secondes depuis le debut de la scene. */
const TURN_AT = 0.9;           // le debut du tour du joueur
const PULSE_AT = 1.0;          // le battement fort
const GAIN_AT = PULSE_AT + 0.02;   // +1 Puissance : le blason passe a 1, la languette sort, l'aura revient
const LAST_AT = 2.3;           // tour 3 : le dernier battement, faible
const LEAVE_AT = LAST_AT + 0.4;    // la braise s'eteint en OUT, la languette du statut part
const OUT = 0.6;
const CYCLES = { base: CYCLE, majeure: CYCLE, tour1: 3.0, tour3: 3.6 };

const RED = "244,67,54", RED_HOT = "255,110,80", EMBER = "255,150,60", AMBER = "255,191,64", ARMOR = "#40C4FF";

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
const NAMES = ["back_3", "front", "hero_hud", "hero_hud_puissance", "hero_hud_puissance1", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/berserker"];

/* Une copie d'une image remplie d'une couleur dans sa silhouette, sur une toile elargie de m px. */
function tintedCopy(img, color, m) {
  m = m || 0;
  const c = document.createElement("canvas");
  c.width = img.width + 2 * m; c.height = img.height + 2 * m;
  const x = c.getContext("2d");
  x.drawImage(img, m, m);
  x.globalCompositeOperation = "source-atop";
  x.fillStyle = "rgb(" + color + ")";
  x.fillRect(0, 0, c.width, c.height);
  return c;
}

/* ---- Precalcule une fois depuis le sprite livre, sans le modifier. Les griffures : le sprite (palette de 25 couleurs)
   les peint avec exactement deux couleurs, le rouge (123, 14, 32) et son ombre (85, 11, 24), qu'on ne trouve nulle
   part ailleurs. Le masque garde ces pixels-la et eux seuls ; on les recolore en lave : l'ombre en orange sombre, le
   rouge en orange vif, et un coeur jaune pour le pic. ---- */
const PAINT = [[123, 14, 32], [85, 11, 24]];
const FX = { m: 24 };
function build() {
  const img = IMG["sprites/berserker"], w = img.width, h = img.height, m = FX.m;
  const src = document.createElement("canvas");
  src.width = w; src.height = h;
  const sx = src.getContext("2d");
  sx.drawImage(img, 0, 0);
  const d = sx.getImageData(0, 0, w, h).data;
  const mk = () => { const c = document.createElement("canvas"); c.width = w + 2 * m; c.height = h + 2 * m; return c; };
  const lava = mk(), core = mk();
  const lv = lava.getContext("2d").createImageData(w + 2 * m, h + 2 * m);
  const cr = core.getContext("2d").createImageData(w + 2 * m, h + 2 * m);
  let count = 0;
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const i = (y * w + x) * 4;
      if (d[i + 3] < 200) continue;
      const k = PAINT.findIndex((p) => p[0] === d[i] && p[1] === d[i + 1] && p[2] === d[i + 2]);
      if (k < 0) continue;
      count++;
      const j = ((y + m) * (w + 2 * m) + x + m) * 4;
      const c = k === 0 ? [255, 128, 44] : [222, 62, 24];
      lv.data.set([c[0], c[1], c[2], 255], j);
      if (k === 0) cr.data.set([255, 206, 128, 255], j);
    }
  }
  lava.getContext("2d").putImageData(lv, 0, 0);
  core.getContext("2d").putImageData(cr, 0, 0);
  const halo = mk(), hx = halo.getContext("2d");
  hx.filter = "blur(3px)";
  hx.drawImage(lava, 0, 0);
  hx.filter = "none";
  /* l'aura : la silhouette rouge floutee ; le liseré : la silhouette rouge decalee de 2 px, moins le sprite */
  const aura = mk(), ax = aura.getContext("2d");
  ax.filter = "blur(12px)";
  ax.drawImage(tintedCopy(img, RED), m, m);
  ax.filter = "none";
  const rim = mk(), rx = rim.getContext("2d");
  const hot = tintedCopy(img, RED_HOT);
  for (const [dx, dy] of [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, -1], [-1, 1], [1, 1]]) rx.drawImage(hot, m + dx, m + dy);
  rx.globalCompositeOperation = "destination-out";
  rx.drawImage(img, m, m);
  const flash = tintedCopy(img, "255,170,140", m);
  Object.assign(FX, { lava, core, halo, aura, rim, flash, paintPixels: count });
}

/* ---- La pose du Berserker : son sprite livre, deplace par le code, au pixel pres. Plus de tremblement : au cri, il se
   redresse d'un coup, 6 px plus haut, et revient en 0,32 s. ---- */
function pose(rel) {
  if (rel < CRY) return [0, 0];
  const u = seg(rel, CRY, 0.32);
  const dy = u < 1 ? -6 * (1 - ease.elasticOut(u)) : 0;
  return [0, Math.round(dy)];
}
/* La secousse de l'ecran, au cri : 8 px qui retombent en 0,22 s, une direction nouvelle tous les 1/60 s. */
function shake(rel) {
  const u = rel - CRY;
  if (u < 0 || u > SHAKE) return [0, 0];
  const A = SHAKE_PX * (1 - u / SHAKE) ** 2, k = Math.floor(u * 60);
  return [Math.round(A * Math.sin(k * 12.9898) * 1.0), Math.round(A * Math.sin(k * 78.233 + 1.7) * 0.8)];
}

/* ---- Les niveaux, par scene ---- */
function levels(key, rel) {
  if (key === "fin") {
    const off = seg(rel, EXPIRE, 0.6);
    return { marks: (0.45 + 0.1 * Math.sin(rel * 2 * Math.PI / 1.6)) * (1 - ease.inOut(off)), aura: 1 - ease.in(off), cry: -1 };
  }
  if (key !== "propose" || rel < 0) return { marks: 0, aura: 0, cry: -1 };
  let marks = 0;
  if (rel >= CRY) {
    const rest = 0.45 + 0.1 * Math.sin((rel - CRY) * 2 * Math.PI / 1.6);
    marks = rel < CRY + IGNITE ? 1.2 * ease.out(seg(rel, CRY, IGNITE)) : lerp(1.2, rest, ease.inOut(seg(rel, CRY + IGNITE, SETTLE)));
  }
  marks *= 0.93 + 0.07 * Math.sin(rel * 31);
  return { marks, aura: ease.out(seg(rel, AURA_IN, 0.35)), cry: rel - CRY };
}

/* Un calque du heros, a sa pose (dx, dy) : les toiles precalculees ont une marge de FX.m px. */
function heroLayer(ctx, canvas, p, alpha, op) {
  if (alpha <= 0.005) return;
  ctx.save();
  ctx.globalAlpha = Math.min(1, alpha);
  ctx.globalCompositeOperation = op || "source-over";
  ctx.drawImage(canvas, HERO.left + p[0] - FX.m, HERO.top + p[1] - FX.m);
  ctx.restore();
}

/* ---- Derriere lui : l'eclat du cri, puis l'aura qui respire en 1,3 s ; au sol, une lueur. ---- */
function drawBehind(ctx, L, rel, p) {
  const pulse = 0.5 + 0.5 * Math.sin(rel * 2 * Math.PI / 1.3);
  const cryFlare = L.cry >= 0 ? 0.5 * (1 - ease.out(cl(L.cry / 0.35))) : 0;
  const beat = L.beat || 0, slow = L.slow || 0;
  const a = Math.max(L.aura * (0.5 + 0.3 * pulse), cryFlare) + 0.6 * beat;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(FEET[0], FEET[1] - 4); ctx.scale(1, 0.25);
  glow(ctx, 0, 0, 150 + 60 * cryFlare, RED, 0.35 * a);
  ctx.restore();
  if (beat + slow > 0.01)               // le battement : une lueur rouge sombre qui bat au dos
    glow(ctx, CHEST[0], CHEST[1] + 10, 110 + 70 * beat, RED, 0.32 * beat + 0.22 * slow);
  if (L.cry >= 0 && L.cry < 0.22)       // l'eclat rouge du cri : derriere lui, pour que le sprite reste lisible au pic
    glow(ctx, CHEST[0], CHEST[1], lerp(60, 280, ease.out(cl(L.cry / 0.2))), RED_HOT, 0.45 * (1 - ease.in(cl(L.cry / 0.22))));
  ctx.restore();
  heroLayer(ctx, FX.aura, p, a * 0.9, "lighter");
  heroLayer(ctx, FX.rim, p, Math.max(L.aura * (0.35 + 0.25 * pulse), cryFlare) + 0.5 * beat, "source-over");
}
/* ---- Par-dessus : les griffures en lave, leur coeur au pic, leur halo ; l'eclair du cri sur tout le corps. ---- */
function drawOver(ctx, L, p) {
  const k = L.marks;
  if (k > 0.01) {
    heroLayer(ctx, FX.halo, p, 0.6 * Math.min(1, k), "lighter");
    heroLayer(ctx, FX.lava, p, Math.min(1, k * 1.15), "source-over");
    heroLayer(ctx, FX.core, p, 0.7 * cl((k - 0.8) * 2.5), "source-over");
    if (k > 1) heroLayer(ctx, FX.halo, p, (k - 1) * 1.5, "lighter");
  }
  if (L.cry >= 0 && L.cry < 0.2) heroLayer(ctx, FX.flash, p, 0.12 * (1 - ease.out(L.cry / 0.2)), "lighter");
}

/* ---- Le cri ---- */
/* Au sol : trois ondes qui s'ouvrent sous ses pieds, a 0,07 s d'ecart. Elles passent sous les deux medaillons et leurs
   noms sans les toucher : on les coupe sur deux cadres autour d'eux. */
const MEDALS = [[BUTTON[0] - 78, 752, 156, 132], [2 * FEET[0] - BUTTON[0] - 78, 752, 156, 132]];
function drawGroundWaves(ctx, u) {
  if (u < 0 || u > 0.9) return;
  ctx.save();
  ctx.beginPath();
  ctx.rect(-50, -50, 2020, 1180);
  for (const [x, y, w, h] of MEDALS) ctx.rect(x, y, w, h);
  ctx.clip("evenodd");
  ctx.globalCompositeOperation = "lighter";
  [0, 0.07, 0.14].forEach((d, i) => {
    const v = (u - d) / 0.6;
    if (v < 0 || v > 1) return;
    const k = ease.outCubic(v), rx = lerp(40, 560 - 80 * i, k), a = (1 - ease.in(v)) * (i === 0 ? 0.9 : 0.6);
    ctx.strokeStyle = "rgba(" + (i === 0 ? RED_HOT : RED) + "," + a + ")";
    ctx.lineWidth = lerp(8, 1.5, k);
    ctx.beginPath(); ctx.ellipse(FEET[0], FEET[1] - 4, rx, rx * 0.23, 0, 0, Math.PI * 2); ctx.stroke();
  });
  ctx.restore();
}
/* A l'ecran : deux cercles qui partent de son dos, et un eclat rouge. */
function drawScreenWaves(ctx, u) {
  if (u < 0 || u > 0.6) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  [[0, 0.55, 12], [0.08, 0.32, 7]].forEach(([d, a0, w0]) => {
    const v = (u - d) / 0.45;
    if (v < 0 || v > 1) return;
    const k = ease.outCubic(v);
    ctx.strokeStyle = "rgba(" + RED_HOT + "," + a0 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = lerp(w0, 2, k);
    ctx.beginPath(); ctx.arc(CHEST[0], CHEST[1], lerp(40, 900, k), 0, Math.PI * 2); ctx.stroke();
  });
  ctx.restore();
}
/* Les braises projetees au cri : elles partent de son dos, montent et s'ecartent, retombent et s'eteignent. */
function drawBurst(ctx, u) {
  if (u < 0 || u > 1.1) return;
  const r = rng(61);
  ctx.save();
  for (let i = 0; i < 48; i++) {
    const x0 = CHEST[0] + (r() - 0.5) * 120, y0 = CHEST[1] + (r() - 0.3) * 120;
    const ang = (-170 + r() * 160) * Math.PI / 180, sp = 220 + r() * 420, life = 0.55 + r() * 0.45, s = r() < 0.3 ? 4 : r() < 0.6 ? 3 : 2;
    const v = u - r() * 0.05;
    if (v < 0 || v > life) continue;
    const x = x0 + Math.cos(ang) * sp * v, y = y0 + Math.sin(ang) * sp * v + 0.5 * 700 * v * v;
    const age = v / life;
    const col = age < 0.3 ? "255,230,150" : age < 0.6 ? EMBER : RED;
    ctx.globalCompositeOperation = "lighter";
    if (s >= 3) glow(ctx, x, y, 8, EMBER, 0.35 * (1 - age));
    ctx.globalAlpha = 1 - ease.in(age);
    ctx.fillStyle = "rgb(" + col + ")";
    ctx.fillRect(Math.round(x), Math.round(y), s, s);
    ctx.globalAlpha = 1;
  }
  ctx.restore();
}
/* L'aura, au repos : des braises qui montent de lui en ondulant, en boucle. */
function drawRisingEmbers(ctx, L, rel) {
  if (L.aura <= 0.01) return;
  const r = rng(83);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 16; i++) {
    const x0 = HERO.left + 40 + r() * (HERO.w - 80), y0 = HERO.top + 120 + r() * 200, period = 1.4 + r() * 0.8, ph = r(), s = r() < 0.4 ? 3 : 2;
    const rise = 90 + r() * 80;
    const v = ((rel / period + ph) % 1 + 1) % 1;
    const x = x0 + Math.sin(v * 7 + i) * 6, y = y0 - rise * v;
    const a = L.aura * Math.sin(Math.PI * v);
    glow(ctx, x, y, 7, RED, 0.3 * a);
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(" + (i % 3 ? EMBER : "255,220,140") + ")";
    ctx.fillRect(Math.round(x), Math.round(y), s, s);
    ctx.globalAlpha = 1;
  }
  ctx.restore();
}
/* A la fin du tour : quand l'aura s'eteint, quelques volutes de fumee grise montent de lui. */
function drawSmoke(ctx, u) {
  if (u < 0 || u > 1.2) return;
  const r = rng(97);
  ctx.save();
  for (let i = 0; i < 14; i++) {
    const x0 = HERO.left + 60 + r() * (HERO.w - 120), y0 = HERO.top + 80 + r() * 160, d = r() * 0.3, life = 0.7 + r() * 0.4;
    const v = (u - d) / life;
    if (v < 0 || v > 1) continue;
    ctx.globalAlpha = 0.45 * Math.sin(Math.PI * v);
    ctx.fillStyle = i % 2 ? "rgb(120,112,110)" : "rgb(90,84,84)";
    const s = 3 + Math.round(3 * v);
    ctx.fillRect(Math.round(x0 + Math.sin(v * 5 + i) * 8), Math.round(y0 - 70 * v), s, s);
  }
  ctx.restore();
}
/* Les bords de l'ecran : ils rougissent d'un coup au cri, puis reviennent. */
function drawVignette(ctx, L) {
  let a = 0;
  if (L.cry >= 0) a = Math.max(a, 0.55 * (1 - ease.inOut(cl(L.cry / 0.75))) * ease.out(cl(L.cry / 0.03)));
  if (a <= 0.005) return;
  const g = ctx.createRadialGradient(960, 560, 360, 960, 560, 1150);
  g.addColorStop(0, "rgba(160,16,16,0)");
  g.addColorStop(1, "rgba(160,16,16," + a + ")");
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, 1920, 1080);
}

/* ---- La languette de la Puissance (status_tabs.dart) : sur le flanc gauche du heros, ou vont les bonus ; 36 x 46 px,
   le panneau des ornements (#14141E, liseré or #766734 de 2 px, rayon 6), l'emoji en haut, la valeur dessous, verte
   (le ton des bonus). Place : le bord gauche de sa silhouette moins 44 px, 70 px sous le haut de son casque. ---- */
const TAB = { x: 801, y: 680, w: 36, h: 46, pitch: 52 };
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
function drawTab(ctx, emoji, value, slot, tin, tout, lit) {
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
  ctx.font = "20px 'Segoe UI Emoji', 'Apple Color Emoji', sans-serif";
  ctx.fillStyle = "#fff";
  ctx.fillText(emoji, 18, 15);
  ctx.font = "bold 14px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 3; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(value, 18, 35);
  ctx.fillStyle = "#69F0AE";
  ctx.fillText(value, 18, 35);
  ctx.restore();
  const flare = Math.max(tin < 0.3 ? 1 - tin / 0.3 : 0, lit || 0);
  if (flare > 0.01) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    glow(ctx, cx, cy, 40, AMBER, 0.5 * flare);
    ctx.restore();
  }
}
/* Le blason change : un bref eclat ambre sur la Puissance. */
function drawCrestFlash(ctx, u) {
  if (u < 0 || u > 0.3) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, 922, 549, 30, AMBER, 0.7 * (1 - u / 0.3));
  ctx.restore();
}

/* ---- La carte piochee : un dos de carte qui part de la pioche, suit un arc et se glisse au bout droit de la main.
   Simplifie : la main ne se rearrange pas et le compteur de la pioche ne bouge pas. ---- */
function drawCardBack(ctx, u) {
  if (u < 0 || u > 1) return;
  const k = ease.inOut(u);
  const x = lerp(DRAW_FROM[0], DRAW_TO[0], k), y = lerp(DRAW_FROM[1], DRAW_TO[1], k) - 90 * Math.sin(Math.PI * k);   // un arc bas, sous les medaillons
  const rot = lerp(-12, 14, k) * Math.PI / 180, s = lerp(0.75, 1, k), a = 1 - ease.in(seg(u, 0.82, 0.18));
  const w = 66, h = 94;
  ctx.save();
  ctx.globalAlpha = a;
  ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s);
  ctx.shadowColor = "rgba(0,0,0,0.5)"; ctx.shadowBlur = 10; ctx.shadowOffsetY = 4;
  roundRect(ctx, -w / 2, -h / 2, w, h, 6);
  ctx.fillStyle = "#4a1416"; ctx.fill();
  ctx.shadowColor = "transparent";
  ctx.lineWidth = 3; ctx.strokeStyle = "#c9a24a"; ctx.stroke();
  roundRect(ctx, -w / 2 + 6, -h / 2 + 6, w - 12, h - 12, 4);
  ctx.lineWidth = 1.5; ctx.strokeStyle = "rgba(201,162,74,0.7)"; ctx.stroke();
  ctx.beginPath(); ctx.moveTo(0, -20); ctx.lineTo(14, 0); ctx.lineTo(0, 20); ctx.lineTo(-14, 0); ctx.closePath();
  ctx.fillStyle = "#c9a24a"; ctx.fill();
  ctx.restore();
}

/* ---- Aujourd'hui : EffectIcon 'buff' (effect_icon.dart) au haut de la pile, deux epees croisees blanches sur une
   lueur orange : elles montent de 65 px en 1,1 s, grossissent a 1,4 puis reviennent, et s'effacent. ---- */
function drawBuffIcon(ctx, u) {
  if (u < 0 || u >= 1.1) return;
  const y = PILE_TOP[1] - 65 * ease.outCubic(u / 1.1);
  const s = u < 0.25 ? lerp(1, 1.4, ease.outQuad(u / 0.25)) : u < 0.5 ? lerp(1.4, 1, ease.inQuad((u - 0.25) / 0.25)) : 1;
  const a = 1 - ease.in(u / 1.1);
  ctx.save();
  ctx.translate(PILE_TOP[0], y);
  ctx.scale(s, s);
  ctx.lineCap = "butt";
  const line = (x0, y0, x1, y1) => { ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); };
  for (const [x0, y0, x1, y1] of [[-12, 12, 12, -12], [12, 12, -12, -12]]) {
    ctx.save();
    ctx.filter = "blur(3px)";
    ctx.lineWidth = 5; ctx.strokeStyle = "rgba(255,171,64," + a + ")"; line(x0, y0, x1, y1);
    ctx.restore();
    ctx.lineWidth = 3; ctx.strokeStyle = "rgba(255,255,255," + a + ")"; line(x0, y0, x1, y1);
  }
  ctx.lineWidth = 3; ctx.strokeStyle = "rgba(255,215,64," + a + ")";
  line(-8, 2, -2, 8); line(8, 2, 2, 8);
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

/* ---- La couche : le battement de coeur. Un battement est double : deux bosses, la seconde GAP plus tard, a 75 %. ---- */
function bump(u, d) {
  if (u < 0 || u > d) return 0;
  const k = u / d;
  return k < 0.16 ? ease.out(k / 0.16) : (1 - (k - 0.16) / 0.84) ** 2;
}
function heart(u, s) { return s * Math.max(bump(u, 0.3), 0.75 * bump(u - GAP, 0.34)); }
/* Le coup sourd d'un battement fort : l'ecran descend de quelques px et remonte, a chaque coup. Pas une secousse. */
function thump(u, s) {
  if (s < 0.6) return 0;
  let dy = 0;
  [[0, 3], [GAP, 2]].forEach(([b, amp]) => {
    const v = (u - b) / 0.11;
    if (v >= 0 && v <= 1) dy += amp * s * Math.sin(Math.PI * v) * (1 - v);
  });
  return Math.round(dy);
}
/* Au sol, a chaque coup : un anneau rouge sombre s'ouvre sous ses pieds. */
function drawBeatRings(ctx, u, s) {
  if (u < 0 || u > GAP + 0.6) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  [[0, 1], [GAP, 0.7]].forEach(([b, k0]) => {
    const v = (u - b) / 0.55;
    if (v < 0 || v > 1) return;
    const k = ease.outCubic(v), rx = lerp(50, 300, k);
    ctx.strokeStyle = "rgba(" + RED + "," + 0.5 * s * k0 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = lerp(6, 1.5, k);
    ctx.beginPath(); ctx.ellipse(FEET[0], FEET[1] - 4, rx, rx * 0.23, 0, 0, Math.PI * 2); ctx.stroke();
  });
  ctx.restore();
}
/* Les bords de l'ecran palpitent en rouge sombre, a chaque coup. */
function drawBeatVignette(ctx, h) {
  if (h <= 0.005) return;
  const g = ctx.createRadialGradient(960, 560, 380, 960, 560, 1100);
  g.addColorStop(0, "rgba(130,8,16,0)");
  g.addColorStop(1, "rgba(130,8,16," + Math.min(0.6, 0.55 * h) + ")");
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, 1920, 1080);
}
/* Le nombre flottant (floating_text.dart) : ici le « +1 » de Puissance, en ambre. */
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
/* Quand la braise s'eteint : une volute de fumee sombre monte du dos. */
function drawPuff(ctx, u) {
  if (u < 0 || u > 1.1) return;
  const r = rng(131);
  ctx.save();
  for (let i = 0; i < 10; i++) {
    const x0 = CHEST[0] - 30 + r() * 60, y0 = CHEST[1] - 20 + r() * 60, d = r() * 0.25, life = 0.6 + r() * 0.3;
    const v = (u - d) / life;
    if (v < 0 || v > 1) continue;
    ctx.globalAlpha = 0.5 * Math.sin(Math.PI * v);
    ctx.fillStyle = i % 2 ? "rgb(96,88,88)" : "rgb(70,64,66)";
    const sz = 3 + Math.round(3 * v);
    ctx.fillRect(Math.round(x0 + Math.sin(v * 5 + i) * 7), Math.round(y0 - 60 * v), sz, sz);
  }
  ctx.restore();
}

/* ---- "base" : le cri valide, tel quel. "majeure" : le cri, puis le premier battement et la languette du statut ; plus
   tard dans le tour, un battement sourd. ---- */
function render(ctx, key, t) {
  if (key === "tour1" || key === "tour3") { renderTurn(ctx, key, t); return; }
  const layer = key === "majeure";
  const rel = t - ATTACK0;
  const L = levels("propose", rel);
  const u1 = rel - BEAT1;
  const hb = layer ? heart(u1, CRY_BEAT) : 0;
  const sb = layer ? heart(rel - BEAT1 - SLOW, 0.45) : 0;
  L.beat = hb; L.slow = sb;
  L.marks += 0.75 * hb + 0.35 * sb;
  const p0 = pose(rel), p = [p0[0], p0[1] - Math.round(2 * hb)];
  const s0 = shake(rel), sh = [s0[0], s0[1] + (layer ? thump(u1, CRY_BEAT) : 0)];
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.save();
  ctx.translate(sh[0], sh[1]);
  ctx.drawImage(IMG.back_3, 0, 0);
  drawGroundWaves(ctx, L.cry);
  if (layer) drawBeatRings(ctx, u1, CRY_BEAT);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  drawBehind(ctx, L, rel, p);
  ctx.drawImage(IMG["sprites/berserker"], HERO.left + p[0], HERO.top + p[1]);
  drawOver(ctx, L, p);
  ctx.drawImage(rel >= CRY ? IMG.hero_hud_puissance : IMG.hero_hud, 0, 0);
  drawTab(ctx, "⚡", "2", 0, rel - CRY, null, 0);
  if (layer) drawTab(ctx, "✊", "1", 1, u1, null, 0.6 * hb);
  drawCrestFlash(ctx, rel - CRY);
  drawRisingEmbers(ctx, L, rel);
  drawBurst(ctx, L.cry); drawScreenWaves(ctx, L.cry);
  ctx.drawImage(IMG.front, 0, 0);
  ctx.restore();
  drawCardBack(ctx, (rel - CARD) / CARD_FLY);
  drawVignette(ctx, L);
  if (layer) drawBeatVignette(ctx, hb / CRY_BEAT * 0.8);
  drawTap(ctx, BUTTON, rel, 40);
}

/* ---- Un debut de tour, plus tard. Avant TURN_AT, entre les tours : pas de Puissance, pas d'aura, les griffures gardent
   la braise sourde et battent lentement ; la languette ✊ est seule. Au debut du tour, le battement fort : +1 Puissance,
   le blason passe a 1, la languette ⚡ 1 sort sous ✊, l'aura de la base revient pour ce tour. Au tour 3, ensuite : un
   dernier battement faible, la braise s'eteint, la languette ✊ part et ⚡ remonte a sa place. ---- */
function renderTurn(ctx, key, rel) {
  const last = key === "tour3";
  const strong = heart(rel - PULSE_AT, 1);
  const before = heart(rel - 0.2, 0.45);
  const after = last ? heart(rel - LAST_AT, 0.45) : heart(rel - PULSE_AT - SLOW, 0.45);
  const slow = before + after;
  const off = last ? ease.inOut(seg(rel, LEAVE_AT, OUT)) : 0;
  const mightOn = rel >= GAIN_AT;
  const aura = mightOn ? ease.out(seg(rel, GAIN_AT, 0.35)) : 0;
  const rest = 0.45 + 0.1 * Math.sin((rel - GAIN_AT) * 2 * Math.PI / 1.6);
  const ember = SMOULDER * (1 - off) * (0.9 + 0.1 * Math.sin(rel * 4));
  const L = { marks: Math.max(mightOn ? lerp(ember, rest, aura) : ember, 0) + 0.85 * strong + 0.35 * slow,
    aura, cry: -1, beat: strong, slow };
  const p = [0, -Math.round(2 * strong)];
  const lastBeat = last ? heart(rel - LAST_AT, 0.45) : 0;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.save();
  ctx.translate(0, thump(rel - PULSE_AT, 1));
  ctx.drawImage(IMG.back_3, 0, 0);
  drawBeatRings(ctx, rel - PULSE_AT, 1);
  if (last) drawBeatRings(ctx, rel - LAST_AT, 0.45);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  drawBehind(ctx, L, rel, p);
  ctx.drawImage(IMG["sprites/berserker"], HERO.left + p[0], HERO.top + p[1]);
  drawOver(ctx, L, p);
  ctx.drawImage(mightOn ? IMG.hero_hud_puissance1 : IMG.hero_hud, 0, 0);
  const up = last ? ease.inOut(seg(rel, LEAVE_AT + 0.3, 0.2)) : 0;
  drawTab(ctx, "✊", "1", 0, 1, last ? rel - LEAVE_AT : null, 0.6 * (strong + lastBeat));
  drawTab(ctx, "⚡", "1", 1 - up, rel - GAIN_AT, null, 0);
  drawCrestFlash(ctx, rel - GAIN_AT);
  drawRisingEmbers(ctx, L, rel);
  if (last) drawPuff(ctx, rel - LEAVE_AT);
  ctx.drawImage(IMG.front, 0, 0);
  ctx.restore();
  drawFloat(ctx, PILE_TOP, rel - GAIN_AT, "+1", "#FFAB40", last ? 3 : 1);
  drawBeatVignette(ctx, strong + 0.6 * lastBeat);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(build);
}

const TIMES = { attack: ATTACK0, cry: CRY, ignite: IGNITE, settle: SETTLE, shake: SHAKE, card: CARD, cardFly: CARD_FLY,
  aura: AURA_IN, beat1: BEAT1, gap: GAP, slow: SLOW, turn: TURN_AT, pulse: PULSE_AT, gain: GAIN_AT, last: LAST_AT,
  leave: LEAVE_AT, out: OUT };
return { load, render, CYCLE, CYCLES, TIMES, FX };
})();
