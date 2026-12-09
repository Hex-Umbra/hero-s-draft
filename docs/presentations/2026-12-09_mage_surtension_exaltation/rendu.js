/* Le moteur de la maquette de l'Exaltation (2026-12-09) : une couche sur la Surtension de mana validee le 09/12. La
   majeure Exaltation donne 2 Puissance pendant 2 tours (le statut might). Sa couche est un etat du Mage lie a ce statut,
   le verbe persist : apres l'eclair vers l'orbe, tout se passe d'abord comme dans la base ; puis le cristal reprend son
   souffle et s'embrase (eclair blanc, onde, eclats, une secousse de 4 px), une grande flamme violette en pixels jaillit
   du cristal et y reste, des grains d'arcane montent autour du Mage, la languette ⚡ 2 sort et le blason passe a 2. A la
   fin du tour 1, la duree baisse (le pulse statusTick) : la flamme flambe, puis baisse d'un cran, il reste un tour. A la
   fin du tour 2, la Puissance expire : un dernier sursaut, la flamme retombe en crachotant et s'eteint en fumee. Scenes :
   "base" (la Surtension validee), "propose" (avec la couche), "fin1" et "fin2". La page (index.html) et la table de
   montage de la video (video.html) le partagent. Le Mage garde son sprite livre. Une maquette. */
