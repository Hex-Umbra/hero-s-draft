# Brief — Rat (rat, tier 1)

**État :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 30/11/2026** (étape 7, dans l'arc, deux rats à la place 0, sur la forêt, le donjon et le cimetière), à `H1 × L2` : la créature fait 89 × 120. Figure : la variante v2 de la graine 488672 (tour 4). Comparé à 135 et à 150 pixels, le propriétaire garde `H1` : **c'est la taille des autres sprites qu'il faut revoir**, le Slime, le Gobelin et le Kobold. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9).

## 1. Identité

Proposé par l'agent le 27/11/2026, d'après la demande, le catalogue des ennemis (§2) et le cadrage du bestiaire (§1.3). Confirmé par le propriétaire le 27/11/2026 :

- **Famille :** `rat`, le nom de la créature : `art_src/sprites/rat/tier_1/`.
- **Nom de la forme :** `rat` (fichiers `rat_*`), la forme de base de la famille, comme `squelette` pour le Squelette.
- **Tier :** 1.
- **Lignée :** une créature neuve. L'essai du 14/11, le Rat géant, est aux archives et ne sert pas de départ. Le Rat est la **forme de base** de la famille « Rat — la meute » : le Rat alpha (tier 2, plus tard, dans `rat/tier_2/`) devra le rappeler. Rien n'est arrêté d'avance (le propriétaire, 27/11/2026) : le Rat fixe seul la base, et l'alpha la reprendra.
- **Biome :** la forêt, pour le moment (le propriétaire, 27/11/2026). Le contrôle se fait dans l'arc, sur les trois décors de combat, la forêt (l'arène des pins), le donjon et le cimetière (étape 7) ; les fonds de fenêtre de `art_src/fonds/forest/` sont partis avec les cadres (B101).
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : 8 PV, 3 dégâts, un seul coup ; il prend une demi-place (#3), deux rats pour une place. Ce brief ne décrit que le sprite.
- **Ce que le cadrage fixe déjà pour l'image** (B17, amendée par B72, puis B101 et B104, mise à jour du 30/11/2026) : le Rat se lit plus petit qu'un autre ennemi. Il n'a plus de cadre ; son sprite est dessiné plus petit, sans mise à l'échelle, et il se place sur l'arc d'après sa largeur, comme ses voisins. Cette taille se tranche au bloc 2, sur les index des tailles.

**Résumé validé (27/11/2026) :** un rat de tier 1, créature neuve, forme de base de la famille `rat`, dans la forêt. Un petit ennemi fragile qui vient par deux, et qui se lit plus petit que les autres.

## 2. Corps et pose

Proposé par l'agent le 27/11/2026, sans réponse ; reposé le 30/11/2026, la taille sur les index et l'orientation rouverte, puisque le cadre en hauteur n'existe plus. **Validé tel quel par le propriétaire le 30/11/2026**, l'orientation de trois quarts face comprise :

- **Humanoïde :** non, un quadrupède. Il n'y a pas de guide OpenPose ; si la pose ne sort pas, le guide se trace en contours seuls (workflow, étape 2).
- **Morphologie :** « rat » décrit l'animal à lui seul, mais pas sa carrure. Proposé : un rat commun, maigre et nerveux, l'échine voûtée ; un museau pointu, de petites oreilles rondes, une longue queue nue. Ni bête énorme (ce sera l'alpha), ni rongeur dodu.
- **Orientation :** **de trois quarts face, en légère plongée, tourné vers le héros** : il se lit comme un rat, la queue visible, et reste face au joueur. La raison du précédent du Rat géant (13/11/2026), vu presque de face parce qu'un profil remplissait mal un cadre en hauteur, est tombée avec les cadres (B101).
- **Geste :** à quatre pattes, ramassé, la tête basse et en avant, la gueule entrouverte sur les incisives. Il menace sans se dresser : pas de rat debout sur ses pattes arrière.
- **Taille :** le plus petit ennemi de la scène (B17), et sur une demi-place : deux rats occupent la place d'un ennemi ordinaire sur l'arc, d'après leur largeur (B104). Proposé : **`H1 × L2`, une boîte de 120 × 150 pixels**, queue comprise, plus petite que le Slime (`petite_bete`, H2 × L3, 136 × 154 aujourd'hui). Pas de gabarit neuf : on en ajoute un quand le couple revient. La taille se juge dans l'arc (étape 7), deux rats côte à côte.
- **Le premier tour :** l'étalonnage, en génération libre sous Z-Image et elusarca, le rat seul, nommé en tête du prompt (sous Z-Image, la pondération ne joue pas : c'est l'ordre et la tournure qui comptent).

**Résumé validé (30/11/2026) :** un rat commun, maigre et nerveux, l'échine voûtée, museau pointu, petites oreilles rondes, longue queue nue ; de trois quarts face en légère plongée, tourné vers le héros ; à quatre pattes, ramassé, tête basse en avant, gueule entrouverte sur les incisives ; dans une boîte `H1 × L2` (120 × 150), le plus petit ennemi de la scène ; un premier tour d'étalonnage en génération libre.

## 3. Équipement

Proposé par l'agent le 30/11/2026, **validé tel quel par le propriétaire le 30/11/2026** :

- **Arme, bouclier :** aucun : c'est une bête. **Ce qui en tient lieu :** les incisives, longues et jaunies, visibles dans la gueule entrouverte ; les griffes des pattes avant, à peine lisibles à cette taille.
- **Accessoires :** **explicitement aucun** : ni collier, ni harnais, ni objet dans la gueule. Le générateur en ajoute volontiers : « collar, harness, armor, clothes » va aux exclusions.
- **État, facture :** un rat d'égout galeux : le pelage hirsute et clairsemé par plaques, une oreille entaillée, la queue écailleuse. Sans plaie ouverte ni sang : il reste de tier 1, simple et lisible.

**Résumé validé (30/11/2026) :** ni arme ni bouclier ; les incisives longues et jaunies, dans la gueule entrouverte, en tiennent lieu, et les griffes avant à peine ; aucun accessoire (« collar, harness, armor, clothes » aux exclusions) ; un rat d'égout galeux, le pelage hirsute et clairsemé par plaques, une oreille entaillée, la queue écailleuse, sans plaie ni sang.

## 4. Tenue, couleurs, style

Proposé par l'agent le 30/11/2026, **validé par le propriétaire le 30/11/2026, les yeux noirs** :

- **Tenue :** aucune : le pelage en tient lieu, décrit au bloc 3.
- **Couleurs du corps** (la phrase de palette, qui ne colore que le corps) : un pelage brun-gris sale, plus sombre sur l'échine, le ventre gris plus clair ; le museau, les oreilles, les pattes et la queue d'un rose terne, grisâtre, pas rose bonbon ; les incisives jaunies, seul accent chaud.
- **Les yeux :** petits, noirs et luisants, un point de reflet (choix du propriétaire, 30/11/2026). Les yeux rouges, écartés : l'Orc a montré qu'un petit accent rouge vire au brun à 24 couleurs.
- **Le fond du générateur :** gris pâle, et non l'ocre pâle du gabarit : un pelage brun et un ocre sont trop proches pour le détourage. Le Gobelin et le Kobold sont sortis sur gris pâle.
- **Ce qu'il ne doit surtout pas être :** mignon (ni rat de compagnie, ni souris de dessin animé, ni chibi), ni monstre mutant (ni rat géant, ni tête trop grosse, ni crocs de loup), ni cadavre (ni rat zombie, ni os visibles). Aux exclusions : « cute, pet, mouse, cartoon, chibi, mutant, giant, zombie, rotting, bones ».

**Résumé validé (30/11/2026) :** pas de tenue, le pelage en tient lieu ; un pelage brun-gris sale, plus sombre sur l'échine, le ventre gris clair ; museau, oreilles, pattes et queue rose terne grisâtre ; incisives jaunies, seul accent chaud ; petits yeux noirs luisants ; généré sur gris pâle ; ni mignon, ni mutant, ni cadavre.

## Le prompt en cours

Proposé par l'agent le 30/11/2026, **validé avec le brief complet par le propriétaire le 30/11/2026**. **Tour 1, l'étalonnage** : le rat seul, sans guide et sans geste (workflow, étape 1) ; la gueule entrouverte et la posture ramassée viennent au tour suivant, une chose à la fois. L'orientation y est déjà, sans quoi le générateur sort le profil. Le vocabulaire du tier 1 est celui du workflow ; sous Z-Image, la pondération est retirée et le négatif ne joue pas : le sujet vient en tête, et les exclusions restent écrites pour mémoire.

- **Prompt :** dark fantasy pixel art of a grim, menacing common sewer rat standing on all four legs, a lean wiry rat with a hunched arched back, a pointed snout, small round ears and a long bare scaly tail, simple readable silhouette, low detail, chunky simple shapes, flat colors, simple shading, three-quarter front view from slightly above, facing the viewer, mangy shaggy fur with patchy bald spots, one notched ear, small glossy black eyes, full body, isolated on a solid flat uniform pale grey background, no texture, muted colors, dirty grey-brown fur darker along the spine with a lighter grey belly, dull greyish pink snout, ears, paws and tail, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, highly detailed, intricate, detailed anatomy, chibi, pet, mouse, cartoon, mutant, giant, zombie, rotting, bones, collar, harness, armor, clothes
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, 6 graines neuves, depuis `art_src/tools/` :
  `python comfy_gen.py rat_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`
- **Guide :** aucun. S'il le faut, un guide en contours seuls (workflow, étape 2), après accord.
- **Taille à la grille :** `--taille-h 1 --taille-l 2` (120 × 150).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (30/11) | 6 graines neuves : 846584, 932330, 991954, 337280, 623735, 802333 | L'étalonnage : le rat seul, en génération libre, Z-Image et elusarca à 0.8, le prompt du brief | — (montré au propriétaire) | Six rats lisibles, à quatre pattes, aucun dressé, aucun membre en trop. Mais : tous de trois quarts profil, tournés vers la gauche, pas vers le spectateur ; tous dodus et ronds, l'échine arrondie plutôt que voûtée, les yeux grands : « lean wiry » n'a pas porté ; le pelage gris anthracite plutôt que brun-gris ; ni plaques pelées ni oreille entaillée lisibles. Fond gris uni sur quatre, un dégradé léger sur 991954 et 337280 ; une ombre peinte sous chacun |
| 2 (30/11) | 6 graines neuves : 56236, 86841, 55471, 334315, 376910, 32568 | L'orientation seule, ramenée vers la face à la demande du propriétaire : écrite en phrase, juste après le sujet (« seen from the front and slightly above, the rat walks straight toward the viewer with its head and face pointing directly at the viewer, its body foreshortened behind its head, its long tail curling out to one side behind it ») | — (montré au propriétaire) | La phrase a porté sur les six : tous de face, en plongée, le corps raccourci derrière la tête ; 56236 un peu de trois quarts. Mais la queue se dresse en arc au-dessus du corps sur les six, et rehausse la silhouette ; les corps restent ronds comme des boules, les têtes petites et les yeux grands, un air mignon ; le pelage reste anthracite. Fond gris, teinté de beige sur 376910, en dégradé sur 334315 ; une ombre peinte sous la plupart |
| 3 (30/11) | 6 graines neuves : 376691, 488672, 501484, 993348, 737741, 243219 | La carrure seule, portée dans le sujet, en tête du prompt (« skinny gaunt sewer rat standing on all four legs, with a thin bony body, a sharply arched spine and a narrow head ») ; « lean wiry … hunched arched back » retiré | — (montré au propriétaire) | La carrure a porté sur deux images : 501484, maigre, l'échine en crête, les pattes plus longues, le museau étroit, l'air le moins mignon du jeu ; 376691, allongé et étroit, un peu de trois quarts, le pelage tirant sur le brun. Les quatre autres restent ronds. 737741 a deux queues. L'orientation de face tient sur les six ; la queue reste dressée en arc. Fond gris uni, une ombre peinte sous la plupart |
| 4 (30/11) | 3 variantes sur la graine 488672, retenue par le propriétaire au tour 3 (`--seed 488672 --nom rat_t4_v1`…) | La queue seule : « its long tail curling out to one side behind it » remplacé par v1 « its long tail trailing low along the ground behind it », v2 « its long bare tail lying flat on the ground, curving out to one side behind it », v3 « its long bare tail dragging on the ground behind its hind legs » | **488672 v2**, retenue par le propriétaire | La graine garde le rat, un peu plus petit, la crête de l'échine effacée sauf sur v3. La queue monte encore au-dessus du dos sur les trois : vue de face en plongée, une queue posée au sol derrière le rat se dessine forcément plus haut que lui. v1 et v3 ont deux queues ; v2 une seule, qui part en diagonale vers le haut à gauche puis redescend le long du flanc droit |

## Après la génération

- **L'anatomie (étape 4), le 30/11/2026 :** quatre pattes (les deux avant, les deux arrière sur les côtés), une queue, deux oreilles, deux yeux. Rien à corriger. Une ombre peinte sous le rat, que le masque doit retirer. Ce que le brief voulait et que la figure n'a pas : le corps maigre (il est rond), le pelage brun-gris (il est anthracite), les plaques pelées, l'oreille entaillée, la gueule entrouverte sur les incisives.
- **Le masque (étape 5), le 30/11/2026 :** `python comfy_masque.py ../sprites/rat/tier_1/rat_figure.png ../sprites/rat/tier_1/rat_masque.png`. Rien effacé de la figure avant lui : le masque a retiré toute l'ombre peinte, et gardé les griffes et le bout de la queue.
- **La grille fine (étape 6), le 30/11/2026 :** `python creature_grille.py ../sprites/rat/tier_1/rat_figure.png ../sprites/rat/tier_1/rat_masque.png ../sprites/rat/tier_1/rat.aseprite --taille-h 1 --taille-l 2`, `--couleurs` et `--pieds` par défaut. Le sprite fait 97 × 136, la créature 89 × 120, 24 couleurs, 6 pixels en trait d'un pixel ; la hauteur a décidé : la queue dressée en prend près de la moitié, et le corps seul ne fait qu'environ 65 pixels de haut.
- **Le contrôle dans l'arc (étape 7), le 30/11/2026 :** deux rats côte à côte, le second en miroir, à 8 pixels l'un de l'autre, posés en un seul PNG à la place 0 (`.work/rat_paire.png`, tiré du calque Créature par `export_jeu.py --calques Créature --rogner`) : `python creature_arc.py .work/rat_arc 0=.work/rat_paire.png 1=../sprites/slimes/tier_1/slime.aseprite 2=../sprites/orc/tier_3/orc.aseprite 3=../sprites/gobelin/tier_1/gobelin.aseprite 4=../sprites/kobold/tier_1/kobold.aseprite --heros .work/heros_paladin_neuf.png`. Les voisins sont leurs versions d'avant les index des tailles.
- **La taille, le 30/11/2026 :** la grille rejouée dans `.work/` à 120, 135 et 150 pixels (`--hauteur H --largeur 150`), la paire posée sur la forêt à côté du Slime et du Paladin (`.work/rat_tailles_planche.png`). L'agent penchait pour `H2` ; **le propriétaire garde `H1`** : le Rat n'est pas trop petit, ce sont ses voisins, faits avant les index des tailles, qui sont à revoir.
