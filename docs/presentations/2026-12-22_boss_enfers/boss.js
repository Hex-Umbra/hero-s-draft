// Les trois combats de la maquette. Valeurs de valeurs_enfers.py, a l'acte 4. Silhouettes provisoires.
const pip = (c, t) => `<div class="pip ${c}">${t}</div>`;
const barre = (g, l, pv, max, nom = '') => `<div class="pv ${pv ? '' : 'mort'}" style="left:${g}%;width:${l}%"><i style="width:${100 * pv / max}%"></i><b>${nom}${pv ? `${pv}/${max}` : 'tranchée'}</b></div>`;

const TETES = [['Mordeuse', 157, 38], ['Hurleuse', 65, 50], ['Veilleuse', 65, 62]];
const cerbere = {
  id: 'cerbere', nom: 'Le Cerbère', choix: ['B. Une barre sur chaque tête (retenu)', 'A. Une barre en trois parts, en haut'],
  dessin(e, c) {
    const tete = (x, y, m) => m
      ? `<path d="M${x - 26} ${y + 62}l12-14 12 10 12-12 16 16z" fill="#6d2f2f"/>`
      : `<path d="M${x - 40} ${y + 4}l6-46 20 22h28l20-22 6 46-14 40q-26 22-52 0z" fill="#8b8288"/><circle cx="${x - 14}" cy="${y + 6}" r="4" fill="#241a1c"/><circle cx="${x + 14}" cy="${y + 6}" r="4" fill="#241a1c"/>`;
    const morte = i => !e.pv[i];
    let h = `<svg class="fig" viewBox="0 0 1280 720"><path d="M470 372q10-150 60-172l110 30 110-30q50 22 60 172l-46 8-16-70H532l-16 70z" fill="#6f676d"/><path d="M${486} 180l60 90M640 160v90M794 180l-60 90" stroke="#7d757b" stroke-width="54"/>${tete(486, 132, morte(0))}${tete(640, 112, morte(1))}${tete(794, 132, morte(2))}</svg><div class="nom">Cerbère</div>`;
    TETES.forEach(([nom, max, x], i) => {
      const y = i === 1 ? 7.2 : 8;
      if (c === 1) h += barre([26, 53.2, 64.1][i], [26.7, 10.4, 10.4][i], e.pv[i], max, i ? '' : 'Mordeuse ');
      else h += `<div style="left:${x - 5}%;top:${y - .2}cqw;width:10%;height:2cqw">${barre(0, 100, e.pv[i], max).replace('style="', 'style="top:0;')}</div>`;
      if (e.pv[i]) h += `<div class="pips" style="left:${x}%;top:${c ? y - 2.2 : y - 2.6}cqw">${e.pips[i].map(p => pip(...p)).join('')}</div>`;
    });
    return h;
  },
  etapes: [
    { t: 'Tour 1', pv: [157, 65, 65], pips: [[['coup', '⚔ 7']], [['rage', '▲ +2 aux autres']], [['coup', '⚔ 7']]], p: 'Trois têtes, trois cibles, trois intentions. La Hurleuse va donner 2 de Puissance aux deux autres.' },
    { t: 'Tour 2', pv: [157, 65, 5], pips: [[['coup', '⚔ 17']], [['coup', '⚔ 7']], [['bouc', '⛨ 20 aux autres']]], p: 'Un tour sur deux, la Mordeuse frappe fort. La Veilleuse s’apprête à couvrir les autres de 20 d’Armure : il lui reste 5 PV.' },
    { t: 'Une tête tombe', pv: [157, 6, 0], main: 2, pips: [[['coup', '⚔ 19']], [['coup', '⚔ 9']], []], cri: 'Les têtes enragent !', p: 'La Veilleuse est tranchée : plus d’Armure à venir, mais les deux autres gagnent aussitôt 2 de Puissance, visibles sur leurs intentions.' },
    { t: 'La dernière tête', pv: [99, 0, 0], pips: [[['coup', '⚔ 21']], [], []], p: 'Tour 4. La Mordeuse reste seule, enragée deux fois. Quand elle tombe, le Cerbère est vaincu.' }],
  suite: `<section class="b"><h2>Le combat en entier</h2><div class="tab"><table><tr><th>Tête</th><th>PV à l’acte 4</th><th>Tours impairs</th><th>Tours pairs</th></tr>
<tr><td><b>Mordeuse</b></td><td>157</td><td>7 dégâts</td><td>15 dégâts</td></tr>
<tr><td><b>Hurleuse</b></td><td>65</td><td>+2 Puissance aux deux autres</td><td>7 dégâts</td></tr>
<tr><td><b>Veilleuse</b></td><td>65</td><td>7 dégâts</td><td>20 d’Armure aux deux autres</td></tr>
<tr><td>Une tête tranchée</td><td></td><td colspan="2">+2 Puissance à chaque survivante, aussitôt</td></tr></table></div>
<h3>Les cas limites</h3><ul>
<li>Seule, la Hurleuse ou la Veilleuse n’a plus personne à aider : elle frappe à chaque tour.</li>
<li>Les dégâts en trop sur une tête sont perdus. Une carte de zone touche les trois.</li>
<li>Le Gel, le Feu, le Poison et les autres statuts se posent sur une tête, pas sur le corps.</li>
<li>Trancher une tête n’est pas une mort d’ennemi : une seule récompense, à la troisième.</li>
<li>Deux têtes tranchées par la même carte : la dernière enrage deux fois.</li></ul></section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 4 a 104 PV et fait 64 dégâts par tour.</p>
<div class="tab"><table><tr><th>Première tête visée</th><th>En se protégeant des gros coups</th><th>En attaquant toujours</th></tr>
<tr><td>La Veilleuse</td><td>6,5 tours, 42 % des PV perdus</td><td>5,3 tours, 53 %</td></tr>
<tr><td>La Hurleuse</td><td>6,1 tours, 43 %</td><td>5,6 tours, 50 %</td></tr>
<tr><td>La Mordeuse</td><td>6,6 tours, 46 %</td><td>5,9 tours, 50 %</td></tr>
<tr><th>Visé pour un boss</th><th colspan="2">5 à 8 tours, 25 à 50 %</th></tr></table></div>
<p class="note">Un héros faible perd de 57 à 80 % de ses PV : c’est le point à surveiller en jeu.</p></section>`
};

