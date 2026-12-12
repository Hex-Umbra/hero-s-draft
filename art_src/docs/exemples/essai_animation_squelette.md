# Essai — des poses repeintes pour l'Épée du Squelette (12/12/2026)

**La question du propriétaire :** plutôt que de découper des bouts du sprite et de les tourner par le code, ce qui se lit mal, peut-on monter quelques poses depuis le sprite, les faire repeindre par ComfyUI (Z-Image et elusarca), et les afficher l'une après l'autre ? L'exemple choisi est l'Épée du Squelette : dans la maquette validée (B263), le code lève l'épée découpée, puis la retourne pour l'abattre.

**Le cadre :** un essai, sans rien modifier. Le sprite livré, la figure et son masque sont lus, jamais réécrits ; rien ne va dans `assets/`. Les résultats sont dans [`sprites/squelette/tier_2/essai_epee/`](../../sprites/squelette/tier_2/essai_epee/). **Validé par le propriétaire le 12/12 (B264) :** la construction dans le jeu attend la version de P-56 (B248).

## La réponse, en bref

**La chaîne du Paladin ([récit](essai_animation_paladin.md)) marche telle quelle pour un geste d'ennemi.** Le corps ne bouge pas, seul le bras droit bouge : hors du bras et de l'épée, chaque image reprend le sprite livré pixel pour pixel (`--livre-hors-zone`).

- **Le repos redonne le sprite livré à 100 %** (19 791 pixels sur 19 791).
- **84 % des pixels de chaque pose sont ceux du sprite livré**, à la même place.
- **L'élan est sorti à la première génération.** Le coup a été remonté deux fois à la demande du propriétaire ; sa pose retenue a demandé deux générations.
- **Une pose se montre au propriétaire avant d'être repeinte** : refusée, elle ne coûte qu'un réglage d'angles.

La maquette animée, à côté de B263 : [`docs/presentations/2026-12-12_squelette_epee_poses/`](../../../docs/presentations/2026-12-12_squelette_epee_poses/).

## Les décisions du propriétaire

