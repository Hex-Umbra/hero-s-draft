// L'animation des héros du menu, par le code seul : chaque pixel du sprite est décalé d'un nombre entier
// de cases, selon les cartes de poids de donnees.js. Aucune image n'est redessinée, rien n'est flouté.
{
  const IPS = 10;       // images par seconde : un rythme de pixel art, proche de celui des flammes (8)
  const MARGE = 12;     // la marge que preparer_animation.py ajoute autour du sprite
  const TAU = Math.PI * 2;

  // Chaque héros a son rythme : rien n'est synchronisé. souffle = durée d'un cycle (s) et montée (cases).
  const REGLAGES = {
    mage_assise:     { souffle: 3.8, montee: 2, large: 1, dec: 0.0, balance: 1.0, tb: 9.1,  tissu: 2.0, tt: 4.3, feu: [64, 30, 4] },
    paladin_adosse:  { souffle: 4.7, montee: 2, large: 1, dec: 1.7, balance: 1.0, tb: 11.3, tissu: 1.2, tt: 5.1, feu: [52, 27, 6] },
    berserker_assis: { souffle: 5.4, montee: 3, large: 2, dec: 3.1, balance: 1.0, tb: 12.7, tissu: 1.3, tt: 4.7, feu: [58, 26, 4] },
    mage_face:       { souffle: 3.8, montee: 2, large: 1, dec: 0.4, balance: 1.2, tb: 8.3,  tissu: 3.0, tt: 3.7, feu: [60, 34, 84] },
    paladin_face:    { souffle: 4.7, montee: 2, large: 1, dec: 2.0, balance: 1.0, tb: 10.7, tissu: 2.0, tt: 4.5, feu: [0, 0, 0] },
    berserker_face:  { souffle: 5.4, montee: 3, large: 2, dec: 3.6, balance: 1.2, tb: 9.7,  tissu: 1.2, tt: 4.1, feu: [0, 0, 0] }
  };
  const FORCES = { discret: .55, normal: 1, appuye: 1.6 };

  const doux = t => t * t * (3 - 2 * t);
  // Un souffle : inspirer, retenir à peine, expirer plus lentement, une courte pause.
  const souffle = p => p < .38 ? doux(p / .38) : p < .46 ? 1 : p < .88 ? 1 - doux((p - .46) / .42) : 0;

  // ----- Les petites actions : une suite de poses (dessinées par les scripts Python), jouée à 10 images par seconde.
  // Une ligne : [pose, nombre d'images, montée du torse en cases, élargissement, frisson].
  const ETERNUE = [
    ['a', 3, .7, 0], ['b', 2, .3, 0], ['c', 3, 1.2, .5], ['a', 2, .8, .3], ['d', 3, 1.8, 1], ['e', 2, 2.2, 1],   // a… a… aaa…
    ['jet', 1, -1, -1], ['jet2', 2, -2, -1], ['suit', 2, -1.5, 0], ['remonte', 2, -.5, 0], ['ferme', 3, 0, 0],    // …tchoum
    ['gauche', 1, 0, 0], ['droite', 1, 0, 0], ['gauche', 1, 0, 0], ['droite', 1, 0, 0], ['ferme', 2, 0, 0],      // il s'ébroue
    [null, 10, 0, 0, 1]                                                                                          // il frissonne
  ];
  const JET = 1.5;             // le souffle part 1,5 s après le début
  const DORT = [['p1', 7, -.3, 0], ['p2', 6, -.5, 0], ['p1', 4, -.2, 0], ['p2', 4, -.5, 0], ['p3', 5, -.8, 0], ['p4', 4, -1, 0], ['p5', 999, -1, 0]];
  const REVEIL = [['sursaut', 3, 1.5, 0], ['retour', 3, .8, 0], ['p1', 2, .2, 0]];
  const SOMME = 6.8;           // sans éternuement, le Paladin se réveille seul au bout de 6,8 s
  const PAGE = Array.from({ length: 9 }, (_, n) => [String(n), 1, 0, 0, 0, n < 1 || n > 7 ? 0 : -1]);

  const hasard = n => { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); };
  const demande = { page: null, eternue: null, dort: null };
  let instant = 0;

  // Les départs autour de l'instant t : celui qu'un bouton a demandé, puis ceux du hasard.
  const CYCLE = 38;
  const eternuement = k => k * CYCLE + 9 + 8 * hasard(k + 50);
  const departs = {
    page: t => { const k = Math.floor(t / 13); return [k * 13 + 2 + 6 * hasard(k)]; },
    eternue: t => [eternuement(Math.floor(t / CYCLE))],
    // Une fois sur deux, l'éternuement le surprend endormi ; l'autre fois, il s'assoupit et se réveille seul.
    // Le cycle d'avant compte aussi : un somme commencé à sa fin déborde sur le suivant.
    dort: t => [0, 1].map(n => Math.floor(t / CYCLE) - n).map(k => k % 2 ? eternuement(k) + 17 : eternuement(k) + JET - 5.6)
  };
  const tous = (quoi, t) => [demande[quoi], ...departs[quoi](t)].filter(d => d !== null);
  const lireSuite = (suite, age) => {
    let n = Math.floor(age * IPS + .001);
    if (n < 0) return null;
    for (const [pose, duree, monte, large, frisson = 0, tete = 0] of suite) {
      if (n < duree) return { pose, monte, large, frisson: frisson * (n % 2 ? -1 : 1), tete };
      n -= duree;
    }
    return null;
  };
  const ageJet = t => Math.min(...tous('eternue', t).map(d => t - d - JET).filter(a => a >= -.001), Infinity);
  // Les sommes du Paladin déjà commencés : leur début, et leur fin, avancée si un éternuement le réveille.
  const sommes = t => tous('dort', t).filter(d => t >= d).map(debut => {
    const jets = tous('eternue', t).map(e => e + JET + .1).filter(e => e > debut + .8 && e < debut + SOMME);
    return { debut, fin: Math.min(debut + SOMME, ...jets) };
  });
  const geste = (nom, t) => {
    if (!etat.gestes || etat.fige) return null;
    if (nom === 'mage_assise') return premier(tous('page', t).map(d => lireSuite(PAGE, t - d)));
    if (nom === 'berserker_assis') return premier(tous('eternue', t).map(d => lireSuite(ETERNUE, t - d)));
    if (nom === 'paladin_adosse') return premier(sommes(t).map(({ debut, fin }) =>
      t < fin - .001 ? lireSuite(DORT, t - debut) : lireSuite(REVEIL, t - fin)));
    return null;
  };
  const premier = l => l.find(x => x) ?? null;

  // La buée de l'éternuement : des bouffées qui partent de la bouche vers le feu, ralentissent et s'effacent.
  const buee = (d, px, age, montee) => {
    const { w, h } = d, dens = new Float32Array(w * h);
    for (let i = 0; i < 44; i++) {
      const r1 = hasard(i + 200), r2 = hasard(i + 300), r3 = hasard(i + 400), vie = .55 + 1.1 * r3;
      if (age > vie) continue;
      const a = Math.PI * (.5 + (r1 - .5) * .62), loin = (90 + 170 * r2) * (1 - Math.exp(-2.6 * age)) / 2.6;
      const x = MARGE + 122.5 + Math.cos(a) * loin, y = MARGE + 68 - montee + Math.sin(a) * loin - 14 * age * age;
      const r = 3 + 7 * age / vie + 2 * r3, force = 1 - age / vie;
      for (let v = Math.max(0, Math.floor(y - r)); v <= Math.min(h - 1, y + r); v++)
        for (let u = Math.max(0, Math.floor(x - r)); u <= Math.min(w - 1, x + r); u++) {
          const q = 1 - ((u - x) ** 2 + (v - y) ** 2) / (r * r);
          if (q > 0) dens[v * w + u] += q * force;
        }
    }
    const poser = (i, al, r, g, b) => {
      const c = px[i], a0 = (c >>> 24) / 255, a1 = al + a0 * (1 - al);
      const m = (n, s) => Math.round((n * al + (c >> s & 255) * a0 * (1 - al)) / a1);
      px[i] = (Math.round(a1 * 255) << 24 | m(b, 16) << 16 | m(g, 8) << 8 | m(r, 0)) >>> 0;
    };
    for (let i = 0; i < dens.length; i++) {
      const n = dens[i] > 1.5 ? .62 : dens[i] > .8 ? .46 : dens[i] > .35 ? .28 : dens[i] > .12 ? .13 : 0;
      if (n) poser(i, n, 214, 228, 240);
    }
    for (let i = 0; i < 14; i++) {  // quelques gouttes, plus rapides
      const a = Math.PI * (.5 + (hasard(i + 500) - .5) * .8), v = 150 + 170 * hasard(i + 600);
      const x = Math.round(MARGE + 122.5 + Math.cos(a) * v * age), y = Math.round(MARGE + 66 + Math.sin(a) * v * age + 90 * age * age);
      if (age < .5 && x >= 0 && x < w && y >= 0 && y < h) poser(y * w + x, .9, 236, 244, 250);
    }
  };

  const etat = { souffle: true, balance: true, tissu: true, feu: true, gestes: true, force: 'normal', fige: false };
  const acteurs = [];

  const ouvrir = url => new Promise((ok, non) => {
    const im = new Image();
    im.onload = () => ok(im);
    im.onerror = non;
    im.src = url;
  });
  const lire = async (url, w, h) => {
    const im = await ouvrir(url), c = document.createElement('canvas');
    c.width = w; c.height = h;
    const x = c.getContext('2d', { willReadFrequently: true });
    x.drawImage(im, 0, 0);
    return x.getImageData(0, 0, w, h).data;
  };

  const charges = {};
  const charger = nom => charges[nom] ??= (async () => {
    const d = window.HEROS[nom];
    const [img, m1, m2] = await Promise.all([d.img, d.m1, d.m2].map(u => lire(u, d.w, d.h)));
    const src = new Uint32Array(img.buffer);
    const poses = {}, g = d.gestes;
    for (const [cle, url] of Object.entries(g?.images ?? {})) {
      const im = await ouvrir(url), p = new Uint32Array((await lire(url, im.width, im.height)).buffer), copie = src.slice();
      for (let y = 0; y < im.height; y++) copie.set(p.subarray(y * im.width, (y + 1) * im.width), (g.y + y) * d.w + g.x);
      poses[cle] = copie;
    }
    return { w: d.w, h: d.h, src, oct: img, m1, m2, poses };
  })();

  // Calcule l'image du sprite `nom` à l'instant t, dans `out` (ImageData).
  const peindre = (nom, d, t, out) => {
    const R = REGLAGES[nom], f = etat.fige ? 0 : FORCES[etat.force];
    const { w, h, m1, m2 } = d;
    const g = geste(nom, t), src = g?.pose ? d.poses[g.pose] : d.src;
    const ts = t + R.dec + .35 * Math.sin(t * .41 + R.dec); // un souffle n'est jamais tout à fait régulier
    const s = etat.souffle ? souffle(((ts / R.souffle) % 1 + 1) % 1) * f : 0;
    const monte = R.montee * s + (g?.monte ?? 0), large = R.large * s + (g?.large ?? 0), frisson = g?.frisson ?? 0;
    const suit = etat.balance ? g?.tete ?? 0 : 0;
    const bal = suit || (etat.balance ? R.balance * f * (.7 * Math.sin(TAU * t / R.tb + R.dec) + .5 * Math.sin(TAU * t / (R.tb * .61) + 2 * R.dec)) : 0);
    const vent = etat.tissu ? R.tissu * f * (.7 + .3 * Math.sin(t * .53 + R.dec)) : 0;
    const phase = TAU * t / R.tt;
    const flamme = etat.tissu ? 2.4 * f : 0;
    const eclat = etat.feu && !etat.fige ? Math.round((.5 * Math.sin(t * 7.3) + .35 * Math.sin(t * 11.9 + 1) + .3 * Math.sin(t * 2.1)) * 3) / 3 : 0;
    const [fr, fg, fb] = R.feu;
    const px = new Uint32Array(out.data.buffer), o = out.data;
    for (let y = 0, i = 0; y < h; y++) {
      const onde = vent * Math.sin(phase - y * .055);
      const lang = flamme * Math.sin(t * 9 + y * .3);
      for (let x = 0; x < w; x++, i++) {
        const k = i * 4;
        const dy = Math.round(monte * m1[k] / 255);
        const dx = Math.round(large * (m1[k + 1] - 128) / 127) + Math.round(bal * m1[k + 2] / 255)
          + Math.round(frisson * m1[k] / 255) + Math.round(onde * m2[k] / 255) + Math.round(lang * m2[k + 2] / 255);
        const sx = x - dx, sy = y + dy;
        if (sx < 0 || sx >= w || sy < 0 || sy >= h) { px[i] = 0; continue; }
        const j = sy * w + sx;
        px[i] = src[j];
        const l = m2[j * 4 + 1];
        if (eclat && l && o[k + 3]) {
          const e = eclat * Math.round(l / 51) / 5;
          // Plus fort, le feu ajoute sa couleur ; plus faible, il assombrit sans changer la teinte.
          if (e > 0) { o[k] += fr * e; o[k + 1] += fg * e; o[k + 2] += fb * e; }
          else { const q = 1 + .22 * e; o[k] *= q; o[k + 1] *= q; o[k + 2] *= q; }
        }
      }
    }
    if (nom === 'berserker_assis' && etat.gestes && !etat.fige) {
      const age = ageJet(t);
      if (age < 1.7) buee(d, px, age, monte);
    }
  };

  let dernier = -1, pause = null, dernierJet = -9;
  const dessiner = t => {
    const vus = new Map();
    instant = t;
    window.VIE.decor?.(t);
    if (pause === null && etat.gestes && !etat.fige) {
      const jet = t - ageJet(t);
      if (t - jet < .35 && Math.abs(jet - dernierJet) > .5) { dernierJet = jet; window.VIE.auSouffle?.(); }
    }
    for (const a of acteurs) {
      if (!a.d || (pause === null && !a.c.offsetParent)) continue;
      let im = vus.get(a.nom);
      if (!im) { im = new ImageData(a.d.w, a.d.h); peindre(a.nom, a.d, t, im); vus.set(a.nom, im); }
      a.x.putImageData(im, 0, 0);
    }
  };
  const boucle = ms => {
    const n = Math.floor(ms / 1000 * IPS);
    if (pause === null && n !== dernier) { dernier = n; dessiner(n / IPS); }
    requestAnimationFrame(boucle);
  };

  window.VIE = {
    MARGE, etat, REGLAGES, peindre, charger,
    // Branche un <canvas data-heros="…"> sur l'animation.
    async brancher(c) {
      const nom = c.dataset.heros, { w, h } = window.HEROS[nom];
      c.width = w; c.height = h;
      const a = { nom, c, x: c.getContext('2d'), d: null };
      acteurs.push(a);
      a.d = await charger(nom);
      if (pause !== null) dessiner(pause); else dernier = -1;
    },
    regler(cle, v) { etat[cle] = v; dernier = -1; if (pause !== null) dessiner(pause); },
    decor: null,      // appelé à chaque image, pour ce qui vit derrière les héros
    ageJet: t => etat.gestes ? ageJet(t) : Infinity,
    somme: t => etat.gestes ? sommes(t).find(s => t < s.fin + .5) ?? null : null,
    auSouffle: null,  // appelé quand l'éternuement part (la page y rabat les flammes)
    // Joue une action tout de suite : 'page', 'eternue', 'dort', ou 'duo' (l'éternuement réveille le Paladin).
    jouer(quoi) {
      if (quoi === 'duo') { demande.dort = instant + .1; demande.eternue = instant + 4.2; }
      else demande[quoi] = instant + .1;
    },
    // Arrête le temps sur l'instant t (contrôle image par image) ; null le relance.
    arreter(t) { pause = t; dernier = -1; if (t !== null) dessiner(t); }
  };
  requestAnimationFrame(boucle);
}
