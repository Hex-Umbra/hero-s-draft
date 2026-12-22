# Brief — Le Gardien du gouffre (gardien_gouffre, boss)

**État :** **En jeu depuis la vague 3 des biomes (`0.7.3`).** livré — design, taille (460 pixels), quatre niveaux de feu et puits **validés par le propriétaire le 21/12/2026**, dans l'arène du Donjon.

## 1. Identité

- **L'idée** ([M55, M59, M61](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : il garde la porte des Enfers, où descend l'acte 4 après le Donjon, et l'ouvre d'un cran à 75, 50 et 25 % de ses PV. Qui le touche prend du Feu : 1 porte fermée, puis 2, 3 et 4. Son cycle : la Griffe, puis le Fouet de flammes. Il frappe peu, l'essentiel vient du Feu.
- **Ce que l'image doit porter :** des griffes, un fouet de flammes, une porte dont on lit l'ouverture (fermée, un, deux, trois crans).
- **L'allure, choisie par le propriétaire le 21/12/2026 : « cendre et ombre ».** Un grand corps décharné, noir de suie, une cape de cendre en lambeaux, des braises sous ses côtes ouvertes, un masque d'os. Écartés : le fer de la porte (un colosse dont l'armure a fondu dans la chair, un heaume sans visage) ; le démon classique, massif et cornu, aîné du Démon enchaîné.
- **Un dessin original :** un grand démon de feu et d'ombre est un ordre d'idée, jamais un modèle ; aucun nom ni aucune apparence d'une créature connue, dans le prompt non plus.
- **Ce dont il se distingue :** le Démon enchaîné (peau rouge, muscles nus, cornes en croissant), l'Élémentaire de feu (roche noire fendue de lave), le Seigneur cornu (ramure, crâne de cerf).
- **Famille, dossier, nom :** une famille neuve, `gardien_gouffre`, `art_src/sprites/gardien_gouffre/boss/`.
- **Niveau de détail :** celui des boss, le vocabulaire du tier 5 sous Z-Image.
- **Lieu :** le Donjon ; contrôlé dans l'[arène du donjon](../../../decors/dungeon/arene/dungeon_arene_brief.md).

## 2. Corps et pose

Réponses du propriétaire, 21/12/2026 :
- **Une seule figure, le feu qui monte** (choisi par le propriétaire) : le corps et la pose ne changent pas ; le feu de ses côtes, de ses yeux et de son fouet passe de la braise sourde au feu vif, **en quatre niveaux**, un par état de la porte (1, 2, 3 puis 4 Feu à qui le touche). Fait par le code sur la même figure : quatre sprites de même contour. Écartés : quatre sprites aux silhouettes différentes, comme la Bête en cage ; une figure fixe, où seule la porte change.

Proposé par l'agent avec cette question, sans correction du propriétaire :
- **Corps :** humanoïde mais pas humain, très grand et maigre ; des bras trop longs, terminés par de longues griffes ; la cage thoracique ouverte sur les braises.
- **Tête :** un masque d'os lisse, deux fentes de feu pour les yeux ; pas de cornes, celles du Démon enchaîné et du Seigneur cornu.
- **Pose :** de face, debout, un peu voûté, comme quelqu'un qui barre le passage ; une main griffue ouverte vers le joueur, l'autre tient le fouet bas. **Livré autrement, au choix du propriétaire :** droit, la main griffue refermée comme une serre (tour 6), le fouet dressé (bloc 3).
- **Taille : 460 pixels**, validée par le propriétaire le 21/12/2026, sous la borne des boss, 464 pixels (B292). La barre d'un boss est déjà en haut de l'écran en jeu (`boss_bar_layout.dart` : barre de 28 à 56, 10 pixels gardés au-dessus de la tête) : les « pixels sous la barre du haut » que `creature_arc.py` affiche supposent une barre au-dessus de la tête, et ne valent pas pour un boss.

## 3. Équipement

Réponses du propriétaire, 21/12/2026 :
- **La porte est un puits scellé au sol, sous lui** (choisi par le propriétaire le 21/12/2026, sur la planche `.work/gardien_gouffre_place_porte.png`). Dessinée par le code. Écartées : dans la grande arche du fond de l'arène ; une porte dressée derrière lui.
- **Trois anneaux de fer riveté, l'un dans l'autre, le ferment.** À chaque cran, l'anneau le plus proche du centre tombe dans le gouffre, et le feu s'élargit : les anneaux qui restent se comptent. Quatre états : fermé, un, deux, trois crans.
- **Il se tient sur un îlot, au milieu** (choisi par le propriétaire, sur la planche `.work/gardien_gouffre_puits.png`) : le centre du puits est un pilier de pierre qui ne tombe jamais ; le feu s'ouvre autour de lui, et il garde ses jambes. Écartés : devant, au bord (son corps cache le premier cran) ; il en sort, sans jambes.
- **À surveiller :** le Gardien se tient alors, noir, devant l'arche noire ; des gris de cendre plus clairs et la lueur du puits doivent tenir sa silhouette (bloc 4).

Proposé par l'agent avec ces questions, sans correction du propriétaire :
- **La Griffe :** une main griffue libre, ouverte vers le joueur.
- **Le Fouet de flammes :** dans l'autre main, un manche court et noirci, une lanière de flammes pleines, aux bords nets. **Dressé** (choisi par le propriétaire le 21/12/2026, dans l'arène, `.work/gardien_gouffre_fouet_arene.png`) : la lanière part sur le côté et sa pointe s'enroule en l'air, devant la pierre sombre ; au sol, comme le brief le voulait d'abord, elle se perdait dans le feu du puits ouvert. Sur son propre calque, dessiné par le code. Son feu monte avec celui des côtes.
- **Rien d'autre :** ni armure, ni couronne, ni chaînes.

