### 3.1. `EncounterSystem` — le Moteur des Rencontres (Budget, Places, Tiers, Partage)

**Type** : classe statique pure, sans état (`lib/game/systems/encounter_system.dart`), appelée par
`CombatController.initializeCombat`, l'invocation et le menu de debug. **Elle ne lit jamais le héros.**

*Réécrite par la vague 7 du bestiaire, livrée sur la branche `feat/v0.6.7-difficulte`, en attente du
test, de la PR, de la fusion et du tag du propriétaire —
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md). Règles :
[`_rules/02-6`](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md). Elle remplace
`generateEnemiesForLevel`, `calculateBudget`, `calculateCombatRating`, `getEnemyLevel`, les facteurs
d'acte, les multiplicateurs de PV et de dégâts, `getUnlockedTier`, `getMaxEnemiesFor…` et
`bossEnemyId` (ADR-028, ADR-066, ADR-070 à ADR-072, remplacés).*

> [!IMPORTANT]
> **Ses valeurs sont une donnée.** Toutes les constantes vivent dans `assets/data/encounters.json`, lu
> une fois au démarrage par `EncounterRulesData.fromJson` (`lib/models/data/encounter_rules_data.dart`)
> et servi par `encounterRulesProvider` (`lib/services/game_data_service.dart`) ; chaque fonction du
> moteur reçoit ces règles en paramètre (`rules`). Aucune constante d'équilibrage en Dart.

**`EncounterRulesData`** — un bloc, une classe : `budget` (`budgetAt(act)` : la table `firstActs`, puis
`base + perAct × (acte − 1)`), `NodeMultipliers`, `PlaceRules`, le poids du champion et
`ChampionRevealRules` (`champion.reveal`, lu par l'écran seul — [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md)),
`boss.minPlace`, `PriceRules`, les tiers (`openingActs`, `tierShareWeights`, `TierWeightCurve`,
`openStep`), `RevenueRates`, et `EffectFamilyTable` (`families`), la table des familles qu'une instance
porte par référence, avec l'exposant de la famille amortie (`dampingExponent`, lu dans
`damping.exponent`, B227) ; `hpBonusRatio`, lu dans `hpBonus.ratio` (B228), le ratio du bonus de PV
que `EnemyInstance.hpCoefficientOf` applique et que chaque `EncounterShare` porte. Le chargement refuse une courbe qui recule ou dépasse la droite, des actes
d'ouverture qui ne croissent pas, une clé de famille inconnue de `EnemyEffect.castable` ; il refuse aussi
un ennemi dont le tier n'a pas de poids (`tierWeightFaults`).

**Les fonctions pures** :

| Fonction | Ce qu'elle rend |
|:---|:---|
| `nodeMultiplier`, `nodeBudget(rules, act, isElite:, isBoss:)` | le budget du nœud : `budgetAt(act)` × 1 / 1,5 / 2 |
| `placeRange(rules, act)` | `(min: ⌈max/3⌉, max: 1 + ⌊budget normal / budgetPerPlace⌋)` |
| `equivalentAct(rules, budget)` | l'acte, fractionnaire, où le budget normal égale `budget` |
| `tierWeight(rules, tier, budget)` | fondu × max(plancher, decay^max(0, âge − decayAfterActs)), lu à l'acte équivalent ; `null` hors d'un tier pesant |
| `openTierSteps(rules, tier, budget)` | k : le tier 1 et les seuils atteints au budget, moins le tier de l'ennemi, au moins 0, × `openStep` |
| `basePrice(rules, data)` | le prix de base, une fois sur le fichier : (PV / `hpDivisor` + `hitWeight` × plus gros coup × (1 + crit) + `effectPrice` · `carriesEffect`) × place + `max` × prix de l'invoqué ; `_biggestHit` lit toutes les listes (`allIntents`) |
| `share(rules, budget, drawn, champion:, attackRatio:)` | la liste des `EncounterShare` : poids = prix × poids du tier (× poids du champion), part = budget × poids / Σ, m = part / prix, coefficient d'attaque = m × `attackRatio` (celui du nœud, `attackRatio(rules, …)`, B226), k, XP et or = arrondi(part × taux) |
| `alone(rules, data, act:, isBoss:, isElite:)` | la part d'un ennemi seul, tout le budget du nœud (le debug, le filet, le tutoriel) |
| `isCustomBoss(data)` | un `boss_` : m = 1, k = 0, ses stats écrites |
| `compose(rules:, pool:, act:, isBoss:, isElite:, random:)` | l'`Encounter` : le budget, les places tirées, la liste ordonnée des `EncounterShare` |

**`compose`, en trois temps** :
1. **Le nombre** : un entier uniforme dans `placeRange` (l'élite tire sur le budget normal de son acte) ;
   le boss, un seul ennemi, tiré parmi ceux d'au moins `boss.minPlace` place, sur tout le budget.
2. **Le tier puis l'ennemi, place par place** (`_drawOne`) : parmi les tiers qui ont un ennemi tenant
   dans les places restantes (sa `footprint`), un tier tiré sur `tierWeight` au budget du nœud, puis un
   ennemi uniforme de ce tier ; boucle tant qu'il reste des places. Pas de repli (A38) : le tier 1 pèse
   toujours et porte des ennemis d'une place.
3. **Le partage** : `share`. **À l'élite**, le champion est tiré uniformément parmi les **entrants du
   plateau** (`_entrantsOf`, la même règle que `boardEntrants`), prend le poids ×2,5, puis **échange sa
   place avec l'entrant d'indice ⌊n/2⌋** (B11) — le reste de l'ordre et la réserve ne bougent pas.

`EncounterShare` porte `data`, `share`, `coefficient` (m), `attackRatio` (le ratio d'attaque du nœud ; `attackCoefficient` = m × ce ratio), `openTierSteps` (k), `isChampion`, `xp`,
`gold` ; `Encounter` porte aussi `budget` et `places`, que lisent `CombatDebugLogger` et
`EncounterRecord`. `CombatController.scaledShare` en fait une `EnemyInstance` — PV et Puissance de
frappe = arrondi(fichier × m), au moins 1 —, m, k, la part, la marque, le revenu et la table des
familles posés dessus ; `effectiveEffect` lit ensuite m et k
([`_rules/03-3`](../_rules/03-3-pipeline-de-degats-centralise.md)).

**Le plateau** (vague 4, dans `main`) : `boardPlaces` = 5, `boardEnemies` = 6 ;
`footprint(data)` (un invocateur : `place + max × place de l'invoqué`) ; `fitsOnBoard(board, incoming)`,
vrai si la somme des places reste ≤ 5 et le compte ≤ 6, un seul chef de meute ; `boardEntrants(board,
queue)`, le nombre de têtes de la file qui entrent dans l'ordre, sans que l'une passe devant — **une
seule règle**, lue par l'ouverture et par la réserve de `CombatController`
([`_patterns/02-2`](02-2-combatcontroller-pilote-de-combat.md)). Le menu de debug lit `boardEnemies`
pour son plafond de six, hors des places.

La classification de boss reste celle de `initializeCombat` :
```dart
final bool isBoss = nodeType == MapNodeType.boss || (nodeType == null && level > 0 && level % 10 == 0);
```

Tests : `test/encounter_system_test.dart`, `test/unit/encounter_rules_data_test.dart`,
`test/unit/enemy_effect_family_test.dart`.
