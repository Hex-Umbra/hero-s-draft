# Brief — Aberration difforme (aberration, tier 4)

**État :** abandonnée le 07/12/2026 (le propriétaire) : elle se détachait trop des autres ennemis ; le Docteur de la peste la remplace au tier 4.


## 1. Identité

Proposé par l'agent le 07/12/2026, d'après le catalogue des ennemis (§5) et la fiche de la vague 8 :

- **Famille :** `aberration`, une famille neuve (le propriétaire, 07/12/2026) : `art_src/sprites/aberration/tier_4/`. Elle est la première de sa famille ; ses formes plus hautes, s'il y en a, viendront plus tard.
- **Nom de la forme :** `aberration_difforme` (fichiers `aberration_difforme_*`) ; en jeu, « Aberration difforme ».
- **Tier :** 4, le vocabulaire du tier 4 du workflow, trouvé sur le Chevalier spectral.
- **Ce qu'elle fait en combat** (catalogue, pour mémoire) : un coup qui pose à la fois le Vulnérable et la Faiblesse (#5, pose d'un statut). Ce brief ne décrit que le sprite.
- **Lignée :** aucune. Une famille neuve ne rappelle aucune autre forme.
- **Les effets animés vont au moteur** (décision du propriétaire du 07/12/2026, sur le Chevalier spectral) : ce qui doit bouger ne se peint pas ; le brief donne le point d'ancrage de chaque effet, en pixels du sprite.
- **Biome :** la forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7), entre les autres ennemis du tier 4.
- **Une créature neuve,** qui ne repart d'aucune image ; **un seul sprite**, sans phase.

**La famille et le nom** validés (le propriétaire, 07/12/2026). **Sans parent :** la proposition de l'agent, que le propriétaire n'a pas contredite. La lecture des deux statuts sur le corps passe au bloc 2.

**Résumé validé (07/12/2026) :** une créature de tier 4, première forme de la famille neuve `aberration` (`aberration/tier_4/`, fichiers `aberration_difforme_*`), sans parent, dans la forêt ; une créature neuve, un seul sprite ; son coup pose le Vulnérable et la Faiblesse ; les effets animés au moteur.

## 2. Corps et pose

Proposé par l'agent le 07/12/2026, à valider. « Aberration » n'a pas de forme arrêtée pour le générateur : la morphologie s'écrit au brief, le sujet en tête. Trois silhouettes, toutes vues de face :
1. **l'amas :** un humanoïde mal assemblé, trop de membres et mal placés, trois bras de longueurs différentes, une épaule énorme, la tête enfoncée de travers dans le torse, des yeux en grappe ; il frappe d'un bras qui finit en massue d'os (`H8 × L7`) ;
2. **la chose rampante :** basse et longue, sur quatre membres trop longs aux coudes à l'envers, l'échine saillante, une gueule fendue à la verticale, deux bras qui traînent devant elle ; elle s'avance vers le joueur (`H6 × L8`) ;
3. **le colosse asymétrique :** un corps d'homme dont une moitié a muté : un côté maigre et presque normal, l'autre gonflé de chair, un bras énorme terminé par une griffe, l'autre bras atrophié ; la difformité se lit d'un coup d'œil, par le contraste (`H8 × L7`).

**La silhouette retenue : l'amas** (le propriétaire, 07/12/2026), dans une boîte `H8 × L7`, à revoir dans l'arc.

- **Humanoïde :** à peu près, mais trop de membres : un guide OpenPose ne connaît pas un troisième bras. Elle sort d'abord en génération libre, la morphologie écrite en tête du prompt, avec le sujet.
- **Orientation :** de face, tournée vers le joueur.
- **Morphologie :** un corps mal assemblé, de travers ; trois bras de longueurs différentes, deux d'un côté ; une épaule énorme ; la tête enfoncée de travers dans le torse ; des yeux en grappe ; un bras qui finit en massue d'os.
- **Geste,** deux propositions de l'agent, qui sortent en génération libre :
  - **la massue levée** au-dessus de l'épaule énorme, prête à frapper ; les deux autres bras tendus vers le joueur, les doigts écartés ;
  - **la massue qui traîne au sol,** trop lourde ; les deux autres bras écartés : une attente, tout en poids.

**Les deux statuts sur le corps,** une proposition : deux organes, un par statut, que le moteur peut ancrer. Ce qui ouvre la garde, le Vulnérable : une griffe ou une massue d'os. Ce qui vide les forces, la Faiblesse : des pustules ou une gueule qui crache. Ou rien sur le corps, tout au moteur.