**Résumé :** des griffes, un fouet de flammes dressé sur le côté, et sous ses pieds un puits à trois anneaux de fer dont il occupe l'îlot.

## 4. Tenue, couleurs, style

Réponses du propriétaire, 21/12/2026 :
- **Tout noir, les bords en braise** (choisi sur la planche `.work/gardien_gouffre_teintes.png`) : c'est la braise qui détache sa silhouette de l'arche noire. Écartés : une cape de cendre claire ; une cendre chaude, brun-gris. **La braise est dans la matière,** les lambeaux de la cape qui se consument comme du papier, et non un trait de contour : le liseré est abandonné depuis le 25/11/2026. Elle monte avec les crans, comme le feu des côtes, des yeux et du fouet.

Proposé par l'agent avec cette question, sans correction du propriétaire :
- **Tenue :** une longue cape de cendre noire, en lambeaux, ouverte sur le torse ; pas d'autre vêtement. Un corps sec, noir de suie, la peau craquelée comme du bois brûlé.
- **Masque et griffes :** un os vieilli, ivoire sale, ébréché et noirci sur les bords.
- **Feu :** orange, celui du puits et du statut Feu ; la seule couleur vive.
- **À éviter :** des ailes, des cornes, des muscles de culturiste, une tête de mort, une faucheuse d'Halloween. Sous Z-Image, ces mots ne s'écrivent nulle part.

**Résumé :** un géant décharné, noir de suie, au masque d'ivoire, dont la cape se consume par les bords ; l'orange du feu est sa seule couleur vive.

## Le prompt en cours

