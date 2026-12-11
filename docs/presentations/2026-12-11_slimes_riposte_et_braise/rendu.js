/* Le moteur de la maquette "les slimes : la braise sans flammeches, les ripostes en quatre temps" (P-56,
   2026-12-11). Il part du moteur valide le 11/12 (B254, garde a cote dans rendu_b254.js) et ne change que deux choses :
   l'impact du Slime de braise (une eclaboussure de lave et des braises qui tombent, plus aucune flamme sur le heros)
   et les trois ripostes (le coup du heros porte, un arret sur image, l'element repart de la blessure, le heros recule).
   Scenes : "repos", une attaque par slime, et une riposte pour les trois elementaires ("rip_..."). */
window.EnnemisRendu = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* [ax] : l'axe du corps ; [gy] : la ligne du sol, sous laquelle rien ne se deforme ; [top] : le sommet ; [eyes] : les
   yeux, centre et demi-taille ; [soft] : la mollesse. En pixels du sprite. */
const FOES = {
  slime: { x: 331, y: 519, w: 128, h: 122, ax: 64, gy: 110, top: [62, 6], pile: [307, 376], eyes: [[45, 45], [79, 45]], eye: [5, 7], soft: 1.5, seed: 0 },
  braise: { x: 687, y: 430, w: 128, h: 124, ax: 64, gy: 98, top: [64, 6], pile: [663, 287], eyes: [[55, 69], [75, 69]], eye: [4, 6], soft: 0.6, seed: 1.7 },
  givre: { x: 1106, y: 425, w: 127, h: 129, ax: 63, gy: 108, top: [63, 14], pile: [1081, 282], eyes: [[49, 52], [75, 52]], eye: [4, 7], soft: 0.8, seed: 3.1 },
  orage: { x: 1469, y: 505, w: 113, h: 136, ax: 56, gy: 120, top: [56, 15], pile: [1437, 362], eyes: [[42, 63], [61, 63]], eye: [4, 6], soft: 1.1, seed: 4.6 },
};
const FPS = 12, A0 = 0.8;
const FIRE = ["#8e1f0e", "#d9480f", "#f98b1d", "#ffd84a", "#fff6c9"];
const FROST = ["#2d6fa3", "#4fa6da", "#8fdcf5", "#d2f6ff", "#ffffff"];
const VIOLET = ["#3b1363", "#6d28d9", "#a855f7", "#d8b4fe", "#f3e8ff"];
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const GOO = ["#16413f", "#2f7068", "#5d9c86", "#8fc79f", "#d3ecae"];      // les verts du Slime
/* Le coup de chaque attaque, en secondes depuis le debut de l'action ; [go] : l'instant ou la boule part. */
const ATTACKS = {
  slime: { who: "slime", go: 0.4, hit: 0.86, quake: 4, value: "-5", cycle: 3.2 },
  braise: { who: "braise", go: 0.4, hit: 0.82, quake: 6, value: "-4", cycle: 3.2 },
  givre: { who: "givre", go: 0.42, hit: 0.7, quake: 5, value: "-4", cycle: 3.2 },
  orage: { who: "orage", go: 0.42, hit: 0.6, quake: 6, value: "-5", cycle: 3.2 },
  /* Les ripostes, en secondes depuis le coup du heros. [stop] : l'arret sur image ; [go] : l'element repart ; [hit] :
     il touche le heros. Le Slime d'orage n'a pas de trajet : l'arc claque a l'instant du coup. */
  rip_braise: { who: "braise", rip: 1, stop: [0.05, 0.17], go: 0.17, hit: 0.27, quake: 4, state: "burn", cycle: 3.4 },
  rip_givre: { who: "givre", rip: 1, stop: [0.05, 0.15], go: 0.15, hit: 0.23, quake: 4, state: "freeze", cycle: 3.4 },
  rip_orage: { who: "orage", rip: 1, stop: [0.04, 0.16], go: 0, hit: 0.02, quake: 5, state: "shock", cycle: 3.4 },
};
ATTACKS.braise.state = "burn";
/* "auj_<attaque>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of ["slime", "braise", "givre", "orage"]) ATTACKS["auj_" + k] = { who: k, hit: 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
const CYCLES = { vide: 4, repos: 60 };
for (const k in ATTACKS) CYCLES[k] = ATTACKS[k].cycle;
const TIMES = { A0, ATTACKS };

const cl = (x) => Math.max(0, Math.min(1, x));
const seg = (t, a, d) => cl((t - a) / d);
const lerp = (a, b, u) => a + (b - a) * u;
const easeOut = (u) => 1 - (1 - u) * (1 - u);
const easeIn = (u) => u * u;
const bump = (t, a, d) => Math.sin(Math.PI * seg(t, a, d));
function hash(i, j) {
  let h = Math.imul(i | 0, 374761393) + Math.imul(j | 0, 668265263);
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
}
function noise(x, y) {
  const i = Math.floor(x), j = Math.floor(y), u = x - i, v = y - j;
  const a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v);
  return lerp(lerp(hash(i, j), hash(i + 1, j), a), lerp(hash(i, j + 1), hash(i + 1, j + 1), a), b);
}
const fbm = (x, y) => 0.65 * noise(x, y) + 0.35 * noise(x * 2.1 + 17, y * 2.1 + 5);
const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
const canvas = (w, h, read) => { const c = document.createElement("canvas"); c.width = w; c.height = h; return c.getContext("2d", { willReadFrequently: !!read }); };


/* ---- Les images, et ce qu'on en tire : les yeux fermes, les fentes de braise, les fils d'or de l'orage. ---- */
const IMG = {}, CUT = {};
const NAMES = ["t_decor", "t_heros", "t_ui", "sprites/epee_paladin"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function put(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
function prepare() {
  for (const n in FOES) {
    const f = FOES[n], c = canvas(f.w, f.h, true), [w, h] = [f.w, f.h]; c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, shine = new Uint8ClampedArray(w * h * 4), at = (x, y) => 4 * (y * w + x);
    if (n === "orage") { // ses deux petits eclairs peints s'en vont, ceux du moteur les remplacent
      const gone = [];
      for (let y = 0; y < 36; y++) for (let x = 0; x < w; x++) {
        const k = at(x, y), here = (x > 24 && x < 46 && y < 24) || (x > 74 && y > 12);
        if (here && d[k + 3] && d[k] > d[k + 2] + 30) { d[k + 3] = 0; gone.push([x, y]); }
      }
      for (let pass = 0; pass < 5; pass++) for (const [x, y] of gone) { // la gelee se referme dessous
        const k = at(x, y); if (d[k + 3] || x < 1 || y < 1) continue;
        let m = 0; const s = [0, 0, 0];
        for (let v = -1; v <= 1; v++) for (let u = -1; u <= 1; u++) { const q = at(x + u, y + v); if (d[q + 3] > 200 && d[q] < 130) { m++; for (let i = 0; i < 3; i++) s[i] += d[q + i]; } }
        if (m >= 4) { for (let i = 0; i < 3; i++) d[k + i] = s[i] / m; d[k + 3] = 255; }
      }
    }
    for (let i = 0; i < w * h; i++) { // ce qui brille
      const k = 4 * i, r = d[k], g = d[k + 1], b = d[k + 2], y = i / w | 0; if (d[k + 3] < 200) continue;
      if (n === "braise" && r > 150 && r > b * 2.6 && y < 100) shine.set([255, y < 66 ? 150 : 100, 30, y < 66 ? 255 : 110], k);
      if (n === "orage" && r > 80 && g > 70 && r > b + 18) shine.set([255, 225, 90, 255], k);
      if (n === "givre" && r > 226 && g > 240 && y < 108) shine.set([255, 255, 255, 90], k);
    }
    const open = put(w, h, new Uint8ClampedArray(d)), shut = canvas(w, h); shut.drawImage(open, 0, 0);
    for (const [ex, ey] of f.eyes) { // l'oeil ferme : la peau autour, et un trait
      const [a, b] = f.eye, s = at(ex - a - 2, ey), e = at(ex, ey);
      shut.fillStyle = "rgb(" + d[s] + "," + d[s + 1] + "," + d[s + 2] + ")"; shut.fillRect(ex - a, ey - b, 2 * a + 1, 2 * b + 1);
      shut.fillStyle = "rgb(" + d[e] + "," + d[e + 1] + "," + d[e + 2] + ")"; shut.fillRect(ex - a, ey + 1, 2 * a + 1, 2);
    }
    CUT[n] = { open, shut: shut.canvas, shine: put(w, h, shine) };
  }
  CUT.glints = []; const g = canvas(127, 129, true); g.drawImage(IMG["sprites/givre"], 0, 0); const q = g.getImageData(0, 0, 127, 129).data;
  for (let i = 0; i < 127 * 106; i++) if (q[4 * i + 3] > 200 && q[4 * i] > 215) CUT.glints.push([i % 127, i / 127 | 0]);
  const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG.t_heros, -HERO.x, -HERO.y); CUT.hero = hc.canvas;
}
function load() {
  return Promise.all(NAMES.map((n) => new Promise((ok, ko) => {
    const im = new Image(); im.onload = () => { IMG[n] = im; ok(); }; im.onerror = ko; im.src = n + ".png";
  }))).then(prepare);
}

/* ---- Les outils de dessin. ---- */
function glow(ctx, x, y, r, color, a) {
  if (a <= 0 || r <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + color + "," + Math.min(1, a) + ")"); g.addColorStop(1, "rgba(" + color + ",0)");
  ctx.fillStyle = g; ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}
function add(ctx, fn) { ctx.save(); ctx.globalCompositeOperation = "lighter"; fn(); ctx.restore(); }
/* Un disque en gros pixels de [p]. */
function disc(ctx, x, y, r, color, p) {
  p = p || 3; ctx.fillStyle = color;
  const X = Math.round(x / p) * p, Y = Math.round(y / p) * p;
  for (let v = -Math.ceil(r / p); v <= r / p; v++) {
    const half = Math.round(Math.sqrt(Math.max(0, r * r - (v * p) ** 2)) / p) * p;
    if (half > 0) ctx.fillRect(X - half, Y + v * p, 2 * half, p);
  }
}
const FIRES = new Map();     // les flammes deja calculees : elles ne changent que douze fois par seconde
/* Une flamme en pixels : [W] sa demi-largeur, [H] sa hauteur. [o] : sway, rise, fine (le grain), lean, p (la taille d'un pixel). */
function fire(ctx, x, y, W, H, T, pal, o) {
  o = o || {};
  const p = o.p || 1; T = Math.floor(T * FPS) / FPS; const step = p > 1 ? 4 : 1; W = Math.round(W / step) * step; H = Math.round(H / step / 2) * step * 2;
  const w = Math.min(220, Math.ceil(2 * W / p) + 44), h = Math.min(460, Math.ceil(H * 1.3 / p) + 8), ax = w / 2, ay = h - 6;
  if (W < 1.5 || H < 4) return;
  const key = [w, h, W.toFixed(1), H.toFixed(1), T.toFixed(2), pal[0], o.sway, o.rise, o.fine, o.lean ? o.lean.toFixed(0) : 0, o.seed, p, o.pinch, o.accent ? 1 : 0].join();
  const place = (c) => { ctx.imageSmoothingEnabled = false; ctx.drawImage(c, Math.round(x - ax * p), Math.round(y - ay * p), w * p, h * p); };
  const old = FIRES.get(key);
  if (old) { place(old); return; }
  const FB = canvas(w, h), im = FB.createImageData(w, h), P = pal.map(rgb), AC = o.accent && o.accent.map(rgb), Wp = W / p, Hp = H / p, fine = o.fine || 8.5, sw = (o.sway || 3.4) / p;
  for (let j = 0; j < h; j++) {
    const dy = j - ay, f = Math.max(0, -dy / Hp);
    if (f > 1.25) continue;
    const lean = (o.lean || 0) / p * f ** 1.4 + sw * f * (Math.sin(T * 4.3 - f * 4) + 0.45 * Math.sin(T * 7.9 - f * 7));
    const R = Wp * (1 - f / 1.25) ** 0.8 * (1 + 0.42 * Math.sin(Math.PI * Math.min(1, f * 1.5))) * (o.pinch ? lerp(0.5, 1, Math.min(1, f * 4)) : 1);
    for (let i = 0; i < w; i++) {
      const px = i - ax;
      if (dy > 0 && (px / (Wp * (o.pinch ? 0.5 : 1))) ** 2 + (dy / 5) ** 2 > 1) continue;
      const u = px - lean;
      if (Math.abs(u) > R + 9) continue;
      const n = fbm(u / fine + (o.seed || 0), dy / (fine * 1.5) + T * (o.rise || 5.4));
      const v = 1 - Math.abs(u) / Math.max(1, R) - 0.1 * f + (n - 0.5) * (0.5 + 2.1 * f);
      if (v < 0.12) continue;
      const c = v - 0.5 * f, tone = c > 0.85 ? 4 : c > 0.62 ? 3 : c > 0.36 ? 2 : v > 0.34 ? 1 : 0;
      const vio = AC && tone < 4 && fbm(u / (fine * 1.5) + 40, dy / (fine * 2.4) + T * (o.rise || 5.4) * 0.7 + 9) > 0.6 - 0.14 * f;
      im.data.set([...(vio ? AC : P)[tone], 255], (j * w + i) * 4);
    }
  }
  FB.putImageData(im, 0, 0);
  if (FIRES.size > 600) FIRES.delete(FIRES.keys().next().value);
  FIRES.set(key, FB.canvas); place(FB.canvas);
}
/* Des eclats : [n] points partis de (x, y) a l'instant t0. */
function sparks(ctx, t, t0, x, y, o) {
  const u = t - t0;
  if (u < 0 || u > o.life) return;
  for (let i = 0; i < o.n; i++) {
    const life = o.life * (0.55 + 0.45 * hash(i, o.seed));
    if (u > life) continue;
    const a = lerp(o.arc[0], o.arc[1], hash(i, o.seed + 1)) * Math.PI / 180, v = o.speed * (0.3 + 0.7 * hash(i, o.seed + 2));
    const sz = (o.size || 3) + (hash(i, o.seed + 3) > 0.55 ? 2 : 0);
    ctx.fillStyle = o.tones[Math.min(o.tones.length - 1, Math.floor(u / life * o.tones.length))];
    ctx.globalAlpha = 1 - 0.6 * u / life;
    ctx.fillRect(Math.round(x + (hash(i, o.seed + 4) - 0.5) * (o.wide || 0) + Math.cos(a) * v * u), Math.round(y + Math.sin(a) * v * u + 0.5 * o.g * u * u), sz, sz);
  }
  ctx.globalAlpha = 1;
}
/* Un eclat de glace : un fuseau a facettes, la pointe vers l'angle [a]. */
function shard(ctx, x, y, len, wid, a, alpha) {
  ctx.save(); ctx.translate(x, y); ctx.rotate(a); ctx.globalAlpha *= alpha === undefined ? 1 : alpha;
  const poly = (pts, c) => { ctx.fillStyle = c; ctx.beginPath(); pts.forEach(([p, q], i) => i ? ctx.lineTo(p, q) : ctx.moveTo(p, q)); ctx.fill(); };
  poly([[len, 0], [len * 0.1, wid + 2], [-len * 0.5, 0], [len * 0.1, -wid - 2]], "#1d4a78");
  poly([[len - 3, 0], [len * 0.1, -wid], [-len * 0.42, 0]], "#e6fbff");
  poly([[len - 3, 0], [len * 0.1, wid], [-len * 0.42, 0]], "#63b4e0");
  poly([[len * 0.75, 0], [len * 0.1, -wid * 0.4], [-len * 0.3, 0], [len * 0.1, wid * 0.4]], "#a9e6f9");
  ctx.restore();
}
/* Le trace d'un eclair entre deux points. */
function boltPath(x0, y0, x1, y1, seed, rough) {
  const len = Math.hypot(x1 - x0, y1 - y0), n = Math.max(3, Math.round(len / 24)), nx = -(y1 - y0) / len, ny = (x1 - x0) / len, pts = [];
  for (let i = 0; i <= n; i++) {
    const u = i / n, k = i && i < n ? (hash(i, seed) - 0.5) * 2 * (rough || 18) : 0;
    pts.push([x0 + (x1 - x0) * u + nx * k, y0 + (y1 - y0) * u + ny * k]);
  }
  return pts;
}
const VBOLT = ["#4c1d95", "#a855f7", "#dcb6ff", "#ffffff"];
function bolt(ctx, pts, w, a, tones) {
  if (a <= 0) return;
  tones = tones || BOLT;
  ctx.save(); ctx.globalAlpha *= a; ctx.lineJoin = "miter"; ctx.lineCap = "butt";
  const go = (c, lw) => { ctx.strokeStyle = c; ctx.lineWidth = lw; ctx.beginPath(); pts.forEach(([x, y], i) => i ? ctx.lineTo(Math.round(x), Math.round(y)) : ctx.moveTo(Math.round(x), Math.round(y))); ctx.stroke(); };
  ctx.shadowColor = tones === VBOLT ? "rgba(170,90,255,.9)" : "rgba(255,205,60,.9)"; ctx.shadowBlur = 5 * w; go(tones[1], w + 2); ctx.shadowBlur = 0;
  go(tones[2], w); if (w > 2) go(tones[3], w * 0.45);
  ctx.restore();
}
function ring(ctx, x, y, r, sq, lw, color, a) {
  if (a <= 0 || r <= 0) return;
  ctx.save(); ctx.globalAlpha *= a; ctx.strokeStyle = color; ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(x, y, r, r * sq, 0, 0, 2 * Math.PI); ctx.stroke(); ctx.restore();
}
function floating(ctx, t, t0, text, x, y, color, size) {
  const u = t - t0;
  if (u < 0 || u > 1.1) return;
  ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.7, 0.4);
  ctx.font = "700 " + size + "px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.shadowColor = "rgba(0,0,0,.9)"; ctx.shadowBlur = 4; ctx.shadowOffsetX = 2; ctx.shadowOffsetY = 2;
  ctx.fillStyle = color; ctx.fillText(text, x, y - 50 * easeOut(u / 1.1)); ctx.restore();
}
/* Les fentes au sol autour d'un impact. */
function cracks(ctx, x, y, R, a, color, seed, sq) {
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha *= a; ctx.lineJoin = "miter";
  for (const [c, lw] of [["rgba(20,14,18,.85)", 7], [color, 3]]) for (let i = 0; i < 9; i++) {
    const an = (i + 0.6 * hash(i, seed)) / 9 * 2 * Math.PI, L = R * (0.6 + 0.4 * hash(i, seed + 1));
    ctx.strokeStyle = c; ctx.lineWidth = lw; ctx.beginPath(); ctx.moveTo(x, y);
    for (let k = 1; k <= 4; k++) { const q = an + (hash(i * 7 + k, seed) - 0.5) * 0.7; ctx.lineTo(x + Math.cos(q) * L * k / 4, y + Math.sin(q) * L * k / 4 * sq); }
    ctx.stroke();
  }
  ctx.restore();
}

