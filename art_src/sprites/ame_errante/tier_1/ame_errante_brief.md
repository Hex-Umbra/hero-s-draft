# Brief — Âme errante (ame_errante, tier 1)

**État :** **design retenu par le propriétaire le 19/12/2026**, version C sur quatre, à `H2` (103 × 150)

## 1. Identité

- **L'idée**, décidée le 19/12 ([M38](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un petit spectre blême qui flotte.
- **Famille :** `ame_errante`, la créature elle-même ; aucune autre forme. Le nom du dossier est de l'agent.
- **Tier et lieu :** tier 1, au Cimetière.
- **En combat :** passer l'Armure : un coup perçant, `pierce` (M38). Pour mémoire, ce brief ne décrit que le sprite.

## 2. Corps et pose

De trois quarts face, flottant au-dessus du sol ; la bouche grande ouverte, deux mains griffues tendues vers le joueur ; pas de jambes, le corps s'effile en lambeaux et en une queue de drap recourbée.

## 3. Équipement

Aucun.

## 4. Tenue, couleurs, style

Un linceul usé blanc bleuté, aux ombres bleu-vert froides, opaque : une créature n'est jamais transparente. **La capuche reste ronde et lâche, jamais pointue** : une cagoule blanche pointue évoque autre chose. Un point cyan pâle au fond de chaque orbite.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing small wandering ghost, a wan floating spirit wrapped in a tattered burial shroud, simple readable silhouette, low detail, sharp angular shapes, simple shading, dark outline, three-quarter front view, facing the viewer, a gaunt dead face inside a loose rounded hood, hollow black eye sockets with a tiny pale cyan point in each, the mouth wide open in a long scream, two thin bony clawed hands reaching forward from ragged sleeves, no legs, its body tapering down into torn strips of cloth and one thin curled tail of cloth, solid opaque worn cloth with heavy folds and frayed edges, full body, nothing else in the image, isolated on a solid flat uniform grey background, no texture, muted colors, pale blue-white shroud with cold teal shadows, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, textured background, vignette, gradient background, stains, highly detailed, intricate, chibi, multiple figures, body, pedestal. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est une esquisse dessinée par le code, qui donne la pose. Elle n'est pas gardée : `creature_code.py` la réécrit à l'identique. Depuis `art_src/tools/` :
  `python creature_code.py ame .work/ame_base.png --esquisse`
- **Recette :** Z-Image Turbo et elusarca à 0.8, en repeinte de l'esquisse, débruitage 0.75, graine 418203 :
  `python comfy_gen.py .work/ame "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.75 --seed 418203 --exclure "<exclusions>" --nom ame_errante`

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| Par le code (19/12) | une | Le sprite dessiné entièrement par `creature_code.py` | — | Essai demandé par le propriétaire. Il préfère ensuite une repeinte par ComfyUI, pour garder le style artistique du jeu ; le dessin sert d'esquisse |
| 1 (19/12) | quatre : A et B au débruitage 0.6, C et D à 0.75, graines 418203 et 95617 à chaque fois | La repeinte de l'esquisse | **C** : 418203 à 0.75, retenue par le propriétaire | A et B, plus légèrement repeintes, ont un drap plus lisse et un visage moins net. La queue de D est trouée. |

Les quatre versions, l'esquisse et les combats sont sur [la page des trois créatures](../../../../docs/presentations/2026-12-19_sprites_cimetiere_code/index.html).

## Après la génération

- **L'anatomie :** Deux mains, une tête, une queue ; rien à corriger sur la figure. À la grille, un morceau détaché de 5 pixels, au bout de la queue, est retiré (`nettoyer()` de `creature_code.py`). `ame_errante_figure.png` est donc la copie de `ame_errante_figure_brute.png`.
- **Le masque :** `python comfy_masque.py ../sprites/ame_errante/tier_1/ame_errante_figure.png ../sprites/ame_errante/tier_1/ame_errante_masque.png`, sans retouche avant lui.
- **La grille fine :** `python creature_grille.py ../sprites/ame_errante/tier_1/ame_errante_figure.png ../sprites/ame_errante/tier_1/ame_errante_masque.png .work/ame_errante.aseprite --taille-h 2 --sans-ombre`, 24 couleurs, 103 × 150. La taille est un choix de l'agent, montré dans l'arc avec la figure.
- **L'ombre, refaite après la grille,** détachée, vingt pixels plus bas : la créature flotte au-dessus. Canevas de 114 × 187, la créature posée en (5, 5) ; l'ombre est l'ellipse pleine de (31, 170) à (83, 180), couleur (19, 26, 37), sur son propre calque.
- **Le contrôle dans l'arc, le 19/12 :** sur l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md) avec le Corbeau et le Zombie, et sur la Forêt avec le Slime, le Paladin au premier plan.
