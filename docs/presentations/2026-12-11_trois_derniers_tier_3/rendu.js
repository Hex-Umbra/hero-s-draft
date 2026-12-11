/* Le moteur de la maquette des trois derniers ennemis du tier 3 (P-56, 2026-12-11) : Necromancien novice, Ogre
   bourrin, Gargouille animee. Tout est fait par le moteur, a partir des sprites livres : ce qui bouge beaucoup (un bras,
   un tronc, une aile, un crane) est decoupe au montage, et ce qu'il cachait est repeint ; une manche, un ventre sont
   deplaces de quelques pixels par un champ ; les flammes, les pierres et les trainees sont dessinees.
   Scenes : "vide" et "vide_phase" (aujourd'hui), "repos" et "repos_phase" (l'Ogre en rage, la Gargouille eveillee), une
   par action, et "auj_..." (l'action, aujourd'hui). */
window.EnnemisRendu = (() => {
const HERO = { x: 702, y: 537, w: 495, h: 407, chest: [955, 715], feet: [955, 925] };
/* Les sprites. [ax, gy] : le pied, en pixels du sprite ; [pad] : la marge autour du sprite, pour ce qui en deborde. */
const SKINS = {
  necromancien: { w: 194, h: 316, ax: 97, gy: 304, pad: 14 },
  ogre: { w: 265, h: 346, ax: 132, gy: 334, pad: 14 },
  gargouille_pierre: { w: 209, h: 316, ax: 104, gy: 304, pad: 4 },
  gargouille_eveillee: { w: 222, h: 316, ax: 111, gy: 304, pad: 14 },
  squelette: { w: 183, h: 316, ax: 91, gy: 304, pad: 4 },
};
/* [feet] : le pied, sur le plateau a trois ; [feet4] : a quatre, quand le Necromancien a son Squelette ; [pile] : la
   pile, depuis le pied. */
const FOES = {
  necro: { skin: "necromancien", feet: [557, 576], feet4: [395, 629], pile: [-88, -447], seed: 0.4 },
  squelette: { skin: "squelette", feet: [751, 542], feet4: [751, 542], pile: [-88, -447], seed: 1.1, guest: 1 },
  ogre: { skin: "ogre", feet: [960, 530], feet4: [1169, 542], pile: [-88, -476], seed: 2.2 },
  gargouille: { skin: "gargouille_pierre", feet: [1363, 576], feet4: [1525, 629], pile: [-88, -447], seed: 4 },
};
const FPS = 12, A0 = 0.8;
const BOLT = ["#a8690f", "#f2c531", "#ffe98a", "#fffbe6"];
const BLOOD = ["#ffc0a8", "#ff5a50", "#b3202c"];
const STEEL = ["#15407d", "#2f7fe0", "#7cc0ff", "#e8f6ff"];
const SOUL = ["#0c3a1a", "#1f7a34", "#57c45a", "#a8f08a", "#f2ffe0"];
const GLOOM = ["#0e0917", "#241338", "#4a2a70", "#8a5cb8"];
const DIRT = ["#8a7a5c", "#5d4c36", "#33281c"];
const WOOD = ["#3a2415", "#a8794a", "#f3dfb4"];
const STONE = ["#101318", "#4a5156", "#8b9391", "#d5dccc"];
/* [go] : il s'elance ; [land] : il est sur le heros ; [hit] : le coup ; [hold] : il repart ; [home] : il est revenu. */
const ATTACKS = {
  invocation: { who: "necro", still: 1, call: 1, go: 0.3, land: 0.6, hit: 99, hold: 1.35, home: 1.7, quake: 0, cycle: 4.4 },
  trait: { who: "necro", still: 1, go: 0.5, land: 0.64, hit: 0.66, hold: 0.8, home: 1.25, quake: 7, value: "-15", cycle: 3.6 },
  poing: { who: "ogre", go: 0.38, land: 0.54, hit: 0.62, hold: 0.82, home: 1.38, quake: 9, value: "-22", cycle: 3.5 },
  ecrase: { who: "ogre", go: 0.42, land: 0.76, hit: 0.76, hold: 1.06, home: 1.62, quake: 12, value: "-35", cycle: 3.9 },
  rage: { who: "ogre", still: 1, phase: "💢 Rage !", go: 0.1, land: 0.6, hit: 99, hold: 1.7, home: 2.05, quake: 0, cycle: 4.4 },
  massue: { who: "ogre", go: 0.66, land: 0.82, hit: 0.94, hold: 1.16, home: 1.8, quake: 12, value: "-29", cycle: 4.1 },
  enorme: { who: "ogre", go: 0.74, land: 0.96, hit: 1.1, hold: 1.5, home: 2.2, quake: 17, value: "-44", cycle: 4.8 },
  carapace: { who: "gargouille", still: 1, self: "+26", go: 0.2, land: 0.45, hit: 99, hold: 2.85, home: 3.2, quake: 0, cycle: 4.2 },
  chute: { who: "gargouille", go: 0.36, land: 0.74, hit: 0.74, hold: 1.02, home: 1.6, quake: 12, value: "-20", cycle: 3.8 },
  eveil: { who: "gargouille", still: 1, phase: "👁️ Éveil !", go: 0.1, land: 0.95, hit: 99, hold: 1.7, home: 2, quake: 0, cycle: 4.6 },
  griffes: { who: "gargouille", go: 0.36, land: 0.5, hit: 0.56, hit2: 0.94, hold: 1.04, home: 1.55, quake: 7, value: "-13", cycle: 3.9 },
};
/* "auj_<action>" : la meme, comme le jeu la montre aujourd'hui (l'elan de 50 px, le coup a 0,20 s). */
for (const k of Object.keys(ATTACKS)) { const a = ATTACKS[k]; ATTACKS["auj_" + k] = { who: a.who, self: a.self, call: a.call, phase: a.phase, hit2: a.hit2 && 0.2, hit: a.hit > 9 ? 99 : 0.2, quake: 0, value: a.value, cycle: a.cycle }; }
const CYCLES = { vide: 4, vide_phase: 4, repos: 60, repos_phase: 60 };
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

/* ---- Les champs : pour chaque sprite, de combien se deplace un pixel quand une partie bouge d'une unite. ---- */
const ramp = (a) => { const u = cl(a); return u * u * (3 - 2 * u); };
const bell = (x, y, cx, cy, rx, ry) => Math.exp(-(((x - cx) / rx) ** 2) - ((y - cy) / ry) ** 2);
const turn = (x, y, px, py, w) => [-(y - py) * w, (x - px) * w];   // une rotation, pour de petits angles
const wave = (w, k, ph) => (x, y) => { const v = w(x, y); return v > 0.01 ? [v * Math.sin(k * y + ph), 0] : undefined; };
const line = (y, pts) => { for (let i = 1; i < pts.length; i++) if (y <= pts[i][0]) return lerp(pts[i - 1][1], pts[i][1], cl((y - pts[i - 1][0]) / (pts[i][0] - pts[i - 1][0]))); return pts[pts.length - 1][1]; };
const SLEEVE = (x, y) => x < 70 ? ramp((y - 165) / 45) * ramp((62 - x) / 14) * ramp((234 - y) / 12) : ramp((y - 150) / 40) * ramp((x - 140) / 8) * ramp((232 - y) / 10);
const LOIN = (x, y) => ramp((y - 205) / 40) * ramp((x - 112) / 6) * ramp((172 - x) / 8);
const FIELDS = {
  necromancien: {
    sleeveA: wave(SLEEVE, 0.07, 0), sleeveB: wave(SLEEVE, 0.07, Math.PI / 2),
    hood: (x, y) => { const w = ramp((92 - y) / 26) * ramp((x - 44) / 10) * ramp((149 - x) / 8); return w > 0.01 ? turn(x, y, 96, 100, w) : undefined; },
    breath: (x, y) => [(x - 96) / 40 * bell(x, y, 96, 170, 34, 60), 0],
  },
  ogre: {
    clothA: wave(LOIN, 0.06, 0), clothB: wave(LOIN, 0.06, Math.PI / 2),
    breath: (x, y) => [(x - 152) / 60 * bell(x, y, 152, 140, 46, 40), 0.35 * bell(x, y, 148, 160, 40, 24) - 0.5 * bell(x, y, 160, 80, 60, 30)],
    head: (x, y) => [0, ramp((x - 112) / 6) * ramp((188 - x) / 8) * ramp((92 - y) / 18)],
  },
  gargouille_pierre: {},
  gargouille_eveillee: {
    breath: (x, y) => [(x - 111) / 40 * bell(x, y, 111, 100, 36, 34), -0.4 * bell(x, y, 111, 80, 60, 30)],
    head: (x, y) => [0, ramp((x - 66) / 6) * ramp((155 - x) / 6) * ramp((88 - y) / 16)],
  },
  squelette: {},
};
/* ---- Les pieces decoupees : quels pixels en sont, et le pivot. ---- */
const green = (p) => p[3] && p[1] > 90 && p[1] > 1.25 * p[0] && p[1] > 1.25 * p[2];
const HAND = (x, y) => y < 96 || (y < 118 && x > 78 + (y - 96) * 0.8);                                          // son bras, par-dessus le tronc
const ARML = (x, y) => y < 62 ? x < 102 && y > 34 : y < 119 && (HAND(x, y) || (x < 52 && y < 107)) && x < line(y, [[62, 108], [70, 107], [78, 117], [88, 122], [100, 125], [112, 124], [118, 104]]) && !(y > 106 && x < 78);
const ARMR = (x, y) => y > 66 && y < 222 && x >= (y < 100 ? 200 : y < 135 ? 199 : y < 160 ? 207 : 214);
const CHAIN = (x, y) => x >= 245 && y >= 212 && y < 257;
const TRONC = (x, y) => y >= 94 && x <= line(y, [[285, 99], [300, 106], [312, 112], [316, 122], [322, 132], [328, 146]]) && !(x < 52 && y < 107) && !(y < 118 && HAND(x, y));
const WINGS = (x, y) => x < line(y, [[30, 52], [46, 52], [64, 63], [67, 56], [75, 46], [100, 42], [130, 42], [145, 44], [152, 38], [190, 38], [205, 40]]) && y < 228;
const WINGA = (x, y) => y < 214 && x < line(y, [[46, 62], [50, 70], [57, 68], [60, 55], [94, 54], [108, 54], [114, 42], [138, 42], [146, 37], [213, 37]]);
const oval = (cx, cy, rx, ry) => (x, y) => ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1;
const PIECES = {
  necromancien: {
    skull: { at: [157, 100], has: (x, y, p) => !green(p) && x >= 146 && y > 38 && y < 104 && (x >= 150 || y >= 84) && (y < 92 || Math.abs(x - 156) < 10) },
    flame: { at: [74, 142], has: (x, y, p) => x > 58 && x < 92 && y > 70 && y < 150 && green(p) },
  },
  ogre: {
    tronc: { at: [98, 54], has: TRONC },
    armL: { at: [98, 54], has: ARML, cap: oval(104, 50, 15, 15) },
    armR: { at: [212, 72], has: ARMR, left: (x, y) => y < 92 && x < 234, cap: oval(213, 75, 20, 24) },
    chain: { at: [252, 212], has: CHAIN, on: "armR" },
  },
  gargouille_pierre: { wingL: { at: [46, 60], has: WINGS }, wingR: { at: [162, 60], has: (x, y) => WINGS(208 - x, y) } },
  gargouille_eveillee: { wingL: { at: [62, 52], has: WINGA }, wingR: { at: [159, 52], has: (x, y) => WINGA(221 - x, y) } },
};
/* Le socle : il reste en place quand elle s'envole. */
const SOCLE = {
  gargouille_pierre: (x, y) => y >= 238,
  gargouille_eveillee: (x, y) => y >= 225 || (x >= 160 && x <= 171 && y >= 192 && y <= 205),
};
/* Ce qu'une piece cachait, repeint : [get(x, y)] : un pixel du sprite. Rend [r, v, b], ou null (rien). */
const FILL = {
  necromancien: (x, y, get) => { if (x > 100) return null; for (let k = 1; k < 26; k++) for (const s of [1, -1]) { const p = get(x + s * k, y); if (p[3] && !green(p)) return p; } return null; },
  ogre: (x, y, get) => {
    if (x > 190) { const e = 206 - x; return y < 90 || y > 134 || e < 0 ? null : e < 2 ? [16, 22, 26] : hash(x >> 1, y >> 1) > 0.5 ? [62, 74, 74] : [54, 66, 68]; }
    if (y > 306 && x > 111) return e0(x, y);
    if (x >= 99 && y < 120) { const p = get(282 - x, y); return p[3] ? [p[0] * 0.62, p[1] * 0.64, p[2] * 0.66] : [38, 48, 52]; }
    return null;
  },
};
const e0 = (x, y) => hash(x >> 1, y >> 1) > 0.5 ? [23, 40, 48] : [27, 46, 54];
const IMG = {}, CUT = {}, RIG = {};
const NAMES = ["g_decor", "g_heros", "g_ui"];
for (const n in SKINS) NAMES.push("sprites/" + n, "sprites/" + n + "_ombre");
for (const n of ["necro", "necro_trait", "squelette", "ogre", "ogre_ecrase", "ogre_rage", "ogre_enorme", "gargouille", "gargouille_armure", "gargouille_chute", "gargouille_eveil"]) NAMES.push("sprites/" + n + "_pile");
function picture(w, h, data) { const c = canvas(w, h); c.putImageData(new ImageData(data, w, h), 0, 0); return c.canvas; }
/* Sa peau, rouge de rage : les gris du sprite, sans le bois, les poils ni l'os. */
function hot(d) { const o = new Uint8ClampedArray(d); for (let i = 0; i < d.length; i += 4) { const [r, g, b] = [d[i], d[i + 1], d[i + 2]], hi = Math.max(r, g, b), lo = Math.min(r, g, b); if (hi > 40 && hi - lo < 46 && b > r * 0.72) { const l = (r + g + b) / 3; o[i] = Math.min(255, l * 1.32 + 12); o[i + 1] = l * 0.56; o[i + 2] = l * 0.5; } } return o; }
function prepare() {
  for (const n in SKINS) {
    const f = SKINS[n], [w, h] = [f.w, f.h], c = canvas(w, h, true); c.drawImage(IMG["sprites/" + n], 0, 0);
    const d = c.getImageData(0, 0, w, h).data, open = new Uint8ClampedArray(d), bare = new Uint8ClampedArray(d), dark = new Uint8ClampedArray(d), white = new Uint8ClampedArray(d), get = (x, y) => x < 0 || y < 0 || x >= w || y >= h ? [0, 0, 0, 0] : d.subarray(4 * (y * w + x), 4 * (y * w + x) + 4);
    CUT[n] = {};
    for (const k in PIECES[n]) {
      const p = PIECES[n][k], a = new Uint8ClampedArray(d.length);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const i = 4 * (y * w + x); if (!d[i + 3] || !p.has(x, y, d.subarray(i, i + 4))) continue;
        if (k !== "chain" && n === "ogre" && CHAIN(x, y)) continue;
        a.set(d.subarray(i, i + 4), i); if (p.left && p.left(x, y)) continue;
        const v = FILL[n] && FILL[n](x, y, get); if (v) bare.set([v[0], v[1], v[2], 255], i); else bare[i + 3] = 0;
      }
      if (k === "tronc") for (let y = 96; y < 119; y++) for (let x = 54; x < 99; x++) if (HAND(x, y)) { const v = get(x, y + 34); if (v[3]) a.set(v, 4 * (y * w + x)); }   // le haut du tronc, sous sa main
      CUT[n][k] = picture(w, h, a); if (n === "ogre" && k !== "tronc") CUT[n][k + "R"] = picture(w, h, hot(a));
      if (p.cap) { const b = new Uint8ClampedArray(d); for (let i = 0; i < d.length; i += 4) if (!p.cap((i / 4) % w, Math.floor(i / 4 / w))) b[i + 3] = 0; CUT[n][k + "_cap"] = picture(w, h, b); CUT[n][k + "_capR"] = picture(w, h, hot(b)); }
    }
    for (let i = 0; i < d.length; i += 4) if (d[i + 3]) { dark.set([18, 15, 24], i); white.set([255, 246, 232], i); }
    const looks = { open, bare, dark, white };
    if (n === "ogre") { looks.bareR = hot(bare); looks.barewhite = new Uint8ClampedArray(bare); for (let i = 0; i < d.length; i += 4) if (bare[i + 3]) looks.barewhite.set([255, 246, 232], i); }
    if (SOCLE[n]) {
      const s = new Uint8ClampedArray(d), st = new Uint8ClampedArray(d), fly = new Uint8ClampedArray(bare);
      for (let i = 0; i < d.length; i += 4) if (SOCLE[n]((i / 4) % w, Math.floor(i / 4 / w))) st[i + 3] = fly[i + 3] = 0; else s[i + 3] = 0;
      if (n === "gargouille_eveillee") for (let y = 208; y < 263; y++) for (let x = 0; x < 53; x++) if (y > 214) st[4 * (y * w + x) + 3] = fly[4 * (y * w + x) + 3] = s[4 * (y * w + x) + 3] = 0;   // sa queue, tenue par le socle : cachee en vol
      CUT[n].socle = picture(w, h, s); looks.statue = st; looks.fly = fly;
    }
    const src = {}; for (const k in looks) src[k] = new Uint32Array(looks[k].buffer);
    const P = f.pad, W = w + 2 * P, H = h + 2 * P, fields = {};
    for (const k in FIELDS[n]) { // [A] : le deplacement de chaque pixel ; [r0, r1] : les lignes ou il n'est pas nul
      const A = new Float32Array(W * H * 2); let r0 = H, r1 = 0;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = FIELDS[n][k](x - P, y - P); if (v && Math.abs(v[0]) + Math.abs(v[1]) > 0.015) { A[2 * (y * W + x)] = v[0]; A[2 * (y * W + x) + 1] = v[1]; r0 = Math.min(r0, y); r1 = Math.max(r1, y + 1); } }
      fields[k] = { A, r0, r1 };
    }
    RIG[n] = { P, W, H, fields, src, kept: new Map(), D: new Float32Array(W * H * 2), im: canvas(W, H).createImageData(W, H) };
  }
  { // le crane d'ombre : son crane, en violet sombre
    const [x0, y0, w, h] = [148, 40, 42, 52], c = canvas(w, h, true); c.drawImage(IMG["sprites/necromancien"], -x0, -y0);
    const im = c.getImageData(0, 0, w, h), d = im.data; for (let i = 0; i < d.length; i += 4) if (d[i + 3]) { if ((i / 4) % w < 4 && i / 4 / w > 42) { d[i + 3] = 0; continue; } const l = (d[i] + d[i + 1] + d[i + 2]) / 3; d.set(rgb(GLOOM[l > 180 ? 3 : l > 110 ? 2 : l > 50 ? 1 : 0]), i); }
    c.putImageData(im, 0, 0); CUT.spectre = c.canvas;
  }
  const hc = canvas(HERO.w, HERO.h); hc.drawImage(IMG.g_heros, -HERO.x, -HERO.y); CUT.hero = hc.canvas;
}
/* Le sprite de [n], ses parties deplacees de [amp] ; [look] : quelle version du sprite. Gardee tant qu'elle sert. */
function warped(n, amp, look) {
  const g = RIG[n], f = SKINS[n], names = Object.keys(g.fields).filter((k) => Math.abs(amp[k] || 0) > 0.004), key = look + names.map((k) => k + amp[k].toFixed(3)).join();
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
  poing: { to: [884, 822], s: 1.12, arc: 24 },
  ecrase: { to: [952, 688], s: 1.14, arc: 300, over: 1 },
  massue: { to: [905, 850], s: 1.14, arc: 40 },
  enorme: { to: [1014, 822], s: 1.2, arc: 190 },
  chute: { to: [955, 788], s: 1.08, over: 1 },
  griffes: { to: [955, 800], s: 1.12, over: 1 },
};
const easeInOut = (u) => u * u * (3 - 2 * u);
const spring = (x, a) => 1 + a * Math.exp(-6 * x) * Math.cos(22 * x);
const wide = (q) => q < 1 ? 1 + (1 - q) * 0.6 : 1 / Math.sqrt(q);
const linear = (u) => u;
const keys = (u, list) => { for (let i = 1; i < list.length; i++) if (u <= list[i][0]) { const [a, va] = list[i - 1], [b, vb, e] = list[i]; return lerp(va, vb, (e || easeInOut)(cl((u - a) / (b - a)))); } return list[list.length - 1][1]; };
const bare_ = (key) => key.replace("auj_", "");
const phased = (key, n) => /_phase$/.test(key) || (n === "ogre" ? /massue|enorme/ : /griffes/).test(key);
const SNAP = 0.95;                              // l'eveil : la pierre eclate
const skin = (n, key, u) => n === "gargouille" && (phased(key, n) || (key === "eveil" && u > SNAP) || (key === "auj_eveil" && u > 0)) ? "gargouille_eveillee" : FOES[n].skin;
const heat = (key, u) => phased(key, "ogre") ? 0.8 : key === "rage" ? 0.8 * seg(u, 0.3, 0.6) : 0;
const slide = (key, u) => key.endsWith("trait") || (key === "auj_invocation" && u > 0.2) ? 1 : key === "invocation" ? easeInOut(seg(u, 0.36, 0.3)) : 0;
const stand = (n, key, u) => { const f = FOES[n], k = slide(key, u); return [lerp(f.feet[0], f.feet4[0], k), lerp(f.feet[1], f.feet4[1], k)]; };
const RISE = 0.66;                              // le Squelette sort de terre
const present = (n, key, u) => !FOES[n].guest || key.endsWith("trait") || (key === "invocation" && u > RISE) || (key === "auj_invocation" && u > 0.2);
function move(n, key, u) {
  const at = ATTACKS[key], m = { x: 0, y: 0, s: 1, q: 1, k: 0 };
  if (!at || at.who !== n || key.startsWith("auj_") || u < 0) return m;
  const j = seg(u, at.hold, at.home - at.hold), shiver = (a, b, p) => u > a && u < b ? Math.round(p * Math.sin(u * 92)) : 0, prep = easeOut(seg(u, 0, 0.22)), [sx, sy] = FOES[n].feet;
  if (at.phase) m.x = Math.round(7 * Math.sin(u * 60) * (1 - seg(u, 0, 0.18)));                                   // le coup qui l'a fait passer sous la moitie
  if (key === "rage") { const r = seg(u, 0.62, 0.1) * (1 - seg(u, at.hold, 0.3)); m.q = u < 0.62 ? 1 - 0.06 * easeOut(seg(u, 0.2, 0.36)) : 1 + 0.06 * r; m.s = 1 + 0.07 * r; m.x += shiver(0.3, 0.62, 2) + (r > 0 ? Math.round(2.4 * r * Math.sin(u * 88)) : 0); return m; }
  if (key === "eveil") { const a = seg(u, 0.16, SNAP - 0.16); if (u < SNAP) { m.x += Math.round(lerp(0.6, 3.6, a) * Math.sin(u * 95)) * (u > 0.16 ? 1 : 0); m.q = 1 - 0.03 * a; } else { m.s = 1 + 0.13 * Math.exp(-4 * (u - SNAP)); m.x = Math.round(3 * Math.sin(u * 90) * (1 - seg(u, SNAP, 0.6))); } return m; }
  if (key === "carapace") { m.q = u < 0.45 ? 1 : spring(u - 0.45, -0.03); return m; }
  if (at.still) return m;
  const g = GOAL[key], dx = g.to[0] - sx, dy = g.to[1] - sy, place = (k) => { m.k = k; m.x = dx * k; m.y = dy * k; m.s = lerp(1, g.s, k); };
  if (key === "griffes" && u >= at.go && u < at.home) { // a travers le heros, dans un sens, puis dans l'autre
    m.k = 1; m.s = keys(u, [[at.go, 1], [0.5, g.s], [at.hold, g.s], [at.home, 1]]);
    m.x = keys(u, [[at.go, 0], [0.44, 60, easeOut], [0.64, 640 - sx, linear], [0.74, 600 - sx, easeOut], [0.84, 620 - sx], [1.04, 1270 - sx, linear], [1.2, 1330 - sx, easeOut], [at.home, 0]]);
    m.y = keys(u, [[at.go, 0], [0.44, -40, easeOut], [0.56, 800 - sy, easeIn], [0.64, 760 - sy, linear], [0.76, 660 - sy, easeOut], [0.84, 660 - sy], [0.94, 800 - sy, easeIn], [1.04, 700 - sy, linear], [1.2, 520 - sy, easeOut], [at.home, 0, easeIn]]);
    return m;
  }
  if (key === "chute" && u >= at.go && u < at.hold) { // droit en l'air, hors de l'ecran, puis comme une pierre
    m.k = 1; m.s = keys(u, [[at.go, 1], [0.6, g.s]]);
    if (u < 0.62) { m.x = keys(u, [[at.go, 0], [0.58, dx * 0.4]]); m.y = -easeOut(seg(u, at.go, 0.22)) * 900; m.q = 1.08; }
    else { m.x = dx; m.y = lerp(-900, dy, easeIn(seg(u, 0.64, at.land - 0.64))); m.q = u < at.land ? 1.08 : spring(u - at.land, -0.1); }
    return m;
  }
  if (u < at.go) { m.x = shiver(0.16, at.go, 1.7); m.q = lerp(1, /massue|enorme/.test(key) ? 0.95 : 0.88, prep); }
  else if (u < at.land) { const v = seg(u, at.go, at.land - at.go); place(key === "ecrase" ? easeInOut(v) : easeIn(v)); m.y -= g.arc * Math.sin(Math.PI * (key === "ecrase" ? v ** 0.75 : v)); m.q = 1 + 0.06 * Math.sin(Math.PI * v); }
  else if (u < at.hold) { place(1); m.q = key === "enorme" ? (u < at.hit ? 1.04 : spring(u - at.hit, -0.16)) : spring(u - at.land, key === "ecrase" ? -0.16 : -0.07); }
  else if (u < at.home) { place(1 - easeInOut(j)); m.y -= (key === "enorme" ? 130 : 100) * Math.sin(Math.PI * j); }
  else m.q = spring(u - at.home, n === "gargouille" ? -0.03 : -0.08);
  return m;
}

