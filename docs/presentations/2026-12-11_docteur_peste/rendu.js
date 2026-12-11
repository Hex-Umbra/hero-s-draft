/* Le moteur de la maquette du Docteur de la peste (P-56, 2026-12-11), sur son sprite livre. Au repos, son encensoir
   balance et son miasme coule ; ce qui bouge annonce le prochain coup. Scenes : "vide" (le sprite d'aujourd'hui),
   "repos_miasme", "repos_canne", "miasme", "canne", et les deux attaques telles que le jeu les montre ("auj_..."). */
window.EnnemisRendu = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
const FOE = { x: 884, y: 226, w: 152, h: 316 };
const FPS = 12, A0 = 0.9;
const MIASMA = ["#262b12", "#4c5525", "#7b8538", "#a9ae58", "#d8d695"];   // un jaune-vert malade, loin du vert vif du poison
/* Le coup de chaque attaque, en secondes depuis le debut de l'action ; [value] : ce que le heros perd a l'acte 16. */
const ATTACKS = {
  miasme: { hit: 0.95, quake: 9, value: "-94", cycle: 4.2 },
  canne: { hit: 0.58, quake: 12, value: "-122", cycle: 3.2 },
};
/* "auj_<attaque>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) ATTACKS["auj_" + k] = { hit: 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
const CYCLES = { vide: 4, repos_miasme: 60, repos_canne: 60 };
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

/* ---- Les images, et ce qu'on decoupe dans le sprite : l'encensoir et sa chaine, la canne. ---- */
const IMG = {}, CUT = {};
const NAMES = ["d_decor", "d_heros", "d_ui", "sprites/docteur", "sprites/docteur_ombre", "sprites/docteur_pile", "sprites/docteur_pile_canne"];
function prepare() {
  const w = FOE.w, h = FOE.h, c = canvas(w, h, true); c.drawImage(IMG["sprites/docteur"], 0, 0);
  const d = c.getImageData(0, 0, w, h).data, part = { body: new Uint8ClampedArray(d), censer: new Uint8ClampedArray(w * h * 4), cane: new Uint8ClampedArray(w * h * 4) };
  for (let i = 0; i < w * h; i++) {
    const x = i % w, y = i / w | 0, to = x >= 123 && y >= 187 ? part.censer : x < 30 && y >= 167 ? part.cane : null;
    if (!to || !d[4 * i + 3]) continue;
    for (let k = 0; k < 4; k++) to[4 * i + k] = d[4 * i + k];
    part.body[4 * i + 3] = 0;
  }
  for (const k in part) { const p = canvas(w, h); p.putImageData(new ImageData(part[k], w, h), 0, 0); CUT[k] = p.canvas; }
  CUT.caneRows = []; // ligne par ligne, ou se trouve la canne : elle se redessine droite, en perspective
  for (let y = 167; y < 303; y++) { let lo = w, hi = -1; for (let i = 0; i < 30; i++) if (part.cane[4 * (y * w + i) + 3] > 40) { lo = Math.min(lo, i); hi = i; } CUT.caneRows.push(hi < 0 ? null : [lo, hi - lo + 1]); }
  const g = canvas(HERO.w, HERO.h); g.drawImage(IMG.d_heros, -HERO.x, -HERO.y); CUT.hero = g.canvas;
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
const A = {}, B = {};
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const path = (p0, p1, p2, u) => [(1 - u) ** 2 * p0[0] + 2 * u * (1 - u) * p1[0] + u * u * p2[0], (1 - u) ** 2 * p0[1] + 2 * u * (1 - u) * p1[1] + u * u * p2[1]];
/* ---- La fumee : des bouffees [x, y, r, force] versees dans une grille de gros pixels, trouees par un bruit qui coule. ---- */
const SB = canvas(16, 16);
function smoke(ctx, puffs, p, T, pal, o) {
  if (!puffs.length) return;
  o = o || {};
  let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
  for (const [x, y, r] of puffs) { x0 = Math.min(x0, x - r); y0 = Math.min(y0, y - r); x1 = Math.max(x1, x + r); y1 = Math.max(y1, y + r); }
  x0 = Math.floor(x0 / p) * p; y0 = Math.floor(y0 / p) * p;
  const w = Math.ceil((x1 - x0) / p) + 1, h = Math.ceil((y1 - y0) / p) + 1, D = new Float32Array(w * h), P = pal.map(rgb), g = o.grain || 9;
  if (w < 2 || h < 2 || w * h > 400000) return;
  for (const [x, y, r, a] of puffs) {
    const X = (x - x0) / p, Y = (y - y0) / p, R = r / p;
    for (let j = Math.max(0, Math.floor(Y - R)); j <= Math.min(h - 1, Y + R); j++) for (let i = Math.max(0, Math.floor(X - R)); i <= Math.min(w - 1, X + R); i++) {
      const d = ((i - X) ** 2 + (j - Y) ** 2) / (R * R); if (d < 1) D[j * w + i] += a * (1 - d) * (1 - d);
    }
  }
  const im = SB.createImageData(w, h), ox = x0 / p, oy = y0 / p, V = new Float32Array(w * h);
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    const d = D[j * w + i]; if (d < 0.06) continue;
    const fx = (o.fx || 0) * T, fy = (o.fy === undefined ? 0.8 : o.fy) * T, X = (i + ox) / g, Y = (j + oy) / g * 1.5;
    const wx = noise(X * 0.7 + 3 + fx, Y * 0.7 + fy * 0.7), wy = noise(X * 0.7 + 31, Y * 0.7 + 9 + fy * 0.7);   // le bruit se tord : des volutes, pas des boules
    const n = fbm(X + 2.6 * wx + fx, Y + 2.2 * wy + fy);
    V[j * w + i] = o.soft ? cl(Math.min(0.85, d) * 0.95 + (n - 0.5) * 1.35 * Math.min(1, d * 2.5) - 0.12) : Math.min(1, d) * cl((n - 0.24) * 2.3);
  }
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    const v = V[j * w + i]; if (v < 0.13) continue;
    const b = j > 1 && i > 1 ? V[(j - 2) * w + i - 2] : 0, s = o.soft ? v * 0.7 + (v - b) * 1.1 : v * 0.82 + (v - b) * 0.55;     // la lumiere vient d'en haut a gauche
    const tone = v < 0.18 ? 0 : s > 0.92 ? 4 : s > 0.66 ? 3 : s > 0.36 ? 2 : 1, k = 4 * (j * w + i), q = P[tone];
    im.data[k] = q[0]; im.data[k + 1] = q[1]; im.data[k + 2] = q[2]; im.data[k + 3] = 255 * Math.min(o.max || 0.85, 0.26 + 0.8 * v) * (o.a === undefined ? 1 : o.a);
  }
  if (SB.canvas.width < w || SB.canvas.height < h) { SB.canvas.width = Math.max(SB.canvas.width, w); SB.canvas.height = Math.max(SB.canvas.height, h); }
  SB.clearRect(0, 0, SB.canvas.width, SB.canvas.height); SB.putImageData(im, 0, 0);
  ctx.save(); ctx.imageSmoothingEnabled = false; ctx.drawImage(SB.canvas, 0, 0, w, h, x0, y0, w * p, h * p); ctx.restore();
}

