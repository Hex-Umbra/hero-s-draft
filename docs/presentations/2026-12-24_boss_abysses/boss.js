// Les trois combats de la maquette. Valeurs de valeurs_abysses.py, a l'acte 5. Deux silhouettes provisoires.
const pip = (c, t) => `<div class="pip ${c}">${t}</div>`;
const MAIN = ['concentration', 'frappe', 'pacte', 'sang', 'eclat'];
const BLESSE = ['frappe', 'sang', 'eclat'];
// La barre d'un boss seul, en haut, comme en jeu ; une encoche par palier encore devant.
const haut = (nom, e, max) => `<div class="nom">${nom}</div><div class="pv" style="left:34.4%;width:31.2%"><i style="width:${100 * e.pv / max}%"></i><b>${e.pv}/${max}</b></div>${[67, 34].filter(s => e.pv * 100 >= s * max).map(s => `<div class="cran" style="left:${34.4 + .312 * s}%"></div>`).join('')}<div class="pips" style="left:66.4%;top:1.9cqw">${e.pips.map(p => pip(...p)).join('')}</div>`;
const mini = (m, t = '') => `<div class="mini">${m ? `<div class="im"><img src="img/${m}.webp" alt=""></div>` : '<div class="v"></div>'}<b>${t}</b></div>`;
const PALIERS = 'De 100 à 67 %|Sous 67 %|Sous 34 %'.split('|');
const table = (tete, l) => `<div class="tab"><table><tr>${tete.map(x => `<th>${x}</th>`).join('')}</tr>${l.map(r => `<tr>${r.map(x => `<td>${x}</td>`).join('')}</tr>`).join('')}</table></div>`;
const liste = l => `<ul>${l.map(x => `<li>${x}</li>`).join('')}</ul>`;

const HEROS = [['paladin', 'Paladin'], ['mage', 'Mage'], ['berserker', 'Berserker']];
const MANIERES = {
  blanc: ['Retenu : une silhouette toute blanche', 'Le corps n’a plus aucun détail, seulement ses contours. L’arme et les deux yeux ronds sont noirs. Au milieu du torse, un tourbillon noir tourne sans arrêt, et de plus en plus vite à chaque palier ; des grains noirs s’en échappent. Un liseré de poussière pulse autour du corps, par vagues légères, en violet.'],
  analogue: ['Écarté : les couleurs analogues', 'Chaque couleur glisse vers sa voisine : le rouge vers l’orange, le violet vers le magenta. Les gris se réchauffent. Les yeux sont blancs.'],
  complementaire: ['Écarté : les couleurs complémentaires', 'Chaque couleur passe à son opposée : le rouge devient bleu-vert, le violet devient vert, la peau devient bleue. Les yeux sont blancs.'] };
