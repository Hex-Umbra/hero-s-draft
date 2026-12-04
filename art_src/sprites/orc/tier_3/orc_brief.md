# Brief — Orc (orc, tier 3)

**État :** **livré le 04/12/2026 sur les index** — repris depuis sa figure retenue (la variante v3 de la graine 128491), sans régénérer (B114 : il n'est pas redessiné) ; design et taille validés par le propriétaire à l'étape 7, au centre de l'arc, entre le Squelette et le Golem, sur la forêt, le donjon et le cimetière, **à `H8`** : `orc.aseprite` à 318 × 346, la créature 310 × 330. Le sprite à 290 pixels du 29/11/2026 est aux archives, `archives/sprites/orc/tier_3/2026-12-04_hauteur_290/` ; le jeu l'affiche encore, jusqu'à l'export de la vague 6.

**État précédent, du 30/11 au 04/12/2026 :** **non livré depuis le 30/11/2026** (décision du propriétaire, à l'ouverture des sprites de la vague 4) : le sprite est antérieur aux index des tailles (`art_src/docs/tailles/`), et tous les ennemis y repassent. Sa reprise se tranche avec sa vague : la grille fine rejouée à une taille des index, ou une génération neuve. La version d'avant, la variante v3 de la graine 128491, validée à 290 pixels le 29/11/2026, est en jeu depuis la vague 3 bis et reste en place jusque-là.

**État précédent, jusqu'au 30/11/2026 :** en cours — **brief validé par le propriétaire le 29/11/2026** ; figure retenue : la variante v3 de la graine 128491 (tour 3), aux défenses réduites à de petits crocs. Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, au centre de l'arc, sur la forêt, le donjon et le cimetière), tel quel, à 290 pixels. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9), dont les yeux à remettre au rouge. L'Orc est un sprite entièrement neuf (B114 : aucun détourage de sa peinture), sur la nouvelle recette (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3. Le jeu affiche encore sa peinture, `assets/data/enemies/orc/sprite.png`, jusqu'à la mise en scène.

## 1. Identité

- **Famille :** `orc` : `art_src/sprites/orc/tier_3/`.
- **Nom de la forme :** `orc` ; en jeu, « Orc Furieux ».
- **Tier :** 3 (`enemy.json`, B48, B52). Le vocabulaire du tier 3 n'existe que sous SDXL, trouvé sur la Faucheuse : il est à trouver sous Z-Image.
- **Lignée :** première forme de la famille Orc, celle de la Puissance (B2). Aucun trait imposé par une autre forme.
- **Biome :** forêt, le seul lieu du jeu (B74) ; le contrôle se fait sur les trois décors de combat (étape 7).
- **L'ancien Orc :** **rien n'en est gardé** (décision du propriétaire du 29/11/2026). Ni le design, ni l'équipement, ni les couleurs de sa peinture ne s'imposent : c'est une créature neuve.
- **Ce qu'il fait en combat :** il attaque à 8, se renforce (Puissance +2), puis frappe à 12 : il monte en rage. De quoi nourrir le geste (bloc 2).

**Résumé :** un orc de tier 3, entièrement neuf, première forme de sa famille, dans la forêt ; un combattant qui monte en rage.

## 2. Corps et pose

- **Humanoïde :** oui. Il sort d'abord en génération libre ; le guide OpenPose ne se trace que si la pose voulue ne sort pas.
- **Orientation :** de face, tourné vers le joueur.
- **Geste :** **prêt au combat** (le propriétaire, 29/11/2026) : en garde, un appui large, le buste penché vers le joueur. Ce que tient chaque main se fixe au bloc 3.
- **Hauteur à l'écran :** **`H8`, 330 pixels de 1080p** (`--taille-h 8` à l'étape 6), choisie par le propriétaire le 04/12/2026 sur une planche qui comparait `H7` et `H8` dans l'arc : à `H7`, il n'était qu'à égalité avec le Squelette ; à `H8`, il domine l'écran, à la taille du héros. Avant les index, 290 pixels (`--hauteur 290`), validés le 29/11/2026.
- **Morphologie :** **massif** (le propriétaire, 29/11/2026). « Orc » n'a pas de forme arrêtée pour le générateur : la carrure s'écrit au prompt, en tête, avec le sujet. Les traits du visage, proposés par l'agent faute d'autre demande : deux défenses qui sortent de la mâchoire du bas, une mâchoire lourde, des arcades épaisses au-dessus de petits yeux.

**Résumé :** un orc humanoïde massif, de face, en garde, prêt au combat, de 290 pixels, le plus grand des ennemis de la mise en scène.

