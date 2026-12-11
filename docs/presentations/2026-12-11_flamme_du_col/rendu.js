/* Le moteur de la maquette de la flamme du col (B245, 2026-12-11) : le Chevalier spectral est livre sans flamme, le moteur
   l'ajoute, ancree au centre du col, (96, 16) sur le sprite. Elle est calculee image par image : une goutte etiree,
   rongee par un bruit qui monte, en quatre tons francs, sur la grille du sprite, redessinee 12 fois par seconde. Une
   seule regle la fait reagir a tout ce que fait son porteur : sa pointe reste ou le porteur etait un dixieme de seconde
   plus tot. Trois evenements s'y ajoutent : un coup encaisse, le gel, la mort. Scenes : "repos", "attaque", "coup",
   "gel", "mort", "statuts", et "vide" (le sprite d'aujourd'hui). La page (index.html) et la table de montage de la video
   (video.html) le partagent. Les mouvements du porteur sont ceux du jeu (combat_entity.dart). Une maquette. */
window.FlammeRendu = (() => {
const FOE = { x: 865, y: 199, w: 193, h: 346, feet: [960, 530], anchor: [96, 16], pile: [872, 56] };
const TONES = ["#6f3fc4", "#9560ee", "#bd92f6", "#fffaff"];      // releves sur la figure brute (graine 699476)
const ICE = ["#3f86b8", "#63b4e0", "#a9e0f7", "#f4fdff"];        // la flamme prise dans le gel : les memes tons, glaces
const FPS = 12;                // la flamme se redessine douze fois par seconde
const HEIGHT = 56, WIDTH = 18; // sa hauteur et sa demi-largeur, en pixels du sprite
const LAG = 0.1;               // sa pointe suit son porteur avec un dixieme de seconde de retard

/* Les temps, en secondes depuis le debut de la scene. */
const DASH = 0.9;              // l'elan du jeu : 50 px vers le bas en 0,10 s, le retour en 0,15 s
const STRIKE = DASH + 0.2;     // le jeu resout l'intention 0,2 s apres l'elan
const HURT = 0.9;              // le coup du heros : le sursaut du jeu, × 1,22 en 0,08 s, puis 0,35 s elastique
const FREEZE = 0.7, SHAKES = 2.0, THAW = 2.3;   // le gel monte, l'action perdue (trois secousses), le voile se brise
const KILL = 0.9, DEATH = 0.4; // la mort du jeu : 0,4 s vers les pieds, en s'effacant
const CYCLES = { repos: 4, vide: 4, statuts: 4, attaque: 2.6, coup: 2.6, gel: 3.6, mort: 2.4 };
const TIMES = { DASH, STRIKE, HURT, FREEZE, SHAKES, THAW, KILL, DEATH };

const cl = (x) => Math.max(0, Math.min(1, x));
const seg = (t, a, d) => cl((t - a) / d);
const lerp = (a, b, u) => a + (b - a) * u;
const easeOut = (u) => 1 - (1 - u) * (1 - u);
function bounceOut(u) {
  const n = 7.5625, d = 2.75;
  if (u < 1 / d) return n * u * u;
  if (u < 2 / d) { u -= 1.5 / d; return n * u * u + 0.75; }
  if (u < 2.5 / d) { u -= 2.25 / d; return n * u * u + 0.9375; }
  u -= 2.625 / d; return n * u * u + 0.984375;
}
const elasticOut = (u) => u <= 0 ? 0 : u >= 1 ? 1 : 2 ** (-10 * u) * Math.sin((u - 0.1) * 2 * Math.PI / 0.4) + 1;
function hash(i, j) {
  let h = Math.imul(i, 374761393) + Math.imul(j, 668265263);
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
}
function noise(x, y) {
  const i = Math.floor(x), j = Math.floor(y), u = x - i, v = y - j;
  const a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v);
  return lerp(lerp(hash(i, j), hash(i + 1, j), a), lerp(hash(i, j + 1), hash(i + 1, j + 1), a), b);
}
const fbm = (x, y) => 0.65 * noise(x, y) + 0.35 * noise(x * 2.1 + 17, y * 2.1 + 5);

const IMG = {};
const NAMES = ["decor", "avant", "sprites/spectral", "sprites/spectral_ombre", "sprites/spectral_pile",
  "sprites/spectral_pile_statuts", "sprites/spectral_pile_coup", "sprites/spectral_pile_gel", "sprites/spectral_pile_mort"];
let EYES = [];
function load() {
  return Promise.all(NAMES.map((n) => new Promise((ok, ko) => {
    const im = new Image(); im.onload = () => { IMG[n] = im; ok(); }; im.onerror = ko; im.src = n + ".png";
  }))).then(() => {
    const c = document.createElement("canvas"); c.width = FOE.w; c.height = FOE.h;
    const x = c.getContext("2d"); x.drawImage(IMG["sprites/spectral"], 0, 0);
    const d = x.getImageData(140, 98, 24, 10).data;
    for (let i = 0; i < 240; i++) if (d[4 * i] === 113 && d[4 * i + 1] === 56 && d[4 * i + 2] === 176) EYES.push([140 + i % 24, 98 + (i / 24 | 0)]);
  });
}

/* ---- Le porteur : les mouvements du jeu. ---- */
function pose(key, t) {
  const p = { dx: 0, dy: 0, s: 1, a: 1, tint: 0, frost: 0 };
  if (key === "attaque" && t >= DASH) {
    p.dy = t < DASH + 0.1 ? 50 * easeOut(seg(t, DASH, 0.1)) : 50 * (1 - bounceOut(seg(t, DASH + 0.1, 0.15)));
  }
  const hurt = key === "coup" ? HURT : key === "mort" ? KILL - 0.25 : null;
  if (hurt !== null && t >= hurt) {
    const u = t - hurt;
    p.s = u < 0.08 ? lerp(1, 1.22, easeOut(u / 0.08)) : lerp(1.22, 1, elasticOut(seg(u, 0.08, 0.35)));
    if (u < 0.15) { const k = Math.floor(u / 0.03); p.dx = Math.round((hash(k, 3) - 0.5) * 18); p.dy = Math.round((hash(k, 8) - 0.5) * 18); }
    p.tint = u < 0.1 ? 0.75 * u / 0.1 : 0.75 * (1 - seg(u, 0.1, 0.25));
  }
  if (key === "gel") {
    p.frost = t < THAW ? seg(t, FREEZE, 0.25) : 0;
    if (t >= SHAKES && t < SHAKES + 0.3) p.dx = 10 * Math.abs(Math.sin((t - SHAKES) / 0.3 * 3 * Math.PI));
  }
  if (key === "mort") { const u = seg(t, KILL, DEATH); p.s *= 1 - u; p.a = 1 - u; }
  return p;
}

/* ---- La flamme. ---- */
const FB = { w: 140, h: 170, ax: 70, ay: 140 };
const buf = document.createElement("canvas"); buf.width = FB.w; buf.height = FB.h;
const bctx = buf.getContext("2d");
function rgb(hex) { return [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16)); }
const PAL = { live: TONES.map(rgb), ice: ICE.map(rgb) };

