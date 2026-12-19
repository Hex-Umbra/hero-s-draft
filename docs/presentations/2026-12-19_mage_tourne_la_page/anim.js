// L'animation des héros du menu, par le code seul : chaque pixel du sprite est décalé d'un nombre entier
// de cases, selon les cartes de poids de donnees.js. Aucune image n'est redessinée, rien n'est flouté.
{
  const IPS = 10;       // images par seconde : un rythme de pixel art, proche de celui des flammes (8)
  const MARGE = 6;      // la marge que preparer_animation.py ajoute autour du sprite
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

  // La page : neuf images de 0,1 s (page_mage.py), toutes les 7 à 19 secondes, jamais à intervalle fixe.
  const ATTENTE = 13;
  let demande = null, instant = 0;
  const hasard = n => { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); };
  const imagePage = (t, nb) => {
    if (!etat.page || etat.fige) return -1;
    const k = Math.floor(t / ATTENTE);
    for (const debut of [demande, k * ATTENTE + 2 + 6 * hasard(k)]) {
      if (debut === null) continue;
      const n = Math.floor((t - debut) * IPS + .001);
      if (n >= 0 && n < nb) return n;
    }
    return -1;
  };

  const etat = { souffle: true, balance: true, tissu: true, feu: true, page: true, force: 'normal', fige: false };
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
    const poses = [];
    for (const url of d.page?.images ?? []) {
      const im = await ouvrir(url), p = new Uint32Array((await lire(url, im.width, im.height)).buffer), copie = src.slice();
      for (let y = 0; y < im.height; y++) copie.set(p.subarray(y * im.width, (y + 1) * im.width), (d.page.y + y) * d.w + d.page.x);
      poses.push(copie);
    }
    return { w: d.w, h: d.h, src, oct: img, m1, m2, poses };
  })();

  // Calcule l'image du sprite `nom` à l'instant t, dans `out` (ImageData).
  const peindre = (nom, d, t, out) => {
    const R = REGLAGES[nom], f = etat.fige ? 0 : FORCES[etat.force];
    const { w, h, m1, m2 } = d;
    const pose = imagePage(t, d.poses.length);
    const src = pose < 0 ? d.src : d.poses[pose];
    const ts = t + R.dec + .35 * Math.sin(t * .41 + R.dec); // un souffle n'est jamais tout à fait régulier
    const s = etat.souffle ? souffle(((ts / R.souffle) % 1 + 1) % 1) * f : 0;
    const monte = R.montee * s, large = R.large * s;
    // Quand la page tourne, la tête suit d'un pixel vers le livre.
    const suit = pose < 1 || !etat.balance ? 0 : pose < 8 ? -1 : 0;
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
          + Math.round(onde * m2[k] / 255) + Math.round(lang * m2[k + 2] / 255);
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
  };

  let dernier = -1, pause = null;
  const dessiner = t => {
    const vus = new Map();
    instant = t;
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
    // Tourne la page tout de suite.
    tourner() { demande = instant + .1; },
    // Arrête le temps sur l'instant t (contrôle image par image) ; null le relance.
    arreter(t) { pause = t; dernier = -1; if (t !== null) dessiner(t); }
  };
  requestAnimationFrame(boucle);
}
