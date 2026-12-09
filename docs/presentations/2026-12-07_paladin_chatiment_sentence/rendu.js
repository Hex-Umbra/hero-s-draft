/* Le moteur de la maquette de Sentence (2026-12-07) : une majeure du Chatiment, montree comme une couche posee sur
   l'animation validee des epees d'ether (../2026-12-07_paladin_epees_ether/). Tout est comme la base jusqu'a ce que
   les epees soient plantees ; puis les deux epees laterales se defont en grains qui rapportent l'Armure au Paladin,
   mais celle du centre reste : elle tremble, se recule d'un coup, et se plante d'un coup sec dans le sol devant la
   cible, avec ses effets d'impact (eclair, onde au sol, eclats de terre, etincelles, poussiere, secousse) ; c'est la
   que la Faiblesse tombe. Elle y demeure, plus sombre, tant que la cible a la Faiblesse ; quand la Faiblesse s'en va,
   elle se defait en grains qui montent et s'eteignent. Version 2 (07/12) : le plant avec impact, apres le retour du
   proprietaire sur la premiere version, ou l'epee s'enfoncait doucement.
   Scenes : "base" (le Chatiment valide), "majeure" (avec Sentence), "cumul" (Sentence et Rayonnement ensemble : la
   salve sur chaque ennemi), "expire" (deux tours plus tard : la Faiblesse s'en va). Le Paladin et les ennemis gardent
   leurs sprites livres. La page (index.html) et la table de montage (video.html) le partagent. Une maquette. */
window.SentenceRendu = (() => {
/* status : le centre de l'icone de Faiblesse dans la ligne de statuts, sous la barre de vie (36 px plus bas que son
   milieu) ; le Kobold y a deja son esquive (l'icone dans back_3.png, en 557), la Faiblesse se pose a sa droite.
   ground : ou l'epee de Sentence entre dans le sol, juste devant les pieds : 36 a 42 px plus bas qu'eux, plus pres de
   nous, pour que la lame se lise plantee en terre devant l'ennemi et non a travers lui ; 8 px seulement pour le
   Gobelin, dont les pieds touchent la ligne du HUD du Paladin. */
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576], status: [603, 267], ground: [557, 618] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530], status: [960, 311], ground: [960, 538] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576], status: [1363, 417], ground: [1363, 612] },
];
const TARGET = 0;                                       // le Kobold, a gauche
const HERO = { left: 870, top: 606, w: 180, h: 346, chest: [960, 712] };
const PILE_TOP = [960, 530];                            // le haut de la pile du heros, d'ou partent ses textes
const BUTTON = [1156, 820];                             // le bouton du Chatiment, a droite du heros
const TIP = [30, 0], LEN = 205;                         // la pointe dans le sprite de l'epee (60 x 206), sa longueur

/* La ligne de temps de la base, en secondes depuis le toucher de la cible (la signature est jouee). */
const APPEAR = 0.25;                 // les epees naissent : des grains se rassemblent, un eclair blanc, puis l'ether
const LAUNCH = 0.45;                 // les trois ensemble
const FLY = 0.09;                    // elles frappent 0,09 s apres leur depart
const IMPACT = LAUNCH + FLY;         // les degats, le « -6 »
const PLANT = IMPACT + 0.26;         // plantees jusque-la, puis elles se defont en grains
const DISSOLVE = 0.3;
const ARMOR_AT = PLANT + 0.37;       // les grains rejoignent le Paladin : +4 Armure
const ATTACK0 = 0.8;                 // dans la scene : l'appui sur le bouton a 0,30 s, le toucher de la cible a 0,80 s
const PRESS = ATTACK0 - 0.5;
const CYCLE = 3.6;
/* La couche Sentence : l'epee du centre tremble, se recule, puis se plante d'un coup sec dans le sol. */
const TREMBLE = 0.3;                 // elle tremble de plus en plus fort, son halo s'eclaire
const COCK = 0.1, LIFT = 28;         // elle se recule de 28 px pour armer le coup
const SLAM = 0.06;                   // elle se plante : 0,06 s
const COCK_AT = PLANT + TREMBLE, SLAM_AT = COCK_AT + COCK;
const SENTENCE = SLAM_AT + SLAM;     // le second impact : l'epee entre dans le sol, la Faiblesse tombe
const SINK = 56;                     // la pointe sous le sol, a l'arret : 149 px de lame et la garde restent visibles
const SETTLE = 0.45;                 // ensuite elle s'assombrit en 0,45 s
const KEPT_ALPHA = 0.7, BREATH = 1.8;
const EXPIRE = 1.0;                  // dans la scene "expire" : la Faiblesse s'en va a 1,00 s
const FADE = 0.45, RISE = 0.9;       // l'epee s'efface en 0,45 s ; ses grains montent pendant 0,90 s

