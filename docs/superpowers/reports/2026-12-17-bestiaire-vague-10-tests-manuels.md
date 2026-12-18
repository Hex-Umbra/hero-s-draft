# Vague 10 — `0.7.0` — les boss — tests manuels

**Branche** : `feat/v0.7.0-boss` · **Compte rendu** : [2026-12-17-bestiaire-vague-10-compte-rendu.md](2026-12-17-bestiaire-vague-10-compte-rendu.md) · **Fichier de lot** : [lourd — S1, S2, S3, S4, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_10_boss_lourd_spec.md), §4 (les risques)
**Testé le** : 17/12/2026, sur `0db526d1`, par le propriétaire
**Résultat** : 19 ✅ · 0 ❌ · 0 non testés (T1 à T19) — tous validés par le propriétaire, les onze points de T19 gardés tels quels

## À tester d'abord
<!-- du plus risqué au moins risqué -->

**La Mère des araignées et son passage sous 50 %** (le risque n° 1)
1. **T1** — Affamée : le Festin, sa proie, les PV regagnés.
2. **T2** — Plus de petit : tué avant l'annonce, tué après, ou aucun ; la Morsure furieuse.
3. **T3** — Gelée au tour du Festin.

**Le Roi des slimes et ses trois seuils** (le risque n° 2)
4. **T4** — Deux seuils d'un coup par une carte ; tué par la carte qui franchit. *Jamais vu par une carte.*
5. **T5** — Les seuils un par un, le slime né pendant une carte, l'Écrasement royal.

**Le Seigneur cornu et son écorce** (le risque n° 3)
6. **T6** — L'écorce brisée, percée, entamée.
7. **T7** — Gelé au tour de l'Écorce ; sous 50 %.

**Les petits, la barre, la rangée**
8. **T8** — La Ponte, les œufs, l'éclosion.
9. **T9** — La barre du boss aux trois formats, quatre statuts, fenêtre étroite (le risque n° 4).
10. **T10** — Six ennemis ; un boss mort, ses petits restent.

**La carte et les récompenses**
11. **T11** — Les trois têtes, les infobulles, la légende, un nouvel acte.
12. **T12** — Les trois récompenses, et la montée d'une rune. *Jamais vue.*
13. **T13** — Quitter et reprendre ; une sauvegarde d'avant les boss.
14. **T14** — Ni boss ni Couvée dans les autres combats.
15. **T15** — La défaite contre un boss.

**Ce que personne n'a encore joué ni entendu**
16. **T16** — L'équilibrage, avec le Paladin, le Berserker et le Mage.
17. **T17** — Windows, et le son.
18. **T18** — Les fiches anglaises du Seigneur et de la Couvée.

**À juger (le propriétaire choisit)**
19. **T19** — Onze points, une ligne chacun.

---

**Ce que la vague change, en bref.** Les trois nœuds de fin d'acte portent chacun **un vrai boss**, sa tête visible sur la carte dès le début de l'acte. La **Mère des araignées** pond des Couvées qui éclosent ; sous 50 % de ses PV, elle mange un petit pour se soigner, ou enrage s'il n'y en a plus. Le **Roi des slimes** perd un slime à 75, 50 et 25 % de ses PV, puis s'écrase un tour sur deux. Le **Seigneur cornu** se couvre d'écorce avant son gros coup : briser toute l'écorce l'annule. La barre d'un boss est **en haut de l'écran**. Un boss a sa propre courbe de force d'acte en acte.

**Déjà essayé, et ce qui ne l'a pas été.** 2 408 tests automatiques sont verts et `dart analyze` propre à `00c80bcf`. Les trois boss ont été joués en entier à l'acte 1 et vérifiés à l'acte 8, **dans Edge, en build web de debug, avec le Paladin seul** ; aucun défaut de règle. **Personne n'a encore vu** : deux seuils du Roi franchis par une carte, une rune qui monte, le Berserker et le Mage contre un boss, un combat de boss gagné sans le debug, une défaite contre un boss, une sauvegarde d'avant les boss, l'application Windows, les fiches anglaises du Seigneur et de la Couvée. **Personne n'a entendu** le jeu. Ces attendus-là sont lus dans le code et les données.

**À ne pas noter comme un défaut de la vague** : (1) aucune musique : le dépôt n'en contient pas ; (2) un soin n'affiche aucun nombre flottant (voir T19) ; (3) la pastille d'un ennemi gelé reprend sa couleur après son tour perdu, jusqu'à la fin de la phase ; (4) « Niveau » en haut du combat compte les nœuds passés ; (5) Foudre et Puissance ont la même icône ; (6) un ennemi ajouté par le debug rapporte une récompense entière ; (7) en anglais, l'accueil garde « JOUER », « TUTORIEL », « DICTIONNAIRE » ; (8) à la mort d'un ennemi **hors** d'un combat de boss, ses voisins sautent à leur place au lieu de glisser.