/* ---- Le Docteur. ---- */
const F = FOE, HAND = [F.x + 134, F.y + 184], BALL = 62, CANE = [F.x + 18, F.y + 168], GY = F.y + 302;
/* L'encensoir : l'angle de sa chaine, en degres ; positif, il va vers la gauche de l'ecran. */
const REST = (t) => 7 * Math.sin(t * 2.2);
function swing(key, u, t) {
  if (key !== "miasme" || u < 0) return REST(t);
  if (u < 0.36) return lerp(REST(A0), -72, easeOut(u / 0.36));
  if (u < 0.52) return lerp(-72, 88, easeIn((u - 0.36) / 0.16));
  const q = u - 0.52;
  return 88 * Math.exp(-2.1 * q) * Math.cos(6.2 * q) + REST(t) * seg(q, 1.2, 0.8);
}
const globe = (key, t) => { const a = swing(key, t - A0, t) * Math.PI / 180; return [HAND[0] - Math.sin(a) * BALL, HAND[1] + Math.cos(a) * BALL]; };
/* Ce qui fume au repos : la fumee lourde coule du globe et rampe a ses pieds ; un filet monte jusqu'au bec. */
function plume(key, t, force, heavy) {
  const back = [], front = [], thread = [], u = ATTACKS[key] ? t - A0 : -1, N0 = Math.floor(t / 0.1);
  for (let n = N0 - 30; n <= N0; n++) {
    const born = n * 0.1, q = (t - born) / 3; if (q <= 0 || q >= 1) continue;
    const g = globe(key, born), r1 = hash(n, 1), r2 = hash(n, 2), dir = n % 3 === 0 ? 1 : -1;
    const fall = cl(q * 3.2), y = lerp(g[1] - 4, GY - 4 - 12 * r1, easeIn(fall)), slide = q > 0.25 ? easeOut((q - 0.25) / 0.75) : 0;
    const x = g[0] + (r2 - 0.5) * 14 + dir * slide * (dir < 0 ? 60 + 110 * r2 : 30 + 50 * r2);
    (n % 2 ? front : back).push([x, y, lerp(9, 30, q) * (0.8 + 0.4 * r1), force * Math.sin(Math.PI * Math.min(1, q * 0.92 + 0.08)) * 0.95]);
  }
  for (let i = 0; i < 10; i++) { // la nappe au sol, toujours la
    const q = (t * 0.07 + hash(i, 5)) % 1, x = F.x + lerp(-40, 175, q) + 8 * Math.sin(t + i);
    (i % 2 ? front : back).push([x, GY - 2 + 5 * hash(i, 6) - (i % 2 ? 0 : 8), 20 + 14 * hash(i, 7), 0.62 * force * Math.sin(Math.PI * q)]);
  }
  if (heavy > 0) for (let n = N0 * 3 - 54; n <= N0 * 3 + 3; n++) {
    const born = n * 0.0333, q = (t - born) / 1.8; if (q <= 0 || q >= 1) continue;
    const g = globe(key, born), p = path([g[0], g[1] - 18], [F.x + 168, F.y + 120], [F.x + 94, F.y + 76], q);
    thread.push([p[0] + 5 * Math.sin(q * 9 - t * 2.4), p[1], lerp(10, 7, q), 0.5 * heavy * Math.sin(Math.PI * q) ** 0.5]);
  }
  return { back, front, thread };
}
function doctor(ctx, key, t, today) {
  const u = ATTACKS[key] ? t - A0 : -1, T = Math.floor(t * FPS) / FPS + 20, on = !today;
  if (today || key.startsWith("vide")) { ctx.drawImage(IMG["sprites/docteur"], F.x, F.y); return; }
  const canne = key === "repos_canne" || key === "canne", mi = key === "miasme" && u > 0;
  const boil = mi ? 1 + 0.5 * bump(u, 0, 0.7) - 0.75 * seg(u, 0.5, 0.2) * (1 - seg(u, 1.6, 0.8)) : 1;
  const pl = plume(key, t, (canne ? 0.5 : 1) * boil, canne ? 0 : boil), ts = Math.floor(t * FPS) / FPS;
  smoke(ctx, pl.back, 2, T, MIASMA, { fx: 0.4, fy: 0.5, a: 0.85 });
  // le bras de l'encensoir suit la chaine ; le corps se penche un peu quand il frappe
  const eye = canne ? 0.18 + 0.1 * Math.sin(t * 2) : mi ? 0.9 * (1 - seg(u, 1.0, 0.6)) + 0.35 : 0.4 + 0.2 * Math.sin(t * 2.2);
  const dy = mi ? Math.round(-5 * bump(u, 0, 0.45) + 5 * bump(u, 0.44, 0.3)) : key === "canne" && u > 0 ? Math.round(-5 * bump(u, 0.05, 0.42) + 8 * bump(u, 0.44, 0.4)) : 0;
  const y = F.y + dy;
  // la canne : elle toque au sol quand elle annonce le coup, et quitte sa main pendant qu'elle frappe
  const beat = (t % 1.5), tap = key === "repos_canne" || (key === "canne" && u < 0) ? (beat < 0.22 ? -13 * easeOut(beat / 0.22) : beat < 0.3 ? -13 * (1 - easeIn((beat - 0.22) / 0.08)) : 0) : 0;
  const away = key === "canne" && u > 0 && u < 1.12;
  lit(ctx, { x: F.x, y }, (c) => { if (!away) c.drawImage(CUT.cane, 0, Math.round(tap) - dy); c.drawImage(CUT.body, 0, 0); }, [
    [73, 42, 11, "215,240,130", eye], [89, 42, 9, "215,240,130", eye], [134, 246, 60, "190,200,90", 0.16 * boil], [91, 66, 30, "200,215,120", 0.12 * boil]]);
  const gl = tap < -4 || key === "repos_canne" ? 0.5 : 0; if (gl) add(ctx, () => glow(ctx, CANE[0], CANE[1] + 4, 22, "255,200,120", 0.35 * gl));
  if ((key === "repos_canne" || (key === "canne" && u < 0)) && beat > 0.28) { // le toc : un peu de poussiere, un cercle plat
    const q = (beat - 0.28) / 0.5; if (q < 1) { ring(ctx, F.x + 22, GY, 4 + 30 * easeOut(q), 0.3, 2, "#d9d3bd", 0.8 * (1 - q)); sparks(ctx, beat, 0.28, F.x + 22, GY - 2, { n: 9, life: 0.45, speed: 70, g: 160, arc: [200, 340], tones: ["#d9d3bd", "#a39a7c"], seed: 4, size: 2 }); }
  }
  // l'encensoir : sa chaine tourne autour de sa main
  const a = swing(key, u, mi ? t : ts);
  ctx.save(); ctx.translate(HAND[0], HAND[1] + dy); ctx.rotate(a * Math.PI / 180); ctx.drawImage(CUT.censer, -134, -184); ctx.restore();
  const g = globe(key, mi ? t : ts);
  add(ctx, () => glow(ctx, g[0], g[1] + dy, 26, "200,215,90", 0.34 * boil * (0.8 + 0.2 * noise(T * 5, 4))));
  smoke(ctx, pl.thread, 2, T, MIASMA, { fx: 0, fy: 2.4, grain: 5, a: 0.9 });
  smoke(ctx, pl.front, 2, T, MIASMA, { fx: -0.4, fy: 0.5, a: 0.9 });
  if (on) for (let i = 0; i < 9; i++) { // des spores, en suspens dans la fumee
    const life = 1.8 + hash(i, 4), q0 = (t + 9 + i * 0.4) / life, n = Math.floor(q0), q = q0 - n;
    ctx.globalAlpha = Math.sin(Math.PI * q) * (canne ? 0.5 : 1); ctx.fillStyle = MIASMA[4]; const z = hash(n, i) > 0.6 ? 3 : 2;
    ctx.fillRect(Math.round(F.x - 20 + 190 * hash(n, i + 3) + 8 * Math.sin(q * 6 + i)), Math.round(GY - 14 - 70 * q - 30 * hash(n, i + 8)), z, z);
  }
  ctx.globalAlpha = 1;
}

