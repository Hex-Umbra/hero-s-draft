# Le journal de run — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** pendant une partie lancée en debug, le jeu écrit chaque événement de la run en JSON Lines dans `run_journal/` et dans la console, calcule à chaque fin d'acte un point d'acte de sept critères comparés à des cibles lues dans un fichier JSON de développement, et l'onglet « Journal » du tiroir de debug affiche ce point et le combat en cours.

**Architecture :** un seul point d'entrée, `RunJournalController` (`Notifier`, `runJournalProvider`). Il **écoute** les états existants (`combatProvider`, `runProvider`, `inventoryProvider`, `deckProvider`, `eventProvider`, `shopProvider`) et en déduit tout ce qu'un changement d'état dit : dégâts reçus par les ennemis, soins et PV perdus du héros, mana dépensé, passages de phase, fin de combat, mouvements d'or et de deck, choix d'événement. Ce qu'aucun état ne porte arrive par **quinze appels explicites, sur onze méthodes**, tous dans des contrôleurs ou des services, tous sous `if (kDebugMode)` : l'ouverture et la clôture d'une run (nouvelle run, reprise), le calcul du budget, la carte ou la signature jouée, l'ennemi qui agit, le coup reçu par le héros avant Armure, les dégâts de ses statuts, l'XP gagnée, la récompense de niveau proposée et prise, la fin d'un nœud, la fin d'un acte. Les sept critères sont des fonctions pures (`ActReportRules`), les cibles un modèle pur (`DifficultyTargets`), les sorties deux `JournalSink` (fichier, console). L'écriture disque passe par l'abstraction qui existe déjà, `ContentFileSystem`, pour que `dart:io` reste dans un seul fichier de `lib/`.

**Tech Stack :** Flutter, Riverpod 2.x (`Notifier`, `ref.listen`), `flutter_test`.

**Spec :** `docs/superpowers/specs/2026-12-05-journal-de-run-design.md`, en entier — décisions du propriétaire §4, contenu §5, critères §6, lecture §7, contraintes §8, choix tranchés §9 (**ne pas les rouvrir**), latitude du constructeur §10, points d'accroche §11 (vérifiés le 05/12, voir « Points d'accroche vérifiés »).

Branche : `feat/journal-de-run`, sans en créer, un commit par tâche. Base de tests : **2521**, mesurée le 05/12 sur `e3d1f7cf` (`flutter test` → `+2521: All tests passed!`). Toute référence `fichier:ligne` est lue sur ce commit.

**Ordre d'exécution : 1 → 2 → … → 7**, strictement.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 6 | 10 | 7 | 4 | 10 | 10 | 0 |
| `flutter test` | 2527 | 2537 | 2544 | 2548 | 2558 | 2568 | 2568 |

Aucun test existant n'est retiré ni modifié, sauf deux faux systèmes de fichiers qui gagnent une méthode (Task 3). Aucun `testWidgets` (D77 : calculs, données, contrôleurs ; l'onglet va aux tests manuels).

---

## Contraintes globales

