/* Le moteur de la maquette de Mise a nu (2026-12-09) : une majeure du Projectile magique, montree comme une couche
   posee sur l'animation validee des traits arcaniques (../2026-12-09_mage_projectile_traits/). Tout est comme la base
   jusqu'a l'impact des trois traits ; puis le sceau du dos du Mage, sa forme lue dans son sprite, quitte la cible et
   tombe a ses pieds, et s'y marque d'un coup sec : eclair, onde au sol, eclats de terre et de lumiere, une petite
   secousse ; c'est la que la Vulnerabilite tombe (🎯 2 dans la ligne de statuts). Un cercle de runes rouge-violet
   s'ouvre autour : douze runes au motif du sceau, deux tours de Vulnerabilite. Il reste tant que dure le statut, et
   pulse a chaque tic : au debut du tour du Kobold, la moitie des runes s'eteint (un tour de moins) ; au tic suivant,
   le statut s'en va et le cercle se referme sur le sceau, qui monte en grains. Le rouge-violet le distingue du cercle
   violet de Glyphe de garde, sous le Mage : c'est une alteration, posee sur l'ennemi.
   Scenes : "base" (les traits valides), "propose" (avec Mise a nu), "tour" (le tic : 2 tours -> 1), "expire" (le tic
   suivant : le statut s'en va). Le Mage et les ennemis gardent leurs sprites livres. La page (index.html) et la table
   de montage (video.html) le partagent. Une maquette. */
