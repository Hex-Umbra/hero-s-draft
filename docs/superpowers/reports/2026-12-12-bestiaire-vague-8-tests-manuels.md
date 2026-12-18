# Vague 8 — `0.6.8` — le tier 4 — tests manuels

**Branche** : `feat/v0.6.8-bestiaire-tier-4` · **Compte rendu** : [2026-12-12-bestiaire-vague-8-compte-rendu.md](2026-12-12-bestiaire-vague-8-compte-rendu.md) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_8_tier_4_lourd_spec.md), §4 (les risques)
**Testé le** : le 12/12/2026, sur `3ac3e9fc`, dans le jeu, par le propriétaire ; les deux défauts de T14 corrigés en `543de063`
**Résultat** : 18 ✅ · 0 ❌ · 0 non testés (T1 à T18), validés par le propriétaire le 13/12. T14 l'est après la correction de ses deux défauts (les ombres, ci-dessous)

## À tester d'abord
<!-- du plus risqué au moins risqué -->

**Ce qui peut mal jouer sans rien lever : la cible du soutien** (risque 1, la tâche 2)
1. **T1** — Le Chaman choisit sa cible selon la règle : soin si un allié a perdu 25 % de ses PV, sinon Puissance, sinon Coup de bâton ; la règle sur la fiche.
2. **T2** — La cible meurt avant que le Chaman agisse : le médaillon passe à une autre, la pastille ne change pas, sans allié le tour est perdu.
3. **T3** — Élite et boss de l'acte 13 : aucune marque de soutien pendant la roulette du champion ; elles paraissent à l'arrêt de la couronne.

**La marque et l'état retenu** (risque 4)
4. **T4** — Chaman gelé : pastille et médaillon gris ; une carte en vol ou une boule de feu retient l'état : la marque ne saute pas avant la pastille.
5. **T5** — Le soin : jamais au-delà des PV max, aucune phase ne recule ; ni « +N » ni animation sur l'allié soigné.
6. **T6** — Le renfort : Puissance +19, fusion de deux renforts, une entrée par Chaman.
7. **T7** — L'agencement du médaillon : voisin large, couronne d'un champion voisin, deux Chamans sur un même allié, fiche ouverte, zone de survol.

**Les six ennemis**
8. **T8** — Le Docteur de la peste : trois effets, « +1 » gris, infobulle et fiche FR et EN.
9. **T9** — Les trois Élémentaires : la charge posée à chaque coup, la Décharge à 94.
10. **T10** — Le Chevalier spectral : le coup perçant passe l'Armure en entier.
11. **T11** — Le Chaman seul, deux Chamans seuls, le Chaman au boss : Coup de bâton, aucune marque.

**Les textes, les tirages, l'écran**
12. **T12** — Les phrases de l'infobulle et de la fiche, FR et EN ; la pastille « +N » gelée ; la marge du « +N » (à juger).
13. **T13** — Le tirage : jamais de tier 4 au combat normal de l'acte 15, ils sortent à l'acte 16 et à l'élite de l'acte 13.
14. **T14** — Les six dans l'arc aux actes 16 et 21 : sprites, ombres (celle du Chaman, celle de l'Élémentaire de foudre : à juger), noms, marque de tier.
15. **T15** — L'acte 21 (k = 1) : Gel 6, Foudre 5, Vulnérable et Faiblesse 3 tours.
16. **T16** — Le journal d'un combat avec un Chaman : aucun soin n'est compté.
17. **T17** — **À observer** : une Puissance de 99 tours passe à 98 (défaut antérieur à la vague).
18. **T18** — Les vingt-trois ennemis d'avant : rien ne change.

---

**Ce que la vague change, en bref.** Le jeu livre **le tier 4** : six ennemis (Élémentaire de feu, de givre, de foudre, Chevalier spectral, Chaman orc, Docteur de la peste), qui s'ouvrent à l'acte 16 (l'élite et le boss les lisent trois actes en avance, dès l'acte 13). Pour eux, le moteur apprend **le soutien** : une intention peut viser **un allié** (`ally`), le **soigner** (`heal`) ou lui **donner de la Puissance**. Le Chaman orc choisit sa cible **à l'annonce** (un allié ayant perdu au moins 25 % de ses PV : soin ; sinon le plus fort : Puissance ; sans allié : Coup de bâton), la **redésigne** à chaque écriture de l'état, et l'écran la montre par **un médaillon** (cœur rose pour le soin, flèche montante violette pour le renfort) à droite de la barre de PV de la cible. Une intention peut aussi porter **trois effets** : le Miasme du Docteur de la peste, deux pastilles puis une pastille de compte **« +1 »**. L'infobulle et la fiche **nomment la cible** ; la fiche du Chaman dit sa règle. Rien d'autre ne change : les vingt-trois ennemis d'avant, leurs valeurs, leurs sprites, le héros, les cartes.

**Déjà essayé, et ce qui ne l'a pas été — à lire avant de commencer.** Les tâches 1 à 8 n'ont joué que des tests automatiques (2 188 au total, `dart analyze` propre) et des revues de code : **rien de l'écran n'a été vu dans le jeu lancé** — ni la marque du soutien, ni le « +N », ni les six sprites en combat, ni les ombres. Aucun ennemi livré avant la vague n'était un soutien : la marque et le « +1 » n'ont jamais paru à l'écran. Les valeurs chiffrées ci-dessous sont **calculées** par les formules du jeu (le prix de base, le partage du budget, `effectiveEffect`) et relues dans les six fichiers ; une seule n'a pas été sortie de `effectiveEffect` : la **Brûlure 6** de l'Élémentaire de feu (famille douce, 2 × racine de 9,4, environ 6) — à confirmer à l'écran. À l'arrondi près (une unité), jamais vues à l'écran.

