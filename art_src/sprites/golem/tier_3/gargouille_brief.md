# Brief — Gargouille animée (golem, tier 3)

**État :** **livrée le 04/12/2026 sur la grille fine ×1, deux sprites** — brief validé le 04/12/2026 ; figures sur la graine **804530** : éveillée, le tour 3 ; de pierre, la tournure v4 du tour 4, l'anatomie corrigée ; design et taille validés par le propriétaire à l'étape 7, dans l'arc, entre le Golem d'argile, l'Ogre et la Faucheuse, sur la forêt, le donjon et le cimetière, **à `H7`** dans la boîte `H7 × L9` : `gargouille_pierre.aseprite` à 209 × 316, la créature 201 × 300 ; `gargouille_eveillee.aseprite` à 222 × 316, la créature 214 × 300 ; la même échelle à 0,1 % près. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) : la croix du front simple sur la pierre, double sur l'éveillée, à unifier ; le glyphe à allumer orange sur l'éveillée, avec les yeux.

## 1. Identité

Proposé par l'agent le 04/12/2026, d'après le catalogue des ennemis (§4), B185 et B186 :

- **Famille :** `golem` : `art_src/sprites/golem/tier_3/`. **La forme de tier 3 de la famille Golem** (B186), au-dessus du Golem d'argile du tier 2 (`golem/tier_2/`).
- **Nom de la forme :** `gargouille` (fichiers `gargouille_*`) ; en jeu, « Gargouille animée ».
- **Tier :** 3 (B185), le vocabulaire du tier 3 du workflow.
- **Ce qu'elle fait en combat** (catalogue, pour mémoire) : en pierre, elle se couvre d'Armure, la signature de sa famille (B165), plus forte ; sous un seuil de PV, **l'éveil** : elle frappe deux fois (une phase, #15). Comment la phase se lit à l'écran est une question P de la vague 6, comme la rage de l'Ogre.
- **Lignée :** la forme haute du Golem d'argile, une créature animée qui gagne de l'Armure. Le brief du Golem la nommait déjà : **son argile pétrie à la main devait se distinguer de la pierre de la Gargouille.** **Un trait du Golem passe à la Gargouille pour lier les deux formes : le glyphe gravé au front**, qui l'anime (le propriétaire, 04/12/2026) ; le reste change, la pierre taillée au lieu de l'argile.
- **Biome :** forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7). Une gargouille de cathédrale en forêt : une ruine, une statue tombée d'un toit.
- **Une créature neuve,** qui ne repart d'aucune autre image.
- **Deux sprites : la Gargouille de pierre, puis éveillée** (le propriétaire, 04/12/2026). À la différence de l'Ogre, dont la rage n'a qu'un sprite, l'éveil se voit sur la créature : la statue figée, puis la même qui bouge. Proposé par l'agent : `gargouille_pierre.aseprite` et `gargouille_eveillee.aseprite`, un seul brief, les deux figures sur la même graine, au même cadrage (sous Z-Image, une graine garde sa créature d'un prompt à l'autre, « ce que le Kobold a appris » ; mais l'Ogre a montré qu'une phrase changée peut déplacer la composition). Le changement de sprite à l'éveil est une question de la vague 6.

**Résumé validé (04/12/2026) :** une gargouille de tier 3, la forme haute du Golem d'argile (`golem/tier_3/`, fichiers `gargouille_*`), dans la forêt ; de pierre taillée, le glyphe du Golem au front ; elle se couvre d'Armure, puis s'éveille sous un seuil de PV ; deux sprites, de pierre et éveillée, sur la même graine.

## 2. Corps et pose

Proposé par l'agent le 04/12/2026 :