**Le geste retenu : la massue levée** au-dessus de l'épaule énorme, prête à frapper ; les deux autres bras tendus vers le joueur, les doigts écartés (le propriétaire, 07/12/2026).

**Les statuts sur le corps :** le propriétaire n'a pas repris la proposition. Rien n'est ajouté au corps pour eux : la massue d'os, déjà dans la silhouette, sert d'ancre au coup, et le Vulnérable et la Faiblesse se font au moteur.

**Quatre bras** (le propriétaire, 07/12/2026, au tour 1) : à la place des trois bras de longueurs différentes ; la massue levée sur l'un, les trois autres tendus vers le joueur.

**Résumé validé (07/12/2026) :** l'amas, de face, en génération libre d'abord ; un humanoïde mal assemblé, trois bras de longueurs différentes, une épaule énorme, la tête enfoncée de travers, des yeux en grappe ; la massue d'os levée au-dessus de l'épaule, les deux autres bras tendus vers le joueur ; dans une boîte `H8 × L7`, à revoir dans l'arc ; les statuts au moteur.

## 3. Équipement

Proposé par l'agent le 07/12/2026, à valider :

- **Arme :** aucune tenue en main : **le corps est l'arme.** La massue d'os est le bout de son bras, de l'os brut, fêlé, soudé à la chair.
- **Bouclier :** aucun.
- **Accessoires,** deux possibles :
  - **aucun, écrit en positif** : le générateur ajoute volontiers une armure ; la chair nue se décrit, et l'armure s'exclut ;
  - **des restes de ce qu'il était avant :** des lambeaux de tissu pris dans la chair, une ceinture déchirée ; ils disent qu'il a été un homme, sans le rattacher à aucune famille.

**Aucun accessoire** (le propriétaire, 07/12/2026) : la chair nue, décrite en positif ; l'armure, les vêtements et les armes exclus.

**Résumé validé (07/12/2026) :** aucune arme tenue, le corps est l'arme : la massue d'os brut et fêlé au bout du bras, soudée à la chair ; ni bouclier, ni accessoire, ni tissu.

## 4. Tenue, couleurs, style

Proposé par l'agent le 07/12/2026, à valider :

- **Tenue :** aucune (bloc 3) : la chair nue.
- **Couleurs,** deux palettes possibles, loin des couleurs déjà prises (le vert vif du poison, à l'Araignée et au Gobelin ; l'orange du feu, le bleu du givre, le violet et le jaune de la foudre) :
  - **la chair livide :** une peau gris rosé, pâle, tendue sur les bosses ; du pourpre et du rouge sombre d'ecchymose dans les plis et les enflures ; l'os ivoire jauni de la massue ; des yeux petits, rouge sombre ;
  - **la chair à vif :** la même peau pâle, déchirée par endroits sur du muscle rouge sombre, là où le corps a poussé trop vite ; plus violent, plus près du gore.
- **Ce qu'elle ne doit pas être :** halloween, chibi, mignon ; **un zombie** (une chair grise ou verte qui pourrit) ; **un ogre ou un troll** (gros, mais bien bâti) ; **du gore** (du sang qui coule, des organes à l'air) ; **une créature à tentacules** à la Lovecraft, qui en ferait une autre famille.

**La palette retenue : la chair livide** (le propriétaire, 07/12/2026). Les exclusions proposées, non contredites, sont gardées.

**Résumé validé (07/12/2026) :** la chair nue, gris rosé et livide, tendue sur les bosses ; du pourpre et du rouge sombre d'ecchymose dans les plis et les enflures ; l'os ivoire jauni de la massue ; de petits yeux rouge sombre. Ni halloween, ni chibi, ni mignonne ; ni zombie, ni ogre, ni troll ; ni gore, ni tentacules.

## Le prompt en cours

Proposé par l'agent le 07/12/2026, à valider avec le brief complet. Sous Z-Image, le prompt négatif ne joue pas : ce qui manque s'écrit par ce qui le remplace (la chair nue plutôt que « sans armure », la tête enfoncée plutôt que « sans cou »).

