# Brief — Donjon, arène de combat

**État :** **remplacé dans le jeu le 22/12/2026 par [la salle des piliers](dungeon_arene_piliers_brief.md)** ; il reste rangé ici. Fait le 28/11/2026 par la méthode des arènes ([workflow des décors](../../../docs/workflow_decor_comfyui.md#les-décors-darène-de-combat)) ; retenu par le propriétaire le même jour

Le décor de combat d'arène du lieu « donjon » (`dungeon`), en 640 × 360 (B74), en couleurs peintes (B80) : une grande salle de donjon, très sombre, dont le milieu reste libre, où le moteur pose les ennemis sur l'arc (B104). Il ne porte **ni structure ni calques**. Il a été `assets/data/locations/dungeon/combat.png`, le temps de la vague 3 des biomes, et n'y est plus.

## 1. Identité

- **Le lieu et l'écran :** le donjon, le combat.
- **Ce qu'on comprend au premier regard :** une grande salle voûtée de pierre grise, presque noire ; des arcades sur les côtés, une estrade ronde devant une grande arche noire au fond, deux portes basses, des torches, des coffres le long des murs, quelques éboulis sur les dalles.
- **D'où vient le sujet :** le propriétaire a demandé le donjon en arène, sur le workflow des forêts et du cimetière. Le plan suit la leçon du cimetière : une vraie scène, sans sol cerclé.

## 2. L'écran et son interface

Le plan est rendu rayon par rayon depuis la caméra du gabarit de perspective (`decor_gabarit.py`), comme celui du donjon installé : l'horizon à y = 60 sur la grille, le point de fuite au centre, les pieds du héros en y = 313 (940 en 1080p, B109).

- **Le sol dallé est nu et plat au milieu**, pour les ennemis et le héros. Z-Image y a semé quelques petits éboulis, sous les pieds de l'arc : à vérifier au contrôle dans l'arc.
- **Les piliers, les coffres et les tonneaux se tiennent contre les murs** et dans les coins du premier plan.
- **Au fond**, une grande arche s'ouvre sur un couloir noir, avec une porte basse de chaque côté ; Z-Image a ajouté une estrade ronde devant l'arche.

## 3. Couleurs et style

Presque noir : une luminosité moyenne de 37 sur 255, pour 30 dans le décor installé. Des gris et des bruns sombres, l'orange des torches pour seul accent. **Le noir vient du plan.** Le plan garde ses couleurs ; son sol seul est texturé (`decor_plan_theme.py`, thème `donjon`) : poussière, flaques sombres et mousse.

## Le prompt

> dark fantasy pixel art of a very dark underground dungeon hall, an empty scene with no people, no creatures, no skeletons and no animals. A wide hall of old grey stone blocks, its flagstone floor flat and open in the middle, with dust, small puddles and patches of moss between the stones. Massive square stone pillars stand along the side walls, each with an iron wall torch. At the back, a great dark archway opens onto a black corridor, with a low dark doorway on each side and two torches between them. Old wooden barrels, crates and piles of fallen stones stand along the walls and in the near corners. Almost pitch black, chiaroscuro, heavy darkness swallowing the vault, without fog or mist. Cold desaturated palette of near-black navy, dark slate blue and dark grey, with warm accents of ember orange around the torches, 16-bit, crisp pixels, highly detailed

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, la graine 86789, un débruitage de 0.8, 1280 × 720, le plan texturé comme image de départ, sans carte de profondeur ni de contours. L'image source embarque ses réglages : `python comfy_meta.py lire dungeon_arene_donjon_source.png` les relit.

## Le journal des tours

| Tour | Plan | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | `scene` | Une grande salle dallée, des piliers et leurs torches contre les murs, une grande arche et deux portes au fond, des tonneaux, des caisses et des éboulis le long des murs et dans les coins ; quatre graines | 86789 | Choisie par le propriétaire : la plus ample et la plus construite. 136945, la plus fidèle au plan, était l'autre recommandation |

## Après la génération

- **L'import :** `python window_import.py dungeon_arene_donjon_source.png dungeon_arene_donjon_detail.aseprite --taille 640x360 --couleurs-peintes --moyenne`. Il n'y a pas de passe de détail.
- **La retouche :** pas faite.

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `dungeon_arene_plan.png` | Le plan, 1280 × 720 : `python decor_dungeon_combat.py dungeon_arene_plan.png --variante scene` |
| `dungeon_arene_donjon_plan.png` | Le plan au sol texturé, l'image de départ de la génération : `python decor_plan_theme.py dungeon_arene_plan.png donjon dungeon_arene_donjon_plan.png` |
| `dungeon_arene_donjon_source.png` | L'image générée par Z-Image, 1280 × 720, intacte |
| `dungeon_arene_donjon_detail.aseprite` | Le décor, 640 × 360 : le livrable |