## Repères communs

- **Menu de debug.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug) ; rien n'y est sauvegardé ; sa poignée violette, marquée « DEBUG », est au bord gauche de l'écran, à mi-hauteur. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche. **Le menu ne change pas** dans cette vague : aucun bouton neuf.
- **Les onglets.** Sur la carte : « Heros » (« PV max », « Mana max », « Puissance », « Niveau (stat brute) », « XP … », « Gagner un niveau (ouvre le draft) »), « Run » (« Or », **« Acte (sans regenerer la carte) »**, « Niveau de run », « Cartes par tour », « Main max », **« Acte suivant (regenere la carte) »**), « Deck » (« Ajouter une carte »), « Reliques », **« Journal »**. **En combat**, deux onglets : **« Combat »** et **« Journal »**. Dans « Combat » : « Statistiques du heros » (« PV (max N) », « Mana », « Armure », validés par Entrée ; « Soin complet », « Mana plein ») ; « Ennemis (N) », **une ligne par ennemi**, « N. <nom> (PV/PV max) » avec **un champ de PV** (`setEnemyHp`, validé par Entrée), « 0 PV », et « Passer le seuil (N PV) » pour un ennemi à phase ; « Faire apparaitre » (`spawnEnemy`), un bouton « + <nom> (tier N) » par ennemi du jeu, **ajouté à droite**, six au plus ; « Tous les ennemis a 0 PV » ; « Gagner le combat » ; « Perdre le combat » ; « Sauter la phase ennemie » ; « Bonus (languette de gauche) » ; « Charges ».
- **Les six ennemis au debug** : « + Chaman orc (tier 4) », « + Docteur de la peste (tier 4) », « + Élémentaire de feu (tier 4) », « + Élémentaire de givre (tier 4) », « + Élémentaire de foudre (tier 4) », « + Chevalier spectral (tier 4) ». Pour un allié quelconque du Chaman : « + Ogre bourrin (tier 2) » ou tout autre bouton du catalogue (vérifier le tier dans le bouton).
- **La situation C16** (le combat normal de l'acte 16, servie à presque tous les tests) : une RUN DEBUG ; « Heros » : « PV max » à 999 ; « Run » : « Cartes par tour » et « Main max » à 10, **« Acte (sans regenerer la carte) » à 16** — **avant** d'entrer au combat, le budget se lit à l'entrée du nœud ; entrer dans le **premier nœud de combat normal** ; dans « Combat » : « Soin complet ». **Vider la rangée** : faire apparaître d'abord les ennemis voulus, puis « 0 PV » sur ceux d'origine, un à un, et sur chaque entrant de la réserve ; si le plateau a six ennemis, en retirer un avant ; ne jamais tuer le dernier ennemi (le combat est gagné). « Armure » se règle au champ pendant le tour du héros et tient jusqu'au début de son tour suivant. **« Faire apparaitre » donne à chaque ennemi la part d'un ennemi seul au budget du nœud** : les valeurs de ce cahier sont à ce régime.
- **Le budget de l'acte** (normal / élite ×1,5 / boss ×2) : acte 13 **700** / 1 050 / 1 400 (m 6,2 au normal, 9,3 à l'élite) ; acte 15 **810** ; acte 16 **865** / 1 297,5 / 1 730 (m 9,4 au normal, 14,1 à l'élite) ; acte 21 **1 140**. L'élite lit le tier trois actes en avance : à l'acte 13 elle tire comme si l'acte était le 16 ; le boss de même. Le budget du combat en cours est écrit dans l'onglet « Journal ».
- **Les valeurs à l'acte 16, combat normal, ennemi apparu seul (m 9,4), à 1 près** : **Chaman orc 395 PV**, Coup de bâton **85**, soin **113**, Puissance donnée **+19** · **Docteur de la peste 432 PV**, Miasme **94** (+ Vulnérable 1, Faiblesse 1, deux tours chacun), Canne **122** · **Élémentaire de feu 526 PV**, Poing ardent **113** (+ Brûlure 6), Brasier **150** (+ Brûlure 6) · **Élémentaire de givre 658 PV**, **94** / **132** + Gel **5** · **Élémentaire de foudre 451 PV**, Éclair **132**, Décharge **94** + Foudre **4** · **Chevalier spectral 564 PV**, Frappe **113**, Fauche **150** (perçant 100 %). Les statuts « doux » (Gel, Foudre, durées) sont inchangés à l'acte 16 (k = 0 au tier 4 ouvert).
- **Le Chaman à l'élite et au combat de l'acte 13 / 16** : élite de l'acte 13 (m 9,3, ratio d'attaque 0,8), **escorte** : soin **112**, renfort **+15** ; **champion** (après la croissance, ×1,5) : soin **167**, renfort **+22**. Élite de l'acte 16 (m 14,1) : escorte soin **169**, +**23** ; champion soin **254**, +**34**.
- **L'élite à champion** (situation **E**, comme à la vague 7) : une RUN DEBUG ; « PV max » à 999 ; « Acte (sans regenerer la carte) » à **13** ; aller jusqu'à un nœud d'élite (« Gagner le combat » à chaque nœud de combat d'avant) et l'ouvrir. Le déroulé de la sélection est celui de la vague 7 (roulette de 0,8 s à 3,02 s, échange jusqu'à 4,60 s, croissance jusqu'à 5,30 s, main à 5,80 s ; sans échange 4,80 s ; seul 2,58 s). Aucune ouverture ne garantit un Chaman : plusieurs élites, « Acte suivant (regenere la carte) » pour en tirer une autre, puis « Acte » à 13 de nouveau.
- **Où voir un texte.** **Infobulle** : survol de la pastille d'intention d'un ennemi au plateau. **Fiche** : clic (appui long au toucher) sur l'ennemi, sous le libellé de l'intention. **Pastille « +N »** : au plateau et dans la fiche. Les deux langues : changer la langue de l'application (accueil, réglages) et relire.
- **Plateformes** : l'application Windows s'ouvre maximisée ; Smart App Control peut bloquer l'exécutable : noter alors « Windows non testé » et lire le jeu dans le build web (Chrome, F11 pour le 1080p). Les émojis de statut du héros s'y affichent en carrés (connu).

