# Brief — Main rampante (main_rampante, tier 1)

**État :** **design retenu par le propriétaire le 19/12/2026**, version B sur quatre, à `H2` (130 × 150)

## 1. Identité

- **L'idée**, décidée le 19/12 ([M38](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : une main coupée, pâle, qui avance sur ses doigts au ras du sol.
- **Famille :** `main_rampante`, la créature elle-même ; aucune autre forme. Le nom du dossier est de l'agent.
- **Tier et lieu :** tier 1, au Cimetière.
- **En combat :** affaiblir : un coup, puis la Faiblesse (M38). Pour mémoire, ce brief ne décrit que le sprite.

## 2. Corps et pose

Une main sans corps, posée sur le bout de ses cinq doigts comme une araignée, vue de face et d'un peu au-dessus ; les doigts avancent vers le joueur, le poignet coupé se dresse derrière.

## 3. Équipement

Aucun.

## 4. Tenue, couleurs, style

Une peau blanche, cendrée et exsangue, aux ombres gris-violet ; des jointures gonflées, des tendons sur le dos de la main ; des griffes sombres et sales. Au poignet, une chair rouge sombre et deux os cassés : le seul accent.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing severed human hand crawling on its fingertips, a pale dead hand cut off at the wrist and standing on its five spread fingers like a spider, the stump of the wrist raised behind it with dark red flesh and two broken bones sticking out, simple readable silhouette, low detail, sharp angular shapes, simple shading, dark outline, seen from the front and slightly above, the fingers reaching toward the viewer, long bony fingers with swollen knuckles and pointed dirty dark claws, loose wrinkled dead skin, tendons and veins on the back of the hand, full body, nothing else in the image, isolated on a solid flat uniform grey background, no texture, muted colors, bloodless ashen white skin with cold grey-violet shadows, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, textured background, vignette, gradient background, stains, highly detailed, intricate, chibi, multiple figures, body, pedestal. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est une esquisse dessinée par le code, qui donne la pose. Elle n'est pas gardée : `creature_code.py` la réécrit à l'identique. Depuis `art_src/tools/` :
  `python creature_code.py main .work/main_base.png --esquisse`
- **Recette :** Z-Image Turbo et elusarca à 0.8, en repeinte de l'esquisse, débruitage 0.6, graine 95617 :
  `python comfy_gen.py .work/main "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.6 --seed 95617 --exclure "<exclusions>" --nom main_rampante`

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| Par le code (19/12) | une | Le sprite dessiné entièrement par `creature_code.py` | — | Essai demandé par le propriétaire. Il préfère ensuite une repeinte par ComfyUI, pour garder le style artistique du jeu ; le dessin sert d'esquisse |
| 1 (19/12) | quatre : A et B au débruitage 0.6, C et D à 0.75, graines 418203 et 95617 à chaque fois | La repeinte de l'esquisse | **B** : 95617 à 0.6, retenue par le propriétaire | A est proche. C et D, plus librement repeintes, ont des sortes de branches au poignet à la place des deux os. |

Les quatre versions, l'esquisse et les combats sont sur [la page des trois créatures](../../../../docs/presentations/2026-12-19_sprites_cimetiere_code/index.html).

## Après la génération

- **L'anatomie :** Cinq doigts, pouce compris ; rien à corriger. Rien de détaché à retirer. `main_rampante_figure.png` est donc la copie de `main_rampante_figure_brute.png`.
- **Le masque :** `python comfy_masque.py ../sprites/main_rampante/tier_1/main_rampante_figure.png ../sprites/main_rampante/tier_1/main_rampante_masque.png`, sans retouche avant lui.
- **La grille fine :** `python creature_grille.py ../sprites/main_rampante/tier_1/main_rampante_figure.png ../sprites/main_rampante/tier_1/main_rampante_masque.png .work/main_rampante.aseprite --taille-h 2`, 24 couleurs, 130 × 150. La taille est un choix de l'agent, montré dans l'arc avec la figure.
- **L'ombre, refaite après la grille,** sous toute l'empreinte de la créature, plus large que celle que l'outil pose seul. Canevas de 140 × 167, la créature posée en (5, 5) ; l'ombre est l'ellipse pleine de (12, 138) à (128, 154), couleur (26, 20, 30), sur son propre calque.
- **Le contrôle dans l'arc, le 19/12 :** sur l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md) avec le Corbeau et le Zombie, et sur la Forêt avec le Slime, le Paladin au premier plan.