/* ---- Les parties qui bougent : au repos, puis pendant l'action. ---- */
const acts = (n, key, u) => { const at = ATTACKS[key]; return at && at.who === n && u >= 0 && u < at.home && !key.startsWith("auj_") ? at : null; };
function parts(sk, n, key, t, u) {
  t = Math.floor(t * FPS) / FPS; u = u < 0 ? -1 : Math.floor(u * 30) / 30;      // au pas du pixel art, et moins de calcul
  const f = FOES[n], T = t + 20 + f.seed, at = acts(n, key, u), fly = at && !at.still && u >= at.go && u < at.hold ? 1 : 0;
  if (sk === "necromancien") { const a = at ? 5 : 2.6, w = at ? 8 : 2; return { sleeveA: a * Math.sin(T * w), sleeveB: a * Math.cos(T * w), hood: at ? -0.05 : 0.02 * Math.sin(T * 1.3), breath: 1.2 * Math.sin(T * 1.5) }; }
  if (sk === "ogre") { const a = fly ? 8 : 2.4, w = fly ? 12 : 2, roar = key === "rage" && at && u > 0.62 && u < at.hold, r = heat(key, u) > 0.5; return { clothA: a * Math.sin(T * w), clothB: a * Math.cos(T * w), breath: roar ? 6 : (r ? 4 : 3.4) * Math.sin(T * (r ? 3.4 : 1.7)), head: roar ? -5 : 1.4 * Math.sin(T * (r ? 3.4 : 1.7) + 1) }; }
  if (sk === "gargouille_eveillee") return { breath: 3 * Math.sin(T * 2.4), head: key === "eveil" && at ? -3 : 1.3 * Math.sin(T * 2.4 + 1) };
  return {};
}
/* Les pieces decoupees : { x, y : l'ecart ; r : l'angle ; sx, sy : la taille }. [off] : la piece n'est pas dessinee. */
const CALL = (key, u) => key === "invocation" ? keys(u, [[0, 0], [0.28, 1, easeOut], [1.35, 1], [1.7, 0]]) : key === "trait" ? keys(u, [[0, 0], [0.2, 1, easeOut], [0.44, 1], [0.5, -0.35, easeIn], [0.8, -0.2], [1.25, 0]]) : 0;
function limbs(sk, n, key, u, t) {
  const at = acts(n, key, u), T = Math.floor(t * FPS) / FPS + 20 + FOES[n].seed;
  if (sk === "necromancien") { const k = CALL(key, u); return { skull: { y: -28 * k, x: -6 * k, r: -0.1 * k }, flame: {} }; }
  if (sk === "gargouille_pierre") { if (key !== "carapace" || !at) return null; const s = keys(u, [[0, 1], [0.16, 1.08, easeOut], [0.28, 1.08], [0.45, -1.42, easeIn], [at.hold, -1.42], [at.home, 1]]); return { wingL: { sx: s }, wingR: { sx: s } }; }
  if (sk === "gargouille_eveillee") { const r = key === "griffes" && at && u > at.go ? 0.34 * Math.sin(u * 30) : key === "eveil" && at ? 0.3 * Math.exp(-3 * Math.max(0, u - SNAP)) * Math.cos(26 * (u - SNAP)) : 0.035 * Math.sin(T * 2.4); return { wingL: { r }, wingR: { r: -r } }; }
  if (sk !== "ogre") return null;
  if (!at) { const r = 0.018 * Math.sin(T * 1.7); return { tronc: {}, armL: {}, armR: { r }, chain: { r: 0.13 * Math.sin(T * 2.1) - r } }; }
  const back = 1 - easeInOut(seg(u, at.hold, at.home - at.hold)), prep = easeOut(seg(u, 0.02, 0.28)), w = (a, d) => easeIn(seg(u, at.hit - a, d)), away = u >= at.go && u < at.home;
  const L = { tronc: {}, armL: {}, armR: {}, chain: { r: 0.5 * Math.sin(u * 13) * back } };
  if (key === "poing") { const p = w(0.1, 0.1), e = seg(u, at.hit + 0.04, 0.14); L.armR = { r: lerp(-1.55 * prep, 0.34, p) * back, sy: lerp(1 - 0.1 * prep, 1.34 - 0.14 * e, p) * back + 1 - back, sx: lerp(1, 1.2, p) * back + 1 - back }; L.armL = { r: away ? 0.3 * back : 0 }; L.tronc.off = away; }
  if (key === "ecrase") { const up = u < at.go ? prep * 0.5 : u < at.land ? 1 : 1 - easeOut(seg(u, at.land, 0.1)); L.armR = { r: -2.3 * up }; L.armL = { r: 1.0 * up }; L.tronc.off = away; }
  if (key === "rage") { const r = keys(u, [[0, 0], [0.3, 0.1], [0.56, 0.25], [0.66, -1.25, easeOut], [at.hold, -1.15], [at.home, 0]]), s = u > 0.62 && u < at.hold ? 0.05 * Math.sin(u * 90) : 0; L.armR = { r: r + s }; L.armL = { r: s * 0.6 }; L.tronc = { r: s * 0.6 }; }
  if (key === "massue") { // il arrache le tronc, l'arme derriere lui, et balaie
    const y = keys(u, [[0.1, 0], [0.3, -10], [0.36, -6], [0.48, -34, easeOut], [at.hold, -34], [at.home - 0.08, -30], [at.home, 0, easeIn]]), r = u < at.hold ? lerp(keys(u, [[0.1, 0], [0.16, 0.06], [0.22, -0.05], [0.28, 0.06], [0.34, 0], [0.62, 2.2, easeOut]]), -1.3, w(0.17, 0.18)) : -1.3 * back;
    L.tronc = { r, y }; L.armL = { r, y }; L.armR = { r: -0.5 * prep * back };
  }
  if (key === "enorme") { // a deux mains, au-dessus de la tete, puis tout droit
    const y = keys(u, [[0.1, 0], [0.3, -10], [0.36, -6], [0.46, -24, easeOut], [at.home - 0.08, -24], [at.home, 0, easeIn]]), sy = keys(u, [[0.34, 1], [0.66, -1.05], [at.hit - 0.07, -1.12], [at.hit, 1.12, easeIn], [at.hold, 1.08], [at.home, 1]]), r = u < 0.34 ? keys(u, [[0.1, 0], [0.16, 0.05], [0.22, -0.05], [0.28, 0.05], [0.34, 0]]) : u > 0.6 && u < at.go ? 0.03 * Math.sin(u * 90) : 0;
    L.tronc = { r, y, sy }; L.armL = { r, y, sy: lerp(1, sy, 0.9) }; L.armR = { r: keys(u, [[0.3, 0], [0.66, 2.7], [at.hit - 0.07, 2.7], [at.hit, 0.75, easeIn], [at.hold, 0.75], [at.home, 0]]) }; L.chain = { r: -L.armR.r };
  }
  if (key !== "enorme") L.chain.r -= 0.85 * (L.armR.r || 0);   // la chaine pend toujours
  return L;
}
/* Le pivot d'une piece, a l'ecran. */
function pivot(n, key, u, k) { const sk = skin(n, key, u), f = SKINS[sk], m = move(n, key, u), [x, y] = stand(n, key, u), [px, py] = PIECES[sk][k].at; return [x + m.x + (px - f.ax) * m.s, y + m.y + (py - f.gy) * m.s, m.s]; }
function bone(ctx, x0, y0, x1, y1) { ctx.lineCap = "butt"; for (const [w, c] of [[11, "#20161a"], [7, "#8d7a62"], [3, "#e9dcae"]]) { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); } }
/* Un ennemi, a sa place ou en plein bond. [what] : "all", "body" ou "limbs" (les pieces seules) ; [look] : en
   silhouette ("dark") ou en eclat ("white"). */