- `dart analyze` rend `No issues found!` et `flutter test` est entièrement vert **à la fin de chaque tâche**. Jamais `dart format`. Write / Edit plutôt que heredoc.
- **Tout le journal est derrière `kDebugMode`** (spec §8) : chaque appel au journal depuis le code du jeu est dans un bloc `if (kDebugMode) { … }`, et l'onglet n'est construit que sous `kDebugMode`. `journalSinksProvider` rend `const []` hors debug ; `difficultyTargetsProvider` rend `null` hors debug.
- **Le journal ne change rien au jeu** (anti-but §3) : il lit, il n'écrit dans aucun autre provider ; une erreur d'écriture disque est avalée et signalée une fois par `debugPrint`, jamais levée.
- Les composants Flame et les widgets n'appellent jamais `runJournalProvider.notifier` (spec §8) ; l'onglet ne fait que `ref.watch(runJournalProvider)`.
- Riverpod : `Notifier`, jamais `StateNotifier` (CLAUDE.md).
- Pas de code mort, pas d'import inutilisé, pas de bloc commenté.
- Ne jamais indexer les fichiers que `flutter` régénère (`macos/Flutter/GeneratedPluginRegistrant.swift`, `linux/flutter/generated_plugin*`, `windows/flutter/generated_plugin*`), ni `docs/.obsidian/workspace.json`, ni `.claude/launch.json` : `git add` par chemin, jamais `git add -A` ni `git commit -a`. Ne pas les restaurer non plus.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au `version:` de `pubspec.yaml`, ni à `site/`, ni à `.obsidian_vault/`, ni à `docs/ROADMAP.md`. Aucun skill de livraison (`patch-notes-writer`, `memory-bank-sync`, `finishing-a-development-branch`). Ne rien pousser.
- Aucun fichier sous `assets/` n'est ajouté : pas de `sync_assets`.
- Commits en français, `type(journal): message`, sans accents ni apostrophes, terminés par `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Les textes de l'onglet sont en français en dur, comme les autres onglets du tiroir (`lib/ui/widgets/debug/tabs/`) : outil de développement, hors ARB.

## Points d'accroche vérifiés (spec §11, lus le 05/12 sur `e3d1f7cf`)

- `CombatController.initializeCombat` (`combat_controller.dart:58-191`) : `calculateBudget` (l. 115), `CombatDebugLogger` (l. 127), instances mises à l'échelle (l. 152-161), état écrit l. 175. **Ordre réel** : `GameScreen.initState` appelle `startPlayerCombat` *avant* `initializeCombat` (`game_screen.dart:296-319`).
- Le setter `state` de `CombatController` (l. 45-50) : toute écriture y passe ; le journal n'y touche pas, il l'écoute par `ref.listen(combatProvider, …)`.
- Carte jouée : `applyPlayerCardPlay` (l. 309) et `playSignature` (l. 349) ; les deux finissent par `_afterCardPlayed`.
- `TurnPhaseManager` : `startEnemyTurn` écrit `turnPhase: enemy` et remet l'Armure ennemie à 0 **dans la même écriture** (l. 116-126) ; `endEnemyTurn` écrit `turnPhase: player` et `turnCount + 1` (l. 180-193) ; `resolveEnemyIntent` (l. 199-225) — un ennemi gelé ne fait rien (l. 205-210).
- Coups sur le héros : tous passent par `RunController.takeDamage` (`run_controller.dart:475-499`) — attaques (`enemy_effect_strategies.dart:39`), riposte (même stratégie, appelée depuis `strategies.dart:159`), événements (`event_controller.dart:130,155`). Les statuts du héros (Feu propre puis Poison) passent par `StatusEffectProcessor.processPlayerStatuses` (`status_effect_processor.dart:20-50`), appelé par `RunController.startTurn` (l. 621).
- `EntityStats.takeDamage` borne les PV à 0 (`entity_stats.dart:261`) : la différence de PV exclut d'elle-même l'excédent du coup mortel.
- Récompenses : `RewardController.handleVictory` / `collectGoldAndXp` / `collectRelic` / `skipRelic` / `chooseCards` écrivent `RewardState` ; `GameScreen._completeAndExitCombat` appelle `nextLevel` puis `completeCurrentNode` **après** les récompenses (`game_screen.dart:261-275`).
- `MapProgressionManager.completeCurrentNode` (l. 21-46) **mute** `node.isCompleted` en place (l. 27) : un écouteur ne peut pas voir la complétion dans un diff ; d'où l'appel explicite. Le boss y appelle `advanceToNextWorld` (l. 41-43), qui incrémente l'acte (l. 48-58). `debug_actions.dart:74` l'appelle aussi.
- XP : `PlayerStatsManager.gainXp` (l. 134-157), appelé par `RewardController` (l. 268) et le debug (`debug_actions.dart:90`).
- Récompense de niveau : les options sont tirées **dans l'écran** (`draft_screen.dart:109`) ; `applyLevelUpReward(choice)` n'est appelé que pour une stat (l. 756) et rend tout de suite pour le Miroir et *Transcendance* (`player_stats_manager.dart:79-80`, `if (stat == null) return;`).
- Événement : `EventState.isResolved` passe à vrai dans `selectChoice` (`event_controller.dart:116`), avec `activeEvent` et `selectedChoice` ; `EventChoice` n'a pas d'id (`event_data.dart:49-54`).
- Boutique : `ShopState.cardsForSale`, `deckCopy`, `purchasedHeal` (`models/shop_state.dart`) ; repos et autel n'ont pas de contrôleur (`rest_screen.dart`, `relic_exchange_screen.dart`).
- Ouverture de run : `HeroSelectionNotifier.startRun` (`hero_selection_controller.dart:39-55`) — `startNewRun` puis `initializeStarterDeck`. Reprise : `SaveService.load` (`save_service.dart:131-134`, les trois `hydrate`).
- Tiroir : `DebugDrawer(inCombat:)` (`debug_drawer.dart:21-27`), affiché par `map_screen.dart:349-350` et `game_screen.dart:720-724` sous `kDebugMode && isDebugRun`.
- **Le dossier du fichier** (spec §9) : `projectRootProvider` (`content_editor_providers.dart:21-24`) remonte depuis l'exécutable jusqu'à la racine du dépôt (`project_root.dart`) ; le fichier va donc à la racine du dépôt **quel que soit le dossier courant** de `flutter run`, et le README le dit. `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>` l'emporte.
- **Pas de victoire finale dans le jeu** : `advanceToNextWorld` ouvre toujours un acte de plus ; aucune cause `victory` n'est donc branchée (YAGNI).
- **Pas de graine** de run : `run_start` n'a pas de champ `seed`.

## Review Focus

1. **Le jeu lancé hors de l'arbre source, ou sur le web** : pas de racine, pas de fichier, la console seule, aucune pastille, aucun plantage — `journalDirectory` (Task 3) et `difficultyTargetsProvider` rendent `null` ; tests Task 3 n° 5 et Task 1 n° 6.
2. **Une écriture disque qui échoue** (fichier verrouillé, disque plein) ne remonte jamais dans le jeu — Task 3 n° 4.
3. **Une run reprise en cours d'acte** : nouveau fichier, `run_start` marqué `resumed`, point de l'acte marqué `partial` — Task 4 n° 2 et Task 6 n° 8.
4. **Un combat à renforts** (ennemis en réserve) : les PV de départ comptent plateau **et** réserve ; un invoqué n'y entre pas — Task 5 n° 7.
5. **Les actions du menu de debug** (finir un combat, passer l'acte) : `advanceToNextWorld` sans boss écrit un `act_end` sur les seuls combats joués — Task 6 n° 8.

---

## Le format des événements (décidé ici, spec §10)

Une ligne = `jsonEncode` d'un objet, socle d'abord : `seq` (1, 2, …), `t` (`DateTime.toIso8601String()`), `run` (`<aaaammjj-hhmmss>-<heroClassId>`), `act`, `level` (niveau du héros), `node` (`currentNodeId`, `null` hors nœud), `type`, puis les champs du type :

| `type` | Champs |
|:---|:---|
| `run_start` | `hero`, `passive` (id ou `null`), `deck` (`[{id, rarity}]`), `signatures` (`[id]`), `version` (`String.fromEnvironment('FLUTTER_BUILD_NAME')`, `null` si vide), `resumed`, `hp`, `maxHp`, `gold` |
| `encounter` | `nodeType` (nom de `MapNodeType`, `combat` si nul), `budget` (les sept champs de `BudgetBreakdown`), `enemyLevel`, `hpMultiplier`, `damageMultiplier`, `maxEnemies`, `enemies` (`[{id, tier, hp, damage, rating}]`), `price` (somme des `rating`) |
| `turn_end` | `side` (`hero` / `enemies`), `turn`, `actors` (`[{actor, id, hp, maxHp, armor, statuses:[{id, value, duration}], dealt, raw, taken, absorbed}]`, le héros d'abord, `actor: "hero"`, puis chaque ennemi par son id d'instance), `other` (`{raw, dealt, absorbed}`, les coups reçus par le héros hors d'une action d'ennemi : riposte, statuts), `cards` (`[{id, signature}]`), `manaSpent` |
| `combat_end` | `outcome` (`victory` / `defeat`), `turns`, `heroTurns`, `enemyTurns`, `hpStart`, `hpEnd`, `maxHp`, `hpLost`, `healed`, `enemyActed`, `enemyHpStart`, `heroDealt`, `enemyRaw`, `absorbed`, `rewards` (`{gold, xp, foundCards:[id], relic:{id, rarity, taken}|null, bossCards:{offered:[id], taken:[id]}|null}`, `null` en défaite) |
| `choice` | `kind` (`levelUp`, `event`, `shop`, `rest`, `relic`, `bossCards`, `altar`), `offered` (`[{id, rarity?, amount?, price?}]`), `taken` (`[id]`, vide = refusé) |
| `economy` | `source`, `resource` (`gold` / `xp` / `deck`), pour `gold` et `xp` : `delta`, `balance` (et `levelsGained` pour `xp`) ; pour `deck` : `added:[id]`, `removed:[id]`, `balance` (taille du deck) |
| `act_end` | le point d'acte, `ActReport.toJson` (Task 2) |
| `run_end` | `cause` (`death` / `abandoned` / `reloaded`), `act`, `level` |

Par acteur, `dealt` = PV réellement retirés à l'adversaire, `raw` = la même chose avant Armure, `taken` = PV perdus, `absorbed` = Armure consommée par les coups. Pour le héros, `dealt` et `raw` sont les sommes de `taken` et de `taken + absorbed` des ennemis ; pour un ennemi, ce sont ses coups pendant son action (attribution par `enemyActs`).

---

### Task 1 : Les cibles — le fichier et son verdict

**Files :**
- Create : `tool/run_journal/difficulty_targets.json`
- Create : `lib/models/journal/difficulty_targets.dart`
- Create : `lib/game/services/journal/journal_providers.dart` (le seul `difficultyTargetsProvider` à cette tâche)
- Test : `test/unit/journal/difficulty_targets_test.dart`

**Interfaces :**
- Produces :
  - `enum Criterion { killDeathRatio, combatTurns, neverActed, wear, armorAbsorbed, powerRatio, economy }`, chacun avec `String get key` : `kill_death_ratio`, `combat_turns`, `never_acted`, `wear`, `armor_absorbed`, `power_ratio`, `economy`.
  - `enum Verdict { inTarget, edge, outOfTarget }` avec `String get key` : `in`, `edge`, `out`.
  - `class TargetRange { final double? min; final double? max; Map<String, Object?> toJson(); }`
  - `class DifficultyTargets { factory DifficultyTargets.fromJson(Map<String, Object?> json); TargetRange? rangeFor(Criterion c, String cell, {required int act}); Verdict? verdict(Criterion c, String cell, double? value, {required int act}); }`
  - `final difficultyTargetsProvider = Provider<DifficultyTargets?>(…)`.

Le fichier (valeurs de départ de la spec §6 ; les marges sont celles de ce plan, acceptées par le propriétaire le 05/12) :

```json
{
  "criteria": {
    "kill_death_ratio": { "all": { "min": 2, "max": 4 }, "margin": 0.5 },
    "combat_turns": {
      "combat": { "min": 2, "max": 4 },
      "elite": { "min": 3, "max": 6 },
      "boss": { "min": 5, "max": 8 },
      "margin": 0.5
    },
    "never_acted": { "all": { "max": 0.10 }, "margin": 0.05 },
    "wear": {
      "combat": { "min": 0.05, "max": 0.15 },
      "elite": { "min": 0.15, "max": 0.30 },
      "boss": { "min": 0.25, "max": 0.50 },
      "margin": 0.03
    },
    "armor_absorbed": { "all": { "max": 0.70 }, "margin": 0.05 },
    "power_ratio": { "last": { "min": 0.9, "max": 1.2 }, "margin": 0.05 }
  },
  "acts": {}
}
```

Règles : une entrée de critère porte des **cellules** (`all`, ou un nom de `MapNodeType`, ou `last`) et une `margin` ; `acts` (`{"2": {"combat_turns": {…}}}`) **remplace l'entrée entière** du critère pour cet acte. `economy` n'a jamais de cible. Une clé de critère inconnue, une cellule sans `min` ni `max`, ou une `margin` absente lèvent `FormatException` qui nomme la clé. Verdict : `null` si la valeur ou la plage manque ; `inTarget` si `min ≤ v ≤ max` (une borne absente ne borne pas) ; `edge` si `v` est hors plage d'au plus `margin` ; sinon `outOfTarget`.

`difficultyTargetsProvider` : `null` si `!kDebugMode`, si `contentFileSystemProvider` ou `projectRootProvider` est `null`, ou si `<racine>/tool/run_journal/difficulty_targets.json` n'existe pas ; un fichier illisible imprime `[journal] cibles illisibles : <erreur>` par `debugPrint` et rend `null` (le jeu ne s'arrête pas pour un outil de développement).

- [ ] **Step 1 : Écrire les tests** — `group('DifficultyTargets', …)` :
  1. `'les cibles livrees se lisent et couvrent les six criteres'` : `DifficultyTargets.fromJson(jsonDecode(File('tool/run_journal/difficulty_targets.json').readAsStringSync()))` ; pour chaque `Criterion` sauf `economy`, au moins une cellule a une plage (`rangeFor(c, cell, act: 1) != null` pour `all`, `combat` ou `last` selon le critère).
  2. `'une plage min max rend dans la cible, a la limite, hors cible'` : `kill_death_ratio` 2–4, marge 0,5 : `3.0 → inTarget`, `4.4 → edge`, `1.4 → outOfTarget`, `2.0 → inTarget`.
  3. `'une borne seule ne borne que d un cote'` : `never_acted` max 0,10, marge 0,05 : `0.0 → inTarget`, `0.12 → edge`, `0.2 → outOfTarget`.
  4. `'une surcharge d acte remplace le critere entier'` : `acts: {"2": {"combat_turns": {"combat": {"min": 1, "max": 2}, "margin": 0}}}` : `verdict(combatTurns, 'combat', 3, act: 1) == inTarget`, `act: 2 → outOfTarget`, et `rangeFor(combatTurns, 'elite', act: 2) == null`.
  5. `'sans valeur, sans cellule ou pour l economie, pas de verdict'` : `verdict(wear, 'combat', null, act: 1) == null` ; `verdict(combatTurns, 'relicExchange', 3, act: 1) == null` ; `verdict(economy, 'goldGained', 100, act: 1) == null`.
  6. `'une cle inconnue leve en la nommant'` : `fromJson({'criteria': {'speed': {...}}})` lève `FormatException` dont le message contient `speed`.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/difficulty_targets_test.dart` — échec (fichiers absents).
