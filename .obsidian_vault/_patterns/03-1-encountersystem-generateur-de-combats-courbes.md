### 3.1. `EncounterSystem` — le Moteur des Rencontres (Niveau, Tiers, Places, Récompense)

**Type** : classe statique pure, sans état (`lib/game/systems/encounter_system.dart`), appelée par
`CombatController.initializeCombat` et le menu de debug. **Elle ne lit jamais le héros.** Elle s'appuie sur
deux autres classes pures : `TierRules` (`lib/game/systems/tier_rules.dart`), le niveau, le tier voulu et le
tirage d'une place, et `BiomeRules` (`lib/game/systems/biome_rules.dart`), la boucle et le lieu.

*Décisions : [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md) pour le
niveau, les tiers, la force et la promotion ; [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) pour
les places et la récompense ; [ADR-140](../_adr/ADR-140-les-boss.md) pour le boss. Règles et valeurs de
départ : [`_rules/02-6`](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md).*

> [!IMPORTANT]
> **Ses valeurs sont une donnée.** Toutes les constantes vivent dans `assets/data/encounters.json`, lu
> une fois au démarrage par `EncounterRulesData.fromJson` (`lib/models/data/encounter_rules_data.dart`)
> et servi par `encounterRulesProvider` (`lib/services/game_data_service.dart`) ; chaque fonction du
> moteur reçoit ces règles en paramètre (`rules`). Aucune constante d'équilibrage en Dart.

**`EncounterRulesData`** — un bloc, une classe, `finale` seul optionnel : `BiomeLoop` (`loop` : l'ordre), `LevelRules` (`levels`), `tierTable` (une table décalage → part par boucle),
`eliteTierOffset`, `EverywhereShare` (`everywhere`), `StrengthRules` (`strength`), `PromotionRules`
(`promotion`), `SoftSteps` (`softSteps`), deux `NodeMultipliers` (`nodeMultipliers` pour le m,
`attackRatios`), `PlaceRules`, le poids du champion et `ChampionRevealRules` (lu par l'écran seul —
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md)), `BossCurve` (poids, diviseur, deux
exposants), `RewardRules`, `dampingExponent`, `hpBonusRatio` et `EffectFamilyTable` (`families`), qu'une
instance porte par référence. Ses lectures par acte : `rewardAt`, `maxPlacesAt`, `minPlacesAt`. Le chargement
nomme chaque refus : une clé inconnue ou absente, un ordre de moins de deux biomes ou à doublon, un niveau
qui baisse ou n'est pas un par biome, des parts dont la somme n'est pas 1, un poids ou un diviseur non
positif, une hausse sous 1, des actes de crans qui ne croissent pas, une récompense qui recule.

**`BiomeRules`** : **`stageOf(rules, act, location:)` → `ActStage`** (`lib/models/act_stage.dart`), le seul
calcul de l'étape d'un acte — boucle, place (nulle dans la finale), niveau, plafond de promotion —, que le reste
du moteur reçoit ([ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md)) ; `positionAt(act, loop)` → la boucle et la place, fausses dans la
finale ; `orderOf` → l'ordre d'une boucle,
écrit pour la première, tiré ensuite ; `openAct` → l'ordre et le biome d'un acte ; **`locationOf`, le lieu d'un
biome** — celui du premier de l'ordre pour une run sans biome ou au biome inconnu ([ADR-153](../_adr/ADR-153-chaque-biome-a-son-lieu.md)).

**`TierRules`** :

| Fonction | Ce qu'elle rend |
|:---|:---|
| `tierSharesAt(rules, stage, isElite:)` | la part de chaque tier voulu ; ce qui tombe sous le tier 1 y revient, **puis** l'élite monte |
| `floorAt(rules, stage)` | le plancher de l'acte, le même pour l'élite |
| `effectiveTier(tier, floor:)` | le plus haut des deux |
| `answering(tier, drawable, floor:)` | les ennemis qui répondent à un tier voulu ; au-delà de l'échelle et du plancher, ceux du tier naturel le plus haut |
| `everywhereShareAt(rules, act)` | la part tirée dans tous les biomes |
| `belongsToFinale` | les créatures de la finale, hors de tous les autres tirages |
| `drawOne(rules, pool, stage:, …)` | un ennemi et le tier voulu, ou rien : le tier, la provenance, l'ennemi — **trois tirages de dé par place**, toujours |

