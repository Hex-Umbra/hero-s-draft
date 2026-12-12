/* Le moteur de la maquette des cinq autres ennemis du tier 1 (P-56, 2026-12-11) : Rat, Gobelin, Kobold eclaireur,
   Araignee venimeuse, Corbeau charognard. Tout est fait par le moteur, a partir des sprites livres : une partie du
   sprite (queue, oreille, aile, crochet) est deplacee de quelques pixels par un champ, et deux pieces sont decoupees
   au montage : l'avant-bras et le sabre du Gobelin, la lance du Kobold.
   Scenes : "vide" (aujourd'hui), "repos", une attaque par ennemi, "esquive" (le Kobold), et "auj_..." (aujourd'hui). */
window.EnnemisRenduB255 = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* [ax, gy] : le pied, en pixels du sprite ; [pad] : la marge autour du sprite, pour ce qui en deborde. */
const FOES = {
  rat: { x: 229, y: 574, w: 97, h: 136, ax: 57, gy: 123, pad: 24, pile: [189, 431], eyes: [[48, 88], [65, 88]], eye: [3, 4], skin: [57, 82], seed: 0 },
  araignee: { x: 464, y: 401, w: 187, h: 187, ax: 93, gy: 178, pad: 16, pile: [469, 258], seed: 1.7 },
  kobold: { x: 847, y: 256, w: 227, h: 286, ax: 108, gy: 272, pad: 24, pile: [872, 113], seed: 3.1 },
  corbeau: { x: 1265, y: 392, w: 196, h: 196, ax: 97, gy: 184, pad: 40, pile: [1271, 249], seed: 4.6 },
  gobelin: { x: 1574, y: 514, w: 138, h: 196, ax: 70, gy: 181, pad: 16, pile: [1555, 371], eyes: [[56, 42], [83, 42]], eye: [6, 5], skin: [70, 24], seed: 6 },
};
const FPS = 12, A0 = 0.8;
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const VENOM = ["#0f3d2a", "#1f7a45", "#3fc46b", "#8ff09a", "#e2ffd8"];
const GOLD = ["#6b4310", "#c98a1c", "#ffd54f", "#fff3b8"];
const BLOOD = ["#5c0d18", "#b3202c", "#ff5a50", "#ffc0a8"];
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [hold] : il repart ; [home] : il est revenu. */
const ATTACKS = {
  rat: { who: "rat", go: 0.3, land: 0.54, hit: 0.54, hold: 0.62, home: 1.0, quake: 4, value: "-4", cycle: 3 },
  araignee: { who: "araignee", go: 0.34, land: 0.58, hit: 0.64, hold: 0.86, home: 1.26, quake: 4, value: "-2", cycle: 3.4 },
  kobold: { who: "kobold", go: 0.44, land: 0.54, hit: 0.54, hold: 0.66, home: 1.06, quake: 6, value: "-5", cycle: 3 },
  corbeau: { who: "corbeau", go: 0.38, land: 0.56, hit: 0.56, hold: 0.66, home: 1.2, quake: 5, value: "-5", cycle: 3.4 },
  gobelin: { who: "gobelin", go: 0.34, land: 0.58, hit: 0.7, hold: 0.86, home: 1.22, quake: 6, value: "-6", cycle: 3.4 },
  esquive: { who: "kobold", dodge: 1, go: 0, land: 0.1, hit: 99, hold: 0.42, home: 1.15, quake: 0, cycle: 2.8 },
};
/* "auj_<attaque>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k in FOES) ATTACKS["auj_" + k] = { who: k, hit: 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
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
const FIELDS = {
  rat: {
    tailA: (x, y) => { if (y > 41) return; const f = Math.min(1.2, (41 - y) / 41) ** 1.3, w = f * Math.cos(y * 0.085); return [0.45 * w, -0.9 * w]; },
    tailB: (x, y) => { if (y > 41) return; const f = Math.min(1.2, (41 - y) / 41) ** 1.3, w = f * Math.sin(y * 0.085); return [0.45 * w, -0.9 * w]; },
    nose: (x, y) => [0, bell(x, y, 58, 103, 8, 7)],
    ears: (x, y) => { const w = bell(x, y, 42, 72, 7, 8) - bell(x, y, 71, 72, 7, 8); return [w, -Math.abs(w) * 0.4]; },
    breath: (x, y) => [(x - 57) / 30 * bell(x, y, 57, 80, 45, 26), 0],
  },
  araignee: {
    bob: (x, y) => [0, bell(x, y, 96, 80, 46, 62)],
    belly: (x, y) => { const w = bell(x, y, 97, 34, 26, 34); return [(x - 97) * w, (y - 40) * w]; },
    legL: (x, y) => [0, bell(x, y, 42, 168, 16, 30)],
    legR: (x, y) => [0, bell(x, y, 146, 168, 16, 30)],
    sideL: (x, y) => [0, bell(x, y, 8, 125, 22, 34)],
    sideR: (x, y) => [0, bell(x, y, 180, 125, 22, 34)],
  },
  kobold: {
    wings: (x, y) => { if (y > 139) return; return x < 74 ? turn(x, y, 74, 112, ramp((74 - x) / 55)) : x > 120 ? turn(x, y, 120, 112, -ramp((x - 120) / 70)) : undefined; },
    fold: (x, y) => { if (y > 139) return; return x < 74 ? [(x - 74) * ramp((74 - x) / 50), 0] : x > 120 ? [(x - 120) * ramp((x - 120) / 60), 0] : undefined; },
    tail: (x, y) => x > 145 && y > 195 ? turn(x, y, 145, 235, ramp((x - 145) / 55)) : undefined,
    breath: (x, y) => [(x - 105) / 24 * bell(x, y, 105, 155, 28, 30), -0.5 * bell(x, y, 98, 100, 34, 34)],
  },
  corbeau: {
    wings: (x, y) => { if (y > 140) return; return x < 82 ? turn(x, y, 80, 100, ramp((82 - x) / 36)) : x > 112 ? turn(x, y, 114, 100, -ramp((x - 112) / 36)) : undefined; },
    fold: (x, y) => { if (y > 140) return; return x < 82 ? [(x - 82) * ramp((82 - x) / 30), 0] : x > 112 ? [(x - 112) * ramp((x - 112) / 30), 0] : undefined; },
    tail: (x, y) => y > 146 ? turn(x, y, 98, 140, ramp((y - 146) / 25)) : undefined,
    head: (x, y) => [0, bell(x, y, 97, 98, 20, 22)],
  },
  gobelin: {
    earL: (x, y) => x < 42 && y < 56 ? turn(x, y, 42, 40, ramp((42 - x) / 30)) : undefined,
    earR: (x, y) => x > 97 && y < 56 ? turn(x, y, 97, 40, -ramp((x - 97) / 30)) : undefined,
    head: (x, y) => [0, ramp((74 - y) / 14)],
    nose: (x, y) => [bell(x, y, 71, 74, 6, 14), 0],
    breath: (x, y) => [(x - 70) / 30 * bell(x, y, 70, 95, 40, 22), 0],
  },
};
const IMG = {}, CUT = {}, RIG = {};
const NAMES = ["t_decor", "t_heros", "t_ui", "sprites/corbeau_pile_soin"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function inside(poly, x, y) {
  let r = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const [a, b] = poly[i], [c, d] = poly[j]; if ((b > y) !== (d > y) && x < (c - a) * (y - b) / (d - b) + a) r = !r; }
  return r;
}
const bytes = (w, h) => new Uint8ClampedArray(w * h * 4);
function picture(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
const ARM = [[12, 106], [24, 106], [28, 92], [41, 92], [40.5, 112], [40, 126], [42, 140], [64, 184], [48, 184], [24, 148], [14, 128]];
const spearX = (y) => y < 50 ? 12 + (y - 4) * 0.15 : 19 + (y - 50) * 0.141;
function prepare() {
  for (const n in FOES) {
    const f = FOES[n], c = canvas(f.w, f.h, true), [w, h] = [f.w, f.h]; c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, at = (x, y) => 4 * (y * w + x), src = { open: d };
    if (f.eyes) { // les yeux fermes : la peau, et un trait
      const s = new Uint8ClampedArray(d), k = at(...f.skin);
      for (const [ex, ey] of f.eyes) for (let v = -f.eye[1]; v <= f.eye[1]; v++) for (let u = -f.eye[0]; u <= f.eye[0]; u++) {
        if ((u / (f.eye[0] + 0.5)) ** 2 + (v / (f.eye[1] + 0.5)) ** 2 > 1) continue;
        s.set(v === 1 ? [26, 22, 16, 255] : [d[k], d[k + 1], d[k + 2], 255], at(ex + u, ey + v));
      }
      src.shut = s;
    }
    if (n === "gobelin") { // l'avant-bras et le sabre ; la jambe qu'ils cachaient est prise a l'autre jambe
      const arm = bytes(w, h), rest = new Uint8ClampedArray(d);
      for (let y = 88; y < 186; y++) for (let x = 8; x < 68; x++) {
        const k = at(x, y); if (!d[k + 3] || !inside(ARM, x + 0.5, y + 0.5)) continue;
        arm.set(d.subarray(k, k + 4), k); const q = at(137 - x, y);
        if (x > 40 && d[q + 3] && y > 150) rest.set(d.subarray(q, q + 4), k); else rest[k + 3] = 0;
      }
      src.bare = rest; CUT.arm = picture(w, h, arm);
    }
    if (n === "araignee") { // les deux crochets
      const body = new Uint8ClampedArray(d), L = bytes(w, h), R = bytes(w, h);
      for (let y = 109; y < 137; y++) for (let x = 76; x < 112; x++) { const k = at(x, y); if (!d[k + 3] || (y < 113 && x > 86 && x < 99)) continue; (x < 94 ? L : R).set(d.subarray(k, k + 4), k); if (y > 111) body[k + 3] = 0; }
      src.open = body; CUT.fangL = picture(w, h, L); CUT.fangR = picture(w, h, R);
    }
    if (n === "kobold") { // la lance, remise droite ; l'aile et la main qu'elle couvrait sont refermees
      const body = new Uint8ClampedArray(d), hand = bytes(w, h), sp = bytes(25, 267), sp0 = bytes(w, h), isHand = (x, y) => y > 135 && y < 158 && x > 22 && x < 44;
      const mine = (x, y) => y < 52 ? x < 26 : Math.abs(x - spearX(y)) < (y > 254 ? 7 : y < 62 ? 6.5 : 4.8);
      for (let y = 2; y < h; y++) for (let x = 0; x < 62; x++) {
        const k = at(x, y); if (!d[k + 3]) continue;
        if (isHand(x, y)) { hand.set(d.subarray(k, k + 4), k); continue; }
        if (!mine(x, y)) continue;
        sp0.set(d.subarray(k, k + 4), k);
        const sx = Math.round(x - spearX(y) + 12), sy = y - 4;
        if (sx >= 0 && sx < 25 && sy >= 0 && sy < 267) sp.set(d.subarray(k, k + 4), 4 * (sy * 25 + sx));
        const L = Math.floor(spearX(y) - 8), R = Math.ceil(spearX(y) + 8), a = at(Math.max(0, L), y), b = at(R, y);
        if (L > 3 && y > 56 && y < 136 && d[a + 3] && d[b + 3]) { const q = at(x < spearX(y) ? Math.max(0, 2 * L - x + 7) : 2 * R - x - 7, y); body.set(d[q + 3] ? d.subarray(q, q + 4) : d.subarray(b, b + 4), k); } else body[k + 3] = 0;
      }
      for (let y = 131; y < 156; y++) for (let x = 0; x < 25; x++) { const k = 4 * (y * 25 + x), q = 4 * ((y - 30) * 25 + x); if (!sp[k + 3]) sp.set(sp.subarray(q, q + 4), k); }
      src.open = body; CUT.spear = picture(25, 267, sp); CUT.spear0 = picture(w, h, sp0); CUT.hand = picture(w, h, hand);
    }
    const P = f.pad, W = w + 2 * P, H = h + 2 * P, fields = {};
    for (const k in FIELDS[n]) { // [A] : le deplacement de chaque pixel ; [r0, r1] : les lignes ou il n'est pas nul
      const A = new Float32Array(W * H * 2); let r0 = H, r1 = 0;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = FIELDS[n][k](x - P, y - P); if (v && Math.abs(v[0]) + Math.abs(v[1]) > 0.015) { A[2 * (y * W + x)] = v[0]; A[2 * (y * W + x) + 1] = v[1]; r0 = Math.min(r0, y); r1 = Math.max(r1, y + 1); } }
      fields[k] = { A, r0, r1 };
    }
    const src32 = {}; for (const k in src) src32[k] = new Uint32Array(new Uint8ClampedArray(src[k]).buffer);
    RIG[n] = { P, W, H, fields, src: src32, kept: new Map(), D: new Float32Array(W * H * 2), im: canvas(W, H).createImageData(W, H) };
  }
  const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG.t_heros, -HERO.x, -HERO.y); CUT.hero = hc.canvas;
}
/* Le sprite de [n], ses parties deplacees de [amp] ; [look] : quelle version du sprite. Gardee tant qu'elle sert. */
function warped(n, amp, look) {
  const g = RIG[n], f = FOES[n], names = Object.keys(g.fields).filter((k) => Math.abs(amp[k] || 0) > 0.004), key = look + names.map((k) => k + amp[k].toFixed(3)).join();
  const old = g.kept.get(key); if (old) return old;
  let c;
  if (g.kept.size >= 24) { const k = g.kept.keys().next().value; c = g.kept.get(k).getContext("2d"); g.kept.delete(k); } else c = canvas(g.W, g.H);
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
   rot ; k : 0 a sa place, 1 sur le heros }. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const GOAL = {
  rat: { to: [915, 752], s: 1.35, arc: 150 },
  araignee: { to: [951, 764], s: 1.3, arc: 160 },
  corbeau: { to: [957, 752], s: 1.3, arc: 0 },
  gobelin: { to: [1092, 866], s: 1.2, arc: 170 },
};
const easeInOut = (u) => u * u * (3 - 2 * u);
const spring = (x, a) => 1 + a * Math.exp(-6 * x) * Math.cos(22 * x);
const wide = (q) => q < 1 ? 1 + (1 - q) * 0.6 : 1 / Math.sqrt(q);
function move(n, key, u) {
  const at = ATTACKS[key], m = { x: 0, y: 0, s: 1, q: 1, rot: 0, k: 0 };
  if (!at || at.who !== n || key.startsWith("auj_") || u < 0) return m;
  const j = seg(u, at.hold, at.home - at.hold);
  if (at.dodge) { // un coup d'aile en arriere, puis il revient lentement
    const k = u < at.hold ? easeOut(seg(u, 0, at.land)) : 1 - easeInOut(j);
    return { ...m, x: 74 * k, y: -46 * k - 10 * bump(u, at.land, 0.3) , s: 1 - 0.1 * k, rot: 0.1 * k, k: 0 };
  }
  if (n === "kobold") {
    const back = easeOut(seg(u, 0.1, 0.25)) * (1 - seg(u, at.go, 0.06)), go = easeIn(seg(u, at.go, at.land - at.go)) * (1 - easeInOut(j));
    return { ...m, x: (u > 0.2 && u < at.go ? Math.round(1.6 * Math.sin(u * 88)) : 0), y: -12 * back + 30 * go, s: 1 + 0.04 * go };
  }
  const g = GOAL[n], f = FOES[n], dx = g.to[0] - f.x - f.ax, dy = g.to[1] - f.y - f.gy, crow = n === "corbeau";
  const place = (k, arc) => { m.k = k; m.x = dx * k; m.y = dy * k - arc * 4 * k * (1 - k); m.s = lerp(1, g.s, k); };
  if (u < at.go) { // il se ramasse et tremble ; le Corbeau, lui, prend de la hauteur
    const e = easeOut(seg(u, 0, 0.2)), shiver = u > 0.14 ? Math.round(1.7 * Math.sin(u * 92)) : 0;
    m.x = shiver; if (crow) m.y = -44 * e; else m.q = lerp(1, n === "araignee" ? 0.84 : 0.8, e);
  } else if (u < at.land) {
    const v = seg(u, at.go, at.land - at.go), k = crow ? easeIn(v) : v;
    place(k, g.arc); if (crow) m.y -= 44 * (1 - k); m.q = crow ? 1 : 1 + 0.16 * Math.sin(Math.PI * v); m.rot = n === "rat" ? 0.3 * (1 - v) : n === "gobelin" ? -0.2 * Math.sin(Math.PI * v) : 0;
  } else if (u < at.hold) {
    place(1, 0); m.q = spring(u - at.land, -0.16); if (crow) m.y += 10 * Math.exp(-14 * (u - at.land));
  } else if (u < at.home) { place(1 - easeInOut(j), crow ? 40 : g.arc * 0.55); m.rot = n === "rat" ? -0.2 * Math.sin(Math.PI * j) : 0; }
  else m.q = crow ? 1 : spring(u - at.home, -0.15);
  return m;
}

