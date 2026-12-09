/* Le moteur de la maquette de la Surtension de mana (2026-12-09) : le joueur touche le medaillon, le Mage garde son
   sprite livre, et toute l'animation est dessinee par le jeu. Le cristal de son baton crepite, des arcs electriques
   violets courent autour de lui, le sigil peint sur son dos s'allume et un arc le relie au cristal ; puis un eclair de
   mana part du cristal et frappe l'orbe du mana, en bas a gauche : un eclair blanc, deux ondes, des eclats, une petite
   secousse de l'ecran, l'orbe s'illumine et passe a 3/3. La carte piochee arrive ensuite dans la main, dans une traine
   d'etincelles violettes, et le cristal et le sigil se reposent. L'energie va du Mage a SON interface ; le Projectile
   magique, lui, va vers l'ennemi. Scenes : "propose" et "actuel" (la signature aujourd'hui). La page (index.html) et la
   table de montage de la video (video.html) le partagent. Les valeurs du jeu sont citees dans le pied de index.html ;
   le reste est propose. Une maquette. */
window.SurtensionRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302 },
  { sprite: "gobelin", left: 891, top: 346 },
  { sprite: "rat", left: 1315, top: 452 },
];
const HERO = { left: 876, top: 606, w: 168, h: 346 };
const BUTTON = [1150, 820];    // le medaillon de la Surtension de mana, a droite du Mage
const ORB = [465, 1000], ORB_R = 70;  // l'orbe du mana (mana_orb.dart : un disque de rayon 70)
const ORB_HIT = [510, 947];    // ou l'eclair touche l'orbe : son bord, du cote d'ou il arrive, pas sur le texte
const ORB_TEXT = [428, 974, 74, 40];  // la boite du texte « 3/3 »
const NEW_GEM = [482, 1038];   // le troisieme cristal sous le texte
const PILE_TOP = [960, 530];   // le haut de la pile du heros, d'ou part l'icone d'aujourd'hui
const DRAW_FROM = [70, 1000], DRAW_TO = [1158, 1046];  // la pioche, et le bout droit de la main
const LIFT = [840, 560];       // le point de controle de la courbe de l'eclair : il passe sous la barre de vie, au ras
                               //   de la pointe du chapeau, et loin au-dessus du medaillon du Projectile

/* La ligne de temps, en secondes depuis l'appui. */
const CRACKLE = 0.03;          // le cristal crepite et s'allume en 0,05 s
const ARCS = [0.06, 0.42];     // les arcs autour du Mage
const SIGIL = 0.08;            // le sigil s'allume, a son pic en 0,10 s
const LINK = [0.16, 0.34];     // l'arc du sigil au cristal : l'energie monte dans le baton
const CHARGE = [0.18, 0.34];   // la boule de lumiere grossit dans le cristal
const BOLT = 0.34, BOLT_FLY = 0.08;  // l'eclair part du cristal, et touche l'orbe
const IMPACT = BOLT + BOLT_FLY;      // 0,42 s : l'orbe passe a 3/3
const SHAKE = 0.16, SHAKE_PX = 6;
const CARD = 0.52, CARD_FLY = 0.42;  // la carte piochee part de la pioche, et arrive dans la main
const SETTLE = [0.42, 0.85];   // le cristal et le sigil se reposent, de IMPACT a IMPACT + 0,85 s
const RECHARGE = 0.05;         // le medaillon passe en recharge, « 2 »
const ATTACK0 = 0.5;
const CYCLE = 3.0;
const CYCLES = { propose: CYCLE, actuel: CYCLE };

const VIOLET = "170,90,255", LILAC = "215,170,255", PALE = "245,232,255", BLUE = "100,190,255", CYAN = "150,230,255";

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
const NAMES = ["back_3", "front", "front_3", "hero_hud", "medaillon_pret", "medaillon_recharge", "sprites/kobold",
  "sprites/gobelin", "sprites/rat", "sprites/mage"];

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

