# Brief — Cimetière, combat

**État :** refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca ; retenu par le propriétaire le même jour

Le décor de combat du lieu « cimetière » (`graveyard`), en 640 × 360 (B74), en couleurs peintes (B80). C'est le second décor fait par Z-Image Turbo et le LoRA elusarca, après la forêt. Le décor du 24/11 reste dans l'historique de git : c'était une image SDXL repeinte en trois passes, son horizon au milieu de l'écran et ses croix devant les ennemis. Il ne porte **ni structure ni calques** : c'est une image à plat. Sa fabrication est racontée dans le [deck du plateau sans cadre](../../../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html), diapositives 89 à 97.

## 1. Identité

- **Le lieu et l'écran :** le cimetière, le combat.
- **Ce qu'on comprend au premier regard :** un vieux cimetière la nuit, sous une grande lune pâle ; des croix et des stèles semées dans l'herbe, un sentier qui serpente entre elles.
- **Les fonds de fenêtre du lieu :** aucun pour l'instant.
- **Ce qui le distingue de la forêt :** pas de sol à part, pas de clairière. Un cimetière a peu de chemins : les ennemis se tiennent parmi les tombes, et le sol est le même partout (décision du propriétaire, 28/11).

## 2. L'écran et son interface

Le décor suit le gabarit de perspective (`art_src/tools/decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, l'arc des ennemis de B104 et les pieds du héros en y = 313 (940 en 1080p, B109).

- **Le sentier part de sous le héros** et fait un S : il passe entre le Kobold et la Faucheuse (places 1 et 2), puis repart à droite et se perd au loin, sans grille au bout.
- **Au milieu de l'écran, derrière la Faucheuse, deux chemins plus étroits** s'en écartent et filent vers les coins du fond, derrière le Kobold et derrière le Gobelin.
- **Les tombes sont semées autour des places des ennemis**, entre elles, derrière elles ou devant elles. Le plan s'écarte ici d'une règle du gabarit : des tombes se dressent dans la bande des ennemis. Elles ne recouvrent ni la silhouette d'un ennemi (260 × 320 pixels autour de sa place en 1080p), ni le sol sous ses pieds, ni la place du héros et de ses médaillons.
- **La lune est au ciel, en haut à droite,** au-dessus des têtes ; deux arbres morts cadrent les bords.

## 3. Les plans et les objets

Du plus lointain au plus proche : le ciel de nuit et la lune, les arbres morts et les tombes lointaines de l'horizon, les croix de bois et les stèles autour des ennemis, le sol d'herbe sombre, le sentier et ses deux chemins, les deux arbres morts du cadre. Aucun personnage, aucun animal.

## 4. Couleurs et style

Des bleus nuit et des gris ardoise, l'ivoire de la lune et du sentier, la rouille des croix de bois. Pas de brume. Le décor garde ses couleurs peintes : il n'est pas ramené sur la palette.

## Le prompt

> dark fantasy pixel art of an old graveyard at night, an empty scene with no people, no creatures, no skeletons and no animals. Small low weathered stone crosses and small old tombstones, some of them leaning, stand scattered here and there across the dark grassy ground, each on its own low mound of earth. A narrow pale dirt path starts in the foreground and winds in an S curve between the graves into the distance; in the middle of the image two narrower paths branch off from it and run diagonally towards the far left and far right corners. Two gnarled leafless dead trees frame the far left and right edges of the image, more dead trees on the horizon. A large pale full moon in the deep blue starry night sky, high on the right. Moody moonlight, without fog or mist. Muted cold palette of deep navy blue, slate blue and teal greys, with sparse warm accents of rust and old ivory, 16-bit, crisp pixels, highly detailed

**Pas d'exclusions :** à CFG 1, le prompt négatif de Z-Image ne joue pas. Ce qu'on refuse s'écrit dans le prompt.

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, la graine 564620, un débruitage de 0.7, 1280 × 720, le plan comme image de départ, sans carte de profondeur ni de contours. L'image source embarque ses réglages : `python comfy_meta.py lire graveyard_combat_source.png` les relit.

## Le journal des tours

| Tour | Plan | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | `allee`, `cercle`, `chapelle` | Trois plans sur le gabarit, sans génération | aucun | Le propriétaire ne veut pas de zone au milieu, comme une arène : un seul sentier, et des tombes autour des ennemis |
| 2 | `eparses`, sentier vers une grille | Quatre graines à 0.8 | aucune | Les tombes sortent plus grandes que le plan et débordent sur les ennemis ; le propriétaire demande un sentier en S sans grille |
| 3 | `eparses`, le S et deux chemins vers les coins | Quatre graines à 0.7, des tombes « petites et basses » dans le prompt | 564620 | La seule graine qui garde le S et les deux chemins ; aucune tombe ne recouvre un ennemi |

## Après la génération

- **L'import :** `python window_import.py graveyard_combat_source.png graveyard_combat_detail.aseprite --taille 640x360 --couleurs-peintes --moyenne`. Il n'y a pas de passe de détail.
- **Le contrôle en situation :** `python creature_arc.py <sortie> 0=<sprite> … --decor graveyard_combat_detail.aseprite --heros <héros.png>`, avec les cinq sprites de la grille fine et le Paladin détouré.
- **Le contrôle du décor seul, agrandi, quart par quart,** fait le 28/11 : aucun objet inventé, rien qui flotte, aucune marque.
- **La retouche :** pas faite. Points relevés :
  - une dalle couchée derrière le Gobelin (place 3), qui semble sous ses pieds : à effacer, ou à garder comme tombe ;
  - le cimetière est plus clairsemé que le plan : Z-Image a fait moins de tombes que le plan n'en posait.

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `graveyard_combat_plan.png` | Le plan en aplats, 1280 × 720 : `python decor_graveyard_combat.py graveyard_combat_plan.png --variante eparses` |
| `graveyard_combat_source.png` | L'image générée par Z-Image, 1280 × 720, intacte |
| `graveyard_combat_detail.aseprite` | Le décor, 640 × 360 : le livrable |
