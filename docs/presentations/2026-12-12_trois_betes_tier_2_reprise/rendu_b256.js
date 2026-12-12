/* Le moteur de la maquette des trois betes du tier 2 (P-56, 2026-12-11) : Loup des ombres, Rat alpha, Harpie.
   Tout est fait par le moteur, a partir des sprites livres : une partie du sprite (oreille, aile, poils) est deplacee
   de quelques pixels par un champ ; l'ombre, les crocs, les griffures et les plumes sont dessines.
   Scenes : "vide" (aujourd'hui), "repos", une par action, et "auj_..." (l'action, aujourd'hui). */
window.EnnemisRenduB256 = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* [feet] : le pied, sur le plateau a trois ; [feet4] : a quatre, quand l'alpha a son Rat ; [ax, gy] : le pied, en
   pixels du sprite ; [pad] : la marge autour du sprite, pour ce qui en deborde ; [pile] : la pile, depuis le pied. */
const FOES = {
  loup: { feet: [557, 576], feet4: [395, 629], w: 103, h: 256, ax: 51, gy: 244, pad: 20, pile: [-88, -387], seed: 0.4 },
  alpha: { feet: [960, 530], feet4: [751, 542], w: 162, h: 196, ax: 81, gy: 184, pad: 24, pile: [-88, -327], seed: 2.2 },
  rat: { feet: [1169, 542], feet4: [1169, 542], w: 97, h: 136, ax: 48, gy: 124, pad: 24, pile: [-88, -267], guest: 1, seed: 1 },
  harpie: { feet: [1363, 576], feet4: [1525, 629], w: 184, h: 226, ax: 92, gy: 214, pad: 70, pile: [-88, -357], seed: 4.6 },
};
const FPS = 12, A0 = 0.8;
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
const SHADE = ["#07060d", "#15121f", "#33285a", "#5a4a94"];
const BLOOD = ["#ffc0a8", "#ff5a50", "#b3202c"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [hold] : il repart ; [home] : il est revenu. */
const ATTACKS = {
  morsures: { who: "loup", go: 0.3, land: 0.46, hit: 0.56, hit2: 0.94, hold: 1.04, home: 1.5, quake: 5, value: "-7", cycle: 3.8 },
  croc: { who: "loup", go: 0.4, land: 0.54, hit: 0.58, hold: 0.76, home: 1.24, quake: 8, value: "-20", cycle: 3.4 },
  invocation: { who: "alpha", call: 1, go: 0.3, land: 0.62, hit: 99, hold: 0.9, home: 1.2, quake: 0, cycle: 4 },
  charge: { who: "alpha", go: 0.4, land: 0.58, hit: 0.6, hold: 0.8, home: 1.35, quake: 8, value: "-13", cycle: 3.4 },
  serres: { who: "harpie", go: 0.38, land: 0.56, hit: 0.56, hold: 0.7, home: 1.25, quake: 6, value: "-13", cycle: 3.6 },
  plumes: { who: "harpie", go: 0.4, land: 0.6, hit: 0.6, hold: 0.8, home: 1.1, quake: 5, value: "-15", cycle: 3.4 },
};
/* "auj_<action>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) ATTACKS["auj_" + k] = { who: ATTACKS[k].who, call: ATTACKS[k].call, hit: ATTACKS[k].call ? 99 : 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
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
const bristle = (phase) => (x, y) => { // les poils du dos, en eventail depuis le garrot
  if (y > 118) return; const dx = x - 80, dy = y - 112, r = Math.hypot(dx, dy); if (r < 62) return;
  const an = Math.atan2(dy, dx), f = ramp((r - 62) / 36) * Math.cos(an * 17 + phase); return [dx / r * f, dy / r * f];
};
const FIELDS = {
  loup: {
    earL: (x, y) => x < 42 && y < 34 ? turn(x, y, 32, 34, ramp((34 - y) / 22)) : undefined,
    earR: (x, y) => x > 58 && y < 34 ? turn(x, y, 66, 34, ramp((34 - y) / 22)) : undefined,
    head: (x, y) => [0, ramp((104 - y) / 26)],
    breath: (x, y) => [(x - 50) / 40 * bell(x, y, 50, 125, 60, 45), 0],
    furA: (x, y) => { const e = ramp((34 - x) / 22) - ramp((x - 68) / 22), v = ramp((y - 48) / 20) * ramp((150 - y) / 30); return [e * v * Math.sin(y * 0.22), 0]; },
    furB: (x, y) => { const e = ramp((34 - x) / 22) - ramp((x - 68) / 22), v = ramp((y - 48) / 20) * ramp((150 - y) / 30); return [e * v * Math.cos(y * 0.22), 0]; },
  },
  alpha: {
    hairA: bristle(0), hairB: bristle(Math.PI / 2),
    puff: (x, y) => { const dx = x - 80, dy = y - 112, r = Math.hypot(dx, dy); return y > 130 ? undefined : [dx / 80 * ramp((r - 30) / 60), dy / 80 * ramp((r - 30) / 60)]; },
    wiskL: (x, y) => x < 72 ? turn(x, y, 72, 149, bell(x, y, 58, 149, 18, 16)) : undefined,
    wiskR: (x, y) => x > 90 ? turn(x, y, 90, 149, -bell(x, y, 106, 149, 18, 16)) : undefined,
    nose: (x, y) => [0, bell(x, y, 81, 150, 14, 10)],
    ears: (x, y) => { const w = bell(x, y, 57, 98, 10, 13) - bell(x, y, 107, 98, 10, 13); return [w, -Math.abs(w) * 0.4]; },
    head: (x, y) => [0, bell(x, y, 81, 138, 34, 34)],
  },
  rat: {
    tailA: (x, y) => { if (y > 41) return; const f = Math.min(1.2, (41 - y) / 41) ** 1.3, w = f * Math.cos(y * 0.085); return [0.45 * w, -0.9 * w]; },
    tailB: (x, y) => { if (y > 41) return; const f = Math.min(1.2, (41 - y) / 41) ** 1.3, w = f * Math.sin(y * 0.085); return [0.45 * w, -0.9 * w]; },
    nose: (x, y) => [0, bell(x, y, 58, 103, 8, 7)],
  },
  harpie: {
    wings: (x, y) => x < 62 ? turn(x, y, 60, 66, ramp((60 - x) / 18)) : x > 122 ? turn(x, y, 124, 66, -ramp((x - 124) / 18)) : undefined,
    fold: (x, y) => x < 60 ? [(x - 60) * ramp((60 - x) / 24), 0] : x > 124 ? [(x - 124) * ramp((x - 124) / 24), 0] : undefined,
    hairA: (x, y) => y < 40 || y > 106 || x < 66 || x > 118 ? undefined : [ramp((y - 40) / 40) * ramp((106 - y) / 10) * (bell(x, y, 75, 80, 7, 60) + bell(x, y, 109, 80, 7, 60)) * Math.sin(y * 0.1), 0],
    hairB: (x, y) => y < 40 || y > 106 || x < 66 || x > 118 ? undefined : [ramp((y - 40) / 40) * ramp((106 - y) / 10) * (bell(x, y, 75, 80, 7, 60) + bell(x, y, 109, 80, 7, 60)) * Math.cos(y * 0.1), 0],
    head: (x, y) => [0, bell(x, y, 92, 46, 24, 34)],
    breath: (x, y) => [(x - 92) / 40 * bell(x, y, 92, 120, 34, 36), 0],
  },
};
const IMG = {}, CUT = {}, RIG = {};
const NAMES = ["b_decor", "b_heros", "b_ui", "sprites/alpha_pile_meute"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function prepare() {
  for (const n in FOES) {
    const f = FOES[n], [w, h] = [f.w, f.h], c = canvas(w, h, true); c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, src = { open: new Uint32Array(new Uint8ClampedArray(d).buffer) };
    if (n === "loup") { // sa silhouette d'ombre, et ses bords : les pixels d'ou l'ombre monte
      const s = new Uint8ClampedArray(d); f.edge = [];
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = 4 * (y * w + x); if (!s[k + 3]) continue; s.set([11, 8, 20], k); if (y < 190 && (!d[k - 1] || !d[k + 7]) && hash(x, y) > 0.5) f.edge.push([x, y]); }
      src.shade = new Uint32Array(s.buffer);
    }
    if (n === "harpie") { // ses ailes et son corps, separes : l'aile bouge derriere, le corps et les serres restent
      const edge = (y) => y < 68 ? 68 : y < 78 ? 68 - 1.2 * (y - 68) : y < 96 ? 55 : 58;
      const wing = new Uint8ClampedArray(d), body = new Uint8ClampedArray(d);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) (y < 194 && Math.min(x, w - 1 - x) < edge(y) && !(y > 66 && y < 130 && Math.min(x, w - 1 - x) > 46 && d[4 * (y * w + x)] > 88) ? body : wing)[4 * (y * w + x) + 3] = 0;
      src.wing = new Uint32Array(wing.buffer); src.body = new Uint32Array(body.buffer);
    }
    const P = f.pad, W = w + 2 * P, H = h + 2 * P, fields = {};
    for (const k in FIELDS[n]) { // [A] : le deplacement de chaque pixel ; [r0, r1] : les lignes ou il n'est pas nul
      const A = new Float32Array(W * H * 2); let r0 = H, r1 = 0;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = FIELDS[n][k](x - P, y - P); if (v && Math.abs(v[0]) + Math.abs(v[1]) > 0.015) { A[2 * (y * W + x)] = v[0]; A[2 * (y * W + x) + 1] = v[1]; r0 = Math.min(r0, y); r1 = Math.max(r1, y + 1); } }
      fields[k] = { A, r0, r1 };
    }
    RIG[n] = { P, W, H, fields, src, kept: new Map(), D: new Float32Array(W * H * 2), im: canvas(W, H).createImageData(W, H) };
  }
  const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG.b_heros, -HERO.x, -HERO.y); CUT.hero = hc.canvas;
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
   rot ; k : 0 a sa place, 1 sur le heros ; dark : 0 a 1, la part d'ombre ; sink : 0 a 1, enfonce dans le sol }. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const GOAL = {
  croc: { to: [950, 902], s: 1.2, arc: 0 },
  charge: { to: [957, 806], s: 1.42, arc: 0 },
  serres: { to: [957, 706], s: 1.3, arc: 0 },
};
const SIDES = [[826, 916], [1100, 916]];      // ou le Loup surgit, de chaque cote du heros
const easeInOut = (u) => u * u * (3 - 2 * u);
const spring = (x, a) => 1 + a * Math.exp(-6 * x) * Math.cos(22 * x);
const wide = (q) => q < 1 ? 1 + (1 - q) * 0.6 : 1 / Math.sqrt(q);
const slide = (key, u) => key === "invocation" ? easeInOut(seg(u, 0.5, 0.3)) : key === "auj_invocation" && u > 0.2 ? 1 : 0;
const stand = (n, key, u) => { const f = FOES[n], k = slide(key, u); return [lerp(f.feet[0], f.feet4[0], k), lerp(f.feet[1], f.feet4[1], k)]; };
const present = (n, key, u) => !FOES[n].guest || (key === "invocation" && u > 0.58) || (key === "auj_invocation" && u > 0.2);
function move(n, key, u) {
  const at = ATTACKS[key], m = { x: 0, y: 0, s: 1, q: 1, rot: 0, k: 0, dark: 0, sink: 0 };
  if (n === "rat" && key === "invocation") { // il file de derriere l'alpha jusqu'a sa place, en trois bonds
    const v = seg(u, 0.62, 0.46), [ax, ay] = stand("alpha", key, u), [rx, ry] = FOES.rat.feet4, e = easeOut(v);
    if (v < 1) return { ...m, x: (ax - rx) * (1 - e), y: (ay - 8 - ry) * (1 - e) - 34 * Math.abs(Math.sin(v * Math.PI * 3)) * (1 - 0.5 * v), rot: 0.12 * Math.sin(v * 19), hop: 1 };
    return { ...m, q: spring(u - 1.08, -0.16) };
  }
  if (!at || at.who !== n || key.startsWith("auj_") || u < 0) return m;
  const j = seg(u, at.hold, at.home - at.hold), shiver = u > 0.16 && u < at.go ? Math.round(1.7 * Math.sin(u * 92)) : 0, prep = easeOut(seg(u, 0, 0.22));
  const [sx, sy] = stand(n, key, u);
  if (key === "morsures") { // il se fond dans l'ombre, surgit a gauche, puis a droite, puis chez lui
    const show = (t0) => ({ dark: 1 - seg(u, t0, 0.1), sink: 1 - easeOut(seg(u, t0, 0.1)) }), hide = (t0) => ({ dark: seg(u, t0, 0.12), sink: easeIn(seg(u, t0 + 0.02, 0.12)) });
    const side = (i, t0, hit) => { const [x, y] = SIDES[i], d = i ? -1 : 1, l = easeIn(seg(u, hit - 0.08, 0.08)) * (1 - 0.6 * seg(u, hit + 0.04, 0.1)); return { ...m, ...(u < hit ? show(t0) : hide(hit + 0.08)), x: x - sx + d * 62 * l, y: y - sy, s: 1.12, rot: d * 0.16 * l, q: 1 + 0.06 * l, k: 1 }; };
    if (u < at.go) return { ...m, ...hide(0.16), x: shiver, q: 1 - 0.1 * prep };
    if (u < 0.78) return side(0, 0.4, at.hit);
    if (u < 1.16) return side(1, 0.78, at.hit2);
    if (u < at.home) return { ...m, ...show(1.28), q: 1 };
    return m;
  }
  if (at.call) { // le cri : il se dresse, gonfle, puis retombe
    const up = bump(u, 0.22, 0.5); m.q = u < 0.22 ? 1 - 0.14 * prep : 1 + 0.1 * up; m.x = u > 0.28 && u < 0.7 ? Math.round(2 * Math.sin(u * 95)) : 0; m.s = 1 + 0.05 * up; return m;
  }
  if (key === "plumes") { // elle s'eleve, ramene ses ailes, puis les abat d'un coup
    const up = easeOut(seg(u, 0, 0.3)) * (1 - easeInOut(j)); m.y = -34 * up + 16 * bump(u, at.go, 0.16); m.x = shiver; m.q = 1 + 0.05 * bump(u, at.go, 0.2); return m;
  }
  const g = GOAL[key], dx = g.to[0] - sx, dy = g.to[1] - sy, harpy = n === "harpie", lift = harpy ? 62 : 0;
  const place = (k) => { m.k = k; m.x = dx * k; m.y = dy * k; m.s = lerp(1, g.s, k); };
  if (u < at.go) { m.x = shiver; if (harpy) m.y = -lift * prep; else m.q = lerp(1, 0.8, prep); if (key === "charge") m.y = -6 * prep; }
  else if (u < at.land) { const v = seg(u, at.go, at.land - at.go); place(easeIn(v)); m.y -= lift * (1 - m.k); m.q = harpy ? 1 : key === "charge" ? 1 - 0.1 * Math.sin(Math.PI * v) : 1 + 0.12 * Math.sin(Math.PI * v); }
  else if (u < at.hold) { place(1); m.q = spring(u - at.land, key === "charge" ? -0.2 : -0.12); m.y += 12 * Math.exp(-14 * (u - at.land)); }
  else if (u < at.home) { place(1 - easeInOut(j)); m.y -= (harpy ? 90 : key === "croc" ? 110 : 26) * Math.sin(Math.PI * j); }
  else m.q = harpy ? 1 : spring(u - at.home, -0.12);
  return m;
}

/* ---- Les parties qui bougent : au repos, puis pendant l'action. ---- */
const twitch = (T, every, off) => { const x = (T + off) % every; return x < 0.5 ? Math.sin(x / 0.5 * Math.PI * 3) * (1 - x / 0.5) : 0; };
function parts(n, key, t, u) {
  t = Math.floor(t * FPS) / FPS; u = u < 0 ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = t + 20 + f.seed, at = ATTACKS[key], me = at && at.who === n && u >= 0 && !key.startsWith("auj_");
  const prep = me ? easeOut(seg(u, 0, 0.2)) * (u < at.go ? 1 : 0) : 0, fly = me && u >= at.go && u < at.land, on = me && u >= at.land && u < at.hold;
  if (n === "loup") { const w = prep ? 9 : 2.4, a = prep ? 2.6 : 1.5; return { earL: 0.22 * twitch(T, 3.1, 0) - 0.2 * prep, earR: -0.22 * twitch(T, 3.7, 1.2) + 0.2 * prep, head: 1.6 * Math.sin(T * 2) + 5 * prep, breath: 2 * Math.sin(T * 2), furA: a * Math.sin(T * w), furB: a * Math.cos(T * w) }; }
  if (n === "rat") { const a = key === "invocation" && u < 1.1 ? 9 : 5, w = a > 5 ? 14 : 3; return { tailA: a * Math.sin(T * w), tailB: a * Math.cos(T * w), nose: T % 2.3 < 1 ? 1.4 * Math.sign(Math.sin(T * 25)) : 0 }; }
  if (n === "alpha") {
    const cry = me && at.call ? bump(u, 0.2, 0.55) : 0, hot = Math.max(prep, cry, fly || on ? 1 : 0), sniff = T % 2.6 < 1.1 ? Math.sign(Math.sin(T * 24)) : 0, w = hot ? 16 : 2.6, a = 2 + 1.6 * hot;
    return { hairA: a * Math.sin(T * w), hairB: a * Math.cos(T * w), puff: 1.2 * Math.sin(T * 2.2) + 7 * hot, wiskL: 0.16 * sniff + 0.25 * cry, wiskR: 0.16 * sniff + 0.25 * cry, nose: sniff * 1.4, ears: 2.4 * twitch(T, 2.9, 0) - 3 * cry, head: 1.2 * Math.sin(T * 2.2 + 1) - 9 * cry + 6 * (prep && !cry ? prep : 0) };
  }
  let w = 0.05 + 0.1 * Math.sin(T * 2.6), o = 0.03 * Math.sin(T * 2.6 + 1), head = 1.6 * Math.sin(T * 1.9), hair = 2;
  if (me && key === "serres") { w = u < at.go ? lerp(w, 0.34, prep) : fly ? 0.1 : on ? 0.3 : u < at.home ? 0.28 * Math.sin(T * 17) : w; o = fly ? -0.42 : on ? 0.05 : o; hair = 4; head = fly ? 4 : head; }
  if (me && key === "plumes") { w = u < at.go ? lerp(w, 0.42, prep) : u < at.hold ? lerp(0.42, -0.2, easeOut(seg(u, at.go, 0.1))) : u < at.home ? lerp(-0.2, w, seg(u, at.hold, at.home - at.hold)) : w; o = u < at.go ? 0.06 * prep : fly || on ? -0.16 : o; hair = 5; head = u < at.go ? -4 * prep : fly ? 5 : head; }
  const hw = hair > 2 ? 9 : 2.2;
  return { wings: w, fold: o, hairA: hair * Math.sin(T * hw), hairB: hair * Math.cos(T * hw), head, breath: 1.8 * Math.sin(T * 2.2) };
}
/* Un ennemi, a sa place ou en plein bond. */
function actor(ctx, n, key, t, u, m, alpha) {
  const f = FOES[n], g = RIG[n], [x, y] = stand(n, key, u), hover = n === "harpie" && m.k < 0.02 && !(ATTACKS[key] && ATTACKS[key].who === n && u > 0) ? Math.round(2 * Math.sin(t * 2.6 + 0.8)) : 0;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(x + m.x), Math.round(y + m.y + hover)); if (m.sink) { ctx.beginPath(); ctx.rect(-400, -700, 800, 706); ctx.clip(); ctx.translate(0, Math.round(m.sink * 250 * m.s)); ctx.globalAlpha *= 1 - m.sink ** 3; }
  if (m.rot) ctx.rotate(m.rot); if (m.s !== 1 || m.q !== 1) ctx.scale(m.s * wide(m.q), m.s * m.q);
  const p = parts(n, key, t, u);
  if (n === "harpie") for (const [look, q] of [["wing", { wings: p.wings, fold: p.fold }], ["body", { ...p, wings: 0, fold: 0 }]]) ctx.drawImage(warped(n, q, look), -f.ax - g.P, -f.gy - g.P);
  else if (m.dark < 1) ctx.drawImage(warped(n, p, "open"), -f.ax - g.P, -f.gy - g.P);
  if (m.dark > 0) { ctx.globalAlpha *= Math.min(1, m.dark * 1.2); ctx.drawImage(warped(n, p, "shade"), -f.ax - g.P, -f.gy - g.P); }
  ctx.restore();
}
/* L'ombre qui monte : des bouffees en gros pixels. [list] : [x, y, rayon, alpha]. */
function wisp(ctx, list) {
  for (let s = 0; s < 2; s++) for (const [x, y, r, a] of list) { ctx.globalAlpha = a * (s ? 0.75 : 0.5); disc(ctx, x, y - (s ? r * 0.25 : 0), r * (s ? 0.62 : 1), SHADE[s ? 2 : 1], 3); }
  ctx.globalAlpha = 1;
}
/* Une flaque d'ombre au sol. */
function pool(ctx, x, y, r, a) { if (a <= 0) return; ctx.save(); ctx.globalAlpha = a; for (const [k, c] of [[1, SHADE[2]], [0.78, SHADE[1]], [0.5, SHADE[0]]]) { ctx.fillStyle = c; const R = r * k; for (let v = -Math.round(R * 0.26 / 3); v <= R * 0.26 / 3; v++) { const h = Math.round(R * Math.sqrt(Math.max(0, 1 - (v * 3 / (R * 0.26)) ** 2)) / 3) * 3; if (h) ctx.fillRect(Math.round(x) - h, Math.round(y) + v * 3, 2 * h, 3); } } ctx.restore(); }
/* Les yeux du Loup, qui luisent. */
function eyes(ctx, x, y, s, q, a) { add(ctx, () => { for (const ex of [36, 60]) glow(ctx, x + (ex - 51) * s, y + (50 - 244) * s * q, 15 * s, "255,176,50", a); }); ctx.globalAlpha = Math.min(1, a * 1.4); ctx.fillStyle = "#ffd766"; for (const ex of [36, 60]) ctx.fillRect(Math.round(x + (ex - 52) * s), Math.round(y + (49.5 - 244) * s * q), Math.round(3 * s), Math.round(2 * s)); ctx.globalAlpha = 1; }
/* ---- Au repos, ce qui vit autour d'eux. ---- */
function plume(ctx, x, y, a, z, alpha, hot) { // une plume : la hampe claire, les barbes brunes, la pointe vers [a]
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(Math.round(x), Math.round(y)); ctx.rotate(a);
  const p = (pts, c) => { ctx.fillStyle = c; ctx.beginPath(); pts.forEach(([i, j], k) => k ? ctx.lineTo(i * z, j * z) : ctx.moveTo(i * z, j * z)); ctx.fill(); };
  p([[24, 0], [8, -5.5], [-16, -5], [-22, 0], [-16, 5], [8, 5.5]], "#17121a"); p([[21, 0], [7, -3.8], [-15, -3.4], [-19, 0]], hot ? "#a39786" : "#5b4d55"); p([[21, 0], [7, 3.8], [-15, 3.4], [-19, 0]], hot ? "#6f6164" : "#3c3139"); p([[24, 0], [0, -0.9], [-27, -0.7], [-27, 0.7], [0, 0.9]], "#e8dcc0"); ctx.restore();
}
function around(ctx, n, key, t, u) {
  const f = FOES[n === "loupEyes" ? "loup" : n], [x, y] = stand(n === "loupEyes" ? "loup" : n, key, u), tt = Math.floor(t * FPS) / FPS + 20;
  if (n === "loup") {
    const list = [];
    for (let i = 0; i < 46; i++) { const life = 1.1 + 0.8 * hash(i, 1), a = tt / life + hash(i, 2), m = Math.floor(a), q = a - m, e = f.edge[Math.floor(hash(m * 31 + i, 3) * f.edge.length)]; list.push([x - f.ax + e[0] + 7 * Math.sin(q * 5 + i), y - f.gy + e[1] - 64 * q, 10 * (1 - q) + 2, 0.95 * Math.min(1, q * 5) * (1 - q)]); }
    for (let i = 0; i < 9; i++) { const a = tt / 1.7 + hash(i, 5), q = a % 1; list.push([x - 50 + 100 * hash(i + Math.floor(a), 6), y - 2 - 14 * q, 10 * (1 - q) + 3, 0.6 * Math.sin(Math.PI * q)]); }
    wisp(ctx, list);
  }
  if (n === "loupEyes") {
    const m = move("loup", key, u), b = (t + 1) % 3.6 > 3.45 ? 0 : 0.26 + 0.12 * Math.sin(t * 2.4), hy = 1.6 * Math.sin((Math.floor(t * FPS) / FPS + 20 + f.seed) * 2); if (b) eyes(ctx, x + m.x, y + m.y + Math.round(hy), 1, 1, b);
  }
  if (n === "harpie") { const a = (t + 9) / 3.4, m = Math.floor(a), q = a - m; if (q < 0.75) { const v = q / 0.75; plume(ctx, x + (hash(m, 3) > 0.5 ? 1 : -1) * (46 + 24 * hash(m, 4)) + 18 * Math.sin(v * 8), y - 90 + 88 * v, 1.4 + 0.7 * Math.sin(v * 8 + 1), 0.5, Math.min(1, 4 * (1 - v)), 1); } }
}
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
/* Un croc, la pointe en (x, y), la racine dans l'ombre ; [dir] 1 : il descend. */
function fang(ctx, x, y, w, L, dir, lean, pal) {
  const at = (v) => [x + lean * (1 - v) ** 1.6, y - dir * L * (1 - v)], wd = (v) => w * (1 - v) ** 0.75;
  for (const [g, c, o] of [[4, pal[0], 0], [0, pal[1], 0], [-0.32, pal[2], 1]]) {
    ctx.fillStyle = c; ctx.beginPath();
    for (let i = 0; i <= 12; i++) { const v = i / 12, [a, b] = at(v); i ? ctx.lineTo(a - wd(v) / 2 - g, b + (i === 12 ? dir * g : 0)) : ctx.moveTo(a - wd(v) / 2 - g, b); }
    for (let i = 12; i >= 0; i--) { const v = i / 12, [a, b] = at(v); ctx.lineTo(o ? a - wd(v) * 0.12 : a + wd(v) / 2 + g, b + (i === 12 ? dir * g : 0)); }
    ctx.fill();
  }
}
const DUSK = ["#07060d", "#6f5cc0", "#ddd2ff"];
/* Les crocs d'ombre du Loup : deux grands en haut, deux en bas, la racine dans une gencive de fumee ; [gap] de part et
   d'autre de la morsure ; [z] : leur taille. */