/* ---- Precalcule une fois depuis le sprite livre, sans le modifier. Le sprite (palette de 25 couleurs) ne reserve pas
   de couleur au cristal ni au sigil : ses violets se retrouvent un peu ailleurs (le ruban du chapeau, quelques pixels
   d'epaule). Chaque masque garde donc ses couleurs dans une boite du sprite, et rien hors de la boite. Le cristal : six
   violets dans x 134-167, y 0-62 (les pixels de la flamme et de la pierre). Le sigil : deux mauves et leurs deux reflets
   dans x 48-94, y 94-146. On les recolore : plus clairs, et un coeur presque blanc pour le pic. ---- */
const PARTS = {
  crystal: { box: [134, 0, 167, 62], top: 12, map: [
    [[150, 73, 219], [214, 150, 255], 0], [[122, 31, 207], [176, 96, 255], 0], [[162, 104, 211], [226, 176, 255], 1],
    [[203, 163, 233], [248, 226, 255], 1], [[225, 196, 209], [255, 246, 255], 1], [[140, 118, 166], [210, 176, 250], 0],
    [[115, 95, 126], [180, 130, 250], 0]] },
  sigil: { box: [48, 94, 94, 146], map: [
    [[140, 118, 166], [226, 186, 255], 1], [[115, 95, 126], [176, 118, 250], 0], [[203, 163, 233], [250, 232, 255], 1],
    [[162, 104, 211], [230, 180, 255], 1], [[225, 196, 209], [255, 246, 255], 1]] },
};
const FX = { m: 24 };
function build() {
  const img = IMG["sprites/mage"], w = img.width, h = img.height, m = FX.m;
  const src = document.createElement("canvas");
  src.width = w; src.height = h;
  const sx = src.getContext("2d");
  sx.drawImage(img, 0, 0);
  const d = sx.getImageData(0, 0, w, h).data;
  const mk = () => { const c = document.createElement("canvas"); c.width = w + 2 * m; c.height = h + 2 * m; return c; };
  for (const [name, part] of Object.entries(PARTS)) {
    const lit = mk(), core = mk();
    const lv = lit.getContext("2d").createImageData(w + 2 * m, h + 2 * m);
    const cr = core.getContext("2d").createImageData(w + 2 * m, h + 2 * m);
    let count = 0, cx = 0, cy = 0;
    const [x0, y0, x1, y1] = part.box;
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const i = (y * w + x) * 4;
        if (d[i + 3] < 200) continue;
        const e = part.map.find(([c]) => c[0] === d[i] && c[1] === d[i + 1] && c[2] === d[i + 2]);
        if (!e) continue;
        count++; cx += x; cy += y;
        const j = ((y + m) * (w + 2 * m) + x + m) * 4;
        lv.data.set([e[1][0], e[1][1], e[1][2], 255], j);
        if (e[2]) cr.data.set([255, 250, 255, 255], j);
      }
    }
    lit.getContext("2d").putImageData(lv, 0, 0);
    core.getContext("2d").putImageData(cr, 0, 0);
    const halo = mk(), hx = halo.getContext("2d");
    hx.filter = "blur(4px)";
    hx.drawImage(lit, 0, 0);
    hx.drawImage(lit, 0, 0);
    hx.filter = "none";
    FX[name] = { lit, core, halo, pixels: count, center: [HERO.left + cx / count + 0.5, HERO.top + cy / count + 0.5] };
    if (part.top !== undefined) FX[name].top = [FX[name].center[0], HERO.top + part.top];  // le haut de la flamme
  }
  const aura = mk(), ax = aura.getContext("2d");
  ax.filter = "blur(10px)";
  ax.drawImage(tintedCopy(img, VIOLET), m, m);
  ax.filter = "none";
  FX.aura = aura;
}