/* ---- Le corps : une pose { sy (la hauteur), wob (l'ondulation), shut (les yeux fermes), white (l'eclat d'un coup),
   lean (il penche, -1 a gauche, 1 a droite), jit (il tremble, en pixels), tint (la couleur de son element) }. ---- */
const BODY = canvas(220, 260);
const wide = (sy) => sy < 1 ? 1 + (1 - sy) * 0.72 : 1 / Math.pow(sy, 0.62);      // le volume ne change pas
function gel(ctx, n, p, t) {
  const f = FOES[n], c = BODY, ox = 110, oy = 220, sx = wide(p.sy), flat = n !== "slime", splay = cl((1 - p.sy) / 0.2);
  c.globalCompositeOperation = "source-over"; c.globalAlpha = 1; c.clearRect(0, 0, 220, 260); c.imageSmoothingEnabled = false;
  const H = Math.round(f.gy * p.sy), img = p.shut ? CUT[n].shut : CUT[n].open, lean = 16 * (p.lean || 0);
  const strips = (im) => {
    for (let i = 0; i < H; i++) { // i : la ligne, depuis le sol
      const v = i / H, src = f.gy - 1 - Math.floor(i / p.sy); if (src < 0) break;
      const k = flat ? lerp(1, sx, cl(v * 5)) : sx * lerp(1, lerp(1.06, 0.97, v), splay);
      const wave = p.wob * v ** 1.4 * Math.sin(t * 5.2 - v * 2.6 + f.seed), W = Math.round(f.w * k);
      c.drawImage(im, 0, src, f.w, 1, Math.round(ox - f.ax * k + wave + lean * v ** 1.3), oy - 1 - i, W, 1);
    }
  };
  c.drawImage(img, 0, f.gy, f.w, f.h - f.gy, ox - f.ax, oy, f.w, f.h - f.gy);
  strips(img);
  if (p.shine > 0) { c.globalCompositeOperation = "lighter"; c.globalAlpha = cl(p.shine); strips(CUT[n].shine); c.globalAlpha = 1; }
  if (p.white > 0) { c.globalCompositeOperation = "source-atop"; c.fillStyle = "rgba(255,255,255," + p.white + ")"; c.fillRect(0, 0, 220, 260); }
  if (p.tint > 0) { c.globalCompositeOperation = "source-atop"; c.fillStyle = "rgba(" + RIP_TINT[n] + "," + p.tint + ")"; c.fillRect(0, 0, 220, 260); }
  ctx.drawImage(c.canvas, f.x + f.ax - ox + (p.jit || 0), f.y + f.gy - oy);
}
/* Le sommet du corps, dans la scene. */
const crown = (n, p, t) => { const f = FOES[n]; return [f.x + f.top[0] + p.wob * Math.sin(t * 5.2 - 2.6 + f.seed), f.y + f.gy - (f.gy - f.top[1]) * p.sy]; };
const spring = (x, a) => 1 + a * Math.exp(-5.5 * x) * Math.cos(21 * x);
function pose(n, key, t, today) {
  const f = FOES[n], at = ATTACKS[key], me = at && at.who === n && !today, u = me ? t - A0 : -1, s = f.soft;
  if (today) return { sy: 1, wob: 0, shut: false, shine: 0, white: 0, u: -1 };
  const beat = (t + f.seed * 1.3) % 3.4, idle = 1 + 0.032 * s * Math.sin(t * 2.4 + f.seed), b = (t + f.seed * 0.9) % 2.9;
  const p = { sy: idle, wob: 1.6 * s * (1 + 1.3 * Math.exp(-2 * beat)), shut: b > 2.75, shine: n === "braise" ? 0.28 + 0.26 * Math.sin(t * 2.6) : n === "orage" ? 0.1 + 0.5 * cl(Math.sin(t * 3.1)) ** 3 : 0.1 + 0.1 * Math.sin(t * 2), white: 0, u };
  if (u < 0) return p;
  const g = at.go;
  if (at.rip) { // le coup l'enfonce du cote d'ou il vient, l'arret le tient ecrase, la riposte le detend vers le heros
    const [s0, s1] = at.stop, d = side(n), k = u < s0 ? easeOut(u / s0) : 1, r = u - s1 - 0.07;
    if (u < s1) { p.sy = lerp(1, 0.72, k); p.lean = -d * k; p.wob = 0; p.jit = u > s0 ? (Math.floor(u * 60) % 2 ? 1 : -1) : 0; }
    else if (r < 0) { const e = easeOut((u - s1) / 0.07); p.sy = lerp(0.72, 1.2, e); p.lean = d * lerp(-1, 0.45, e); p.wob = 0.4; }
    else { p.sy = spring(r, 0.2); p.lean = d * 0.45 * Math.exp(-9 * r) * Math.cos(20 * r); p.wob += 3 * Math.exp(-3 * r); }
    p.shut = u < s0;
    p.tint = u < s0 ? 0.55 * k : u < s1 ? 0.4 + 0.15 * Math.sin((u - s0) * 52) : 0.45 * (1 - seg(u, s1, 0.25));
    p.shine += u < s1 ? 1 : 1 - seg(u, s1, 0.5);
    return p;
  }
  const low = n === "braise" || n === "givre" ? 0.74 : 0.68, high = n === "slime" ? 1.3 : n === "orage" ? 1.24 : 1.18;
  if (u < g - 0.12) { p.sy = lerp(idle, low, easeOut(seg(u, 0, 0.2))); p.wob = u > 0.16 ? 2.4 * Math.sin(u * 90) : 0.5; p.shut = u > 0.05; p.shine += 0.8 * seg(u, 0.05, 0.2); }
  else if (u < g) { p.sy = lerp(low, high, easeIn(seg(u, g - 0.12, 0.11))); p.wob = 0.4; p.shut = u < g - 0.05; p.shine += 0.9; }
  else if (u < g + 0.09) p.sy = lerp(high, 0.84, easeOut(seg(u, g, 0.09)));
  else { p.sy = spring(u - g - 0.09, -0.16) * idle; p.wob += 2.4 * Math.exp(-3 * (u - g)); }
  if (u >= g) p.shine += 0.7 * (1 - seg(u, g, 0.4));
  return p;
}

