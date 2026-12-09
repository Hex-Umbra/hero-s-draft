/* Le moteur de la maquette de la couche Surcharge (2026-12-09), posee sur les traits arcaniques valides le 09/12 : le
   Mage lance le Projectile magique evolue par sa majeure Surcharge (+8 degats, recharge allongee d'un tour). La base
   ne change pas jusqu'au depart : le sceau et le cristal s'allument, le cristal se charge, trois traits en jaillissent.
   La couche amplify prend la suite : au lieu de filer vers la cible, les trois traits tournent en spirale et fusionnent
   devant le cristal en un orbe instable qui crepite (des arcs, un tremblement, des pulsations), relie au cristal par un
   arc ; il se contracte, puis part, plus lourd, sur une trajectoire tendue, une trainee epaisse derriere lui. L'impact
   est plus large : un arret de 0,06 s, un eclair, trois anneaux, plus d'eclats, une onde au sol, de la terre soulevee,
   des arcs qui se dechargent sur la cible, une secousse de 9 px, le « -13 ». Scenes : "propose" (la base et la couche),
   et "base" (les traits valides, pour comparer). Le Mage garde son sprite livre ; les masques du cristal et du sceau
   sont ceux de la base. La page (index.html) et la table de montage de la video (video.html) le partagent. Une
   maquette. */