// Un boss seul : sa barre en haut, comme en jeu.
const seul = (nom, e, max, bas = 0.5) => `<div class="nom">${nom}</div>${barre(34.4, 31.2, e.pv, max)}${e.pv > max * bas ? '<div class="cran"></div>' : ''}<div class="pips" style="left:66.4%;top:1.9cqw;transform:none">${e.pips.map(p => pip(...p)).join('')}</div>`;
const juge = {
  id: 'juge', nom: 'Le Juge des damnés', choix: ['A. Loi au-dessus de lui, sceau sur les cartes (retenu)', 'B. Loi au-dessus de lui seulement'],
  sceau(m, e, c) { return c === 0 && e.loi === (['concentration', 'pacte'].includes(m) ? 'Compétences' : 'Attaques') ? '<div class="sceau">✕</div>' : ''; },
  dessin(e) {
    return `<svg class="fig" viewBox="0 0 1280 720"><path d="M560 372l24-190q56-30 112 0l24 190z" fill="#6f676d"/><path d="M604 120h72v44q-36 30-72 0z" fill="#8b8288"/><path d="M590 96h100l-10 30h-80z" fill="#5a5257"/><path d="M712 210l92 40" stroke="#7d757b" stroke-width="26"/><path d="M776 214h70v40h-70z" fill="#8b8288"/></svg>${seul('Juge des damnés', e, 262)}
<div class="loi">Interdit : <b>${e.loi}</b></div><div class="fautes">${e.f ? `${e.f} faute${e.f > 1 ? 's' : ''}` : 'aucune faute'}<br>${'●'.repeat(e.f)}</div>`;
  },
  etapes: [
    { t: 'Attaques interdites', pv: 262, loi: 'Attaques', f: 0, pips: [['coup', '⚔ 11']], p: 'Tour 1. Il interdit les Attaques et n’annonce qu’un coup léger. Tu peux attaquer quand même : chaque carte sera une faute.' },
    { t: 'Deux fautes', pv: 220, loi: 'Attaques', f: 2, main: ['concentration', 'pacte', 'eclat'], pips: [['coup', '⚔ 11']], p: 'Tu joues deux Attaques. Elles frappent normalement, mais il a compté deux fautes. Elles pèseront sur la Sentence du tour suivant.' },
    { t: 'La Sentence', pv: 220, loi: 'Compétences', f: 2, pips: [['rage', '⚖ 17']], p: 'Tour 2. Les Compétences sont interdites, et la Sentence arrive : 9, plus 4 par faute. Te protéger avec une Compétence en ajoute 4 de plus.' },
    { t: 'Innocent', pv: 210, loi: 'Attaques', f: 0, pips: [['coup', '⚔ 11'], ['bouc', '✦ Vulnérable 2']], cri: 'Innocent !', p: 'Si tu n’avais commis aucune faute, la Sentence serait tombée à 9 seulement, puis il aurait pris 50 % de dégâts en plus pendant tes deux tours suivants.' },
    { t: 'Sous 50 %', pv: 118, loi: 'Compétences', f: 2, pips: [['rage', '⚖ 23']], p: 'Chaque faute pèse maintenant 7 au lieu de 4. Les deux mêmes fautes portent la Sentence à 23.' }],
  suite: `<section class="b"><h2>Le combat en entier</h2><div class="tab"><table><tr><th>Moment</th><th>Interdit</th><th>Action, à l’acte 4</th></tr>
<tr><td>Tours impairs</td><td>Attaques</td><td><b>Maillet</b> : 11 dégâts</td></tr>
<tr><td>Tours pairs</td><td>Compétences</td><td><b>Sentence</b> : 9 dégâts, + 4 par faute des deux tours. Puis le compte repart de zéro</td></tr>
<tr><td>Aucune faute quand la Sentence tombe</td><td></td><td><b>« Innocent ! »</b> : 2 Vulnérable sur lui, pendant tes deux tours suivants</td></tr>
<tr><td>Sous 50 % de ses 262 PV</td><td></td><td>+ 7 par faute au lieu de 4</td></tr></table></div>
<h3>Les cas limites</h3><ul>
<li>Les Pouvoirs et les Statuts ne sont jamais interdits. Les signatures le sont, selon leur type.</li>
<li>Une carte est une faute, même à 0 de mana. Un effet qui se répète ne compte qu’une fois.</li>
<li>La Sentence annoncée monte sous tes yeux à chaque faute. Au passage sous 50 %, les fautes déjà comptées pèsent aussitôt le nouveau prix.</li>
<li>Le geler annule son action, pas la loi : les fautes comptent encore. Si c’est la Sentence qui est gelée, elles restent pour la suivante.</li>
<li>Ne rien jouer du tout, c’est aussi être innocent.</li></ul></section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 4 a 104 PV, joue 3 à 4 cartes par tour, et sa main compte 60 % d’Attaques.</p>
<div class="tab"><table><tr><th>Façon de jouer</th><th>Durée</th><th>PV perdus</th><th>Plus gros tour</th></tr>
<tr><td>Obéir toujours</td><td>7,7 tours</td><td>30 %</td><td>11 %</td></tr>
<tr><td>Tricher un peu : deux Attaques interdites au plus</td><td>5,9 tours</td><td>44 %</td><td>21 %</td></tr>
<tr><td>Tricher aussi pour se protéger de la Sentence</td><td>7 tours</td><td>40 %</td><td>32 %</td></tr>
<tr><td>Ignorer la loi</td><td>4,9 tours</td><td>46 %</td><td>30 %</td></tr>
<tr><th>Visé pour un boss</th><th>5 à 8 tours</th><th>25 à 50 %</th><th>25 à 50 %</th></tr></table></div>
<p class="note">Un héros faible perd de 39 à 65 % de ses PV. Obéir à la lettre dépend de la main : un deck presque tout en Attaques aura plus de mal, c’est le point à surveiller en jeu.</p></section>`
};