/* ---- Les parties qui bougent : au repos, puis pendant l'action. ---- */
const twitch = (T, every, off) => { const x = (T + off) % every; return x < 0.5 ? Math.sin(x / 0.5 * Math.PI * 3) * (1 - x / 0.5) : 0; };
function parts(n, key, t, u, m) {
  t = Math.floor(t * FPS) / FPS; u = u < 0 ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = Math.floor(t * FPS) / FPS + 20 + f.seed, at = ATTACKS[key], me = at && at.who === n && u >= 0 && !key.startsWith("auj_");
  const prep = me && !at.dodge ? easeOut(seg(u, 0, 0.2)) * (u < at.go ? 1 : 0) : 0, fly = me && !at.dodge && u >= at.go && u < at.land, on = me && !at.dodge && u >= at.land && u < at.hold;
  if (n === "rat") { const a = prep || fly ? 9 : 5, w = prep || fly ? 14 : 3; return { tailA: a * Math.sin(T * w), tailB: a * Math.cos(T * w), nose: T % 2.3 < 1 ? 1.4 * Math.sign(Math.sin(T * 25)) : 0, ears: 2.5 * twitch(T, 2.9, 0), breath: 1.3 * Math.sin(T * 3.4) }; }
  if (n === "araignee") {
    const bite = me ? (u < at.land ? 0.32 * Math.max(prep, fly ? 1.4 : 0) : u < at.hold ? lerp(0.5, -0.28, easeIn(seg(u, at.land, at.hit - at.land))) : -0.28 * (1 - seg(u, at.hold, 0.2))) : 0;
    return { bob: 3 * Math.sin(T * 2) + 8 * prep, fangs: 0.13 * Math.sin(T * 3.4) + bite, belly: 0.05 * Math.sin(T * 2 + 1), legL: -12 * Math.max(0, Math.sin(T * 1.5)) ** 8, legR: -12 * Math.max(0, Math.sin(T * 1.5 + 2)) ** 8, sideL: -9 * Math.max(0, Math.sin(T * 1.5 + 4)) ** 8, sideR: -9 * Math.max(0, Math.sin(T * 1.5 + 1)) ** 8 };
  }
  if (n === "kobold") {
    let w = 0.08 * Math.sin(T * 2.4), o = 0.05 * Math.sin(T * 2.4 + 1);
    if (me && at.dodge) { w = u < at.hold ? 0.3 - 0.55 * seg(u, 0, 0.16) : 0.12 * Math.sin(u * 14); o = 0.12; }
    else if (me) w += 0.26 * prep + (u >= at.go ? -0.24 * (1 - seg(u, at.hold, 0.3)) : 0);
    return { wings: w, fold: o, tail: (prep ? 0.12 : 0.18) * Math.sin(T * (prep ? 9 : 1.8)), breath: 1.3 * Math.sin(T * 2.1) };
  }
  if (n === "corbeau") {
    const away = me && u >= at.hold, w = fly ? 0.2 : on ? 0.3 : me && u < at.go ? 0.28 * prep : (away && u < at.home ? 0.3 : 0.17) * Math.sin(T * (away && u < at.home ? 16 : 6));
    return { wings: w, fold: fly ? -0.42 : on ? -0.2 : 0.03 * Math.sin(T * 6 + 1), tail: 0.08 * Math.sin(T * 3), head: 1.2 * Math.sin(T * 2.6) };
  }
  return { earL: 0.24 * twitch(T, 2.6, 0), earR: -0.24 * twitch(T, 3.3, 1), head: 1.4 * Math.sin(T * 2.2), nose: 2 * Math.sin(T * 2.5), breath: 1.6 * Math.sin(T * 2.2) };
}
/* L'angle de l'avant-bras du Gobelin : 0 au repos, leve, puis abattu. */
function armOf(u) {
  const at = ATTACKS.gobelin; if (u < 0 || u > at.home) return 0;
  if (u < at.land + 0.04) return 2.3 * easeOut(seg(u, 0.04, 0.2));
  if (u < at.hold) return lerp(2.3, -0.55, easeIn(seg(u, at.land + 0.04, at.hit - at.land - 0.02)));
  return -0.55 * (1 - seg(u, at.hold, at.home - at.hold));
}
/* Un ennemi, a sa place ou en plein bond. */
function actor(ctx, n, key, t, u, m, alpha) {
  const f = FOES[n], g = RIG[n], at = ATTACKS[key], me = at && at.who === n && !key.startsWith("auj_"), b = (t + f.seed * 0.9) % 3.1, arm = n === "gobelin" && me ? armOf(u) : 0;
  const hover = n === "corbeau" && m.k < 0.02 ? Math.round(4 * Math.sin(t * 6 + 0.8)) : 0;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(f.x + f.ax + m.x), Math.round(f.y + f.gy + m.y + hover)); if (m.rot) ctx.rotate(m.rot); if (m.s !== 1 || m.q !== 1) ctx.scale(m.s * wide(m.q), m.s * m.q);
  ctx.drawImage(warped(n, parts(n, key, t, u, m), arm ? "bare" : f.eyes && b > 2.95 ? "shut" : "open"), -f.ax - g.P, -f.gy - g.P);
  if (arm) { ctx.save(); ctx.translate(36 - f.ax, 93 - f.gy); ctx.rotate(arm); ctx.drawImage(CUT.arm, -36, -93); ctx.restore(); }
  if (n === "araignee") { // ses crochets pivotent, l'un vers l'autre ou vers le dehors
    const p = parts(n, key, t, u, m); for (const [im, px, d] of [[CUT.fangL, 82, 1], [CUT.fangR, 104, -1]]) { ctx.save(); ctx.translate(px - f.ax, 108 + Math.round(p.bob * 0.75) - f.gy); ctx.rotate(d * p.fangs); ctx.drawImage(im, -px, -108); ctx.restore(); }
  }
  if (n === "kobold" && !(me && !at.dodge && u > 0.02 && u < at.home)) { ctx.drawImage(CUT.spear0, -f.ax, -f.gy); ctx.drawImage(CUT.hand, -f.ax, -f.gy); }
  ctx.restore();
}
/* La lance du Kobold, en perspective : la pointe bascule vers le heros, recule, puis file tout droit. */
const SPEAR_TO = [952, 700];
function spear(ctx, u, m, alpha) {
  const f = FOES.kobold, at = ATTACKS.kobold, hx = f.x + f.ax + m.x + (33 - f.ax) * m.s, hy = f.y + f.gy + m.y + (147 - f.gy) * m.s;
  const L = Math.hypot(SPEAR_TO[0] - hx, SPEAR_TO[1] - hy), D = [(SPEAR_TO[0] - hx) / L, (SPEAR_TO[1] - hy) / L];
  const aim = easeInOut(seg(u, 0.02, 0.2)) * (1 - easeInOut(seg(u, at.hold + 0.2, 0.18))), pull = seg(u, 0.22, 0.16) * (u < at.go ? 1 : 0), go = easeIn(seg(u, at.go, at.hit - at.go)) * (1 - easeOut(seg(u, at.hold, 0.2)));
  const a = lerp(100 - 22 * pull, L, go), b = lerp(-84 - 22 * pull, -24, go), tip = [lerp(-21, D[0] * a, aim), lerp(-143, D[1] * a, aim)], butt = [lerp(17, D[0] * b, aim), lerp(123, D[1] * b, aim)];
  const len = Math.hypot(butt[0] - tip[0], butt[1] - tip[1]), w0 = lerp(1, lerp(1.35, 2.3, go), aim), w1 = lerp(1, 1.1, aim); if (len < 4) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.imageSmoothingEnabled = false; ctx.translate(hx + tip[0], hy + tip[1]); ctx.rotate(Math.atan2(butt[1] - tip[1], butt[0] - tip[0]) - Math.PI / 2);
  for (let i = 0; i < len; i++) { const v = i / len, W = Math.round(25 * lerp(w0, w1, v)); ctx.drawImage(CUT.spear, 0, Math.min(266, Math.floor(v * 267)), 25, 1, -Math.round(W * 12 / 25), i, W, 1.4); }
  ctx.restore();
  if (alpha < 1) return;
  ctx.save(); ctx.translate(Math.round(f.x + f.ax + m.x), Math.round(f.y + f.gy + m.y)); ctx.scale(m.s, m.s); ctx.imageSmoothingEnabled = false; ctx.drawImage(CUT.hand, -f.ax, -f.gy); ctx.restore();
  const gl = bump(u, 0.24, 0.18); // la pointe brille juste avant de partir
  if (gl > 0.05) twinkle(ctx, hx + tip[0], hy + tip[1], 20 * gl, "#ffffff");
}
function twinkle(ctx, x, y, r, c) { r = Math.round(r); x = Math.round(x); y = Math.round(y); ctx.fillStyle = c; ctx.fillRect(x - r, y - 1, 2 * r + 1, 2); ctx.fillRect(x - 1, y - r, 2, 2 * r + 1); }