- **Humanoïde :** à demi : la gargouille du gothique, un démon de pierre accroupi, deux bras, deux jambes de bête, des ailes. Elle sort d'abord en génération libre ; sous Z-Image, le guide OpenPose a fait perdre le pixel art à la Faucheuse.
- **Morphologie :** **un démon ailé cornu** (le propriétaire, 04/12/2026), **massif** (le propriétaire, après le tour 2 : « a massive heavy-set powerful body with a broad thick chest » à la place du torse sec), la gargouille des cathédrales : une tête de bête aux cornes recourbées, une gueule de crocs, un torse sec, des pattes arrière de bête griffues, des ailes de chauve-souris en pierre, une queue. « gargoyle » a une forme connue du générateur, plus que « golem » ou « ogre ».
- **Orientation :** de face, tournée vers le joueur.
- **Les deux poses** (le propriétaire, 04/12/2026 ; l'éveillée, les mains basses comme sur la v1 du tour 2, gardée telle par le propriétaire) : **de pierre, accroupie sur son socle**, les ailes repliées dans le dos, les mains posées sur les genoux, immobile ; **éveillée, dressée**, les ailes ouvertes, les griffes en avant, la gueule ouverte, la pierre fendue d'où tombent des éclats, le glyphe et les yeux allumés.
- **Taille :** **une boîte `H7 × L9`, 300 × 360 au plus, pour la forme éveillée** (le propriétaire, 04/12/2026) : un peu sous l'Orc et l'Ogre en hauteur, les ailes ouvertes en largeur. Les deux sprites à la même échelle, pour que la créature ne change pas de taille à l'éveil : la boîte se fixe sur la forme éveillée, ailes ouvertes, la plus grande ; la forme de pierre se met sur la grille à la hauteur qui garde cette échelle.

**Résumé validé (04/12/2026) :** un démon ailé cornu de pierre, de face, en génération libre d'abord : tête de bête aux cornes recourbées, gueule de crocs, torse sec, pattes arrière griffues, ailes de chauve-souris, une queue ; de pierre, accroupie sur son socle, ailes repliées, mains sur les genoux ; éveillée, dressée, ailes ouvertes, griffes en avant, gueule ouverte, éclats qui tombent ; la forme éveillée dans une boîte `H7 × L9`, la forme de pierre à la même échelle.

## 3. Équipement

Proposé par l'agent le 04/12/2026, validé tel que proposé par le propriétaire le même jour :

- **Arme, bouclier :** aucun : ses griffes et ses crocs en tiennent lieu. « weapon, sword, shield, axe » aux exclusions.
- **L'Armure, à l'image :** **sa peau de pierre elle-même**, épaisse, en plaques taillées sur les épaules, les avant-bras et le dos des ailes, comme une carapace sculptée ; de pierre, la surface est lisse et entière ; éveillée, elle se fend.
- **Le glyphe au front** (bloc 1) : taillé en creux dans la pierre ; **éteint sur la forme de pierre, allumé à l'éveil** avec les yeux, la seule différence de couleur entre les deux sprites ; c'est aussi le trait qui la rattache au Golem, dont le glyphe ne luit pas.
- **Le socle :** un bloc de pierre taillé sous ses pieds, sur la forme de pierre ; à l'éveil, **brisé sous elle**, des morceaux au sol.
- **État, facture :** une pierre ancienne de ruine : usée, mousse dans les creux, lichen, une aile ébréchée ; un cran de détail au-dessus du Golem, dans la matière.

**Résumé validé (04/12/2026) :** ni arme ni bouclier, griffes et crocs ; l'Armure est sa peau de pierre, en plaques taillées sur les épaules, les avant-bras et le dos des ailes, entière de pierre, fendue à l'éveil ; le glyphe au front et les yeux éteints de pierre, allumés à l'éveil ; un socle taillé, brisé sous elle à l'éveil ; une pierre ancienne de ruine, usée, moussue, une aile ébréchée.

## 4. Tenue, couleurs, style

Proposé par l'agent le 04/12/2026, validé tel que proposé par le propriétaire le même jour :

- **Tenue :** aucune, une statue nue de pierre.
- **La pierre :** **un gris de granit froid**, la pierre des cathédrales ; à surveiller dans l'arc, l'Ogre gris bleuté pâle et la Faucheuse aux os ivoire.
- **La lueur, à l'éveil :** la couleur du glyphe et des yeux, **un orange de braise**, chaud, qui se détache de la pierre froide et de la forêt.
- **Fond de génération :** ocre pâle, celui du gabarit : une pierre grise s'en détache (leçon du Slime de givre). À 24 couleurs, un petit accent se perd (la lueur des orbites de la Faucheuse, les yeux de l'Orc) : la lueur se surveille à la grille, et se reprend à la main s'il le faut.
- **À ne pas être :** les exclusions de base et du tier 3, plus ce qui la ferait mignonne ou héraldique. Sous Z-Image, le négatif ne joue pas : ces refus passent par « dark fantasy », « grim, menacing » et le vocabulaire du tier.

**Résumé validé (04/12/2026) :** une statue nue de granit gris froid aux ombres d'ardoise ; à l'éveil, le glyphe et les yeux luisent orange de braise ; fond ocre pâle ; rien de mignon ni d'héraldique.

## Le prompt en cours

**Validé avec le brief le 04/12/2026.** En génération libre, sous Z-Image Turbo et elusarca ; **la forme de pierre d'abord, sur six graines neuves** ; la forme éveillée se cherche ensuite sur la graine retenue (`--seed N --nom gargouille_eveil_v<n>`), en ne changeant que la phrase de la pose et de l'état :

