# Vague 9 — `0.6.9` — le tier 5 — tests manuels

**Branche** : `feat/v0.6.9-bestiaire-tier-5` · **Compte rendu** : [2026-12-15-bestiaire-vague-9-compte-rendu.md](2026-12-15-bestiaire-vague-9-compte-rendu.md) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantier_bestiaire/spec/vague_9_tier_5_lourd_spec.md), §4 (les risques)
**Testé le** : <JJ/MM/AAAA>, sur `<sha>`, sur Windows (`flutter run -d windows`)
**Résultat** : <K> ✅ · <L> ❌ · <M> non testés (T1 à T17)

## À tester d'abord
<!-- du plus risqué au moins risqué -->

**La marque et la fin du combat** (le risque de la partie 1)
1. **T1** — Mourir sous la marque : écran de mort, ni bannière ni récompense, même avec un dernier ennemi en feu. *Ce test finit la run.*
2. **T2** — La marque d'un vrai Cavalier : pose, languette, médaillon, compte à rebours.
3. **T3** — Le coup, avant la phase ennemie ; l'Armure qui l'absorbe.
4. **T4** — Le poseur mort avant le coup ; deux marques le même soir.
5. **T5** — Ce que l'état du Cavalier change : un renfort, une Faiblesse.

**Le Bourreau et son élan**
6. **T6** — Le tour d'élan, puis le coup.
7. **T7** — Le Gel qui annule le coup ; un renfort ou une Faiblesse entre les deux tours.

