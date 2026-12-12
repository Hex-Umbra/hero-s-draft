/* Le moteur de la maquette des quatre autres ennemis du tier 2 (P-56, 2026-12-11) : Squelette, Voleur des cryptes,
   Golem d'argile, Zombie enrage. Tout est fait par le moteur, a partir des sprites livres : une partie (cape, tete) est
   deplacee de quelques pixels par un champ ; les pieces qui bougent beaucoup (epee, bouclier, machoire, bras) sont
   decoupees au montage ; la bile, la fumee, les pierres et les eclats sont dessines.
   Scenes : "vide" (aujourd'hui), "repos", une par action, et "auj_..." (l'action, aujourd'hui). */
window.EnnemisRenduB257 = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* [feet] : le pied, a l'ecran ; [ax, gy] : le pied, en pixels du sprite ; [pad] : la marge autour du sprite, pour ce
   qui en deborde ; [pile] : la pile, depuis le pied. */
const FOES = {
  squelette: { feet: [395, 629], w: 183, h: 316, ax: 91, gy: 304, pad: 14, pile: [-88, -447], seed: 0.4 },
  voleur: { feet: [751, 542], w: 217, h: 286, ax: 108, gy: 274, pad: 14, pile: [-88, -417], seed: 2.2 },
  golem: { feet: [1169, 542], w: 200, h: 286, ax: 100, gy: 274, pad: 14, pile: [-88, -417], seed: 1 },
  zombie: { feet: [1525, 629], w: 188, h: 286, ax: 94, gy: 274, pad: 14, pile: [-88, -417], seed: 4.6 },
};
const FPS = 12, A0 = 0.8;
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
const BLOOD = ["#ffc0a8", "#ff5a50", "#b3202c"];
const VENOM = ["#0f3d2a", "#1f7a45", "#3fc46b", "#8ff09a", "#e2ffd8"];
const BILE = ["#1c260b", "#48611a", "#7f9d2b", "#b9d04f", "#eff6b4"];
const STEEL = ["#15407d", "#2f7fe0", "#7cc0ff", "#e8f6ff"];
const SMOKE = ["#16141c", "#2e2a38", "#524c60"];
const CLAY = ["#26130d", "#5c3826", "#95633f", "#cf9c66", "#ecc88f"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [hold] : il repart ; [home] : il est revenu. */
const ATTACKS = {
  bouclier: { who: "squelette", go: 0.36, land: 0.54, hit: 0.6, hold: 0.8, home: 1.35, quake: 8, value: "-18", cycle: 3.7 },
  epee: { who: "squelette", go: 0.36, land: 0.54, hit: 0.66, hold: 0.86, home: 1.4, quake: 7, value: "-22", cycle: 3.5 },
  brise: { who: "voleur", go: 0.4, land: 0.56, hit: 0.48, hold: 0.9, home: 1.45, quake: 6, shield: "🛡️ -18", cycle: 3.6 },
  ombre: { who: "voleur", go: 0.2, land: 0.46, hit: 0.64, hold: 0.8, home: 1.2, quake: 6, value: "-13", cycle: 3.5 },
  pierres: { who: "golem", self: 1, go: 0.2, land: 1, hit: 99, hold: 1.1, home: 1.4, quake: 0, cycle: 4.4 },
  poings: { who: "golem", go: 0.46, land: 0.56, hit: 0.76, hold: 1, home: 1.35, quake: 9, value: "-26", cycle: 3.7 },
  bile: { who: "zombie", go: 0.42, land: 0.56, hit: 0.58, hold: 0.86, home: 1.2, quake: 5, value: "-11", cycle: 3.8 },
  griffes: { who: "zombie", go: 0.4, land: 0.56, hit: 0.62, hold: 0.84, home: 1.4, quake: 8, value: "-15", cycle: 3.6 },
};
/* "auj_<action>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) { const a = ATTACKS[k]; ATTACKS["auj_" + k] = { who: a.who, self: a.self, hit: a.self ? 99 : 0.2, quake: 0, value: a.value, shield: a.shield, cycle: a.cycle }; }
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

/* ---- Les champs : pour chaque ennemi, de combien se deplace un pixel quand une partie bouge d'une unite. ---- */
const ramp = (a) => { const u = cl(a); return u * u * (3 - 2 * u); };
const bell = (x, y, cx, cy, rx, ry) => Math.exp(-(((x - cx) / rx) ** 2) - ((y - cy) / ry) ** 2);
const turn = (x, y, px, py, w) => [-(y - py) * w, (x - px) * w];   // une rotation, pour de petits angles
const wave = (w, k, ph) => (x, y) => { const v = w(x, y); return v > 0.01 ? [v * Math.sin(k * y + ph), 0] : undefined; };
/* ---- Les pieces decoupees : quels pixels en sont, et le pivot. ---- */
function inside(poly, x, y) {
  let r = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const [a, b] = poly[i], [c, d] = poly[j]; if ((b > y) !== (d > y) && x < (c - a) * (y - b) / (d - b) + a) r = !r; }
  return r;
}
const BLADE = [[57, 135], [76, 135], [76, 150], [66, 152], [64, 161], [62, 163.5], [57, 163.5], [52, 172], [46, 182], [30, 207], [8, 232], [0, 232], [0, 222], [43, 162], [43, 146], [57, 147]];
/* [has] : le pixel est de la piece ; [left] : il reste aussi sur le corps (le joint). */
const PIECES = {
  squelette: {
    sword: { at: [30, 137], has: (x, y) => y < 175 && (x < 40 || (x < 53 && y < 125)) },
    shield: { at: [154.5, 163], has: (x, y) => x > 129 && ((x - 154.5) / 25.4) ** 2 + ((y - 163) / 52) ** 2 <= 1 },
  },
  voleur: { blade: { at: [67, 137], has: (x, y) => inside(BLADE, x + 0.5, y + 0.5) } },
  golem: {
    armL: { at: [34, 96], has: (x, y) => y > 86 && y < 215 && x < (y < 116 ? 52 : 49), left: (x, y) => y < 95 },
    armR: { at: [167, 96], has: (x, y) => y > 86 && y < 215 && x > (y < 116 ? 148 : y < 165 ? 152 : 154), left: (x, y) => y < 95 },
  },
  zombie: {
    armL: { at: [50, 66], has: (x, y) => y > 56 && y < 186 && x < (y < 72 ? 58 : y < 108 ? 61 : y < 148 ? 48 : 36), left: (x, y) => y < 68 },
    armR: { at: [142, 64], has: (x, y) => y > 56 && y < 194 && x > (y < 92 ? 130 : y < 178 ? 147 : 160), left: (x, y) => y < 68 },
  },
};
const FIELDS = {
  squelette: {
    skull: (x, y) => { const w = ramp((102 - y) / 14) * ramp((x - 66) / 8) * ramp((116 - x) / 8); return w > 0.01 ? turn(x, y, 92, 102, w) : undefined; },
    clothA: wave((x, y) => ramp((y - 178) / 50) * ramp((x - 78) / 5) * ramp((123 - x) / 4), 0.07, 0),
    clothB: wave((x, y) => ramp((y - 178) / 50) * ramp((x - 78) / 5) * ramp((123 - x) / 4), 0.07, Math.PI / 2),
    breath: (x, y) => [0, bell(x, y, 94, 118, 26, 26)],
  },
  voleur: {
    tailA: (x, y) => { const v = y < 248 && y > 150 ? ramp((x - 172) / 34) : 0; return v > 0.01 ? [0.5 * v * Math.sin(x * 0.09), v * Math.sin(x * 0.09)] : undefined; },
    tailB: (x, y) => { const v = y < 248 && y > 150 ? ramp((x - 172) / 34) : 0; return v > 0.01 ? [0.5 * v * Math.cos(x * 0.09), v * Math.cos(x * 0.09)] : undefined; },
    hemA: wave((x, y) => ramp((y - 210) / 30) * ramp((x - 94) / 5) * ramp((147 - x) / 4) + (x < 62 ? ramp((y - 200) / 40) * ramp((252 - y) / 4) : 0), 0.08, 0),
    hemB: wave((x, y) => ramp((y - 210) / 30) * ramp((x - 94) / 5) * ramp((147 - x) / 4) + (x < 62 ? ramp((y - 200) / 40) * ramp((252 - y) / 4) : 0), 0.08, Math.PI / 2),
    head: (x, y) => [0, ramp((64 - y) / 20)],
    breath: (x, y) => [(x - 120) / 40 * bell(x, y, 120, 85, 40, 30), 0],
  },
  golem: {
    belly: (x, y) => [(x - 100) / 50 * bell(x, y, 100, 130, 46, 36), (y - 120) / 70 * bell(x, y, 100, 130, 46, 36)],
    chest: (x, y) => [0, -bell(x, y, 100, 72, 48, 30)],
    head: (x, y) => [0, ramp((x - 72) / 8) * ramp((130 - x) / 8) * ramp((64 - y) / 14)],
  },
  zombie: {
    sway: (x, y) => [ramp((268 - y) / 260), 0],
    armL: (x, y) => x < (y < 108 ? 61 : y < 148 ? 48 : 36) && y > 60 ? turn(x, y, 50, 62, ramp((y - 60) / 40)) : undefined,
    armR: (x, y) => x > (y < 92 ? 131 : y < 178 ? 147 : 160) && y > 60 ? turn(x, y, 142, 62, ramp((y - 60) / 40)) : undefined,
    head: (x, y) => [-0.5 * bell(x, y, 72, 36, 26, 34), bell(x, y, 72, 36, 26, 34)],
    breath: (x, y) => [(x - 104) / 40 * bell(x, y, 104, 70, 34, 30), 0],
  },
};
const IMG = {}, CUT = {}, RIG = {}, STONES = [];
const NAMES = ["q_decor", "q_heros", "q_heros_armure", "q_ui", "sprites/golem_pile_armure"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function picture(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
function prepare() {
  for (const n in FOES) {
    const f = FOES[n], [w, h] = [f.w, f.h], c = canvas(w, h, true); c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, open = new Uint8ClampedArray(d), bare = new Uint8ClampedArray(d), dark = new Uint8ClampedArray(d);
    if (n === "squelette") { // la machoire : dessous, l'ombre de la bouche
      const jaw = new Uint8ClampedArray(d.length);
      for (let y = 88; y < 98; y++) for (let x = 85; x < 99; x++) { const k = 4 * (y * w + x); if (d[k] < 60 && y > 92) continue; jaw.set(d.subarray(k, k + 4), k); for (const a of [open, bare]) a.set([22, 13, 17, 255], k); }
      CUT.jaw = picture(w, h, jaw);
    }
    CUT[n] = {};
    for (const k in PIECES[n]) {
      const p = PIECES[n][k], a = new Uint8ClampedArray(d.length);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (p.has(x, y)) { const i = 4 * (y * w + x); a.set(d.subarray(i, i + 4), i); if (!p.left || !p.left(x, y)) bare[i + 3] = 0; }
      CUT[n][k] = picture(w, h, a);
    }
    for (let i = 0; i < d.length; i += 4) if (d[i + 3]) dark.set([18, 15, 24], i);
    const src = { open: new Uint32Array(open.buffer), bare: new Uint32Array(bare.buffer), dark: new Uint32Array(dark.buffer) };
    const P = f.pad, W = w + 2 * P, H = h + 2 * P, fields = {};
    for (const k in FIELDS[n]) { // [A] : le deplacement de chaque pixel ; [r0, r1] : les lignes ou il n'est pas nul
      const A = new Float32Array(W * H * 2); let r0 = H, r1 = 0;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = FIELDS[n][k](x - P, y - P); if (v && Math.abs(v[0]) + Math.abs(v[1]) > 0.015) { A[2 * (y * W + x)] = v[0]; A[2 * (y * W + x) + 1] = v[1]; r0 = Math.min(r0, y); r1 = Math.max(r1, y + 1); } }
      fields[k] = { A, r0, r1 };
    }
    RIG[n] = { P, W, H, fields, src, kept: new Map(), D: new Float32Array(W * H * 2), im: canvas(W, H).createImageData(W, H) };
  }
  for (const k of ["q_heros", "q_heros_armure"]) { const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG[k], -HERO.x, -HERO.y); CUT[k] = hc.canvas; }
  for (let s = 0; s < 8; s++) { // des pierres, aux couleurs de celles de ses epaules
    const rx = 10 + 8 * hash(s, 1), ry = rx * (0.74 + 0.2 * hash(s, 2)), W = Math.ceil(rx * 2.6), H = Math.ceil(ry * 2.6), c = canvas(W, H), tones = ["#1b1922", "#343a3a", "#50564e", "#737a69", "#969c83", "#b9b899"];
    const r = (X, Y) => { const a = Math.atan2(Y / ry, X / rx); return Math.hypot(X / rx, Y / ry) / (1 + 0.09 * Math.sin(2 * a + s) + 0.07 * Math.sin(3 * a + 2 * s)); };
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const X = x - W / 2 + 0.5, Y = y - H / 2 + 0.5, q = r(X, Y); if (q > 1.14) continue; const l = -0.45 * X / rx - 0.75 * Y / ry + 0.12 * (hash(x + 40 * s, y) - 0.5); c.fillStyle = q > 1 ? tones[0] : tones[l > 0.55 ? 5 : l > 0.2 ? 4 : l > -0.15 ? 3 : l > -0.5 ? 2 : 1]; c.fillRect(x, y, 1, 1); }
    STONES.push(c.canvas);
  }
}
/* Le sprite de [n], ses parties deplacees de [amp] ; [look] : quelle version du sprite. Gardee tant qu'elle sert. */
function warped(n, amp, look) {
  const g = RIG[n], f = FOES[n], names = Object.keys(g.fields).filter((k) => Math.abs(amp[k] || 0) > 0.004), key = look + names.map((k) => k + amp[k].toFixed(3)).join();
  const old = g.kept.get(key); if (old) return old;
  let c;
  if (g.kept.size >= 32) { const k = g.kept.keys().next().value; c = g.kept.get(k).getContext("2d"); g.kept.delete(k); } else c = canvas(g.W, g.H);
  const { W, H, P, D, im } = g, out = new Uint32Array(im.data.buffer), src = g.src[look] || g.src.open, w = f.w, h = f.h;
  D.fill(0); out.fill(0);
  for (const k of names) { const { A, r0, r1 } = g.fields[k], a = amp[k], end = 2 * r1 * W; for (let i = 2 * r0 * W; i < end; i++) D[i] += a * A[i]; }
  for (let y = 0, i = 0; y < H; y++) for (let x = 0; x < W; x++, i++) {
    const X = Math.floor(x - P - D[2 * i] + 0.5), Y = Math.floor(y - P - D[2 * i + 1] + 0.5);
    if (X >= 0 && Y >= 0 && X < w && Y < h) out[i] = src[Y * w + X];
  }
  c.putImageData(im, 0, 0); g.kept.set(key, c.canvas);
  return c.canvas;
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
/* ---- Le geste : ou est le corps, a l'instant u de l'action. { x, y : l'ecart ; s : la taille ; q : l'ecrasement ;
   rot ; k : 0 a sa place, 1 sur le heros ; dark : 0 a 1, en silhouette ; gone : 0 a 1, disparu }. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const GOAL = {
  bouclier: { to: [992, 818], s: 1.16, arc: 40 },
  epee: { to: [1014, 806], s: 1.14, arc: 130 },
  griffes: { to: [962, 838], s: 1.2, arc: 90 },
  brise: { to: [1150, 985], s: 1.16, arc: 0 },
};
const ASIDE = [1104, 914];                    // ou le Voleur surgit, a cote du heros
const easeInOut = (u) => u * u * (3 - 2 * u);
const spring = (x, a) => 1 + a * Math.exp(-6 * x) * Math.cos(22 * x);
const wide = (q) => q < 1 ? 1 + (1 - q) * 0.6 : 1 / Math.sqrt(q);
function move(n, key, u) {
  const at = ATTACKS[key], m = { x: 0, y: 0, s: 1, q: 1, rot: 0, k: 0, dark: 0, gone: 0 };
  if (!at || at.who !== n || key.startsWith("auj_") || u < 0) return m;
  const j = seg(u, at.hold, at.home - at.hold), shiver = u > 0.16 && u < at.go ? Math.round(1.7 * Math.sin(u * 92)) : 0, prep = easeOut(seg(u, 0, 0.22)), [sx, sy] = FOES[n].feet;
  if (key === "pierres") { m.q = u < 1.0 ? 1 - 0.05 * prep : spring(u - 1.0, 0.1); m.x = u > 0.2 && u < 1.0 ? Math.round(1.2 * Math.sin(u * 70)) : 0; return m; }
  if (key === "poings") { // il se dresse, les poings au ciel, puis s'ecrase
    const up = easeOut(seg(u, 0.06, 0.3)), d = seg(u, at.go, at.land - at.go), back = easeInOut(j);
    if (u < at.land) { m.q = lerp(1, 1.07, up) - 0.22 * easeIn(d); m.y = -30 * bump(u, 0.28, at.land - 0.28); m.x = shiver; } else m.q = lerp(0.85 + 0.05 * Math.exp(-10 * (u - at.land)) * Math.cos(40 * (u - at.land)), 1, back);
    m.s = 1 + 0.06 * (u < at.land ? up : 1 - back); return m;
  }
  if (key === "bile") { // il se penche en arriere, puis crache
    const b = prep * (1 - seg(u, at.go, 0.08)), f = seg(u, at.go, 0.08) * (1 - easeInOut(j)); m.rot = 0.07 * b - 0.09 * f; m.q = 1 + 0.04 * b - 0.05 * f; m.x = u > 0.16 && u < at.hold ? Math.round((u < at.go ? 1.6 : 2.4) * Math.sin(u * 95)) : 0; return m;
  }
  if (key === "ombre") { // il part en fumee, surgit a cote du heros, tranche, repart
    const out = seg(u, 0.18, 0.16), inn = seg(u, at.land - 0.04, 0.1), away = seg(u, at.hold, 0.14), back = seg(u, 1.04, 0.14);
    if (u < 0.36) return { ...m, q: 1 - 0.12 * prep, x: shiver, dark: out, gone: out };
    if (u < 0.98) { const l = easeIn(seg(u, at.hit - 0.08, 0.08)); return { ...m, x: ASIDE[0] - sx - 30 * l, y: ASIDE[1] - sy, s: 1.15, rot: 0.1 * seg(u, at.land, 0.1) * (1 - l) - 0.12 * l, k: 1, dark: Math.max(1 - inn, away), gone: Math.max(1 - inn, away) }; }
    return { ...m, dark: 1 - back, gone: 1 - back };
  }
  const g = GOAL[key], dx = g.to[0] - sx, dy = g.to[1] - sy, place = (k) => { m.k = k; m.x = dx * k; m.y = dy * k; m.s = lerp(1, g.s, k); };
  if (u < at.go) { m.x = shiver; m.q = lerp(1, 0.82, prep); m.y = key === "griffes" ? -2 * prep : 0; }
  else if (u < at.land) { const v = seg(u, at.go, at.land - at.go); place(key === "brise" ? v : easeIn(v)); m.y -= g.arc * Math.sin(Math.PI * v); m.q = 1 + 0.08 * Math.sin(Math.PI * v); m.rot = key === "brise" ? 0.3 * Math.sin(Math.PI * Math.min(1, v * 1.2)) : 0; }
  else if (u < at.hold) { place(1); m.q = key === "brise" ? lerp(0.86, 0.94, seg(u, at.land, 0.2)) : spring(u - at.land, -0.12); if (key === "brise") m.x += 26 * easeOut(seg(u, at.land, 0.2)); }
  else if (u < at.home) { place(1 - easeInOut(j)); if (key === "brise") m.x += 26 * (1 - j); m.y -= 110 * Math.sin(Math.PI * j); }
  else m.q = spring(u - at.home, -0.1);
  return m;
}

/* ---- Les parties qui bougent : au repos, puis pendant l'action. ---- */
const acts = (n, key, u) => { const at = ATTACKS[key]; return at && at.who === n && u >= 0 && u < at.home && !key.startsWith("auj_") ? at : null; };
function parts(n, key, t, u) {
  t = Math.floor(t * FPS) / FPS; u = u < 0 ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = t + 20 + f.seed, at = acts(n, key, u), prep = at && u < at.go ? easeOut(seg(u, 0, 0.2)) : 0, fly = at && u >= at.go && u < at.hold ? 1 : 0;
  if (n === "squelette") { const a = fly ? 7 : 3, w = fly ? 12 : 2.6; return { skull: 0.03 * Math.sin(T * 1.7) - 0.05 * prep, clothA: a * Math.sin(T * w), clothB: a * Math.cos(T * w), breath: 1.3 * Math.sin(T * 1.7) }; }
  if (n === "voleur") { const a = fly ? 9 : 4, w = fly ? 14 : 2.8; return { tailA: a * Math.sin(T * w), tailB: a * Math.cos(T * w), hemA: a * 0.7 * Math.sin(T * w + 1), hemB: a * 0.7 * Math.cos(T * w + 1), head: 1.3 * Math.sin(T * 1.9) + 3 * prep, breath: 1.4 * Math.sin(T * 1.9) }; }
  if (n === "golem") { const b = Math.sin(T * 1.6); return { belly: 3.2 * b, chest: 2 * Math.sin(T * 1.6 + 0.5), head: 1.6 * Math.sin(T * 1.6 + 1) + (at && key === "poings" && fly ? 5 : 0) }; }
  const jet = at && key === "bile" ? (u < at.go ? -8 * prep : u < at.hold ? 6 : 0) : 0, shaky = Math.sin(T * 1.5);
  return { sway: at ? 0 : 5 * shaky, armL: at ? 0 : 0.05 * Math.sin(T * 1.5 + 1), armR: at ? 0 : 0.05 * Math.sin(T * 1.5 + 1.4), head: 1.8 * Math.sin(T * 2.3) + jet, breath: 1.6 * Math.sin(T * 2.3) + (jet < 0 ? 5 * prep : 0) };
}
/* Les pieces decoupees, pendant l'action : { x, y : l'ecart ; r : l'angle ; sx, sy : la taille ; under : derriere le corps }. */
function limbs(n, key, u) {
  const at = acts(n, key, u); if (!at) return null;
  const back = 1 - easeInOut(seg(u, at.hold, at.home - at.hold)), prep = easeOut(seg(u, 0, 0.24));
  if (key === "bouclier") { // le bouclier recule, puis part en avant
    const hit = easeIn(seg(u, at.hit - 0.08, 0.08)), out = (u < at.hold ? hit : 1) * back, p = prep * (1 - hit) * (u < at.hold ? 1 : 0);
    return { sword: { r: -0.12 * prep * back }, shield: { x: 8 * p - 92 * out, y: 4 * p + 52 * out, sx: 1 - 0.06 * p + 0.5 * out, sy: 1 - 0.06 * p + 0.42 * out, bone: out } };
  }
  if (key === "epee") { // l'epee se leve, puis s'abat vers nous, de haut en bas
    const w = u < at.hold ? easeIn(seg(u, at.hit - 0.09, 0.09)) : 1, th = Math.PI * 0.94 * w * back, lift = prep * (1 - w);
    return { shield: {}, sword: { x: 10 * w * back, y: -30 * lift + 40 * w * back, r: -0.16 * lift + 0.1 * w * back, wrist: 1, sx: 1 + 0.3 * Math.sin(th), sy: Math.cos(th) * (1 + 0.12 * lift + 0.25 * w * back) } };
  }
  if (key === "brise") { const v = seg(u, at.go, 0.06); return { blade: { r: (1.1 * prep * (1 - v) - 0.5 * v) * back } }; }
  if (key === "ombre") { if (u > 0.98) return null; const up = seg(u, 0.36, 0.14), w = easeIn(seg(u, at.hit - 0.08, 0.1)); return { blade: { r: lerp(0.3 * prep, 2.3, up) - 2.9 * w } }; }
  if (key === "poings") {
    const up = easeOut(seg(u, 0.06, 0.3)), d = easeIn(seg(u, at.go, at.land - at.go)), r = (lerp(2.75 * up, -0.1, d) + (u > 0.3 && u < at.go ? 0.05 * Math.sin(u * 90) : 0)) * back, st = 1 + 0.2 * up * (1 - d) + 0.42 * d * back;
    return { armL: { r, sx: 1 + 0.12 * (up - d * 0.4) * back, sy: st, under: r > 1.2 }, armR: { r: -r, sx: 1 + 0.12 * (up - d * 0.4) * back, sy: st, under: r > 1.2 } };
  }
  if (key === "griffes") { // les deux bras se levent, puis s'abattent en croix
    const up = u < at.go ? 1.1 * prep : lerp(1.1, 2.5, seg(u, at.go, 0.1)), a = easeIn(seg(u, at.hit - 0.07, 0.08)), b = easeIn(seg(u, at.hit + 0.01, 0.08)), r1 = lerp(up, -0.75, a) * back, r2 = -lerp(up, -0.75, b) * back;
    return { armL: { r: r1, sy: 1 + 0.15 * a * back, under: r1 > 1.4 }, armR: { r: r2, sy: 1 + 0.15 * b * back, under: r2 < -1.4 } };
  }
  return null;
}
function bone(ctx, x0, y0, x1, y1) { ctx.lineCap = "round"; for (const [w, c] of [[11, "#2b1d18"], [7, "#8d6a48"], [4, "#e6dcb0"]]) { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); } }
/* Un ennemi, a sa place ou en plein bond. */
function actor(ctx, n, key, t, u, m, alpha) {
  if (m.gone >= 1) return;
  const f = FOES[n], g = RIG[n], [x, y] = f.feet, L = limbs(n, key, u), p = parts(n, key, t, u);
  ctx.save(); ctx.globalAlpha *= alpha * (1 - m.gone ** 2); ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(x + m.x), Math.round(y + m.y)); if (m.rot) ctx.rotate(m.rot); if (m.s !== 1 || m.q !== 1) ctx.scale(m.s * wide(m.q), m.s * m.q); ctx.translate(-f.ax, -f.gy);
  const body = (look) => ctx.drawImage(warped(n, p, look), -g.P, -g.P);
  const limb = (k) => {
    const o = L[k], [px, py] = PIECES[n][k].at; if (o.wrist && Math.abs(o.y) > 3) bone(ctx, 60, 138, px + 8 + (o.x || 0), py + (o.y || 0)); if (o.bone > 0.05) bone(ctx, 143, 116, px + (o.x || 0), py + (o.y || 0));
    ctx.save(); ctx.translate(px + (o.x || 0), py + (o.y || 0)); ctx.rotate(o.r || 0); ctx.scale(o.sx || 1, o.sy === undefined ? 1 : Math.abs(o.sy) < 0.12 ? 0.12 * (o.sy < 0 ? -1 : 1) : o.sy); ctx.drawImage(CUT[n][k], -px, -py); ctx.restore();
  };
  if (m.dark < 1) {
    if (L) for (const k in L) if (L[k].under) limb(k);
    body(L ? "bare" : "open");
    if (n === "squelette") { const T = t + 20, c = T % 2.4, hot = acts(n, key, u) && u > 0.1, clack = hot ? 3 : c < 0.6 ? Math.round(3 * Math.abs(Math.sin(c / 0.6 * Math.PI * 3))) : 0; ctx.save(); ctx.translate(92, 102); ctx.rotate(p.skull); ctx.translate(-92, -102); ctx.drawImage(CUT.jaw, 0, clack); ctx.restore(); }
    if (L) for (const k in L) if (!L[k].under) limb(k);
  }
  if (m.dark > 0) { ctx.globalAlpha *= Math.min(1, m.dark * 1.2); body("dark"); }
  ctx.restore();
}
/* Une bouffee de fumee : [h] : depuis quand ; elle gonfle, monte et se dissipe. */
function smoke(ctx, x, y, h, seed) {
  if (h <= 0 || h > 0.75) return;
  for (let s = 0; s < 3; s++) for (let i = 0; i < 34; i++) {
    const life = 0.42 + 0.33 * hash(i, seed), q = h / life; if (q >= 1 || (s === 2 && i % 2)) continue;
    const a = hash(i, seed + 1) * 6.283, d = easeOut(Math.min(1, q * 1.6)) * (18 + 62 * hash(i, seed + 2)), r = (26 + 16 * hash(i, seed + 4)) * Math.min(1, 0.4 + q * 4) * (1 - q * q), X = x + Math.cos(a) * d, Y = y - 116 + 190 * (hash(i, seed + 3) - 0.5) + Math.sin(a) * d * 0.5 - 60 * q;
    disc(ctx, X - 3 * s, Y - 5 * s, r * [1.12, 0.94, 0.5][s], SMOKE[s], 4);
  }
}
/* ---- Au repos, ce qui vit autour d'eux. ---- */
function around(ctx, n, t) {
  const f = FOES[n], X = f.feet[0] - f.ax, Y = f.feet[1] - f.gy;
  if (n === "golem") { // le signe de son front luit
    const g = 0.5 + 0.5 * Math.sin(t * 2.1 + 1), hy = Math.round(1.6 * Math.sin((Math.floor(t * FPS) / FPS + 20 + f.seed) * 1.6 + 1)); mark(ctx, X, Y + hy, 0.25 + 0.75 * g);
  }
  if (n === "voleur") { const q = ((t + 1) % 3) / 0.5; if (q < 1) gleam(ctx, X + lerp(52, 10, q), Y + lerp(162, 224, q), Math.sin(Math.PI * q)); }
  if (n === "zombie") for (let i = 0; i < 2; i++) { // la bave perle, s'etire, tombe et s'ecrase
    const q = ((t + 9 + i * 1.35) % 2.7) / 2.7, sw = 5 * Math.sin((Math.floor(t * FPS) / FPS + 20 + f.seed) * 1.5) * 0.7, x = X + (i ? 70 : 76) + sw, y = Y + (i ? 88 : 82);
    if (q < 0.4) { ctx.fillStyle = BILE[1]; ctx.fillRect(Math.round(x) - 1, Y + 62, 3, Math.round(y - Y - 62 + 14 * q)); disc(ctx, x, y + 14 * q, 1 + 5 * q, BILE[2], 1); ctx.fillStyle = BILE[4]; ctx.fillRect(Math.round(x) - 1, Math.round(y + 14 * q) - 1, 1, 2); }
    else if (q < 0.58) { const v = (q - 0.4) / 0.18, yy = lerp(y + 6, Y + 268, v * v); ctx.fillStyle = BILE[1]; ctx.fillRect(Math.round(x) - 2, yy - 4, 5, 10); ctx.fillStyle = BILE[3]; ctx.fillRect(Math.round(x) - 1, yy, 2, 3); }
    else if (q < 0.95) { const v = (q - 0.58) / 0.37; ctx.globalAlpha = 1 - v; ctx.fillStyle = BILE[2]; ctx.fillRect(x - 6 - 3 * v, Y + 272, 12 + 6 * v, 3); ctx.fillRect(x - 10 - 4 * v, Y + 265 - 5 * v, 3, 3); ctx.fillRect(x + 8 + 4 * v, Y + 265 - 5 * v, 3, 3); ctx.globalAlpha = 1; }
  }
}
const SIGN = [[98, 17], [99, 16], [100, 16], [101, 16], [102, 16], [103, 17], [98, 18], [98, 19], [98, 20], [99, 21], [100, 21], [101, 22], [102, 23], [103, 24], [103, 25], [103, 26], [102, 27], [101, 28], [100, 28], [99, 27], [98, 26], [98, 25], [98, 24], [100, 25], [101, 25]];
function mark(ctx, X, Y, a) { add(ctx, () => glow(ctx, X + 101, Y + 22, 30, "255,150,50", 0.5 * a)); ctx.globalAlpha = a; for (const [i, j] of SIGN) { ctx.fillStyle = "#ffdf9a"; ctx.fillRect(X + i, Y + j, 1, 1); } ctx.globalAlpha = 1; }
function gleam(ctx, x, y, a) { add(ctx, () => glow(ctx, x, y, 22, "255,255,255", 0.5 * a)); ctx.globalAlpha = a; ctx.fillStyle = "#ffffff"; const r = Math.round(8 * a); ctx.fillRect(Math.round(x) - r, Math.round(y), 2 * r + 1, 1); ctx.fillRect(Math.round(x), Math.round(y) - r, 1, 2 * r + 1); ctx.fillRect(Math.round(x) - 1, Math.round(y) - 1, 3, 3); ctx.globalAlpha = 1; }
/* ---- Les actions : [A] derriere le heros, [B] devant lui. ---- */
const A = {}, B = {};
function star(ctx, x, y, R, h, c) { // l'etoile du choc
  const q = seg(h, 0.03, 0.1); if (h <= 0 || q >= 1) return;
  ctx.save(); ctx.globalAlpha = 0.9 * (1 - q); ctx.fillStyle = c || "#fff8e0";
  for (let i = 0; i < 10; i++) { const an = i / 10 * 6.283 + 0.3, L = (i % 2 ? 0.55 : 1) * R * easeOut(seg(h, 0, 0.08)); ctx.beginPath(); ctx.moveTo(x + Math.cos(an) * L, y + Math.sin(an) * L); ctx.lineTo(x + Math.cos(an + 1.5) * R * 0.1, y + Math.sin(an + 1.5) * R * 0.1); ctx.lineTo(x + Math.cos(an - 1.5) * R * 0.1, y + Math.sin(an - 1.5) * R * 0.1); ctx.fill(); }
  ctx.restore();
}
function dust(ctx, x, y, h, n, big) { // la poussiere d'un depart ou d'une chute
  for (let i = 0; i < n; i++) { const q = h / (0.35 + 0.3 * hash(i, 4)); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 0.5 * (1 - q); disc(ctx, x + (i % 2 ? 1 : -1) * (8 + (big || 46) * easeOut(q) * hash(i, 5)), y - 16 * q * hash(i, 6), 5 + 8 * q, "#a79e86", 3); }
  ctx.globalAlpha = 1;
}
/* Le trait d'une lame, de p0 a p1 ; [b] : sa courbe ; [q] : jusqu'ou il est trace ; [w] : sa largeur. */
function slash(ctx, p0, p1, b, q, alpha, w, tones) {
  if (q <= 0 || alpha <= 0) return;
  const nx = -(p1[1] - p0[1]), ny = p1[0] - p0[0], L = Math.hypot(nx, ny), P = (v, o) => { const c = (b + o) * Math.sin(Math.PI * v); return [lerp(p0[0], p1[0], v) + nx / L * c, lerp(p0[1], p1[1], v) + ny / L * c]; };
  ctx.save(); ctx.globalAlpha = alpha;
  for (const [c, k] of [[tones[0], 1], [tones[1], 0.62], [tones[2], 0.3]]) { ctx.fillStyle = c; ctx.beginPath(); for (let i = 0; i <= 16; i++) { const [x, y] = P(q * i / 16, w * k); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); } for (let i = 16; i >= 0; i--) { const [x, y] = P(q * i / 16, -w * k); ctx.lineTo(x, y); } ctx.fill(); }
  ctx.restore();
}
const WHITE = ["#6f8a96", "#c9e2e6", "#ffffff"];
/* Des fleches qui descendent le long du heros : la Faiblesse. */
function arrows(ctx, h, color) {
  for (let i = 0; i < 11; i++) {
    const q = (h - 0.16 - 0.07 * i) / 0.75; if (q <= 0 || q >= 1) continue;
    const x = Math.round(HX - 12 + (i % 2 ? 1 : -1) * (28 + 76 * hash(i, 41))), y = Math.round(HY - 120 + 270 * easeIn(q)), z = 4; ctx.globalAlpha = Math.min(1, 6 * q) * (1 - easeIn(q));
    for (const [cc, o] of [["#16101c", 3], [color, 0]]) { ctx.fillStyle = cc; for (let k = 0; k < 4; k++) { ctx.fillRect(x - k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); ctx.fillRect(x + k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); } }
  }
  ctx.globalAlpha = 1;
}
/* Le Squelette : le bouclier, puis l'epee. */
B.bouclier = (ctx, u, t) => {
  const at = ATTACKS.bouclier, h = u - at.hit, x = 957, y = 716; if (h <= 0) return;
  star(ctx, x, y, 165, h); ring(ctx, x, y, 34 + 170 * easeOut(seg(h, 0, 0.3)), 0.85, 8, "#fff3d8", 1 - seg(h, 0.06, 0.24));
  sparks(ctx, t, A0 + at.hit, x, y, { n: 44, life: 0.6, speed: 560, g: 900, arc: [160, 380], tones: PALE, seed: 5, size: 4, wide: 80 }); dust(ctx, FX, FY, h, 16, 150);
  arrows(ctx, h, "#e040fb");
};
B.epee = (ctx, u, t) => {
  const at = ATTACKS.epee, h = u - at.hit;
  slash(ctx, [972, 500], [956, 884], 24, easeOut(seg(u, at.hit - 0.06, 0.07)), 1 - seg(h, 0.05, 0.16), 24, WHITE);
  if (h <= 0) return;
  star(ctx, 950, 730, 130, h); sparks(ctx, t, A0 + at.hit, 950, 730, { n: 40, life: 0.65, speed: 480, g: 900, arc: [160, 380], tones: BLOOD, seed: 7, size: 4, wide: 70 }); dust(ctx, FX, FY, h, 10, 110);
  const f = 1 - seg(h, 0.3, 0.35); if (f > 0 && h > 0.1) slash(ctx, [966, 590], [954, 850], 16, 1, f, 6, ["#2a0d12", "#b3202c", "#ff8a7a"]); // l'entaille
};
/* Le Voleur : il traverse le heros d'un trait, et l'armure vole en eclats. */
const DASH = { p0: [751, 412], p1: [1176, 842] };
function ward(ctx, x, y, z, a, crack) { // l'armure du heros : un bouclier de lumiere bleue
  ctx.save(); ctx.translate(x, y); ctx.scale(z, z); ctx.globalAlpha *= a;
  const path = (k) => { ctx.beginPath(); ctx.moveTo(0, -78 * k); ctx.lineTo(62 * k, -56 * k); ctx.lineTo(62 * k, 8 * k); ctx.quadraticCurveTo(56 * k, 58 * k, 0, 92 * k); ctx.quadraticCurveTo(-56 * k, 58 * k, -62 * k, 8 * k); ctx.lineTo(-62 * k, -56 * k); ctx.closePath(); };
  path(1); ctx.fillStyle = "rgba(70,150,255,.34)"; ctx.fill(); ctx.lineWidth = 7; ctx.strokeStyle = STEEL[1]; ctx.stroke(); path(0.93); ctx.lineWidth = 3; ctx.strokeStyle = STEEL[2]; ctx.stroke(); path(0.7); ctx.lineWidth = 2; ctx.strokeStyle = "rgba(200,230,255,.6)"; ctx.stroke();
  if (crack > 0) { ctx.strokeStyle = STEEL[3]; ctx.lineWidth = 4; ctx.beginPath(); for (const [p, q] of [[[-40, -60], [6, -8]], [[6, -8], [-20, 26]], [[6, -8], [44, 30]], [[6, -8], [30, -50]], [[44, 30], [10, 70]]]) { ctx.moveTo(...p); ctx.lineTo(lerp(p[0], q[0], crack), lerp(p[1], q[1], crack)); } ctx.stroke(); }
  ctx.restore();
}
function splinter(ctx, x, y, r, a, alpha, i) { // un eclat bleu
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(x, y); ctx.rotate(a); const p = [[r, 0], [-r * 0.5, r * (0.4 + 0.4 * hash(i, 61))], [-r * (0.3 + 0.5 * hash(i, 62)), -r * 0.7]];
  const tri = (k, c) => { ctx.fillStyle = c; ctx.beginPath(); p.forEach(([a1, b1], j) => j ? ctx.lineTo(a1 * k, b1 * k) : ctx.moveTo(a1 * k, b1 * k)); ctx.fill(); }; tri(1.25, STEEL[0]); tri(1, STEEL[i % 3 ? 1 : 2]); tri(0.55, STEEL[i % 2 ? 2 : 3]); ctx.restore();
}
A.brise = (ctx, u) => { const at = ATTACKS.brise, [x, y] = FOES.voleur.feet; dust(ctx, x, y, u - at.go, 12, 90); };
B.brise = (ctx, u, t) => {
  const at = ATTACKS.brise, h = u - at.hit, x = 955, y = 706;
  if (u > 0.1 && h < 0.05) ward(ctx, x, y, 1.15, 0.9 * seg(u, 0.1, 0.18) * (1 - seg(h, 0, 0.05)), seg(u, at.hit - 0.03, 0.03));
  slash(ctx, DASH.p0, DASH.p1, 0, seg(u, at.go, at.land - at.go), 1 - seg(u, at.land + 0.02, 0.22), 13, WHITE);
  if (h <= 0) return;
  add(ctx, () => glow(ctx, x, y, 210, "90,170,255", 0.6 * (1 - seg(h, 0, 0.3)))); star(ctx, x, y, 150, h, "#dff0ff"); ring(ctx, x, y, 30 + 160 * easeOut(seg(h, 0, 0.3)), 0.9, 6, "#9ad0ff", 1 - seg(h, 0.06, 0.24));
  for (let i = 0; i < 30; i++) { // l'armure, en morceaux
    const life = 0.55 + 0.5 * hash(i, 51), q = h / life; if (q >= 1) continue; const a = hash(i, 52) * 6.283, v = 150 + 420 * hash(i, 53), X = x - 50 + 100 * hash(i, 54) + (Math.cos(a) * v + 90) * h, Y = y - 70 + 140 * hash(i, 55) + (Math.sin(a) * v - 120) * h + 560 * h * h; splinter(ctx, X, Y, 8 + 13 * hash(i, 56), a + h * (6 - 12 * hash(i, 57)), 1 - q * q, i);
  }
};
/* Le Voleur : la fumee, puis la lame. */
B.ombre = (ctx, u, t) => {
  const at = ATTACKS.ombre, h = u - at.hit, [x, y] = FOES.voleur.feet;
  smoke(ctx, x, y - 10, u - 0.16, 20); smoke(ctx, ...ASIDE, (u - 0.35) * 1.9, 30); smoke(ctx, ...ASIDE, u - 0.78, 40); smoke(ctx, x, y - 10, u - 1.0, 50);
  slash(ctx, [1070, 596], [862, 834], 40, easeOut(seg(u, at.hit - 0.06, 0.08)), 1 - seg(h, 0.06, 0.18), 20, WHITE);
  if (h <= 0) return;
  star(ctx, 962, 716, 125, h); sparks(ctx, t, A0 + at.hit, 962, 716, { n: 38, life: 0.6, speed: 460, g: 900, arc: [140, 330], tones: BLOOD, seed: 9, size: 4, wide: 70 });
  const f = 1 - seg(h, 0.35, 0.35); if (f > 0 && h > 0.12) slash(ctx, [1024, 650], [892, 800], 26, 1, f, 6, ["#2a0d12", "#b3202c", "#ff8a7a"]);
};
/* Le Golem : les pierres se collent a lui. [x, y] : en pixels du sprite. */
const WALL = [[72, 78], [124, 76], [98, 92], [62, 108], [138, 110], [84, 118], [114, 122], [98, 146], [68, 142], [132, 146], [60, 190], [140, 190], [72, 212], [128, 214], [26, 166], [174, 166], [84, 168], [116, 168], [100, 66]];
const stoneAt = (i) => 0.34 + 0.033 * ((i * 7) % WALL.length);
B.pierres = (ctx, u, t) => {
  const f = FOES.golem, [fx, fy] = f.feet, m = move("golem", "pierres", u), end = 1 - seg(u, ATTACKS.pierres.cycle - A0 - 0.35, 0.3), [X, Y] = [fx + m.x - f.ax, fy - f.gy];
  for (let i = 0; i < 12; i++) dust(ctx, fx - 170 + 340 * hash(i, 1), fy + 6 + 26 * hash(i, 2), u - 0.1 - 0.3 * hash(i, 3), 2, 20);
  const list = WALL.map((w, i) => i).sort((a, b) => stoneAt(a) - stoneAt(b));
  for (const i of list) {
    const [tx, ty] = WALL[i], im = STONES[i % STONES.length], t1 = stoneAt(i), t0 = t1 - 0.22, q = seg(u, t0, 0.22), side = tx < 100 ? -1 : 1, gx = fx + side * (40 + 140 * hash(i, 4)), gy = fy + 4 + 24 * hash(i, 5), px = X + tx, py = fy - (f.gy - ty) * m.q, z = i % 3 ? 1 : 1.15;
    if (u < 0.12 + 0.2 * hash(i, 6)) continue; // elle sort de terre, tremble, puis file
    const rise = easeOut(seg(u, 0.12 + 0.2 * hash(i, 6), 0.14)), k = easeIn(q), x = lerp(gx, px, k), y = lerp(gy - 12 * rise - (q ? 0 : 2 * Math.sin(u * 50 + i)), py, k) - 46 * Math.sin(Math.PI * k), h = u - t1;
    ctx.save(); ctx.globalAlpha = rise * end; ctx.translate(Math.round(x), Math.round(y)); ctx.rotate((1 - k) * side * 2.4); ctx.scale(z * (h > 0 && h < 0.1 ? 1.25 - 2.5 * h : 1), z); ctx.drawImage(im, -im.width / 2, -im.height / 2); ctx.restore();
    if (h > 0) sparks(ctx, t, A0 + t1, px, py, { n: 6, life: 0.35, speed: 200, g: 700, arc: [180, 360], tones: ["#e9e4c6", "#a8ab90", "#63675a"], seed: i + 3, size: 2 });
  }
  const g = u - 1.06; if (g > 0 && g < 0.7) { // l'armure est la : un eclat bleu remonte le long du corps
    const v = g / 0.7, y = lerp(fy, fy - 280, easeOut(v)); ctx.save(); ctx.globalAlpha = Math.sin(Math.PI * v); add(ctx, () => { glow(ctx, fx, y, 120, "80,160,255", 0.55); ctx.fillStyle = "rgba(170,215,255,.8)"; ctx.fillRect(fx - 82, y - 2, 164, 4); }); ctx.restore(); ring(ctx, fx, fy - 2, 60 + 70 * easeOut(v), 0.26, 5, "#6fb4ff", 1 - v);
  }
};
/* Le Golem : les poings au sol, la fissure court jusqu'au heros. */
const RIFT = [[1168, 556], [1120, 606], [1134, 648], [1078, 690], [1086, 742], [1030, 782], [1036, 832], [990, 868], [958, 920]];
function rift(ctx, q, a) {
  if (q <= 0 || a <= 0) return null;
  const n = RIFT.length - 1, pts = [RIFT[0]]; for (let i = 0; i < n; i++) { const v = cl(q * n - i); if (v > 0) pts.push([lerp(RIFT[i][0], RIFT[i + 1][0], v), lerp(RIFT[i][1], RIFT[i + 1][1], v)]); }
  ctx.save(); ctx.globalAlpha *= a; ctx.lineJoin = "miter";
  for (const [c, w] of [["rgba(12,8,10,.5)", 26], ["#120b0a", 15], [CLAY[1], 5]]) { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); pts.forEach((p, i) => i ? ctx.lineTo(...p) : ctx.moveTo(...p)); ctx.stroke(); }
  ctx.strokeStyle = "#120b0a"; ctx.lineWidth = 4; pts.forEach((p, i) => { if (i % 2 && i < pts.length - 1) { const s = i % 4 === 1 ? 1 : -1; ctx.beginPath(); ctx.moveTo(...p); ctx.lineTo(p[0] + s * 26, p[1] + 8); ctx.lineTo(p[0] + s * 46, p[1] + 2); ctx.stroke(); } });
  ctx.restore(); return pts[pts.length - 1];
}
function spike(ctx, x, y, w, H, lean, up, a) { // une pointe de roche qui jaillit, a facettes
  if (up <= 0 || a <= 0) return; const P = (i, j) => [x + w * i + lean * up * j, y - H * up * j], poly = (pts, c) => { ctx.fillStyle = c; ctx.beginPath(); pts.forEach(([i, j], k) => k ? ctx.lineTo(...P(i, j)) : ctx.moveTo(...P(i, j))); ctx.fill(); };
  ctx.save(); ctx.globalAlpha *= a; ctx.lineJoin = "miter"; const E = [[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [0, 1], [0.35, 0.8], [0.72, 0.42], [1, -0.05]];
  ctx.strokeStyle = "#1b1922"; ctx.lineWidth = 8; ctx.beginPath(); E.forEach(([i, j], k) => k ? ctx.lineTo(...P(i, j)) : ctx.moveTo(...P(i, j))); ctx.closePath(); ctx.stroke();
  poly(E, "#50564e"); poly([[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [0, 1], [-0.1, 0.5], [0.1, -0.05]], "#848a74"); poly([[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [-0.45, 0.45], [-0.5, -0.05]], "#b3b394"); poly([[0.35, 0.8], [0.72, 0.42], [1, -0.05], [0.55, -0.05], [0.4, 0.4]], "#343a3a"); ctx.restore();
}
const SPIKES = [[-96, -12, 30, 92, -26, 0], [-50, -24, 34, 138, -18, 0], [6, -28, 36, 170, 4, 0], [62, -22, 32, 130, 20, 0], [106, -10, 28, 84, 30, 0], [-74, 14, 30, 66, -20, 1], [-16, 22, 32, 84, -6, 1], [42, 18, 30, 72, 12, 1], [88, 10, 24, 52, 20, 1]];
const spikes = (ctx, u, front) => { const at = ATTACKS.poings, h = u - at.hit + 0.04; SPIKES.forEach(([dx, dy, w, H, l, f], i) => { if (f === front) spike(ctx, FX + dx, FY + dy, w, H, l, easeOut(seg(h, 0.012 * i, 0.07)) * (1 - easeIn(seg(h, 0.4 + 0.03 * i, 0.4))), 1 - seg(h, 0.6, 0.25)); }); };
A.poings = (ctx, u) => {
  const at = ATTACKS.poings, [x, y] = FOES.golem.feet, h = u - at.land; if (h <= 0) return;
  cracks(ctx, x, y + 8, 120, 1 - seg(u, 1.5, 0.5), CLAY[2], 6, 0.3);
  const tip = rift(ctx, seg(u, at.land, at.hit - at.land), 1 - seg(u, 1.5, 0.5)); dust(ctx, x - 90, y, h, 12, 80); dust(ctx, x + 90, y, h, 12, 80);
  RIFT.forEach(([a, b], i) => dust(ctx, a, b, u - at.land - (at.hit - at.land) * i / 8, 7, 34)); if (tip && u < at.hit) dust(ctx, ...tip, 0.12, 6, 26);
  if (u > at.hit) cracks(ctx, FX, FY, 170, 1 - seg(u, 1.6, 0.5), CLAY[2], 3, 0.3); spikes(ctx, u, 0);
};
B.poings = (ctx, u, t) => {
  const at = ATTACKS.poings, h = u - at.hit, [x, y] = FOES.golem.feet, l = u - at.land;
  if (l > 0) for (const s of [-1, 1]) { star(ctx, x + s * 62, y - 4, 90, l); ring(ctx, x + s * 62, y, 20 + 80 * easeOut(seg(l, 0, 0.3)), 0.3, 6, "#f0dcb4", 1 - seg(l, 0.05, 0.25)); sparks(ctx, t, A0 + at.land, x + s * 62, y, { n: 18, life: 0.55, speed: 380, g: 1000, arc: [200, 340], tones: CLAY.slice(1).reverse(), seed: 5 + s, size: 4, wide: 40 }); }
  if (u > at.land && h < 0.3) RIFT.forEach(([a, b], i) => sparks(ctx, t, A0 + at.land + (at.hit - at.land) * i / 8, a, b, { n: 6, life: 0.4, speed: 260, g: 1100, arc: [220, 320], tones: CLAY.slice(1).reverse(), seed: 30 + i, size: 4, wide: 20 }));
  if (u > at.hit - 0.04) spikes(ctx, u, 1); if (h <= 0) return;
  star(ctx, 957, 780, 160, h); dust(ctx, FX, FY, h, 26, 210); sparks(ctx, t, A0 + at.hit, 957, 880, { n: 56, life: 0.8, speed: 720, g: 1300, arc: [215, 325], tones: CLAY.slice(1).reverse(), seed: 2, size: 5, wide: 130 });
};
/* Le Zombie : un jet de bile, tout droit. */
const MOUTH = [1484, 428], MARKED = [972, 694];
B.bile = (ctx, u, t) => {
  const at = ATTACKS.bile, h = u - at.hit, q0 = seg(u, at.go, at.hit - at.go), q1 = easeIn(seg(u, 0.74, 0.16)), dx = MARKED[0] - MOUTH[0], dy = MARKED[1] - MOUTH[1], L = Math.hypot(dx, dy), nx = -dy / L, ny = dx / L;
  if (u > 0.12 && u < at.go) for (let i = 0; i < 6; i++) { const q = ((u - 0.12) * 3.4 + i / 6) % 1; ctx.globalAlpha = 1 - q; disc(ctx, MOUTH[0] + 14 + 10 * Math.sin(i * 2 + u * 30), MOUTH[1] + 4 + 16 * q, 5, BILE[1 + i % 3], 2); } ctx.globalAlpha = 1;
  if (q0 > 0 && q1 < 1) for (const [g, c, o] of [[4, BILE[0], 0], [0, BILE[1], 0], [-4, BILE[2], -2], [-8, BILE[3], -4]]) for (let i = 0; i <= 74; i++) {
    const v = i / 74; if (v > q0 || v < q1) continue; const w = Math.sin(v * 24 - u * 46) * (2 + 5 * v) + Math.sin(v * 53 + u * 70) * 3, r = lerp(8, 17, v) + 3 * hash(i, Math.floor(u * 30)) + g; if (r > 1) disc(ctx, MOUTH[0] + dx * v + nx * w, MOUTH[1] + dy * v + ny * w + o, r, c, 3);
  }
  if (q0 > 0 && q1 < 1) for (let i = 0; i < 22; i++) { const v = (hash(i, 3) + u * 2.4) % 1; if (v > q0 || v < q1) continue; const a = (u * 3 + hash(i, 4)) % 1; ctx.globalAlpha = 1 - a; disc(ctx, MOUTH[0] + dx * v + nx * (hash(i, 5) - 0.5) * 50, MOUTH[1] + dy * v + 20 + 60 * a * a, 4, BILE[2 + i % 2], 2); } ctx.globalAlpha = 1;
  if (h <= 0) return;
  const [x, y] = MARKED, fade = 1 - seg(h, 1.3, 0.5), pour = 1 - seg(u, 0.84, 0.1);
  if (pour > 0) for (let i = 0; i < 16; i++) { const q = (h * 3.2 + hash(i, 11)) % 1, a = -0.2 - 2.7 * hash(i, 12); ctx.globalAlpha = (1 - q) * pour; disc(ctx, x + Math.cos(a) * 120 * q, y + Math.sin(a) * 100 * q + 120 * q * q, 9 * (1 - q) + 3, BILE[1 + i % 3], 3); } ctx.globalAlpha = 1;
  ctx.save(); ctx.globalAlpha = fade; // elle nappe le heros et coule
  for (const [o, c] of [[4, BILE[0]], [0, BILE[1]], [-4, BILE[2]]]) {
    for (let i = 0; i < 9; i++) { const X = x - 12 + (hash(i, 21) - 0.5) * 92, Yy = y - 26 + 58 * hash(i, 22), r = (9 + 10 * hash(i, 23)) * easeOut(seg(h, 0.02 * i, 0.14)) + o; if (r > 1 && h > 0.02 * i) disc(ctx, X, Yy, r, c, 3); }
    for (let i = 0; i < 7; i++) { const X = Math.round((x - 60 + 17 * i) / 3) * 3, Y0 = y - 16 + 40 * hash(i, 24), len = (60 + 120 * hash(i, 25)) * easeOut(seg(h, 0.12 + 0.05 * i, 1.1)), w = 5 + 4 * hash(i, 26) + o * 0.8; if (w <= 1 || len < 2) continue; ctx.fillStyle = c; ctx.fillRect(Math.round(X - w / 2), Y0, Math.round(w), len); disc(ctx, X, Y0 + len, w * 0.75 + 1, c, 3); }
  }
  ctx.fillStyle = BILE[4]; for (let i = 0; i < 6; i++) if (h > 0.1) ctx.fillRect(x - 46 + 16 * i, y - 26 + 34 * hash(i, 28), 4, 4); ctx.restore();
  bubbles(ctx, h); star(ctx, x, y, 110, h, "#eef7b8"); sparks(ctx, t, A0 + at.hit, x, y, { n: 40, life: 0.7, speed: 420, g: 900, arc: [170, 370], tones: [BILE[4], BILE[3], BILE[2]], seed: 6, size: 4, wide: 60 });
};
function bubbles(ctx, h) { // des bulles de poison montent
  for (let i = 0; i < 10; i++) { const q = (h - 0.25 - 0.1 * i) / 0.7; if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 1 - q; const X = HX + (hash(i, 3) - 0.5) * 130 + 8 * Math.sin(q * 8 + i), Y = HY + 60 - 130 * q - 60 * hash(i, 4), r = 5 + 5 * hash(i, 5); disc(ctx, X, Y, r, VENOM[1], 1); disc(ctx, X, Y, r - 2, VENOM[2], 1); ctx.fillStyle = VENOM[4]; ctx.fillRect(X - 3, Y - 3, 2, 2); } ctx.globalAlpha = 1;
}
/* Le Zombie : il se jette, ses deux mains griffent en croix. */
B.griffes = (ctx, u, t) => {
  const at = ATTACKS.griffes;
  for (const [s, t0] of [[-1, at.hit], [1, at.hit + 0.08]]) {
    const h = u - t0; for (let i = 0; i < 4; i++) slash(ctx, [957 + s * (104 - 34 * i), 604 + 10 * i], [957 + s * (6 - 30 * i) - s * 40, 812 + 6 * i], s * 18, easeOut(seg(h, -0.05 + 0.012 * i, 0.08)), 1 - seg(h, 0.3 + 0.03 * i, 0.25), 8, ["#2a0d12", "#8e2431", "#ffe9dc"]);
    if (h > 0) { star(ctx, 957 + s * 26, 706, 115, h); sparks(ctx, t, A0 + t0, 957 + s * 20, 706, { n: 28, life: 0.6, speed: 460, g: 900, arc: [160, 380], tones: BLOOD, seed: 12 + s, size: 4, wide: 80 }); }
  }
  const h = u - at.hit; if (h > 0) { bubbles(ctx, h - 0.1); dust(ctx, FX, FY, h, 14, 150); }
};

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { bouclier: "255,236,205", epee: "255,130,110", brise: "80,160,255", ombre: "255,130,110", poings: "255,215,165", bile: "150,205,60", griffes: "255,130,110" };
function hero(ctx, key, u) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = key.replace("auj_", ""), h = at ? (base === "griffes" && !today && u >= at.hit + 0.08 ? u - at.hit - 0.08 : u - at.hit) : -1, big = key === "bouclier" || key === "poings" ? 16 : 10;
  let jolt = h > 0 ? Math.round((today ? 9 : big) * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0; if (key === "poings" && h > 0) jolt = -Math.round(30 * bump(h, 0, 0.36));
  const push = h > 0 && key === "ombre" ? -Math.round(10 * (1 - seg(h, 0, 0.2))) : h > 0 && key === "bile" ? -Math.round(8 * (1 - seg(h, 0, 0.3))) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT[base === "brise" && h <= 0 ? "q_heros_armure" : "q_heros"], 0, 0);
  if (h > 0) { HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? (base === "brise" ? "80,160,255" : "255,82,82") : TINT[key]) + "," + 0.55 * (1 - seg(h, 0.06, 0.35)) + ")"; HL.fillRect(130, 72, 240, HERO.h); }
  ctx.drawImage(HL.canvas, HERO.x + push, HERO.y + jolt);
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const k = Math.floor(u * 60), sh = (a) => [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
  if (key === "pierres" && u > 0.14 && u < 1.1) return sh(1.6);
  if (key === "poings" && u >= at.land && u < at.hit) return sh(5 * (1 - 0.6 * seg(u, at.land, 0.2)));
  const h = key === "griffes" && u >= at.hit + 0.08 ? u - at.hit - 0.08 : u - at.hit; if (h < 0 || h >= 0.22) return [0, 0];
  return sh(at.quake * (1 - h / 0.22));
}
function badge(ctx, x, y, u) { // aujourd'hui : l'icone de defense du jeu, qui monte (approchee)
  if (u < 0 || u > 0.9) return; ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.5, 0.4); ctx.translate(x, y - 40 * easeOut(u / 0.9)); ctx.scale(0.36, 0.36); ward(ctx, 0, 0, 1, 1, 0); ctx.restore();
}
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.q_decor, 0, 0);
  const here = Object.keys(FOES), M = {}; for (const n of here) M[n] = move(n, key, u);
  for (const n of here) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], [x, y] = f.feet; ctx.globalAlpha = (1 - Math.min(1, m.k * 3)) * (1 - m.gone); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(x - f.ax + m.x), Math.round(y - f.gy + (m.k ? m.y : 0))); ctx.globalAlpha = 1;
  }
  if (!today && at && u > 0 && A[key]) A[key](ctx, u, t);
  let over = null;
  for (const n of here) {
    const f = FOES[n], me = at && at.who === n, [x, y] = f.feet;
    if (today) { const dash = me && !at.self && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], Math.round(x - f.ax), Math.round(y - f.gy + dash)); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    actor(ctx, n, key, t, u, M[n], 1);
    if (!(me && u > 0 && u < at.home)) around(ctx, n, t);
  }
  if (!today && at && u > 0 && GOAL[key]) { const [x, y] = FOES[at.who].feet; dust(ctx, x, y, u - at.go, 10); dust(ctx, x, y, u - at.home, 10); }
  for (const n of here) { const f = FOES[n], [x, y] = f.feet, stone = n === "golem" && ((key === "pierres" && u > 1.06 && u < at.cycle - A0 - 0.1) || (key === "auj_pierres" && u > 0.2)); ctx.drawImage(IMG["sprites/" + n + "_pile" + (stone ? "_armure" : "")], Math.round(x + f.pile[0]), Math.round(y + f.pile[1])); }
  hero(ctx, key, u);
  if (over) { // celui qui bondit passe devant le heros
    if (u < at.land && key !== "ombre") for (let i = key === "brise" ? 5 : 3; i > 0; i--) { const p = move(over, key, Math.max(at.go, u - 0.022 * i)); actor(ctx, over, key, t, u, key === "brise" ? { ...p, dark: 1 } : p, 0.2); }
    actor(ctx, over, key, t, u, M[over], 1);
  }
  if (!today && at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.q_ui, 0, 0);
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, 1090, 690, "#f87171", 38);
  if (at && at.shield) floating(ctx, t, A0 + at.hit, at.shield, 1090, 690, "#3b82f6", 38);
  if (at && at.self) { const [x, y] = FOES.golem.feet, t0 = today ? 0.2 : 1.06; if (today) badge(ctx, x, y - 420, u); floating(ctx, t, A0 + t0, "+22", x, y - 400, "#40c4ff", 34); }
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
