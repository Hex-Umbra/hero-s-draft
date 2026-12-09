/* Le moteur de la maquette des traits arcaniques (2026-12-09) : le Mage lance le Projectile magique sur un ennemi.
   A l'appui sur le medaillon, le sceau peint sur son dos et le cristal de son baton s'eveillent ; au toucher de la
   cible, ils s'allument en violet, et le cristal se charge. Trois petits traits violets en jaillissent en spirale,
   chacun sur sa courbe (a gauche, en haut, a droite), une trainee scintillante derriere eux ; ils touchent la cible
   ensemble : eclair violet, eclats en losange, une courte secousse de l'ecran et de la cible, le « -5 ». La carte
   piochee vole jusqu'a la main ; le cristal et le sceau s'eteignent. Scenes : "propose", et "actuel" (la signature
   aujourd'hui). Le Mage garde son sprite livre : le moteur trouve au chargement les pixels du cristal et du sceau dans
   l'image, par leurs couleurs et dans une boite chacun, sans la modifier, et les rallume. La page (index.html) et la
   table de montage de la video (video.html) le partagent. Les valeurs du jeu sont citees dans le pied de index.html ;
   le reste est propose. Une maquette. */
window.TraitsRendu = (() => {
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576] },
];
const TARGET = 0;                                   // le Kobold, a gauche
const HERO = { left: 876, top: 606 };               // le sprite livre, 168 x 346, les pieds en (960, 940)
const BUTTON = [770, 820];                          // le medaillon du Projectile magique, a gauche du Mage
const PILE_TOP = [960, 530];                        // le haut de la pile du heros, d'ou partent ses icones
const DRAW_FROM = [70, 1000], DRAW_TO = [1158, 1046];  // la pioche, et le bout droit de la main

/* Les masques, dans le sprite : une boite et les couleurs qu'on y prend. Les couleurs seules ne suffisent pas : celles
   du sceau se retrouvent sur le ruban du chapeau et dans le cristal, celles du cristal sur le ruban et le sceau. */
const MASKS = {
  crystal: { box: [130, 0, 167, 72], colors: ["150,73,219", "162,104,211", "122,31,207", "203,163,233", "58,29,88",
    "225,196,209", "140,118,166"] },
  sigil: { box: [44, 88, 86, 150], colors: ["140,118,166", "115,95,126", "203,163,233"] },
};

/* La ligne de temps, en secondes depuis le toucher de la cible (la signature est jouee). */
const ATTACK0 = 0.8;                 // dans la scene : l'appui sur le medaillon a 0,30 s, le toucher de la cible a 0,80 s
const PRESS = ATTACK0 - 0.5;
const IGNITE = 0.06;                 // le sceau et le cristal passent de l'eveil a leur pic
const LAUNCH = 0.22;                 // la charge finie, les trois traits jaillissent du cristal
const FLY = 0.30;                    // ils volent, chacun sur sa courbe
const IMPACT = LAUNCH + FLY;         // ils touchent la cible ensemble : les degats, le « -5 »
const DIM0 = IMPACT + 0.12, DIM = 0.55;   // le cristal et le sceau s'eteignent
const CARD = IMPACT + 0.1, CARD_FLY = 0.42;  // la carte piochee, apres les degats
const SHAKE = { amp: 5, dur: 0.14 };
const CYCLE = 3.2;

