# Brief — Élémentaire de feu (elementaire, tier 4)

**État :** livré le 07/12/2026 — la v3 du tour 3 (graine 838016), sa colonne refaite par l'img2img 83973 du tour 5, design validé par le propriétaire, à `H8` (198 × 330). Il devait porter la base commune des trois ; le propriétaire a voulu un givre d'une autre silhouette (07/12/2026) : ce qui reste commun est l'entrave, la tête lisse et la couleur de la charge.

## 1. Identité

Proposé par l'agent le 07/12/2026, d'après le catalogue des ennemis (§5) et la fiche de la vague 8 :

- **Nom de la forme :** `elementaire_feu` (fichiers `elementaire_feu_*`) ; en jeu, « Élémentaire de feu ».
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : Chaque coup pose du Feu. Ce brief ne décrit que le sprite.
- **Sa place dans le trio :** le premier des trois : il porte la base commune, le corps et la pose.
- **Famille :** `elementaire`, une famille à part (le propriétaire, 07/12/2026), pas les formes hautes des slimes : `art_src/sprites/elementaire/tier_4/`.
- **Tier :** 4, le vocabulaire du tier 4 du workflow, trouvé sur le Chevalier spectral.
- **Les couleurs des charges, reprises des slimes :** le joueur lit la même charge à la même couleur, du tier 1 au tier 4 (feu : la braise et le charbon du Slime de braise ; givre : le bleu glacier et l'indigo du Slime de givre ; foudre : le violet-indigo et le jaune de la Foudre, B32, du Slime d'orage).
- **Biome :** la forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7).
- **Une créature neuve,** qui ne repart d'aucune image ; **un seul sprite**, sans phase.
- **Une base commune aux trois Élémentaires** (le propriétaire, 07/12/2026) : le corps et la pose se trouvent sur l'Élémentaire de feu ; le givre et la foudre gardent sa graine, et seul l'élément change dans le prompt. Trois frères à la même silhouette, qui se lisent comme une famille.
- **Les effets animés vont au moteur** (décision du propriétaire du 07/12/2026, sur le Chevalier spectral) : ce qui doit bouger ne se peint pas ; le brief donne le point d'ancrage de chaque effet, en pixels du sprite.

**Résumé validé (07/12/2026) :** un élémentaire de tier 4, de la famille neuve `elementaire` (`elementaire/tier_4/`, fichiers `elementaire_feu_*`), dans la forêt ; une créature neuve, un seul sprite ; les couleurs de sa charge, reprises des slimes ; la base commune des trois Élémentaires, trouvée sur le feu ; les effets animés au moteur.

## 2. Corps et pose

Proposé par l'agent le 07/12/2026, à valider. Ce bloc vaut pour les trois Élémentaires :

- **La matière du corps, la question propre aux élémentaires :** un élémentaire *est* son élément, mais ce qui bouge va au moteur. Trois façons de le peindre :
  - **A. un corps solide que l'élément habite :** du charbon et de la roche fendus de braise, de la glace, de la pierre d'orage veinée d'éclairs. Le plus sûr pour le masque, mais proche du Golem d'argile et de la Gargouille ;
  - **B. un corps fait de l'élément lui-même,** des flammes, du givre, des arcs, peint figé. Le plus « élémentaire », mais des bords flous, un halo que le masque garde, et une flamme peinte immobile sous la flamme animée du moteur ;
  - **C. l'élément en formes pleines et nettes** (proposé par l'agent) : un cœur de matière dense (une croûte de charbon, un bloc de glace, un cristal d'orage) d'où l'élément sort en formes opaques aux bords francs (langues de feu dures, éclats de glace, arêtes d'éclair figées), sans lueur ni transparence. La silhouette dit « feu » sans ressembler au Golem ; le moteur ajoute le mouvement par-dessus (braises, brume de givre, étincelles), à des points d'ancrage.
