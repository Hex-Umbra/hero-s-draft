# Essai — une animation de signature pour le Paladin : le Bouclier sacré (07/12/2026)

**La question du propriétaire :** après le crachat du Slime ([récit](essai_animation_slime.md)), la même chaîne peut-elle animer le lancement d'une signature d'un héros ? L'exemple choisi est le Bouclier sacré du Paladin : il lève son bouclier en l'air. **La lumière sera dessinée par le moteur** : la planche ne montre que le geste.

**Le cadre :** un essai, sans rien modifier. Le sprite livré (`assets/data/classes/paladin/combat.png`), la figure de dos et son masque, la figure de face sont lus, jamais réécrits ; rien ne va dans `assets/`. Les résultats sont dans [`sprites/heros/paladin/dos/essai_bouclier/`](../../sprites/heros/paladin/dos/essai_bouclier/).

## La réponse, en bref

La chaîne du Slime marche pour un héros, avec une différence : **le corps ne bouge pas, seul le bras bouge**. Le Paladin de dos est un sprite fin, que la grille commune ne redonne qu'à 89,6 % : des colonnes décalées d'une fraction de case. L'option `--livre-hors-zone` de [`creature_anim_grille.py`](../../tools/creature_anim_grille.py) règle cela : hors du bras, de l'écu et de la cape qu'ils découvrent, chaque image reprend le sprite livré pixel pour pixel. **Le repos redonne le sprite livré à 100 %** (31 025 pixels sur 31 025), et le corps ne scintille jamais.

La maquette animée de la signature, avec la lumière du moteur : [`docs/presentations/2026-12-07_paladin_bouclier_sacre/`](../../../docs/presentations/2026-12-07_paladin_bouclier_sacre/).

## Les décisions du propriétaire

- **07/12 : l'écu levé « face au ciel »** : la face blanche et la croix pattée tournées vers le ciel, inclinées vers le joueur, plutôt que l'écu vu de dos ou de profil.
- **07/12, après le GIF de la planche hybride : passer à la maquette.**

## Les poses

Cinq poses, montées depuis `paladin_dos_figure.png` par [`creature_paladin_bouclier_poses.py`](../../tools/creature_paladin_bouclier_poses.py). Le canevas est rehaussé de 384 pixels (1024 × 1920), la place de l'écu levé.

| Pose | Ce qu'elle montre | Haut du bras | Avant-bras | Durée |
|:---|:---|:---|:---|:---|
| `f0_repos` | le sprite livré | 0° | 0° | 220 ms |
| `f1_ecarte` | la préparation : le bras s'écarte | 10° | 14° | 200 ms |
| `f2_monte` | le bras monte par le côté, l'écu de profil | 110° | 168° | 90 ms |
| `f3_leve` | l'écu au-dessus de la tête, face au ciel | 166° | 204° | 500 ms |
| `f4_redescend` | le retour | 30° | 26° | 120 ms |

**Le bras est découpé en deux pièces rigides :** l'épaule et le haut du bras, qui tournent autour de l'épaule (pivot en haut de l'épaulière, pour qu'elle reste posée), puis l'avant-bras et le dos de l'écu, autour du coude. De dos, lever le bras par le côté est une rotation dans le plan de l'image.

**Levé, l'écu montre sa face :** elle est découpée dans la figure de face (`paladin_figure.png`), écrasée en hauteur à 58 % (vue en raccourci), inclinée de 8°, et posée au bout de l'avant-bras, la main cachée derrière elle.