/* La secousse de l'ecran, a l'impact sur l'orbe : 6 px qui retombent en 0,16 s, une direction nouvelle tous les 1/60 s. */
function shake(rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > SHAKE) return [0, 0];
  const A = SHAKE_PX * (1 - u / SHAKE) ** 2, k = Math.floor(u * 60);
  return [Math.round(A * Math.sin(k * 12.9898)), Math.round(A * Math.sin(k * 78.233 + 1.7) * 0.8)];
}

/* ---- Les niveaux du cristal et du sigil, de 0 (le sprite tel quel) a 1,5 (le pic). Le cristal crepite d'abord, en
   scintillant ; il monte pendant la charge, retombe d'un coup quand l'eclair part, puis se repose. Le sigil s'allume
   un peu apres, tient pendant l'arc qui le relie au cristal, et se repose avec lui. ---- */
function levels(rel) {
  if (rel < 0) return { crystal: 0, sigil: 0 };
  const rest = 1 - ease.inOut(seg(rel, SETTLE[0], SETTLE[1]));
  let crystal = 0;
  if (rel >= CRACKLE) {
    const flick = 0.82 + 0.18 * Math.sin(rel * 97) * Math.sin(rel * 41 + 1);
    if (rel < BOLT) crystal = ease.out(seg(rel, CRACKLE, 0.05)) * lerp(0.9, 1.5, ease.in(seg(rel, CHARGE[0], CHARGE[1] - CHARGE[0]))) * flick;
    else crystal = lerp(1.3, 0.8, ease.out(seg(rel, BOLT, 0.06))) * rest * (0.92 + 0.08 * Math.sin(rel * 53));
  }
  let sigil = 0;
  if (rel >= SIGIL) sigil = lerp(0, 1.2, ease.out(seg(rel, SIGIL, 0.1))) * (rel < BOLT ? 1 : lerp(1, 0.75, seg(rel, BOLT, 0.08)) * rest);
  return { crystal, sigil };
}

/* Un calque du Mage : les toiles precalculees ont une marge de FX.m px. */
function heroLayer(ctx, canvas, alpha, op) {
  if (alpha <= 0.005) return;
  ctx.save();
  ctx.globalAlpha = Math.min(1, alpha);
  ctx.globalCompositeOperation = op || "source-over";
  ctx.drawImage(canvas, HERO.left - FX.m, HERO.top - FX.m);
  ctx.restore();
}
function drawPart(ctx, part, k) {
  if (k <= 0.01) return;
  heroLayer(ctx, part.halo, 0.75 * Math.min(1, k), "lighter");
  heroLayer(ctx, part.lit, Math.min(1, k * 1.2), "source-over");
  heroLayer(ctx, part.core, 0.85 * cl((k - 0.7) * 1.6), "source-over");
  if (k > 1) heroLayer(ctx, part.halo, (k - 1) * 1.4, "lighter");
}

/* ---- L'eclair en pixels : une ligne brisee posee en carres de s px, sur une grille de s px. ---- */
function pixelLine(ctx, a, b, s) {
  const n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / (s * 0.7)));
  for (let i = 0; i <= n; i++) {
    const x = lerp(a[0], b[0], i / n), y = lerp(a[1], b[1], i / n);
    ctx.fillRect(Math.round(x / s) * s - s / 2, Math.round(y / s) * s - s / 2, s, s);
  }
}
/* Une ligne brisee : trois passes, une lueur violette, un corps lilas, un coeur presque blanc. */
function drawBolt(ctx, pts, a, width) {
  if (a <= 0.01 || pts.length < 2) return;
  width = width || 1;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < pts.length; i += 2) glow(ctx, pts[i][0], pts[i][1], 26 * width, VIOLET, 0.22 * a);
  ctx.restore();
  ctx.save();
  ctx.globalAlpha = a;
  ctx.fillStyle = "rgb(" + VIOLET + ")";
  for (let i = 1; i < pts.length; i++) pixelLine(ctx, pts[i - 1], pts[i], Math.max(2, Math.round(6 * width / 2) * 2));
  ctx.fillStyle = "rgb(" + LILAC + ")";
  for (let i = 1; i < pts.length; i++) pixelLine(ctx, pts[i - 1], pts[i], Math.max(2, Math.round(4 * width / 2) * 2));
  ctx.fillStyle = "rgb(" + PALE + ")";
  for (let i = 1; i < pts.length; i++) pixelLine(ctx, pts[i - 1], pts[i], 2);
  ctx.restore();
}
/* Un zigzag de a a b en n segments, d'amplitude amp, perpendiculaire, nul aux deux bouts. */
function zigzag(a, b, n, amp, r) {
  const dx = b[0] - a[0], dy = b[1] - a[1], L = Math.hypot(dx, dy) || 1, nx = -dy / L, ny = dx / L;
  const pts = [a];
  for (let i = 1; i < n; i++) {
    const u = i / n, o = (r() * 2 - 1) * amp * Math.sin(Math.PI * u);
    pts.push([a[0] + dx * u + nx * o, a[1] + dy * u + ny * o]);
  }
  pts.push(b);
  return pts;
}

