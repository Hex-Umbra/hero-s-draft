# Brief — Le Heaume vide (heaume_vide, tier 3)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** livré ; design, teinte et taille validés par le propriétaire le 26/12/2026

**Le style commun des cinq créatures du Vide** (l'encre, le regard en trou blanc, la flaque) est validé : il est écrit dans le [brief de la Ronce](../../ronce/tier_1/ronce_brief.md). Il se génère au prompt seul, sans esquisse de départ.

## 1. Identité

Validé par le propriétaire le 26/12/2026 :

- **L'idée** ([M120](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'ombre du pilier du Donjon, décollée du sol. Une armure sans personne dedans, qui protège les autres. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `heaume_vide`, la créature elle-même ; créature nouvelle, sans autre forme.
- **Tier et lieu :** tier 3, dans le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md).
- **À ne pas confondre avec :** le Chevalier spectral et le Chevalier déchu, deux autres armures ; et le Paladin, que le joueur voit de dos.
- **Le signe de sa statue :** la frise de losanges et la lanterne du pilier : un grand bouclier percé de losanges blancs, une lanterne blanche dans l'autre main. Écarté : le bouclier seul.

## 2. Corps et pose

Validé par le propriétaire le 26/12/2026, sur trois esquisses posées dans l'arène ([page](../../../../docs/presentations/2026-12-26_creatures_vide/index.html)) :

- **Humanoïde, mais vide,** de face, le regard droit sur le héros : une fente blanche dans la visière.
- **La pose : éclaté,** les pièces de l'armure flottent à leur place sans se toucher, le jour passe entre elles. Écartées : en garde, ramassé derrière son bouclier planté, la lanterne levée ; debout, seul le heaume flotte.
- **La taille :** `H8`, 330 pixels, comme le Chevalier déchu, annoncée avec la pose et non contestée.

## 3. Équipement

Validé par le propriétaire le 26/12/2026 :

- **À sa gauche, le bouclier :** un pavois haut et massif, presque de l'épaule au pied, cerclé de fer ; une frise de trois losanges blancs le perce au milieu, comme le pilier. Un gantelet vide le tient par le bord.
- **À sa droite, la lanterne :** celle du pilier, carrée, à toit de fer, pendue à une courte chaîne au bout d'un gantelet vide. Ses vitres sont blanches, sans halo.
- **Aucune arme :** il protège.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026 :

- **L'armure :** des plaques lourdes et simples, de geôlier plus que de chevalier : un heaume cylindrique fermé, à fente et à trous d'aération ; des épaulières à lames, une cuirasse, une jupe de tassettes, des jambières, des gantelets. Ni panache, ni cape, ni dorure.
- **La matière,** celle du tier 3 : un fer forgé usé, cabossé, aux rivets visibles, aux bords ébréchés.
- **Le vide :** rien entre les pièces, ni fumée, ni lueur, ni chair, ni os ; l'intérieur du col et des gantelets est noir.
- **Les couleurs :** un noir à peine brun dans la masse ; les oranges de l'ombre du pilier, `7d3715` à `d07a36`, sur les seules arêtes éclairées, en haut à gauche. Le blanc du Vide (251, 250, 246) pour la fente, les losanges et la lanterne, sans lueur. La teinte se reprend par le code (`creature_vide.py teinte heaume_vide`).
- **Le pied :** la flaque déchirée, comme les deux autres ; les pieds de l'armure y sont posés.
- **À éviter :** le Chevalier déchu, le Chevalier spectral et leur lueur, le robot, le jouet, la citrouille d'Halloween (de l'orange et une lanterne), les flammes.

## Le prompt en cours

Validé par le propriétaire le 26/12/2026.

> dark fantasy pixel art of a grim, menacing empty suit of armor with nobody inside, its separate armor pieces floating apart in the air in the shape of a standing man, wide empty gaps of plain background between the floating helmet, the breastplate, the shoulder plates, the gauntlets, the tasset skirt and the greaves, clean readable silhouette, highly detailed, rich shading, seen straight from the front, a closed cylindrical great helm with a narrow blank white eye slit and small breathing holes hovering above an empty black collar, on the right a floating empty gauntlet gripping the edge of a tall massive iron-rimmed pavise shield with a row of three white diamond shapes across its middle, on the left a floating empty gauntlet holding a short chain with a square iron lantern with plain white panes, heavy plain jailer's plate armor, worn forged iron texture, dents, visible rivets, chipped edges, its armor almost pure black, dark rust orange light only along the upper left edges, no other color, full body, isolated on a solid flat uniform pale grey background, no texture, 16-bit, crisp pixels

- **Le fond est gris pâle,** et non ocre : une armure aux arêtes orange s'y détache mieux, comme une terre cuite.
- **Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : person, face, skull, bones, plume, cape, gold, sword, weapon, flames, pumpkin, halloween, robot, smoke, glow, halo.
- **La recette :** génération libre, Z-Image et elusarca à 0.8, sur une toile de 1280 × 1280.
- **Tour 1 :** l'étalonnage, six images à graines neuves.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 321574, 36617, 396503, 46191, 755487, 870763 | Étalonnage, prompt ci-dessus | **755487**, choisie par le propriétaire, éclatée par la découpe | Aucune n'a les pièces séparées, malgré « floating apart » et « wide empty gaps ». Trois losanges nets : 755487 et 321574 ; regard blanc : 396503, 755487 et 870763. Essai montré : la 755487 découpée en neuf pièces écartées |

## Après la génération

- **L'anatomie :** un heaume, deux épaulières, deux avant-bras, deux jambes ; rien en trop.
- **La découpe,** accordée par le propriétaire : `creature_heaume_vide_decoupe.py` sépare la figure brute en neuf pièces et les écarte, efface la maille entre elles, creuse le col de noir, met au blanc le haut beige des vitres et retire les mouchetures blanches du fer. Il part de la figure brute et de son masque BiRefNet (`comfy_masque.py`), qui n'est pas gardé.
- **La couleur, validée :** `creature_vide.py teinte heaume_vide … --force 0.42`, sur la figure éclatée ; la figure générée est grise. `heaume_vide_figure_brute.png` garde l'original.
- **La grille :** `creature_grille.py … --taille-h 8 --ombre-flaque` : 199 × 330, 24 couleurs, canevas de 207 × 346.
- **Le contrôle dans l'arène du Vide,** places 0 à 4 : écart de clarté de 192, 146, 179, 204 et 206 sur 255 ; le plus faible devant l'ombre bleue de l'abbaye. Comparé au Chevalier déchu : les vides et la couleur les séparent.
- **Les écarts au brief, acceptés :** un bassinet pointu plutôt qu'un heaume cylindrique ; un écu en pointe plutôt qu'un pavois ; un pan d'étoffe déchirée entre les jambes.