const GOLD = "255,214,120", GOLD_HOT = "255,244,210", ARMOR = "#40C4FF", VIOLET = "224,64,251", DEBUFF = "#FF5252";
const DIRT = ["86,66,44", "112,90,62", "64,72,48", "138,132,118", "96,104,72", "58,46,32"];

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

/* ---- L'epee d'ether, comme dans la base : un halo d'or flou (AURA), le corps desature, eclairci et dore, un
   liseré clair de 1 px (BODY, RIM), la meme en blanc (WHITE). ---- */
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

/* Une epee posee par sa pointe : a, la direction ou pointe la lame (90 = bas) ; aura, la part du halo (sinon selon
   l'elan) ; clipY, le sol sous lequel elle ne se voit plus. */
function drawEther(ctx, s) {
  if (!s || s.alpha <= 0.01) return;
  const m = ETHER.m;
  ctx.save();
  if (s.clipY) { ctx.beginPath(); ctx.rect(0, 0, 1920, s.clipY); ctx.clip(); }
  ctx.translate(s.tip[0], s.tip[1]);
  ctx.rotate(rad(s.a - 270));
  ctx.scale(s.scale || 1, s.scale || 1);
  ctx.translate(-TIP[0] - m, -TIP[1] - m);
  ctx.imageSmoothingEnabled = false;
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = s.alpha * (s.aura !== undefined ? s.aura : 0.75 + 0.25 * (s.glow || 0));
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

/* ---- La choregraphie de la base, pour un ennemi e : l'eventail valide (135 px entre deux pointes, 14 degres entre
   deux lames) au-dessus de lui. Avec Rayonnement (la scene "cumul"), le meme eventail sur chaque ennemi. ---- */
const SPREAD = 135, TILT = 14;
function fan(e) {
  return [-1, 0, 1].map((k) => {
    const a = 90 + TILT * k;
    const hover = [e.center[0] + SPREAD * k, 226 + 20 * Math.abs(k)];
    const endY = e.feet[1] - (k === 0 ? 14 : 28);
    const d = dir(a), dist = (endY - hover[1]) / d[1];
    return { a, hover, end: add(hover, [d[0] * dist, d[1] * dist]) };
  });
}
const FANS = ENEMIES.map(fan);
function life(rel, i, kept) {
  const born = ease.out(seg(rel, 0.08 + 0.03 * i, APPEAR - 0.08));
  const white = rel < 0.08 + 0.03 * i ? 0 : 1 - ease.out(seg(rel, 0.1 + 0.03 * i, 0.22));
  const gone = kept ? 1 : 1 - ease.in(seg(rel, PLANT, DISSOLVE));
  return { alpha: born * gone, white: white * born };
}
/* La couche Sentence : l'epee gardee, de PLANT a la fin. Elle tremble sur place (TREMBLE), se recule (COCK), se
   plante d'un coup dans le sol devant la cible (SLAM) ; a SENTENCE elle vibre comme une lame fichee en terre, puis
   s'assombrit et respire. Coupee au sol (clipY) des qu'elle y entre. */
function keptState(rel, e) {
  const n = ENEMIES.indexOf(e), p = FANS[n][1];
  const start = p.end, lifted = add(start, [0, -LIFT]), rest = [e.ground[0], e.ground[1] + SINK];
  const base = { a: p.a, alpha: 1, white: 0, clipY: 0, phase: "kept" };
  if (rel < COCK_AT) {
    const u = seg(rel, PLANT, TREMBLE), amp = 5 * ease.in(u);
    const jx = Math.round(Math.sin(rel * 173 + n) * amp + Math.sin(rel * 89 + 2 * n) * amp * 0.4);
    const jy = Math.round(Math.sin(rel * 131 + n) * amp * 0.3);
    return { ...base, tip: add(start, [jx, jy]), a: p.a + 2.2 * ease.in(u) * Math.sin(rel * 151 + n),
      aura: lerp(0.75, 1, u), white: 0.3 * ease.in(u), phase: "tremble" };
  }
  if (rel < SLAM_AT) {
    const u = ease.out(seg(rel, COCK_AT, COCK)), amp = 2 * (1 - u);
    return { ...base, tip: add(mix(start, lifted, u), [Math.round(Math.sin(rel * 173 + n) * amp), 0]), aura: 1,
      white: lerp(0.3, 0.25, u), phase: "cock" };
  }
  if (rel < SENTENCE) {
    const u = ease.inCubic(seg(rel, SLAM_AT, SLAM));
    return { ...base, tip: mix(lifted, rest, u), from: lifted, aura: 1, white: 0.5, clipY: e.ground[1], phase: "slam" };
  }
  const v = rel - SENTENCE;
  const twang = 2.6 * Math.sin(v * 52) * Math.exp(-v * 9);
  const breath = Math.sin(2 * Math.PI * Math.max(0, v - 0.6) / BREATH);
  const dim = ease.out(seg(v, 0.12, SETTLE));
  return { ...base, tip: rest, a: p.a + twang, alpha: lerp(1, KEPT_ALPHA + 0.07 * breath, dim),
    aura: lerp(1, 0.42 + 0.1 * breath, dim), white: 1 - ease.out(cl(v / 0.2)), clipY: e.ground[1], phase: "kept" };
}
function pose(rel, i, e, kept) {
  const keep = kept && i === 1;
  if (rel < 0.06 || (!keep && rel > PLANT + DISSOLVE)) return null;
  if (keep && rel >= PLANT) return keptState(rel, e);
  const p = FANS[ENEMIES.indexOf(e)][i], l = life(rel, i, keep);
  const settle = 1 - ease.out(seg(rel, 0, APPEAR));
  const pull = ease.out(seg(rel, APPEAR, LAUNCH - APPEAR));
  const shiver = rel > APPEAR && rel < LAUNCH ? Math.round(Math.sin(rel * 140 + i) * 1.2) : 0;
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
function drawGather(ctx, rel, i, e) {
  if (rel < 0 || rel > APPEAR) return;
  const s = pose(Math.max(rel, 0.061), i, e, false);
  if (!s) return;
  const r = rng(40 + i + 7 * ENEMIES.indexOf(e)), d = dir(s.a);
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
/* Les epees qui se defont en grains, qui volent jusqu'au Paladin : swords, la liste { e, i, n } des epees qui
   partent, n grains chacune. */
function drawReturn(ctx, rel, swords) {
  if (rel < PLANT || rel > ARMOR_AT + 0.1) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const { e, i, n } of swords) {
    const s = pose(PLANT, i, e, false);
    if (!s) continue;
    const r = rng(90 + i + 13 * ENEMIES.indexOf(e)), d = dir(s.a);
    for (let k = 0; k < n; k++) {
      const f = r(), born = PLANT + r() * DISSOLVE * 0.8, fly = ARMOR_AT - born - r() * 0.06;
      const u = seg(rel, born, fly);
      const p0 = [s.tip[0] - d[0] * LEN * f, s.tip[1] - d[1] * LEN * f];
      const p2 = add(HERO.chest, [(r() - 0.5) * 60, (r() - 0.5) * 80]);
      const p1 = [lerp(p0[0], p2[0], 0.3) + (r() - 0.5) * 120, Math.min(p0[1], p2[1]) - 60 - r() * 80];
      if (u <= 0 || u >= 1) continue;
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

/* ---- La couche Sentence a l'ecran. ---- */
/* Au pied de l'epee gardee : une touche de violet (purpleAccent, la couleur de la Faiblesse), discrete, a plat. */
function drawMark(ctx, e, a, rel) {
  if (a <= 0.01) return;
  const breath = Math.sin(2 * Math.PI * Math.max(0, rel) / BREATH);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.translate(e.ground[0], e.ground[1]);
  ctx.scale(1, 0.28);
  glow(ctx, 0, 0, 46, VIOLET, a * (0.22 + 0.06 * breath));
  glow(ctx, 0, 0, 16, GOLD_HOT, a * 0.25);
  ctx.restore();
}
/* Le sol fendu sous l'epee plantee : six fentes sombres qui partent du point d'entree ; grow, leur pousse (0 a 1). */
function drawCrack(ctx, e, a, grow, n) {
  if (a <= 0.01 || grow <= 0) return;
  const G = e.ground, r = rng(950 + n);
  ctx.save();
  ctx.globalAlpha = a * 0.8;
  ctx.strokeStyle = "rgb(34,27,19)";
  ctx.lineWidth = 2;
  for (let k = 0; k < 6; k++) {
    let ang = (k / 6) * 2 * Math.PI + r() * 0.5, x = G[0], y = G[1] + 1;
    const L = (14 + r() * 24) * grow;
    ctx.beginPath(); ctx.moveTo(Math.round(x), Math.round(y));
    for (let q = 0; q < 3; q++) {
      ang += (r() - 0.5) * 0.8;
      x += Math.cos(ang) * L / 3; y += Math.sin(ang) * L / 3 * 0.3;
      ctx.lineTo(Math.round(x), Math.round(y));
    }
    ctx.stroke();
  }
  ctx.restore();
}
/* Le second impact, quand l'epee entre dans le sol (u, depuis SENTENCE) : l'eclair blanc-or, deux ondes au sol (or,
   puis violet), et des etincelles d'or qui jaillissent et retombent. */
function drawGroundHit(ctx, e, u, n) {
  if (u < 0 || u > 0.6) return;
  const G = e.ground, r = rng(700 + n);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (const [d, col, w, rmax] of [[0, GOLD_HOT, 5, 190], [0.06, VIOLET, 3, 140]]) {
    const k = seg(u, d, 0.4);
    if (k <= 0 || k >= 1) continue;
    const rx = lerp(16, rmax, ease.outCubic(k)), a = 1 - ease.in(k);
    ctx.strokeStyle = "rgba(" + col + "," + 0.85 * a + ")";
    ctx.lineWidth = w;
    ctx.beginPath(); ctx.ellipse(G[0], G[1], rx, rx * 0.24, 0, 0, Math.PI * 2); ctx.stroke();
  }
  glow(ctx, G[0], G[1] - 12, lerp(50, 180, ease.out(cl(u / 0.12))), GOLD_HOT, 0.7 * (1 - ease.out(cl(u / 0.2))));
  glow(ctx, G[0], G[1] - 8, 46, "255,255,255", 0.9 * (1 - ease.out(cl(u / 0.09))));
  ctx.lineWidth = 3;
  for (let k = 0; k < 18; k++) {
    const ang = -Math.PI / 2 + (r() - 0.5) * 2.6, sp = 420 + r() * 560, life = 0.18 + r() * 0.16;
    if (u >= life) continue;
    const at = (w) => [G[0] + Math.cos(ang) * sp * w, G[1] - 6 + Math.sin(ang) * sp * w * 0.8 + 700 * w * w];
    const p0 = at(u), p1 = at(Math.max(0, u - 0.035));
    ctx.strokeStyle = "rgba(" + (k % 3 ? GOLD : GOLD_HOT) + "," + (1 - u / life) + ")";
    ctx.beginPath(); ctx.moveTo(p1[0], p1[1]); ctx.lineTo(p0[0], p0[1]); ctx.stroke();
  }
  ctx.restore();
}
/* La poussiere : des bouffees brun-gris qui s'ouvrent le long du sol, montent un peu et retombent. */
function drawDust(ctx, e, u, n) {
  if (u < 0 || u > 1.1) return;
  const G = e.ground, r = rng(900 + n);
  for (let k = 0; k < 9; k++) {
    const side = (k / 8 - 0.5) * 2, dx = side * (40 + r() * 80), rise = 16 + r() * 24, r0 = 12 + r() * 10;
    const v = seg(u, 0.02 + r() * 0.05, 0.8 + r() * 0.2);
    if (v <= 0 || v >= 1) continue;
    const up = rise * Math.sin(Math.PI * Math.min(1, v * 1.25));
    glow(ctx, G[0] + dx * ease.outCubic(v), G[1] - 4 - up, r0 + 36 * ease.out(v), "150,134,108", 0.3 * (1 - ease.in(v)));
  }
}
/* Les eclats de terre et de pierre : des carres de 3 a 6 px, cernes de sombre, qui sautent, retombent au sol et s'y effacent. */
function drawDebris(ctx, e, u, n) {
  if (u < 0 || u > 1.0) return;
  const G = e.ground, r = rng(800 + n), g = 1500, y0 = G[1] - 4;
  ctx.save();
  for (let k = 0; k < 28; k++) {
    const vx = (r() - 0.5) * 2 * (60 + r() * 220), vy = -(240 + r() * 420), sz = 3 + Math.floor(r() * 4);
    const floor = G[1] + 4 + r() * 14, col = DIRT[k % DIRT.length];
    const land = (-vy + Math.sqrt(vy * vy + 2 * g * (floor - y0))) / g;
    let x = G[0] + vx * u, y = y0 + vy * u + 0.5 * g * u * u, a = 1;
    if (u > land) { x = G[0] + vx * land; y = floor; a = 1 - cl((u - land) / 0.3); }
    if (a <= 0) continue;
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(26,20,14)";
    ctx.fillRect(Math.round(x - sz / 2) - 1, Math.round(y - sz / 2) - 1, sz + 2, sz + 2);
    ctx.fillStyle = "rgb(" + col + ")";
    ctx.fillRect(Math.round(x - sz / 2), Math.round(y - sz / 2), sz, sz);
  }
  ctx.restore();
}
/* La secousse de l'ecran au second impact : 0,16 s, quelques px, avec un zoom de 1 % pour ne jamais montrer de bord. */
function screenShake(rel) {
  const u = rel - SENTENCE;
  if (u < 0 || u > 0.16) return null;
  const k = 1 - u / 0.16;
  return { dx: Math.round(Math.sin(u * 190) * 6 * k), dy: Math.round(Math.cos(u * 157) * 4 * k), scale: 1 + 0.01 * k };
}
/* La secousse de la cible au second impact : pas de rouge (pas de degats), un voile violet, la Faiblesse. */
function sentenceFx(u, seed) {
  if (u < 0 || u > 0.35) return null;
  const k = 1 - u / 0.35;
  return { dx: Math.round(Math.sin(u * 120 + seed) * 6 * k), dy: Math.round(Math.cos(u * 97 + seed) * 2 * k),
    scale: u < 0.05 ? lerp(1, 1.06, u / 0.05) : lerp(1.06, 1, ease.elasticOut(cl((u - 0.05) / 0.3))),
    a: 0.12 * (1 - ease.in(cl(u / 0.35))), color: VIOLET };
}

/* L'icone de Faiblesse dans la ligne de statuts : l'emoji 🥀 (statusEmoji), sa valeur dessous, rouge d'alteration
   (toneColor, debuff). Elle apparait avec un rebond, disparait en retrecissant. */
function drawWeakness(ctx, e, u, out) {
  if (u < 0) return;
  const k = out === undefined ? 1 : 1 - ease.in(cl(out / 0.22));
  if (k <= 0.01) return;
  const s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.2))) * k;
  ctx.save();
  ctx.translate(e.status[0], e.status[1]);
  ctx.scale(s, s);
  ctx.globalAlpha = cl(u / 0.06) * k;
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.font = "24px 'Segoe UI Emoji', 'Noto Color Emoji', sans-serif";
  ctx.fillText("🥀", 0, -2);
  ctx.font = "bold 16px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 4; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText("1", 0, 17);
  ctx.fillStyle = DEBUFF;
  ctx.fillText("1", 0, 17);
  ctx.restore();
}
/* Quand la Faiblesse s'en va : l'epee blanchit un instant, s'efface, et ses grains montent et s'eteignent. */
function drawRise(ctx, e, u) {
  if (u < 0 || u > RISE + 0.1) return;
  const s = keptState(10, e);
  const r = rng(300 + ENEMIES.indexOf(e)), d = dir(s.a);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 0; k < 36; k++) {
    const f = 0.35 + 0.65 * r(), born = r() * FADE * 0.8, life2 = 0.45 + r() * (RISE - 0.45);
    const v = seg(u, born, life2);
    const p0 = [s.tip[0] - d[0] * LEN * f + (r() - 0.5) * 10, s.tip[1] - d[1] * LEN * f];
    const drift = (r() - 0.5) * 50, up = 60 + r() * 90;
    if (v <= 0 || v >= 1) continue;
    const q = [p0[0] + drift * ease.out(v), p0[1] - up * ease.out(v)];
    const a = 1 - ease.in(v);
    if (q[1] > e.ground[1]) continue;
    const c = k % 5 === 0 ? VIOLET : k % 3 ? GOLD : GOLD_HOT;
    glow(ctx, q[0], q[1], 9, c, 0.35 * a);
    ctx.globalAlpha = a;
    ctx.fillStyle = "rgb(" + c + ")";
    const sz = k % 4 ? 3 : 4;
    ctx.fillRect(Math.round(q[0] - sz / 2), Math.round(q[1] - sz / 2), sz, sz);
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
  ctx.drawImage(fx.a > 0.01 ? tinted(img, fx.color || "255,82,82", fx.a) : img, x, y, img.width * k, img.height * k);
}

/* La cible sous le doigt : le contour ambre de 2 px et son halo, dilate de 4 et flou de 5 (silhouette_fx.dart). */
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
const GOLDEN = [];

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

/* "base", "majeure", "cumul" : le Chatiment joue au toucher (ATTACK0). */
function renderPlay(ctx, key, t) {
  const rel = t - ATTACK0;
  const kept = key !== "base";
  const targets = key === "cumul" ? [0, 1, 2] : [TARGET];
  const perSword = key === "cumul" ? 8 : 18;
  const shake = kept ? screenShake(rel) : null;
  ctx.save();
  if (shake) {
    ctx.translate(960, 540); ctx.scale(shake.scale, shake.scale); ctx.translate(-960 + shake.dx, -540 + shake.dy);
  }
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ENEMIES.forEach((e, n) => {
    const hit = targets.includes(n);
    if (hit && rel >= -0.28 && rel < 0) ctx.drawImage(HALOS[n].canvas, e.left - HALOS[n].m, e.top - HALOS[n].m);
    const fx = !hit ? null : (kept && rel >= SENTENCE ? sentenceFx(rel - SENTENCE, n) : hitFx(rel - IMPACT, n));
    drawBody(ctx, IMG["sprites/" + e.sprite], e, fx);
    if (hit && rel >= IMPACT && rel < IMPACT + 0.3) {          // l'or de l'impact sur la cible
      ctx.save();
      ctx.globalCompositeOperation = "lighter";
      ctx.globalAlpha = 0.35 * (1 - ease.out(cl((rel - IMPACT) / 0.3)));
      ctx.drawImage(GOLDEN[n], e.left, e.top);
      ctx.restore();
    }
  });
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  drawBlessing(ctx, rel);
  ctx.drawImage(rel >= ARMOR_AT ? IMG.hero_hud_apres : IMG.hero_hud, 0, 0);
  const leaving = [];
  for (const n of targets) {
    const e = ENEMIES[n];
    if (kept) {
      drawCrack(ctx, e, 1, ease.out(seg(rel, SENTENCE, 0.08)), n);
      drawMark(ctx, e, ease.out(seg(rel, SENTENCE, 0.3)), rel - SENTENCE);
    }
    for (let i = 0; i < 3; i++) {
      drawGather(ctx, rel, i, e);
      const s = pose(rel, i, e, kept);
      if (s && s.phase === "fly") drawTrail(ctx, s, Math.hypot(s.tip[0] - s.from[0], s.tip[1] - s.from[1]), s.from);
      if (s && s.phase === "slam") {
        ctx.save();
        ctx.beginPath(); ctx.rect(0, 0, 1920, s.clipY); ctx.clip();
        drawTrail(ctx, s, Math.hypot(s.tip[0] - s.from[0], s.tip[1] - s.from[1]) + 60, s.from);
        ctx.restore();
      }
      drawEther(ctx, s);
      drawStrike(ctx, rel, pose(IMPACT, i, e, false), i, e);
      if (!(kept && i === 1)) leaving.push({ e, i, n: perSword });
    }
    if (kept) {
      drawDust(ctx, e, rel - SENTENCE, n);
      drawDebris(ctx, e, rel - SENTENCE, n);
      drawGroundHit(ctx, e, rel - SENTENCE, n);
    }
  }
  drawReturn(ctx, rel, leaving);
  ctx.drawImage(IMG.front, 0, 0);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, ENEMIES[TARGET].center, rel, 50);
  for (const n of targets) {
    const e = ENEMIES[n];
    drawParticles(ctx, e.center, rel - IMPACT, n);
    drawFloat(ctx, e.center, rel - IMPACT, "-6", "#F87171", n, true);
    if (kept) drawWeakness(ctx, e, rel - SENTENCE);
  }
  drawHudFlash(ctx, rel - ARMOR_AT);
  drawFloat(ctx, PILE_TOP, rel - ARMOR_AT, "+4", ARMOR, 7, false);
  ctx.restore();
}

/* "expire" : deux tours plus tard. L'epee est plantee devant le Kobold, la Faiblesse a 1 ; a EXPIRE elle s'en va. */
function renderExpire(ctx, t) {
  const e = ENEMIES[TARGET], u = t - EXPIRE;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ENEMIES.forEach((en) => ctx.drawImage(IMG["sprites/" + en.sprite], en.left, en.top));
  ctx.drawImage(IMG["sprites/paladin"], HERO.left, HERO.top);
  ctx.drawImage(IMG.hero_hud, 0, 0);
  const s = keptState(SENTENCE + 2 + t, e);
  const gone = 1 - ease.in(seg(u, 0.08, FADE));
  const flash = u >= 0 ? Math.sin(Math.PI * cl(u / 0.2)) * 0.7 : 0;
  drawCrack(ctx, e, gone, 1, TARGET);
  drawMark(ctx, e, gone, t);
  drawEther(ctx, { ...s, alpha: s.alpha * gone, white: flash, aura: s.aura + 0.4 * flash });
  drawRise(ctx, e, u);
  ctx.drawImage(IMG.front, 0, 0);
  drawWeakness(ctx, e, 1, u < 0 ? undefined : u);
}

function render(ctx, key, t) {
  if (key === "expire") renderExpire(ctx, t); else renderPlay(ctx, key, t);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(() => {
    buildEther();
    ENEMIES.forEach((e, n) => {
      HALOS[n] = buildHalo(e);
      GOLDEN[n] = tintedCopy(IMG["sprites/" + e.sprite], GOLD);
    });
    PALADIN_GOLD = tintedCopy(IMG["sprites/paladin"], GOLD);
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, appear: APPEAR, launch: LAUNCH, fly: FLY, impact: IMPACT, plant: PLANT,
  dissolve: DISSOLVE, armor: ARMOR_AT, tremble: TREMBLE, cock: COCK, cockAt: COCK_AT, slam: SLAM, slamAt: SLAM_AT,
  sentence: SENTENCE, settle: SETTLE, lift: LIFT, sink: SINK, expire: EXPIRE, fade: FADE, rise: RISE };
return { load, render, CYCLE, TIMES, TARGET: ENEMIES[TARGET], ENEMIES };
})();