/* Le crepitement du cristal : des petites fourches qui en jaillissent et changent tous les 1/30 s, des etincelles. */
function drawCrackle(ctx, rel) {
  if (rel < CRACKLE || rel > BOLT + 0.06) return;
  const C = FX.crystal.center, slot = Math.floor(rel * 30), r = rng(slot * 13 + 5);
  const env = ease.out(seg(rel, CRACKLE, 0.05)) * (1 - seg(rel, BOLT, 0.06));
  const n = rel < CHARGE[0] ? 3 : 5;
  for (let i = 0; i < n; i++) {
    const ang = r() * Math.PI * 2, len = 14 + r() * (rel < CHARGE[0] ? 18 : 30);
    const b = [C[0] + Math.cos(ang) * len, C[1] + Math.sin(ang) * len * 1.2];
    drawBolt(ctx, zigzag(C, b, 3, 6, r), env * (0.6 + 0.4 * r()), 0.6);
  }
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 10; i++) {
    const ang = r() * Math.PI * 2, d = 10 + r() * 34;
    ctx.globalAlpha = env * r();
    ctx.fillStyle = "rgb(" + (r() < 0.5 ? PALE : LILAC) + ")";
    ctx.fillRect(Math.round(C[0] + Math.cos(ang) * d), Math.round(C[1] + Math.sin(ang) * d), 2, 2);
  }
  ctx.restore();
}
/* La boule de lumiere dans le cristal : elle grossit pendant la charge, eclate en blanc quand l'eclair part. */
function drawCharge(ctx, rel) {
  const C = FX.crystal.center;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  if (rel >= CRACKLE && rel < BOLT) {
    const k = ease.in(seg(rel, CHARGE[0], CHARGE[1] - CHARGE[0]));
    glow(ctx, C[0], C[1], lerp(26, 60, k), VIOLET, lerp(0.35, 0.7, k));
    glow(ctx, C[0], C[1], lerp(8, 20, k), PALE, lerp(0.4, 0.95, k));
  }
  if (rel >= BOLT && rel < BOLT + 0.2) {
    const u = (rel - BOLT) / 0.2;
    glow(ctx, C[0], C[1], lerp(40, 110, ease.out(u)), PALE, 0.8 * (1 - ease.out(u)));
  }
  ctx.restore();
}
/* Les arcs autour du Mage : deux a la fois, sur une ellipse autour de sa silhouette, qui sautent tous les 1/24 s. */
function drawArcs(ctx, rel) {
  if (rel < ARCS[0] || rel > ARCS[1] + 0.06) return;
  const env = ease.out(seg(rel, ARCS[0], 0.06)) * (1 - seg(rel, ARCS[1], 0.06));
  const slot = Math.floor(rel * 24), r = rng(slot * 31 + 7);
  const cx = 955, cy = 780, rx = 96, ry = 176;
  const at = (t, j) => [cx + Math.cos(t) * (rx + j), cy + Math.sin(t) * (ry + j * 1.4)];
  for (let i = 0; i < 2; i++) {
    const t0 = r() * Math.PI * 2, span = (0.5 + r() * 0.4) * (r() < 0.5 ? -1 : 1);
    const pts = [];
    for (let k = 0; k <= 7; k++) pts.push(at(t0 + span * k / 7, (r() * 2 - 1) * 12));
    drawBolt(ctx, pts, env * (0.75 + 0.25 * r()), 0.75);
  }
}
/* L'arc du sigil au cristal : l'energie du Mage monte dans son baton. */
function drawLink(ctx, rel) {
  if (rel < LINK[0] || rel > LINK[1] + 0.04) return;
  const env = ease.out(seg(rel, LINK[0], 0.04)) * (1 - seg(rel, LINK[1], 0.04));
  const r = rng(Math.floor(rel * 30) * 17 + 3);
  drawBolt(ctx, zigzag(FX.sigil.center, FX.crystal.center, 7, 14, r), env, 0.7);
}