window.MiseANuRendu = (() => {
/* status : le centre de l'icone de Vulnerabilite dans la ligne de statuts du Kobold, sous sa barre de vie, a droite
   de son esquive (comme la Faiblesse de Sentence) ; ground : le centre du cercle au sol, sous ses pieds. */
const ENEMIES = [
  { sprite: "kobold", left: 444, top: 302, center: [557, 441], feet: [557, 576], status: [603, 267], ground: [557, 574] },
  { sprite: "gobelin", left: 891, top: 346, center: [960, 440], feet: [960, 530] },
  { sprite: "rat", left: 1315, top: 452, center: [1363, 516], feet: [1363, 576] },
];
const TARGET = 0;                                   // le Kobold, a gauche
const HERO = { left: 876, top: 606 };               // le sprite livre, 168 x 346, les pieds en (960, 940)
const BUTTON = [770, 820];                          // le medaillon du Projectile magique, a gauche du Mage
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
/* La couche Mise a nu. */
const RISE = 0.1;                    // l'eclat de l'impact retombe : le sceau nait sur la cible, debout, et s'eclaire
const FALL_AT = IMPACT + 0.3, FALL = 0.12;  // puis il tombe a ses pieds en se couchant, de plus en plus vite
const STAMP = FALL_AT + FALL;        // 0,94 s : il se marque au sol d'un coup sec ; la Vulnerabilite tombe
const OPEN = 0.35, SETTLE = 0.9;     // le cercle de runes s'ouvre en 0,35 s ; son eclat retombe en 0,9 s
const STAMP_SHAKE = { amp: 4, dur: 0.12 };
const TICK = 1.0;                    // scene "tour" : le debut du tour du Kobold, la Vulnerabilite perd un tour
const EXPIRE = 1.0, CLOSE = 0.6;     // scene "expire" : le tic suivant, elle s'en va ; le cercle se referme en 0,6 s
const CYCLE = 4.0;
const CYCLES = { propose: 4.0, base: 3.2, tour: 2.8, expire: 2.8 };

const VIOLET = "170,90,255", LILAC = "214,180,255", PALE = "238,224,255", DEEP = "122,31,207";
const MARK = "236,72,176", MARK_HOT = "255,200,236", MARK_DEEP = "120,24,92";   // le rouge-violet de la marque
const DEBUFF = "#FF5252";            // toneColor d'une alteration (status_readout.dart)
const DIRT = ["86,66,44", "112,90,62", "64,72,48", "138,132,118", "96,104,72", "58,46,32"];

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
const NAMES = ["back_3", "front", "hero_hud", "medaillon_recharge", "medaillon_recharge_1", "sprites/kobold",
  "sprites/gobelin", "sprites/rat", "sprites/mage"];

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

/* ---- La marque de Mise a nu. Le sceau : les pixels du sceau lus dans le sprite du Mage (le masque "sigil"), recadres
   et teints en rouge-violet ; couche au sol, il est etire de 3 en largeur et garde sa hauteur (des pixels de 3 x 1,
   sans lissage), le cercle du sceau au centre, sa pointe vers nous. ---- */
const EMB = { box: [44, 88, 86, 150], origin: [21.5, 24], sx: 3, sy: 1 };
let EMB_BODY = null, EMB_WHITE = null, EMB_HALO = null;
const EM = 14;
function buildEmblem() {
  const [x0, y0, x1, y1] = EMB.box, w = x1 - x0 + 1, h = y1 - y0 + 1;
  const crop = document.createElement("canvas");
  crop.width = w; crop.height = h;
  crop.getContext("2d").drawImage(LIT.sigil.hot, x0, y0, w, h, 0, 0, w, h);
  EMB_BODY = tintedCopy(crop, MARK, 0.42);
  EMB_WHITE = tintedCopy(crop, "255,245,252", 0.75);
  EMB_HALO = document.createElement("canvas");
  EMB_HALO.width = w + 2 * EM; EMB_HALO.height = h + 2 * EM;
  const x = EMB_HALO.getContext("2d");
  x.filter = "blur(2px)";
  x.drawImage(tintedCopy(crop, MARK), EM, EM);
  x.filter = "none";
}
/* Le sceau en un point, a une echelle (sx, sy) : son halo ajoute a la lumiere, son corps peint, un voile blanc. */
function drawEmblem(ctx, p, sx, sy, a, white) {
  if (a <= 0.01) return;
  ctx.save();
  ctx.translate(Math.round(p[0] - EMB.origin[0] * sx), Math.round(p[1] - EMB.origin[1] * sy));
  ctx.scale(sx, sy);
  ctx.imageSmoothingEnabled = !(Number.isInteger(sx) && Number.isInteger(sy));
  ctx.globalCompositeOperation = "lighter";
  ctx.globalAlpha = Math.min(1, 0.5 * a + 0.4 * white);
  ctx.drawImage(EMB_HALO, -EM, -EM);
  ctx.globalCompositeOperation = "source-over";
  ctx.globalAlpha = Math.min(1, a);
  ctx.drawImage(EMB_BODY, 0, 0);
  if (white > 0.01) { ctx.globalAlpha = Math.min(1, white); ctx.drawImage(EMB_WHITE, 0, 0); }
  ctx.restore();
}

/* Le cercle de runes : la primitive de Consecration (runeCircle), ses reglages pour le Mage. Deux traits, douze runes
   entre eux, dessinees au motif du sceau : le cercle barre, le losange de sa pointe, le cercle a cornes. Une rune
   par demi-tour de Vulnerabilite : les douze pour deux tours, six pour le dernier. */
const RX = 112, RY = 0.32;
const SPIN = -2 * Math.PI / 30;                       // un tour en 30 s, a l'envers des aiguilles
const RUNES = [
  [".###.", "#.#.#", "#####", "#.#.#", ".###."],
  ["..#..", ".#.#.", "#.#.#", ".#.#.", "..#.."],
  ["#...#", ".###.", "#.#.#", ".###.", "..#.."],
  ["..#..", ".###.", "##.##", ".###.", "..#.."],
];
const N_RUNES = 12;
/* L'etat de la marque a l'instant. open = temps depuis le coup au sol ; turns = la part des runes allumees avant le
   tic de la scene (1 : deux tours, 0,5 : le dernier) ; tick = temps depuis le tic (ou null), ou les six dernieres
   runes s'eteignent ; close = temps depuis l'expiration (ou null). */
function markState(open, turns, tick, close) {
  if (open < 0) return null;
  const size = ease.outCubic(cl(open / OPEN));
  let lit = Math.min(cl(open / OPEN), turns);
  let flare = 1 - ease.inOut(seg(open, 0.12, SETTLE));
  let level = 1, shrink = 1, emblem = 1;
  if (tick !== null && tick >= 0) flare = Math.max(flare, 0.85 * Math.sin(Math.PI * cl(tick / 0.5)));
  if (close !== null && close >= 0) {
    const u = cl(close / CLOSE);
    flare = Math.max(flare, 0.6 * Math.sin(Math.PI * cl(close / 0.25)));
    lit = Math.min(lit, turns * (1 - cl(u * 1.6)));
    shrink = 1 - ease.in(u);
    level = 1 - ease.in(u);
    emblem = 1 - ease.in(cl(u * 1.3));
    if (u >= 1) return null;
  }
  return { size: size * shrink, flare, lit, level, emblem, open, tick };
}
function runeAt(ctx, glyph, x, y, color, a) {
  ctx.fillStyle = "rgba(" + color + "," + a + ")";
  for (let r = 0; r < glyph.length; r++) {
    for (let c = 0; c < glyph[r].length; c++) {
      if (glyph[r][c] === "#") ctx.fillRect(Math.round(x + (c - 2) * 3 - 1), Math.round(y + (r - 2) * 2 - 1), 3, 2);
    }
  }
}
function drawMark(ctx, st, time, g) {
  if (!st) return;
  const rx = lerp(26, RX, st.size), ry = rx * RY;
  const breath = 0.5 + 0.5 * Math.sin(time * 2 * Math.PI / 1.9);
  const rest = (0.6 + 0.12 * breath) * st.level;
  const a = Math.min(1, rest + 0.45 * st.flare);
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(g[0], g[1]); ctx.scale(1, RY * 1.15);
  glow(ctx, 0, 0, rx * 1.2, MARK, (0.2 + 0.06 * breath) * st.level + 0.35 * st.flare);
  ctx.restore();
  ctx.globalCompositeOperation = "source-over";
  ctx.lineWidth = 2;
  ctx.strokeStyle = "rgba(" + MARK + "," + 0.9 * a + ")";
  ctx.beginPath(); ctx.ellipse(g[0], g[1], rx, ry, 0, 0, Math.PI * 2); ctx.stroke();
  ctx.strokeStyle = "rgba(" + MARK_HOT + "," + 0.5 * a + ")";
  ctx.beginPath(); ctx.ellipse(g[0], g[1], rx * 0.78, ry * 0.78, 0, 0, Math.PI * 2); ctx.stroke();
  const turn = time * SPIN;
  for (let i = 0; i < N_RUNES; i++) {
    const th = i / N_RUNES * 2 * Math.PI + turn;
    const x = g[0] + Math.cos(th) * rx * 0.89, y = g[1] + Math.sin(th) * ry * 0.89;
    const back = Math.sin(th) < 0 ? 0.6 : 1;
    const spent = st.tick !== null && st.tick >= runeOut(i) && i >= N_RUNES / 2;
    if (i / N_RUNES < st.lit && !spent) {
      const born = cl((st.lit - i / N_RUNES) * N_RUNES);
      runeAt(ctx, RUNES[i % RUNES.length], x, y, born < 1 || st.flare > 0.5 ? MARK_HOT : MARK,
        Math.min(1, a * back + 0.5 * st.flare));
    } else if (st.open >= OPEN) {
      runeAt(ctx, RUNES[i % RUNES.length], x, y, MARK_DEEP, 0.6 * st.level * back);   // une rune eteinte : un tour use
    }
  }
  ctx.restore();
  const es = st.size >= 1 ? 1 : lerp(0.5, 1, st.size);
  drawEmblem(ctx, g, EMB.sx * es, EMB.sy * es,
    (0.7 + 0.15 * breath) * st.emblem + 0.3 * st.flare, 0.6 * st.flare * st.flare);
}
/* Quelques grains qui montent du cercle, tant qu'il tient : rouge-violet. */
function drawMotes(ctx, st, time, g) {
  if (!st || st.flare > 0.6) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  for (let k = 0; k < 5; k++) {
    const r = rng(300 + k), period = 1.5 + r() * 0.9, ph = r();
    const cyc = time / period + ph, n = Math.floor(cyc), u = cyc - n;
    const r2 = rng(700 + k * 31 + n);
    const th = r2() * 2 * Math.PI + time * SPIN;
    const x = g[0] + Math.cos(th) * RX * st.size * 0.89, y0 = g[1] + Math.sin(th) * RX * RY * st.size * 0.89;
    ctx.fillStyle = "rgba(" + (k % 2 ? MARK : MARK_HOT) + "," + Math.sin(Math.PI * u) * 0.8 * st.level + ")";
    ctx.fillRect(Math.round(x + Math.sin(u * 6 + k) * 2), Math.round(y0 - u * 30), 2, 2);
  }
  ctx.restore();
}

/* La chute : quand l'eclat de l'impact retombe, le sceau nait sur la cible, debout comme sur le dos du Mage, monte un
   peu en s'eclairant, puis tombe a ses pieds en se couchant, de plus en plus vite. */
function drawFall(ctx, rel) {
  const b = rel - (FALL_AT - RISE), u = (rel - FALL_AT) / FALL;
  if (b < 0 || u >= 1) return;
  const born = ease.out(cl(b / RISE)), k = ease.in(cl(u));
  const top = [AIM[0], AIM[1] - 14 * born];
  const p = [lerp(top[0], E.ground[0], k), lerp(top[1], E.ground[1], k)];
  const sx = k > 0 ? lerp(2, EMB.sx, k) : 2, sy = k > 0 ? lerp(2, EMB.sy, k) : 2;   // debout : 2 x 2, net
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  glow(ctx, p[0], p[1], 64, MARK, 0.35 * born);
  ctx.restore();
  drawEmblem(ctx, p, sx, sy, born, 0.35 * born * (1 - k) + 0.3 * k);
}

/* Le coup au sol, quand le sceau s'y marque : un eclair aplati, une onde, deux anneaux, des eclats de terre et de
   lumiere qui sautent et retombent, un peu de poussiere. */
const STAMP_BITS = (() => {
  const r = rng(907), out = [];
  for (let i = 0; i < 34; i++) {
    const light = i % 3 === 0;
    out.push({ ang: rad(-180 + r() * 180), sp: 160 + r() * 260, up: 260 + r() * 300, life: 0.4 + r() * 0.26,
      size: light ? 3 : 3 + Math.floor(r() * 3), col: light ? (r() < 0.5 ? MARK_HOT : MARK) : DIRT[Math.floor(r() * DIRT.length)],
      light, dx: (r() - 0.5) * 2 * RX * 0.7 });
  }
  return out;
})();
function drawStamp(ctx, u, g) {
  if (u < 0 || u > 0.7) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  ctx.save();
  ctx.translate(g[0], g[1]); ctx.scale(1, 0.38);
  glow(ctx, 0, 0, lerp(50, 190, ease.out(cl(u / 0.12))), "255,236,248", 0.9 * (1 - ease.in(cl(u / 0.16))));
  glow(ctx, 0, 0, lerp(70, 200, ease.out(cl(u / 0.3))), MARK, 0.55 * (1 - ease.in(cl(u / 0.4))));
  ctx.restore();
  for (const [d0, dur, r1, col, w] of [[0, 0.34, 1.7, MARK, 5], [0.03, 0.24, 1.25, "255,255,255", 3]]) {
    const v = seg(u, d0, dur);
    if (v <= 0 || v >= 1) continue;
    const rx = lerp(RX * 0.45, RX * r1, ease.outCubic(v));
    ctx.strokeStyle = "rgba(" + col + "," + (1 - ease.in(v)) + ")";
    ctx.lineWidth = w * (1 - v) + 1;
    ctx.beginPath(); ctx.ellipse(g[0], g[1], rx, rx * RY, 0, 0, Math.PI * 2); ctx.stroke();
  }
  ctx.restore();
  ctx.save();
  for (const b of STAMP_BITS) {
    if (u > b.life) continue;
    const k = u / b.life;
    const x = g[0] + b.dx + Math.cos(b.ang) * b.sp * 0.35 * u;
    const y = g[1] - b.up * u + 900 * u * u;
    if (y > g[1] + 20) continue;
    ctx.globalCompositeOperation = b.light ? "lighter" : "source-over";
    ctx.fillStyle = "rgba(" + b.col + "," + (1 - ease.in(k)) + ")";
    ctx.fillRect(Math.round(x), Math.round(y), b.size, b.size);
  }
  ctx.globalCompositeOperation = "source-over";
  for (let i = 0; i < 6; i++) {                       // la poussiere, basse, qui s'etale et s'efface
    const v = cl(u / 0.6), side = i < 3 ? -1 : 1, j = i % 3;
    const x = g[0] + side * lerp(40 + j * 22, 110 + j * 40, ease.out(v)), y = g[1] + 6 - j * 6 - 10 * v;
    const g2 = ctx.createRadialGradient(x, y, 0, x, y, 26 + 20 * v);
    g2.addColorStop(0, "rgba(150,140,120," + 0.35 * (1 - v) + ")");
    g2.addColorStop(1, "rgba(150,140,120,0)");
    ctx.fillStyle = g2;
    ctx.fillRect(x - 50, y - 50, 100, 100);
  }
  ctx.restore();
}
/* Au tic : une onde qui part du cercle ; chaque rune qui s'eteint lache une etincelle. */
function drawTickFx(ctx, u, st, time, g) {
  if (u < 0 || u > 0.8 || !st) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const v = cl(u / 0.5);
  if (v < 1) {
    const rx = lerp(RX * 0.9, RX * 1.5, ease.outCubic(v));
    ctx.strokeStyle = "rgba(" + MARK + "," + 0.7 * (1 - ease.in(v)) + ")";
    ctx.lineWidth = 3;
    ctx.beginPath(); ctx.ellipse(g[0], g[1], rx, rx * RY, 0, 0, Math.PI * 2); ctx.stroke();
  }
  const turn = time * SPIN;
  for (let i = N_RUNES / 2; i < N_RUNES; i++) {
    const w = u - runeOut(i);
    if (w < 0 || w > 0.3) continue;
    const th = i / N_RUNES * 2 * Math.PI + turn;
    const x = g[0] + Math.cos(th) * RX * 0.89, y = g[1] + Math.sin(th) * RX * RY * 0.89;
    glow(ctx, x, y - 10 * w / 0.3, 16, MARK_HOT, 0.8 * (1 - w / 0.3));
  }
  ctx.restore();
}
const runeOut = (i) => 0.08 + (i - N_RUNES / 2) * 0.035;  // au tic, les six dernieres runes s'eteignent une a une
/* A l'expiration : le sceau blanchit, se referme, et ses grains montent et s'eteignent. */
function drawClose(ctx, u, g) {
  if (u < 0 || u > CLOSE + 0.6) return;
  ctx.save();
  ctx.globalCompositeOperation = "lighter";
  const r = rng(77);
  for (let i = 0; i < 18; i++) {
    const t0 = 0.1 + r() * 0.35, life = 0.5 + r() * 0.3, w = u - t0;
    const dx = (r() - 0.5) * RX * 1.4, dy = (r() - 0.5) * RX * RY * 1.4, rise = 50 + r() * 60;
    if (w < 0 || w > life) continue;
    const k = w / life;
    ctx.fillStyle = "rgba(" + (i % 2 ? MARK : MARK_HOT) + "," + (1 - k) * 0.9 + ")";
    ctx.fillRect(Math.round(g[0] + dx * (1 - 0.4 * k)), Math.round(g[1] + dy - rise * ease.out(k)), 2, 2);
  }
  const s = u - CLOSE * 0.75;
  if (s >= 0 && s < 0.35) {
    ctx.save();
    ctx.translate(g[0], g[1]); ctx.scale(1, 0.4);
    glow(ctx, 0, 0, lerp(16, 50, ease.out(s / 0.35)), MARK_HOT, 0.6 * (1 - ease.in(s / 0.35)));
    ctx.restore();
  }
  ctx.restore();
}

/* L'icone de Vulnerabilite dans la ligne de statuts : l'emoji 🎯 (statusEmoji), sa valeur dessous, rouge d'alteration.
   Elle apparait avec un rebond, bat au tic, disparait en retrecissant. in = depuis son apparition ; pulse = depuis le
   tic (ou null) ; out = depuis l'expiration (ou null). */
function drawVulnerable(ctx, e, tin, pulse, out) {
  if (tin < 0) return;
  const k = out === null || out < 0 ? 1 : 1 - ease.in(cl(out / 0.22));
  if (k <= 0.01) return;
  let s = lerp(0.1, 1, ease.bounceOut(cl(tin / 0.2))) * k;
  if (pulse !== null && pulse >= 0 && pulse < 0.4) s *= 1 + 0.3 * Math.sin(Math.PI * pulse / 0.4);
  ctx.save();
  ctx.translate(e.status[0], e.status[1]);
  if (tin < 0.3) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    glow(ctx, 0, 0, 34, MARK, 0.6 * (1 - tin / 0.3));
    ctx.restore();
  }
  ctx.scale(s, s);
  ctx.globalAlpha = cl(tin / 0.06) * k;
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.font = "24px 'Segoe UI Emoji', 'Noto Color Emoji', sans-serif";
  ctx.fillText("🎯", 0, -2);
  ctx.font = "bold 16px 'Segoe UI', system-ui, sans-serif";
  ctx.lineWidth = 4; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText("2", 0, 17);
  ctx.fillStyle = DEBUFF;
  ctx.fillText("2", 0, 17);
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
/* La secousse de l'ecran : celle de l'impact des traits, et, avec Mise a nu, une plus courte au coup du sceau. */
function shakeOf(rel, at, sp) {
  const u = (rel - at) / sp.dur;
  if (u < 0 || u > 1) return [0, 0];
  const a = sp.amp * (1 - u) * (1 - u);
  return [a * Math.sin(rel * 197), a * 0.7 * Math.cos(rel * 233)];
}
function shake(rel, layer) {
  const a = shakeOf(rel, IMPACT, SHAKE), b = layer ? shakeOf(rel, STAMP, STAMP_SHAKE) : [0, 0];
  return [Math.round(a[0] + b[0]), Math.round(a[1] + b[1])];
}

/* "base" et "propose" : la signature jouee. Avec Mise a nu, le sceau tombe, se marque, et le cercle s'ouvre. */
function renderPlay(ctx, key, t) {
  const rel = t - ATTACK0, layer = key === "propose";
  const open = rel - STAMP, g = E.ground;
  const sh = shake(rel, layer);
  ctx.translate(sh[0], sh[1]);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  if (rel >= 0) ctx.drawImage(IMG.medaillon_recharge, 0, 0);   // jouee, elle part en recharge : « 2 »
  const st = layer ? markState(open, 1, null, null) : null;
  drawMark(ctx, st, rel, g);
  ENEMIES.forEach((e, i) => {
    const img = IMG["sprites/" + e.sprite];
    if (i === TARGET && rel >= -0.28 && rel < 0) ctx.drawImage(HALO.canvas, e.left - HALO.m, e.top - HALO.m);
    const hotA = rel >= IMPACT ? 0.4 * (1 - ease.out(cl((rel - IMPACT) / 0.22))) : 0;
    drawBody(ctx, img, e, i === TARGET ? hitFx(rel - IMPACT) : null, TARGET_HOT, hotA);
  });
  if (layer) { drawMotes(ctx, st, rel, g); drawStamp(ctx, open, g); }
  const pose = heroPose(rel);
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top + pose.dy);
  const L = levels(rel);
  const born = rel - (FALL_AT - RISE);               // le sceau du dos bat quand son double nait sur la cible
  const mark = layer && born >= 0 ? cl(born / 0.04) * (1 - ease.out(seg(born, 0.04, 0.35))) : 0;
  drawLit(ctx, "sigil", Math.max(L.sigil, 0.9 * mark), pose, 0.35 * mark);
  drawLit(ctx, "crystal", L.crystal, pose, L.charge * 0.6 + L.flash);
  drawCharge(ctx, rel, L, pose);
  ctx.drawImage(IMG.hero_hud, 0, 0);
  drawTrails(ctx, rel);
  drawDarts(ctx, rel);
  drawImpact(ctx, rel);
  if (layer) drawFall(ctx, rel);
  ctx.drawImage(IMG.front, 0, 0);
  if (layer) drawVulnerable(ctx, E, open, null, null);
  drawCardBack(ctx, (rel - CARD) / CARD_FLY);
  drawTap(ctx, BUTTON, t - PRESS, 40);
  drawTap(ctx, E.center, rel, 50);
  drawParticles(ctx, E.center, rel - IMPACT, 0);
  drawFloat(ctx, E.center, rel - IMPACT, "-5", "#F87171", 0);
}

/* "tour" et "expire" : plus tard, tout est pose. "tour" : au debut du tour du Kobold, TICK, la Vulnerabilite perd un
   tour, le cercle bat et six runes s'eteignent. "expire" : le tic suivant, EXPIRE, elle s'en va ; le cercle se referme.
   Le medaillon du Projectile est encore a « 2 » au premier tic (les recharges tombent au debut du tour du joueur), a
   « 1 » au second. */
function renderLater(ctx, key, t) {
  const fin = key === "expire", g = E.ground;
  const tick = fin ? null : t - TICK, close = fin ? t - EXPIRE : null;
  const time = 6 + t + (fin ? 4 : 0);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  ctx.drawImage(fin ? IMG.medaillon_recharge_1 : IMG.medaillon_recharge, 0, 0);
  const st = markState(5, fin ? 0.5 : 1, tick, close);
  drawMark(ctx, st, time, g);
  ENEMIES.forEach((e) => ctx.drawImage(IMG["sprites/" + e.sprite], e.left, e.top));
  drawMotes(ctx, st, time, g);
  if (!fin) drawTickFx(ctx, tick, st, time, g);
  else drawClose(ctx, close, g);
  ctx.drawImage(IMG["sprites/mage"], HERO.left, HERO.top);
  ctx.drawImage(IMG.hero_hud, 0, 0);
  ctx.drawImage(IMG.front, 0, 0);
  drawVulnerable(ctx, E, 5, tick, close);
}

function render(ctx, key, t) {
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = "#000"; ctx.fillRect(0, 0, 1920, 1080);
  if (key === "tour" || key === "expire") renderLater(ctx, key, t); else renderPlay(ctx, key, t);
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
    buildEmblem();
  });
}

const TIMES = { attack: ATTACK0, press: PRESS, ignite: IGNITE, launch: LAUNCH, fly: FLY, impact: IMPACT, dim0: DIM0,
  dim: DIM, card: CARD, cardFly: CARD_FLY, shake: SHAKE.dur, shakeAmp: SHAKE.amp, fall: FALL, stamp: STAMP, open: OPEN,
  settle: SETTLE, stampShake: STAMP_SHAKE.dur, stampShakeAmp: STAMP_SHAKE.amp, tick: TICK, expire: EXPIRE, close: CLOSE, rise: RISE, fallAt: FALL_AT,
  runeOut: [runeOut(N_RUNES / 2), runeOut(N_RUNES - 1)] };
const masks = () => Object.fromEntries(Object.entries(LIT).map(([k, v]) => [k, { pixels: v.n,
  center: v.center.map((x) => Math.round(x * 10) / 10), box: MASKS[k].box, colors: MASKS[k].colors.length }]));
return { load, render, CYCLE, CYCLES, TIMES, TARGET: E, AIM, masks };
})();
