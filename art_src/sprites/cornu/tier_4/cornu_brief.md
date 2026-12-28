# Brief — Le Cornu (cornu, tier 4)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** livré ; design, yeux agrandis, teinte et taille validés par le propriétaire le 26/12/2026

**Le style commun des cinq créatures du Vide** (l'encre, le regard en trou blanc, la flaque) est validé : il est écrit dans le [brief de la Ronce](../../ronce/tier_1/ronce_brief.md). Il se génère au prompt seul, sans esquisse de départ.

## 1. Identité

Validé par le propriétaire le 26/12/2026 :

- **L'idée** ([M120](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'ombre du crâne cornu des Enfers, décollée du sol. Une bête qui prend son élan, charge et brûle. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `cornu`, la créature elle-même ; créature nouvelle, sans autre forme.
- **Tier et lieu :** tier 4, dans le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md).
- **Le ton :** la force brute, tête basse.
- **À ne pas confondre avec :** le Démon enchaîné et le Démon déchaîné, rouges, musclés, à cornes dressées ; le Seigneur cornu, boss de la Forêt, au crâne de cerf et à la ramure, dont le nom est proche.
- **Le signe de sa statue :** le crâne nu et ses deux grandes cornes annelées, larges et recourbées.
- **Ce qui dit qu'il brûle :** une crinière de flammes noires aux bords rouges, déchirées comme les bords des ombres, sans lueur. Écartée : une crinière d'épines.

## 2. Corps et pose

Validé par le propriétaire le 26/12/2026, sur trois esquisses posées dans l'arène ([page](../../../../docs/presentations/2026-12-26_creatures_vide/index.html)) :

- **Une bête, pas un homme :** le dos en bosse, deux bras énormes, des pattes de derrière courtes ; un crâne nu à la place de la tête. De face, le regard sur le héros.
- **La pose : sur ses poings,** massif, voûté, les deux poings au sol, la tête basse entre les épaules : il attend. Écartées : l'élan, la tête au ras du sol, un bras armé en arrière ; dressé, debout sur ses pattes.
- **La taille :** `H7`, 300 pixels, environ 290 de large, celle de l'écran des poses, confirmée avec le bloc 3.

## 3. Équipement

Validé par le propriétaire le 26/12/2026 :

- **Ni arme, ni armure, ni chaîne :** les chaînes sont aux Démons. Ce qui en tient lieu :
- **Les cornes,** ses armes : deux, très larges, annelées, parties des côtés du crâne puis recourbées vers le haut, comme celles de la statue. Elles dépassent la largeur de la tête de chaque côté, et leurs pointes sont intactes.
- **Le crâne :** celui de la statue, long, nu, sans peau ni mâchoire ouverte ; les orbites sont deux trous blancs.
- **Les poings :** énormes, fermés, posés au sol sur les phalanges ; pas de longues griffes.
- **La crinière de flammes,** de la nuque au milieu du dos.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026 :

- **La tenue :** aucune ; un corps de bête nu, sans pagne.
- **La matière,** celle du tier 4 : un cuir noir épais, plissé, craquelé comme une croûte de lave refroidie, sans lumière dans les craquelures ; un os usé, fendu, aux sutures visibles ; des cornes striées, aux anneaux profonds.
- **La crinière :** des langues de flammes déchirées, noires au cœur, rouges au bord ; de la matière, et non une lumière.
- **Les couleurs :** un noir à peine rouge dans la masse ; les rouges de l'ombre du crâne, `6d1220` à `c23a37`, sur les seules arêtes éclairées, en haut à gauche ; le crâne et les cornes, un peu plus clairs que le corps, restent rouge sombre et non ivoire. Le blanc du Vide (251, 250, 246) pour les orbites seules, sans lueur. La teinte se reprend par le code (`creature_vide.py teinte cornu`).
- **Le pied :** la flaque déchirée, sous les pattes et les poings.
- **À éviter :** le démon musclé à peau rouge, le gorille, le minotaure à tête de taureau, la lave et les braises luisantes, le jaune et l'orange du feu, le crâne blanc de la statue.

## Le prompt en cours

Validé par le propriétaire le 26/12/2026.

> dark fantasy pixel art of a grim, menacing massive horned beast with a bare animal skull for a head, clean readable silhouette, highly detailed, intricate details, rich shading, seen straight from the front, hunched forward and leaning on its two huge closed fists planted on the ground, its head hanging low between its hunched shoulders, short bent hind legs behind, a long bare dark red horned skull with a closed jaw and two blank flat white eye sockets, two very wide ringed horns growing sideways from the skull then curving up to sharp tips, wider than its head on each side, a mane of tall torn black flames with dark red edges rising from its neck and humped back, thick wrinkled black hide texture, cracked like cooled crust, worn split bone texture, deeply ridged horn texture, its whole body almost pure black, dark crimson red light only along the upper left edges, no other color, full body, isolated on a solid flat uniform pale grey background, no texture, 16-bit, crisp pixels

- **Le fond est gris pâle,** comme pour le Heaume vide : les arêtes rouges s'y détachent mieux que sur l'ocre.
- **Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : bull head, minotaur, gorilla, muscular red demon, loincloth, chains, weapon, armor, lava, embers, orange fire, yellow, glow, halo.
- **La recette :** génération libre, Z-Image et elusarca à 0.8, sur une toile de 1280 × 1280.
- **Tour 1 :** l'étalonnage, six images à graines neuves.

## Le journal des tours

| Tour | Graines | Ce qui change | Verdict | Leçon |
|:---|:---|:---|:---|:---|
| 1 | 230567, 272318, 326625, 460789, 76363, 893186 | Étalonnage, prompt ci-dessus | **272318**, choisie par le propriétaire (460789 était conseillée) | Cornes, crâne et crinière sur les six, sans feu orange ni halo. Partout des pattes griffues à plat au lieu des poings fermés, un crâne ivoire que la teinte passe au rouge, une mâchoire entrouverte. Regard blanc plein : 460789 et 230567 seulement |

## Après la génération

- **L'anatomie :** quatre membres, deux cornes, un crâne ; rien en trop.
- **Le masque :** celui de BiRefNet, sans retouche ; il a laissé l'ombre peinte dehors.
- **Les yeux, validés :** agrandis en deux triangles blancs, sur la figure, avant la teinte ; dans la figure générée, ce sont deux éclats au fond d'orbites noires. `cornu_figure_brute.png` garde l'original.
- **La couleur, validée :** `creature_vide.py teinte cornu … --force 0.36` : le crâne ivoire passe au rouge sombre.
- **La grille :** `creature_grille.py … --taille-h 7 --ombre-flaque --appui 20` : 258 × 300, 24 couleurs, canevas de 289 × 316 ; sans `--appui 20`, les pattes arrière flottent au-dessus de la flaque.
- **Le contrôle dans l'arène du Vide,** places 0 à 4 : écart de clarté de 199, 194, 178, 223 et 213 sur 255. Comparé au Démon déchaîné : posture, crâne et encre les séparent.
- **Les écarts au brief, acceptés :** des pattes griffues à plat au lieu de poings fermés ; une mâchoire entrouverte ; des épines aux avant-bras ; des cornes qui descendent avant de remonter.
