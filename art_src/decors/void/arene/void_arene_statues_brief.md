# Brief — Le Vide, les statues et la fissure, arène de combat

**État :** **retenu par le propriétaire le 26/12/2026**, dessiné entièrement par le code (`art_src/tools/decor_vide.py`) ; pas encore exporté dans le jeu

Le décor de combat du Vide, le lieu final, en 640 × 360 (B74), dessiné entièrement par le code selon le [workflow des décors](../../../docs/workflow_decor.md). La composition a été validée en maquette le 26/12/2026 (M110, M111).

## 1. Identité

- **Le lieu et l'écran :** le Vide (`void`), le combat, après les Abysses.
- **Ce qu'on comprend au premier regard :** le blanc a tout recouvert. Chaque lieu traversé n'est plus qu'une statue ; sa couleur ne tient plus que dans son ombre, et une fissure noire l'avale.
- **D'où vient le sujet :** « la combinaison », choisie sur [la page des variations](../../../../docs/presentations/2026-12-26_decor_vide/index.html). La suite est sur [la page du décor](../../../../docs/presentations/2026-12-26_decor_vide_final/index.html).

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60, le point de fuite au centre.

- **Le milieu est libre.** Le script refuse une statue qui empiète sur la place des ennemis ou du héros. Seules des ombres, plates, y arrivent.
- **Le sol est plus sombre sous le héros,** et assez haut pour passer derrière ses épaules : la cape du Paladin est blanche.
- **L'ennemi du centre cache la rosace bleue,** et le quatrième, le bas de la fissure. C'était déjà vrai de la maquette.

## 3. Les plans et les objets

18 calques, du fond vers l'avant : le ciel, le sol, la fissure, les éclats de couleur ; puis les sept ombres, à plat ; puis les sept statues.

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
- **Une ombre a son calque,** séparé de sa statue, avec ses brins qui filent au sol vers la fissure puis y montent. C'est l'écart avec la règle « l'ombre dans le calque de l'objet » : il permettra de les animer. Rien n'est animé.

## 4. Couleurs et style

Du blanc froid pour le ciel et le sol, un plâtre bleuté pour les statues, une rampe de six tons par ombre, et le noir pour la fissure seule. Pas de brume, pas de tramage, des bords d'ombre nets.

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`) :

| Décor | Élém. de foudre | Golem moine | Liche mineure | Élém. de givre | Chevalier spectral | Âme errante | Squelette | Ange déchu |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| La maquette | 121 | 146 | 165 | 109 | 178 | 107 | 129 | 140 |
| **Le décor** | 117 | 121 | 171 | 108 | 163 | 104 | 108 | 132 |

**La cape du Paladin** a une clarté médiane de 202. Le sol à côté d'elle passe de 235 dans la maquette à 179 : la cape est désormais plus claire que lui.

**Pour les sprites à venir :** une créature blanche se perdrait sur ce sol. Elle se vérifie ici avant d'être validée.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| Maquette | Quatre variations, puis la combinaison des statues et des ombres aspirées | **la combinaison** | — |
| 1 | Le décor : statues redessinées, ombres entières, crâne de face, sol sombre sous le héros | **oui** | — |

## Les fichiers

Les commandes se lancent depuis `art_src/tools/`.

| Fichier | Rôle |
|:---|:---|
| `void_arene_statues_plan.png` | La maquette validée |
| `void_arene_statues_detail.aseprite`, `void_arene_statues.png` | Le décor, un calque par objet, et son rendu à plat : `python decor_vide.py ../decors/void/arene/void_arene_statues.png --aseprite ../decors/void/arene/void_arene_statues_detail.aseprite` |
| [`decor_vide.py`](../../../tools/decor_vide.py) | Le script du décor |
