# Rapport du journal de run — trois runs de debug, 06/12/2026

> **Ce que c'est** : le bilan de trois runs jouées par le propriétaire le 06/12/2026, une par héros, mesurées par le journal de run (branche `feat/journal-de-run`). C'est une matière pour le cadrage de la [vague 7, la difficulté](../chantiers/chantier_bestiaire/vague_7_difficulte.md) : sa fiche demande, en prérequis, ce que le propriétaire a ressenti acte par acte. **Rien ici n'est décidé.** Les questions de la §7 sont posées au cadrage, et ne sont pas tranchées.
>
> **Sources** : les fichiers `run_journal/run_2026-12-06_*.jsonl` et la fiche `run_journal/enregistrements.md`, qui décrit chaque enregistrement et ses trous. Ce dossier est ignoré par git : il n'existe que sur le poste du propriétaire. Les runs ont été jouées sur le build web de debug, qui n'écrit le journal que dans la console du navigateur. Les exports de la console ont été fusionnés, et les doublons vérifiés identiques.
>
> **Les verdicts** (🟢 dans la cible, 🟠 dans la marge, 🔴 hors cible) ont été recalculés hors du jeu, avec `tool/run_journal/difficulty_targets.json` et la même règle que `DifficultyTargets.verdict`. Le build web ne lit pas ce fichier : ses `act_end` ont des verdicts à `null`.

## En bref

1. **Les actes 1 et 2 sont trop faciles pour les trois héros.** Le héros met environ 5 à 7 fois plus de tours à mourir qu'à tuer, alors que la cible va de 2 à 4. À l'acte 1, les combats normaux tombent en 1 à 1,4 tour, et dans au moins un combat sur deux l'ennemi meurt avant d'agir. Seul l'acte 2 du Mage s'approche des cibles.
2. **Des actes 3 à 5, les combats normaux sont dans la cible, mais les élites restent trop courtes**, souvent 1 ou 2 tours pour une cible de 3 à 6. L'usure est basse ou négative : les soins du héros couvrent les dégâts reçus.
3. **La mort arrive d'un coup, et non au bout d'une usure.** L'acte qui précède la mort est dans la cible ou trop facile. Puis, en un seul tour, les ennemis lui infligent des dégâts bruts égaux à 40 à 112 % de ses PV max. Les trois runs meurent ainsi, à l'acte 6 (Paladin), à l'acte 7 (Berserker) et à l'acte 4 (Mage).
4. **L'acte 6 cumule trois changements**, d'après le code : le tier 2 se débloque, le boss passe à deux places et chacun de ses ennemis reçoit le ×3 du boss, et les combats normaux montent à 6 places. Les deux runs qui ont atteint l'acte 6 y ont trouvé un boss à deux ennemis, dont un du tier 2.
5. **Le rapport de puissance ne voit qu'une partie du héros.** La Puissance y compte dix fois plus qu'un PV max, et la Maîtrise et le Critique n'y comptent pas. Il ne change que le budget du combat, et non les PV ou les dégâts des ennemis.
6. **Le Mage, un « canon de verre » de 60 PV, s'effondre à l'acte 4**, que les deux autres héros ont passé sans difficulté. Les cibles étant les mêmes pour tous les héros, le Mage est présenté à part.

## 1. Les runs mesurées

| # | Héros, passif | PV max au départ | Actes joués | Fin | Événements |
|:-:|:---|:-:|:-:|:---|:-:|
| 1 | Paladin, `regen_armor` | 100 | 1 à 6 | mort contre le boss de l'acte 6 | 479 (il manque les n° 400 à 408) |
| 2 | Berserker, `rage` | 80 | 1 à 7 | mort à la seconde élite de l'acte 7 | 439 |
| 4 | Mage, `channeling` | 60 | 1 à 4 | mort à la seconde élite de l'acte 4 | 274 |

La run n° 3, une première run Mage, a été interrompue à l'acte 1 : le serveur du jeu s'est arrêté pendant la mise en veille du PC. Elle n'entre dans aucun tableau de ce rapport.

