### 3.1. `EncounterSystem` — le Moteur des Rencontres (m par Acte, Places, Tiers, Récompense)

**Type** : classe statique pure, sans état (`lib/game/systems/encounter_system.dart`), appelée par
`CombatController.initializeCombat`, l'invocation et le menu de debug. **Elle ne lit jamais le héros.**

*Réécrite par la vague 7 du bestiaire, dans `main` depuis le 2026-12-09 —
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), puis, sans budget, par son lot 2 —
[ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md). Règles :
[`_rules/02-6`](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md). Elle remplace
`generateEnemiesForLevel`, `calculateBudget`, `calculateCombatRating`, `getEnemyLevel`, les facteurs
d'acte, les multiplicateurs de PV et de dégâts, `getUnlockedTier`, `getMaxEnemiesFor…` et
`bossEnemyId` (ADR-028, ADR-066, ADR-070 à ADR-072, remplacés). Le boss y suit [ADR-140](../_adr/ADR-140-les-boss.md) depuis la
vague 10, sur la branche `feat/v0.7.0-boss` : réserve par lieu, courbe propre, plus de préfixe `boss_`.*

> [!IMPORTANT]
> **Ses valeurs sont une donnée.** Toutes les constantes vivent dans `assets/data/encounters.json`, lu
> une fois au démarrage par `EncounterRulesData.fromJson` (`lib/models/data/encounter_rules_data.dart`)
> et servi par `encounterRulesProvider` (`lib/services/game_data_service.dart`) ; chaque fonction du
> moteur reçoit ces règles en paramètre (`rules`). Aucune constante d'équilibrage en Dart.

**`EncounterRulesData`** — un bloc, une classe : `CoefficientCurve` (`coefficient`), deux
`NodeMultipliers`, combat et élite (`nodeMultipliers` pour le m, `attackRatios`), `PlaceRules` (`maxEvery`, `minEvery`),
le poids du champion et `ChampionRevealRules` (`champion.reveal`, lu par l'écran seul —
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md)), `BossCurve` (`boss` : `hpExponent`, `attackExponent`), les tiers
(`tierOpeningActs`, `NodeActOffsets`, `TierWeightCurve`, `openTierStep`), `RewardRules` (`reward` : la
table `firstActs`, puis `base + perAct × (acte − 1)`, ses `RewardMultipliers`, le boss compris, `xpRate`,
`goldRate`), et `EffectFamilyTable` (`families`), la table des familles qu'une instance porte par
référence, avec l'exposant de la famille amortie (`dampingExponent`, lu dans `damping.exponent`, B227) ;
`hpBonusRatio`, lu dans `hpBonus.ratio` (B228 ; 1 depuis B235, les PV suivent m entier), le ratio du bonus de PV que
`EnemyInstance.hpCoefficientOf` applique et que chaque `EncounterShare` porte. **Ses lectures par
acte** : `coefficientAt(act)` (le m de l'acte, jamais arrondi), `rewardAt(act)`, `maxPlacesAt`,
`minPlacesAt`, et, à un acte de tier, `openTiersAt`, `tierFadeAt`, `tierWeightAt`, `openStepsAt`. Le
chargement nomme chaque refus (une clé inconnue ou absente, une courbe du m qui recule, une table de
récompense qui recule ou dépasse la droite, des actes d'ouverture qui ne croissent pas, une clé de
famille inconnue de `EnemyEffect.castable`) ; `tierWeightFaults` refuse un ennemi dont le tier n'a pas
d'acte d'ouverture.

**Les fonctions pures** :

| Fonction | Ce qu'elle rend |
|:---|:---|
| `nodeMultiplier`, `attackRatio(rules, isElite:)` | le multiplicateur de nœud du m (1 / 1,5) ; le ratio d'attaque du nœud (B226) |
| `nodeCoefficient(rules, act, isElite:)` | le m du nœud : `coefficientAt(act)` × `nodeMultiplier`, avant le champion |
| `nodeReward(rules, act, isBoss:, isElite:)` | la récompense du nœud : `rewardAt(act)` × `reward.nodeMultipliers` |
| `placeRange(rules, act)` | `(min: minPlacesAt(act), max: maxPlacesAt(act))`, l'élite comprise |
| `tierAct(rules, act, isElite:)` | l'acte de tier du nœud : l'acte + `nodeActOffsets` (0 / 3) |
| `tierWeight(rules, tier, act, …)` | `tierWeightAt(tier, tierAct)` : fondu × max(plancher, decay^max(0, âge − decayAfterActs)) ; 0 pour un tier sans acte d'ouverture |
| `openTierSteps(rules, tier, act, …)` | k : `openStepsAt(tier, tierAct)`, les tiers ouverts moins le tier de l'ennemi, au moins 0, × `openStep` |
| `scale(rules, drawn, act:, isBoss:, isElite:, champion:)` | la liste des `EncounterShare`, dans l'ordre : m du nœud (× poids du champion pour l'indice `champion`), ratio d'attaque, k — **un boss** : m de l'acte, ratio et bonus de PV à 1, les exposants de `BossCurve`, k à l'acte même —, XP et or = arrondi(récompense × taux × m / Σm), Σm sur tous les tirés |
| `alone(rules, data, act:, isBoss:, isElite:)` | un ennemi seul : le m du nœud, sans champion, toute la récompense du nœud (le debug, le tutoriel) |
| `isDrawable(data)` | vrai si un combat ordinaire ou d'élite peut le tirer : ni boss, ni `summonedOnly` |
| `compose(rules:, pool:, act:, isBoss:, isElite:, bossId:, location:, random:)` | l'`Encounter` : le m de l'acte, la récompense du nœud, les places tirées, la liste ordonnée des `EncounterShare` |