- **Humanoïde :** à moitié. Il sort en génération libre.
- **La silhouette** (proposé par l'agent) : **le haut d'un géant, sans jambes** : une tête sans traits sinon deux yeux, de larges épaules, deux grands bras aux poings lourds ; le bas du corps se resserre en une colonne tourbillonnante qui touche le sol. Elle se distingue des humanoïdes du bestiaire, et les trois éléments s'y prêtent (une colonne de flammes, de blizzard, d'orage).
- **Orientation :** de face, tourné vers le joueur.
- **Geste :** un geste d'attente menaçant, les deux bras écartés vers le bas, les poings serrés, prêt à frapper ; chaque coup pose sa charge.
- **Taille :** **une boîte `H8 × L7`** (330 × 300 au plus) : la carrure d'une forme haute, à la taille de l'Orc Furieux et du Chevalier spectral, large d'épaules.

- **La matière retenue : C, l'élément en formes pleines et nettes** (le propriétaire, 07/12/2026).

**Résumé validé (07/12/2026) :** pour les trois Élémentaires, un cœur de matière dense d'où l'élément sort en formes opaques aux bords francs, sans lueur ni transparence ; le mouvement est au moteur. Le haut d'un géant sans jambes, de face : une tête sans traits sinon deux yeux, de larges épaules, deux grands bras aux poings lourds, le bas en colonne tourbillonnante qui touche le sol ; les bras écartés vers le bas, poings serrés ; dans une boîte `H8 × L7` ; en génération libre d'abord.

## 3. Équipement

Proposé par l'agent le 07/12/2026, à valider. Ce bloc vaut pour les trois Élémentaires :

- **Arme et bouclier :** aucun. Ses poings sont ses armes : c'est d'eux que part la charge, à chaque coup.
- **Accessoires,** au choix du propriétaire :
  - **aucun :** l'élément pur, la silhouette la plus nette ;
  - **les restes d'une entrave** (proposé par l'agent) : des fers brisés aux poignets et un collier de fer au cou, gravés de runes, d'où pendent quelques maillons de chaîne rompue. Un élémentaire invoqué qui a brisé ses liens ; le même fer noir sur les trois, qui lie la famille, et le détail ouvragé du tier 4 sur une créature qui n'en a pas d'autre.
- **État, facture :** le fer noirci, fendu, rongé par l'élément (calciné, givré, piqué de foudre) ; les runes gravées, éteintes : rien n'y luit.
- **Les points d'ancrage du moteur,** relevés à la livraison : les deux poings (la charge du coup), les épaules et la tête (les braises, la brume, les étincelles), le pied de la colonne (le tourbillon au sol).

- **Les accessoires retenus : les restes d'une entrave** (le propriétaire, 07/12/2026).

**Résumé validé (07/12/2026) :** ni arme ni bouclier, les poings pour armes ; des fers brisés aux poignets et un collier de fer au cou, gravés de runes éteintes, des maillons de chaîne rompue qui pendent ; le même fer noir sur les trois, rongé par l'élément ; les ancrages du moteur aux poings, aux épaules, à la tête et au pied de la colonne, relevés à la livraison.

## 4. Tenue, couleurs, style

Proposé par l'agent le 07/12/2026, à valider. La tenue et le style valent pour les trois ; les couleurs se donnent par élément :

- **Tenue :** aucune. Le fer de l'entrave est son seul attribut.
- **Les couleurs, reprises des slimes de leur charge :**
  - **feu :** un cœur de croûte de charbon presque noir, mate, fendu de craquelures orange vif ; les langues de feu pleines, rouge-orange sombre à l'extérieur, orange puis jaune vers le cœur ; deux yeux jaune pâle, pleins ;
  - **givre :** un cœur de glace bleu glacier pâle et terne, qui blanchit vers le haut ; des ombres bleu profond, indigo au pied de la colonne ; des éclats et du givre blanc bleuté ; deux yeux blanc bleuté ;
  - **foudre :** un cœur de cristal d'orage violet-indigo sombre, aux volutes presque noires ; des veines et des arêtes d'éclair jaune vif, blanches au cœur, la couleur de la Foudre (B32) ; deux yeux jaunes ;
  - **le fer,** sur les trois : noir, aux arêtes gris acier, rongé par l'élément.
