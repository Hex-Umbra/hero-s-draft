# Essai — des poses repeintes pour le Bouclier du Squelette (12/12/2026)

**La demande du propriétaire :** reprendre le Bouclier du Squelette en poses repeintes, comme son Épée ([récit](essai_animation_squelette.md), B264). Dans la maquette validée (B263), le code découpe le bouclier dans le sprite, le pousse devant le Squelette et le grossit ; le bouclier y reste vu de trois quarts.

**Le cadre :** un essai, sans rien modifier. Le sprite livré, la figure et son masque sont lus, jamais réécrits ; rien ne va dans `assets/`. Les résultats sont dans [`sprites/squelette/tier_2/essai_bouclier/`](../../sprites/squelette/tier_2/essai_bouclier/). **Validé par le propriétaire le 12/12 (B265) :** la construction dans le jeu attend la version de P-56 (B248).

## La réponse, en bref

**La chaîne de l'Épée marche telle quelle**, avec deux différences : la pose du coup montre le bouclier de face, et ce bouclier est gardé sur un calque à part, que le moteur grossit au moment du coup.

- **Le repos redonne le sprite livré à 100 %** (19 791 pixels sur 19 791).
- **76 % des pixels de l'élan et 70 % de ceux du coup sont ceux du sprite livré**, à la même place (13 264 sur 17 445, et 15 301 sur 21 921) : le bouclier est plus grand que l'épée.
- **Les deux poses sont sorties à la première génération.**
- **Ce que le bouclier cachait au repos** (le bord des haillons, le haut de la cuisse) n'est pas dessiné dans la figure : le code laisse le fond, la repeinte l'invente, sans raccord visible.

La maquette animée, à côté de B263 : [`docs/presentations/2026-12-12_squelette_bouclier_poses/`](../../../docs/presentations/2026-12-12_squelette_bouclier_poses/).

## Les décisions du propriétaire

- **12/12 : le bouclier de face, grossi par le code.** Une première pose du coup poussait le bouclier de trois quarts, au bout du bras tendu. Montrée avant ComfyUI, elle est refusée : « Ce que j'attends pour le coup de bouclier c'est surtout de pouvoir voir le bouclier de face et par le code on augmente sa taille quand le coup est donné dans l'animation. »
- **12/12 : la pose de face et son aperçu dans la scène sont montrés, puis acceptés** (« Oui, envoie »). L'accord porte alors sur les poses du code.
- **12/12 : validé** (« Oui, validé »), tel qu'il est dans la maquette : c'est la décision **B265** du [cadrage du bestiaire](../../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1.29). Elle ne vaut que pour le Bouclier du Squelette.

## Les poses

Le script [`creature_squelette_bouclier_poses.py`](../../tools/creature_squelette_bouclier_poses.py) découpe le bras gauche (à droite de l'image) en deux pièces rigides : le haut du bras, qui tourne autour de l'épaule (705, 492), et le bouclier, un ovale de centre (794, 811) et de rayons 118 et 241, déplacé d'un bloc. L'avant-bras, que le bouclier cache au repos, est esquissé d'un trait d'os, du coude au centre du bouclier.

| Pose | Haut du bras | Bouclier | Ce qu'elle montre |
|:---|:---|:---|:---|
| `f0_repos` | 0° | à sa place | Le sprite livré |
| `f1_elan` | 22° | 112 px à gauche, 78 px plus haut, penché de −12° | Le bouclier ramené contre la poitrine |
| `f2_coup` | −25° | 166 px à droite, 89 px plus haut, de face | Le bras tendu, le bouclier poussé devant lui |

Les angles sont en degrés, dans le sens horaire ; les distances, en pixels de la figure (1024 × 1536). **De face, le bouclier est celui de la figure, élargi de 45 %** ; l'encoche que le haut du bras y laisse est comblée par son reflet. Le canevas de chaque pose est élargi de 200 pixels de chaque côté. La zone repeinte est le bras et le bouclier, là où ils étaient et là où ils sont, élargis de 8 pixels. Le script écrit aussi `f2_coup_piece.png`, la place du bouclier de face.

## La grille commune

Chaque image fait 287 × 332, contre 183 × 316 pour le sprite livré : 56 cases de marge de chaque côté, et 320 cases au-dessus du sol. **Le sprite livré est posé à 52 pixels du bord gauche et à 16 pixels du haut de chaque image.**

## Z-Image en img2img

Les réglages sont ceux de l'Épée : Z-Image Turbo, elusarca à 0.8, débruitage 0.55, graine 758126, en 1424 × 1536 (72 s pour l'élan, 70 s pour le coup). Le prompt est celui de la figure retenue ; chaque pose remplace « round shield strapped to its left forearm » et « battle-ready guard stance » par sa phrase :