/* ---- L'eclair de mana : une courbe du haut de la flamme a l'orbe, qui passe au ras de la pointe du chapeau, brisee
   en 22 segments redessines tous les 1/30 s ; deux fourches. Sa tete part du cristal a BOLT et touche l'orbe a IMPACT ;
   il clignote ensuite deux images, et s'efface en 0,1 s. ---- */
function curve(u) {
  const C = FX.crystal.top, v = 1 - u;
  return [v * v * C[0] + 2 * v * u * LIFT[0] + u * u * ORB_HIT[0], v * v * C[1] + 2 * v * u * LIFT[1] + u * u * ORB_HIT[1]];
}
function boltPoints(rel, head) {
  const r = rng(Math.floor(rel * 30) * 7 + 11), N = 22, pts = [];
  for (let i = 0; i <= N; i++) {
    const u = i / N;
    if (u > head) break;
    const p = curve(u), q = curve(Math.min(1, u + 0.01)), dx = q[0] - p[0], dy = q[1] - p[1], L = Math.hypot(dx, dy) || 1;
    const o = i === 0 || i === N ? 0 : (r() * 2 - 1) * 14 * Math.min(1, u * 5);
    pts.push([p[0] - dy / L * o, p[1] + dx / L * o]);
  }
  if (head < 1) pts.push(curve(head));
  return { pts, r };
}
function drawManaBolt(ctx, rel) {
  if (rel < BOLT || rel > IMPACT + 0.15) return;
  const head = ease.in(seg(rel, BOLT, BOLT_FLY));
  const after = rel - IMPACT;
  const a = after < 0 ? 1 : after < 0.06 ? (Math.floor(after * 60) % 2 ? 0.55 : 1) : 1 - ease.in(seg(after, 0.04, 0.1));
  const { pts, r } = boltPoints(rel, head);
  drawBolt(ctx, pts, a, after < 0.06 ? 1.25 : 1);
  for (let f = 0; f < 2; f++) {
    const i = 4 + Math.floor(r() * (pts.length - 8));
    if (i < 1 || i >= pts.length - 1) continue;
    const p = pts[i], ang = r() * Math.PI * 2, len = 26 + r() * 40;
    drawBolt(ctx, zigzag(p, [p[0] + Math.cos(ang) * len, p[1] + Math.sin(ang) * len], 3, 8, r), a * 0.7, 0.55);
  }
  if (head < 1) {
    const H = curve(head);
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    glow(ctx, H[0], H[1], 40, LILAC, 0.8);
    glow(ctx, H[0], H[1], 14, PALE, 1);
    ctx.restore();
  }
}

/* ---- L'impact sur l'orbe : un eclair blanc sur le disque, deux ondes, 30 eclats de pixels, puis l'orbe reste
   illuminee 1,5 s ; le texte « 3/3 » eclate de 1,35 a 1 ; le troisieme cristal brille. ---- */