/* Le miasme : le globe est lance de l'autre cote, son nuage roule sur le heros, se referme sur lui, puis le ronge. */
const MI = 0.95;
function cloud(u, front) {
  const out = [];
  for (let i = 0; i < 46; i++) {
    const t0 = 0.42 + 0.12 * hash(i, 1), v = seg(u, t0, 0.5); if (v <= 0) continue;
    const g = globe("miasme", A0 + t0), an0 = hash(i, 2) * 6.283, turn = an0 + 2.1 * Math.max(0, u - 0.7), hh = hash(i, 3);
    const sq = 1 - 0.34 * bump(u, MI - 0.05, 0.22) + 0.22 * easeOut(seg(u, MI + 0.12, 0.5)), rise = 46 * seg(u, MI + 0.3, 1.1);
    const z = Math.sin(turn); if ((z > 0) !== front) continue;
    const end = [FX + Math.cos(turn) * (70 + 62 * hash(i, 4)) * sq, FY - 6 - hh * 270 * lerp(0.35, 1, seg(u, 0.74, 0.24)) * (0.8 + 0.2 * sq) + 22 * z - rise];
    const p = path(g, [lerp(g[0], FX, 0.35) - 60 + 150 * (hash(i, 5) - 0.5), FY - 330 + 130 * hash(i, 7)], end, easeIn(v) * 0.35 + v * 0.65);
    const die = seg(u, MI + 0.42 + 0.35 * hash(i, 6), 0.65);
    out.push([p[0], p[1], lerp(18, 62 + 28 * hash(i, 8), v) * (1 + 0.25 * die), (front ? 0.5 : 0.9) * Math.min(1, v * 5) * (1 - die)]);
  }
  return out;
}
A.miasme = (ctx, u, t) => {
  const T = Math.floor(t * FPS) / FPS, h = u - MI, fog = seg(u, 0.6, 0.3) * (1 - seg(h, 0.7, 0.7));
  if (fog > 0) { ctx.save(); ctx.globalAlpha = 0.5 * fog; ctx.fillStyle = "#23260f"; ctx.beginPath(); ctx.ellipse(FX, FY + 4, 170 * easeOut(fog), 40 * easeOut(fog), 0, 0, 6.29); ctx.fill(); ctx.restore(); }
  smoke(ctx, cloud(u, false), 3, T, MIASMA, { fx: 0.3, fy: 1.5, grain: 13, soft: 1 });
};
B.miasme = (ctx, u, t) => {
  const T = Math.floor(t * FPS) / FPS, h = u - MI;
  // la trainee du globe pendant qu'il passe
  const tr = []; for (let i = 0; i < 24; i++) { const at = 0.1 + 0.02 * i, q = (u - at) / 0.55; if (q <= 0 || q >= 1) continue; const g = globe("miasme", A0 + at); tr.push([g[0] + 10 * (hash(i, 2) - 0.5), g[1] + 24 * q, lerp(10, 26, q), 0.9 * (1 - q)]); }
  smoke(ctx, tr, 2, T, MIASMA, { fy: 1.2 });
  smoke(ctx, cloud(u, true), 3, T, MIASMA, { fx: -0.3, fy: 1.5, grain: 13, max: 0.66, soft: 1 });
  if (h > 0) {
    ring(ctx, FX, FY, 40 + 230 * easeOut(seg(h, 0, 0.4)), 0.28, 7, MIASMA[3], 1 - seg(h, 0.1, 0.3));
    add(ctx, () => glow(ctx, HX, HY, 260, "190,200,80", 0.28 * (1 - seg(h, 0, 0.3))));
    for (let i = 0; i < 16; i++) { // la bourrasque chassee sur les cotes
      const q = h / (0.45 + 0.25 * hash(i, 3)); if (q >= 1) continue; const s = i % 2 ? 1 : -1;
      smokeDot.push([FX + s * (60 + 210 * easeOut(q) * (0.5 + 0.5 * hash(i, 4))), FY - 4 - 22 * hash(i, 5) - 18 * q, 16 + 26 * q, 0.85 * (1 - q)]);
    }
    smoke(ctx, smokeDot, 3, T, MIASMA, {}); smokeDot.length = 0;
    sparks(ctx, t, A0 + MI, HX, HY, { n: 46, life: 0.9, speed: 430, g: 500, arc: [180, 360], tones: [MIASMA[4], MIASMA[3], MIASMA[2]], seed: 6, size: 4, wide: 120 });
    decay(ctx, h);
  }
};
const smokeDot = [];
/* Les deux affaiblissements : des fleches qui descendent de la tete aux pieds, violettes (Faiblesse) et orange (Vulnerable). */
function decay(ctx, h) {
  for (let i = 0; i < 16; i++) {
    const q = (h - 0.12 - 0.055 * i) / 0.75; if (q <= 0 || q >= 1) continue;
    const x = Math.round(HX - 12 + (i % 2 ? 1 : -1) * (28 + 76 * hash(i, 41))), y = Math.round(HY - 120 + 270 * easeIn(q)), c = i % 2 ? "#e040fb" : "#ff6e40", z = 4;
    ctx.globalAlpha = Math.min(1, 6 * q) * (1 - easeIn(q));
    for (const [cc, o] of [["#16101c", 3], [c, 0]]) { ctx.fillStyle = cc; for (let k = 0; k < 4; k++) { ctx.fillRect(x - k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); ctx.fillRect(x + k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); } }
  }
  ctx.globalAlpha = 1;
}