- **12/12 : l'essai est concluant, mais le coup doit être vertical.** La première pose du coup finissait la lame en biais, devant les jambes (haut du bras 20°, avant-bras et épée −48°) : « il faudrait que l'épée fasse un vrai coup vertical », la pose finale en bas, comme dans le geste du code de B263. La pose est remontée la lame droite, la pointe en bas (haut du bras 10°, avant-bras −50°, la main et l'épée retournées).
- **12/12 : la tenue de l'épée doit suivre l'élan.** Dans ces deux poses, l'épée était retournée dans la main, la lame sous le poing : « il tient l'épée à l'envers ». Le propriétaire dessine la pose attendue : le bras tendu vers le bas et vers l'avant, l'épée dans son prolongement, le poignet juste au-dessus de la garde. Il demande à voir la pose du code avant son envoi à ComfyUI, puis la valide (« Ok pour moi go envoie »).
- **12/12 : la lame plus couchée, et le Squelette à droite du héros.** Sur un second croquis, la lame part de la main presque à l'horizontale. « Dans l'animation du coup en jeu déplacer le squelette de quelques pixels sur la droite du personnage pour que le bout de la lame du squelette soit sur le joueur au moment du coup. » La pose du code et son aperçu dans la scène sont montrés, puis validés (« Oui, envoie »). Dans la maquette, le Squelette atterrit à (1150, 808) au lieu de (1014, 806) : 136 px plus à droite.
- **12/12 : validé** (« Oui, validé »), tel qu'il est dans la maquette : c'est la décision **B264** du [cadrage du bestiaire](../../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1.29). Elle ne vaut que pour l'Épée du Squelette.

## Les poses

Trois poses, montées depuis `squelette_figure.png` par [`creature_squelette_epee_poses.py`](../../tools/creature_squelette_epee_poses.py). Le canevas reste celui de la figure, 1024 × 1536.

| Pose | Ce qu'elle montre | Haut du bras | Avant-bras | Main et épée | Durée dans le GIF |
|:---|:---|:---|:---|:---|:---|
| `f0_repos` | le sprite livré | 0° | 0° | 0° | 220 ms |
| `f1_elan` | le bras levé, l'épée en travers au-dessus du crâne | 120° | 70° | 70° | 380 ms |
| `f2_coup` | le bras tendu vers le bas, l'épée pointée devant lui, un peu sous l'horizontale | 17° | −45° | −106°, autour de la main | 300 ms |

**Le bras droit (à gauche de l'image) est découpé en trois pièces rigides :** le haut du bras et le coude, qui tournent autour de l'épaule ; l'avant-bras, autour du coude ; la main et l'épée. Pour l'élan, la main et l'épée suivent l'avant-bras, autour du poignet. Pour le coup, elles tournent autour de la main, posée au bout de l'avant-bras : la lame part de la main, devant lui, le pommeau derrière le poignet. **La lame n'est pas dans l'axe de l'avant-bras** (66° contre 45° avec la verticale) et l'avant-bras passe devant la poignée : à angles égaux, la poignée le recouvrait et la repeinte l'avalait. **Cette pose déborde de la figure :** son canevas est élargi de 352 pixels de chaque côté (1728 × 1536).

**Le bras ne cachait que du fond :** rien n'est à esquisser derrière lui, au contraire de la cape du Paladin.

**La zone** de chaque pose est le bras et l'épée, là où ils étaient et là où ils sont, élargis de 8 pixels.

## La grille commune

Une case vaut 4,607 pixels de figure ; la palette est celle du sprite livré, 24 couleurs. Chaque image fait 363 × 332, contre 183 × 316 pour le sprite livré : 94 cases de marge de chaque côté, la place de l'épée abattue, et 320 cases au-dessus du sol, celle de l'épée levée. **Le sprite livré est posé à 90 pixels du bord gauche et à 16 pixels du haut de chaque image.** Pour une marge aussi large, le fond dont `creature_anim_grille.py` entoure la figure est passé de 300 à 600 pixels ; les images déjà sorties n'en changent pas.

## Z-Image en img2img

Chaque pose a été repeinte sous Z-Image Turbo avec elusarca à 0.8, au débruitage 0.55, sur la graine du Squelette (758126), en 1024 × 1536 pour l'élan (61 s) et en 1728 × 1536 pour le coup (86 s). Le prompt est celui de la figure retenue ; chaque pose remplace « holding a heavily rusted sword in its right hand » et « battle-ready guard stance » par sa phrase :

- `f1_elan` : « raising a heavily rusted sword high above its head with its right arm, the right arm lifted up, the blade held across above its skull, about to strike down » ;
- `f2_coup` : « that has just swung a heavily rusted sword downward with its right arm, the bony right arm extended down and outward, the forearm bones clearly visible, the bony right hand gripping the hilt, the long blade held out to the side, pointing away from its body and slightly down ».

**Ce qui en est sorti :**

- **Le bras est redessiné :** le coude plie, la main tient l'épée, les pixels de travers des pièces tournées disparaissent.
- **Le corps n'est presque pas touché** par la repeinte, et l'hybride ne le lui prend de toute façon pas.
- **La rouille sort plus rouge et plus étalée** que sur le sprite livré : sur la figure retenue, le code l'avait ternie avant la grille (voir le [brief](../../sprites/squelette/tier_2/squelette_brief.md)). Il faudrait la ternir de même, ou la retoucher à la main.

## Rejouer l'essai

Toutes les commandes se lancent depuis `art_src/tools/`. Les fichiers intermédiaires vont dans `.work/squelette_epee/`.

```
python creature_squelette_epee_poses.py .work/squelette_epee/poses
python creature_anim_hybride.py .work/squelette_epee/poses ../sprites/squelette/tier_2/essai_epee/repeint_z0.55 .work/squelette_epee/hyb
python creature_anim_grille.py ../sprites/squelette/tier_2/squelette_masque.png ../../assets/data/enemies/squelette/sprite.png .work/squelette_epee/hyb .work/squelette_epee/grille --marge-cases 94 --cases-haut 320 --livre-hors-zone .work/squelette_epee/poses
python creature_anim_apercu.py .work/squelette_epee/hybride .work/squelette_epee/grille
```

**Pour repeindre une pose**, on la copie d'abord en `.work/squelette_epee/z/<pose>_base.png`, puis :

`python comfy_gen.py .work/squelette_epee/z/<pose> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.55 --seed 758126 --nom epee_<pose>_d0.55 --size 1024x1536` (`1728x1536` pour le coup)

Puis `python comfy_masque.py <image repeinte> <pose>_masque.png`. Les images repeintes gardées embarquent leurs réglages (`python comfy_meta.py lire …`).

**Les calques de la maquette** se tirent de la grille par `docs/presentations/2026-12-12_squelette_epee_poses/poses_vers_maquette.py` : le bras au repos, que le moteur retire du corps, et le bras de chaque pose.

## Les fichiers

Dans [`sprites/squelette/tier_2/essai_epee/`](../../sprites/squelette/tier_2/essai_epee/) :

| Fichier | Ce que c'est |
|:---|:---|
| `squelette_epee_hybride_planche.png` | Le spritesheet, ×1, fond transparent : trois images de 363 × 332 côte à côte |
| `squelette_epee_hybride.gif` | Le même, animé |
| `squelette_epee_code_vs_hybride.gif` | Les poses du code et l'hybride, côte à côte |
| `repeint_z0.55/` | Les deux poses repeintes par Z-Image dont l'hybride prend le bras, avec leurs masques |

## Ce qui reste ouvert

- **Les autres gestes :** les poses repeintes sont retenues pour l'Épée du Squelette (B264), puis pour son Bouclier (B265, [récit](essai_animation_squelette_bouclier.md)). Les autres gestes à pièces découpées de B257 à B259 tiennent tant que le propriétaire ne demande pas de les reprendre.
- **L'entaille sur le héros reste verticale** (B263), alors que la lame finit en biais.
- **Le passage d'une pose à l'autre est sec,** sans image intermédiaire. À vitesse réelle, l'entaille du coup le couvre ; au ralenti, il se voit.
- **Le jeu ne lit pas encore de pose,** ni de pièce découpée. Lire une liste de poses et l'instant de chacune, c'est une demande à part.
- **Les poses sont propres au Squelette :** le script sait où sont son épaule, son coude et son poignet. La grille, l'hybride et l'aperçu servent à toute créature.