---

## T1 — Le Chaman choisit sa cible selon la règle ; la règle sur la fiche
*(A1 à A10, B239, B240, B268 ; risque 1)*
- **Atteindre la situation** : **C16**. Vider la rangée avec, un par un : « + Chaman orc (tier 4) », « + Ogre bourrin (tier 2) » (allié 1), « + Slime (tier 1) » (allié 2). Lire dans la ligne de chaque ennemi les PV max. Un allié a perdu **au moins 25 %** quand ses PV sont **à 75 % de son maximum ou moins**.
- **Faire** : **(c)** d'abord, seul : « 0 PV » sur les deux alliés (ne pas tuer le Chaman), relire la pastille. **Puis** (rétablir deux alliés) : **(b)** tous les alliés à plein (« Soin complet » ne les soigne pas : champ de PV de chaque ligne), lire la pastille du Chaman. **(a)** régler le champ de PV d'**un allié** à moins de 75 % de son max ; **lire la pastille aussitôt** (elle ne change pas : `setEnemyHp` ne réannonce pas, B171), **puis finir le tour** : à la phase suivante, l'annonce est refaite. **Seuil** : sur un autre allié, PV à 76 % du max, finir le tour ; à 75 %, finir le tour. **Égalité** : deux alliés qui frappent pareil (deux Gobelins), aucun blessé : le renfort va à celui de gauche. **Fiche** : ouvrir la fiche du Chaman, FR puis EN.
- **Attendu** : **(b)** pastille flèche montante violette « **+19** » ; un médaillon violet sur l'allié qui frappe le plus fort (l'Ogre, avant le Slime) ; le Chaman le renforce. **(a)** à l'annonce suivante : pastille cœur rose « **+113** » ; le médaillon rose est sur **l'allié le plus blessé** ; à la phase ennemie il est soigné de 113 (borné à ses PV max, T5). **Seuil** : 76 % → pas de soin (renfort) ; 75 % → soin. **(c)** seul : pastille Coup de bâton « **85** » (attaque), **aucun médaillon**, le coup tombe sur le héros. **Fiche FR** : « Soigne l'allié le plus blessé, s'il a perdu au moins 25 % de ses PV ; sinon, Puissance +19 à l'allié qui frappe le plus fort ; sans allié, Coup de bâton 85. » **Fiche EN** : « Heals the most wounded ally, if it has lost at least 25% of its HP; otherwise, Might +19 to the ally that hits hardest; with no ally, Staff Strike 85. »
- **Ne doit pas changer** : une intention annoncée ne se réécrit pas quand on règle un champ de PV (B171) ; l'ordre de la phase ennemie (de gauche à droite).
- **Résultat** : ✅

## T2 — La cible meurt avant que le Chaman agisse
*(A11 à A14, B171, B239 ; risque 1 : la tâche à risque de la partie 1)*
- **Atteindre la situation** : **C16**, un Chaman, deux alliés (Ogre bourrin, Slime) ; la pastille du Chaman au soin ou au renfort, son médaillon sur un allié X.
- **Faire** : (a) tuer X **au tour du héros** (une carte de dégâts, ou « 0 PV » sur sa ligne) ; lire la pastille et le médaillon aussitôt ; finir le tour. (b) Refaire par le **Feu** ou le **Poison** du début de phase : poser une charge de Feu sur X (« Charges », « +1 » sur la ligne de X) avec peu de PV, finir le tour. (c) Tuer **le dernier allié** : lire le médaillon, l'infobulle de la pastille du Chaman (FR et EN), finir le tour. (d) Avec un Chaman **sans cible** (tous les alliés partis, un seul Coup de bâton annoncé ou aucun), faire entrer un ennemi : « + Slime » au debug, ou la réserve ; lire. (e) Un allié **invoqué** (un Nécromancien dans la rangée) avant l'action du Chaman.
- **Attendu** : (a) **le médaillon passe aussitôt à l'autre allié** ; **la pastille ne change pas** (B171 : même icône, même valeur) ; le Chaman **joue l'intention annoncée sur la nouvelle cible**, même si le seuil de 25 % n'est plus atteint pour elle. (b) idem. (c) **le médaillon disparaît** ; l'infobulle FR « À son tour, Chaman orc n'aura plus d'allié à soutenir. » / EN « On its turn, Orc Shaman will have no ally left to support. » ; **le tour du Chaman est perdu** (aucun effet, aucun coup sur le héros, aucun texte flottant). (d) l'allié entré (réserve, debug ou invoqué) **devient la cible** à l'écriture de l'état suivante : le médaillon se pose sur lui. (e) idem. Jamais d'erreur, jamais un Chaman qui soigne un cadavre ni un allié à 0 PV.
- **Ne doit pas changer** : la mort d'un ennemi ordinaire ; la mort différée d'un invoqué ; les récompenses de sa part.
- **Résultat** : ✅