// Le tourbillon, pose sur le torse : sa place et sa taille en % du portrait, et la duree d'un demi-tour.
const TORSE = { paladin: [51, 33.4, 23.9], mage: [55.7, 33.9, 24.9], berserker: [50.4, 33.9, 24.5] };
const poussiere = (h, duree, couleur) => {
  const { l, h: H } = CONTOURS[h], M = MARGE_CONTOUR, w = l - 2 * M, t = H - 2 * M;
  return `<canvas class="part" data-h="${h}" data-d="${duree}" data-c="${couleur}" style="left:${-100 * M / w}%;top:${-100 * M / t}%;width:${100 * l / w}%;height:${100 * H / t}%"></canvas>`;
};
const tourne = (h, duree, couleur = '') => `<div class="tb" style="left:${TORSE[h][0]}%;top:${TORSE[h][1]}%;width:${TORSE[h][2]}%;animation-duration:${duree}s"></div>${poussiere(h, duree, couleur)}`;
const reflet = {
  id: 'reflet', nom: 'Le Reflet',
  dessin: e => `<div class="boss"><img src="img/reflet_mage_blanc.webp" alt="Le Reflet de la Mage, une silhouette blanche au bâton noir">${tourne('mage', e.pv > 257 ? 2.4 : e.pv > 130 ? 1.5 : 0.8)}</div>${haut('Reflet', e, 384)}
<div class="boite" style="left:19%;top:9cqw">Il retient<br>${e.vues.map(v => mini(...v)).join('')}</div>`,
  etapes: [
    { t: 'Tour 1', pv: 384, main: MAIN, pips: [['gris', '… il t’observe']], vues: [[], []], p: 'Il n’a encore rien vu : il n’attaque pas. Ses deux places sont vides, et se rempliront avec tes dernières cartes du tour.' },
    { t: 'Tu joues', pv: 328, main: ['concentration', 'pacte'], pips: [['gris', '… il t’observe']], vues: [['sang', '⚔ 6'], ['eclat', '⚔ 6']], p: 'Tu joues Frappe, Sang versé, puis Éclat de bouclier : il ne garde que les deux dernières. Les deux blessent, donc chacune devient un coup de 6, même si tes cartes valent bien plus.' },
    { t: 'Il te renvoie ton tour', pv: 328, main: MAIN, pips: [['coup', '⚔ 6×2']], vues: [[], []], p: 'Tour 2. Son intention est ton tour précédent : deux coups de 6. Pendant ce temps, ses places se vident, prêtes pour les cartes que tu vas jouer maintenant.' },
    { t: 'Sous 67 %', pv: 240, main: ['pacte', 'frappe'], pips: [['coup', '⚔ 6×2']], vues: [['sang', '⚔ 8'], ['eclat', '⚔ 8'], ['concentration', '▲ 2']], cri: 'Le miroir s’éclaircit !', p: 'Il retient trois cartes, à pleine force. Tu finis par Concentration : au lieu d’un coup, il gagne 2 de Puissance pour les deux autres, soit deux coups de 10 au prochain tour.' },
    { t: 'Sous 34 %', pv: 120, main: MAIN, pips: [['coup', '⚔ 10×3']], vues: [[], [], []], p: 'Trois cartes à 125 % : trois attaques te reviennent en trois coups de 10. Finir ton tour par une défense enlève un coup, mais lui donne 20 d’Armure.' }],
  suite: `<section class="b"><h2>Le liseré : violet, retenu sur sept couleurs</h2><div class="trois mer">${Object.entries(COULEURS).map(([c, [nom, , dit]]) => `<figure><div class="corps"><img src="img/reflet_${c === 'heros' ? 'berserker' : 'mage'}_blanc.webp" alt="Reflet, liseré : ${nom}">${tourne(c === 'heros' ? 'berserker' : 'mage', 2.4, c)}</div><figcaption><b>${nom}</b><br>${dit}</figcaption></figure>`).join('')}</div></section>
<section class="b"><h2>L’allure du Reflet</h2>${Object.entries(MANIERES).map(([m, [nom, dit]]) => `<h3>${nom}</h3><p>${dit}</p><div class="trois">${HEROS.map(([h, H]) => `<figure><div class="corps"><img src="img/reflet_${h}_${m}.webp" alt="Reflet, ${H}, ${nom}">${m === 'blanc' ? tourne(h, 2.4) : ''}</div><figcaption>${H}</figcaption></figure>`).join('')}</div>`).join('')}
<p class="note">Des essais par le code, d’après les portraits du jeu retournés comme dans un miroir. Les sprites définitifs se feront ensuite.</p></section>
<section class="b"><h2>Le combat en entier</h2>${table(['Ses 384 PV', 'Cartes retenues', 'Ta carte blesse', 'Elle protège ou soigne', 'Toute autre carte'], [
    [PALIERS[0], 'les 2 dernières', 'un coup de 6', '12 d’Armure', '+2 Puissance'], [PALIERS[1], 'les 3 dernières', 'un coup de 8', '16 d’Armure', '+2 Puissance'], [PALIERS[2], 'les 3 dernières', 'un coup de 10', '20 d’Armure', '+3 Puissance']])}
<h3>Les cas limites</h3>${liste([
    'Tu ne joues rien : il n’a rien à renvoyer, et n’agit pas au tour suivant.',
    'Une carte fait un seul geste, même si elle frappe plusieurs fois ou se répète. Si elle blesse et protège à la fois, elle compte comme un coup.',
    'Les signatures et les Pouvoirs comptent comme les cartes.',
    'La Puissance ne vaut que pour les coups du même reflet. Sans coup, elle est perdue.',
    'Son intention annoncée garde ses valeurs : un palier franchi pendant ton tour compte pour ce qu’il retient, pas pour ce qu’il a déjà annoncé.',
    'Ses coups valent les siens, jamais les tiens : tes critiques, tes runes et ta Puissance ne lui servent pas.',
    'Gelé, il perd le tour qu’il devait te renvoyer.'])}</section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 5 a 107 PV et fait 84 dégâts par tour.</p>
${table(['Ta façon de jouer', 'En se protégeant', 'En attaquant toujours'], [['3 ou 4 cartes par tour', '6,7 tours, 40 % des PV perdus', '5,8 tours, 47 %'], ['5 petites cartes', '6,8 tours, 40 %', '5,8 tours, 47 %'], ['2 grosses cartes', '5,8 tours, 31 %', '5,8 tours, 31 %'], ['<b>Visé pour un boss</b>', '5 à 8 tours, 25 à 50 %', '']])}
<p class="note">Un héros faible perd de 50 à 73 % de ses PV.</p></section>`
};

