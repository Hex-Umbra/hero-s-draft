# Essai — une animation d'attaque pour le Slime (06 et 07/12/2026)

**La question du propriétaire :** Z-Image Turbo et elusarca peuvent-ils produire la planche d'animation (le spritesheet) d'un sprite déjà livré ? L'exemple choisi est le Slime : une attaque où il projette un bout de morve sur le joueur. **La morve elle-même sera une particule produite par le moteur** : la planche ne montre que le corps.

**Le cadre :** un essai, sans rien modifier. Le sprite livré, sa figure et son masque sont lus, jamais réécrits ; rien ne va dans `assets/`. Les résultats sont dans [`sprites/slimes/tier_1/essai_attaque/`](../../sprites/slimes/tier_1/essai_attaque/).

## La réponse, en bref

**Z-Image ne sait pas animer un sprite seul.** Il génère des images une à une, sans notion de suite ni d'identité à garder d'une image à l'autre. À partir d'une pose qu'on lui donne, en img2img, il suit très bien la silhouette, mais retouche toute la matière à chaque image : l'animation scintillerait.

**Ce qui marche, c'est une chaîne en trois temps :**
1. **les poses clés par le code**, en déformant la figure retenue ;
2. **Z-Image pour la seule matière neuve** (ici la boule), choisie par un humain ;
3. **la mise sur la grille à échelle fixe**, sur la palette du sprite livré.

Pour un slime, l'étape 2 est presque facultative : une retouche de la boule à la main dans Aseprite donnerait le même gain. Elle vaudrait davantage pour une créature dont l'attaque fait apparaître beaucoup de matière nouvelle, comme un bras qui frappe ou une gueule qui s'ouvre.

## Les décisions du propriétaire

- **06/12 : la morve part d'une bosse au sommet**, et non d'une bouche qui s'ouvre. Le brief fixe le Slime sans bouche (26/11/2026), et la bosse le garde tel quel.
- **07/12, après le premier GIF :**
  - il descend plus bas en se tassant ;
  - il monte plus haut et plus étroit pour lâcher la boule ;
  - **il ferme les yeux quand il est en bas**, pour montrer la préparation.
- **07/12 : l'hybride**, c'est-à-dire le corps du code et la boule de Z-Image.

## Les poses

Six poses, déformées depuis `slime_figure.png` par [`creature_slime_attaque_poses.py`](../../tools/creature_slime_attaque_poses.py). Le canevas est élargi de 104 pixels de chaque côté, car la pose tassée dépasse les 1024 pixels de la figure.

| Pose | Ce qu'elle montre | Largeur × hauteur | En plus | Durée |
|:---|:---|:---|:---|:---|
| `f0_repos` | le sprite livré | 100 % × 100 % | — | 220 ms |
| `f1_tasse` | la préparation | 120 % × 72 % | les yeux fermés : chaque œil recouvert de gelée, barré d'un trait d'une case | 240 ms |
| `f2_bosse` | la bosse naît | 92 % × 110 % | une petite boule posée sur le haut | 90 ms |
| `f3_etire` | la boule va partir | 82 % × 124 % | la boule sur un col qui s'évase en touchant le dôme | 110 ms |
| `f4_lache` | la boule est partie | 107 % × 90 % | un petit creux au sommet | 90 ms |
| `f5_rebond` | le retour | 98 % × 104 % | — | 130 ms |

La boucle dure 1,48 s, en comptant les 600 ms de repos que le GIF met devant. Entre `f3_etire` et `f4_lache`, la boule disparaît : c'est là que le moteur lance la particule.

**La boule, construite par le code,** est le haut du dôme, au-dessus des yeux, réduit dans un disque. Elle garde donc son reflet, sa couleur et son trait du haut ; le trait du reste est refait autour d'elle et de son col. **Un premier essai, une simple déformation qui étirait le haut du dôme vers le haut, donnait un cône**, puis une antenne avec un col étroit : une bosse ne s'obtient pas en étirant, il faut ajouter de la matière.

## La grille commune

[`creature_anim_grille.py`](../../tools/creature_anim_grille.py) met chaque pose sur la grille fine ×1. `creature_grille.py` ne convient pas : il ajuste chaque figure à sa boîte, et réduirait une pose étirée plus que les autres.

Ici, **l'échelle et l'ancrage sont ceux du repos, les mêmes pour toutes les poses** : une case vaut 7,368 pixels de figure. **La palette est celle du sprite livré** : 24 couleurs, aucune nouvelle.

**La pose de repos redonne le sprite livré à 99,1 %** : 12 610 pixels identiques sur 12 720. Chaque image fait 148 × 172, contre 128 × 122 pour le sprite livré : la place de l'écrasement et de l'étirement.

## Z-Image en img2img

Chaque pose a été repeinte sous Z-Image Turbo avec elusarca à 0.8, sur la graine du Slime (617365), à deux débruitages, 0.40 puis 0.55. Il faut compter une minute par image sous ComfyUI 0.47.3. Puis chaque image repeinte passe par le masque BiRefNet et par la même grille.

