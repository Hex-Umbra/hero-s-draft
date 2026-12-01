# Brief — Loup des ombres (loup, tier 2)

**État :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 01/12/2026** (étape 7, dans l'arc, au centre, sur la forêt, le donjon et le cimetière), à **`H5 × L5`** plutôt qu'au `H4` du brief : la créature fait 95 × 240. Figure : la graine 355234 du tour 1, debout, de face, sans geste. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — la lisibilité sur le cimetière, où le noir se pose sur un sol bleu nuit.

## 1. Identité

Proposé par l'agent le 01/12/2026, d'après la demande, le catalogue des ennemis (§3) et la fiche de la vague 5 :

- **Famille :** `loup`, une créature sans autre forme, sa propre famille à son nom : `art_src/sprites/loup/tier_2/`. La famille de jeu (B2) reste « à nommer » au catalogue.
- **Nom de la forme :** `loup` (fichiers `loup_*`), sans le complément, comme `zombie` pour le Zombie enragé.
- **Tier :** 2, le vocabulaire du tier 2 du workflow.
- **Lignée :** une créature neuve, qui ne rappelle aucune autre forme.
- **Biome :** la forêt, le seul lieu pour le moment. Le contrôle se fait dans l'arc, sur la forêt, le donjon et le cimetière (étape 7).
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : un cycle rapide, un critique haut, plusieurs coups par tour (#4). Un prédateur vif. Ce brief ne décrit que le sprite.
- **« des ombres » :** à trancher par le propriétaire — un grand loup noir de la nuit, une bête naturelle ; ou un loup surnaturel, fait d'ombre. **Une contrainte du workflow pour le second :** une créature n'est jamais transparente (décision du propriétaire du 26/11/2026) ; une ombre se rend donc opaque, par un pelage noir qui s'effiloche en mèches de fumée sombre, et non par un corps qu'on voit à travers.
- **« des ombres »** (le propriétaire, 01/12/2026) : **un loup noir naturel**, une bête de la nuit ; rien de surnaturel, ni fumée ni corps d'ombre.

**Résumé validé (01/12/2026)** — le propriétaire a répondu sur « des ombres » sans corriger le reste : un loup de tier 2, créature neuve, sa propre famille (`loup/tier_2/`, fichiers `loup_*`), dans la forêt ; un loup noir naturel, prédateur vif.

## 2. Corps et pose

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Humanoïde :** non, un quadrupède. Pas de guide OpenPose ; si la pose ne sort pas, un guide en contours seuls (workflow, étape 2), après accord.
- **Morphologie :** « wolf » se décrit à lui seul, mais pas sa carrure : proposé, **un grand loup sauvage, efflanqué et long sur pattes**, le poitrail profond, le ventre creux, le museau long et étroit, les oreilles dressées, le poil plus long et hirsute sur la nuque et les épaules. Ni chien, ni loup-garou, ni bête massive.
- **Orientation :** de face, à hauteur d'yeux, tourné vers le héros. Sous Z-Image, un quadrupède sort de trois quarts profil sans une phrase d'orientation en tête (le Rat) ; celle de l'Araignée, « at the viewer's eye level », évite la vue plongeante.
- **Geste :** **tapi, prêt à bondir** : l'avant-train bas, la tête basse et tendue vers le spectateur, les babines retroussées sur les crocs, le poil hérissé sur l'échine. Le propriétaire a retenu deux fois le geste le plus retenu d'une planche (le Rat alpha, le Zombie) : la menace plutôt que le saut.
- **Taille :** proposé **`H4 × L5`, une boîte de 210 × 240 pixels** : un cran au-dessus du Rat alpha (180), sous le Zombie (270) ; de face, la tête basse, un loup est à peu près aussi large que haut. À juger dans l'arc (étape 7).
- **Le premier tour :** l'étalonnage, en génération libre sous Z-Image et elusarca, le loup seul, de face, debout, sans le geste ; le geste vient au tour suivant.

**Résumé validé (01/12/2026), tel que proposé :** un quadrupède, sans guide au départ ; un grand loup sauvage, efflanqué et long sur pattes, poitrail profond, ventre creux, museau long et étroit, oreilles dressées, poil plus long et hirsute sur la nuque et les épaules ; ni chien, ni loup-garou, ni bête massive ; de face, à hauteur d'yeux ; tapi, prêt à bondir, l'avant-train bas, la tête basse tendue vers le spectateur, babines retroussées sur les crocs, poil hérissé sur l'échine ; dans une boîte `H4 × L5` (210 × 240) ; un premier tour d'étalonnage sans le geste.

## 3. Équipement

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Arme, bouclier :** aucun : c'est une bête. **Ce qui en tient lieu :** les crocs, longs et blancs, découverts par les babines retroussées ; les griffes des pattes avant, sombres.
- **Accessoires :** **explicitement aucun** : ni collier, ni harnais, ni chaîne, ni armure. « collar, harness, chain, armor, saddle » va aux exclusions.
- **État, facture :** un loup sauvage en pleine force : le pelage dru et hirsute, ébouriffé sur la nuque, sans plaie ni sang ; un cran de détail au-dessus du tier 1, dans la texture du poil. Pas de cicatrices : le Rat alpha a montré qu'elles ne sortent pas sous Z-Image.

**Résumé validé (01/12/2026), tel que proposé :** ni arme ni bouclier ; les crocs longs et blancs, babines retroussées, et les griffes avant sombres en tiennent lieu ; aucun accessoire (« collar, harness, chain, armor, saddle » aux exclusions) ; un loup sauvage en pleine force, le pelage dru et hirsute, ébouriffé sur la nuque, sans plaie ni sang, ni cicatrices.

## 4. Tenue, couleurs, style

Proposé par l'agent le 01/12/2026, en attente du propriétaire :

- **Tenue :** aucune : le pelage en tient lieu.
- **Couleurs du corps** (la phrase de palette, qui ne colore que le corps) : un pelage noir charbon, aux reflets gris-bleu froids sur le bord des mèches, l'échine et les épaules ; le museau et le poitrail d'un gris très sombre ; la truffe et les gencives noires, la langue rouge sombre. **Les reflets gris-bleu sont là pour le donjon :** le Rat alpha, noir, ne s'y tenait que par eux.
- **Les yeux :** ambre, d'un jaune-orangé naturel, le seul accent chaud. Ni rouges, ni lumineux comme ceux d'un démon : il reste naturel.
- **Le fond du générateur :** gris pâle, comme le Rat alpha, noir lui aussi : le masque l'a retiré proprement.
- **Ce qu'il ne doit surtout pas être :** un chien (ni berger, ni husky), mignon ni de dessin animé ; un loup-garou, un démon ou un spectre (ni yeux rouges brillants, ni flammes, ni fumée, ni corps translucide) ; ni décharné jusqu'à l'os, ni à deux têtes. Aux exclusions : « dog, husky, puppy, cute, cartoon, chibi, werewolf, demon, glowing red eyes, fire, smoke, ghost, translucent, skeleton, two heads ».

**Résumé validé (01/12/2026), tel que proposé :** pas de tenue ; un pelage noir charbon aux reflets gris-bleu froids au bord des mèches, sur l'échine et les épaules ; museau et poitrail gris très sombre, truffe et gencives noires, langue rouge sombre ; yeux ambre, seul accent chaud, ni rouges ni lumineux ; généré sur gris pâle ; ni chien, ni mignon, ni loup-garou, démon ou spectre, ni décharné, ni à deux têtes.

## Le prompt en cours

Proposé par l'agent le 01/12/2026, **validé avec le brief complet par le propriétaire le 01/12/2026**. **Tour 1, l'étalonnage** : le loup seul, de face, debout, sans le geste (workflow, étape 1) ; « tapi, prêt à bondir » vient au tour 2. La carrure est écrite dans le sujet, en mots d'animal (le Rat alpha : « muscular » donne une anatomie humaine) ; l'orientation reprend la tournure de l'Araignée, à hauteur d'yeux. Le vocabulaire est celui du tier 2 ; sous Z-Image, la pondération est retirée et le négatif ne joue pas : les exclusions restent écrites pour mémoire.

- **Prompt :** dark fantasy pixel art of a grim, menacing large wild black wolf, a tall lean rangy wolf with long legs, a deep chest, a tucked belly, a long narrow muzzle, upright pointed ears and longer shaggy fur on its neck and shoulders, seen from the front at the viewer's eye level, the wolf stands on all four legs facing the viewer, its head and face pointing directly at the viewer, clean readable silhouette, moderate detail, simple shapes, simple shading, a wild wolf in its prime with thick coarse shaggy fur ruffled on its neck, amber eyes, dark claws on its front paws, full body, isolated on a solid flat uniform pale grey background, no texture, muted cold colors, charcoal black fur with cold blue-grey highlights along the edges of the fur on its back and shoulders, very dark grey muzzle and chest, black nose, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoonish, highly detailed, intricate, dog, husky, puppy, cartoon, werewolf, demon, glowing red eyes, fire, smoke, ghost, translucent, skeleton, two heads, collar, harness, chain, armor, saddle
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, 6 graines neuves, depuis `art_src/tools/` :
  `python comfy_gen.py loup_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`
- **Guide :** aucun. S'il le faut, un guide en contours seuls (workflow, étape 2), après accord.
- **Taille à la grille :** `--taille-h 4 --taille-l 5` (210 × 240).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (01/12) | 6 graines neuves : 428214, 355234, 768009, 148434, 914190, 551463 | L'étalonnage : le loup seul, debout, de face, à hauteur d'yeux, en génération libre, Z-Image et elusarca à 0.8, le prompt du brief | **355234**, retenue par le propriétaire ; **puis gardée telle quelle, sans geste**, après le tour 2 (le propriétaire, 01/12/2026) : copiée en `loup_figure_brute.png` et `loup_figure.png` | Six loups noirs de face, à hauteur d'yeux, debout sur quatre pattes, les yeux ambre ; aucun chien, aucun loup-garou, aucun membre en trop. La phrase d'orientation de l'Araignée tient sur les six. Ils se ressemblent beaucoup : changer de graine explore peu, comme Z-Image le fait d'ordinaire. Tous sont plus hauts que larges, longs sur pattes : debout, ils tiendraient dans `H4` à une largeur d'environ 110 ; le geste tapi les abaissera. Les reflets gris-bleu se voient sur 428214 (sarcelle) et 355234 ; 148434 et 914190 tirent au gris ; 768009 a le rendu le plus net, une truffe à reflet blanc ; 355234 le poil le plus hirsute et l'air le plus menaçant. Fond gris uni, en dégradé sur 768009 ; une ombre peinte sous 551463 |
| 2 (01/12) | 3 variantes sur 355234 (`--seed 355234 --nom loup_t2_b1`…), planche `.work/comfy/loup_t2_planche_s355234.png` faite à part | Le geste seul, à trois intensités, à la place de « the wolf stands on all four legs facing the viewer, its head and face pointing directly at the viewer » : b1 « crouches low on its front legs facing the viewer, ready to spring at the viewer, its head lowered and thrust toward the viewer, its lips curled back over its long white fangs, the fur bristling along its spine », b2 « stands facing the viewer with its head lowered toward the viewer, its lips curled back in a snarl over its long white fangs, the fur bristling along its spine », b3 « stands on all four legs facing the viewer, its head slightly lowered, growling with its long white fangs bared » | — : le propriétaire garde le tour 1 | La graine tient sa composition haute et debout : aucune variante n'est tapie. b1 : **deux têtes**, une seconde tête de loup sous la première, entre les pattes avant — inutilisable ; « crouches low » a mis un second loup devant le premier plutôt que d'abaisser le corps. b2 : debout, la tête un peu baissée, la gueule entrouverte sur les crocs, le poil hérissé sur le crâne. b3 : debout, la gueule ouverte sur les crocs et la langue, les sourcils froncés : le grondement le plus lisible. Fond gris uni, pas d'ombre peinte |

## Après la génération

- **Le geste abandonné** (le propriétaire, 01/12/2026) : la graine 355234 garde sa composition debout ; « crouches low » y a ajouté une seconde tête. Le propriétaire garde l'image du tour 1, sans geste : le bloc 2 (« tapi, prêt à bondir ») ne vaut plus pour cette figure.
- **L'anatomie (étape 4), le 01/12/2026 :** quatre pattes (les deux avant au centre, les deux arrière sur les côtés), une queue pendante entre les pattes arrière, deux oreilles, deux yeux, une tête. Pas d'ombre peinte. Rien à corriger sur la figure.
- **Le masque (étape 5), le 01/12/2026 :** `python comfy_masque.py ../sprites/loup/tier_2/loup_figure.png ../sprites/loup/tier_2/loup_masque.png`. BiRefNet a gardé un filet du fond gris dans la fente entre une patte avant et une patte arrière. **Corrigé sur le masque, par le code :** dans le rectangle x 490 à 534, y 1055 à 1169, les pixels dont la plus faible composante dépasse 110 (le gris du fond, jamais le pelage) sont passés à 0, soit 491 pixels ; le masque de BiRefNet d'origine reste dans `.work/loup_masque_birefnet.png`. La figure n'est pas touchée.
- **La grille fine (étape 6), le 01/12/2026 :** `python creature_grille.py ../sprites/loup/tier_2/loup_figure.png ../sprites/loup/tier_2/loup_masque.png ../sprites/loup/tier_2/loup.aseprite --taille-h 4 --taille-l 5`, `--couleurs` et `--pieds` par défaut. Le sprite fait 91 × 226, la créature 83 × 210, 24 couleurs, 35 pixels en trait d'un pixel ; la hauteur a décidé, le loup debout étant deux fois et demie plus haut que large. Pour comparer : `.work/loup_h5.aseprite`, à `--taille-h 5` (95 × 240).
- **Le contrôle dans l'arc (étape 7), le 01/12/2026 :** `python creature_arc.py .work/loup_arc_h4 0=../sprites/gobelin/tier_1/gobelin.aseprite 1=../sprites/zombie/tier_2/zombie.aseprite 2=../sprites/loup/tier_2/loup.aseprite 3=../sprites/rat/tier_2/rat_alpha.aseprite 4=../sprites/kobold/tier_1/kobold.aseprite --heros .work/heros_paladin.png`, puis la même à `loup_arc_h5` avec `2=.work/loup_h5.aseprite` ; planche de comparaison `.work/loup_tailles_planche.png` (forêt et donjon, `H4` et `H5`).
- **La taille, le 01/12/2026 :** à `H4`, debout et étroit, le loup paraissait plus frêle que le Rat alpha ; **le propriétaire valide `H5`**. La grille rejouée dans le dossier : `python creature_grille.py ../sprites/loup/tier_2/loup_figure.png ../sprites/loup/tier_2/loup_masque.png ../sprites/loup/tier_2/loup.aseprite --taille-h 5 --taille-l 5` : le sprite fait 103 × 256, la créature 95 × 240, 24 couleurs, 37 pixels en trait d'un pixel.