const tentatrice = {
  id: 'tentatrice', nom: 'La Tentatrice',
  sur: (m, e) => (BLESSE.includes(m) ? `<div class="jeton">♥ ${e.ch * 10} %</div>` : ''),
  dessin: e => `<svg class="fig" viewBox="0 0 1280 720"><path d="M560 372q24-64 44-104-22-44 6-84 30-22 60 0 28 40 6 84 20 40 44 104z" fill="#8b8496"/><ellipse cx="640" cy="146" rx="26" ry="32" fill="#a8a1b3"/><path d="M606 160q-14-62 34-64t34 64q12 40-4 62l-8-70-22-22-22 22-8 70q-16-22-4-62z" fill="#5c5569"/><path d="M676 200l58-34" stroke="#a8a1b3" stroke-width="13" stroke-linecap="round"/></svg>${haut('Tentatrice', e, 352)}
<div class="boite" style="left:33%;top:29.5cqw;color:#ff9ad0">♥ Séduction ${e.ch}<br>${e.ch * 10} % par attaque</div>
${e.defausse ? `<div class="boite" style="left:80%;bottom:14.5cqw">Défausse<br><div class="mini"><div class="im"><img src="img/${e.defausse}.webp" alt=""></div>${e.vise ? '<div class="vise"></div>' : ''}<b>${e.vise ? 'visée' : '&nbsp;'}</b></div></div>` : ''}
${e.volee ? `<div class="boite" style="left:59.5%;top:9cqw;border-color:#ff9ad0">Volée<br>${mini(e.volee, e.sera)}</div>` : ''}`,
  etapes: [
    { t: 'Tour 1', pv: 352, ch: 1, main: MAIN, pips: [['coup', '⚔ 5'], ['rose', '✋ vole une carte']], p: 'Elle entre et pose une première charge de Séduction : 10 % de chance que chaque carte qui blesse tourne mal. C’est écrit sur les cartes. Elle annonce le Baiser : un petit coup, et un vol.' },
    { t: 'La carte visée', pv: 324, ch: 1, main: ['concentration', 'pacte', 'sang'], defausse: 'eclat', vise: 1, pips: [['coup', '⚔ 5'], ['rose', '✋ vole Éclat']], p: 'Elle vise la dernière carte que tu as jouée, au-dessus de ta défausse. Joue autre chose et la cible change : finir par une petite carte limite les dégâts.' },
    { t: 'La Trahison', pv: 324, ch: 1, main: MAIN, volee: 'eclat', sera: '⚔ 5', pips: [['coup', '⚔ 5'], ['rose', '♠ joue Éclat']], p: 'Tour 2. Éclat de bouclier flotte à côté d’elle, et elle va la jouer contre toi : 5 dégâts par mana de son coût. Payée en Armure, elle compte pour 1. Ensuite, la carte revient dans ta défausse.' },
    { t: 'Il refuse', pv: 220, ch: 2, main: ['concentration', 'pacte', 'eclat'], defausse: 'frappe', pips: [['coup', '⚔ 6'], ['rose', '✋ vole une carte']], cri: 'Le héros refuse d’attaquer !', p: 'Sous 67 %, une deuxième charge : 20 %. Ici, Frappe est séduite. Une fois sur deux, le héros refuse : la carte part à la défausse sans effet, et son mana t’est rendu.' },
    { t: 'Il se frappe', pv: 110, ch: 3, main: ['concentration', 'pacte', 'eclat'], defausse: 'sang', pips: [['coup', '⚔ 8'], ['rose', '✋ vole une carte']], cri: '−21 : le héros se frappe !', p: 'Sous 34 %, une troisième charge : 30 %. L’autre fois sur deux, le héros retourne sa carte contre lui : 75 % de ses dégâts, sur son Armure puis ses PV. Elle, elle ne prend rien.' }],
  suite: `<section class="b"><h2>Le combat en entier</h2>${table(['Ses 352 PV', 'Séduction', 'Le Baiser, tours impairs', 'La Trahison, tours pairs : la carte volée, par mana de son coût'], [
    [PALIERS[0], '1 charge, 10 %', '5 dégâts, puis le vol', '5 dégâts, ou 12 d’Armure, ou +2 Puissance'], [PALIERS[1], '2 charges, 20 %', '6 dégâts, puis le vol', '6 dégâts, ou 16 d’Armure, ou +2 Puissance'], [PALIERS[2], '3 charges, 30 %', '8 dégâts, puis le vol', '8 dégâts, ou 20 d’Armure, ou +3 Puissance']])}
<p>La carte volée suit la table du Reflet : un coup si elle blesse, de l’Armure si elle protège ou soigne, de la Puissance pour le Baiser suivant sinon.</p>
<h3>Une attaque séduite</h3>${table(['Une fois sur deux', 'Ce qui arrive'], [['Il refuse', 'La carte part à la défausse sans effet ; ce qu’elle a coûté t’est rendu.'], ['Il se frappe', '75 % des dégâts de la carte, sans plafond. Ton Armure les absorbe.']])}
<h3>Les cas limites</h3>${liste([
    'Un seul tirage par carte, même si elle frappe plusieurs fois ou tous les ennemis. Une signature qui blesse est tirée aussi.',
    'Le héros qui se frappe ne prend que des dégâts : ni Feu, ni Gel, ni critique. Ce coup peut le tuer.',
    'Un Pouvoir ou une carte épuisée ne va pas à la défausse : elle vise alors la carte d’avant. Une carte refusée peut être volée.',
    'Aucune carte à voler : la Trahison n’est qu’un coup, de la force du Baiser.',
    'Une carte à 0 de mana, ou payée en PV ou en Armure, compte pour 1.',
    'Gelée au Baiser, elle ne vole rien. Gelée à la Trahison, elle te rend la carte sans la jouer.',
    'Deux paliers franchis d’un coup posent leurs deux charges. La Séduction ne baisse jamais, et disparaît à sa mort ; la carte volée te revient.'])}</section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 5 refuse et se frappe environ 1,7 fois chacun par combat.</p>
${table(['Le héros', 'Durée', 'PV perdus'], [['Moyen', '6,1 à 6,3 tours', '48 à 49 %'], ['Faible', '8,2 à 8,4 tours', '57 à 59 %'], ['Fort', '4,6 à 4,7 tours', '43 à 44 %'], ['<b>Visé pour un boss</b>', '5 à 8 tours', '25 à 50 %']])}
<p class="note">Voulu : le coup que le héros se donne grandit avec son deck. À l’acte 10, une carte moyenne lui prendrait 115 de ses 134 PV.</p></section>`
};

