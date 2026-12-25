# Brief — Abysses, l'autre côté, arène de combat

**État :** **retenu par le propriétaire le 24/12/2026**, dessiné entièrement par le code (`art_src/tools/decor_autre_cote.py`), avec un œil animé ; ce sont `combat.png` et `combat_anim.png` de `assets/data/locations/abyss/`

Le décor de combat des Abysses, en 640 × 360 (B74), dessiné entièrement par le code selon le [workflow des décors](../../../docs/workflow_decor.md). C'est le premier décor en noir et blanc, et le premier qui bouge (M101, M102).

## 1. Identité

- **Le lieu et l'écran :** les Abysses (`abyss`), le combat.
- **Ce qu'on comprend au premier regard :** les tréfonds, là où tout le monde a peur d'être. Une mer noire et lisse, un œil géant à demi levé sur l'horizon, des tentacules et des stèles gravées.
- **D'où vient le sujet :** « l'autre côté » (M91), choisi sur [quatre maquettes](../../../../docs/presentations/2026-12-23_theme_abysses/index.html). La suite est sur [la page du décor](../../../../docs/presentations/2026-12-24_decor_abysses/index.html) et [celle de l'œil](../../../../docs/presentations/2026-12-24_oeil_abysses/index.html).

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre.

- **La mer est libre et plate** dans la zone des pieds et à la place du héros. Le script refuse un tentacule ou une stèle qui y empiète. La barque du Passeur y a sa place.
- **L'œil est à gauche,** hors de la place du boss : derrière lui, rien de clair ne doit avaler le Reflet, qui est blanc.
- **Le premier plan est sombre,** derrière l'arc des cartes ; l'eau s'éclaire sous les ennemis.

## 3. Les plans et les objets

Du plus lointain au plus proche : le ciel, noir plein ; la mer ; puis, mêlés par profondeur, l'œil, trois îles qui flottent, quatre tentacules et six stèles sur deux files. 16 calques, un par objet, son reflet compris.

- **La lumière :** l'œil est la seule du ciel. Une bande claire, plus haut que l'écran, ne se voit que dans l'eau : c'est elle qui éclaire la mer sous l'arc.
- **La mer est un miroir :** chaque pixel d'eau rend le ciel à la même hauteur au-dessus de l'horizon, décalé par la pente des vagues. De grands ronds partent du héros.
- **Le reflet de l'œil fait la moitié qui lui manque.** Il est plus sombre, et coupé par l'eau.

## 4. Couleurs et style

Noir et blanc, sans exception : 91 gris, une rampe par matière, les blancs réservés à l'œil et aux signes des stèles. Les créatures, le héros et les cartes sont les seuls à avoir de la couleur. Pas d'étoiles, pas de galaxie, pas de brume, pas de tramage.

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`). Le Chevalier spectral n'ira pas aux Abysses : il est la créature la plus sombre du jeu.

| Décor | Élém. de foudre | Golem moine | Liche mineure | Élém. de givre | Chevalier, au centre | Chevalier, au bord |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| La maquette choisie | 80 | 49 | 10 | 67 | 12 | 13 |
| Tour 1, eau bleue | 69 | 40 | 23 | 52 | 28 | 21 |
| Tour 1, eau violette | 66 | 39 | 29 | 46 | 36 | 26 |
| **Le décor** | 71 | 43 | 27 | 53 | 33 | 23 |

**Pour les sprites à venir :** le Tentacule, la créature, se dessine un ton plus clair que ceux du décor. L'Œil errant est un petit de l'œil de l'horizon. Une créature grise se vérifie devant ce décor : la couleur ne l'aidera pas.

## 5. L'œil animé

L'œil **rôde** (M102) : il fixe le héros, regarde à gauche puis à droite, ouvre sa pupille et cligne. La boucle dure 17,6 secondes et ne dépend pas du combat. Tout le reste du décor est immobile.

- **27 poses** de 238 × 112, côte à côte sur une planche : 18 regards, 4 pupilles, 5 paupières. Chacune est un morceau opaque du décor entier, reflet et stèle de devant compris : elle se pose telle quelle, son coin en (68, 6). `regard_0` est l'image fixe ; le script s'arrête si elle en diffère.
- **Le `.json`** donne le cadre, le nom des poses dans l'ordre de la planche, et la boucle : des paires `[pose, durée en ms]`.
- **Dans le jeu :** la planche est repliée, neuf poses par ligne sur trois lignes, une image de 6426 pixels de large dépassant ce qu'un téléphone peut charger. Les rangs des poses ne changent pas ; le cadre et la boucle du `.json` sont recopiés dans `location.json`, chaque nom de pose devenant son rang.
- **Deux gestes ne servent pas à la boucle :** la pupille resserrée (`pupille_35`, `pupille_65`), et les regards au-delà de -24 et de 28. Ils restent sur la planche.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| Idées | Quatre lieux | **l'autre côté** | — |
| 1 | L'arène complète, avec une galaxie et des étoiles, en bleu et en violet | non | Les couleurs font penser à l'espace ; les Abysses sont les tréfonds. Le dessin est gardé |
| 2 | Noir et blanc, le ciel plus noir, les objets plus clairs ; avec ou sans étoiles | **sans étoiles** | L'œil sera animé |
| Œil | Les 27 poses ; il suit le combat, ou il rôde | **il rôde** | — |

Les versions écartées et leur script sont dans [les archives](../../../archives/decors/abyss/arene/2026-12-24_en_couleurs/).

## Les fichiers

Les commandes se lancent depuis `art_src/tools/`.

| Fichier | Rôle |
|:---|:---|
| `abyss_arene_autre_cote_detail.aseprite`, `abyss_arene_autre_cote.png` | Le décor, un calque par objet, et son rendu à plat : `python decor_autre_cote.py ../decors/abyss/arene/abyss_arene_autre_cote.png --aseprite ../decors/abyss/arene/abyss_arene_autre_cote_detail.aseprite` |
| `abyss_arene_autre_cote_oeil.png`, `abyss_arene_autre_cote_oeil.json` | La planche des poses, et la boucle : `python decor_autre_cote_oeil.py ../decors/abyss/arene/abyss_arene_autre_cote_oeil.png ../decors/abyss/arene/abyss_arene_autre_cote_oeil.json` |
| [`decor_autre_cote.py`](../../../tools/decor_autre_cote.py), [`decor_autre_cote_oeil.py`](../../../tools/decor_autre_cote_oeil.py) | Le script du décor, et celui des poses |