window.ExaltationRendu = (() => {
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
const CYCLES = { base: CYCLE, propose: CYCLE };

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
const NAMES = ["back_3", "front", "front_3", "hero_hud", "hero_hud_puissance", "medaillon_pret", "medaillon_recharge", "sprites/kobold",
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


/* =====================================================================================================================
   La couche Exaltation (la majeure "empower" : 2 Puissance pendant 2 tours, le statut "might"). Un etat du Mage lie a ce
   statut, le verbe persist : tant qu'il a cette Puissance, le cristal de son baton brule d'une grande flamme violette et
   des grains d'arcane montent autour de lui. Elle s'ajoute a la base validee le 09/12, qui ne change pas.
   ===================================================================================================================== */

/* La ligne de temps de la couche, en secondes depuis l'appui (la scene "propose"). */
const GATHER = [0.50, 0.62];   // apres l'impact sur l'orbe, le cristal reprend son souffle : des grains y convergent
const IGNITE = 0.62;           // l'embrasement : eclair blanc, onde, eclats, secousse, la flamme jaillit
const BLAST = 0.12, BLAST_PX = 4;  // la secousse de l'embrasement, plus petite que celle de l'orbe (6 px)
const TAB_IN = IGNITE + 0.02;  // la languette ⚡ 2 sort, le blason passe a 2
const MOTES_IN = IGNITE + 0.04;    // les grains d'arcane commencent a monter
const SETTLE_FLAME = [IGNITE + 0.07, 0.3];  // la flamme retombe de son jaillissement (1,3) a sa taille (1)
/* Les fins de tour (scenes "fin1" et "fin2"), en secondes depuis le debut de la scene. La Puissance est un statut
   durable : sa duree baisse a la fin du tour du heros (turn_phase_manager.dart, _closePhase). */
const END_PRESS = 0.6;         // l'appui sur Fin de tour
const TICK = 0.75;             // la duree baisse : le pulse "statusTick"
const LOWER = [TICK + 0.05, 0.45]; // fin du tour 1 : la flamme baisse d'un cran, il reste 1 tour
const FLAME_LOW = 0.7;         // la taille de la flamme quand il ne reste qu'un tour
const OUT = [TICK + 0.12, 0.55];   // fin du tour 2 : la Puissance expire, la flamme retombe et s'eteint
CYCLES.propose = 3.4; CYCLES.fin1 = 2.6; CYCLES.fin2 = 3.0;

const DEEP = "122,31,207";
const TAB = { x: 836, y: 680, w: 36, h: 46 };   // status_tabs.dart : le flanc gauche du Mage moins 44 px, 70 px sous sa
                                                //   couronne (ornament_layout.dart, tabSlot)
const CREST = [926, 549];      // le « 2 » ambre du blason (hero_crest.dart)
const END_TURN = [1455, 1000]; // le bouton de fin de tour

function hash2(x, y) {
  let h = (x * 374761393 + y * 668265263) >>> 0;
  h = ((h ^ (h >>> 13)) * 1274126177) >>> 0;
  return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
}
function noise(x, y) {
  const ix = Math.floor(x), iy = Math.floor(y), fx = x - ix, fy = y - iy;
  const sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy);
  const a = lerp(hash2(ix, iy), hash2(ix + 1, iy), sx), b = lerp(hash2(ix, iy + 1), hash2(ix + 1, iy + 1), sx);
  return lerp(a, b, sy);
}
const bump = (u, d) => (u < 0 || u > d ? 0 : Math.sin(Math.PI * u / d));

/* ---- La flamme du cristal, en pixels de 2 px : trois langues reunies, une grande au milieu et deux plus courtes qui
   penchent de chaque cote, qui enveloppent le cristal et montent au-dessus ; leur bord est ronge par un bruit qui defile
   vers le haut, et le tout est redessine 24 fois par seconde comme une animation en pixel art. Quatre tons, du violet
   profond au bord au coeur presque blanc. k : sa taille (1 = la flamme d'un tour plein, 0,7 = le dernier tour) ; heat :
   son eclat (1 au repos, plus a l'embrasement et au pulse). Quelques flammeches se detachent du haut et montent en
   s'eteignant. Elle passe sous la barre de vie du HUD, qui reste lisible. ---- */
const CELL = 2;
const TONGUES = [[0, 1, 1, 0], [-0.5, 0.62, 0.58, 1.7], [0.52, 0.7, 0.56, 3.1]];  // decalage, hauteur, largeur, phase
function drawFlame(ctx, t, k, heat) {
  if (k <= 0.02) return;
  const C = FX.crystal.center, tq = Math.floor(t * 24) / 24;
  const base = [C[0], C[1] + 12], Hf = 76 * k, Wf = 30 * Math.pow(k, 0.6);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, C[0], C[1] - 10 * k, 90 * k, VIOLET, Math.min(0.55, 0.3 * heat) * cl(k * 2));
  glow(ctx, C[0], C[1] - 20 * k, 40 * k, LILAC, Math.min(0.5, 0.22 * heat) * cl(k * 2));
  ctx.restore();
  const T = TONGUES.map(([dx, h, w, ph]) => {
    const hh = Hf * h * (0.9 + 0.1 * Math.sin(tq * 7 + ph) + 0.05 * Math.sin(tq * 17 + ph * 2));
    return { x: base[0] + dx * Wf, h: hh, w: Wf * w, ph, lean: dx * 0.5 };
  });
  const x0 = Math.floor((base[0] - 1.6 * Wf) / CELL) * CELL, x1 = base[0] + 1.6 * Wf;
  const y0 = Math.floor((base[1] - Hf * 1.05) / CELL) * CELL, y1 = base[1] + 0.3 * Hf;
  const cols = ["rgb(" + DEEP + ")", "rgb(" + VIOLET + ")", "rgb(" + LILAC + ")", "rgb(" + PALE + ")"];
  ctx.save();
  ctx.globalAlpha = 0.93;
  for (let y = y0; y <= y1; y += CELL) {
    for (let x = x0; x <= x1; x += CELL) {
      let I = 0;
      for (const g of T) {
        const v = (base[1] - y) / g.h;
        if (v < -0.28 || v > 1) continue;
        const ox = (Math.sin(v * 5.2 - tq * 8 + g.ph) * 3.6 + Math.sin(v * 11 - tq * 13 + g.ph) * 1.6) * v * k
          + g.lean * v * v * Wf;
        // une goutte : ronde au pied, la plus large un peu au-dessus, pointue en haut
        const w = g.w * Math.pow(Math.sin(Math.PI * Math.pow((v + 0.28) / 1.28, 0.7)), 0.9);
        if (w < 1) continue;
        const d = Math.abs(x + CELL / 2 - g.x - ox) / w;
        if (d >= 1) continue;
        const n = noise((x - base[0]) * 0.14 + g.ph, (y + tq * 150) * 0.11);
        I = Math.max(I, (1 - d) * heat * (g.h === T[0].h ? 1 : 0.85) - 0.3 * n * (0.2 + v) - 0.12 * v);
      }
      if (I <= 0) continue;
      ctx.fillStyle = cols[I > 0.74 ? 3 : I > 0.5 ? 2 : I > 0.2 ? 1 : 0];
      ctx.fillRect(x, y, CELL, CELL);
    }
  }
  ctx.restore();
  /* Les flammeches : une toutes les 0,12 s, qui part du haut de la flamme et monte 40 px en 0,35 s. */
  ctx.save();
  for (let i = Math.floor((t - 0.35) / 0.12); i <= Math.floor(t / 0.12); i++) {
    const age = t - i * 0.12;
    if (age < 0 || age > 0.35) continue;
    const r = rng(i * 7 + 3), u = age / 0.35;
    const x = base[0] + (r() * 2 - 1) * Wf * 0.5, y = base[1] - Hf * 0.78 - 40 * k * ease.out(u);
    const h = Math.round((6 - 4 * u) * k / CELL) * CELL || CELL;
    ctx.globalAlpha = (1 - u) * cl(k * 1.5);
    ctx.fillStyle = "rgb(" + (u < 0.4 ? LILAC : VIOLET) + ")";
    ctx.fillRect(Math.round(x / CELL) * CELL, Math.round(y / CELL) * CELL, CELL, h);
  }
  ctx.restore();
  /* Le cristal reste lisible dans la flamme : son calque allume, repose par-dessus a demi. */
  heroLayer(ctx, FX.crystal.lit, 0.55 * cl(k * 2), "source-over");
}

/* ---- Les grains d'arcane : 30 carres de 2 a 4 px qui montent autour du Mage en 1,6 a 2,2 s, en ondulant et en
   scintillant. dens : la part des grains qui naissent (1, puis 0,7 au dernier tour) ; stop : apres cet instant, plus
   aucun ne nait, ceux qui montent finissent leur course. ---- */
const MOTES = 30, MOTE_P = 1.9;
function drawMotes(ctx, t, from, stop, dens) {
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < MOTES; i++) {
    const r = rng(i * 11 + 5), dx = r() * 2 - 1, life = 1.6 + r() * 0.6, rise = 250 + r() * 90, s = r() < 0.4 ? 4 : r() < 0.5 ? 3 : 2;
    const ph = r() * 6.28, keep = r(), col = r();
    if (keep > dens) continue;
    const off = (i / MOTES) * MOTE_P;
    const m = Math.floor((t - from - off) / MOTE_P);
    for (const mm of [m, m - 1]) {
      const born = from + off + mm * MOTE_P;
      if (born < from || born > t || born > stop) continue;
      const age = t - born;
      if (age > life) continue;
      const u = age / life;
      const x = 960 + dx * 96 + Math.sin(age * 3 + ph) * 8, y = 930 - u * rise;
      const tw = (Math.floor(age * 12 + i) % 3) ? 1 : 0.55;
      const a = Math.sin(Math.PI * u) * tw;
      ctx.globalAlpha = a;
      ctx.fillStyle = "rgb(" + (col < 0.45 ? LILAC : col < 0.75 ? PALE : VIOLET) + ")";
      ctx.fillRect(Math.round(x), Math.round(y), s, s);
      if (s > 2) glow(ctx, x + s / 2, y + s / 2, 12, VIOLET, 0.45 * a);
    }
  }
  ctx.restore();
}

