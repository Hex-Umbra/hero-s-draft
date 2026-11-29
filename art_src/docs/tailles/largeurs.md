# L'index des largeurs

**La largeur d'une créature se donne par une taille de 1 à 10, `L1` à `L10`** (décision du propriétaire du 29/11/2026) : sa largeur à l'écran, en pixels de 1080p, de son pixel le plus à gauche au plus à droite, arme, ailes et queue comprises. Elle se combine avec une [hauteur](hauteurs.md), librement ou par un [gabarit](gabarits.md) ; le brief la donne au bloc 2, et la grille fine la lit (`creature_grille.py --taille-l N`).

**La même échelle que les hauteurs** (décision du propriétaire du 29/11/2026) : par pas de 30 pixels, `L8` à 330.

| Taille | Largeur |
|:---|:---|
| 1 | 120 |
| 2 | 150 |
| 3 | 180 |
| 4 | 210 |
| 5 | 240 |
| 6 | 270 |
| 7 | 300 |
| 8 | 330 |
| 9 | 360 |
| 10 | 390 |

`creature_grille.py` lit ce tableau : chaque ligne d'une taille, puis d'une largeur. On ne change une largeur qu'ici.

**Une créature large serre ses voisines sur l'arc :** au-delà d'environ `L7`, elle peut toucher celles des places d'à côté ; cela se juge dans l'arc (étape 7). **Une largeur hors de l'échelle reste possible** avec `--largeur L`, pour un cas que le propriétaire décide ; elle s'écrit au brief, avec sa raison.