- [ ] **Step 3 : Écrire le JSON, le modèle et le provider.**
- [ ] **Step 4 : Relancer** — `+6: All tests passed!` ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): les cibles de difficulte, leur fichier et leur verdict`.

---

### Task 2 : Les sept critères — fonctions pures

**Files :**
- Create : `lib/models/journal/combat_record.dart` (`CombatRecord`, `EconomyTally`)
- Create : `lib/models/journal/act_report.dart` (`CriterionCell`, `CriterionReport`, `ActReport`)
- Create : `lib/game/systems/journal/act_report_rules.dart`
- Test : `test/unit/journal/act_report_rules_test.dart`

**Interfaces :**
- Consumes : `Criterion`, `Verdict`, `TargetRange`, `DifficultyTargets` (Task 1).
- Produces :
  - `class CombatRecord` (immuable, constructeur nommé, tous `required`) : `MapNodeType nodeType`, `int turns`, `int heroTurns`, `int enemyTurns`, `int enemyHpStart`, `int heroHpStart`, `int heroMaxHp`, `int heroDealt`, `int enemyRaw`, `int absorbed`, `int hpLost`, `int healed`, `bool enemyActed`, `bool victory`, `double playerPower`, `double expectedPower`, `double finalBudget`, `double price`.
  - `class EconomyTally` (immuable, défauts à 0 / vide) : `int goldGained`, `int goldSpent`, `int cardsAdded`, `int cardsRemoved`, `int deckSize`, `Map<RewardRarity, int> levelUpOffered` ; `EconomyTally copyWith(…)`.
  - `class CriterionCell { final double? value; final int samples; final TargetRange? target; final Verdict? verdict; }`
  - `class CriterionReport { final Criterion criterion; final Map<String, CriterionCell> cells; }` (ordre d'insertion = ordre d'affichage).
  - `class ActReport { final int act; final bool partial; final int combats; final List<CriterionReport> criteria; Map<String, Object?> toJson({List<ActReport> previous = const []}); }`
  - `abstract final class ActReportRules` :
    - `static double? killDeathRatio(CombatRecord c)`
    - `static ActReport compute({required int act, required bool partial, required List<CombatRecord> combats, required EconomyTally economy, required DifficultyTargets? targets})`

Les définitions (spec §6 et §9), sur les `combats` de l'acte, dans l'ordre où ils ont fini :

| Critère | Cellules | Valeur |
|:---|:---|:---|
| `killDeathRatio` | `all` | moyenne de `killDeathRatio(c)` non nuls ; `samples` = leur nombre. `killDeathRatio(c)` = `ttd / ttk` avec `ttk = enemyHpStart / (heroDealt / heroTurns)` et `ttd = heroHpStart / (enemyRaw / enemyTurns)` ; `null` si `!enemyActed` ou si `heroDealt`, `enemyRaw`, `heroTurns` ou `enemyTurns` vaut 0 |
| `combatTurns` | `combat`, `elite`, `boss` | moyenne de `turns` par type ; type absent → `value: null` |
| `neverActed` | `all` | combats `victory && !enemyActed` ÷ tous les combats ; `null` sans combat |
| `wear` | `combat`, `elite`, `boss` | moyenne de `(hpLost − healed) / heroMaxHp` par type (non bornée : un combat qui soigne plus qu'il ne coûte est négatif) |
| `armorAbsorbed` | `all` | `Σ absorbed / Σ enemyRaw` ; `null` si `Σ enemyRaw == 0` |
| `powerRatio` | `last`, `priceToBudget` | `last` = `playerPower / expectedPower` du dernier combat ; `priceToBudget` = moyenne de `price / finalBudget` (sans cible) |
| `economy` | `goldGained`, `goldSpent`, `cardsAdded`, `cardsRemoved`, `deckSize`, puis `offered_<rareté>` pour chaque `RewardRarity` dans l'ordre de l'enum | les valeurs de `EconomyTally`, jamais de verdict |

Chaque cellule reçoit `target: targets?.rangeFor(…, act:)` et `verdict: targets?.verdict(…, act:)`. `toJson` : `{act, partial, combats, criteria: [{id: criterion.key, cells: {<cell>: {value, samples, target, verdict}}, history: [{act, cells: {<cell>: value}}]}]}`, `history` tiré de `previous` dans l'ordre reçu, `verdict` en `Verdict.key` ou `null`.

- [ ] **Step 1 : Écrire les tests** (un `CombatRecord` de base en fixture locale, `copyWith` d'appoint inutile : un constructeur `_combat({…})` à défauts dans le test) :
  1. `'tours pour mourir sur tours pour tuer d un combat'` : `enemyHpStart: 60, heroDealt: 40, heroTurns: 2, heroHpStart: 80, enemyRaw: 20, enemyTurns: 2, enemyActed: true` → `closeTo(8 / 3, 1e-9)`.
  2. `'un combat sans action ennemie ou sans degats sort du critere 1'` : `enemyActed: false` → `null` ; `enemyRaw: 0` → `null` ; `compute` sur `[ratio 2.0, exclu, ratio 4.0]` → cellule `all` `value 3.0, samples 2`.
  3. `'duree moyenne par type de noeud, type absent sans verdict'` : combats `turns` 1 et 3 (`combat`), 5 (`boss`) → `combat 2.0`, `boss 5.0`, `elite` `value null, verdict null` (cibles livrées).
  4. `'part des combats gagnes avant toute action ennemie'` : 4 combats dont 1 `victory && !enemyActed` → `0.25`.
  5. `'usure par type, soins deduits'` : `hpLost 20, healed 5, heroMaxHp 100` (`combat`) → `0.15`.
  6. `'part des degats bruts arretes par l Armure'` : `absorbed 10/20`, `enemyRaw 20/30` → `0.6` ; tous `enemyRaw 0` → `null`.
  7. `'puissance du dernier combat et prix face au budget'` : derniers `playerPower 174, expectedPower 145` → `last ≈ 1.2` ; `price/finalBudget` 40/40 et 60/40 → `priceToBudget 1.25`, `verdict null`.
  8. `'l economie s affiche sans verdict'` : `EconomyTally(goldGained: 120, goldSpent: 75, cardsAdded: 3, cardsRemoved: 1, deckSize: 14, levelUpOffered: {RewardRarity.epic: 2})` → cellules `goldGained 120`, `deckSize 14`, `offered_epic 2`, `offered_common 0`, tous `verdict null`.
  9. `'compute remplit les verdicts depuis les cibles, et rien sans cibles'` : un acte de deux combats `combat` à `turns 1` → `combatTurns.combat.verdict == outOfTarget` avec les cibles livrées ; `targets: null` → aucune cellule n'a de verdict ; `partial: true` se retrouve dans le rapport.
  10. `'toJson porte les criteres, les cellules et l historique'` : `toJson(previous: [rapportActe1])` → `criteria` de longueur 7, premier `id == 'kill_death_ratio'`, `cells.all.verdict` en chaîne, `history.first.act == 1`.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/act_report_rules_test.dart` — échec.