- **Fond de génération,** celui du slime de la même charge, qui a tenu au détourage : **gris pâle froid** pour le feu et la foudre, **ocre pâle** pour le givre (le bleu pâle de la glace se perdrait sur un gris pâle).
- **Mots à éviter :** « genie » et « djinn », que la colonne sans jambes appelle ; « golem », « rock » et « stone », qui en feraient un golem ; « lava », « magma » (le Slime de braise) ; « aura », « glow », « glowing », « smoke », « mist », qui peignent un halo ou un flou que le masque garde ; « spirit » et « ghost », qui appellent la transparence.
- **À ne pas être :** les exclusions de base et du tier 4 ; ni mignon, ni génie de lampe, ni golem de pierre, ni fantôme transparent ; rien de lumineux, aucun halo, aucune fumée ; ni jambes, ni armure, ni arme.

- **Les couleurs et les fonds proposés : validés** (le propriétaire, 07/12/2026).

**Résumé validé (07/12/2026) :** aucune tenue, le fer de l'entrave pour seul attribut ; les couleurs de la charge, reprises des slimes : le feu en croûte de charbon fendue d'orange et langues de feu pleines rouge-orange à jaune, yeux jaune pâle ; le givre en glace bleu glacier, ombres indigo, éclats blanc bleuté, yeux blanc bleuté ; la foudre en cristal violet-indigo veiné d'éclairs jaunes à cœur blanc, yeux jaunes ; le fer noir aux arêtes gris acier ; fond gris pâle froid pour le feu et la foudre, ocre pâle pour le givre ; ni génie, ni golem, ni fantôme, ni rien de lumineux.

## Le prompt en cours

