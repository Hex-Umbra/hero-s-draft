# Brief — Chaman orc (orc, tier 4)

**État :** livré le 07/12/2026 — graine 688502 du tour 2, design validé par le propriétaire, à `H8` (214 × 330). À retoucher à la main, au choix du propriétaire : la peau brune vers le vert gris de la famille, le crâne cornu du bâton en sanglier.

## 1. Identité

Proposé par l'agent le 07/12/2026, d'après le catalogue des ennemis (§5), la fiche de la vague 8 et le brief de l'[Orc Furieux](../tier_3/orc_brief.md) :

- **Famille :** `orc` (le propriétaire, 07/12/2026) : `art_src/sprites/orc/tier_4/`. La forme haute de la famille de l'Orc, celle de la Puissance (B2).
- **Nom de la forme :** `chaman_orc` (fichiers `chaman_orc_*`) ; en jeu, « Chaman orc ».
- **Tier :** 4, le vocabulaire du tier 4 du workflow, trouvé sur le Chevalier spectral.
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : il soigne ou renforce les autres ennemis (#13, viser un allié) : le premier soutien du bestiaire. La Puissance est la signature de sa famille : l'Orc se renforce lui-même, le Chaman renforce les autres. Ce brief ne décrit que le sprite.
- **Lignée :** il reprend les traits de l'Orc Furieux, pour qu'on lise la même race : la peau vert sombre, les petits crocs, les yeux rouges. Mais c'est **un autre orc**, pas l'Orc Furieux devenu chaman : la tribu a ses guerriers et ses chamans.
- **Les effets du soutien vont au moteur** (décision du propriétaire du 07/12/2026, sur le Chevalier spectral) : le soin et le renforcement, la lueur qui va vers l'allié, se feront en jeu, animés. Le sprite porte le chaman et ses attributs, pas le sort en train de partir ; une lueur qui doit bouger ne se peint pas.
- **Biome :** la forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7), entre l'Orc Furieux et d'autres ennemis qu'il soutiendrait.
- **Une créature neuve,** qui ne repart d'aucune image ; **un seul sprite**, sans phase.
- **Un vieil orc décharné** (le propriétaire, 07/12/2026) : l'ancien de la tribu, le contraire de la masse de l'Orc Furieux.

**Résumé validé (07/12/2026) :** un orc de tier 4, forme haute de la famille de l'Orc (`orc/tier_4/`, fichiers `chaman_orc_*`), dans la forêt ; un autre orc que l'Orc Furieux, de la même race (peau vert sombre, petits crocs, yeux rouges) : un vieil ancien décharné ; il soigne et renforce ses alliés, et ces effets seront faits par le moteur ; un seul sprite.

## 2. Corps et pose

Proposé par l'agent le 07/12/2026, à valider :