**La cape que le bras cachait** est esquissée par le code, à ses trois couleurs : son bord gauche devient une ligne droite, de l'épaule au bas de l'ancien écu. Tout ce qui dépassait à gauche de ce bord (le bras, l'écu, le pan de cape sous lui) est rendu au fond.

**Les premières poses avaient quatre défauts**, corrigés avant la repeinte : le contour fantôme de l'ancien écu, hors du masque, qui guidait Z-Image ; un bord de cape en escalier ; une épaulière qui flottait au-dessus de l'épaule (le pivot était trop bas) ; `f4` coupée au bord de l'image.

## La grille commune

Une case vaut 4,164 pixels de figure ; la palette est celle du sprite livré, 24 couleurs. Chaque image fait 268 × 452, contre 180 × 346 pour le sprite livré : 48 cases de marge de chaque côté, pour le bras écarté, et 440 cases au-dessus du sol, pour l'écu levé. **Le sprite livré est posé à 44 pixels du bord gauche de chaque image, à son bas.**

Le canevas rehaussé a demandé deux corrections de la grille, qui servent à toute créature : elle supposait une pose de la hauteur de la figure (elle tient compte maintenant du rehaussement), et sa marge de fond (`PAD`) passe de 100 à 300 pixels.

## Z-Image en img2img

Chaque pose a été repeinte sous Z-Image Turbo avec elusarca à 0.8, au débruitage 0.55, sur la graine 875394, en 1024 × 1920. Il faut compter une à deux minutes par image. Le prompt est celui de la figure de dos ; chaque pose y ajoute sa phrase, à la place de celle de l'écu :
- `f1_ecarte` : « his left arm drawn slightly away from his body, a white kite shield on his left forearm, its edge visible beside his body, gathering himself before raising it » ;
- `f2_monte` : « his left arm swinging up high to the side, the elbow bent, the white kite shield strapped to his left forearm lifted beside his helmet and seen edge-on » ;
- `f3_leve` : « his left arm raised up above his head, holding his white kite shield high above his helmet toward the sky, the white face of the shield tilted toward the viewer with a deep crimson cross pattee on it and a silver engraved border » ;
- `f4_redescend` : « his left arm coming back down to his side, the white kite shield on his left forearm swinging out beside his body ».

**L'hybride,** par [`creature_anim_hybride.py`](../../tools/creature_anim_hybride.py), ne prend à Z-Image que la zone de chaque pose : le bras, l'écu et la cape découverte, élargis de 14 pixels. Le reste vient du code, puis du sprite livré.

## Rejouer l'essai

Toutes les commandes se lancent depuis `art_src/tools/`. Les fichiers intermédiaires vont dans `.work/paladin_bouclier/`.

```
python creature_paladin_bouclier_poses.py .work/paladin_bouclier/poses
python creature_anim_hybride.py .work/paladin_bouclier/poses ../sprites/heros/paladin/dos/essai_bouclier/repeint_z0.55 .work/paladin_bouclier/hyb
python creature_anim_grille.py ../sprites/heros/paladin/dos/paladin_dos_masque.png ../../assets/data/classes/paladin/combat.png .work/paladin_bouclier/hyb .work/paladin_bouclier/grille --marge-cases 48 --cases-haut 440 --livre-hors-zone .work/paladin_bouclier/poses
python creature_anim_apercu.py .work/paladin_bouclier/hybride .work/paladin_bouclier/grille --echelle 2
```

**Pour repeindre une pose**, on la copie d'abord en `.work/paladin_bouclier/z/<pose>_base.png`, puis :

`python comfy_gen.py .work/paladin_bouclier/z/<pose> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.55 --seed 875394 --nom bouclier_<pose>_d0.55 --size 1024x1920`

Puis `python comfy_masque.py <image repeinte> <pose>_masque.png`. Les images repeintes gardées embarquent leurs réglages (`python comfy_meta.py lire …`).

Les scripts du dépôt ont été rejoués ainsi le 07/12/2026 : ils redonnent, pixel pour pixel, les images de l'essai.

## Les fichiers

Dans [`sprites/heros/paladin/dos/essai_bouclier/`](../../sprites/heros/paladin/dos/essai_bouclier/) :

| Fichier | Ce que c'est |
|:---|:---|
| `paladin_bouclier_code_planche.png`, `paladin_bouclier_hybride_planche.png` | Les deux spritesheets, ×1, fond transparent : cinq images de 268 × 452 côte à côte, le sol au bas |
| `paladin_bouclier_code.gif`, `paladin_bouclier_hybride.gif` | Les mêmes, animés |
| `paladin_bouclier_code_vs_hybride.gif` | Les deux côte à côte |
| `repeint_z0.55/` | Les quatre poses repeintes par Z-Image dont l'hybride prend le bras, avec leurs masques |

## Ce qui reste ouvert

- **Le choix de la version,** et s'il faut une planche pour chaque signature. Rien n'est décidé : c'est un essai.
- **L'écu levé passe au-dessus de la pile du héros** (sa barre de vie et son Armure) : la maquette propose de dessiner le héros devant sa pile le temps de la planche.
- **Le jeu ne lit pas encore de planche,** ni pour un ennemi ni pour un héros, et applique l'Armure à l'appui. Lire une planche, jouer la lumière et attendre l'impact, c'est une demande à part.
- **Les poses sont propres au Paladin :** le script de poses est écrit pour lui. La grille, l'hybride et l'aperçu, eux, servent à toute créature.
