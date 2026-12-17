# Le Roi des slimes — brief

**État :** **livré sur la grille fine ×1, design, taille et ombre validés par le propriétaire le 16/12/2026** (étape 7, dans l'arc, entouré de ses quatre petits slimes). 619 × 387, 24 couleurs, l'ombre qui suit le bord du pied (`--ombre-pied`). Exporté dans le jeu le 17/12/2026 (`assets/data/enemies/roi_slimes/`).

Le deuxième des trois boss de la forêt pour la `0.7.0`, sur une idée du propriétaire (15/12/2026).

## 1. Identité

**Validé par le propriétaire le 16/12/2026 :**

- **Famille, dossier, nom :** `slimes`, `slimes/boss/`, `roi_slimes`.
- **Niveau de détail :** celui des boss, le vocabulaire de la Mère des araignées, et non les aplats du tier 1.
- **Ce qui le relie à sa famille :** la cloche de gelée opaque à la base en lobes, les deux yeux ovales sombres, pas de bouche, et les couleurs des quatre petits slimes.
- **Ce qui le distingue :** sa masse, la couronne qu'il a avalée, et une gelée vieille et trouble.
- **Le ton :** menaçant. Le Slime de tier 1 est inoffensif par décision du propriétaire ; grossi tel quel, il resterait mignon.
- **Biome :** la forêt.
- **Un seul sprite** pour la `0.7.0`, sans image d'animation.
- **L'apparence, décidée par le propriétaire le 16/12/2026 :** « Il aura des petits aspects de chaque slime », mais « 1 seul et même slime avec les couleurs de chaque petit slime », pas un amas de plusieurs. Un corps, un visage, et dans sa gelée le vert du Slime, le violet veiné de jaune de l'orage, le bleu pâle et les pics du givre, le rouge craquelé d'orange de la braise.
- **Les pistes écartées** (planche `.work/roi_pistes.png`) : A, le gros slime couronné ; B, le glouton, les armes de ses victimes dans la gelée ; C, les quatre slimes fondus en un amas, l'idée la plus parlante pour le propriétaire, mais pas sous cette forme.
- **La couronne :** gardée, mais **dans le slime, « comme s'il l'avait avalée »**, et non sur sa tête (le propriétaire, 16/12/2026). Sa place et son état se décident au bloc 3.
- **La répartition des couleurs, choisie par le propriétaire le 16/12/2026 : par côtés** (la 1 de la planche `.work/roi_unique.png`). L'orage à gauche, le givre à droite, la braise au pied, le vert au visage, vus depuis le joueur. Les couleurs se fondent l'une dans l'autre, sans frontière nette. Écartées : par couches, du pied à la tête ; marbré, en taches dans la gelée verte.

## 2. Corps et pose

**Validé par le propriétaire le 16/12/2026 :**

- **Humanoïde :** non. De face, posé au sol, comme ses quatre petits slimes. Pas de bouche, pas de membres.
- **La silhouette : la montagne affaissée** (B de la planche `.work/roi_corps.png`). La tête en cloche de la famille, le corps qui s'affaisse sous son poids et déborde largement sur les côtés. Écartées : la cloche en géant ; le slime dressé aux deux bras de gelée.
- **Le regard : les paupières lourdes** (2 de la planche `.work/roi_regards.png`), les yeux ovales sombres de la famille à demi fermés, le dédain d'un roi. Écartés : les grands yeux ronds, les yeux obliques.
- **La taille, reprise au bloc 3 (620 × 400) :** 400 de haut au plus. Validée à 577 × 400 avec la couronne sur la tête ; la couronne avalée libère le haut, et le corps seul peut prendre cette hauteur.

## 3. Équipement

**Amendé le 16/12/2026, après le tour 1,** avec l'accord du propriétaire : la couronne est plus petite, plus bas et sur le côté ; plus d'éclair hors de la silhouette, seulement des veines dans la gelée.

**Validé par le propriétaire le 16/12/2026 :**

- **Ni arme ni bouclier.** Un seul objet : la couronne avalée.
- **Sa place : au ventre, basculée sur le côté, un peu décentrée, toute sous la gelée** (A de la planche `.work/roi_avale.png`). Écartées : les pointes qui percent la surface ; la couronne dans la tête, au-dessus des yeux.
- **Elle n'est jamais droite sous les yeux :** la première maquette, couronne presque droite au ventre, se lisait comme une bouche pleine de dents.
- **Son état :** de l'or vieilli et terni, cinq pointes, quelques pierres sombres, une pointe tordue. La gelée la verdit et l'assombrit.
- **La gelée reste opaque pour le décor** (décision du 26/11/2026, sur le Slime) : on voit la couronne à travers elle, jamais la forêt.
- **Les détails d'élément :** les pics de glace sur le flanc droit, les veines et deux petits éclairs sur le flanc gauche, les craquelures de braise au pied.
- **Aucun autre objet :** ni os, ni armes, ni petits slimes dans la gelée.
- **La taille :** 620 × 400, le corps seul ; la Mère fait 639 × 384.

## 4. Tenue, couleurs, style

**Validé par le propriétaire le 16/12/2026 :**

- **Tenue :** aucune, la gelée seule.
- **L'ambiance : les couleurs des petits slimes, vieillies et assombries** (B de la planche `.work/roi_teintes.png`). Écartées : les couleurs vives telles quelles ; la gelée très sombre où seuls les éléments brillent.
- **Les couleurs :** le vert d'eau trouble au visage et au ventre ; le violet indigo à gauche, veiné de jaune ; le bleu pâle givré à droite ; le rouge sombre au pied, craquelé d'orange. Elles se fondent l'une dans l'autre.
- **Les accents vifs, petits :** le jaune des éclairs, l'orange des craquelures, le blanc bleuté des pics.
- **La matière :** une gelée épaisse, lisse et brillante, trouble en profondeur, aux plis lourds ; le rendu riche de la Mère, pas les aplats du tier 1.
- **Fond de génération :** gris moyen : un fond clair imiterait le givre, un fond sombre l'orage.
- **Ce qu'il ne doit pas être :** mignon, une mascotte, un bonbon ou un gâteau à étages, un arc-en-ciel, un tas de plusieurs slimes ; avoir une bouche, des dents, des bras, ou une couronne sur la tête.

## Le prompt en cours

**Celui du tour 2, accepté par le propriétaire avec l'esquisse le 16/12/2026.** Celui du tour 1 est embarqué dans ses images (`comfy_meta.py lire`). Les cinq corrections acceptées par le propriétaire : des yeux ovales simples à paupière droite, plus hauts ; la couronne plus petite, plus bas, sur le côté, noyée sous la gelée ; des reflets, des bulles et un bord qui retombe, pour une gelée et non une peau ; plus d'éclair hors de la silhouette ; plus de « disdainful look », « eyelids », « head » ni « belly » dans le prompt, qui appelaient un visage.

- **Vocabulaire :** celui de la Mère, avec la matière en mots.
- **Prompt :** dark fantasy pixel art of a grim, menacing giant slime, one single enormous old slime, a huge sagging mound of thick glossy wet jelly, smooth and featureless, its jelly slumping under its own weight and spreading wide on the ground, its lower edge drooping in soft rounded drips, seen straight from the front at the viewer's eye level, only two small simple flat solid black oval eyes set high and wide apart, each cut straight across its top, nothing else on its smooth front, a small tarnished old gold crown drowned deep inside the jelly low on its right side, tilted on its side, dulled and tinted green by the murky jelly covering it, small air bubbles floating around it inside the jelly, one continuous body whose jelly slowly blends from one color to another, murky sea green in the middle, dark indigo violet on the left with thin jagged yellow lightning veins running inside the jelly, pale frosted blue on the right with sharp ice spikes growing out of it, dark ember red at the foot split by glowing orange cracks, clean readable silhouette, highly detailed, rich shading, bright wet highlights, light glowing through the thick jelly, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted aged colors, 16-bit, crisp pixels
- **Exclusions** (pour mémoire : sous Z-Image, le négatif ne joue pas) : face, nose, mouth, lips, cheeks, wrinkles, skin, flesh, eye sockets, eyebrows, human head, alien, ogre, rocks, boulders, stones, horns, cute, mascot, candy, cake, rainbow, several slimes, crowd, small slimes, teeth, smile, arms, hands, tentacles, crown on head, bones, weapons, cloud, halloween, cartoon, flat shading, simple shapes, mobile game, transparent, see-through background, scenery, landscape, ground details, grass, textured background, vignette, gradient background, halo
- **Esquisse :** `creature_roi_slimes_pose.py`, une image peinte de 1536 × 1024.
- **Recette du tour 2**, depuis `art_src/tools/` :
  `python creature_roi_slimes_pose.py .work/roi`
  `python comfy_gen.py .work/roi "<prompt>" --creature --guide base --pose 0 --edges 0 --depth 0 --denoise 0.5 --size 1536x1024 --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 3 --nom roi_t2_a --exclure "<exclusions>"`
  puis la même à `--denoise 0.6 --nom roi_t2_b`. Six images : seule la force change.
- **À la grille :** `--largeur 620`, 400 de haut au plus.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (16/12) | Depuis l'esquisse peinte, sans guide. Force 0.6 : A 142045, B 867003, C 236718 ; force 0.75 : D 313065, E 730450, F 578146 | Le premier tour ; seule la force change | Aucune ; le propriétaire accepte de refaire l'esquisse | **Tiennent sur les six :** la masse affaissée, la place des quatre couleurs, la vue de face, le fond uni. **Mais aucun n'est un slime :** la partie verte est devenue un visage de peau, avec des orbites, des joues, parfois un nez (D, F), et **la couronne sous les yeux est devenue une bouche** ouverte, ou tenue dans la bouche (A, B, D, E, F). La couronne est posée dessus, jamais sous la gelée. À 0.75, le corps se défait en quatre tas de pierres autour d'une tête : l'amas que le propriétaire a écarté. Les éclairs sortent en cornes ou en pointes dorées (A, B, C). **C est la plus proche :** pas de nez ni de bouche, les paupières lourdes, un seul corps ; des pics de glace aussi à gauche, une peau mate |
| 2 (16/12) | Depuis l'esquisse refaite, sans guide. Force 0.5 : A 504031, B 416350, C 232342 ; force 0.6 : D 200982, E 865770, F 469609 | L'image de départ et le prompt, les cinq corrections ; les forces, plus basses | **232342 (C)**, au choix du propriétaire le 16/12/2026, avec trois corrections | **Six slimes sur six :** un seul corps, une gelée brillante, les quatre couleurs à leur place, ni nez, ni bouche, ni peau, rien qui dépasse à gauche ; la couronne se lit prise dans la gelée. **À 0.5, les paupières droites tiennent sur les trois ; à 0.6, elles partent sur les trois :** des fentes tristes (D), deux billes rondes (E, F). **C, la plus aboutie selon l'agent :** le regard le plus net, des bulles en volume, la couronne teintée de vert sous son reflet. A : la couronne la mieux dessinée, celle qui se lit le plus vite. B : une couture noire en travers du corps, des bulles en simples cercles. D : une ombre peinte au sol, la couronne en mâchoire. E et F : les plus beaux plis de gelée ; E, un pic sombre au sommet ; F, les craquelures de braise en vrai réseau. **Commun aux six :** la limite du vert et du violet assez franche ; sauf sur F, les craquelures répètent cinq fois le motif de l'esquisse |

## Après la génération

- **La figure :** `roi_slimes_figure_brute.png`, la C du tour 2 telle quelle ; `roi_slimes_figure.png`, corrigée par le code le 16/12/2026 :
  1. la couronne de la A (504031), greffée au même endroit, un peu éclaircie et teintée de vert ;
  2. les cinq motifs de craquelures effacés, un réseau irrégulier dessiné au pixel de trois. Le propriétaire avait accepté celui de la F (469609) ; vu de près, il reprend lui aussi le motif de l'esquisse, relié par endroits ;
  3. la limite du vert et du violet fondue sur une bande de 120 à 190 pixels, les veines, les bulles et les yeux laissés nets.
- **Le masque :** BiRefNet, propre du premier coup, les sept pics de glace entiers.
- **La grille :** `python creature_grille.py ../sprites/slimes/boss/roi_slimes_figure.png ../sprites/slimes/boss/roi_slimes_masque.png ../sprites/slimes/boss/roi_slimes.aseprite --largeur 620 --ombre-pied`. La créature fait 619 × 387, 24 couleurs ; 36 essayées, sans gain visible à la taille du jeu. Il reste 52 pixels sous la barre du haut, la barre de PV posée.
- **L'ombre, validée par le propriétaire le 16/12/2026 :** `--ombre-pied`, une option neuve de `creature_grille.py`, qui suit le bord du pied. L'ombre ordinaire ne laissait que des traits sous ce pied plat, et `--ombre-corps` disparaissait tout entière dessous.
- **Ce qui reste à retoucher à la main, dans Aseprite, si on le veut :** rien d'obligatoire ; le bord gauche, violet sombre, se perd un peu sur le donjon, qui n'est pas son décor.
- **Les corrections de la figure** se sont faites par un script jetable : `roi_slimes_figure.png` et son masque sont la source, d'où la grille se rejoue. `creature_roi_slimes_pose.py` écrit l'esquisse du tour 2 ; celle du tour 1 n'est plus dans le script.
