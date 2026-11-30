# L'index des gabarits

**Un gabarit est une hauteur et une largeur combinées, sous un nom** (décision du propriétaire du 29/11/2026) : un raccourci pour les tailles logiques, celles qui reviennent. **Il n'enferme rien :** n'importe quelle [hauteur](hauteurs.md) se combine avec n'importe quelle [largeur](largeurs.md), et un brief peut donner un couple libre, `H8 × L5`, plutôt qu'un gabarit. On ajoute un gabarit dès qu'un couple revient.

## Une boîte, pas une déformation

**Une hauteur et une largeur données ensemble forment une boîte, et la créature y tient** (décision du propriétaire du 29/11/2026). Une figure générée garde ses proportions : la grille fine la réduit jusqu'à tenir dans les deux mesures, et la plus contraignante décide. L'autre tombe en dessous de son maximum. `H8 × L5` est une boîte de 330 × 240 pixels : un chevalier élancé y prend ses 330 pixels de haut, une bête trapue s'y arrête à 240 de large. Une mesure seule, `H8` ou `L5`, ne contraint qu'elle.

`creature_grille.py --gabarit <code>` prend la boîte d'un gabarit ; `--taille-h N` et `--taille-l N` en donnent une libre, ensemble ou seules. L'outil dit laquelle des deux a décidé.

## Les gabarits

**Proposés par l'agent et validés par le propriétaire le 29/11/2026.** Chacun est une boîte où tiennent les créatures qui l'ont fait naître.

| Code | Gabarit | Hauteur | Largeur | Pour |
|:---|:---|:---|:---|:---|
| `petite_bete` | petite bête | H2 | L3 | une créature basse et ronde, comme le Slime (136 × 154) |
| `humanoide_moyen` | humanoïde moyen | H6 | L4 | un humanoïde de taille humaine, comme le Gobelin (262 × 190) ou le Squelette (270 × 158) |
| `humanoide_massif` | humanoïde massif | H7 | L7 | un humanoïde large d'épaules ou chargé d'armes, comme l'Orc (290 × 272) |
| `heros` | héros | H8 | L5 | un héros, le plus grand de la scène, comme le Paladin (330 × 230) |
| `bete_large` | bête large | H4 | L7 | un quadrupède ou une bête plus large que haute |
| `colosse` | colosse | H10 | L9 | une créature hors norme, un boss |

`creature_grille.py` lit ce tableau : chaque ligne d'un code, d'un nom, puis d'une hauteur et d'une largeur.

## Les créatures

Les sprites livrés avant les index **gardent leurs mesures** (décision du propriétaire du 29/11/2026) : ils prennent la hauteur et la largeur les plus proches, sans être recalés.

| Créature | Hauteur | Largeur | Mesures réelles | Gabarit |
|:---|:---|:---|:---|:---|
| Slime (`slimes/tier_1/`) | H2 | L2 | 136 × 154 | `petite_bete` |
| Gobelin (`gobelin/tier_1/`) | H6 | L3 | 262 × 190 | `humanoide_moyen` |
| Squelette (`squelette/tier_2/`) | H6 | L2 | 270 × 158 | `humanoide_moyen` |
| Orc (`orc/tier_3/`) | H7 | L6 | 290 × 272 | `humanoide_massif` |
| Kobold (`kobold/tier_1/`) | H7 | L5 | 306 × 249 | — (ses ailes et sa lance le font dépasser `H7`) |
| Paladin (`heros/paladin/`) | H8 | L5 | 330 × 230 | `heros` |
| Mage (`heros/mage/`) | H8 | L5 | 330 × 221 | `heros` |
| Berserker (`heros/berserker/`) | H8 | L5 | 330 × 225 | `heros` |