## T3 — Élite et boss de l'acte 13 : aucune marque de soutien pendant la roulette du champion
*(A21, B240 ; risque 4 : « la roulette du champion se trahit »)*
- **Atteindre la situation** : **E** (acte **13**). Il faut une élite qui contient **un Chaman** (non garanti : plusieurs élites ; sinon « non vu »). Filmer l'ouverture.
- **Faire** : sans toucher, regarder la roulette (0,8 s à 3,02 s) et l'arrêt. Ensuite, observer la composition. Pendant la roulette, ouvrir le tiroir « Combat » : les lignes disent les ennemis (le Chaman y est nommé).
- **Attendu** : **pendant toute la roulette, aucun médaillon de soutien sur personne** (ni sur le champion, ni sur un autre) : une marque sur un ennemi se lirait comme un indice du champion. **Les marques paraissent à l'instant où la couronne s'arrête** sur le champion (3,02 s), avant l'échange et la croissance ; **jamais avant**. Si le champion est la cible d'un Chaman, **sa couronne et le médaillon restent lisibles côte à côte**. Pendant la sélection, la pastille du Chaman et la barre sont celles de l'escorte (soin **112**, renfort **+15** à l'acte 13) ; à la croissance, **les vraies** : soin **167**, renfort **+22** pour un Chaman champion. L'élite de l'acte 16 : escorte **169** / **+23**, champion **254** / **+34**.
- **Ne doit pas changer** : la roulette, l'échange, la croissance, la garde de la main (T1 de la vague 7) ; le boss et le combat normal : aucune sélection.
- **Résultat** : ✅

## T4 — Chaman gelé ; une carte en vol ou une boule de feu qui retient l'état
*(A20, B240 ; risque 4)*
- **Atteindre la situation** : **C16**, un Chaman, un allié ; un moyen de geler (une carte de Gel du Deck : « Ajouter une carte », ou l'effet d'un Slime de givre déjà posé : « Bonus » ne suffit pas, il pose sur le héros). Sinon : « Charges », ligne du Chaman, « Gel » si le bouton existe.
- **Faire** : (a) geler le Chaman ; lire sa pastille et le médaillon de la cible. Dégeler (finir le tour). (b) Sans geler : jouer **une carte vers l'allié** ou lancer **une boule de feu** (une carte à animation longue), et regarder la pastille du Chaman et le médaillon **pendant l'animation**. (c) Chaman sans cible : lire.
- **Attendu** : (a) pastille **barrée grise** et médaillon **gris** (anneau et icône) ; dégelé, **la couleur revient** (rose ou violet). (b) **le médaillon ne saute pas avant la pastille** : il suit l'état appliqué à l'écran, pas celui du contrôleur (une pastille encore montrée garde son médaillon d'avant, jusqu'à la fin de l'animation). (c) sans cible, aucune marque.
- **Ne doit pas changer** : la pastille barrée d'un autre ennemi gelé ; les infobulles.
- **Résultat** : ✅

## T5 — Le soin : plafond, phases, rendu
*(A11, A12, B240, B248 ; risque 1)*
- **Atteindre la situation** : **C16**, un Chaman, un allié blessé (T1 a). Pour la phase : « + Ogre bourrin (tier 2) » ou la Gargouille animée (un ennemi à phases), son champ de PV juste au-dessus du seuil de phase (« Passer le seuil (N PV) » donne le seuil).
- **Faire** : (a) l'allié à 80 % de ses PV max, le Chaman annonce un soin : finir le tour ; lire ses PV. (b) Allié à phases sous 50 % (phase deux déjà jouée, « Passer le seuil ») : laisser le Chaman le soigner **au-dessus du seuil** ; regarder la phase. (c) L'allié soigné : son, icône, texte flottant.
- **Attendu** : (a) **le soin ne dépasse jamais les PV max** de la cible (113 ou moins). (b) **la phase de l'allié ne recule pas** (pas d'encoche, pas d'icône de phase qui s'inverse) ; ses PV remontent seulement. (c) le **son de soin** sur l'allié ; **aucune animation ni « +113 » au-dessus de l'allié** (B248) ; seule la barre se remplit.
- **Ne doit pas changer** : le vol de vie de l'Orc ou d'un Vampire : toujours « tel qu'écrit » ; les phases d'un ennemi non soigné.
- **Résultat** : ✅