/* [T] : l'heure de la flamme ; [k] sa force (0 eteinte, 1 au repos) ; [tip] le retard de sa pointe ; [ice] 0 ou 1. */
function drawFlame(T, k, tip, ice) {
  bctx.clearRect(0, 0, FB.w, FB.h);
  if (k <= 0.03) return;
  const im = bctx.createImageData(FB.w, FB.h), pal = ice ? PAL.ice : PAL.live;
  const breath = 1 + 0.07 * Math.sin(T * 5.1) + 0.04 * Math.sin(T * 8.7 + 1);
  const H = Math.max(6, HEIGHT * k * breath - tip[1]), W = WIDTH * (0.55 + 0.45 * Math.min(1.25, k));
  for (let y = 0; y < FB.h; y++) {
    const dy = y - FB.ay, h = Math.max(0, -dy / H);
    if (h > 1.25) continue;
    const lean = tip[0] * h ** 1.4 + Math.sin(T * 4.3 - h * 4) * 3.4 * h + Math.sin(T * 7.9 - h * 7) * 1.5 * h;
    const R = h >= 1.25 ? 0 : W * (1 - h / 1.25) ** 0.8 * (1 + 0.42 * Math.sin(Math.PI * Math.min(1, h * 1.5)));
    for (let x = 0; x < FB.w; x++) {
      const px = x - FB.ax;
      // Le pied de la flamme sort du creux : il s'arrete a la levre avant, l'ellipse du col.
      if (dy > 0 && (px / 18) ** 2 + (dy / 7) ** 2 > 1) continue;
      if (dy > 7) continue;
      const u = px - lean;
      if (Math.abs(u) > R + 9) continue;
      const n = fbm(u / 8.5, dy / 12.5 + T * 5.4);
      const i = 1 - Math.abs(u) / Math.max(1, R) - 0.1 * h + (n - 0.5) * (0.5 + 2.1 * h);
      if (i < 0.12) continue;
      const c = i - 0.5 * h;
      const tone = c > 0.8 ? 3 : c > 0.5 ? 2 : i > 0.36 ? 1 : 0;
      im.data.set([...pal[tone], 255], (y * FB.w + x) * 4);
    }
  }
  bctx.putImageData(im, 0, 0);
}

