// Les yeux dans la forêt : des paires d'yeux sur la grille du décor (640 × 360), dessinées par le code.
// Elles s'ouvrent, clignent, regardent ailleurs et se referment ; elles fuient l'éternuement du Berserker,
// et d'autres s'approchent quand le Paladin dort. VIE (anim.js) donne l'heure et les gestes.
{
  // Les lieux : [x, y, espèce], x et y au milieu de la paire. Tous dans l'ombre des buissons.
  const LIEUX = [
    [62, 132, 'loup'], [101, 130, 'petits'], [136, 136, 'rond'], [58, 163, 'rond'], [90, 153, 'loup'], [119, 148, 'petits'],
    [197, 111, 'hibou'], [221, 124, 'rond'], [205, 96, 'petits'], [286, 106, 'petits'], [350, 120, 'petits'], [373, 115, 'rond'],
    [397, 121, 'loup'], [428, 112, 'hibou'], [457, 100, 'rond'], [448, 130, 'petits'], [508, 108, 'rond'], [562, 124, 'hibou'],
    [577, 146, 'loup'], [552, 151, 'petits']
  ];
  // Les audacieux : au pied des buissons, plus près du camp. Ils ne viennent que si le Paladin dort.
  const AUDACIEUX = [[72, 180, 'loup'], [104, 166, 'rond'], [143, 151, 'rond'], [232, 134, 'petits'], [402, 134, 'loup'], [531, 152, 'rond'], [568, 163, 'loup']];

  // Chaque espèce : le dessin d'un œil ouvert (l'œil droit est le miroir), l'écart entre les deux, sa couleur.
  const ESPECES = {
    loup:   { oeil: ['o..', 'ooo'], fente: ['...', 'ooo'], ecart: 3, teinte: [236, 170, 48] },
    rond:   { oeil: ['oo', 'oo'], fente: ['..', 'oo'], ecart: 3, teinte: [222, 208, 120] },
    hibou:  { oeil: ['ooo', 'ooo', 'ooo'], fente: ['...', 'ooo', '...'], ecart: 2, teinte: [240, 196, 84], pupille: true },
    petits: { oeil: ['o'], fente: ['o'], ecart: 2, teinte: [214, 84, 52] }
  };
  const NOMBRE = { peu: .35, normal: .65, beaucoup: 1 };
  const reglage = { yeux: true, nombre: 'normal' };

  const h = n => { const v = Math.sin(n * 91.7 + 4.3) * 24634.6345; return v - Math.floor(v); };

  // 0 fermé, 1 entrouvert, 2 ouvert : entre a et b, avec une fente à l'ouverture et à la fermeture.
  const ouverture = (t, a, b) => t < a || t >= b + .15 ? 0 : t < a + .2 || t >= b ? 1 : 2;

  // L'état de la paire i à l'instant t : { o: ouverture, regard: -1, 0 ou 1 }, ou null.
  const etatLieu = (i, t, audacieux) => {
    let a, b;
    const g = i + (audacieux ? 500 : 0);
    if (audacieux) {
      // Ils arrivent l'un après l'autre dès que le heaume est tombé, et filent dès qu'il se relève.
      const s = window.VIE.somme(t);
      if (!s) return null;
      a = s.debut + 2.4 + 2.2 * h(g); b = s.fin + .25 * h(g + 9);
      if (h(g + Math.floor(s.debut)) > NOMBRE[reglage.nombre] + .15) return null;
    } else {
      const p = 16 + 10 * h(g + 20), u = t + p * h(g + 40), n = Math.floor(u / p);
      if (h(g * 31 + n * 7) > NOMBRE[reglage.nombre]) return null;
      a = t - u + n * p + 4 * h(g + n * 3); b = a + 5 + 6 * h(g + n * 5);
    }
    // L'éternuement : tous se ferment presque ensemble, puis reviennent un par un, bien plus tard.
    const jet = t - window.VIE.ageJet(t);
    if (Number.isFinite(jet)) {
      const fuite = jet + .1 + .25 * h(g + 60), retour = jet + 5 + 8 * h(g + 70);
      if (t < fuite + .15) b = Math.min(b, fuite); else a = Math.max(a, retour);
    }
    if (a >= b) return null;
    let o = ouverture(t, a, b);
    if (!o) return null;
    // Un clignement toutes les 1,6 à 4 secondes, et un regard qui change de côté.
    const c = 1.6 + 2.4 * h(g + 80), m = (t + 3 * h(g + 90)) % c;
    if (o === 2 && m < .2) o = m < .1 ? 1 : 0;
    const vers = h(g * 17 + Math.floor(t / (1.4 + 1.6 * h(g + 95))));
    const camp = audacieux ? Math.sign(320 - AUDACIEUX[i][0]) : 0;  // les audacieux surveillent le camp
    return { o, regard: camp || (vers < .3 ? -1 : vers > .7 ? 1 : 0) };
  };

  const point = (x, u, v, [r, g, b], al) => { x.fillStyle = 'rgba(' + r + ',' + g + ',' + b + ',' + al + ')'; x.fillRect(u, v, 1, 1); };

  // Dessine une paire ; `eclat` : la lumière du feu dans les yeux, de 0 à 1.
  const paire = (x, cx, cy, espece, { o, regard }, eclat) => {
    if (!o) return;
    const e = ESPECES[espece], motif = o === 1 ? e.fente : e.oeil, L = motif[0].length, al = (o === 1 ? .55 : .78) + .2 * eclat;
    const gauche = cx - Math.floor(e.ecart / 2) - L, droite = cx + Math.ceil(e.ecart / 2), glisse = L < 3 && o === 2 ? regard : 0;
    const pose = (dx, dy) => [gauche + dx + glisse, droite + (L - 1 - dx) + glisse].map(u => [u, cy + dy]);
    if (o === 2 && espece !== 'petits')  // une lueur à peine visible autour
      for (let dy = -1; dy <= motif.length; dy++) for (let dx = -1; dx <= L; dx++) if ((dx >= 0 && dx < L) || (dy >= 0 && dy < motif.length)) for (const [u, v] of pose(dx, dy)) point(x, u, v, e.teinte, .07);
    motif.forEach((l, dy) => [...l].forEach((c, dx) => { if (c === 'o') for (const [u, v] of pose(dx, dy)) point(x, u, v, e.teinte, al); }));
    if (o === 2 && e.pupille) for (const u of [gauche, droite]) point(x, u + 1 + regard, cy + 1, [16, 14, 12], 1);
  };

  window.YEUX = {
    LIEUX, AUDACIEUX, ESPECES, reglage, etatLieu, paire,
    dessiner(x, t) {
      x.clearRect(0, 0, 640, 360);
      if (!reglage.yeux || window.VIE.etat.fige) return;
      const eclat = .5 + .3 * Math.sin(t * 2.1) + .2 * Math.sin(t * 7.3);
      for (const [l, aud] of [[LIEUX, false], [AUDACIEUX, true]]) l.forEach(([u, v, espece], i) => {
        const s = etatLieu(i, t, aud);
        if (s) paire(x, u, v, espece, s, eclat);
      });
    }
  };
}