> dark fantasy pixel art of a grim, menacing deformed aberration, a misshapen humanoid creature badly assembled from too many limbs, standing hunched and lopsided, three arms of different lengths, two of them growing from the same side of his body, one enormous swollen shoulder, his head sunk crooked deep into his chest between his shoulders, a cluster of small dark red eyes on his lumpy face, his longest arm ending in a huge club of raw cracked yellowed bone fused into the flesh, raised high above his enormous shoulder ready to strike, his two other arms reaching toward the viewer with spread fingers, his whole body bare naked flesh, pale greyish pink livid skin stretched tight over lumps and swellings, deep purple and dark red bruises in the folds and swellings, clean readable silhouette, highly detailed, intricate details, rich shading, livid bruised skin texture, swollen lumpy flesh, cracked bone, seen from the front, facing the viewer, full body, standing on the ground, isolated on a solid flat uniform pale cool grey background, no texture, 16-bit, crisp pixels

**Le vocabulaire du tier 4,** pour cette créature : livid bruised skin texture, swollen lumpy flesh, cracked bone.

**Les exclusions** (pour la trace) :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, halo, aura, glow, glowing, zombie, rotten, green skin, ogre, troll, blood, gore, guts, tentacles, armor, clothes, weapon

**Le premier tour,** l'étalonnage : 6 graines neuves, en génération libre (Z-Image, elusarca 0.8, 1024 × 1536), sans guide.

## Le journal des tours
| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 88872, 839824, 842779, 451025, 460206, 371134 (`aberration_difforme_t1`) | Premier tour, l'étalonnage : le prompt du brief, en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | **460206, avec quatre bras** (le propriétaire) | **Trois bras sur les six,** le bras levé et deux bras pendants aux griffes ; mais **symétriques,** un de chaque côté, et non deux du même côté. **La tête enfoncée dans le torse sort sur les six,** sans cou. **La massue sort en fémur tenu en main** sur les six, os ivoire jauni, et non en os soudé au bout du bras. **Le corps sort bâti en athlète,** musclé et symétrique : il se lit plus troll que mal assemblé. **Pas d'yeux en grappe :** une face de crâne aux dents découvertes (451025, 460206, 371134) ou une grimace de monstre (88872). **La chair livide** sort sur 839824 (gris rosé aux ombres bleues) et 460206 (rose aux ecchymoses pourpres) ; brune sur 88872 et 842779 ; olive sur 451025 et grise sur 371134, qui tirent vers le zombie. **839824 est la plus difforme :** de travers, une bosse sur l'épaule, la tête tombée sur le côté. Fond gris uni, une ombre peinte au sol sur les six |
| 2 | 3 variantes sur la graine 460206 (`aberration_difforme_t2_v1` à `v3`) | La phrase des bras seule, à la place de « three arms of different lengths, two of them growing from the same side of his body », et « his three other arms reaching » pour « his two other arms reaching » : v1 « four arms, an upper pair and a lower pair, two arms growing from each side of his body » ; v2 « four arms of different lengths and sizes, two of them growing out of his enormous shoulder » ; v3 « four arms, a big pair at his shoulders and a second smaller pair growing out of his ribs below them » | la greffe d'un quatrième bras (le propriétaire) | **Trois bras sur les trois, comme au tour 1 :** le bras levé à la massue, deux bras pendants aux griffes. **Le nombre de membres suit la graine :** la phrase ne l'a pas changé, sur aucune des trois. Le reste tient : la tête enfoncée, la face de crâne, la chair livide aux ecchymoses, le fémur tenu en main. **v1 :** presque l'image du tour 1. **v2 :** plus d'ecchymoses, l'épaule gauche de l'écran gonflée d'une bosse. **v3 :** plus musclé, la peau plus rose et plus lisse, moins d'ecchymoses, des yeux rouges cerclés |
| 3 | 3 esquisses greffées, repeintes à 0.5 sur la graine 460206, le prompt de v1 du tour 2 (`.work/aberration_difforme_t2_v1.txt`), `--guide base --pose 0 --edges 0 --depth 0` (`aberration_difforme_t3_g1` à `g3`) | Un quatrième bras, du côté droit de l'écran (le propriétaire, 07/12/2026). La figure du tour 1 réduite à 85 % et décalée de 30 pixels vers la gauche, pour faire de la place ; le bras pendant de droite découpé (polygone et masque BiRefNet), dupliqué, posé : g1 à 92 %, tourné de 12°, derrière le premier, décalé vers l'extérieur ; g2 à 70 %, tourné de 30°, devant, sortant des côtes ; g3 à 70 %, tourné de 125°, derrière l'épaule, levé vers le haut. Les esquisses : `.work/aberration_difforme_t3_g<n>_base.png`. Deux essais écartés avant le tour, sans génération : à pleine taille, le bras de derrière se cachait sous le premier, et le bras levé sortait du cadre | **g3** (le propriétaire) | **Quatre bras se lisent sur g1 et g3.** La repeinte à 0.5 change aussi le reste : la massue devient un os plus noueux aux bouts de vertèbres, la face plus crâne, les mains plus osseuses, les doigts à l'os ; plus de bosses d'ecchymose ; la palette tient. **g1 :** deux bras pendants côte à côte à droite, qui se fondent en un bras double ; deux mains nettes. **g2 :** le petit bras des côtes devient un moignon, un poing ou une tumeur : il ne se lit pas comme un bras. **g3 :** un bras levé à droite, la griffe ouverte, en face de la massue : la silhouette en V, la plus lisible ; les quatre bras se comptent d'un coup d'œil |
| 4 | 6 graines neuves : 588050, 358009, 95041, 73177, 360653, 539679 (`aberration_difforme_t4`) | **Relancé de zéro** (le propriétaire, 07/12/2026) : le prompt de v1 du tour 2, « a misshapen four-armed humanoid creature » dans le sujet, à la place de « a misshapen humanoid creature » (`.work/aberration_difforme_t4.txt`) | | **Quatre bras sur une seule graine, 588050 :** les deux bras du haut lèvent le fémur au-dessus de la tête, à deux mains, les deux du bas pendent, les griffes ouvertes ; une silhouette symétrique, ramassée ; des yeux rouges, la peau mauve livide. **Trois bras sur les cinq autres,** comme aux tours 1 et 2 : le bras levé au fémur et deux bras pendants. **Un slip ou un pagne** sort sur 95041 (gris) et 539679 (rouge), malgré la chair nue écrite ; **des plaies rouges à vif** sur 95041, près du gore. La chair livide, mauve et grise, sur les six ; une ombre peinte au sol sur les six |