/* ---- La reprise de souffle (GATHER) : 14 grains filent vers le cristal et s'y fondent ; il remonte a 1,4. ---- */
function drawGather(ctx, rel) {
  if (rel < GATHER[0] || rel > IGNITE) return;
  const C = FX.crystal.center, r = rng(61);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 14; i++) {
    const ang = r() * Math.PI * 2, d0 = 50 + r() * 40, delay = r() * 0.04;
    const u = ease.in(seg(rel, GATHER[0] + delay, GATHER[1] - GATHER[0] - delay));
    if (u <= 0 || u >= 1) continue;
    const d = d0 * (1 - u);
    ctx.globalAlpha = 0.4 + 0.6 * u;
    ctx.fillStyle = "rgb(" + (i % 2 ? PALE : LILAC) + ")";
    ctx.fillRect(Math.round(C[0] + Math.cos(ang) * d), Math.round(C[1] + Math.sin(ang) * d * 1.2), 2, 2);
  }
  ctx.restore();
}

/* ---- L'embrasement (IGNITE) : un eclair blanc sur le cristal, une onde lilas, 26 eclats projetes vers le haut et
   les cotes qui retombent. La secousse est dans shakeLayer. ---- */
function drawIgnite(ctx, u) {
  if (u < 0 || u > 0.8) return;
  const C = FX.crystal.center;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  if (u < 0.2) {
    glow(ctx, C[0], C[1], lerp(40, 130, ease.out(u / 0.2)), PALE, 0.9 * (1 - ease.out(u / 0.2)));
    glow(ctx, C[0], C[1], 26, "255,255,255", 0.9 * (1 - u / 0.2));
  }
  const v = u / 0.32;
  if (v < 1) {
    const k = ease.outCubic(v);
    ctx.strokeStyle = "rgba(" + LILAC + "," + 0.85 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = lerp(7, 1.5, k);
    ctx.beginPath(); ctx.ellipse(C[0], C[1], lerp(14, 120, k), lerp(14, 96, k), 0, 0, Math.PI * 2); ctx.stroke();
  }
  const r = rng(83);
  for (let i = 0; i < 26; i++) {
    const ang = (-200 + r() * 220) * Math.PI / 180, sp = 170 + r() * 260, life = 0.35 + r() * 0.35;
    const s = r() < 0.35 ? 4 : r() < 0.6 ? 3 : 2, w = u - r() * 0.03;
    if (w < 0 || w > life) continue;
    const x = C[0] + Math.cos(ang) * sp * w, y = C[1] + Math.sin(ang) * sp * w + 0.5 * 760 * w * w, age = w / life;
    ctx.globalAlpha = 1 - ease.in(age);
    ctx.fillStyle = "rgb(" + (age < 0.25 ? PALE : age < 0.55 ? LILAC : age < 0.8 ? VIOLET : DEEP) + ")";
    ctx.fillRect(Math.round(x), Math.round(y), s, s);
  }
  ctx.restore();
}
/* Le pulse d'une fin de tour : une petite onde lilas autour du cristal. */
function drawTickRing(ctx, u, s) {
  const v = u / 0.4;
  if (v < 0 || v > 1) return;
  const C = FX.crystal.center, k = ease.outCubic(v);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + LILAC + "," + 0.8 * s * (1 - ease.in(v)) + ")";
  ctx.lineWidth = lerp(5, 1, k);
  ctx.beginPath(); ctx.ellipse(C[0], C[1] - 10, lerp(16, 80, k), lerp(20, 90, k), 0, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* L'extinction : trois bouffees de fumee violet gris qui montent du cristal, et quatre braises qui tombent. */
function drawSmoke(ctx, u) {
  if (u < 0 || u > 1.3) return;
  const C = FX.crystal.center, r = rng(97);
  ctx.save();
  for (let i = 0; i < 3; i++) {
    const w = u - i * 0.12;
    if (w < 0 || w > 0.9) continue;
    const k = w / 0.9, x = C[0] + (r() * 2 - 1) * 8 + Math.sin(w * 5 + i) * 6, y = C[1] - 20 - 70 * ease.out(k);
    const rad = 8 + 16 * k;
    ctx.globalAlpha = 0.6 * (1 - k);
    ctx.fillStyle = "rgb(150,136,176)";
    for (let j = 0; j < 7; j++) {
      const a = j / 7 * Math.PI * 2;
      ctx.fillRect(Math.round((x + Math.cos(a) * rad * 0.6) / 2) * 2, Math.round((y + Math.sin(a) * rad * 0.5) / 2) * 2, 4, 4);
    }
    ctx.fillRect(Math.round(x / 2) * 2 - 3, Math.round(y / 2) * 2 - 3, 6, 6);
  }
  ctx.globalCompositeOperation = "lighter";
  for (let i = 0; i < 4; i++) {
    const w = u - r() * 0.1, x = C[0] + (r() * 2 - 1) * 14, life = 0.5 + r() * 0.3;
    if (w < 0 || w > life) continue;
    ctx.globalAlpha = 1 - w / life;
    ctx.fillStyle = "rgb(" + VIOLET + ")";
    ctx.fillRect(Math.round(x), Math.round(C[1] + 10 + 120 * w * w + 20 * w), 2, 2);
  }
  ctx.restore();
}

/* ---- La languette de la Puissance (status_tabs.dart) : sur le flanc gauche du Mage, ou vont les bonus ; 36 x 46 px,
   le panneau des ornements (#14141E, liseré or #766734 de 2 px, rayon 6), l'emoji en haut, la valeur dessous, verte
   (le ton des bonus). Elle porte la valeur du statut, 2, pas sa duree : le jeu ne l'affiche pas sur la languette. ---- */
function drawTab(ctx, emoji, value, tin, tout, lit) {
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
    glow(ctx, cx, cy, 40, VIOLET, 0.55 * flare);
    ctx.restore();
  }
}
/* Le blason change : un bref eclat ambre sur la Puissance. */
function drawCrestFlash(ctx, u) {
  if (u < 0 || u > 0.3) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, CREST[0], CREST[1], 30, "255,191,64", 0.7 * (1 - u / 0.3));
  ctx.restore();
}
/* Un texte qui monte et s'efface, comme FloatingText. */
function drawFloat(ctx, c, u, txt, color) {
  if (u < 0 || u > 1.1) return;
  const y = c[1] - 40 * ease.outCubic(u / 1.1), s = u < 0.15 ? lerp(0.6, 1.1, u / 0.15) : lerp(1.1, 1, cl((u - 0.15) / 0.2));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(cl((u - 0.5) / 0.6));
  ctx.translate(c[0], y); ctx.scale(s, s);
  ctx.font = "bold 22px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 4; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(txt, 0, 0);
  ctx.fillStyle = color; ctx.fillText(txt, 0, 0);
  ctx.restore();
}

