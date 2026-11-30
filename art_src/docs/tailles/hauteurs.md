# L'index des hauteurs

**La hauteur d'une créature se donne par une taille de 1 à 10, `H1` à `H10`** (décision du propriétaire du 29/11/2026, sur le Paladin) : sa hauteur à l'écran, en pixels de 1080p, de son pixel le plus haut au plus bas, arme levée, oreilles et ailes comprises. Elle se combine avec une [largeur](largeurs.md), librement ou par un [gabarit](gabarits.md) ; le brief la donne au bloc 2, et la grille fine la lit (`creature_grille.py --taille-h N`, étape 6 du [workflow des créatures](../workflow_creature.md)).

Par pas de 30 pixels, `H8` à 330 : celle du Paladin.

| Taille | Hauteur |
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

`creature_grille.py` lit ce tableau : chaque ligne d'une taille, puis d'une hauteur. On ne change une hauteur qu'ici.

**Toutes les hauteurs tiennent au centre de l'arc :** entre les pieds de la place du centre et la barre du haut, une fois la barre de PV posée, il reste environ 440 pixels (B93). **Une hauteur hors de l'échelle reste possible** avec `--hauteur H`, pour un cas que le propriétaire décide ; elle s'écrit au brief, avec sa raison.
