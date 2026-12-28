# Brief — La Ronce (ronce, tier 1)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** sprite livré, design, teinte et taille validés par le propriétaire le 26/12/2026 ; sans calques séparés (étape 8 en option)

## Le style commun des cinq créatures du Vide

Choisi par le propriétaire le 26/12/2026 sur la [planche](../../../../docs/presentations/2026-12-26_creatures_vide/index.html), dessinée par [`creature_vide.py`](../../../tools/creature_vide.py). Les briefs des quatre autres renvoient ici.

- **La matière, « encre » :** un corps presque noir, où la couleur du lieu ne vit que sur les arêtes éclairées. Écartées : la pleine couleur, l'aplat.
- **Le regard** est un trou blanc, et **le pied** colle encore au sol dans une flaque déchirée : validés au bloc 4. **Chacune porte un signe de sa statue** : celui de la Ronce est validé au bloc 1, les autres se confirment à leur brief.
- **Les couleurs :** les rampes de [`decor_vide.py`](../../../tools/decor_vide.py), une par lieu.

## 1. Identité

Validé par le propriétaire le 26/12/2026 :

- **L'idée** ([M120](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'ombre des pins de la Forêt, décollée du sol. Petits coups répétés, et elle blesse qui la frappe. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `ronce`, la créature elle-même ; créature nouvelle, sans autre forme.
- **Tier et lieu :** tier 1, dans le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md).
- **À ne pas confondre avec :** l'Araignée venimeuse (des pattes en étoile), le Tentacule (un bras à ventouses).
- **Le signe de sa statue :** sa tête est la cime d'un pin, une pointe et des étages dentelés, comme l'ombre au sol. Écarté : un bourgeon d'épines.

## 2. Corps et pose

Validé par le propriétaire le 26/12/2026, sur trois esquisses posées dans l'arène ([page](../../../../docs/presentations/2026-12-26_creatures_vide/index.html)) :

- **Non humanoïde**, de face, le regard droit sur le héros. Les yeux sont dans l'ombre de l'étage du bas du pin.
- **Le corps : planté.** Un tronc de tiges torsadées sort de la flaque ; quatre fouets d'épines lui servent de bras. Écartés : sur cinq pattes de tige, qui rappelle l'Araignée venimeuse ; tapi, la tête au ras du sol.
- **La taille : `H4`**, 210 pixels (211 de large), annoncée avec le corps et non contestée. Montrées aussi : 180 et 240.

## 3. Équipement

Validé par le propriétaire le 26/12/2026 :

- **Ni arme, ni bouclier, ni accessoire :** ses quatre fouets sont ses armes, deux levés derrière, deux enroulés devant.
- **Les épines :** grosses et espacées, sur les fouets et sur le tronc ; elles disent qu'on se blesse à la frapper, et tiennent à la taille du jeu. Écartées : fines et nombreuses.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026 ; le regard et le pied valent pour les cinq créatures :

- **Aucune tenue.** Le tronc et les fouets sont de tiges lisses, le pin de palmes en grandes pointes nettes.
- **Les couleurs :** un noir à peine vert dans la masse ; les verts de l'ombre des pins, `17433b` à `3b865f`, sur les seules arêtes éclairées, en haut à gauche. Aucune autre couleur : ni brun, ni fleur, ni baie.
- **Le regard :** deux fentes blanches (251, 250, 246), sans pupille ni lueur, le blanc du Vide vu au travers.
- **Le pied :** une flaque déchirée, presque noire, d'où montent quelques filaments. Elle remplace l'ombre ordinaire, sur le calque Ombre.
- **À éviter :** l'arbre hanté d'Halloween, le sapin de Noël, le bonhomme-arbre à bouche ou à nez, le mignon, la fumée, un halo.

## Le prompt en cours

Validé par le propriétaire le 26/12/2026.

> dark fantasy pixel art of a grim, menacing living shadow creature made of twisted thorny bramble stems, its head the pointed top of a pine tree with four tiers of sharp jagged boughs, two slanted blank white eyes in the dark under the lowest tier, clean readable silhouette, low detail, sharp angular shapes, simple shading, seen straight from the front, rooted upright on a trunk of braided thorny stems, four long thorny whips for arms, two raised high behind it and two curling in front, large widely spaced thorns, its whole body almost pure black, dark pine green light only along the upper left edges, no other color, full body, isolated on a solid flat uniform pale ochre background, no texture, 16-bit, crisp pixels

- **Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : halloween, cute, christmas, mouth, nose, leaves, flowers, smoke, glow, halo.
- **La recette :** Z-Image et elusarca à 0.8, sur une toile carrée de 1280 × 1280, comme le Fondeur : elle est aussi large que haute.
- **Le départ : le prompt seul,** en génération libre, comme le veut le workflow. Le propriétaire a écarté l'esquisse du code comme image de départ après le tour 1, le 26/12/2026 ; les quatre autres créatures suivent la même règle. Les blocs validés restent la cible.
- **La flaque** se pose par le code, après la grille, sur le calque Ombre.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 1201, 1202, 1203, à 0.5 puis à 0.6 | L'esquisse repeinte, prompt ci-dessus | aucune : tour écarté par le propriétaire, qui ne veut pas de l'esquisse comme départ | Les six gardent la silhouette, les quatre fouets et le regard. 1203 à 0.6 : les fouets naissent du tronc. 1202 : tronc en points, et un gribouillis à 0.6 |
| 2 | 106662, 191190, 56781, 656985, 856433, 941326 | Génération libre, même prompt, sans esquisse | **856433**, choisie par le propriétaire | Les six ont le pin, le regard blanc et le tronc tressé. Fouets : quatre partout, sauf 106662 qui n'en a que deux. Épines plus fines et plus serrées que le bloc 3, les plus fortes sur 856433. 56781 : fouets bruns. Toutes ont une ombre peinte au sol, à effacer |

## Après la génération

- **L'anatomie :** quatre fouets, tous attachés, deux yeux ; rien à corriger.
- **La couleur, validée :** la figure générée est presque grise. `creature_vide.py teinte ronce` la ramène aux verts du bloc 4, par sa clarté ; le dessin ne change pas, et `ronce_figure_brute.png` garde l'original.
- **Le masque :** BiRefNet, puis l'ombre peinte au sol et des restes de fond beige retirés.
- **La grille :** `creature_grille.py … --taille-h 4 --ombre-flaque` : 194 × 210, 24 couleurs, canevas de 202 × 226. La flaque est opaque, de la couleur la plus sombre, sur le calque Ombre.
- **Le contrôle dans l'arène du Vide,** places 0 à 4 : écart de clarté de 221, 151, 189, 220 et 222 sur 255 ; le plus faible devant l'ombre bleue de l'abbaye.
- **Les écarts au brief, connus du propriétaire quand il a choisi l'image :** des épines plus fines et plus serrées que le bloc 3 ; un pin qui fait presque tout le corps, les yeux à mi-hauteur.
