# Brief — Le Vide, les statues et la fissure, arène de combat

**État :** **retenu par le propriétaire le 26/12/2026** : le décor (tour 1), puis les statues dans l'ordre des lieux visités (tour 2). Dessiné entièrement par le code (`art_src/tools/decor_vide.py`) ; en jeu depuis la vague 6 des biomes (`0.7.6`) : `assets/data/locations/void/`

Le décor de combat du Vide, le lieu final, en 640 × 360 (B74), dessiné entièrement par le code selon le [workflow des décors](../../../docs/workflow_decor.md). La composition a été validée en maquette le 26/12/2026 (M110, M111).

## 1. Identité

- **Le lieu et l'écran :** le Vide (`void`), le combat, après les Abysses.
- **Ce qu'on comprend au premier regard :** le blanc a tout recouvert. Chaque lieu traversé n'est plus qu'une statue ; sa couleur ne tient plus que dans son ombre, et une fissure noire l'avale. De gauche à droite, les statues suivent l'ordre où le joueur a visité les lieux.
- **D'où vient le sujet :** « la combinaison », choisie sur [la page des variations](../../../../docs/presentations/2026-12-26_decor_vide/index.html). La suite est sur [la page du décor](../../../../docs/presentations/2026-12-26_decor_vide_final/index.html).

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60, le point de fuite au centre.

- **Le milieu est libre.** Le script refuse une statue qui empiète sur la place des ennemis ou du héros. Seules des ombres, plates, y arrivent.
- **Le sol est plus sombre sous le héros,** et assez haut pour passer derrière ses épaules : la cape du Paladin est blanche.
- **La troisième place est la plus cachée.** Elle est décalée à droite du centre, contre la fissure : au milieu, l'ennemi central la couvrirait entièrement. La liche en laisse voir la plus grande partie ; un ennemi très large comme l'ange déchu en cache presque tout, même le visage du crâne. Les quatre autres statues restent visibles. Le quatrième ennemi cache le bas de la fissure.

## 3. Les plans et les objets

13 calques, du fond vers l'avant : le ciel, le sol, la fissure ; puis les cinq ombres, à plat ; puis les cinq statues.

| Lieu | Statue | Ombre |
|:---|:---|:---|
| Enfers | un crâne cornu, tourné vers le héros | rouge |
| Forêt | trois pins, en palmes taillées | verte |
| Cimetière | la façade de l'abbaye, sa rosace | bleue |
| Abysses | un tentacule et ses ventouses | violette |
| Donjon | un pilier, sa frise, sa potence et sa lanterne | orange |

- **La lumière :** le ciel entier, un peu plus forte à gauche. Elle modèle le plâtre ; elle ne donne pas la direction des ombres.
- **Les statues s'effacent par le haut** en éclats qui dérivent vers la fissure. **Leur ombre reste entière :** elle a gardé ce que la statue a perdu, la croix de l'abbaye ou le chapiteau du pilier.
- **Une ombre n'est pas projetée, elle est posée dans l'image,** de son pied à sa pointe. Une vraie projection écrase le bas de la forme : c'est ce qui rendait le crâne illisible.
- **Une ombre a son calque,** séparé de sa statue, avec ses brins qui filent au sol vers la fissure puis y montent, et ses éclats de couleur dans le ciel. C'est l'écart avec la règle « l'ombre dans le calque de l'objet » : il permettra de les animer. Rien n'est animé.

### Les cinq places

Une boucle passe par les cinq lieux, une fois chacun (M21) : il y a toujours cinq statues, et seul leur ordre change. La première boucle est fixe, et c'est le décor par défaut : Forêt, Cimetière, Donjon, Enfers, Abysses. On montre la dernière boucle accomplie (retenu par le propriétaire le 26/12/2026).

- **Une place** (`PLACES`) fixe le milieu de la statue, son pied, sa taille, le penchant de son ombre et le chemin de ses brins. La taille suit la profondeur : les places proches de la fissure sont plus reculées, donc plus petites.
- **Une statue est redessinée à chaque place,** jamais agrandie ni réduite en image. Le tentacule s'enroule, la lanterne pend et les éclats dérivent du côté de la fissure ; le crâne se tourne vers le héros.
- **Les 25 cas sont contrôlés :** chaque statue et son ombre tiennent dans l'image, sans toucher la statue ni l'ombre d'une autre place. Une corne du crâne, aux places 3 et 4, effleure le bord de la fissure.

### Le découpage pour le jeu

`--decoupe <dossier>` écrit de quoi composer n'importe lequel des 120 ordres :

- `fond.png` : le ciel, le sol et la fissure, en 640 × 360 ;
- `<lieu>_<place>_statue.png` et `<lieu>_<place>_ombre.png`, places de 1 à 5 : 50 images rognées à leur contenu. L'ombre contient les brins et les éclats de couleur du lieu ;
- `places.json` : pour chaque image, `at`, le point où poser son coin haut gauche, et `size`.

On pose le fond, puis les cinq ombres de la place 1 à la place 5, puis les cinq statues. L'ordre compte : une ombre posée après une statue passerait devant elle. Les 120 ordres ainsi recomposés sont identiques au rendu du script, au pixel. Un jeu de ces images est dans le dossier `img/pieces/` de la page. Rien n'est codé côté jeu.

## 4. Couleurs et style

Du blanc froid pour le ciel et le sol, un plâtre bleuté pour les statues, une rampe de six tons par ombre, et le noir pour la fissure seule. Pas de brume, pas de tramage, des bords d'ombre nets.

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`) :

| Décor | Élém. de foudre | Golem moine | Liche mineure | Élém. de givre | Chevalier spectral | Âme errante | Squelette | Ange déchu |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| La maquette | 121 | 146 | 165 | 109 | 178 | 107 | 129 | 140 |
| Le tour 1 | 117 | 121 | 171 | 108 | 163 | 104 | 108 | 132 |
| **Le décor, première boucle** | 111 | 97 | 179 | 128 | 203 | 104 | 81 | 165 |
| Le plus bas des cinq ordres mesurés | 97 | 97 | 179 | 120 | 189 | 99 | 81 | 151 |

Les cinq ordres mesurés mettent chaque statue à chaque place.

**La cape du Paladin** a une clarté médiane de 202. Le sol à côté d'elle passe de 235 dans la maquette à 179 : la cape est désormais plus claire que lui.

**Pour les sprites à venir :** une créature blanche se perdrait sur ce sol. Elle se vérifie ici avant d'être validée.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| Maquette | Quatre variations, puis la combinaison des statues et des ombres aspirées | **la combinaison** | — |
| 1 | Le décor : statues redessinées, ombres entières, crâne de face, sol sombre sous le héros | **oui** | — |
| 2 | Cinq places, et les statues dans l'ordre des lieux visités ; le pilier est entier | retenu | Le propriétaire veut voir de gauche à droite les lieux un par un, dans l'ordre de sa partie |

## Les fichiers

Les commandes se lancent depuis `art_src/tools/`.

| Fichier | Rôle |
|:---|:---|
| `void_arene_statues_plan.png` | La maquette validée |
| `void_arene_statues_detail.aseprite`, `void_arene_statues.png` | Le décor, un calque par objet, et son rendu à plat : `python decor_vide.py ../decors/void/arene/void_arene_statues.png --aseprite ../decors/void/arene/void_arene_statues_detail.aseprite`. `--ordre hell,abyss,forest,graveyard,dungeon` change l'ordre |
| [`decor_vide.py`](../../../tools/decor_vide.py) | Le script du décor |