/* ---- Au repos, ce qui vit autour d'eux. ---- */
function around(ctx, n, p, t, front) {
  const f = FOES[n], N = Math.floor((t + 20) * FPS), cx = f.x + f.ax, top = crown(n, p, t);
  if (n === "slime" && front) { // une bulle monte dans sa gelee
    for (let i = 0; i < 4; i++) {
      const a = (t + 9 + i * 0.8) / 2.6, m = Math.floor(a), q = a - m, y = f.y + f.gy - 14 - 62 * q * p.sy, x = cx + (hash(m, i) - 0.5) * 40 + 3 * Math.sin(q * 9 + i), r = 2 + Math.round(2 * hash(m, i + 4));
      ctx.globalAlpha = 0.75 * Math.sin(Math.PI * q); ctx.fillStyle = GOO[4]; ctx.fillRect(Math.round(x), Math.round(y), r, r);
    }
  }
  if (n === "braise") {
    if (!front) { add(ctx, () => glow(ctx, cx, f.y + 84, 92, "255,110,30", (0.22 + 0.3 * p.shine) * (0.85 + 0.15 * noise(t * 5, 1)))); fire(ctx, top[0], top[1] + 14, 12, 26 + 22 * p.shine, t + 3, FIRE, { sway: 4, fine: 6 }); }
    else for (let i = 0; i < 9; i++) {
      const life = 1.2 + hash(i, 4), a = (t + 9 + i * 0.4) / life, m = Math.floor(a), q = a - m, z = hash(m, i) > 0.6 ? 3 : 2;
      ctx.globalAlpha = 1 - q; ctx.fillStyle = FIRE[4 - Math.min(3, Math.floor(q * 4))]; ctx.fillRect(Math.round(cx + (hash(m, i + 2) - 0.5) * 84 + 6 * Math.sin(q * 7 + i)), Math.round(f.y + 92 - 96 * q), z, z);
    }
  }
  if (n === "givre" && front) {
    const b = (t % 2.6) / 1.4; // son souffle froid
    if (b < 1) for (let i = 0; i < 7; i++) { const q = cl(b * 1.3 - i * 0.04); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 0.45 * (1 - q); disc(ctx, cx + (hash(i, 31) - 0.5) * 50 * q, f.y + 70 + 34 * q, 3 + 8 * q, "#e6f8ff", 2); }
    ctx.globalAlpha = 1; // trois pics qui scintillent
    for (let i = 0; i < 3; i++) {
      const a = (t + i * 0.4) / 1.2, m = Math.floor(a), q = a - m, g = CUT.glints[Math.floor(hash(m, i + 60) * CUT.glints.length)], r = Math.round(5 * Math.sin(Math.PI * seg(q, 0, 0.4)));
      if (r > 0) { const y = Math.round(f.y + f.gy - (f.gy - g[1]) * p.sy); ctx.fillStyle = "#fff"; ctx.fillRect(f.x + g[0] - r, y, 2 * r + 1, 1); ctx.fillRect(f.x + g[0], y - r, 1, 2 * r + 1); }
    }
    ctx.fillStyle = "#eafaff";
    for (let i = 0; i < 8; i++) {
      const a = (t + 9 + i * 0.5) / 2.4, m = Math.floor(a), q = a - m, x = Math.round(cx + (hash(m, i) - 0.5) * 130 + 8 * Math.sin(q * 5 + i)), y = Math.round(f.y + 10 + 96 * q);
      ctx.globalAlpha = 0.9 * Math.sin(Math.PI * q); ctx.fillRect(x - 1, y, 3, 1); ctx.fillRect(x, y - 1, 1, 3);
    }
  }
  if (n === "orage") {
    const rage = cl(p.shine);
    if (!front) add(ctx, () => glow(ctx, cx, f.y + 60, 90, "150,110,255", 0.14 + 0.2 * rage));
    else {
      for (const [dx, a, s] of [[-20, -1.9, 1], [26, -0.9, 2]]) { const m = N + s * 7, y0 = top[1] + (s === 1 ? 6 : 14), L = 17 + 8 * hash(m, s) + 10 * rage; bolt(ctx, boltPath(top[0] + dx, y0, top[0] + dx + Math.cos(a) * L, y0 + Math.sin(a) * L, m, 7), 4, 1); }
      if (hash(N >> 1, 3) < 0.25 + 0.6 * rage) bolt(ctx, boltPath(top[0] - 20, top[1] - 10, top[0] + 30, top[1], N, 12), 2, 0.9, N % 3 ? BOLT : VBOLT);
      for (let i = 0; i < 2; i++) if (hash(N >> 1, i + 20) < 0.22 + 0.5 * rage) { const x = cx + (hash(N >> 1, i + 5) - 0.5) * 96, y = f.y + 40 + 70 * hash(N >> 1, i + 6); bolt(ctx, boltPath(x, y, x + 34 * (hash(N, i) - 0.5), y + 22, N + i, 8), 2, 0.8, VBOLT); }
    }
  }
  ctx.globalAlpha = 1;
}