/* La secousse de l'embrasement : 4 px qui retombent en 0,12 s. */
function shakeLayer(u) {
  if (u < 0 || u > BLAST) return [0, 0];
  const A = BLAST_PX * (1 - u / BLAST) ** 2, k = Math.floor(u * 60);
  return [Math.round(A * Math.sin(k * 7.13 + 0.4)), Math.round(A * Math.sin(k * 41.7 + 2.1) * 0.8)];
}

/* ---- L'etat de la couche a l'instant rel de la scene key : la taille et l'eclat de la flamme, le niveau du cristal,
   les grains, la languette, le blason. ---- */
function layerState(key, rel) {
  if (key === "propose") {
    const jet = 1.3 * ease.out(seg(rel, IGNITE, 0.07)), set = ease.inOut(seg(rel, SETTLE_FLAME[0], SETTLE_FLAME[1]));
    const k = rel < IGNITE ? 0 : lerp(jet, 1, set);
    const heat = rel < IGNITE ? 0 : lerp(1.45, 1, ease.out(seg(rel, IGNITE, 0.3)));
    const gather = ease.in(seg(rel, GATHER[0], GATHER[1] - GATHER[0]));
    const crystal = rel < IGNITE ? lerp(0, 1.4, gather) : lerp(1.4, 0.95, ease.out(seg(rel, IGNITE, 0.3)));
    return { k, heat, crystal, motes: [IGNITE + 0.04, 1e9, 1], tab: rel - TAB_IN, tout: null, lit: 0,
      might: rel >= TAB_IN, aura: 0.2 * ease.out(seg(rel, IGNITE, 0.3)) };
  }
  const last = key === "fin2", pulse = bump(rel - TICK, 0.22);
  if (!last) {
    const low = ease.inOut(seg(rel, LOWER[0], LOWER[1]));
    return { k: lerp(1, FLAME_LOW, low) + 0.25 * pulse, heat: 1 + 0.7 * pulse, crystal: 0.95 + 0.4 * pulse,
      motes: [-20, 1e9, rel < TICK ? 1 : 0.7], tab: 5, tout: null, lit: pulse, might: true, aura: 0.2 + 0.15 * pulse };
  }
  const out = ease.in(seg(rel, OUT[0], OUT[1]));
  const sputter = rel > OUT[0] && rel < OUT[0] + OUT[1] && Math.floor(rel * 24) % 3 === 0 ? 0.75 : 1;
  return { k: FLAME_LOW * (1 - out) * sputter + 0.15 * pulse, heat: (1 + 0.4 * pulse) * (1 - 0.4 * out),
    crystal: (0.95 + 0.3 * pulse) * (1 - ease.inOut(seg(rel, OUT[0], OUT[1] + 0.2))), motes: [-20, TICK, 0.7],
    tab: 5, tout: rel - OUT[0], lit: pulse, might: rel < OUT[0], aura: 0.2 * (1 - out) };
}

