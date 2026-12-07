/* Le moteur de la maquette du crachat du Slime (2026-12-07) : le Slime joue sa planche d'attaque (l'hybride de l'essai
   du 07/12, art_src/docs/exemples/essai_animation_slime.md) ; a l'image ou la boule se detache, le moteur prend le
   relais et lance une goutte de gelee, dessinee pixel par pixel, qui vole en cloche jusqu'au heros et s'y ecrase.
   Il compose une image de la scene de combat a l'instant t, pour une scene nommee : "propose" (le crachat propose) ou
   "actuel" (la frappe d'un ennemi aujourd'hui). La page (index.html) et la table de montage de la video (video.html)
   le partagent. Les valeurs du jeu sont citees dans le pied de index.html ; le reste est propose. Une maquette. */
window.CrachatRendu = (() => {
/* Le Slime a la place du Kobold (place 0 de l'arc) : ses pieds y tombent sur la ligne de sol du decor. Ses images font
   148 x 172, le sol a 12 px du bas, la creature centree sur x = 74 ; le sprite livre fait 128 x 122, centre sur 64. */
const FEET = [557, 576];
const FRAME = { w: 148, h: 172, cx: 74, ground: 160 };
const LIVE = { w: 128, h: 122, cx: 64, ground: 110 };
const NEIGHBOURS = [
  { sprite: "gobelin", left: 891, top: 346 },
  { sprite: "rat", left: 1315, top: 452 },
];
const HERO = { left: 876, top: 606, center: [960, 775], feet: [960, 940] };
const SLIME_CENTER = [FEET[0], FEET[1] - 53];

/* L'attaque proposee, en secondes depuis son depart : les images de la planche et leur duree (poses.json de l'essai),
   puis la goutte. La pose de repos (f0) est l'image d'attente, avant et apres. */
const SHEET = [["f1_tasse", 0.24], ["f2_bosse", 0.09], ["f3_etire", 0.11], ["f4_lache", 0.09], ["f5_rebond", 0.13]];
/* La goutte part pendant la fin de l'image de la boule, pas apres : elle la chevauche OVERLAP s, puis la planche passe a
   l'image lachee, ou la boule du sprite disparait. Le depart vise cette image, pour que la boule devienne la goutte
   d'un seul geste (0,41 s, retenu par le proprietaire le 07/12). */
const OVERLAP = 0.03;
const RELEASE = SHEET.slice(0, 3).reduce((s, f) => s + f[1], 0) - OVERLAP;  // 0,41 s, dans f3_etire (0,33 -> 0,44)
const SHEET_END = SHEET.reduce((s, f) => s + f[1], 0);             // 0,66 s
const IMPACT = 0.90;                                                // la goutte touche le heros
/* La goutte part du centre de la boule de f3_etire (x 74,5, y 13,5 dans l'image) et vise la poitrine du heros, sur
   une courbe de Bezier : elle monte d'abord, lancee vers le haut, puis retombe. */
const BALL = [74.5, 13.5], BALL_R = 11;
const FROM = [FEET[0] - FRAME.cx + BALL[0], FEET[1] - FRAME.ground + BALL[1]];
const TO = [952, 730];
const CTRL = [720, 150];
const ATTACK0 = 0.6;  // l'attaque part a 0,6 s dans la boucle
const CYCLE = 2.8;

/* Aujourd'hui : dashAnimation (combat_entity.dart) : 50 px vers le bas en 0,1 s, retour en 0,15 s ; le tour ennemi
   attend combatDelayEnemyDashMs, 200 ms, puis resout l'intention : le heros encaisse. */
const DASH = 50, IMPACT_NOW = 0.20;

/* La gelee : les teintes de la boule, lues dans f3_etire (de la plus claire a la plus sombre), le trait. */
const GOO = ["#bee1a6", "#81b695", "#5e907c", "#427e70"], INK_GOO = "#0b292b";

const cl = (x) => Math.max(0, Math.min(1, x));
const lerp = (a, b, u) => a + (b - a) * u;
const seg = (t, a, d) => cl((t - a) / d);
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

const IMG = {};
const NAMES = ["back_3", "front", "hero_hud", "sprites/mage", "sprites/gobelin", "sprites/rat", "sprites/slime",
  ...["f0_repos", ...SHEET.map((f) => f[0])].map((n) => "sprites/slime_attaque/" + n)];

/* ---- La planche : quelle image a l'instant rel (depuis le depart de l'attaque). ---- */
function frameAt(rel) {
  if (rel < 0) return "f0_repos";
  let s = 0;
  for (const [name, d] of SHEET) { s += d; if (rel < s) return name; }
  return "f0_repos";
}

/* ---- La goutte : sa place et sa vitesse sur la courbe ; le temps s'y accelere un peu en retombant. ---- */
function flightU(rel) {
  const s = seg(rel, RELEASE, IMPACT - RELEASE);
  return 0.75 * s + 0.25 * s * s;
}
function bez(u) {
  const a = 1 - u;
  return [a * a * FROM[0] + 2 * a * u * CTRL[0] + u * u * TO[0], a * a * FROM[1] + 2 * a * u * CTRL[1] + u * u * TO[1]];
}
function velocity(rel) {
  const h = 0.004, p = bez(flightU(rel - h)), q = bez(flightU(rel + h));
  return [(q[0] - p[0]) / (2 * h), (q[1] - p[1]) / (2 * h)];
}

/* La goutte dessinee au pixel d'art : une ellipse etiree dans le sens de sa vitesse (jusqu'a 1,45 fois sa longueur,
   0,8 fois sa largeur), eclairee d'en haut a gauche comme le sprite, cernee du trait du sprite. */
function drawBlob(ctx, c, r, v) {
  const speed = Math.hypot(v[0], v[1]), k = cl(speed / 1400);
  drawGoo(ctx, c, r * (1 + 0.45 * k), r * (1 - 0.2 * k), Math.atan2(v[1], v[0]), r);
}

/* Une ellipse de gelee au pixel d'art : demi-axes a (dans le sens ang) et b, eclairee d'en haut a gauche. */
function drawGoo(ctx, c, a, b, ang, r) {
  const ca = Math.cos(ang), sa = Math.sin(ang);
  const R = Math.ceil(a) + 1, cx = Math.round(c[0]), cy = Math.round(c[1]);
  for (let dy = -R; dy <= R; dy++) {
    for (let dx = -R; dx <= R; dx++) {
      const px = dx + 0.5 - (c[0] - cx), py = dy + 0.5 - (c[1] - cy);
      const u = px * ca + py * sa, w = -px * sa + py * ca;
      const d = Math.hypot(u / a, w / b);
      if (d > 1) continue;
      let col;
      if (d > 1 - 1.4 / b) col = INK_GOO;
      else {
        const l = -(px * 0.6 + py * 0.8) / r;
        col = l > 0.42 && d < 0.75 ? GOO[0] : l > 0.05 ? GOO[1] : l > -0.35 ? GOO[2] : GOO[3];
      }
      ctx.fillStyle = col;
      ctx.fillRect(cx + dx, cy + dy, 1, 1);
    }
  }
}

/* Les gouttelettes semees en vol : une toutes les 0,03 s, qui tombent sous la gravite et palissent. */
function drawTrail(ctx, rel) {
  const r = rng(17);
  for (let b = RELEASE + 0.02; b < IMPACT; b += 0.03) {
    const life = 0.3 + r() * 0.15, vx = (r() - 0.5) * 50, vy = -20 - r() * 40, big = r() < 0.3, age = rel - b;
    if (age < 0 || age > life) continue;
    const o = bez(flightU(b)), a = 1 - age / life;
    ctx.globalAlpha = a;
    ctx.fillStyle = a > 0.5 ? GOO[1] : GOO[2];
    const s = big ? 3 : 2;
    ctx.fillRect(Math.round(o[0] + vx * age), Math.round(o[1] + vy * age + 700 * age * age), s, s);
  }
  ctx.globalAlpha = 1;
}

/* L'ecrasement sur le heros : une lueur verte, 18 gouttelettes projetees qui retombent, et la goutte devenue flaque :
   elle s'ecrase (large et plate), glisse un peu sur lui, laisse pendre trois gouttes, puis s'efface. */
function drawSplat(ctx, u) {
  if (u < 0 || u > 0.9) return;
  const o = TO;
  const glow = 1 - cl(u / 0.2);
  if (glow > 0) {
    ctx.save();
    ctx.globalCompositeOperation = "lighter";
    const g = ctx.createRadialGradient(o[0], o[1], 0, o[0], o[1], 70);
    g.addColorStop(0, "rgba(190,225,166," + 0.55 * glow + ")");
    g.addColorStop(1, "rgba(129,182,149,0)");
    ctx.fillStyle = g;
    ctx.fillRect(o[0] - 70, o[1] - 70, 140, 140);
    ctx.restore();
  }
  const r = rng(29);
  for (let i = 0; i < 18; i++) {
    const ang = -Math.PI * (0.1 + 0.8 * r()), sp = 120 + r() * 220, life = 0.45 + r() * 0.3, big = r() < 0.35;
    if (u > life) continue;  // chaque gouttelette tire ses nombres avant ce test : les suivantes ne bougent pas
    const x = o[0] + Math.cos(ang) * sp * u, y = o[1] + Math.sin(ang) * sp * u + 900 * u * u;
    const s = big ? 4 : 3;
    ctx.globalAlpha = 1 - u / life;
    ctx.fillStyle = INK_GOO;
    ctx.fillRect(Math.round(x) - 1, Math.round(y) - 1, s + 2, s + 2);
    ctx.fillStyle = i % 3 ? GOO[1] : GOO[0];
    ctx.fillRect(Math.round(x), Math.round(y), s, s);
  }
  ctx.globalAlpha = 1;
  const fade = u < 0.55 ? 1 : 1 - (u - 0.55) / 0.35;
  const slide = 16 * ease.out(cl(u / 0.9));
  const squash = u < 0.08 ? ease.out(u / 0.08) : 1;
  const pa = lerp(BALL_R, 17, squash), pb = lerp(BALL_R, 7, squash);
  const pc = [o[0], o[1] + slide];
  ctx.globalAlpha = fade;
  for (const [dx, len0, w] of [[-9, 10, 3], [1, 16, 4], [10, 7, 3]]) {  // les gouttes qui pendent sous la flaque
    const len = len0 * ease.out(cl((u - 0.06) / 0.6));
    if (len < 1) continue;
    const x = Math.round(pc[0] + dx), top = Math.round(pc[1] + pb - 3);
    ctx.fillStyle = INK_GOO;
    ctx.fillRect(x - 1, top, w + 2, Math.round(len));
    ctx.fillStyle = GOO[2];
    ctx.fillRect(x, top, w, Math.round(len));
    drawGoo(ctx, [x + w / 2, top + len], w / 2 + 1.5, w / 2 + 1.5, 0, w);
  }
  drawGoo(ctx, pc, pa, pb, 0, BALL_R);
  ctx.globalAlpha = 1;
}

/* ---- La reaction d'un coup recu : shakeAndFlashAnimation de combat_entity.dart. ---- */
function hitFx(t, ti, seed) {
  const u = t - ti;
  if (u < 0) return null;
  const r = rng(seed + 11);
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
function drawHero(ctx, fx) {
  const img = IMG["sprites/mage"];
  if (!fx) { ctx.drawImage(img, HERO.left, HERO.top); return; }
  const k = fx.scale;
  const x = HERO.feet[0] + (HERO.left - HERO.feet[0]) * k + fx.dx;
  const y = HERO.feet[1] + (HERO.top - HERO.feet[1]) * k + fx.dy;
  ctx.drawImage(fx.a > 0.01 ? tinted(img, "255,82,82", fx.a) : img, x, y, img.width * k, img.height * k);
}

/* Le nombre flottant (floating_text.dart). */
function drawFloat(ctx, c, u, dmg) {
  if (u < 0 || u >= 1.2) return;
  const r = rng(501);
  const rot = (r() - 0.5) * 0.3, dx = (r() - 0.5) * 80, dy = -(60 + r() * 40);
  const k = ease.outCubic(Math.min(u, 1)), s = lerp(0.1, 1, ease.bounceOut(cl(u / 0.15)));
  ctx.save();
  ctx.globalAlpha = 1 - ease.in(u / 1.2);
  ctx.translate(c[0] + dx * k, c[1] + dy * k);
  ctx.rotate(rot * ease.out(cl(u / 0.15)));
  ctx.scale(s, s);
  ctx.font = "bold 26px 'Segoe UI', system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  ctx.lineWidth = 5; ctx.strokeStyle = "#000"; ctx.lineJoin = "round";
  ctx.strokeText("-" + dmg, 2, 2);
  ctx.strokeText("-" + dmg, 0, 0);
  ctx.fillStyle = "#F87171";
  ctx.fillText("-" + dmg, 0, 0);
  ctx.restore();
}

function render(ctx, key, t) {
  const rel = t - ATTACK0;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(IMG.back_3, 0, 0);
  for (const n of NEIGHBOURS) ctx.drawImage(IMG["sprites/" + n.sprite], n.left, n.top);
  if (key === "propose") {
    const f = IMG["sprites/slime_attaque/" + frameAt(rel)];
    ctx.drawImage(f, FEET[0] - FRAME.cx, FEET[1] - FRAME.ground);
  } else {
    const down = rel < 0 ? 0 : rel < 0.1 ? DASH * ease.out(rel / 0.1) : rel < 0.25 ? DASH * (1 - ease.bounceOut((rel - 0.1) / 0.15)) : 0;
    ctx.drawImage(IMG["sprites/slime"], FEET[0] - LIVE.cx, FEET[1] - LIVE.ground + down);
  }
  const hit = key === "propose" ? IMPACT : IMPACT_NOW;
  drawHero(ctx, hitFx(rel, hit, 3));
  ctx.drawImage(IMG.hero_hud, 0, 0);
  if (key === "propose") {
    drawTrail(ctx, rel);
    if (rel >= RELEASE && rel < IMPACT) drawBlob(ctx, bez(flightU(rel)), BALL_R, velocity(rel));
    drawSplat(ctx, rel - IMPACT);
  }
  ctx.drawImage(IMG.front, 0, 0);
  drawFloat(ctx, HERO.center, rel - hit, 4);
}

function load() {
  return Promise.all(NAMES.map((n) => new Promise((res) => {
    const im = new Image();
    im.onload = res; im.onerror = res;
    im.src = n + ".png";
    IMG[n] = im;
  })));
}

const TIMES = {
  attack: ATTACK0, release: RELEASE, overlap: OVERLAP, sheetEnd: SHEET_END, impact: IMPACT, impactNow: IMPACT_NOW,
  frames: SHEET.map(([n, d], i) => [n, SHEET.slice(0, i).reduce((s, f) => s + f[1], 0), d]),
};
return { load, render, frameAt, CYCLE, TIMES, SLIME_CENTER, FROM, TO };
})();