function maw(ctx, x, y, gap, z, rot, alpha) {
  ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(z, z); ctx.globalAlpha *= alpha;
  for (const dir of [1, -1]) {
    const L = dir > 0 ? 104 : 82, half = dir > 0 ? 50 : 34, tip = -dir * gap + dir * 34, root = tip - dir * L;
    for (const s of [-1, 1]) fang(ctx, s * half, tip, 25, L, dir, s * 22, DUSK);
    for (const [dx, l] of [[-14, 30], [0, 24], [14, 30]]) fang(ctx, dx, root + dir * (l + 8), 12, l, dir, 0, DUSK);
    ctx.lineCap = "round"; ctx.lineJoin = "round"; // la gencive, une ombre courbe qui fume
    for (const [lw, col] of [[40, SHADE[2]], [34, SHADE[0]], [16, SHADE[1]]]) { ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.beginPath(); ctx.moveTo(-half - 20, root + dir * 4); ctx.quadraticCurveTo(0, root - dir * 34, half + 20, root + dir * 4); ctx.stroke(); }
    for (let i = 0; i < 12; i++) { const v = i / 11 * 2 - 1, r = 7 + 9 * hash(i, 12 + dir); disc(ctx, v * (half + 30), root - dir * (18 * (1 - v * v) + 12 + 14 * hash(i, 13)), r, i % 2 ? SHADE[0] : SHADE[1], 3); }
  }
  ctx.restore();
}
function shadowBurst(ctx, x, y, h, n, R, seed) { // l'ombre eclate en bouffees
  const list = []; for (let i = 0; i < n; i++) { const q = h / (0.35 + 0.35 * hash(i, seed)); if (q <= 0 || q >= 1) continue; const a = hash(i, seed + 1) * 6.283, d = R * easeOut(q) * (0.4 + 0.6 * hash(i, seed + 2)); list.push([x + Math.cos(a) * d, y + Math.sin(a) * d * 0.7 - 26 * q, 15 * (1 - q) + 4, 0.85 * (1 - q)]); }
  wisp(ctx, list);
}
/* Le Loup : deux morsures. L'ombre court au sol d'une place a l'autre. */
const HOPS = [[0.26, 0.42, "home", 0], [0.66, 0.8, 0, 1], [1.1, 1.3, 1, "home"]];
A.morsures = (ctx, u) => {
  const spot = (k) => k === "home" ? FOES.loup.feet : SIDES[k];
  for (const [a, b, i, j] of HOPS) {
    const [p0, p1] = [spot(i), spot(j)], at = (v) => [lerp(p0[0], p1[0], v), lerp(p0[1], p1[1], v) + (i !== "home" && j !== "home" ? 26 * Math.sin(Math.PI * v) : 0)];
    pool(ctx, ...p0, 92, bump(u, a - 0.18, 0.4)); pool(ctx, ...p1, 92, bump(u, b - 0.12, 0.42));
    const q = seg(u, a, b - a); if (q > 0 && q < 1) for (let k = 8; k >= 0; k--) { const v = Math.max(0, q - 0.055 * k), [x, y] = at(v); pool(ctx, x, y, 58 - 5 * k, 0.9 - 0.08 * k); }
    const l = []; if (q > 0 && q < 1.0) for (let k = 0; k < 14; k++) { const v = q - 0.5 * hash(k, 3); if (v < 0) continue; const [x, y] = at(v); l.push([x + 30 * (hash(k, 4) - 0.5), y - 8 - 26 * hash(k, 5), 7 + 5 * hash(k, 6), 0.7]); } wisp(ctx, l);
  }
};
function snap(ctx, t, u, hit, x, y, z, rot, dir, o) { // une morsure d'ombre : la gueule parait, se referme, se dissipe
  const h = u - hit, show = seg(u, hit - o.lead, 0.05) * (1 - seg(h, o.stay, 0.14)); if (show > 0) { const c = easeIn(seg(u, hit - 0.07, 0.07)); maw(ctx, x, y, lerp(o.gap, -4, c) - 5 * Math.exp(-30 * Math.max(0, h)) * (h > 0 ? 1 : 0), z * (1 + 0.08 * Math.exp(-14 * Math.max(0, h)) * (h > 0 ? 1 : 0)), rot, show); }
  if (h <= 0) return;
  shadowBurst(ctx, x, y, h, o.n, o.R, 40 + Math.round(x)); star(ctx, x, y, o.R * 0.9, h, "#efe6ff"); sparks(ctx, t, A0 + hit, x, y, { n: o.n * 2, life: 0.55, speed: o.R * 4, g: 900, arc: [160, 380], tones: BLOOD, seed: 3 + Math.round(x), size: 3, wide: 50 });
}
B.morsures = (ctx, u, t) => {
  const at = ATTACKS.morsures; snap(ctx, t, u, at.hit, 918, 708, 0.82, -0.22, 1, { lead: 0.12, gap: 70, stay: 0.1, n: 16, R: 110 }); snap(ctx, t, u, at.hit2, 992, 700, 0.82, 0.22, 1, { lead: 0.12, gap: 64, stay: 0.1, n: 16, R: 110 });
};
A.croc = (ctx, u) => { const at = ATTACKS.croc, [x, y] = FOES.loup.feet; pool(ctx, x, y, 96 * easeOut(seg(u, 0.05, 0.25)), 1 - seg(u, at.go + 0.05, 0.3)); pool(ctx, FX, FY, 190 * easeOut(seg(u, at.land, 0.14)), 0.85 * (1 - seg(u, at.hold, 0.5))); };
B.croc = (ctx, u, t) => {
  const at = ATTACKS.croc, h = u - at.hit, x = 955, y = 712;
  if (u > 0.06 && u < at.go) { const l = [], [px, py] = FOES.loup.feet; for (let i = 0; i < 18; i++) { const q = (u - 0.06 - 0.012 * i) / 0.22; if (q <= 0 || q >= 1) continue; const a = hash(i, 7) * 6.283, d = 130 * (1 - easeIn(q)); l.push([px + Math.cos(a) * d, py - 120 + Math.sin(a) * d * 0.9, 5 + 7 * q, 0.8 * q]); } wisp(ctx, l); }
  snap(ctx, t, u, at.hit, x, y, 1.5, 0, 1, { lead: 0.16, gap: 74, stay: 0.2, n: 34, R: 170 });
  if (h > 0) { ring(ctx, x, y, 30 + 190 * easeOut(seg(h, 0, 0.3)), 0.8, 6, "#b9a6ff", 0.8 * (1 - seg(h, 0.05, 0.2))); cracks(ctx, FX, FY, 150, 1 - seg(h, 0.7, 0.5), "#b9a6d9", 5, 0.3); }
};
/* Le Rat alpha : le cri, puis le Rat. */
A.invocation = (ctx, u) => {
  const [x, y] = stand("alpha", "invocation", u);
  for (let i = 0; i < 5; i++) { const q = seg(u, 0.28 + 0.07 * i, 0.4); if (q > 0 && q < 1) ring(ctx, x, y - 34, 24 + 230 * easeOut(q), 0.62, 7 - 5 * q, i % 2 ? "#f7e6c4" : "#d7b98a", 0.75 * (1 - q)); }
  dust(ctx, x, y, u - 0.3, 12, 120); dust(ctx, x, y, u - 0.45, 12, 150);
  const [rx, ry] = FOES.rat.feet4; for (let i = 0; i < 3; i++) { const v = (i + 1) / 3, e = easeOut(v); dust(ctx, lerp(x, rx, e), lerp(y, ry, e), u - 0.62 - 0.46 * v, 8); }
};
B.invocation = (ctx, u, t) => { // la meute : la lueur passe de l'un a l'autre
  const h = u - 1.2; if (h < 0 || h > 1.1) return;
  const [ax, ay] = stand("alpha", "invocation", u), [rx, ry] = FOES.rat.feet4, p0 = [ax, ay - 70], p1 = [rx, ry - 46], g = bump(h, 0, 1.0);
  add(ctx, () => { glow(ctx, ...p0, 130, "110,230,120", 0.34 * g); glow(ctx, ...p1, 96, "110,230,120", 0.4 * g); });
  for (let i = 0; i < 18; i++) { const v = seg(h, 0.02 * i, 0.4); if (v <= 0 || v >= 1) continue; const k = i % 2 ? v : 1 - v, x = lerp(p0[0], p1[0], k), y = lerp(p0[1], p1[1], k) - 50 * Math.sin(Math.PI * k) + 10 * Math.sin(i); ctx.globalAlpha = Math.sin(Math.PI * v); disc(ctx, x, y, 4 + 2 * hash(i, 3), i % 3 ? "#7ee08a" : "#e2ffd8", 2); } ctx.globalAlpha = 1;
};
A.charge = (ctx, u) => { const at = ATTACKS.charge, [x, y] = FOES.alpha.feet, m = move("alpha", "charge", u); if (u > 0.1) for (let i = 0; i < 3; i++) dust(ctx, x + (i - 1) * 40, y - 4, u - 0.12 - 0.1 * i, 8, 60); if (u > at.go) for (let i = 0; i < 6; i++) { const t0 = at.go + 0.03 * i, p = move("alpha", "charge", t0); dust(ctx, x + p.x, y + p.y, u - t0, 6, 80); } if (u > at.hit) cracks(ctx, FX, FY, 140, 1 - seg(u, at.hit + 0.7, 0.5), "#c9bfa6", 8, 0.3); };
B.charge = (ctx, u, t) => {
  const at = ATTACKS.charge, h = u - at.hit, x = 957, y = 752, show = seg(u, at.hit - 0.1, 0.05) * (1 - seg(h, 0.14, 0.16));
  if (show > 0) { // ses quatre incisives de rongeur, deux en haut et deux en bas
    const c = easeIn(seg(u, at.hit - 0.06, 0.06)), gap = lerp(74, 0, c); ctx.save(); ctx.globalAlpha = show; ctx.lineCap = "round";
    for (const dir of [1, -1]) {
      const w = dir > 0 ? 30 : 24, L = dir > 0 ? 92 : 66, Y = y - dir * gap, R = Y - dir * L;
      for (const s of [-1, 1]) for (const [g, col] of [[4, "#1c120c"], [0, "#d8b25e"], [-5, "#f5e3ae"]]) {
        const X = x + s * (w / 2 + 1), a = X - w / 2 - g, e = X + w / 2 + g, inner = s > 0 ? a : e, outer = s > 0 ? e : a; ctx.fillStyle = col;
        ctx.beginPath(); ctx.moveTo(outer + s * 7, R - dir * g); ctx.quadraticCurveTo(outer + s * 3, lerp(R, Y, 0.6), outer - s * 3, Y - dir * 14 + dir * g); ctx.quadraticCurveTo(outer - s * 5, Y + dir * g, inner, Y - dir * 3 + dir * g); ctx.lineTo(inner + s * 4, R - dir * g); ctx.fill();
      }
      for (const [lw, col] of [[26, "#1c120c"], [17, "#7c2733"], [5, "#a8465a"]]) { ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.beginPath(); ctx.moveTo(x - 44, R + dir * 7); ctx.quadraticCurveTo(x, R - dir * 13, x + 44, R + dir * 7); ctx.stroke(); }
    }
    ctx.restore();
  }
  if (h > 0) { star(ctx, x, y, 150, h); ring(ctx, x, y, 30 + 150 * easeOut(seg(h, 0, 0.28)), 0.8, 7, "#fff3d8", 1 - seg(h, 0.06, 0.22)); sparks(ctx, t, A0 + at.hit, x, y, { n: 46, life: 0.65, speed: 520, g: 900, arc: [160, 380], tones: PALE, seed: 8, size: 4, wide: 90 }); dust(ctx, FX, FY, h, 22, 190); }
};
/* La Harpie : trois griffures, puis le Vulnerable descend. */
B.serres = (ctx, u, t) => {
  const at = ATTACKS.serres, h = u - at.hit; if (h <= -0.03) return;
  for (let i = 0; i < 3; i++) { // la serre laboure le heros, de haut en bas
    const q = seg(h, -0.02 + 0.025 * i, 0.1), f = 1 - seg(h, 0.28 + 0.03 * i, 0.22); if (q <= 0 || f <= 0) continue;
    const X = 896 + 52 * i, Y = 618 + 12 * Math.abs(i - 1), P = (v) => [X + 26 * v + 9 * Math.sin(v * 3), Y + 196 * v];
    ctx.save(); ctx.globalAlpha = f;
    for (const [w, c] of [[17, "#2a0d12"], [11, "#b3202c"], [6, "#fff3e6"]]) { ctx.fillStyle = c; ctx.beginPath(); for (let k = 0; k <= 12; k++) { const v = q * k / 12, [a, b] = P(v); k ? ctx.lineTo(a - w / 2 * Math.sin(Math.PI * k / 12), b) : ctx.moveTo(a, b); } for (let k = 12; k >= 0; k--) { const v = q * k / 12, [a, b] = P(v); ctx.lineTo(a + w / 2 * Math.sin(Math.PI * k / 12), b); } ctx.fill(); }
    ctx.restore();
  }
  if (h <= 0) return;
  star(ctx, 957, 690, 130, h); sparks(ctx, t, A0 + at.hit, 957, 700, { n: 38, life: 0.6, speed: 440, g: 900, arc: [160, 380], tones: BLOOD, seed: 2, size: 4, wide: 90 });
  for (let i = 0; i < 10; i++) { const q = h / (0.9 + 0.5 * hash(i, 1)); if (q >= 1) continue; const a = hash(i, 2) * 6.28, v = 70 + 120 * hash(i, 3), o = easeOut(Math.min(1, q * 2)); plume(ctx, 957 + Math.cos(a) * v * o + 12 * Math.sin(q * 9 + i), 660 + Math.sin(a) * v * 0.7 * o + 120 * q * q, a + q * 4, 0.6, 1 - q * q, 1); }
  for (let i = 0; i < 11; i++) { // le Vulnerable : des fleches orange descendent le long du heros
    const q = (h - 0.16 - 0.07 * i) / 0.75; if (q <= 0 || q >= 1) continue;
    const x = Math.round(HX - 12 + (i % 2 ? 1 : -1) * (28 + 76 * hash(i, 41))), y = Math.round(HY - 120 + 270 * easeIn(q)), z = 4; ctx.globalAlpha = Math.min(1, 6 * q) * (1 - easeIn(q));
    for (const [cc, o] of [["#16101c", 3], ["#ff6e40", 0]]) { ctx.fillStyle = cc; for (let k = 0; k < 4; k++) { ctx.fillRect(x - k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); ctx.fillRect(x + k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); } }
  }
  ctx.globalAlpha = 1;
};
/* Ses plumes : elles quittent les ailes et filent tout droit, l'une derriere l'autre. */
B.plumes = (ctx, u, t) => {
  const at = ATTACKS.plumes, [hx, hy] = FOES.harpie.feet, N = 11; if (u < at.go) return;
  for (let i = 0; i < 9; i++) { const q = seg(u, at.go + 0.012 * i, 0.22); if (q > 0 && q < 1) { const a = lerp(0.35, 0.95, hash(i, 3)), L = 60 + 60 * hash(i, 4), d = 90 + 260 * q, X = hx - 30 - Math.cos(a) * d, Y = hy - 150 + Math.sin(a) * d * 0.8; ctx.globalAlpha = 0.4 * (1 - q); ctx.strokeStyle = "#f5efe0"; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(X, Y); ctx.lineTo(X + Math.cos(a) * L, Y - Math.sin(a) * L * 0.8); ctx.stroke(); } } ctx.globalAlpha = 1;
  for (let i = 0; i < N; i++) {
    const t0 = at.go + 0.03 + 0.016 * i, t1 = t0 + 0.15, q = seg(u, t0, 0.15), s = i % 2 ? 1 : -1; if (u < t0) continue;
    const p0 = [hx + s * (52 + 34 * hash(i, 2)), hy - 190 + 110 * hash(i, 3)], p1 = [HX - 62 + 124 * hash(i, 4), 640 + 190 * ((i * 0.37) % 1)], a = Math.atan2(p1[1] - p0[1], p1[0] - p0[0]), h = u - t1;
    if (q < 1) { const k = easeIn(q) * 0.6 + q * 0.4; for (let j = 3; j >= 0; j--) { const v = Math.max(0, k - 0.07 * j); plume(ctx, lerp(p0[0], p1[0], v), lerp(p0[1], p1[1], v), a, lerp(0.8, 1.35, v), j ? 0.22 - 0.05 * j : 1, 1); } }
    else if (h < 0.75) { const w = seg(h, 0.35, 0.4); plume(ctx, p1[0] - Math.cos(a) * 14, p1[1] - Math.sin(a) * 14 + 130 * w * w, a + 0.16 * Math.exp(-9 * h) * Math.sin(h * 60) - 0.8 * w, 1.3, 1 - w, 1); star(ctx, ...p1, 46, h); if (h < 0.5) sparks(ctx, t, A0 + t1, ...p1, { n: 7, life: 0.4, speed: 260, g: 900, arc: [180, 360], tones: PALE, seed: i + 3, size: 3 }); }
  }
  const h = u - at.hit; if (h > 0) ring(ctx, HX, 705, 30 + 120 * easeOut(seg(h, 0, 0.28)), 0.8, 5, "#fff3d8", 0.8 * (1 - seg(h, 0.06, 0.22)));
};

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { loup: "120,90,190", alpha: "255,236,205", harpie: "255,150,120" };
function hero(ctx, key, u) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), h = at ? (at.hit2 && u >= at.hit2 ? u - at.hit2 : u - at.hit) : -1, big = key === "charge" || key === "croc" ? 16 : 10;
  const jolt = h > 0 ? Math.round((today ? 9 : big) * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0, push = h > 0 && key === "morsures" ? Math.round(9 * (1 - seg(h, 0, 0.2)) * (u >= at.hit2 ? -1 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) { HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[at.who]) + "," + 0.55 * (1 - seg(h, 0.06, 0.35)) + ")"; HL.fillRect(130, 72, 240, HERO.h); }
  ctx.drawImage(HL.canvas, HERO.x + push, HERO.y + jolt);
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const k = Math.floor(u * 60), sh = (a) => [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
  if (key === "invocation" && u > 0.28 && u < 0.72) return sh(3.2 * (1 - seg(u, 0.5, 0.22)));
  const h = at.hit2 && u >= at.hit2 ? u - at.hit2 : u - at.hit; if (h < 0 || h >= 0.22) return [0, 0];
  return sh(at.quake * (1 - h / 0.22));
}
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.b_decor, 0, 0);
  const M = {}, here = Object.keys(FOES).filter((n) => present(n, key, u)); for (const n of here) M[n] = move(n, key, u);
  for (const n of here) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], [x, y] = stand(n, key, u); ctx.globalAlpha = (1 - Math.min(1, m.k * 3)) * (1 - m.sink); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(x - f.ax + m.x), Math.round(y - f.gy + (n === "rat" && m.hop ? 0 : m.k ? m.y : 0))); ctx.globalAlpha = 1;
  }
  if (!today && at && u > 0 && A[key]) A[key](ctx, u, t);
  let over = null;
  const order = here.includes("rat") && M.rat.hop && u < 0.86 ? ["rat", ...here.filter((n) => n !== "rat")] : here;
  for (const n of order) {
    const f = FOES[n], me = at && at.who === n, [x, y] = stand(n, key, u);
    if (today) { const dash = me && !at.call && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], Math.round(x - f.ax), Math.round(y - f.gy + dash)); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    const busy = me && u > 0 && u < at.home;
    if (n === "loup" && !busy) around(ctx, n, key, t, u);
    actor(ctx, n, key, t, u, M[n], 1);
    if (n === "loup" && busy && !M[n].sink) eyes(ctx, x + M[n].x, y + M[n].y + 5, M[n].s, M[n].q, (0.3 + 0.6 * seg(u, 0, 0.2)) * (1 - M[n].dark));
    if (!busy) around(ctx, n === "loup" ? "loupEyes" : n, key, t, u);
  }
  if (!today && at && u > 0 && !at.call && key !== "morsures") { const [x, y] = FOES[at.who].feet; if (key !== "plumes") dust(ctx, x, y, u - at.go, 10); dust(ctx, x, y, u - at.home, 10); }
  for (const n of here) { const f = FOES[n], [x, y] = stand(n, key, u), pack = n === "alpha" && here.includes("rat") && (today || u > 1.2); if (n === "rat" && !today) ctx.globalAlpha = seg(u, 1.05, 0.2); ctx.drawImage(IMG["sprites/" + n + "_pile" + (pack ? "_meute" : "")], Math.round(x + f.pile[0]), Math.round(y + f.pile[1])); ctx.globalAlpha = 1; }
  hero(ctx, key, u);
  if (over) { // celui qui bondit passe devant le heros
    if (u < at.land && key !== "morsures") for (let i = 3; i > 0; i--) { const p = move(over, key, Math.max(at.go, u - 0.022 * i)); actor(ctx, over, key, t, u, key === "croc" ? { ...p, dark: 1 } : p, 0.2); }
    const m = M[over]; actor(ctx, over, key, t, u, m, 1);
    if (over === "loup" && !m.sink) { const [x, y] = stand(over, key, u); eyes(ctx, x + m.x, y + m.y, m.s, m.q, 0.7 * (1 - m.dark) * (m.rot ? 0.5 : 1)); }
  }
  if (!today && at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.b_ui, 0, 0);
  if (at && at.value) { const two = at.who === "loup" && key.endsWith("morsures"); floating(ctx, t, A0 + at.hit, at.value, two ? 770 : 1090, 690, "#f87171", 38); if (two) floating(ctx, t, A0 + (today ? at.hit : at.hit2), at.value, today ? 820 : 1140, today ? 724 : 690, "#f87171", 38); }
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