## T6 — Le renfort : Puissance +19, fusion, une entrée par Chaman
*(A15, B210, B240 ; risque 2 : le renfort lu doux, +2 au lieu de +19)*
- **Atteindre la situation** : **C16**, un Chaman, un allié qui frappe fort (« + Ogre bourrin (tier 2) »), personne de blessé ; lire la frappe de l'allié avant.
- **Faire** : (a) finir le tour ; lire la ligne de statuts de l'allié et sa pastille d'attaque. (b) Un second tour : le Chaman renforce de nouveau ; relire. (c) **Deux Chamans** sur le même allié (la rangée : deux Chamans et lui) : un tour, lire ses statuts. (d) Inspecter la fiche de l'allié.
- **Attendu** : (a) **+19 de Puissance** : l'allié montre **une icône de Puissance** dans sa ligne de statuts, **à part de la sienne** s'il en a une ; **les coups de l'allié montent de 19** (la pastille d'attaque passe de N à N + 19, ou N + 19 × son multiplicateur). (b) **deux renforts du même Chaman fusionnent en une entrée** (+38). (c) **deux Chamans donnent deux entrées, une par source**. (d) la Puissance du renfort est **permanente** (durée 99, rien à l'écran) : voir T17 pour le défaut connu.
- **Ne doit pas changer** : la Puissance que l'Orc se donne (+2 doux : « Orc » à l'acte 16 se lit comme avant) ; la Puissance de la meute du Rat alpha (fixe).
- **Résultat** : ✅

## T7 — L'agencement du médaillon : voisin large, couronne d'un champion, deux Chamans, fiche ouverte
*(A19, B266 ; risque 4 : « à cinq ennemis, le médaillon touche le voisin »)*
- **Atteindre la situation** : **C16** (ou une élite à champion à l'acte 13 pour le cas de la couronne). Vider la rangée, puis faire apparaître **cinq ennemis** : un Chaman, sa cible, **un voisin large** (« + Ogre bourrin (tier 2) » à droite de la cible), un autre ennemi.
- **Faire** : (a) **voisin large** : regarder le médaillon, à droite de la barre de PV de la cible, à mi-hauteur, collé au voisin. (b) **la couronne d'un champion voisin à sa droite** (chevauchement à regarder) : le cas sort d'une élite de l'acte 13 : à saisir. (c) **deux Chamans sur un même allié** : lire les deux médaillons. (d) **Fiche ouverte** sur la cible (clic) : regarder les médaillons. (e) **Survol et toucher** : amener le pointeur sur le médaillon, cliquer dessus.
- **Attendu** : (a) le médaillon est lisible ; s'il chevauche un coin du voisin, le noter (à juger). (b) **il ne recouvre ni la couronne, ni la barre, ni les pastilles du champion voisin** ; sinon le noter (chevauchement connu, au compte rendu). (c) **deux médaillons côte à côte vers la droite, dans l'ordre du plateau**, l'écart de **2 px de référence** (un pas de 36). (d) **les médaillons suivent l'agrandissement de la cible** (fiche ouverte : la pile d'ornements est retirée de la cible, les médaillons suivent la forme grandie, ou se retirent avec elle). (e) **le médaillon prolonge la zone de la cible** : survol et clic dessus agissent sur la cible (contour, fiche), **pas sur le voisin**.
- **Ne doit pas changer** : la pile d'ornements d'un ennemi sans soutien ; la couronne d'un champion sans médaillon.
- **Résultat** : ✅

## T8 — Le Docteur de la peste : trois effets, « +1 » gris, infobulle et fiche
*(A15, A22, B243, B244, B267, B268 ; risque 3 : « la phrase perd ses deux altérations »)*
- **Atteindre la situation** : **C16** ; Vider la rangée avec « + Docteur de la peste (tier 4) » seul ; PV du héros à 999 ; lire son annonce (plusieurs tours : il alterne Miasme et Canne).
- **Faire** : (a) lire les pastilles du **Miasme** au plateau ; (b) **survoler** « +1 » ; (c) lire l'infobulle (FR, puis EN) ; (d) ouvrir la **fiche** (FR, puis EN) ; (e) finir le tour ; lire les statuts du héros, sur deux tours ; (f) **geler** le Docteur (T4), relire la pastille « +1 » ; (g) lire la Canne (l'autre intention).
- **Attendu** : (a) **deux pastilles puis « +1 » gris**, sans icône, **de la hauteur des autres**, fond sombre, liseré et texte gris `#BDBDBD` : l'attaque **94** puis Vulnérable **1**, puis « +1 » (la Faiblesse 1). (b) le survol de « +1 » **ouvre l'infobulle de l'intention**. (c) **FR** : « À son tour, Docteur de la peste attaquera le héros pour 94 dégâts et lui posera 1 Vulnérable et 1 Faiblesse. » **EN** : « On its turn, Plague Doctor will attack the hero for 94 damage and apply 1 Vulnerable and 1 Weakness. » (d) fiche : deux pastilles puis « +1 » **de la même hauteur**, et la phrase sans « À son tour » : FR « Attaquera le héros pour 94 dégâts et lui posera 1 Vulnérable et 1 Faiblesse. » EN « Will attack the hero for 94 damage and apply 1 Vulnerable and 1 Weakness. » (e) le héros reçoit **94 de dégâts** (moins l'Armure), puis **Vulnérable 1 et Faiblesse 1, deux tours chacun**, **le coup d'abord**. (f) gelé : « +1 » **grisé** comme les autres pastilles barrées. (g) **Canne 122**.
- **Ne doit pas changer** : les ennemis à deux effets (un Squelette, une Araignée) gardent leurs pastilles et leur phrase.
- **Résultat** : ✅