## 2. Comment lire les chiffres

- **Ratio tours pour mourir / tours pour tuer** (`kill_death_ratio`) : le nombre de tours que le héros mettrait à mourir, divisé par le nombre de tours qu'il met à tuer, d'après les dégâts moyens par tour de chaque camp. Il ne lit que les coups bruts des ennemis (`enemyRaw`). Le combat n'est pas compté si l'ennemi n'a pas agi.
- **Usure** (`wear`) : vérifiée dans `act_report_rules.dart`, elle vaut `(hpLost − healed) / heroMaxHp`. C'est donc un **bilan net**, qui devient négatif quand le héros regagne plus de PV qu'il n'en perd. `hpLost` compte toute baisse de PV du héros, **y compris les PV payés pour jouer une carte** (`consumeResource`).
- **Les boss sont présentés à part, à titre indicatif** (§4). Les vrais boss ne sont pas encore faits : ils viendront avec la version `0.7.0` du chantier du bestiaire. D'ici là, la place de boss est tenue par une créature ordinaire, avec ×3 en PV et en dégâts.
- **Le Berserker n'a jamais d'Armure**, et certaines de ses cartes se paient en PV. Le critère d'Armure absorbée ne s'applique donc pas à lui, et son usure est donnée de trois façons (§5.7).
- **Le Mage est une classe « canon de verre »**, d'après le propriétaire : sa défense est plus faible, surtout avec ce premier passif. Les cibles, les mêmes pour tous les héros, ne tiennent pas compte de cette différence de conception (§5.6).
- **Le dernier acte de chaque run est partiel** : il s'arrête au combat de la mort, et ce combat compte dans ses moyennes. Le combat de la mort donne une usure de 100 % : c'est la cellule boss du Paladin à l'acte 6 (§4) et la cellule élite du Berserker à l'acte 7.
- **« Ennemi n'a pas agi »** (`never_acted`) compte les victoires obtenues avant le premier tour ennemi.

## 3. Acte par acte, hors boss

Cibles : ratio 2 à 4 ; tours 2 à 4 en combat normal et 3 à 6 en élite ; « n'a pas agi » 10 % au plus ; usure 5 à 15 % en combat normal et 15 à 30 % en élite ; Armure absorbée 70 % au plus ; puissance 0,9 à 1,2.

### Paladin (100 PV au départ, 120 à 128 en fin de run)

| Acte | Ratio | Tours combat | Tours élite | N'a pas agi | Usure combat | Usure élite | Armure absorbée | Puissance |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 7,22 🔴 | 1,4 🔴 | 1,0 🔴 | 63 % 🔴 | 0,2 % 🔴 | 0 % 🔴 | 70 % 🟢 | 1,11 🟢 |
| 2 | 5,94 🔴 | 2,5 🟢 | 1,5 🔴 | 20 % 🔴 | −2 % 🔴 | −4 % 🔴 | 70 % 🟠 | 0,94 🟢 |
| 3 | 2,83 🟢 | 2,0 🟢 | 3,0 🟢 | 0 % 🟢 | 7,7 % 🟢 | 4,5 % 🔴 | 54 % 🟢 | 0,99 🟢 |
| 4 | 2,13 🟢 | 2,7 🟢 | 2,5 🟠 | 0 % 🟢 | 3,6 % 🟠 | 0 % 🔴 | 65 % 🟢 | 1,05 🟢 |
| 5 | 1,81 🟠 | 2,3 🟢 | 3,5 🟢 | 17 % 🔴 | 3,6 % 🟠 | 10,4 % 🔴 | 61 % 🟢 | 1,03 🟢 |
| 6 *(partiel)* | 1,39 🔴 | 3,0 🟢 | 3,0 🟢 | 0 % 🟢 | −7,7 % 🔴 | 9,3 % 🔴 | 52 % 🟢 | 1,02 🟢 |

### Berserker (80 PV au départ, 108 en fin de run)

