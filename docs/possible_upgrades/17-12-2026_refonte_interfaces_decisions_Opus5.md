# La refonte des interfaces — les décisions à appliquer

Date : 2026-12-17
Statut : **décisions du propriétaire, pas encore appliquées.** La refonte n'en est qu'aux maquettes : aucune ligne de code n'a changé. Ces décisions seront reprises au moment d'écrire la spec qui les appliquera au jeu.

Chaque décision porte un numéro **I** et renvoie à la maquette où elle a été prise. Les maquettes sont dans `docs/presentations/2026-12-17_menu_accueil_*`, indexées dans [`docs/INDEX.md`](../INDEX.md).

## 1. L'écran d'accueil

**I1 — Le style F3 : la scène d'abord** *(17/12, [le feu au milieu](../presentations/2026-12-17_menu_accueil_feu_central/index.html), puis [F3 finalisée](../presentations/2026-12-17_menu_accueil_f3/index.html))*. L'écran est un lieu en plein écran, avec les héros au repos et rien au milieu qui le recouvre. Le titre est en haut, les choix sont sur une bande de page déchirée le long du bas (le départ à gauche, en grand, avec sa destination ; les autres choix à droite, sur une ligne), et la partie en cours est sur une note épinglée dans un coin. Une confirmation est un feuillet épinglé au milieu.

**I2 — La règle vaut pour les autres écrans** *(17/12, [F3 finalisée](../presentations/2026-12-17_menu_accueil_f3/index.html), §« Ce que F3 fixe »)*. Le repos, la boutique et les écrans suivants reprennent la scène d'abord, la bande de page, les notes épinglées. Ce qui se lit longuement, comme le dictionnaire ou les notes de version, ouvre une page entière par-dessus la scène, qui reste visible autour.