const CONTRATS = { force: ['Contrat de force', '+5 Puissance'], mana: ['Contrat de mana', '+1 mana par tour'], soin: ['Contrat de sang', '+16 PV'] };
const marchand = {
  id: 'marchand', nom: 'Le Marchand d’âmes', choix: ['A. Les Contrats suspendus à côté de lui (retenu)', 'B. Des statuts dans sa barre'],
  carte: m => CONTRATS[m] ? `<div class="contrat"><b>${CONTRATS[m][0]}</b><span>${CONTRATS[m][1]}<br>−7 PV par tour</span></div>` : '',
  dessin(e, c) {
    const parch = (l, x, titre, bas) => l.length ? `<div class="suspend" style="left:${x}%"><u>${titre}</u>${l.map(n => `<span>${CONTRATS[n][0]}</span>`).join('')}<b>${bas}</b></div>` : '';
    const pips = c ? [...e.pips, ...(e.moi.length ? [['rage', `✎ dette ${7 * e.moi.length}`]] : []), ...e.lui.map(n => ['gris', `✎ ${n}`])] : e.pips;
    return `<svg class="fig" viewBox="0 0 1280 720"><path d="M540 372q0-150 44-196 56-24 112 0 44 46 44 196z" fill="#6f676d"/><path d="M606 122q34-26 68 0v44q-34 28-68 0z" fill="#8b8288"/><path d="M578 118h124l-24-22h-76z" fill="#5a5257"/><path d="M556 230l-60 40M724 230l60 40" stroke="#7d757b" stroke-width="24"/></svg>${seul('Marchand d’âmes', { ...e, pips }, 354)}
${c ? '' : parch(e.moi, 27, 'Signés par toi', `−${7 * e.moi.length} PV par tour`) + parch(e.lui, 64, 'Signés par lui', e.gain || '')}`;
  },
  etapes: [
    { t: 'Un Contrat', pv: 354, moi: [], lui: [], main: ['concentration', 'frappe', 'pacte', 'sang', 'eclat', 'force'], pips: [['coup', '⚔ 9']], p: 'Tour 1. Il glisse un Contrat dans ta main, en plus de tes cinq cartes, à 0 de mana. Tu as ce tour pour signer ou refuser.' },
    { t: 'Tu signes', pv: 354, moi: ['force'], lui: [], main: ['concentration', 'frappe', 'pacte', 'sang', 'eclat'], pips: [['coup', '⚔ 9']], cri: '+5 Puissance', p: 'Tu gagnes 5 de Puissance jusqu’à la fin du combat. En échange, 7 PV te seront pris à la fin de chaque tour ennemi, à travers l’Armure.' },
    { t: 'Tu refuses', pv: 226, moi: ['force'], lui: ['mana'], gain: 'petit coup ×2', main: 0, pips: [['coup', '⚔ 15']], cri: 'Il signe à ta place !', p: 'Tour 3. Tu n’as pas joué le Contrat de mana : il le prend pour lui. À partir du tour 5, son petit coup partira deux fois.' },
    { t: 'Sous 50 %', pv: 150, moi: ['force'], lui: ['mana'], gain: 'petit coup ×2', main: ['concentration', 'frappe', 'pacte', 'sang', 'eclat', 'soin'], pips: [['coup', '⚔ 15']], p: 'Il brade : un Contrat à chaque tour. Le Contrat de sang te rend 16 PV tout de suite ; si tu le refuses, c’est lui qui en regagne 21.' }],
  suite: `<section class="b"><h2>Le combat en entier</h2><div class="tab"><table><tr><th>Moment</th><th>Action, à l’acte 4</th></tr>
<tr><td>Tours impairs</td><td>Un <b>Contrat</b> dans ta main, et un petit coup : 9 dégâts</td></tr>
<tr><td>Tours pairs</td><td>Un gros coup : 15 dégâts</td></tr>
<tr><td>Fin de chaque tour ennemi</td><td>7 PV par Contrat que tu as signé, à travers l’Armure</td></tr>
<tr><td>Sous 50 % de ses 354 PV</td><td>Un Contrat à chaque tour, dans le même ordre</td></tr></table></div>
<div class="tab"><table><tr><th>Contrat, dans l’ordre</th><th>Si tu signes</th><th>Si tu refuses, pour lui</th></tr>
<tr><td><b>Force</b></td><td>+5 Puissance</td><td>+2 Puissance</td></tr>
<tr><td><b>Mana</b></td><td>+1 mana à chaque tour</td><td>Un petit coup de plus, un tour sur deux</td></tr>
<tr><td><b>Sang</b></td><td>15 % de tes PV max, aussitôt</td><td>6 % de ses PV max, aussitôt</td></tr></table></div>
<h3>Les cas limites</h3><ul>
<li>Le Contrat s’ajoute à la main, même pleine, et n’entre jamais dans ton deck. Il n’est ni Attaque ni Compétence.</li>
<li>Un Contrat non joué est refusé quand il a fini de frapper : ce qu’il y gagne compte dès le tour suivant. S’il est gelé à ce moment-là, personne ne signe.</li>
<li>La dette est une perte de PV, pas un coup : l’Armure ne l’arrête pas, elle ne nourrit pas <i>Ferveur</i>, et elle peut tuer.</li>
<li>À sa mort, tous les Contrats brûlent, dettes et avantages compris. Rien ne suit après le combat.</li>
<li>Le passage sous 50 % se voit au tour suivant. S’il se soigne au-dessus, il ne revient pas en arrière.</li>
<li>Un même Contrat peut revenir et s’ajouter au premier.</li></ul></section>
<section class="b mes"><h2>Ce que donnent ces valeurs</h2><p>Un calcul, pas une partie. Un héros moyen à l’acte 4 a 104 PV et fait 64 dégâts par tour.</p>
<div class="tab"><table><tr><th>Façon de jouer</th><th>En se protégeant</th><th>En attaquant toujours</th></tr>
<tr><td>Tout signer</td><td>5 tours, 39 % des PV perdus</td><td>4,4 tours, 41 %</td></tr>
<tr><td>Signer seulement sous 50 %</td><td>7,6 tours, 32 %</td><td>5,9 tours, 49 %</td></tr>
<tr><td>Seulement le mana</td><td>6,4 tours, 38 %</td><td>5,4 tours, 48 %</td></tr>
<tr><td>Tout refuser</td><td>9,6 tours, 49 %</td><td>6,4 tours, 55 %</td></tr>
<tr><td>Seulement la force</td><td>7 tours, 65 %</td><td>5,2 tours, 59 %</td></tr>
<tr><th>Visé pour un boss</th><th colspan="2">5 à 8 tours, 25 à 50 %</th></tr></table></div>
<p class="note">Un héros faible perd de 53 à plus de 100 % de ses PV : tout refuser, ou signer mal, le tue. C’est le boss le plus dur des trois pour lui, et le point à surveiller en jeu.</p></section>`
};
const BOSS = [cerbere, juge, marchand];
