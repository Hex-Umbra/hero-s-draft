/* Le moteur de la reprise des cinq autres ennemis du tier 1 (P-56, 2026-12-12) : Rat, Gobelin, Kobold eclaireur,
   Araignee venimeuse, Corbeau charognard. Il part du moteur valide le 11/12 (B255, garde a cote dans rendu_b255.js) :
   les gestes ne changent pas. Ce qui change : les chocs sont en gros pixels, un par ennemi ; un arret sur image au
   coup ; le heros recule dans l'axe du coup, comme chez les slimes (B260) ; le venin tombe au sol et l'icone de
   Poison s'affiche ; plus de halo de lumiere sur un coup ; l'esquive montre l'epee du paladin qui fend le vide.
   Scenes : "repos", une attaque par ennemi, "esquive" (le Kobold), et "auj_..." (aujourd'hui). */
window.EnnemisRendu = (() => {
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
const VENOM = ["#0f3d2a", "#1f7a45", "#3fc46b", "#8ff09a", "#e2ffd8"];
const GOLD = ["#6b4310", "#c98a1c", "#ffd54f", "#fff3b8"];
const BLOOD = ["#5c0d18", "#b3202c", "#ff5a50", "#ffc0a8"];
const PALE = ["#fffdf2", "#f1e2bd", "#a8977a"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [stop] : la duree de l'arret sur image, apres
   le coup ; [hold] : il repart ; [home] : il est revenu. Tout ce qui suit le coup est retarde de [stop]. */
const ATTACKS = {
  rat: { who: "rat", go: 0.3, land: 0.54, hit: 0.54, stop: 0.07, hold: 0.62, home: 1.0, quake: 4, value: "-4", cycle: 3 },
  araignee: { who: "araignee", go: 0.34, land: 0.58, hit: 0.64, stop: 0.08, hold: 0.86, home: 1.26, quake: 4, value: "-2", state: "poison", cycle: 3.4 },
  kobold: { who: "kobold", go: 0.44, land: 0.54, hit: 0.54, stop: 0.09, hold: 0.66, home: 1.06, quake: 6, value: "-5", cycle: 3 },
  corbeau: { who: "corbeau", go: 0.38, land: 0.56, hit: 0.56, stop: 0.08, hold: 0.66, home: 1.2, quake: 5, value: "-5", cycle: 3.4 },
  gobelin: { who: "gobelin", go: 0.34, land: 0.58, hit: 0.7, stop: 0.1, hold: 0.86, home: 1.22, quake: 6, value: "-6", cycle: 3.4 },
  /* L'esquive : 0 est l'instant ou la lame du heros passe ; le Kobold s'ecarte [lead] secondes avant. */
  esquive: { who: "kobold", dodge: 1, lead: 0.12, go: 0, land: 0.06, hit: 99, hold: 0.42, home: 1.15, quake: 0, cycle: 3 },
};
/* "auj_<attaque>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k in FOES) ATTACKS["auj_" + k] = { who: k, hit: 0.2, quake: 0, value: ATTACKS[k].value, cycle: ATTACKS[k].cycle };
const CYCLES = { vide: 4, repos: 60 };
for (const k in ATTACKS) CYCLES[k] = ATTACKS[k].cycle;
const TIMES = { A0, ATTACKS };
/* L'arret sur image : au coup, le temps de l'action s'arrete [stop] secondes, puis reprend. */
const held = (at, u) => !at || !at.stop || u <= at.hit ? u : u < at.hit + at.stop ? at.hit + 0.0005 : u - at.stop;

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
const NAMES = ["t_decor", "t_heros", "t_ui", "sprites/corbeau_pile_soin", "sprites/epee_paladin"];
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
  if (!at || at.who !== n || key.startsWith("auj_") || u < (at.dodge ? -at.lead : 0)) return m;
  const j = seg(u, at.hold, at.home - at.hold);
  if (at.dodge) { // un coup d'aile en arriere, juste avant que la lame passe, puis il revient lentement
    const k = u < at.hold ? easeOut(seg(u, -at.lead, at.land + at.lead)) : 1 - easeInOut(j);
    return { ...m, x: 108 * k, y: -52 * k - 10 * bump(u, at.land, 0.3) , s: 1 - 0.1 * k, rot: 0.1 * k, k: 0 };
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
  const at = ATTACKS[key], lead = at && at.dodge ? -at.lead : 0;
  t = Math.floor(t * FPS) / FPS; u = u < lead ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = Math.floor(t * FPS) / FPS + 20 + f.seed, me = at && at.who === n && u >= lead && !key.startsWith("auj_");
  const prep = me && !at.dodge ? easeOut(seg(u, 0, 0.2)) * (u < at.go ? 1 : 0) : 0, fly = me && !at.dodge && u >= at.go && u < at.land, on = me && !at.dodge && u >= at.land && u < at.hold;
  if (n === "rat") { const a = prep || fly ? 9 : 5, w = prep || fly ? 14 : 3; return { tailA: a * Math.sin(T * w), tailB: a * Math.cos(T * w), nose: T % 2.3 < 1 ? 1.4 * Math.sign(Math.sin(T * 25)) : 0, ears: 2.5 * twitch(T, 2.9, 0), breath: 1.3 * Math.sin(T * 3.4) }; }
  if (n === "araignee") {
    const bite = me ? (u < at.land ? 0.32 * Math.max(prep, fly ? 1.4 : 0) : u < at.hold ? lerp(0.5, -0.28, easeIn(seg(u, at.land, at.hit - at.land))) : -0.28 * (1 - seg(u, at.hold, 0.2))) : 0;
    return { bob: 3 * Math.sin(T * 2) + 8 * prep, fangs: 0.13 * Math.sin(T * 3.4) + bite, belly: 0.05 * Math.sin(T * 2 + 1), legL: -12 * Math.max(0, Math.sin(T * 1.5)) ** 8, legR: -12 * Math.max(0, Math.sin(T * 1.5 + 2)) ** 8, sideL: -9 * Math.max(0, Math.sin(T * 1.5 + 4)) ** 8, sideR: -9 * Math.max(0, Math.sin(T * 1.5 + 1)) ** 8 };
  }
  if (n === "kobold") {
    let w = 0.08 * Math.sin(T * 2.4), o = 0.05 * Math.sin(T * 2.4 + 1);
    if (me && at.dodge) { w = u < at.hold ? 0.3 - 0.55 * seg(u, lead, 0.16) : 0.12 * Math.sin(u * 14); o = 0.12; }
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

/* ---- Les outils en gros pixels. ---- */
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
/* Une petite croix : le signe d'un soin. */
function plus(ctx, x, y, z, color) { const X = Math.round(x / z) * z, Y = Math.round(y / z) * z; ctx.fillStyle = color; ctx.fillRect(X - z, Y, 3 * z, z); ctx.fillRect(X, Y - z, z, 3 * z); }
/* Des gouttes : elles giclent, retombent au sol et s'y etalent en une petite flaque, qui s'efface. Rien ne reste sur
   le heros. [fly] : la goutte et son reflet ; [pool] : la flaque, vive puis terne, et le contour. */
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
function dust(ctx, x, y, h, n) { // la poussiere d'un depart ou d'une chute
  for (let i = 0; i < n; i++) { const q = h / (0.35 + 0.25 * hash(i, 4)); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 0.45 * (1 - q); disc(ctx, x + (i % 2 ? 1 : -1) * (8 + 46 * easeOut(q) * hash(i, 5)), y - 14 * q * hash(i, 6), 5 + 8 * q, "#a79e86", 3); }
  ctx.globalAlpha = 1;
}

/* ---- Le coup, devant le heros : un choc par ennemi, en gros pixels. [u] : le temps de l'action, arrete pendant
   l'arret sur image ; [r] : le temps reel. Dans chaque coup, [h] compte depuis le coup et [hs] depuis la fin de l'arret :
   la marque claque pendant l'arret, les debris ne partent qu'apres. ---- */
const B = {};
const jit = (at, r) => r > at.hit && r < at.hit + at.stop ? (Math.floor(r * 60) % 2 ? 1 : -1) : 0;      // il tremble sur place pendant l'arret
/* Le Rat : ses incisives, devant son museau. [dir] 1 : celles du haut, les pointes en bas. */
function teeth(ctx, x, y, dir) {
  const z = 3, X = Math.round(x / z) * z, Y = Math.round(y / z) * z;
  const cell = (i, j, w, h, c) => { ctx.fillStyle = c; ctx.fillRect(X + i * z, dir > 0 ? Y + j * z : Y - (j + h) * z, w * z, h * z); };
  cell(-8, -3, 16, 3, "#241310"); cell(-7, -2, 14, 2, "#7c2733");                       // la gencive
  for (const [i, w, L] of [[-6, 2, 3], [-3, 3, 7], [1, 3, 7], [5, 2, 3]]) {             // deux incisives, une petite dent de chaque cote
    cell(i - 1, 0, w + 2, L + 1, "#241310"); cell(i, 0, w, L - 1, "#efe3bf"); cell(i + (w > 2 ? 1 : 0), L - 1, w > 2 ? w - 2 : w - 1, 1, "#efe3bf"); cell(i, 0, 1, L - 2, "#fffdf2");
  }
}
B.rat = (ctx, u, t, r) => {
  const at = ATTACKS.rat, h = r - at.hit, hs = h - at.stop, x = 916, y = 738, t0 = A0 + at.hit + at.stop;
  if (u > at.hit - 0.07 && hs < 0.05) { // elles suivent son museau, se referment au coup, et tiennent pendant l'arret
    const f = FOES.rat, m = move("rat", "rat", u), fly = u < at.land, mx = fly ? f.x + f.ax + m.x + m.s : x + jit(at, r), my = fly ? f.y + f.gy + m.y - 11 * m.s : y;
    const gap = lerp(34, 14, easeIn(seg(u, at.hit - 0.07, 0.07)));
    ctx.save(); ctx.globalAlpha = seg(u, at.hit - 0.07, 0.02) * (1 - seg(hs, 0, 0.05)); teeth(ctx, mx, my - gap, 1); teeth(ctx, mx, my + gap, -1); ctx.restore();
  }
  if (h <= 0) return;
  dashes(ctx, x, y, h / (at.stop + 0.12), [205, 250, 290, 335, 25, 155], 30, 62, 16, 3, PALE[0]);
  if (hs <= 0) return;
  ctx.globalAlpha = 1 - seg(hs, 0.1, 0.3);                                               // la morsure : quatre petits trous, vite effaces
  for (const [dx, dy] of [[-9, -12], [3, -12], [-9, 6], [3, 6]]) { ctx.fillStyle = BLOOD[0]; ctx.fillRect(x + dx - 3, y + dy - 3, 12, 12); ctx.fillStyle = BLOOD[2]; ctx.fillRect(x + dx, y + dy, 6, 6); }
  ctx.globalAlpha = 1;
  sparks(ctx, t, t0, x, y, { n: 14, life: 0.45, speed: 300, g: 900, arc: [190, 350], tones: PALE, seed: 4, size: 4, wide: 30 });
};
/* L'Araignee : deux piqures, la ou ses crochets se referment ; le venin gicle et tombe au sol. */
B.araignee = (ctx, u, t, r) => {
  const at = ATTACKS.araignee, h = r - at.hit, hs = h - at.stop, x = 952, y = 711; if (h <= 0) return;
  for (const d of [-14, 14]) {
    dashes(ctx, x + d, y, h / (at.stop + 0.14), [225, 315, 45, 135], 8, 28, 14, 3, VENOM[4]);
    ctx.globalAlpha = 1 - seg(hs, 0.3, 0.35); diamond(ctx, x + d, y, 2, 3, VENOM[0]); diamond(ctx, x + d, y, 1, 3, VENOM[2]); ctx.fillStyle = VENOM[4]; ctx.fillRect(Math.round((x + d) / 3) * 3, Math.round(y / 3) * 3, 3, 3); ctx.globalAlpha = 1;
  }
  drops(ctx, t, A0 + at.hit + at.stop, x, y, 12, 6, [VENOM[2], VENOM[4]], [VENOM[3], VENOM[2], VENOM[0]]);
};
/* Le Corbeau : un coup de bec, les plumes volent, puis le sang vole lui revient et le soigne. */
function lifeway(u) { // ou est le Corbeau, pour que les gouttes le suivent
  const f = FOES.corbeau, m = move("corbeau", "corbeau", u); return [f.x + f.ax + m.x, f.y + f.gy + m.y - 80 * m.s];
}
B.corbeau = (ctx, u, t, r) => {
  const at = ATTACKS.corbeau, h = r - at.hit, hs = h - at.stop, x = 956, y = 668; if (h <= 0) return;
  if (h < 0.05) diamond(ctx, x, y, 3, 4, "#fff8e0");
  dashes(ctx, x, y, h / (at.stop + 0.14), [236, 270, 304], 12, 54, 24, 3, "#ffe9df");
  if (hs <= 0) return;
  sparks(ctx, t, A0 + at.hit + at.stop, x, y, { n: 14, life: 0.5, speed: 320, g: 900, arc: [200, 340], tones: [BLOOD[3], BLOOD[2], BLOOD[1]], seed: 2, size: 4, wide: 20 });
  for (let i = 0; i < 9; i++) { const q = hs / (0.8 + 0.5 * hash(i, 1)); if (q >= 1) continue; const a = hash(i, 2) * 6.28, v = 60 + 110 * hash(i, 3); feather(ctx, x + Math.cos(a) * v * easeOut(Math.min(1, q * 2)) + 10 * Math.sin(q * 9 + i), y + Math.sin(a) * v * 0.7 * easeOut(Math.min(1, q * 2)) + 110 * q * q, a + q * 4, 1 - q * q, 0.9); }
  for (let i = 0; i < 16; i++) { // ce qu'il a bu
    const v = seg(hs, 0.12 + 0.028 * i, 0.5); if (v <= 0 || v >= 1) continue;
    const to = lifeway(u), from = [HX + (hash(i, 5) - 0.5) * 90, HY - 30 + (hash(i, 6) - 0.5) * 130], k = easeIn(v), mid = [lerp(from[0], to[0], 0.5) + (hash(i, 7) - 0.5) * 90, lerp(from[1], to[1], 0.5) - 60 - 80 * hash(i, 8)], p = (k2) => [(1 - k2) ** 2 * from[0] + 2 * k2 * (1 - k2) * mid[0] + k2 * k2 * to[0], (1 - k2) ** 2 * from[1] + 2 * k2 * (1 - k2) * mid[1] + k2 * k2 * to[1]], z = 4 + 4 * hash(i, 9);
    for (let j = 3; j >= 0; j--) { const [X, Y] = p(Math.max(0, k - 0.04 * j)); disc(ctx, X, Y, z * (1 - 0.2 * j), j ? BLOOD[1] : BLOOD[2], 2); }
  }
  const c = lifeway(u);                                                                  // le soin : des petites croix vertes montent autour de lui
  for (let i = 0; i < 7; i++) { const q = seg(hs, 0.5 + 0.06 * i, 0.5); if (q <= 0 || q >= 1) continue; ctx.globalAlpha = 1 - q * q; plus(ctx, c[0] + (hash(i, 11) - 0.5) * 150, c[1] + 40 - 70 * hash(i, 12) - 46 * q, hash(i, 13) > 0.5 ? 4 : 3, i % 3 ? "#69f0ae" : "#d8ffe9"); }
  ctx.globalAlpha = 1;
};
/* Le Gobelin : une entaille en biais, et l'or du heros saute dans sa poche. */
function coin(ctx, x, y, spin) { // une piece qui tourne sur elle-meme : sept pixels de 3 de haut, de sept a un de large
  const z = 3, W = [3.5, 2.5, 1.5, 0.5, 1.5, 2.5][Math.floor(spin) % 6], X = Math.round(x / z), Y = Math.round(y / z), inn = (a, b) => (a / W) ** 2 + (b / 3.5) ** 2 <= 1;
  for (let j = -3; j <= 3; j++) for (let i = -3; i <= 3; i++) {
    if (!inn(i, j)) continue;
    const edge = !inn(i - 1, j) || !inn(i + 1, j) || !inn(i, j - 1) || !inn(i, j + 1);
    ctx.fillStyle = W < 1 ? (Math.abs(j) > 2 ? GOLD[0] : GOLD[2]) : edge ? GOLD[0] : i === -1 && j < 1 ? GOLD[3] : i > 0 ? GOLD[1] : GOLD[2];
    ctx.fillRect((X + i) * z, (Y + j) * z, z, z);
  }
}
const CUT_A = [1046, 614], CUT_Z = [866, 816];      // de l'epaule droite a la hanche gauche
B.gobelin = (ctx, u, t, r) => {
  const at = ATTACKS.gobelin, h = r - at.hit, hs = h - at.stop, t0 = A0 + at.hit + at.stop, q = seg(u, at.hit - 0.07, 0.07);
  if (q > 0 && hs < 0.03) { // l'entaille, tracee d'un coup, blanche pendant l'arret
    const e = [lerp(CUT_A[0], CUT_Z[0], q), lerp(CUT_A[1], CUT_Z[1], q)];
    pline(ctx, CUT_A[0], CUT_A[1], e[0], e[1], 3, "#b9d2d6", 3); pline(ctx, CUT_A[0], CUT_A[1], e[0], e[1], 3, "#ffffff", 1);
  }
  if (h > 0) dashes(ctx, (CUT_A[0] + CUT_Z[0]) / 2, (CUT_A[1] + CUT_Z[1]) / 2, h / (at.stop + 0.12), [222, 42], 26, 78, 26, 4, PALE[0]);
  if (hs <= 0) return;
  ctx.globalAlpha = 1 - seg(hs, 0.03, 0.3); pline(ctx, CUT_A[0], CUT_A[1], CUT_Z[0], CUT_Z[1], 3, BLOOD[1], 1); ctx.globalAlpha = 1;   // la plaie, vite effacee
  for (const k of [0.2, 0.5, 0.8]) sparks(ctx, t, t0, lerp(CUT_A[0], CUT_Z[0], k), lerp(CUT_A[1], CUT_Z[1], k), { n: 7, life: 0.5, speed: 340, g: 900, arc: [170, 370], tones: PALE, seed: 9 + 10 * k, size: 4, wide: 20 });
  const fo = FOES.gobelin, home = [fo.x + 70, fo.y + 118], x = 965, y = 715;
  for (let i = 0; i < 5; i++) { // cinq pieces : elles sautent, puis filent vers lui
    const s = hs - 0.04 * i; if (s <= 0 || s > 1.05) continue;
    const up = [HX + 66 + 34 * i + 14 * hash(i, 2), 624 - 46 * hash(i, 3)], a = easeOut(seg(s, 0, 0.32)), b = easeIn(seg(s, 0.36, 0.5)), X = lerp(lerp(x, up[0], a), home[0], b), Y = lerp(lerp(y, up[1], a), home[1], b) - 50 * Math.sin(Math.PI * b);
    if (s > 0.86) { const k = (s - 0.86) / 0.19; ctx.globalAlpha = 1 - k; twinkle(ctx, home[0] + 16 * (i - 2), home[1] - 8, 12 * (1 - k), GOLD[3]); ctx.globalAlpha = 1; } else coin(ctx, X, Y, t * 14 + i);
  }
};
/* Le Kobold : la lance frappe de la pointe, et laisse un trou net. */
B.kobold = (ctx, u, t, r) => {
  const at = ATTACKS.kobold, h = r - at.hit, hs = h - at.stop, [x, y] = SPEAR_TO;
  if (u < 0 || u >= at.home) return;
  for (let i = 3; i > 0; i--) if (u > at.go && h < 0.04) spear(ctx, u - 0.016 * i, move("kobold", "kobold", u), 0.18);
  spear(ctx, u, move("kobold", "kobold", u), 1);
  if (h <= 0) return;
  if (h < 0.05) diamond(ctx, x, y, 5, 4, "#ffffff");
  dashes(ctx, x, y, h / (at.stop + 0.14), [180, 0], 22, 92, 36, 4, "#ffffff"); dashes(ctx, x, y, h / (at.stop + 0.14), [215, 325, 145, 35], 16, 58, 16, 3, PALE[1]);
  if (hs <= 0) return;
  sparks(ctx, t, A0 + at.hit + at.stop, x, y, { n: 16, life: 0.5, speed: 380, g: 900, arc: [160, 380], tones: PALE, seed: 7, size: 4, wide: 20 });
  const a = seg(hs, 0.12, 0.05) * (1 - seg(hs, 0.25, 0.3));                              // le trou, quand la lance se retire
  if (a > 0) { ctx.globalAlpha = a; diamond(ctx, x, y, 3, 3, BLOOD[0]); diamond(ctx, x, y, 1, 3, BLOOD[2]); ctx.globalAlpha = 1; }
};

/* ---- L'esquive : l'epee du paladin, celle de la Frappe validee le 04/12 et des ripostes (B260). Elle nait sous le
   Kobold, prend son elan et fauche la ou il se tenait : il n'y est plus. [s] : en secondes, 0 quand la lame passe. ---- */
function swordPose(s) {
  const f = FOES.kobold, c = [f.x + f.ax, f.y + f.gy - 120], L = 175, at = (x, y, a) => ({ p: [c[0] - x, c[1] + y], a: 180 - a });      // elle vient de la gauche : il s'ecarte vers la droite
  const born = at(40, 150, 270), wind = at(0.7 * L, -0.34 * L, 290), end = at(0.5 * L, 0.14 * L, 140);
  const mix = (A, Z, k) => ({ p: [lerp(A.p[0], Z.p[0], k), lerp(A.p[1], Z.p[1], k)], a: lerp(A.a, Z.a, k) });
  return s < -0.3 ? born : s < -0.14 ? mix(born, wind, easeOut(seg(s, -0.3, 0.16))) : mix(wind, end, easeIn(seg(s, -0.14, 0.16)));
}
B.esquive = (ctx, s) => {
  if (s < -0.46 || s > 0.3) return;
  const q = swordPose(s), L = 175, tip = (o, k) => [o.p[0] + Math.cos(o.a * Math.PI / 180) * L * k, o.p[1] + Math.sin(o.a * Math.PI / 180) * L * k];
  if (s > -0.14) { // la trainee de la lame, dans le vide
    const from = Math.max(-0.14, s - 0.07), fade = 1 - seg(s, 0.04, 0.2);
    for (const [win, a] of [[1, 0.3], [0.45, 0.4]]) {
      const P = []; for (let k = 0; k <= 12; k++) P.push(swordPose(lerp(lerp(s, from, win), s, k / 12)));
      ctx.fillStyle = "rgba(255,248,225," + a * fade + ")"; ctx.beginPath();
      P.forEach((o, k) => { const e = tip(o, 1); if (k) ctx.lineTo(e[0], e[1]); else ctx.moveTo(e[0], e[1]); });
      for (let k = 12; k >= 0; k--) { const e = tip(P[k], 0.3); ctx.lineTo(e[0], e[1]); }
      ctx.fill();
    }
  }
  ctx.save(); ctx.globalAlpha = seg(s, -0.46, 0.08) * (1 - seg(s, 0.06, 0.2)); ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(q.p[0]), Math.round(q.p[1])); ctx.rotate((q.a + 90) * Math.PI / 180); ctx.drawImage(IMG["sprites/epee_paladin"], -30, -175); ctx.restore();
};
/* Un mot qui claque : il grossit d'un coup, tient, puis s'efface en montant. */
function shout(ctx, t, t0, text, x, y, color) {
  const u = t - t0; if (u < 0 || u > 1.2) return;
  const z = 1 + 0.5 * (1 - easeOut(seg(u, 0, 0.1)));
  ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.8, 0.4); ctx.translate(x, y - 26 * easeOut(seg(u, 0.25, 0.9))); ctx.scale(z, z);
  ctx.font = "700 36px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle"; ctx.lineJoin = "round";
  ctx.strokeStyle = "rgba(10,20,14,.9)"; ctx.lineWidth = 6; ctx.strokeText(text, 0, 0); ctx.fillStyle = color; ctx.fillText(text, 0, 0); ctx.restore();
}
/* L'icone de l'etat pose sur le heros, a cote de sa Puissance et de son Armure, comme chez les slimes (B260) : elle
   claque en gros pixels, puis reste. Celle du Poison (effect_icons.json : une fiole, en vert) est redessinee ici. */
const ICONS = {
  poison: [["..ooooo..", "...o.o...", "...o.o...", "...o.o...", "..o...o..", "..o...o..", ".o.....o.", ".oyyyyyo.", "oyyywyyyo", "oyyyyyyyo", "oyyyyyyyo", ".ooooooo."], { o: "#69f0ae", y: "#2fbf7a", w: "#e8fff3" }],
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

/* ---- Le heros : il encaisse. [r] : le temps reel de l'action. ---- */
const HL = canvas(HERO.w, HERO.h), TINT = { rat: "255,236,205", araignee: "90,225,120", kobold: "255,236,205", corbeau: "255,120,110", gobelin: "255,236,205" };
function hero(ctx, key, r) {
  const at = ATTACKS[key], h = at ? r - at.hit : -1, today = key.startsWith("auj_");
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) { // il prend la couleur du coup : tout l'arret, puis elle s'efface vite
    HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[at.who]) + "," + (today ? 0.55 * (1 - seg(h, 0.06, 0.35)) : 0.58 * (1 - seg(h, at.stop + 0.03, 0.26))) + ")"; HL.fillRect(130, 72, 240, HERO.h);
  }
  if (today || h <= 0) { ctx.drawImage(HL.canvas, HERO.x, HERO.y + (h > 0 ? Math.round(9 * (1 - seg(h, 0, 0.28)) * (h < 0.05 ? h / 0.05 : 1)) : 0)); return; }
  /* Le corps recule dans le sens du coup, tient pendant l'arret, puis revient ; sa barre de vie et ses deux boutons
     ne bougent pas. */
  const f = FOES[at.who], c = [f.x + f.ax, f.y + f.gy - 0.45 * f.h], len = Math.hypot(HX - c[0], HY - c[1]);
  const push = 13 * Math.min(1, h / 0.03) * (1 - easeOut(seg(h - at.stop, 0.03, 0.3)));
  const dx = Math.round((HX - c[0]) / len * push), dy = Math.round((HY - c[1]) / len * push), T = 62;
  ctx.drawImage(HL.canvas, 0, 0, HERO.w, T, HERO.x, HERO.y, HERO.w, T);
  ctx.drawImage(HL.canvas, 0, T, 130, HERO.h - T, HERO.x, HERO.y + T, 130, HERO.h - T);
  ctx.drawImage(HL.canvas, 370, T, 125, HERO.h - T, HERO.x + 370, HERO.y + T, 125, HERO.h - T);
  ctx.drawImage(HL.canvas, 130, T, 240, HERO.h - T, HERO.x + 130 + dx, HERO.y + T + dy, 240, HERO.h - T);
}
function shake(key, r) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const h = r - at.hit; if (h < 0 || h >= 0.22) return [0, 0];
  const a = at.quake * (1 - h / 0.22), k = Math.floor(r * 60);
  return [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
}
function render(ctx, key, t) {
  /* [r] : le temps reel de l'action ; [u] : le meme, arrete pendant l'arret sur image ; [lag] : le retard pris. */
  const at = ATTACKS[key], today = key.startsWith("auj_") || key === "vide", r = at ? t - A0 : -1, u = today ? r : held(at, r), lag = r - u, [sx, sy] = shake(key, r);
  const lead = at && at.dodge ? -at.lead : 0;
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.t_decor, 0, 0);
  const M = {}; for (const n in FOES) M[n] = move(n, key, u);
  if (at && at.stop && !today) M[at.who].x += jit(at, r);
  for (const n in FOES) { // les ombres : celle de qui bondit s'efface et glisse au sol
    const f = FOES[n], m = M[n], land = n === "gobelin" ? Math.max(0, m.k * 4 - 3) : 0;
    ctx.globalAlpha = n === "kobold" ? 1 : Math.max(land, 1 - Math.min(1, m.k * 3)); ctx.drawImage(IMG["sprites/" + n + "_ombre"], Math.round(f.x + m.x), Math.round(f.y + (at && at.dodge ? m.y : m.k ? (GOAL[n].to[1] - f.y - f.gy) * m.k : 0))); ctx.globalAlpha = 1;
  }
  let over = null;
  for (const n in FOES) {
    const f = FOES[n], me = at && at.who === n, T = me ? t - lag : t;
    if (today) { const dash = me && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + n], f.x, f.y + dash); continue; }
    if (M[n].k > 0.12) { over = n; continue; }
    if (me && at.dodge && u > lead) for (let i = 3; i > 0; i--) { const p = move(n, key, Math.max(lead, u - 0.045 * i)), far = Math.hypot(p.x - M[n].x, p.y - M[n].y); if (far > 5 && u < 0.3) actor(ctx, n, key, T, u, p, 0.22); }
    actor(ctx, n, key, T, u, M[n], 1);
    if (!(me && u > lead && u < at.home)) around(ctx, n, t);
    if (n === "gobelin" && !(me && u > 0 && u < at.home)) gleam(ctx, t);
  }
  if (!today && at && u > lead) { const f = FOES[at.who]; if (!at.dodge && at.who !== "kobold" && at.who !== "corbeau") { dust(ctx, f.x + f.ax, f.y + f.gy, u - at.go, 8); dust(ctx, f.x + f.ax, f.y + f.gy, u - at.home, 8); } if (at.dodge) dust(ctx, f.x + f.ax, f.y + f.gy, u - lead, 10); }
  for (const n in FOES) ctx.drawImage(IMG["sprites/" + n + "_pile" + (key === "corbeau" && u > ATTACKS.corbeau.hit + 0.6 ? (n === "corbeau" ? "_soin" : "") : "")], FOES[n].pile[0], FOES[n].pile[1]);
  hero(ctx, key, r);
  if (over) { // celui qui bondit passe devant le heros
    if (u < at.land) for (let i = 3; i > 0; i--) { const p = move(over, key, Math.max(at.go, u - 0.022 * i)); actor(ctx, over, key, t, u, p, 0.16); }
    actor(ctx, over, key, t - lag, u, M[over], 1);
  }
  if (at && !today && B[key] && u > -0.6) B[key](ctx, u, t, r);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.t_ui, 0, 0);
  const late = at && at.stop && !today ? at.stop : 0;
  if (at && at.value) floating(ctx, t, A0 + at.hit, at.value, key === "gobelin" ? 830 : 1090, 690, "#f87171", 38);
  if (key === "gobelin") floating(ctx, t, A0 + at.hit + late + 0.02, "−5 or", 960, 560, "#ffd54f", 34);
  if (key === "corbeau") floating(ctx, t, A0 + at.hit + late + 0.6, "+3", 1455, 430, "#69f0ae", 34);
  if (key === "esquive") shout(ctx, t, A0, "Esquive !", 1110, 170, "#69f0ae");
  if (at && at.state && !today) state(ctx, at.state, r - at.hit);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
