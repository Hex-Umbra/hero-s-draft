/* Le moteur de la maquette des quatre slimes (P-56, 2026-12-11). Tout est fait par le moteur, a partir des sprites
   livres : aucune planche d'images. Le corps est le sprite, dessine ligne par ligne : on l'ecrase, on l'etire, on le
   fait onduler, les pieds au sol. Ce qu'ils crachent, leurs eclats et leurs lueurs sont dessines par le code.
   Scenes : "vide" (aujourd'hui), "repos", une attaque par slime ("slime", "braise", "givre", "orage"), une riposte pour
   les trois elementaires ("rip_..."), et les attaques telles que le jeu les montre ("auj_..."). */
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
  rip_braise: { who: "braise", go: 0.12, hit: 0.4, quake: 3, rip: 1, cycle: 2.8 },
  rip_givre: { who: "givre", go: 0.12, hit: 0.4, quake: 3, rip: 1, cycle: 2.8 },
  rip_orage: { who: "orage", go: 0.12, hit: 0.34, quake: 3, rip: 1, cycle: 2.8 },
};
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
const NAMES = ["t_decor", "t_heros", "t_ui"];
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

/* ---- Le corps : une pose { sy (la hauteur), wob (l'ondulation), shut (les yeux fermes), white (l'eclat d'un coup) }. ---- */
const BODY = canvas(220, 260);
const wide = (sy) => sy < 1 ? 1 + (1 - sy) * 0.72 : 1 / Math.pow(sy, 0.62);      // le volume ne change pas
function gel(ctx, n, p, t) {
  const f = FOES[n], c = BODY, ox = 110, oy = 220, sx = wide(p.sy), flat = n !== "slime", splay = cl((1 - p.sy) / 0.2);
  c.globalCompositeOperation = "source-over"; c.globalAlpha = 1; c.clearRect(0, 0, 220, 260); c.imageSmoothingEnabled = false;
  const H = Math.round(f.gy * p.sy), img = p.shut ? CUT[n].shut : CUT[n].open;
  const strips = (im) => {
    for (let i = 0; i < H; i++) { // i : la ligne, depuis le sol
      const v = i / H, src = f.gy - 1 - Math.floor(i / p.sy); if (src < 0) break;
      const k = flat ? lerp(1, sx, cl(v * 5)) : sx * lerp(1, lerp(1.06, 0.97, v), splay);
      const wave = p.wob * v ** 1.4 * Math.sin(t * 5.2 - v * 2.6 + f.seed), W = Math.round(f.w * k);
      c.drawImage(im, 0, src, f.w, 1, Math.round(ox - f.ax * k + wave), oy - 1 - i, W, 1);
    }
  };
  c.drawImage(img, 0, f.gy, f.w, f.h - f.gy, ox - f.ax, oy, f.w, f.h - f.gy);
  strips(img);
  if (p.shine > 0) { c.globalCompositeOperation = "lighter"; c.globalAlpha = cl(p.shine); strips(CUT[n].shine); c.globalAlpha = 1; }
  if (p.white > 0) { c.globalCompositeOperation = "source-atop"; c.fillStyle = "rgba(255,255,255," + p.white + ")"; c.fillRect(0, 0, 220, 260); }
  ctx.drawImage(c.canvas, f.x + f.ax - ox, f.y + f.gy - oy);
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
  if (at.rip) { // le coup du heros l'ecrase, sa riposte le detend
    p.sy = u < 0.06 ? lerp(1, 0.74, u / 0.06) : u < g ? 0.74 : u < g + 0.08 ? lerp(0.74, 1.16, easeOut((u - g) / 0.08)) : spring(u - g - 0.08, 0.16);
    p.white = 0.85 * (1 - seg(u, 0.02, 0.12)); p.shut = u < g + 0.3; p.wob += 3 * Math.exp(-3 * u); p.shine += 0.9 * (1 - seg(u, g, 0.6)) * seg(u, 0, 0.06);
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
function splat(ctx, X, Y, k, h) {
  const p = 3, run = [[-13, 16, 0.5, 2], [-7, 36, 0.8, 2], [0, 24, 0.6, 1], [5, 50, 1, 2], [11, 28, 0.7, 1], [15, 18, 0.4, 1]];
  const R = (i, j) => { // le rayon de la flaque dans cette direction, en pixels
    const a = Math.atan2(j, i); return k * (15 + 5.5 * Math.sin(a * 7 + 1) * (0.5 + noise(a * 2 + 9, 3)) + 4 * Math.sin(a * 4 + 2));
  };
  const inside = (i, j) => {
    if (Math.hypot(i * 0.86, j * 1.12) < R(i, j)) return true;
    for (const [x, L, s, w] of run) { const len = 8 + L * easeOut(seg(h, 0.05, 0.9)) * s, tip = j > len - 4 ? w + 1 : w; if (h > 0.05 && j >= 0 && j <= len && Math.abs(i - x * k) <= tip) return true; }
    return false;
  };
  for (let j = -30; j < 100; j++) for (let i = -30; i <= 30; i++) {
    if (!inside(i, j)) continue;
    const edge = !inside(i - 1, j) || !inside(i + 1, j) || !inside(i, j + 1) || !inside(i, j - 1), low = !inside(i + 1, j + 2) || !inside(i + 3, j + 3), top = !inside(i - 2, j - 3) && j < 4;
    ctx.fillStyle = edge ? GOO[0] : low ? GOO[1] : top ? GOO[3] : GOO[2]; ctx.fillRect(Math.round(X / p + i) * p, Math.round(Y / p + j) * p, p, p);
  }
  ctx.fillStyle = GOO[4]; for (const [i, j, w] of [[-8, -7, 4], [-9, -6, 2], [3, -9, 3]]) ctx.fillRect(Math.round(X / p + i * k) * p, Math.round(Y / p + j * k) * p, w * p, p);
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
/* Le Slime de braise : une boule de lave, en cloche ; elle eclate et le heros brule un instant. */
A.braise = (ctx, u, t) => {
  const h = u - ATTACKS.braise.hit; if (h <= 0) return;
  const q = 1 - seg(h, 0.35, 0.6);
  for (let i = 0; i < 5; i++) fire(ctx, FX - 80 + 40 * i, FY + 6 - 10 * Math.abs(i - 2), 22 * q, 110 * q * easeOut(seg(h, 0, 0.12)) * (0.7 + 0.5 * hash(i, 3)), t * 1.3 + i, FIRE, { p: 2, seed: i });
};
B.braise = (ctx, u, t) => {
  const at = ATTACKS.braise, h = u - at.hit;
  if (u >= at.go && h < 0) {
    const f = flight("braise", u);
    for (let i = 7; i > 0; i--) { const q = f.v - 0.04 * i; if (q < 0) continue; const [x, y] = f.P(q); ctx.globalAlpha = 1 - i / 8; disc(ctx, x + 8 * (hash(i, Math.floor(t * 24)) - 0.5), y, 13 - 1.3 * i, FIRE[Math.max(0, 3 - (i >> 1))], 2); }
    ctx.globalAlpha = 1; ball(ctx, "braise", f.x, f.y, 1 + 0.3 * f.v, f.an, t, 1);
  }
  if (h > 0) {
    const [X, Y] = TO, k = 1 - seg(h, 0.3, 0.55);
    add(ctx, () => { glow(ctx, X, Y, 200, "255,130,30", 0.7 * (1 - seg(h, 0, 0.35))); glow(ctx, X, Y, 80, "255,245,220", 0.8 * (1 - seg(h, 0, 0.1))); });
    for (let i = 0; i < 9; i++) { const q = h / 0.4; if (q >= 1) break; const a = i / 9 * 6.28, r = 70 * easeOut(q); disc(ctx, X + Math.cos(a) * r, Y + Math.sin(a) * r, 26 * (1 - q), FIRE[Math.max(0, 3 - Math.floor(q * 4))], 4); }
    sparks(ctx, t, A0 + at.hit, X, Y, { n: 40, life: 0.85, speed: 430, g: 800, arc: [180, 360], tones: FIRE.slice().reverse(), seed: 7, size: 4, wide: 50 });
    for (const [dx, dy, s] of [[-46, 60, 3], [36, 40, 6], [-4, 110, 9]]) fire(ctx, X + dx, Y + dy, 16 * k, 62 * k * easeOut(seg(h, 0.02, 0.15)), t * 1.4 + s, FIRE, { p: 2, seed: s });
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

/* Les ripostes : le heros frappe, l'element jaillit du slime vers lui. */
function slash(ctx, n, u) { // le coup du heros
  const f = FOES[n], x = f.x + f.ax, y = f.y + f.gy - 52, q = seg(u, -0.05, 0.16); if (q <= 0 || q >= 1) return;
  const L = 92 * easeOut(Math.min(1, q * 2)), w = 10 * (1 - q);
  ctx.save(); ctx.globalCompositeOperation = "lighter"; ctx.translate(x, y); ctx.rotate(-0.7); ctx.fillStyle = "rgba(255,255,255," + (1 - q) + ")"; ctx.beginPath(); ctx.moveTo(-L, 0); ctx.quadraticCurveTo(0, -w, L, 0); ctx.quadraticCurveTo(0, w, -L, 0); ctx.fill(); ctx.restore();
}
function riposte(ctx, n, u, t) {
  const at = ATTACKS["rip_" + n], f = FOES[n], from = [f.x + f.ax, f.y + f.gy - 54], h = u - at.hit, N = Math.floor((t + 20) * 24), pal = { braise: FIRE, givre: FROST, orage: BOLT }[n], col = { braise: "255,120,30", givre: "150,220,255", orage: "255,220,90" }[n];
  slash(ctx, n, u);
  if (u > at.go) {
    const q = u - at.go;
    add(ctx, () => glow(ctx, from[0], from[1], 130, col, 0.7 * (1 - seg(q, 0, 0.3)))); ring(ctx, from[0], from[1], 30 + 70 * easeOut(seg(q, 0, 0.25)), 0.8, 6, pal[3], 1 - seg(q, 0.05, 0.2));
    if (n !== "orage") for (let i = 0; i < 7; i++) { // ce qui part vers le heros
      const v = seg(u, at.go + 0.015 * i, at.hit - at.go); if (v <= 0 || v >= 1) continue;
      const to = [HX + (hash(i, 2) - 0.5) * 110, HY + (hash(i, 3) - 0.5) * 190], mid = [lerp(from[0], to[0], 0.4) + (hash(i, 4) - 0.5) * 120, lerp(from[1], to[1], 0.4) - 90 * hash(i, 5)], P = path(from, mid, to, v), P2 = path(from, mid, to, Math.min(1, v + 0.03));
      if (n === "givre") shard(ctx, P[0], P[1], 18, 5, Math.atan2(P2[1] - P[1], P2[0] - P[0]), 1);
      else for (let k = 3; k >= 0; k--) { const b = path(from, mid, to, Math.max(0, v - 0.05 * k)); disc(ctx, b[0], b[1], 9 - 2 * k, FIRE[3 - k], 2); }
    }
    if (n === "orage" && u > at.hit - 0.1) for (let i = 0; i < 3; i++) bolt(ctx, boltPath(from[0], from[1], HX + (hash(i, 2) - 0.5) * 80, HY + (hash(i, 3) - 0.5) * 160, N + i * 7, 30), i ? 4 : 6, 1 - seg(h, 0.04, 0.12), i % 2 ? VBOLT : BOLT);
  }
  if (h > 0) {
    add(ctx, () => glow(ctx, HX, HY, 190, col, 0.3 * (1 - seg(h, 0, 0.35))));
    sparks(ctx, t, A0 + at.hit, HX, HY, { n: 26, life: 0.6, speed: 320, g: n === "braise" ? -100 : 600, arc: [180, 360], tones: pal.slice().reverse(), seed: 8, size: 3, wide: 90 });
    if (n === "orage") zaps(ctx, h, N, 0.6);
    if (n === "braise") { const k = 1 - seg(h, 0.2, 0.4); for (const [dx, dy, s] of [[-40, 70, 3], [34, 40, 6]]) fire(ctx, HX + dx, HY + dy, 13 * k, 48 * k, t * 1.4 + s, FIRE, { p: 2, seed: s }); }
  }
}
for (const n of ["braise", "givre", "orage"]) B["rip_" + n] = (ctx, u, t) => riposte(ctx, n, u, t);

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { slime: "110,190,150", braise: "255,120,30", givre: "160,225,255", orage: "255,235,120" };
function hero(ctx, key, u) {
  const at = ATTACKS[key], h = at ? u - at.hit : -1, today = key.startsWith("auj_");
  const jolt = h > 0 ? Math.round((at.rip ? 4 : 9) * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) {
    const n = at.who, zap = !today && n === "orage" && h < 0.35 ? (Math.floor(h * 22) % 2 ? 0.55 : 0.05) : 0, a = Math.max(zap, 0.58 * (1 - seg(h, 0.1, !today && n === "givre" ? 0.8 : 0.45)));
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[n]) + "," + a + ")"; HL.fillRect(130, 72, 240, HERO.h);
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
  const poses = {}; for (const n in FOES) poses[n] = pose(n, key, t, today);
  for (const n in FOES) { const f = FOES[n], k = lerp(1, wide(poses[n].sy), 0.8); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(f.x + f.ax * (1 - k)), f.y, Math.round(f.w * k), f.h); }
  for (const n in FOES) {
    const f = FOES[n], p = poses[n], me = at && at.who === n, dash = me && today && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0;
    if (today) { ctx.drawImage(IMG["sprites/" + n], f.x, f.y + dash); continue; }
    const own = me && !at.rip;
    around(ctx, n, p, t, false);
    if (own && n === "slime") knob(ctx, n, p, t);
    if (n === "givre" && me && u > 0) bristle(ctx, p, own ? easeOut(seg(u, 0.04, 0.2)) * (1 - seg(u, at.go + 0.1, 0.3)) : easeOut(seg(u, 0.06, 0.08)) * (1 - seg(u, 0.4, 0.3)));
    gel(ctx, n, p, t);
    if (own && n !== "slime") knob(ctx, n, p, t);
    around(ctx, n, p, t, true);
  }
  for (const n in FOES) ctx.drawImage(IMG["sprites/" + n + "_pile"], FOES[n].pile[0], FOES[n].pile[1]);
  if (at && A[key] && u > 0) A[key](ctx, u, t);
  hero(ctx, key, u);
  if (at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.t_ui, 0, 0);
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, 1090, 690, "#f87171", 38);
  if (at && at.rip) { const f = FOES[at.who]; floating(ctx, t, A0, "-9", f.x + f.ax + 70, f.y + 40, "#ffffff", 32); }
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