const barque = '<svg viewBox="0 0 80 50"><path d="M6 28q34 18 68 0l-8 16H16z" fill="#e8e2f5"/><path d="M36 30q-2-22 6-24 8 2 6 24z" fill="#b9b1cf"/><path d="M52 8v30" stroke="#ffd76a" stroke-width="3"/></svg>';
const passeur = {
  id: 'passeur', nom: 'Le Passeur',
  dessin: e => `<svg class="fig" viewBox="0 0 1280 720"><path d="M470 330q170 60 340 0l-34 52H504z" fill="#6f6880"/><path d="M588 346q-8-150 28-190 24-22 48 0 36 40 28 190z" fill="#8b8496"/><path d="M618 176q22-34 44 0l-6 34h-32z" fill="#2a2438"/><path d="M724 110l-34 256" stroke="#a8a1b3" stroke-width="10"/><path d="M728 118q26 0 26 24" stroke="#a8a1b3" stroke-width="6" fill="none"/><circle cx="754" cy="156" r="15" fill="#ffd76a"/></svg>${haut('Passeur', e, 400)}
<div class="trav"><div class="l"></div>${Array.from({ length: e.long + 1 }, (_, i) => `<div class="c ${i === e.long ? 'rive' : i <= e.cran ? 'fait' : ''}" style="left:${100 * i / e.long}%"></div>`).join('')}<div class="bq" style="left:${100 * e.cran / e.long}%">${barque}</div><div class="t">${e.dit}</div></div>
<div class="orbe">◆ ${e.mana}/3${e.obole ? `<b>${e.obole}</b>` : ''}</div>`,
  etapes: [
    { t: 'Le départ', pv: 400, long: 4, cran: 0, mana: 3, main: MAIN, dit: 'l’autre rive dans 4 tours', pips: [['coup', '⚔ 8']], p: 'Tour 1. À chaque tour, il rame : 8 dégâts, et la barque avance d’un cran. Au bout, l’autre rive.' },
    { t: 'La rive approche', pv: 290, long: 4, cran: 3, mana: 3, main: MAIN, dit: 'l’autre rive à ce tour', pips: [['coup', '⚔ 33'], ['or', '◆ 1 : ⚔ 8']], p: 'Il n’est plus qu’à un cran : si la barque avance, le coup sera de 33. La pastille dorée montre l’autre issue : garde 1 mana, et il ne fera que ramer.' },
    { t: 'L’obole', pv: 270, long: 4, cran: 3, mana: 1, obole: 'l’obole est prête', main: ['concentration', 'pacte', 'sang'], dit: 'la barque est retenue', pips: [['or', '⚔ 8']], cri: 'Tu paies l’obole', p: 'Tu finis ton tour avec 1 mana : il le prend, et la barque reste où elle est. Mais elle est toujours à un cran de la rive : il faudra payer encore, ou encaisser.' },
    { t: 'L’autre rive', pv: 200, long: 3, cran: 0, mana: 0, main: [], dit: 'la traversée recommence : 3 tours', pips: [['coup', '⚔ 10']], cri: '−33 : l’autre rive !', p: 'Sans obole, le coup tombe. Il est entre-temps passé sous 67 % : la traversée suivante ne dure que 3 tours, et ses coups sont à pleine force.' },
    { t: 'Sous 34 %', pv: 130, long: 3, cran: 2, mana: 3, main: MAIN, dit: 'l’autre rive à ce tour', pips: [['coup', '⚔ 55'], ['or', '◆ 1 : ⚔ 13']], p: 'La dernière rive vaut 55, la moitié des PV d’un héros moyen. Payer, se protéger, ou tout miser pour le finir avant.' }],
  suite: `<section class="b"><h2>Le combat en entier</h2>${table(['Ses 400 PV', 'La traversée', 'Le coup de rame', 'L’autre rive'], [
    [PALIERS[0], '4 tours', '8 dégâts', '33 dégâts'], [PALIERS[1], '3 tours', '10 dégâts', '44 dégâts'], [PALIERS[2], '3 tours', '13 dégâts', '55 dégâts']])}
<h3>Les cas limites</h3>${liste([
    'Au dernier tour de la traversée, le coup de l’autre rive remplace le coup de rame. Puis la barque repart.',
    'L’obole coûte 1 mana, jamais plus, et se paie toute seule en finissant ton tour. Tu peux payer à chaque tour.',
    'Elle est prise avant la réserve de <i>Canalisation</i> : un Mage qui garde 3 mana n’en met que 2 de côté.',
    'La traversée en cours garde sa longueur quand il change de palier ; la suivante prend la nouvelle.',
    'Le coup annoncé garde sa valeur, même s’il change de palier pendant ton tour.',
    'Gelé, il ne rame pas : ni coup, ni cran, et l’obole n’est pas prise.',
    'L’Armure arrête l’autre rive comme n’importe quel coup.'])}</section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 5 a 107 PV et fait 84 dégâts par tour.</p>
${table(['Ta façon de jouer', 'Héros faible', 'Héros moyen', 'Héros fort'], [['Ne jamais payer', '86 %', '58 %, 5,8 tours', '33 %'], ['Payer quand la rive est là', '58 %', '39 %, 6,9 tours', '23 %'], ['Payer à chaque tour', '67 %', '49 %, 8,4 tours', '34 %'], ['<b>Visé pour un boss</b>', '', '25 à 50 %, 5 à 8 tours', '']])}
<p class="note">En PV perdus, en attaquant toujours. Bien employée, l’obole aide les trois héros.</p></section>`
};
const BOSS = [reflet, tentatrice, passeur];