function glow(ctx, x, y, r, color, a) {
  if (a <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + color + "," + a + ")"); g.addColorStop(1, "rgba(" + color + ",0)");
  ctx.fillStyle = g; ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}

const body = document.createElement("canvas"); body.width = FOE.w; body.height = FOE.h;
const ox = body.getContext("2d");

/* L'etat de la flamme a l'instant t : sa force, son heure, si elle est prise dans le gel. */
function flameState(key, t) {
  let k = 1, T = Math.floor(t * FPS) / FPS + 20, ice = false, burst = 0;
  if (key === "vide") k = 0;
  if (key === "attaque") {
    const u = t - DASH;
    if (u >= 0) { const f = u < 0.1 ? u / 0.1 : 1 - seg(u, 0.1, 0.55); k = 1 + 0.28 * f; burst = f; }
  }
  if (key === "coup" && t >= HURT) { const u = t - HURT; k = u < 0.06 ? lerp(1, 0.4, u / 0.06) : lerp(0.4, 1, easeOut(seg(u, 0.12, 0.6))); k += 0.15 * Math.sin(Math.PI * seg(u, 0.45, 0.45)); }
  if (key === "gel" && t >= FREEZE + 0.1 && t < THAW) { ice = true; T = Math.floor((FREEZE + 0.1) * FPS) / FPS + 20; k = 0.86; }
  if (key === "gel" && t >= THAW) k = lerp(0.35, 1, easeOut(seg(t, THAW, 0.5))) + 0.2 * Math.sin(Math.PI * seg(t, THAW + 0.2, 0.5));
  if (key === "mort") {
    const u = t - (KILL - 0.25);
    if (u >= 0) k = u < 0.06 ? lerp(1, 0.35, u / 0.06) : 0.35 * (1 - seg(u, 0.2, 0.2));
  }
  return { k, T, ice, burst };
}

/* Des etincelles : [n] points partis de (x, y) a l'instant t0. */
function sparks(ctx, t, t0, x, y, o) {
  const u = t - t0;
  if (u < 0 || u > o.life) return;
  for (let i = 0; i < o.n; i++) {
    const life = o.life * (0.55 + 0.45 * hash(i, o.seed));
    if (u > life) continue;
    const ang = lerp(o.arc[0], o.arc[1], hash(i, o.seed + 1)) * Math.PI / 180, v = o.speed * (0.4 + 0.6 * hash(i, o.seed + 2));
    const px = x + Math.cos(ang) * v * u * (1 - 0.35 * u / life), py = y + Math.sin(ang) * v * u + 0.5 * o.g * u * u;
    const sz = hash(i, o.seed + 3) > 0.55 ? 4 : 3;
    ctx.fillStyle = o.tones[Math.min(o.tones.length - 1, Math.floor(u / life * o.tones.length))];
    ctx.globalAlpha = 1 - 0.6 * u / life;
    ctx.fillRect(Math.round(px), Math.round(py), sz, sz);
  }
  ctx.globalAlpha = 1;
}
const FADE = ["#fffaff", "#bd92f6", "#9560ee", "#6f3fc4"];

