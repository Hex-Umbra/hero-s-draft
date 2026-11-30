# Brief — Forêt, combat

**État :** refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca ; retenu par le propriétaire le même jour ; **n'entre pas dans le jeu** : le soir même, la méthode des arènes prend la suite, et la forêt du jeu est [l'arène des pins](../arene/forest_arene_brief.md) (B116, 29/11)

Le décor de combat du lieu « forêt », en 640 × 360 (B74), en couleurs peintes (B80). C'est le premier décor généré par Z-Image Turbo et le LoRA elusarca, la recette des créatures. Le décor du 24/11 reste dans l'historique de git : c'était une image SDXL repeinte en trois passes, à l'horizon trop bas pour un plateau sans fond ni cadre. Il ne porte **ni structure ni calques** : c'est une image à plat. Sa fabrication est racontée dans le [deck du plateau sans cadre](../../../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html), diapositives 75 à 84.

## 1. Identité

- **Le lieu et l'écran :** la forêt, le combat.
- **Ce qu'on comprend au premier regard :** une clairière ronde et moussue dans un sous-bois de grands troncs, traversée par un sentier en S qui s'enfonce vers une lumière grise.
- **Les fonds de fenêtre du lieu :** les trois de `fonds/forest/`, faits par SDXL. Le décor reprend leur prompt, réécrit en phrases pour Z-Image.

## 2. L'écran et son interface

Le décor suit le gabarit de perspective (`art_src/tools/decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, l'arc des ennemis de B104 et les pieds du héros en y = 313 (940 en 1080p, B109).

- **La clairière couvre toute la zone des pieds des ennemis.** Rien ne se dresse dans la bande des ennemis, devant l'arc.
- **Le sentier part de sous le héros,** passe entre le Kobold et la Faucheuse (places 1 et 2), puis derrière l'arc, et sort au fond vers la droite. Un sentier est un sol plat et libre : le gabarit l'accepte dans la zone des pieds.
- **Les deux gros troncs cadrent les bords de l'écran,** hors de la bande des ennemis.
- **Le fond reste gris et calme,** pour que les créatures sombres s'en détachent.

## 3. Les plans et les objets

Du plus lointain au plus proche : la lumière grise du fond et ses troncs pâles, les talus sombres et les troncs nus à branches, la clairière moussue semée de feuilles orangées, le sentier de terre, les deux gros troncs du premier plan avec leurs racines. Aucun personnage, aucun animal.

## 4. Couleurs et style

Des gris-verts et des olives, avec la rouille des troncs et du sentier pour accent chaud. Pas de brume. Le décor garde ses couleurs peintes : il n'est pas ramené sur la palette. Z-Image dessine en aplats simples : la clairière porte des traits horizontaux, sa touche.

## Le prompt

> dark fantasy pixel art of a dense dark pine forest, an empty scene with no people, no creatures and no animals. A wide round clearing of mossy packed earth fills the middle ground. A narrow dirt path starts in the foreground, winds across the clearing in an S curve, first to the left, then to the right, and continues between the trees into the distance. Two massive pine trunks frame the left and right edges. Gnarled tree bark, roots, flat patches of moss on the ground, a rust-colored forest floor. Distant thin trunks fade into a pale light in the center, without fog or mist. Moody lighting, muted cold palette of deep navy blue, slate blue and teal greys, with sparse warm accents of rust, ember orange and old ivory, 16-bit, crisp pixels, highly detailed

**Pas d'exclusions :** à CFG 1, le prompt négatif de Z-Image ne joue pas. Ce qu'on refuse s'écrit dans le prompt.

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, la graine 415093, un débruitage de 0.8, 1280 × 720, le plan comme image de départ, sans carte de profondeur ni de contours. L'image source embarque ses réglages : `python comfy_meta.py lire forest_combat_source.png` les relit.

## Le journal des tours

| Tour | Générateur | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | SDXL, trois passes | Le plan `serpente` : le sentier s'arrête au bord d'une clairière ronde ; trois graines, puis le détail à 0.7 et 0.5 | 832745 | La seule graine qui gardait le plan ; décor fini, puis retouché pour effacer le sentier dans la clairière |
| 2 | Z-Image et elusarca | Le même plan, la recette des créatures, les trois mêmes graines | 415093 | Aimée par le propriétaire, malgré son sentier sous le Kobold et la Faucheuse |
| 3 | Z-Image et elusarca | Le plan `sentier_s` : le S dessiné en entier, entre le Kobold et la Faucheuse ; la graine 415093 à 0.8 et à 0.7 | 0.8 | Retenu par le propriétaire : le plus proche de l'image aimée. Son sentier frôle le pied droit du Kobold et le pied gauche de la Faucheuse |
| 4 | Z-Image, sans plan | Le prompt seul, quatre graines sans LoRA puis avec elusarca ; puis avec la caméra décrite dans le prompt (vue plongeante, horizon haut, clairière vide) | aucun | Sans plan, les ennemis du fond flottent ; avec la caméra dans le prompt, ils ont un sol, mais le propriétaire garde le tour 3. Diapositives 85 à 88 |

## Après la génération

- **L'import :** `python window_import.py forest_combat_source.png forest_combat_detail.aseprite --taille 640x360 --couleurs-peintes --moyenne`. Z-Image ne peint pas de grille : chaque case prend la couleur moyenne des 2 × 2 pixels qu'elle couvre. Il n'y a pas de passe de détail.
- **Le contrôle en situation :** `python creature_arc.py <sortie> 0=<sprite> … --decor forest_combat_detail.aseprite --heros <héros.png>`, avec les cinq sprites de la grille fine et le Paladin détouré.
- **Le contrôle du décor seul, agrandi, quart par quart,** fait le 28/11 : aucun objet inventé, rien qui flotte, aucune marque.
- **La retouche :** pas faite. Points relevés :
  - une fine branche sombre, couchée en travers du talus du fond, à gauche : plausible dans une forêt, à garder ou à effacer ;
  - le sentier frôle le pied droit du Kobold, sa queue est posée dessus, et le haut du S touche le pied gauche de la Faucheuse : à reprendre si ces deux places doivent rester sur la mousse.

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `forest_combat_plan.png` | Le plan en aplats, 1280 × 720 : `python decor_forest_combat.py forest_combat_plan.png --variante sentier_s` |
| `forest_combat_source.png` | L'image générée par Z-Image, 1280 × 720, intacte |
| `forest_combat_detail.aseprite` | Le décor, 640 × 360 : le livrable |