**`compose`** — au nœud de boss, un seul ennemi : celui de `bossId`, sinon un boss de `location` tiré
uniforme. Ailleurs, sur les seuls ennemis `isDrawable`, en trois temps :
1. **Le nombre** : un entier uniforme dans `placeRange`, l'élite comme le combat.
2. **Le tier puis l'ennemi, place par place** (`_drawOne`) : parmi les tiers qui ont un ennemi tenant
   dans les places restantes (sa `footprint`), un tier tiré sur `tierWeight` à l'acte de tier du nœud, puis un
   ennemi uniforme de ce tier ; boucle tant qu'il reste des places. Pas de repli (A38) : le tier 1 pèse
   toujours et porte des ennemis d'une place.
3. **L'échelle** : `scale`. **À l'élite**, le champion est tiré uniformément parmi les **entrants du
   plateau** (`_entrantsOf`, la même règle que `boardEntrants`), prend le m × `champion.weight` (1,5 depuis `735518c5`, 2 depuis B234), puis **échange sa
   place avec l'entrant d'indice ⌊n/2⌋** (B11) — le reste de l'ordre et la réserve ne bougent pas.

`EncounterShare` (un tiré à son échelle ; le nom est resté) porte `data`, `coefficient` (m),
`attackRatio` (`attackCoefficient` = m^`attackExponent` × ce ratio), `hpBonusRatio` (`hpCoefficient` =
(1 + ratio × (m − 1))^`hpExponent`), les deux exposants — 1, sauf chez un boss —, `openTierSteps` (k), `isChampion`, `xp`, `gold` ; `Encounter` porte `coefficient` (le m de l'acte, avant le nœud),
`reward` (celle du nœud) et `places`, que lisent `CombatDebugLogger` et `EncounterRecord`.
`CombatController.scaledShare` en fait une `EnemyInstance` par `scaledEnemy` — PV = arrondi(fichier ×
`hpCoefficient`), Puissance de frappe = arrondi(fichier × `attackCoefficient`), au moins 1 —, m, k, la
marque, l'XP, l'or et la table des familles posés dessus ; l'instance ne porte plus de part ; `effectiveEffect` lit ensuite m et k
([`_rules/03-3`](../_rules/03-3-pipeline-de-degats-centralise.md)).

**Le plateau** (vague 4, dans `main`) : `boardPlaces` = 5, `boardEnemies` = 6 ;
`footprint(data)` (un invocateur : `place + max × place de l'invoqué`) ; `fitsOnBoard(board, incoming)`,
vrai si la somme des places reste ≤ 5 et le compte ≤ 6, un seul chef de meute ; `boardEntrants(board,
queue)`, le nombre de têtes de la file qui entrent dans l'ordre, sans que l'une passe devant — **une
seule règle**, lue par l'ouverture et par la réserve de `CombatController`
([`_patterns/02-2`](02-2-combatcontroller-pilote-de-combat.md)). Le menu de debug lit `boardEnemies`
pour son plafond de six, hors des places.

Le combat est de boss selon `initializeCombat` ; l'ennemi l'est selon sa donnée (`EnemyData.boss`) :
```dart
final bool isBoss = nodeType == MapNodeType.boss || (nodeType == null && level > 0 && level % 10 == 0);
```

Tests : `test/encounter_system_test.dart`, `test/unit/boss_reserve_test.dart`, `test/unit/boss_curve_test.dart`, `test/unit/encounter_rules_data_test.dart`,
`test/unit/enemy_effect_family_test.dart`.