const VIOLET = "170,90,255", LILAC = "214,180,255", PALE = "238,224,255", DEEP = "122,31,207";

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const add = (p, q) => [p[0] + q[0], p[1] + q[1]];
const seg = (t, a, d) => cl((t - a) / d);
const rad = (a) => a * Math.PI / 180;
const ease = {
  out: (u) => 1 - (1 - u) * (1 - u),
  in: (u) => u * u,
  inOut: (u) => u * u * (3 - 2 * u),
  outCubic: (u) => 1 - (1 - u) ** 3,
  outQuad: (u) => u * (2 - u),
  inQuad: (u) => u * u,
  elasticOut: (u) => (u <= 0 ? 0 : u >= 1 ? 1 : Math.pow(2, -10 * u) * Math.sin((u - 0.1) * 2 * Math.PI / 0.4) + 1),
  bounceOut: (u) => {
    const n = 7.5625, d = 2.75;
    if (u < 1 / d) return n * u * u;
    if (u < 2 / d) { u -= 1.5 / d; return n * u * u + 0.75; }
    if (u < 2.5 / d) { u -= 2.25 / d; return n * u * u + 0.9375; }
    u -= 2.625 / d; return n * u * u + 0.984375;
  },
};
function rng(seed) {
  let s = (seed * 2654435761) >>> 0 || 1;
  return () => { s = (s * 16807) % 2147483647; return s / 2147483647; };
}
function glow(ctx, x, y, r, color, a) {
  if (a <= 0 || r <= 0) return;
  const g = ctx.createRadialGradient(x, y, 0, x, y, r);
  g.addColorStop(0, "rgba(" + color + "," + Math.min(1, a) + ")");
  g.addColorStop(1, "rgba(" + color + ",0)");
  ctx.fillStyle = g;
  ctx.fillRect(x - r, y - r, 2 * r, 2 * r);
}
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.lineTo(x + w - r, y); ctx.quadraticCurveTo(x + w, y, x + w, y + r);
  ctx.lineTo(x + w, y + h - r); ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
  ctx.lineTo(x + r, y + h); ctx.quadraticCurveTo(x, y + h, x, y + h - r);
  ctx.lineTo(x, y + r); ctx.quadraticCurveTo(x, y, x + r, y);
  ctx.closePath();
}