- [ ] **Step 3 : Écrire les modèles et `ActReportRules`.**
- [ ] **Step 4 : Relancer** — `+10` ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): les sept criteres du point d acte, en fonctions pures`.

---

### Task 3 : L'événement et ses deux sorties

**Files :**
- Create : `lib/models/journal/journal_event.dart`
- Create : `lib/game/services/journal/journal_sinks.dart`
- Modify : `lib/game/services/journal/journal_providers.dart` (ajoute `journalSinksProvider`, `journalClockProvider`, `journalDirectory`, `journalFileName`)
- Modify : `lib/services/content_editor/content_file_system.dart` (ajoute `appendFile`), `lib/services/content_editor/content_file_system_io.dart`
- Modify : `test/unit/content_editor/entity_writer_test.dart` (`_FlakyFileSystem`, l. 806) et `test/widget/content_editor_screen_test.dart` (`_NoProcessFileSystem`, l. 1058) : ils `implements ContentFileSystem` et doivent gagner `appendFile` (le premier l'écrit dans `files`, le second délègue à `_disk`)
- Modify : `.gitignore` (ajoute `/run_journal/` sous un commentaire « Journal de run, outil de developpement »)
- Test : `test/unit/journal/journal_output_test.dart`

**Interfaces :**
- Produces :
  - `class JournalEvent { const JournalEvent({required int seq, required DateTime at, required String runId, required int act, required int level, required String? nodeId, required String type, Map<String, Object?> fields = const {}}); Map<String, Object?> toJson(); String toJsonLine(); }`
  - `abstract interface class JournalSink { void write(String fileName, String line); }`
  - `class ConsoleJournalSink implements JournalSink` — `debugPrint('[journal] $line')`, la ligne exacte (spec §9).
  - `class FileJournalSink implements JournalSink { FileJournalSink(ContentFileSystem fs, String directory); Future<void> get idle; }` — crée le dossier au premier écrit s'il n'existe pas, puis enchaîne les ajouts dans un `Future` unique (`_tail = _tail.then(…)`) pour garder l'ordre sans bloquer la boucle de jeu ; chaque ajout est vidé sur disque (`flush: true`) ; une erreur est attrapée, imprimée une fois (`[journal] ecriture impossible : …`), et les écritures suivantes sont tentées.
  - `Future<void> ContentFileSystem.appendFile(String path, String contents)` ; l'implémentation `dart:io` : `File(path).writeAsString(contents, mode: FileMode.append, flush: true)`.
  - `String? journalDirectory({required String override, required String? projectRoot})` — `override` non vide → lui (antislashs en `/`, sans `/` final) ; sinon `'$projectRoot/run_journal'` ; sinon `null`.
  - `String journalFileName(DateTime start, String heroClassId)` → `run_<aaaa-mm-jj_hh-mm-ss>_<heroClassId>.jsonl`, chiffres sur deux positions.
  - `final journalSinksProvider = Provider<List<JournalSink>>(…)` — hors `kDebugMode` : `const []` ; sinon `[ConsoleJournalSink(), if (dir != null && fs != null) FileJournalSink(fs, dir)]`, `dir = journalDirectory(override: const String.fromEnvironment('RUN_JOURNAL_DIR'), projectRoot: ref.watch(projectRootProvider))`.
  - `final journalClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);`

- [ ] **Step 1 : Écrire les tests** :
  1. `'un evenement s ecrit en une ligne, socle d abord'` : `JournalEvent(seq: 3, at: DateTime(2026, 12, 5, 14, 3, 12), runId: 'r', act: 2, level: 4, nodeId: 'n_1', type: 'encounter', fields: {'price': 40.0})` → `toJsonLine()` sans `\n` ; `jsonDecode(...).keys.toList()` commence par `['seq', 't', 'run', 'act', 'level', 'node', 'type']` puis `price`.
  2. `'la console recoit la ligne exacte prefixee'` : `debugPrint` capturé (comme `combat_debug_logger_test.dart:12-16`) ; `ConsoleJournalSink().write('f.jsonl', '{"a":1}')` → `'[journal] {"a":1}'`.
  3. `'le fichier recoit les lignes dans l ordre, dossier cree une fois'` : un `_RecordingFs extends IoContentFileSystem` (surcharge `appendFile`, `createDirectory`, `directoryExists` en mémoire) ; trois `write` puis `await sink.idle` → le fichier `'/d/run.jsonl'` vaut `'l1\nl2\nl3\n'`, `createDirectory` appelé une fois.
  4. `'une ecriture qui echoue ne leve pas et n arrete pas les suivantes'` : le premier `appendFile` lève ; `write` ×2 puis `await sink.idle` ne lève pas ; la seconde ligne est écrite ; `debugPrint` a reçu un message commençant par `[journal] ecriture impossible`.
  5. `'le dossier : l option, puis la racine, puis rien'` : `override: r'C:\tmp\j\'` → `'C:/tmp/j'` ; `override: '', projectRoot: '/repo'` → `'/repo/run_journal'` ; `override: '', projectRoot: null` → `null`.
  6. `'le nom du fichier porte la date, l heure et le heros'` : `journalFileName(DateTime(2026, 12, 5, 9, 3, 7), 'paladin') == 'run_2026-12-05_09-03-07_paladin.jsonl'`.
  7. `'appendFile ajoute sur le disque reel'` : dans `Directory.systemTemp.createTempSync()`, deux `await const IoContentFileSystem().appendFile(p, …)` → contenu concaténé ; nettoyage en `addTearDown`.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/journal_output_test.dart` — échec.
- [ ] **Step 3 : Écrire l'événement, les sorties, `appendFile` (interface, `dart:io`, deux faux), les fonctions et providers, `.gitignore`.**
- [ ] **Step 4 : Relancer** le fichier (`+7`), puis `flutter test test/unit/content_editor test/widget/content_editor_screen_test.dart` (vert) ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): l evenement, la sortie fichier et la sortie console`.

---

### Task 4 : Le contrôleur — ouvrir et clore une run

**Files :**
- Create : `lib/game/controllers/run_journal_controller.dart`
- Modify : `lib/game/controllers/hero_selection_controller.dart` (`startRun`, l. 39-55)
- Modify : `lib/services/save_service.dart` (`load`, l. 131-134)
- Create : `test/unit/journal/journal_test_support.dart` (`MemoryJournalSink`, `journalContainer(...)`)
- Test : `test/unit/journal/run_journal_run_test.dart`

