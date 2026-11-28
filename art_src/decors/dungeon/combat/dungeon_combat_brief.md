# Brief — Donjon, combat

**État :** refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca, puis retouché ; retenu par le propriétaire le même jour

Le décor de combat du lieu « donjon » (`dungeon`), en 640 × 360 (B74), en couleurs peintes (B80) : le carrefour des galeries d'une vieille mine, très sombre. C'est le troisième décor fait par Z-Image Turbo et le LoRA elusarca, après la forêt et le cimetière, et le premier intérieur sur le gabarit. Le décor du 24/11, une cave voûtée aux cadres de bois repeinte par SDXL en trois passes, reste dans l'historique de git : son point de fuite était au milieu de l'écran, et son sol s'arrêtait sous les pieds des ennemis du fond. Il ne porte **ni structure ni calques** : c'est une image à plat. Sa fabrication est racontée dans le [deck du plateau sans cadre](../../../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html), diapositives 98 à 102.

L'ancien décor du donjon, `decors/anciens_320x180/dungeon/dungeon_hall*` en 320 × 180, est gardé à part. Le jeu affiche encore `assets/images/bg_dungeon.png` : poser ce décor dans le jeu est le travail d'une vague, pas de ce brief.

## 1. Identité

- **Le lieu et l'écran :** le donjon, le combat.
- **Ce qu'on comprend au premier regard :** une caverne de roche presque noire, au carrefour de trois galeries, éclairée de trois torches ; des rails de mine sur le sol de terre.
- **Les fonds de fenêtre du lieu :** aucun pour l'instant.
- **D'où vient le sujet :** trois plans proposés le 28/11 (la salle voûtée, la crypte, le carrefour des galeries) ; le propriétaire retient le carrefour, puis la graine 923895, et garde ses rails, qui font du lieu une vieille mine.

## 2. L'écran et son interface

Le décor suit le gabarit de perspective (`art_src/tools/decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, l'arc des ennemis de B104 et les pieds du héros en y = 313 (940 en 1080p, B109). C'est un intérieur : son plan est rendu rayon par rayon depuis la caméra du gabarit (sol, parois, plafond et fond), pour qu'il ait la perspective exacte de l'arc.

- **Le sol de terre est nu et plat sous toute la zone des pieds.** Les rails le traversent à plat, sans rien qui se dresse.
- **Les trois galeries s'ouvrent au fond**, derrière l'arc ; celle du milieu, éclairée d'une torche, se tient derrière la Faucheuse.
- **Les rochers et les torches restent sur les parois**, hors de la bande des ennemis.

## 3. Les plans et les objets

Du plus lointain au plus proche : le noir des trois galeries, la paroi du fond et sa torche, les parois de côté et leurs deux torches, quelques rochers à leur pied, le sol de terre et ses rails. Aucun personnage, aucun animal.

## 4. Couleurs et style

Presque noir : une luminosité moyenne de 30 sur 255, pour 34 dans le décor actuel du jeu. Des gris et des bruns très sombres, l'orange des trois flammes pour seul accent. **Le noir vient du plan**, comme au 24/11. Le décor garde ses couleurs peintes : il n'est pas ramené sur la palette.

## Le prompt

> dark fantasy pixel art of a very dark underground cavern, an empty scene with no people, no creatures, no skeletons and no animals. A wide crossroads of rough dark rock under a low rocky ceiling. Three dark tunnel mouths open in the back wall, the middle one lit by a single torch. The packed earth floor is flat and open in the middle, with three faint worn trails leading from the foreground to the three tunnels. A few rocks and small stalagmites stand along the side walls, two wall torches on the side walls. Almost pitch black, chiaroscuro, heavy darkness swallowing the walls and the ceiling, without fog or mist. Cold desaturated palette of near-black navy, dark slate blue and dark teal grey, with tiny warm accents of ember orange around the torches, 16-bit, crisp pixels, highly detailed

**Pas d'exclusions :** à CFG 1, le prompt négatif de Z-Image ne joue pas. Écrire dans le prompt ce qu'on refuse ne marche pas non plus : « pas de perches, pas de poteaux, pas de rails » en a ajouté (essai du 28/11).

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, la graine 923895, un débruitage de 0.7, 1280 × 720, le plan comme image de départ, sans carte de profondeur ni de contours. L'image source embarque ses réglages : `python comfy_meta.py lire dungeon_combat_source.png` les relit.

## Le journal des tours

| Tour | Plan | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | `salle`, `crypte`, `galeries` | Trois plans sur le gabarit, sans génération | `galeries` | Choisi par le propriétaire |
| 2 | `galeries` | Quatre graines à 0.7 | 923895 | Choisie par le propriétaire, malgré une crosse et deux poteaux inventés, et des rails au sol |
| 3 | `galeries` | La même graine, le prompt interdisant poteaux et rails, à 0.7 et 0.65 | aucune | Les mots ajoutent des poteaux au lieu d'en retirer |
| 4 | — | La retouche de la graine 923895, sur la grille de 640 × 360 | 923895 retouchée | La crosse, les deux poteaux et les piquets recouverts de la roche voisine ; les rails gardés à la demande du propriétaire |

## Après la génération

- **L'import :** l'image de 1280 × 720 est réduite en 640 × 360 par moyenne (`python window_import.py dungeon_combat_source.png <sortie.aseprite> --taille 640x360 --couleurs-peintes --moyenne` donne le décor d'avant la retouche).
- **La retouche, faite le 28/11** sur l'image de 640 × 360 : six rectangles reçoivent la roche voisine, copiée de côté de 12 à 16 pixels, leurs bords fondus sur deux pixels — la crosse (x 401 à 420, y 60 à 150), deux poteaux (x 420 à 431, y 130 à 150, et x 90 à 102, y 91 à 162), et des piquets (x 76 à 88, y 147 à 157 ; x 219 à 233, y 110 à 150 ; x 403 à 414, y 130 à 150).
- **Le contrôle en situation :** `python creature_arc.py <sortie> 0=<sprite> … --decor dungeon_combat_detail.aseprite --heros <héros.png>`, avec les cinq sprites de la grille fine et le Paladin détouré.
- **Le contrôle du décor seul, agrandi, quart par quart,** fait le 28/11 : aucun objet sur la zone des pieds. Points relevés :
  - deux traces sombres à gauche de la galerie du milieu, restes des piquets, qui se lisent comme des arêtes de roche ;
  - une petite forme sombre au pied du pilier entre la galerie du milieu et celle de droite ;
  - une planche sombre en bas à droite, sous la main au repos.

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `dungeon_combat_plan.png` | Le plan en aplats, 1280 × 720 : `python decor_dungeon_combat.py dungeon_combat_plan.png --variante galeries` |
| `dungeon_combat_source.png` | L'image générée par Z-Image, 1280 × 720, intacte, avant la retouche |
| `dungeon_combat_detail.aseprite` | Le décor retouché, 640 × 360 : le livrable |