## 3. Équipement

- **Armes :** **une hache dans chaque main** (le propriétaire, 29/11/2026) : deux haches à une main, tenues en garde, comme le veut le geste du bloc 2. Les deux mains étant prises, **pas de bouclier**. « dual wielding » est voulu ici : il ne va pas aux exclusions, où l'ancien Squelette le mettait.
- **Accessoires :** non précisés. Proposé par l'agent, pour le tier 3 (de petits accessoires, la matière) : pas de casque ni d'armure de plaques, qui cacheraient la carrure ; quelques pièces de cuir et de petits trophées sont laissés au générateur, à juger au premier tour.
- **État et facture :** non précisés ; laissés au générateur, à juger au premier tour.

**Résumé :** deux haches à une main, une dans chaque poing, en garde ; pas de bouclier ; ni casque ni armure lourde.

## 4. Tenue, couleurs, style

- **Tenue :** **torse nu** (le propriétaire, 29/11/2026). Le bas, proposé par l'agent : un pantalon de cuir brun sombre et une large ceinture, pour se distinguer du pagne du Gobelin et du Kobold. Mots à éviter : « warrior », qui apporte l'armure du guerrier ; « berserker », qui est le nom d'une classe du héros.
- **Couleurs :** **la peau verte.** Proposé par l'agent : un vert profond et sombre, pour le séparer du Gobelin, olive clair ; des yeux rouges, pour la rage ; le fer des haches pour seul autre accent.
- **À ne pas être :** **ni chibi, ni orc de jeu mobile** (les deux refus du propriétaire). Sous Z-Image, le négatif ne joue pas : ces refus passent par « dark fantasy », « grim, menacing » et le vocabulaire du tier ; les exclusions restent écrites pour le journal.

**Résumé :** un orc massif torse nu, à la peau vert sombre, en pantalon de cuir brun, les yeux rouges, deux haches de fer ; rien de mignon, rien de clinquant.

## Le prompt en cours

**Validé avec le brief le 29/11/2026.** En génération libre, sous Z-Image Turbo et elusarca :