**I3 — La scène de nuit** *(17/12, [l'écran retenu](../presentations/2026-12-17_menu_accueil_f3_retenue/index.html))*. Les trois héros sont assis sans armes autour d'un feu de camp allumé :
- le Paladin, à gauche, est adossé sur les mains, les jambes allongées vers le feu ;
- la Mage, à droite, est assise en tailleur et lit ;
- le Berserker est assis de face, derrière le feu.

Le cercle de pierres est vu à hauteur des héros, de côté. Les héros assis, le cercle et les flammes sont des images d'exploration : ils passeront par la chaîne des sprites avant d'entrer dans le jeu.

**I4 — La scène de jour** *(17/12, [le jour avec les sprites de face](../presentations/2026-12-17_menu_accueil_f3_jour_face/index.html))*. Le même camp, le matin : le feu est éteint et fume. Les trois héros sont debout, armés et vus de face. Ce sont les sprites de face existants, `assets/data/classes/<id>/portrait.png`, tels quels.

**I5 — Jour ou nuit, au hasard** *(17/12)*. À chaque lancement du menu, la scène est tirée au hasard : la nuit ou le jour. Elle ne dépend ni de la partie en cours ni de l'heure.

**I6 — Le placement des héros autour du feu** *(17/12, [le camp replacé](../presentations/2026-12-17_menu_accueil_f3_camp/index.html))*. Les héros sont posés sur une ellipse au sol, dans la perspective du cercle de pierres, chacun à son angle :
- le Paladin à gauche, la Mage à droite, le Berserker derrière le feu ;
- un héros au fond est plus petit, de 12 % pour le Berserker ;
- sur les côtés, une figure s'arrête à 8 pixels des pierres.

La même règle vaut pour les deux scènes et pour tout écran autour d'un feu.

**I16 — Les héros de l'écran d'accueil sont vivants** *(19/12, [les héros respirent](../presentations/2026-12-19_menu_sprites_vivants/index.html), en force normale)*. Dans les deux scènes, les trois héros respirent, balancent légèrement, leurs tissus bougent et la lumière varie sur leur corps :
- le mouvement vient du code seul : les pixels du sprite sont décalés par cases entières, dix fois par seconde, sans image redessinée ;
- les mains posées, les pieds et les armes plantées au sol ne bougent pas ;
- chaque héros a son rythme, de 3,8 à 5,4 secondes par souffle, pour qu'ils ne soient jamais synchronisés.

Les petites actions viennent ensuite, une par une (I17).

**I17 — Les petites actions des héros, la nuit** *(19/12)*. De temps en temps, à intervalles irréguliers, un héros fait un petit geste propre à son personnage :
- la Mage tourne une page de son livre *(validé le 19/12, [la Mage tourne la page](../presentations/2026-12-19_mage_tourne_la_page/index.html))* : neuf images de 0,1 s, toutes les 7 à 19 secondes ;
- le Berserker éternue, parce qu'il fait nuit, qu'il fait froid et qu'il est torse nu *(l'idée est du propriétaire ; validé le 19/12, [l'éternuement et la garde](../presentations/2026-12-19_eternuement_et_garde/index.html))* : il inspire par à-coups, un nuage de buée rabat les flammes, puis il frissonne ; 4 secondes, toutes les 30 à 46 secondes ;
- le Paladin s'assoupit pendant sa garde et sursaute, parfois à cause de l'éternuement *(proposition de Claude, validée le 19/12, même maquette)* : son heaume s'incline jusqu'à 20 degrés ; une fois sur deux, l'éternuement le réveille, sinon il se redresse seul.

**I18 — Des yeux dans la forêt, la nuit** *(19/12, idée du propriétaire, [des yeux dans la forêt](../presentations/2026-12-19_yeux_dans_la_foret/index.html), en quantité normale)*. Des paires d'yeux s'ouvrent dans la pénombre des buissons, derrière les héros, clignent, regardent ailleurs, puis se referment :
- quatre regards (le rôdeur, la bête curieuse, le hibou, les tout petits rouges) et vingt cachettes, environ cinq paires ouvertes en même temps ;
- elles disparaissent toutes quand le Berserker éternue, et reviennent une par une 5 à 13 secondes plus tard ;
- quand le Paladin s'assoupit, jusqu'à sept autres s'ouvrent plus près du camp, tournées vers lui, et filent dès qu'il se redresse.

## 2. Le choix du héros et du build

**I7 — Le héros se choisit sur l'écran d'accueil** *(17/12, demande du propriétaire)*. Pour une nouvelle partie, le joueur clique directement sur un des héros autour du feu, dans la scène de jour comme dans celle de nuit. Le héros choisi est mis en avant. **Au-dessus du feu de camp apparaît alors le bouton qui mène au choix du build** : les passifs et les cartes.

Ce que la décision change dans le jeu d'aujourd'hui :
- l'écran de sélection du héros (`HeroSelectionScreen`, [spec du 02/12](../superpowers/specs/2026-12-02-p05-selection-du-heros-design.md)) réunit aujourd'hui la classe, le passif et le deck ; il perd le choix de la classe et ne garde que le build, pour la classe choisie sur l'accueil ;
- l'écran d'accueil gagne un état de plus : un héros est choisi et le bouton du build est visible.

À trancher quand la spec l'appliquera :
- le libellé du bouton ;
- comment le joueur entre dans le choix du héros : en cliquant sur « Nouvelle partie », ou dès qu'il clique sur un héros ;
- où se place la confirmation d'écrasement quand une partie est en cours ;
- comment se lit qu'un héros est cliquable (survol, lumière, curseur) ;
- comment revenir en arrière depuis le build.

**I8 — Le bouton du build est une fumée au-dessus du héros choisi** *(17/12, [la fumée aux contours vivants](../presentations/2026-12-17_fumee_contours/index.html))*. Elle précise I7 : le bouton n'est ni une page ni un nuage dessiné, mais une masse de fumée, faite de particules, bien visible. Quand le joueur choisit un héros :
- la fumée sort du feu et se pose **au-dessus de la tête du héros choisi**, pas au-dessus du feu, où elle cachait le Berserker ;
- elle porte le libellé du bouton et le nom du héros ;
- un filet de bouffées monte sans cesse du feu, se courbe vers elle et la nourrit, pour qu'on voie d'où elle vient.

La masse ne se déplace pas d'un bloc : **ce sont ses contours qui bougent, dans tous les sens**. Ses bords ondulent, des bouffées gonflent et se rétractent sur son pourtour, son cœur respire, le tout lentement. Les petites bouffées du filet font de même, plus vite. Le texte reste immobile. La nuit, la fumée est grise, éclairée en orangé par-dessous ; le jour, au-dessus du feu éteint, elle est presque blanche. Au survol, elle s'éclaire.

Sa place se calcule à partir de celle du héros dans le camp (I6) : elle vaut pour les trois héros. Rejetés en chemin : la fumée pour tout l'écran du build, le nuage dessiné en pixel art, la fumée au-dessus du feu, la masse qui dérive d'un bloc, la fumée aux pieds du héros.

**I9 — Le panoramique vers le héros** *(17/12, demande du propriétaire, [la même maquette](../presentations/2026-12-17_fumee_contours/index.html))*. Un clic sur la fumée ouvre le build par un mouvement de caméra : le titre et la bande s'effacent, puis la caméra glisse et zoome vers le héros choisi, jusqu'à le poser **en bas, au milieu de l'écran du build**. Les autres héros restent dans la scène, dans l'ombre. Le retour au camp refait le chemin à l'envers. Dans la maquette, le zoom est le plus grand qui laisse le héros entre les deux pages du build sans montrer le bord du décor.

**Le Paladin sert d'exemple** *(17/12, décision du propriétaire)*. La maquette ne montre la fumée et le panoramique que pour lui, et cela suffit : il n'y aura pas de maquette pour le Berserker ni pour la Mage. À l'implémentation, la fumée (I8) et le panoramique (I9) du Paladin sont le modèle à reproduire pour les deux autres héros, avec le même calcul à partir de leur place dans le camp.

Le propriétaire l'a confirmé le 18/12, devant [le build avec le nouvel art des cartes](../presentations/2026-12-17_build_cartes/index.html) : le principe est validé sans maquette pour les deux autres héros.

**I10 — Le build en deux pages de papier autour du héros** *(18/12, [le build avec le nouvel art des cartes](../presentations/2026-12-17_build_cartes/index.html))*. À la fin du panoramique (I9), le build s'ouvre autour du héros, sur papier :
- le passif et les signatures sur une page à gauche, le deck sur une page à droite ;
- les statistiques du héros épinglées au-dessus de sa tête ;
- « Retour au camp » et « Partir » sur deux bouts de bande sous les pages.

Le propriétaire a jugé le panoramique et ce cadrage parfaits.

**I11 — Les cartes du build sont les cartes du jeu** *(18/12, la même maquette)*. Le build montre les cartes telles qu'elles sont en combat : le cadre en pixel art de leur rareté et, pour celles qui en ont un, leur art (§17 du [document de direction artistique des cartes](07-11-2026_direction_artistique_evolutive_cartes_Opus5.md)). Les cartes de départ sont communes : la Frappe, la Défense et Concentration montrent leur dessin en commune. Le propriétaire les juge lisibles à cette taille. Une carte survolée s'agrandit environ deux fois et peut déborder de sa page.

Une carte qui n'a pas encore d'art garde le cadre de la commune, et **son texte s'écrit dans la fenêtre**, à la place du dessin. C'est la règle en attendant le reste des arts : chaque carte qui reçoit le sien le montre à la place du texte.

Une carte prise monte légèrement, s'entoure d'or et reçoit un sceau rouge ; quand un groupe est plein, les autres pâlissent.

À trancher quand la spec l'appliquera :
- comment la fumée devient des particules du moteur dans le jeu.

## 3. La carte du monde

**I12 — La carte est le lieu de l'acte, vu d'en haut** *(18/12, [la carte du monde](../presentations/2026-12-18_carte_du_monde/index.html))*. La carte du monde applique I1 et I2 : la scène d'abord, le papier par-dessus. La scène est le lieu de l'acte lui-même, peint en pixel art et vu du ciel. Il remplace le parchemin uni d'aujourd'hui et défile de bas en haut : on entre par la lisière, en bas, et les boss attendent au fond, en haut.
- Chaque nœud est une clairière, reliée aux autres par des sentiers de terre qui suivent les liaisons de la carte.
- Un petit objet en pixel art, posé dans la clairière, dit le type du lieu.
- Les boss attendent dans des clairières de rochers, leur tête dans un médaillon, avec la pastille de leur récompense.

Le chemin se lit sur la carte :
- les lieux à portée s'éclairent ;
- les sentiers qui en partent s'allument ;
- le chemin parcouru garde la trace des pas ;
- les lieux traversés pâlissent.

Le papier reprend celui de l'accueil : le titre (l'acte et le lieu), une note épinglée pour le héros, une légende épinglée qu'on déplie, un feuillet épinglé près du lieu survolé, et la bande de page en bas, avec le départ à gauche et les autres choix à droite (deck, reliques, statistiques, chances, menu).

Rejetée : une carte dessinée à l'encre sur papier, posée sur la scène.

À trancher quand la spec l'appliquera :
- la lecture des pictogrammes des lieux, dessinés pour la maquette ;
- ce que dit la note du héros, à la place du panneau des statistiques d'aujourd'hui ;
- la carte vue d'en haut des autres lieux (le cimetière, le donjon), la forêt servant d'exemple ;
- comment la carte est produite : une image peinte par carte tirée, ou une forêt et des clairières assemblées par le jeu.

**I13 — La carte est un livre ouvert** *(18/12, [la carte dans un livre](../presentations/2026-12-18_carte_livre/index.html) puis [le livre et son signet](../presentations/2026-12-18_carte_signet/index.html))*. Ce livre remplace le papier de I12 : le titre, la note du héros, la légende épinglée et la bande de page du bas disparaissent. Le livre est fermé au milieu de la scène, puis s'ouvre : la couverture tourne sur sa tranche et devient la page de gauche.

La page de gauche porte le héros :
- son niveau, ses PV et son or ;
- « En route » et la destination du lieu survolé ;
- les boutons en sommaire : les reliques, les statistiques, les chances et le menu ;
- le deck entier, tenu à jour en direct : une carte gagnée y tombe sous les yeux du joueur, une ligne dit ce qu'il a gagné, et le sceau rouge du titre dit qu'une fusion est possible.

La page de droite porte la carte de l'acte (I12), dans un cadre, sous le nom de l'acte et du lieu. La légende est écrite sur un signet, un ruban de tissu rouge cousu d'or :
- il sort de la tranchefile ;
- il descend le côté gauche de la page de droite, contre la reliure ;
- il dépasse sous le livre, fourché.

Le feuillet épinglé près du lieu survolé reste.

**I14 — La carte se montre en deux moitiés** *(18/12, [la carte en deux moitiés](../presentations/2026-12-18_carte_moities/index.html))*. La carte ne défile plus, contrairement à I12.
- Au début de l'acte, la caméra cadre la moitié basse, zoomée pour remplir tout le cadre de la page : la lisière en bas, l'élite du milieu (celle que tous les chemins traversent) tout en haut, et rien au-delà.
- Quand cette élite est vaincue, sa récompense tombe d'abord dans le deck.
- Ensuite, la caméra fait un panoramique vers le haut, en un peu moins de deux secondes, et cadre la moitié haute de la même façon : l'élite en bas, les boss en haut. La page de gauche annonce que la route monte vers les boss.

Rejeté : une feuille de papier scellée de cire sur la moitié haute ([la carte scellée](../presentations/2026-12-18_carte_sceau/index.html)).

À trancher quand la spec appliquera I13 et I14 :
- le deck en direct avec un grand deck : des cartes plus petites ou une page qui défile ;
- quand le livre s'ouvre : à chaque arrivée sur la carte, ou une seule fois, pour se refermer en entrant dans un lieu ;
- le survol d'une ligne du signet, qui montre ces lieux sur la carte, ajouté par la maquette ;
- les boss ne se voient qu'après l'élite, donc le joueur ne connaît leur récompense qu'à mi-acte ;
- pouvoir revoir la moitié basse une fois en haut, ou non ;
- le haut des lieux du quatrième étage, visible au bas de la moitié haute, parce que la carte ne monte pas plus haut que les boss.

**I15 — Les menus de la carte sont les pages suivantes du livre** *(18/12, [les reliques, la page qui tourne](../presentations/2026-12-18_livre_reliques/index.html) ; les statistiques et les chances : [les autres pages du livre](../presentations/2026-12-18_livre_pages/index.html))*. Les fenêtres sombres posées sur la carte disparaissent. Un bouton du sommaire de la page de gauche tourne la page de la carte :
- elle se soulève sur la reliure, avec son signet, et passe à gauche en un peu plus d'une seconde, avec une ombre sur la feuille qui tourne et une autre sur la page qu'elle découvre ;
- son dos devient la page de gauche du menu, et la page d'en face en montre le détail ;
- « revenir à la carte », en bas de la page de gauche, ou la touche Échap, la tourne dans l'autre sens, et la carte revient là où on l'avait laissée.

Les reliques : à gauche, la vitrine des reliques du héros, dans l'ordre où il les a trouvées, chacune sur un socle teinté de sa rareté ; à droite, la relique choisie en grand (la dernière trouvée, ou celle qu'on survole), avec sa rareté, quand elle agit et son effet. Sans relique, la page reprend le texte du jeu. Chaque relique demande un dessin en pixel art : les vingt-huit n'ont aujourd'hui qu'un emoji.

Les statistiques : à gauche, un registre tenu à l'encre, une ligne par force du héros (les points de vie, le mana, la Puissance, la Maîtrise, la Chance et le Critique), chacune avec son pictogramme en pixel art, sa valeur et ce qu'elle touche ; le passif ferme le registre, sous un trait. À droite, le passif par défaut, ou la ligne survolée, avec ce qu'elle fait en une phrase.

Les chances : à gauche, les deux tables du jeu, les récompenses de niveau et le butin de reliques ; pour chaque rareté, la chance de départ, une flèche, puis celle du héros. Les options mythiques, tirées à part, sont nommées dessous. À droite, la table choisie en cent cases colorées par rareté, une par chance sur cent ; survoler une rareté n'allume que ses cases, et une ligne en donne le compte.

Chaque menu porte ses numéros de page : 2 et 3 pour les reliques, 4 et 5 pour les statistiques, 6 et 7 pour les chances.

À trancher quand la spec appliquera I15 :
- la couleur d'une chance qui baisse : rouge comme aujourd'hui, alors que moins de communes est une bonne nouvelle, ou neutre ;
- « Le menu », la quatrième ligne du sommaire : une page du livre aussi, ou le livre qui se referme ;
- les vingt-huit reliques et les sept forces à dessiner en pixel art.