/* ---- Au repos, ce qui vit autour d'eux. ---- */
function feather(ctx, x, y, a, alpha, z) { ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(Math.round(x), Math.round(y)); ctx.rotate(a); ctx.fillStyle = "#0d1113"; ctx.fillRect(-7 * z, -3 * z, 14 * z, 6 * z); ctx.fillStyle = "#2c373b"; ctx.fillRect(-6 * z, -2 * z, 13 * z, 4 * z); ctx.fillStyle = "#4d5c61"; ctx.fillRect(-9 * z, -0.5 * z, 16 * z, z); ctx.restore(); }
function around(ctx, n, t) {
  const f = FOES[n];
  if (n === "araignee") for (let i = 0; i < 2; i++) { // une goutte de venin perle, tombe et s'ecrase
    const q = ((t + 9 + i * 1.3) % 2.6) / 2.6, x = f.x + (i ? 101 : 85), y = f.y + 136;
    if (q < 0.45) disc(ctx, x, y + 2 * q, 1 + 4 * q, VENOM[2], 1);
    else if (q < 0.62) { const v = (q - 0.45) / 0.17; ctx.fillStyle = VENOM[2]; ctx.fillRect(x - 2, y + 44 * v * v, 4, 6); ctx.fillStyle = VENOM[4]; ctx.fillRect(x - 1, y + 44 * v * v, 1, 2); }
    else if (q < 0.95) { const v = (q - 0.62) / 0.33; ctx.globalAlpha = 1 - v; ctx.fillStyle = VENOM[2]; ctx.fillRect(x - 5 - 3 * v, y + 47, 10 + 6 * v, 2); ctx.fillRect(x - 8 - 4 * v, y + 42 - 4 * v, 2, 2); ctx.fillRect(x + 6 + 4 * v, y + 42 - 4 * v, 2, 2); ctx.globalAlpha = 1; }
  }
  if (n === "corbeau") { const a = (t + 9) / 3.6, m = Math.floor(a), q = a - m; if (q < 0.7) { const v = q / 0.7; feather(ctx, f.x + 40 + 110 * hash(m, 3) + 16 * Math.sin(v * 9), f.y + 110 + 80 * v, 0.6 * Math.sin(v * 9 + 1), Math.min(1, 3 * (1 - v)), 0.8); } }
  if (n === "kobold") { const p = 0.5 + 0.5 * Math.sin(t * 2.1); add(ctx, () => { glow(ctx, f.x + 90, f.y + 101, 22, "255,60,30", 0.12 + 0.2 * p); glow(ctx, f.x + 67, f.y + 102, 14, "255,60,30", 0.08 + 0.14 * p); }); }
}
/* L'eclat qui court sur le sabre, de la garde a la pointe. */
function gleam(ctx, t) { const f = FOES.gobelin, q = ((t + 1) % 2.8) / 0.5; if (q < 1) { const x = f.x + lerp(33, 58, q), y = f.y + lerp(142, 179, q); add(ctx, () => glow(ctx, x, y, 16, "255,255,255", 0.5)); twinkle(ctx, x, y, 7 * Math.sin(Math.PI * q), "#ffffff"); } }

