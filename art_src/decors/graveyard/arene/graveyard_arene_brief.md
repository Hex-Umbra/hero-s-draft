# Brief — Cimetière, arène de combat

**État :** fait le 28/11/2026 par la méthode des arènes ([workflow des décors](../../../docs/workflow_decor.md#les-décors-darène-de-combat)) ; retenu par le propriétaire le même jour

Le décor de combat d'arène du lieu « cimetière » (`graveyard`), en 640 × 360 (B74), en couleurs peintes (B80) : une vraie scène de cimetière dont le milieu reste libre, où le jeu posera les ennemis à des emplacements choisis à la main. Il ne porte **ni structure ni calques**, ni encore ses emplacements. Le décor de combat installé, `../combat/`, reste celui que le jeu attend ; poser ce décor dans le jeu est le travail d'une vague.

## 1. Identité

- **Le lieu et l'écran :** le cimetière, le combat.
- **Ce qu'on comprend au premier regard :** un vieux cimetière la nuit, sous une grande lune et un ciel nuageux ; un mausolée à colonnes au fond à gauche, des arbres morts, des stèles et des croix éparses, une herbe sombre au milieu.
- **D'où vient le sujet :** le propriétaire a demandé le cimetière en arène, sur le workflow des forêts. Le premier plan, une terre battue cerclée de tombes, se lisait trop comme une arène : il a demandé que le reste du fond soit « une vraie scène ». Le second plan, `scene`, est parti de la graine 604248 du premier.

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, les pieds du héros en y = 313 (940 en 1080p, B109).

- **Le sol est le même partout,** une herbe sombre de cimetière, sans clairière ni bord marqué.
- **Le milieu reste libre** pour les ennemis et le héros. Sa limite est irrégulière, pour qu'on n'y lise pas un cercle.
- **Les tombes se tiennent à toutes les profondeurs,** sur les côtés et au fond ; de grosses tombes occupent les coins du premier plan. Z-Image en garde bien moins que le plan n'en pose : une croix et une stèle se tiennent un peu dans le milieu, à droite, à prendre en compte pour les emplacements.
- **La lune est au ciel, en haut à droite,** dégagée des arbres ; deux arbres morts cadrent les bords.

## 3. Couleurs et style

Des bleus nuit et des gris ardoise, l'ivoire de la lune, la pierre beige du mausolée. Pas de brume. Le plan garde les couleurs du cimetière ; son sol seul est texturé (`decor_plan_theme.py`, thème `cimetiere`).

## Le prompt

> dark fantasy pixel art of an old graveyard at night, an empty scene with no people, no creatures, no skeletons and no animals. Small weathered stone crosses and old tombstones, some of them leaning, stand scattered across the dark grassy ground on the sides and in the distance, thicker towards the back, with an old stone mausoleum on the left. The middle of the ground stays open, flat dark grass and earth with sparse tufts, no graves there. A few larger tombstones and crosses stand in the near corners. Two gnarled leafless dead trees frame the far left and right edges of the image, more dead trees on the horizon. A large pale full moon in the deep blue cloudy night sky, high on the right. Moody moonlight, without fog or mist. Muted cold palette of deep navy blue, slate blue and teal greys, with sparse warm accents of rust and old ivory, 16-bit, crisp pixels, highly detailed

**Les réglages :** Z-Image Turbo, le LoRA `elusarca-pixel-art.safetensors` à 0.8, la graine 604248, un débruitage de 0.8, 1280 × 720, le plan texturé comme image de départ, sans carte de profondeur ni de contours. L'image source embarque ses réglages : `python comfy_meta.py lire graveyard_arene_cimetiere_source.png` les relit.

## Le journal des tours

| Tour | Plan | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | `arene` | Une grande terre battue sombre, sans sentier, cerclée de deux rangs de tombes ; quatre graines | 604248, puis aucun | La plus belle ambiance ; mais le propriétaire trouve que le plan se lit trop comme une arène, et demande une vraie scène |
| 2 | `scene` | Le sol le même partout, le milieu libre sans bord marqué, des tombes à toutes les profondeurs, un mausolée, de grosses tombes aux coins ; la graine 604248 et quatre neuves | 604248 | Choisie par le propriétaire : la plus riche, et la plus proche de l'esprit de la 604248 du tour 1 |

## Après la génération

- **L'import :** `python window_import.py graveyard_arene_cimetiere_source.png graveyard_arene_cimetiere_detail.aseprite --taille 640x360 --couleurs-peintes --moyenne`. Il n'y a pas de passe de détail.
- **La retouche :** pas faite.
- **Les emplacements :** pas encore posés.

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `graveyard_arene_plan.png` | Le plan en aplats, 1280 × 720 : `python decor_graveyard_combat.py graveyard_arene_plan.png --variante scene` |
| `graveyard_arene_cimetiere_plan.png` | Le plan au sol texturé, l'image de départ de la génération : `python decor_plan_theme.py graveyard_arene_plan.png cimetiere graveyard_arene_cimetiere_plan.png` |
| `graveyard_arene_cimetiere_source.png` | L'image générée par Z-Image, 1280 × 720, intacte |
| `graveyard_arene_cimetiere_detail.aseprite` | Le décor, 640 × 360 : le livrable |