## T9 — Les trois Élémentaires : la charge posée à chaque coup
*(B5, B242, B243 ; la dose de la charge est celle de la pastille)*
- **Atteindre la situation** : **C16** ; Vider la rangée, puis, un par un : « + Élémentaire de feu (tier 4) », « + Élémentaire de givre (tier 4) », « + Élémentaire de foudre (tier 4) » ; PV du héros à 999 ; « Armure » à 0 ; quelques tours chacun.
- **Faire** : lire les PV et les pastilles de chaque ; finir le tour ; lire **le coup reçu** et **la charge posée sur le héros** (valeur, icône) ; refaire pour l'autre intention.
- **Attendu** (à 1 près) : **Feu** 526 PV : Poing ardent **113** + Brûlure **6**, Brasier **150** + Brûlure **6** (2 × √9,4 ≈ 6,13, famille amortie). **Givre** 658 PV : **94** / **132** + Gel **5**. **Foudre** 451 PV : Éclair **132**, Décharge **94** + Foudre **4** — **la Décharge se joue à 94, non à 132**. **Chaque coup applique sa charge au héros** ; l'icône et la valeur de la pastille sont ceux du statut posé. Ni Chaman ni médaillon.
- **Ne doit pas changer** : les Slimes de givre et de braise (leur riposte et leurs charges) ; l'explosion de Feu (tranches) comme avant.
- **Résultat** : ✅

## T10 — Le Chevalier spectral : le coup perçant passe l'Armure en entier
*(B5, B248 ; perçant 100)*
- **Atteindre la situation** : **C16** ; « + Chevalier spectral (tier 4) » seul ; PV du héros à 999 ; « Armure » à 100 pendant le tour du héros.
- **Faire** : lire les pastilles et l'infobulle de la Fauche ; finir le tour ; lire l'Armure et les PV du héros ; regarder le col du Chevalier.
- **Attendu** : Frappe **113**, Fauche **150** ; **le coup perçant ignore l'Armure** : l'Armure de 100 **ne baisse pas**, les PV perdent **le total** (150) ; une **infobulle de coup perçant** s'affiche sur la pastille ; **le col est vide, sans flamme** (B248). Les deux intentions s'enchaînent comme dans la fiche.
- **Ne doit pas changer** : l'Attaque perçante du Chevalier déchu (« −33 » rouge, aucun bleu) ; la rune *Perforant* du héros ; l'Armure encaisse un coup ordinaire.
- **Résultat** : ✅

## T11 — Le Chaman seul, deux Chamans seuls, le Chaman au boss
*(A9, A10 ; B180 : le repli nommé)*
- **Atteindre la situation** : (a) **C16**, « + Chaman orc (tier 4) » seul. (b) Vider la rangée avec **deux Chamans** seuls. (c) Le **boss** : « Acte » à **13**, aller au nœud de boss de la carte (une dizaine de nœuds, « Gagner le combat » à chacun) ; ses entrants se lisent au debug ; si le boss n'est pas un Chaman, vider la rangée et « + Chaman orc » seul à ce nœud ; refaire sur plusieurs boss si le temps le permet.
- **Faire** : lire les pastilles ; finir deux tours ; regarder le plateau.
- **Attendu** : (a) **Coup de bâton, à chaque tour**, aucun médaillon, le coup tombe sur le héros ; sa valeur est celle de **tout le budget** du nœud. (b) **deux Chamans seuls n'ont pas de cible** (A9 : un soutien ne vise jamais un soutien) : **chacun joue son Coup de bâton**, **aucune marque**, **un Chaman ne soigne jamais un autre soutien**. (c) **boss** : **un Chaman seul**, **Coup de bâton à chaque tour**, **aucune marque**, aucune sélection, la main revient tout de suite ; le boss paie deux fois (T8 de la vague 7).
- **Ne doit pas changer** : le boss reste seul ; la récompense de boss ; le tier du boss à l'acte 1 (tier 1 seul).
- **Résultat** : ✅

## T12 — Les phrases de l'infobulle et de la fiche, FR et EN ; la pastille « +N » gelée ; sa marge (à juger)
*(A23, A24, A27, B267, B268)*
- **Atteindre la situation** : **C16**, un Chaman, un **Ogre bourrin** (allié, nom lisible), un Slime ; faire passer le Chaman du soin au renfort et à l'état sans cible (T1, T2).
- **Faire** : à chaque état, lire **l'infobulle** (survol de la pastille) puis **la fiche**, en FR puis en EN ; **changer la cible** (la tuer, ou la blesser puis finir le tour) et relire la phrase sans rouvrir ; geler le Chaman (T4), regarder la pastille de soin et un Docteur gelé (T8 f).
- **Attendu** : **Infobulle**, soin avec cible : FR « À son tour, Chaman orc soignera Ogre bourrin de 113 PV. » · EN « On its turn, Orc Shaman will heal Ogre bourrin for 113 HP. » ; renfort : FR « À son tour, Chaman orc donnera 19 de Puissance à Ogre bourrin. » · EN « On its turn, Orc Shaman will give Ogre bourrin 19 Might. » ; sans cible : FR « À son tour, Chaman orc n'aura plus d'allié à soutenir. » · EN « On its turn, Orc Shaman will have no ally left to support. » **Fiche** : FR « Soignera Ogre bourrin de 113 PV. » / « Donnera 19 de Puissance à Ogre bourrin. » / « N'aura plus d'allié à soutenir. » · EN « Will heal Ogre bourrin for 113 HP. » / « Will give Ogre bourrin 19 Might. » / « Will have no ally left to support. ». **La cible est nommée par son nom nu** ; **la phrase suit la cible quand elle change**. Le « +N » **gelé** est en gris `white38` comme les pastilles barrées. **À juger (le propriétaire)** : la **marge** du « +N » (`pipCountPadX` à 10, comme la maquette) : trop serré, trop large ? la couleur du « +N » gelé.
- **Ne doit pas changer** : les phrases d'un ennemi à un ou deux effets (attaque, bouclier, invocation, vol de vie).
- **Résultat** : ✅