- **La figure livrée est un montage :** le corps est t2 a, le prompt du tour 1 avec la cape « a short tattered black cloak of ash ending at its knees, open over its chest, the torn edges of the cloak smouldering like burning paper with orange embers », sur la graine 803171 ; le reste est greffé par le code (tours 5 et 6). Aucun prompt ne la redonne d'un coup.
- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `--libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8`.
- **Vocabulaire :** celui du tier 5, avec la matière en mots. **Fond :** gris pâle froid, qui va à une créature noire et orange (le Slime de braise).
- **Mots tenus hors du prompt :** « demon », qui impose des cornes (le Démon enchaîné) ; « bone » et « skull », qui font une tête de mort (le Nécromancien novice, le Bourreau) : le masque s'écrit en ivoire ; « flame » et « glowing », qui allument tout le corps (le Slime de braise) : le feu s'écrit en braise, à sa place.
- **L'étalonnage (tour 1), six graines neuves :** la créature seule, sans fouet ni geste. Le fouet, puis la main ouverte, viennent ensuite, un à la fois, sur la graine retenue.
- **Prompt du tour 1 :** dark fantasy pixel art of a grim, menacing gaunt giant creature of soot and ash, one single very tall and thin creature standing upright, seen from the front at the viewer's eye level, facing the viewer, slightly hunched as if barring the way, its charred black skin cracked like burnt wood, its long thin arms hanging away from its body and ending in huge hands with long ivory claws, its smooth black head wearing a plain old ivory mask with no mouth, chipped and blackened along its edges, two narrow slanted orange ember eye slits, its black chest split open on orange embers burning between its black ribs, a long tattered black cloak of ash open over its chest, the torn edges of the cloak smouldering like burning paper with orange embers, clean readable silhouette, highly detailed, intricate ornate details, rich shading, charred wood texture, frayed burnt cloth, chipped ivory, full body, nothing else in the image, isolated on a solid flat uniform pale cold grey background, no texture, muted dark colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, textured background, vignette, gradient background, chibi (pour mémoire : Z-Image les ignore).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines neuves : 176826, 528938, 547106, 803171, 390843, 823915 | L'étalonnage : la créature seule, sans fouet ni geste | **803171** | La créature du brief sur les six, de face, debout, deux bras, deux mains, deux jambes ; un masque sans bouche, ni cornes, ni tête de mort, ni aile. Communs : droit plutôt que voûté ; des griffes courtes ; une cape en traîne, plus large que l'îlot du puits, qui cacherait le feu du premier cran. 176826 : cape rayée de bois, yeux noirs ; 528938 : yeux de braise, feu du torse net, cape trouée par la braise, le plus maigre ; 547106 : reflets de métal, yeux jaunes, la cape ne brûle pas ; 803171 : le plus massif, du bleu dans le feu ; 390843 : un pas en avant, des taches rouges sur le masque ; 823915 : bandes au ventre, peu de feu, yeux noirs |
| 2 (21/12) | trois tournures de la cape sur 803171 : a « a short tattered black cloak of ash ending at its knees » ; b « a ragged black cloak of ash hanging in torn strips to its calves, … its shins and clawed feet bare below it » ; c « a tattered black cloak of ash burnt away below its knees into uneven strips » | La cape, qui ne doit pas cacher le puits | **a** | Le corps, la pose et le col tiennent sur les trois ; le masque change un peu. a : la seule sans traîne, la cape finit en lambeaux à mi-mollet, les pieds dégagés, le bleu du feu parti, un torse plus étroit ; un masque plus lisse, au nez long. b : une traîne reste à gauche, du rouge vif dans les côtes. c : la traîne reste des deux côtés, du bleu dans le feu |
| 3 (21/12) | trois tournures du fouet sur t2 a, la phrase juste après les mains : a « its hand on the right side of the image gripping the short handle of a long whip of fire, the lash hanging straight down and curling in a loop on the ground » ; b « one hand holding a long fiery whip low at its side, the thick lash made of solid hard-edged tongues of orange fire coiling on the ground beside its foot » ; c « a long burning whip clenched in its fist on the right side of the image, its thick braided lash of embers falling to the ground and coiling there » | Le fouet de flammes | — | **« whip » donne une corde de cuir :** noire en a, brune en b avec une flamme à part, à côté d'elle, noire et tenue des deux mains en c. Et la phrase change toute la figure sur les trois : trois quarts, un pas en avant, plus maigre et plus voûtée, le grand col rétréci, un autre masque. Suite : le fouet se dessine par le code, sur la figure choisie (esquisse `.work/gardien_gouffre_fouet_esquisse.png`) |
| 4 (21/12) | le fouet dressé esquissé par le code sur t2 a, dans une toile élargie de 256 pixels à gauche (1280 × 1536), repeint à 0.5 (`--guide base --pose 0 --edges 0 --depth 0`) sur trois graines neuves : 131257, 819501, 134397 ; **seul le fouet est greffé**, le corps reste au pixel près (planche `.work/gardien_gouffre_t4_greffes.png`) | La matière du fouet | **aucune** : le manche passe entre le pouce et les doigts, la main ne le tient pas | La forme de l'esquisse tient sur les trois. 131257 : le manche raccourci, une griffe en travers ; 819501 : le manche le mieux dessiné, des miettes de feu autour ; 134397 : le plus propre, le manche entier |
| 5 (21/12) | le poing du tour 3 b, qui serre vraiment un manche, agrandi 1,5 fois et posé au poignet de t2 a ; la lanière redessinée depuis le bout du manche ; le tout repeint à 0.5 sur trois graines neuves : 550458, 106006, 691004 | La prise | **le montage**, flammes de 106006 | **Repeints, les trois poings sont à jeter :** « ringed handle » donne un anneau de pneu. Les flammes sont bonnes, 106006 la plus propre. Montage retenu pour la planche `.work/gardien_gouffre_poing_planche.png` : le poing du tour 3 b **sans repeinture** (poignet resserré, teintes de la main accordées par le code à celles de t2 a), les flammes de 106006, et le départ de la lanière redessiné, fin au bout du manche |
| 6 (21/12) | trois tournures de la main ouverte sur t2 a, graine 803171, sans le fouet : a « its hand on the right side of the image reaching toward the viewer, palm open and fingers spread wide, each finger ending in a very long curved ivory claw » ; b « one hand hanging at its side, the other hand raised to waist height on the right side of the image, wide open with five spread fingers tipped with very long sharp ivory claws » ; c « ending in huge open hands with the fingers spread wide like talons, five very long curved pale ivory claws on each hand » | La main des griffes | **c, en greffe** (la main 1) | a change la figure et garde les mains refermées ; **b ouvre vraiment la main**, mais lève le bras et rend la traîne ; **c garde le corps de t2 a** et donne de longues griffes claires. Deux greffes par le code, sans repeinture : 1, la main de c ; 2, la main de b, retournée paume vers le joueur (planches `.work/gardien_gouffre_t6_mains.png` et `.work/gardien_gouffre_t6_arene.png`) |