function actor(ctx, n, key, t, u, m, alpha, what, look) {
  const sk = skin(n, key, u), f = SKINS[sk], g = RIG[sk], [x, y] = stand(n, key, u), L = limbs(sk, n, key, u, t), p = parts(sk, n, key, t, u), H = n === "ogre" ? heat(key, u) : 0, pulse = H * (0.82 + 0.18 * Math.sin(t * 5)), gone = m.k > 0.02 && CUT[sk].socle;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.imageSmoothingEnabled = false;
  ctx.translate(Math.round(x + m.x), Math.round(y + m.y)); if (m.s !== 1 || m.q !== 1) ctx.scale(m.s * wide(m.q), m.s * m.q); ctx.translate(-f.ax, -f.gy);
  const twice = (draw) => { draw(""); if (pulse > 0) { const a = ctx.globalAlpha; ctx.globalAlpha = a * pulse; draw("R"); ctx.globalAlpha = a; } };
  if (L && L.skull && L.skull.y < -3) bone(ctx, 151, 130, 157 + L.skull.x, 100 + L.skull.y);   // son avant-bras sort de la manche
  if (what !== "limbs") { if (look) ctx.drawImage(warped(sk, p, look), -g.P, -g.P); else if (n === "ogre") twice((R) => ctx.drawImage(warped(sk, p, "bare" + R), -g.P, -g.P)); else ctx.drawImage(warped(sk, p, gone ? (L ? "fly" : "statue") : L ? "bare" : "open"), -g.P, -g.P); }
  if (what !== "body" && !look && L) for (const k in L) {
    const o = L[k], q = PIECES[sk][k], [px, py] = q.at; if (o.off) continue;
    if (k === "flame") { flame(ctx, t, key, u); continue; }
    const put = (o, [px, py]) => { ctx.translate(px + (o.x || 0), py + (o.y || 0)); ctx.rotate(o.r || 0); ctx.scale(o.sx || (o.sx === 0 ? 0.01 : 1), o.sy || 1); ctx.translate(-px, -py); };
    const img = (R) => CUT[sk][k + R] || CUT[sk][k];
    ctx.save(); if (q.on) put(L[q.on], PIECES[sk][q.on].at); put(o, [px, py]); twice((R) => ctx.drawImage(img(R), 0, 0)); ctx.restore();
    if (q.cap && Math.abs(o.r || 0) + Math.abs((o.sy || 1) - 1) > 0.05) twice((R) => ctx.drawImage(CUT[sk][k + "_cap" + R], 0, 0));
  }
  ctx.restore();
}
/* La flamme verte, dans sa main : ses lignes ondulent ; elle grandit quand il appelle. */
function flame(ctx, t, key, u) {
  const T = Math.floor(t * FPS) / FPS, k = Math.max(0, CALL(key, u)), z = 1 + 0.25 * k + 0.05 * Math.sin(T * 7);
  for (let y = 72; y < 150; y++) { const up = cl((136 - y) / 60), dx = Math.round(up * (2.6 * Math.sin(T * 6 + y * 0.13) + 1.6 * Math.sin(T * 9.3 + y * 0.21))), Y = 142 - (142 - y) * z; ctx.drawImage(CUT.necromancien.flame, 58, y, 34, 1, 58 + dx, Math.round(Y), 34, Math.ceil(z)); }
  add(ctx, () => glow(ctx, 75, 120, 56 + 34 * k, "90,220,90", 0.24 + 0.2 * k + 0.05 * Math.sin(T * 8)));
}
/* ---- Au repos, ce qui vit autour d'eux. ---- */
function around(ctx, n, key, t, u) {
  const sk = skin(n, key, u), f = SKINS[sk], [x, y] = stand(n, key, u), X = x - f.ax, Y = y - f.gy, T = Math.floor(t * FPS) / FPS;
  if (n === "necro") { // des braises montent de sa flamme ; les yeux du crane s'allument
    const g = 0.5 + 0.5 * Math.sin(t * 1.8), lift = -28 * CALL(key, u); sockets(ctx, X + 0.34 * lift, Y + lift, 0.35 + 0.5 * g);
    for (let i = 0; i < 6; i++) { const q = ((T * 0.55 + hash(i, 3)) % 1); ctx.globalAlpha = 1 - q; ctx.fillStyle = SOUL[q < 0.4 ? 3 : 2]; ctx.fillRect(Math.round(X + 74 + 14 * (hash(i, 5) - 0.5) + 7 * Math.sin(q * 8 + i)), Math.round(Y + 108 - 74 * q), 2, 2); } ctx.globalAlpha = 1;
  }
  if (n === "ogre" && heat(key, u) > 0.5) { eyes(ctx, X + 134, Y + 39, X + 151, Y + 38, "255,50,20", 0.38 + 0.16 * Math.sin(t * 5)); steam(ctx, X + 148, Y + 8, t, 0.5); }
  if (sk === "gargouille_pierre") { // la pierre ne bouge pas : un filet de poussiere
    [[22, 40, 0], [66, 52, 1.1], [186, 42, 2.1], [143, 50, 3.0], [104, 96, 3.9]].forEach(([px, py, o], i) => { const q = ((t + o) % 4.8) / 1.5; if (q < 1) for (let j = 0; j < 4; j++) { const v = q * 1.4 - 0.11 * j; if (v <= 0 || v >= 1) continue; ctx.globalAlpha = 0.8 * (1 - v); ctx.fillStyle = j % 2 ? "#b9bfae" : "#7f867e"; ctx.fillRect(Math.round(X + px + 3 * Math.sin(i + j * 2)), Math.round(Y + py + (190 - py * 0.4) * v * v + 8), 2, 2); } }); ctx.globalAlpha = 1;
  }
  if (sk === "gargouille_eveillee") embers(ctx, X, Y, t, 1);
}
const sockets = (ctx, X, Y, a) => add(ctx, () => { for (const x of [157, 173]) { glow(ctx, X + x, Y + 64, 13, "110,255,90", a); glow(ctx, X + x, Y + 64, 4, "230,255,200", a); } });
const eyes = (ctx, x0, y0, x1, y1, c, a) => add(ctx, () => { for (const [x, y] of [[x0, y0], [x1, y1]]) { glow(ctx, x, y, 15, c, a); glow(ctx, x, y, 5, "255,230,180", a); } });
function steam(ctx, x, y, t, a) { const T = Math.floor(t * FPS) / FPS; for (let i = 0; i < 8; i++) { const q = (T * 0.9 + i / 8) % 1, s = i % 2 ? 1 : -1; ctx.globalAlpha = a * (1 - q); disc(ctx, x + s * (6 + 26 * q) + 6 * Math.sin(q * 6 + i), y - 46 * q, 4 + 7 * q, i % 3 ? "#e8d6cf" : "#c9a79c", 3); } ctx.globalAlpha = 1; }
function embers(ctx, X, Y, t, a) { // ses yeux brulent ; l'or de ses fissures respire
  const T = Math.floor(t * FPS) / FPS; eyes(ctx, X + 101, Y + 45, X + 121, Y + 45, "255,130,20", a * (0.5 + 0.15 * Math.sin(t * 6)));
  for (const s of [101, 121]) for (let i = 0; i < 4; i++) { const q = (T * 1.5 + i / 4 + s) % 1; ctx.globalAlpha = a * (1 - q); ctx.fillStyle = q < 0.4 ? "#ffd25a" : "#ff7a1a"; ctx.fillRect(Math.round(X + s - 1 + 3 * Math.sin(T * 7 + i * 2)), Math.round(Y + 42 - 18 * q), 2, 3); } ctx.globalAlpha = 1;
  add(ctx, () => { for (const [x, y, r] of [[76, 149, 16], [107, 232, 20], [68, 258, 18], [78, 282, 16], [130, 272, 18], [145, 284, 16], [166, 225, 10]]) glow(ctx, X + x, Y + y, r, "255,190,40", a * (0.2 + 0.16 * Math.sin(t * 1.9 + x))); });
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
const gore = (ctx, t, t0, x, y, n, seed) => sparks(ctx, t, A0 + t0, x, y, { n, life: 0.65, speed: 500, g: 900, arc: [150, 390], tones: BLOOD, seed, size: 4, wide: 80 });
const wound = (ctx, h, p0, p1, b) => { const f = 1 - seg(h, 0.35, 0.35); if (f > 0 && h > 0.12) slash(ctx, p0, p1, b, 1, f, 7, ["#2a0d12", "#b3202c", "#ff8a7a"]); };
function bit(ctx, x, y, r, a, alpha, i, tones) { // un eclat de pierre, de bois ou de terre
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(Math.round(x), Math.round(y)); ctx.rotate(a); const p = [[r, 0], [r * 0.2, r * (0.5 + 0.3 * hash(i, 61))], [-r * 0.8, r * 0.3 * hash(i, 63)], [-r * (0.3 + 0.5 * hash(i, 62)), -r * 0.7]];
  const poly = (k, c) => { ctx.fillStyle = c; ctx.beginPath(); p.forEach(([a1, b1], j) => j ? ctx.lineTo(a1 * k, b1 * k) : ctx.moveTo(a1 * k, b1 * k)); ctx.fill(); }; poly(1.3, tones[0]); poly(1, tones[1 + i % 2]); poly(0.5, tones[tones.length - 1]); ctx.restore();
}
/* Une gerbe d'eclats, qui retombent sur le sol [floor]. */
function bits(ctx, h, x, y, n, seed, speed, size, tones, floor, arc) {
  if (h <= 0) return;
  for (let i = 0; i < n; i++) { const life = 0.7 + 0.5 * hash(i, seed + 5); if (h > life) continue; const an = lerp((arc || [190, 350])[0], (arc || [190, 350])[1], hash(i, seed)) * Math.PI / 180, v = speed * (0.4 + 0.7 * hash(i, seed + 1)); let Y = y + Math.sin(an) * v * h + 850 * h * h, X = x + Math.cos(an) * v * h; if (floor && Y > floor + 14 * hash(i, 9)) Y = floor + 14 * hash(i, 9); bit(ctx, X, Y, size * (0.5 + 0.8 * hash(i, seed + 2)), an + (Y < (floor || 9999) ? 9 * h : 3), 1 - seg(h, life - 0.25, 0.25), i, tones); }
}
function trail(ctx, n, key, u, k, base, rIn, rOut, u0, u1, tones) { // la trainee d'une arme qui tourne autour de son pivot
  if (u <= u0) return; const alpha = 1 - seg(u, u1, 0.16); if (alpha <= 0) return;
  const at = (v) => limbs(skin(n, key, v), n, key, v, 0)[k], e = Math.min(u, u1), o = at(e), a1 = base + o.r, a0 = base + at(Math.max(u0, e - 0.1)).r, [px, py, s] = pivot(n, key, e, k), X = px + (o.x || 0) * s, Y = py + (o.y || 0) * s;
  rIn = rOut - (rOut - rIn) * Math.min(1, 0.25 + Math.abs(a1 - a0) / 2.2);
  ctx.save(); ctx.globalAlpha = 0.6 * alpha;
  for (const [c, w] of [[tones[0], 1], [tones[1], 0.64], [tones[2], 0.3]]) {
    ctx.fillStyle = c; ctx.beginPath();
    for (let i = 0; i <= 20; i++) { const a = lerp(a0, a1, i / 20); ctx.lineTo(X + Math.cos(a) * rOut * s, Y + Math.sin(a) * rOut * s); }
    for (let i = 20; i >= 0; i--) { const v = i / 20, a = lerp(a0, a1, v), r = rOut - (rOut - rIn) * w * Math.sin(Math.PI * Math.min(1, 0.06 + v * 0.8)); ctx.lineTo(X + Math.cos(a) * r * s, Y + Math.sin(a) * r * s); }
    ctx.fill();
  }
  ctx.restore();
}
/* Le Necromancien : il leve son crane, le sol s'ouvre, un Squelette sort. */
function skullAt(key, u) { const [x, y] = stand("necro", key, u), k = CALL(key, u); return [x + 165 - 97 - 6 * k, y + 64 - 304 - 28 * k]; }
A.invocation = (ctx, u, t) => {
  const [x, y] = FOES.squelette.feet4, k = easeOut(seg(u, RISE - 0.14, 0.2)) * (1 - seg(u, 1.55, 0.35)); if (k <= 0) return;
  cracks(ctx, x, y, 130 * k, k, "#57c45a", 3, 0.3); ctx.save(); ctx.globalAlpha = k; ctx.fillStyle = "#06100a"; ctx.beginPath(); ctx.ellipse(x, y, 74 * k, 19 * k, 0, 0, 7); ctx.fill(); ctx.strokeStyle = SOUL[2]; ctx.lineWidth = 3; ctx.stroke(); ctx.restore();
  add(ctx, () => glow(ctx, x, y, 110 * k, "90,230,100", 0.55 * k)); ctx.save(); ctx.globalAlpha = 0.75 * k; fire(ctx, x, y - 2, 62, 110, t, SOUL, { p: 4, rise: 4.6, sway: 8, fine: 9, seed: 4 }); ctx.restore();
};
B.invocation = (ctx, u, t) => {
  const [x, y] = FOES.squelette.feet4, p0 = skullAt("invocation", u), [nx, ny] = stand("necro", "invocation", u), g = bump(u, 0.05, 1.5);
  sockets(ctx, nx - 97 - 10 * CALL("invocation", u), ny - 304 - 28 * CALL("invocation", u), 0.9 * g); add(ctx, () => glow(ctx, ...p0, 90, "110,255,110", 0.3 * g));
  for (let i = 0; i < 26; i++) { const q = seg(u, 0.26 + 0.012 * i, 0.36); if (q <= 0 || q >= 1) continue; const X = lerp(p0[0], x, q) + 14 * Math.sin(i * 2 + q * 7) * (1 - q), Y = lerp(p0[1], y, q * q) - 60 * Math.sin(Math.PI * q); ctx.globalAlpha = 1 - 0.4 * q; disc(ctx, X, Y, 3 + 4 * hash(i, 3), SOUL[2 + i % 3], 2); } ctx.globalAlpha = 1;
  bits(ctx, u - RISE + 0.1, x, y - 4, 26, 5, 380, 11, DIRT, y + 4, [215, 325]); dust(ctx, x, y, u - RISE, 14, 110); dust(ctx, x, y, u - 1.2, 10, 90);
  if (u > RISE && u < 1.5) { ctx.save(); ctx.globalAlpha = 0.85 * (1 - seg(u, 1.2, 0.3)); fire(ctx, x, y + 10, 46, 46, t + 3, SOUL, { p: 4, rise: 5, sway: 6, fine: 8, seed: 9 }); ctx.restore(); }
  if (u > 1.1) add(ctx, () => { for (const s of [-7, 8]) glow(ctx, x + s, y - 268, 14, "110,255,90", 0.9 * (1 - seg(u, 1.5, 0.5))); });
};
/* Le Necromancien : un crane d'ombre aux yeux verts file tout droit. */
function spectre(ctx, x, y, z, a, t) {
  ctx.save(); ctx.globalAlpha *= a; ctx.translate(Math.round(x), Math.round(y)); ctx.scale(z, z); ctx.imageSmoothingEnabled = false; ctx.drawImage(CUT.spectre, -19, -26); ctx.restore();
  add(ctx, () => { for (const s of [-10, 6]) { glow(ctx, x + s * z, y - 2 * z, 12 * z, "110,255,80", a); glow(ctx, x + s * z, y - 2 * z, 4 * z, "235,255,205", a); } });
}
B.trait = (ctx, u, t) => {
  const at = ATTACKS.trait, h = u - at.hit, s = skullAt("trait", Math.min(u, 0.44)), p0 = [s[0] + 34, s[1] - 78], p1 = [HX - 4, 700], P = (v) => [lerp(p0[0], p1[0], v), lerp(p0[1], p1[1], v)], [nx, ny] = stand("necro", "trait", u);
  sockets(ctx, nx - 97 - 10 * CALL("trait", u), ny - 304 - 28 * CALL("trait", u), 0.9 * bump(u, 0, 1));
  const smoke = (x, y, r, a, i) => { ctx.globalAlpha = a; disc(ctx, x, y, r, GLOOM[i % 3], 3); };
  if (u > 0.1 && u < at.go) { const z = easeOut(seg(u, 0.1, 0.3)); for (let i = 0; i < 16; i++) { const q = seg(u, 0.1 + 0.015 * i, 0.22); if (q <= 0 || q >= 1) continue; const an = i * 2.4, d = 80 * (1 - q); smoke(p0[0] + Math.cos(an) * d, p0[1] + Math.sin(an) * d, 4 + 5 * q, 0.8 * q, i); } ctx.globalAlpha = 1; add(ctx, () => glow(ctx, ...p0, 70, "120,60,200", 0.4 * z)); spectre(ctx, p0[0] + (u > 0.36 ? Math.sin(u * 95) * 1.6 : 0), p0[1], 0.3 + 1.2 * z, z, t); }
  if (u >= at.go && h < 0.12) { const v = seg(u, at.go, at.hit - at.go); for (let i = 1; i < 16; i++) { const w = v - 0.05 * i; if (w < 0) break; const [x, y] = P(w ** 1.4); smoke(x + 8 * Math.sin(i * 2), y + 6 * Math.cos(i * 3), 22 - 1.2 * i, 0.6 * (1 - i / 16) * (1 - seg(h, 0, 0.12)), i); if (i % 2) { ctx.fillStyle = SOUL[3]; ctx.fillRect(x + 14 * Math.sin(i * 5), y - 10 * Math.cos(i), 4, 4); } } ctx.globalAlpha = 1; if (h <= 0) { const [x, y] = P(v ** 1.4); spectre(ctx, x, y, lerp(1.5, 2, v), 1, t); } }
  if (h <= 0) return;
  for (let i = 0; i < 22; i++) { const q = h / (0.5 + 0.4 * hash(i, 4)); if (q >= 1) continue; const an = hash(i, 5) * 6.283, d = 130 * easeOut(q) * (0.4 + 0.6 * hash(i, 6)); smoke(p1[0] + Math.cos(an) * d, p1[1] + Math.sin(an) * d * 0.8 - 30 * q, 18 * (1 - q) + 6, 0.8 * (1 - q), i); } ctx.globalAlpha = 1;
  star(ctx, ...p1, 150, h, "#d9ffc4"); ring(ctx, ...p1, 20 + 130 * easeOut(seg(h, 0, 0.28)), 0.9, 6, SOUL[3], 1 - seg(h, 0.05, 0.22)); sparks(ctx, t, A0 + at.hit, ...p1, { n: 44, life: 0.7, speed: 500, g: 500, arc: [0, 360], tones: [SOUL[4], SOUL[3], SOUL[2], GLOOM[2]], seed: 6, size: 4, wide: 40 }); dust(ctx, FX, FY, h, 8, 100);
};
/* L'Ogre : le coup de poing ; il saute et ecrase ; la rage. */
B.poing = (ctx, u, t) => {
  const at = ATTACKS.poing, h = u - at.hit, x = 952, y = 704;
  if (u > at.hit - 0.08 && h < 0.1) for (let i = 0; i < 9; i++) { const q = seg(u, at.hit - 0.08 + 0.006 * i, 0.1); if (q > 0 && q < 1) { const X = x + 20 + 90 * (hash(i, 2) - 0.4), Y0 = 470 + 60 * hash(i, 3); ctx.globalAlpha = 0.5 * (1 - q); ctx.fillStyle = "#fff8e8"; ctx.fillRect(X - 0.1 * 200 * q, Y0 + 190 * q, 4, 60); } } ctx.globalAlpha = 1;
  if (h <= 0) return;
  star(ctx, x, y, 175, h); ring(ctx, x, y, 24 + 150 * easeOut(seg(h, 0, 0.28)), 0.9, 8, "#fff3d8", 1 - seg(h, 0.05, 0.22)); ring(ctx, x, y, 12 + 80 * easeOut(seg(h, 0.04, 0.26)), 0.9, 5, "#e7c690", 1 - seg(h, 0.1, 0.2)); gore(ctx, t, at.hit, x, y, 36, 8); sparks(ctx, t, A0 + at.hit, x, y, { n: 30, life: 0.5, speed: 620, g: 300, arc: [0, 360], tones: ["#fffdf2", "#f1e2bd", "#a8977a"], seed: 4, size: 4 }); dust(ctx, FX, FY, h, 16, 160);
};
const landing = (ctx, h, x, y, R, lw) => { ring(ctx, x, y, 40 + R * easeOut(seg(h, 0, 0.45)), 0.28, lw, "#f0dcb4", 1 - seg(h, 0.08, 0.36)); ring(ctx, x, y, 20 + 0.6 * R * easeOut(seg(h, 0.06, 0.4)), 0.28, lw - 2, "#cbb890", 1 - seg(h, 0.12, 0.34)); };
A.ecrase = (ctx, u) => { const at = ATTACKS.ecrase, k = seg(u, at.go, at.land - at.go) * (1 - seg(u, at.land, 0.1)); if (k > 0) { ctx.globalAlpha = 0.5 * k; ctx.fillStyle = "#05070a"; ctx.beginPath(); ctx.ellipse(FX, FY, 60 + 90 * k, 14 + 18 * k, 0, 0, 7); ctx.fill(); ctx.globalAlpha = 1; } if (u > at.hit) { cracks(ctx, FX, FY - 2, 210, 1 - seg(u, at.hit + 0.9, 0.5), "#6b5d48", 5, 0.3); landing(ctx, u - at.hit, FX, FY, 300, 9); } };
B.ecrase = (ctx, u, t) => { const at = ATTACKS.ecrase, h = u - at.hit; if (h <= 0) return; star(ctx, 952, 690, 190, h); dust(ctx, FX, FY, h, 34, 280); bits(ctx, h, FX, FY - 6, 22, 7, 560, 12, DIRT, FY + 10, [205, 335]); gore(ctx, t, at.hit, 952, 720, 44, 12); };
A.rage = (ctx, u, t) => { const [x, y] = FOES.ogre.feet, r = u - 0.62; if (r > 0) { cracks(ctx, x, y - 2, 190 * easeOut(seg(r, 0, 0.2)), 1 - seg(u, 2.0, 0.6), "#6b5d48", 6, 0.28); landing(ctx, r, x, y, 240, 7); } };
B.rage = (ctx, u, t) => {
  const at = ATTACKS.rage, [x, y] = FOES.ogre.feet, r = u - 0.62, mx = x + 11, my = y - 284;
  const k = 0.55 * heat("rage", u); eyes(ctx, x + 2, y - 295, x + 19, y - 296, "255,50,20", k); steam(ctx, x + 16, y - 326, t, 0.8 * seg(u, 0.35, 0.2) * (1 - seg(u, 2.4, 0.5)));
  if (r <= 0) return;
  for (let i = 0; i < 4; i++) { const q = (r - 0.16 * i) / 0.55; if (q > 0 && q < 1) ring(ctx, mx, my, 30 + 300 * easeOut(q), 0.8, 9 - 2 * i, ["#ffb08a", "#ff6e40", "#c23a22", "#8e1a14"][i], 0.9 * (1 - q)); }
  const on = 1 - seg(u, at.hold - 0.1, 0.3); for (let i = 0; i < 18; i++) { const px = x + (hash(i, 3) - 0.5) * 620, py = y + 10 + 90 * hash(i, 4), T = r * 9 + i * 1.7, hop = Math.abs(Math.sin(T)) * 26 * on * (0.4 + 0.6 * hash(i, 5)); ctx.globalAlpha = Math.min(1, r * 8) * (1 - seg(u, at.hold + 0.3, 0.5)); bit(ctx, px, py - hop, 4 + 5 * hash(i, 6), i + (hop > 1 ? T * 0.4 : 0), 1, i, DIRT); } ctx.globalAlpha = 1;
  dust(ctx, x - 90, y, r, 14, 120); dust(ctx, x + 70, y, r, 14, 120); dust(ctx, x, y, r - 0.4, 18, 220);
};
/* L'Ogre en rage : il arrache son tronc et balaie ; puis a deux mains, tout droit : le plus gros choc du jeu. */
const uproot = (ctx, u, end) => { const [x, y] = FOES.ogre.feet, X = x - 56, k = seg(u, 0.34, 0.1) * (1 - seg(u, end - 0.05, 0.08)); if (k > 0) { ctx.globalAlpha = k; ctx.fillStyle = "#17110c"; ctx.beginPath(); ctx.ellipse(X, y - 8, 58, 13, 0, 0, 7); ctx.fill(); ctx.fillStyle = "#3a2c1e"; ctx.fillRect(X - 46, y - 16, 22, 4); ctx.fillRect(X + 20, y - 17, 26, 4); ctx.globalAlpha = 1; } };
const uprooted = (ctx, u, end) => { const [x, y] = FOES.ogre.feet, X = x - 56; for (const [t0, n] of [[0.16, 8], [0.28, 8], [0.4, 22]]) bits(ctx, u - t0, X, y - 8, n, 3 + n, n > 10 ? 420 : 240, 9, DIRT, y + 10, [200, 340]); dust(ctx, X, y, u - 0.4, 12, 90); dust(ctx, X, y, u - end, 16, 120); bits(ctx, u - end, X, y - 6, 8, 9, 260, 8, DIRT, y + 10, [200, 340]); };
A.massue = (ctx, u) => { const at = ATTACKS.massue; uproot(ctx, u, at.home); if (u > at.go) uprooted(ctx, u, at.home); };
B.massue = (ctx, u, t) => {
  const at = ATTACKS.massue, h = u - at.hit; if (u <= at.go) uprooted(ctx, u, at.home);
  trail(ctx, "ogre", "massue", u, "tronc", Math.PI / 2 + 0.05, 215, 276, at.hit - 0.15, at.hit + 0.01, ["#6b5540", "#b79a70", "#f3dfb4"]);
  if (h <= 0) return;
  star(ctx, 952, 730, 185, h); ring(ctx, 952, 730, 30 + 170 * easeOut(seg(h, 0, 0.28)), 0.9, 8, "#f3dfb4", 1 - seg(h, 0.05, 0.22)); gore(ctx, t, at.hit, 952, 720, 46, 5); bits(ctx, h, 952, 730, 20, 4, 560, 11, WOOD, FY + 8, [180, 360]); dust(ctx, FX, FY, h, 22, 220);
};
A.enorme = (ctx, u) => {
  const at = ATTACKS.enorme; uproot(ctx, u, at.home); if (u > at.go) uprooted(ctx, u, at.home); const h = u - at.hit; if (h <= 0) return;
  const f = 1 - seg(h, 1.1, 0.7); for (const [s, r] of [[4, 320], [8, 220], [11, 400]]) cracks(ctx, FX, FY - 6, r * easeOut(seg(h, 0, 0.16)), f, s === 4 ? "#8a7a5c" : "#4a3c2c", s, 0.28);
  ctx.globalAlpha = 0.8 * f; ctx.fillStyle = "#120d0a"; ctx.beginPath(); ctx.ellipse(FX, FY, 96, 20, 0, 0, 7); ctx.fill(); ctx.globalAlpha = 1; landing(ctx, h, FX, FY, 520, 13); landing(ctx, h - 0.12, FX, FY, 380, 8);
};
B.enorme = (ctx, u, t) => {
  const at = ATTACKS.enorme, h = u - at.hit; if (u <= at.go) uprooted(ctx, u, at.home);
  if (u > at.hit - 0.07 && h < 0.06) { const [px] = pivot("ogre", "enorme", Math.min(u, at.hit), "tronc"), q = seg(u, at.hit - 0.07, 0.07), a = 1 - seg(h, 0, 0.06); ctx.globalAlpha = 0.75 * a; for (let i = 0; i < 9; i++) { ctx.globalAlpha = (0.25 + 0.4 * hash(i, 3)) * a; ctx.fillStyle = ["#fff8e8", "#d8c29a", "#8a6a44"][i % 3]; ctx.fillRect(Math.round(px - 76 + 11 * i), 250 + 120 * hash(i, 4), 3 + 4 * hash(i, 5), (420 + 100 * hash(i, 6)) * q); } ctx.globalAlpha = 1; }
  if (h <= 0) return;
  star(ctx, 955, 760, 300, h); star(ctx, 955, 760, 200, h - 0.06, "#ffd9a0"); ring(ctx, 955, 770, 40 + 300 * easeOut(seg(h, 0, 0.32)), 0.9, 12, "#fff3d8", 1 - seg(h, 0.06, 0.26)); gore(ctx, t, at.hit, 955, 740, 70, 5); dust(ctx, FX, FY, h, 50, 460); dust(ctx, FX, FY - 20, h - 0.1, 30, 300);
  bits(ctx, h, FX, FY - 10, 46, 4, 900, 18, DIRT, FY + 24, [200, 340]); bits(ctx, h, 955, 760, 24, 14, 720, 13, WOOD, FY + 14, [180, 360]);
  if (h < 0.1) { ctx.globalAlpha = 0.3 * (1 - h / 0.1); ctx.fillStyle = "#fff6e0"; ctx.fillRect(-40, -40, 2000, 1160); ctx.globalAlpha = 1; }
};
/* La Gargouille : ses ailes se referment ; elle tombe comme une pierre. */
B.carapace = (ctx, u, t) => {
  const [x, y] = FOES.gargouille.feet, h = u - 0.45; if (h <= 0) return;
  for (const s of [-14, 14]) bits(ctx, h, x + s, y - 190, 8, 20 + s, 300, 8, STONE, y, [0, 360]); star(ctx, x, y - 190, 120, h); ring(ctx, x, y - 170, 30 + 150 * easeOut(seg(h, 0, 0.3)), 1, 6, "#d5dccc", 1 - seg(h, 0.08, 0.26)); sparks(ctx, t, A0 + 0.45, x, y - 180, { n: 26, life: 0.5, speed: 420, g: 500, arc: [0, 360], tones: ["#fffdf2", "#d5dccc", "#8b9391"], seed: 3, size: 3, wide: 60 });
  const q = seg(h, 0.2, 0.45); if (q > 0 && q < 1) { const Y = lerp(y - 80, y - 320, q); add(ctx, () => { ctx.save(); ctx.translate(x, Y); ctx.scale(1, 0.3); glow(ctx, 0, 0, 130, "90,170,255", 0.85 * Math.sin(Math.PI * q)); glow(ctx, 0, 0, 60, "220,240,255", 0.8 * Math.sin(Math.PI * q)); ctx.restore(); }); }
  bits(ctx, u - ATTACKS.carapace.home + 0.2, x, y - 190, 6, 8, 160, 5, STONE, y);
};
A.chute = (ctx, u) => { const at = ATTACKS.chute, [x, y] = FOES.gargouille.feet, k = seg(u, 0.5, at.land - 0.5) * (1 - seg(u, at.land, 0.08)); if (k > 0) { ctx.globalAlpha = 0.55 * k; ctx.fillStyle = "#05070a"; ctx.beginPath(); ctx.ellipse(FX, FY, 30 + 110 * k, 8 + 22 * k, 0, 0, 7); ctx.fill(); ctx.globalAlpha = 1; } if (u > at.hit) { cracks(ctx, FX, FY - 2, 180, 1 - seg(u, at.hit + 0.9, 0.5), "#6b7068", 7, 0.3); landing(ctx, u - at.hit, FX, FY, 260, 8); } };
B.chute = (ctx, u, t) => {
  const at = ATTACKS.chute, h = u - at.hit, [x, y] = FOES.gargouille.feet; bits(ctx, u - at.go, x, y - 70, 14, 3, 280, 8, STONE, y + 4); dust(ctx, x, y - 66, u - at.go, 14, 90); dust(ctx, x, y - 66, u - at.home, 14, 90);
  if (u > 0.64 && h < 0.05) for (let i = 0; i < 8; i++) { ctx.globalAlpha = 0.45 * (1 - seg(h, 0, 0.05)); ctx.fillStyle = "#e4e8dc"; ctx.fillRect(870 + 24 * i, 60 + 90 * hash(i, 4), 4, 380 * seg(u, 0.64, 0.1)); } ctx.globalAlpha = 1;
  if (h <= 0) return;
  star(ctx, 955, 715, 185, h); bits(ctx, h, 955, 720, 28, 6, 620, 13, STONE, FY + 8, [180, 360]); dust(ctx, FX, FY, h, 26, 240); gore(ctx, t, at.hit, 955, 720, 34, 9);
};
/* La Gargouille : la pierre se fend, puis eclate ; elle est eveillee. */
const FISS = canvas(209, 316);
function fissure(ctx, x, y, R, seed) { // une cassure : cinq branches inegales, sombres, et de l'or au fond
  if (R <= 0) return;
  for (const [c, w] of [["#14100e", 4], ["#f08a18", 2]]) for (let i = 0; i < 7; i++) {
    const an = (i + 0.7 * hash(i, seed)) / 7 * 6.283, L = R * (0.45 + 0.55 * hash(i, seed + 1)); ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x, y);
    for (let k = 1; k <= 9; k++) { const o = (hash(i * 11 + k, seed) - 0.5) * 11, d = L * k / 9; ctx.lineTo(x + Math.cos(an) * d - Math.sin(an) * o, y + Math.sin(an) * d + Math.cos(an) * o); } ctx.stroke();
  }
}
B.eveil = (ctx, u, t) => {
  const f = SKINS.gargouille_pierre, at = ATTACKS.eveil, [x, y] = FOES.gargouille.feet, m = move("gargouille", "eveil", u), X = x - f.ax + m.x, Y = y - f.gy, h = u - SNAP;
  if (u > 0.14 && h < 0) { // les fissures, en or, gagnent tout le corps
    const a = seg(u, 0.16, SNAP - 0.16); FISS.clearRect(0, 0, 209, 316); FISS.globalCompositeOperation = "source-over";
    for (const [cx, cy, d, s, R] of [[104, 118, 0, 3, 130], [66, 70, 0.25, 5, 90], [150, 190, 0.4, 7, 110], [104, 268, 0.6, 9, 90]]) fissure(FISS, cx, cy, R * seg(a, d, 0.4), s);
    FISS.globalCompositeOperation = "destination-in"; FISS.drawImage(IMG["sprites/gargouille_pierre"], 0, 0);
    ctx.save(); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 0.6 + 0.4 * a; ctx.drawImage(FISS.canvas, Math.round(X), Math.round(Y)); ctx.restore();
    add(ctx, () => { glow(ctx, x, y - 170, 190, "255,160,30", 0.4 * a * a); for (const s of [-13, 13]) glow(ctx, x + s + m.x, y - 256, 16, "255,140,20", a); });
    for (let i = 0; i < 3; i++) bits(ctx, u - 0.25 - 0.2 * i, x + (i - 1) * 50, y - 180, 6, 30 + i, 160, 6, STONE, y + 4);
  }
  if (h < 0) return;
  for (let i = 0; i < 46; i++) { // la pierre vole en morceaux : ceux du sprite
    const life = 0.8 + 0.5 * hash(i, 71); if (h > life) continue; const sx = 8 + 190 * hash(i, 72), sy = 8 + 225 * hash(i, 73), z = 12 + 16 * hash(i, 74), dx = sx - 104, dy = sy - 130, L = Math.hypot(dx, dy) + 20, v = 260 + 420 * hash(i, 75), px = x - 104 + sx + dx / L * v * h, py = Math.min(y + 20 * hash(i, 79), y - 304 + sy + (dy / L * v - 120) * h + 900 * h * h);
    ctx.save(); ctx.globalAlpha = 1 - seg(h, life - 0.3, 0.3); ctx.translate(px, py); ctx.rotate((hash(i, 76) - 0.5) * 14 * Math.min(h, 0.6)); ctx.imageSmoothingEnabled = false; ctx.beginPath(); ctx.moveTo(-z / 2, -z * 0.3); ctx.lineTo(z * 0.1, -z / 2); ctx.lineTo(z / 2, 0); ctx.lineTo(z * 0.2, z / 2); ctx.lineTo(-z * 0.4, z * 0.35); ctx.closePath(); ctx.clip(); ctx.drawImage(IMG["sprites/gargouille_pierre"], sx - z / 2, sy - z / 2, z, z, -z / 2, -z / 2, z, z); ctx.restore();
  }
  star(ctx, x, y - 180, 260, h, "#fff0c8"); for (let i = 0; i < 3; i++) { const q = (h - 0.08 * i) / 0.5; if (q > 0 && q < 1) ring(ctx, x, y - 190, 40 + 260 * easeOut(q), 0.9, 9 - 2 * i, ["#fff0c8", "#ffb040", "#c96a1a"][i], 1 - q); }
  add(ctx, () => glow(ctx, x, y - 180, 260, "255,170,60", 0.8 * (1 - seg(h, 0, 0.4)))); dust(ctx, x, y, h, 26, 200); embers(ctx, x - 111, y - 304, t, 1 + (1 - seg(h, 0, 0.8)));
};
/* La Gargouille eveillee : ses griffes, dans un sens, puis dans l'autre. */
B.griffes = (ctx, u, t) => {
  const at = ATTACKS.griffes, [x, y] = FOES.gargouille.feet; dust(ctx, x, y - 78, u - at.go, 12, 80); dust(ctx, x, y - 78, u - at.home, 12, 80);
  [[at.hit, 1], [at.hit2, -1]].forEach(([b, s], n) => {
    const h = u - b; if (h < -0.04) return;
    for (let i = 0; i < 3; i++) { const q = seg(h, -0.04 + 0.02 * i, 0.08), f = 1 - seg(h, 0.3 + 0.03 * i, 0.25), oy = -44 + 44 * i; slash(ctx, [955 + 92 * s, 660 + oy], [955 - 92 * s, 752 + oy], 16 * s, q, f, 9, ["#2a0d12", "#e03a36", "#fff3e6"]); }
    if (h <= 0) return; star(ctx, 955, 708, 140, h); gore(ctx, t, b, 955, 708, 36, 3 + n); bits(ctx, h, 955, 708, 8, 40 + n, 380, 6, STONE, FY + 6, [180, 360]); dust(ctx, FX, FY, h, 8, 110);
  });
};

