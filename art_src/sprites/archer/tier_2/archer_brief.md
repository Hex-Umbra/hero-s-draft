# Brief — Archer (archer, tier 2)

**État :** **En jeu depuis la vague 3 des biomes (`0.7.3`).** le 21/12/2026, le propriétaire fait de l'Arbalétrier **un archer**, renommé Archer, famille `archer` : Z-Image ne comprend pas l'arbalète (six tours en deux briefs, puis une esquisse repeinte). Les deux versions à l'arbalète sont aux archives ([en travers](../../../archives/sprites/arbaletrier/tier_2/2026-12-21_arbalete_en_travers/arbaletrier_brief.md), [esquissée](../../../archives/sprites/arbaletrier/tier_2/2026-12-21_arbalete_esquissee/arbaletrier_brief.md)). Le garde, sa tenue et ses couleurs restent ; l'archer est la graine 495463 du premier tour ; **design et taille validés le 21/12/2026,** 160 × 270.

## 1. Identité

- **L'idée**, décidée le 21/12 ([M53](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : il pose une marque sur le héros, puis tire. Deux Archers peuvent se trouver ensemble à l'élite. Né Arbalétrier dans la décision M53.
- **Un garde de la prison, humain et vivant** (21/12) : la garnison du Geôlier, qui surveille les Forçats. Écartés : un gobelinoïde de la bande du Pillard, trop près du Gobelin et de l'Orc ; le squelette d'une sentinelle, plutôt du Cimetière.
- **Famille :** `archer` (21/12, renommée depuis `arbaletrier`), sa propre famille, aucune autre forme.
- **Tier et lieu :** tier 2, au Donjon seul.
- **Les humanoïdes armés déjà là, dont il se distingue :** le Voleur des cryptes (tout en noir, un sabre), le Chevalier déchu (armure noire, espadon planté), l'Orc (vert, deux haches), le Kobold (rouge, une lance), le Forçat (torse nu, crâne rasé, pantalon gris-bleu, [à dessiner en parallèle](../../../../docs/chantiers/chantier_biomes/vague_3_donjon.md)).

## 2. Corps et pose

- **Humanoïde :** oui ; génération libre d'abord, le guide seulement si la pose ne sort pas.
- **De face,** un homme solide aux épaules larges, d'âge mûr, le visage dur, les jambes écartées et bien plantées : l'envers du Voleur, mince et prêt à bondir.
- **La prise : flèche encochée** (21/12, en archer) : l'arc tenu devant lui de la main gauche, une flèche encochée, pointée vers le sol en diagonale, la corde à peine tirée de la main droite. Choisie sur trois croquis ; écartées : l'arc droit à la main, le long du corps ; l'arc passé à l'épaule. Les prises de l'arbalète sont aux archives.
- **La taille :** `H6` (270), celle du Voleur et du Forçat ; la hauteur décide, dans une boîte `H6 × L6`. Deux tiennent côte à côte à l'élite.

## 3. Équipement

Validé en entier le 21/12 :

- **L'arc :** un arc droit de bois sombre, simple, usé, la corde claire ; une flèche encochée, aux plumes rouge sombre.
- **Le carquois :** court, à la hanche, quelques flèches aux plumes rouge sombre, qui annoncent la marque.
- **Le casque :** un chapel de fer, rond, à large bord ; le visage visible dessous. Ni capuche (le Voleur), ni heaume fermé (le Chevalier déchu).
- **L'insigne :** un trou de serrure en métal sur la poitrine, le signe de la prison, celui de la marque au fer du Forçat. Posé par le code s'il ne sort pas net.
- **Rien d'autre :** ni bouclier, ni épée, ni trousseau de clés, laissé au Geôlier.
- **L'état :** entretenu mais usé, rayé, sans ornement.

## 4. Tenue, couleurs, style

- **La tenue :** un gambison, la veste matelassée des gardes, aux coutures droites, jusqu'à mi-cuisse, sale et rapiécé ; une ceinture de cuir, des chausses gris-brun, des bottes de cuir usées. Pas de plaques, pour rester loin du Chevalier.
- **La couleur : moutarde terni** (21/12), une livrée de garnison que personne d'autre ne porte au Donjon, choisie sur trois teintes posées dans l'arène. Écartés : lin écru, trop près du Golem d'argile ; lie-de-vin, trop près du Kobold, et où les plumes du carquois se perdent.
- **À éviter :** le fantassin d'armée propre et brillant, le chasseur ou l'elfe des bois, la capuche.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing human prison guard archer, a sturdy broad-shouldered middle-aged man with a hard weathered face, standing with his legs planted wide apart, facing the viewer, front view, holding a plain dark wooden longbow in front of him in his left hand, an arrow with dark red feathers nocked on the string and pointing down diagonally toward the ground at his feet, his right hand holding the nocked arrow on the slightly drawn bowstring, ready to shoot, wearing a round iron kettle hat with a wide flat brim, his face visible under the brim, a worn dull mustard yellow quilted gambeson with straight vertical stitching down to mid-thigh, patched and dirty, a small iron shield badge with a black keyhole on his chest, a brown leather belt, a short quiver at his hip holding a few arrows with dark red feathers, grey sleeves, grey-brown trousers, worn brown leather boots, clean readable silhouette, moderate detail, simple shapes, simple shading, full body, nothing else in the image, isolated on a solid flat uniform medium grey background, no texture, muted colors, 16-bit, crisp pixels
- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `python comfy_gen.py archer "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --nom archer_t1`
- **Le vocabulaire du tier 2,** celui de Z-Image. **Le fond est gris moyen,** pas ocre : le moutarde s'y confondrait.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines : 399431, 538129, 628382, 766078, 829560, 981630 | Le prompt du deuxième brief, en génération libre : l'arbalète plantée, en T renversé | — | **L'arme plantée sort sur quatre images sur six,** les deux mains posées sur le bout du fût (399431, 766078, 829560, 981630) ; 538129 tient une seconde arbalète en travers, 628382 a l'arc à la ceinture et les mains le long du corps. La vraie arbalète, arc d'acier et étrier, sur 399431 seule ; ailleurs un arc de bois ou un arc fin. Le moutarde terni sur cinq ; 399431 tire au kaki. L'insigne ne sort net sur aucune |

## Après la génération

- **L'anatomie :** deux bras, deux mains ; la droite pince la flèche contre la corde, la gauche serre l'arc ; un seul arc, une flèche encochée. Aucune correction.
- **Le masque :** `python comfy_masque.py ../sprites/archer/tier_2/archer_figure.png ../sprites/archer/tier_2/archer_masque.png`, net, l'ombre peinte laissée dehors.
- **La grille fine :** `python creature_grille.py ../sprites/archer/tier_2/archer_figure.png ../sprites/archer/tier_2/archer_masque.png ../sprites/archer/tier_2/archer.aseprite --taille-h 6 --taille-l 6` : 168 × 286, la créature 160 × 270, en 24 couleurs. La hauteur compte la branche haute de l'arc, au-dessus du chapel.
- **Le contrôle dans l'arc, le 21/12 :** l'arène du Donjon, deux archers ensemble, puis un seul entre le Voleur et le Chevalier déchu, avec l'Orc, le Coffre mimique et le Paladin.