/* ---- Ce qu'ils crachent. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const TO = [HX - 3, 700], ICE_TO = [HX + 2, 712];
const path = (p0, p1, p2, u) => [(1 - u) ** 2 * p0[0] + 2 * u * (1 - u) * p1[0] + u * u * p2[0], (1 - u) ** 2 * p0[1] + 2 * u * (1 - u) * p1[1] + u * u * p2[1]];
/* Le depart de la boule : posee sur le sommet, a l'instant ou le corps est le plus etire. */
const START = {};
function start(n) { if (!START[n]) { const p = pose(n, n, A0 + ATTACKS[n].go - 0.005); START[n] = crown(n, p, A0); START[n][1] -= 12; } return START[n]; }
function flight(n, u) { // ou est la boule, et vers ou elle va
  const at = ATTACKS[n], a = start(n), v = seg(u, at.go, at.hit - at.go), lift = { slime: 300, braise: 300, givre: 90, orage: 0 }[n], end = n === "givre" ? ICE_TO : TO;
  const mid = [lerp(a[0], end[0], 0.5), Math.min(a[1], end[1]) - lift], q = n === "orage" ? easeIn(v) : v;
  const P = n === "orage" ? (k) => [lerp(a[0], end[0], k), lerp(a[1], end[1], k)] : (k) => path(a, mid, end, k);
  const [x, y] = P(q), [x2, y2] = P(Math.min(1, q + 0.02)), [x1, y1] = P(Math.max(0, q - 0.02));
  return { x, y, v, an: Math.atan2(y2 - y1, x2 - x1), P, q };
}
const swell = (n, u) => easeOut(seg(u, ATTACKS[n].go - 0.2, 0.16));
/* La bosse qui pousse au sommet avant le depart. */
function knob(ctx, n, p, t) {
  const at = ATTACKS[n], u = p.u; if (u < at.go - 0.2 || u >= at.go) return;
  const k = swell(n, u), c = crown(n, p, t); ball(ctx, n, c[0], c[1] + 10 - 22 * k, k, -Math.PI / 2, t, 0);
}
const R0 = { slime: 17, braise: 17, givre: 16, orage: 15 };
function ball(ctx, n, x, y, k, an, t, speed) {
  const r = R0[n] * k; if (r < 2) return;
  if (n === "slime") {
    const st = 1 + 0.35 * speed;
    ctx.save(); ctx.translate(Math.round(x), Math.round(y)); ctx.rotate(an); ctx.scale(st, 1 / Math.sqrt(st)); ctx.rotate(-an);
    disc(ctx, 0, 0, r + 3, GOO[0], 2); disc(ctx, 0, 0, r, GOO[2], 2); disc(ctx, r * 0.2, r * 0.25, r * 0.7, GOO[1], 2); disc(ctx, -r * 0.1, -r * 0.12, r * 0.72, GOO[2], 2); disc(ctx, -r * 0.3, -r * 0.35, r * 0.32, GOO[4], 2); ctx.restore();
  } else if (n === "braise") {
    add(ctx, () => glow(ctx, x, y, r * 4, "255,120,30", 0.6));
    disc(ctx, x, y, r + 3, "#2a1416", 2); disc(ctx, x, y, r, FIRE[1], 2); disc(ctx, x - 1, y - 1, r * 0.72, FIRE[2], 2); disc(ctx, x - 2, y - 2, r * 0.4, FIRE[3], 2);
    for (let i = 0; i < 5; i++) { // la croute, par plaques inegales qui tournent
      const a = i * 1.26 + hash(i, 12) + t * 5, d = r * (0.55 + 0.35 * hash(i, 13)), z = Math.max(2, Math.round(r * (0.2 + 0.35 * hash(i, 14)) / 2) * 2);
      ctx.fillStyle = i % 2 ? "#3a1c1c" : "#52211a"; ctx.fillRect(Math.round((x + Math.cos(a) * d - z / 2) / 2) * 2, Math.round((y + Math.sin(a) * d - z / 2) / 2) * 2, z, Math.max(2, z - 2));
    }
  } else if (n === "givre") shard(ctx, x, y, 20 + 24 * k, 4 + 7 * k, an, 1);
  else {
    const N = Math.floor((t + 20) * 24);
    add(ctx, () => { glow(ctx, x, y, r * 5, "150,90,255", 0.5); glow(ctx, x, y, r * 2.6, "255,225,90", 0.7); });
    disc(ctx, x, y, r, BOLT[1], 2); disc(ctx, x, y, r * 0.65, BOLT[3], 2);
    for (let i = 0; i < 5; i++) { const a = hash(N, i) * 6.28; bolt(ctx, boltPath(x, y, x + Math.cos(a) * r * 2.4, y + Math.sin(a) * r * 2.4, N + i, 8), 2.5, 1, i % 2 ? VBOLT : BOLT); }
  }
}
/* Les pics qui se herissent autour du Slime de givre pendant qu'il se tasse. */
function bristle(ctx, p, k) {
  if (k <= 0) return; const f = FOES.givre, sx = wide(p.sy);
  for (let i = 0; i < 9; i++) { const a = (-165 + i * 18.75) * Math.PI / 180, x = f.x + f.ax + Math.cos(a) * 42 * sx, y = f.y + f.gy - 46 * p.sy + Math.sin(a) * 44 * p.sy; shard(ctx, x, y, (14 + 12 * hash(i, 3)) * k, 5 * k, a, 1); }
}
const A = {}, B = {};       // sous le heros, et devant lui

