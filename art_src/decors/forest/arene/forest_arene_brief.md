# Brief — Forêt, arènes de combat

**État :** faits le 28/11/2026 par la méthode des arènes ([workflow des décors](../../../docs/workflow_decor.md#les-décors-darène-de-combat)) ; trois thèmes retenus par le propriétaire le même jour ; les champignons refaits le 29/11 sur une palette vive

Trois décors de combat d'arène pour le lieu « forêt », en 640 × 360 (B74), en couleurs peintes (B80) : une grande clairière vide au milieu, sans sentier, où le jeu posera les ennemis à des emplacements choisis à la main, décor par décor, selon leur nombre. Ce sont les premiers décors faits pour ces emplacements : ils ne suivent plus l'arc fixe des ennemis. Ils ne portent **ni structure ni calques**, ni encore leurs emplacements. Le jeu affiche, depuis la vague 2 du bestiaire (0.6.2), le décor de combat de la forêt exporté en `assets/data/locations/forest/combat.png` par `export_jeu.py`, sur la rangée des ennemis ; ni le décor refait sur le gabarit le 28/11 (`../combat/`), ni ces arènes n'y sont encore. Les poser dans le jeu, et y placer les ennemis par emplacements, sont le travail d'une vague.

## 1. Identité

- **Le lieu et l'écran :** la forêt, le combat, en trois thèmes.
- **Ce qu'on comprend au premier regard :**
  - **pins** : une clairière de mousse dans une forêt de pins sombre, la lumière grise au fond ;
  - **automne** : une clairière de feuilles mortes dans une vieille chênaie au crépuscule ;
  - **champignons** : une clairière de mousse indigo dans une forêt de champignons géants aux chapeaux roses lumineux, semée de lueurs turquoise et vert citron.
- **D'où vient le sujet :** le propriétaire a abandonné, le 28/11, les sentiers qui devaient se ressembler d'un décor à l'autre (un S et deux branches), et est revenu aux premiers plans proposés : pas de sentier, une grande arène au milieu.

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, les pieds du héros en y = 313 (940 en 1080p, B109).

- **La clairière couvre tout le milieu et le bas de l'écran,** la zone des pieds de l'arc et la place du héros, avec de la marge au fond : les emplacements des ennemis s'y posent n'importe où.
- **Rien ne se dresse dans la clairière.** Les buissons et les pierres marquent son bord ; les arbres, ou les champignons, se tiennent derrière et sur les côtés ; deux gros troncs, ou deux grands champignons, cadrent les bords de l'écran.

## 3. Couleurs et style

Chaque thème garde ses couleurs peintes, sans palette. Le plan est repeint dans la palette du thème avant la génération (`decor_plan_theme.py`), son sol semé de taches : sans cela, les couleurs du plan l'emportent sur le prompt. Les champignons ont leur thème vif, `champignons_vifs` : des pieds magenta, un fond violet profond, un sol indigo et sarcelle, deux fois plus de lueurs ; et un prompt qui dit les couleurs saturées et lumineuses, là où le premier disait « muted » et « eerie corrupted ».

## Les prompts

> **pins** — dark fantasy pixel art of a dense dark pine forest. An empty scene with no people, no creatures and no animals. A wide round clearing fills the whole middle and lower part of the image, flat and open, with no trees, rocks or bushes inside it. The clearing is covered with flat patches of moss on packed earth. Low bushes and a few rocks mark its edge, pine trunks stand behind it and on its sides, two massive pine trunks frame the far left and right edges of the image. Gnarled tree bark, roots, a rust-colored forest floor. Distant thin trunks fade into a pale light in the center, without fog or mist. Moody lighting, muted cold palette of deep navy blue, slate blue and teal greys, with sparse warm accents of rust, ember orange and old ivory, 16-bit, crisp pixels, highly detailed

> **automne** — dark fantasy pixel art of an ancient autumn oak forest at dusk. An empty scene with no people, no creatures and no animals. A wide round clearing fills the whole middle and lower part of the image, flat and open, with no trees, rocks or bushes inside it. The clearing is covered with fallen red and golden leaves on the flat ground. Low bushes and a few mossy stones mark its edge, old oaks stand behind it and on its sides, two massive gnarled oak trunks with twisted roots frame the far left and right edges of the image. A low setting sun glows between the distant trunks, without fog or mist. Moody warm lighting, palette of deep crimson, burnt orange, ochre and dark brown, with cold accents of dusky violet in the shadows, 16-bit, crisp pixels, highly detailed

> **champignons** — dark fantasy pixel art of a vibrant enchanted forest of giant glowing mushrooms at night. An empty scene with no people, no creatures and no animals. A wide round clearing fills the whole middle and lower part of the image, flat and open, with no trees, rocks or bushes inside it. The clearing is deep indigo mossy earth sprinkled with bright glowing cyan and magenta spores and small luminous teal moss patches. Clusters of small glowing mushrooms in electric cyan, hot pink and lime green mark its edge, giant mushrooms with vivid magenta and violet caps and glowing gills stand behind it and on its sides, two huge mushrooms with wide glowing caps frame the far left and right edges of the image. Distant mushroom caps glow in a deep violet light in the center, without fog or mist. Rich saturated bioluminescent lighting, vivid palette of deep purple, royal violet, magenta and indigo, with bright glowing accents of electric cyan, hot pink and lime, high contrast, 16-bit, crisp pixels, highly detailed

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, un débruitage de 0.8, 1280 × 720, le plan du thème comme image de départ, sans carte de profondeur ni de contours. Graines retenues : **pins 793668, automne 793668, champignons 377500**, cette dernière sur le plan `champignons_vifs` et le prompt vif ci-dessous. Chaque image source embarque ses réglages : `python comfy_meta.py lire <source.png>` les relit.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| 1 | Génération libre, le prompt seul, un sentier en S et deux branches décrits en mots ; trois thèmes, quatre graines | aucun | Les branches ne sortent presque jamais : Z-Image ne suit pas une disposition décrite en mots. SDXL, essayé sur les mêmes prompts, lit la caméra haute comme une vue de dessus |
| 2 à 4 | Les chemins imposés par une esquisse (ControlNet Union 2602 lite, en Scribble) : traits de bord à 0.8, chemins pleins à 0.65, puis à 0.8 | aucun | Le tracé tient à 0.8, mais les bords deviennent des rails, ou les branches disparaissent à 0.65 ; le propriétaire abandonne les sentiers |
| 5 | Le plan `arene`, sans sentier, le même pour les trois thèmes | aucun | Les couleurs du plan l'emportent : l'automne et les champignons sortent verts, aux troncs bruns, sur un sol uni |
| 6 | Le plan repeint par thème | aucun | Les thèmes se reconnaissent, mais ternes, sur un sol presque uni |
| 7 | Le plan repeint par thème, plus saturé, son sol semé de taches | pins 793668, automne 793668, champignons 439952 | Choisis par le propriétaire ; les champignons sont à retravailler |
| 8 | Les champignons seuls : l'image 439952 comme image de départ, quatre graines neuves à 0.6 | 512105 | Choisie par le propriétaire : le sol le plus texturé, des herbes et des lueurs au bord du fond. Les variations changent le détail, pas la couleur, toujours d'un lilas délavé |
| 9 | Les champignons, 29/11 : le plan `champignons_vifs` et un prompt aux couleurs saturées ; la 512105 et quatre graines neuves, à 0.8 | 377500 | Choisie par le propriétaire : des chapeaux roses aux lamelles lumineuses, un sol indigo semé de mousse turquoise et citron. L'arène 512105 délavée va aux archives |

## Après la génération

- **L'import :** `python window_import.py forest_arene_<thème>_source.png forest_arene_<thème>_detail.aseprite --taille 640x360 --couleurs-peintes --moyenne`. Il n'y a pas de passe de détail.
- **La retouche :** pas faite.
- **Les emplacements :** pas encore posés. Ils se poseront à la main, une box par place et par nombre d'ennemis, quand l'outil et la décision existeront (maquette du deck du plateau sans cadre, diapositives 103 à 105).

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `forest_arene_plan.png` | Le plan en aplats, 1280 × 720, dans les couleurs des pins : `python decor_forest_combat.py forest_arene_plan.png --variante arene` |
| `forest_arene_<thème>_plan.png` | Le plan du thème, l'image de départ de la génération : `python decor_plan_theme.py forest_arene_plan.png <thème> forest_arene_<thème>_plan.png`, le thème `champignons_vifs` pour les champignons |
| `forest_arene_<thème>_source.png` | L'image générée par Z-Image, 1280 × 720, intacte |
| `forest_arene_<thème>_detail.aseprite` | Le décor, 640 × 360 : le livrable |