const IMG = {};
const NAMES = ["back_3", "front", "hero_hud", "medaillon_recharge", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/mage"];

function tintedCopy(img, color, alpha) {
  const c = document.createElement("canvas");
  c.width = img.width; c.height = img.height;
  const x = c.getContext("2d");
  x.drawImage(img, 0, 0);
  x.globalCompositeOperation = "source-atop";
  x.fillStyle = "rgba(" + color + "," + (alpha === undefined ? 1 : alpha) + ")";
  x.fillRect(0, 0, img.width, img.height);
  return c;
}

/* ---- Les masques : lus une fois dans le sprite du Mage, au chargement. Pour chacun : HOT, ses pixels repeints dans
   une teinte vive ; HALO, ces pixels en violet, dilates et flous ; le nombre de pixels et leur centre. ---- */
const M = 20;
const LIT = {};
function buildMasks() {
  const img = IMG["sprites/mage"], w = img.width, h = img.height;
  const c = document.createElement("canvas");
  c.width = w; c.height = h;
  const x = c.getContext("2d", { willReadFrequently: true });
  x.drawImage(img, 0, 0);
  const data = x.getImageData(0, 0, w, h).data;
  for (const [name, spec] of Object.entries(MASKS)) {
    const want = new Set(spec.colors);
    const [x0, y0, x1, y1] = spec.box;
    const hot = document.createElement("canvas");
    hot.width = w; hot.height = h;
    const hx = hot.getContext("2d");
    const out = hx.createImageData(w, h);
    let n = 0, sx = 0, sy = 0;
    for (let py = y0; py <= y1; py++) {
      for (let px = x0; px <= x1; px++) {
        const i = (py * w + px) * 4;
        if (data[i + 3] === 0 || !want.has(data[i] + "," + data[i + 1] + "," + data[i + 2])) continue;
        const lum = (data[i] + data[i + 1] + data[i + 2]) / 765;   // le dessin garde son modele : les pixels clairs plus blancs
        out.data[i] = lerp(196, 255, lum); out.data[i + 1] = lerp(140, 246, lum); out.data[i + 2] = 255; out.data[i + 3] = 255;
        n++; sx += px; sy += py;
      }
    }
    hx.putImageData(out, 0, 0);
    const halo = document.createElement("canvas");
    halo.width = w + 2 * M; halo.height = h + 2 * M;
    const ax = halo.getContext("2d");
    const violet = tintedCopy(hot, VIOLET);
    ax.filter = "blur(" + (name === "crystal" ? 7 : 5) + "px)";
    for (const [dx, dy] of [[-2, 0], [2, 0], [0, -2], [0, 2], [0, 0]]) ax.drawImage(violet, M + dx, M + dy);
    ax.filter = "none";
    LIT[name] = { hot, halo, n, center: [sx / n, sy / n] };
  }
}
const at = (name, pose) => [HERO.left + LIT[name].center[0], HERO.top + LIT[name].center[1] + pose.dy];

/* ---- Les niveaux : l'eveil a l'appui, l'allumage au toucher, la charge du cristal, l'extinction. ---- */
function levels(rel) {
  if (rel < -0.5 || rel > DIM0 + DIM) return { sigil: 0, crystal: 0, charge: 0, flash: 0 };
  const wake = 0.3 * ease.out(seg(rel, -0.5, 0.12)) * (0.85 + 0.15 * Math.sin(rel * 14));
  if (rel < 0) return { sigil: wake, crystal: wake, charge: 0, flash: 0 };
  const on = lerp(0.3, 1, ease.out(seg(rel, 0, IGNITE)));
  const off = 1 - ease.inOut(seg(rel, DIM0, DIM));
  const charge = rel < LAUNCH ? ease.in(seg(rel, IGNITE, LAUNCH - IGNITE)) : 0;
  const flash = rel >= LAUNCH ? 1 - ease.out(seg(rel, LAUNCH, 0.14)) : 0;
  const breath = 0.92 + 0.08 * Math.sin(rel * 22);
  return { sigil: on * off * breath, crystal: on * off * breath, charge, flash };
}

/* Le Mage : son sprite livre, seulement souleve de 5 px au depart des traits, comme un recul vers le haut. */
function heroPose(rel) {
  if (rel < LAUNCH) return { dy: 0 };
  const up = ease.out(seg(rel, LAUNCH, 0.05)), back = ease.inOut(seg(rel, LAUNCH + 0.05, 0.22));
  return { dy: -5 * up * (1 - back) };
}

function drawLit(ctx, name, a, pose, extra) {
  if (a <= 0.01) return;
  const L = LIT[name], x = HERO.left, y = HERO.top + pose.dy;
  ctx.save();
  ctx.imageSmoothingEnabled = false;
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = Math.min(1, a * (0.9 + extra));
  ctx.drawImage(L.halo, x - M, y - M);
  if (extra > 0.01) { ctx.globalAlpha = Math.min(1, extra); ctx.drawImage(L.halo, x - M, y - M); }
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = Math.min(1, a);
  ctx.drawImage(L.hot, x, y);
  ctx.restore();
}

/* La charge : une lueur qui enfle sur le cristal, des eclats aspires, un coeur blanc qui grossit. */
function drawCharge(ctx, rel, L, pose) {
  const c = at("crystal", pose);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, c[0], c[1], 46 + 60 * L.charge + 50 * L.flash, VIOLET, 0.55 * L.crystal + 0.4 * L.flash);
  if (rel >= IGNITE && rel < LAUNCH) {
    const r = rng(151);
    for (let k = 0; k < 16; k++) {
      const th = r() * 2 * Math.PI, ph = r();
      const v = ((rel - IGNITE) * 4.2 + ph) % 1, d = 80 * (1 - ease.in(v));
      ctx.fillStyle = "rgba(" + LILAC + "," + (0.3 + 0.7 * v) + ")";
      ctx.fillRect(Math.round(c[0] + Math.cos(th + 1.4 * v) * d), Math.round(c[1] + Math.sin(th + 1.4 * v) * d), 2, 2);
    }
    glow(ctx, c[0], c[1], 6 + 14 * L.charge, "255,255,255", 0.5 + 0.5 * L.charge);
  }
  if (L.flash > 0) glow(ctx, c[0], c[1], 30, "255,255,255", L.flash);
  ctx.restore();
}

/* ---- Les trois traits. Chacun suit une courbe de Bezier du cristal a la cible, la sienne : le premier part a gauche,
   par-dessus le chapeau, et revient par en dessous ; le deuxieme monte haut ; le troisieme part a droite et passe
   par-dessus. Au depart, ils
   tournent encore autour du cristal sur un rayon qui se referme : c'est la spirale. Ils accelerent un peu. ---- */
