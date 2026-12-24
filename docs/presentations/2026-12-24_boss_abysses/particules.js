// Les particules du Reflet, dessinees image par image sur la grille du portrait : les grains qui sortent du tourbillon,
// et le lisere violet qui pulse par vagues. CONTOURS vient d'encre.py : les pixels autour de chaque silhouette.
// Le lisere : un ton vif contre le corps, un ton sombre au dehors. « heros » prend la couleur de la classe.
const COULEURS = {
  violet: ['Violet', ['#a15cff', '#6231bd'], 'retenu : la mer, en plus vif'],
  or: ['Or', ['#ffc23d', '#b06a1a'], 'l’œil et les stèles du décor'],
  turquoise: ['Turquoise', ['#3fe6d2', '#1c8792'], 'l’opposé du violet de la mer : il tranche le plus'],
  rose: ['Rose', ['#ff6abb', '#a3377f'], 'la galaxie du ciel'],
  rouge: ['Rouge', ['#f53a3a', '#941a2a'], 'le danger'],
  heros: ['Couleur du héros', null, 'or pour le Paladin, violet pour la Mage, rouge pour le Berserker'],
  noir: ['Noir', ['#040408', '#040408'], 'l’essai précédent'],
};
const DU_HEROS = { paladin: 'or', mage: 'violet', berserker: 'rouge' };
const LISERE = 'violet';  // retenu
{
  const NOIR = '#040408', M = MARGE_CONTOUR, bords = {}, etats = new WeakMap();
  const contour = h => bords[h] ??= (() => {
    const { l, h: haut, points } = CONTOURS[h], s = atob(points), p = [];
    for (let i = 0; i < s.length; i += 3) {
      const v = s.charCodeAt(i) << 16 | s.charCodeAt(i + 1) << 8 | s.charCodeAt(i + 2), n = v & 0x1ffff;
      p.push([n % l, Math.floor(n / l), v >> 17, Math.random()]);
    }
    return { l, haut, p };
  })();
  // Le lisere : un trait d'un a cinq pixels, effrite au bord ; la vague monte des deux cotes du corps, une toutes les 3,7 secondes.
  const lisere = (g, h, t, couleur) => {
    const tons = COULEURS[couleur === 'heros' ? DU_HEROS[h] : couleur][1];
    for (const [x, y, d, r] of contour(h).p) {
      const vague = 2.6 + 1.5 * Math.sin(y * 0.045 + t * 1.7);
      if (d - 0.8 + 1.5 * r + 0.5 * Math.sin(t * 2.3 + r * 40) <= vague) { g.fillStyle = tons[d < 4 ? 0 : 1]; g.fillRect(x, y, 1, 1); }
    }
  };
  // Les grains : nes au bord du tourbillon, ils s'en eloignent en tournant, puis s'amincissent.
  const grains = (g, e, cx, cy, dt, demiTour) => {
    e.reste += dt * 22 / demiTour ** 0.6;
    for (; e.reste > 1; e.reste--) e.grains.push({ a: Math.random() * 7, r: 14 + Math.random() * 12, v: 9 + Math.random() * 15, w: 1.5 / demiTour, age: 0, vie: 1.1 + Math.random() * 1.1, gros: Math.random() < 0.45 });
    e.grains = e.grains.filter(p => (p.age += dt) < p.vie);
    for (const p of e.grains) {
      p.r += p.v * dt; p.a += p.w * dt;
      const c = p.gros && p.age < p.vie * 0.45 ? 3 : p.age < p.vie * 0.75 ? 2 : 1;
      g.fillRect(Math.round(cx + p.r * Math.cos(p.a) - c / 2), Math.round(cy + p.r * Math.sin(p.a) - c / 2 - 5 * p.age), c, c);
    }
  };
  const peins = (t, dt) => {
    for (const c of document.querySelectorAll('canvas.part')) {
      const vu = c.getBoundingClientRect();
      if (vu.bottom < 0 || vu.top > innerHeight) continue;
      const h = c.dataset.h, { l, haut } = contour(h), g = c.getContext('2d');
      if (c.width !== l) { c.width = l; c.height = haut; }
      if (!etats.has(c)) etats.set(c, { grains: [], reste: 0 });
      g.clearRect(0, 0, l, haut);
      lisere(g, h, t, c.dataset.c || LISERE);
      g.fillStyle = NOIR;
      const [x, y] = TORSE[h];
      grains(g, etats.get(c), M + x / 100 * (l - 2 * M), M + y / 100 * (haut - 2 * M), dt, +c.dataset.d);
    }
  };
  let avant = 0;
  const boucle = ms => {
    if (ms - avant > 60) { peins(ms / 1000, Math.min(0.2, (ms - avant) / 1000)); avant = ms; }   // 16 images par seconde
    requestAnimationFrame(boucle);
  };
  if (matchMedia('(prefers-reduced-motion:reduce)').matches) setInterval(() => peins(0, 0), 400);
  else requestAnimationFrame(boucle);
}