**Validé avec le brief complet le 07/12/2026.** En génération libre, sous Z-Image Turbo et elusarca, six graines neuves au premier tour (l'étalonnage) :

`python comfy_gen.py elementaire_feu_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le prompt :**

> dark fantasy pixel art of a grim, menacing fire elemental, a hulking legless giant made of fire, the upper body of a giant with broad massive shoulders, a heavy chest and two huge long arms ending in heavy clenched fists, a featureless head with only two solid pale yellow eyes, his body a core of cracked charcoal black crust split by bright orange cracks, solid hard-edged tongues of fire bursting from his shoulders, back, head and arms in crisp opaque shapes, dark red-orange outside, orange then yellow toward the core, below the waist his body narrows into a twisting column of solid fire tongues that touches the ground, no legs, his arms held out and down at his sides away from his body, his fists clenched, ready to strike, broken iron shackles on both wrists and a heavy iron collar around his neck engraved with runes, short lengths of broken chain hanging from them, blackened scorched cracked iron with steel grey edges, clean readable silhouette, highly detailed, intricate details, rich shading, cracked charcoal crust texture, sharp hard-edged flame shapes, forged iron, seen from the front, facing the viewer, full body, isolated on a solid flat uniform pale cool grey background, no texture, 16-bit, crisp pixels

**Les exclusions** (sous Z-Image, le négatif ne joue pas : elles valent pour la trace, et les mots à éviter restent hors du prompt) :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, halo, genie, djinn, golem, rock, stone, lava, magma, aura, glow, glowing, smoke, mist, spirit, ghost, transparent, legs, armor, weapon

**Pour le givre et la foudre,** sur la graine retenue (`--seed N`), seuls changent : l'élément (« ice elemental », « storm elemental »), la matière du cœur et des formes, les yeux, la phrase « rongé par l'élément » du fer, la matière en mots et le fond.

## Le journal des tours
| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 838016, 964744, 576139, 632754, 300937, 764136 (`elementaire_feu_t1`) | Premier tour, l'étalonnage : le prompt du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | **838016** (le propriétaire) | **Le corps sort sur les six :** un géant de croûte de charbon fendue de braise orange, très musclé ; les langues de feu pleines, nettes, opaques, en couronne derrière les épaules et la tête, sur fond gris pâle uni. **La colonne sans jambes sort sur deux :** 838016, une colonne de flammes torsadée, et 964744, une jupe de flammes ; 764136 à moitié, des cuisses qui se fondent en une queue de flamme ; **576139, 632754 et 300937 ont des jambes**, debout dans un feu. **Aucun génie.** Le geste, les bras écartés vers le bas, les poings serrés, sur les six. **Les fers aux poignets et le collier à runes sur les six,** mais une ceinture de fer en plus, reliée aux fers par une chaîne, sur cinq. **Les têtes :** 838016 en tête de mort, la mâchoire à dents, sans que « skull » soit écrit ; 964744 un visage au nez et à la bouche, une flamme au sommet du crâne ; 764136 et 576139 une tête lisse aux yeux jaunes, la plus proche du brief. 300937 brun-rouge plus que charbon. Le feu sort peu du corps lui-même : la croûte domine, plus proche du golem que voulu |
| 2 | 3 variantes sur la graine 838016 (`elementaire_feu_t2_v1` à `v3`) | La phrase de la tête seule, à la place de « a featureless head with only two solid pale yellow eyes » : v1 « a smooth rounded featureless head of charcoal crust, with no mouth, no nose and no teeth, only two solid pale yellow eyes » ; v2 « a smooth bald head with a blank face, no mouth, no jaw and no teeth, only two solid pale yellow eyes set in the charcoal crust » ; v3 « his head a smooth egg-shaped dome of cracked charcoal crust with a blank face and no mouth, only two narrow solid pale yellow eye slits » | **v3** (le propriétaire) | **La graine garde sa créature sur les trois :** le même géant de charbon, la même colonne de flammes torsadée, le même geste, les mêmes fers aux poignets, la même ceinture et sa chaîne. **v3 donne la tête du brief :** un dôme lisse de croûte fendue, un visage vide, deux fentes d'yeux jaune pâle. v1 garde une bouche carrée et une mâchoire de masque ; v2 un visage à bouche et dents, presque la tête de mort du tour 1 : « no teeth » écrit les dents. **Le collier de fer du cou a disparu sur les trois :** la tête est rentrée dans les épaules, sans cou. Le feu sort toujours peu du corps : la couronne de flammes derrière les épaules et la tête |
| 3 | 3 variantes sur la graine 838016, la phrase de tête v3 du tour 2 (`elementaire_feu_t3_v1` à `v3`) | La phrase du collier seule, à la place de « broken iron shackles on both wrists and a heavy iron collar around his neck engraved with runes, short lengths of broken chain hanging from them » : les fers et leurs chaînes d'abord, puis v1 « a heavy runic iron collar locked around his thick neck, between his head and his shoulders » ; v2 « a thick short neck of charcoal crust ringed by a heavy iron collar engraved with runes » ; v3 « a wide heavy iron ring collar engraved with runes resting on his shoulders around the base of his head, a broken chain hanging from its front ring » | **v3** (le propriétaire) | **Le collier revient sur les trois.** v1 et v2 : un collier étroit à boucle, plus de chien que d'entrave. **v3 : un large anneau de fer posé sur les épaules, gravé de runes, une chaîne rompue pendue à son anneau avant,** le plus ouvragé. **Écrites avant le collier, les chaînes pendent des fers aux poignets** sur les trois, rompues, au lieu de relier les fers à la ceinture ; **la ceinture se réduit à une bande sur v1 et v2, et disparaît sur v3.** Le feu monte plus haut dans le ventre, depuis la colonne. La tête lisse aux fentes d'yeux tient sur les trois. Sur v3, une tache rouge plate à la hanche gauche, et deux petits crochets de chaîne isolés, au ventre et à la hanche droite |
| 4 | 3 variantes sur la graine 838016, la tête v3 du tour 2 et le collier v3 du tour 3 (`elementaire_feu_t4_v1` à `v3`) | La phrase de la matière du corps seule, à la place de « his body a core of cracked charcoal black crust split by bright orange cracks » : v1 « his body a core of broken charcoal black crust plates, solid hard-edged tongues of fire bursting out through the wide gaps between the plates » ; v2 « his body made of separate heavy plates of charcoal black crust held together by solid fire, flames showing in the wide gaps between the plates » ; v3 « his body a core of charcoal black crust split by wide burning cracks full of solid fire, the cracks widest on his chest, belly and joints » | | **La colonne sans jambes se perd sur les trois :** deux jambes sortent, debout dans un feu, sur v1 et v2 ; sur v3, des jambes qu'une langue de feu traverse. **« plates » fait une armure :** des plaques de croûte comme des pièces d'armure, la ceinture revenue sur v1 et v2. Le feu sort bien entre les plaques sur v1, en flammes pleines au ventre et à la poitrine sur v3 ; les craquelures pâlissent, gris clair plus que braise. La tête lisse et le large collier à runes tiennent sur les trois. Une phrase du corps entier change la créature, là où la tête et le collier, des parties, la laissaient en place. **Aucune retenue :** la v3 du tour 3 reste la figure (le propriétaire) |
| 5 | 3 img2img de l'esquisse à 0.6 : la graine 838016 (`elementaire_feu_t5_a`), et 284739, 83973 (`elementaire_feu_t5_b`) | L'image de départ seule : la v3 du tour 3, la bande rouge plate et le crochet de la hanche gauche, et les stries brunes du centre, repeints par le code en bandes de flammes en diagonale (rouge, orange, jaune) ; le prompt de la v3 du tour 3, `--guide base --pose 0 --edges 0 --depth 0 --denoise 0.6` | **83973, sa colonne seule** (le propriétaire), recollée sous le haut du corps de la v3 du tour 3 | **L'esquisse repeinte fait un tourbillon de flammes sur les trois,** sans pan de tissu ni crochet. **838016 garde le haut du corps presque à l'identique**, la tête, le collier à runes et sa chaîne, les fers ; il reste au centre de la colonne quelques stries beige rosé, plus petites. 284739 : une colonne de flammes tressées, lisse, mais le haut du corps change (le collier moins gravé, la tête plus sombre), et des débris au sol. 83973 : le tourbillon le plus fourni, plusieurs brins torsadés, mais le collier et la chaîne changent. À 0.6, la jointure de l'esquisse ne se voit plus sur aucune |

## Après la génération

**Étape 4, la figure :** `elementaire_feu_figure_brute.png` est la v3 du tour 3 sur la graine 838016, telle que générée. `elementaire_feu_figure.png` en est la copie corrigée : **le bas du corps vient de l'img2img 83973 du tour 5** (`.work/comfy/elementaire_feu_t5_b_s83973_d0.6.png`), le haut reste celui de la v3. Le collage, sur la bande `x` de 310 à 715 où se tient la colonne, hors des poings et des chaînes : à partir de `y` = 880, tout le pixel de 83973 ; de 780 à 880, seulement ses pixels de flamme (rouge > 170, vert > 50, bleu < 90, rouge − bleu > 110). Les deux fonds, gris pâle, diffèrent de moins de 4 niveaux ; la taille tombe au même endroit sur les deux images (les flammes commencent à `y` = 840 et 850).
La figure corrigée validée par le propriétaire, le 07/12/2026.

**Étape 5, le masque :** `python comfy_masque.py ../sprites/elementaire/tier_4/elementaire_feu_figure.png ../sprites/elementaire/tier_4/elementaire_feu_masque.png` (BiRefNet), propre au premier passage : la couronne de flammes, les trois chaînes et le pied de la colonne gardés, l'ombre peinte au sol retirée.

**Étape 6, la grille :** `python creature_grille.py ../sprites/elementaire/tier_4/elementaire_feu_figure.png ../sprites/elementaire/tier_4/elementaire_feu_masque.png ../sprites/elementaire/tier_4/elementaire_feu.aseprite --taille-h 8 --taille-l 7` : un canevas de 206 × 346, la créature en 198 × 330, 24 couleurs, 61 traits d'un pixel (les chaînes) ; la hauteur a décidé. Sans jambes, il est moins large que la boîte : `L4` dans une boîte `L7`.

**Étape 7, l'arc :** `python creature_arc.py .work/elementaire_feu_arc 0=../sprites/necromancien/tier_3/necromancien.aseprite 1=../sprites/orc/tier_4/chaman_orc.aseprite 2=../sprites/elementaire/tier_4/elementaire_feu.aseprite 3=../sprites/chevalier/tier_4/chevalier_spectral.aseprite 4=../sprites/orc/tier_3/orc.aseprite --heros .work/heros_paladin.png`, sur la forêt, le donjon et le cimetière : la tête à 109 pixels sous la barre, à la place 2.

**Les ancres du moteur,** en pixels du sprite à `H8` : la tête, entre les yeux, **(102, 62)** ; les épaules, **(44, 103)** et **(162, 103)** ; les poings, la charge du coup, **(30, 231)** à gauche de l'écran et **(173, 231)** à droite ; le pied de la colonne, le tourbillon au sol, **(102, 337)**.

**Livré à `H8`** (le propriétaire, 07/12/2026). Rien de signalé à retoucher à la main ; le crochet au bout de la chaîne du collier, sur le ventre, reste, au choix du propriétaire.
