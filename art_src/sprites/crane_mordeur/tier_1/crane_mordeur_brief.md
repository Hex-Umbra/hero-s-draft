# Brief — Crâne mordeur (crane_mordeur, tier 1)

**État :** **design retenu par le propriétaire le 19/12/2026**, version C sur quatre, à `H1` (82 × 120)

## 1. Identité

- **L'idée**, décidée le 19/12 ([M38](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un crâne qui claque des dents.
- **Famille :** `crane_mordeur`, la créature elle-même ; aucune autre forme. Le nom du dossier est de l'agent.
- **Tier et lieu :** tier 1, au Cimetière.
- **En combat :** frapper deux fois par tour, de peu : un coup double, `hits` (M38). Pour mémoire, ce brief ne décrit que le sprite.

## 2. Corps et pose

De trois quarts face, sans corps, posé sur sa mâchoire inférieure, la gueule grande ouverte.

## 3. Équipement

Aucun.

## 4. Tenue, couleurs, style

Un ivoire vieilli aux ombres brunes, des fissures sur le dôme, des crocs ; une braise orange au fond de chaque orbite, le seul accent.

## Le prompt en cours

- **Prompt :** dark fantasy pixel art of a grim, menacing human skull without a body, a biting skull standing on its own lower jaw with its jaws wide open, simple readable silhouette, low detail, sharp angular shapes, simple shading, dark outline, three-quarter front view, facing the viewer, long worn yellowed teeth with one missing tooth, sharp canines, deep black eye sockets with a small orange ember in each, heavy brow, cracks across the dome, chipped old bone, full body, nothing else in the image, isolated on a solid flat uniform grey background, no texture, muted colors, aged ivory bone with warm brown shadows, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, textured background, vignette, gradient background, stains, highly detailed, intricate, chibi, multiple figures, body, pedestal. Z-Image les ignore : elles restent pour mémoire.
- **L'image de départ** est une esquisse dessinée par le code, qui donne la pose. Elle n'est pas gardée : `creature_code.py` la réécrit à l'identique. Depuis `art_src/tools/` :
  `python creature_code.py crane .work/crane_base.png --esquisse`
- **Recette :** Z-Image Turbo et elusarca à 0.8, en repeinte de l'esquisse, débruitage 0.75, graine 418203 :
  `python comfy_gen.py .work/crane "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.75 --seed 418203 --exclure "<exclusions>" --nom crane_mordeur`

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| Par le code (19/12) | une | Le sprite dessiné entièrement par `creature_code.py` | — | Essai demandé par le propriétaire. Il préfère ensuite une repeinte par ComfyUI, pour garder le style artistique du jeu ; le dessin sert d'esquisse |
| 1 (19/12) | quatre : A et B au débruitage 0.6, C et D à 0.75, graines 418203 et 95617 à chaque fois | La repeinte de l'esquisse | **C** : 418203 à 0.75, retenu par le propriétaire | A a des dents plus sages. B et D ont des dents en or, et la mâchoire de D est cassée. |

Les quatre versions, l'esquisse et les combats sont sur [la page des trois créatures](../../../../docs/presentations/2026-12-19_sprites_cimetiere_code/index.html).

## Après la génération

- **L'anatomie :** La mâchoire tient au crâne des deux côtés. **Laissé tel quel :** un petit trou noir dans l'os, au-dessus d'une dent du haut ; le propriétaire a retenu la figure avec lui, et il se retouche à la main si besoin. Rien de détaché à retirer. `crane_mordeur_figure.png` est donc la copie de `crane_mordeur_figure_brute.png`.
- **Le masque :** `python comfy_masque.py ../sprites/crane_mordeur/tier_1/crane_mordeur_figure.png ../sprites/crane_mordeur/tier_1/crane_mordeur_masque.png`, sans retouche avant lui.
- **La grille fine :** `python creature_grille.py ../sprites/crane_mordeur/tier_1/crane_mordeur_figure.png ../sprites/crane_mordeur/tier_1/crane_mordeur_masque.png .work/crane_mordeur.aseprite --taille-h 1`, 24 couleurs, 82 × 120. La taille est un choix de l'agent, montré dans l'arc avec la figure.
- **L'ombre, refaite après la grille,** sous toute l'empreinte de la créature, plus large que celle que l'outil pose seul. Canevas de 92 × 137, la créature posée en (5, 5) ; l'ombre est l'ellipse pleine de (12, 115) à (80, 129), couleur (24, 17, 23), sur son propre calque.
- **Le contrôle dans l'arc, le 19/12 :** sur l'[abbaye](../../../decors/graveyard/arene/graveyard_arene_abbaye_brief.md) avec le Corbeau et le Zombie, et sur la Forêt avec le Slime, le Paladin au premier plan.
