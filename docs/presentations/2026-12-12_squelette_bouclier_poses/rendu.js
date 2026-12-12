/* Le moteur de l'essai des poses repeintes (P-56, 2026-12-12) : l'Epee du Squelette. C'est le moteur de la reprise
   des quatre autres du tier 2 (B263), ou une seule chose change : pendant l'Epee, le bras droit et l'epee ne sont
   plus des pieces decoupees que le code tourne et retourne. Ce sont deux poses, l'elan et le coup, montees par le
   code depuis la figure du Squelette, repeintes par Z-Image et elusarca, puis remises sur la grille et la palette du
   sprite livre (art_src/tools/creature_squelette_epee_poses.py, poses_vers_maquette.py). Le corps reste le sprite
   livre, vivant comme en B263 ; le bond, l'ecrasement, l'arret sur image et les marques du coup sont ceux de B263.
   Scenes : "vide" (aujourd'hui), "repos", une par action, et "auj_..." (l'action, aujourd'hui). */
window.EnnemisRendu = (() => {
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
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
const BLOOD = ["#ffc0a8", "#ff5a50", "#b3202c"];
const BILE = ["#1c260b", "#48611a", "#7f9d2b", "#b9d04f", "#eff6b4"];
const STEEL = ["#15407d", "#2f7fe0", "#7cc0ff", "#e8f6ff"];
const SMOKE = ["#16141c", "#2e2a38", "#524c60"];
const CLAY = ["#26130d", "#5c3826", "#95633f", "#cf9c66", "#ecc88f"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [stop] : la duree de l'arret sur image, apres
   le coup ; [hit2], [stop2] : le second coup ; [pre] : un arret sans degats, avant le coup (les poings du Golem au sol) ;
   [hold] : il repart ; [home] : il est revenu ; [state] : l'etat pose et son nombre. Tous, sauf [stop], dans le temps
   de l'action, qui s'arrete pendant les arrets. */
const ATTACKS = {
  bouclier: { who: "squelette", go: 0.36, land: 0.54, hit: 0.6, stop: 0.12, hold: 0.8, home: 1.35, quake: 8, value: "-18", state: ["weakness", "1"], cycle: 3.9 },
  epee: { who: "squelette", go: 0.36, land: 0.54, hit: 0.66, stop: 0.13, hold: 0.86, home: 1.4, quake: 8, value: "-22", cycle: 3.7 },
  brise: { who: "voleur", go: 0.4, land: 0.56, hit: 0.48, stop: 0.1, hold: 0.9, home: 1.45, quake: 6, shield: "🛡️ -18", cycle: 3.7 },
  ombre: { who: "voleur", go: 0.2, land: 0.46, hit: 0.64, stop: 0.12, hold: 0.8, home: 1.2, quake: 6, value: "-13", cycle: 3.6 },
  pierres: { who: "golem", self: 1, go: 0.2, land: 1, hit: 99, hold: 1.1, home: 1.4, quake: 0, cycle: 4.4 },
  poings: { who: "golem", go: 0.46, land: 0.56, pre: [0.56, 0.05], hit: 0.76, stop: 0.14, hold: 1, home: 1.35, quake: 9, value: "-26", cycle: 3.9 },
  bile: { who: "zombie", go: 0.42, land: 0.56, hit: 0.58, stop: 0.1, hold: 0.86, home: 1.2, quake: 5, value: "-11", state: ["poison", "2"], cycle: 3.9 },
  griffes: { who: "zombie", go: 0.4, land: 0.56, hit: 0.62, stop: 0.06, hit2: 0.7, stop2: 0.11, hold: 0.84, home: 1.4, quake: 8, value: "-15", state: ["poison", "1"], cycle: 3.8 },
};
/* "auj_<action>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) { const a = ATTACKS[k]; ATTACKS["auj_" + k] = { who: a.who, self: a.self, hit: a.self ? 99 : 0.2, quake: 0, value: a.value, shield: a.shield, cycle: a.cycle }; }
const CYCLES = { vide: 4, repos: 60 };
for (const k in ATTACKS) CYCLES[k] = ATTACKS[k].cycle;
const TIMES = { A0, ATTACKS };
/* L'arret sur image : a chaque coup, le temps de l'action s'arrete [stop] secondes, puis reprend. [hurts] : 1 si le
   coup touche le heros. */
const hitsOf = (at) => !at || !at.stop ? [] : [...(at.pre ? [[at.pre[0], at.pre[1], 0]] : []), [at.hit, at.stop, 1], ...(at.hit2 ? [[at.hit2, at.stop2, 1]] : [])];
function held(at, r) { let u = r; for (const [hit, s] of hitsOf(at)) { if (u <= hit) break; u = u < hit + s ? hit + 0.0005 : u - s; } return u; }
/* Les coups, en temps reel : [quand, combien de temps l'action s'arrete, s'il touche le heros]. */
function blows(at) { let late = 0; return hitsOf(at).map(([hit, s, hurts]) => { const b = [hit + late, s, hurts]; late += s; return b; }); }
const hurts = (at) => blows(at).filter((b) => b[2]);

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
const ARM = new Uint8Array(183 * 316);     // le bras droit, hors de l'epee : lu dans sprites/squelette_epee_bras.png
const SHIELD = new Uint8Array(183 * 316);  // le bras gauche et le bouclier : lus dans sprites/squelette_bouclier_bras.png
const POSE = { epee: [90, 16], bouclier: [52, 16] };   // ou le sprite livre tombe dans le canevas des poses de chaque action
const FACE = [242, 160];                   // le centre du bouclier de face, dans le canevas des poses du Bouclier : il grossit autour
const PIECES = {
  squelette: {
    arm: { at: [0, 0], has: (x, y) => ARM[y * 183 + x] === 1 },
    sword: { at: [30, 137], has: (x, y) => y < 175 && (x < 40 || (x < 53 && y < 125)) },
    shield: { at: [154.5, 163], has: (x, y) => SHIELD[y * 183 + x] === 1 },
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
const NAMES = ["q_decor", "q_heros", "q_heros_armure", "q_ui", "sprites/golem_pile_armure", "sprites/squelette_epee_bras", "sprites/squelette_epee_elan", "sprites/squelette_epee_coup", "sprites/squelette_bouclier_bras", "sprites/squelette_bouclier_elan", "sprites/squelette_bouclier_coup", "sprites/squelette_bouclier_coup_piece"];
for (const n in FOES) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre", "sprites/" + n + "_pile");
function picture(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
function prepare() {
  { const c = canvas(183, 316, true); c.drawImage(IMG["sprites/squelette_epee_bras"], 0, 0); const d = c.getImageData(0, 0, 183, 316).data, sword = PIECES.squelette.sword.has; for (let y = 0; y < 316; y++) for (let x = 0; x < 183; x++) ARM[y * 183 + x] = d[4 * (y * 183 + x) + 3] > 127 && !sword(x, y) ? 1 : 0; }
  { const c = canvas(183, 316, true); c.drawImage(IMG["sprites/squelette_bouclier_bras"], 0, 0); const d = c.getImageData(0, 0, 183, 316).data; for (let i = 0; i < 183 * 316; i++) SHIELD[i] = d[4 * i + 3] > 127 ? 1 : 0; }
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
function floating(ctx, t, t0, text, x, y, color, size) {
  const u = t - t0;
  if (u < 0 || u > 1.1) return;
  ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.7, 0.4);
  ctx.font = "700 " + size + "px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.shadowColor = "rgba(0,0,0,.9)"; ctx.shadowBlur = 4; ctx.shadowOffsetX = 2; ctx.shadowOffsetY = 2;
  ctx.fillStyle = color; ctx.fillText(text, x, y - 50 * easeOut(u / 1.1)); ctx.restore();
}
/* ---- Le geste : ou est le corps, a l'instant u de l'action. { x, y : l'ecart ; s : la taille ; q : l'ecrasement ;
   rot ; k : 0 a sa place, 1 sur le heros ; dark : 0 a 1, en silhouette ; gone : 0 a 1, disparu }. ---- */
const [HX, HY] = HERO.chest, [FX, FY] = HERO.feet;
const GOAL = {
  bouclier: { to: [842, 902], s: 1.16, arc: 40 },  // a gauche du heros : le bouclier pousse tombe sur lui
  epee: { to: [1150, 808], s: 1.14, arc: 130 },   // a droite du heros : la pointe de la lame tombe sur lui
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
  if (key === "bouclier") { // deux poses repeintes : le bouclier ramene contre lui, puis pousse devant lui, de face ; le repos avant et apres
    const end = lerp(at.hold, at.home, 0.45), name = u < 0.08 ? null : u < at.land ? "elan" : u < end ? "coup" : null;
    const grow = 1 + 0.5 * easeIn(seg(u, at.land, at.hit - at.land)) * (1 - easeInOut(seg(u, at.hold, end - at.hold)));   // le bouclier de face grossit au coup, et revient
    return name ? { arm: {}, sword: {}, pose: { name, grow: name === "coup" ? grow : 1 } } : { arm: {}, sword: {}, shield: {} };
  }
  if (key === "epee") { // l'essai : l'elan, puis le coup, deux poses repeintes ; le repos avant et apres
    const name = u < 0.08 ? null : u < at.hit - 0.04 ? "elan" : u < lerp(at.hold, at.home, 0.45) ? "coup" : null;
    return name ? { shield: {}, pose: { name } } : { shield: {}, arm: {}, sword: {} };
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
    const o = L[k];
    if (k === "pose") {      // le bras de la pose et ce qu'il tient ; la piece d'une pose, par-dessus, a sa taille du moment
      const [ox, oy] = POSE[key], piece = IMG["sprites/squelette_" + key + "_" + o.name + "_piece"];
      ctx.drawImage(IMG["sprites/squelette_" + key + "_" + o.name], -ox, -oy);
      if (piece) { ctx.save(); ctx.translate(FACE[0] - ox, FACE[1] - oy); ctx.scale(o.grow, o.grow); ctx.drawImage(piece, -FACE[0], -FACE[1]); ctx.restore(); }
      return;
    }
    const [px, py] = PIECES[n][k].at; if (o.wrist && Math.abs(o.y) > 3) bone(ctx, 60, 138, px + 8 + (o.x || 0), py + (o.y || 0)); if (o.bone > 0.05) bone(ctx, 143, 116, px + (o.x || 0), py + (o.y || 0));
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
/* ---- Les outils en gros pixels : ceux du tier 1 (B261) et des trois betes du tier 2 (B262). ---- */
/* Un trait de (x0, y0) a (x1, y1), en pixels de [z] ; [k] : son epaisseur, en pixels de [z]. */
function pline(ctx, x0, y0, x1, y1, z, color, k) {
  k = k || 1; const a = Math.round(x0 / z), b = Math.round(y0 / z), c = Math.round(x1 / z), d = Math.round(y1 / z), n = Math.max(Math.abs(c - a), Math.abs(d - b), 1), o = k >> 1;
  ctx.fillStyle = color;
  for (let i = 0; i <= n; i++) ctx.fillRect((Math.round(lerp(a, c, i / n)) - o) * z, (Math.round(lerp(b, d, i / n)) - o) * z, k * z, k * z);
}
/* Des traits qui partent d'un point : ils s'eloignent de [r0] a [r1] et raccourcissent. [q] : 0 au depart, 1 a la fin ;
   [dirs] : leurs angles, en degres. */
function dashes(ctx, x, y, q, dirs, r0, r1, len, z, color) {
  if (q <= 0 || q >= 1) return;
  const r = lerp(r0, r1, easeOut(q)), L = len * (1 - q);
  for (const d of dirs) { const a = d * Math.PI / 180; pline(ctx, x + Math.cos(a) * r, y + Math.sin(a) * r, x + Math.cos(a) * (r + L), y + Math.sin(a) * (r + L), z, color); }
}
/* Un losange plein, de [r] pixels de [z] de rayon. */
function diamond(ctx, x, y, r, z, color) {
  const X = Math.round(x / z), Y = Math.round(y / z); ctx.fillStyle = color;
  for (let j = -r; j <= r; j++) { const w = r - Math.abs(j); ctx.fillRect((X - w) * z, (Y + j) * z, (2 * w + 1) * z, z); }
}
/* Un polygone plein, en pixels de [z]. */
function pixpoly(ctx, pts, z, color) {
  let y0 = Infinity, y1 = -Infinity; for (const p of pts) { y0 = Math.min(y0, p[1]); y1 = Math.max(y1, p[1]); }
  ctx.fillStyle = color;
  for (let Y = Math.floor(y0 / z); Y <= Math.floor(y1 / z); Y++) {
    const yc = (Y + 0.5) * z, xs = [];
    for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [a, b] = pts[i], [c, d] = pts[j]; if ((b > yc) !== (d > yc)) xs.push(a + (c - a) * (yc - b) / (d - b)); }
    xs.sort((p, q) => p - q);
    for (let k = 0; k + 1 < xs.length; k += 2) { const a = Math.round(xs[k] / z), b = Math.round(xs[k + 1] / z); if (b > a) ctx.fillRect(a * z, Y * z, (b - a) * z, z); }
  }
}
/* Le contour d'un polygone, en pixels de [z]. */
function pixedge(ctx, pts, z, color, k) { pts.forEach((p, i) => { const q = pts[(i + 1) % pts.length]; pline(ctx, p[0], p[1], q[0], q[1], z, color, k); }); }
/* Un ovale en pixels de [z] ; [hollow] : son seul contour. */
function orb(ctx, x, y, rx, ry, z, color, hollow) {
  const X = Math.round(x / z), Y = Math.round(y / z), a = rx / z, b = ry / z, inner = ((a - 1.6) / a) ** 2; ctx.fillStyle = color;
  for (let j = -Math.ceil(b); j <= b; j++) for (let i = -Math.ceil(a); i <= a; i++) { const e = (i / a) ** 2 + (j / b) ** 2; if (e <= 1 && (!hollow || e > inner)) ctx.fillRect((X + i) * z, (Y + j) * z, z, z); }
}
/* Le trait d'une lame ou d'une griffe, en pixels de [z], de p0 a p1. [bend] : sa courbe ; [q] : jusqu'ou il est trace ;
   [k] : son epaisseur, en pixels de [z] ; [taper] : il s'affine aux deux bouts. */
function pslash(ctx, p0, p1, bend, q, z, color, k, taper) {
  if (q <= 0) return;
  const nx = -(p1[1] - p0[1]), ny = p1[0] - p0[0], L = Math.hypot(nx, ny), n = 10, P = (v) => { const c = bend * Math.sin(Math.PI * v); return [lerp(p0[0], p1[0], v) + nx / L * c, lerp(p0[1], p1[1], v) + ny / L * c]; };
  for (let i = 0; i < n && i / n < q; i++) { const v0 = i / n, a = P(v0), b = P(Math.min(q, (i + 1) / n)); pline(ctx, a[0], a[1], b[0], b[1], z, color, taper ? Math.max(1, Math.round(k * Math.sin(Math.PI * (v0 + 0.05)) ** 0.6)) : k); }
}
function dust(ctx, x, y, h, n, big) { // la poussiere d'un depart ou d'une chute
  for (let i = 0; i < n; i++) { const q = h / (0.35 + 0.3 * hash(i, 4)); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 0.5 * (1 - q); disc(ctx, x + (i % 2 ? 1 : -1) * (8 + (big || 46) * easeOut(q) * hash(i, 5)), y - 16 * q * hash(i, 6), 5 + 8 * q, "#a79e86", 3); }
  ctx.globalAlpha = 1;
}
/* La matiere eclate en bouffees de gros pixels. [big] : leur taille ; [tones] : le dessous, le dessus. */
function burst(ctx, x, y, h, n, R, seed, big, tones) {
  for (let s = 0; s < 2; s++) for (let i = 0; i < n; i++) {
    const q = h / (0.35 + 0.35 * hash(i, seed)); if (q <= 0 || q >= 1) continue;
    const a = hash(i, seed + 1) * 6.283, d = R * lerp(0.3, 1, easeOut(q)) * (0.4 + 0.6 * hash(i, seed + 2)), rad = big * (15 * (1 - q) + 4);
    ctx.globalAlpha = (1 - q) * (s ? 0.9 : 0.7); disc(ctx, x + Math.cos(a) * d, y + Math.sin(a) * d * 0.7 - 26 * q - (s ? rad * 0.25 : 0), rad * (s ? 0.62 : 1), tones[s], 4);
  }
  ctx.globalAlpha = 1;
}
/* Des esquilles d'os : de petits os en pixels, qui volent, tournent et retombent. */
function bones(ctx, h, x, y, n, seed, R) {
  for (let i = 0; i < n; i++) {
    const q = h / (0.5 + 0.35 * hash(i, seed)); if (q <= 0 || q >= 1) continue;
    const a = lerp(190, 350, hash(i, seed + 1)) * Math.PI / 180, v = R * (2.4 + 3.4 * hash(i, seed + 2)), X = x + (hash(i, seed + 3) - 0.5) * 60 + Math.cos(a) * v * h, Y = y + Math.sin(a) * v * h + 800 * h * h;
    const rot = hash(i, seed + 4) * 6.283 + h * (8 + 10 * hash(i, seed + 5)), L = 8 + 6 * hash(i, seed + 6), c = Math.cos(rot) * L, s = Math.sin(rot) * L;
    ctx.globalAlpha = 1 - q * q; pline(ctx, X - c, Y - s, X + c, Y + s, 3, "#2b1d18", 3); pline(ctx, X - c, Y - s, X + c, Y + s, 3, "#e6dcb0", 1);
    ctx.fillStyle = "#fffdf2"; for (const e of [-1, 1]) ctx.fillRect(Math.round((X + e * c) / 3) * 3 - 3, Math.round((Y + e * s) / 3) * 3 - 3, 6, 6);
  }
  ctx.globalAlpha = 1;
}
/* Des gouttes : elles giclent, retombent au sol et s'y etalent en une petite flaque, qui s'efface (B261). [fly] : la
   goutte et son reflet ; [pool] : la flaque, vive puis terne, et le contour. */
function drops(ctx, t, t0, x, y, n, seed, fly, pool) {
  const u = t - t0; if (u < 0) return;
  for (let i = 0; i < n; i++) {
    const a = lerp(200, 340, hash(i, seed)) * Math.PI / 180, v = 150 + 220 * hash(i, seed + 1), vx = Math.cos(a) * v, vy = Math.sin(a) * v, g = 1500;
    const x0 = x + (i % 2 ? 14 : -14), ground = FY - 6 + 22 * (hash(i, seed + 2) - 0.5), z = 6, tall = hash(i, seed + 3) > 0.5 ? 9 : 6;
    const T = (-vy + Math.sqrt(vy * vy + 2 * g * (ground - y))) / g, dry = 0.5 + 0.4 * hash(i, seed + 5);
    if (u > T + dry) continue;
    const w = Math.min(u, T), X = Math.round(x0 + vx * w), Y = Math.round(y + vy * w + 0.5 * g * w * w);
    if (u < T) { ctx.fillStyle = pool[2]; ctx.fillRect(X, Y + tall, z, 3); ctx.fillStyle = fly[0]; ctx.fillRect(X, Y, z, tall); ctx.fillStyle = fly[1]; ctx.fillRect(X, Y, 3, 3); }
    else { const q = (u - T) / dry, W = Math.round((2 * z + 12 * easeOut(q)) / 3) * 3; ctx.globalAlpha = 1 - q * q; ctx.fillStyle = pool[2]; ctx.fillRect(X - W / 2 - 3, Y + z - 3, W + 6, 6); ctx.fillStyle = pool[Math.min(1, Math.floor(q * 2))]; ctx.fillRect(X - W / 2, Y + z - 3, W, 3); ctx.globalAlpha = 1; }
  }
}
/* Une flaque au sol, en gros pixels. [tones] : du bord au milieu. */
function puddle(ctx, x, y, r, a, tones) {
  if (a <= 0 || r < 6) return; ctx.save(); ctx.globalAlpha = a;
  [1, 0.78, 0.5].forEach((k, n) => { ctx.fillStyle = tones[n]; const R = r * k; for (let v = -Math.round(R * 0.26 / 3); v <= R * 0.26 / 3; v++) { const h = Math.round(R * Math.sqrt(Math.max(0, 1 - (v * 3 / (R * 0.26)) ** 2)) / 3) * 3; if (h) ctx.fillRect(Math.round(x) - h, Math.round(y) + v * 3, 2 * h, 3); } });
  ctx.restore();
}
/* Des fleches qui descendent le long du heros : la Faiblesse. */
function arrows(ctx, h, color, n) {
  for (let i = 0; i < n; i++) {
    const q = (h - 0.06 - 0.07 * i) / 0.5; if (q <= 0 || q >= 1) continue;
    const x = Math.round(HX - 12 + (i % 2 ? 1 : -1) * (30 + 70 * hash(i, 41))), y = Math.round(HY - 120 + 230 * easeIn(q)), z = 4; ctx.globalAlpha = Math.min(1, 6 * q) * (1 - easeIn(q));
    for (const [cc, o] of [["#16101c", 3], [color, 0]]) { ctx.fillStyle = cc; for (let k = 0; k < 4; k++) { ctx.fillRect(x - k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); ctx.fillRect(x + k * z - z / 2 - o, y - k * z - o, z + 2 * o, 2 * z + 2 * o); } }
  }
  ctx.globalAlpha = 1;
}

/* ---- Les actions : [A] derriere le heros, [B] devant lui. [u] : le temps de l'action, arrete pendant l'arret sur
   image ; [r] : le temps reel. Dans chaque coup, [h] compte depuis le coup et [hs] depuis la fin de l'arret : la marque
   claque pendant l'arret, la matiere de l'ennemi (l'os, la fumee, la pierre, la bile) ne s'envole qu'apres. ---- */
const A = {}, B = {};
const shiver = (r, on) => on ? (Math.floor(r * 60) % 2 ? 1 : -1) : 0;      // ce qui tient pendant l'arret tremble sur place
const jit = (at, r) => shiver(r, blows(at).some(([w, s]) => r > w && r < w + s));
const WHITE = ["#ffffff", "#ffffff", "#ffffff"];
/* Avant le coup, un peu de sa matiere tombe de lui : elle l'annonce. */
const crumbs = (ctx, t, x, y, tones, seed) => sparks(ctx, t, A0 + 0.14, x, y, { n: 10, life: 0.45, speed: 110, g: 1100, arc: [200, 340], tones, seed, size: 3, wide: 70 });
/* Une entaille : le trait, trace avec la lame, creme et blanc pendant l'arret, puis une plaie rouge, vite effacee. */
function cut(ctx, u, hit, hs, p0, p1, bend, k) {
  const q = easeOut(seg(u, hit - 0.05, 0.05));
  if (q > 0 && hs < 0.03) { pslash(ctx, p0, p1, bend, q, 4, "#f1e2bd", k, 1); pslash(ctx, p0, p1, bend, q, 4, "#ffffff", Math.max(1, k - 3), 1); }
}
function wound(ctx, hs, p0, p1, bend) { const a = 1 - seg(hs, 0.03, 0.3); if (hs <= 0 || a <= 0) return; ctx.globalAlpha = a; pslash(ctx, p0, p1, bend, 1, 4, BLOOD[2], 1, 0); ctx.globalAlpha = 1; }
/* Le Squelette : le bouclier, puis l'epee. Sa matiere : l'os. */
B.bouclier = (ctx, u, t, r) => {
  const at = ATTACKS.bouclier, [[w, stop]] = blows(at), h = r - w, hs = h - stop, x = 957, y = 716, [sx, sy] = FOES.squelette.feet;
  crumbs(ctx, t, sx, sy - 170, PALE, 31);
  if (h <= 0) return;
  if (hs < 0.05) { ctx.globalAlpha = 1 - seg(hs, 0, 0.05); const X = x + shiver(r, hs < 0); if (h < 0.05) orb(ctx, X, y, 66, 92, 6, "rgba(255,255,255,.5)", 0); orb(ctx, X, y, 66, 92, 6, h < 0.05 ? "#ffffff" : PALE[0], 1); ctx.globalAlpha = 1; }      // le rond du bouclier : blanc un instant, puis son seul contour
  dashes(ctx, x, y, h / (stop + 0.14), [0, 45, 90, 135, 180, 225, 270, 315], 100, 196, 38, 4, PALE[0]);
  if (hs <= 0) return;
  bones(ctx, hs, x, y - 10, 9, 5, 70); sparks(ctx, t, A0 + w + stop, x, y, { n: 20, life: 0.55, speed: 480, g: 900, arc: [160, 380], tones: PALE, seed: 5, size: 4, wide: 80 }); dust(ctx, FX, FY, hs, 16, 150);
  arrows(ctx, hs, "#e040fb", 5);
};
B.epee = (ctx, u, t, r) => {
  const at = ATTACKS.epee, [[w, stop]] = blows(at), h = r - w, hs = h - stop, [sx, sy] = FOES.squelette.feet;
  crumbs(ctx, t, sx, sy - 170, PALE, 33);
  cut(ctx, u, at.hit, hs, [972, 500], [956, 884], 14, 6);
  if (h <= 0) return;
  dashes(ctx, 962, 700, h / (stop + 0.14), [15, 165, 195, 345, 40, 140], 56, 136, 32, 4, PALE[0]);
  if (hs <= 0) return;
  wound(ctx, hs, [968, 590], [956, 850], 10);
  bones(ctx, hs, 960, 690, 7, 11, 60); sparks(ctx, t, A0 + w + stop, 958, 720, { n: 18, life: 0.6, speed: 440, g: 900, arc: [160, 380], tones: BLOOD, seed: 7, size: 4, wide: 60 }); dust(ctx, FX, FY, hs, 10, 110);
};
/* Le Voleur : il traverse le heros d'un trait, et l'armure vole en eclats. Sa matiere : la fumee. */
const DASH = { p0: [751, 412], p1: [1176, 842] };
const WARD = [[0, -78], [62, -56], [62, 8], [52, 48], [28, 76], [0, 92], [-28, 76], [-52, 48], [-62, 8], [-62, -56]];
/* L'armure : un bouclier bleu, en gros pixels. [s] : sa taille ; [crack] : 0 a 1, il se fend ; [tone] : d'une seule
   couleur, pour l'eclair du coup. */
function ward(ctx, x, y, s, a, crack, tone) {
  if (a <= 0) return;
  const z = s < 0.6 ? 2 : 4, P = (k) => WARD.map(([i, j]) => [x + i * s * k, y + j * s * k]);
  ctx.save(); ctx.globalAlpha *= a;
  pixpoly(ctx, P(1), z, tone ? "rgba(255,255,255,.5)" : "rgba(70,150,255,.42)"); pixedge(ctx, P(1), z, tone || STEEL[1], 2); pixedge(ctx, P(0.78), z, tone || STEEL[2], 1);
  if (crack > 0 && !tone) for (const [p, q] of [[[-40, -60], [6, -8]], [[6, -8], [-20, 26]], [[6, -8], [44, 30]], [[6, -8], [30, -50]], [[44, 30], [10, 70]]]) pline(ctx, x + p[0] * s, y + p[1] * s, x + lerp(p[0], q[0], crack) * s, y + lerp(p[1], q[1], crack) * s, z, STEEL[3], 1);
  ctx.restore();
}
A.brise = (ctx, u) => { const at = ATTACKS.brise, [x, y] = FOES.voleur.feet; dust(ctx, x, y, u - at.go, 12, 90); };
B.brise = (ctx, u, t, r) => {
  const at = ATTACKS.brise, [[w, stop]] = blows(at), h = r - w, hs = h - stop, x = 955, y = 706;
  if (u > 0.1 && hs < 0) ward(ctx, x + shiver(r, h > 0), y, 1.15, 0.9 * seg(u, 0.1, 0.18), h > 0 ? 1 : seg(u, at.hit - 0.03, 0.03), h > 0 && h < 0.05 ? "#ffffff" : null);      // elle se fend au coup, blanche un instant, et tient tout l'arret
  const q = seg(u, at.go, at.land - at.go), fade = 1 - seg(u, at.land + 0.02, 0.22);
  if (q > 0 && fade > 0) { ctx.globalAlpha = fade; pslash(ctx, DASH.p0, DASH.p1, 0, q, 4, "#9fc4d0", 3, 0); pslash(ctx, DASH.p0, DASH.p1, 0, q, 4, "#ffffff", 1, 0); ctx.globalAlpha = 1; }      // son trait
  if (h <= 0) return;
  dashes(ctx, x, y, h / (stop + 0.14), [0, 45, 90, 135, 180, 225, 270, 315], 92, 180, 34, 4, STEEL[3]);
  if (hs <= 0) return;
  for (let i = 0; i < 28; i++) { // l'armure, en morceaux : des carres bleus
    const q = hs / (0.5 + 0.45 * hash(i, 51)); if (q >= 1) continue;
    const a = hash(i, 52) * 6.283, v = 150 + 420 * hash(i, 53), X = Math.round((x - 50 + 100 * hash(i, 54) + (Math.cos(a) * v + 90) * hs) / 4) * 4, Y = Math.round((y - 70 + 140 * hash(i, 55) + (Math.sin(a) * v - 120) * hs + 620 * hs * hs) / 4) * 4, S = hash(i, 56) > 0.55 ? 12 : 8;
    ctx.globalAlpha = 1 - q * q; ctx.fillStyle = STEEL[0]; ctx.fillRect(X - 2, Y - 2, S + 4, S + 4); ctx.fillStyle = STEEL[i % 3 ? 1 : 2]; ctx.fillRect(X, Y, S, S); ctx.fillStyle = STEEL[3]; ctx.fillRect(X, Y, 4, 4);
  }
  ctx.globalAlpha = 1;
};
/* Le Voleur : la fumee, puis la lame. */
B.ombre = (ctx, u, t, r) => {
  const at = ATTACKS.ombre, [[w, stop]] = blows(at), h = r - w, hs = h - stop, [x, y] = FOES.voleur.feet, p0 = [1070, 596], p1 = [862, 834];
  smoke(ctx, x, y - 10, u - 0.16, 20); smoke(ctx, ...ASIDE, (u - 0.35) * 1.9, 30); smoke(ctx, ...ASIDE, u - 0.78, 40); smoke(ctx, x, y - 10, u - 1.0, 50);
  cut(ctx, u, at.hit, hs, p0, p1, 34, 6);
  if (h <= 0) return;
  dashes(ctx, 962, 716, h / (stop + 0.14), [16, 41, 66, 196, 221, 246], 60, 136, 30, 4, PALE[0]);
  if (hs <= 0) return;
  wound(ctx, hs, [1024, 650], [892, 800], 22);
  burst(ctx, 962, 716, hs, 16, 130, 44, 1.1, [SMOKE[1], SMOKE[2]]);
  sparks(ctx, t, A0 + w + stop, 962, 716, { n: 16, life: 0.6, speed: 440, g: 900, arc: [140, 330], tones: BLOOD, seed: 9, size: 4, wide: 60 });
};
/* Le Golem : les pierres se collent a lui. [x, y] : en pixels du sprite. Sa matiere : la pierre. */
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
  const g = u - 1.06; if (g > 0 && g < 0.5) { // l'armure est la : le bouclier bleu claque sur lui, blanc un instant
    ward(ctx, fx, fy - 150, 0.9, 1 - seg(g, 0.22, 0.28), 0, g < 0.05 ? "#ffffff" : null);
    dashes(ctx, fx, fy - 150, g / 0.3, [0, 45, 90, 135, 180, 225, 270, 315], 84, 150, 28, 4, STEEL[2]);
  }
};
/* Le Golem : les poings au sol, la fissure court jusqu'au heros. */
const RIFT = [[1168, 556], [1120, 606], [1134, 648], [1078, 690], [1086, 742], [1030, 782], [1036, 832], [990, 868], [958, 920]];
function rift(ctx, q, a) {
  if (q <= 0 || a <= 0) return null;
  const n = RIFT.length - 1, pts = [RIFT[0]]; for (let i = 0; i < n; i++) { const v = cl(q * n - i); if (v > 0) pts.push([lerp(RIFT[i][0], RIFT[i + 1][0], v), lerp(RIFT[i][1], RIFT[i + 1][1], v)]); }
  ctx.save(); ctx.globalAlpha *= a;
  for (const [c, k] of [["#120b0a", 4], [CLAY[1], 1]]) for (let i = 1; i < pts.length; i++) pline(ctx, pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1], 4, c, k);
  pts.forEach((p, i) => { if (i % 2 && i < pts.length - 1) { const s = i % 4 === 1 ? 1 : -1; pline(ctx, p[0], p[1], p[0] + s * 26, p[1] + 8, 4, "#120b0a", 1); pline(ctx, p[0] + s * 26, p[1] + 8, p[0] + s * 46, p[1] + 2, 4, "#120b0a", 1); } });
  ctx.restore(); return pts[pts.length - 1];
}
/* Les fentes au sol autour d'un impact, en gros pixels. */
function pcracks(ctx, x, y, R, a, seed, sq) {
  if (a <= 0) return; ctx.save(); ctx.globalAlpha *= a;
  for (let i = 0; i < 9; i++) {
    const an = (i + 0.6 * hash(i, seed)) / 9 * 2 * Math.PI, L = R * (0.6 + 0.4 * hash(i, seed + 1)); let px = x, py = y;
    for (let k = 1; k <= 3; k++) { const q = an + (hash(i * 7 + k, seed) - 0.5) * 0.7, X = x + Math.cos(q) * L * k / 3, Y = y + Math.sin(q) * L * k / 3 * sq; pline(ctx, px, py, X, Y, 4, "#140e12", k === 1 ? 2 : 1); px = X; py = Y; }
  }
  ctx.restore();
}
function spike(ctx, x, y, w, H, lean, up, a, white) { // une pointe de roche qui jaillit, a facettes, en gros pixels
  if (up <= 0 || a <= 0) return; const P = ([i, j]) => [x + w * i + lean * up * j, y - H * up * j], poly = (pts, c) => pixpoly(ctx, pts.map(P), 4, white ? "#ffffff" : c);
  ctx.save(); ctx.globalAlpha *= a; const E = [[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [0, 1], [0.35, 0.8], [0.72, 0.42], [1, -0.05]];
  pixedge(ctx, E.map(P), 4, white ? "#ffffff" : "#1b1922", 2);
  poly(E, "#50564e"); poly([[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [0, 1], [-0.1, 0.5], [0.1, -0.05]], "#848a74"); poly([[-1, -0.05], [-0.82, 0.5], [-0.3, 0.92], [-0.45, 0.45], [-0.5, -0.05]], "#b3b394"); poly([[0.35, 0.8], [0.72, 0.42], [1, -0.05], [0.55, -0.05], [0.4, 0.4]], "#343a3a"); ctx.restore();
}
const SPIKES = [[-96, -12, 30, 92, -26, 0], [-50, -24, 34, 138, -18, 0], [6, -28, 36, 170, 4, 0], [62, -22, 32, 130, 20, 0], [106, -10, 28, 84, 30, 0], [-74, 14, 30, 66, -20, 1], [-16, 22, 32, 84, -6, 1], [42, 18, 30, 72, 12, 1], [88, 10, 24, 52, 20, 1]];
/* Les pointes : toutes dehors au coup, blanches un instant. */
const RUN = 0.12;      // le temps que met la fissure a courir jusqu'au heros ; les pointes sortent ensuite
const spikes = (ctx, u, front, white) => { const at = ATTACKS.poings, h = u - at.hit + 0.08; SPIKES.forEach(([dx, dy, w, H, l, f], i) => { if (f === front) spike(ctx, FX + dx, FY + dy, w, H, l, easeOut(seg(h, 0.003 * i, 0.055)) * (1 - easeIn(seg(h, 0.5 + 0.03 * i, 0.4))), 1 - seg(h, 0.7, 0.25), white); }); };
const EARTH = CLAY.slice(1).reverse();
A.poings = (ctx, u, t, r) => {
  const at = ATTACKS.poings, [x, y] = FOES.golem.feet, l = u - at.land, w = blows(at)[1][0]; if (l <= 0) return;
  pcracks(ctx, x, y + 8, 120, 1 - seg(u, 1.5, 0.5), 6, 0.3);
  const tip = rift(ctx, seg(u, at.land, RUN), 1 - seg(u, 1.5, 0.5)); dust(ctx, x - 90, y, l, 12, 80); dust(ctx, x + 90, y, l, 12, 80);
  RIFT.forEach(([a, b], i) => dust(ctx, a, b, u - at.land - RUN * i / 8, 7, 34)); if (tip && u < at.land + RUN) dust(ctx, ...tip, 0.12, 6, 26);
  if (u > at.hit) pcracks(ctx, FX, FY, 170, 1 - seg(u, 1.6, 0.5), 3, 0.3);
  spikes(ctx, u, 0, r > w && r < w + 0.05);
};
B.poings = (ctx, u, t, r) => {
  const at = ATTACKS.poings, [[w0, s0], [w, stop]] = blows(at), h = r - w, hs = h - stop, [x, y] = FOES.golem.feet, l = r - w0, ls = l - s0;
  crumbs(ctx, t, x, y - 300, EARTH, 37);
  if (l > 0) for (const s of [-1, 1]) { // les poings au sol : un premier arret, court
    const fx = x + s * 62;
    if (ls < 0.04) { ctx.globalAlpha = 1 - seg(ls, 0, 0.04); diamond(ctx, fx + shiver(r, ls < 0), y - 2, 4, 6, l < 0.03 ? "#ffffff" : CLAY[4]); ctx.globalAlpha = 1; }
    dashes(ctx, fx, y, l / (s0 + 0.2), [200, 235, 270, 305, 340], 34, 100, 28, 4, CLAY[4]);
    if (ls > 0) sparks(ctx, t, A0 + w0 + s0, fx, y, { n: 18, life: 0.55, speed: 380, g: 1000, arc: [200, 340], tones: EARTH, seed: 5 + s, size: 4, wide: 40 });
  }
  if (ls > 0 && h < 0.3) RIFT.forEach(([a, b], i) => sparks(ctx, t, A0 + w0 + s0 + RUN * i / 8, a, b, { n: 6, life: 0.4, speed: 260, g: 1100, arc: [220, 320], tones: EARTH, seed: 30 + i, size: 4, wide: 20 }));
  if (u > at.hit - 0.08) spikes(ctx, u, 1, h > 0 && h < 0.05);
  if (h <= 0) return;
  dashes(ctx, 957, 884, h / (stop + 0.14), [195, 222, 250, 290, 318, 345], 120, 236, 40, 4, CLAY[4]);
  if (hs <= 0) return;
  dust(ctx, FX, FY, hs, 26, 210); sparks(ctx, t, A0 + w + stop, 957, 880, { n: 44, life: 0.8, speed: 720, g: 1300, arc: [215, 325], tones: EARTH, seed: 2, size: 5, wide: 130 });
};
/* Le Zombie : un jet de bile, tout droit. Sa matiere : la bile. Elle eclabousse, tombe au sol, et s'y efface. */
const MOUTH = [1484, 428], MARKED = [972, 694], GALL = [BILE[2], BILE[4]], MIRE = [BILE[3], BILE[1], BILE[0]];
function splat(ctx, x, y, tones) { // l'eclaboussure : une tache et ses lobes, en gros pixels
  const L = [[0, 0, 30]]; for (let i = 0; i < 8; i++) { const a = i / 8 * 6.283 + 0.4 * hash(i, 71), d = 32 + 16 * hash(i, 72); L.push([Math.cos(a) * d, Math.sin(a) * d * 0.9, 9 + 8 * hash(i, 73)]); }
  for (const [o, c] of [[4, tones[0]], [0, tones[1]], [-8, tones[2]]]) for (const [dx, dy, rad] of L) if (rad + o > 3) disc(ctx, x + dx - (o < 0 ? 4 : 0), y + dy - (o < 0 ? 4 : 0), rad + o, c, 4);
}
A.bile = (ctx, u, t, r) => { const at = ATTACKS.bile, [[w, stop]] = blows(at), hs = r - w - stop; puddle(ctx, FX - 6, FY + 4, 84 * easeOut(seg(hs, 0.3, 0.45)), 0.9 * (1 - seg(hs, 1.0, 0.5)), [BILE[0], BILE[1], BILE[2]]); };
B.bile = (ctx, u, t, r) => {
  const at = ATTACKS.bile, [[w, stop]] = blows(at), h = r - w, hs = h - stop, q0 = seg(u, at.go, at.hit - at.go), q1 = easeIn(seg(u, 0.74, 0.16)), dx = MARKED[0] - MOUTH[0], dy = MARKED[1] - MOUTH[1], L = Math.hypot(dx, dy), nx = -dy / L, ny = dx / L;
  if (u > 0.12 && u < at.go) for (let i = 0; i < 6; i++) { const q = ((u - 0.12) * 3.4 + i / 6) % 1; ctx.globalAlpha = 1 - q; disc(ctx, MOUTH[0] + 14 + 10 * Math.sin(i * 2 + u * 30), MOUTH[1] + 4 + 16 * q, 5, BILE[1 + i % 3], 2); } ctx.globalAlpha = 1;
  if (q0 > 0 && q1 < 1) for (const [g, c, o] of [[4, BILE[0], 0], [0, BILE[1], 0], [-4, BILE[2], -2], [-8, BILE[3], -4]]) for (let i = 0; i <= 74; i++) {
    const v = i / 74; if (v > q0 || v < q1) continue; const wv = Math.sin(v * 24 - u * 46) * (2 + 5 * v) + Math.sin(v * 53 + u * 70) * 3, rad = lerp(8, 17, v) + 3 * hash(i, Math.floor(u * 30)) + g; if (rad > 1) disc(ctx, MOUTH[0] + dx * v + nx * wv, MOUTH[1] + dy * v + ny * wv + o, rad, c, 3);
  }
  if (q0 > 0 && q1 < 1) for (let i = 0; i < 22; i++) { const v = (hash(i, 3) + u * 2.4) % 1; if (v > q0 || v < q1) continue; const a = (u * 3 + hash(i, 4)) % 1; ctx.globalAlpha = 1 - a; disc(ctx, MOUTH[0] + dx * v + nx * (hash(i, 5) - 0.5) * 50, MOUTH[1] + dy * v + 20 + 60 * a * a, 4, BILE[2 + i % 2], 2); } ctx.globalAlpha = 1;
  if (h <= 0) return;
  const [x, y] = MARKED;
  if (hs < 0.05) { ctx.globalAlpha = 1 - seg(hs, 0, 0.05); splat(ctx, x + shiver(r, hs < 0), y, h < 0.05 ? WHITE : [BILE[0], BILE[2], BILE[4]]); ctx.globalAlpha = 1; }      // l'eclaboussure : blanche, puis de bile, tout l'arret
  dashes(ctx, x, y, h / (stop + 0.14), [100, 135, 170, 205, 240, 275], 64, 132, 28, 4, BILE[4]);
  if (hs <= 0) return;
  for (let k = 0; k < 3; k++) drops(ctx, t, A0 + w + stop + 0.1 * k, x - 6, y + 6, 7, 11 + 7 * k, GALL, MIRE);      // elle gicle et tombe, tant que le jet dure
};
/* Le Zombie : il se jette, ses deux mains griffent en croix. Un arret par main, le premier plus court. */
B.griffes = (ctx, u, t, r) => {
  const at = ATTACKS.griffes, bl = blows(at), [zx, zy] = FOES.zombie.feet;
  crumbs(ctx, t, zx, zy - 150, [BILE[4], BILE[3], BILE[2]], 41);
  [[-1, at.hit], [1, at.hit2]].forEach(([s, hit], n) => {
    const [w, stop] = bl[n], h = r - w, hs = h - stop, P = (i) => [[957 + s * (104 - 34 * i), 604 + 10 * i], [957 + s * (6 - 30 * i) - s * 40, 812 + 6 * i]];
    if (hs < 0.03) for (let i = 0; i < 4; i++) { const q = easeOut(seg(u, hit - 0.05 + 0.008 * i, 0.04)); if (q > 0) { const [a, b] = P(i); pslash(ctx, a, b, s * 14, q, 4, "#f1e2bd", 3, 1); pslash(ctx, a, b, s * 14, q, 4, "#ffffff", 1, 1); } }
    if (h <= 0) return;
    dashes(ctx, 957 + s * 20, 706, h / (stop + 0.14), s < 0 ? [20, 50, 80, 110] : [70, 100, 130, 160], 70, 132, 28, 4, PALE[0]);
    if (hs <= 0) return;
    ctx.globalAlpha = 1 - seg(hs, 0.03, 0.3); for (let i = 0; i < 4; i++) { const [a, b] = P(i); pslash(ctx, a, b, s * 14, 1, 4, BLOOD[2], 1, 0); } ctx.globalAlpha = 1;
    sparks(ctx, t, A0 + w + stop, 957 + s * 20, 706, { n: 12, life: 0.55, speed: 420, g: 900, arc: [160, 380], tones: BLOOD, seed: 12 + s, size: 4, wide: 70 });
  });
  const hs = r - bl[1][0] - bl[1][1]; if (hs > 0) { drops(ctx, t, A0 + bl[1][0] + bl[1][1], 957, 716, 7, 23, GALL, MIRE); dust(ctx, FX, FY, hs, 14, 150); }      // la bile de ses mains tombe au sol
};

/* ---- L'icone de l'etat pose sur le heros, a cote de sa Puissance et de son Armure, comme au tier 1 (B260, B261) :
   elle claque en gros pixels, puis reste. Celles de la Faiblesse et du Poison (effect_icons.json : une courbe qui
   descend, en violet ; une fiole, en vert) sont redessinees ici. ---- */
const ICONS = {
  weakness: [["oo..........", "yoo.........", ".yoo..oo....", "..yoooooo..o", "...yoo.yoo.o", "........yooo", ".......ooooo"], { o: "#e040fb", y: "#f3a6ff" }],
  poison: [["..ooooo..", "...o.o...", "...o.o...", "...o.o...", "..o...o..", "..o...o..", ".o.....o.", ".oyyyyyo.", "oyyywyyyo", "oyyyyyyyo", "oyyyyyyyo", ".ooooooo."], { o: "#69f0ae", y: "#2fbf7a", w: "#e8fff3" }],
};
function state(ctx, kind, label, h) {
  if (h <= 0 || h > 1.7) return;
  const [rows, tones] = ICONS[kind], z = h < 0.05 ? 4 : h < 0.1 ? 3 : 2, cx = 1008, cy = 549, w = rows[0].length * z, hh = rows.length * z;
  ctx.save(); ctx.globalAlpha = 1 - seg(h, 1.4, 0.3);
  rows.forEach((row, j) => [...row].forEach((ch, i) => { if (ch === ".") return; ctx.fillStyle = tones[ch]; ctx.fillRect(Math.round(cx - w / 2) + i * z, Math.round(cy - hh / 2) + j * z, z, z); }));
  ctx.font = "700 " + 11 * z + "px 'Segoe UI', sans-serif"; ctx.textAlign = "left"; ctx.textBaseline = "middle"; ctx.lineJoin = "round";
  ctx.strokeStyle = "rgba(0,0,0,.85)"; ctx.lineWidth = 4; ctx.strokeText(label, cx + w / 2 + 5, cy + 1); ctx.fillStyle = tones.o; ctx.fillText(label, cx + w / 2 + 5, cy + 1);
  ctx.restore();
}

/* ---- Le heros : il encaisse. [r] : le temps reel de l'action. [PUSH] : pour chaque coup, le sens dans lequel il
   recule et de combien : dans l'axe du coup ; les pointes du Golem le soulevent. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { bouclier: "255,236,205", epee: "255,130,110", brise: "80,160,255", ombre: "255,130,110", poings: "255,215,165", bile: "150,205,60", griffes: "255,130,110" };
const PUSH = { bouclier: [[0.5, 0.87, 18]], epee: [[0, 1, 18]], brise: [[0.7, 0.71, 18]], ombre: [[-0.66, 0.75, 18]], poings: [[0, -1, 30]], bile: [[-0.89, 0.46, 18]], griffes: [[0.45, 0.9, 13], [-0.45, 0.9, 18]] };
function hero(ctx, key, r) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = key.replace("auj_", ""), bl = hurts(at);
  let i = -1; bl.forEach(([w], k) => { if (r > w) i = k; });
  const h = !at ? -1 : today ? r - at.hit : i < 0 ? -1 : r - bl[i][0], stop = i < 0 ? 0 : bl[i][1];
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT[base === "brise" && h <= 0 ? "q_heros_armure" : "q_heros"], 0, 0);
  if (h > 0) { // il prend la couleur du coup : tout l'arret, puis elle s'efface vite
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? (base === "brise" ? "80,160,255" : "255,82,82") : TINT[key]) + "," + (today ? 0.55 * (1 - seg(h, 0.06, 0.35)) : 0.58 * (1 - seg(h, stop + 0.03, 0.26))) + ")"; HL.fillRect(130, 72, 240, HERO.h);
  }
  if (today || h <= 0) { ctx.drawImage(HL.canvas, HERO.x, HERO.y + (h > 0 ? Math.round(9 * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0)); return; }
  /* Le corps recule dans le sens du coup, tient pendant l'arret, puis revient ; sa barre de vie et ses deux boutons
     ne bougent pas. */
  const [ax, ay, far] = PUSH[key][i], push = far * Math.min(1, h / 0.03) * (1 - easeOut(seg(h - stop, 0.03, 0.3)));
  const dx = Math.round(ax * push), dy = Math.round(ay * push), T = 62;
  ctx.drawImage(HL.canvas, 0, 0, HERO.w, T, HERO.x, HERO.y, HERO.w, T);
  ctx.drawImage(HL.canvas, 0, T, 130, HERO.h - T, HERO.x, HERO.y + T, 130, HERO.h - T);
  ctx.drawImage(HL.canvas, 370, T, 125, HERO.h - T, HERO.x + 370, HERO.y + T, 125, HERO.h - T);
  ctx.drawImage(HL.canvas, 130, T, 240, HERO.h - T, HERO.x + 130 + dx, HERO.y + T + dy, 240, HERO.h - T);
}
function shake(key, r) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const k = Math.floor(r * 60), sh = (a) => [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
  if (key === "pierres" && r > 0.14 && r < 1.1) return sh(1.6);
  const b = blows(at).filter(([w]) => r >= w).pop(); if (!b) return [0, 0];
  if (!b[2]) return sh(5 * (1 - 0.6 * seg(r - b[0], 0, 0.25)));      // les poings au sol : le sol tremble jusqu'au coup
  return r - b[0] >= 0.22 ? [0, 0] : sh(at.quake * (1 - (r - b[0]) / 0.22));
}
function badge(ctx, x, y, u) { // aujourd'hui : l'icone de defense du jeu, qui monte (approchee)
  if (u < 0 || u > 0.9) return; ward(ctx, x, y - 40 * easeOut(u / 0.9), 0.36, 1 - seg(u, 0.5, 0.4), 0);
}
function render(ctx, key, t) {
  /* [r] : le temps reel de l'action ; [u] : le meme, arrete pendant les arrets sur image ; [lag] : le retard pris. */
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", r = at ? t - A0 : -1, u = today ? r : held(at, r), lag = r - u, [sx, sy] = shake(key, r);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.q_decor, 0, 0);
  const here = Object.keys(FOES), M = {}; for (const n of here) M[n] = move(n, key, u);
  if (at && !today) M[at.who] = { ...M[at.who], x: M[at.who].x + jit(at, r) };
  for (const n of here) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], [x, y] = f.feet; ctx.globalAlpha = (1 - Math.min(1, m.k * 3)) * (1 - m.gone); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(x - f.ax + m.x), Math.round(y - f.gy + (m.k ? m.y : 0))); ctx.globalAlpha = 1;
  }
  if (!today && at && u > 0 && A[key]) A[key](ctx, u, t, r);
  let over = null;
  for (const n of here) {
    const f = FOES[n], me = at && at.who === n, [x, y] = f.feet;
    if (today) { const dash = me && !at.self && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], Math.round(x - f.ax), Math.round(y - f.gy + dash)); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    actor(ctx, n, key, me ? t - lag : t, u, M[n], 1);
    if (!(me && u > 0 && u < at.home)) around(ctx, n, t);
  }
  if (!today && at && u > 0 && GOAL[key]) { const [x, y] = FOES[at.who].feet; dust(ctx, x, y, u - at.go, 10); dust(ctx, x, y, u - at.home, 10); }
  for (const n of here) { const f = FOES[n], [x, y] = f.feet, stone = n === "golem" && ((key === "pierres" && u > 1.06 && u < at.cycle - A0 - 0.1) || (key === "auj_pierres" && u > 0.2)); ctx.drawImage(IMG["sprites/" + n + "_pile" + (stone ? "_armure" : "")], Math.round(x + f.pile[0]), Math.round(y + f.pile[1])); }
  hero(ctx, key, r);
  if (over) { // celui qui bondit passe devant le heros
    if (u < at.land && key !== "ombre") for (let i = key === "brise" ? 5 : 3; i > 0; i--) { const p = move(over, key, Math.max(at.go, u - 0.022 * i)); actor(ctx, over, key, t - lag, u, key === "brise" ? { ...p, dark: 1 } : p, 0.2); }
    actor(ctx, over, key, t - lag, u, M[over], 1);
  }
  if (!today && at && B[key] && u > -0.05) B[key](ctx, u, t, r);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.q_ui, 0, 0);
  const last = hurts(at).pop(), when = A0 + (last ? last[0] : at ? at.hit : 0);      // les degats et l'etat : au dernier coup, en temps reel
  if (at && at.value) floating(ctx, t, when, at.value, 1090, 690, "#f87171", 38);
  if (at && at.shield) floating(ctx, t, when, at.shield, 1090, 690, "#3b82f6", 38);
  if (at && at.self) { const [x, y] = FOES.golem.feet, t0 = today ? 0.2 : 1.06; if (today) badge(ctx, x, y - 420, u); floating(ctx, t, A0 + t0, "+22", x, y - 400, "#40c4ff", 34); }
  if (at && at.state && !today) state(ctx, at.state[0], at.state[1], t - when);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