- `f1_elan` : « pulling a round dark iron shield back tight against its chest with its bent left arm, the shield held close in front of its ribs, the bony left elbow bent, bracing for a shield bash » ;
- `f2_coup` : « bashing with a large round dark iron shield thrust straight out to the side at arm's length with its left arm, the bony left arm fully extended, the forearm bones clearly visible, the round shield seen flat from the front, its whole circular face visible, dented dark iron with a rim and rivets ».

**Ce qui en est sorti :** dans l'élan, un bouclier à rivets devant les côtes, le coude replié ; dans le coup, un bouclier rond vu de face, avec son bord et ses rivets, au bout d'un bras redessiné.

## Dans la maquette

- **Trois calques pour le coup :** le corps, le bras de la pose, et le bouclier de face. `poses_vers_maquette.py` retire le bouclier de la pose d'après `f2_coup_piece.png`, pris deux cases plus large : la repeinte déborde de l'ovale du code. Son centre est en (242, 160) du canevas des poses.
- **Le moteur grossit le bouclier autour de son centre**, de 1 à 1,5 fois sa taille, entre l'atterrissage (0,54 s) et le coup (0,60 s) ; il reste grand jusqu'à 0,80 s, puis revient à sa taille pendant le retour, jusqu'à la fin de la pose (1,05 s).
- **Le Squelette atterrit à gauche du héros**, en (842, 902) au lieu de (992, 818) : le centre du bouclier tombe sur la poitrine du héros. Le héros recule de 18 px vers la droite. La marque ronde de B263 prend la taille du bouclier grossi (66 × 92 au lieu de 60 × 108).

## Rejouer l'essai

Toutes les commandes se lancent depuis `art_src/tools/`. Les fichiers intermédiaires vont dans `.work/squelette_bouclier/`.

```
python creature_squelette_bouclier_poses.py .work/squelette_bouclier/poses
python creature_anim_hybride.py .work/squelette_bouclier/poses ../sprites/squelette/tier_2/essai_bouclier/repeint_z0.55 .work/squelette_bouclier/hyb
python creature_anim_grille.py ../sprites/squelette/tier_2/squelette_masque.png ../../assets/data/enemies/squelette/sprite.png .work/squelette_bouclier/hyb .work/squelette_bouclier/grille --marge-cases 56 --cases-haut 320 --livre-hors-zone .work/squelette_bouclier/poses
python creature_anim_apercu.py .work/squelette_bouclier/hybride .work/squelette_bouclier/grille
```

**Pour repeindre une pose**, on la copie d'abord en `.work/squelette_bouclier/z/<pose>_base.png`, puis :

`python comfy_gen.py .work/squelette_bouclier/z/<pose> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --denoise 0.55 --seed 758126 --nom bouclier_<pose>_d0.55 --size 1424x1536`

Puis `python comfy_masque.py <image repeinte> <pose>_masque.png`. Les images repeintes gardées embarquent leurs réglages (`python comfy_meta.py lire …`).

**Les calques de la maquette** se tirent de la grille par `docs/presentations/2026-12-12_squelette_bouclier_poses/poses_vers_maquette.py`, avec la marge (56), les cases au-dessus du sol (320) et l'action (`bouclier`).

## Les fichiers

Dans [`sprites/squelette/tier_2/essai_bouclier/`](../../sprites/squelette/tier_2/essai_bouclier/) :

| Fichier | Ce que c'est |
|:---|:---|
| `squelette_bouclier_hybride_planche.png` | Le spritesheet, ×1, fond transparent : trois images de 287 × 332 côte à côte |
| `squelette_bouclier_hybride.gif` | Le même, animé |
| `repeint_z0.55/` | Les deux poses repeintes par Z-Image dont l'hybride prend le bras et le bouclier, avec leurs masques |

## Ce qui reste ouvert

- **Les autres gestes :** les poses repeintes sont retenues pour l'Épée (B264) et le Bouclier (B265) du Squelette. Les autres gestes à pièces découpées de B257 à B259 tiennent tant que le propriétaire ne demande pas de les reprendre.
- **Le bouclier grossi cache le héros** de la tête à la taille pendant l'arrêt sur image. Sa taille se règle d'un seul nombre dans la maquette.
- **Grossi, le bouclier a des pixels plus gros** que ceux du reste du sprite, comme le bouclier découpé de B263.
- **Le passage d'une pose à l'autre est sec,** sans image intermédiaire.
- **Le jeu ne lit pas encore de pose,** ni de calque à grossir : c'est une demande à part, comme pour l'Épée.