**Interfaces :**
- Consumes : `JournalEvent`, `JournalSink`, `journalSinksProvider`, `journalClockProvider`, `journalFileName` (Task 3) ; `ActReport` (Task 2).
- Produces :
  - `enum RunEndCause { death, abandoned, reloaded }` (`name` en JSON).
  - `class RunJournalState { final bool active; final String? fileName; final int eventCount; final bool resumed; final List<ActReport> reports; final LiveCombatView? combat; RunJournalState copyWith(…); }` — `LiveCombatView` est déclaré ici et rempli à la Task 5 (`combat` reste `null` à cette tâche) : `class LiveCombatView { final String nodeType; final int turn; final double finalBudget; final double price; final List<ActorLine> actors; final List<String> recent; }`, `class ActorLine { final String label; final int hp; final int maxHp; final int armor; final String detail; }`.
  - `class RunJournalController extends Notifier<RunJournalState>` :
    - `void openRun({bool resumed = false})` — lit `runProvider`, `deckProvider`, `inventoryProvider` ; fixe `runId`, `fileName`, remet `seq` à 0 ; retient `_resumedAct` (l'acte de la reprise, `null` pour une run neuve) ; écrit `run_start` ; `state.active = true`.
    - `void closeRun(RunEndCause cause)` — sans effet si inactif ; écrit `run_end` (`cause`, `act`, `level`) ; `active = false`, `combat = null`.
    - `void _emit(String type, Map<String, Object?> fields)` (privé) — construit le `JournalEvent` (socle lu dans `runProvider` au moment de l'appel), l'envoie à chaque sink de `ref.read(journalSinksProvider)`, incrémente `eventCount`. Sans effet si inactif.
  - `final runJournalProvider = NotifierProvider<RunJournalController, RunJournalState>(RunJournalController.new);`
  - Support de test : `class MemoryJournalSink implements JournalSink { final List<Map<String, Object?>> events; final List<String> fileNames; }` (décode chaque ligne) ; `ProviderContainer journalContainer({MemoryJournalSink? sink, DifficultyTargets? targets})` qui surcharge `journalSinksProvider`, `difficultyTargetsProvider` et `journalClockProvider` (horloge fixe `DateTime(2026, 12, 5, 14, 0, 0)`), et `addTearDown(container.dispose)`.

Les accroches de cette tâche :
- `HeroSelectionNotifier.startRun` : **en tête**, `if (kDebugMode) ref.read(runJournalProvider.notifier).closeRun(RunEndCause.abandoned);` ; **en fin**, après `initializeStarterDeck`, `…openRun();`.
- `SaveService.load` : avant les trois `hydrate`, `…closeRun(RunEndCause.reloaded)` ; après eux, `…openRun(resumed: true)`. (`read` est un `RefReader` : `read(runJournalProvider.notifier)`.)

Fermer avant l'écriture des nouveaux états garde l'ancien fichier propre : pendant `startNewRun` et les `hydrate`, le journal est inactif et ses écouteurs (Task 5) se taisent.

- [ ] **Step 1 : Écrire les tests** (`group('RunJournal, la run', …)`, l'état de run posé par `runProvider.notifier.hydrate(RunState(...))` et le deck par `deckProvider.notifier.initializeStarterDeck([...])`, cartes tirées des fixtures de `shipped_data.dart` ou d'une `CardData` locale) :
  1. `'openRun ecrit run_start avec le heros, le passif, le deck et les signatures'` : un événement, `type == 'run_start'`, `seq == 1`, `hero == 'paladin'`, `deck` de la taille du deck avec `rarity`, `signatures` liste, `resumed == false`, `gold == 50` (inventaire `reset(initialGold: 50, …)`) ; `state.fileName == 'run_2026-12-05_14-00-00_paladin.jsonl'`, `state.eventCount == 1`.
  2. `'une run reprise ouvre un nouveau fichier marque reprise'` : `openRun(resumed: true)` → `resumed == true`, `state.resumed == true`.
  3. `'ouvrir une run pendant qu une autre est ouverte la clot en abandon'` : `HeroSelectionNotifier.startRun()` deux fois (sélection complète comme dans `hero_selection_controller_test.dart`) → événements `run_start`, `run_end` (`cause: 'abandoned'`), `run_start` ; deux `fileNames` distincts dans le sink — l'horloge du test avance d'une seconde entre les deux (surcharge locale de `journalClockProvider` par un compteur).
  4. `'un journal ferme n ecrit rien'` : sans `openRun`, `closeRun(RunEndCause.death)` puis une écriture de `runProvider` → `sink.events` vide.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/run_journal_run_test.dart` — échec.
- [ ] **Step 3 : Écrire le contrôleur, l'état, les deux accroches et le support de test.**
- [ ] **Step 4 : Relancer** le fichier (`+4`), puis `flutter test test/unit/hero_selection_controller_test.dart test/unit/save_service_test.dart` (verts, sans changement) ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): le controleur du journal, ouverture et cloture de run`.

---

### Task 5 : Les combats — rencontre, tours, bilan, combat en cours

**Files :**
- Create : `lib/game/systems/journal/encounter_record.dart`
- Modify : `lib/game/controllers/run_journal_controller.dart`
- Modify : `lib/game/controllers/combat_controller.dart` (`initializeCombat`, `applyPlayerCardPlay`, `playSignature`)
- Modify : `lib/game/controllers/combat/turn_phase_manager.dart` (`resolveEnemyIntent`)
- Modify : `lib/game/controllers/run_controller.dart` (`takeDamage`, `startTurn`)
- Modify : `lib/game/controllers/combat/status_effect_processor.dart` (ajoute `playerStatusDamage`)
- Modify : `lib/game/controllers/run/map_progression_manager.dart` (`completeCurrentNode`)
- Test : `test/unit/journal/run_journal_combat_test.dart`

**Interfaces :**
- Consumes : `RunJournalController`, `LiveCombatView`, `ActorLine`, support de test (Task 4) ; `CombatRecord` (Task 2).
- Produces :
  - `class EncounterEnemy { final String id; final int tier; final int hp; final int damage; final double rating; }`
  - `class EncounterRecord { final MapNodeType nodeType; final BudgetBreakdown budget; final int enemyLevel; final double hpMultiplier; final double damageMultiplier; final int maxEnemies; final List<EncounterEnemy> enemies; double get price; Map<String, Object?> toJson(); static EncounterRecord of({required MapNodeType? nodeType, required int act, required BudgetBreakdown budget, required int enemyLevel, required double hpMultiplier, required double damageMultiplier, required int maxEnemies, required List<EnemyInstance> enemies, required bool isBoss, required bool isElite}); }` — `of` lit `hp = stats.maxPv`, `damage = stats.might`, `tier = data.tier`, `rating = EncounterSystem.calculateCombatRating(data: …, enemyLevel:, act:, isBoss:, isElite:)` ; `nodeType` nul → `MapNodeType.combat`.
  - Sur `RunJournalController` :
    - `void encounter(EncounterRecord record)`
    - `void cardPlayed(String cardId, {required bool signature})`
    - `void enemyActs(String enemyInstanceId)`
    - `void heroHit({required int raw, required int absorbed, required int hpLost})`
    - `void nodeCompleted(MapNode node)` — à cette tâche, la seule partie combat (voir plus bas) ; la Task 6 y ajoute les choix.
    - `List<CombatRecord> get actCombats` (lecture des combats finis de l'acte courant, pour la Task 6 et les tests).
  - `static int StatusEffectProcessor.playerStatusDamage(EntityStats stats, ChargeCatalog charges)` — les dégâts bruts que les statuts du héros lui infligent au début de son tour : PV + Armure perdus par `ChargeRules.resolveOwnFire(stats, charges)`, plus la somme des `value` des statuts `poison` de l'état brûlé. Les soins (`hp_regen`) n'y entrent pas. `processPlayerStatuses` ne change pas.

Les accroches (toutes sous `if (kDebugMode)`, une ligne chacune sauf la première) :
- `initializeCombat` : après `allEnemyInstances` (l. 161), avant `state =` (l. 175) : `ref.read(runJournalProvider.notifier).encounter(EncounterRecord.of(...))` avec les valeurs déjà calculées (`budget`, `enemyLevel`, multiplicateurs, `maxEnemies`, `allEnemyInstances`). `CombatDebugLogger` ne change pas (spec §9).
- `applyPlayerCardPlay` : après `deckController.playCard(card)` : `cardPlayed(card.data.id, signature: false)`. `playSignature` : après le `state = state.copyWith(signaturesReadyOn: …)` : `cardPlayed(id, signature: true)`.
- `TurnPhaseManager.resolveEnemyIntent` : après `if (intent == null) return;`, avant `EnemyEffectResolver.resolve` : `enemyActs(enemyId)`. Un ennemi gelé ou sans intention n'agit pas.
- `RunController.takeDamage` : `final pvBefore = state.heroStats.currentPv;` à côté de `armorBefore` ; après le calcul d'`absorbed` : `heroHit(raw: amount, absorbed: absorbed > 0 ? absorbed : 0, hpLost: pvBefore - state.heroStats.currentPv)`.
- `RunController.startTurn` : juste avant `processPlayerStatuses` (l. 621) : `final raw = StatusEffectProcessor.playerStatusDamage(state.heroStats, ref.read(chargeCatalogProvider));` puis, si `raw > 0`, `heroHit(raw: raw, absorbed: min(raw, state.heroStats.armure), hpLost: 0)` — les PV perdus sont déjà comptés par l'écoute de `runProvider`.
- `MapProgressionManager.completeCurrentNode` : après l'`updateState` (l. 34-39), **avant** le test du boss (l. 41) : `if (completedNode != null) nodeCompleted(completedNode!)`.

Le fonctionnement interne (décidé ici) :
- **Ouverture** : `encounter` garde l'enregistrement en attente, écrit l'événement `encounter`, et la première écriture de `combatProvider` qui suit fixe les références : `enemyHpStart` = Σ `currentPv` de `enemies` **et** `pendingEnemies`, `heroHpStart` et `heroMaxHp` lus dans `runProvider`. Un invoqué entré plus tard n'y entre jamais.
- **Écoute de `combatProvider`** (actif et combat ouvert seulement) : pour chaque id présent dans `prev.enemies` et `next.enemies`, une baisse de `currentPv` s'ajoute au `taken` de l'ennemi et au `heroDealt` ; une baisse d'`armure` s'ajoute à son `absorbed` **sauf** dans l'écriture qui change `turnPhase` (la remise à 0 de `startEnemyTurn`). Puis les passages : `player → enemy` clôt l'intervalle en `turn_end side: hero` et compte un tour ennemi ; `enemy → player` clôt en `turn_end side: enemies` ; `isCombatEnded` faux → vrai clôt l'intervalle du camp courant, marque le combat fini (victoire) et le garde jusqu'à `nodeCompleted`.
- **Écoute de `runProvider`** (combat ouvert) : une hausse de `currentPv` du héros s'ajoute à `healed`, une baisse à `hpLost` ; une baisse de `currentMana` pendant `TurnPhase.player` s'ajoute à `manaSpent`.
- **`heroHit`** : ajoute `raw` et `absorbed` au combat ; attribue `raw`, `hpLost` (en `dealt`) à l'ennemi qui agit si `enemyActs` en a nommé un pendant la phase ennemie courante, sinon à `other` ; hors combat ouvert, ne fait rien. `enemyActs` met `enemyActed = true` ; l'ennemi qui agit est oublié à chaque `turn_end`.
- **`turn_end`** : `turn` = `turnCount` de l'écriture précédente ; `actors` lus dans l'état d'arrivée (le héros dans `runProvider`, les ennemis dans `next.enemies`, statuts `{id, value, duration}`) ; les compteurs d'intervalle remis à zéro.
- **`combat_end`** : à `nodeCompleted` d'un nœud `combat`, `elite` ou `boss` dont le combat est fini, avec `rewards` lus dans `rewardProvider` (`goldGained`, `xpGained`, `foundCards` → ids, `rolledRelic` → `{id, rarity, taken: isRelicCollected}`, `rolledCards` non vide → `{offered, taken: selectedCards}`) ; `turns` = `turnCount` final, `heroTurns` = `turns`, `enemyTurns` = passages `player → enemy`, `hpEnd` lu dans `runProvider`. Le `CombatRecord` (Task 2) rejoint `actCombats` (`playerPower`, `expectedPower`, `finalBudget` tirés de `budget`, `price` de l'enregistrement).
- **Vue en direct** : à chaque écriture de combat, `state.combat` = `LiveCombatView(nodeType, turn: next.turnCount, finalBudget, price, actors, recent)` ; héros `ActorLine(label: 'Héros', …, detail: 'Puissance <might>')`, ennemi `ActorLine(label: data.nameFr, …, detail: effectiveIntent?.nameFr ?? '—')` ; `recent` garde les **cinq** dernières lignes parmi : `'Carte <id>'` / `'Signature <id>'`, `'<nameFr> agit'`, `'Héros −<hpLost> PV (brut <raw>)'`, `'Fin du tour <n> (<héros|ennemis>)'`. `combat = null` à `combat_end`.

- [ ] **Step 1 : Écrire les tests** (`group('RunJournal, les combats', …)` ; un `openRun()` en `setUp` ; ennemis comme `goblinData` de `combat_controller_test.dart:41-53` ; les phases jouées par les méthodes publiques de `CombatController`) :
  1. `'la rencontre porte le budget et le prix de chaque ennemi'` : `initializeCombat(1, MapNodeType.combat, [goblin], …)` → un `encounter` dont `budget.finalBudget == EncounterSystem.calculateBudget(...).finalBudget`, `enemies.first.rating == EncounterSystem.calculateCombatRating(...)`, `price` = leur somme.
  2. `'la fin du tour du heros porte ses degats et ceux de l ennemi'` : `updateEnemyStats(id, stats.takeDamage(12))` puis `startEnemyTurn()` → `turn_end side hero`, acteur héros `dealt 12`, acteur ennemi `taken 12`.
  3. `'un coup de l ennemi qui agit lui est attribue, armure comprise'` : phase ennemie, Armure du héros à 4, `journal.enemyActs(id)`, `run.takeDamage(10)`, `endEnemyTurn()` → `turn_end side enemies`, ennemi `raw 10, dealt 6`, héros `taken 6, absorbed 4`.
  4. `'l excedent du coup mortel ne compte pas'` : ennemi à 5 PV, `takeDamage(12)` → héros `dealt 5`.
  5. `'un coup hors action ennemie va dans other'` : en phase joueur, `run.takeDamage(3)` → `other.raw == 3` au `turn_end` suivant, aucun ennemi `dealt`.
  6. `'les statuts du heros comptent leurs degats bruts'` (fonction pure) : `playerStatusDamage` d'un héros à `poison 4` et `hp_regen 2` → `4`.
  7. `'les PV de depart comptent la reserve, pas les invoques'` : `initializeCombat` avec plus d'ennemis que `maxEnemies` sur le plateau (réserve non vide) → le `combat_end` final porte `enemyHpStart` = Σ des PV de tous les tirés.
  8. `'une victoire avant toute action ennemie ecrit combat_end a la fin du noeud'` : ennemi tué au tour 1 (`updateEnemyStats` à 0 puis `cleanDeadEnemies`), `rewardProvider.notifier.handleVictory(...)`, `collectGoldAndXp()`, puis `run.completeCurrentNode()` sur un nœud `combat` courant → `combat_end` `outcome victory`, `enemyActed false`, `turns 1`, `rewards.gold == goldGained` ; `journal.actCombats.length == 1`.
  9. `'la vue du combat en cours suit les acteurs et garde cinq lignes'` : sept `cardPlayed` → `state.combat!.recent.length == 5`, dernière ligne `'Carte <id>'` ; `actors.first.label == 'Héros'`.
  10. `'sans run ouverte, un combat n ecrit rien'` : `closeRun(RunEndCause.abandoned)` puis `initializeCombat` et `startEnemyTurn` → aucun événement après le `run_end`.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/run_journal_combat_test.dart` — échec.
- [ ] **Step 3 : Écrire `EncounterRecord`, `playerStatusDamage`, la partie combat du contrôleur et les six accroches.**
- [ ] **Step 4 : Relancer** le fichier (`+10`), puis `flutter test` entier (2558) ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): les combats, de la rencontre au bilan`.

---

### Task 6 : La run — économie, choix, point d'acte, mort

**Files :**
- Modify : `lib/game/controllers/run_journal_controller.dart`
- Modify : `lib/game/controllers/run/player_stats_manager.dart` (`gainXp`, `applyLevelUpReward`)
- Modify : `lib/game/controllers/run_controller.dart` (`applyLevelUpReward` : paramètre `offered`)
- Modify : `lib/ui/screens/draft_screen.dart` (l. 740-758)
- Modify : `lib/game/controllers/run/map_progression_manager.dart` (`advanceToNextWorld`)
- Test : `test/unit/journal/run_journal_economy_test.dart`

**Interfaces :**
- Consumes : `ActReportRules.compute`, `EconomyTally` (Task 2) ; `difficultyTargetsProvider` (Task 1) ; `actCombats`, `nodeCompleted` (Task 5).
- Produces :
  - `void RunController.applyLevelUpReward(DraftChoice choice, {List<DraftChoice> offered = const []})` et de même `PlayerStatsManager.applyLevelUpReward`.
  - Sur `RunJournalController` : `void xpGained(int amount, int levelsGained)`, `void levelUpChosen(DraftChoice taken, List<DraftChoice> offered)`, `void actEnded()`.

Les accroches :
- `PlayerStatsManager.gainXp` : après l'`updateState`, `xpGained(amount, levelsGained)`.
- `PlayerStatsManager.applyLevelUpReward` : **en tête**, avant `if (stat == null) return;`, `levelUpChosen(choice, offered)`.
- `DraftScreen` (l. 744-758) : `ref.read(runProvider.notifier).applyLevelUpReward(choice, offered: _choices);` remonte **avant** les deux branches `isCloneOption` / `isRuneCapOption` ; l'appel de la ligne 756 disparaît. Sans changement de comportement : la méthode rend tout de suite pour le Miroir et *Transcendance* (`player_stats_manager.dart:79-80`). C'est un appel de contrôleur, pas un appel au journal : l'écran ne journalise rien.
- `MapProgressionManager.advanceToNextWorld` : **en tête**, avant le calcul de `nextAct`, `actEnded()`.

Le fonctionnement interne :
- **Économie** (écoutes ; actif seulement) : `inventoryProvider` — un changement de `gold` écrit `economy resource gold` (`delta`, `balance`) ; `deckProvider` — un changement de l'ensemble des `uniqueId` de `masterDeck` écrit `economy resource deck` (`added`, `removed` en ids de donnée, `balance` = taille) ; `xpGained` écrit `economy resource xp` (`delta`, `balance` = `heroStats.xp`, `levelsGained`). `source` : `combat` si un combat est ouvert et non fini, `reward` s'il est fini, sinon le nom du type du nœud courant, sinon `map`. Chaque mouvement alimente l'`EconomyTally` de l'acte (or gagné / dépensé, cartes ajoutées / retirées).
- **Nœud** : à chaque changement de `currentNodeId` (écoute de `runProvider`), une photo du nœud : ids et `forgeUpgrades` du deck, ids des reliques, PV ; et pour la boutique, l'ensemble des cartes vues en vente (écoute de `shopProvider` : toute carte apparue dans `cardsForSale`, plus `deckCopy`).
- **Choix** :
  - `levelUp` — `levelUpChosen` : `offered` `[{id: data.id, rarity: rarity.name, amount}]`, `taken` `[data.id]` ; les raretés proposées s'ajoutent à `levelUpOffered`.
  - `event` — écoute d'`eventProvider`, `isResolved` faux → vrai : `offered` `[{id: '<eventId>#<index>'}]`, `taken` `['<eventId>#<index du choix>']`.
  - `relic` et `bossCards` — dans `nodeCompleted` d'un combat, depuis `rewardProvider` : `relic` si `rolledRelic` (`taken` vide si sautée) ; `bossCards` si `rolledCards` non vide.
  - `shop` — `nodeCompleted` d'un nœud `shop` : `offered` = cartes vues `[{id, rarity, price: ShopController.getCardPrice(c)}]`, plus `{id: 'deck_copy'}` si une copie a été proposée et `{id: 'heal'}` ; `taken` = ids de donnée ajoutés au deck pendant le nœud, `'heal'` si `purchasedHeal`, `'purge:<id>'` par carte retirée.
  - `rest` — `nodeCompleted` d'un nœud `rest` : `offered` `[{id: 'heal'}, {id: 'sharpen'}, {id: 'remove'}]` ; `taken` déduit de la photo : PV montés → `heal`, carte retirée → `remove`, un `forgeUpgrades` changé → `sharpen`, rien → vide.
  - `altar` — `nodeCompleted` d'un nœud `relicExchange` : `offered` vide (l'offre vit dans l'écran), `taken` = reliques gagnées, puis `'sacrifice:<id>'` par relique perdue.
- **`act_end`** (`actEnded`) : `ActReportRules.compute(act: run.act, partial: run.act == _resumedAct, combats: actCombats, economy: tally.copyWith(deckSize: deck.length), targets: ref.read(difficultyTargetsProvider))` ; écrit `act_end` avec `report.toJson(previous: state.reports)` ; ajoute le rapport à `state.reports` ; vide `actCombats` et l'`EconomyTally`. Le socle de l'événement porte l'acte qui finit (l'appel précède l'incrément).
- **Mort** (écoute de `runProvider`, `isDead` faux → vrai) : si un combat est ouvert, clôt l'intervalle et écrit `combat_end outcome defeat` (`rewards: null`) ; puis `act_end` marqué `partial: true` ; puis `closeRun(RunEndCause.death)`.

- [ ] **Step 1 : Écrire les tests** (`group('RunJournal, la run et l acte', …)`, `openRun()` en `setUp`) :
  1. `'un gain et une depense d or ecrivent leur mouvement et le solde'` : nœud courant `shop` ; `gainGold(30)` puis `spendGold(20)` → deux `economy` `resource gold`, `delta 30` puis `-20`, `balance` 80 puis 60, `source 'shop'`.
  2. `'une carte ajoutee puis retiree ecrit le deck et sa taille'` : `addCardToMasterDeck`, `removeCardById` → `added: [id]`, puis `removed: [id]`, `balance` correct.
  3. `'l XP gagnee ecrit son mouvement et les niveaux'` : `gainXp(seuil + 5)` → `economy resource xp`, `delta`, `levelsGained 1`.
  4. `'la recompense de niveau ecrit l offre, sa rarete et la prise'` : trois `DraftChoice` (épique, rare, commune) ; `applyLevelUpReward(choices[1], offered: choices)` → `choice kind levelUp`, `offered.length 3` avec `rarity`, `taken [choices[1].data.id]` ; au point d'acte suivant, `offered_epic 1`.
  5. `'un choix d evenement ecrit les options et celle prise'` : `eventProvider.notifier.setEvent(event)` puis `selectChoice(event.choices[1], [])` → `offered` de la longueur des choix, `taken ['<id>#1']`.
  6. `'la boutique ecrit a sa sortie les cartes vues et les achats'` : nœud `shop`, `initializeShop(...)`, `buyCard(c, prix)`, `buyHeal(...)`, `completeCurrentNode()` → `choice kind shop`, `taken` contient `c.data.id` et `heal`.
  7. `'le repos deduit le soin pris'` : nœud `rest`, `heal(20)` sur un héros blessé, `completeCurrentNode()` → `choice kind rest`, `taken ['heal']`.
  8. `'passer l acte ecrit le point d acte et le remet a zero'` : un combat fini (comme Task 5 n° 8), puis `run.advanceToNextWorld()` → un `act_end` dont le socle `act == 1`, `combats 1`, sept critères, `partial false` ; `state.reports.length == 1` ; `actCombats` vide. Avec `openRun(resumed: true)` en tête au lieu de `openRun()` → `partial true`.
  9. `'le boss ecrit combat_end, ses choix, puis act_end'` : nœud `boss` courant, combat fini, `handleVictory` avec une relique tirée, `collectRelic()`, `collectGoldAndXp()`, `completeCurrentNode()` → la suite des `type` à partir du `combat_end` est `combat_end`, `choice` (`relic`), `act_end`.
  10. `'la mort en combat ecrit la defaite, le point partiel et la fin de run'` : combat ouvert, `run.takeDamage(999)` → `combat_end` (`defeat`), `act_end` (`partial true`), `run_end` (`cause death`), dans cet ordre ; `state.active == false`.
- [ ] **Step 2 : Lancer** `flutter test test/unit/journal/run_journal_economy_test.dart` — échec.
- [ ] **Step 3 : Écrire la partie run du contrôleur, les quatre accroches, le déplacement de l'appel dans `DraftScreen`.**
- [ ] **Step 4 : Relancer** le fichier (`+10`), puis `flutter test` entier (2568) ; `dart analyze` propre.
- [ ] **Step 5 : Commit** — `feat(journal): economie, choix, point d acte et fin de run`.

---

### Task 7 : L'onglet Journal, le README, la vérification dans le jeu

**Files :**
- Create : `lib/ui/widgets/debug/tabs/debug_journal_tab.dart`
- Modify : `lib/ui/widgets/debug/debug_drawer.dart`
- Modify : `lib/ui/screens/map_screen.dart` (l. 349-350), `lib/ui/screens/game_screen.dart` (l. 720-724)
- Create : `tool/run_journal/README.md`
- Modify : `CLAUDE.md` (section « Tooling » : `tool/` porte aussi `run_journal/`, les cibles et le README du journal ; une phrase, un lien)
- Create : `docs/superpowers/reports/<date du jour>-journal-de-run-tests-manuels.md`

**Interfaces :**
- Consumes : `runJournalProvider`, `RunJournalState`, `LiveCombatView`, `ActorLine` (Tasks 4-5) ; `ActReport`, `CriterionCell`, `Verdict` (Task 2) ; `debugRunProvider`.
- Produces :
  - `class DebugJournalTab extends ConsumerWidget` — ne lit que `ref.watch(runJournalProvider)`.
  - `DebugDrawer({required bool inCombat, required bool debugRun})`.

Le tiroir :
- Onglets : en combat, `[if (debugRun) ('Combat', DebugCombatTab()), ('Journal', DebugJournalTab())]` ; sur la carte, `[if (debugRun) …les quatre…, ('Journal', DebugJournalTab())]`. La barre d'onglets n'apparaît qu'à plus d'un onglet (règle existante).
- La poignée affiche `DEBUG` dans une run de debug, `JOURNAL` sinon.
- `map_screen.dart` : `if (kDebugMode) Positioned.fill(child: DebugDrawer(inCombat: false, debugRun: ref.watch(debugRunProvider).isDebugRun))`. `game_screen.dart` : la condition perd `isDebugRun` et garde `!runState.isDead && !_showDraft` ; même passage de `debugRun`.

L'onglet (spec §7, maquette validée) — trois blocs dans une colonne défilante de 360 px :
1. **Point du dernier acte** (absent tant que `reports` est vide) : titre `Acte <n>` (+ ` — partiel`) ; une ligne par critère et par cellule à cible (`combatTurns` et `wear` : trois sous-lignes normal / élite / boss) : pastille (vert `inTarget`, orange `edge`, rouge `outOfTarget`, rien sans verdict), libellé court, valeur de chaque acte de `reports` (`—` si `null`), cible (`2–4`, `< 10 %`). Formats : rapports à deux décimales, tours à une, parts en `%` entiers. L'économie en une ligne de chiffres, sans pastille.
2. **Combat en cours** (si `combat != null`) : `<nodeType> · tour <n>`, `budget <finalBudget> · prix <price>`, une ligne par `ActorLine` (`label  hp/maxHp  🛡armor  detail`), puis les lignes de `recent`.
3. **Pied** : `fileName` (ou `journal inactif`) et `<eventCount> événements`.

Le README (`tool/run_journal/README.md`), en français, court : ce qu'est le journal ; où est le fichier (`<racine du dépôt>/run_journal/`, trouvé depuis l'exécutable et non le dossier courant ; `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>`) ; la console (`[journal] ` + la ligne exacte, le repli du build web) ; les types d'événements (renvoi à la table de ce plan et à la spec §5) ; une dernière ligne tronquée si le jeu est tué, à ignorer à la lecture ; comment changer une cible (le fichier JSON, ses cellules, sa marge, `acts`) sans code ; ce que Claude fait en direct (spec §7 : silence jusqu'à `act_end`, puis le tableau des sept critères et deux ou trois lignes).

