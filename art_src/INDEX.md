# Index des images de `art_src`

Tout ce que la chaîne pixel art a produit, par catégorie, avec une vignette de chaque image. **Ce fichier est écrit par un outil** : on ne le retouche pas à la main. Après avoir ajouté, renommé ou retiré une image, on le régénère depuis `art_src/tools/` :

`python index_art.py`

| Catégorie | Dossier | Ce que c'est | Images |
|:---|:---|:---|:---|
| [Sprites](#sprites) | `sprites/<famille>/tier_<n>/` | Une créature détourée, en 128 × 192, avec son aperçu sur un fond de fenêtre | 4 |
| [Fonds de fenêtre](#fonds-de-fenêtre) | `fonds/<lieu>/` | L'image derrière une créature, dans la fenêtre de son cadre, en 128 × 192 | 3 |
| [Décors d'écran](#décors-décran) | `decors/<lieu>/<écran>/` | L'image derrière tout un écran, en 640 × 360 | 3 |
| [Décors de la première méthode](#décors-de-la-première-méthode) | `decors/anciens_320x180/<thème>/` | Trois décors en 320 × 180, gardés à part : aucun n'est repris tel quel | 3 |
| [Cadres](#cadres) | `cadres/` | Le cadre d'un tier d'ennemi, autour de la fenêtre | 5 |

Chaque image livrable est un `.aseprite`. À côté d'elle, dans son dossier : ses images sources, ses guides, et son brief quand elle en a un. Les versions remplacées sont dans [`archives/`](archives/README.md) ; les méthodes, dans [`docs/`](docs/) ; les outils et leurs commandes, dans [`tools/`](tools/README.md).

## Sprites

La première vignette est le sprite seul ; les suivantes, ses aperçus sur un fond de fenêtre. Méthode : [le workflow des créatures](docs/workflow_creature.md).

| Aperçu | Nom | Famille · tier | Taille | Fichier | État |
|:---|:---|:---|:---|:---|:---|
| <img src="apercus/sprite_gobelin.png" width="128" alt=""> <img src="apercus/sprite_gobelin_foret.png" width="128" alt=""> | **gobelin** | gobelin · tier 1 | 128 × 192 · 4 calques | `sprites/gobelin/tier_1/gobelin.aseprite` | **le Gobelin de Z-Image est livré, design validé par le propriétaire le 26/11/2026.** C'est la graine 44909, en génération libre sous Z-Image Turbo et le LoRA elusarca (tour Z5), à 12 couleurs, avec la passe de netteté : voir « Le Gobelin de Z-Image » à la fin du brief. Il remplace le Gobelin du 25/11/2026 (SDXL, graine 329753, peau recolorée), dont le sprite, l'aperçu et les figures sont aux archives, `archives/sprites/gobelin/tier_1/2026-11-26_sdxl_peau_recoloree/`. **Il s'écarte du brief, et le propriétaire le livre tel quel (26/11/2026)** : la dague est dans sa main droite (à gauche de l'image), il porte une ceinture d'os à gemme sarcelle, et la lame n'a ni poison, ni goutte, ni ébréchure. Les blocs 2 à 4 ci-dessous décrivent le Gobelin voulu au 25/11 ; ils ne sont pas réécrits. **Reste** : la retouche à la main (étape 8) — [brief](sprites/gobelin/tier_1/gobelin_brief.md) |
| <img src="apercus/sprite_slime.png" width="128" alt=""> <img src="apercus/sprite_slime_foret.png" width="128" alt=""> | **slime** | slimes · tier 1 | 128 × 192 · 3 calques | `sprites/slimes/tier_1/slime.aseprite` | **design validé le 26/11/2026.** Brief validé le 26/11/2026 ; un seul tour (É1, sans guide, Z-Image et elusarca), 617365 retenue ; l'ombre peinte effacée ; 8 couleurs ; réduit à 70 % sans repeinte ; passe de netteté de 5 retouches (7 cases). Reste la retouche à la main (étape 8) — [brief](sprites/slimes/tier_1/slime_brief.md) |
| <img src="apercus/sprite_squelette.png" width="128" alt=""> <img src="apercus/sprite_squelette_foret.png" width="128" alt=""> | **squelette** | squelette · tier 2 | 128 × 192 · 5 calques | `sprites/squelette/tier_2/squelette.aseprite` | — |
| <img src="apercus/sprite_squelette_faucheuse.png" width="128" alt=""> <img src="apercus/sprite_squelette_faucheuse_foret.png" width="128" alt=""> | **squelette_faucheuse** | squelette · tier 3 | 128 × 192 · 4 calques | `sprites/squelette/tier_3/squelette_faucheuse.aseprite` | — |

## Fonds de fenêtre

Méthode : [le workflow des fonds de fenêtre](docs/workflow_fond.md).

| Aperçu | Nom | Lieu | Taille | Fichier | État |
|:---|:---|:---|:---|:---|:---|
| <img src="apercus/fond_forest_window_1.png" width="128" alt=""> | **forest_window_1** | forest | 128 × 192 · 1 calque | `fonds/forest/forest_window_1.aseprite` | — |
| <img src="apercus/fond_forest_window_2.png" width="128" alt=""> | **forest_window_2** | forest | 128 × 192 · 1 calque | `fonds/forest/forest_window_2.aseprite` | — |
| <img src="apercus/fond_forest_window_3.png" width="128" alt=""> | **forest_window_3** | forest | 128 × 192 · 1 calque | `fonds/forest/forest_window_3.aseprite` | — |

## Décors d'écran

Méthode : [le workflow des décors](docs/workflow_decor.md).

| Aperçu | Nom | Lieu · écran | Taille | Fichier | État |
|:---|:---|:---|:---|:---|:---|
| <img src="apercus/decor_dungeon_combat.png" width="320" alt=""> | **dungeon_combat** | dungeon · combat | 640 × 360 · 1 calque | `decors/dungeon/combat/dungeon_combat_detail.aseprite` | décor validé le 24/11/2026 — [brief](decors/dungeon/combat/dungeon_combat_brief.md) |
| <img src="apercus/decor_forest_combat.png" width="320" alt=""> | **forest_combat** | forest · combat | 640 × 360 · 1 calque | `decors/forest/combat/forest_combat_detail.aseprite` | décor validé le 24/11/2026 — [brief](decors/forest/combat/forest_combat_brief.md) |
| <img src="apercus/decor_graveyard_combat.png" width="320" alt=""> | **graveyard_combat** | graveyard · combat | 640 × 360 · 1 calque | `decors/graveyard/combat/graveyard_combat_detail.aseprite` | décor validé le 24/11/2026, dans sa seconde version : le dernier pas refait à 0.5, après l'analyse de la première — [brief](decors/graveyard/combat/graveyard_combat_brief.md) |

## Décors de la première méthode

En 320 × 180, par la structure en calques et une seule génération. Chaque dossier porte aussi `<nom>.aseprite`, la structure rendue par le code, et ses cartes de guidage.

| Aperçu | Nom | Thème | Taille | Fichier | État |
|:---|:---|:---|:---|:---|:---|
| <img src="apercus/ancien_forest_camp.png" width="320" alt=""> | **forest_camp** | camp | 320 × 180 · 15 calques | `decors/anciens_320x180/camp/forest_camp_detail.aseprite` | — |
| <img src="apercus/ancien_dungeon_hall.png" width="320" alt=""> | **dungeon_hall** | dungeon | 320 × 180 · 9 calques | `decors/anciens_320x180/dungeon/dungeon_hall_detail.aseprite` | — |
| <img src="apercus/ancien_clockwork_plaza.png" width="320" alt=""> | **clockwork_plaza** | steampunk | 320 × 180 · 14 calques | `decors/anciens_320x180/steampunk/clockwork_plaza_detail.aseprite` | — |

## Cadres

| Aperçu | Nom | Taille | Fichier | État |
|:---|:---|:---|:---|:---|
| <img src="apercus/cadre_tier_1.png" width="96" alt=""> | **tier_1** | 88 × 120 · 4 calques | `cadres/tier_1.aseprite` | — |
| <img src="apercus/cadre_tier_2.png" width="96" alt=""> | **tier_2** | 96 × 128 · 5 calques | `cadres/tier_2.aseprite` | — |
| <img src="apercus/cadre_tier_3.png" width="96" alt=""> | **tier_3** | 104 × 136 · 6 calques | `cadres/tier_3.aseprite` | — |
| <img src="apercus/cadre_tier_4.png" width="96" alt=""> | **tier_4** | 112 × 144 · 7 calques | `cadres/tier_4.aseprite` | — |
| <img src="apercus/cadre_tier_5.png" width="96" alt=""> | **tier_5** | 120 × 152 · 7 calques | `cadres/tier_5.aseprite` | — |