| Acte | Ratio | Tours combat | Tours élite | N'a pas agi | Usure combat | Usure élite | Puissance |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 5,09 🔴 | 1,0 🔴 | 1,7 🔴 | 57 % 🔴 | 0 % 🔴 | 8,8 % 🔴 | 0,89 🟠 |
| 2 | 5,08 🔴 | 1,4 🔴 | 1,0 🔴 | 63 % 🔴 | 5,0 % 🟢 | 2,5 % 🔴 | 1,18 🟢 |
| 3 | 2,00 🟢 | 1,5 🟠 | 1,0 🔴 | 50 % 🔴 | −8,1 % 🔴 | −10 % 🔴 | 1,23 🟠 |
| 4 | 4,16 🟠 | 2,0 🟢 | 1,5 🔴 | 14 % 🟠 | −4,1 % 🔴 | 0 % 🔴 | 1,15 🟢 |
| 5 | 2,39 🟢 | 2,0 🟢 | 2,0 🔴 | 17 % 🔴 | −5,5 % 🔴 | 0 % 🔴 | 1,24 🟠 |
| 6 | 2,38 🟢 | 1,8 🟠 | 2,0 🔴 | 14 % 🟠 | −11,8 % 🔴 | 18,5 % 🟢 | 1,11 🟢 |
| 7 *(partiel)* | 0,44 🔴 | 1,0 🔴 | 1,0 🔴 | 50 % 🔴 | −35 % 🔴 | 100 % 🔴 | 1,05 🟢 |

### Mage (60 PV pendant toute la run)

| Acte | Ratio | Tours combat | Tours élite | N'a pas agi | Usure combat | Usure élite | Armure absorbée | Puissance |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 4,95 🔴 | 1,2 🔴 | 2,0 🔴 | 50 % 🔴 | 0 % 🔴 | 6,7 % 🔴 | 28 % 🟢 | 0,75 🔴 |
| 2 | 2,60 🟢 | 2,0 🟢 | 2,0 🔴 | 14 % 🟠 | 2,5 % 🟠 | 12,5 % 🟠 | 38 % 🟢 | 1,42 🔴 |
| 3 | 2,38 🟢 | 2,0 🟢 | 1,5 🔴 | 33 % 🔴 | 4,4 % 🟠 | 0 % 🔴 | 60 % 🟢 | 1,20 🟢 |
| 4 *(partiel)* | 0,85 🔴 | 4,0 🟢 | 2,5 🟠 | 0 % 🟢 | 25 % 🔴 | 29 % 🟢 | 46 % 🟢 | 1,06 🟢 |

À l'acte 4, l'usure des élites du Mage est la moyenne d'une élite sans perte (−1,7 %) et du combat de sa mort (60 %). Le 🟢 n'y signifie donc rien.

## 4. Les boss, à titre indicatif