## T13 — Le tirage : jamais de tier 4 au combat normal de l'acte 15, ils sortent à l'acte 16 et à l'élite de l'acte 13
*(B11 ; un tier ne s'ouvre pas avant son acte)*
- **Atteindre la situation** : une RUN DEBUG ; (a) « Acte » à **15**, **dix combats normaux** (« Gagner le combat » entre deux) ; (b) « Acte » à **16**, dix à vingt combats normaux ; (c) « Acte » à **13**, **élites** (E) et **boss**.
- **Faire** : à chaque ouverture, noter les noms des ennemis (la liste du tiroir « Combat », réserve comprise : « Gagner le combat » libère la réserve).
- **Attendu** : (a) **jamais un ennemi du tier 4** au combat normal de l'acte 15 (l'élite et le boss de l'acte 15, qui lisent l'acte 18, peuvent en tirer). (b) à l'acte 16 **ils sortent** (au fil des combats, un tier qui s'ouvre est d'abord rare) ; une composition se remplit **toujours ses places** (un plateau n'est jamais à moitié vide). (c) à l'acte 13, **l'élite et le boss** lisent le tier 4 en avance : ils en tirent ; le **combat normal** de l'acte 13 n'en tire jamais.
- **Ne doit pas changer** : les tiers 1 à 3 aux actes 1 à 15 (T23 de la vague 7).
- **Résultat** : ✅

## T14 — Les six dans l'arc, aux actes 16 et 21 : sprites, ombres, noms, marque de tier
*(B8, B198 ; les ombres à juger)*
- **Atteindre la situation** : **C16** puis, la fois suivante, « Acte » à **21** ; « + … (tier 4) » : les six, deux ou trois à la fois ; compléter jusqu'à six.
- **Faire** : regarder chaque sprite de près (plein écran 1080p), l'ombre, les pieds, la marque du tier ; lire les noms **en FR puis en EN** ; lire l'ordre des intentions de chacun dans la fiche ; lire les noms des intentions.
- **Attendu** : **sprite net**, sans bordure parasite, **ombre alignée sous les pieds** ; la **marque du tier 4** (un cran de plus que le tier 3) sur la carte et sur la fiche. **Noms FR** : Élémentaire de feu, Élémentaire de givre, Élémentaire de foudre, Chevalier spectral, Chaman orc, Docteur de la peste. **EN** : Fire Elemental, Frost Elemental, Lightning Elemental, Spectral Knight, Orc Shaman, Plague Doctor. **L'ordre des intentions est celui de la fiche** ; **seul le Coup de bâton porte un nom** (Staff Strike en EN) : les autres intentions portent le libellé de leur genre (« Attaque », « Soin »…). **À juger (le propriétaire)** : **l'ombre du Chaman** n'a **qu'un pied** (comme le Zombie et la Faucheuse) : lisible ? **l'ombre de l'Élémentaire de foudre est décalée** parce qu'il flotte : acceptable ?
- **Ne doit pas changer** : les sprites, ombres et tailles des vingt-trois ennemis d'avant ; la marque des tiers 1 à 3.
- **Résultat** : ✅