const E = ENEMIES[TARGET];
const AIM = [E.center[0], E.center[1] - 16];
const DARTS = [
  { c1: [-230, -110], c2: [380, 600], end: [-8, 6], th0: 200, spin: 1 },
  { c1: [-380, -300], c2: [520, 120], end: [0, -8], th0: -90, spin: 1 },
  { c1: [340, -300], c2: [900, -130], end: [8, 4], th0: 30, spin: -1 },
];
let CRYSTAL0 = null;
function bez(p0, p1, p2, p3, v) {
  const a = 1 - v;
  return [a * a * a * p0[0] + 3 * a * a * v * p1[0] + 3 * a * v * v * p2[0] + v * v * v * p3[0],
    a * a * a * p0[1] + 3 * a * a * v * p1[1] + 3 * a * v * v * p2[1] + v * v * v * p3[1]];
}
function dartPos(i, u) {
  const d = DARTS[i], p0 = CRYSTAL0, p3 = add(AIM, d.end);
  const v = 0.55 * u + 0.45 * u * u;
  const base = bez(p0, add(p0, d.c1), d.c2, p3, v);
  const r = 34 * (1 - u) ** 2, th = rad(d.th0) + d.spin * 2.4 * Math.PI * u;
  return [base[0] + Math.cos(th) * r, base[1] + Math.sin(th) * r];
}
function dartAngle(i, u) {
  const a = dartPos(i, Math.max(0, u - 0.02)), b = dartPos(i, Math.min(1, u + 0.02));
  return Math.atan2(b[1] - a[1], b[0] - a[0]);
}
function drawDart(ctx, p, ang, s) {
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, p[0], p[1], 26 * s, VIOLET, 0.75);
  ctx.translate(p[0], p[1]);
  ctx.rotate(ang);
  ctx.scale(s, s);
  const diamond = (tip, back, wide) => {
    ctx.beginPath(); ctx.moveTo(tip, 0); ctx.lineTo(0, -wide); ctx.lineTo(-back, 0); ctx.lineTo(0, wide); ctx.closePath();
  };
  ctx.globalCompositeOperation = "source-over";
  diamond(18, 14, 6); ctx.fillStyle = "rgb(150,73,219)"; ctx.fill();
  diamond(15, 10, 4); ctx.fillStyle = "rgb(" + LILAC + ")"; ctx.fill();
  diamond(11, 6, 2.2); ctx.fillStyle = "#fff"; ctx.fill();
  ctx.restore();
}
function drawTrails(ctx, rel) {
  if (rel < LAUNCH || rel > IMPACT + 0.4) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.lineCap = "round";
  const u = Math.min(1, (rel - LAUNCH) / FLY);
  for (let i = 0; i < 3; i++) {
    if (rel < IMPACT) {                              // la trainee : un ruban qui s'amincit et palit derriere le trait
      const N = 14, span = 0.3;
      let prev = dartPos(i, Math.max(0, u - span));
      for (let k = 1; k <= N; k++) {
        const q = dartPos(i, Math.max(0, u - span + span * k / N)), w = k / N;
        ctx.strokeStyle = "rgba(" + VIOLET + "," + 0.55 * w + ")"; ctx.lineWidth = 1 + 5 * w;
        ctx.beginPath(); ctx.moveTo(prev[0], prev[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
        if (k > N * 0.55) {
          ctx.strokeStyle = "rgba(" + PALE + "," + 0.7 * w + ")"; ctx.lineWidth = 1.5;
          ctx.beginPath(); ctx.moveTo(prev[0], prev[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
        }
        prev = q;
      }
    }
    const r = rng(37 + i * 11);                      // les scintillements semes, qui retombent un peu et clignotent
    for (let te = LAUNCH + 0.004; te < Math.min(rel, IMPACT); te += 0.007) {
      const age = rel - te, life = 0.2 + r() * 0.18, jx = (r() - 0.5) * 12, jy = (r() - 0.5) * 12;
      const vx = (r() - 0.5) * 40, vy = 20 + r() * 40, ph = r() * 6, pale = r() < 0.5;
      if (age > life) continue;
      const o = dartPos(i, (te - LAUNCH) / FLY), k = age / life;
      const x = Math.round(o[0] + jx + vx * age), y = Math.round(o[1] + jy + vy * age);
      const tw = (1 - k) * (0.55 + 0.45 * Math.sin(age * 80 + ph));
      ctx.fillStyle = "rgba(" + (pale ? PALE : LILAC) + "," + tw + ")";
      ctx.fillRect(x - 1, y - 1, 2, 2);
      if (tw > 0.6) { ctx.fillRect(x - 3, y, 6, 1); ctx.fillRect(x, y - 3, 1, 6); }
    }
  }
  ctx.restore();
}
function drawDarts(ctx, rel) {
  if (rel < LAUNCH || rel >= IMPACT) return;
  const u = (rel - LAUNCH) / FLY, s = lerp(0.45, 1, ease.out(seg(rel, LAUNCH, 0.05)));
  for (let i = 0; i < 3; i++) drawDart(ctx, dartPos(i, u), dartAngle(i, u), s);
}

/* ---- L'impact : l'eclair violet, deux anneaux, les eclats en losange qui retombent, une gerbe d'etincelles. ---- */
const SHARDS = (() => {
  const r = rng(61), out = [];
  for (let i = 0; i < 20; i++) {
    out.push({ ang: rad(-180 + r() * 360), sp: 420 + r() * 380, life: 0.4 + r() * 0.22, len: 7 + r() * 6,
      spin: (r() - 0.5) * 30, col: ["255,255,255", PALE, LILAC, "150,73,219", DEEP][Math.floor(r() * 5)] });
  }
  return out;
})();
function drawImpact(ctx, rel) {
  const u = rel - IMPACT;
  if (u < 0 || u > 0.7) return;
  const o = AIM;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, o[0], o[1], lerp(30, 120, ease.out(cl(u / 0.1))), "246,236,255", 0.85 * (1 - ease.in(cl(u / 0.13))));
  glow(ctx, o[0], o[1], lerp(40, 130, ease.out(cl(u / 0.3))), VIOLET, 0.5 * (1 - ease.in(cl(u / 0.4))));
  for (const [d0, dur, r1, col, w] of [[0, 0.3, 120, "203,163,233", 7], [0.03, 0.22, 80, "255,255,255", 3]]) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    ctx.strokeStyle = "rgba(" + col + "," + (1 - ease.in(v)) + ")";
    ctx.lineWidth = w * (1 - v) + 1;
    ctx.beginPath(); ctx.arc(o[0], o[1], lerp(12, r1, ease.outCubic(v)), 0, Math.PI * 2); ctx.stroke();
  }
  const r = rng(83);
  for (let i = 0; i < 16; i++) {                     // les etincelles : des traits vifs et courts
    const ang = r() * 2 * Math.PI, sp = 420 + r() * 420, life = 0.12 + r() * 0.12;
    if (u > life) continue;
    const k = u / life, d = sp * u * (1 - 0.4 * k);
    const q = [o[0] + Math.cos(ang) * d, o[1] + Math.sin(ang) * d];
    ctx.strokeStyle = "rgba(" + (i % 3 ? PALE : "255,255,255") + "," + (1 - k) + ")";
    ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(q[0] - Math.cos(ang) * 14, q[1] - Math.sin(ang) * 14); ctx.lineTo(q[0], q[1]); ctx.stroke();
  }
  ctx.restore();
  ctx.save();                                        // les eclats en losange, qui tournent et retombent
  for (const s of SHARDS) {
    if (u > s.life) continue;
    const k = u / s.life;
    const d = s.sp * u * (1 - 0.5 * k);              // freines, puis ils retombent
    const x = o[0] + Math.cos(s.ang) * d, y = o[1] + Math.sin(s.ang) * d + 620 * u * u;
    ctx.save();
    ctx.globalAlpha = 1 - ease.in(k);
    ctx.translate(Math.round(x), Math.round(y));
    ctx.rotate(s.ang + s.spin * u);
    ctx.beginPath(); ctx.moveTo(s.len, 0); ctx.lineTo(0, -s.len * 0.4); ctx.lineTo(-s.len, 0); ctx.lineTo(0, s.len * 0.4); ctx.closePath();
    ctx.fillStyle = "rgb(" + s.col + ")"; ctx.fill();
    ctx.strokeStyle = "rgba(58,29,88,0.8)"; ctx.lineWidth = 1; ctx.stroke();
    ctx.restore();
  }
  ctx.restore();
}

/* ---- La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. ---- */
function hitFx(u) {
  if (u < 0 || u > 0.5) return null;
  const r = rng(11);
  let sx = 0, sy = 0;
  for (let i = 0; i < 5; i++) { sx += (r() - 0.5) * 18; sy += (r() - 0.5) * 18; }
  const tri = u < 0.025 ? u / 0.025 : u < 0.05 ? (0.05 - u) / 0.025 : 0;
  const scale = u < 0.08 ? lerp(1, 1.22, ease.out(u / 0.08)) : u < 0.43 ? lerp(1.22, 1, ease.elasticOut((u - 0.08) / 0.35)) : 1;
  const a = u < 0.1 ? 0.75 * u / 0.1 : u < 0.35 ? 0.75 * (1 - ease.in((u - 0.1) / 0.25)) : 0;
  return { dx: sx * tri, dy: sy * tri, scale, a };
}
const TINT = document.createElement("canvas");
const TX = TINT.getContext("2d");
function tinted(img, color, alpha) {
  TINT.width = img.width; TINT.height = img.height;
  TX.drawImage(img, 0, 0);
  TX.globalCompositeOperation = "source-atop";
  TX.fillStyle = "rgba(" + color + "," + alpha + ")";
  TX.fillRect(0, 0, img.width, img.height);
  TX.globalCompositeOperation = "source-over";
  return TINT;
}
function drawBody(ctx, img, e, fx, hot, hotA) {
  if (!fx) { ctx.drawImage(img, e.left, e.top); return; }
  const k = fx.scale;
  const x = e.feet[0] + (e.left - e.feet[0]) * k + fx.dx;
  const y = e.feet[1] + (e.top - e.feet[1]) * k + fx.dy;
  ctx.drawImage(fx.a > 0.01 ? tinted(img, "255,82,82", fx.a) : img, x, y, img.width * k, img.height * k);
  if (hot && hotA > 0.01) {                          // le violet vif de l'impact, pose sur le corps qui grossit et tremble
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    ctx.globalAlpha = hotA;
    ctx.drawImage(hot, x, y, img.width * k, img.height * k);
    ctx.restore();
  }
}

/* La cible sous le doigt : le contour ambre de 2 px et son halo, dilate de 4 et flou de 5 (silhouette_fx.dart). */
let HALO = null, TARGET_HOT = null;
function buildHalo() {
  const img = IMG["sprites/" + E.sprite], m = 24, c = document.createElement("canvas");
  c.width = img.width + 2 * m; c.height = img.height + 2 * m;
  const x = c.getContext("2d");
  const amber = tintedCopy(img, "255,193,7");
  const stamp = document.createElement("canvas");
  stamp.width = c.width; stamp.height = c.height;
  const sx = stamp.getContext("2d");
  for (let k = 0; k < 16; k++) sx.drawImage(amber, m + Math.cos(k * Math.PI / 8) * 4, m + Math.sin(k * Math.PI / 8) * 4);
  x.globalAlpha = 150 / 255;
  x.filter = "blur(5px)";
  x.drawImage(stamp, 0, 0);
  x.filter = "none";
  x.globalAlpha = 1;
  for (let k = 0; k < 8; k++) x.drawImage(amber, m + Math.round(Math.cos(k * Math.PI / 4) * 2), m + Math.round(Math.sin(k * Math.PI / 4) * 2));
  HALO = { canvas: c, m };
}

/* ---- Les suites d'un coup : particules (spawnDamageParticles) et nombres flottants (floating_text.dart). ---- */
function drawParticles(ctx, c, u, seed) {
  if (u < 0 || u >= 0.6) return;
  const r = rng(seed + 101), k = ease.outCubic(u / 0.6);
  ctx.fillStyle = "rgba(248,113,113,.95)";
  for (let i = 0; i < 15; i++) {
    const ang = r() * 2 * Math.PI, dist = 40 + r() * 60, rr = 1.5 + r() * 2;
    ctx.beginPath();
    ctx.arc(c[0] + Math.cos(ang) * dist * k, c[1] + Math.sin(ang) * dist * k, rr, 0, 2 * Math.PI);
    ctx.fill();
  }
}
function drawFloat(ctx, c, u, text, color, seed) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501 + seed);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = 60 + r() * 40;
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(c[0] + dx * k, c[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold 26px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(text, 2, 2);
  ctx.strokeText(text, 0, 0);
  ctx.fillStyle = color;
  ctx.fillText(text, 0, 0);
  ctx.restore();
}

/* ---- La carte piochee : le dos de carte de la maquette du cri de guerre (07/12), qui part de la pioche, suit un arc
   et se glisse au bout droit de la main. Simplifie : la main ne se rearrange pas, les compteurs ne bougent pas. ---- */
function drawCardBack(ctx, u) {
  if (u < 0 || u > 1) return;
  const k = ease.inOut(u);
  const x = lerp(DRAW_FROM[0], DRAW_TO[0], k), y = lerp(DRAW_FROM[1], DRAW_TO[1], k) - 90 * Math.sin(Math.PI * k);
  const rot = lerp(-12, 14, k) * Math.PI / 180, s = lerp(0.75, 1, k), a = 1 - ease.in(seg(u, 0.82, 0.18));
  const w = 66, h = 94;
  ctx.save();
  ctx.globalAlpha = a;
  ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s);
  ctx.shadowColor = "rgba(0,0,0,0.5)"; ctx.shadowBlur = 10; ctx.shadowOffsetY = 4;
  roundRect(ctx, -w / 2, -h / 2, w, h, 6);
  ctx.fillStyle = "#4a1416"; ctx.fill();
  ctx.shadowColor = "transparent";
  ctx.lineWidth = 3; ctx.strokeStyle = "#c9a24a"; ctx.stroke();
  roundRect(ctx, -w / 2 + 6, -h / 2 + 6, w - 12, h - 12, 4);
  ctx.lineWidth = 1.5; ctx.strokeStyle = "rgba(201,162,74,0.7)"; ctx.stroke();
  ctx.beginPath(); ctx.moveTo(0, -20); ctx.lineTo(14, 0); ctx.lineTo(0, 20); ctx.lineTo(-14, 0); ctx.closePath();
  ctx.fillStyle = "#c9a24a"; ctx.fill();
  ctx.restore();
}

/* ---- Aujourd'hui : magic_missile.json est une competence, pas une attaque ; game_screen.dart (_playSignature) lui
   joue donc buffAnimation('buff') de hero_card.dart, l'EffectIcon 'buff' (effect_icon.dart) au haut de la pile du
   heros : deux epees croisees blanches sur une lueur orange, qui montent de 65 px en 1,1 s, grossissent a 1,4 puis
   reviennent, et s'effacent. Son champ "animation": "magic" n'est lu que pour les cartes. ---- */
function drawBuffIcon(ctx, u) {
  if (u < 0 || u >= 1.1) return;
  const y = PILE_TOP[1] - 65 * ease.outCubic(u / 1.1);
  const s = u < 0.25 ? lerp(1, 1.4, ease.outQuad(u / 0.25)) : u < 0.5 ? lerp(1.4, 1, ease.inQuad((u - 0.25) / 0.25)) : 1;
  const a = 1 - ease.in(u / 1.1);
  ctx.save();
  ctx.translate(PILE_TOP[0], y);
  ctx.scale(s, s);
  ctx.lineCap = "butt";
  const line = (x0, y0, x1, y1) => { ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); };
  for (const [x0, y0, x1, y1] of [[-12, 12, 12, -12], [12, 12, -12, -12]]) {
    ctx.save();
    ctx.filter = "blur(3px)";
    ctx.lineWidth = 5; ctx.strokeStyle = "rgba(255,171,64," + a + ")"; line(x0, y0, x1, y1);
    ctx.restore();
    ctx.lineWidth = 3; ctx.strokeStyle = "rgba(255,255,255," + a + ")"; line(x0, y0, x1, y1);
  }
  ctx.lineWidth = 3; ctx.strokeStyle = "rgba(255,215,64," + a + ")";
  line(-8, 2, -2, 8); line(8, 2, 2, 8);
  ctx.restore();
}