## Après la génération

**Étape 4, la figure :** `aberration_difforme_figure_brute.png` est la repeinte g3 du tour 3 (`.work/comfy/aberration_difforme_t3_g3_s460206_d0.5.png`), telle que générée ; `aberration_difforme_figure.png` en est la copie, sans retouche. Elle vient de la figure 460206 du tour 1, réduite à 85 %, à laquelle l'agent a greffé un quatrième bras, puis repeinte à 0.5 (voir le journal). L'anatomie est juste : une tête enfoncée dans le torse, quatre bras et quatre mains (la massue d'os tenue en main à gauche de l'écran, levée ; un bras levé à droite, la griffe ouverte ; deux bras pendants aux griffes), deux jambes, des pieds griffus. La massue reste un os tenu en main, pas soudé au bras : le brief disait soudé, aucun tour ne l'a donné.

**Étape 5, le masque :** `python comfy_masque.py ../sprites/aberration/tier_4/aberration_difforme_figure.png ../sprites/aberration/tier_4/aberration_difforme_masque.png` (BiRefNet), propre au premier passage : la massue et les quatre bras gardés, l'ombre peinte au sol retirée.

**Étape 6, la grille :** le brief proposait une boîte `H8 × L7`. `python creature_grille.py ../sprites/aberration/tier_4/aberration_difforme_figure.png ../sprites/aberration/tier_4/aberration_difforme_masque.png ../sprites/aberration/tier_4/aberration_difforme.aseprite --taille-h 8 --taille-l 7` : un canevas de 267 × 346, la créature en 259 × 330, 24 couleurs, 13 pixels en trait d'un pixel ; la hauteur a décidé. Deux hauteurs de plus pour la comparaison, dans `tools/.work/` : `H7`, la créature en 235 × 300 ; `H9`, 282 × 360.

**Étape 7, l'arc :** `python creature_arc.py .work/aberration_difforme_arc 0=../sprites/orc/tier_4/chaman_orc.aseprite 1=../sprites/elementaire/tier_4/elementaire_foudre.aseprite 2=../sprites/aberration/tier_4/aberration_difforme.aseprite 3=../sprites/elementaire/tier_4/elementaire_givre.aseprite 4=../sprites/chevalier/tier_4/chevalier_spectral.aseprite --heros .work/heros_paladin.png` : la tête à 109 pixels sous la barre, à la place 2, en `H8`. La chair pâle ressort sur les trois décors, le donjon compris ; les quatre bras se comptent ; elle a la masse du givre. La comparaison des tailles : `.work/aberration_difforme_tailles` avec le Chaman, les trois hauteurs et le givre.