- [ ] **Step 1 : Écrire l'onglet, le tiroir, les deux écrans.** `dart analyze` propre ; `flutter test` entier vert (2568, aucun test ajouté : D77).
- [ ] **Step 2 : Vérifier l'absence du journal en release** : `flutter build web --release`, puis `grep -c "\[journal\]" build/web/main.dart.js` → `0`. (Le web suffit : `kDebugMode` est la même constante sur toutes les plateformes.)
- [ ] **Step 3 : Jouer une run dans le jeu lancé** — `flutter run -d windows` (ou, si Smart App Control bloque l'exécutable, le build web de debug, la console seule) : une run normale jusqu'à la fin de l'acte 1. Constater : le fichier `run_journal/run_<…>.jsonl` à la racine du dépôt, qui grossit au fil du jeu ; chaque ligne lisible par `jsonDecode` ; les mêmes lignes dans la console, préfixées ; un `act_end` au passage d'acte ; l'onglet Journal seul dans le tiroir, poignée `JOURNAL`, son point d'acte égal à l'`act_end` du fichier. Puis une run de debug : Journal s'ajoute aux onglets existants. Noter ce qui a été vu dans le fichier de tests manuels.
- [ ] **Step 4 : Écrire le README, la ligne de `CLAUDE.md`, et le fichier de tests manuels** — M1 à M6 : (M1) le fichier à la racine et la console ; (M2) l'onglet seul et la poignée `JOURNAL` en run normale ; (M3) l'onglet ajouté en run de debug, carte et combat ; (M4) le combat en cours qui suit les tours ; (M5) le point d'acte de l'onglet identique à l'`act_end` du fichier, pastilles comprises ; (M6) une run reprise depuis la sauvegarde : nouveau fichier, `resumed`, point d'acte marqué partiel. Chaque test : ce qu'on fait, ce qu'on doit voir, et le résultat du Step 3 quand il l'a couvert.
- [ ] **Step 5 : Commit** — `feat(journal): l onglet Journal du tiroir de debug et le README` (y compris `CLAUDE.md` et le fichier de tests manuels ; jamais `build/`).

---

## Ce qui reste à arbitrer par le propriétaire

Les points 1 à 3 sont tranchés par le propriétaire le 05/12 ; le point 4 est un constat, sans décision à prendre.

1. ~~**Les marges « à la limite »**~~ — **tranché le 05/12 : acceptées par le propriétaire** (0,5 pour les rapports et les tours, 5 points pour les parts, 3 points pour l'usure). Elles vivent dans `tool/run_journal/difficulty_targets.json` : les changer plus tard ne touche aucun code.
2. **La riposte compte dans les dégâts bruts des ennemis** (critère 1) — **validé par le propriétaire le 05/12** : elle frappe le héros comme une attaque ; elle n'est en revanche **pas** une « action » au sens du critère 3 (seul `resolveEnemyIntent` en est une).
3. **Le dénominateur du critère 3** : tous les combats de l'acte, défaites comprises — **validé par le propriétaire le 05/12**.
4. **La victoire finale** : le jeu n'en a pas (les actes s'enchaînent sans fin) ; aucun `run_end` de victoire n'est branché tant qu'elle n'existe pas.