/* La flaque de gelee collee au heros, en pixels de 3 : des doigts tout autour, des coulures dessous, un reflet. */
function splat(ctx, X, Y, k, h, pal, drip) {
  pal = pal || GOO; drip = drip === undefined ? 1 : drip;
  const p = 3, run = [[-13, 16, 0.5, 2], [-7, 36, 0.8, 2], [0, 24, 0.6, 1], [5, 50, 1, 2], [11, 28, 0.7, 1], [15, 18, 0.4, 1]];
  const R = (i, j) => { // le rayon de la flaque dans cette direction, en pixels
    const a = Math.atan2(j, i); return k * (15 + 5.5 * Math.sin(a * 7 + 1) * (0.5 + noise(a * 2 + 9, 3)) + 4 * Math.sin(a * 4 + 2));
  };
  const inside = (i, j) => {
    if (Math.hypot(i * 0.86, j * 1.12) < R(i, j)) return true;
    for (const [x, L, s, w] of run) { const len = 8 + L * drip * easeOut(seg(h, 0.05, 0.9)) * s, tip = j > len - 4 ? w + 1 : w; if (h > 0.05 && j >= 0 && j <= len && Math.abs(i - x * k) <= tip) return true; }
    return false;
  };
  for (let j = -30; j < 100; j++) for (let i = -30; i <= 30; i++) {
    if (!inside(i, j)) continue;
    const edge = !inside(i - 1, j) || !inside(i + 1, j) || !inside(i, j + 1) || !inside(i, j - 1), low = !inside(i + 1, j + 2) || !inside(i + 3, j + 3), top = !inside(i - 2, j - 3) && j < 4;
    ctx.fillStyle = edge ? pal[0] : low ? pal[1] : top ? pal[3] : pal[2]; ctx.fillRect(Math.round(X / p + i) * p, Math.round(Y / p + j) * p, p, p);
  }
  ctx.fillStyle = pal[4]; for (const [i, j, w] of [[-8, -7, 4], [-9, -6, 2], [3, -9, 3]]) ctx.fillRect(Math.round(X / p + i * k) * p, Math.round(Y / p + j * k) * p, w * p, p);
}
/* Le Slime : la goutte de gelee, en cloche ; elle s'ecrase et coule. */
B.slime = (ctx, u, t) => {
  const at = ATTACKS.slime, h = u - at.hit;
  if (u >= at.go && h < 0) {
    const f = flight("slime", u);
    for (let i = 0; i < 8; i++) { const q = f.v - 0.035 * (i + 1); if (q < 0) continue; const [x, y] = f.P(q); disc(ctx, x + 6 * (hash(i, 3) - 0.5), y + 60 * (f.v - q), 8 - 0.8 * i, i % 2 ? GOO[2] : GOO[1], 2); }
    ball(ctx, "slime", f.x, f.y, 1 + 0.3 * f.v, f.an, t, 1);
  }
  if (h > 0) {
    const fade = 1 - seg(h, 0.95, 0.45), [X, Y] = TO, k = easeOut(seg(h, 0, 0.1));
    ctx.save(); ctx.globalAlpha = fade;
    splat(ctx, X, Y + 26 * easeOut(seg(h, 0.2, 1.2)), k, h);
    ctx.restore();
    sparks(ctx, t, A0 + at.hit, X, Y, { n: 34, life: 0.75, speed: 380, g: 900, arc: [170, 370], tones: [GOO[3], GOO[2], GOO[1]], seed: 4, size: 5, wide: 60 });
    ring(ctx, X, Y, 24 + 90 * easeOut(seg(h, 0, 0.25)), 0.7, 6, GOO[4], 0.8 * (1 - seg(h, 0.04, 0.2)));
  }
};
/* La lave, qui refroidit : vive, puis rouge, puis une croute sombre. */
const LAVA = [["#2a1416", "#d9480f", "#f98b1d", "#ffd84a", "#fff6c9"], ["#2a1416", "#8e1f0e", "#d9480f", "#f98b1d", "#ffd84a"],
  ["#1c0f10", "#3a1c1c", "#8e1f0e", "#d9480f", "#f98b1d"], ["#1c0f10", "#2a1416", "#3a1c1c", "#52211a", "#8e1f0e"]];