## T15 — L'acte 21 : les valeurs à k = 1
*(B203, B210 ; les statuts « doux » gagnent +k au tier ouvert)*
- **Atteindre la situation** : « Acte » à **21** (budget 1 140), un combat normal ; Vider la rangée avec, un par un, un Élémentaire de givre, un Élémentaire de foudre, le Docteur de la peste, le Chaman ; PV du héros à 999.
- **Faire** : lire les pastilles et les statuts posés sur le héros, valeur et durée ; relire le Chaman (soin, Puissance, Coup de bâton).
- **Attendu** : **Gel 6** (Givre), **Foudre 5** (Foudre), **Vulnérable et Faiblesse 3 tours** (Docteur : la valeur reste 1, la durée gagne k) ; les dégâts, les PV, le soin et la Puissance du Chaman **suivent m** (plus que ceux de l'acte 16 : lire un Chaman, noter ses PV). **La durée de la Brûlure ne grandit pas.**
- **Ne doit pas changer** : les valeurs de l'acte 16 (relire une fois après) ; un ennemi du tier le plus ouvert garde k = 0 à son acte d'ouverture.
- **Résultat** : ✅

## T16 — Le journal d'un combat avec un Chaman : aucun soin n'est compté
*(le journal ne compte que les PV perdus, comme le vol de vie)*
- **Atteindre la situation** : **C16**, « Chaman orc », un allié blessé (T1 a) ; plusieurs soins joués ; ensuite « Gagner le combat », passer les récompenses, **retour sur la carte**, onglet « Journal ».
- **Faire** : lire la ligne du combat dans le tableau de l'acte 16 (usure, pic, PV perdus), et, dans le journal écrit (build Windows : `run_journal/run_<date>_<héros>.jsonl`, ou la console web), l'événement du combat.
- **Attendu** : **aucun soin n'est compté** : aucune ligne n'a de « PV soignés » ou de PV regagnés ; les PV perdus des ennemis ne reculent pas parce qu'un Chaman les a soignés ; le journal ressemble à celui d'un combat sans soin.
- **Ne doit pas changer** : les cellules du journal d'avant (pic, usure brute, PV payés, durée) et l'alerte des tours d'élite.
- **Résultat** : ✅

## T17 — À observer : une Puissance de 99 tours passe à 98
*(défaut **connu, antérieur à la vague** : `tickStatuses` n'épargne pas la durée 99 ; ce n'est pas un défaut de la vague)*
- **Atteindre la situation** : **C16**, un Chaman et un allié (T6) ; ou un Orc qui se donne sa Puissance (à l'acte 6 ou après).
- **Faire** : après un renfort, lire la durée de la Puissance dans la fiche de l'allié (ou sur l'infobulle de l'icône), puis finir un tour et relire.
- **Attendu** : la Puissance est **permanente** (99) ; **au tour suivant elle indique 98**, puis 97 : un bug ancien (la durée 99 n'est pas protégée) que la vague laisse, au compte rendu et à la file. **À noter seulement** : l'effet (la Puissance reste active, tant que la durée n'est pas à 0) ; ne pas l'inscrire en défaut de la vague.
- **Ne doit pas changer** : le montant de la Puissance (+19 ne baisse pas).
- **Résultat** : ✅

## T18 — Les vingt-trois ennemis d'avant : rien ne change
*(la non-régression de l'écran : pastilles, fiches, tirages des actes 1 à 15)*
- **Atteindre la situation** : une RUN DEBUG neuve, l'acte 1 ; jouer **un acte entier** (combats normaux, élite, boss) ; puis « Acte » à 6, 11 et 15 : un combat normal chacun.
- **Faire** : lire les pastilles (attaque, bouclier, Poison, Gel, Feu, invocation, vol de vie), une ou deux fiches, la phase ennemie ; faire une élite à champion (E) : la sélection se joue comme à la vague 7.
- **Attendu** : **rien ne change** : mêmes pastilles, mêmes valeurs qu'à `0.6.7`, mêmes fiches (aucun « +N » sur un ennemi à deux effets, aucun médaillon sans Chaman), mêmes tirages ; **aucun tier 4** avant l'acte 16 (T13).
- **Ne doit pas changer** : tout ce qui suit.
- **Résultat** : ✅

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Le combat normal à m = 1** : les intentions, l'ordre de la phase ennemie (de gauche à droite), ses délais, le tirage en fin de phase, l'arrêt à la mort du héros.
- **Les intentions annoncées** : une intention annoncée ne change pas quand on blesse, tue ou soigne (B171) ; la cible du soutien se redésigne, la pastille pas.
- **L'invocation et la meute** : la règle du Nécromancien, la meute de l'alpha (sa Puissance de meute fixe).
- **Le chemin des dégâts reçus par le héros** : un coup ordinaire entame l'Armure puis les PV ; *Ferveur* ; le Brise-armure du Voleur ; la rune *Perforant* ; l'Attaque perçante du Chevalier déchu.
- **Le chemin des cartes du héros** : rien de ce que fait une carte, une signature, une relique ou un passif ne change ; le héros ne change jamais de sprite.
- **Les phases et les sprites d'ennemis** : l'Ogre et la Gargouille changent de phase sous 50 % de leurs PV (encoche, cri, icône) ; les vingt-trois ennemis d'avant, leurs sprites, ombres et tailles.
- **La sélection du champion** : la roulette, l'échange, la croissance, la garde de la main : comme à la vague 7 (T1 à T14 de ce fichier-là).
- **La mise en scène hors soutien** : l'arc, la pile d'ornements, la fiche agrandie sur place, la main, la marque de tier, les textes flottants.
- **Le héros** : sa barre, sa fiche (« Niv. N »), les coups reçus.
- **L'économie** : l'XP et l'or d'un combat suivent son budget (28 à l'acte 1, etc.) ; les récompenses de carte et de relique.
- **Le menu de debug** : absent d'une run normale (la poignée dit « JOURNAL ») ; **aucun bouton neuf** dans cette vague ; ses boutons d'avant.
- **Le chargement et l'éditeur de contenu** : le jeu démarre sans faute (vingt-neuf fichiers d'ennemis, dont les six neufs) ; l'éditeur ouvre un Chaman et un Docteur sans perdre leur `select` ni leur troisième effet.
- **Les autres écrans** : accueil, sélection du héros, carte du monde, boutique, événement, repos, deck, forge, dictionnaire.
- **La sauvegarde** : aucune sauvegarde en combat ; la reprise d'une run sur la carte.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| 1 | T14 | L'ombre du Chaman orc est sous son pied gauche, celui d'appui, plutôt qu'au milieu du sprite | mineure | `543de063` : l'ellipse posée sur l'empreinte des deux pieds, centrée sous le corps |
| 2 | T14 | L'Élémentaire de foudre flotte : il n'a pas besoin d'ombre | mineure | `543de063` : son calque Ombre vidé, comme le Corbeau |