/* ---- Le coup, devant le heros. ---- */
const B = {};
function star(ctx, x, y, R, h, c) { // l'etoile du choc
  const q = seg(h, 0.03, 0.1); if (h <= 0 || q >= 1) return;
  ctx.save(); ctx.globalAlpha = 0.9 * (1 - q); ctx.fillStyle = c || "#fff8e0";
  for (let i = 0; i < 10; i++) { const an = i / 10 * 6.283 + 0.3, L = (i % 2 ? 0.55 : 1) * R * easeOut(seg(h, 0, 0.08)); ctx.beginPath(); ctx.moveTo(x + Math.cos(an) * L, y + Math.sin(an) * L); ctx.lineTo(x + Math.cos(an + 1.5) * R * 0.1, y + Math.sin(an + 1.5) * R * 0.1); ctx.lineTo(x + Math.cos(an - 1.5) * R * 0.1, y + Math.sin(an - 1.5) * R * 0.1); ctx.fill(); }
  ctx.restore();
}
function dust(ctx, x, y, h, n) { // la poussiere d'un depart ou d'une chute
  for (let i = 0; i < n; i++) { const q = h / (0.35 + 0.25 * hash(i, 4)); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 0.45 * (1 - q); disc(ctx, x + (i % 2 ? 1 : -1) * (8 + 46 * easeOut(q) * hash(i, 5)), y - 14 * q * hash(i, 6), 5 + 8 * q, "#a79e86", 3); }
  ctx.globalAlpha = 1;
}
/* Le Rat : deux rangees de dents claquent sur le heros. */
function jaw(ctx, x, y, dir) { // [dir] 1 : celle du haut, les pointes en bas ; les bords reviennent vers le milieu
  const arc = (dx) => y + dir * 30 * (dx / 80) ** 2;
  const tooth = (dx, w, L) => {
    const cx = x + dx, cy = arc(dx), poly = (g, c) => { ctx.fillStyle = c; ctx.beginPath(); ctx.moveTo(cx - w / 2 - g, cy - dir * g); ctx.lineTo(cx + w / 2 + g, cy - dir * g); ctx.lineTo(cx + w * 0.14, cy + dir * (L + 1.6 * g)); ctx.lineTo(cx - w * 0.14, cy + dir * (L + 1.6 * g)); ctx.fill(); };
    poly(3, "#241310"); poly(0, "#efe3bf"); ctx.fillStyle = "#fffdf2"; ctx.fillRect(cx - w * 0.3, cy, w * 0.22, dir * L * 0.5);
  };
  for (const [dx, w, L] of [[-66, 18, 16], [-45, 21, 22], [45, 21, 22], [66, 18, 16], [-15, 28, 54], [15, 28, 54]]) tooth(dx, w, L);
  const line = (c, lw) => { ctx.strokeStyle = c; ctx.lineWidth = lw; ctx.lineCap = "round"; ctx.beginPath(); ctx.moveTo(x - 80, y + dir * 24); ctx.quadraticCurveTo(x, y - dir * 30, x + 80, y + dir * 24); ctx.stroke(); };
  line("#241310", 14); line("#7c2733", 8);
}
B.rat = (ctx, u, t) => {
  const at = ATTACKS.rat, h = u - at.hit, x = 930, y = 706;
  if (u > at.hit - 0.14 && h < 0.3) {
    const c = easeIn(seg(u, at.hit - 0.1, 0.1)), gap = lerp(104, 34, c) + 10 * easeOut(seg(h, 0.08, 0.2));
    ctx.save(); ctx.globalAlpha = seg(u, at.hit - 0.14, 0.06) * (1 - seg(h, 0.1, 0.2)); jaw(ctx, x, y - gap, 1); jaw(ctx, x, y + gap, -1); ctx.restore();
  }
  if (h > 0) { star(ctx, x, y, 110, h); ring(ctx, x, y, 20 + 90 * easeOut(seg(h, 0, 0.25)), 0.8, 5, "#fff3d8", 1 - seg(h, 0.05, 0.2)); sparks(ctx, t, A0 + at.hit, x, y, { n: 30, life: 0.55, speed: 420, g: 900, arc: [170, 370], tones: PALE, seed: 4, size: 3, wide: 110 }); }
};
/* L'Araignee : ses crochets se referment, le venin coule. */
B.araignee = (ctx, u, t) => {
  const at = ATTACKS.araignee, h = u - at.hit, x = 953, y = 708; if (h <= 0) return;
  const fade = 1 - seg(h, 1.2, 0.5);
  add(ctx, () => glow(ctx, x, y, 170, "70,230,120", 0.45 * (1 - seg(h, 0, 0.45))));
  if (u > at.hold) { // les deux piqures, et leurs coulures
    ctx.save(); ctx.globalAlpha = fade;
    for (const [o, c] of [[2, VENOM[0]], [0, VENOM[2]]]) {
      for (const [dx, L, s, w] of [[-12, 84, 1, 4], [13, 116, 0.8, 5], [-19, 36, 1.3, 3], [20, 50, 1.2, 3]]) { const X = x + dx, len = L * easeOut(seg(h, 0.22, 1.0 * s)); ctx.fillStyle = c; ctx.fillRect(X - w / 2 - o, y, w + 2 * o, len); disc(ctx, X, y + len, w * 0.9 + o, c, 1); }
      for (const dx of [-13, 13]) disc(ctx, x + dx, y, 7 + o, c, 1);
    }
    ctx.fillStyle = VENOM[4]; for (const dx of [-15, 11]) ctx.fillRect(x + dx, y - 4, 3, 3);
    ctx.restore();
  }
  for (let i = 0; i < 9; i++) { // des bulles de poison montent
    const q = (h - 0.25 - 0.1 * i) / 0.7; if (q <= 0 || q >= 1) continue;
    ctx.globalAlpha = 1 - q; const X = HX + (hash(i, 3) - 0.5) * 120 + 8 * Math.sin(q * 8 + i), Y = HY + 60 - 130 * q - 60 * hash(i, 4), r = 5 + 5 * hash(i, 5); disc(ctx, X, Y, r, VENOM[1], 1); disc(ctx, X, Y, r - 2, VENOM[2], 1); ctx.fillStyle = VENOM[4]; ctx.fillRect(X - 3, Y - 3, 2, 2);
  }
  ctx.globalAlpha = 1;
  star(ctx, x, y, 100, h, "#d8ffdc");
  sparks(ctx, t, A0 + at.hit, x, y, { n: 34, life: 0.7, speed: 380, g: 900, arc: [170, 370], tones: [VENOM[4], VENOM[3], VENOM[2]], seed: 6, size: 4, wide: 50 });
};
/* Le Corbeau : le bec frappe, les plumes volent, puis le sang vole lui revient. */
function lifeway(t, u) { // ou est le Corbeau, pour que les gouttes le suivent
  const f = FOES.corbeau, m = move("corbeau", "corbeau", u); return [f.x + f.ax + m.x, f.y + f.gy + m.y - 80 * m.s];
}
B.corbeau = (ctx, u, t) => {
  const at = ATTACKS.corbeau, h = u - at.hit, x = 956, y = 668; if (h <= 0) return;
  star(ctx, x, y, 120, h, "#ffe9df"); ring(ctx, x, y, 20 + 100 * easeOut(seg(h, 0, 0.25)), 0.8, 5, "#ffd9cc", 1 - seg(h, 0.05, 0.2));
  sparks(ctx, t, A0 + at.hit, x, y, { n: 26, life: 0.6, speed: 380, g: 900, arc: [170, 370], tones: [BLOOD[3], BLOOD[2], BLOOD[1]], seed: 2, size: 3, wide: 40 });
  for (let i = 0; i < 11; i++) { const q = h / (0.8 + 0.5 * hash(i, 1)); if (q >= 1) continue; const a = hash(i, 2) * 6.28, v = 60 + 110 * hash(i, 3); feather(ctx, x + Math.cos(a) * v * easeOut(Math.min(1, q * 2)) + 10 * Math.sin(q * 9 + i), y + Math.sin(a) * v * 0.7 * easeOut(Math.min(1, q * 2)) + 110 * q * q, a + q * 4, 1 - q * q, 0.9); }
  for (let i = 0; i < 16; i++) { // ce qu'il a bu
    const v = seg(h, 0.12 + 0.028 * i, 0.5); if (v <= 0 || v >= 1) continue;
    const to = lifeway(t, u), from = [HX + (hash(i, 5) - 0.5) * 90, HY - 30 + (hash(i, 6) - 0.5) * 130], k = easeIn(v), mid = [lerp(from[0], to[0], 0.5) + (hash(i, 7) - 0.5) * 90, lerp(from[1], to[1], 0.5) - 60 - 80 * hash(i, 8)], p = (k2) => [(1 - k2) ** 2 * from[0] + 2 * k2 * (1 - k2) * mid[0] + k2 * k2 * to[0], (1 - k2) ** 2 * from[1] + 2 * k2 * (1 - k2) * mid[1] + k2 * k2 * to[1]], r = 4 + 4 * hash(i, 9);
    for (let j = 3; j >= 0; j--) { const [X, Y] = p(Math.max(0, k - 0.04 * j)); disc(ctx, X, Y, r * (1 - 0.2 * j), j ? BLOOD[1] : BLOOD[2], 2); }
  }
  const got = seg(h, 0.45, 0.2) * (1 - seg(h, 0.95, 0.4)), c = lifeway(t, u);
  if (got > 0) add(ctx, () => glow(ctx, c[0], c[1], 100, "255,60,70", 0.55 * got));
};
/* Le Gobelin : le sabre tranche, et l'or du heros saute dans sa poche. */
function coin(ctx, x, y, r, spin) {
  const w = Math.max(2, Math.abs(Math.cos(spin)) * r); ctx.save(); ctx.translate(Math.round(x), Math.round(y));
  for (const [g, c] of [[2, GOLD[0]], [0, GOLD[1]]]) { ctx.fillStyle = c; ctx.beginPath(); ctx.ellipse(0, 0, w + g, r + g, 0, 0, 6.29); ctx.fill(); }
  ctx.fillStyle = GOLD[2]; ctx.beginPath(); ctx.ellipse(-0.5, -0.5, w * 0.78, r * 0.78, 0, 0, 6.29); ctx.fill(); ctx.fillStyle = GOLD[3]; ctx.fillRect(-w * 0.4, -r * 0.55, Math.max(1, w * 0.35), r * 0.7); ctx.restore();
}
B.gobelin = (ctx, u, t) => {
  const at = ATTACKS.gobelin, h = u - at.hit, x = 965, y = 715;
  const q = seg(u, at.hit - 0.07, 0.09), f = 1 - seg(h, 0.06, 0.16);
  if (q > 0 && f > 0) { // le trait du sabre, de l'epaule droite a la hanche gauche
    const P = (v) => [lerp(1046, 866, v), lerp(614, 816, v) + 34 * Math.sin(Math.PI * v)], Q = (v) => [lerp(1046, 866, v) - 12 * Math.sin(Math.PI * v), lerp(614, 816, v) + 12 * Math.sin(Math.PI * v)];
    ctx.save(); ctx.globalAlpha = f;
    for (const [c, w] of [["#b9d2d6", 1], ["#ffffff", 0.55]]) { ctx.fillStyle = c; ctx.beginPath(); for (let i = 0; i <= 14; i++) { const v = q * i / 14, [a, b] = P(v); i ? ctx.lineTo(a, b) : ctx.moveTo(a, b); } for (let i = 14; i >= 0; i--) { const v = q * i / 14, [a, b] = P(v), [a2, b2] = Q(v); ctx.lineTo(lerp(a, a2, w), lerp(b, b2, w)); } ctx.fill(); }
    ctx.restore();
  }
  if (h <= 0) return;
  star(ctx, x, y, 110, h); sparks(ctx, t, A0 + at.hit, x, y, { n: 34, life: 0.6, speed: 460, g: 900, arc: [150, 390], tones: PALE, seed: 9, size: 3, wide: 70 });
  const fo = FOES.gobelin, home = [fo.x + 70, fo.y + 118];
  for (let i = 0; i < 5; i++) { // cinq pieces : elles sautent, puis filent vers lui
    const s = h - 0.04 * i; if (s <= 0 || s > 1.05) continue;
    const up = [HX + 66 + 34 * i + 14 * hash(i, 2), 624 - 46 * hash(i, 3)], a = easeOut(seg(s, 0, 0.32)), b = easeIn(seg(s, 0.36, 0.5)), p0 = [x, y], X = lerp(lerp(p0[0], up[0], a), home[0], b), Y = lerp(lerp(p0[1], up[1], a), home[1], b) - 50 * Math.sin(Math.PI * b);
    if (s > 0.86) { const k = (s - 0.86) / 0.19; ctx.globalAlpha = 1 - k; twinkle(ctx, home[0] + 16 * (i - 2), home[1] - 8, 12 * (1 - k), GOLD[3]); ctx.globalAlpha = 1; } else coin(ctx, X, Y, 11, t * 14 + i);
  }
  const got = bump(h, 0.85, 0.4); if (got > 0) add(ctx, () => glow(ctx, home[0], home[1], 60, "255,213,79", 0.5 * got));
};
/* Le Kobold : la lance frappe de la pointe. */
B.kobold = (ctx, u, t) => {
  const at = ATTACKS.kobold, h = u - at.hit, [x, y] = SPEAR_TO;
  if (u < 0 || u >= at.home) return;
  for (let i = 3; i > 0; i--) if (u > at.go && h < 0.04) spear(ctx, u - 0.016 * i, move("kobold", "kobold", u), 0.18);
  spear(ctx, u, move("kobold", "kobold", u), 1);
  if (h > 0) { star(ctx, x, y, 130, h); ring(ctx, x, y, 20 + 110 * easeOut(seg(h, 0, 0.25)), 0.8, 5, "#f3ecd2", 1 - seg(h, 0.05, 0.2)); sparks(ctx, t, A0 + at.hit, x, y, { n: 36, life: 0.6, speed: 480, g: 900, arc: [150, 390], tones: PALE, seed: 7, size: 4, wide: 30 }); }
};
/* L'esquive : le coup du heros passe dans le vide. */
B.esquive = (ctx, u) => {
  const f = FOES.kobold, q = seg(u, -0.02, 0.2); if (q <= 0 || q >= 1) return;
  const L = 130 * easeOut(Math.min(1, q * 2)), w = 14 * (1 - q);
  ctx.save(); ctx.globalCompositeOperation = "lighter"; ctx.translate(f.x + f.ax - 10, f.y + 160); ctx.rotate(-0.7); ctx.fillStyle = "rgba(255,255,255," + (1 - q) + ")"; ctx.beginPath(); ctx.moveTo(-L, 0); ctx.quadraticCurveTo(0, -w, L, 0); ctx.quadraticCurveTo(0, w, -L, 0); ctx.fill(); ctx.restore();
};

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { rat: "255,236,205", araignee: "90,225,120", kobold: "255,236,205", corbeau: "255,120,110", gobelin: "255,236,205" };
function hero(ctx, key, u) {
  const at = ATTACKS[key], h = at ? u - at.hit : -1, today = key.startsWith("auj_");
  const jolt = h > 0 ? Math.round((at.who === "kobold" ? 14 : 9) * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) {
    const slow = !today && at.who === "araignee";
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[at.who]) + "," + (slow ? 0.5 * (1 - seg(h, 0.4, 0.9)) : 0.55 * (1 - seg(h, 0.06, 0.35))) + ")"; HL.fillRect(130, 72, 240, HERO.h);
  }
  ctx.drawImage(HL.canvas, HERO.x, HERO.y + jolt);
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
  const M = {}; for (const n in FOES) M[n] = move(n, key, u);
  for (const n in FOES) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], land = n === "gobelin" ? Math.max(0, m.k * 4 - 3) : 0;
    ctx.globalAlpha = n === "kobold" ? 1 : Math.max(land, 1 - Math.min(1, m.k * 3)); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(f.x + m.x), Math.round(f.y + (at && at.dodge ? m.y : m.k ? (GOAL[n].to[1] - f.y - f.gy) * m.k : 0))); ctx.globalAlpha = 1;
  }
  let over = null;
  for (const n in FOES) {
    const f = FOES[n], me = at && at.who === n;
    if (today) { const dash = me && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], f.x, f.y + dash); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    if (me && at.dodge && u > 0) for (let i = 3; i > 0; i--) { const p = move(n, key, Math.max(0, u - 0.045 * i)), far = Math.hypot(p.x - M[n].x, p.y - M[n].y); if (far > 5 && u < 0.35) actor(ctx, n, key, t, u, p, 0.22); }
    actor(ctx, n, key, t, u, M[n], 1);
    if (!(me && u > 0 && u < at.home)) around(ctx, n, t);
    if (n === "gobelin" && !(me && u > 0 && u < at.home)) gleam(ctx, t);
  }
  if (!today && at && u > 0) { const f = FOES[at.who]; if (!at.dodge && at.who !== "kobold" && at.who !== "corbeau") { dust(ctx, f.x + f.ax, f.y + f.gy, u - at.go, 8); dust(ctx, f.x + f.ax, f.y + f.gy, u - at.home, 8); } if (at.dodge) dust(ctx, f.x + f.ax, f.y + f.gy, u, 10); }
  for (const n in FOES) ctx.drawImage(IMG["sprites/" + n + "_pile" + (key === "corbeau" && u > ATTACKS.corbeau.hit + 0.6 ? (n === "corbeau" ? "_soin" : "") : "")], FOES[n].pile[0], FOES[n].pile[1]);
  hero(ctx, key, u);
  if (over) { // celui qui bondit passe devant le heros
    if (u < at.land) for (let i = 3; i > 0; i--) { const p = move(over, key, Math.max(at.go, u - 0.022 * i)); actor(ctx, over, key, t, u, p, 0.16); }
    actor(ctx, over, key, t, u, M[over], 1);
  }
  if (at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.t_ui, 0, 0);
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, key === "gobelin" ? 830 : 1090, 690, "#f87171", 38);
  if (key === "gobelin") floating(ctx, t, A0 + at.hit + 0.1, "−5 or", 960, 560, "#ffd54f", 34);
  if (key === "corbeau") floating(ctx, t, A0 + at.hit + 0.6, "+3", 1455, 430, "#69f0ae", 34);
  if (key === "esquive") floating(ctx, t, A0 + 0.02, "Esquive !", 1110, 150, "#69f0ae", 34);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