- **Humanoïde :** oui. Il sort d'abord en génération libre.
- **Orientation :** de face, tourné vers le joueur.
- **Morphologie :** **vieux, voûté, décharné** : le dos courbé, les épaules tombantes, les bras et les jambes maigres et noueux, la peau qui pend, les côtes qui saillent. « Orc » n'a pas de forme arrêtée chez Z-Image, et il le dessine massif : la carrure s'écrit en tête, avec le sujet (le Rat, l'Orc). Sous Z-Image, « wiry sinewy » a dessiné des abdominaux d'athlète sur le Zombie : on écrit la vieillesse par ses signes (« frail old », « hunched back », « thin bony arms », « sagging wrinkled skin »), pas par des mots de muscle. Le visage de l'Orc : les petits crocs, une mâchoire lourde, les yeux rouges, et l'âge (rides profondes, oreilles longues et tombantes).
- **Geste :** un geste d'attente, qui sort en génération libre. Deux possibles :
  - **appuyé des deux mains sur son grand bâton**, planté devant lui : le vieil ancien qui tient debout grâce à lui ;
  - **le bâton dans une main, l'autre main tendue de côté, la paume ouverte** vers ses alliés : le geste du soutien ; la lueur que le moteur fera partirait de cette paume.
- **Taille :** **une boîte `H7 × L6`** (300 × 270 au plus) : voûté, il est plus petit que l'Orc Furieux (`H8`), plus grand que le Gobelin. Un bâton qui dépasse sa tête compte dans la hauteur (la Faucheuse) : l'arc dira s'il faut `H8`.
- **Le geste retenu : le bâton dans une main, l'autre main tendue de côté, la paume ouverte** vers ses alliés (le propriétaire, 07/12/2026) ; la lueur du moteur partira de cette paume.

**Résumé validé (07/12/2026) :** un humanoïde de face, en génération libre d'abord ; un vieil orc voûté et décharné, la peau qui pend, les côtes qui saillent, le visage de l'Orc vieilli ; le bâton dans une main, l'autre tendue de côté, paume ouverte ; dans une boîte `H7 × L6`, à revoir dans l'arc.

## 3. Équipement

Proposé par l'agent le 07/12/2026, à valider :

- **Le bâton :** dans la main droite du personnage, **planté au sol à côté de lui** ; plus haut que sa tête. **Un grand bâton de bois noueux, tordu**, sculpté de runes, **surmonté d'un crâne de bête** (de sanglier, aux défenses) ou d'un totem sculpté, d'où pendent des plumes, des os et de petits fétiches liés de cordelettes. **Rien n'y luit :** la lueur du soutien est au moteur.
- **La paume ouverte :** la main gauche du personnage, tendue de côté à hauteur de la taille, les doigts écartés, vide. Sous Z-Image, un côté peut sortir inversé : la figure se retourne en miroir.
- **Bouclier :** aucun.
- **Accessoires :** la richesse du tier 4 : **des colliers d'os, de dents et de griffes** sur la poitrine maigre, des bracelets de cuir et d'os aux poignets, des amulettes ; une coiffe (ci-dessous).
- **La coiffe,** au choix du propriétaire :
  - **un crâne de bête porté en coiffe**, de loup ou de sanglier, la peau qui retombe sur les épaules : une silhouette de chaman qui se lit de loin ;
  - **tête nue**, le crâne chauve et ridé, quelques longues mèches blanches tressées d'os.
- **État, facture :** vieux et usé, mais ouvragé : le bois poli par les mains, les os gravés, les cordelettes effilochées.
- **La coiffe retenue : un crâne de bête porté en coiffe** (le propriétaire, 07/12/2026), la peau qui retombe sur les épaules. Proposé par l'agent : **un crâne de loup** en coiffe, pour ne pas répéter le crâne de sanglier du bâton.

**Résumé validé (07/12/2026) :** un grand bâton de bois noueux sculpté de runes, planté au sol dans la main droite, surmonté d'un crâne de sanglier, plumes, os et fétiches pendus ; la main gauche tendue de côté, paume ouverte, vide ; pas de bouclier ; des colliers d'os, de dents et de griffes, des bracelets, des amulettes ; un crâne de loup en coiffe, sa peau sur les épaules ; rien qui luise ; vieux, usé, ouvragé.

## 4. Tenue, couleurs, style

Proposé par l'agent le 07/12/2026, à valider :

- **Tenue :** le torse nu et maigre, sous les colliers ; **la peau du loup de la coiffe en manteau** sur les épaules et le dos ; **un pagne de peaux et de cuir** effiloché, à la ceinture de corde chargée de sachets et de fioles ; pieds nus. La peau du manteau élargit la silhouette, qui sinon serait mince.
- **Mots à éviter :** « warrior » et « berserker » (l'Orc) ; « tribal chief » ou « war bonnet », qui appellent la coiffe de plumes d'une caricature : la coiffe s'écrit par ce qu'elle est, un crâne de loup ; « muscular », « wiry » et « strong » (bloc 2).
- **Les couleurs :**
  - **la peau :** le vert sombre de l'Orc Furieux, **vieilli : plus terne, tirant sur le gris**, pour qu'on lise la même race et l'âge ; les yeux rouges de la famille ;
  - **les matières :** la fourrure gris-brun du loup, l'ivoire des os et des crânes, le bois brun sombre du bâton, le cuir brun ;
  - **des peintures rituelles** sur la peau, le front, la poitrine et les bras : elles portent le chaman sur le donjon, où le vert sombre de l'Orc se fondait.
- **Fond de génération :** **gris moyen**, comme l'Orc : les os ivoire risquent d'imiter un fond ocre pâle au détourage (le Squelette).
- **À ne pas être :** les exclusions de base et du tier 4 ; ni massif ni musclé ; ni chibi, ni orc de jeu mobile ; rien qui luise ni qui brille (les effets sont au moteur) ; pas de coiffe de plumes.
- **Les peintures rituelles : blanches, de la craie d'os** (le propriétaire, 07/12/2026).

**Résumé validé (07/12/2026) :** le torse nu et maigre sous les colliers, la peau du loup en manteau, un pagne de peaux, une ceinture de corde à sachets et fioles, pieds nus ; la peau vert sombre de l'Orc vieillie, terne et grisée, les yeux rouges ; fourrure gris-brun, os ivoire, bois brun sombre ; des peintures rituelles blanches, de craie d'os ; fond gris moyen ; ni massif, ni mignon, ni lumineux, ni coiffe de plumes.

## Le prompt en cours

**Validé avec le brief complet le 07/12/2026 ; la phrase de la paume changée au tour 2.** En génération libre, sous Z-Image Turbo et elusarca :

`python comfy_gen.py chaman_orc_t2 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le prompt :**

> dark fantasy pixel art of a grim, menacing frail old orc shaman, an ancient hunched orc elder with a thin bony body, a bent back and drooping shoulders, thin bony arms and legs, sagging wrinkled skin and ribs showing on his skinny chest, a heavy lower jaw with two small fangs no longer than his teeth, deep wrinkles, long drooping ears, small red eyes, wearing the skull of a wolf as a headdress with the grey wolf pelt hanging down over his shoulders and back like a cloak, his right hand holding a tall gnarled twisted wooden staff planted on the ground beside him, the staff taller than his head, carved with runes and topped with a boar skull with tusks, feathers, bones and small fetishes hanging from it on cords, his left arm lifted and stretched out sideways away from his body, his open left hand held out at chest height with the palm turned up and the fingers spread, his left hand empty, many necklaces of bones, teeth and claws on his chest, leather and bone bracelets, a ragged loincloth of hides and leather with a rope belt hung with small pouches and vials, bare feet, white bone chalk ritual paint on his forehead, chest and arms, clean readable silhouette, highly detailed, intricate details, rich shading, wrinkled skin texture, coarse fur texture, carved bone, gnarled wood, seen from the front, facing the viewer, full body, isolated on a solid flat uniform medium grey background, no texture, dull greyish dark green aged skin with darker olive shading, 16-bit, crisp pixels

**Les exclusions** (sous Z-Image, le négatif ne joue pas : elles valent pour la trace) :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, halo, muscular, bulky, massive, young, warrior, armor, helmet, shield, feather headdress, war bonnet, glowing, magic effects

## Le journal des tours
| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 650862, 608372, 250988, 534238, 155024, 818144 (`chaman_orc_t1`) | Premier tour, l'étalonnage : le prompt du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | | **La vieillesse sort sur les six :** voûtés, décharnés, les côtes et les genoux saillants, la peau vert gris ; aucun orc massif ; le grand bâton noueux dans la main droite sur les six, le manteau de fourrure gris sur les six. **La paume ouverte ne sort sur aucune :** la main gauche pend le long du corps, les doigts crochus. **Le crâne du bâton sort cornu** (bœuf, bélier ou bouc), jamais en sanglier, sur les six. **La coiffe sort en capuche de loup aux oreilles dressées** sur cinq ; un vrai crâne de loup sur la tête sur 250988 seulement ; 608372 tête nue, cheveux gris, de trois quarts. **Les visages :** 650862 et 155024 en tête de mort (« skull » emporte le visage, comme au Nécromancien) ; 250988 et 818144 un vieux visage d'orc presque humain, ridé, les yeux rouges ; 534238 le plus orc, des crocs et une marque blanche au front. Les peintures de craie blanche en traits au front et sur les bras sur 818144, 250988 et 534238. Des fioles colorées à la ceinture. Fond gris uni, petite ombre peinte |
| 2 | 6 graines neuves : 221350, 688502, 858480, 866872, 281526, 875566 (`chaman_orc_t2`) | La phrase de la paume seule : « his left arm lifted and stretched out sideways away from his body, his open left hand held out at chest height with the palm turned up and the fingers spread » à la place de « his left arm stretched out to his side at waist height with the palm open and the fingers spread » | **688502** (le propriétaire) | **La paume ouverte sort sur les six :** le bras gauche levé de côté, la main ouverte à hauteur de poitrine, la paume vers le haut, les doigts écartés ; le placer en phrase a suffi. **Aucun visage en tête de mort.** Le bâton, le manteau, la capuche de loup aux oreilles et les peintures de craie blanche sur les six ; **le crâne du bâton toujours cornu**. **La peau :** brune sur 221350, 688502 et 875566, plus d'orc que de vert ; jaune pâle sur 858480, aux grands yeux noirs ; **vert gris, celui de la famille, sur 866872 et 281526**. 281526 : le visage le plus orc et le plus vieux, ridé, les yeux rouges, un rictus. 866872 : de longues mèches grises, deux crocs tombants, un manteau plus sombre, en tissu plus qu'en fourrure. **688502 retenue par le propriétaire,** malgré sa peau brune |

## Après la génération

**Étape 4, la figure :** `chaman_orc_figure_brute.png` est la graine 688502 telle que générée ; `chaman_orc_figure.png` en est la copie, sans retouche. L'anatomie est juste : une tête, deux bras (le droit tient le bâton, le gauche levé de côté, la paume ouverte vers le haut), deux jambes, un bâton. Le crâne du bâton est cornu, pas un sanglier ; la peau est brune plus que vert gris.

**Étape 5, le masque :** `python comfy_masque.py ../sprites/orc/tier_4/chaman_orc_figure.png ../sprites/orc/tier_4/chaman_orc_masque.png` (BiRefNet), propre au premier passage : le bâton, les cordelettes et les doigts écartés tenus, aucun reste du fond gris.

**Étape 6, la grille :** `python creature_grille.py ../sprites/orc/tier_4/chaman_orc_figure.png ../sprites/orc/tier_4/chaman_orc_masque.png ../sprites/orc/tier_4/chaman_orc.aseprite --taille-h 7 --taille-l 6` : à `H7`, un canevas de 203 × 316, la créature en 195 × 300, 24 couleurs ; 159 traits d'un pixel (les cordelettes, les fétiches, les doigts). **Livré à `H8`** (le propriétaire, 07/12/2026) : `--taille-h 8 --taille-l 6`, un canevas de 222 × 346, la créature en 214 × 330, 24 couleurs, 165 traits d'un pixel ; la hauteur a décidé. Le sprite à `H7` est archivé dans `art_src/archives/sprites/orc/tier_4/2026-12-07_h7/`.

**Étape 7, l'arc :** `python creature_arc.py .work/chaman_orc_arc 0=../sprites/necromancien/tier_3/necromancien.aseprite 1=../sprites/orc/tier_3/orc.aseprite 2=../sprites/orc/tier_4/chaman_orc.aseprite 3=../sprites/chevalier/tier_4/chevalier_spectral.aseprite 4=../sprites/golem/tier_3/gargouille_eveillee.aseprite --heros .work/heros_paladin.png`, sur la forêt, le donjon et le cimetière. Voûté et maigre, le Chaman se lit plus petit que l'Orc Furieux aux deux tailles ; le crâne du bâton est le haut de sa silhouette ; sa tête est à 139 px sous la barre, à la place 2, en `H7`.

**Le contrôle livré :** `python creature_arc.py .work/chaman_orc_livre` avec les mêmes voisins, sur le sprite à `H8` : la tête à 109 pixels sous la barre, à la place 2 ; le Chaman reste plus petit que l'Orc Furieux, voûté, et son bâton le grandit.

**L'ancre du moteur :** la lueur du soutien part du creux de la paume gauche, au pixel **(202, 111)** du sprite livré (`H8`) ; c'était (184, 101) à `H7`.