/* Les flammeches qui s'echappent, au repos : deux ou trois a la fois, qui montent en ondulant. */
function embers(ctx, t, x, y, k) {
  for (let i = 0; i < 5; i++) {
    const life = 1.1 + 0.5 * hash(i, 41), n = Math.floor((t + 7 + i * 0.63) / life), u = ((t + 7 + i * 0.63) % life) / life;
    const px = x + (hash(n, i) - 0.5) * 22 + Math.sin(u * 5 + i) * 5, py = y - 14 - u * 62;
    ctx.fillStyle = FADE[Math.min(3, Math.floor(u * 4))];
    ctx.globalAlpha = k * (1 - u);
    ctx.fillRect(Math.round(px), Math.round(py), 2, 2);
  }
  ctx.globalAlpha = 1;
}

function floating(ctx, t, t0, text, x, y, color, size) {
  const u = t - t0;
  if (u < 0 || u > 0.9) return;
  ctx.save();
  ctx.globalAlpha = 1 - seg(u, 0.5, 0.4);
  ctx.font = "700 " + size + "px 'Segoe UI', sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.shadowColor = "rgba(0,0,0,.9)"; ctx.shadowBlur = 4; ctx.shadowOffsetX = 2; ctx.shadowOffsetY = 2;
  ctx.fillStyle = color; ctx.fillText(text, x, y - 50 * easeOut(u / 0.9));
  ctx.restore();
}

function drawFoe(ctx, key, t) {
  const p = pose(key, t), f = flameState(key, t), q = pose(key, Math.max(0, t - LAG));
  const flick = 0.75 + 0.25 * noise(f.T * 6, 2);
  // L'ancre, dans le repere de l'ecran, et le retard de la pointe, dans celui du sprite.
  const ax = FOE.anchor[0] - FOE.w / 2 + 0.5, ay = FOE.anchor[1] - (FOE.feet[1] - FOE.y);
  const tip = f.ice ? [0, 0] : [cl2(q.dx - p.dx), cl2(q.dy - p.dy + (q.s - p.s) * ay)];
  if (f.ice && p.dx) { tip[0] = 0; }
  ctx.save();
  ctx.translate(FOE.x + FOE.w / 2 - 0.5 + Math.round(p.dx), FOE.feet[1] + Math.round(p.dy));
  ctx.scale(p.s, p.s);
  ctx.globalAlpha = p.a;
  ctx.imageSmoothingEnabled = false;
  const L = -FOE.w / 2 + 0.5, TP = -(FOE.feet[1] - FOE.y);
  ctx.drawImage(IMG["sprites/spectral_ombre"], L, TP);
  // Le halo, derriere le corps.
  if (f.k > 0.03) { ctx.globalCompositeOperation = "lighter"; glow(ctx, ax, ay - 22 * f.k, 74 * (0.6 + 0.4 * f.k), f.ice ? "90,180,230" : "130,80,230", 0.34 * flick * Math.min(1.2, f.k) * p.a); ctx.globalCompositeOperation = "source-over"; }
  // Le corps : le sprite, la lumiere de la flamme sur l'acier du col et des epaules, les yeux du heaume.
  ox.globalCompositeOperation = "source-over";
  ox.clearRect(0, 0, FOE.w, FOE.h);
  ox.drawImage(IMG["sprites/spectral"], 0, 0);
  if (f.k > 0.03) {
    ox.globalCompositeOperation = "source-atop";
    const col = f.ice ? "120,200,240" : "160,100,255";
    glow(ox, FOE.anchor[0], FOE.anchor[1] + 2, 26, col, 0.6 * flick * Math.min(1.2, f.k));
    glow(ox, FOE.anchor[0], FOE.anchor[1] - 6, 78, col, 0.34 * flick * Math.min(1.2, f.k));
    if (!f.ice) {
      ox.globalAlpha = cl(0.25 + 0.75 * (flick - 0.75) / 0.25 * Math.min(1, f.k) + f.burst);
      ox.fillStyle = f.burst > 0.4 ? "#f0dcff" : "#c08cff";
      for (const [ex, ey] of EYES) ox.fillRect(ex, ey, 1, 1);
      ox.globalAlpha = 1;
    }
  }
  if (p.tint > 0) { ox.globalCompositeOperation = "source-atop"; ox.fillStyle = "rgba(255,82,82," + p.tint + ")"; ox.fillRect(0, 0, FOE.w, FOE.h); }
  if (p.frost > 0) { ox.globalCompositeOperation = "source-atop"; ox.fillStyle = "rgba(129,212,250,.45)"; const top = FOE.h * (1 - p.frost); ox.fillRect(0, top, FOE.w, FOE.h); }
  ctx.drawImage(body, L, TP);
  drawFlame(f.T, f.k, tip, f.ice);
  if (f.k > 0.03) {
    if (f.ice) ctx.globalAlpha = 0.92 * p.a;
    ctx.drawImage(buf, ax - FB.ax - 0.5, ay - FB.ay + 0);
    ctx.globalAlpha = p.a;
    if (!f.ice) embers(ctx, t, ax, ay - 20, Math.min(1, f.k) * p.a);
  }
  ctx.restore();
  if (key !== "mort" || t < KILL) {
    const pile = key === "statuts" ? "sprites/spectral_pile_statuts"
      : key === "coup" && t >= HURT + 0.1 ? "sprites/spectral_pile_coup"
      : key === "mort" ? "sprites/spectral_pile_mort" : "sprites/spectral_pile";
    ctx.drawImage(IMG[pile], FOE.pile[0] + Math.round(p.dx), FOE.pile[1] + Math.round(p.dy));
  }
}
const cl2 = (x) => Math.max(-34, Math.min(34, x));