/* ---- "base" : la Surtension validee le 09/12, telle quelle. "propose" : la base, puis la couche. "fin1" et "fin2" : la
   fin du tour 1 (la duree passe de 2 a 1, la flamme baisse d'un cran) et du tour 2 (la Puissance expire, la flamme
   s'eteint). ---- */
function render(ctx, key, t) {
  if (key === "fin1" || key === "fin2") { renderEnd(ctx, key, t); return; }
  const layer = key === "propose", rel = t - ATTACK0;
  const L = levels(rel), S = layer ? layerState(key, rel) : null;
  if (S) L.crystal = Math.max(L.crystal, S.crystal);
  const s0 = shake(rel), s1 = layer ? shakeLayer(rel - IGNITE) : [0, 0], sh = [s0[0] + s1[0], s0[1] + s1[1]];
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.save();
  ctx.translate(sh[0], sh[1]);
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.drawImage(rel >= RECHARGE ? IMG.medaillon_recharge : IMG.medaillon_pret, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  drawAura(ctx, rel);
  if (S) heroLayer(ctx, FX.aura, S.aura * (0.85 + 0.15 * Math.sin(rel * 3)), "lighter");
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top);
  drawPart(ctx, FX.sigil, L.sigil);
  drawPart(ctx, FX.crystal, L.crystal);
  if (S) drawFlame(ctx, t, S.k, S.heat);
  drawCharge(ctx, rel);
  drawLink(ctx, rel);
  drawArcs(ctx, rel);
  drawCrackle(ctx, rel);
  if (S) { drawGather(ctx, rel); drawMotes(ctx, rel, S.motes[0], S.motes[1], S.motes[2]); }
  ctx.drawImage(S && S.might ? IMG.hero_hud_puissance : IMG.hero_hud, 0, 0);
  if (S) { drawTab(ctx, "⚡", "2", S.tab, S.tout, S.lit); drawCrestFlash(ctx, rel - TAB_IN); }
  ctx.drawImage(rel >= IMPACT ? IMG.front_3 : IMG.front, 0, 0);
  drawManaBolt(ctx, rel); drawOrbImpact(ctx, rel);
  if (S) drawIgnite(ctx, rel - IGNITE);
  ctx.restore();
  drawCardSparks(ctx, rel);
  drawCardBack(ctx, (rel - CARD) / CARD_FLY);
  drawTap(ctx, BUTTON, rel, 40);
}