/* L'eclaboussure de lave collee au heros : elle s'ecrase, coule un peu, refroidit et s'efface. [k] : sa taille. */
function lava(ctx, X, Y, h, k) {
  if (h <= 0 || h > 1.05) return;
  ctx.save(); ctx.globalAlpha = 1 - seg(h, 0.75, 0.3);
  splat(ctx, X, Y + 14 * k * easeOut(seg(h, 0.15, 0.8)), k * easeOut(seg(h, 0, 0.08)), h, LAVA[h < 0.3 ? 0 : h < 0.5 ? 1 : h < 0.72 ? 2 : 3], 0.55 * k);
  ctx.restore();
}
/* Des braises : elles sautent, retombent au sol et s'y eteignent. */
function embers(ctx, t, t0, x, y, n, seed) {
  const u = t - t0; if (u < 0) return;
  for (let i = 0; i < n; i++) {
    const a = lerp(205, 335, hash(i, seed)) * Math.PI / 180, v = 150 + 230 * hash(i, seed + 1), vx = Math.cos(a) * v, vy = Math.sin(a) * v, g = 1500;
    const x0 = x + (hash(i, seed + 4) - 0.5) * 50, ground = FY - 6 + 22 * (hash(i, seed + 2) - 0.5), z = hash(i, seed + 3) > 0.5 ? 5 : 4;
    const T = (-vy + Math.sqrt(vy * vy + 2 * g * (ground - y))) / g, cool = 0.3 + 0.3 * hash(i, seed + 5);
    if (u > T + cool) continue;
    const w = Math.min(u, T), q = u < T ? 0 : (u - T) / cool;
    ctx.fillStyle = u < T ? (i % 3 ? FIRE[3] : FIRE[4]) : FIRE[Math.max(0, 2 - Math.floor(q * 3))];
    ctx.fillRect(Math.round(x0 + vx * w), Math.round(y + vy * w + 0.5 * g * w * w), z, u < T ? z : z - 1);
  }
}
/* Le Slime de braise : une boule de lave, en cloche ; elle s'ecrase en eclaboussure, ses braises tombent au sol.
   Plus aucune flamme ne reste sur le heros. */
B.braise = (ctx, u, t) => {
  const at = ATTACKS.braise, h = u - at.hit;
  if (u >= at.go && h < 0) {
    const f = flight("braise", u);
    for (let i = 7; i > 0; i--) { const q = f.v - 0.04 * i; if (q < 0) continue; const [x, y] = f.P(q); ctx.globalAlpha = 1 - i / 8; disc(ctx, x + 8 * (hash(i, Math.floor(t * 24)) - 0.5), y, 13 - 1.3 * i, FIRE[Math.max(0, 3 - (i >> 1))], 2); }
    ctx.globalAlpha = 1; ball(ctx, "braise", f.x, f.y, 1 + 0.3 * f.v, f.an, t, 1);
  }
  if (h > 0) {
    const [X, Y] = TO;
    add(ctx, () => glow(ctx, X, Y, 150, "255,130,30", 0.55 * (1 - seg(h, 0, 0.14))));       // un eclair bref, sans halo qui dure
    lava(ctx, X, Y, h, 0.85);
    embers(ctx, t, A0 + at.hit, X, Y, 14, 7);
  }
};
/* Le Slime de givre : un glacon, presque droit ; il se brise, le heros reste givre un instant. */
A.givre = (ctx, u) => {
  const h = u - ATTACKS.givre.hit; if (h <= 0) return;
  const k = easeOut(seg(h, 0, 0.2));
  ctx.globalAlpha = 0.5 * (1 - seg(h, 0.7, 0.5)); ctx.fillStyle = "#c9efff"; ctx.beginPath(); ctx.ellipse(FX, FY, 130 * k, 34 * k, 0, 0, 6.29); ctx.fill(); ctx.globalAlpha = 1;
};
B.givre = (ctx, u, t) => {
  const at = ATTACKS.givre, h = u - at.hit;
  if (u >= at.go && h < 0) {
    const f = flight("givre", u);
    for (let i = 4; i > 0; i--) { const q = f.v - 0.05 * i; if (q < 0) continue; const [x, y] = f.P(q); ctx.globalAlpha = 0.2; ball(ctx, "givre", x, y, 1.1, f.an, t, 1); }
    ctx.globalAlpha = 1; ctx.fillStyle = FROST[3];
    for (let i = 0; i < 12; i++) { const q = f.v - 0.4 * hash(i, 7); if (q < 0) continue; const [x, y] = f.P(q), z = 2 + Math.round(2 * hash(i, 8)); ctx.fillRect(Math.round(x + (hash(i, 9) - 0.5) * 26), Math.round(y + (hash(i, 10) - 0.5) * 26 + 30 * (f.v - q)), z, z); }
    ball(ctx, "givre", f.x, f.y, 1 + 0.5 * f.v, f.an, t, 1);
  }
  if (h > 0) {
    const [X, Y] = ICE_TO;
    add(ctx, () => glow(ctx, X, Y, 190, "150,220,255", 0.6 * (1 - seg(h, 0, 0.3))));
    ring(ctx, X, Y, 20 + 120 * easeOut(seg(h, 0, 0.25)), 0.8, 5, FROST[3], 1 - seg(h, 0.05, 0.2));
    for (let i = 0; i < 20; i++) {
      const life = 0.55 + 0.35 * hash(i, 1), q = h / life; if (q >= 1) continue;
      const a = lerp(180, 360, hash(i, 2)) * Math.PI / 180, v = 160 + 320 * hash(i, 3);
      shard(ctx, X + (hash(i, 8) - 0.5) * 60 + Math.cos(a) * v * h, Math.min(FY + 10, Y + Math.sin(a) * v * h + 800 * h * h), 9 + 15 * hash(i, 4), 3 + 4 * hash(i, 5), a + h * 9 * (hash(i, 6) - 0.5), 1 - easeIn(q));
    }
    sparks(ctx, t, A0 + at.hit, X, Y, { n: 24, life: 0.6, speed: 340, g: 600, arc: [160, 380], tones: FROST.slice().reverse(), seed: 5, size: 3 });
  }
};
/* Le Slime d'orage : une boule de foudre, toute droite et tres rapide. */
B.orage = (ctx, u, t) => {
  const at = ATTACKS.orage, h = u - at.hit, N = Math.floor((t + 20) * 24), a = start("orage");
  if (u >= at.go && h < 0) { const f = flight("orage", u); bolt(ctx, boltPath(a[0], a[1], f.x, f.y, N, 22), 4, 0.8, VBOLT); ball(ctx, "orage", f.x, f.y, 1.2, f.an, t, 1); }
  if (h > 0) {
    const [X, Y] = TO, k = 1 - seg(h, 0.05, 0.14);
    bolt(ctx, boltPath(a[0], a[1], X, Y, N, 26), 7, k); bolt(ctx, boltPath(a[0], a[1], X, Y, N + 5, 34), 4, k, VBOLT);
    add(ctx, () => { glow(ctx, X, Y, 200, "255,220,90", 0.55 * (1 - seg(h, 0, 0.3))); glow(ctx, X, Y, 240, "150,90,255", 0.4 * (1 - seg(h, 0, 0.4))); });
    for (let i = 0; i < 8; i++) if (h < 0.18) { const an = i / 8 * 6.28 + hash(N, i); bolt(ctx, boltPath(X, Y, X + Math.cos(an) * 120, Y + Math.sin(an) * 120, N + i, 16), 4, 1 - h / 0.18, i % 2 ? VBOLT : BOLT); }
    zaps(ctx, h, N, 0.8);
    sparks(ctx, t, A0 + at.hit, X, Y, { n: 36, life: 0.6, speed: 420, g: 700, arc: [180, 360], tones: [BOLT[3], VIOLET[3], BOLT[1]], seed: 3, size: 3 });
  }
};
function zaps(ctx, h, N, life) { // les arcs qui courent sur le heros
  if (h <= 0 || h > life) return;
  for (let i = 0; i < 4; i++) {
    if (hash(N >> 1, i) < 0.25 + 0.6 * h / life) continue;
    const m = (N >> 1) * 9 + i, x = HX + (hash(m, 1) - 0.5) * 120, y = HY + (hash(m, 2) - 0.45) * 300;
    bolt(ctx, boltPath(x, y, x + (hash(m, 3) - 0.5) * 100, y + (hash(m, 4) - 0.5) * 100, m, 12), 3, 1, i % 2 ? VBOLT : BOLT);
  }
}

/* ---- Les ripostes, en quatre temps : le coup du heros porte ; un arret sur image, le slime a la couleur de son
   element ; l'element repart de la blessure, droit sur le heros ; le heros recule et l'etat s'affiche. ---- */
const RIP_TINT = { braise: "255,140,40", givre: "225,246,255", orage: "255,235,120" };
const side = (n) => Math.sign(HX - FOES[n].x - FOES[n].ax) || 1;                             // de quel cote est le heros
const heart = (n) => [FOES[n].x + FOES[n].ax, FOES[n].y + FOES[n].gy - 50];                  // le milieu du corps, au repos
const wound = (n) => [FOES[n].x + FOES[n].ax + 8 * side(n), FOES[n].y + FOES[n].gy - 40];    // la blessure, le corps ecrase
/* L'epee du paladin, celle de la Frappe validee le 04/12 : elle nait sous le slime, prend son elan du cote du heros
   et fauche a travers le corps. [s] : en secondes, 0 au coup. */
