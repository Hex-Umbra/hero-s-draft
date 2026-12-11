/* Le moteur des pistes d'effets animes (P-56, 2026-12-11) : la Sorciere des marais et les trois Elementaires, sur leurs
   sprites livres. Au repos, l'element peint sur le sprite se met a bouger, et ce qui brille le plus annonce le prochain
   coup. A l'attaque, chaque intention a son geste. Scenes : "vide_s", "vide_e" (les sprites d'aujourd'hui), "repos_poison",
   "repos_gel", "repos_e", puis les huit attaques. Une maquette, pas une capture du jeu. */
window.EnnemisRendu = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
const FOES = {
  feu: { x: 455, y: 245, w: 206, h: 346, pile: [469, 102], scene: "e" },
  givre4: { x: 838, y: 199, w: 247, h: 346, pile: [872, 56], scene: "e" },
  foudre: { x: 1246, y: 245, w: 236, h: 346, pile: [1275, 102], scene: "e" },
  sorciere: { x: 848, y: 199, w: 227, h: 346, pile: [872, 56], scene: "s" },
};
const FPS = 12, A0 = 0.9;
const FIRE = ["#8e1f0e", "#d9480f", "#f98b1d", "#ffd84a", "#fff6c9"];
const POISON = ["#0d5a34", "#1f9a45", "#5fd04a", "#b9f27a", "#f6ffd9"];
const VIOLET = ["#3b1363", "#6d28d9", "#a855f7", "#d8b4fe", "#f3e8ff"];   // les accents du poison, et les particules de la foudre
const FROST = ["#2d6fa3", "#4fa6da", "#8fdcf5", "#d2f6ff", "#ffffff"];
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
/* Le coup de chaque attaque, en secondes depuis le debut de l'action ; [value] : ce que le heros perd. */
const ATTACKS = {
  sorc_poison: { hit: 0.7, quake: 8, value: "-56", tone: "#4ade80", cycle: 3.6 },
  sorc_gel: { hit: 0.7, quake: 8, value: "-56", tone: "#7dd3fc", cycle: 3.6 },
  feu_poing: { hit: 0.78, quake: 10, value: "-113", tone: "#fb923c", cycle: 3.2 },
  feu_brasier: { hit: 0.92, quake: 9, value: "-151", tone: "#fb923c", cycle: 3.4 },
  givre_poing: { hit: 0.58, quake: 12, value: "-94", tone: "#7dd3fc", cycle: 3.4 },
  givre_avalanche: { hit: 0.95, quake: 10, value: "-132", tone: "#7dd3fc", cycle: 3.8 },
  foudre_eclair: { hit: 0.55, quake: 9, value: "-132", tone: "#fde047", cycle: 3.0 },
  foudre_decharge: { hit: 0.82, quake: 11, value: "-94", tone: "#fde047", cycle: 3.4 },
};
/* "auj_<attaque>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) ATTACKS["auj_" + k] = { hit: 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
const CYCLES = { vide_s: 4, vide_e: 4, repos_poison: 6, repos_gel: 6, repos_e: 6 };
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

/* ---- Les images, et ce qu'on decoupe dans chaque sprite. ---- */
const IMG = {}, CUT = {};
const NAMES = ["e_decor", "e_heros", "e_ui", "s_decor", "s_heros", "s_ui"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function pixels(n) { const f = FOES[n], c = canvas(f.w, f.h, true); c.drawImage(IMG["sprites/" + n], 0, 0); return c.getImageData(0, 0, f.w, f.h); }
function put(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
/* Un morceau de sprite, repeint dans un degrade selon sa clarte : les copies d'energie. */
function energy(n, x, y, w, h, ramp, top, cut) {
  const c = canvas(w, h, true); c.drawImage(IMG["sprites/" + n], -x, -y);
  const im = c.getImageData(0, 0, w, h), P = ramp.map(rgb);
  for (let i = 0; i < w * h; i++) {
    const d = im.data, k = 4 * i;
    if (d[k + 3] < 40 || (cut && cut(i % w, i / w | 0))) { d[k + 3] = 0; continue; }
    const l = cl((0.35 * d[k] + 0.5 * d[k + 1] + 0.15 * d[k + 2]) / top), q = P[Math.min(P.length - 1, Math.floor(l * P.length))];
    d[k] = q[0]; d[k + 1] = q[1]; d[k + 2] = q[2]; d[k + 3] = 255;
  }
  return put(w, h, im.data);
}
function prepare() {
  { // La Sorciere : ses deux flammes peintes s'en vont, celles du moteur les remplacent.
    const im = pixels("sorciere"), d = im.data, w = 227;
    for (let y = 60; y < 152; y++) for (let x = 0; x < w; x++) {
      const k = 4 * (y * w + x), r = d[k], g = d[k + 1], b = d[k + 2];
      if (x < 57 && y < 141 && (g > r + 18 && g > b + 8 || (g > 150 && b < g - 12))) d[k + 3] = 0;
      if (x > 168 && (b > r + 14 && b > 90 || r > 205 && b > 205)) d[k + 3] = 0;
    }
    CUT.sorciere = put(w, 346, d);
  }
  { // Le feu : la roche d'un cote, les flammes de l'autre, et les fentes de braise a part.
    const im = pixels("feu"), d = im.data, w = 206, h = 346, fire = new Uint8Array(w * h);
    for (let i = 0; i < w * h; i++) {
      const r = d[4 * i], g = d[4 * i + 1], b = d[4 * i + 2], x = i % w, y = i / w | 0;
      if (d[4 * i + 3] < 40 || (y > 56 && y < 72 && x > 84 && x < 120)) continue;
      if (r > 85 && r > b * 1.9 && r > g * 1.15 && b < 130) fire[i] = 1;
    }
    const rock = new Uint8ClampedArray(d), flame = new Uint8ClampedArray(w * h * 4), crack = new Uint8ClampedArray(w * h * 4);
    for (let i = 0; i < w * h; i++) {
      if (!fire[i]) continue;
      const x = i % w, y = i / w | 0;
      let n = 0, tot = 0;
      for (let v = -4; v <= 4; v++) for (let u = -4; u <= 4; u++) { const p = x + u, q = y + v; if (p >= 0 && p < w && q >= 0 && q < h && d[4 * (q * w + p) + 3] > 40) { tot++; n += fire[q * w + p]; } }
      const zone = (y > 168 && x > 42 && x < 162) || y < 112 || ((x < 24 || x > 184) && y > 130 && y < 200);
      const to = zone && n / tot > 0.5 ? flame : crack;
      for (let c = 0; c < 4; c++) to[4 * i + c] = d[4 * i + c];
      if (to === flame) rock[4 * i + 3] = 0;
    }
    CUT.feu = { rock: put(w, h, rock), flame, crack: put(w, h, crack) };
  }
  { // La foudre : les eclairs peints s'en vont ; le corps, qui flotte, se separe des pierres.
    const im = pixels("foudre"), d = im.data, w = 236, h = 346, gone = [];
    for (let y = 130; y < h; y++) for (let x = 0; x < w; x++) {
      const k = 4 * (y * w + x);
      if (d[k + 3] < 20) continue;
      const pale = d[k] > 120 && d[k] > d[k + 2] + 22, onBody = x > 82 && x < 148 && y < 214;
      if (pale && !onBody && !(y > 296 && d[k] < 150)) { d[k + 3] = 0; gone.push([x, y]); }
    }
    for (let pass = 0; pass < 5; pass++) for (const [x, y] of gone) {
      const k = 4 * (y * w + x); if (d[k + 3]) continue;
      let n = 0, s = [0, 0, 0];
      for (let v = -1; v <= 1; v++) for (let u = -1; u <= 1; u++) { const q = 4 * ((y + v) * w + x + u); if (d[q + 3] > 200 && d[q] < 130) { n++; s[0] += d[q]; s[1] += d[q + 1]; s[2] += d[q + 2]; } }
      if (n >= 3) { d[k] = s[0] / n; d[k + 1] = s[1] / n; d[k + 2] = s[2] / n; d[k + 3] = 255; }
    }
    const body = new Uint8ClampedArray(d), rocks = new Uint8ClampedArray(d), gold = new Uint8ClampedArray(w * h * 4);
    for (let i = 0; i < w * h; i++) {
      const x = i % w, y = i / w | 0, rocky = y > 284 && !(x > 106 && x < 124 && y < 306);
      (rocky ? body : rocks)[4 * i + 3] = 0;
      if (y < 214 && d[4 * i + 3] > 200 && d[4 * i] > 130 && d[4 * i] > d[4 * i + 2] + 30) { gold.set([255, 225, 110, 255], 4 * i); }
    }
    CUT.foudre = { body: put(w, h, body), rocks: put(w, h, rocks), gold: put(w, h, gold) };
  }
  { // Le givre : ses facettes les plus claires, ou passent les reflets.
    const d = pixels("givre4").data; CUT.glints = [];
    for (let i = 0; i < 247 * 346; i++) if (d[4 * i + 3] > 200 && d[4 * i] > 225 && hash(i, 3) > 0.9) CUT.glints.push([i % 247, i / 247 | 0]);
  }
  CUT.fistFire = energy("feu", 148, 192, 52, 60, ["#5c1208", "#b93510", "#f07a18", "#ffc53d", "#fff3b8"], 115);
  CUT.fistIce = energy("givre4", 14, 196, 62, 62, ["#173a63", "#2f6fa6", "#5fb0dc", "#a6e2f7", "#e4fbff", "#ffffff"], 240, (i, j) => {
    const X = i + 14, Y = j + 196;   // la cuisse et la chaine, derriere le poing, restent au sprite
    return X > (Y < 206 ? 62 : Y < 222 ? 65 : Y < 238 ? 69 : Y < 246 ? 63 : 54) || (Y > 243 && X < 35);
  });
  CUT.hero = {};
  for (const s of ["e", "s"]) { const c = canvas(HERO.w, HERO.h); c.drawImage(IMG[s + "_heros"], -HERO.x, -HERO.y); CUT.hero[s] = c.canvas; }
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
/* Un corps de creature tinte par une lumiere : on dessine sur un calque, puis on eclaire ce qui y est peint. */
const LAY = canvas(260, 360);
function lit(ctx, f, paint, lights) {
  LAY.globalCompositeOperation = "source-over"; LAY.globalAlpha = 1; LAY.clearRect(0, 0, 260, 360);
  paint(LAY);
  LAY.globalCompositeOperation = "source-atop";
  for (const [x, y, r, c, a] of lights) glow(LAY, x, y, r, c, a);
  ctx.drawImage(LAY.canvas, f.x, f.y);
}

/* ---- Ce que fait chaque creature. [S] : { T (l'heure, en pas de douze par seconde), u (depuis le debut de l'action), atk, vide }. ---- */
const D = {};

/* La Sorciere : une flamme par main ; celle qui annonce le prochain coup brule haut, l'autre couve. */
D.sorciere = (ctx, S) => {
  const f = FOES.sorciere, palms = [[f.x + 37, f.y + 139], [f.x + 190, f.y + 146]];
  if (S.vide) { ctx.drawImage(IMG["sprites/sorciere"], f.x, f.y); return; }
  const gel = S.next === "gel" ? 1 : 0, swap = S.swap === undefined ? gel : S.swap;
  let kp = lerp(1.2, 0.6, swap), kg = lerp(0.6, 1.2, swap);
  const van = S.atk === "sorc_poison" || S.atk === "sorc_gel" ? seg(S.u, 0.14, 0.36) : 0, back = easeOut(seg(S.u, 1.7, 0.6));   // elle s'evanouit vers le haut, puis se rallume
  const hand = (k, mine) => !mine || S.u < 0 ? [k, 0] : S.u < 0.14 ? [k + 0.35 * easeOut(S.u / 0.14), 0] : back > 0 ? [1.2 * back, 0] : van < 1 ? [k + 0.35, van] : [0, 0];
  const [hp, vp] = hand(kp, S.atk === "sorc_poison"), [hg, vg] = hand(kg, S.atk === "sorc_gel");
  kp = hp * (1 - vp); kg = hg * (1 - vg);
  const fl = 0.8 + 0.2 * noise(S.T * 6, 2), fl2 = 0.8 + 0.2 * noise(S.T * 6, 9), lift = S.atk && S.u > 0 ? -6 * bump(S.u, 0, 0.5) : 0;
  add(ctx, () => { glow(ctx, palms[0][0], palms[0][1] - 26 * kp, 90 * kp, "70,220,90", 0.3 * fl); glow(ctx, palms[1][0], palms[1][1] - 26 * kg, 90 * kg, "90,190,255", 0.32 * fl2); });
  const flask = 0.35 + 0.3 * Math.sin(S.t * 3);
  lit(ctx, { x: f.x, y: f.y + Math.round(lift) }, (c) => c.drawImage(CUT.sorciere, 0, 0), [
    [40, 130, 95 * kp, "90,255,110", 0.4 * fl * Math.min(1.2, kp)], [188, 136, 95 * kg, "120,215,255", 0.42 * fl2 * Math.min(1.2, kg)],
    [134, 188, 10, "190,255,120", lerp(0.8, 0.2, swap) * flask], [123, 190, 10, "170,235,255", lerp(0.2, 0.8, swap) * flask]]);
  const P = [palms[0][0], palms[0][1] + lift], G = [palms[1][0], palms[1][1] + lift];
  const flame = (at, k, v, T, pal, o) => fire(ctx, at[0], at[1] - 150 * (0.45 * v + 0.55 * v * v), 15 * Math.min(1.35, 0.5 + 0.5 * k) * (1 - v) ** 0.7, 54 * k * (1 + 0.5 * v) * (1 - easeIn(v) * 0.6), T, pal, o);
  flame(P, hp, vp, S.T * 0.75 + 3, POISON, { sway: 8, rise: 4.2, fine: 9, pinch: 1, accent: VIOLET });
  flame(G, hg, vg, S.T + 9, FROST, { sway: 2.2, rise: 6.2, fine: 5.5, pinch: 1 });
  if (S.atk && S.u > 0.14 && S.u < 1.1) { // ce qu'il en reste : des flammeches qui filent vers le haut
    const gel2 = S.atk === "sorc_gel", at = gel2 ? G : P, tones = gel2 ? FROST : [POISON[2], VIOLET[2], POISON[3], VIOLET[3]];
    for (let i = 0; i < 34; i++) {
      const q = (S.u - 0.14 - 0.3 * hash(i, 51)) / (0.35 + 0.3 * hash(i, 52)); if (q <= 0 || q >= 1) continue;
      const sz = 2 + Math.round(2 * hash(i, 53)); ctx.globalAlpha = 1 - q; ctx.fillStyle = tones[i % tones.length];
      ctx.fillRect(Math.round(at[0] + (hash(i, 54) - 0.5) * 34 * (1 - 0.5 * q) + 6 * Math.sin(q * 8 + i)), Math.round(at[1] - 20 - 60 * hash(i, 55) - 150 * easeOut(q)), sz, sz * 2);
    }
    ctx.globalAlpha = 1;
  }
  for (let i = 0; i < 6; i++) { // les bulles du poison montent, les cristaux du givre tombent
    const life = 1.3 + 0.6 * hash(i, 4), a = (S.t + 9 + i * 0.5) / life, n = Math.floor(a), u = a - n;
    if (kp > 0.3) {
      const x = P[0] + (hash(n, i) - 0.5) * 34 + 5 * Math.sin(u * 9 + i), y = P[1] - 12 - u * 74 * kp, r = 2 + Math.round(2 * hash(n, i + 20));
      ctx.globalAlpha = (1 - u) * Math.min(1, kp); ctx.strokeStyle = i % 2 ? VIOLET[2] : POISON[3]; ctx.lineWidth = 1; ctx.strokeRect(Math.round(x) + 0.5, Math.round(y) + 0.5, r, r);
    }
    if (kg > 0.3) {
      const x = G[0] + (hash(n, i + 40) - 0.5) * 60 + 6 * Math.sin(u * 6 + i), y = G[1] - 40 + u * 110;
      ctx.globalAlpha = (1 - u) * Math.min(1, kg); ctx.fillStyle = FROST[3]; ctx.fillRect(Math.round(x), Math.round(y), 3, 1); ctx.fillRect(Math.round(x) + 1, Math.round(y) - 1, 1, 3);
    }
  }
  ctx.globalAlpha = 1;
};

/* L'Elementaire de feu : ses flammes peintes ondulent, ses fentes respirent, des braises montent. */
const WARPS = new Map();
function warpFire(T, amp) {
  const c = CUT.feu, key = T.toFixed(2) + "|" + amp.toFixed(1), old = WARPS.get(key);
  if (old) return old;
  amp = Math.round(amp * 10) / 10;
  const w = 206, h = 346, out = new Uint8ClampedArray(w * h * 4), src = c.flame;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    let ax, sy = y;
    if (y < 118) { ax = amp * 7 * ((118 - y) / 118) ** 0.8; sy = 112 - (112 - y) / (1 + amp * 0.07 * Math.sin(T * 6 + x * 0.16)); }
    else if (y < 200 && (x < 34 || x > 172)) ax = amp * 2.2;
    else ax = amp * 2.6 * cl((334 - y) / 22) * cl((y - 160) / 30);
    const sx = x + ax * Math.sin(y * 0.13 + T * 8 + (x > 102 ? 1.4 : 0));
    if (y >= 165) sy = y + amp * 3.2 * cl((334 - y) / 22) * Math.sin(x * 0.11 + y * 0.07 + T * 7);
    const p = Math.round(sx), q = Math.round(sy);
    if (p < 0 || p >= w || q < 0 || q >= h) continue;
    const s = 4 * (q * w + p), k = 4 * (y * w + x);
    if (!src[s + 3]) continue;
    const band = y >= 165 ? 1 + 0.2 * Math.sin(y * 0.16 + x * 0.06 + T * 9) : 1 + 0.12 * Math.sin(T * 11 + y * 0.2);
    out[k] = src[s] * band; out[k + 1] = src[s + 1] * band; out[k + 2] = src[s + 2] * band; out[k + 3] = src[s + 3];
  }
  const done = put(w, h, out);
  if (WARPS.size > 60) WARPS.delete(WARPS.keys().next().value);
  WARPS.set(key, done);
  return done;
}
D.feu = (ctx, S) => {
  const f = FOES.feu;
  if (S.vide) { ctx.drawImage(IMG["sprites/feu"], f.x, f.y); return; }
  const brasier = S.atk === "feu_brasier", poing = S.atk === "feu_poing";
  const rage = brasier ? easeOut(seg(S.u, 0, 0.4)) * (1 - seg(S.u, 1.0, 0.5)) : 0;
  const fists = poing ? (S.u < 0.3 ? 1 + 0.9 * seg(S.u, 0, 0.3) : 0.2 + 0.8 * seg(S.u, 1.2, 0.5)) : brasier ? 0.35 : 1;
  const dy = Math.round(-8 * rage + (poing ? -6 * bump(S.u, 0, 0.45) : 0)), y = f.y + dy, fl = 0.85 + 0.15 * noise(S.T * 5, 3);
  add(ctx, () => { glow(ctx, f.x + 102, y + 250, 190 + 60 * rage, "255,110,20", (0.2 + 0.25 * rage) * fl); glow(ctx, f.x + 102, y + 60, 110, "255,120,20", 0.2 * fl); });
  fire(ctx, f.x + 100, y + 84, 40, 74 * (1 + 0.5 * rage), S.T, FIRE, { sway: 4, fine: 9 });
  for (const [ax, ay, h] of [[50, 104, 46], [160, 104, 46], [12, 178, 30], [194, 178, 30]]) fire(ctx, f.x + ax, y + ay, 11 * (1 + 0.3 * rage), h * (1 + 0.7 * rage), S.T + ax, FIRE, { sway: 4, fine: 7, seed: ax });
  if (fists > 0.25) for (const ax of [28, 174]) fire(ctx, f.x + ax, y + 240, 20 * Math.min(1.3, fists), 50 * fists, S.T + ax, FIRE, { sway: 4, fine: 8, seed: ax });
  const warped = warpFire(S.T, 1 + 0.9 * rage);
  lit(ctx, { x: f.x, y }, (c) => {
    c.drawImage(warped, 0, 0); c.drawImage(CUT.feu.rock, 0, 0);
    c.globalCompositeOperation = "lighter"; c.globalAlpha = cl(0.3 + 0.3 * Math.sin(S.t * 2.6) + 0.5 * rage); c.drawImage(CUT.feu.crack, 0, 0);
    c.globalAlpha = 1;
  }, [[102, 63, 20, "255,180,60", 0.16 + 0.3 * rage], [30, 231, 46, "255,130,20", 0.5 * Math.min(1, fists) * fl], [173, 231, 46, "255,130,20", 0.5 * Math.min(1, fists) * fl]]);
  if (fists > 0.25) for (const ax of [26, 176]) fire(ctx, f.x + ax, y + 252, 13 * Math.min(1.3, fists), 24 * fists, S.T + ax + 5, FIRE, { sway: 3, fine: 6, seed: ax + 4 });
  fire(ctx, f.x + 72, y + 333, 15, 34 * (1 + rage), S.T + 2, FIRE, { fine: 7, seed: 3 }); fire(ctx, f.x + 134, y + 333, 15, 30 * (1 + rage), S.T + 6, FIRE, { fine: 7, seed: 8 });
  for (let i = 0; i < 16 + 14 * rage; i++) {
    const life = 1.4 + hash(i, 4), a = (S.t + 9 + i * 0.37) / life, n = Math.floor(a), u = a - n;
    ctx.globalAlpha = 1 - u; ctx.fillStyle = FIRE[4 - Math.min(3, Math.floor(u * 4))];
    const sz = hash(n, i) > 0.7 ? 3 : 2;
    ctx.fillRect(Math.round(f.x + 102 + (hash(n, i) - 0.5) * 180 + 8 * Math.sin(u * 7 + i)), Math.round(y + lerp(330, 60, hash(i, 9)) - u * 130), sz, sz);
  }
  ctx.globalAlpha = 1;
};

/* L'Elementaire de givre : la brume a ses pieds, la neige qui tourne, son souffle, les reflets de ses facettes. */
function flake(ctx, x, y, big) {
  x = Math.round(x); y = Math.round(y);
  ctx.fillRect(x - (big ? 2 : 1), y, big ? 5 : 3, 1); ctx.fillRect(x, y - (big ? 2 : 1), 1, big ? 5 : 3);
}
D.givre4 = (ctx, S) => {
  const f = FOES.givre4, cx = f.x + 124, gy = f.y + 332;
  if (S.vide) { ctx.drawImage(IMG["sprites/givre4"], f.x, f.y); return; }
  const av = S.atk === "givre_avalanche", po = S.atk === "givre_poing";
  const rage = av ? easeOut(seg(S.u, 0, 0.4)) * (1 - seg(S.u, 1.0, 0.6)) : 0, fists = po ? (S.u < 0.43 ? 1 + 0.6 * seg(S.u, 0, 0.35) : 0.2 + 0.8 * seg(S.u, 1.4, 0.5)) : av ? 0.3 : 1;
  const dy = av ? Math.round(-14 * bump(S.u, 0.05, 0.5)) : po ? Math.round(-8 * bump(S.u, 0, 0.46) + 12 * bump(S.u, 0.42, 0.3)) : 0, y = f.y + dy;
  const mist = (front) => {
    for (let i = 0; i < 26; i++) {
      if ((i % 2 === 1) !== front) continue;
      const u = ((S.t * 0.09 + hash(i, 5)) % 1), side = i % 4 < 2 ? 1 : -1, x = cx + side * lerp(-30, 180, u) + 20 * (hash(i, 7) - 0.5);
      ctx.globalAlpha = 0.2 * Math.sin(Math.PI * u) * (1 + 0.6 * rage);
      const r = 26 + 26 * hash(i, 6), yy = gy - 2 - 12 * hash(i, 8) + 3 * Math.sin(S.t + i);
      for (const [k, dd] of [[1, 0], [0.7, -5], [0.4, -10]]) { ctx.fillStyle = front ? "#dff6ff" : "#a9d4ea"; ctx.fillRect(Math.round((x - r * k) / 4) * 4, Math.round((yy + dd) / 4) * 4, Math.round(2 * r * k / 4) * 4, 8); }
    }
    ctx.globalAlpha = 1;
  };
  const snow = (front) => {
    ctx.fillStyle = "#eafaff";
    for (let i = 0; i < 22; i++) {
      const a = S.t * (0.7 + 1.6 * rage) * (0.6 + 0.5 * hash(i, 2)) + i * 2.4, z = Math.sin(a);
      if (z > 0 !== front) continue;
      const hh = (hash(i, 3) * 320 + S.t * 14) % 320;
      ctx.globalAlpha = 0.45 + 0.5 * Math.abs(z);
      flake(ctx, cx + Math.cos(a) * (125 + 40 * hash(i, 4)), f.y + hh + 16 * z, hash(i, 5) > 0.6);
    }
    ctx.globalAlpha = 1;
  };
  add(ctx, () => glow(ctx, cx, f.y + 200, 220, "110,200,255", 0.12 + 0.2 * rage));
  mist(false); snow(false);
  lit(ctx, { x: f.x, y }, (c) => c.drawImage(IMG["sprites/givre4"], 0, 0), [[118, 80, 14, "255,255,255", 0.3 + 0.5 * rage], [142, 80, 14, "255,255,255", 0.3 + 0.5 * rage],
    [42, 231, 44, "190,245,255", 0.45 * Math.min(1.4, fists) * (0.8 + 0.2 * Math.sin(S.t * 4))], [216, 231, 44, "190,245,255", 0.45 * Math.min(1.4, fists) * (0.8 + 0.2 * Math.sin(S.t * 4))]]);
  if (fists > 0.3) for (const [ax, s] of [[44, 1], [206, -1]]) for (let i = 0; i < 7; i++) { // des pics poussent sur ses poings
    const an = (90 + s * (i - 3) * 30) * Math.PI / 180, g = fists * (0.7 + 0.3 * Math.sin(S.T * 3 + i * 2));
    shard(ctx, f.x + ax + Math.cos(an) * 24, y + 236 + Math.sin(an) * 22, (9 + 8 * hash(i, 12)) * g, 4, an, 0.95);
  }
  for (let i = 0; i < 5; i++) { // un reflet : une etoile d'un instant sur une facette
    const a = (S.t + i * 0.31) / 1.1, n = Math.floor(a), u = a - n, g = CUT.glints[Math.floor(hash(n, i + 60) * CUT.glints.length)], r = Math.round(6 * Math.sin(Math.PI * seg(u, 0, 0.4)));
    if (r > 0) { ctx.fillStyle = "#fff"; ctx.fillRect(f.x + g[0] - r, y + g[1], 2 * r + 1, 1); ctx.fillRect(f.x + g[0], y + g[1] - r, 1, 2 * r + 1); if (r > 3) ctx.fillRect(f.x + g[0] - 1, y + g[1] - 1, 3, 3); }
  }
  const b = (S.t % 2.8) / 1.5; // son souffle
  if (b < 1) for (let i = 0; i < 8; i++) { const u = cl(b * 1.3 - i * 0.04); if (u <= 0 || u >= 1) continue; ctx.globalAlpha = 0.5 * (1 - u); disc(ctx, f.x + 130 + (hash(i, 31) - 0.5) * 70 * u, y + 104 + 46 * u + 8 * hash(i, 32), 4 + 12 * u, "#e6f8ff", 3); }
  ctx.globalAlpha = 1;
  snow(true); mist(true);
};

/* L'Elementaire de foudre : elle flotte, un anneau d'eclairs crepite derriere elle, ses eclairs se redessinent sans cesse. */
function halo(ctx, x, y, R, T, t, a, rage) {
  if (a <= 0 || R < 8) return;
  const N = Math.floor(T * FPS), loop = (r, seed, rough, tones, lw, al) => {
    const pts = [], n = 30;
    for (let i = 0; i <= n; i++) { const j = (i % n) + N * 37 + seed, an = i / n * 2 * Math.PI, k = r * (1 + (hash(j, 5) - 0.5) * rough); pts.push([x + Math.cos(an) * k, y + Math.sin(an) * k]); }
    bolt(ctx, pts, lw, al, tones);
  };
  add(ctx, () => { glow(ctx, x, y, R * 1.6, "150,80,255", (0.26 + 0.25 * rage) * a); });
  loop(R * 1.06, 900, 0.16, VBOLT, 2, 0.75 * a);
  loop(R, 0, 0.1, BOLT, 4, a);
  if (rage > 0.3) loop(R * 0.9, 300, 0.2, VBOLT, 3, a * rage);
  for (let i = 0; i < 70 + 40 * rage; i++) { // les particules violettes : elles tournent avec l'anneau et s'en echappent
    const life = 1.1 + 0.8 * hash(i, 81), q0 = (t + 9 + 2 * hash(i, 82)) / life, n = Math.floor(q0), q = q0 - n;
    const an = hash(n, i + 83) * 6.283 + (0.9 + 1.6 * rage) * q * (i % 4 ? 1 : -1), d = R * (0.9 + 0.14 * hash(n, i + 86) + (rage > 0.3 ? 0.55 * (1 - q) : 0.5 * q) * (0.4 + 0.8 * hash(n, i + 84)));
    const sz = 3 + Math.round(4 * hash(n, i + 85)), px = Math.round(x + Math.cos(an) * d), py = Math.round(y + Math.sin(an) * d);
    ctx.globalAlpha = a * Math.sin(Math.PI * q) ** 0.6; ctx.fillStyle = VIOLET[2 + (i % 2)]; ctx.fillRect(px, py, sz, sz);
    if (sz > 3) { ctx.fillStyle = VIOLET[4]; ctx.fillRect(px + 1, py + 1, sz - 3, sz - 3); }
  }
  ctx.globalAlpha = 1;
}
/* La taille de l'anneau pendant la Decharge : il enfle, se ramasse, lache tout, puis se reforme. */
const haloSize = (u) => u < 0 ? 100 : u < 0.5 ? lerp(100, 118, easeOut(u / 0.5)) : u < 0.82 ? lerp(118, 46, easeIn((u - 0.5) / 0.32)) : u < 1.5 ? lerp(46, 128, easeOut(seg(u, 0.82, 0.1))) : 100;
const haloLight = (u) => u < 0.95 ? 1 : u < 1.5 ? 1 - seg(u, 0.95, 0.4) : seg(u, 1.5, 0.5);
D.foudre = (ctx, S) => {
  const f = FOES.foudre;
  if (S.vide) { ctx.drawImage(IMG["sprites/foudre"], f.x, f.y); return; }
  const ec = S.atk === "foudre_eclair", de = S.atk === "foudre_decharge", N = Math.floor(S.T * FPS);
  const rage = ec ? seg(S.u, 0, 0.4) * (1 - seg(S.u, 0.8, 0.5)) : de ? seg(S.u, 0, 0.45) * (1 - seg(S.u, 1.0, 0.5)) : 0;
  const dy = Math.round(5 * Math.sin(S.t * 2) - 14 * rage), y = f.y + dy, gx = f.x + 114, g0 = f.y + 318;
  add(ctx, () => { glow(ctx, gx, f.y + 190, 220, "150,110,255", 0.14 + 0.14 * rage); glow(ctx, gx, g0, 110, "255,210,60", 0.28 + 0.15 * hash(N, 1)); });
  halo(ctx, f.x + 115, y + 112, de ? haloSize(S.u) : 100, S.T, S.t, de ? haloLight(S.u) : 1, de ? rage : 0);
  ctx.drawImage(CUT.foudre.rocks, f.x, f.y);
  // Les eclairs du sol : vers son corps, et vers les bords.
  const ends = [[70, 146, 4], [40, 200, 4], [205, 180, 4], [150, 226, 3], [10, 280, 3], [228, 268, 3], [112, 250, 5], [84, 250, 4]];
  ends.forEach(([ex, ey, w], i) => {
    const m = Math.floor((N + i * 5) / 2), on = hash(m, i) < 0.62 + 0.38 * rage;
    if (on) bolt(ctx, boltPath(gx + (hash(i, 3) - 0.5) * 26, g0, f.x + ex + (hash(m, i + 9) - 0.5) * 24, (i < 4 || i > 5 ? y : f.y) + ey + (hash(m, i + 19) - 0.5) * 24, m * 13 + i, 13), w, 1);
  });
  const wave = (S.t * 0.8) % 1;
  lit(ctx, { x: f.x, y }, (c) => {
    c.drawImage(CUT.foudre.body, 0, 0);
    c.globalCompositeOperation = "lighter"; c.globalAlpha = cl(0.16 + 0.28 * Math.sin(Math.PI * wave) ** 4 + 0.22 * hash(N, 4) + 0.5 * rage); c.drawImage(CUT.foudre.gold, 0, 0); c.globalAlpha = 1;
  }, [[107, 53, 12, "255,235,120", 0.5], [123, 53, 12, "255,235,120", 0.5]]);
  for (let i = 0; i < 3 + 3 * rage; i++) { // des arcs entre les pointes de ses ailes
    const L = [[8, 8], [6, 30], [6, 52], [10, 80], [30, 108]], m = Math.floor((N + i * 3) / 2); if (hash(m, i + 70) < 0.5 - 0.5 * rage) continue;
    const s = hash(m, i + 71) > 0.5, p = Math.floor(hash(m, i + 72) * 4), [a0, b0] = L[p], [a1, b1] = L[p + 1], X = (v) => f.x + (s ? v : 227 - v);
    bolt(ctx, boltPath(X(a0), y + b0, X(a1), y + b1, m + i, 9), 2, 0.9);
  }
  if (ec && S.u < 0.5) { // la charge dans sa main
    const k = easeOut(seg(S.u, 0, 0.4)), hx = f.x + 40, hy = y + 152;
    add(ctx, () => glow(ctx, hx, hy, 80 * k, "255,215,70", 0.8));
    disc(ctx, hx, hy, 15 * k, BOLT[1], 3); disc(ctx, hx, hy, 10 * k, BOLT[3], 3);
    for (let i = 0; i < 5; i++) { const an = hash(N, i) * 6.28; bolt(ctx, boltPath(hx, hy, hx + Math.cos(an) * 46 * k, hy + Math.sin(an) * 46 * k, N + i, 10), 3, k); }
  }
};

/* ---- Les attaques : ce qui part de la creature et frappe le heros. [A] dessine derriere le heros, [B] devant. ---- */
const A = {}, B = {};
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const path = (p0, p1, p2, u) => [(1 - u) ** 2 * p0[0] + 2 * u * (1 - u) * p1[0] + u * u * p2[0], (1 - u) ** 2 * p0[1] + 2 * u * (1 - u) * p1[1] + u * u * p2[1]];

/* Les malefices : la flamme disparue ressort au sol, sous le heros, et monte le long de son corps, des pieds a la tete. */
const CLIMB = 0.6, TOP = 420;
const climbUp = (u) => easeOut(seg(u, CLIMB, 0.34));
function climb(ctx, u, t, front, pal, o) {
  const h = u - CLIMB; if (h <= 0 || h > 1.1) return;
  const up = climbUp(u), lift = easeIn(seg(h, 0.5, 0.6)), thin = 1 - 0.85 * seg(h, 0.6, 0.5);
  if (!front) fire(ctx, FX, FY + 4 - 330 * lift, 84 * thin, TOP * 0.9 * up * (1 - 0.45 * lift), t * 1.5, pal, { ...o, p: 3, sway: 10, fine: o.fine + 2 });
  for (let i = 0; i < 8; i++) {
    const an = (i + 0.5) / 8 * 2 * Math.PI, dy = Math.sin(an) * 26; if ((dy > 0) !== front) continue;
    const high = (front ? 165 : 250) * (0.8 + 0.45 * hash(i, 61));
    fire(ctx, FX + Math.cos(an) * 104, FY + 2 + dy - 360 * lift * (0.8 + 0.3 * hash(i, 62)), (front ? 42 : 44) * thin, high * easeOut(seg(h, 0.02 * (i % 4), 0.3)) * (1 - 0.4 * lift), t * 1.5 + i * 3, pal, { sway: 18, ...o, p: 3, seed: i + 2 });
  }
}
/* Le sol qui s'allume avant, et la lueur du feu. */
function hearth(ctx, u, t, dark, color, rim) {
  const a = seg(u, 0.36, 0.2) * (1 - seg(u, 1.2, 0.4)), k = easeOut(seg(u, 0.36, 0.26)); if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = 0.6 * a; ctx.fillStyle = dark; ctx.beginPath(); ctx.ellipse(FX, FY, 150 * k, 38 * k, 0, 0, 6.29); ctx.fill(); ctx.restore();
  ring(ctx, FX, FY, 150 * k, 0.26, 5, rim, a * (0.7 + 0.3 * Math.sin(t * 20)));
  const h = u - CLIMB;
  if (h > 0) { add(ctx, () => { glow(ctx, HX, HY + 60, 290, color, 0.6 * (1 - seg(h, 0.4, 0.6))); glow(ctx, FX, FY, 170, color, 0.8 * (1 - seg(h, 0, 0.4))); }); ring(ctx, FX, FY, 60 + 190 * easeOut(seg(h, 0, 0.4)), 0.28, 7, rim, 1 - seg(h, 0.1, 0.3)); }
}
/* Ce qui file vers le haut avec le feu. */
function updraft(ctx, u, tones, n, round) {
  const h = u - CLIMB; if (h <= 0) return;
  for (let i = 0; i < n; i++) {
    const q = (h - 0.75 * hash(i, 71)) / (0.5 + 0.35 * hash(i, 72)); if (q <= 0 || q >= 1) continue;
    const x = Math.round(FX + (hash(i, 73) - 0.5) * 250 * (1 - 0.25 * q) + 10 * Math.sin(q * 7 + i)), y = Math.round(FY + 10 - (300 + 220 * hash(i, 74)) * q), z = 3 + Math.round(4 * hash(i, 75));
    ctx.globalAlpha = 1 - q * q;
    if (round && i % 3 === 0) { ctx.strokeStyle = tones[i % tones.length]; ctx.lineWidth = 2; ctx.strokeRect(x, y, z + 2, z + 2); } else { ctx.fillStyle = tones[i % tones.length]; ctx.fillRect(x, y, z, z * 2); }
  }
  ctx.globalAlpha = 1;
}
const VENOM = { accent: VIOLET, rise: 6, fine: 10 }, RIME = { rise: 7.5, fine: 8, sway: 10 };
A.sorc_poison = (ctx, u, t) => { hearth(ctx, u, t, "#2a0f45", "110,230,80", VIOLET[2]); climb(ctx, u, t, false, POISON, VENOM); };
B.sorc_poison = (ctx, u, t) => {
  climb(ctx, u, t, true, POISON, VENOM);
  updraft(ctx, u, [POISON[3], VIOLET[2], POISON[2], VIOLET[3]], 46, true);
  sparks(ctx, t, A0 + CLIMB, FX, FY - 10, { n: 40, life: 0.7, speed: 520, g: 900, arc: [200, 340], tones: [POISON[4], POISON[3], VIOLET[2], VIOLET[1]], seed: 5, size: 4, wide: 200 });
};
A.sorc_gel = (ctx, u, t) => { hearth(ctx, u, t, "#123a63", "130,215,255", FROST[3]); climb(ctx, u, t, false, FROST, RIME); };
B.sorc_gel = (ctx, u, t) => {
  climb(ctx, u, t, true, FROST, RIME);
  updraft(ctx, u, [FROST[4], FROST[2], FROST[3]], 46, false);
  sparks(ctx, t, A0 + CLIMB, FX, FY - 10, { n: 40, life: 0.7, speed: 520, g: 900, arc: [200, 340], tones: FROST.slice().reverse(), seed: 5, size: 4, wide: 200 });
};

/* Les deux poings. [img] est celui d'un cote ; l'autre est son reflet. */
function fistAt(ctx, img, x, y, s, flip, color, a) {
  const w = Math.round(img.width * s), h = Math.round(img.height * s);
  ctx.save(); ctx.globalAlpha = a; ctx.imageSmoothingEnabled = false; ctx.translate(Math.round(x), Math.round(y)); if (flip) ctx.scale(-1, 1);
  if (color) add(ctx, () => glow(ctx, 0, 0, 62 * s, color, 0.5));
  ctx.drawImage(img, -Math.round(w / 2), -Math.round(h / 2), w, h); ctx.restore();
}
/* Le feu : ils montent au-dessus du heros, puis s'abattent ensemble. */
B.feu_poing = (ctx, u, t) => {
  if (u > 0.2 && u < 0.9) for (const side of [-1, 1]) {
    const a = easeOut(seg(u, 0.2, 0.42)), d = easeIn(seg(u, 0.65, 0.13)), X = HX + side * 74, from = [side < 0 ? 483 : 629, 472];
    const p = path(from, [side < 0 ? 560 : 820, 220], [X, 390], a), y = lerp(p[1], 664, d), s = lerp(1, 2.5, a), out = seg(u, 0.78, 0.12);
    if (u < 0.78) fire(ctx, p[0], y + 24 * s, 19 * s, 62 * s, t * 1.4 + side, FIRE, { p: 2, sway: 8, seed: side + 2 });
    if (d > 0.1) for (let i = 4; i > 0; i--) fistAt(ctx, CUT.fistFire, p[0], y - 46 * i * d, s, side < 0, null, 0.16 * (1 - out));
    fistAt(ctx, CUT.fistFire, p[0], y, s, side < 0, "255,120,20", 1 - out);
  }
  boom(ctx, u - 0.78, t, A0 + 0.78, FIRE, "255,140,30", 1.1);
};
function boom(ctx, h, t, t0, pal, glowColor, k) {
  if (h <= 0) return;
  add(ctx, () => { glow(ctx, HX, HY, 250 * k, glowColor, 0.75 * (1 - seg(h, 0, 0.35))); glow(ctx, HX, HY - 20, 110, "255,245,220", 0.8 * (1 - seg(h, 0, 0.1))); });
  ring(ctx, FX, FY, 30 + 240 * easeOut(seg(h, 0, 0.4)), 0.3, 8, pal[3], 1 - seg(h, 0.1, 0.3));
  ring(ctx, FX, FY, 10 + 160 * easeOut(seg(h, 0.05, 0.4)), 0.3, 4, pal[4], 1 - seg(h, 0.15, 0.3));
  sparks(ctx, t, t0, HX, HY - 20, { n: 60, life: 0.9, speed: 560, g: 900, arc: [185, 355], tones: pal.slice().reverse(), seed: 7, size: 4, wide: 80 });
}
A.feu_poing = (ctx, u, t) => {
  const h = u - 0.78; if (h <= 0) return;
  cracks(ctx, FX, FY, 190, 1 - seg(h, 0.9, 0.5), "#f98b1d", 3, 0.32);
  for (let i = 0; i < 5; i++) { const q = cl(h / 0.8); fire(ctx, FX - 130 + 65 * i, FY + 8 - 14 * Math.abs(i - 2), 24 * (1 - q), 110 * (1 - q) * (0.7 + 0.5 * hash(i, 3)), t * 1.2 + i, FIRE, { p: 2, seed: i }); }
};
/* Le brasier : une file de flammes court au sol et jaillit sous le heros. */
A.feu_brasier = (ctx, u, t) => pillars(ctx, u, t, false);
B.feu_brasier = (ctx, u, t) => {
  pillars(ctx, u, t, true);
  const h = u - 0.92;
  if (h > 0) add(ctx, () => glow(ctx, HX, HY, 280, "255,130,20", 0.8 * (1 - seg(h, 0.1, 0.5))));
  sparks(ctx, t, A0 + 0.92, FX, FY - 40, { n: 60, life: 1.1, speed: 460, g: -120, arc: [240, 300], tones: FIRE.slice().reverse(), seed: 7, size: 4, wide: 180 });
};
function pillars(ctx, u, t, front) {
  u = Math.floor(u * FPS * 1.5) / FPS / 1.5;
  if (!front) {
    for (let i = 0; i < 9; i++) {
      const v = i / 9, at = 0.38 + 0.06 * i, q = seg(u, at, 0.5);
      if (q <= 0 || q >= 1) continue;
      const x = lerp(590, FX - 30, v), y = lerp(590, FY - 10, v) + 18 * Math.sin(v * Math.PI), k = Math.sin(Math.PI * Math.min(1, q * 1.6) ** 0.6 / 1) * (1 - q * 0.4);
      add(ctx, () => glow(ctx, x, y, 90, "255,110,20", 0.4 * k));
      fire(ctx, x, y, (18 + 16 * v) * Math.max(0.1, k), (80 + 90 * v) * k, t * 1.3 + i * 3, FIRE, { p: 2, seed: i, fine: 10 });
    }
    const h = u - 0.92;
    if (h > 0) { cracks(ctx, FX, FY, 150, 1 - seg(h, 0.9, 0.5), "#ffb52e", 8, 0.32); const k = Math.min(1, h / 0.1) * (1 - seg(h, 0.4, 0.45)); fire(ctx, FX, FY + 4, 92 * k, 400 * k, t * 1.5, FIRE, { p: 3, sway: 10, fine: 12 }); }
  } else {
    const h = u - 0.92, k = Math.min(1, h / 0.1) * (1 - seg(h, 0.45, 0.45));
    if (h > 0 && k > 0) for (const [dx, w, H, s] of [[-78, 38, 240, 2], [74, 40, 270, 5], [-34, 34, 170, 7], [34, 36, 190, 4], [0, 50, 140, 9]]) fire(ctx, FX + dx, FY + 18, w * k, H * k, t * 1.5 + s, FIRE, { p: 3, seed: s, fine: 11 });
  }
}

/* Les poings de givre : ils partent droit sur le heros, et volent en eclats. */
const ICE = 0.58;
A.givre_poing = (ctx, u) => { const h = u - ICE; if (h <= 0) return; ctx.globalAlpha = 0.55 * (1 - seg(h, 0.9, 0.5)); ctx.fillStyle = "#c9efff"; ctx.beginPath(); ctx.ellipse(FX, FY, 230 * easeOut(seg(h, 0, 0.16)), 62 * easeOut(seg(h, 0, 0.16)), 0, 0, 6.29); ctx.fill(); ctx.globalAlpha = 1; cracks(ctx, FX, FY, 230, 1 - seg(h, 0.9, 0.5), "#eafaff", 5, 0.3); };
B.givre_poing = (ctx, u, t) => {
  const h = u - ICE;
  if (u > 0.06 && h < 0.1) for (const side of [-1, 1]) {
    const from = side < 0 ? [883, 430] : [1044, 430], to = [HX + side * 64, 700], c = easeOut(seg(u, 0.06, 0.34)), go = seg(u, ICE - 0.15, 0.15) ** 1.7, out = seg(h, 0, 0.1);
    const at = (v) => [lerp(from[0], to[0], v), lerp(from[1], to[1], v), lerp(1 + 0.4 * c, 2.6, v)];
    const k = Math.floor(u * 40), j = go > 0 ? 0 : 3 * c * (hash(k, side + 5) - 0.5);
    if (go > 0) {
      ctx.save(); ctx.strokeStyle = "#e4fbff"; ctx.lineWidth = 4; // les traits de vitesse
      for (let i = 0; i < 5; i++) { const o = (i - 2) * 26, v0 = Math.max(0, go - 0.75), [x0, y0] = at(v0), [x1, y1, s1] = at(go); ctx.globalAlpha = 0.5 * (1 - out); ctx.beginPath(); ctx.moveTo(x0 + o * 0.5, y0 - 10 * (i % 2)); ctx.lineTo(x1 + o * s1 * 0.35, y1 - 30 * s1); ctx.stroke(); }
      ctx.restore();
      for (let i = 4; i > 0; i--) { const [x, y, s] = at(Math.max(0, go - 0.11 * i)); fistAt(ctx, CUT.fistIce, x, y, s, side > 0, null, 0.17 * (1 - out)); }
    }
    const [x, y, s] = at(go);
    fistAt(ctx, CUT.fistIce, x + j, y - 12 * c * (1 - go), s, side > 0, "150,220,255", 1 - out);
  }
  boom(ctx, h, t, A0 + ICE, FROST, "150,220,255", 1.1);
  if (h > 0) for (let i = 0; i < 34; i++) { // leurs eclats
    const life = 0.7 + 0.4 * hash(i, 1), q = h / life; if (q >= 1) continue;
    const an = lerp(185, 355, hash(i, 2)) * Math.PI / 180, v = 240 + 420 * hash(i, 3);
    shard(ctx, HX + (hash(i, 8) - 0.5) * 220 + Math.cos(an) * v * h, Math.min(FY + 20, 640 + 130 * hash(i, 9) + Math.sin(an) * v * h + 800 * h * h), 14 + 26 * hash(i, 4), 5 + 7 * hash(i, 5), an + h * 9 * (hash(i, 6) - 0.5), 1 - easeIn(q));
  }
};
/* L'avalanche : une vague de neige et de blocs devale sur le heros. */
B.givre_avalanche = (ctx, u, t) => {
  const r = seg(u, 0.4, 0.55), h = u - 0.95;
  if (u > 0.36 && u < 2.1) {
    const front = lerp(500, FY + 10, easeIn(r)), fade = 1 - seg(h, 0.35, 0.55), P = [];
    for (let i = 0; i < 130; i++) {
      const far = hash(i, 2), y = front - far * far * lerp(50, 230, r), w = lerp(80, 250, cl((y - 500) / 420));
      const x = FX + (hash(i, 1) * 2 - 1) * w, hop = Math.abs(Math.sin(t * 11 + i * 1.7)) * 40 * hash(i, 8) * (1 - seg(h, 0, 0.25));
      P.push([x, y - hop, (i % 5 === 0 ? 1.5 : 0.55 + 0.5 * hash(i, 3)) * lerp(12, 20, r), i]);
    }
    P.sort((p, q) => p[1] - q[1]);
    const rock = (x, y, R, i, an, k, c) => { ctx.fillStyle = c; ctx.beginPath(); for (let v = 0; v < 7; v++) { const g = an + v / 7 * 6.283, q = R * k * (0.72 + 0.4 * hash(i * 7 + v, 12)); ctx.lineTo(Math.round(x + Math.cos(g) * q), Math.round(y + Math.sin(g) * q)); } ctx.fill(); };
    ctx.globalAlpha = fade * seg(u, 0.36, 0.1);
    for (const [x, y, rr, i] of P) {
      const an = i + t * (4 + 5 * hash(i, 11)) * (i % 2 ? 1 : -1) * (1 - seg(h, 0.1, 0.4));
      if (i % 5 === 0) { rock(x, y, rr + 2, i, an, 1, "#1d4a78"); rock(x, y, rr, i, an, 0.95, "#5fa8d2"); rock(x - rr * 0.18, y - rr * 0.22, rr, i, an, 0.62, "#a9dcf2"); rock(x - rr * 0.3, y - rr * 0.36, rr, i, an, 0.26, "#f4fdff"); continue; }
      disc(ctx, x, y + 4, rr, "#5f8fb2", 3); disc(ctx, x, y, rr, i % 3 ? "#a9cfe4" : "#c4e2f1", 3); disc(ctx, x - rr * 0.25, y - rr * 0.3, rr * 0.5, "#eef9ff", 3);
    }
    if (h < 0) for (let i = 0; i < 40; i++) { // la neige projetee devant
      const a2 = (t * 2.6 + hash(i, 14)) % 1, x = FX + (hash(i, 15) * 2 - 1) * lerp(90, 270, r) * (1 + 0.3 * a2);
      ctx.globalAlpha = (1 - a2) * seg(u, 0.4, 0.1); ctx.fillStyle = "#f4fdff"; const sz = 3 + 3 * Math.round(hash(i, 16)); ctx.fillRect(Math.round(x), Math.round(front - 10 - 80 * Math.sin(a2 * 2.4) + 50 * a2), sz, sz);
    }
    ctx.globalAlpha = 1;
  }
  if (h > 0) { // la poudre qui retombe, et le tas qui reste
    for (let i = 0; i < 14; i++) { const q = cl(h / (0.7 + 0.5 * hash(i, 4))); if (q >= 1) continue; ctx.globalAlpha = 0.35 * (1 - q); disc(ctx, FX + (hash(i, 5) - 0.5) * 340 * (0.5 + q), FY - 60 - 150 * hash(i, 6) * easeOut(q), 22 + 40 * q, "#eef9ff", 5); }
    ctx.globalAlpha = 1 - seg(h, 1.0, 0.4);
    for (let i = 0; i < 9; i++) { disc(ctx, FX - 112 + 28 * i, FY + 12 - 10 * Math.sin(i * 1.3), 26 - 2 * Math.abs(i - 4), "#7fb0cd", 3); disc(ctx, FX - 112 + 28 * i, FY + 6 - 10 * Math.sin(i * 1.3), 22 - 2 * Math.abs(i - 4), "#cfe8f4", 3); disc(ctx, FX - 118 + 28 * i, FY - 2 - 10 * Math.sin(i * 1.3), 10, "#f4fdff", 3); }
    ctx.globalAlpha = 1;
  }
  sparks(ctx, t, A0 + 0.95, FX, FY - 60, { n: 46, life: 1, speed: 480, g: 800, arc: [195, 345], tones: ["#ffffff", "#d2f6ff", "#8fdcf5"], seed: 9, size: 4, wide: 200 });
};

/* L'eclair : jete de la main, trois coups en un clin d'oeil. */
B.foudre_eclair = (ctx, u, t) => {
  const from = [FOES.foudre.x + 40, FOES.foudre.y + 140], N = Math.floor(t * 30);
  for (const at of [0.5, 0.62, 0.72]) {
    const h = u - at; if (h < 0 || h > 0.14) continue;
    const a = 1 - seg(h, 0.06, 0.08), n = Math.round(at * 100);
    bolt(ctx, boltPath(from[0], from[1], HX, HY, n + (h > 0.05 ? 7 : 0), 46), 15, a);
    for (let i = 0; i < 3; i++) { const v = 0.3 + 0.2 * i, x = lerp(from[0], HX, v), y = lerp(from[1], HY, v); bolt(ctx, boltPath(x, y, x - 60 + 160 * hash(n, i), y + 80 + 70 * hash(n, i + 5), n + i, 16), 5, a); }
    add(ctx, () => { glow(ctx, HX, HY, 200, "255,220,90", 0.55 * a); glow(ctx, from[0], from[1], 120, "255,220,90", a); });
  }
  arcsOnHero(ctx, u - 0.55, N, 1.1);
  sparks(ctx, t, A0 + 0.55, HX, HY, { n: 50, life: 0.7, speed: 560, g: 800, arc: [180, 360], tones: [BOLT[3], BOLT[2], BOLT[1]], seed: 3 });
};
function arcsOnHero(ctx, h, N, life) {
  if (h <= 0 || h > life) return;
  for (let i = 0; i < 5; i++) {
    if (hash(N >> 1, i) < 0.25 + 0.6 * h / life) continue;
    const m = (N >> 1) * 9 + i, x = HX + (hash(m, 1) - 0.5) * 130, y = HY + (hash(m, 2) - 0.45) * 330;
    bolt(ctx, boltPath(x, y, x + (hash(m, 3) - 0.5) * 120, y + (hash(m, 4) - 0.5) * 120, m, 14), 4, 1);
  }
}
/* La decharge : l'anneau, derriere elle, lache tous ses eclairs d'un coup. */
B.foudre_decharge = (ctx, u, t) => {
  const h = u - 0.82, N = Math.floor(t * 24), cx = FOES.foudre.x + 115, cy = FOES.foudre.y + 105;
  if (h > 0 && h < 0.5) {
    const a = 1 - seg(h, 0.2, 0.18), m = N >> 1;
    for (let i = 0; i < 6; i++) {
      const an = i / 6 * 2 * Math.PI + 0.3, x = cx + Math.cos(an) * 112, y = cy + Math.sin(an) * 112, to = [HX + (hash(i, 4) - 0.5) * 110, HY + (hash(i, 6) - 0.5) * 250], w = h < 0.1 ? 1.2 : 1;
      if (h > 0.12 && hash(m, i + 90) < 0.3) continue;
      bolt(ctx, boltPath(x, y, to[0], to[1], m * 11 + i, 44), (i % 2 ? 6 : 9) * w, a, i % 2 ? VBOLT : BOLT);
    }
    for (let i = 0; i < 4; i++) bolt(ctx, boltPath(FX - 260 + 170 * i, FY + 30 - 50 * (i % 2), HX + (hash(N >> 2, i) - 0.5) * 60, HY + 100 * (hash(N >> 2, i + 8) - 0.5), (N >> 2) * 5 + i, 26), 7, a, i % 2 ? VBOLT : BOLT);
    add(ctx, () => { glow(ctx, HX, HY, 220, "255,220,90", 0.4 * a); glow(ctx, HX, HY, 280, "150,80,255", 0.35 * a); glow(ctx, cx, cy, 190, "190,120,255", 0.7 * (1 - seg(h, 0, 0.25))); });
  }
  arcsOnHero(ctx, h, N, 1.1);
  sparks(ctx, t, A0 + 0.82, HX, HY, { n: 64, life: 0.8, speed: 600, g: 700, arc: [180, 360], tones: [BOLT[3], VIOLET[3], BOLT[1], VIOLET[2]], seed: 3, size: 4 });
};

/* ---- Le heros : il encaisse. ---- */
const TINT = { sorc_poison: "80,230,90", sorc_gel: "140,215,255", feu_poing: "255,120,30", feu_brasier: "255,110,20", givre_poing: "160,225,255", givre_avalanche: "190,235,255", foudre_eclair: "255,235,120", foudre_decharge: "255,235,120" };
for (const k in ATTACKS) if (k.startsWith("auj_")) TINT[k] = "255,82,82";
const HL = canvas(HERO.w, HERO.h);
function hero(ctx, sc, key, u, t) {
  const at = ATTACKS[key], h = at ? u - at.hit : -1;
  const jolt = h > 0 ? Math.round((key === "givre_poing" ? 22 : key.endsWith("poing") ? 16 : 8) * (1 - seg(h, 0, 0.3)) * (h < 0.05 ? h / 0.05 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero[sc], 0, 0);
  if (h > 0) {
    const zap = key.startsWith("foudre") && h < 0.45 ? (Math.floor(h * 22) % 2 ? 0.6 : 0.05) : 0, a = Math.max(zap, 0.62 * (1 - seg(h, 0.1, key === "sorc_gel" || key.startsWith("givre") ? 0.9 : 0.5)));
    const top = 72 + (key.startsWith("sorc") ? Math.round((HERO.h - 72) * (1 - climbUp(u))) : 0);   // le malefice gagne le corps par le bas
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + TINT[key] + "," + a + ")"; HL.fillRect(130, top, 240, HERO.h);
  }
  ctx.drawImage(HL.canvas, HERO.x, HERO.y + jolt);
}

function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  let a = 0;
  const h = u - at.hit;
  if (h >= 0 && h < 0.26) a = at.quake * (1 - h / 0.26);
  if (key.startsWith("sorc") && u > 0.45 && u < at.hit) a = 2;
  if (key === "givre_avalanche" && u > 0.4 && u < at.hit) a = 2.5 * seg(u, 0.4, 0.5);
  if (key === "feu_brasier" && u > 0.4 && u < at.hit) a = 2;
  if (key === "foudre_eclair" && h > 0.1 && h < 0.24) a = Math.max(a, 5);
  if (!a) return [0, 0];
  const k = Math.floor(u * 60);
  return [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
}

function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = today ? key.slice(4) : key, sc = base.startsWith("sorc") || key === "repos_poison" || key === "repos_gel" || key === "vide_s" ? "s" : "e", u = at ? t - A0 : -1;
  const [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG[sc + "_decor"], 0, 0);
  const names = Object.keys(FOES).filter((n) => FOES[n].scene === sc);
  for (const n of names) ctx.drawImage(IMG["sprites/" + n + "_ombre"], FOES[n].x, FOES[n].y);
  for (const n of names) {
    const me = at && base.startsWith(n === "sorciere" ? "sorc" : n === "givre4" ? "givre" : n);
    const dash = me && today ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0;
    ctx.save(); if (dash > 0 && u > 0) ctx.translate(0, dash);
    D[n](ctx, { t, T: Math.floor(t * FPS) / FPS + 20, u: me ? u : -1, atk: me && u >= 0 ? key : null, vide: today || key.startsWith("vide"), next: key.endsWith("gel") ? "gel" : "poison" });
    ctx.restore();
  }
  for (const n of names) ctx.drawImage(IMG["sprites/" + n + "_pile"], FOES[n].pile[0], FOES[n].pile[1]);
  if (at && A[key] && u > 0) A[key](ctx, u, t);
  hero(ctx, sc, key, u, t);
  if (at && B[key] && u > 0) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  if (at && !today && u >= at.hit && u < at.hit + 0.07) { ctx.fillStyle = "rgba(255,250,235," + 0.22 * (1 - (u - at.hit) / 0.07) + ")"; ctx.fillRect(-20, -20, 1960, 1120); }
  ctx.drawImage(IMG[sc + "_ui"], 0, 0);
  if (at) floating(ctx, t, A0 + at.hit, at.value, 1110, 700, "#f87171", 38);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