Le prompt est celui du brief, sans les poids. Après « front view, facing the viewer », chaque pose ajoute sa phrase :
- `f1_tasse` : « squashed very flat, both eyes shut tight as two short dark lines, gathering itself » ;
- `f2_bosse` : « a small round lump of slime bulging out of the top of its head » ;
- `f3_etire` : « stretched very tall and narrow, a round ball of slime pushed out of the top of its head on a short narrow neck, about to be flung » ;
- `f4_lache` : « squashed down after flinging a lump of slime, a small dent on top of its head » ;
- `f0_repos` et `f5_rebond` : « sitting still ».

**Ce qui en est sorti :**
- **La silhouette est respectée** aux deux débruitages, tout comme les yeux fermés.
- **La boule y gagne :** à 0.55, elle a un reflet en haut à gauche et un bas sombre, un vrai volume.
- **Le corps change à chaque image :** Z-Image le retouche autrement à chaque fois. Même la pose de repos ne redonne plus le sprite livré : **68,4 % de ses pixels changent à 0.40, 73,8 % à 0.55**, contre 1,4 % pour le code. À 0.55, des taches apparaissent dans la gelée et les yeux se cernent. L'animation scintillerait, et le passage du repos à l'attaque se verrait en jeu.

**L'hybride,** par [`creature_anim_hybride.py`](../../tools/creature_anim_hybride.py), ne prend à Z-Image 0.55 que la zone de la boule et de son col. Le script de poses écrit cette zone dans `<pose>_zone.png`, élargie de 16 pixels pour prendre le trait, et jamais plus bas que 16 pixels sous le haut du corps. Le corps reste celui du code : aucun scintillement, aucun raccord visible. **Le gain est réel, mais modeste à la taille du jeu :** la boule n'y fait qu'une vingtaine de pixels de large.

## Rejouer l'essai

Toutes les commandes se lancent depuis `art_src/tools/`. Les fichiers intermédiaires vont dans `.work/slime_attaque/`.

```
python creature_slime_attaque_poses.py .work/slime_attaque/poses
python creature_anim_grille.py ../sprites/slimes/tier_1/slime_masque.png ../../assets/data/enemies/slime/sprite.png .work/slime_attaque/poses .work/slime_attaque/grille_code
python creature_anim_hybride.py .work/slime_attaque/poses ../sprites/slimes/tier_1/essai_attaque/repeint_z0.55 .work/slime_attaque/hyb
python creature_anim_grille.py ../sprites/slimes/tier_1/slime_masque.png ../../assets/data/enemies/slime/sprite.png .work/slime_attaque/hyb .work/slime_attaque/grille_hyb
python creature_anim_apercu.py .work/slime_attaque/hybride .work/slime_attaque/grille_hyb
python creature_anim_apercu.py .work/slime_attaque/code_vs_hybride .work/slime_attaque/grille_code .work/slime_attaque/grille_hyb
```

**Pour repeindre une pose**, on la copie d'abord en `.work/slime_attaque/z/<pose>_base.png`, puis :

`python comfy_gen.py .work/slime_attaque/z/<pose> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.55 --seed 617365 --nom anim2_<pose> --size 1232x1536`

Puis `python comfy_masque.py <image repeinte> <pose>_masque.png`. Les deux images repeintes gardées embarquent leurs réglages (`python comfy_meta.py lire …`).

Les scripts du dépôt ont été rejoués ainsi le 07/12/2026. Ils redonnent, pixel pour pixel, les images de l'essai : celles du code, de l'hybride et de Z-Image 0.55.

## Les fichiers

Dans [`sprites/slimes/tier_1/essai_attaque/`](../../sprites/slimes/tier_1/essai_attaque/) :

| Fichier | Ce que c'est |
|:---|:---|
| `slime_attaque_code_planche.png`, `slime_attaque_hybride_planche.png` | Les deux spritesheets, ×1, fond transparent : six images de 148 × 172 côte à côte, le sol à 12 pixels du bas |
| `slime_attaque_code.gif`, `slime_attaque_hybride.gif` | Les mêmes, animés, ×4 |
| `slime_attaque_code_vs_hybride.gif` | Les deux côte à côte |
| `slime_attaque_comparaison_code_z04_z055.gif`, `…_x4.png` | Le code, Z-Image 0.40 et Z-Image 0.55, côte à côte et sur une planche |
| `repeint_z0.55/` | Les deux poses repeintes par Z-Image dont l'hybride prend la boule, avec leurs masques |

## Ce qui reste ouvert

- **Le choix de la version,** et s'il faut une planche d'attaque pour chaque créature. Rien n'est décidé : c'est un essai.
- **La place sur l'arc :** tassé, le Slime fait 148 pixels de large, contre 128 pour son sprite. Il pourrait toucher son voisin le temps d'une image. À contrôler dans l'arc (`creature_arc.py`) avant toute livraison.
- **Le jeu ne lit pas encore de planche :** il charge un `sprite.png` fixe. Lire une planche dans Flame, la jouer à l'attaque et lancer la particule au bon moment, c'est une demande à part.
- **Les poses sont propres au Slime :** le script de poses est écrit pour lui, comme `creature_<nom>_pose.py` pour les guides. La grille, l'hybride et l'aperçu, eux, servent à toute créature.