/* La canne : il la ramene en arriere, puis elle part tout droit sur le heros, le bas en avant, et revient par le meme
   chemin. Elle se dessine en perspective : le bas, plus pres du joueur, est plus gros que la tete. */
const CA = 0.58;
const TO = [HX + 4, 722], LINE = Math.hypot(TO[0] - CANE[0], TO[1] - CANE[1]), DIR = [(TO[0] - CANE[0]) / LINE, (TO[1] - CANE[1]) / LINE];
function canePose(u) {
  const back = easeInOut(seg(u, 0.02, 0.34)), go = u < CA ? seg(u, CA - 0.13, 0.13) ** 1.6 : 1 - easeInOut(seg(u, CA + 0.16, 0.34)), k = u < CA ? back : 1 - easeOut(seg(u, CA + 0.4, 0.14));
  const tip = lerp(134 - 74 * k, LINE, go), len = lerp(134, 300, go);       // en pixels, le long de la ligne qui va de sa main au heros
  return { tip, len, s0: lerp(1, 1.5, go), s1: lerp(lerp(1, 1.5, back), 5, go), k, go };
}
const onLine = (d) => [CANE[0] + DIR[0] * d, CANE[1] + DIR[1] * d];
function drawCane(ctx, p, al, jx) {
  const head = onLine(p.tip - p.len), rest = Math.atan2(5, 134), an = lerp(-rest, -Math.atan2(DIR[0], DIR[1]), p.k);
  ctx.save(); ctx.globalAlpha *= al; ctx.imageSmoothingEnabled = false; ctx.translate(Math.round(lerp(CANE[0], head[0], p.k) + (jx || 0)), Math.round(lerp(CANE[1], head[1], p.k))); ctx.rotate(an);
  const g = (v) => p.len * (p.s0 * v + (p.s1 - p.s0) * v * v / 2) / ((p.s0 + p.s1) / 2);      // plus pres, les lignes s'espacent
  for (let r = 0; r < 136; r++) {
    const y0 = Math.round(g(r / 136)), y1 = Math.round(g((r + 1) / 136)); if (y1 <= y0) continue;
    const z = lerp(p.s0, p.s1, r / 136);
    const row = CUT.caneRows[r]; if (!row) continue;
    const ww = Math.round(row[1] * z), X = -Math.round(ww / 2);
    if (p.go > 0.2 && al === 1) { ctx.fillStyle = "rgba(226,214,176,.5)"; ctx.fillRect(X - 2, y0, ww + 4, y1 - y0); }
    ctx.drawImage(CUT.cane, row[0], 167 + r, row[1], 1, X, y0, ww, y1 - y0);
  }
  ctx.restore();
}
A.canne = (ctx, u) => { const h = u - CA; if (h > 0) cracks(ctx, FX, FY, 150, 1 - seg(h, 0.7, 0.5), "#d9d3bd", 6, 0.3); };
B.canne = (ctx, u, t) => {
  const h = u - CA;
  if (u < 1.12) {
    const p = canePose(u);
    if (h < 0 && p.go > 0) { // les traits de vitesse, et les images qui trainent
      ctx.save(); ctx.strokeStyle = "#f3ecd2"; ctx.lineWidth = 4;
      for (let i = 0; i < 6; i++) { const o = (i - 2.5) * 22, n = [-DIR[1], DIR[0]], [x0, y0] = onLine(Math.max(40, p.tip - 150 - 70 * hash(i, 8))), [x1, y1] = onLine(p.tip - 20 - 50 * hash(i, 9)); if (y1 < y0 + 20) continue; ctx.globalAlpha = 0.55; ctx.beginPath(); ctx.moveTo(x0 + n[0] * o * 0.7, y0 + n[1] * o * 0.7); ctx.lineTo(x1 + n[0] * o, y1 + n[1] * o); ctx.stroke(); }
      ctx.restore();
    }
    if (h < 0.05 && p.go > 0) for (let i = 4; i > 0; i--) drawCane(ctx, canePose(Math.min(u, CA) - 0.016 * i), 0.15 * (1 - seg(h, 0, 0.05)));
    const jx = h < 0 && p.go === 0 && u > 0.2 ? 2.5 * (hash(Math.floor(u * 40), 5) - 0.5) : h > 0 && h < 0.16 ? Math.round(5 * Math.sin(h * 75) * (1 - h / 0.16)) : 0;
    drawCane(ctx, p, 1, jx);
    const [tx, ty] = onLine(p.tip), gl = h < 0 ? bump(u, 0.24, 0.2) : 0; // le bas de la canne brille juste avant de partir
    if (gl > 0.05) { add(ctx, () => glow(ctx, tx + jx, ty, 34, "255,205,130", 0.7 * gl)); const R = Math.round(20 * gl); ctx.fillStyle = "#fff6dc"; ctx.fillRect(Math.round(tx + jx) - R, Math.round(ty) - 1, 2 * R, 3); ctx.fillRect(Math.round(tx + jx) - 1, Math.round(ty) - R, 3, 2 * R); }
    if (h < 0 && p.go > 0) add(ctx, () => glow(ctx, tx, ty, 60, "255,205,130", 0.6));
  }
  if (h > 0) {
    const [IX, IY] = TO;
    add(ctx, () => { glow(ctx, IX, IY, 200, "255,200,120", 0.4 * (1 - seg(h, 0, 0.22))); });
    ctx.save(); ctx.globalAlpha = 0.9 * (1 - seg(h, 0.03, 0.1)); ctx.fillStyle = "#fff8e0"; // l'etoile du choc, a la pointe
    for (let i = 0; i < 10; i++) { const an = i / 10 * 6.283 + 0.3, L = (i % 2 ? 78 : 140) * easeOut(seg(h, 0, 0.1)); ctx.beginPath(); ctx.moveTo(IX + Math.cos(an) * L, IY + Math.sin(an) * L); ctx.lineTo(IX + Math.cos(an + 1.5) * 13, IY + Math.sin(an + 1.5) * 13); ctx.lineTo(IX + Math.cos(an - 1.5) * 13, IY + Math.sin(an - 1.5) * 13); ctx.fill(); } ctx.restore();
    ring(ctx, IX, IY, 20 + 130 * easeOut(seg(h, 0, 0.3)), 0.85, 6, "#f3ecd2", 1 - seg(h, 0.08, 0.22));
    ring(ctx, FX, FY, 30 + 220 * easeOut(seg(h, 0.04, 0.35)), 0.3, 7, "#e8dfbf", 1 - seg(h, 0.12, 0.25));
    sparks(ctx, t, A0 + CA, IX, IY, { n: 54, life: 0.8, speed: 600, g: 900, arc: [0, 360], tones: ["#fff8e0", "#e0b872", "#8a6a44"], seed: 7, size: 4, wide: 30 });
    for (let i = 0; i < 12; i++) { const q = cl(h / (0.5 + 0.3 * hash(i, 4))); if (q >= 1) continue; ctx.globalAlpha = 0.4 * (1 - q); disc(ctx, FX + (i % 2 ? 1 : -1) * (30 + 170 * easeOut(q) * hash(i, 5)), FY - 6 - 24 * q * hash(i, 6), 10 + 18 * q, "#a79e86", 4); }
    ctx.globalAlpha = 1;
  }
};
const easeInOut = (u) => u * u * (3 - 2 * u);

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h);
function hero(ctx, key, u) {
  const at = ATTACKS[key], h = at ? u - at.hit : -1, today = key.startsWith("auj_"), mi = key === "miasme";
  const jolt = h > 0 ? Math.round((key === "canne" ? 22 : 8) * (1 - seg(h, 0, 0.3)) * (h < 0.05 ? h / 0.05 : 1)) : 0;
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) {
    const a = mi ? 0.42 * (1 - seg(h, 0.7, 0.8)) : (today ? 0.62 : 0.4) * (1 - seg(h, 0.04, 0.3));
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : mi ? "150,165,50" : "255,235,200") + "," + a + ")"; HL.fillRect(130, 72, 240, HERO.h);
  }
  ctx.drawImage(HL.canvas, HERO.x, HERO.y + jolt);
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const h = u - at.hit; let a = 0;
  if (h >= 0 && h < 0.26) a = at.quake * (1 - h / 0.26);
  if (key === "miasme" && u > 0.62 && h < 0) a = 1.5;
  if (!a) return [0, 0];
  const k = Math.floor(u * 60);
  return [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
}
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = today ? key.slice(4) : key, u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.d_decor, 0, 0); ctx.drawImage(IMG["sprites/docteur_ombre"], F.x, F.y);
  const dash = today && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0;
  ctx.save(); ctx.translate(0, dash); doctor(ctx, key, t, today); ctx.restore();
  const c = base === "canne" || base === "repos_canne"; ctx.drawImage(IMG["sprites/docteur_pile" + (c ? "_canne" : "")], c ? 872 : 853, 83);
  if (at && A[key] && u > 0) A[key](ctx, u, t);
  hero(ctx, key, u);
  if (at && B[key] && u > 0) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  if (at && !today && u >= at.hit && u < at.hit + 0.07) { ctx.fillStyle = "rgba(255,250,235," + 0.2 * (1 - (u - at.hit) / 0.07) + ")"; ctx.fillRect(-20, -20, 1960, 1120); }
  ctx.drawImage(IMG.d_ui, 0, 0);
  if (at) floating(ctx, t, A0 + at.hit, at.value, 1110, 700, "#f87171", 38);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOE };
})();
