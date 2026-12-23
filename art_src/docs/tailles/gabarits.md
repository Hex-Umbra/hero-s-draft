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

Les sprites livrés avant les index avaient d'abord **gardé leurs mesures** (décision du propriétaire du 29/11/2026) : ils prenaient la hauteur et la largeur les plus proches, sans être recalés. **Le 30/11/2026, le propriétaire revient sur cette décision pour les ennemis :** le Slime, le Gobelin, le Kobold, le Squelette et l'Orc repassent à « non livré », et chacun se remet sur la grille à une taille des index. Le Slime, le Gobelin et le Kobold, pour la vague 4, depuis leur figure retenue, sans régénérer ; le Squelette et l'Orc avec leur vague. Les héros, faits au gabarit `heros`, restent livrés. Le tableau ci-dessous donne les mesures d'avant ; chaque ligne se corrige à la nouvelle livraison. **Le tier 1 s'est recalé le même jour sur le Rat, livré à `H1`** : le Slime à `L1`, le Gobelin à `H3`, le Kobold à `H6` ; les gabarits `petite_bete` et `humanoide_moyen` ne les décrivent plus.

| Créature | Hauteur | Largeur | Mesures réelles | Gabarit |
|:---|:---|:---|:---|:---|
| Slime (`slimes/tier_1/`), remis le 30/11/2026 | H1 | L1 | 106 × 120 | — |
| Slime de givre (`slimes/tier_1/`), livré le 30/11/2026 sur les index | H1 | L1 | 113 × 119 | — |
| Slime de braise (`slimes/tier_1/`), livré le 01/12/2026 sur les index | H1 | L1 | 108 × 120 | — |
| Slime d'orage (`slimes/tier_1/`), livré le 01/12/2026 sur les index | H1 | L1 | 120 × 105 | — |
| Araignée venimeuse (`araignee/tier_1/`), reprise et livrée le 02/12/2026 sur les index | H3 | L3 | 182 × 179 | — |
| Corbeau charognard (`corbeau/tier_1/`), livré le 01/12/2026 sur les index | H3 | L3 | 180 × 188 | — |
| Gobelin (`gobelin/tier_1/`), remis le 30/11/2026 | H3 | L1 | 180 × 130 | — |
| Squelette (`squelette/tier_2/`), livré le 02/12/2026 sur les index | H7 | L3 | 300 × 175 | — |
| Orc (`orc/tier_3/`), livré le 04/12/2026 sur les index | H8 | L7 | 330 × 310 | — |
| Squelette faucheuse (`squelette/tier_3/`), refaite et livrée le 04/12/2026 sur les index | H9 | L4 | 360 × 216 | — |
| Ogre bourrin (`ogre/tier_3/`), livré le 04/12/2026 sur les index | H8 | L6 | 330 × 257, dans une boîte `H8 × L9` | — |
| Gargouille animée (`golem/tier_3/`), deux sprites, de pierre et éveillée, livrés le 04/12/2026 sur les index | H7 | L4 | 300 × 201 et 300 × 214, socle compris, dans une boîte `H7 × L9` | — |
| Chevalier déchu (`chevalier/tier_3/`), livré le 04/12/2026 sur les index | H8 | L2 | 330 × 141, dans une boîte `H8 × L6` | — |
| Chevalier spectral (`chevalier/tier_4/`), livré le 07/12/2026 sur les index, sans la flamme du col | H8 | L3 | 330 × 185, dans une boîte `H8 × L6` | — |
| Chaman orc (`orc/tier_4/`), livré le 07/12/2026 sur les index | H8 | L4 | 330 × 214, dans une boîte `H8 × L6` | — |
| Élémentaire de feu (`elementaire/tier_4/`), livré le 07/12/2026 sur les index, sans jambes | H8 | L4 | 330 × 198, dans une boîte `H8 × L7` | — |
| Élémentaire de givre (`elementaire/tier_4/`), livré le 07/12/2026 sur les index | H8 | L5 | 330 × 239, dans une boîte `H8 × L8` | — |
| Élémentaire de foudre (`elementaire/tier_4/`), livré le 07/12/2026 sur les index | H8 | L5 | 330 × 228, dans une boîte `H8 × L8` | — |
| Docteur de la peste (`peste/tier_4/`), livré le 07/12/2026 sur les index | H7 | L2 | 300 × 144, dans une boîte `H7 × L5` | — |
| Nécromancien novice (`necromancien/tier_3/`), livré le 05/12/2026 sur les index | H7 | L3 | 300 × 186, dans une boîte `H7 × L5` | — |
| Sorcière des marais (`sorciere/tier_3/`), livrée le 05/12/2026 sur les index | H8 | L4 | 330 × 219, dans une boîte `H8 × L5` | — |
| Rat (`rat/tier_1/`), livré le 30/11/2026 sur les index | H1 | L1 | 120 × 89, dans une boîte `H1 × L2` | — |
| Kobold (`kobold/tier_1/`), remis le 30/11/2026 | H6 | L4 | 270 × 219 | — |
| Rat alpha (`rat/tier_2/`), livré le 01/12/2026 sur les index | H3 | L2 | 180 × 154, dans une boîte `H3 × L4` | — |
| Zombie enragé (`zombie/tier_2/`), livré le 01/12/2026 sur les index | H6 | L3 | 270 × 180 | `humanoide_moyen` |
| Loup des ombres (`loup/tier_2/`), livré le 01/12/2026 sur les index | H5 | L1 | 240 × 95, dans une boîte `H5 × L5` | — |
| Golem d'argile (`golem/tier_2/`), livré le 01/12/2026 sur les index | H6 | L3 | 270 × 192, dans une boîte `H6 × L6` | — |
| Voleur des cryptes (`voleur/tier_2/`), livré le 02/12/2026 sur les index | H6 | L4 | 270 × 209, dans une boîte `H6 × L6` | — |
| Harpie (`harpie/tier_2/`), livrée le 02/12/2026 sur les index | H4 | L3 | 210 × 176, dans une boîte `H4 × L5` | — |
| Coffre mimique (`coffre_mimique/tier_1/`), livré le 21/12/2026 sur les index | H2 | L3 | 150 × 167 | `petite_bete` |
| Diablotin (`diablotin/tier_1/`), livré le 22/12/2026 sur les index | H3 | L3 | 180 × 161, cornes comprises | — |
| Damné (`damne/tier_1/`), livré le 22/12/2026 sur les index | H4 | L4 | 210 × 206, bras levés et tas de cendre compris | — |
| Chien des enfers (`chien_enfers/tier_2/`), livré le 22/12/2026 sur les index | H5 | L5 | 240 × 215, oreilles et queue comprises | — |
| Fondeur (`fondeur/tier_2/`), livré le 22/12/2026 sur les index | H5 | L4 | 240 × 208, le manche de la louche compris | — |
| Tourmenteur (`tourmenteur/tier_3/`), livré le 22/12/2026 sur les index | H8 | L4 | 330 × 183, les lanières du fouet comprises | — |
| Ange déchu (`ange_dechu/tier_4/`), livré le 22/12/2026 sur les index | H9 | L9 | 360 × 335, les ailes et la lance comprises | — |
| Archer (`archer/tier_2/`), livré le 21/12/2026 sur les index | H6 | L6 | 270 × 160 | — |
| Mère des araignées (`araignee/boss/`), livrée le 15/12/2026, hors de l'échelle : 640 pixels de large | — | — | 384 × 639 | — |
| Couvée (`araignee/boss/`), les œufs de la Mère, trois sprites livrés le 16/12/2026, hors de l'échelle : la même réduction pour les trois | — | — | 77 × 126, 91 × 149 et 94 × 174, à 3, 4 et 5 œufs | — |
| Roi des slimes (`slimes/boss/`), livré le 16/12/2026, hors de l'échelle : 620 pixels de large | — | — | 387 × 619 | — |
| Seigneur cornu (`seigneur_cornu/boss/`), livré le 16/12/2026, hors de l'échelle : 464 pixels de haut | — | — | 464 × 451 | — |
| Cerbère (`cerbere/boss/`), livré le 23/12/2026, hors de l'échelle : 464 pixels de haut | — | — | 464 × 497, les trois têtes comprises | — |
| Juge des damnés (`juge_damnes/boss/`), livré le 23/12/2026, hors de l'échelle : 464 pixels de haut | — | — | 464 × 340, le trône compris | — |
| Marchand d'âmes (`marchand_ames/boss/`), livré le 23/12/2026, hors de l'échelle : 464 pixels de haut | — | — | 464 × 266 | — |
| Paladin (`heros/paladin/`) | H8 | L5 | 330 × 230 | `heros` |
| Mage (`heros/mage/`) | H8 | L5 | 330 × 221 | `heros` |
| Berserker (`heros/berserker/`) | H8 | L5 | 330 × 225 | `heros` |