function drawOrbImpact(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, ORB[0], ORB[1], 150, BLUE, 0.5 * (1 - ease.inOut(seg(u, 0.1, 1.4))) + 0.25 * (1 - seg(u, 0, 0.2)));
  glow(ctx, ORB[0], ORB[1], 110, VIOLET, 0.45 * (1 - ease.out(seg(u, 0, 0.6))));
  if (u < 0.12) {
    ctx.globalAlpha = 0.75 * (1 - ease.out(u / 0.12));
    ctx.fillStyle = "rgb(" + PALE + ")";
    ctx.beginPath(); ctx.arc(ORB[0], ORB[1], ORB_R, 0, Math.PI * 2); ctx.fill();
    ctx.globalAlpha = 1;
    glow(ctx, ORB_HIT[0], ORB_HIT[1], 50, PALE, 0.8 * (1 - u / 0.12));
  }
  [[0, 10, LILAC], [0.06, 6, CYAN]].forEach(([d, w0, col]) => {
    const v = (u - d) / 0.36;
    if (v < 0 || v > 1) return;
    const k = ease.outCubic(v);
    ctx.strokeStyle = "rgba(" + col + "," + 0.9 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = lerp(w0, 1.5, k);
    ctx.beginPath(); ctx.arc(ORB[0], ORB[1], lerp(ORB_R, ORB_R + 150, k), 0, Math.PI * 2); ctx.stroke();
  });
  const r = rng(29);
  for (let i = 0; i < 30; i++) {
    const ang = (-150 + r() * 200) * Math.PI / 180, sp = 200 + r() * 340, life = 0.35 + r() * 0.35, s = r() < 0.4 ? 4 : 3;
    const v = u - r() * 0.03;
    if (v < 0 || v > life) continue;
    const x = ORB_HIT[0] + Math.cos(ang) * sp * v, y = ORB_HIT[1] + Math.sin(ang) * sp * v + 0.5 * 600 * v * v;
    const age = v / life;
    ctx.globalAlpha = 1 - ease.in(age);
    ctx.fillStyle = "rgb(" + (age < 0.3 ? PALE : age < 0.65 ? LILAC : BLUE) + ")";
    ctx.fillRect(Math.round(x), Math.round(y), s, s);
  }
  ctx.globalAlpha = 1;
  glow(ctx, NEW_GEM[0], NEW_GEM[1], 22, CYAN, 0.8 * (1 - ease.inOut(seg(u, 0.05, 1.2))));
  ctx.restore();
  if (u < 0.22) {     // le texte « 3/3 » eclate, puis se pose
    const k = ease.out(u / 0.22), s = lerp(1.35, 1, k), [x, y, w, h] = ORB_TEXT, c = [x + w / 2, y + h / 2];
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = 0.7 * (1 - k);
    ctx.drawImage(IMG.front_3, x, y, w, h, c[0] - w * s / 2, c[1] - h * s / 2, w * s, h * s);
    ctx.restore();
  }
}

/* Le Mage pendant la surtension : une lueur violette derriere lui, qui suit le crepitement. */
function drawAura(ctx, rel) {
  if (rel < CRACKLE) return;
  const a = ease.out(seg(rel, CRACKLE, 0.1)) * (1 - ease.inOut(seg(rel, IMPACT, 0.6)));
  heroLayer(ctx, FX.aura, 0.55 * a * (0.85 + 0.15 * Math.sin(rel * 40)), "lighter");
}