## Après la génération

- **Anatomie (étape 4) :** deux bras, deux mains, deux jambes, un fouet, tenu. Corrigé par greffe, sur l'accord du propriétaire : le poing (tour 5) et la main griffue (tour 6).
- **Masque (étape 5) :** BiRefNet, propre, l'ombre peinte hors du masque ; la lanière et le poing y sont ajoutés par leurs propres masques.
- **Grille fine et niveaux de feu (étape 6)** : `python creature_gardien_gouffre_feu.py <figure> <masque> <sans_fouet> <fouet> <préfixe> --hauteur 460`. La créature et son fouet font 372 × 460, sur un canevas de 502 × 476 **centré sur les pieds**, le sol à 12 pixels du bas. Le corps est identique aux quatre crans ; seuls changent le feu (côtes, yeux, fouet, trous de la cape) et la braise qui remonte le bas de la cape, dès le cran 1.
- **Le puits** : `python creature_gardien_gouffre_puits.py <dossier>` ; dix calques sur un même canevas de 720 × 274, tous derrière la créature, les pieds au centre de l'îlot, en (360, 174). Du fond vers l'avant : margelle, feu, fût de l'îlot, anneaux 3, 2, 1 (ceux qui tiennent encore), flammes du cran, îlot. L'anneau 1 est le plus proche du centre : il tombe le premier. L'îlot, élargi, a un rayon de 108 pixels : les deux pieds y tiennent.
- **Le contrôle dans l'arène (étape 7), le 21/12/2026 :** les quatre crans sur [l'arène du donjon](../../../decors/dungeon/arene/dungeon_arene_brief.md), avec le puits, le Paladin et les barres de PV (`.work/gardien_gouffre_crans_arene.png`), et le contrôle ordinaire : `python creature_arc.py .work/gg_arc 2=<cran 3> --decor ../decors/dungeon/arene/dungeon_arene_donjon_detail.aseprite --heros <paladin>`. La tête y est à y = 71, sous la barre du boss (28 à 56). L'avertissement de l'outil, -21 pixels, ne vaut pas pour un boss (bloc 2). **Validé par le propriétaire.**
- **La tête, pour la carte du monde :** `gardien_gouffre_tete.png`, le masque, choisie par le propriétaire le 21/12/2026 : `python export_jeu.py ../sprites/gardien_gouffre/boss/gardien_gouffre_cran_0.aseprite ../sprites/gardien_gouffre/boss/gardien_gouffre_tete.png --calques Créature --taille 502x476 --tete 200,0,304,104 --eclaircir 1.15`. La vague 3 l'exporte en `head.png`.
- **À la vague d'intégration :** poser les calques du puits derrière le boss ; faire tomber un anneau à 75, 50 et 25 % ; la lueur du puits sur l'arène est de la maquette, pas un calque. La barre de PV du héros passe devant le bord avant du puits.
- **Ce qui reste à retoucher à la main dans Aseprite :** calque Créature, le poing, un peu plus sombre et plus anguleux que l'autre main ; calque Fouet, le départ de la lanière, au bout du manche.
- **Les fichiers livrés,** dans ce dossier : `gardien_gouffre_cran_<0 à 3>.aseprite` (Ombre, Créature entière sans la lanière, Fouet) ; `gardien_gouffre_puits_<calque>.png` ; `gardien_gouffre_figure_brute.png` (t2 a intacte), `_figure.png` (le montage), `_masque.png`, `_sans_fouet.png` (la figure, la cape finie sous la lanière) et `_fouet.png` (le masque de la lanière), d'où les quatre crans se rejouent.