## Repères communs

- **Menu de debug.** Seulement dans une « RUN DEBUG » (colonne DEBUG de l'accueil) ; rien n'y est sauvegardé ; poignée violette « DEBUG » au bord gauche. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche. Les champs se valident par **Entrée**.
- **Sur la carte.** Onglet « Heros » (« PV max », « Mana max », « Puissance »). Onglet « Run » (« Cartes par tour », « Main max », « Acte suivant (regenere la carte) », et **« Boss de fin d'acte (sur les trois noeuds) »** : « Mère des araignées », « Roi des slimes », « Seigneur cornu »). Onglet « Deck » (« Ajouter une carte »).
- **En combat**, onglet « Combat » : champs « PV », « Mana », « Armure » du héros ; « Soin complet », « Mana plein » ; « Ennemis (N) » : une ligne par ennemi, champ de PV, « 0 PV », **« Passer le seuil (N PV) »**, et **« Eclore »** pour une Couvée ; « Faire apparaitre » (six ennemis au plus, **pas les boss**) ; « Gagner le combat », « Perdre le combat » ; « Bonus (languette de gauche) » ; « Charges » : « +1 Feu », « +1 Gel », « +1 Foudre » par porteur.
- **La situation B** (servie à presque tous les tests) : RUN DEBUG, **Paladin** ; « Heros » : « PV max » à 1 000 ; « Run » : « Cartes par tour » et « Main max » à 10 ; « Deck » › « Ajouter une carte » : trois « Frappe  (1) », trois « Frappe Lourde  (2) », deux « Balayage  (1) » ; puis « Run » › le bouton du boss voulu. Il s'écrit **sur les trois nœuds**, et la position se pose au repos d'avant, le plus à gauche. Entrer dans un nœud de boss ; « Soin complet ». « Mana plein » autant que besoin.
- **Deux pièges du debug.** Le bouton de boss ne mène **jamais au nœud Relique** (à droite) : il faut marcher jusqu'à un repos de droite. « + Couvée (tier 1) » ajoute une Couvée qui éclôt, mais **n'est pas un petit de la Mère** : elle ne la mange pas et ne la compte pas.
- **Le Paladin** gagne **3 d'Armure** à chaque fin de tour : un coup de 28 se lit « −25 » et « −3 ». Les cartes : Frappe 6, Frappe Lourde 12, Balayage 3 à tous.
- **Les titres d'infobulle** disent le **genre** du coup, pas son nom : « Attaque Dévastatrice : 28 », « Attaque Lourde : 4×3 ». « Ramure », « Écorce », « Écrasement royal » se lisent dans la ligne de phase de la **fiche** (clic sur le boss).

**Les valeurs à l'acte 1** (entre parenthèses, les actes 3 · 5 · 8)

| | PV | Actions, dans l'ordre | Sous un seuil |
|:--|:--|:--|:--|
| **Mère** | **120** (235 · 389 · 1 080) | Ponte ; Toile **6** + 1 Faiblesse (7 · 8 · 10) ; Morsure venimeuse **12** + 1 Poison (14 · 16 · 21) | 50 % : Festin, ou Morsure furieuse **24** + 1 Poison (28 · 32 · 42), une fois, puis le cycle reprend par la Ponte |
| **Couvée** | **10** (20 · 32 · 90) | éclôt après 2 tours | 4 œufs à 6 PV ou moins, 3 œufs à 3 PV ou moins |
| **Roi** | **100** (196 · 324 · 900) | **10** (12 · 13 · 17) + 1 Foudre ; + 2 Gel ; + 1 Feu | 75, 50, 25 % : un slime sort ; sous 25 %, Élan puis Écrasement royal **26** (31 · 35 · 45) |
| **Slimes du Roi** | **14** (acte 8 : 126) | Orage 6 + 1 Foudre ; Givre 5 + 2 Gel ; Braise 5 + 1 Feu | — |
| **Seigneur** | **110** (216 · 356 · 990) | Griffes **4×3** (5 · 5 · 7) ; Écorce **+24** (47 · 78 · 216) ; Ramure **28** (33 · 38 · 48) | 50 % : Écorce **10 et +24**, puis Ramure, sans Griffes |

Aucun boss n'a de coup critique ; les slimes et l'araignée en ont 5 %. Un boss gèle à **6** points de Gel, ses petits à **3**.

---

## T1 — Affamée : le Festin
*(A23, A24, A25 ; B297 ; risque n° 1)*
- **Atteindre la situation** : **situation B**, « Mère des araignées ». Finir trois tours sans toucher à rien : au tour 4, une Araignée venimeuse à **48/48** est sortie et la Mère annonce une nouvelle Ponte.
- **Faire** : (a) au tour 4, « Passer le seuil (59 PV) ». Lire le cri, l'icône à gauche de la barre, la pastille. (b) Finir le tour. Au tour 5, lire la pastille, l'infobulle, la proie, la fiche. (c) Sans rien blesser, finir le tour. (d) Refaire jusqu'au tour 5 et jouer une Frappe sur la proie avant de finir.
- **Attendu** : (a) **« Affamée ! »** et l'icône **🍖** ; la Ponte déjà annoncée reste et **se joue**. (b) Pastille rose au cœur **+48** ; infobulle « Festin : +48 PV » : « Dévorera un petit (Araignée venimeuse) et regagnera ses PV restants. Sans petit, Morsure furieuse : 24 dégâts. » ; un **cœur rose** à côté de la barre de l'araignée, la proie étant le petit qui a le **plus gros coup** (une Couvée n'en a pas) ; à égalité, le plus à gauche. (c) L'araignée disparaît, la Mère passe de **59 à 107 PV**. Une proie à droite est mangée avant d'agir ; à gauche, elle agit puis est mangée. (d) La pastille suit : **+42**, et la Mère regagne 42. Au tour suivant, dans les deux cas, elle annonce la **Ponte**.
- **Ne doit pas changer** : un seul Festin par combat, même si elle repasse au-dessus de 60 PV puis dessous.
- **Résultat** : ✅

## T2 — Plus de petit : la colère et la Morsure furieuse
*(A25, A26 ; B297, B298 ; risque n° 1 ; texte corrigé après la tâche 11)*
- **Atteindre la situation** : **situation B**, « Mère des araignées », un combat par cas.
- **Faire** : (a) **aucun petit** : au tour 1, « Passer le seuil (59 PV) », finir le tour. (b) **Petit tué avant l'annonce** : finir le tour 1 ; au tour 2, « Passer le seuil (59 PV) », puis tuer la Couvée (10 PV), finir le tour. (c) **Petit tué après l'annonce** : finir le tour 1 ; au tour 2, « Passer le seuil (59 PV) », finir ; au tour 3, le Festin est annoncé (**+10**, sur la Couvée) ; tuer la Couvée ; lire la pastille et l'infobulle ; finir le tour. (d) Dans chaque cas, encaisser la Morsure furieuse et lire le tour d'après.
- **Attendu** : (a) **« En colère ! »** et **💢** aussitôt ; la Ponte annoncée se joue ; au tour 2, **24** et 1 Poison, même si une Couvée est là. (b) « Affamée ! » au seuil ; la Toile annoncée se joue, puis **« En colère ! »** et **24** au tour 3, sans Festin. (c) Pastille grise **0** ; infobulle **« Festin : 0 PV »** : **« Perd son tour. Au suivant, Morsure furieuse : 24 dégâts. »** ; la Mère **ne fait rien**, « En colère ! » ; **24** au tour 4. (d) −21 PV et −3 d'Armure ; **une seule** Morsure furieuse, puis la Ponte.
- **Ne doit pas changer** : tuer un petit alors qu'il en reste un autre ne la met pas en colère : le Festin passe sur l'autre, la pastille prend ses PV.
- **Résultat** : ✅

## T3 — Gelée au tour du Festin
*(A27 ; B311, B312)*
- **Atteindre la situation** : comme T2 (c), jusqu'au tour 3, Festin annoncé.
- **Faire** : (a) « +1 Gel » **six fois** sur la Mère ; lire l'infobulle ; finir le tour. (b) Refaire, et tuer **aussi** la Couvée ce même tour, avant de finir.
- **Attendu** : (a) et (b) pastille grise et barrée, « Gelé : ne fait rien ce tour » ; **ni repas, ni cri « En colère ! », ni Morsure furieuse** ; au tour suivant elle annonce la **Ponte**. En (a), la Couvée vit toujours.
- **Ne doit pas changer** : gelée à un autre tour, elle perd simplement ce tour.
- **Résultat** : ✅

## T4 — Deux seuils d'un coup ; tué par la carte qui franchit
*(B300, B313 ; risque n° 2 ; jamais vu par une carte)*
- **Atteindre la situation** : **situation B**, et « Heros » › **« Puissance » à 30** (une Frappe fait **36**). « Roi des slimes ».
- **Faire** : (a) champ de PV du Roi à **80** (aucun seuil franchi) ; une **Frappe** sur lui. (b) Autre combat : champ de PV à **30** (les slimes d'orage et de givre sortent) ; une **Frappe** sur le Roi. (c) Autre combat, si possible : « Puissance » à 100, une Frappe sur le Roi à 100 PV.
- **Attendu** : (a) le Roi tombe à **44** ; **deux** slimes entrent, **orage à droite, givre à gauche**, à **14/14** ; **un seul** cri « Il se divise ! » ; 💧 ; le Roi reste au centre ; pas de slime de braise ; son coup annoncé se joue, puis il n'annonce plus que la Braise. (b) Le Roi meurt : **ni slime de braise, ni « Le Roi se dresse ! »** ; les deux slimes glissent vers le centre et **le combat continue**. (c) Combat gagné aussitôt, aucun slime.
- **Ne doit pas changer** : la victoire n'arrive qu'à la mort du dernier ennemi.
- **Résultat** : ✅

## T5 — Les seuils un par un, le slime né pendant une carte, l'Écrasement royal
*(B300 à B302, B313, B316)*
- **Atteindre la situation** : **situation B**, « Roi des slimes », Puissance à 0.
- **Faire** : (a) champ de PV du Roi à **76** ; jouer un **Balayage** (3 à tous) ; puis un second. (b) Champ de PV à **51** ; « +1 Feu » sur le Roi ; finir le tour. (c) Champ de PV à **26** ; une **Frappe** sur le Roi ; lire la fiche ; finir le tour. (d) Lire la pastille du tour d'élan et son infobulle, finir ; encaisser le coup ; continuer un tour. (e) Si une carte porte la rune Ricochant ou Résonant, franchir un seuil avec elle.
- **Attendu** : (a) Roi à **73**, « Il se divise ! », le Slime d'orage entre à **14/14** : le Balayage qui l'a détaché **ne le touche pas** ; le second le met à 11. (b) Le Feu fait 2 : **49** pendant la phase ennemie, le Slime de givre entre à gauche et **n'agit pas** ce tour-là. (c) **« Le Roi se dresse ! »**, **👑**, Slime de braise tout à droite ; fiche « 👑 Dressé : Élan 26, puis Écrasement royal 26. » ; le coup déjà annoncé se joue encore. (d) Tour d'élan sans dégât du Roi, « À son tour, Roi des slimes prépare son coup : il frappera pour 26 dégâts au tour d'après. » ; puis **26** ; puis de nouveau l'élan. (e) Ni éclaboussure ni écho sur le slime qui vient d'entrer.
- **Ne doit pas changer** : la **Foudre** posée sur le héros peut ajouter 1 aux coups suivants de la même phase : un 10 lu « 11 » n'est pas un défaut.
- **Résultat** : ✅

## T6 — L'écorce brisée, percée, entamée
*(A28 ; B303, B310, B315 ; risque n° 3)*
- **Atteindre la situation** : **situation B**, « Seigneur cornu ». Finir deux tours (Griffes, Écorce) : au tour 3, il a **24 d'Armure** et annonce **28**. Le cycle revient tous les trois tours : un cas par cycle, dans le même combat.
- **Faire** : lire l'infobulle de la Ramure, puis, au tour de la Ramure : (a) **brisée** : deux **Frappes Lourdes** (24). (b) **Percée** : deux Frappes Lourdes et une **Frappe**. (c) **Entamée** : une seule Frappe Lourde. Chaque fois, relire la pastille et l'infobulle, puis finir le tour.
- **Attendu** : avant, « À son tour, Seigneur cornu attaquera le héros pour 28 dégâts. Annulé s'il ne lui reste plus d'Armure à la fin de votre tour. » (a) Armure à 0, **PV intacts**, **« L'écorce cède ! »** en vert mousse ; pastille **28 grise et barrée**, « Sans Armure, ce coup ne partira pas. » ; **aucun dégât**. (b) Pareil, et le Seigneur perd **6 PV**. (c) Il reste 12 d'Armure, la pastille reste rouge, **le coup part entier** : −25 PV et −3 d'Armure. Après chaque cas, il reprend par les Griffes.
- **Ne doit pas changer** : l'Armure ne réduit pas la Ramure en proportion ; c'est tout ou rien. Une **Faiblesse** (carte « Édit ») ne change **pas** le 28 de la pastille, mais le coup est réduit : 14 pour 2 de Faiblesse.
- **Résultat** : ✅

## T7 — Gelé au tour de l'Écorce ; sous 50 %
*(A30 ; B305, B310, B315)*
- **Atteindre la situation** : **situation B**, « Seigneur cornu ».
- **Faire** : (a) au tour 2, Écorce annoncée : « +1 Gel » **six fois** sur lui, finir ; lire la Ramure au tour 3, finir. (b) Ensuite, « Passer le seuil (54 PV) » ; lire le cri, la fiche, puis les tours suivants. (c) Au tour de la nouvelle Écorce, lire ses deux pastilles et l'infobulle. (d) Briser l'écorce au tour de la Ramure qui suit.
- **Attendu** : (a) pas d'Armure gagnée ; la Ramure naît **déjà grise et barrée**, **sans** « L'écorce cède ! », et ne part pas. (b) **« La forêt s'éveille ! »**, **🌲** ; l'action annoncée se joue ; fiche « 🌲 Forêt éveillée : Écorce 10, puis Ramure 28. » ; **plus jamais de Griffes**. (c) Pastilles **10** et **+24** ; « À son tour, Seigneur cornu attaquera le héros pour 10 dégâts et gagnera 24 d'Armure. » ; −7 PV, et 24 d'Armure sur lui. (d) Comme T6 (a).
- **Ne doit pas changer** : la Ramure revient un tour sur deux, à 28.
- **Résultat** : ✅

## T8 — La Ponte, les œufs, l'éclosion
*(A22 ; B293 à B296, B318)*
- **Atteindre la situation** : **situation B**, « Mère des araignées ».
- **Faire** : (a) au tour 1, lire l'infobulle de la Ponte ; finir. (b) Au tour 2, lire la Couvée (pastille, infobulle, fiche) ; lui jouer une **Frappe** (reste 4) ; relire ; au tour 3, la laisser éclore. (c) Autre Couvée : mettre ses PV à **3**. (d) Autre Couvée : « +1 Gel » **trois fois**. (e) Laisser vivre deux petits jusqu'à la Ponte suivante. (f) « Eclore » sur une Couvée.
- **Attendu** : (a) « À son tour, Mère des araignées invoquera une Couvée à ses côtés (0 sur 2). » (b) Couvée **10/10**, cinq œufs, sablier ambre **2**, « Dans 2 tours, une Araignée venimeuse en sortira : 48 PV, attaque 6. Chaque œuf détruit l'affaiblit. » ; à 4 PV, **quatre œufs** et « 38 PV, attaque 5 » ; après la phase ennemie du tour 3, une araignée à **38/38** annonce 5 et 1 Poison. (c) **Trois œufs**, « 29 PV, attaque 4 ». (d) Elle perd son tour : l'éclosion est **retardée d'un tour**. (e) La Ponte est **sautée**, la Mère annonce la Toile. (f) L'araignée sort, avec les statuts et charges posés sur sa Couvée.
- **Ne doit pas changer** : la Toile pose 1 Faiblesse pour **un** tour (une Frappe fait 5 au lieu de 6) ; le sablier peut montrer « 0 » un court instant.
- **Résultat** : ✅

## T9 — La barre du boss aux trois formats
*(A34 ; B292, B299, B309 ; risque n° 4)*
- **Atteindre la situation** : la Mère sous son seuil (T1), puis le Seigneur à l'Écorce (T7 (c)). Sur le boss : « +1 Feu », « +1 Gel », « +1 Foudre », puis « +1 Puissance ».
- **Faire** : (a) Fenêtre en **16:9**, puis environ **4:3**, puis **21:9** : lire la barre, les statuts, les pastilles. (b) Compter les statuts à quatre, puis à cinq ; survoler le « +1 ». (c) Survoler la pastille, cliquer sur la barre, puis sur le boss. (d) Réduire la fenêtre jusqu'à environ 1 000 px de large, puis à une fenêtre très étroite. (e) Regarder la barre du Seigneur à 24, puis 12 d'Armure.
- **Attendu** : (a) la barre est en haut au centre, nom au-dessus, statuts à gauche, intention à droite, **rien de coupé ni de recouvert** (ni « Acte », ni les icônes de droite) ; le boss reste au centre, rien sur sa tête. (b) **Quatre statuts visibles**, l'icône de phase en premier ; au cinquième, **« +1 »**, dont le survol ouvre le tiroir. (c) L'infobulle s'ouvre sous la pastille, entière ; la fiche s'ouvre des deux façons. (d) La barre raccourcit, puis tout le bloc rétrécit. (e) Voile bleu sur toute la barre à 24, sur la moitié à 12.
- **Ne doit pas changer** : les barres des petits et des ennemis ordinaires restent au-dessus de leur tête. Sous environ 720 px de large, le mana et le bouton de fin de tour sortent de l'écran : antérieur à la vague.
- **Résultat** : ✅

## T10 — Six ennemis ; un boss mort, ses petits restent
*(B299)*
- **Atteindre la situation** : **situation B**, n'importe quel boss ; puis « Faire apparaitre » cinq ennemis de tailles diverses.
- **Faire** : (a) Regarder la rangée aux trois formats de T9 ; finir un tour. (b) Tuer un voisin. (c) Contre la Mère ou le Roi avec ses petits : « 0 PV » sur le boss.
- **Attendu** : (a) six ennemis à l'écran, boss au centre ; les boutons « Faire apparaitre » s'éteignent à six ; tous agissent. (b) Les voisins **glissent** à leur place, le boss **ne bouge pas**. (c) La barre du haut disparaît, les petits glissent au centre, **le combat continue** et se gagne à leur mort ; une Couvée seule éclôt encore.
- **Ne doit pas changer** : à six, les barres des voisins de droite se touchent : connu, à juger et non à noter.
- **Résultat** : ✅

## T11 — La carte : trois têtes
*(B306, B314)*
- **Atteindre la situation** : une nouvelle run **normale**, sur la carte ; puis une RUN DEBUG.
- **Faire** : (a) Remonter au sommet dès le début de l'acte ; survoler chaque tête. (b) Lire la légende, et la page des rencontres du tutoriel. (c) En RUN DEBUG, « Acte suivant (regenere la carte) » plusieurs fois. (d) Gagner un boss pour de bon et regarder la carte d'après.
- **Attendu** : (a) **trois boss différents**, à pleine opacité, chacun avec une pastille de récompense : **Cartes** à gauche, **XP & Or** au milieu, **Relique** à droite. Infobulles « Mère des araignées (Récompense Cartes) », « … (XP x3) », « … (Récompense Relique) », puis « Battez le gardien de cet étage pour compléter l'acte ! » ; au nœud XP, « Le triple d'XP et d'or, et une rune de votre deck, si l'une peut encore monter, gagne un niveau. » (b) « 💀 La tête : le boss à affronter », puis les trois récompenses. (c) Les places des têtes **changent** d'un acte à l'autre, celles des récompenses non. (d) Le boss rencontré est **celui de la tête touchée** ; l'acte suivant retire trois têtes.
- **Ne doit pas changer** : les icônes et infobulles des autres nœuds ; l'anneau qui dit un nœud atteignable.
- **Résultat** : ✅

## T12 — Les trois récompenses, et la rune qui monte
*(la montée d'une rune : jamais vue)*
- **Atteindre la situation** : RUN DEBUG. Onglet « Deck » : ajouter **trois « Frappe  (1) »**. Écran Deck du jeu : « FUSIONNER (3) » sur la Frappe, puis choisir une rune **sans niveau maximum** (Tranchant, Brûlant, Congelant ou Surchargé ; ni Allégé, ni Économe, ni Véloce). Puis « Run » › un boss.
- **Faire** : (a) Entrer au nœud **XP & Or** (milieu), « Gagner le combat ». S'il n'est pas relié au repos, « Acte suivant » et recommencer. (b) Ouvrir le deck, lire la rune. (c) Refaire sans aucune rune au deck. (d) Gagner un nœud **Cartes**. (e) Gagner un nœud **Relique** : marcher jusqu'à un repos de droite, en gagnant chaque combat au debug.
- **Attendu** : (a) « **Tranchant passe au niveau 2 sur Frappe !** » (le nom de la rune choisie) ; à l'acte 1, **+45 Or** et **+168 XP**. (b) La rune est au **niveau 2**, sur la carte et dans son effet. (c) « Aucune rune de votre deck ne peut gagner de niveau. » (d) « SÉLECTION DE CARTES DE BOSS » : **deux** cartes à prendre, pas une de moins. (e) Une relique.
- **Ne doit pas changer** : une seule rune monte, d'un seul niveau ; les petits d'un boss ne rapportent ni XP ni or.
- **Résultat** : ✅

## T13 — Quitter et reprendre ; une sauvegarde d'avant les boss
*(B306, A40)*
- **Atteindre la situation** : une run **normale** (une RUN DEBUG ne s'enregistre pas) ; gagner un premier nœud.
- **Faire** : (a) Noter les trois têtes et leurs places ; « Menu Principal », **fermer le jeu**, le relancer, « Continuer ». (b) **Facultatif**, jeu fermé : effacer le nom des boss de la sauvegarde, dans PowerShell, puis relancer et « Continuer » :
  ```powershell
  $p = "$env:APPDATA\com.example\roguelike_card_game\shared_preferences.json"
  Copy-Item $p "$p.copie"
  [IO.File]::WriteAllText($p, ([IO.File]::ReadAllText($p) -replace '(bossId\\":)\\"\w+\\"', '$1null'))
  ```
- **Attendu** : (a) les **mêmes trois têtes, aux mêmes places**, mêmes liens, même or, même XP. (b) La partie s'ouvre ; les trois nœuds montrent **l'icône de leur récompense**, sans tête, pâles tant qu'ils sont hors d'atteinte ; le combat ouvre quand même sur **un des trois boss**, tiré à l'entrée.
- **Ne doit pas changer** : aucune sauvegarde en plein combat. Les sauvegardes d'avant la 1.0 sont jetables : (b) vérifie que rien ne plante, pas qu'une vieille partie soit belle. La commande a été essayée sur un fichier factice seulement ; la copie permet de revenir en arrière.
- **Résultat** : ✅

## T14 — Ni boss ni Couvée dans les autres combats
*(la fin du repli, tâche 10)*
- **Atteindre la situation** : RUN DEBUG, plusieurs actes par « Acte suivant (regenere la carte) » ; nœuds de combat, puis d'élite.
- **Faire** : ouvrir au moins quatre combats ordinaires et quatre élites, à des actes différents ; regarder aussi les entrants de la réserve. Ouvrir un nœud de boss.
- **Attendu** : **jamais** la Mère, le Roi, le Seigneur ni une Couvée hors d'un nœud de boss. Un nœud de boss s'ouvre sur **le boss seul**, sans réserve ni champion.
- **Ne doit pas changer** : l'Araignée venimeuse et les trois slimes existent toujours comme ennemis ordinaires, à **leurs** valeurs, pas à celles des petits d'un boss.
- **Résultat** : ✅

## T15 — La défaite contre un boss
*(jamais vue)*
- **Atteindre la situation** : une run **normale** menée jusqu'au boss et perdue ; à défaut, **situation B** et champ « PV » du héros à **5**.
- **Faire** : (a) Finir le tour et mourir d'un coup du boss. (b) Refaire avec des petits en vie. (c) « Menu Principal », puis une nouvelle run.
- **Attendu** : « VOUS ÊTES MORT », **ni bannière de victoire ni récompense**, aucun ennemi n'agit ensuite. Dans une run normale, « Continuer » **a disparu** de l'accueil. La nouvelle run tire ses propres têtes.
- **Ne doit pas changer** : l'écran de mort d'un combat ordinaire.
- **Résultat** : ✅

## T16 — L'équilibrage, avec les trois classes
*(C8 du fichier de lot ; B298, B307, B308 ; calculé, jamais joué)*
- **Atteindre la situation** : **trois runs normales**, sans debug : Paladin (100 PV), Berserker (80), Mage (60), chacune jusqu'au boss de l'acte 1 au moins, sur un boss différent si possible ; la meilleure, le plus loin possible. Pour l'acte 8 sans y arriver : « Acte suivant » sept fois, avec un deck et des PV réglés à la main ; ce n'est alors qu'une impression.
- **Faire** : noter pour chaque boss : PV avant, PV après, nombre de tours, plus gros coup reçu. Contre la Mère, noter si l'on a **nettoyé** les petits ou **foncé** sur elle.
- **Attendu** (le calcul, pour un héros moyen) : un boss coûte **29 à 41 %** des PV à l'acte 1, 30 à 40 % à l'acte 3, 16 à 33 % à l'acte 5, 7 à 14 % à l'acte 8. **Deux faiblesses connues** : l'acte 1 est dur pour un héros faible, et **le Mage peut y mourir** ; à l'acte 8, les boss usent trop peu. **La règle voulue** : nettoyer les petits doit coûter moins que laisser manger la Mère. Le calcul la tient aux actes 1 et 3 pour un héros moyen, pas à l'acte 8, ni pour un héros fort, qui perd moins à foncer dès l'acte 1.
- **Ne doit pas changer** : la difficulté des combats ordinaires et d'élite. Un réglage se fait en donnée (`encounters.json`, `enemy.json`), pas en code.
- **Résultat** : ✅

## T17 — Windows, et le son
- **Atteindre la situation** : `flutter run -d windows` (la fenêtre s'ouvre maximisée). Si Smart App Control bloque l'exécutable, noter « Windows non testé ».
- **Faire** : (a) Jouer un combat contre chaque boss. Regarder la netteté des sprites, les emojis 🍖 💢 💧 👑 🌲, la fluidité à six ennemis, la console. (b) **À l'oreille** : un coup de boss ; une Ponte ; un Festin ; l'Écorce ; une Ramure annulée ; l'élan du Roi puis son Écrasement.
- **Attendu** : (a) tout comme dans le navigateur, **aucune exception** ; la ligne de la Couvée dans le tiroir de debug ne montre plus de bande jaune et noire. (b) Un coup porte son son et son élan ; Ponte, sablier d'œuf et élan du Roi ont un geste **sans** son d'attaque ; le Festin fait entendre la mort de la proie et un soin ; l'Écorce, un gain d'Armure ; une Ramure **annulée est muette** et sans élan.
- **Ne doit pas changer** : les sons des cartes et des ennemis ordinaires. Aucune musique n'est attendue.
- **Résultat** : ✅

## T18 — Les fiches anglaises du Seigneur et de la Couvée
*(B313 ; jamais vues ; celles de la Mère et du Roi l'ont été)*
- **Atteindre la situation** : **le jeu n'a pas de réglage de langue.** Sur Windows, il suit la **langue d'affichage** de Windows (Paramètres › Heure et langue › Langue), avec une reconnexion à la session. **Plus simple** : la version web dans un navigateur dont la première langue est l'anglais. Edge lancé avec `--lang=en-US` annonce bien l'anglais ; `flutter run -d edge --web-browser-flag="--lang=en-US"` devrait donc suffire, mais cette commande n'a pas été essayée.
- **Faire** : contre le Seigneur, lire les infobulles des trois actions, la fiche avant et après 50 %, une écorce brisée. Contre la Mère, lire l'infobulle et la fiche de la Couvée, et le Festin sans proie (T2 (c)).
- **Attendu** :
  - Seigneur : « Will attack the hero 3 times, for 4 damage per hit. » ; « Will gain 24 Armor. » ; « Will attack the hero for 28 damage. Cancelled if it has no Armor left at the end of your turn. » ; « The bark gives way! » ; « Without Armor, this blow will not land. » ; « Below 50% of its HP, the waking forest: Bark 10, then Antlers 28. » ; « The forest awakens! » ; « 🌲 Forest awake: Bark 10, then Antlers 28. » ; « Will attack the hero for 10 damage and gain 24 Armor. »
  - Couvée : « Hatching: 2 turns » ; « In 2 turns, a Venomous Spider will hatch: 48 HP, attack 6. Each egg destroyed weakens it. »
  - Festin sans proie : « Loses its turn. Next turn, Furious Bite: 24 damage. »
- **Ne doit pas changer** : aucun mot français dans une fiche ou une infobulle d'ennemi.
- **Résultat** : ✅

## T19 — À juger
*(rien n'est faux ici : le propriétaire tranche, une réponse par ligne)*
- **Atteindre la situation** : les combats déjà joués, T1 à T11.
- **Résultat** : ✅ — les onze points gardés tels quels, point par point :
  1. La phrase du coup qui couvre : « attaquera le héros pour 10 dégâts et gagnera 24 d'Armure » (T7) : gardé
  2. La tuile du tutoriel : « Le boss à affronter. La pastille est sa récompense. » (T11) : gardé
  3. L'infobulle du Festin sans proie : « Perd son tour. Au suivant, Morsure furieuse : 24 dégâts. » (T2) : gardé
  4. La fiche du Seigneur éveillé dit « Écorce 10 » et **omet les 24 d'Armure** (T7) : gardé
  5. La fiche du Roi **n'annonce pas qu'un slime sort** à un seuil (T5) : gardé
  6. Le voile bleu de l'Armure sur toute la barre, face à la maquette [`barre.png`](../../presentations/2026-12-16_vague_10_boss/barre.png) (T9) : gardé
  7. « L'écorce cède ! », vert mousse, traversé par le « −24 » bleu (T6) : gardé
  8. Le Festin rend des PV **sans nombre flottant** (T1) : gardé
  9. Ponte, Festin et tour de la Couvée montrent le signe d'attaque, les **épées croisées** (T1, T8) : gardé
  10. Les cris passent sur les **yeux** des créatures (T1, T4) : gardé
  11. « Le Roi se dresse ! » alors que sa silhouette ne change pas (T5) : gardé

---

## Ce qui doit rester inchangé
- **Les combats ordinaires et d'élite** : leurs ennemis, leur budget, leur réserve, le champion et sa roulette.
- **L'Araignée venimeuse et les slimes ordinaires** : leurs valeurs, leurs coups, leur riposte.
- **Les barres des ennemis ordinaires** : au-dessus de la tête, statuts et intentions compris.
- **Les phases d'avant** : l'Ogre, la Gargouille et le Démon enchaîné changent de phase à leurs seuils (encoche, cri, icône).
- **L'élan du Bourreau** : un tour de préparation, puis le coup ; le Gel l'annule.
- **Les soutiens** : le Chaman orc et la Liche mineure soignent et renforcent comme avant.
- **Les invocateurs d'avant** : leurs invoqués, leur limite, leur meute.
- **L'Armure des autres ennemis** : la briser n'annule aucun de leurs coups.
- **Le Gel** : 3 points pour un ennemi ordinaire ; le tour perdu, la pastille barrée.
- **La marque du Cavalier de la mort** : languette, médaillon, coup avant la phase ennemie.
- **Le héros** : sa barre, sa fiche, ses cartes, signatures, reliques, passif.
- **La carte** : ses chemins, ses repos, boutiques et événements.
- **La sauvegarde** : aucune en combat ; la reprise sur la carte ; effacée à la mort.
- **Le menu de debug** : absent d'une run normale (seul l'onglet « Journal » y reste, dans un build de debug).
- **Les autres écrans** : accueil, sélection du héros, boutique, événement, repos, deck, forge, dictionnaire.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| — | — | Aucun défaut | — | — |
