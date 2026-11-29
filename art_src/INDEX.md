# Index des images de `art_src`

Tout ce que la chaîne pixel art a produit, par catégorie, avec une vignette de chaque image. **Ce fichier est écrit par un outil** : on ne le retouche pas à la main. Après avoir ajouté, renommé ou retiré une image, on le régénère depuis `art_src/tools/` :

`python index_art.py`

| Catégorie | Dossier | Ce que c'est | Images |
|:---|:---|:---|:---|
| [Sprites](#sprites) | `sprites/<famille>/tier_<n>/`, `sprites/heros/<classe>/` | Une créature ou un héros détouré, sur la grille fine ×1 depuis le 27/11/2026 (en 128 × 192 avant, avec son aperçu sur un fond de fenêtre) | 9 |
| [Fonds de fenêtre](#fonds-de-fenêtre) | `fonds/<lieu>/` | L'image derrière une créature, dans la fenêtre de son cadre, en 128 × 192 | 3 |
| [Décors d'écran](#décors-décran) | `decors/<lieu>/<écran>/` | L'image derrière tout un écran, en 640 × 360 | 8 |
| [Décors de la première méthode](#décors-de-la-première-méthode) | `decors/anciens_320x180/<thème>/` | Trois décors en 320 × 180, gardés à part : aucun n'est repris tel quel | 3 |
| [Cadres](#cadres) | `cadres/` | Le cadre d'un tier d'ennemi, autour de la fenêtre | 5 |

Chaque image livrable est un `.aseprite`. À côté d'elle, dans son dossier : ses images sources, ses guides, et son brief quand elle en a un. Les versions remplacées sont dans [`archives/`](archives/README.md) ; les méthodes, dans [`docs/`](docs/) ; les outils et leurs commandes, dans [`tools/`](tools/README.md).

## Sprites

La première vignette est le sprite seul ; les suivantes, ses aperçus sur un fond de fenêtre. Méthode : [le workflow des créatures](docs/workflow_creature.md).

| Aperçu | Nom | Famille · tier ou classe | Taille | Fichier | État |
|:---|:---|:---|:---|:---|:---|
| <img src="apercus/sprite_gobelin.png" width="128" alt=""> | **gobelin** | gobelin · tier 1 | 198 × 278 · 2 calques | `sprites/gobelin/tier_1/gobelin.aseprite` | **livré sur la grille fine ×1, design et taille validés par le propriétaire le 27/11/2026** (étape 7, dans l'arc, sur la forêt, le donjon et le cimetière). Voir « Sur la grille fine » à la fin du brief. La version 128 × 192 de l'ancienne chaîne est aux archives, `archives/sprites/gobelin/tier_1/2026-11-27_grille_128x192/`. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — [brief](sprites/gobelin/tier_1/gobelin_brief.md) |
| <img src="apercus/sprite_kobold.png" width="128" alt=""> | **kobold** | kobold · tier 1 | 257 × 322 · 2 calques | `sprites/kobold/tier_1/kobold.aseprite` | **livré sur la grille fine ×1, design et taille validés par le propriétaire le 27/11/2026** (étape 7, dans l'arc, sur la forêt, le donjon et le cimetière). Voir « Sur la grille fine » à la fin du brief. La version 128 × 192 de l'ancienne chaîne est aux archives, `archives/sprites/kobold/tier_1/2026-11-27_grille_128x192/`. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — [brief](sprites/kobold/tier_1/kobold_brief.md) |
| <img src="apercus/sprite_orc.png" width="128" alt=""> | **orc** | orc · tier 3 | 280 × 306 · 2 calques | `sprites/orc/tier_3/orc.aseprite` | en cours — **brief validé par le propriétaire le 29/11/2026** ; figure retenue : la variante v3 de la graine 128491 (tour 3), aux défenses réduites à de petits crocs. Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, au centre de l'arc, sur la forêt, le donjon et le cimetière), tel quel, à 290 pixels. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9), dont les yeux à remettre au rouge. L'Orc est un sprite entièrement neuf (B114 : aucun détourage de sa peinture), sur la nouvelle recette (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3. Le jeu affiche encore sa peinture, `assets/data/enemies/orc/sprite.png`, jusqu'à la mise en scène — [brief](sprites/orc/tier_3/orc_brief.md) |
| <img src="apercus/sprite_slime.png" width="128" alt=""> | **slime** | slimes · tier 1 | 162 × 152 · 2 calques | `sprites/slimes/tier_1/slime.aseprite` | **livré sur la grille fine ×1, design et taille validés par le propriétaire le 27/11/2026** (étape 7, dans l'arc, sur la forêt, le donjon et le cimetière). Voir « Sur la grille fine » à la fin du brief. La version 128 × 192 de l'ancienne chaîne est aux archives, `archives/sprites/slimes/tier_1/2026-11-27_grille_128x192/`. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) — [brief](sprites/slimes/tier_1/slime_brief.md) |
| <img src="apercus/sprite_squelette.png" width="128" alt=""> | **squelette** | squelette · tier 2 | 166 × 286 · 2 calques | `sprites/squelette/tier_2/squelette.aseprite` | en cours — **brief validé par le propriétaire le 29/11/2026** ; figure retenue : la variante v2 de la graine 758126 (tour 2), sa rouille ternie par le code (terne 2). Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, au centre de l'arc, sur la forêt, le donjon et le cimetière), tel quel, à 270 pixels. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9). Le Squelette est refait sur la nouvelle recette (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3 (B100). L'ancien sprite, en 128 × 192 de l'ancienne chaîne (SDXL sous guide OpenPose, graine 853114), est aux archives avec ses fichiers, `archives/sprites/squelette/tier_2/2026-11-29_ancienne_chaine/` ; le jeu affiche encore son export, `assets/data/enemies/squelette/sprite.png`, jusqu'à la mise en scène — [brief](sprites/squelette/tier_2/squelette_brief.md) |
| <img src="apercus/sprite_squelette_faucheuse.png" width="128" alt=""> <img src="apercus/sprite_squelette_faucheuse_foret.png" width="128" alt=""> | **squelette_faucheuse** | squelette · tier 3 | 128 × 192 · 4 calques | `sprites/squelette/tier_3/squelette_faucheuse.aseprite` | — |
| <img src="apercus/sprite_berserker.png" width="128" alt=""> | **berserker** | héros · berserker | 233 × 346 · 2 calques | `sprites/heros/berserker/berserker.aseprite` | livré — **brief validé par le propriétaire le 29/11/2026** ; étape 3 : tours 1 à 3 faits ; la graine 203807 du tour 3 retenue, puis **sa variante 171666 en img2img (tour 4) retenue** (29/11/2026), retournée en miroir. Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, à la place du héros, sur la forêt, le donjon et le cimetière), tel quel, au gabarit `heros`, 330 pixels de haut. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9). Le Berserker est un sprite de héros entièrement neuf (B115 : aucun détourage de sa carte de classe), sur la recette des ennemis (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), troisième et dernier héros, prérequis de la mise en scène de la vague 3. Le jeu affiche encore sa carte de classe, `assets/data/classes/berserker/berserker.png` — [brief](sprites/heros/berserker/berserker_brief.md) |
| <img src="apercus/sprite_mage.png" width="128" alt=""> | **mage** | héros · mage | 229 × 346 · 2 calques | `sprites/heros/mage/mage.aseprite` | livré — **brief validé par le propriétaire le 29/11/2026** ; étape 3 : deux images retenues, la v2 de 866258 (tour 2) et la 581115 du tour 1, six variantes de chacune au tour 3 ; deux variantes retenues, A 781896 et B 413092, mises toutes deux sur la grille au gabarit `heros` et dans l'arc pour les départager (demande du propriétaire) : **la B 413092 retenue** (29/11/2026), copiée en `mage_figure_brute.png` et `mage_figure.png`. Étapes 4 à 6 faites. **Livrée sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, à la place du héros, sur la forêt, le donjon et le cimetière), telle quelle, au gabarit `heros`, 330 pixels de haut. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9), dont le décolleté que le bloc 4 refusait. Le Mage est un sprite de héros entièrement neuf (B115 : aucun détourage de sa carte de classe), sur la recette des ennemis (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3. Le jeu affiche encore sa carte de classe, `assets/data/classes/mage/mage.png` — [brief](sprites/heros/mage/mage_brief.md) |
| <img src="apercus/sprite_paladin.png" width="128" alt=""> | **paladin** | héros · paladin | 238 × 346 · 2 calques | `sprites/heros/paladin/paladin.aseprite` | livré — **brief validé par le propriétaire le 29/11/2026** ; figure retenue : la variante v2 du tour 3 (graine 513127, l'ornement du tour 2, la cape blanche), **gardée telle quelle par le propriétaire** (29/11/2026) : l'épée en diagonale, le rouge bordeaux et la fente du heaume sans croix restent. Étapes 4 à 6 faites. **Livré sur la grille fine ×1, design et taille validés par le propriétaire le 29/11/2026** (étape 7, à la place du héros, sur la forêt, le donjon et le cimetière), tel quel, au gabarit `heros` (H8 × L5), 330 pixels de haut, après un refus à 268. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9). Le Paladin est un sprite de héros entièrement neuf (B115 : aucun détourage de sa carte de classe), sur la recette des ennemis (B94 : Z-Image Turbo, LoRA elusarca à 0.8, grille fine ×1), prérequis de la mise en scène de la vague 3. Le jeu affiche encore sa carte de classe, `assets/data/classes/paladin/paladin.png` — [brief](sprites/heros/paladin/paladin_brief.md) |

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
| <img src="apercus/decor_dungeon_arene_donjon.png" width="320" alt=""> | **dungeon_arene_donjon** | dungeon · arene | 640 × 360 · 1 calque | `decors/dungeon/arene/dungeon_arene_donjon_detail.aseprite` | — |
| <img src="apercus/decor_dungeon_combat.png" width="320" alt=""> | **dungeon_combat** | dungeon · combat | 640 × 360 · 1 calque | `decors/dungeon/combat/dungeon_combat_detail.aseprite` | refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca, puis retouché ; retenu par le propriétaire le même jour — [brief](decors/dungeon/combat/dungeon_combat_brief.md) |
| <img src="apercus/decor_forest_arene_automne.png" width="320" alt=""> | **forest_arene_automne** | forest · arene | 640 × 360 · 1 calque | `decors/forest/arene/forest_arene_automne_detail.aseprite` | — |
| <img src="apercus/decor_forest_arene_champignons.png" width="320" alt=""> | **forest_arene_champignons** | forest · arene | 640 × 360 · 1 calque | `decors/forest/arene/forest_arene_champignons_detail.aseprite` | — |
| <img src="apercus/decor_forest_arene_pins.png" width="320" alt=""> | **forest_arene_pins** | forest · arene | 640 × 360 · 1 calque | `decors/forest/arene/forest_arene_pins_detail.aseprite` | — |
| <img src="apercus/decor_forest_combat.png" width="320" alt=""> | **forest_combat** | forest · combat | 640 × 360 · 1 calque | `decors/forest/combat/forest_combat_detail.aseprite` | refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca ; retenu par le propriétaire le même jour ; **n'entre pas dans le jeu** : le soir même, la méthode des arènes prend la suite, et la forêt du jeu est [l'arène des pins](../arene/forest_arene_brief.md) (B116, 29/11) — [brief](decors/forest/combat/forest_combat_brief.md) |
| <img src="apercus/decor_graveyard_arene_cimetiere.png" width="320" alt=""> | **graveyard_arene_cimetiere** | graveyard · arene | 640 × 360 · 1 calque | `decors/graveyard/arene/graveyard_arene_cimetiere_detail.aseprite` | — |
| <img src="apercus/decor_graveyard_combat.png" width="320" alt=""> | **graveyard_combat** | graveyard · combat | 640 × 360 · 1 calque | `decors/graveyard/combat/graveyard_combat_detail.aseprite` | refait le 28/11/2026 sur le gabarit de perspective (B111, B112), par Z-Image et elusarca ; retenu par le propriétaire le même jour — [brief](decors/graveyard/combat/graveyard_combat_brief.md) |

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