function swordPose(n, s) {
  const c = heart(n), d = side(n), L = 175, at = (x, y, a) => ({ p: [c[0] + d * x, c[1] + y], a: d > 0 ? a : 180 - a });
  const born = at(30, 112, 270), wind = at(0.55 * L, -0.3 * L, 290), end = at(0.4 * L, 0.1 * L, 140);
  const mix = (A, B, k) => ({ p: [lerp(A.p[0], B.p[0], k), lerp(A.p[1], B.p[1], k)], a: lerp(A.a, B.a, k) });
  return s < -0.3 ? born : s < -0.14 ? mix(born, wind, easeOut(seg(s, -0.3, 0.16))) : mix(wind, end, easeIn(seg(s, -0.14, 0.16)));
}
function sword(ctx, n, at, u) {
  const s = u < 0 ? u : u < at.stop[1] ? 0 : u - at.stop[1];        // pendant l'arret, la lame reste dans le corps
  if (s < -0.46 || s > 0.2) return;
  const q = swordPose(n, s), L = 175, tip = (o, r) => [o.p[0] + Math.cos(o.a * Math.PI / 180) * L * r, o.p[1] + Math.sin(o.a * Math.PI / 180) * L * r];
  if (s > -0.14) { // la trainee de l'entaille
    const from = Math.max(-0.14, s - 0.07), fade = 1 - seg(u, 0.02, 0.1);              // elle s'efface pendant l'arret
    for (const [win, a] of [[1, 0.3], [0.45, 0.4]]) {
      const P = []; for (let k = 0; k <= 12; k++) P.push(swordPose(n, lerp(lerp(s, from, win), s, k / 12)));
      ctx.fillStyle = "rgba(255,248,225," + a * fade + ")"; ctx.beginPath();
      P.forEach((o, k) => { const e = tip(o, 1); if (k) ctx.lineTo(e[0], e[1]); else ctx.moveTo(e[0], e[1]); });
      for (let k = 12; k >= 0; k--) { const e = tip(P[k], 0.3); ctx.lineTo(e[0], e[1]); }
      ctx.fill();
    }
  }
  ctx.save(); ctx.globalAlpha = seg(s, -0.46, 0.08) * (1 - seg(s, 0.04, 0.16)); ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(q.p[0]), Math.round(q.p[1])); ctx.rotate((q.a + 90) * Math.PI / 180); ctx.drawImage(IMG["sprites/epee_paladin"], -30, -175); ctx.restore();
}
/* La fente de lave, sous la lame : elle s'ouvre au coup et chauffe pendant l'arret. [k] : ouverte ; [heat] : chaude. */
function crack(ctx, n, k, heat, a) {
  if (k <= 0 || a <= 0) return;
  const [x, y] = wound(n), d = side(n), N = Math.round(15 * k);
  ctx.save(); ctx.globalAlpha *= a;
  for (const [c, z] of [["#2a1416", 10], [FIRE[heat > 0.5 ? 2 : 1], 6], [FIRE[heat > 0.5 ? 4 : 3], 2]]) {
    ctx.fillStyle = c;
    for (let i = 0; i < N; i++) ctx.fillRect(Math.round((x + d * (28 - 4 * i)) / 2) * 2 - 2, Math.round((y - 6 + 0.8 * i + 5 * (hash(i, 17) - 0.5)) / 2) * 2 - z / 2, 4, z);
  }
  ctx.restore();
}
/* Un jet, de [a] a [b] : une tete et sa trainee, en gros pixels. [v] : 0 au depart, 1 a l'arrivee, et au-dela. */
function jet(ctx, a, b, v, tones, rim) {
  for (let k = 9; k >= 0; k--) {
    const q = v - 0.075 * k; if (q <= 0 || q >= 1) continue;
    const r = Math.max(3, 12 - 1.1 * k), o = k ? 7 * (hash(k, 5) - 0.5) : 0, x = lerp(a[0], b[0], q) + o, y = lerp(a[1], b[1], q) + o;
    if (k < 3) disc(ctx, x, y, r + 3, rim, 2);
    disc(ctx, x, y, r, tones[Math.max(0, 3 - Math.ceil(k / 3))], 2); if (!k) disc(ctx, x - 1, y - 1, r * 0.5, tones[4], 2);
  }
}
function riposte(ctx, n, u, t) {
  const at = ATTACKS["rip_" + n], w = wound(n), h = u - at.hit, N = Math.floor((t + 20) * 24), [s0, s1] = at.stop;
  const to = n === "givre" ? ICE_TO : TO, dir = Math.atan2(to[1] - w[1], to[0] - w[0]), deg = dir * 180 / Math.PI, v = (u - at.go) / (at.hit - at.go);
  if (n === "braise" && u >= 0) crack(ctx, n, cl(u / 0.04), seg(u, s0, s1 - s0), 1 - seg(u, s1 + 0.12, 0.3));
  sword(ctx, n, at, u);
  if (u < 0) return;
  if (n === "braise") { // la lave gicle de la fente
    add(ctx, () => glow(ctx, w[0], w[1], 70, "255,150,40", 0.5 * seg(u, s0, s1 - s0) * (1 - seg(u, s1, 0.12))));
    jet(ctx, w, to, v, FIRE, "#2a1416");
    sparks(ctx, t, A0 + at.go, w[0], w[1], { n: 12, life: 0.4, speed: 300, g: 700, arc: [deg - 35, deg + 35], tones: [FIRE[4], FIRE[3], FIRE[1]], seed: 8, size: 3, wide: 10 });
    lava(ctx, to[0], to[1], h, 0.6);
    if (h > 0) embers(ctx, t, A0 + at.hit, to[0], to[1], 7, 9);
  }
  if (n === "givre") { // un pic pousse vers le heros pendant l'arret, puis part
    const from = [w[0] + Math.cos(dir) * 26, w[1] + Math.sin(dir) * 26], at_ = (q) => [lerp(from[0], to[0], q), lerp(from[1], to[1], q)];
    if (u >= s0 && v < 0) shard(ctx, from[0], from[1], 56 * easeOut(seg(u, s0, 0.07)), 10, dir, 1);
    else if (v >= 0 && v < 1) {
      for (let i = 3; i > 0; i--) { const [x, y] = at_(Math.max(0, v - 0.09 * i)); shard(ctx, x, y, 56, 10, dir, 0.2); }
      const [x, y] = at_(v); shard(ctx, x, y, 56, 10, dir, 1);
    }
    if (h > 0) {
      for (let i = 0; i < 10; i++) {
        const life = 0.45 + 0.3 * hash(i, 1), q = h / life; if (q >= 1) continue;
        const a = lerp(180, 360, hash(i, 2)) * Math.PI / 180, sp = 140 + 260 * hash(i, 3);
        shard(ctx, to[0] + (hash(i, 8) - 0.5) * 50 + Math.cos(a) * sp * h, Math.min(FY + 10, to[1] + Math.sin(a) * sp * h + 800 * h * h), 8 + 12 * hash(i, 4), 3 + 3 * hash(i, 5), a + h * 9 * (hash(i, 6) - 0.5), 1 - easeIn(q));
      }
      sparks(ctx, t, A0 + at.hit, to[0], to[1], { n: 16, life: 0.5, speed: 300, g: 600, arc: [160, 380], tones: FROST.slice().reverse(), seed: 5, size: 3 });
    }
  }
  if (n === "orage") { // aucun trajet : l'arc relie la lame au heros des le coup, et tient tout l'arret
    const k = 1 - seg(u, s1 - 0.03, 0.05), e = [HX, HY - 30];
    if (k > 0) {
      add(ctx, () => { glow(ctx, w[0], w[1], 110, "255,220,90", 0.45 * k); glow(ctx, e[0], e[1], 150, "255,220,90", 0.35 * k); });
      bolt(ctx, boltPath(w[0], w[1], e[0], e[1], N, 26), 7, k); bolt(ctx, boltPath(w[0], w[1], e[0], e[1], N + 5, 34), 4, k, VBOLT);
      for (let i = 0; i < 5; i++) { const an = hash(N, i) * 6.28; bolt(ctx, boltPath(w[0], w[1], w[0] + Math.cos(an) * 64, w[1] + Math.sin(an) * 64, N + i, 12), 3, k, i % 2 ? VBOLT : BOLT); }
    }
    zaps(ctx, h, N, s1 + 0.25);
    sparks(ctx, t, A0 + s1, e[0], e[1], { n: 18, life: 0.5, speed: 340, g: 700, arc: [180, 360], tones: [BOLT[3], VIOLET[3], BOLT[1]], seed: 3, size: 3, wide: 60 });
  }
}
for (const n of ["braise", "givre", "orage"]) B["rip_" + n] = (ctx, u, t) => riposte(ctx, n, u, t);
/* Un mot qui claque : il grossit d'un coup, tient, puis s'efface en montant. */
function shout(ctx, t, t0, text, x, y, color) {
  const u = t - t0; if (u < 0 || u > 1.2) return;
  const z = 1 + 0.5 * (1 - easeOut(seg(u, 0, 0.1)));
  ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.8, 0.4); ctx.translate(x, y - 26 * easeOut(seg(u, 0.25, 0.9))); ctx.scale(z, z);
  ctx.font = "700 36px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle"; ctx.lineJoin = "round";
  ctx.strokeStyle = "rgba(10,20,14,.9)"; ctx.lineWidth = 6; ctx.strokeText(text, 0, 0); ctx.fillStyle = color; ctx.fillText(text, 0, 0); ctx.restore();
}
/* L'icone de l'etat pose sur le heros, a cote de sa Puissance et de son Armure : elle claque en gros pixels, puis
   reste. Les trois icones du jeu (effect_icons.json) sont redessinees ici en pixels. */