/* ---- Le heros : il encaisse. ---- */
const HL = canvas(HERO.w, HERO.h), BODY = [130, 72, 240, HERO.h - 72], TINT = { trait: "150,235,120" };
const JOLT = { trait: [12, 8], poing: [-14, 14], ecrase: [0, 4], massue: [16, 8], enorme: [0, 6], chute: [0, 8], griffes: [-16, 4] };
const SQUASH = { ecrase: 0.24, enorme: 0.3, chute: 0.14 };
function hero(ctx, key, u) {
  const at = ATTACKS[key], today = key.startsWith("auj_"), base = bare_(key), second = !today && at && at.hit2 && u >= at.hit2, h = at ? u - (second ? at.hit2 : at.hit) : -1, long = key === "enorme" ? 0.5 : 0.28, k = h > 0 ? (1 - easeInOut(seg(h, 0, long))) * Math.min(1, h / 0.04) : 0, [jx, jy] = today ? [0, 9] : JOLT[base] || [0, 0];
  HL.globalCompositeOperation = "source-over"; HL.clearRect(0, 0, HERO.w, HERO.h); HL.drawImage(CUT.hero, 0, 0);
  if (h > 0) { HL.globalCompositeOperation = "source-atop"; HL.fillStyle = "rgba(" + (today ? "255,82,82" : TINT[key] || "255,130,110") + "," + 0.55 * (1 - seg(h, 0.06, 0.35)) + ")"; HL.fillRect(...BODY); }
  const x = HERO.x + Math.round(jx * k * (second ? -1 : 1)), y = HERO.y + Math.round(jy * k), sq = !today && SQUASH[key] && h > 0 ? SQUASH[key] * (u < at.hold && !at.phase && key !== "enorme" ? Math.max(k, 0.75 * Math.min(1, h / 0.04)) : k) : 0;
  if (sq < 0.01) { ctx.drawImage(HL.canvas, x, y); return; }
  const [bx, by, bw, bh] = BODY, H = Math.round((bh - 18) * (1 - sq)), W = bw * (1 + sq * 0.4); // ecrase, les pieds au sol
  ctx.drawImage(HL.canvas, 0, 0, HERO.w, by, HERO.x, HERO.y, HERO.w, by);
  ctx.drawImage(HL.canvas, bx, by, bw, bh, x + bx + (bw - W) / 2, HERO.y + by + (bh - 18) - H, W, bh * (1 - sq));
}
function shake(key, u) {
  const at = ATTACKS[key]; if (!at) return [0, 0];
  const k = Math.floor(u * 60), sh = (a) => [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)], fall = (t0, a, d) => u >= t0 && u < t0 + d ? a * (1 - (u - t0) / d) : 0;
  if (key === "invocation") return sh(u > RISE - 0.12 && u < 1.15 ? 2 : 0);
  if (key === "rage") return sh(u > 0.62 && u < 1.6 ? 5 * (1 - seg(u, 1.0, 0.6)) : 0);
  if (key === "carapace") return sh(fall(0.45, 4, 0.16));
  if (key === "eveil") return sh(u < SNAP ? (u > 0.2 ? 1.4 * seg(u, 0.2, 0.7) : 0) : fall(SNAP, 10, 0.35));
  if (key === "massue" || key === "enorme") return sh(Math.max(fall(0.46, 4, 0.14), fall(at.hit, at.quake, key === "enorme" ? 0.55 : 0.26), fall(at.home, 4, 0.14)));
  return sh(Math.max(fall(at.hit, at.quake, 0.22), at.hit2 ? fall(at.hit2, at.quake, 0.22) : 0));
}
function badge(ctx, x, y, u) { // aujourd'hui : l'icone du jeu, qui monte (approchee)
  if (u < 0 || u > 0.9) return; ctx.save(); ctx.globalAlpha = 1 - seg(u, 0.5, 0.4); ctx.translate(x, y - 40 * easeOut(u / 0.9)); ctx.scale(0.36, 0.36); ward(ctx, 0, 0, 1, 1, 0); ctx.restore();
}
/* La pile de [n] : son intention, sa barre, la marque de sa phase. */
function pileOf(n, key, u, today) {
  const b = bare_(key), at = ATTACKS[key], in_ = (t0) => u > t0 && u < at.cycle - A0 - 0.1;
  if (n === "necro") return b === "trait" || (b === "invocation" && in_(today ? 0.2 : 1.2)) ? "necro_trait" : "necro";
  if (n === "ogre") return b === "ecrase" ? "ogre_ecrase" : b === "enorme" ? "ogre_enorme" : b === "massue" || phased(key, n) || (b === "rage" && u > 0) ? "ogre_rage" : "ogre";
  if (n === "gargouille") return b === "chute" ? "gargouille_chute" : phased(key, n) || (b === "eveil" && u > 0) ? "gargouille_eveil" : b === "carapace" && in_(today ? 0.2 : 0.95) ? "gargouille_armure" : "gargouille";
  return n;
}
function render(ctx, key, t) {
  const at = ATTACKS[key], today = key.startsWith("auj_") || key.startsWith("vide"), u = at ? t - A0 : -1, [sx, sy] = shake(key, u);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, sx, sy); ctx.imageSmoothingEnabled = false; ctx.globalAlpha = 1;
  ctx.drawImage(IMG.g_decor, 0, 0);
  const here = Object.keys(FOES).filter((n) => present(n, key, u)), M = {}; for (const n of here) M[n] = move(n, key, u);
  const rise = key === "invocation" ? easeOut(seg(u, RISE, 0.5)) : 1;
  for (const n of here) { // les ombres : celle de qui bondit s'efface et glisse au sol ; celle d'un socle reste
    const sk = skin(n, key, u), f = SKINS[sk], m = M[n], [x, y] = stand(n, key, u), solid = CUT[sk].socle; ctx.globalAlpha = (solid ? 1 : 1 - Math.min(1, m.k * 3)) * (n === "squelette" ? rise : 1); ctx.drawImage(IMG["sprites/" + sk + "_ombre"], Math.round(x - f.ax + (solid ? 0 : m.x)), Math.round(y - f.gy + (m.k && !solid ? m.y : 0))); ctx.globalAlpha = 1;
  }
  if (!today && at && u > 0 && A[key]) A[key](ctx, u, t);
  let over = null;
  for (const n of here) {
    const sk = skin(n, key, u), f = SKINS[sk], me = at && at.who === n, [x, y] = stand(n, key, u), X = Math.round(x - f.ax), Y = Math.round(y - f.gy);
    if (today) { const dash = me && at.value && u > 0 ? Math.round(u < 0.1 ? 50 * easeOut(seg(u, 0, 0.1)) : 50 * (1 - easeOut(seg(u, 0.1, 0.15)))) : 0; ctx.drawImage(IMG["sprites/" + sk], X, Y + dash); continue; }
    if (n === "squelette" && rise < 1) { ctx.save(); ctx.beginPath(); ctx.rect(X - 60, Y - 60, 320, y - Y + 64); ctx.clip(); ctx.drawImage(IMG["sprites/squelette"], X + Math.round(2 * Math.sin(u * 70)), Y + Math.round(310 * (1 - rise))); ctx.restore(); continue; }
    if (M[n].k > 0.02 && CUT[sk].socle) ctx.drawImage(CUT[sk].socle, X, Y);
    if (n === "ogre" && me && u > 0 && limbs(sk, n, key, u, t).tronc.off) ctx.drawImage(CUT.ogre.tronc, X, Y);
    if (M[n].k > 0.12) { over = n; continue; }
    actor(ctx, n, key, t, u, M[n], 1, "all");
    if (me && at.phase && u > 0 && u < 0.12) actor(ctx, n, key, t, u, M[n], 0.8 * (1 - u / 0.12), "body", n === "ogre" ? "barewhite" : "white");
    if (!(me && u > 0 && u < at.home && n !== "necro") || (n === "ogre" && heat(key, u) > 0.5 && key !== "rage") || key === "griffes") around(ctx, n, key, t, u);
  }
  if (!today && at && u > 0 && GOAL[key] && at.who === "ogre") { const [x, y] = FOES.ogre.feet; dust(ctx, x, y, u - at.go, 14, 80); dust(ctx, x, y, u - at.home, 14, 80); }
  for (const n of here) { const f = FOES[n], [x, y] = stand(n, key, u); ctx.globalAlpha = n === "squelette" ? seg(rise, 0.8, 0.2) : 1; ctx.drawImage(IMG["sprites/" + pileOf(n, key, u, today) + "_pile"], Math.round(x + f.pile[0]), Math.round(y + f.pile[1])); ctx.globalAlpha = 1; }
  const front = over && GOAL[key].over;
  const ghosts = () => { if ((u < at.land && key !== "chute") || (key === "griffes" && u < 1.1)) for (let i = 3; i > 0; i--) actor(ctx, over, key, t, u, move(over, key, Math.max(at.go, u - 0.022 * i)), 0.18, "body"); };
  if (over && !front) { ghosts(); actor(ctx, over, key, t, u, M[over], 1, "body"); } // celui qui bondit : le corps derriere le heros, le bras devant
  hero(ctx, key, u);
  if (over) { if (front) { ghosts(); actor(ctx, over, key, t, u, M[over], 1, "all"); if (key === "griffes") { const m = M[over], x = 1363 + m.x, y = 576 + m.y; eyes(ctx, x - 10 * m.s, y - 259 * m.s, x + 10 * m.s, y - 259 * m.s, "255,130,20", 0.9); } } else actor(ctx, over, key, t, u, M[over], 1, "limbs"); }
  if (!today && at && B[key] && u > -0.05) B[key](ctx, u, t);
  ctx.globalAlpha = 1; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.g_ui, 0, 0);
  if (at && at.value) { const two = at.hit2; floating(ctx, t, A0 + at.hit, at.value, two ? 800 : 1100, 690, "#f87171", at.who === "ogre" && bare_(key) === "enorme" && !today ? 54 : 38); if (two) floating(ctx, t, A0 + at.hit2, at.value, 1110, today ? 724 : 690, "#f87171", 38); }
  if (at && at.self) { const [x, y] = FOES[at.who].feet, top = y + FOES[at.who].pile[1] + 10; if (today) badge(ctx, x, top, u); floating(ctx, t, A0 + (today ? 0.2 : 0.95), at.self, x, top + 20, "#40c4ff", 34); }
  if (at && at.phase) { const [x, y] = FOES[at.who].feet; floating(ctx, t, A0 + (today ? 0.02 : key === "rage" ? 0.62 : SNAP), at.phase, x, y - 235, "#ff6e40", 38); }
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOES };
})();