`python comfy_gen.py orc_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le prompt :**

> dark fantasy pixel art of a grim, menacing massive hulking orc brute dual wielding two one-handed iron axes, one axe in each hand, huge muscular bulky body, bare chest, two tusks jutting from a heavy lower jaw, thick brow ridge over small fierce red eyes, clean readable silhouette, highly detailed, rich shading, scarred skin texture, worn leather texture, chipped iron axe blades, front view, facing the viewer, battle-ready guard stance, wide stance, leaning forward toward the viewer, dark brown leather trousers with a wide belt, a few small bone trophies, full body, isolated on a solid flat uniform medium grey background, no texture, deep dark green skin with darker olive shading and deep forest green shadows, 16-bit, crisp pixels

**Les exclusions :**

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, helmet, plate armor, shield, cape, multiple heads

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 994728, 23020, 697243, 691701, 191788, 703954 | Premier tour, le prompt du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | — | Aucune retenue : le propriétaire veut les haches dirigées vers le sol. Six orcs massifs, de face, torse nu, les défenses, une hache dans chaque main sur les six ; pas de casque ni de bouclier. **La pose est figée et symétrique** sur les six : debout droit, les bras le long du corps, les haches dressées de chaque côté, au lieu de la garde penchée vers le joueur. Les haches sont à double tranchant et à long manche, plus proches de haches à deux mains. Le bas sort en pagne de cuir plutôt qu'en pantalon, sauf 703954 (pantalon sombre, baudrier, épaulière). La peau est un vert moyen, plus clair que voulu (23020 presque vert pomme) ; 697243 et 691701 sont les plus sombres, aux yeux rouges, avec des trophées d'os à la ceinture ; 691701 a un fond plus sombre, en dégradé |
| 2 | 6 graines neuves : 43123, 724584, 954986, 950131, 128491, 47235 | La pose des haches seule : « holding both axes low at his sides with the axe heads pointing down toward the ground » remplace « battle-ready guard stance » | **128491** | Retenue par le propriétaire (29/11/2026), copiée en `orc_figure_brute.png` et `orc_figure.png` ; les défenses à réduire. Les haches descendent sur quatre images : 43123 (pantalon gris sombre, une sangle en travers du torse), 128491 (la peau la plus sombre, les yeux rouges, un pagne brun-rouge), 47235 (un pagne, le fond plus sombre en dégradé) les tiennent basses, le fer vers le sol. 724584 les garde dressées, comme au tour 1. 954986 et 950131 ont des fers en trop : un fer au-dessus de l'épaule en plus des deux bas sur 954986, et des fers aux deux bouts des manches sur 950131. La pose reste droite et symétrique |
| 3 | 3 prompts sur 128491 (`orc_t3_v1` à `v3`) | Les défenses seules : « two small short tusks poking up from a heavy lower jaw » (v1), « two tiny stubby tusks barely jutting past the lower lip of a heavy jaw » (v2), « a heavy underbite jaw with two short little fangs, small tusks no longer than his teeth » (v3) | **v3** | Retenue par le propriétaire (29/11/2026), copiée en `orc_figure_brute.png` et `orc_figure.png` ; la figure du tour 2 est aux archives, `archives/sprites/orc/tier_3/2026-11-29_figure_tour_2/`. La graine garde l'orc sur les trois : le corps, les brassards, le pagne, les trophées et les haches basses ne bougent pas. v1 : des défenses d'environ moitié moins longues, la bouche fermée ; v2 : à peu près la même taille que v1, un peu plus fines ; v3 : la bouche ouverte en grimace, les dents serrées, deux petits crocs aux coins, à peine plus longs que les dents |

## Après la génération

- **Les corrections d'anatomie (étape 4) :** aucune. Une tête, deux bras, deux mains, une hache par main, chacune à un seul fer, deux jambes et deux pieds. Le manche de chaque hache remonte derrière la main jusqu'à la ceinture.
- **Le masque (étape 5) :** `python comfy_masque.py ../sprites/orc/tier_3/orc_figure.png ../sprites/orc/tier_3/orc_masque.png`, BiRefNet ; propre, l'ombre peinte retirée, les vides entre les jambes et entre les bras et le corps ouverts ; rien à effacer de la figure avant lui.
- **La grille fine (étape 6), le 04/12/2026, sur les index :** `python creature_grille.py ../sprites/orc/tier_3/orc_figure.png ../sprites/orc/tier_3/orc_masque.png ../sprites/orc/tier_3/orc.aseprite --taille-h 8` : 318 × 346, la créature 310 × 330, 24 couleurs, 1 pixel en trait d'un pixel de large ; la hauteur a décidé. Essayée aussi à `--taille-h 7` dans `.work/` : 281 × 300.
- **Le contrôle dans l'arc (étape 7), le 04/12/2026 :** `python creature_arc.py .work/orc_arc_h8 0=../sprites/zombie/tier_2/zombie.aseprite 1=../sprites/squelette/tier_2/squelette.aseprite 2=.work/orc_h8.aseprite 3=../sprites/golem/tier_2/golem.aseprite 4=../sprites/voleur/tier_2/voleur.aseprite --heros .work/heros_paladin.png`, puis la même à `orc_arc_h7` ; planche de comparaison `.work/orc_tailles_planche.png` (les trois décors, `H7` et `H8`). Le héros : `export_jeu.py ../sprites/heros/paladin/paladin.aseprite .work/heros_paladin.png --calques Créature --rogner`. À `H8`, sa tête est à 109 pixels sous la barre du haut (139 à `H7`). La silhouette se lit sur les trois décors ; le vert sombre se fond encore un peu dans les bords du donjon. **Validé à `H8` par le propriétaire (04/12/2026).**
- **Avant les index, la grille fine (étape 6), le 29/11/2026 :** `python creature_grille.py ../sprites/orc/tier_3/orc_figure.png ../sprites/orc/tier_3/orc_masque.png ../sprites/orc/tier_3/orc.aseprite --hauteur 290` : 280 × 306, la créature 272 × 290, 24 couleurs, 7 pixels en trait d'un pixel de large. Avec la réduction à 24 couleurs, les yeux rouges virent au brun-orange.
- **Avant les index, le contrôle dans l'arc (étape 7), le 29/11/2026 :** `python creature_arc.py .work/orc_arc 0=../sprites/slimes/tier_1/slime.aseprite 1=../sprites/gobelin/tier_1/gobelin.aseprite 2=../sprites/orc/tier_3/orc.aseprite 3=../sprites/squelette/tier_2/squelette.aseprite --heros .work/heros_paladin_lisse.png`, l'Orc au centre de l'arc. Le plus grand et le plus large des ennemis : sa tête est à 149 pixels sous la barre du haut. La silhouette se lit sur les trois décors ; son vert sombre reste plus foncé que la mousse de la forêt et que le Gobelin, et se fond un peu dans les bords sur le donjon. **Validé tel quel par le propriétaire (29/11/2026).**