La cible des boss (5 à 8 tours, 25 à 50 % d'usure) n'est jamais atteinte en tours : aucun boss ne dure plus de 4 tours.

| Acte | Paladin | Berserker | Mage |
|:-:|:---|:---|:---|
| 1 | corbeau charognard, 4 tours, 13 % | 2 rats, 2 tours, 30 % | araignée venimeuse, 3 tours, 22 % |
| 2 | slime de givre, 3 tours, 6 % | slime d'orage, 2 tours, 25 % | 2 rats, 2 tours, 12 % |
| 3 | araignée venimeuse, 2 tours, −2 % | slime, 2 tours, 19 % | araignée venimeuse, 3 tours, 12 % |
| 4 | slime de braise, 3 tours, 4 % | slime d'orage, 2 tours, 22 % | — (mort avant) |
| 5 | araignée venimeuse, 2 tours, −8 % | slime, 1 tour, 0 % | |
| 6 | **harpie (t2) et loup des ombres (t2), 43 dégâts chacun : mort en 2 tours** | **gobelin (t1) et golem d'argile (t2, 88 dégâts), 3 tours, 35 %** | |

- **Des actes 1 à 5, le boss n'a qu'une place**, et c'est un seul ennemi du tier 1. Il y a une exception : le rat n'occupe qu'une demi-place (`"place": 0.5`, le seul ennemi dans ce cas), si bien que deux rats tiennent dans la place du boss. C'est arrivé à l'acte 1 du Berserker et à l'acte 2 du Mage.
- **À l'acte 6, le boss a deux places, et chacun des deux ennemis reçoit le ×3 du boss.** Les dégâts d'un seul tour ennemi deviennent alors énormes. Le Paladin, 128 PV max, reçoit 99 dégâts bruts au premier tour ennemi, puis 94 de la harpie seule au second. Contre le Berserker (108 PV max), le golem a une attaque de 88.

## 5. Ce que les chiffres montrent

### 5.1 Les actes 1 et 2 sont trop faciles

Pour les trois héros, à l'acte 1 : ratio de 4,9 à 7,2, combats normaux de 1 à 1,4 tour, l'ennemi qui n'agit pas dans 50 à 63 % des combats, et une usure de 0 % en combat normal. L'acte 2 reste dans le même état pour le Paladin et le Berserker. Ce n'est pas propre à un héros : le Berserker, qui paie des PV pour ses cartes et n'a pas d'Armure, y est aussi à l'aise que le Paladin.

Ce que dit le code (`encounter_system.dart`) : à l'acte 1, un combat normal n'a qu'une place, le multiplicateur de PV des ennemis vaut ×1,0 au niveau 1 et ×1,06 au niveau 2, et le budget de base vaut 40 au niveau 1. L'ennemi tiré meurt souvent avant d'agir.

### 5.2 Des actes 3 à 5 : les combats normaux tiennent, les élites non

Les combats normaux durent 2 à 2,7 tours, ce qui est dans la cible, sauf pour le Berserker à l'acte 3 (1,5). Le ratio va de 1,8 à 2,8, sauf pour le Berserker à l'acte 4 (4,2). Mais les élites restent trop courtes : 1 à 2 tours pour le Berserker, 1,5 à 2 pour le Mage. Seul le Paladin y est dans la cible ou dans la marge (3 tours, 2,5 à l'acte 4, 3,5 à l'acte 5).

L'usure est presque partout sous la cible, ou négative. C'est que les PV que le héros regagne pendant le combat couvrent ce que les ennemis lui retirent. Le Paladin regagne jusqu'à 41 PV dans un combat normal de l'acte 6, le Berserker 40 à 68 PV dans ceux de l'acte 5. L'usure nette ne dit donc plus si un combat a été dur.

### 5.3 La mort tombe d'un coup

Le **pic** est le plus gros total de dégâts bruts infligés par les ennemis en un seul de leurs tours, rapporté aux PV max du héros. Le journal le contient déjà (les `turn_end` du camp ennemi), mais aucun critère ne le mesure.

| | Pic le plus haut, avant l'acte de la mort | Pic du combat de la mort | Ratio de l'acte de la mort |
|:---|:-:|:-:|:-:|
| Paladin | 25 % (élites de l'acte 5) | 77 % (boss de l'acte 6) | 1,39 |
| Berserker | 44 % (élites de l'acte 6) | 112 % (élite de l'acte 7) | 0,44 |
| Mage | 25 % (boss de l'acte 3) | 40 % (élite de l'acte 4), après 42 % en combat normal | 0,85 |

Aucune run ne s'use lentement. L'acte qui précède la mort est dans la cible ou plus facile. Puis un combat retire au héros près de la moitié de ses PV max, ou plus, en un seul tour ennemi. Le Berserker est mort en un seul tour ennemi : 121 dégâts bruts pour 108 PV, dont 78 d'un loup des ombres. Selon le propriétaire, c'était un coup critique, mais le journal n'enregistre ni critique ni esquive.

### 5.4 La rupture de l'acte 6, lue dans le code

Trois changements tombent sur le même acte (`encounter_system.dart`) :

- **le tier 2 se débloque** : `getUnlockedTier` donne un tier de plus tous les cinq actes, donc le tier 2 à l'acte 6 ;
- **le boss passe de une à deux places** : `getMaxEnemiesForBoss` en ajoute une tous les cinq actes. Le ×3 en PV et en dégâts s'applique à chaque ennemi (`getHpMultiplier` et `getDamageMultiplier` sont calculés par ennemi), alors que le budget du boss n'est que doublé ;
- **les combats normaux montent à six places**, une de plus par acte. Le Paladin a ainsi affronté 8 ennemis dans un seul combat, dont 4 rats à une demi-place chacun.

Le palier géométrique des PV (×1,35) et des dégâts (×1,25) tombe, lui, aux actes 3, 5 et 7, et non à l'acte 6. Le rapport n'a pas cherché laquelle de ces causes pèse le plus : il faudrait pour cela l'instrument de mesure que la fiche de la vague 7 propose.

### 5.5 Le rapport de puissance

Ce qu'il calcule (`calculateBudget`) :

- **la puissance du héros** = PV max + Puissance × 10 + Mana max × 15 + reliques × 5 + rangs de fusion du deck × 2 ;
- **la puissance attendue** = 145 + 15 par niveau + 20 par acte.

Ce qu'on en voit dans les runs :

- **Un point de Puissance vaut dix PV max.** Une montée de niveau Aiguisage légendaire (+8 Puissance) ajoute 80 à la puissance du héros, autant que la moitié de la puissance attendue à l'acte 1. C'est ce qui fait passer le Mage de 0,75 à 1,42 pendant l'acte 2.
- **La Maîtrise (Affinité) et le Critique (Précision, Férocité) ne comptent pas.** Sur six montées de niveau, le Mage en a pris quatre qui ne pèsent rien dans le calcul.
- **Le rapport ne change que le budget du combat**, c'est-à-dire le nombre et le choix des ennemis : `powerModifier = 1 + (rapport − 1) × 0,5`. Les multiplicateurs de PV et de dégâts des ennemis, eux, dépendent seulement de l'acte et du niveau de l'ennemi, qui est celui du héros (+1 en élite, +2 en boss). **Correction** : la fiche des enregistrements disait à tort que le rapport de 1,42 du Mage avait monté les multiplicateurs de l'acte 2. Ce qui l'a durci, c'est un budget plus grand : 2 ou 3 ennemis par combat normal.
- **Chaque montée de niveau renforce les ennemis** (+6 % de PV et +4 % de dégâts), quelle que soit la récompense prise, même quand elle ne compte pas dans la puissance du héros.

### 5.6 Le Mage, un canon de verre

Le Mage part avec 60 PV et n'en a jamais gagné : à chaque niveau, il a pris Aiguisage, Affinité ou Précision, et il a laissé passer la seule Vitalité proposée. Aux mêmes actes, le Paladin avait 100 puis 120 PV max, et le Berserker 80.

- **À l'acte 3, Cataclysme gagne les combats de groupe.** Cette carte inflige 8 dégâts à tous les ennemis, avant le bonus de la Puissance que donne Aiguisage. Une élite à trois ennemis (89 PV en tout) et un combat normal à quatre (86 PV) sont tombés en un seul tour, Cataclysme compris, sans que l'ennemi agisse. Les `turn_end` listent les cartes jouées, ce qui permet de le voir.
- **À l'acte 4, les groupes de quatre lui résistent.** Les coups reçus valent 43 % de ses PV max par combat normal, contre 9 % pour le Paladin et 13 % pour le Berserker au même acte. Ses combats normaux durent 3 à 5 tours, et l'usure passe de 4,4 % à 25 %.
- **Sa mort** : il aborde la seconde élite (deux gobelins, 85 PV et 12 dégâts chacun) à 36 PV sur 60, après deux combats normaux qui lui ont coûté 23 et 28 PV. Il inflige 71 dégâts au premier tour sans tuer aucun gobelin, puis subit 24 dégâts bruts par tour ennemi. Il meurt au second.
- **Le ratio baisse mécaniquement avec moins de PV**, puisque les tours pour mourir se comptent sur les PV du héros. Comparer le ratio du Mage à la même cible que le Paladin ne dit donc pas la même chose.

### 5.7 Le Berserker : PV payés, soins, pas d'Armure

PV payés pour jouer des cartes (PV perdus moins coups ennemis) : 12 à l'acte 1, 20 à l'acte 2, 28 à l'acte 3, 58 à l'acte 4, 72 à l'acte 5, 73 à l'acte 6. Le Paladin et le Mage n'en ont payé aucun.

L'usure de ses combats normaux, de trois façons :

| Acte | Usure nette (le critère) | Sans les PV payés pour les cartes | Coups ennemis seuls, sans soins |
|:-:|:-:|:-:|:-:|
| 1 | 0 % | 0 % | 0 % |
| 2 | 5,0 % | 2,0 % | 2 % |
| 3 | −8,1 % | −13,1 % | 7 % |
| 4 | −4,1 % | −15,3 % | 13 % |
| 5 | −5,5 % | −16,5 % | 38 % |
| 6 | −11,8 % | −20,4 % | 13 % |

Retirer les PV payés pour les cartes ne rend pas l'usure plus lisible : elle devient encore plus négative, parce que les soins restent comptés. La troisième colonne mesure ce que les ennemis infligent vraiment. Elle montre une pression réelle dès l'acte 4, que l'usure nette cache.

L'Armure absorbée vaut 0 % à chaque acte. Elle est conforme à la cible (70 % au plus), mais ne veut rien dire pour un héros sans Armure : elle est retirée de son tableau.

## 6. Les limites de la mesure

- **Trois runs, un seul joueur, un passif par héros.** Le tirage des combats est aléatoire : un acte peut tomber dans la cible ou en sortir par hasard. Ces chiffres montrent des tendances, ils ne valent pas une moyenne.
- **Le build web n'a ni cibles ni version.** Les verdicts ont été recalculés hors du jeu. Sur Windows, le journal lit les cibles et écrit son fichier lui-même.
- **La console du navigateur efface les plus anciens messages.** La run du Paladin a perdu les événements 400 à 408 : le premier combat de son acte 6 n'a ni type de nœud, ni budget, ni tours détaillés.
- **Le journal n'enregistre ni critique ni esquive**, seulement les montants.
- **Le combat de la mort compte dans les moyennes du dernier acte**, qui est partiel.

## 7. Questions pour le cadrage de la vague 7

Ces questions ne sont pas des décisions. Elles reprennent ce que les runs ont montré, pour que le cadrage les tranche.

1. **Les actes 1 et 2** : doivent-ils rester un échauffement, et la cible y être assouplie (une surcharge par acte, dans le bloc `acts` du fichier des cibles) ? Ou faut-il les durcir ?
2. **Le boss à plusieurs places** : le ×3 doit-il s'appliquer à chaque ennemi, ou se répartir entre eux ? La question vaudra aussi pour les boss du tier 3.
3. **L'acte 6** : faut-il étaler le déblocage d'un tier, la deuxième place du boss et la montée du nombre d'ennemis sur plusieurs actes, plutôt que de les faire tomber ensemble ?
4. **Le rapport de puissance** : faut-il revoir le poids de la Puissance (×10) face aux PV (×1), y compter la Maîtrise et le Critique, ou la qualité du deck au-delà des rangs de fusion ?
5. **Le pic** : faut-il ajouter au journal un critère des dégâts d'un seul tour ennemi, rapportés aux PV max ? Les morts de ces trois runs se lisent dans ce chiffre, et dans aucun des sept critères actuels.
6. **L'usure** : mesurer en net ou en brut ? En net, les soins du Paladin et du Berserker la rendent négative à partir de l'acte 3. Et les PV payés pour les cartes doivent-ils y entrer ?
7. **Des cibles par classe** : le Mage, canon de verre, et le Berserker, sans Armure, sont-ils jugés sur les mêmes cibles que le Paladin ?
8. **Les élites trop courtes** des actes 3 à 6 : faut-il plus de PV, ou des groupes moins exposés aux dégâts de zone ?