const ICONS = {
  burn: [["....o....", "....oo...", "...ooo...", "..oooo.o.", "..ooooooo", ".oooyoooo", ".ooyyyooo", "oooyyyyoo", "ooyyyyyoo", "ooyywyyoo", ".ooyyyoo.", "..ooooo.."], { o: "#ffab40", y: "#ffe082", w: "#fff8e1" }],
  freeze: [["....o....", ".o..o..o.", "..o.o.o..", "...ooo...", "oooowoooo", "...ooo...", "..o.o.o..", ".o..o..o.", "....o...."], { o: "#40c4ff", w: "#e1f5fe" }],
  shock: [["....ooo", "...ooo.", "..ooo..", ".ooo...", "ooooooo", "...ooo.", "..ooo..", ".ooo...", "ooo....", "oo.....", "o......"], { o: "#ffd740" }],
};
function state(ctx, kind, h) {
  if (h <= 0 || h > 1.7) return;
  const [rows, tones] = ICONS[kind], z = h < 0.05 ? 4 : h < 0.1 ? 3 : 2, cx = 1008, cy = 549, w = rows[0].length * z, hh = rows.length * z;
  ctx.save(); ctx.globalAlpha = 1 - seg(h, 1.4, 0.3);
  rows.forEach((row, j) => [...row].forEach((ch, i) => { if (ch === ".") return; ctx.fillStyle = tones[ch]; ctx.fillRect(Math.round(cx - w / 2) + i * z, Math.round(cy - hh / 2) + j * z, z, z); }));
  ctx.font = "700 " + 11 * z + "px 'Segoe UI', sans-serif"; ctx.textAlign = "left"; ctx.textBaseline = "middle"; ctx.lineJoin = "round";
  ctx.strokeStyle = "rgba(0,0,0,.85)"; ctx.lineWidth = 4; ctx.strokeText("1", cx + w / 2 + 5, cy + 1); ctx.fillStyle = tones.o; ctx.fillText("1", cx + w / 2 + 5, cy + 1);
  ctx.restore();
}

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { slime: "110,190,150", braise: "255,120,30", givre: "160,225,255", orage: "255,235,120" };
function hero(ctx, key, u) {
  const at = ATTACKS[key], h = at ? u - at.hit : -1, today = key.startsWith("auj_"), neo = at && !today && (at.rip || key === "braise");
  const jolt = h > 0 ? Math.round((at.rip ? 4 : 9) * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) {
    const n = at.who, live = at.rip ? u < at.stop[1] : h < 0.35, zap = !today && n === "orage" && live ? (Math.floor(h * 22) % 2 ? 0.55 : 0.05) : 0, a = Math.max(zap, 0.58 * (1 - seg(h, 0.1, !today && n === "givre" ? 0.8 : 0.45)));
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[n]) + "," + a + ")"; HL.fillRect(130, 72, 240, HERO.h);
  }
  if (!neo) { ctx.drawImage(HL.canvas, HERO.x, HERO.y + jolt); return; }
  /* Le corps recule dans le sens du coup, puis revient ; sa barre de vie et ses deux boutons ne bougent pas. Sous
     l'arc du Slime d'orage, il tremble sur place tant que dure l'arret, et ne recule qu'apres. */
  const c = heart(at.who), len = Math.hypot(HX - c[0], HY - c[1]), held = at.rip && at.who === "orage", r = held ? u - at.stop[1] : h;
  const push = r > 0 ? 13 * (1 - easeOut(seg(r, 0.03, 0.3))) * Math.min(1, r / 0.03) : 0, buzz = held && h > 0 && r < 0 ? (Math.floor(u * 60) % 2 ? 2 : -2) : 0;
  const dx = Math.round((HX - c[0]) / len * push) + buzz, dy = Math.round((HY - c[1]) / len * push), T = 62;
  ctx.drawImage(HL.canvas, 0, 0, HERO.w, T, HERO.x, HERO.y, HERO.w, T);
  ctx.drawImage(HL.canvas, 0, T, 130, HERO.h - T, HERO.x, HERO.y + T, 130, HERO.h - T);
  ctx.drawImage(HL.canvas, 370, T, 125, HERO.h - T, HERO.x + 370, HERO.y + T, 125, HERO.h - T);
  ctx.drawImage(HL.canvas, 130, T, 240, HERO.h - T, HERO.x + 130 + dx, HERO.y + T + dy, 240, HERO.h - T);
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const h = u - at.hit; if (h < 0 || h >= 0.22) return [0, 0];
  const a = at.quake * (1 - h / 0.22), k = Math.floor(u * 60);
  return [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
}
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.t_decor, 0, 0);
  const poses = {}; for (const n in FOES) poses[n] = pose(n, key, t, today);
  for (const n in FOES) { const f = FOES[n], k = lerp(1, wide(poses[n].sy), 0.8); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(f.x + f.ax * (1 - k)), f.y, Math.round(f.w * k), f.h); }
  for (const n in FOES) {
    const f = FOES[n], p = poses[n], me = at && at.who === n, dash = me && today && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0;
    if (today) { ctx.drawImage(IMG["sprites/" + n], f.x, f.y + dash); continue; }
    const own = me && !at.rip;
    around(ctx, n, p, t, false);
    if (own && n === "slime") knob(ctx, n, p, t);
    if (n === "givre" && me && u > 0) bristle(ctx, p, own ? easeOut(seg(u, 0.04, 0.2)) * (1 - seg(u, at.go + 0.1, 0.3)) : easeOut(seg(u, 0, 0.04)) * (1 - seg(u, at.stop[1] + 0.1, 0.3)));
    gel(ctx, n, p, t);
    if (own && n !== "slime") knob(ctx, n, p, t);
    around(ctx, n, p, t, true);
  }
  for (const n in FOES) ctx.drawImage(IMG["sprites/" + n + "_pile"], FOES[n].pile[0], FOES[n].pile[1]);
  if (at && A[key] && u > 0) A[key](ctx, u, t);
  hero(ctx, key, u);
  if (at && B[key] && u > -0.6) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.t_ui, 0, 0);
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, 1090, 690, "#f87171", 38);
  if (at && at.rip) { const f = FOES[at.who]; floating(ctx, t, A0, "-9", f.x + f.ax - 74 * side(at.who), f.y + 40, "#ffffff", 32); shout(ctx, t, A0 + at.stop[0], "Riposte !", f.x + f.ax, f.y - 26, "#69f0ae"); }
  if (at && at.state && !today) state(ctx, at.state, u - at.hit);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