/* Une fin de tour, plus tard : la flamme vit, le joueur touche Fin de tour, la duree baisse. */
function renderEnd(ctx, key, t) {
  const S = layerState(key, t);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.drawImage(IMG.medaillon_recharge, 0, 0);
  for (const e of ENEMIES) ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top);
  heroLayer(ctx, FX.aura, S.aura * (0.85 + 0.15 * Math.sin(t * 3)), "lighter");
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top);
  drawPart(ctx, FX.crystal, S.crystal);
  drawFlame(ctx, t, S.k, S.heat);
  drawTickRing(ctx, t - TICK, key === "fin2" ? 0.6 : 1);
  if (key === "fin2") drawSmoke(ctx, t - OUT[0] - OUT[1] * 0.6);
  drawMotes(ctx, t, S.motes[0], S.motes[1], S.motes[2]);
  ctx.drawImage(S.might ? IMG.hero_hud_puissance : IMG.hero_hud, 0, 0);
  drawTab(ctx, "⚡", "2", S.tab, S.tout, S.lit);
  ctx.drawImage(IMG.front_3, 0, 0);
  if (key === "fin1") drawFloat(ctx, [TAB.x + TAB.w / 2, TAB.y - 14], t - TICK, "1 tour", "rgb(" + LILAC + ")");
  drawTap(ctx, END_TURN, t - END_PRESS, 46);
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
  recharge: RECHARGE, gather: GATHER, ignite: IGNITE, blast: BLAST, blastPx: BLAST_PX, tabIn: TAB_IN, motesIn: MOTES_IN,
  settleFlame: SETTLE_FLAME, endPress: END_PRESS, tick: TICK, lower: LOWER, flameLow: FLAME_LOW, out: OUT };
return { load, render, CYCLE, CYCLES, TIMES, FX, levels };
})();