`python comfy_gen.py gargouille_t<n> "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le prompt de la forme de pierre** (tel que validé ; les figures retenues l'ont reçu avec les changements du tour 3, le corps massif et le détail sculpté, puis ceux de v4, la vue de face symétrique et le socle mouluré) :

> dark fantasy pixel art of a grim, menacing gargoyle carved from cold grey granite, a horned demonic stone beast with curved ram horns, a fanged snarling maw, a lean sinewy torso, clawed beastly hind legs, bat-like stone wings and a long tail, a simple rune carved into its forehead, crouching motionless on a square carved stone pedestal, its clawed hands resting on its knees, its wings folded behind its back, a lifeless statue with dull empty stone eyes, thick carved stone plates on its shoulders, forearms and the backs of its wings, ancient weathered stone, moss in the cracks, patches of lichen, one wing chipped, clean readable silhouette, highly detailed, rich shading, rough stone texture, seen from the front, facing the viewer, full body, isolated on a solid flat uniform pale ochre background, no texture, cold grey granite with dark slate shadows, 16-bit, crisp pixels

**La phrase de la forme éveillée,** à la place de « crouching motionless … dull empty stone eyes » :

> rising up to its full height on a shattered stone pedestal, broken chunks of stone at its feet, its wings spread wide open, its clawed hands reaching forward, its fanged maw open in a roar, its stone skin cracked with deep fissures, stone shards falling from its body, the rune on its forehead and its eyes glowing ember orange

**Les exclusions :**

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, heraldic, coat of arms, weapon, sword, shield, axe, armor, clothes

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 693997, 570035, 899510, 515206, 568774, 754127 | Premier tour, l'étalonnage : le prompt de la forme de pierre du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | | Les six sont des gargouilles de pierre accroupies sur un socle taillé, cornes de bélier, ailes de chauve-souris, une queue ; ni membre ni arme en trop. **Le glyphe sort en petite croix gravée au front sur les six.** Les mains agrippent le bord du socle plutôt que les genoux, sauf sur 693997 (un avant-bras posé sur le genou). Les ailes à demi ouvertes, dressées, pas repliées. La gueule ouverte en grondement sur cinq. Le socle prend environ 40 % de la hauteur. La pierre gris moyen à sombre ; mousse sur 570035, 568774 et 754127 ; un éclat d'aile sur 899510 et 568774, qui sur 568774 laisse un trou blanc. 754127 est de trois quarts. Fond ocre, rosé sur 570035 et 754127 |
| 2 | 2 prompts sur 693997 (`gargouille_eveil_v1`, `v2`) | La forme éveillée : la phrase du brief à la place de la pose de pierre (v1), puis la même avec « standing upright on its two clawed hind legs » (v2) | — | 693997 retenue d'abord pour la forme de pierre, par le propriétaire (04/12/2026), copiée en `gargouille_pierre_figure_brute.png` et `gargouille_pierre_figure.png`. Sur les deux variantes, la graine garde sa créature ; dressée sur le socle brisé, blocs effondrés et éclats qui tombent, ailes grandes ouvertes, pierre fendue, gueule ouverte, **les yeux orange-rouge** ; les mains pendent au lieu de se tendre ; le glyphe change de forme et ne luit pas. v1 fine, v2 massive. Aucune retenue : le propriétaire garde la pose de v1, veut la créature plus massive et plus sculptée, sur six graines neuves, **la forme de pierre refaite ensuite sur la graine retenue** |
| 3 | 6 graines neuves : 159632, 380612, 58860, 284914, 406029, 804530 | La forme éveillée (la phrase de v1), et deux changements demandés par le propriétaire : « a lean sinewy torso » devient « a massive heavy-set powerful body with a broad thick chest » ; « intricately carved stone, sharp chiselled details » s'ajoute après « rough stone texture » | | Les six massives, dressées sur le socle brisé, ailes ouvertes, gueule rugissante ; ni membre ni arme en trop. Les yeux orange sur cinq, pas sur 380612. La croix au front sur 159632, 380612, 58860, 804530 ; un autre signe sur 406029 et 284914. Les mains en poings ou les griffes basses, aucune tendue. Du lichen jaune sur 159632, 406029 et 804530. Des plaques rondes aux épaules sur 58860, qui a aussi un trou blanc dans l'aile droite. Fond rosé sur 380612 et 58860 ; 804530 la plus massive, le détail le plus net |
| 3 bis | 1 prompt sur 804530 (`gargouille_pierre_v1`) | La forme de pierre refaite sur la graine de l'éveillée : le prompt de pierre du brief, avec le corps massif et le détail sculpté du tour 3 | **804530**, pour l'éveillée | 804530 retenue pour la forme éveillée par le propriétaire (04/12/2026), copiée en `gargouille_eveillee_figure_brute.png` et `gargouille_eveillee_figure.png` ; la forme de pierre 693997 aux archives (`archives/sprites/golem/tier_3/2026-12-04_pierre_graine_693997/`). La pierre v1 : la même créature, **la même croix double au front**, accroupie, un avant-bras sur le genou, les yeux éteints ; mais un peu de trois quarts, le socle en blocs bruts, un trait blanc parasite sur l'aile gauche. Le propriétaire veut des variantes |
| 4 | 3 prompts sur 804530 (`gargouille_pierre_v2` à `v4`) | « perfectly symmetrical front view, facing straight toward the viewer » à la place de « seen from the front, facing the viewer » (v2) ; « on a square pedestal of smooth carved ashlar blocks with a moulded rim » à la place de « on a square carved stone pedestal » (v3) ; les deux (v4) | **v4** | Retenue par le propriétaire (04/12/2026), copiée en `gargouille_pierre_figure_brute.png` et `gargouille_pierre_figure.png`. v2 et v4 de face, symétriques, **les deux mains sur les genoux**, comme le brief ; v3 encore de trois quarts. v4 : un socle bas et large, mouluré ; la croix simple, quand l'éveillée l'a double (à reprendre à la main) ; un petit éclat blanc sur l'aile gauche ; **la queue sort des deux côtés du socle** |

## Après la génération

- **Les corrections d'anatomie (étape 4) :** l'éveillée, aucune : une tête, deux bras, deux jambes, deux ailes, une queue qui descend entre les jambes et s'enroule à gauche du socle, deux ergots aux talons. **La forme de pierre, deux, sur `gargouille_pierre_figure.png`** (la brute reste telle que sortie), acceptées par le propriétaire (04/12/2026) : l'éclat blanc de l'aile gauche recouvert du gris sombre de l'aile ; **le second bout de queue, un crochet à gauche du socle, effacé** sur le fond ocre (une seule queue, qui s'enroule à droite) ; le bord de la jambe y reste droit sur environ 35 pixels de la figure.
- **Les masques (étape 5) :** `python comfy_masque.py ../sprites/golem/tier_3/gargouille_<forme>_figure.png ../sprites/golem/tier_3/gargouille_<forme>_masque.png`, `pierre` puis `eveillee`, BiRefNet ; propres : les ombres au sol retirées, ailes, griffes, queue et éclats entiers ; rien à effacer des figures avant eux.
- **La grille fine (étape 6) :** `python creature_grille.py ../sprites/golem/tier_3/gargouille_<forme>_figure.png ../sprites/golem/tier_3/gargouille_<forme>_masque.png ../sprites/golem/tier_3/gargouille_<forme>.aseprite --taille-h 7 --taille-l 9`. Les deux figures ont la créature à la même hauteur dans l'image (1285 et 1284 pixels, socle compris), et à peu près la même tête : **la même boîte les met à la même échelle**, sans calcul. Pierre : 209 × 316, la créature 201 × 300, 24 couleurs, 2 pixels en trait d'un pixel ; éveillée : 222 × 316, la créature 214 × 300, 24 couleurs, 7 pixels en trait d'un pixel ; la hauteur a décidé. **Les yeux orange de l'éveillée passent les 24 couleurs.** La pierre tire un peu vers le gris olive, l'éveillée vers le gris neutre.
- **Le contrôle dans l'arc (étape 7), le 04/12/2026 :** `python creature_arc.py .work/gargouille_arc 0=../sprites/golem/tier_2/golem.aseprite 1=../sprites/golem/tier_3/gargouille_pierre.aseprite 2=../sprites/golem/tier_3/gargouille_eveillee.aseprite 3=../sprites/ogre/tier_3/ogre.aseprite 4=../sprites/squelette/tier_3/squelette_faucheuse.aseprite --heros .work/heros_paladin.png`, les deux formes côte à côte pour la comparaison. La tête de l'éveillée est à 139 pixels sous la barre du haut, celle de pierre à 185. La silhouette se lit sur les trois décors, la pierre claire même dans le donjon ; le granit se distingue de l'argile du Golem et du gris bleuté de l'Ogre. Le socle prend près d'un tiers de la hauteur : la créature paraît plus petite que l'Ogre. **Validée à `H7` par le propriétaire (04/12/2026).**