/* ---- La carte piochee : un dos de carte qui part de la pioche, suit un arc et se glisse au bout droit de la main.
   Simplifie : la main ne se rearrange pas et le compteur de la pioche ne bouge pas. Proposee : une traine
   d'etincelles violettes la suit, et un petit eclat violet quand elle arrive. ---- */
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
function cardPos(u) {
  const k = ease.inOut(cl(u));
  return [lerp(DRAW_FROM[0], DRAW_TO[0], k), lerp(DRAW_FROM[1], DRAW_TO[1], k) - 90 * Math.sin(Math.PI * k)];
}
function drawCardBack(ctx, u) {
  if (u < 0 || u > 1) return;
  const k = ease.inOut(u), [x, y] = cardPos(u);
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
function drawCardSparks(ctx, rel) {
  const u = (rel - CARD) / CARD_FLY;
  if (u < 0 || u > 1.8) return;
  const r = rng(47);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 40; i++) {
    const born = i / 40, life = 0.25 + r() * 0.25, dx = (r() - 0.5) * 40, dy = (r() - 0.5) * 30, s = r() < 0.3 ? 3 : 2;
    const v = (rel - (CARD + born * CARD_FLY)) / life;
    if (v < 0 || v > 1) continue;
    const p = cardPos(born);
    ctx.globalAlpha = 1 - ease.in(v);
    ctx.fillStyle = "rgb(" + (i % 3 ? LILAC : PALE) + ")";
    ctx.fillRect(Math.round(p[0] + dx * v), Math.round(p[1] + dy * v + 30 * v), s, s);
  }
  ctx.globalAlpha = 1;
  const land = rel - (CARD + CARD_FLY);
  if (land >= 0 && land < 0.4) {
    glow(ctx, DRAW_TO[0], DRAW_TO[1], 60, VIOLET, 0.6 * (1 - land / 0.4));
    for (let i = 0; i < 14; i++) {
      const ang = (-180 + r() * 180) * Math.PI / 180, sp = 120 + r() * 160, v = land;
      if (v > 0.35) continue;
      ctx.globalAlpha = 1 - v / 0.35;
      ctx.fillStyle = "rgb(" + (i % 2 ? PALE : LILAC) + ")";
      ctx.fillRect(Math.round(DRAW_TO[0] + Math.cos(ang) * sp * v), Math.round(DRAW_TO[1] - 20 + Math.sin(ang) * sp * v), 2, 2);
    }
  }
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

function render(ctx, key, t) {
  const now = key === "actuel", rel = t - ATTACK0;
  const L = now ? { crystal: 0, sigil: 0 } : levels(rel);
  const sh = now ? [0, 0] : shake(rel);
  const manaAt = now ? 0 : IMPACT;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.save();
  ctx.translate(sh[0], sh[1]);
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.drawImage(rel >= (now ? 0 : RECHARGE) ? IMG.medaillon_recharge : IMG.medaillon_pret, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  if (!now) drawAura(ctx, rel);
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top);
  if (!now) {
    drawPart(ctx, FX.sigil, L.sigil);
    drawPart(ctx, FX.crystal, L.crystal);
    drawCharge(ctx, rel);
    drawLink(ctx, rel);
    drawArcs(ctx, rel);
    drawCrackle(ctx, rel);
  }
  ctx.drawImage(IMG.hero_hud, 0, 0);
  if (now) drawBuffIcon(ctx, rel);
  ctx.drawImage(rel >= manaAt ? IMG.front_3 : IMG.front, 0, 0);
  if (!now) { drawManaBolt(ctx, rel); drawOrbImpact(ctx, rel); }
  ctx.restore();
  if (!now) drawCardSparks(ctx, rel);
  drawCardBack(ctx, (rel - (now ? 0 : CARD)) / CARD_FLY);
  drawTap(ctx, BUTTON, rel, 40);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(build);
}

const TIMES = { attack: ATTACK0, crackle: CRACKLE, arcs: ARCS, sigil: SIGIL, link: LINK, charge: CHARGE, bolt: BOLT,
  boltFly: BOLT_FLY, impact: IMPACT, shake: SHAKE, shakePx: SHAKE_PX, card: CARD, cardFly: CARD_FLY, settle: SETTLE,
  recharge: RECHARGE };
return { load, render, CYCLE, CYCLES, TIMES, FX, levels };
})();
