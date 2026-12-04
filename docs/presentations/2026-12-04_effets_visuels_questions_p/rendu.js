/* Le moteur des maquettes animees des effets visuels (2026-12-04) : il compose une image de la scene de combat a
   l'instant t, pour une maquette nommee "<question>-<cas>-<option>" (p1-reel-a, p2-pire-c...). La page des questions
   (index.html) et la page de montage de la video (video.html) le partagent. Les valeurs viennent du code du jeu, voir
   le pied de index.html. C'est une maquette, pas le jeu. */
window.VfxRendu = (() => {
const GEO = {"3":{"enemies":[{"sprite":"kobold","left":444,"top":302,"center":[557,441],"feet":[557,576],"silhouette":[219,270]},{"sprite":"gobelin","left":891,"top":346,"center":[960,440],"feet":[960,530],"silhouette":[130,180]},{"sprite":"rat","left":1315,"top":452,"center":[1363,516],"feet":[1363,576],"silhouette":[89,120]}],"hero":{"left":870,"top":606,"center":[960,775],"feet":[960,940]}},"5":{"enemies":[{"sprite":"araignee","left":196,"top":514,"center":[289,603.5],"feet":[289,689],"silhouette":[179,182]},{"sprite":"kobold","left":456,"top":299,"center":[569,438],"feet":[569,573],"silhouette":[219,270]},{"sprite":"gobelin","left":891,"top":346,"center":[960,440],"feet":[960,530],"silhouette":[130,180]},{"sprite":"corbeau","left":1253,"top":389,"center":[1351,483],"feet":[1351,573],"silhouette":[188,180]},{"sprite":"rat","left":1583,"top":565,"center":[1631,629],"feet":[1631,689],"silhouette":[89,120]}],"hero":{"left":870,"top":606,"center":[960,775],"feet":[960,940]}}};
const SC = {
  "p1-reel": { n: 3, target: 1, aoe: false, hits: [[1, 6, false]] },
  "p1-pire": { n: 5, target: null, aoe: true, hits: [[0, 9, false], [1, 9, false], [2, 14, true], [3, 9, false], [4, 9, false]] },
  "p2-reel": { n: 3, target: 1, aoe: false, hits: [[1, 6, false]] },
  "p2-pire": { n: 5, target: 0, aoe: false, hits: [[0, 6, false]] },
};
const VIEWS = { full: [0, 0, 1920, 1080, 1], crop: [580, 170, 760, 540, 1], zoom: [830, 350, 260, 180, 3] };
const CYCLE = 2.6, T0 = 0.35, START = [1150, 700], CAST = [960, 570];
const RED = [255, 82, 82], OUTLINE = [142, 27, 27], WHITE = [255, 255, 255];
const TONES = { hit: ["#FCA5A5", "#F87171", "#B91C1C"], crit: ["#FCD34D", "#F59E0B", "#B45309"] };

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const mix = (p, q, u) => [lerp(p[0], q[0], u), lerp(p[1], q[1], u)];
const norm = (v) => { const l = Math.hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
const ease = {
  out: (u) => 1 - (1 - u) * (1 - u),
  in: (u) => u * u,
  outCubic: (u) => 1 - (1 - u) ** 3,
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
const seg = (t, a, d) => cl((t - a) / d);

const IMG = {};
const NAMES = ["back_3", "back_5", "front", "hero_hud", "card", "sprites/kobold", "sprites/gobelin", "sprites/rat",
  "sprites/araignee", "sprites/corbeau", "sprites/paladin"];

/* Le geste : ou est la carte, de combien le heros a bouge, quand tombe la frappe. */
function plan(sc, g, actor) {
  const hc = g.hero.center;
  const enemies = g.enemies;
  if (actor === "a" && sc.aoe) {
    const sum = enemies.reduce((s, e) => [s[0] + e.center[0], s[1] + e.center[1]], [0, 0]);
    const p = [sum[0] / enemies.length, sum[1] / enemies.length];
    const d = norm([CAST[0] - p[0], CAST[1] - p[1]]);
    const back = [CAST[0] + d[0] * 40, CAST[1] + d[1] * 40];
    const ti = T0 + 0.55;
    return { ti, hero: () => [0, 0], card: (t) => {
      if (t < T0) return { x: START[0], y: START[1], s: 1, a: 1 };
      if (t < T0 + 0.25) { const q = mix(START, CAST, ease.out(seg(t, T0, 0.25))); return { x: q[0], y: q[1], s: 1, a: 1 }; }
      if (t < T0 + 0.35) { const q = mix(CAST, back, ease.out(seg(t, T0 + 0.25, 0.1))); return { x: q[0], y: q[1], s: 1, a: 1 }; }
      if (t < T0 + 0.5) { const q = mix(back, p, ease.in(seg(t, T0 + 0.35, 0.15))); return { x: q[0], y: q[1], s: 1, a: 1 }; }
      if (t < ti) return { x: p[0], y: p[1], s: 1 - seg(t, T0 + 0.5, 0.05), a: 1 };
      return null;
    } };
  }
  const p = enemies[sc.target].center;
  if (actor === "a") {
    const d = norm([START[0] - p[0], START[1] - p[1]]);
    const back = [START[0] + d[0] * 40, START[1] + d[1] * 40];
    const ti = T0 + 0.3;
    return { ti, hero: () => [0, 0], card: (t) => {
      if (t < T0) return { x: START[0], y: START[1], s: 1, a: 1 };
      if (t < T0 + 0.1) { const q = mix(START, back, ease.out(seg(t, T0, 0.1))); return { x: q[0], y: q[1], s: 1, a: 1 }; }
      if (t < T0 + 0.25) { const q = mix(back, p, ease.in(seg(t, T0 + 0.1, 0.15))); return { x: q[0], y: q[1], s: 1, a: 1 }; }
      if (t < ti) return { x: p[0], y: p[1], s: 1 - seg(t, T0 + 0.25, 0.05), a: 1 };
      return null;
    } };
  }
  const d = norm([p[0] - hc[0], p[1] - hc[1]]);
  const ti = T0 + 0.3;
  const [backAt, backDur, lungeDur] = actor === "b" ? [T0, 0.12, 0.18] : [T0 + 0.15, 0.05, 0.1];
  const hero = (t) => {
    let k = 0;
    if (t < backAt) k = 0;
    else if (t < backAt + backDur) k = -24 * ease.out(seg(t, backAt, backDur));
    else if (t < ti) k = lerp(-24, 120, ease.in(seg(t, backAt + backDur, lungeDur)));
    else if (t < ti + 0.06) k = 120;
    else k = lerp(120, 0, ease.bounceOut(seg(t, ti + 0.06, 0.3)));
    return [d[0] * k, d[1] * k];
  };
  const card = actor === "b"
    ? (t) => (t < T0 ? { x: START[0], y: START[1], s: 1, a: 1 }
      : t < T0 + 0.12 ? { x: START[0], y: START[1], s: 1 - 0.3 * seg(t, T0, 0.12), a: 1 - seg(t, T0, 0.12) } : null)
    : (t) => {
      if (t < T0) return { x: START[0], y: START[1], s: 1, a: 1 };
      if (t >= T0 + 0.15) return null;
      const u = seg(t, T0, 0.15);
      const q = mix(START, hc, ease.in(u));
      return { x: q[0], y: q[1], s: lerp(1, 0.25, u), a: u < 0.7 ? 1 : 1 - (u - 0.7) / 0.3 * 0.8 };
    };
  return { ti, hero, card };
}

/* La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. */
function hitFx(t, ti, crit, seed) {
  const u = t - ti;
  if (u < 0) return null;
  const r = rng(seed + 11);
  const amp = crit ? 28 : 18;
  let sx = 0, sy = 0;
  for (let i = 0; i < (crit ? 8 : 5); i++) { sx += (r() - 0.5) * amp; sy += (r() - 0.5) * amp; }
  const tri = u < 0.025 ? u / 0.025 : u < 0.05 ? (0.05 - u) / 0.025 : 0;
  const bump = crit ? 1.45 : 1.22;
  const scale = u < 0.08 ? lerp(1, bump, ease.out(u / 0.08)) : u < 0.43 ? lerp(bump, 1, ease.elasticOut((u - 0.08) / 0.35)) : 1;
  const top = crit ? 0.85 : 0.75, fade = crit ? 0.35 : 0.25;
  const a = u < 0.1 ? top * u / 0.1 : u < 0.1 + fade ? top * (1 - ease.in((u - 0.1) / fade)) : 0;
  return { dx: sx * tri, dy: sy * tri, scale, tint: crit ? "245,158,11" : "255,82,82", a };
}

const TINT = document.createElement("canvas");
const TX = TINT.getContext("2d");
function drawBody(ctx, img, e, fx, off) {
  const ox = off ? off[0] : 0, oy = off ? off[1] : 0;
  if (!fx) { ctx.drawImage(img, e.left + ox, e.top + oy); return; }
  const k = fx.scale;
  const x = e.feet[0] + (e.left - e.feet[0]) * k + fx.dx;
  const y = e.feet[1] + (e.top - e.feet[1]) * k + fx.dy;
  let src = img;
  if (fx.a > 0.01) {
    TINT.width = img.width; TINT.height = img.height;
    TX.drawImage(img, 0, 0);
    TX.globalCompositeOperation = "source-atop";
    TX.fillStyle = "rgba(" + fx.tint + "," + fx.a + ")";
    TX.fillRect(0, 0, img.width, img.height);
    TX.globalCompositeOperation = "source-over";
    src = TINT;
  }
  ctx.drawImage(src, x, y, img.width * k, img.height * k);
}

/* Le rendu net : la forme est tracee a la taille de la grille, seuillee, ramenee a trois couleurs, puis agrandie. */
const OFF = document.createElement("canvas");
const OX = OFF.getContext("2d", { willReadFrequently: true });
function pixelize(ctx, cell, box, draw, palette, alpha) {
  const bx = Math.floor(box[0] / cell) * cell, by = Math.floor(box[1] / cell) * cell;
  const w = Math.ceil((box[2] + box[0] - bx) / cell) + 1, h = Math.ceil((box[3] + box[1] - by) / cell) + 1;
  if (w < 1 || h < 1 || alpha <= 0) return;
  OFF.width = w; OFF.height = h;
  OX.setTransform(1 / cell, 0, 0, 1 / cell, -bx / cell, -by / cell);
  draw(OX);
  const img = OX.getImageData(0, 0, w, h), p = img.data;
  for (let i = 0; i < p.length; i += 4) {
    if (p[i + 3] < 128) { p[i + 3] = 0; continue; }
    let best = palette[0], bd = Infinity;
    for (const c of palette) {
      const dd = (p[i] - c[0]) ** 2 + (p[i + 1] - c[1]) ** 2 + (p[i + 2] - c[2]) ** 2;
      if (dd < bd) { bd = dd; best = c; }
    }
    p[i] = best[0]; p[i + 1] = best[1]; p[i + 2] = best[2]; p[i + 3] = 255;
  }
  OX.putImageData(img, 0, 0);
  ctx.save();
  ctx.imageSmoothingEnabled = false;
  ctx.globalAlpha = alpha;
  ctx.drawImage(OFF, 0, 0, w, h, bx, by, w * cell, h * cell);
  ctx.restore();
}

function line(ctx, x0, y0, x1, y1, color, width) {
  ctx.strokeStyle = color; ctx.lineWidth = width; ctx.lineCap = "round";
  ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
}

/* L'entaille : SlashEffect, 0,3 s, ancree au centre du corps, a 1,5 fois la silhouette. */
function drawSlash(ctx, e, u, style) {
  if (u < 0 || u >= 0.3) return;
  let sx, sy, op;
  if (u < 0.1) { sx = 1.2 * ease.out(u / 0.1); sy = 1; op = cl(u / 0.05); }
  else { const v = (u - 0.1) / 0.2; sx = lerp(1.2, 1.5, ease.in(v)); sy = lerp(1, 0, ease.in(v)); op = 1 - v; }
  if (sx <= 0 || sy <= 0) return;
  const w = e.silhouette[0] * 1.5, h = e.silhouette[1] * 1.5, c = e.center;
  if (style === "a") {
    ctx.save();
    ctx.translate(c[0], c[1]); ctx.scale(sx, sy);
    ctx.filter = "blur(8px)";
    line(ctx, -w / 2, -h / 2, w / 2, h / 2, "rgba(255,82,82," + (op * 100 / 255) + ")", 20);
    ctx.filter = "none";
    line(ctx, -w / 2, -h / 2, w / 2, h / 2, "rgba(255,82,82," + op + ")", 8);
    line(ctx, -0.4 * w, -0.4 * h, 0.4 * w, 0.4 * h, "rgba(255,255,255," + (op * 200 / 255) + ")", 2.4);
    ctx.restore();
    return;
  }
  const cell = style === "b" ? 1 : 3;
  const hw = w / 2 * sx + 14, hh = h / 2 * sy + 14;
  pixelize(ctx, cell, [c[0] - hw, c[1] - hh, hw * 2, hh * 2], (o) => {
    o.save();
    o.translate(c[0], c[1]); o.scale(sx, sy);
    line(o, -w / 2, -h / 2, w / 2, h / 2, "rgb(142,27,27)", 16);
    line(o, -w / 2, -h / 2, w / 2, h / 2, "rgb(255,82,82)", 8);
    line(o, -0.4 * w, -0.4 * h, 0.4 * w, 0.4 * h, "#fff", Math.max(2.4, cell));
    o.restore();
  }, [OUTLINE, RED, WHITE], op);
}

/* Les particules d'un coup recu : spawnDamageParticles, 0,6 s, 40 a 100 px du centre. */
function drawParticles(ctx, e, u, crit, style, seed) {
  if (u < 0 || u >= 0.6) return;
  const r = rng(seed + 101);
  const n = crit ? 35 : 15;
  const tones = crit ? TONES.crit : TONES.hit;
  const k = ease.outCubic(u / 0.6);
  const cell = style === "b" ? 1 : 3;
  const tone = u / 0.6 < 0.35 ? tones[0] : u / 0.6 < 0.75 ? tones[1] : tones[2];
  for (let i = 0; i < n; i++) {
    const ang = r() * 2 * Math.PI, dist = 40 + r() * 60, rad = 1.5 + r() * 2;
    const x = e.center[0] + Math.cos(ang) * dist * k, y = e.center[1] + Math.sin(ang) * dist * k;
    if (style === "a") {
      ctx.fillStyle = crit ? "rgba(245,158,11,.95)" : "rgba(248,113,113,.95)";
      ctx.beginPath(); ctx.arc(x, y, rad, 0, 2 * Math.PI); ctx.fill();
    } else {
      const size = Math.max(cell, Math.round(2 * rad / cell) * cell);
      ctx.fillStyle = tone;
      ctx.fillRect(Math.round((x - size / 2) / cell) * cell, Math.round((y - size / 2) / cell) * cell, size, size);
    }
  }
}

/* Le nombre flottant : FloatingText, 26 gras (36 en critique), derive vers le bas en 1 s, s'efface en 1,2 s. */
function drawFloat(ctx, e, u, dmg, crit, seed) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(seed + 501);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = 60 + r() * 40;
  const k = ease.outCubic(Math.min(u, 1));
  let s = crit ? (u < 0.35 ? lerp(0.1, 1.4, ease.out(u / 0.35)) : u < 0.5 ? lerp(1.4, 1, (u - 0.35) / 0.15) : 1)
    : lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  const text = crit ? "💥 CRIT -" + dmg : "-" + dmg;
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(e.center[0] + dx * k, e.center[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold " + (crit ? 36 : 26) + "px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText(text, 2, 2);
  ctx.strokeText(text, 0, 0);
  ctx.fillStyle = crit ? "#F59E0B" : "#F87171";
  ctx.fillText(text, 0, 0);
  ctx.restore();
}

function render(ctx, key, t) {
  const [q, cs, opt] = key.split("-");
  const sc = SC[q + "-" + cs], g = GEO[sc.n];
  const style = q === "p1" ? opt : "a", actor = q === "p1" ? "a" : opt;
  const pl = plan(sc, g, actor);
  ctx.drawImage(IMG["back_" + sc.n], 0, 0);
  const order = g.enemies.map((e, i) => i).sort((a, b) => g.enemies[a].feet[1] - g.enemies[b].feet[1]);
  for (const i of order) {
    const hit = sc.hits.find((h) => h[0] === i);
    drawBody(ctx, IMG["sprites/" + g.enemies[i].sprite], g.enemies[i], hit ? hitFx(t, pl.ti, hit[2], i) : null);
  }
  const ho = pl.hero(t);
  drawBody(ctx, IMG["sprites/paladin"], g.hero, null, ho);
  ctx.drawImage(IMG.hero_hud, ho[0], ho[1]);
  const slashed = sc.aoe ? g.enemies.map((e, i) => i) : [sc.target];
  for (const i of slashed) drawSlash(ctx, g.enemies[i], t - pl.ti, style);
  ctx.drawImage(IMG.front, 0, 0);
  const c = pl.card(t);
  if (c && c.s > 0) {
    const im = IMG.card;
    ctx.save(); ctx.globalAlpha = cl(c.a);
    ctx.drawImage(im, c.x - im.width * c.s / 2, c.y - im.height * c.s / 2, im.width * c.s, im.height * c.s);
    ctx.restore();
  }
  for (const h of sc.hits) drawParticles(ctx, g.enemies[h[0]], t - pl.ti, h[2], style, h[0]);
  for (const h of sc.hits) drawFloat(ctx, g.enemies[h[0]], t - pl.ti, h[1], h[2], h[0]);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  })));
}

return { load, render, VIEWS, CYCLE, T0 };
})();