window.SurchargeRendu = (() => {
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
const CYCLE = 3.4;

/* La couche Surcharge : les temps qu'elle ajoute, en secondes depuis le toucher, et ce qu'elle amplifie. */
const FUSE_IN = 0.16;                 // les trois traits tournent en spirale jusqu'au point de fusion
const FUSED = LAUNCH + FUSE_IN;       // 0,38 s : ils fusionnent, l'orbe nait
const WIND0 = 0.64, RELEASE = 0.70;   // l'orbe instable crepite, puis se contracte, puis part
const FLIGHT = 0.18;                  // le vol tendu, plus court que celui des traits
const IMPACT2 = RELEASE + FLIGHT;     // 0,88 s : l'orbe touche la cible
const STOP = 0.06;                    // l'arret de l'impact : tout se fige juste apres le choc, puis reprend en retard
const FUSE_AT = [-234, -102];         // le point de fusion, depuis le cristal : devant le Mage, sur la route de la cible,
                                      //   a gauche de sa barre de vie, qu'il ne couvre pas
const BASE = { layer: false, impact: IMPACT, dim0: DIM0, card: CARD, shake: SHAKE, stop: 0, dmg: "-5", font: 26,
  recharge: "medaillon_recharge" };
const OVER = { layer: true, impact: IMPACT2, dim0: IMPACT2 + 0.12, card: IMPACT2 + 0.1, shake: { amp: 9, dur: 0.22 },
  stop: STOP, dmg: "-13", font: 36, recharge: "medaillon_recharge_3" };
let K = BASE;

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
const NAMES = ["back_3", "front", "hero_hud", "medaillon_recharge", "medaillon_recharge_3", "sprites/kobold", "sprites/gobelin", "sprites/rat",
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
  if (rel < -0.5 || rel > K.dim0 + DIM) return { sigil: 0, crystal: 0, charge: 0, flash: 0 };
  const wake = 0.3 * ease.out(seg(rel, -0.5, 0.12)) * (0.85 + 0.15 * Math.sin(rel * 14));
  if (rel < 0) return { sigil: wake, crystal: wake, charge: 0, flash: 0 };
  const on = lerp(0.3, 1, ease.out(seg(rel, 0, IGNITE)));
  const off = 1 - ease.inOut(seg(rel, K.dim0, DIM));
  const charge = rel < LAUNCH ? ease.in(seg(rel, IGNITE, LAUNCH - IGNITE)) : 0;
  let flash = rel >= LAUNCH ? 1 - ease.out(seg(rel, LAUNCH, 0.14)) : 0;
  if (K.layer && rel >= FUSED && rel < RELEASE) flash = Math.max(flash, 0.35 + 0.25 * Math.sin(rel * 47));  // il nourrit l'orbe
  if (K.layer && rel >= RELEASE) flash = Math.max(flash, 1 - ease.out(seg(rel, RELEASE, 0.16)));
  const breath = 0.92 + 0.08 * Math.sin(rel * 22);
  return { sigil: on * off * breath, crystal: on * off * breath, charge, flash };
}

/* Le Mage : son sprite livre, seulement souleve de 5 px au depart des traits, comme un recul vers le haut. */
function heroPose(rel) {
  if (rel < LAUNCH) return { dy: 0 };
  const up = ease.out(seg(rel, LAUNCH, 0.05)), back = ease.inOut(seg(rel, LAUNCH + 0.05, 0.22));
  let dy = -5 * up * (1 - back);
  if (K.layer && rel >= RELEASE) {                   // la couche : le depart de l'orbe le souleve davantage, 8 px
    const up2 = ease.out(seg(rel, RELEASE, 0.05)), back2 = ease.inOut(seg(rel, RELEASE + 0.05, 0.28));
    dy += -8 * up2 * (1 - back2);
  }
  return { dy };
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
  if (K.layer || rel < LAUNCH || rel > IMPACT + 0.4) return;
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
  if (K.layer || rel < LAUNCH || rel >= IMPACT) return;
  const u = (rel - LAUNCH) / FLY, s = lerp(0.45, 1, ease.out(seg(rel, LAUNCH, 0.05)));
  for (let i = 0; i < 3; i++) drawDart(ctx, dartPos(i, u), dartAngle(i, u), s);
}

/* ---- L'impact : l'eclair violet, deux anneaux, les eclats en losange qui retombent, une gerbe d'etincelles. ---- */
const shardsOf = (n, seed) => {
  const r = rng(seed), out = [];
  for (let i = 0; i < n; i++) {
    out.push({ ang: rad(-180 + r() * 360), sp: 420 + r() * 380, life: 0.4 + r() * 0.22, len: 7 + r() * 6,
      spin: (r() - 0.5) * 30, col: ["255,255,255", PALE, LILAC, "150,73,219", DEEP][Math.floor(r() * 5)] });
  }
  return out;
};
const SHARDS = shardsOf(20, 61);
const SHARDS_BIG = shardsOf(34, 67).map((s) => ({ ...s, sp: s.sp * 1.3, len: s.len * 1.35, life: s.life * 1.15 }));
/* L'impact. La couche l'elargit : l'eclair et la lueur 1,5 fois plus grands, un troisieme anneau, 34 eclats plus gros
   et plus loin, plus d'etincelles. */
function drawImpact(ctx, rel) {
  const u = rel - K.impact;
  if (u < 0 || u > 0.8) return;
  const o = AIM, big = K.layer ? 1.5 : 1;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, o[0], o[1], big * lerp(30, 120, ease.out(cl(u / 0.1))), "246,236,255", 0.85 * (1 - ease.in(cl(u / 0.13))));
  glow(ctx, o[0], o[1], big * lerp(40, 130, ease.out(cl(u / 0.3))), VIOLET, 0.5 * (1 - ease.in(cl(u / 0.4))));
  const rings = [[0, 0.3, 120, "203,163,233", 7], [0.03, 0.22, 80, "255,255,255", 3]];
  if (K.layer) rings.splice(0, 2, [0, 0.34, 185, "203,163,233", 10], [0.03, 0.26, 120, "255,255,255", 4],
    [0.08, 0.44, 270, VIOLET, 3]);
  for (const [d0, dur, r1, col, w] of rings) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    ctx.strokeStyle = "rgba(" + col + "," + (1 - ease.in(v)) + ")";
    ctx.lineWidth = w * (1 - v) + 1;
    ctx.beginPath(); ctx.arc(o[0], o[1], lerp(12, r1, ease.outCubic(v)), 0, Math.PI * 2); ctx.stroke();
  }
  const r = rng(83);
  for (let i = 0; i < (K.layer ? 28 : 16); i++) {    // les etincelles : des traits vifs et courts
    const ang = r() * 2 * Math.PI, sp = (420 + r() * 420) * big, life = 0.12 + r() * 0.12;
    if (u > life) continue;
    const k = u / life, d = sp * u * (1 - 0.4 * k);
    const q = [o[0] + Math.cos(ang) * d, o[1] + Math.sin(ang) * d];
    ctx.strokeStyle = "rgba(" + (i % 3 ? PALE : "255,255,255") + "," + (1 - k) + ")";
    ctx.lineWidth = 2;
    ctx.beginPath(); ctx.moveTo(q[0] - Math.cos(ang) * 14, q[1] - Math.sin(ang) * 14); ctx.lineTo(q[0], q[1]); ctx.stroke();
  }
  ctx.restore();
  ctx.save();                                        // les eclats en losange, qui tournent et retombent
  for (const s of (K.layer ? SHARDS_BIG : SHARDS)) {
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

/* ---- La couche Surcharge. Les trois traits ne filent plus vers la cible : ils tournent en spirale jusqu'au point de
   fusion, devant le cristal, chacun sur son rayon et son sens, et s'y fondent. L'orbe qui nait tremble, pulse et
   crepite, relie au cristal par un arc ; il se contracte, puis part, plus lourd et plus vite, sur une courbe tendue,
   etire dans le sens du vol, une trainee epaisse derriere lui. ---- */
let FUSE = null, BOW = null;                        // le point de fusion et le point de controle du vol, a l'ecran (load)
const FLIGHT_BOW = 36;                              // la courbe du vol : presque droite, bombee de 36 px vers le haut
/* La spirale de la fusion : les trois traits suivent ensemble une courbe du cristal au point de fusion, chacun tournant
   autour d'elle, a 120 degres des autres, sur un rayon qui s'ouvre puis se referme sur le point : ils se tressent. */
const FUSERS = [{ phase: 0, radius: 30 }, { phase: 120, radius: 36 }, { phase: 240, radius: 42 }];
const FUSE_TURNS = 1.4, FUSE_LIFT = 10;
function fusePos(i, u) {
  const f = FUSERS[i], k = ease.out(u);
  const ctrl = [(CRYSTAL0[0] + FUSE[0]) / 2, Math.min(CRYSTAL0[1], FUSE[1]) - FUSE_LIFT];
  const c = quad(CRYSTAL0, ctrl, FUSE, k);
  const rho = f.radius * Math.sin(Math.PI * Math.min(1, u * 1.08)) ** 0.7, th = rad(f.phase) + FUSE_TURNS * 2 * Math.PI * k;
  return [c[0] + Math.cos(th) * rho, c[1] + Math.sin(th) * rho * 0.8];
}
function quad(p0, p1, p2, v) {
  const a = 1 - v;
  return [a * a * p0[0] + 2 * a * v * p1[0] + v * v * p2[0], a * a * p0[1] + 2 * a * v * p1[1] + v * v * p2[1]];
}
const flightV = (u) => 0.3 * u + 0.7 * u * u;        // il part lourd, puis accelere
const flightPos = (u) => quad(FUSE, BOW, AIM, flightV(cl(u)));
/* Un ruban qui s'amincit et palit derriere un point qui suit pos(u), de u - span a u. */
function ribbon(ctx, pos, u, span, wMax, a, core) {
  const N = 16;
  let prev = pos(Math.max(0, u - span));
  for (let k = 1; k <= N; k++) {
    const q = pos(Math.max(0, u - span + span * k / N)), w = k / N;
    ctx.strokeStyle = "rgba(" + VIOLET + "," + 0.55 * w * a + ")"; ctx.lineWidth = 1 + wMax * w;
    ctx.beginPath(); ctx.moveTo(prev[0], prev[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
    if (k > N * 0.45) {
      ctx.strokeStyle = "rgba(" + PALE + "," + 0.75 * w * a + ")"; ctx.lineWidth = core * w;
      ctx.beginPath(); ctx.moveTo(prev[0], prev[1]); ctx.lineTo(q[0], q[1]); ctx.stroke();
    }
    prev = q;
  }
}
/* Un arc electrique : une ligne brisee de a a b, redessinee 24 fois par seconde. */
function zap(ctx, a, b, seed, jag, width, alpha) {
  const r = rng(seed), n = Math.max(3, Math.round(Math.hypot(b[0] - a[0], b[1] - a[1]) / 16));
  const nx = -(b[1] - a[1]), ny = b[0] - a[0], l = Math.hypot(nx, ny) || 1;
  ctx.beginPath(); ctx.moveTo(a[0], a[1]);
  for (let k = 1; k < n; k++) {
    const v = k / n, off = (r() - 0.5) * 2 * jag * Math.sin(Math.PI * v);
    ctx.lineTo(Math.round(lerp(a[0], b[0], v) + nx / l * off), Math.round(lerp(a[1], b[1], v) + ny / l * off));
  }
  ctx.lineTo(b[0], b[1]);
  ctx.strokeStyle = "rgba(" + VIOLET + "," + 0.5 * alpha + ")"; ctx.lineWidth = width + 4; ctx.stroke();
  ctx.strokeStyle = "rgba(255,255,255," + alpha + ")"; ctx.lineWidth = width; ctx.stroke();
}
/* L'etat de l'orbe : sa place (avec le tremblement), son rayon (avec la pulsation et la contraction), l'etirement du vol. */
function orbState(rel) {
  if (rel < FUSED || rel >= IMPACT2) return null;
  const step = Math.floor(rel * 30);
  if (rel < RELEASE) {
    const jr = rng(700 + step), amp = lerp(1, 4, seg(rel, FUSED, WIND0 - FUSED));
    const p = [FUSE[0] + Math.round((jr() - 0.5) * 2 * amp), FUSE[1] + Math.round((jr() - 0.5) * 2 * amp)];
    let r = lerp(8, 21, ease.out(seg(rel, FUSED, 0.18))) * (1 + 0.13 * Math.sin(rel * 46) + 0.06 * Math.sin(rel * 97));
    const wind = ease.in(seg(rel, WIND0, RELEASE - WIND0));
    r *= lerp(1, 0.7, wind);
    return { p, r, ang: 0, stretch: 1, hot: 0.5 * wind };
  }
  const u = (rel - RELEASE) / FLIGHT, p = flightPos(u), q = flightPos(Math.min(1, u + 0.03));
  return { p, r: lerp(26, 22, u), ang: Math.atan2(q[1] - p[1], q[0] - p[0]), stretch: lerp(1.25, 1.6, u), hot: 0.3 };
}
function drawFusion(ctx, rel) {
  if (rel < LAUNCH || rel >= FUSED + 0.2) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.lineCap = "round";
  if (rel < FUSED) {                                 // la spirale : les trois traits et leurs rubans
    const u = (rel - LAUNCH) / FUSE_IN;
    for (let i = 0; i < 3; i++) ribbon(ctx, (v) => fusePos(i, v), u, 0.35, 5, 1, 1.5);
    ctx.restore();
    const s = lerp(0.45, 1, ease.out(seg(rel, LAUNCH, 0.05)));
    for (let i = 0; i < 3; i++) {
      const a = fusePos(i, Math.max(0, u - 0.03)), b = fusePos(i, Math.min(1, u + 0.03));
      drawDart(ctx, fusePos(i, u), Math.atan2(b[1] - a[1], b[0] - a[0]), s);
    }
    return;
  }
  const u = rel - FUSED;                             // la fusion : un eclair blanc, un anneau, trois eclats qui tournent
  glow(ctx, FUSE[0], FUSE[1], lerp(30, 70, ease.out(cl(u / 0.08))), "255,255,255", 0.9 * (1 - ease.in(cl(u / 0.12))));
  const v = cl(u / 0.16);
  ctx.strokeStyle = "rgba(" + PALE + "," + (1 - v) + ")"; ctx.lineWidth = 3 * (1 - v) + 1;
  ctx.beginPath(); ctx.arc(FUSE[0], FUSE[1], lerp(10, 64, ease.outCubic(v)), 0, Math.PI * 2); ctx.stroke();
  for (let i = 0; i < 3; i++) {
    const a = rad(120 * i) + u * 34, d = 30 * (1 - ease.in(cl(u / 0.2)));
    ctx.fillStyle = "rgba(" + PALE + "," + (1 - cl(u / 0.2)) + ")";
    ctx.fillRect(Math.round(FUSE[0] + Math.cos(a) * d) - 2, Math.round(FUSE[1] + Math.sin(a) * d) - 2, 4, 4);
  }
  ctx.restore();
}
/* L'arc qui relie le cristal a l'orbe, il le nourrit : dessine sous la barre de vie du Mage, qu'il ne cache pas. */
function drawLink(ctx, rel, pose) {
  const st = orbState(rel);
  if (!K.layer || !st || rel >= RELEASE) return;
  const c = at("crystal", pose), step = Math.floor(rel * 24);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.lineCap = "round"; ctx.lineJoin = "round";
  zap(ctx, c, st.p, 900 + step, 14, 2, 0.55 + 0.45 * rng(950 + step)());
  ctx.restore();
}
function drawOrb(ctx, rel) {
  const st = orbState(rel);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.lineCap = "round"; ctx.lineJoin = "round";
  if (rel >= RELEASE && rel < IMPACT2 + 0.16) {      // la trainee epaisse, qui s'efface juste apres l'impact
    const u = (rel - RELEASE) / FLIGHT, a = 1 - ease.in(seg(rel, IMPACT2, 0.16));
    ribbon(ctx, flightPos, Math.min(1, u), 0.5, 30, 1.4 * a, 8);
    const r = rng(311);                              // des etincelles lourdes, qui tombent
    for (let te = RELEASE + 0.004; te < Math.min(rel, IMPACT2); te += 0.005) {
      const age = rel - te, life = 0.25 + r() * 0.2, jx = (r() - 0.5) * 30, jy = (r() - 0.5) * 30;
      const vx = (r() - 0.5) * 60, ph = r() * 6, pale = r() < 0.5;
      if (age > life) continue;
      const o = flightPos((te - RELEASE) / FLIGHT), k = age / life;
      const x = Math.round(o[0] + jx + vx * age), y = Math.round(o[1] + jy + 700 * age * age);
      const tw = (1 - k) * (0.55 + 0.45 * Math.sin(age * 80 + ph));
      ctx.fillStyle = "rgba(" + (pale ? PALE : LILAC) + "," + tw + ")";
      ctx.fillRect(x - 1, y - 1, 3, 3);
    }
  }
  if (rel >= RELEASE && rel < RELEASE + 0.14) {      // le depart : un eclair blanc et un anneau au point de fusion
    const v = cl((rel - RELEASE) / 0.14);
    glow(ctx, FUSE[0], FUSE[1], lerp(40, 90, ease.out(v)), "255,255,255", 0.9 * (1 - ease.in(v)));
    ctx.strokeStyle = "rgba(255,255,255," + (1 - v) + ")"; ctx.lineWidth = 4 * (1 - v) + 1;
    ctx.beginPath(); ctx.arc(FUSE[0], FUSE[1], lerp(20, 80, ease.outCubic(v)), 0, Math.PI * 2); ctx.stroke();
  }
  if (!st) { ctx.restore(); return; }
  const { p, r } = st, step = Math.floor(rel * 24);
  glow(ctx, p[0], p[1], r * 4.2, VIOLET, 0.65);
  glow(ctx, p[0], p[1], r * 2.2, LILAC, 0.45 + st.hot);
  const cr = rng(400 + step);                        // les arcs qui crepitent autour de lui
  for (let k = 0; k < 4; k++) {
    const a = cr() * 2 * Math.PI, l = r + 16 + cr() * 30, a2 = a + (cr() - 0.5) * 0.8;
    zap(ctx, [p[0] + Math.cos(a) * r * 0.8, p[1] + Math.sin(a) * r * 0.8], [p[0] + Math.cos(a2) * l, p[1] + Math.sin(a2) * l],
      410 + step * 7 + k, 6, 1.5, 0.6 + 0.4 * cr());
  }
  ctx.globalCompositeOperation = "source-over";
  ctx.translate(p[0], p[1]);
  ctx.rotate(st.ang);
  ctx.scale(st.stretch, 1 / Math.sqrt(st.stretch));
  const body = ctx.createRadialGradient(0, 0, 0, 0, 0, r);   // un coeur blanc, du lilas, un bord violet
  body.addColorStop(0, "#fff");
  body.addColorStop(0.35 + 0.2 * st.hot, "rgb(" + PALE + ")");
  body.addColorStop(0.7, "rgb(" + LILAC + ")");
  body.addColorStop(1, "rgb(150,73,219)");
  ctx.beginPath(); ctx.arc(0, 0, r, 0, Math.PI * 2); ctx.fillStyle = body; ctx.fill();
  ctx.beginPath();                                   // son bord instable : un cercle bossele, redessine a chaque pas
  const br = rng(480 + step);
  for (let k = 0; k <= 18; k++) {
    const a = k / 18 * 2 * Math.PI, rr = r * (1.02 + (br() - 0.5) * 0.22);
    if (k === 0) ctx.moveTo(Math.cos(a) * rr, Math.sin(a) * rr); else ctx.lineTo(Math.cos(a) * rr, Math.sin(a) * rr);
  }
  ctx.closePath();
  ctx.strokeStyle = "rgba(" + PALE + ",0.9)"; ctx.lineWidth = 1.5; ctx.stroke();
  ctx.restore();
}
/* ---- L'impact de la couche, au sol et sur la cible : la marque brulee et l'onde (sous la cible), la terre soulevee
   et la decharge (devant elle). ---- */
function drawScorch(ctx, rel) {
  const u = rel - K.impact;
  if (!K.layer || u < 0 || u > 1.1) return;
  const f = E.feet, a = 1 - ease.in(seg(u, 0.35, 0.75)), g = 1 - ease.out(cl(u / 0.5));
  ctx.save();
  ctx.fillStyle = "rgba(34,12,52," + 0.5 * a + ")";
  ctx.beginPath(); ctx.ellipse(f[0], f[1], 78, 17, 0, 0, Math.PI * 2); ctx.fill();
  ctx.globalCompositeOperation = "lighter";
  ctx.strokeStyle = "rgba(" + VIOLET + "," + 0.7 * g + ")"; ctx.lineWidth = 3;
  ctx.beginPath(); ctx.ellipse(f[0], f[1], 78, 17, 0, 0, Math.PI * 2); ctx.stroke();
  for (const [d0, dur, rx, col, w] of [[0, 0.42, 250, LILAC, 6], [0.06, 0.4, 175, "255,255,255", 2]]) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    const x = lerp(40, rx, ease.outCubic(v));
    ctx.strokeStyle = "rgba(" + col + "," + (1 - ease.in(v)) + ")"; ctx.lineWidth = w * (1 - v) + 1;
    ctx.beginPath(); ctx.ellipse(f[0], f[1], x, x * 0.24, 0, 0, Math.PI * 2); ctx.stroke();
  }
  ctx.restore();
}
const DIRT = (() => {
  const r = rng(233), out = [];
  for (let i = 0; i < 16; i++) {
    out.push({ ang: rad(-165 + r() * 150), sp: 170 + r() * 230, life: 0.5 + r() * 0.25, sz: 3 + Math.floor(r() * 3),
      dx: (r() - 0.5) * 120, col: ["86,70,52", "112,94,66", "64,52,40", "58,29,88"][Math.floor(r() * 4)] });
  }
  return out;
})();
function drawDebris(ctx, rel) {
  const u = rel - K.impact;
  if (!K.layer || u < 0 || u > 0.8) return;
  const f = E.feet;
  ctx.save();
  for (const d of DIRT) {
    if (u > d.life) continue;
    const x = f[0] + d.dx + Math.cos(d.ang) * d.sp * u, y = f[1] - 4 + Math.sin(d.ang) * d.sp * u + 900 * u * u;
    if (y > f[1] + 6) continue;
    ctx.globalAlpha = 1 - ease.in(u / d.life);
    ctx.fillStyle = "rgb(" + d.col + ")";
    ctx.fillRect(Math.round(x), Math.round(y), d.sz, d.sz);
  }
  ctx.restore();
  if (u < 0.02 || u > 0.34) return;                  // la decharge : l'orbe instable crepite encore sur la cible
  const step = Math.floor(rel * 24), r = rng(600 + step);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.lineCap = "round"; ctx.lineJoin = "round";
  const a = 1 - ease.in(seg(u, 0.18, 0.16));
  for (let k = 0; k < 3; k++) {
    const th = r() * 2 * Math.PI, d = 40 + r() * 46;
    zap(ctx, E.center, [E.center[0] + Math.cos(th) * d, E.center[1] + Math.sin(th) * d * 1.2], 620 + step * 5 + k, 9, 1.5, a);
  }
  ctx.restore();
}
/* L'arret de l'impact : pendant STOP secondes, tout se fige au plus fort du choc ; puis tout reprend, en retard. */
const FZ = 0.035;
function effective(rel) {
  if (!K.stop || rel <= K.impact) return rel;
  if (rel < K.impact + K.stop) return K.impact + FZ;
  return rel - K.stop + FZ;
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
function drawFloat(ctx, c, u, text, color, seed, size) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501 + seed);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = 60 + r() * 40;
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(c[0] + dx * k, c[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold " + size + "px 'Segoe UI', system-ui, sans-serif";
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
  const u = (rel - K.impact) / K.shake.dur;
  if (u < 0 || u > 1) return [0, 0];
  const a = K.shake.amp * (1 - u) * (1 - u);
  return [Math.round(a * Math.sin(rel * 197)), Math.round(a * 0.7 * Math.cos(rel * 233))];
}

function render(ctx, key, t) {
  K = key === "propose" ? OVER : BASE;
  const real = t - ATTACK0, rel = effective(real);
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = "#000"; ctx.fillRect(0, 0, 1920, 1080);
  const sh = shake(real);                            // la secousse court pendant l'arret, en temps reel
  ctx.translate(sh[0], sh[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  if (rel >= 0) ctx.drawImage(IMG[K.recharge], 0, 0);   // jouee, elle part en recharge : « 2 », « 3 » avec Surcharge
  drawScorch(ctx, rel);
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    if (i === TARGET && rel >= -0.28 && rel < 0) ctx.drawImage(HALO.canvas, e.left - HALO.m, e.top - HALO.m);
    const u = rel - K.impact;
    const hotA = u >= 0 ? (K.layer ? 0.65 * (1 - ease.out(cl(u / 0.32))) : 0.4 * (1 - ease.out(cl(u / 0.22)))) : 0;
    drawBody(ctx, img, e, i === TARGET ? hitFx(u) : null, TARGET_HOT, hotA);
  });
  const pose = heroPose(rel);
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top + pose.dy);
  const L = levels(rel);
  drawLit(ctx, "sigil", L.sigil, pose, 0);
  drawLit(ctx, "crystal", L.crystal, pose, L.charge * 0.6 + L.flash);
  drawCharge(ctx, rel, L, pose);
  drawLink(ctx, rel, pose);
  ctx.drawImage(IMG.hero_hud, 0, 0);
  drawTrails(ctx, rel);
  drawDarts(ctx, rel);
  if (K.layer) { drawFusion(ctx, rel); drawOrb(ctx, rel); }
  drawImpact(ctx, rel);
  drawDebris(ctx, rel);
  ctx.drawImage(IMG.front, 0, 0);
  drawCardBack(ctx, (rel - K.card) / CARD_FLY);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, E.center, real, 50);
  const after = rel - K.impact - (K.stop ? FZ : 0);   // le « -13 » et les particules attendent la fin de l'arret
  drawParticles(ctx, E.center, after, 0);
  drawFloat(ctx, E.center, after, K.dmg, "#F87171", 0, K.font);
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
    FUSE = add(CRYSTAL0, FUSE_AT);
    const mid = [(FUSE[0] + AIM[0]) / 2, (FUSE[1] + AIM[1]) / 2], dx = AIM[0] - FUSE[0], dy = AIM[1] - FUSE[1];
    const l = Math.hypot(dx, dy), nrm = dx < 0 ? [-dy / l, dx / l] : [dy / l, -dx / l];  // la normale vers le haut
    BOW = [mid[0] + nrm[0] * FLIGHT_BOW, mid[1] + nrm[1] * FLIGHT_BOW];
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, ignite: IGNITE, launch: LAUNCH, fly: FLY, impact: IMPACT, dim0: DIM0,
  dim: DIM, card: CARD, cardFly: CARD_FLY, shake: SHAKE.dur, shakeAmp: SHAKE.amp,
  fuseIn: FUSE_IN, fused: FUSED, wind0: WIND0, release: RELEASE, flight: FLIGHT, impact2: IMPACT2, stop: STOP,
  dim02: OVER.dim0, card2: OVER.card, shake2: OVER.shake.dur, shakeAmp2: OVER.shake.amp, lag: STOP - FZ,
  fuseAt: FUSE_AT, flightBow: FLIGHT_BOW };
const masks = () => Object.fromEntries(Object.entries(LIT).map(([k, v]) => [k, { pixels: v.n,
  center: v.center.map((x) => Math.round(x * 10) / 10), box: MASKS[k].box, colors: MASKS[k].colors.length }]));
const geometry = () => ({ crystal: CRYSTAL0.map(Math.round), fuse: FUSE.map(Math.round), bow: BOW.map(Math.round), aim: AIM });
return { load, render, CYCLE, TIMES, TARGET: E, AIM, masks, geometry, flightPos, fusePos };
})();