/* Un appui du joueur : un anneau blanc qui s'ouvre. */
function drawTap(ctx, c, u, r0) {
  if (u < 0 || u > 0.35) return;
  const k = ease.out(u / 0.35);
  ctx.save();
  ctx.strokeStyle = "rgba(255,255,255," + (1 - k) + ")";
  ctx.lineWidth = 4;
  ctx.beginPath(); ctx.arc(c[0], c[1], r0 + 22 * k, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
/* La secousse de l'ecran, a l'impact : quelques pixels, tres courte. */
function shake(rel) {
  const u = (rel - IMPACT) / SHAKE.dur;
  if (u < 0 || u > 1) return [0, 0];
  const a = SHAKE.amp * (1 - u) * (1 - u);
  return [Math.round(a * Math.sin(rel * 197)), Math.round(a * 0.7 * Math.cos(rel * 233))];
}

function render(ctx, key, t) {
  const rel = t - ATTACK0;
  const now = key === "actuel";
  const dmgAt = now ? 0 : IMPACT;
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = "#000"; ctx.fillRect(0, 0, 1920, 1080);
  const sh = now ? [0, 0] : shake(rel);
  ctx.translate(sh[0], sh[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  if (rel >= 0) ctx.drawImage(IMG.medaillon_recharge, 0, 0);   // jouee, elle part en recharge : « 2 »
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    if (i === TARGET && rel >= -0.28 && rel < 0) ctx.drawImage(HALO.canvas, e.left - HALO.m, e.top - HALO.m);
    const hotA = !now && rel >= IMPACT ? 0.4 * (1 - ease.out(cl((rel - IMPACT) / 0.22))) : 0;
    drawBody(ctx, img, e, i === TARGET ? hitFx(rel - dmgAt) : null, TARGET_HOT, hotA);
  });
  const pose = now ? { dy: 0 } : heroPose(rel);
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top + pose.dy);
  if (!now) {
    const L = levels(rel);
    drawLit(ctx, "sigil", L.sigil, pose, 0);
    drawLit(ctx, "crystal", L.crystal, pose, L.charge * 0.6 + L.flash);
    drawCharge(ctx, rel, L, pose);
  }
  ctx.drawImage(IMG.hero_hud, 0, 0);
  if (!now) {
    drawTrails(ctx, rel);
    drawDarts(ctx, rel);
    drawImpact(ctx, rel);
  } else drawBuffIcon(ctx, rel);
  ctx.drawImage(IMG.front, 0, 0);
  drawCardBack(ctx, (rel - (now ? 0 : CARD)) / CARD_FLY);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, E.center, rel, 50);
  drawParticles(ctx, E.center, rel - dmgAt, 0);
  drawFloat(ctx, E.center, rel - dmgAt, "-5", "#F87171", 0);
  ctx.restore();
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  }))).then(() => {
    buildMasks();
    buildHalo();
    TARGET_HOT = tintedCopy(IMG["sprites/" + E.sprite], "190,120,255");
    CRYSTAL0 = at("crystal", { dy: 0 });
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, ignite: IGNITE, launch: LAUNCH, fly: FLY, impact: IMPACT, dim0: DIM0,
  dim: DIM, card: CARD, cardFly: CARD_FLY, shake: SHAKE.dur, shakeAmp: SHAKE.amp };
const masks = () => Object.fromEntries(Object.entries(LIT).map(([k, v]) => [k, { pixels: v.n,
  center: v.center.map((x) => Math.round(x * 10) / 10), box: MASKS[k].box, colors: MASKS[k].colors.length }]));
return { load, render, CYCLE, TIMES, TARGET: E, AIM, masks };
})();