**Les phases du Démon**
8. **T8** — Les deux seuils, par de vraies cartes.
9. **T9** — Un coup qui franchit les deux seuils d'un seul trait.
10. **T10** — Le Démon champion (élite de l'acte 18).

**La Liche, le Golem, les tirages**
11. **T11** — La Liche : Armure, soin de soi, coup perçant.
12. **T12** — Le Golem : trois charges, Armure, aucune ombre.
13. **T13** — Le tirage : élite et boss de l'acte 18, combat normal de l'acte 21.

**Ce que personne n'a encore vu ni entendu**
14. **T14** — Les textes français et anglais des cinq ennemis.
15. **T15** — L'esquive de 15 % du Cavalier.
16. **T16** — Le son, à l'oreille.

**À juger (le propriétaire choisit)**
17. **T17** — La bannière « TOUR ENNEMI », les deux ombres, les épées d'un renfort, les voisins qui rapetissent.

---

**Ce que la vague change, en bref.** Le jeu livre **le tier 5** : cinq ennemis, qui s'ouvrent à l'acte 21 (l'élite et le boss les lisent trois actes en avance, dès l'acte 18). La **Liche mineure** se soigne elle-même. Le **Bourreau** lève sa hache : un sablier ambre montre le coup **un tour plus tôt**. Le **Cavalier de la mort** pose une **marque** : une languette sur le héros dit combien, un médaillon à droite de sa barre dit quand ; elle frappe à la fin du deuxième tour du héros, et l'Armure de ce tour l'arrête. Le **Golem moine** change d'élément puis médite. Le **Démon enchaîné** a trois formes : à genoux, debout (sous 67 % de ses PV), déchaîné (sous 34 %).

**Déjà essayé, et ce qui ne l'a pas été.** 2 216 tests automatiques sont verts, `dart analyze` est propre. Les cinq ennemis ont été joués dans l'application Windows, un cycle entier chacun, aux actes 21 et 18 (tâche 9), sur une entrée jetable : PV du héros posés, appuis injectés. **Personne n'a encore vu** : une marque jouée avec de vraies cartes, l'esquive du Cavalier, les seuils du Démon franchis par de vraies cartes, un Bourreau tiré par une élite, la fiche anglaise de la Liche sur son soin, l'infobulle française du Démon à genoux. **Personne n'a entendu** le jeu : seuls les noms des sons ont été relevés.

**À ne pas noter comme un défaut de la vague** (antérieur à elle) : (1) un soin de soi n'affiche aucun nombre au-dessus de l'ennemi ; (2) la pastille d'un ennemi gelé redevient rouge et non barrée une demi-seconde après son tour perdu. Et `build/windows` a été construit sur une entrée jetable : **lancer le jeu par `flutter run -d windows`**, qui le remet à l'entrée du jeu.

## Repères communs

- **Le héros** : le **Paladin**. Son passif donne **3 d'Armure** à chaque fin de tour : un coup de 570 se lit « −567 » (Armure puis PV) et « −3 ».
- **Menu de debug.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil) ; rien n'y est sauvegardé ; sa poignée violette, marquée « DEBUG », est au bord gauche de l'écran, à mi-hauteur. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche. **Le menu a une section neuve** : « Marque (20 a 2 tours) », un bouton « + Marque » pour le héros et un par ennemi.
- **Les onglets.** Sur la carte : « Heros » (« PV max », « Puissance », « Chance de critique (%) »), « Run » (« Cartes par tour », « Main max », **« Acte (sans regenerer la carte) »**, **« Acte suivant (regenere la carte) »**), « Deck » (« Ajouter une carte »), « Reliques », « Journal ». **En combat** : « Combat » et « Journal ». Dans « Combat » : « Statistiques du heros » (« PV (max N) », « Mana », « Armure », validés par Entrée ; « Soin complet », « Mana plein ») ; « Ennemis (N) », une ligne par ennemi avec **un champ de PV** (Entrée), « 0 PV » et, pour un ennemi à phases, « Passer le seuil (N PV) » ; « Faire apparaitre », un bouton « + <nom> (tier N) » par ennemi, six ennemis au plus ; « Tous les ennemis a 0 PV » ; « Gagner le combat » ; « Perdre le combat » ; « Sauter la phase ennemie » ; « Bonus (languette de gauche) » ; **« Marque »** ; « Charges » (une ligne par porteur, « +1 Feu », « +1 Gel », « +1 Foudre » ; « Retirer les charges »).
- **Les cinq au debug** : « + Liche mineure (tier 5) », « + Bourreau (tier 5) », « + Cavalier de la mort (tier 5) », « + Golem moine (tier 5) », « + Démon enchaîné (tier 5) ». Pour un renfort : « + Chaman orc (tier 4) ».
- **La situation C21** (le combat normal de l'acte 21, servie à presque tous les tests) : une RUN DEBUG, le Paladin ; « Heros » : « PV max » à 5 000 ; « Run » : « Cartes par tour » et « Main max » à 10, **« Acte (sans regenerer la carte) » à 21 — avant** d'entrer au combat, le budget se lit à l'entrée du nœud ; entrer dans le **premier nœud de combat normal** ; dans « Combat » : « Soin complet ». **Vider la rangée** : faire apparaître d'abord l'ennemi voulu, puis « 0 PV » sur ceux d'origine, un à un, et sur chaque entrant de la réserve ; ne jamais tuer le dernier ennemi (le combat est gagné). « Armure » se règle au champ pendant le tour du héros et tient jusqu'au début de son tour suivant. **« Faire apparaitre » donne à chaque ennemi la part d'un ennemi seul au budget du nœud** : les valeurs ci-dessous sont à ce régime.
- **Les valeurs à l'acte 21, combat normal** (budget 1 140, m 19, mesurées par `task-8-report.md`, vues au jeu par `task-9-report.md`) : **Liche 1 178 PV** : Armure +304, coup 418, soin 228, coup perçant 304 · **Bourreau 1 900 PV** : élan 570, coup 570 · **Cavalier 1 140 PV** : marque 342 (deux tours), Charge 285 · **Golem 1 254 PV** : 266 + Feu 9, 266 + Gel 6, 266 + Foudre 5, Armure +304 · **Démon 1 368 PV** : à genoux 190 ; debout 285 ; déchaîné 209×2 puis 456. Critique : le Golem a joué 399 au lieu de 266 une fois, par un coup critique ordinaire.
- **Les valeurs à l'élite de l'acte 18** (m 18,9) : Liche 1 172 PV, Armure 302, 333, soin 227, perçant 242 · Bourreau 1 890 PV, élan 454, coup 454 · Cavalier 1 134 PV, marque 272, Charge 227 · Golem 1 247 PV, 212 + Feu 9 / Gel 6 / Foudre 5, Armure 302 · Démon 1 361 PV, 151 / 227 / 166×2 puis 363. **Champion** (m 28,35) : Liche 1 758 PV · Bourreau 2 835 PV, 680 · Cavalier 1 701 PV, marque 408, Charge 340 · Golem 1 871 PV, 318 + Feu 11 / Gel 6 / Foudre 5, Armure 454 · Démon 2 041 PV, 227 / 340 / 249×2 puis 544.
- **Où voir un texte.** **Infobulle** : survol de la pastille d'intention. **Fiche** : clic sur l'ennemi, sous le libellé de l'intention. **Fiche du héros** : clic sur sa barre, ou sur le médaillon de la marque. Les deux langues : voir T14.
- **Plateforme** : l'application Windows s'ouvre maximisée. Si Smart App Control bloque l'exécutable, noter « Windows non testé » et lire le jeu dans le build web.

---

## T1 — Mourir sous la marque : l'écran de mort, sans récompense
*(A20, A21, ADR-122 ; le risque de la partie 1)*
- **Atteindre la situation** : **C21**. Vider la rangée avec « + Cavalier de la mort (tier 5) » seul ; héros à 5 000 PV ; finir le tour : la marque est posée (languette **342**).
- **Faire** : (a) au tour où le médaillon est **rouge « 1 »** : champ de PV du héros à **100**, « Armure » à **0** ; champ de PV du Cavalier à **10** ; sur sa ligne « Charges », « +1 Feu » **trois fois** (son Feu le tuerait au début de la phase ennemie, **après** la marque). Finir le tour ; rester sans toucher. (b) Refaire la pose avec un Cavalier à 1 140 PV et cinq autres ennemis en vie à côté (« + Slime (tier 1) » et d'autres), héros à 100 PV au tour du coup. (c) Sur l'écran de mort, « Menu Principal », puis une nouvelle run.
- **Attendu** : à la fin du deuxième tour du héros, la marque frappe (342 contre 100 PV et 0 Armure) : **« VOUS ÊTES MORT »**, **aucun écran de récompenses**, même si le dernier ennemi brûlait ; **aucun ennemi n'agit** après ; la bannière « TOUR ENNEMI » ne recouvre pas l'écran de mort. (b) pareil, les six ennemis gardent leurs PV. (c) l'accueil revient, la run suivante part normalement.
- **Ne doit pas changer** : la mort sous un coup ordinaire ; la victoire quand le Feu tue le dernier ennemi **sans** que le héros soit mort.
- **Résultat** :

## T2 — La marque d'un vrai Cavalier : pose, languette, médaillon, compte
*(A26, A29, A30, A32 ; B276, B277)*
- **Atteindre la situation** : **C21**, « + Cavalier de la mort (tier 5) » seul. Héros à 5 000 PV, « Armure » à 0.
- **Faire** : (a) lire la pastille du Cavalier avant de jouer, puis l'infobulle (survol). (b) Finir le tour : la marque se pose. Lire la **languette** à droite du héros, le **médaillon** à droite de sa barre, la **fiche du héros** (clic sur sa barre). (c) Jouer le tour sans finir : relire le médaillon. (d) Finir le tour (le Cavalier joue sa Charge), relire. (e) Au tour suivant, relire le médaillon avant de finir.
- **Attendu** : (a) pastille rouge, icône d'alerte, **342** ; infobulle titrée **« Marque : 342 »**. (b) languette **💀 342** en rouge, côté droit de la barre du héros ; médaillon **ambre « 2 »** ; fiche du héros : **« Marque 342 · encore 2 tours »** et sa ligne d'aide. (d) Charge **285** (−282 puis −3 d'Armure). (e) médaillon **rouge « 1 »**.
- **Ne doit pas changer** : les autres languettes du héros (Poison, Puissance) ; l'ordre des icônes à droite de la barre.
- **Résultat** :

## T3 — Le coup avant la phase ennemie ; l'Armure qui l'absorbe
*(A13, A15, A31 ; B276, B277)*
- **Atteindre la situation** : comme T2, jusqu'au tour où le médaillon est **rouge « 1 »**. Régler « Armure » à **500** pendant ce tour (avec les 3 du Paladin : 503).
- **Faire** : (a) finir le tour ; regarder **dans quel ordre** : la marque frappe, **puis** le Cavalier pose la suivante. Lire les nombres flottants, l'Armure, les PV. (b) Refaire le cycle, avec « Armure » à **100** au tour du coup.
- **Attendu** : (a) l'Armure de 503 **absorbe tout**, elle tombe à **161** (503 − 342) ; **aucun PV perdu**. Le coup tombe **avant** que le Cavalier joue. (b) Armure 100 + 3 = 103 : **« 🛡️ −103 »** puis **« 💀 −239 »** en PV ; la languette et le médaillon disparaissent ; une marque neuve est posée aussitôt. Secousse et son d'un coup. **Ni critique, ni Vulnérable, ni esquive** sur le coup de la marque.
- **Ne doit pas changer** : un coup ordinaire (la Charge de 285) entame l'Armure puis les PV, comme avant.
- **Résultat** :

## T4 — Le poseur mort avant le coup ; deux marques le même soir
*(A18, A11, A14 ; B276)*
- **Atteindre la situation** : **C21**. (a) « + Cavalier de la mort (tier 5) » seul avec un autre ennemi lent à côté (« + Ogre bourrin (tier 2) ») ; héros à 5 000 PV. (b) Deux Cavaliers côte à côte, sans autre ennemi.
- **Faire** : (a) finir le tour : la marque est posée ; **tuer le Cavalier** (« 0 PV » sur sa ligne) ; finir le tour jusqu'au coup. (b) Finir le tour : **deux marques** sont posées. Lire la languette, le médaillon, la fiche du héros. Finir deux tours de plus, **Armure à 0** ; regarder les deux coups.
- **Attendu** : (a) **la marque reste** après la mort de son poseur, passe à « 1 », et **frappe** à la fin du deuxième tour (342, moins l'Armure). (b) **deux languettes distinctes** (« 💀 342 » deux fois, la plus proche d'abord), **un seul médaillon** (la plus proche), la fiche du héros liste deux marques ; au coup, **deux frappes l'une après l'autre**, une pause entre elles, **deux nombres flottants distincts** (« 💀 −342 » deux fois, ou le bouclier d'abord), aucune marque perdue ni doublée.
- **Ne doit pas changer** : la mort d'un ennemi ordinaire ; ses récompenses.
- **Résultat** :

## T5 — Ce que l'état du Cavalier change : un renfort, une Faiblesse
*(A17, A36 ; B283)*
- **Atteindre la situation** : **C21**. (a) « + Cavalier de la mort (tier 5) » puis « + Chaman orc (tier 4) » ; le Chaman à droite, aucun allié blessé (il donne alors de la Puissance). (b) Un Cavalier seul ; sur la carte, onglet « Deck », « Ajouter une carte » : **Édit (2)**, plusieurs fois (2 points de Faiblesse sur tous les ennemis, 2 tours).
- **Faire** : (a) lire la pastille de la marque, finir le tour (le Chaman agit à droite du Cavalier), relire la pastille. Lire la languette posée. (b) Jouer Édit **avant** que le Cavalier pose sa marque ; finir le tour ; lire la pastille avant et la languette après.
- **Attendu** : (a) le Cavalier reçoit **38 de Puissance** : la marque annoncée passe de **342 à 380**, sa Charge de **285 à 323**. La languette montre le montant **posé**. (b) la pastille dit **342** (la Faiblesse n'y est pas) ; la languette montre **171**, la moitié (25 % par point, deux points), et le coup frappe pour 171 même si la Faiblesse a disparu entre-temps.
- **Ne doit pas changer** : les valeurs de T2 sans renfort ni Faiblesse.
- **Résultat** :

## T6 — Le Bourreau : le tour d'élan, puis le coup
*(A4 à A9, A27, A28 ; B278, B286)*
- **Atteindre la situation** : **C21**, « + Bourreau (tier 5) » seul ; héros à 5 000 PV ; « Armure » à 0.
- **Faire** : (a) lire la pastille, survoler, ouvrir la fiche. (b) Finir le tour : regarder le geste, les PV du héros. (c) Lire la pastille ; finir le tour. (d) Lire l'Armure, les PV du héros.
- **Attendu** : (a) pastille **sablier ambre « 570 »** ; infobulle titrée **« Hache levée : 570 »** ; fiche **« Hache levée »** (sans nombre) et sa pastille à côté. (b) **le geste d'un renfort**, **aucun coup**, **aucune perte de PV** ; le Bourreau a 1 900 PV. (c) la pastille est maintenant un coup ordinaire, **570**. (d) le coup tombe : **3 absorbés par l'Armure** (celle du Paladin), **567 PV perdus** ; puis l'élan revient, **570** de nouveau.
- **Ne doit pas changer** : le sablier blanc de l'attente d'un autre ennemi (sans nombre, blanc à 30 %).
- **Résultat** :

## T7 — Le Bourreau : le Gel qui annule le coup ; un renfort ou une Faiblesse entre les deux tours
*(A5, A8 ; B278)*
- **Atteindre la situation** : comme T6. (a) Pour le Gel : le Bourreau annonce **570 en coup** (un tour d'élan joué). (b) Pour le renfort : « + Chaman orc (tier 4) » à **droite** du Bourreau, au tour de l'élan. (c) Pour la Faiblesse : la carte Édit au Deck.
- **Faire** : (a) ligne « Charges » du Bourreau : « +1 Gel » jusqu'à ce que la pastille soit barrée ; finir le tour. Puis refaire **au tour de l'élan** : geler, finir le tour, finir le suivant. (b) Au tour de l'élan, finir le tour : le Chaman le renforce ; lire la pastille du coup. (c) Au tour où le coup est annoncé, jouer Édit ; lire la pastille, finir le tour.
- **Attendu** : (a) gelé **au tour du coup** : **aucun coup**, aucune perte, la pastille dit « Gelé : ne fait rien ce tour », et **l'élan revient** ensuite. Gelé **au tour de l'élan** : le coup **vient quand même** au tour suivant (l'élan n'est qu'une annonce). (b) la pastille du coup **monte de 38**, soit **608** (même renfort que T5 ; calculé, pas encore vu). (c) la pastille **reste à 570** — la Faiblesse ne s'y lit pour aucun ennemi, comme avant la vague — et le coup **tombe à 285**, la moitié (calculé, pas encore vu).
- **Ne doit pas changer** : T6 sans renfort ni gel.
- **Résultat** :

## T8 — Le Démon : les deux seuils, par de vraies cartes
*(C8 ; B280 ; B189)*
- **Atteindre la situation** : **C21**, « + Démon enchaîné (tier 5) » seul ; héros à 5 000 PV ; des cartes d'attaque en main. Relire sur le bouton **« Passer le seuil (N PV) »** la valeur N du premier seuil. Mettre les PV du Démon **15 à 30 PV au-dessus de N** (champ de sa ligne), Entrée.
- **Faire** : (a) lire sa pastille (à genoux, **190**) et sa fiche. (b) Jouer **une carte d'attaque** qui le fait passer sous le seuil. Regarder : sprite, cri, icône, encoche de la barre, taille de l'arc. Finir le tour. (c) Relire le bouton : N du second seuil ; mettre ses PV 15 à 30 au-dessus ; jouer une carte. Finir le tour.
- **Attendu** : (b) il se **relève** : nouveau sprite (debout), cri **« Il se relève ! »**, icône ⛓️, une encoche de moins ; **l'annonce déjà faite se joue** (190), puis **285** (« Coup de cornes »). (c) il se **déchaîne** : sprite déchaîné, cri **« Déchaîné ! »**, icône 💥, plus d'encoche ; l'annonce en cours se joue (285), puis **209×2** (« Griffes »), puis **456** (« Ruée »). L'arc et la barre suivent la taille sans chevauchement.
- **Ne doit pas changer** : les phases de la Gargouille animée et de l'Ogre bourrin.
- **Résultat** :

## T9 — Le Démon : un coup qui franchit les deux seuils
*(C8 ; B280)*
- **Atteindre la situation** : comme T8, au début : le Démon est à genoux, plein.
- **Faire** : mettre ses PV à **400** d'un coup (champ de sa ligne). Puis finir le tour et lire.
- **Attendu** : **droit à la dernière phase** (déchaîné) ; **un seul cri : « Déchaîné ! »** (pas celui de « Il se relève ! ») ; **209×2** annoncé puis joué.
- **Ne doit pas changer** : T8 en deux temps.
- **Résultat** :

## T10 — Le Démon champion
*(C8 ; B280 ; la sélection de la vague 7)*
- **Atteindre la situation** : une RUN DEBUG, le Paladin, « PV max » à 5 000 ; « Acte (sans regenerer la carte) » à **18** ; aller jusqu'à un nœud d'**élite** (« Gagner le combat » à chaque nœud avant) et l'ouvrir. Aucune ouverture ne garantit un Démon champion : plusieurs élites, « Acte suivant (regenere la carte) » pour en tirer d'autres, puis « Acte » à 18 de nouveau. Sinon, noter « non vu ».
- **Faire** : regarder la roulette, l'arrêt de la couronne, la croissance. Lire la fiche du champion. Puis « Passer le seuil (N PV) » deux fois, en regardant la couronne, le halo et la barre.
- **Attendu** : le Démon champion a **2 041 PV** ; fiche : **227 / 340**, puis **« Griffes 249×2, puis Ruée 544 »**. À chaque seuil, la couronne, le halo et la barre **suivent** la nouvelle taille.
- **Ne doit pas changer** : la roulette, l'échange, la croissance, la garde de la main (vague 7).
- **Résultat** :

## T11 — La Liche : Armure, soin de soi, coup perçant
*(A1, A2, A25 ; B279)*
- **Atteindre la situation** : **C21**, « + Liche mineure (tier 5) » seule ; héros à 5 000 PV ; « Armure » à **500** pendant les tours où elle frappe. Cycle de quatre : Armure, coup, soin, coup perçant.
- **Faire** : (a) finir le tour : lire l'Armure de la Liche (barre bleue). (b) Finir le tour : son coup. (c) **Avant** son soin : mettre ses PV à **589** (champ de sa ligne) ; lire la pastille du soin, finir le tour ; lire ses PV. Refaire avec **PV pleins** au tour du soin. (d) Au tour du coup perçant, « Armure » à 500 ; finir le tour. (e) Ouvrir sa fiche au tour du soin.
- **Attendu** : (a) **Armure +304**, la barre bleue ; elle tombe au début de sa phase suivante. (b) **418** (−415 puis −3). (c) pastille **cœur rose « +228 »** ; blessée : **589 → 817** ; à pleine vie, **rien ne bouge**. **Aucun nombre** n'apparaît au-dessus d'elle (antérieur à la vague), seule la barre se remplit. (d) **304 de PV perdus, l'Armure intacte** (503 avant, 503 après). (e) fiche FR **« Se soignera de 228 PV. »**.
- **Ne doit pas changer** : le soin d'un allié par un Chaman ; la Liche n'est pas un soutien (un Chaman peut la soigner).
- **Résultat** :

## T12 — Le Golem : trois charges, Armure, aucune ombre
*(C7, C12 ; B274)*
- **Atteindre la situation** : **C21**, « + Golem moine (tier 5) » seul ; héros à 5 000 PV, « Armure » à 0. Cycle de quatre : Feu, Gel, Foudre, Armure.
- **Faire** : finir le tour quatre fois ; lire à chaque fois le coup, la charge posée sur le héros (icône, valeur), l'ombre sous le Golem.
- **Attendu** : **266 + Feu 9**, **266 + Gel 6**, **266 + Foudre 5**, puis **Armure +304**, dans cet ordre, puis il reprend. **Aucune ombre** sous le Golem. Le Gel 6 **gèle** le Paladin d'un coup (ses cartes infligent 50 % de moins à son tour suivant) et la Foudre 5 le **charge** d'un coup : voulu, c'est la dose des valeurs retenues (B281). Dire si c'est trop. Un coup critique peut faire 399 au lieu de 266.
- **Ne doit pas changer** : les Slimes de givre et de braise ; l'explosion du Feu (tranches).
- **Résultat** :

## T13 — Le tirage : élite et boss de l'acte 18, combat normal de l'acte 21
*(B273, B60 ; un tier ne s'ouvre pas avant son acte)*
- **Atteindre la situation** : une RUN DEBUG ; (a) « Acte » à **20**, **dix combats normaux** (« Gagner le combat » entre deux) ; (b) « Acte » à **21**, **vingt combats normaux** ; (c) « Acte » à **18**, **élites** et **boss**.
- **Faire** : à chaque ouverture, noter les noms des ennemis (liste de l'onglet « Combat », réserve comprise).
- **Attendu** : (a) **jamais un ennemi du tier 5** au combat normal de l'acte 20. (b) à l'acte 21 **ils sortent** (environ 16 % des tirages) ; un plateau n'est jamais à moitié vide. (c) à l'acte 18, **l'élite et le boss** en tirent ; le **combat normal** de l'acte 18 n'en tire jamais. Un Bourreau tiré naturellement par une élite n'a **jamais été vu** : le noter s'il vient.
- **Ne doit pas changer** : les tiers 1 à 4 aux actes 1 à 19.
- **Résultat** :

## T14 — Les textes français et anglais des cinq ennemis
*(B284 ; jamais relus à l'écran en anglais pour la Liche et le Démon à genoux)*
- **Atteindre la situation** : **C21** ; un ennemi à la fois, au moment où son intention est celle du tableau. **En anglais** : le jeu n'a pas de réglage de langue, il suit celle du système ; mettre l'anglais en tête des langues préférées de Windows (Paramètres, Heure et langue), relancer, puis remettre le français.
- **Faire** : à chaque ligne, survoler la pastille (infobulle) puis ouvrir la fiche.
- **Attendu** :
  - **Cavalier** — infobulle FR « À son tour, Cavalier de la mort marquera le héros : 342 dégâts à la fin du deuxième tour du héros. » ; titre « Marque : 342 » ; fiche FR « Marquera le héros : 342 dégâts à la fin du deuxième tour du héros. » ; EN *Will mark the hero: 342 damage at the end of their second turn.* Sur le héros : « Frappera pour 342 dégâts à la fin de son 2e tour, celui-ci compris ; l'Armure l'absorbe. », puis au dernier tour « … à la fin de ce tour ; l'Armure l'absorbe. ». Nom EN : *Death Rider*.
  - **Bourreau** — infobulle FR « À son tour, Bourreau prépare son coup : il frappera pour 570 dégâts au tour d'après. » ; EN *On its turn, Executioner winds up: it will strike for 570 damage the turn after.* ; fiche FR « Prépare son coup : il frappera pour 570 dégâts au tour d'après. » ; EN *Winds up: it will strike for 570 damage the turn after.* ; titre « Hache levée : 570 » / *Raised Axe: 570*.
  - **Liche** — infobulle FR « À son tour, Liche mineure se soignera de 228 PV. » ; EN *On its turn, Lesser Lich will heal itself for 228 HP.* ; fiche FR « Se soignera de 228 PV. » ; EN *Will heal itself for 228 HP.* ; nom EN *Lesser Lich*.
  - **Golem** — noms EN *Monk Golem* ; les trois intentions portent le libellé de leur genre.
  - **Démon** — fiche : sous 67 %, « il se relève », état « Debout », cri « Il se relève ! » ; sous 34 %, « il se déchaîne », « Déchaîné », « Déchaîné ! ». EN : *it rises*, *Standing*, *It rises!* ; *it breaks loose*, *Unchained*, *Unchained!* ; coups nommés *Horn Strike*, *Claws*, *Rush* ; nom EN *Chained Demon*.
  - **Tous** : « Coup de cornes », « Griffes » et « Ruée » sont les **seuls** noms propres d'intention, avec « Hache levée » ; les autres portent le libellé de leur genre (« Attaque », « Soin », « Marque »…). Aucun texte ne déborde de la fiche.
- **Ne doit pas changer** : les phrases d'un ennemi à un ou deux effets (attaque, bouclier, vol de vie) ; celles du Chaman orc (« soignera… »).
- **Résultat** :

## T15 — L'esquive de 15 % du Cavalier
*(C3 ; B281 ; jamais vue en action)*
- **Atteindre la situation** : **C21**, « + Cavalier de la mort (tier 5) » seul ; PV du Cavalier **à 50 000** dans le champ de sa ligne (il ne doit pas mourir) ; mana plein, « Cartes par tour » à 10.
- **Faire** : ouvrir sa fiche (le trait). Jouer **vingt coups** sur lui, un par un ; compter les « Esquive ! ».
- **Attendu** : la fiche dit **« Esquive 15 % »** et que le coup esquivé n'inflige rien. Sur vingt coups, **environ trois** esquives (écart normal : de zéro à six) ; un coup esquivé **ne pose rien** de ce que la carte pose ensuite sur lui. La marque qu'il pose n'est jamais esquivable (elle est sur le héros).
- **Ne doit pas changer** : l'esquive du Kobold éclaireur (20 %).
- **Résultat** :

## T16 — Le son, à l'oreille
*(A31, A33 ; B285 ; jamais entendu)*
- **Atteindre la situation** : un combat de T2, T6 et T11.
- **Faire** : écouter, sans rien mesurer : la marque qui frappe (T3), l'élan du Bourreau (T6 b), son coup (T6 d), le soin de la Liche (T11 c), le coup perçant (T11 d).
- **Attendu** : la marque a le **son d'un coup qui frappe** (impact et bouclier touché), pas celui d'un renfort ; l'élan a **le son d'un renfort** (aucun impact) ; le soin de soi a le son de soin ; rien n'est muet ni doublé. À juger : **les sons conviennent-ils** ?
- **Ne doit pas changer** : les sons de coup, de bouclier et de soin d'avant.
- **Résultat** :

## T17 — À juger : la bannière, les ombres, les épées, les voisins
*(sans correction prévue ; le propriétaire choisit : garder, ou corriger)*
Ce ne sont pas des défauts cachés : la vague les a **vus** et laissés tels quels. Pour chacun : garder ou corriger ? Le noter dans la table, avec « à corriger » ou « à garder ».
- **Atteindre la situation** : **C21** pour chaque ; la bannière avec un Cavalier posé (T3) ; les ombres avec le Démon, puis le Cavalier ; les épées avec le Bourreau et le Chaman ; les voisins avec cinq ennemis.
- **Faire** :
  - **(a) La bannière « TOUR ENNEMI » couvre la barre du héros** au moment où la marque frappe : regarder si les nombres flottants suffisent à lire la perte. Elle s'efface devant l'écran de mort (T1).
  - **(b) Corrigé en `ec42c669`, à revoir.** L'ombre du Démon à genoux était une quinzaine de pixels trop basse : il **paraissait flotter** (l'herbe se voyait entre ses pieds et son ombre), surtout **champion** (une fois et demie plus grand).
  - **(c) Corrigé en `ec42c669`, à revoir.** L'ombre du Cavalier ne couvrait que ses **sabots avant** : ni sabots arrière, ni queue.
  - **(d) Les épées d'un renfort** : un grand ennemi **au sommet de l'arc** (le Bourreau seul au centre, la Liche) reçoit un renfort du Chaman : les épées **sortent par le haut de l'écran** en une demi-seconde. Au bord de l'arc, ou sur le Cavalier, elles restent entières.
  - **(e) Le Démon champion déchaîné rapetisse ses voisins d'un cinquième** : l'échelle de l'arc passait de 0,84 à 0,66, un Cavalier voisin perdait un cinquième de sa hauteur. **Depuis la carrure massive (`15c08f2c`), calculé, pas vu :** environ 0,61 au lieu de 0,66, le Démon étant passé de 330 à 360 pixels. Aussi : un Bourreau ajouté rapetisse tous les ennemis (le Bourreau et le Cavalier seuls sont à 81 % de leur taille, la Liche à 88 %, le Démon déchaîné à 88 %, 96 % avant la carrure massive).
- **Attendu** : rien à corriger **sauf avis du propriétaire**.
- **Résultat** :

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant ; une différence est un défaut.*
- **Les vingt-neuf ennemis d'avant** : leurs valeurs, sprites, ombres, tailles, tirages aux actes 1 à 19.
- **Le chemin des dégâts reçus par le héros** : un coup ordinaire entame l'Armure puis les PV ; *Ferveur* ; le Brise-armure ; la rune *Perforant* ; l'Attaque perçante du Chevalier déchu.
- **Le Poison et le Feu du héros** : mêmes nombres et mêmes secousses que la marque (aucun critique, aucune esquive).
- **Les intentions annoncées** : une intention annoncée ne change pas quand on blesse, tue ou soigne l'ennemi.
- **Le Chaman orc** : soin, Puissance, médaillon, comme à la vague 8.
- **La sélection du champion** : roulette, échange, croissance, garde de la main (vague 7).
- **Les phases** : l'Ogre et la Gargouille changent de phase sous 50 % (encoche, cri, icône).
- **Le héros** : sa barre, sa fiche, ses coups reçus ; ses cartes, signatures, reliques, passif.
- **L'économie** : l'XP et l'or d'un combat suivent son budget.
- **Le menu de debug** : absent d'une run normale ; ses boutons d'avant (seule la section « Marque » est neuve).
- **Les autres écrans** : accueil, sélection du héros, carte, boutique, événement, repos, deck, forge, dictionnaire.
- **La sauvegarde** : aucune sauvegarde en combat ; la reprise d'une run sur la carte.

## Calculé, pas encore vu
- Le Bourreau renforcé (608) ou sous Faiblesse (285) ; la marque posée sous Faiblesse (171).
- Les seuils du Démon à l'acte 21 : sous 917 PV, puis sous 466 PV ; le bouton « Passer le seuil (N PV) » donne le sien.
- T1 avec le dernier ennemi en feu : gardé par un test, pas joué à l'écran.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| 1 | T17 (b) | L'ombre du Démon n'est pas au bon endroit | — | `ec42c669` : à genoux, l'ellipse remonte sous ses genoux ; déchaîné, elle était décalée à gauche et s'étend maintenant sous ses pieds et ses boulets ; debout, rien ne change |
| 2 | — | La Liche mineure n'a pas besoin d'ombre | — | `ec42c669` : son calque Ombre vidé, comme celui du Golem moine |
| 3 | T17 (c) | L'ombre du Cavalier n'est ni de la bonne taille ni au bon endroit | — | `ec42c669` : une ellipse sous ses quatre sabots |
| 4 | T8 | Debout et enchaîné, le Démon n'est pas imposant : à genoux, il paraît plus large et plus grand | — | `15c08f2c` : debout et déchaîné refaits en carrure massive, 300 et 360 pixels de haut au lieu de 270 et 330 ; à genoux, rien ne change |