function shake(key, t) {
  const at = key === "attaque" ? STRIKE : key === "coup" ? HURT : key === "mort" ? KILL - 0.25 : null;
  if (at === null || t < at || t > at + 0.14) return [0, 0];
  const a = 5 * (1 - (t - at) / 0.14), k = Math.floor(t * 60);
  return [Math.round((hash(k, 21) - 0.5) * 2 * a), Math.round((hash(k, 22) - 0.5) * 2 * a)];
}

function render(ctx, key, t) {
  const [sx, sy] = shake(key, t);
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, sx, sy);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.decor, 0, 0);
  drawFoe(ctx, key, t);
  const X = FOE.x + FOE.anchor[0], Y = FOE.y + FOE.anchor[1];
  if (key === "coup") sparks(ctx, t, HURT, X, Y - 16, { n: 22, life: 0.7, speed: 190, g: 260, arc: [200, 340], tones: FADE, seed: 5 });
  if (key === "gel") sparks(ctx, t, THAW, X, Y - 18, { n: 18, life: 0.6, speed: 150, g: 420, arc: [190, 350], tones: ["#f4fdff", "#a9e0f7", "#63b4e0"], seed: 12 });
  if (key === "attaque") sparks(ctx, t, DASH + 0.1, X, Y + 30, { n: 14, life: 0.6, speed: 150, g: -60, arc: [215, 325], tones: FADE, seed: 9 });
  if (key === "mort") {
    sparks(ctx, t, KILL - 0.25, X, Y - 16, { n: 18, life: 0.6, speed: 170, g: 240, arc: [200, 340], tones: FADE, seed: 5 });
    // La flamme s'echappe : huit volutes qui montent quand le corps tombe.
    sparks(ctx, t, KILL, X, Y + 20, { n: 16, life: 1.3, speed: 110, g: -130, arc: [245, 295], tones: FADE, seed: 31 });
  }
  ctx.drawImage(IMG.avant, 0, 0);
  if (key === "coup") floating(ctx, t, HURT, "-96", FOE.feet[0], 330, "#f87171", 30);
  if (key === "mort") floating(ctx, t, KILL - 0.25, "-96", FOE.feet[0], 330, "#f87171", 30);
  if (key === "attaque") floating(ctx, t, STRIKE, "-113", 960, 690, "#f87171", 30);
  ctx.restore();
}
return { load, render, CYCLES, TIMES, FOE };
})();