**`EncounterSystem`** :

| Fonction | Ce qu'elle rend |
|:---|:---|
| `nodeMultiplier`, `attackRatio(rules, isElite:)` | le multiplicateur de nœud du m ; le ratio d'attaque du nœud (B226) |
| `nodeReward(rules, act, isBoss:, isElite:)` | la récompense du nœud : `rewardAt(act)` × `reward.nodeMultipliers` |
| `placeRange(rules, act)` | `(min: minPlacesAt(act), max: maxPlacesAt(act))`, l'élite comprise |
| `scale(rules, drawn, stage:, isBoss:, isElite:, champion:)` | la liste des `EncounterShare`, dans l'ordre, depuis des paires ennemi et tier voulu : M × nœud (× poids du champion), ratio d'attaque, k, promotion — **un boss** : sa force, ratio et bonus de PV à 1, les exposants de `BossCurve` —, XP et or = arrondi(récompense × taux × m / Σm), Σm sur tous les tirés, **hausse de promotion exclue** |
| `alone(rules, data, stage:, isBoss:, isElite:)` | un ennemi seul, à son tier effectif, sans champion, toute la récompense du nœud (le debug, le tutoriel) |
| `isDrawable(data)` | vrai si un combat ordinaire ou d'élite peut le tirer : ni boss, ni `summonedOnly` |
| `compose(rules:, pool:, stage:, isBoss:, isElite:, bossId:, location:, random:)` | l'`Encounter` : la récompense du nœud, les places tirées, la liste ordonnée des `EncounterShare` ; un boss non nommé se tire, jamais un `heirOf` — **aucun m de l'acte** : deux ennemis n'ont pas la même force |

**`compose`** — au nœud de boss, un seul ennemi : celui de `bossId`, sinon un boss de `location` tiré
uniforme. Ailleurs, sur les seuls ennemis `isDrawable`, en trois temps :
1. **Le nombre** : un entier uniforme dans `placeRange`, l'élite comme le combat.
2. **Place par place**, `TierRules.drawOne`, tant qu'il reste des places ; un ennemi ne sort que si sa
   `footprint` tient. `tierLadderFaults` garantit au chargement qu'un ennemi d'une place existe à chaque tier.
3. **L'échelle** : `scale`. **À l'élite**, le champion est tiré uniformément parmi les **entrants du
   plateau** (la même règle que `boardEntrants`), prend le m × `champion.weight`, puis **échange sa
   place avec l'entrant d'indice ⌊n/2⌋** (B11) — le reste de l'ordre et la réserve ne bougent pas.

**`EncounterShare`** porte `data`, `coefficient` (m, hausse exclue), `attackRatio`, `hpBonusRatio`, les deux
exposants — 1, sauf chez un boss —, `softSteps` (k), **`promotion`**, `isChampion`, `xp`, `gold` ; ses
lectures `attackCoefficient` et `hpCoefficient` passent par `EnemyInstance.attackCoefficientOf` et
`hpCoefficientOf`, les deux seules formules. `CombatController.scaledShare` en fait une `EnemyInstance` par
`scaledEnemy`, en un seul arrondi par valeur, au moins 1.

> [!IMPORTANT]
> **`EnemyPromotion`** (`lib/models/enemy_instance.dart`) est **le seul porteur d'une promotion** : les tiers
> gravis, la hausse de PV et celle d'attaque, déjà élevées à ce nombre de tiers ; `EnemyPromotion.none` est
> neutre. Un invoqué, un entrant de phase et un éclos reprennent l'objet entier de celui d'où ils
> viennent, et la marque de tier le lit (`TierMarkCatalog.shownFor`). Un nouvel héritier ne recopie pas
> trois champs : il passe cet objet. `effectiveEffect` applique la hausse aux familles attaque et PV
> seulement ([`_rules/03-3`](../_rules/03-3-pipeline-de-degats-centralise.md)).

**Le plateau** : `boardPlaces` = 5, `boardEnemies` = 6 ;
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

Tests : `test/encounter_system_test.dart`, `test/unit/tier_rules_test.dart`, `test/unit/biome_rules_test.dart`,
`test/unit/boss_reserve_test.dart`, `test/unit/boss_curve_test.dart`, `test/unit/encounter_rules_data_test.dart`,
`test/unit/enemy_effect_family_test.dart`.
