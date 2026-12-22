# Brief — Enfers, sous le soleil noir, arène de combat

**État :** **retenu par le propriétaire le 22/12/2026**, dessiné entièrement par le code (`art_src/tools/decor_soleil_noir.py`) ; pas encore dans `assets/`, la vague 4 l'exporte

Le décor de combat des Enfers, en 640 × 360 (B74), en couleurs libres (B80), dessiné entièrement par le code selon le [workflow des décors](../../../docs/workflow_decor.md). C'est le deuxième lieu naturel de la méthode, après les pins de la Forêt.

## 1. Identité

- **Le lieu et l'écran :** les Enfers (`hell`), le combat.
- **Ce qu'on comprend au premier regard :** un désert de cendre rouge sous une éclipse, où un démon géant est mort et s'enfonce ; des âmes y errent.
- **D'où vient le sujet :** quatre idées en maquette (le soleil noir, la cité noire, le lac gelé, les cercles). Le propriétaire a choisi le soleil noir, en demandant un enfer plus rouge, des os sans arches, la tête d'un démon à demi enterrée et des âmes errantes ; puis plus d'âmes, et le crâne de trois quarts, bien plus enfoncé. Tout est sur [la page du décor](../../../../docs/presentations/2026-12-22_decor_enfers/index.html).

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre.

- **Le sol est libre et plat** dans la zone des pieds et à la place du héros. Le script refuse le crâne, la main, un crâne d'homme ou la côte de gauche qui y empiète.
- **Le crâne est à gauche :** au centre, il cachait le soleil et finissait derrière l'ennemi du milieu.
- **Le premier plan est sombre,** derrière l'arc des cartes ; le sol s'éclaire sous les ennemis.

## 3. Les plans et les objets

Du plus lointain au plus proche : le ciel et son soleil noir ; les montagnes ; le sol ; puis, mêlées par profondeur, 32 âmes, cinq côtes brisées, l'échine et la tête du démon ; sa main à droite ; des crânes d'hommes et deux fémurs aux bords ; la cendre au vent. 46 calques, un par objet, chaque âme comprise.

- **La lumière :** l'éclipse, au fond et au centre. Tout est à contre-jour : un liseré clair borde les os, et les ombres viennent vers nous.
- **Le crâne est un volume** ([`decor_crane.py`](../../../tools/decor_crane.py)) : on le tourne, on le penche, on l'enfonce (`--niveau`). Il est enterré à 67 %, mâchoire comprise ; à 75 %, l'œil le plus proche disparaissait.
- **Les âmes sont du décor :** toujours derrière la zone des pieds, plus petites que les ennemis.

## 4. Couleurs et style

Du rouge sang à l'or pâle pour le ciel, un brun-rouge éteint pour la cendre, de l'ivoire et du brun pour l'os, un gris lilas pour les âmes. 29 couleurs. Pas de tramage, pas de brume, ni lave ni faille : elles sont au Donjon.

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`) :

| Décor | Slime de braise | Ogre | Chevalier déchu | Élémentaire de feu | Bourreau | Démon enchaîné |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| La maquette choisie | 10 | 27 | 53 | 25 | 22 | 22 |
| Le plan, sol rougi | 8 | 18 | 34 | 30 | 22 | 13 |
| Le plan, sol éclairci sous l'arc | 27 | 36 | 68 | 28 | 30 | 34 |
| **Le décor** | 27 | 38 | 62 | 25 | 30 | 33 |

**Pour les sprites à venir :** les âmes du fond sont pâles et lilas. Une créature pâle, comme le Damné, se vérifie devant elles, à la place du centre.

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| Idées | Quatre lieux | **le soleil noir** | À rendre plus rouge, sans arches, avec la tête d'un démon et des âmes |
| Plan | Le ciel rouge, le crâne de face, la main, l'échine, 12 âmes ; le sol éclairci sous l'arc pour le Slime et le Démon | **validé**, deux corrections | Plus d'âmes ; le crâne de trois quarts, enterré à 75 % |
| Décor | Le crâne en volume, 32 âmes à quatre gestes, le sol du fond sans traits d'eau ; trois profondeurs montrées, 57, 67 et 75 % | **validé, à 67 %** | — |

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `hell_arene_soleil_noir_detail.aseprite`, `hell_arene_soleil_noir.png` | Le décor, un calque par objet, et son rendu à plat : `python decor_soleil_noir.py ../decors/hell/arene/hell_arene_soleil_noir.png --aseprite ../decors/hell/arene/hell_arene_soleil_noir_detail.aseprite` |
| `hell_arene_soleil_noir_plan.png` | Le plan validé, agrandi deux fois ; son script est au commit `602577f4` |
| [`decor_soleil_noir.py`](../../../tools/decor_soleil_noir.py), [`decor_crane.py`](../../../tools/decor_crane.py) | Le script du décor, et le crâne en volume |
