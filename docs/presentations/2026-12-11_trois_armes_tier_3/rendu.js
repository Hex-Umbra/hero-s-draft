/* Le moteur de la maquette des trois ennemis armes du tier 3 (P-56, 2026-12-11) : Chevalier dechu, Orc furieux,
   Squelette faucheuse. Tout est fait par le moteur, a partir des sprites livres : les armes et les bras qui bougent
   beaucoup sont decoupes au montage, et ce qu'ils cachaient est repeint ; une cape, une robe sont deplacees de quelques
   pixels par un champ ; les trainees, les plaques et les eclats sont dessines. Au contact, le corps passe derriere le
   heros et l'arme devant.
   Scenes : "vide" (aujourd'hui), "repos", une par action, et "auj_..." (l'action, aujourd'hui). */
window.EnnemisRendu = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* [feet] : le pied, a l'ecran ; [ax, gy] : le pied, en pixels du sprite ; [pad] : la marge autour du sprite, pour ce
   qui en deborde ; [pile] : la pile, depuis le pied. */
const FOES = {
  chevalier: { feet: [557, 576], w: 149, h: 346, ax: 74, gy: 333, pad: 14, pile: [-88, -474], seed: 0.4 },
  orc: { feet: [960, 530], w: 318, h: 346, ax: 159, gy: 333, pad: 14, pile: [-88, -474], seed: 2.2 },
  faucheuse: { feet: [1363, 576], w: 224, h: 376, ax: 112, gy: 363, pad: 14, pile: [-88, -504], seed: 1 },
};
const FPS = 12, A0 = 0.8;
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
const BLOOD = ["#ffc0a8", "#ff5a50", "#b3202c"];
const STEEL = ["#15407d", "#2f7fe0", "#7cc0ff", "#e8f6ff"];
const VIO = ["#160a20", "#3d1760", "#8a3fc4", "#c98bf0", "#f4e4ff"];
const RAGE = ["#3a0a0a", "#8e1a14", "#e0452a", "#ff9a5a", "#ffe6b0"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [hold] : il repart ; [home] : il est revenu. */
const ATTACKS = {
  taille: { who: "chevalier", go: 0.36, land: 0.54, hit: 0.64, hold: 0.86, home: 1.42, quake: 8, value: "-20", cycle: 3.6 },
  plaques: { who: "chevalier", self: "+26", go: 0.36, land: 0.42, hit: 99, hold: 1.1, home: 1.3, quake: 0, cycle: 4.2 },
  estoc: { who: "chevalier", go: 0.44, land: 0.54, hit: 0.54, hold: 0.86, home: 1.42, quake: 8, value: "-24", cycle: 3.8 },
  hache: { who: "orc", go: 0.36, land: 0.52, hit: 0.62, hold: 0.84, home: 1.36, quake: 9, value: "-18", cycle: 3.5 },
  puissance: { who: "orc", self: "force", go: 0.2, land: 0.42, hit: 99, hold: 1.4, home: 1.75, quake: 0, cycle: 4.2 },
  haches: { who: "orc", go: 0.4, land: 0.6, hit: 0.68, hold: 0.94, home: 1.5, quake: 10, value: "-26", cycle: 3.7 },
  fauche: { who: "faucheuse", go: 0.36, land: 0.54, hit: 0.66, hold: 0.9, home: 1.46, quake: 7, value: "-22", cycle: 3.8 },
  crochet: { who: "faucheuse", go: 0.32, land: 0.5, hit: 0.88, hold: 1.1, home: 1.66, quake: 9, value: "-31", cycle: 3.9 },
};
/* "auj_<action>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) { const a = ATTACKS[k]; ATTACKS["auj_" + k] = { who: a.who, self: a.self, hit: a.self ? 99 : 0.2, quake: 0, value: a.value, cycle: a.cycle }; }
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
const CAPE = (x, y) => ramp((y - 145) / 110) * (x < 60 ? ramp((24 - x) / 8) : ramp((x - 123) / 6));
const LOIN = (x, y) => ramp((y - 215) / 60) * ramp((x - 132) / 4) * ramp((180 - x) / 4);
const HEM = (x, y) => ramp((y - 280) / 50) * ramp((x - 116) / 5) * ramp((152 - x) / 5);
const FIELDS = {
  chevalier: {
    capeA: wave(CAPE, 0.06, 0), capeB: wave(CAPE, 0.06, Math.PI / 2),
    breath: (x, y) => [(x - 74) / 40 * bell(x, y, 74, 92, 34, 24), -0.5 * bell(x, y, 74, 80, 60, 30)],
    head: (x, y) => [0, ramp((x - 54) / 4) * ramp((93 - x) / 4) * ramp((62 - y) / 12)],
  },
  orc: {
    clothA: wave(LOIN, 0.06, 0), clothB: wave(LOIN, 0.06, Math.PI / 2),
    breath: (x, y) => [(x - 159) / 60 * bell(x, y, 159, 95, 60, 40), -0.5 * bell(x, y, 159, 60, 90, 40)],
    head: (x, y) => [0, ramp((x - 122) / 8) * ramp((192 - x) / 8) * ramp((86 - y) / 14)],
  },
  faucheuse: {
    hemA: wave(HEM, 0.07, 0), hemB: wave(HEM, 0.07, Math.PI / 2),
    hood: (x, y) => { const w = ramp((144 - y) / 24) * ramp((x - 97) / 8); return w > 0.01 ? turn(x, y, 130, 140, w) : undefined; },
    breath: (x, y) => [(x - 128) / 40 * bell(x, y, 128, 155, 30, 26), 0],
  },
};
/* ---- Les pieces decoupees : quels pixels en sont, et le pivot. ---- */
const SHAFT = [[59, 46], [62.5, 72], [66.5, 100], [75, 150], [83, 195], [90, 245], [97, 300], [107, 357]];   // le manche de la faux
function shaftX(y) { for (let i = 1; i < SHAFT.length; i++) if (y <= SHAFT[i][1]) { const [a, b] = SHAFT[i - 1], [c, d] = SHAFT[i]; return a + (c - a) * (y - b) / (d - b); } return 107; }
const onShaft = (x, y) => y > 40 && y < 358 && Math.abs(x - shaftX(y)) < 5 + (y > 341 ? 4 : 0);
const FORE = (x, y) => y >= 68 && y < 104 && x > 62 && x < (y < 96 ? 82 : 79) && !onShaft(x, y);               // son avant-bras du haut
const ARM = (x, y) => y > 86 && y < 296 && x < (y < 135 ? 102 : y < 160 ? 95 : y < 172 ? 103 : y < 207 ? 103 - (y - 172) * 0.56 : y < 242 ? 84 : 75);
const CAP = (x, y) => ((x - 90) / 26) ** 2 + ((y - 74) / 26) ** 2 < 1;                                          // son epaule, par-dessus le bras
const PIECES = {
  chevalier: { sword: { at: [74, 143], has: (x, y) => (y > 125 && y < 167 && Math.abs(x - 74.5) < (y < 142 ? 13 : y < 157 ? 10 : 5))
    || (y > 164 && y < 190 && Math.abs(x - 73) < 29 && Math.abs(y - 177) < (Math.abs(x - 73) < 16 ? 13 - Math.abs(x - 73) * 0.5 : 4.5))
    || (y >= 180 && y < 334 && x >= (y < 250 ? 61 : 62) && x <= (y < 250 ? 90 : y < 266 ? 86 : 83)) } },
  orc: {
    armL: { at: [85, 82], has: ARM, left: (x, y) => y < 96 && x > 67, cap: CAP },
    armR: { at: [232, 82], has: (x, y) => ARM(317 - x, y), left: (x, y) => y < 96 && x < 250, cap: (x, y) => CAP(317 - x, y) },
  },
  faucheuse: { scythe: { at: [78, 167], has: (x, y) => y < 46 || (y < 72 && x > 180) || (y < 77 && x > 49 && x < 71) || onShaft(x, y) || (y > 153 && y < 179 && x > 66 && x < 89) } },
};
/* Ce qu'une piece cachait, repeint : [get(x, y)] : un pixel du sprite. Rend [r, v, b], ou null (rien). */
const FILL = {
  orc: (x, y) => { // son flanc, sous le bras
    const X = x < 159 ? x : 317 - x, e = X - 84 - (y - 96) * 0.5; return y < 96 || y > 134 || e < 0 ? null : e < 2 ? [17, 20, 12] : hash(x >> 1, y >> 1) > 0.5 ? [48, 56, 33] : [41, 48, 28];
  },
  chevalier: (x, y, get) => {
    if (y > 164 && y < 190 && Math.abs(x - 74) > 14) { const p = get(x, y + 20); return p[3] ? p : null; }
    if (y > 284 + 12 * hash(Math.floor(x / 2), 9)) return null;
    return hash(x >> 1, y >> 2) > 0.72 ? [20, 17, 25] : [10, 8, 13];
  },
  faucheuse: (x, y, get) => {
    if (y > 153 && y < 179 && x > 66 && x < 89) return hash(x >> 1, y >> 1) > 0.6 ? [24, 25, 31] : [13, 14, 19];
    if (y < 114) return null;
    const p = get(Math.round(shaftX(y)) + 7 + (x & 1), y); return p[3] ? p : null;
  },
};
const IMG = {}, CUT = {}, RIG = {};
const NAMES = ["a_decor", "a_heros", "a_heros_armure", "a_ui", "sprites/chevalier_pile_armure", "sprites/orc_pile_force"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function picture(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
function prepare() {
  for (const n in FOES) {
    const f = FOES[n], [w, h] = [f.w, f.h], c = canvas(w, h, true); c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, open = new Uint8ClampedArray(d), bare = new Uint8ClampedArray(d), dark = new Uint8ClampedArray(d), get = (x, y) => x < 0 || y < 0 || x >= w || y >= h ? [0, 0, 0, 0] : d.subarray(4 * (y * w + x), 4 * (y * w + x) + 4);
    CUT[n] = {};
    for (const k in PIECES[n]) {
      const p = PIECES[n][k], a = new Uint8ClampedArray(d.length);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const i = 4 * (y * w + x); if (!d[i + 3] || !p.has(x, y)) continue;
        a.set(d.subarray(i, i + 4), i); if (p.left && p.left(x, y)) continue;
        const v = FILL[n] && FILL[n](x, y, get); if (v) bare.set([v[0], v[1], v[2], 255], i); else bare[i + 3] = 0;
      }
      CUT[n][k] = picture(w, h, a);
      if (p.cap) { const b = new Uint8ClampedArray(d); for (let i = 0; i < d.length; i += 4) if (!p.cap((i / 4) % w, Math.floor(i / 4 / w))) b[i + 3] = 0; CUT[n][k + "_cap"] = picture(w, h, b); }
    }
    if (n === "faucheuse") for (let y = 60; y < 110; y++) for (let x = 60; x < 84; x++) if (FORE(x, y)) bare[4 * (y * w + x) + 3] = 0;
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
  for (const k of ["a_heros", "a_heros_armure"]) { const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG[k], -HERO.x, -HERO.y); CUT[k] = hc.canvas; }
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
   k : 0 a sa place, 1 sur le heros }. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const GOAL = {
  taille: { to: [850, 800], s: 1.12, arc: 26 },
  estoc: { to: [826, 772], s: 1.12, arc: 0 },
  hache: { to: [935, 765], s: 1.08, arc: 20 },
  haches: { to: [957, 775], s: 1.1, arc: 150 },
  fauche: { to: [848, 782], s: 1.12, arc: 60 },
  crochet: { to: [1078, 772], s: 1.12, arc: 40 },
};
const AIM = [0.6, 0.8];                        // l'estoc : vers le heros
const easeInOut = (u) => u * u * (3 - 2 * u);
const spring = (x, a) => 1 + a * Math.exp(-6 * x) * Math.cos(22 * x);
const wide = (q) => q < 1 ? 1 + (1 - q) * 0.6 : 1 / Math.sqrt(q);
const keys = (u, list) => { for (let i = 1; i < list.length; i++) if (u <= list[i][0]) { const [a, va] = list[i - 1], [b, vb, e] = list[i]; return lerp(va, vb, (e || easeInOut)(cl((u - a) / (b - a)))); } return list[list.length - 1][1]; };
const BANGS = [0.42, 0.68], ROAR = 0.9;        // l'Orc : ses haches se cognent, puis il rugit
function move(n, key, u) {
  const at = ATTACKS[key], m = { x: 0, y: 0, s: 1, q: 1, k: 0 };
  if (!at || at.who !== n || key.startsWith("auj_") || u < 0) return m;
  const j = seg(u, at.hold, at.home - at.hold), shiver = u > 0.16 && u < at.go ? Math.round(1.7 * Math.sin(u * 92)) : 0, prep = easeOut(seg(u, 0, 0.22)), [sx, sy] = FOES[n].feet;
  if (key === "plaques") { m.y = keys(u, [[0, 0], [0.08, 0], [0.28, -20, easeOut], [0.35, -20], [0.42, 0, easeIn]]); m.q = u < 0.42 ? 1 + 0.03 * seg(u, 0.1, 0.2) : spring(u - 0.42, -0.07); return m; }
  if (key === "puissance") { const r = seg(u, ROAR, 0.12) * (1 - seg(u, at.hold, 0.3)); m.q = u < ROAR ? 1 - 0.04 * bump(u, 0.1, 0.8) : 1 + 0.05 * r; m.s = 1 + 0.06 * r; m.x = r > 0 ? Math.round(2.2 * r * Math.sin(u * 88)) : 0; return m; }
  const g = GOAL[key], dx = g.to[0] - sx, dy = g.to[1] - sy, place = (k) => { m.k = k; m.x = dx * k; m.y = dy * k; m.s = lerp(1, g.s, k); };
  const push = key === "estoc" ? 34 * easeOut(seg(u, at.hit - 0.02, 0.07)) : 0;
  if (u < at.go) { m.x = shiver; m.q = lerp(1, key === "estoc" ? 0.94 : 0.88, prep); if (key === "estoc") { m.x -= 12 * prep; m.y = -10 * prep; } }
  else if (u < at.land) { const v = seg(u, at.go, at.land - at.go); place(key === "estoc" ? v : easeIn(v)); m.y -= g.arc * Math.sin(Math.PI * v); m.q = 1 + 0.06 * Math.sin(Math.PI * v); m.x += push * AIM[0]; m.y += push * AIM[1]; }
  else if (u < at.hold) { place(1); m.q = key === "haches" ? (u < at.hit ? 1.03 : spring(u - at.hit, -0.14)) : spring(u - at.land, -0.07); m.x += push * AIM[0]; m.y += push * AIM[1]; if (key === "crochet") m.y -= 26 * easeOut(seg(u, at.hit - 0.04, 0.1)); }
  else if (u < at.home) { place(1 - easeInOut(j)); m.y -= 90 * Math.sin(Math.PI * j) + (key === "crochet" ? 26 * (1 - j) : 0); m.x += push * AIM[0] * (1 - j); m.y += push * AIM[1] * (1 - j); }
  else m.q = spring(u - at.home, -0.08);
  return m;
}

/* ---- Les parties qui bougent : au repos, puis pendant l'action. ---- */
const acts = (n, key, u) => { const at = ATTACKS[key]; return at && at.who === n && u >= 0 && u < at.home && !key.startsWith("auj_") ? at : null; };
function parts(n, key, t, u) {
  t = Math.floor(t * FPS) / FPS; u = u < 0 ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = t + 20 + f.seed, at = acts(n, key, u), fly = at && u >= at.go && u < at.hold ? 1 : 0;
  if (n === "chevalier") { const a = fly ? 8 : 3.2, w = fly ? 13 : 2.4; return { capeA: a * Math.sin(T * w), capeB: a * Math.cos(T * w), breath: 1.5 * Math.sin(T * 1.6), head: 0.9 * Math.sin(T * 1.6 + 1) }; }
  if (n === "orc") { const a = fly ? 8 : 3, w = fly ? 12 : 2.6, roar = at && key === "puissance" && u > ROAR && u < at.hold; return { clothA: a * Math.sin(T * w), clothB: a * Math.cos(T * w), breath: roar ? 7 : 3.6 * Math.sin(T * 2.2), head: roar ? -5 : 1.6 * Math.sin(T * 2.2 + 1) }; }
  const a = fly ? 10 : 4, w = fly ? 13 : 2.4; return { hemA: a * Math.sin(T * w), hemB: a * Math.cos(T * w), hood: 0.025 * Math.sin(T * 1.5), breath: 1.4 * Math.sin(T * 1.5) };
}
/* Les pieces decoupees : { x, y : l'ecart ; r : l'angle ; sx, sy : la taille }. */
function limbs(n, key, u, t) {
  const at = acts(n, key, u);
  if (!at) { if (n !== "orc") return null; const T = Math.floor(t * FPS) / FPS + 20 + FOES.orc.seed, r = 0.028 * Math.sin(T * 2.2 + 0.6); return { armL: { r }, armR: { r: -r } }; }
  const back = 1 - easeInOut(seg(u, at.hold, at.home - at.hold)), prep = easeOut(seg(u, 0.02, 0.28));
  if (key === "taille") return { sword: { r: lerp(2.35 * prep, -1.75, easeIn(seg(u, at.hit - 0.145, 0.16))) * back, y: -8 * prep * back } };
  if (key === "estoc") { const v = seg(u, at.go, 0.08), p = (-16 * prep * (1 - v) + 22 * easeOut(v)) * back; return { sword: { r: -0.64 * prep * back, x: AIM[0] * p, y: AIM[1] * p } }; }
  if (key === "plaques") return { sword: { y: keys(u, [[0, 0], [0.08, 0], [0.28, -16, easeOut], [0.35, -16], [0.42, 0, easeIn]]) } };
  if (key === "hache") { const w = easeIn(seg(u, at.hit - 0.14, 0.15)); return { armL: { r: 0.22 * prep * back }, armR: { r: lerp(-2.5 * prep, 1.1, w) * back, sy: 1 + 0.14 * w * back } }; }
  if (key === "haches") { const up = u < at.go ? 1.1 * prep : lerp(1.1, 2.65, seg(u, at.go, 0.12)), w = easeIn(seg(u, at.hit - 0.08, 0.08)), r = lerp(up, -0.6, w) * back; return { armL: { r, sy: 1 + 0.16 * w * back }, armR: { r: -r, sy: 1 + 0.16 * w * back } }; }
  if (key === "puissance") { const r = keys(u, [[0, 0], [0.28, 0.75, easeOut], [0.34, 0.75], [0.42, -0.72, easeIn], [0.47, -0.66], [0.56, 0.7, easeOut], [0.6, 0.7], [0.68, -0.72, easeIn], [0.77, -0.66], [ROAR, 0.7, easeOut], [ROAR + 0.14, 1.15, easeOut], [at.hold, 1.1], [at.home, 0]]), s = u > ROAR && u < at.hold ? 0.03 * Math.sin(u * 90) : 0; return { armL: { r: r + s }, armR: { r: -r - s } }; }
  if (key === "fauche") return { scythe: { r: lerp(-0.55 * prep, 2.8, easeInOut(seg(u, at.hit - 0.13, 0.22))) * back } };
  // le crochet : la lame passe par-dessus, se pose derriere le heros, puis elle tire d'un coup sec
  const over = easeInOut(seg(u, at.land, 0.18)), y = easeOut(seg(u, at.hit - 0.04, 0.09)), r = u < at.hold ? lerp(-0.25 * prep, Math.PI, over) + 0.4 * y : lerp(Math.PI + 0.4, 2 * Math.PI, 1 - back);
  return { scythe: { r, x: 22 * y * back, y: -84 * y * back } };
}
/* Le pivot d'une piece, a l'ecran. */
function pivot(n, key, u, k) { const f = FOES[n], m = move(n, key, u), [px, py] = PIECES[n][k].at; return [f.feet[0] + m.x + (px - f.ax) * m.s, f.feet[1] + m.y + (py - f.gy) * m.s, m.s]; }
function bone(ctx, x0, y0, x1, y1) { ctx.lineCap = "round"; for (const [w, c] of [[10, "#2b1d18"], [6, "#8d6a48"], [3, "#e6dcb0"]]) { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); } }
/* Un ennemi, a sa place ou en plein bond. [what] : "all", "body" ou "limbs" (les pieces seules) ; [dark] : en silhouette. */
function actor(ctx, n, key, t, u, m, alpha, what, dark) {
  const f = FOES[n], g = RIG[n], [x, y] = f.feet, L = limbs(n, key, u, t), p = parts(n, key, t, u);
  ctx.save(); ctx.globalAlpha *= alpha; ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(x + m.x), Math.round(y + m.y)); if (m.s !== 1 || m.q !== 1) ctx.scale(m.s * wide(m.q), m.s * m.q); ctx.translate(-f.ax, -f.gy);
  if (what !== "limbs") ctx.drawImage(warped(n, p, dark ? "dark" : L ? "bare" : "open"), -g.P, -g.P);
  if (what !== "body" && !dark && L) for (const k in L) {
    const o = L[k], [px, py] = PIECES[n][k].at, X = px + (o.x || 0), Y = py + (o.y || 0), r = o.r || 0;
    if (k === "scythe" && Math.abs(r) < 1) { const c = Math.cos(r), s = Math.sin(r); bone(ctx, 79, 106, X - 18 * c + 97 * s, Y - 18 * s - 97 * c); }
    ctx.save(); ctx.translate(X, Y); ctx.rotate(r); ctx.scale(o.sx || 1, o.sy || 1); ctx.drawImage(CUT[n][k], -px, -py); ctx.restore(); if (PIECES[n][k].cap && Math.abs(r) > 0.06) ctx.drawImage(CUT[n][k + "_cap"], 0, 0);
  }
  ctx.restore();
}
/* ---- Au repos, ce qui vit autour d'eux. ---- */
function around(ctx, n, t) {
  const f = FOES[n], X = f.feet[0] - f.ax, Y = f.feet[1] - f.gy, T = Math.floor(t * FPS) / FPS;
  if (n === "chevalier") { // la matiere violette perle et tombe ; ses yeux luisent dans le heaume
    const g = 0.45 + 0.55 * Math.sin(t * 1.7) ** 2, hy = Math.round(0.9 * Math.sin((T + 20 + f.seed) * 1.6 + 1));
    add(ctx, () => { for (const x of [67, 79]) glow(ctx, X + x, Y + 39 + hy, 9, "170,70,255", 0.75 * g); }); ctx.globalAlpha = g; ctx.fillStyle = VIO[3]; for (const x of [66, 78]) ctx.fillRect(X + x, Y + 38 + hy, 3, 1); ctx.globalAlpha = 1;
    [[27, 150, 0], [126, 143, 0.8], [95, 154, 1.7], [23, 146, 2.3], [131, 140, 1.3]].forEach(([x, y, o], i) => {
      const q = ((t + 9 + o) % 2.8) / 2.8, gy = 331 - (i % 3);
      if (q < 0.45) { ctx.fillStyle = VIO[2]; const len = 2 + Math.round(9 * q / 0.45); ctx.fillRect(X + x, Y + y - 2, 2, len); ctx.fillStyle = VIO[3]; ctx.fillRect(X + x, Y + y - 4 + len, 2, 2); }
      else if (q < 0.62) { const v = (q - 0.45) / 0.17, yy = lerp(y + 8, gy, v * v); ctx.fillStyle = VIO[2]; ctx.fillRect(X + x, Y + yy, 2, 6); ctx.fillStyle = VIO[4]; ctx.fillRect(X + x, Y + yy + 4, 2, 2); }
      else if (q < 0.95) { const v = (q - 0.62) / 0.33; ctx.globalAlpha = 1 - v; ctx.fillStyle = VIO[2]; ctx.fillRect(X + x - 3 - 3 * v, Y + gy + 2, 8 + 6 * v, 2); ctx.globalAlpha = 1; }
    });
  }
  if (n === "orc") { // il souffle par les naseaux ; ses haches luisent
    const q = ((t + 0.9) % 2.86) / 0.95; if (q < 1) for (const s of [-1, 1]) for (let i = 0; i < 5; i++) { const v = q * 1.25 - 0.06 * i; if (v <= 0 || v >= 1) continue; ctx.globalAlpha = 0.5 * (1 - v); disc(ctx, X + 157 + s * (7 + 34 * easeOut(v)), Y + 54 + 24 * v - 5 * i * v, 2 + 7 * v, "#d8dccb", 2); } ctx.globalAlpha = 1;
    const b = ((t + 2.2) % 3.4) / 0.5; if (b < 1) { gleam(ctx, X + lerp(8, 34, b), Y + lerp(228, 286, b), Math.sin(Math.PI * b)); gleam(ctx, X + lerp(310, 284, b), Y + lerp(228, 286, b), Math.sin(Math.PI * b)); }
  }
  if (n === "faucheuse") {
    const b = ((t + 1) % 3.2) / 0.6; if (b < 1) gleam(ctx, X + lerp(86, 214, b), Y + 28 + 34 * b * b, Math.sin(Math.PI * b));
    const g = 0.5 + 0.5 * Math.sin(t * 1.9); add(ctx, () => { for (const x of [114, 128]) glow(ctx, X + x, Y + 113, 9, "190,90,255", 0.7 * g); });
  }
}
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
/* La trainee d'une arme qui tourne autour de son pivot, entre [u0] et [u1]. [base] : l'angle de la lame quand la piece est droite. */
function trail(ctx, n, key, u, k, base, rIn, rOut, u0, u1, tones) {
  if (u <= u0) return; const alpha = 1 - seg(u, u1, 0.14); if (alpha <= 0) return;
  const e = Math.min(u, u1), o = limbs(n, key, e, 0)[k], a1 = base + o.r, a0 = base + limbs(n, key, Math.max(u0, e - 0.1), 0)[k].r, [px, py, s] = pivot(n, key, e, k), X = px + (o.x || 0) * s, Y = py + (o.y || 0) * s;
  rIn = rOut - (rOut - rIn) * Math.min(1, 0.25 + Math.abs(a1 - a0) / 2.2);
  ctx.save(); ctx.globalAlpha = alpha;
  for (const [c, w] of [[tones[0], 1], [tones[1], 0.64], [tones[2], 0.3]]) {
    ctx.fillStyle = c; ctx.beginPath();
    for (let i = 0; i <= 20; i++) { const a = lerp(a0, a1, i / 20); ctx.lineTo(X + Math.cos(a) * rOut * s, Y + Math.sin(a) * rOut * s); }
    for (let i = 20; i >= 0; i--) { const v = i / 20, a = lerp(a0, a1, v), r = rOut - (rOut - rIn) * w * Math.sin(Math.PI * Math.min(1, 0.06 + v * 0.8)); ctx.lineTo(X + Math.cos(a) * r * s, Y + Math.sin(a) * r * s); }
    ctx.fill();
  }
  ctx.restore();
}
const gore = (ctx, t, t0, x, y, n, seed) => sparks(ctx, t, A0 + t0, x, y, { n, life: 0.65, speed: 500, g: 900, arc: [150, 390], tones: BLOOD, seed, size: 4, wide: 80 });
const wound = (ctx, h, p0, p1, b) => { const f = 1 - seg(h, 0.35, 0.35); if (f > 0 && h > 0.12) slash(ctx, p0, p1, b, 1, f, 7, ["#2a0d12", "#b3202c", "#ff8a7a"]); };
/* Le Chevalier : il arrache son epee du sol et fauche de cote. */
A.taille = (ctx, u) => { const [x, y] = FOES.chevalier.feet; dust(ctx, x, y, u - 0.06, 12, 40); };
B.taille = (ctx, u, t) => {
  const at = ATTACKS.taille, h = u - at.hit, [x, y] = FOES.chevalier.feet;
  sparks(ctx, t, A0 + 0.06, x, y, { n: 16, life: 0.5, speed: 300, g: 1000, arc: [215, 325], tones: ["#a79e86", "#6b5d48", "#3a3128"], seed: 3, size: 3, wide: 20 });
  trail(ctx, "chevalier", "taille", u, "sword", Math.PI / 2, 110, 196, at.hit - 0.13, at.hit + 0.02, ["#4a1a72", "#d9c8ea", "#ffffff"]);
  if (h <= 0) return;
  star(ctx, 950, 712, 150, h); gore(ctx, t, at.hit, 950, 712, 44, 7); dust(ctx, FX, FY, h, 12, 130); wound(ctx, h, [884, 770], [1020, 668], 26);
};
/* Le Chevalier : il replante son epee, des plaques noires et violettes se referment sur lui. */
const PLATES = [[-1, 64, 74, 92], [1, 64, 74, 92], [-1, 152, 80, 96], [1, 152, 80, 96], [-1, 240, 74, 92], [1, 240, 74, 92]];
function plate(ctx, side, w, h, glowing) { // une plaque courbe, le bord exterieur bombe
  ctx.save(); ctx.scale(side, 1);
  const path = (k) => { ctx.beginPath(); ctx.moveTo(-w * 0.16 * k, -h * 0.5 * k); ctx.lineTo(w * 0.3 * k, -h * 0.44 * k); ctx.lineTo(w * 0.52 * k, -h * 0.1 * k); ctx.lineTo(w * 0.46 * k, h * 0.26 * k); ctx.lineTo(w * 0.1 * k, h * 0.54 * k); ctx.lineTo(-w * 0.2 * k, h * 0.4 * k); ctx.lineTo(-w * 0.04 * k, 0); ctx.closePath(); };
  path(1.1); ctx.fillStyle = "#08060b"; ctx.fill(); path(1); ctx.fillStyle = "#1c1924"; ctx.fill(); path(0.82); ctx.fillStyle = "#2f2a3a"; ctx.fill();
  ctx.fillStyle = "#6a6378"; ctx.beginPath(); ctx.moveTo(-w * 0.08, -h * 0.4); ctx.lineTo(w * 0.24, -h * 0.35); ctx.lineTo(w * 0.4, -h * 0.1); ctx.lineTo(w * 0.22, -h * 0.28); ctx.closePath(); ctx.fill();
  ctx.lineWidth = 3; ctx.strokeStyle = VIO[2]; path(1); ctx.globalAlpha *= 0.5 + 0.5 * glowing; ctx.stroke(); ctx.lineWidth = 2; ctx.strokeStyle = VIO[3]; ctx.beginPath(); ctx.moveTo(w * 0.1, -h * 0.3); ctx.lineTo(w * 0.22, -h * 0.02); ctx.lineTo(w * 0.1, h * 0.3); ctx.stroke(); ctx.restore();
}
A.plaques = (ctx, u) => { const [x, y] = FOES.chevalier.feet, h = u - 0.42; if (h <= 0) return; cracks(ctx, x, y - 2, 110, 1 - seg(u, 1.6, 0.6), VIO[2], 4, 0.3); ring(ctx, x, y, 20 + 130 * easeOut(seg(h, 0, 0.4)), 0.3, 6, VIO[3], 1 - seg(h, 0.1, 0.3)); dust(ctx, x, y, h, 16, 120); };
B.plaques = (ctx, u, t) => {
  const [x, y] = FOES.chevalier.feet, end = 1 - seg(u, ATTACKS.plaques.cycle - A0 - 0.35, 0.3), lock = u - 1.0;
  star(ctx, x, y - 4, 80, u - 0.42, "#e3c4ff"); sparks(ctx, t, A0 + 0.42, x, y - 2, { n: 22, life: 0.55, speed: 340, g: 900, arc: [200, 340], tones: [VIO[4], VIO[3], VIO[2]], seed: 2, size: 3, wide: 20 });
  PLATES.forEach(([side, up, w, h], i) => {
    const t0 = 0.5 + 0.035 * i, q = seg(u, t0, 0.34); if (q <= 0) return;
    const k = easeIn(q), d = lerp(190, 40, k), yy = y - up + 70 * (1 - easeOut(q)), z = lerp(0.6, 1, easeOut(q)), hit = u - t0 - 0.34, glowing = hit > 0 ? Math.exp(-5 * hit) : 1;
    ctx.save(); ctx.globalAlpha = Math.min(1, q * 4) * end * (lock > 0 ? lerp(1, 0.5 + 0.06 * Math.sin(u * 3 + i), seg(lock, 0.25, 0.4)) : 1); ctx.translate(Math.round(x + side * d), Math.round(yy)); ctx.scale(z, z); plate(ctx, side, w, h, lock > 0.3 ? 0.5 + 0.5 * Math.sin(u * 3 + i) : glowing); ctx.restore();
    if (hit > 0) sparks(ctx, t, A0 + t0 + 0.34, x + side * 44, y - up, { n: 8, life: 0.4, speed: 260, g: 600, arc: [150, 390], tones: [VIO[4], VIO[3], VIO[2]], seed: i + 3, size: 3 });
  });
  if (lock > 0 && lock < 0.6) { const v = lock / 0.6; add(ctx, () => glow(ctx, x, y - 160, 200, "150,80,255", 0.6 * (1 - v))); ring(ctx, x, y - 160, 70 + 130 * easeOut(v), 1.1, 5, VIO[3], 1 - v); }
};
/* Le Chevalier : l'estoc traverse l'Armure du heros, qui reste debout, trouee. */
const WARD = canvas(260, 280);
B.estoc = (ctx, u, t) => {
  const at = ATTACKS.estoc, h = u - at.hit, x = 955, y = 706, a = seg(u, 0.08, 0.14) * (1 - seg(u, 1.45, 0.3));
  if (a > 0) {
    WARD.clearRect(0, 0, 260, 280); ward(WARD, 130, 140, 1.15, 1, h > 0 ? 1 : 0);
    if (h > 0) { // le trou, au bord dechire
      const hole = (k) => { WARD.beginPath(); for (let i = 0; i < 14; i++) { const an = i / 14 * 6.283, r = (i % 2 ? 1 : 0.6) * (20 + 10 * hash(i, 33)) * k; WARD.lineTo(130 + Math.cos(an) * r, 148 + Math.sin(an) * r); } WARD.closePath(); };
      WARD.save(); hole(1.18); WARD.fillStyle = VIO[3]; WARD.fill(); WARD.globalCompositeOperation = "destination-out"; hole(1); WARD.fill(); WARD.restore();
    }
    ctx.save(); ctx.globalAlpha = 0.9 * a; ctx.drawImage(WARD.canvas, x - 130, y - 140); ctx.restore();
  }
  const [px, py] = pivot("chevalier", "estoc", Math.min(u, at.hold), "sword"), e = 1 - seg(h, 0.04, 0.2);
  if (u > at.go) slash(ctx, [px - 60, py - 80], [px + 250, py + 334], 0, easeOut(seg(u, at.go + 0.02, 0.1)), e, 13, ["#4a1a72", "#c98bf0", "#ffffff"]);
  if (h <= 0) return;
  star(ctx, x, 714, 150, h, "#f0dcff"); ring(ctx, x, 714, 20 + 120 * easeOut(seg(h, 0, 0.26)), 0.9, 5, VIO[3], 1 - seg(h, 0.05, 0.22)); gore(ctx, t, at.hit, x + 10, 722, 30, 5); dust(ctx, FX, FY, h, 10, 110);
  sparks(ctx, t, A0 + at.hit, x, 714, { n: 26, life: 0.5, speed: 620, g: 300, arc: [20, 90], tones: [VIO[4], VIO[3], VIO[2]], seed: 8, size: 4, wide: 20 });
  for (let i = 0; i < 9; i++) { const q = h / (0.5 + 0.3 * hash(i, 51)); if (q >= 1) continue; const an = hash(i, 52) * 6.283, v = 120 + 200 * hash(i, 53); splinter(ctx, x + Math.cos(an) * v * h, 714 + (Math.sin(an) * v - 80) * h + 500 * h * h, 6 + 6 * hash(i, 56), an + 8 * h, 1 - q * q, i); }
};
/* L'Orc : un grand coup de hache de cote ; ses haches qui se cognent ; ses deux haches ensemble. */
B.hache = (ctx, u, t) => {
  const at = ATTACKS.hache, h = u - at.hit;
  trail(ctx, "orc", "hache", u, "armR", 1.3, 140, 236, at.hit - 0.12, at.hit + 0.02, ["#6f8a96", "#dfeaea", "#ffffff"]);
  if (h <= 0) return;
  star(ctx, 960, 712, 165, h); gore(ctx, t, at.hit, 960, 712, 50, 9); dust(ctx, FX, FY, h, 16, 160); wound(ctx, h, [1024, 664], [888, 786], 30);
};
A.puissance = (ctx, u, t) => { const at = ATTACKS.puissance, [x, y] = FOES.orc.feet, a = seg(u, ROAR, 0.2) * (1 - seg(u, at.cycle - A0 - 0.5, 0.4)); if (a <= 0) return; ctx.save(); ctx.globalAlpha = 0.75 * a * (1 - 0.5 * seg(u, at.hold, 0.6)); fire(ctx, x, y + 4, 150, 330, t, RAGE, { p: 4, rise: 4.2, sway: 12, fine: 10, seed: 3 }); ctx.restore(); add(ctx, () => glow(ctx, x, y - 170, 240, "255,60,30", 0.28 * a)); };
B.puissance = (ctx, u, t) => {
  const at = ATTACKS.puissance, [x, y] = FOES.orc.feet, cy = y - 108;
  BANGS.forEach((b, i) => { const h = u - b; if (h <= 0) return; star(ctx, x, cy, 130 + 30 * i, h); ring(ctx, x, cy, 16 + 120 * easeOut(seg(h, 0, 0.28)), 0.9, 6, "#ffd9a0", 1 - seg(h, 0.05, 0.22)); sparks(ctx, t, A0 + b, x, cy, { n: 46, life: 0.7, speed: 560, g: 700, arc: [170, 370], tones: ["#fffbe6", "#ffd36a", "#ff8a2a", "#b3401a"], seed: 4 + i, size: 4, wide: 20 }); });
  const r = u - ROAR, my = y - 333 + 58; if (r > 0) { for (let i = 0; i < 3; i++) { const q = (r - 0.11 * i) / 0.5; if (q > 0 && q < 1) ring(ctx, x, my, 40 + 260 * easeOut(q), 0.82, 8 - 2 * i, RAGE[2], 0.9 * (1 - q)); } dust(ctx, x - 70, y, r, 10, 70); dust(ctx, x + 70, y, r, 10, 70); }
  const a = seg(u, ROAR, 0.1) * (1 - seg(u, at.cycle - A0 - 0.5, 0.4)); if (a > 0) add(ctx, () => { for (const s of [-13, 8]) glow(ctx, x + s, y - 292 + (u < at.hold ? -6 : 0), 16, "255,40,20", a * (0.7 + 0.3 * Math.sin(u * 9))); });
};
B.haches = (ctx, u, t) => {
  const at = ATTACKS.haches, h = u - at.hit;
  for (const [k, b] of [["armL", 1.84], ["armR", 1.3]]) trail(ctx, "orc", "haches", u, k, b, 150, 240, at.hit - 0.08, at.hit, ["#6f8a96", "#dfeaea", "#ffffff"]);
  if (h <= 0) return;
  cracks(ctx, FX, FY - 4, 150, 1 - seg(h, 0.8, 0.5), "#6b5d48", 5, 0.3); star(ctx, 957, 724, 190, h); ring(ctx, FX, FY, 40 + 230 * easeOut(seg(h, 0, 0.4)), 0.3, 7, "#f0dcb4", 1 - seg(h, 0.06, 0.34)); gore(ctx, t, at.hit, 957, 724, 58, 12); dust(ctx, FX, FY, h, 26, 220);
  sparks(ctx, t, A0 + at.hit, FX, FY - 10, { n: 34, life: 0.7, speed: 560, g: 1200, arc: [205, 335], tones: ["#a79e86", "#6b5d48", "#3a3128"], seed: 6, size: 5, wide: 160 }); wound(ctx, h, [920, 640], [990, 800], 14); wound(ctx, h, [994, 640], [924, 800], -14);
};
/* La Faucheuse : le grand arc de faux ; la lame qui passe derriere le heros et tire. */
B.fauche = (ctx, u, t) => {
  const at = ATTACKS.fauche, h = u - at.hit;
  trail(ctx, "faucheuse", "fauche", u, "scythe", -0.72, 96, 186, at.hit - 0.12, at.hit + 0.08, ["#4b4660", "#c9c6da", "#ffffff"]);
  if (h <= 0) return;
  star(ctx, 952, 690, 150, h); gore(ctx, t, at.hit, 952, 696, 42, 9); dust(ctx, FX, FY, h, 10, 120); wound(ctx, h, [1030, 640], [886, 764], 40); arrows(ctx, h, "#e040fb");
};
B.crochet = (ctx, u, t) => {
  const at = ATTACKS.crochet, h = u - at.hit;
  trail(ctx, "faucheuse", "crochet", u, "scythe", -0.9, 100, 186, at.land, at.land + 0.17, ["#4b4660", "#c9c6da", "#ffffff"]);
  const g = seg(u, at.land + 0.18, 0.14); if (g > 0 && g < 1) gleam(ctx, lerp(1056, 892, g), lerp(724, 690, g), Math.sin(Math.PI * g));
  if (h <= 0) return;
  slash(ctx, [1062, 726], [880, 668], -44, easeOut(seg(h, -0.02, 0.07)), 1 - seg(h, 0.06, 0.2), 20, ["#6f8a96", "#c9e2e6", "#ffffff"]);
  star(ctx, 966, 702, 165, h); gore(ctx, t, at.hit, 966, 706, 60, 11); wound(ctx, h, [1034, 722], [892, 686], -30); dust(ctx, FX, FY, h, 14, 120);
};

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { taille: "255,130,110", estoc: "200,120,255", hache: "255,130,110", haches: "255,130,110", fauche: "255,130,110", crochet: "255,130,110" };
const JOLT = { taille: [12, 8], estoc: [10, 14], hache: [-14, 8], haches: [0, 20], fauche: [-10, 8], crochet: [10, -36] };
function hero(ctx, key, u) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = key.replace("auj_", ""), h = at ? u - at.hit : -1, long = key === "crochet" ? 0.36 : 0.28, k = h > 0 ? (1 - easeInOut(seg(h, 0, long))) * Math.min(1, h / 0.05) : 0, [dx, dy] = today ? [0, 9] : JOLT[base] || [0, 0];
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT[base === "estoc" ? "a_heros_armure" : "a_heros"], 0, 0);
  if (h > 0) { HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[key]) + "," + 0.55 * (1 - seg(h, 0.06, 0.35)) + ")"; HL.fillRect(130, 72, 240, HERO.h); }
  ctx.drawImage(HL.canvas, HERO.x + Math.round(dx * k), HERO.y + Math.round(dy * k));
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const k = Math.floor(u * 60), sh = (a) => [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)], fall = (t0, a, d) => u >= t0 && u < t0 + d ? a * (1 - (u - t0) / d) : 0;
  if (key === "plaques") return sh(Math.max(fall(0.42, 5, 0.16), fall(1.0, 3, 0.14)));
  if (key === "puissance") return sh(Math.max(...BANGS.map((b) => fall(b, 5, 0.14)), fall(ROAR, 4.5, 0.5)));
  return sh(fall(at.hit, at.quake, 0.22));
}
function badge(ctx, x, y, u, kind) { // aujourd'hui : l'icone du jeu, qui monte (approchee)
  if (u < 0 || u > 0.9) return; ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.5, 0.4); ctx.translate(x, y - 40 * easeOut(u / 0.9));
  if (kind === "force") { ctx.scale(1.6, 1.6); for (const [w, c] of [[6, "rgba(255,171,64,.55)"], [3, "#ffffff"]]) { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); for (const s of [1, -1]) { ctx.moveTo(-12 * s, 12); ctx.lineTo(12 * s, -12); } ctx.stroke(); } ctx.strokeStyle = "#ffd740"; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(-8, 2); ctx.lineTo(-2, 8); ctx.moveTo(8, 2); ctx.lineTo(2, 8); ctx.stroke(); }
  else { ctx.scale(0.36, 0.36); ward(ctx, 0, 0, 1, 1, 0); } ctx.restore();
}
const PILE2 = { plaques: ["chevalier", "_armure", 1.06], puissance: ["orc", "_force", ROAR + 0.1] };
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.a_decor, 0, 0);
  const here = Object.keys(FOES), M = {}; for (const n of here) M[n] = move(n, key, u);
  for (const n of here) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], [x, y] = f.feet; ctx.globalAlpha = 1 - Math.min(1, m.k * 3); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(x - f.ax + m.x), Math.round(y - f.gy + (m.k ? m.y : 0))); ctx.globalAlpha = 1;
  }
  if (!today && at && u > 0 && A[key]) A[key](ctx, u, t);
  let over = null;
  for (const n of here) {
    const f = FOES[n], me = at && at.who === n, [x, y] = f.feet;
    if (today) { const dash = me && !at.self && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], Math.round(x - f.ax), Math.round(y - f.gy + dash)); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    actor(ctx, n, key, t, u, M[n], 1, "all");
    if (!(me && u > 0 && u < at.home)) around(ctx, n, t);
  }
  if (!today && at && u > 0 && GOAL[key]) { const [x, y] = FOES[at.who].feet; dust(ctx, x, y, u - at.go, 12, 60); dust(ctx, x, y, u - at.home, 12, 60); }
  const p2 = PILE2[key.replace("auj_", "")];
  for (const n of here) { const f = FOES[n], [x, y] = f.feet, two = p2 && p2[0] === n && u > (today ? 0.2 : p2[2]) && u < at.cycle - A0 - 0.1; ctx.drawImage(IMG["sprites/" + n + "_pile" + (two ? p2[1] : "")], Math.round(x + f.pile[0]), Math.round(y + f.pile[1])); }
  if (over) { // celui qui bondit : le corps derriere le heros, l'arme devant
    if (u < at.land) for (let i = key === "estoc" ? 5 : 3; i > 0; i--) actor(ctx, over, key, t, u, move(over, key, Math.max(at.go, u - 0.02 * i)), 0.22, "body", key === "estoc");
    actor(ctx, over, key, t, u, M[over], 1, "body");
  }
  hero(ctx, key, u);
  if (over) actor(ctx, over, key, t, u, M[over], 1, "limbs");
  if (!today && at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.a_ui, 0, 0);
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, 1100, 690, "#f87171", 38);
  if (at && at.self) { const f = FOES[at.who], [x, y] = f.feet, top = y + f.pile[1] + 10; if (today) badge(ctx, x, top, u, at.self); if (at.self !== "force") floating(ctx, t, A0 + (today ? 0.2 : 1.06), at.self, x, top + 20, "#40c4ff", 34); }
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
