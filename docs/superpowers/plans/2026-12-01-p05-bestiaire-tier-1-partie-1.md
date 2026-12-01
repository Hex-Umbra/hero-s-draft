# P-05 vague 4, partie 1 — les mécanismes du tier 1 et le prix d'un effet — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** le moteur du tier 1, sans aucun ennemi neuf — la place d'un ennemi et le plateau de cinq places et six ennemis ; l'intention à deux effets (un coup, puis un statut ou une charge posés sur le héros, un vol de vie ou un larcin) ; le prix d'un effet ; les traits, l'esquive et la riposte dans le coup du héros ; ce que le joueur en lit — chaque mécanisme gardé par un test sur un ennemi de test, et **le jeu jouant exactement comme en `0.6.3` avec ses quatre ennemis**.

**Architecture :** `EnemyData` gagne `place` et `traits` ; `EncounterSystem` compte des places (le prix × place, la composition, `fitsOnBoard` et `boardEntrants`, la seule règle que l'ouverture du combat et la réserve lisent). La table `EnemyEffect.castable` dit le rôle de chaque ligne (tête ou complément) et si elle a un prix ; l'interprète côté ennemi tient un contexte de résolution (`EnemyStrike`) et reçoit l'inventaire. Les traits (`lib/models/enemy_trait.dart`) se lisent par `EnemyTraitRules` ; l'esquive et la riposte entrent dans le seul coup du héros, `DamageEffectStrategy._strike`, avec un registre des coups par résolution (`StrikeLedger`) que lisent la pose des statuts (B138), l'éclaboussure (B145) et la Marque du Mage (B143). Flame lit le journal des traits et le butin par différence ; aucun champ neuf sur `CombatState` ni `RunState`.

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test`.

**Spec :** `docs/superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design.md`, en entier — décisions §1.1 (dont **B138 à B145**, cadrage §1.13, qui font foi), arbitrages A1 à A22 (§1.2), état mesuré §2.1, contenu §3 à §9, **découpage §10 (partie 1)**, « Pour le Review Focus du plan » ; ses vérifications, `docs/superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design-verifications.md` (arbitrages O1 à O7, déjà repris par la spec). **Ne rouvrir aucun de ces arbitrages.**

Branche : `feat/v0.6.4-bestiaire-tier-1`, sans en créer, un commit par tâche. Base de tests : **2165**, re-mesurée le 01/12 sur `0ce15c96` (`flutter test` → `+2165: All tests passed!`). Total attendu à la fin : **2279**. Toute référence `fichier:ligne` est lue le 01/12 sur `0ce15c96` ; les tâches tardives désignent aussi les endroits par symbole, leurs fichiers ayant bougé avant elles.

**Ordre d'exécution : 1 → 2 → … → 9**, strictement : chaque tâche s'écrit sur le code que la précédente a laissé.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 17 | 9 | 26 | 4 | 16 | 31 | 6 | 5 | 0 |
| `flutter test` | 2182 | 2191 | 2217 | 2221 | 2237 | 2268 | 2274 | 2279 | 2279 |

Aucun test n'est retiré ; sept sont réécrits sans changer le compte (Tasks 1 et 3, nommés).

---

## Contraintes globales

Elles valent pour chaque tâche :

- `dart analyze` doit rendre `No issues found!` et `flutter test` être entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- Jamais `dart format` ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (`git add` par chemin, jamais `git add -A`), les restaurer par `git restore` s'ils apparaissent modifiés ; `pubspec.lock` ne s'indexe pas non plus.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit (Tasks 3 et 7).
- Après une suppression ou un déplacement sous `assets/` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge (aucun n'est prévu en partie 1).
- Tout texte joueur d'un JSON porte `_fr` et `_en` ; un id est le nom de son fichier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart` (aucun n'est prévu en partie 1).
- Les trois couches de `CLAUDE.md` ne se mélangent pas ; pas de code sans lecteur, pas de code mort.
- Tests : calculs, données, contrôleurs seulement (ADR-113), aucun test de widget.
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/`.
- **(propre à la partie 1)** aucun fichier sous `assets/data/` ne change, et `test/unit/enemy_phase_characterization_test.dart` n'est pas modifié. Les données des sept ennemis, les sprites, le larcin du Gobelin et l'amendement de `_spriteFaults` sont de la partie 2.

## Review Focus

Les cinq modes d'échec les plus probables que la spec implique et qu'aucun test du dépôt ne garde encore ; chacun a son test dans la tâche nommée. Les autres trous de « Pour le Review Focus du plan » (spec, fin) sont confiés un à un à leur tâche, ligne « Trous confiés ». **Ceux qui ne se vérifient que sur les vraies données sont de la partie 2** : la règle de B130 sur les onze ennemis, les lectures du Gobelin dans le filet, la règle stricte des héros après l'amendement de `_spriteFaults`, le calque Ombre du Corbeau et `build/unit_test_assets` après l'export ; et la ligne « parcours » de spec §9, « chaque riposte de chaque ennemi livré, par tous leurs lecteurs » — aucun ennemi livré ne porte de trait en partie 1 : la partie 2 l'ajoute au test `chaque intention de chaque ennemi livre est lue` (`enemy_intent_test.dart:425`), qui lira aussi les effets des ripostes.

1. **Deux règles du plateau** : un `5` ou un `enemies.length <` restés dans le contrôleur, ou une réserve qui laisse passer un rat devant un ennemi d'une place qui ne tient pas, font deux règles là où la spec n'en veut qu'une (A5, B19). → **Task 1** : `la file stricte : une tete d une place bloque les rats qui la suivent`, `six ennemis d une place poses par le debug, puis un mort : personne n entre`, `maxEnemiesOnBoard vaut EncounterSystem.boardEnemies` ; **Task 9** : les greps.
2. **La riposte d'un porteur tué** : `_strike` reçoit l'instantané `enemy`, aux PV d'avant le coup (`strategies.dart:112-120`), et le mort reste dans `state.enemies` jusqu'au nettoyage (`combat_controller.dart:354`) ; lire la vie sur l'instantané, ou sur la présence, fait riposter un mort (B135). → **Task 6** : `un porteur tue par le coup ne riposte pas, encore present a 0 PV`.
3. **L'écho qui garde le registre ou les jets** de la première résolution : une carte manquée puis touchée marquerait faux, une riposte ne tirerait qu'une fois. → **Task 6** : `B138 : ce qui precede tout coup se pose ; l echo ouvre un registre neuf`, `B143 par l echo : manque puis touche, l ennemi n est pas un manque` et `l echo : la seconde resolution a ses propres jets`.
4. **Le larcin et le Poison quand l'Armure prend tout le coup** : une stratégie qui lirait `EnemyStrike.hpLost` ne poserait rien ; seul le vol de vie lit les PV perdus. → **Task 3** : `le larcin et le Poison se posent meme quand l Armure prend tout le coup`.
5. **Le +6 compté deux fois, ou sur la Puissance** : un slime qui pose une charge et riposte paie 6, pas 12 ; la Puissance de l'Orc ne paie rien (A4). → **Task 4** : `un ennemi qui porte un effet paie 6, une fois` et `la Puissance et l Armure ne paient rien` ; **Task 5** : `carriesEffect : un trait suffit, et le +6 ne se compte qu une fois`.

## Décisions du plan

Classe T, tranchées par l'arbre du fichier d'orchestration §5 (« le brainstorm » s'y lit « le cadrage ») ; aucune n'est visible du joueur. Aucune question P ni D n'est née en écrivant.

| # | Question | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---:|
| D1 | Comment l'ouverture et la réserve lisent `fitsOnBoard` | Deux boucles recopiées dans le contrôleur | `EncounterSystem.boardEntrants(board, queue)` : combien de têtes de la file entrent, dans l'ordre ; les deux écrivains l'appellent | 5, puis 8 |
| D2 | `Wave replenishment pulls from reserve…` (`test/encounter_system_test.dart:335-428`) pose un plateau de deux ennemis et une réserve de deux, état que le jeu n'atteint pas ; la règle de A5 y fait entrer les deux réservistes là où l'ancienne en faisait entrer un | Borner les entrants aux places libérées par les morts (bloquerait l'ennemi d'une place derrière deux rats morts l'un après l'autre, contre A5) ; garder le plateau à deux en changeant les attentes | Le plateau du test passe à cinq slimes, l'état que l'ouverture laisse ; son nom et son propos restent | 1 (A5), puis 8 |
| D3 | Les messages de refus | — | Textes exacts aux Tasks 1, 3 et 5 ; un indice compte depuis 0, comme le chemin `intents[0]` de l'éditeur | 5 |
| D4 | Où se lit le rôle d'un effet | Un champ sur `EnemyEffect` | `EnemyEffect.line`, la ligne de `castable` qui l'admet : une seule déclaration, que le chargement, les pastilles et le prix lisent | 5 |
| D5 | Le découpage des tâches | Un format sans stratégies ni lecteurs, rouge aux trois parcours de la table | La table, ses stratégies et ses lecteurs dans une même tâche (Task 3) : `enemy_intent_test.dart:402` et `enemy_effect_resolver_test.dart:161` les lisent ensemble ; `carriesEffect` en deux temps, les intentions (Task 4) puis les traits (Task 5) | 8 |
| D6 | Où vit le registre des coups, et d'où viennent les jets des traits | Un second paramètre `Random` sur `EffectStrategy.resolve` (la spec n'en veut qu'un) ; un fichier neuf sous `effects/` (hors de la preuve §9) ; `Random()` en dur dans `_strike` (l'écho par la Marque ne se testerait pas) | `StrikeLedger` dans `effect_strategy.dart`, qui porte aussi la source des jets ; `resolveCard` tire l'écho et les jets d'une même source, `random ?? Random()` | 5, puis 8 |
| D7 | Ce que `_strike` rend | Un booléen sur le registre seul | `({int dealt, bool landed})` : les dégâts du vol de vie, et si le coup a porté (B145, B138) | 8 |
| D8 | Le jet d'un trait | Deux corps d'une ligne, esquive et riposte | `EnemyTraitRules.rolls(chance, {random})`, que `DamagePipeline.dodges` appelle | 5 |
| D9 | Le canal des manqués vers les passifs | Le seul événement `onDamagingCardPlayed` | `PassiveEvent.dodgedEnemyIds`, `const {}` par défaut, renseigné sur les trois événements de `_afterCardPlayed` : l'événement d'une carte jouée dit ce qu'elle a manqué | 5 |
| D10 | Le nom `{status}` d'une phrase | `l10n.statusName` seul (il rend `freeze` brut) | `statusOrChargeName(id, charges, l10n, locale)`, à côté de `statusEmoji` : le nom de la charge au catalogue, sinon `l10n.statusName` | 5 |
| D11 | `StatusReadout.ofLoot` sans butin | Une entrée nulle | Une liste, vide à 0 : ses deux lecteurs l'étalent sans condition | 8 |
| D12 | Ce que reçoit `ofTraits` | Une fonction de nom | Les paramètres de `StatusReadout.of` : `(traits, charges, l10n, locale)` | 5 |
| D13 | D'où `setTraitChance(…, null)` reprend la donnée | La donnée d'origine gardée sur l'instance | Le registre chargé, `gameDataLoaderProvider`, par l'id de la donnée | 5, puis 8 |
| D14 | La copie que force le debug | Un `copyWith` complet d'`EnemyData` sans autre lecteur | `EnemyData.withTraits(traits)` et `EnemyTrait.withChance(chance)` | 7 |
| D15 | Où Flame lit la hausse du butin | `EnemyCard.updateStats` (`enemy_card.dart:257`), qui diffère pendant l'animation d'une carte | `EnemyCard._applyInstance`, l'unique application d'un état, où l'ancien et le nouveau sont connus | 5 |

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 01/12 sur `0ce15c96` : 2165 tests ; toutes les références `fichier:ligne` que le plan cite. Deux prémisses de la spec sont fausses, sans écart de décision :

- **« Pour des ennemis d'une place, la règle rend exactement celle d'aujourd'hui » (A5)** : vrai dans tous les états que le jeu atteint — quand la réserve n'est pas vide, sa tête ne tient pas sur le plateau, et une mort libère autant de places qu'il en entre —, faux dans l'état que pose `test/encounter_system_test.dart:335-428` (deux sur le plateau, deux en réserve) : D2.
- **« Les tests qui jouent une carte ne changent que pour passer le paramètre neuf » ; « toutes ses implémentations et les faux des tests le reçoivent » (§9, Review Focus)** : aucun test n'implémente `EffectStrategy` ni n'appelle une stratégie de carte (`grep -rn "implements EffectStrategy" test` et `grep -rn "registry.get(" test` ne rendent rien) ; `resolveCard` gagne un paramètre facultatif. **Aucun test du chemin du héros ne change** : la preuve de §9 est plus stricte que la spec ne le dit.

Une précision : l'éditeur (`entity_descriptor.dart:688-696`) lit les listes de `castable` d'elles-mêmes ; seules les attentes de `entity_descriptor_test.dart:496-504` changent, à la Task 3.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `lib/models/data/enemy_data.dart` | 1, 4, 5 | `place` et son refus (1) ; `carriesEffect` (4) ; `traits`, leurs refus, `withTraits` (5) |
| `lib/game/systems/encounter_system.dart` | 1, 4 | `boardPlaces`, `boardEnemies`, `fitsOnBoard`, `boardEntrants`, le prix × place, la composition en places (1) ; `effectPrice` (4) |
| `lib/game/controllers/combat_controller.dart` | 1, 6 | L'ouverture et la réserve (1) ; le collecteur des manqués (6) |
| `lib/game/services/debug_actions.dart` | 1, 8 | `maxEnemiesOnBoard` sur `boardEnemies` (1) ; `setTraitChance` (8) |
| `lib/models/enemy_instance.dart` | 1, 2, 5 | `toJson` écrit `place` (1), `loot` (2), `traits` (5) |
| `lib/game/services/enemy_effects/enemy_effect_resolver.dart`, `enemy_effect_strategies.dart` | 2, 3 | `EnemyStrike`, `EnemyCast.inventory`, la branche `hero` (2) ; `DrainStrategy`, `StealGoldStrategy` (3) |
| `lib/game/controllers/combat/turn_phase_manager.dart` | 2 | `EnemyCast` reçoit l'inventaire |
| `lib/game/controllers/inventory_controller.dart` | 2 | `loseGold` |
| `lib/models/enemy_intent.dart` | 3 | `CastableRole`, la table étendue, `maxEffects` à 2, l'ordre, `IntentFollow`, `EnemyEffect.line` |
| `lib/game/systems/intent_texts.dart` | 3 | Les pastilles des compléments, `compactValue`, la phrase à deux effets |
| `lib/game/systems/status_readout.dart` | 3, 7 | `statusOrChargeName` (3) ; `ReadoutTone.trait` et `.loot`, `ofTraits`, `ofLoot` (7) |
| `lib/ui/widgets/hud/enemy_sheet_view.dart` | 3, 7 | La phrase à deux effets (3) ; `traits`, le butin parmi les bonus (7) |
| `lib/ui/widgets/hud/intent_tooltip.dart` | 3 | Passe `statusName` |
| `lib/l10n/app_fr.arb`, `app_en.arb`, `app_localizations*.dart` | 3, 7 | Les phrases et `intentPercent` (3) ; les traits, le butin, les textes flottants (7) |
| `lib/models/enemy_trait.dart` *(neuf)* | 5 | `TraitKind`, `EnemyTrait`, `DodgeTrait`, `RiposteTrait` |
| `lib/game/systems/enemy_trait_rules.dart` *(neuf)* | 5 | `dodgeChance`, `riposteOf`, `rolls` |
| `lib/game/services/damage_pipeline.dart` | 5 | `dodges` |
| `lib/models/entity_stats.dart` | 5 | `traitLog` |
| `lib/game/services/effects/effect_strategy.dart`, `strategies.dart`, `lib/game/services/effect_resolver.dart` | 6 | `StrikeLedger`, l'esquive et la riposte dans `_strike`, B138, B145, le collecteur de B143 |
| `lib/game/systems/passives/passive_strategy.dart`, `passive_strategies.dart` | 6 | `PassiveEvent.dodgedEnemyIds`, `MageMarkPassive` |
| `lib/game/systems/ornament_layout.dart` | 7 | `statusIcons(…, traits:)` |
| `lib/ui/widgets/hud/enemy_sheet_panel.dart` | 7 | La section « Traits » |
| `lib/game/components/entities/enemy_card.dart`, `combat_entity.dart` | 7 | Les traits et le butin dans la ligne des statuts ; « Esquive ! », « Riposte ! », « −5 or » |
| `lib/services/content_editor/entity_descriptor.dart` | 8 | Les motifs des traits |
| `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` | 8 | « Trait 0 % · normal · 100 % » |
| `test/encounter_system_test.dart` | 1, 4 | Le prix, la composition, le plateau ; D2 |
| `test/unit/combat_controller_test.dart`, `debug_actions_test.dart`, `combat_state_test.dart` | 1, 2, 8 | Le plateau et la réserve ; le debug ; les allers-retours |
| `test/unit/enemy_intent_test.dart`, `enemy_effect_resolver_test.dart`, `inventory_controller_test.dart` | 1, 2, 3 | Le format, l'interprète, l'inventaire |
| `test/unit/intent_pips_test.dart`, `intent_texts_test.dart`, `enemy_sheet_view_test.dart`, `status_readout_test.dart`, `ornament_layout_test.dart` | 3, 7 | Les lecteurs |
| `test/unit/content_editor/entity_descriptor_test.dart`, `entity_validator_test.dart` | 3, 8 | L'éditeur |
| `test/unit/enemy_trait_test.dart`, `trait_log_test.dart`, `enemy_trait_rules_test.dart` *(neufs)* | 5, 6 | Les traits, le journal, l'esquive et la riposte |

---

### Task 1: La place et le plateau — *tâche à risque*

La composition, l'ouverture et la réserve sont les trois écrivains du plateau ; ils restent d'accord par une seule règle, `fitsOnBoard`, que l'ouverture et la réserve lisent par `boardEntrants` (D1), le tirage lisant les places par `maxEnemies` (spec §5.1). Le menu de debug garde son plafond de six, exprès, lu sur `boardEnemies`.

**Files :**
- Modify : `lib/models/data/enemy_data.dart` ; `lib/models/enemy_instance.dart:100-114` ; `lib/game/systems/encounter_system.dart:181-210`, `:268-289` ; `lib/game/controllers/combat_controller.dart:144-155`, `:420-428` ; `lib/game/services/debug_actions.dart:220-223`
- Test : `test/encounter_system_test.dart`, `test/unit/combat_controller_test.dart`, `test/unit/debug_actions_test.dart`, `test/unit/enemy_intent_test.dart`, `test/unit/combat_state_test.dart`

**Interfaces :**
- Produces : `EnemyData.place` (`double`, `1.0` par défaut) et `EnemyData.places` (`List<double>`, `[1.0, 0.5]`) ; `EncounterSystem.boardPlaces = 5`, `EncounterSystem.boardEnemies = 6`, `EncounterSystem.fitsOnBoard(Iterable<EnemyData> board, EnemyData incoming) → bool`, `EncounterSystem.boardEntrants(Iterable<EnemyData> board, List<EnemyData> queue) → int` ; `DebugActions.maxEnemiesOnBoard == EncounterSystem.boardEnemies`.

**Trous confiés à cette tâche :** une seule règle du plateau (Review Focus 1) ; la file stricte et les six du debug suivis d'un mort ; `maxEnemiesOnBoard == boardEnemies`, à côté de `debug_actions_test.dart:372` ; les prix d'aujourd'hui inchangés en partie 1 (Slime 27,9, Gobelin 33,0, Squelette 53,1, Orc 75,9).

- [ ] **Step 0 : le commit de départ.** Le plan part de `0ce15c96`, nommé en clair : partout où une commande lit `$BASE` (Tasks 7 et 9), elle commence par `BASE=0ce15c96`, rejouable d'un sous-agent à l'autre. Si l'exécution part d'un autre commit (le plan commité au-dessus), `BASE=$(git log --format=%H -1 --grep 'la place d un ennemi, le plateau a cinq places')^` le retrouve : le parent du commit de cette tâche.

- [ ] **Step 1 : les tests rouges.** Fixtures communes (dans chaque fichier qui en a besoin) : `ratData = EnemyData(id: 'rat', maxHp: 8, baseDamage: 3, spritePath: '', critChance: 5, place: 0.5, intents: [attackIntent(3)])` ; `pion = EnemyData(id: 'pion', maxHp: 4, baseDamage: 1, spritePath: '', intents: [attackIntent(1)])` et `ratPion`, le même à `place: 0.5`.

  `test/encounter_system_test.dart`, groupe `La place, le prix et le plateau (P-05 vague 4)` (6) — en tête de `main`, `TestWidgetsFlutterBinding.ensureInitialized()` ; importe `package:flutter/services.dart` et `game_data_service.dart` :
  1. `une demi-place coute la moitie du prix : le Rat a 11,65` — acte 1, niveau 1 : `ratData` → `closeTo(11.65, 0.01)` ; la même donnée à `place: 1` → `closeTo(23.3, 0.01)`.
  2. `les quatre ennemis livres gardent leur prix` — `loadGameDataRegistry(rootBundle)`, acte 1, niveau 1 : `slime` 27,9, `gobelin` 33,0, `squelette` 53,1, `orc` 75,9 (`closeTo(…, 0.01)`).
  3. `a l acte 1, un Rat tire ne laisse tirer qu un Rat` — 200 tirages de `generateEnemiesForLevel(1, [ratData, slimeData], nodeType: MapNodeType.combat, act: 1)` : chaque composition, par ids, vaut `['slime']` ou `['rat', 'rat']` ; les deux paraissent.
  4. `la somme des places ne depasse jamais maxEnemies` — actes 1 à 8, combat, élite et boss, 30 tirages chacun, pool `[ratData, slimeData, goblinData]`, joueur à 500 PV : `sum(place) <= ` le plafond du nœud.
  5. `fitsOnBoard : cinq places et six ennemis` — `([], slime)` vrai ; `(4 slimes, slime)` vrai ; `(5 slimes, rat)` faux ; `(4 slimes + rat, rat)` vrai ; `(3 slimes + 3 rats, rat)` faux (sept ennemis) ; `(6 rats, rat)` faux.
  6. `boardEntrants : la file avance tant que sa tete tient, aucun ne passe devant` — `([], 6 slimes)` → 5 ; `([], 4 slimes + 2 rats)` → 6 ; `([], 3 slimes + 4 rats)` → 6 ; `(4 slimes + rat, [slime, rat])` → 0 ; `(3 slimes, [rat, rat, slime, slime])` → 3. **Les deux ouvertures de spec §9 (l. 843), « quatre et deux rats » et « trois et quatre rats, le septième en réserve », sont les deuxième et troisième cas** : l'ouverture du combat appelle `boardEntrants(const [], tirés)` telle quelle (Step 5), et le tirage d'`initializeCombat` ne peut pas imposer l'ordre d'un mélange ; le contrôleur garde ses deux ouvertures à un seul genre (tests 7 et 8).

  `test/unit/combat_controller_test.dart`, groupe `Le plateau a cinq places et six ennemis (P-05 vague 4)` (7) — une run lancée ; un plateau posé par `combat.state = CombatState(enemies: …, pendingEnemies: …, turnPhase: TurnPhase.player)` ; un mort par `updateEnemyStats(id, stats.copyWith(currentPv: 0))` puis `cleanDeadEnemies()` ; les ennemis se comparent par id :
  7. `l ouverture : cinq ennemis d une place, le sixieme en reserve` — `initializeCombat(1, MapNodeType.combat, [pion], act: 6)` : 6 tirés, `enemies` 5, tous avec `currentIntent`, `pendingEnemies` 1, sans intention.
  8. `l ouverture : six rats sur le plateau, les autres en reserve` — `[ratPion]`, acte 6 : 12 tirés, `enemies` 6, `pendingEnemies` 6.
  9. `un mort d une place fait entrer deux rats` — plateau 5 slimes, réserve `[rat, rat, slime]` ; un slime meurt → 4 slimes et 2 rats, réserve `[slime]`.
  10. `la file stricte : une tete d une place bloque les rats qui la suivent` — plateau 4 slimes et 2 rats, réserve `[slime, rat]` ; un rat meurt → 5 sur le plateau, réserve `[slime, rat]` inchangée.
  11. `un ennemi d une place attend la place que deux rats liberent` — à la suite du 10, le second rat meurt → le slime entre, intention tirée ; réserve `[rat]`.
  12. `six ennemis d une place poses par le debug, puis un mort : personne n entre` — plateau 6 slimes, réserve `[slime]` ; un meurt → 5 sur le plateau, réserve 1.
  13. `la victoire attend la reserve vide` — plateau `[rat]`, réserve `[rat]` ; le premier meurt → `isCombatEnded` faux, le second sur le plateau ; il meurt → `isCombatEnded` et `isVictory` vrais.

  `test/unit/debug_actions_test.dart` (1) : 14. `maxEnemiesOnBoard vaut EncounterSystem.boardEnemies` — `expect(DebugActions.maxEnemiesOnBoard, EncounterSystem.boardEnemies)` et `6`.

  `test/unit/enemy_intent_test.dart`, groupe `EnemyIntent et EnemyData` (2) :
  15. `place : 1 par defaut, 0.5 admise` — sans clé → `1.0` ; `0.5` → `0.5` ; `1` → `1.0`.
  16. `place : toute autre valeur est refusee, nommee` — `0.25`, `2`, `0`, `'1'` : chacune une `FormatException` dont le message contient `` `orc` `` et `` place `0.25` — admises : `1` ou `0.5` `` (la valeur reçue à sa place).

  `test/unit/combat_state_test.dart` (1) : 17. `la place fait l aller-retour` — `EnemyInstance.fromJson(instance.toJson()).data.place == 0.5` pour une donnée à demi-place.

  **Réécrit sans changer le compte (D2)** : `Wave replenishment pulls from reserve when active enemies are defeated` (`test/encounter_system_test.dart:335-428`). Le plateau passe à cinq slimes, `active_1` à `active_5` ; la réserve reste `[reserve_1, reserve_2]`. Étape 1 : `active_1` meurt → `reserve_1` entre, intention tirée ; `enemies.length` 5 ; réserve `[reserve_2]` ; `defeatedEnemies` `[active_1]`. Étape 2 : `active_2` et `reserve_1` meurent → `reserve_2` entre ; `enemies.length` 4 ; réserve vide ; combat non fini. Étape 3 : les quatre restants meurent → `enemies` vide, `isCombatEnded` et `isVictory` vrais.

- [ ] **Step 2 : faire rougir.** `flutter test test/encounter_system_test.dart test/unit/combat_controller_test.dart test/unit/debug_actions_test.dart test/unit/enemy_intent_test.dart test/unit/combat_state_test.dart` → échec de compilation (`place`, `boardEntrants`, `boardEnemies`).

- [ ] **Step 3 : `EnemyData.place`.** Dans `lib/models/data/enemy_data.dart`, après `gold` :

```dart
  /// La place qu'il prend sur le plateau : une entière, ou une demie (spec
  /// P-05 vague 4, A1). La composition et le plateau la comptent.
  final double place;

  /// Les places admises au chargement.
  static const List<double> places = [1.0, 0.5];
```

  Au constructeur, `this.place = 1.0,` après `this.gold = 10,`. Dans `fromJson`, après le contrôle de `shadowPath` :

```dart
    final rawPlace = json['place'] ?? 1;
    if (rawPlace is! num || !places.contains(rawPlace.toDouble())) {
      throw FormatException(
        '`$id` : place `$rawPlace` — admises : `1` ou `0.5`',
      );
    }
```

  et `place: rawPlace.toDouble(),` dans le `return EnemyData(…)`. Dans `EnemyInstance.toJson` (`lib/models/enemy_instance.dart:102-114`), `'place': data.place,` après `'gold': data.gold,`.

- [ ] **Step 4 : le prix, la composition, le plateau.** Dans `lib/game/systems/encounter_system.dart`, le `return` de `calculateCombatRating` (`:209`) devient :

```dart
    final double rating = (data.tier * 15.0) +
        (hpScale / 4.0) +
        (damageScale * 2.0) * (1.0 + data.critChance / 100.0);
    // Une demi-place paie la moitié de tout son prix, tier compris (A3).
    return rating * data.place;
```

  La boucle de `generateEnemiesForLevel` (`:272-289`) devient :

```dart
    final List<EnemyData> generatedEnemies = [];
    double remainingBudget = finalBudget;
    // Le plafond de l'acte compte des places, non des ennemis (A2).
    double placesLeft = maxEnemies.toDouble();

    // Choose enemies without exceeding remaining budget or the act-scaled cap
    while (remainingBudget > 0 && placesLeft > 0) {
      final candidates = enemyPool.where((enemy) {
        final rating = calculateCombatRatingForEnemy(enemy);
        return enemy.place <= placesLeft && rating <= remainingBudget;
      }).toList();

      if (candidates.isEmpty) {
        break;
      }

      final chosen = candidates[_rng.nextInt(candidates.length)];
      generatedEnemies.add(chosen);
      remainingBudget -= calculateCombatRatingForEnemy(chosen);
      placesLeft -= chosen.place;
    }
```

  Le repli (`:291-303`) ne change pas. Avant `calculateCombatRating`, la règle du plateau :

```dart
  /// Le plateau : cinq places, six ennemis au plus (B21, B30 ; spec P-05
  /// vague 4, A5).
  static const int boardPlaces = 5;
  static const int boardEnemies = 6;

  /// Vrai si [incoming] entre sur un plateau de [board] : la somme des places
  /// reste au plus [boardPlaces], le compte au plus [boardEnemies] (A5).
  static bool fitsOnBoard(Iterable<EnemyData> board, EnemyData incoming) {
    var places = incoming.place;
    var count = 1;
    for (final data in board) {
      places += data.place;
      count++;
    }
    return places <= boardPlaces && count <= boardEnemies;
  }

  /// Combien de têtes de [queue] entrent sur [board], dans l'ordre : la file
  /// avance tant que sa tête tient, et aucun ne passe devant (B19, A5). Lue
  /// par l'ouverture du combat et par la réserve.
  static int boardEntrants(Iterable<EnemyData> board, List<EnemyData> queue) {
    final filled = [...board];
    var entered = 0;
    while (entered < queue.length && fitsOnBoard(filled, queue[entered])) {
      filled.add(queue[entered]);
      entered++;
    }
    return entered;
  }
```

  Pour des ennemis d'une place, la boucle tire le même nombre de `_rng.nextInt` que celle d'aujourd'hui, dans le même ordre : `placesLeft > 0` vaut `generatedEnemies.length < maxEnemies`.

- [ ] **Step 5 : l'ouverture et la réserve.** Dans `lib/game/controllers/combat_controller.dart`, `:144-155` devient :

```dart
    // Le plateau se remplit dans l'ordre du tirage tant que `fitsOnBoard` le
    // permet ; le premier qui ne tient pas et ceux qui le suivent attendent
    // (spec P-05 vague 4, A5).
    final entering = EncounterSystem.boardEntrants(
      const [],
      [for (final enemy in allEnemyInstances) enemy.data],
    );
    final List<EnemyInstance> activeEnemies = [
      for (final enemy in allEnemyInstances.take(entering)) rollIntent(enemy),
    ];
    final List<EnemyInstance> pendingEnemies =
        allEnemyInstances.skip(entering).toList();
```

  et `:420-428` devient :

```dart
    if (killedCount > 0) {
      // La file avance tant que sa tête tient sur le plateau restant (A5).
      final List<EnemyInstance> nextPending = List.from(state.pendingEnemies);
      final entering = EncounterSystem.boardEntrants(
        [for (final enemy in remainingEnemies) enemy.data],
        [for (final enemy in nextPending) enemy.data],
      );
      for (final incoming in nextPending.sublist(0, entering)) {
        remainingEnemies.add(rollIntent(incoming));
      }
      nextPending.removeRange(0, entering);
```

  La suite du bloc (`:430-447`) ne change pas.

- [ ] **Step 6 : le debug.** `lib/game/services/debug_actions.dart:220-223` devient :

```dart
  /// Le plus d'ennemis que le plateau porte : six (spec P-05 vague 4, A5). Un
  /// combat les compte aussi en places, cinq au plus ; le menu de debug ne
  /// compte que les ennemis, et dépasse exprès les places pour essayer l'arc
  /// plein.
  static const int maxEnemiesOnBoard = EncounterSystem.boardEnemies;
```

- [ ] **Step 7 : vérifier.** Les cinq fichiers du Step 2 → verts ; `flutter test test/unit/enemy_phase_characterization_test.dart` → `+21` ; `git grep -n "< 5" -- lib/game/controllers/combat_controller.dart` → rien ; `dart analyze` → `No issues found!` ; `flutter test` → **2182** (2165 + 17).
- [ ] **Step 8 : commit.** `feat(bestiaire): la place d un ennemi, le plateau a cinq places et six ennemis`.

### Task 2: Le contexte de l'interprète, l'inventaire, le butin

**Files :**
- Modify : `lib/game/services/enemy_effects/enemy_effect_resolver.dart`, `enemy_effect_strategies.dart` ; `lib/game/controllers/combat/turn_phase_manager.dart:197-205` ; `lib/game/controllers/inventory_controller.dart:21-25` ; `lib/models/enemy_instance.dart`
- Test : `test/unit/enemy_effect_resolver_test.dart` (l'aide `cast` passe `inventory:`), `test/unit/inventory_controller_test.dart`, `test/unit/combat_state_test.dart`

**Interfaces :**
- Produces :
  - `class EnemyStrike { int hpLost = 0; }` — dans `enemy_effect_resolver.dart` ; neuf à chaque appel de `EnemyEffectResolver.resolve`, passé à chaque stratégie.
  - `EnemyCast(String casterId, {required CombatController combat, required RunController run, required InventoryController inventory, required ChargeCatalog charges})`, champ `inventory`.
  - `abstract class EnemyEffectStrategy { void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike); }`.
  - `int InventoryController.loseGold(int amount)` — retire `min(amount, gold)`, rend ce qu'il a retiré.
  - `EnemyInstance.loot` (`int`, `0` par défaut) ; `copyWith({int? loot})` ; `toJson` écrit `'loot'`, `fromJson` le relit (`?? 0`).
- `StrikeHeroStrategy` lit `currentPv` du héros juste avant `cast.run.takeDamage` et juste après, et écrit la différence dans `strike.hpLost` ; rien ne s'intercale (spec, Review Focus : *Ferveur* se déclenche dans `takeDamage`, `run_controller.dart:474-492`).
- `ApplyStatusStrategy` gagne la branche `hero` (spec §5.3) : `cast.charges[statusId]` non nul → `cast.run.updateHeroStats((s) => ChargeRules.pose(s, charge, value, ChargeBearer.hero))` ; sinon `EffectResolver.createStatus(statusId, value, duration ?? 1)!` — sans source — puis `cast.run.addStatus`. La branche `self` reste mot pour mot (`:56-74`) ; l'`assert` de cible devient un `switch` sur `effect.target`.
- `TurnPhaseManager.resolveEnemyIntent` passe `inventory: ref.read(inventoryProvider.notifier)`.

**Trous confiés à cette tâche :** une riposte de Gel sur un héros déjà en attente ne pose rien, côté stratégie (`charge_rules.dart:75`) ; les PV perdus lus avant et après `takeDamage`, *Ferveur* comprise.

- [ ] **Step 1 : les tests rouges.** `test/unit/enemy_effect_resolver_test.dart` (6) — `inventory = container.read(inventoryProvider.notifier)` au `setUp` ; `EnemyEffect posed(String id, int value, {int? duration})`, un `apply_status` vers `hero` :
  1. `apply_status vers le heros : le Poison et sa duree` — `posed('poison', 1, duration: 3)` → une entrée `poison` sur le héros, valeur 1, durée 3, `sourceId` nul.
  2. `apply_status vers le heros : deux Poisons s additionnent, la duree la plus longue` — durées 3 puis 2 → une entrée, valeur 2, durée 3 (B139).
  3. `apply_status vers le heros : le Gel par sa regle, rompu en attente a 5` — `posed('freeze', 2)` → `ChargeRules.points(hero, 'freeze') == 2`, état `none` ; trois de plus → piste `brokenPending`, `ChargeRules.weakenPercent(hero) == 0` ce tour.
  4. `apply_status vers le heros : le Feu et la Foudre par leur regle` — `burn` 1 et `shock` 1 → un point chacun, aucune durée lue.
  5. `un Gel deja en attente ne recoit rien` — Gel du héros rompu en attente ; `posed('freeze', 2)` → `heroStats` identique (`identical` sur la piste et les statuts).
  6. `la frappe note les PV perdus : l Armure ne compte pas, Ferveur ne s intercale pas` — `const StrikeHeroStrategy().resolve(cast(), hit(10), strike)` : héros sans Armure → `strike.hpLost == 10` ; à 4 d'Armure → 6 ; à 20 → 0 ; une run relancée par `run.startNewRun(hero, const PassiveData(id: 'fervor', trigger: RelicTrigger.onDamageTaken, effectType: 'fervor', value: 1, duration: 2))` (les valeurs de `assets/data/passives/fervor.json`), à 4 d'Armure → 6, et le héros porte la Puissance de *Ferveur*.

  `test/unit/inventory_controller_test.dart` (2) : 7. `loseGold retire l or et rend ce qu il a retire` — or 50, `loseGold(5)` → 5, or 45. 8. `loseGold est plafonne a l or du heros` — or 3 : `loseGold(5)` → 3, or 0 ; encore → 0, or 0.

  `test/unit/combat_state_test.dart` (1) : 9. `le butin fait l aller-retour, 0 par defaut` — `loot: 7` → 7 ; une instance sans `loot` dans son JSON → 0.
- [ ] **Step 2 : faire rougir.** Les trois fichiers → échec de compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus. `EnemyEffectResolver.resolve` crée `final strike = EnemyStrike();` avant sa boucle.
- [ ] **Step 4 : vérifier.** Les trois fichiers → verts ; `flutter test test/unit/enemy_phase_characterization_test.dart test/unit/stat_gain_single_passage_test.dart` → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2191** (2182 + 9).
- [ ] **Step 5 : commit.** `feat(bestiaire): le contexte de l interprete, l inventaire et le butin`.

### Task 3: Les compléments — la table, leurs stratégies, leurs lecteurs

La table, ses stratégies et ses lecteurs changent ensemble : les parcours de la vague 3 lisent chaque ligne par tous ses lecteurs (`enemy_intent_test.dart:402`) et veulent une stratégie par ligne (`enemy_effect_resolver_test.dart:161`) — D5.

**Files :**
- Modify : `lib/models/enemy_intent.dart` ; `lib/game/services/enemy_effects/enemy_effect_strategies.dart:76-80` ; `lib/game/systems/intent_texts.dart:53-62`, `:82-109` ; `lib/game/systems/status_readout.dart` (après `statusEmoji`) ; `lib/ui/widgets/hud/enemy_sheet_view.dart:79-84` (l'appel de `_sentence`, `:83`), `:95-106` ; `lib/ui/widgets/hud/intent_tooltip.dart:84-89` ; `lib/l10n/app_fr.arb`, `app_en.arb` et les trois `app_localizations*.dart`
- Test : `test/unit/enemy_intent_test.dart`, `enemy_effect_resolver_test.dart`, `intent_pips_test.dart`, `intent_texts_test.dart`, `enemy_sheet_view_test.dart`, `content_editor/entity_descriptor_test.dart` ; le commentaire de `test/unit/intent_fixtures.dart:4-6` (« les trois lignes de `EnemyEffect.castable` », faux sur la table à sept lignes) devient : « les trois têtes de `EnemyEffect.castable` », ses fonctions inchangées

**Interfaces :**
- Produces — `lib/models/enemy_intent.dart` :
  - `enum CastableRole { lead, follow }`.
  - `CastableEffect(this.type, this.target, {this.statusIds, required this.role, this.priced = false, this.needsDuration})`, champs `role`, `priced`, `bool? needsDuration`. `admits` et `label` ne changent pas.
  - `EnemyEffect.castable`, les sept lignes de spec §4.2, dans cet ordre : `damage`→`hero` (`lead`) ; `armor`→`self` (`lead`) ; `apply_status` `{might}`→`self` (`lead`) ; `apply_status` `{poison}`→`hero` (`follow`, `priced`, `needsDuration: true`) ; `apply_status` `{freeze, burn, shock}`→`hero` (`follow`, `priced`, `needsDuration: false`) ; `lifesteal`→`self` (`follow`, `priced`) ; `steal_gold`→`hero` (`follow`, `priced`).
  - `CastableEffect? get EnemyEffect.line` — la ligne qui l'admet, nulle hors de la table (D4).
  - `EnemyIntent.maxEffects = 2`.
  - `enum IntentFollow { afflict, drain, steal; static IntentFollow of(EnemyEffect effect); }` — `apply_status`→`hero` → `afflict`, `lifesteal` → `drain`, `steal_gold` → `steal`, tout autre → `ArgumentError`. `IntentKind.of` ne change pas : il lève déjà sur un complément.
- Les refus neufs (D3), messages exacts :
  - `EnemyEffect.fromJson`, après l'admission par la table : `needsDuration == true` sans `duration` → « `` `apply_status` (`<id>`) vers `hero` exige `duration` `` » ; `needsDuration == false` avec `duration` → « `` `apply_status` (`<id>`) vers `hero` refuse `duration` : une charge se pose par sa règle `` » ; `lifesteal` hors de 1 à 100 → « `` `lifesteal` : `value` est un pourcentage, de 1 à 100 — reçu `<v>` `` » ; `steal_gold` sous 1 → « `` `steal_gold` : `value` est un nombre d'or, au moins 1 — reçu `<v>` `` ».
  - `EnemyIntent.fromJson` : le refus de `enemy_intent.dart:37-41` devient « `<n> effets : une intention en porte 2 au plus` » ; puis, après la lecture des effets, dans cet ordre : un premier effet de rôle `follow` → « `` `<type>` est un complément : il suit un coup, jamais seul ni en tête `` » ; un second de rôle `lead` → « `` un second effet est un complément d'un coup — `<type>` n'en est pas un `` » ; enfin, un second effet `follow` après un premier qui n'est pas `damage`→`hero` → « `` un complément ne suit qu'un `damage` → `hero` — reçu après `<type>` `` ». Le rôle du second se lit avant le type du premier : `[might → self, armor → self]` rend « `` `armor` n'en est pas un `` », jamais un message de complément.
- Produces — `enemy_effect_strategies.dart` : `DrainStrategy` (`lifesteal`, `self`) soigne le lanceur de `(value × strike.hpLost + 50) ~/ 100`, borné à ses PV max, rien à 0 (B140) ; `StealGoldStrategy` (`steal_gold`, `hero`) : `n = cast.inventory.loseGold(value)`, si `n > 0` le lanceur gagne `n` à son `loot`. Le registre gagne `'lifesteal'` et `'steal_gold'`. Chaque écriture par `cast.combat.updateEnemy`, sur `cast.caster!` relu.
- Produces — `lib/game/systems/status_readout.dart` : `String statusOrChargeName(String id, ChargeCatalog charges, AppLocalizations l10n, String locale)` — `charges[id]?.name(locale) ?? l10n.statusName(id)` (D10).
- Produces — `lib/game/systems/intent_texts.dart` :
  - `static (IconData, Color) IntentPips.followVisuals(EnemyEffect effect)` — `poison` (`Icons.science_rounded`, `Colors.greenAccent`), `freeze` (`Icons.ac_unit_rounded`, `Colors.lightBlueAccent`), `burn` (`Icons.local_fire_department_rounded`, `Colors.orangeAccent`), `shock` (`Icons.flash_on_rounded`, `Colors.amberAccent`), `lifesteal` (`Icons.favorite_rounded`, `Color(0xFF69F0AE)`), `steal_gold` (`Icons.paid_rounded`, `Color(0xFFFFD54F)`) (A15). `_pip(effect, skipped, l10n)` prend `followVisuals` pour une ligne `follow`, `visuals(IntentKind.of(effect))` sinon ; une pastille gelée reste `Colors.white38`, barrée.
  - `static String IntentTexts.compactValue(EnemyEffect effect, AppLocalizations l10n)` — un `follow` : `l10n.intentPercent(value)` pour `lifesteal`, `'$value'` sinon ; une tête : la règle d'aujourd'hui.
  - `IntentTexts.explanation(…, String Function(String id)? statusName)` — nommé, facultatif, `l10n.statusName` par défaut ; une intention à deux effets prend la clé de `IntentFollow.of(effects[1])`, `{value}` du coup, `{amount}`/`{percent}`/`{gold}` du complément, `{status}` par `statusName(statusId)`. Sans complément, inchangée. Le gel garde `intentSkipped`.
- `EnemySheetView._sentence(EnemyIntent intent, AppLocalizations l10n, String Function(String) statusName)` — les trois clés `sheetIntentAttack…` sur le même choix ; `EnemySheetView.of` lui passe `(id) => statusOrChargeName(id, charges, l10n, locale)`. `IntentTooltip` passe la même fonction à `explanation`.
- Les clés ARB (anglais : le gabarit, avec ses `@`-métadonnées ; `enemy` et `status` en `String`, le reste en `int`), textes de spec §6.2, le français au pluriel de `intentAttackExplanation` (`=1{… 1 dégât …} other{… {value} dégâts …}`) :

| Clé | Paramètres |
|:---|:---|
| `intentPercent` | `percent` — « {percent} % » / « {percent}% » |
| `intentAttackAfflictExplanation` | `enemy`, `value`, `amount`, `status` |
| `intentAttackDrainExplanation` | `enemy`, `value`, `percent` |
| `intentAttackStealExplanation` | `enemy`, `value`, `gold` |
| `sheetIntentAttackAfflict` | `value`, `amount`, `status` |
| `sheetIntentAttackDrain` | `value`, `percent` |
| `sheetIntentAttackSteal` | `value`, `gold` |

**Trous confiés à cette tâche :** le larcin et le Poison sous une Armure qui prend tout (Review Focus 4) ; `compactValue` d'un vol de vie, « 50 % » et « 50% » ; `entity_descriptor_test.dart:496-504` ; `flutter gen-l10n` ; la Puissance sans `duration` toujours admise (`enemy_intent_test.dart:200-205`, inchangé).

- [ ] **Step 1 : les tests rouges.** `test/unit/enemy_intent_test.dart`, groupe `Les complements (P-05 vague 4)` (10) — `damage(v)` comme aujourd'hui, `follow(type, value, {statusId, duration, target})` :
  1. `un coup puis un complement sont admis, dans l ordre` — `[damage(3), freeze 2 → hero]` → deux effets, `effects[1].line!.role == CastableRole.follow`, `lead.effect.type == 'damage'`, `toJson()` égal à l'entrée.
  2. `un complement seul ou en tete est refuse` — `[poison 1 dur 3]` et `[poison 1 dur 3, damage(3)]` → message contenant `` `apply_status` est un complément ``.
  3. `un complement apres autre chose qu un coup est refuse` — `[armor 5 → self, steal_gold 5 → hero]` → message contenant `` reçu après `armor` ``.
  4. `deux coups sont refuses` — `[damage(3), damage(3)]` → message contenant `` `damage` n'en est pas un ``.
  5. `les lignes neuves et leur role` — `castable.length == 7` ; rôles `[lead, lead, lead, follow, follow, follow, follow]` ; `priced` `[false, false, false, true, true, true, true]` ; `needsDuration` `[null, null, null, true, false, null, null]`.
  6. `un statut vers le heros exige sa duree, une charge la refuse` — `poison` sans `duration` refusé (`` exige `duration` ``) ; `freeze` avec `duration: 2` refusé (`` refuse `duration` ``) ; `poison` durée 3 et `freeze` sans durée admis.
  7. `Faiblesse et Vulnerable vers le heros sont refuses` — `weakness` et `vulnerable` → `hero`, durée 2 : deux refus nommant le statut.
  8. `lifesteal de 1 a 100, steal_gold des 1` — `lifesteal` 0 et 101 refusés, 50 admis ; `steal_gold` 0 refusé, 5 admis.
  9. `IntentFollow : afflict, drain, steal ; chaque genre leve sur l autre role` — `poison` et `freeze` → `afflict`, `lifesteal` → `drain`, `steal_gold` → `steal` ; `IntentFollow.of(damage)` et `IntentKind.of(lifesteal)` → `throwsArgumentError`.
  10. `le message nomme l ennemi et l intention d un complement en tete` — `EnemyData.fromJson` à l'intention 0 `[poison 1 dur 3]` → message commençant par « `` `orc`, intention 0 : `` ».

  **Réécrits sans changer le compte** : `draw et gain_mana sont refuses, le message dit la table` (`:106-120`) et `le message nomme l ennemi, l intention et l effet` (`:291-307`) — la fin de leur message devient ``admis : `damage` → `hero`, `armor` → `self`, `apply_status` (`might`) → `self`, `apply_status` (`poison`) → `hero`, `apply_status` (`freeze`, `burn`, `shock`) → `hero`, `lifesteal` → `self`, `steal_gold` → `hero` `` ; `deux effets sont refuses en 0.6.3` (`:246-254`) devient `trois effets sont refuses ; maxEffects vaut 2` — `maxEffects == 2`, `[damage(8), freeze 2, burn 1]` → message contenant `3 effets` ; `chaque ligne de castable est lue par tous les lecteurs` (`:402`) — une ligne `follow` se lit dans `EnemyIntent([coup de 3, effet])`, une tête seule ; `readEverywhere` (`:381-399`) appelle `IntentTexts.compactValue(effect, l10n)` sur chaque effet ; la valeur d'essai reste 3, la durée 99 pour un statut qui l'exige, nulle sinon (`line.needsDuration`) ; `test/unit/intent_texts_test.dart` groupe `compactValue` : `compactValue(…, fr)` ; `test/unit/content_editor/entity_descriptor_test.dart:496-504` : types `['damage', 'armor', 'apply_status', 'lifesteal', 'steal_gold']`, cibles `['hero', 'self']`, statuts `['might', 'poison', 'freeze', 'burn', 'shock']`.

  `test/unit/enemy_effect_resolver_test.dart` (6) — `drain(v)`, `steal(v)` ; or posé par `inventory.hydrate(InventoryState(gold: n))` :
  11. `lifesteal : la demie vers le haut sur les PV perdus` — lanceur à 10/16 PV, héros sans Armure, `[hit(3), drain(50)]` → lanceur 12 (`(150 + 50) ~/ 100`) ; `[hit(4), drain(50)]` depuis 10 → 12.
  12. `lifesteal : l Armure ne compte pas, rien sans PV perdus` — héros à 10 d'Armure, `[hit(4), drain(50)]` → lanceur inchangé.
  13. `lifesteal : borne aux PV max` — lanceur à 15/16, `[hit(8), drain(50)]` → 16.
  14. `steal_gold : 5 or par coup, cumule au butin` — or 50, deux résolutions de `[hit(1), steal(5)]` → or 40, `loot` 10.
  15. `steal_gold : plafonne a l or du heros, rien a 0` — or 3 → `loot` 3, or 0 ; encore → `loot` 3, or 0.
  16. `le larcin et le Poison se posent meme quand l Armure prend tout le coup` — héros à 20 d'Armure : `[hit(5), steal(5)]` → `loot` 5 ; `[hit(2), posed('poison', 1, duration: 3)]` → une entrée `poison` sur le héros, PV intacts.

  `test/unit/intent_pips_test.dart` (3) — `registry = await loadGameDataRegistry(rootBundle)` en `setUpAll`, binding initialisé :
  17. `les pastilles d un statut pose : celles de effect_icons.json` — pour `poison`, `freeze`, `burn`, `shock` : `IntentPips.followVisuals(effet)` égale `effectVisualsOf(registry.effectIcons, 'status:<id>')` (icône et couleur ; `effect_style.dart`).
  18. `le vol de vie et le larcin : favorite_rounded vert, paid_rounded or` — `(Icons.favorite_rounded, Color(0xFF69F0AE))`, `(Icons.paid_rounded, Color(0xFFFFD54F))`.
  19. `deux pastilles dans l ordre ; un ennemi gele les barre toutes` — `[coup 3, freeze 2]` → `bolt`/`0xFFF39C12`/`'3'`, puis `ac_unit_rounded`/`lightBlueAccent`/`'2'` ; `skipped: true` → les deux `struck`, `Colors.white38`.

  `test/unit/intent_texts_test.dart` (5) :
  20. `compactValue : un complement montre sa valeur nue, le vol de vie en pourcentage` — `poison` 1 → `'1'`, `freeze` 2 → `'2'`, `steal_gold` 5 → `'5'`, `lifesteal` 50 → `'50 %'` (fr) et `'50%'` (en) ; l'Armure `'+10'`, la Puissance `'+2'`.
  21. `la phrase d un coup et de son complement, en francais` — `statusName: (_) => 'Gel'` : « À son tour, Slime de givre attaquera le héros pour 3 dégâts et lui posera 2 Gel. » ; vol de vie : « À son tour, Corbeau attaquera le héros pour 4 dégâts et se soignera de 50 % des PV qu'il lui fera perdre. » ; larcin : « À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. »
  22. `la phrase d un coup et de son complement, en anglais` — « On its turn, Frost Slime will attack the hero for 3 damage and apply 2 Freeze. », « … for 4 damage and heal for 50% of the HP it takes. », « … for 5 damage and steal 5 gold. »
  23. `le singulier d un degat` — coup de 1 et `freeze` 2, fr : « … pour 1 dégât et lui posera 2 Gel. »
  24. `sans statusName, le nom vient de l10n.statusName` — `poison` 1, fr → « … et lui posera 1 Poison. » ; une intention d'un effet : la phrase d'aujourd'hui.

  `test/unit/enemy_sheet_view_test.dart` (2) :
  25. `la fiche d une intention a deux effets nomme la charge au catalogue` — `[coup 3, freeze 2]` : `intentName` « Attaque Rapide » ; `intentSentence` fr « Attaquera le héros pour 3 dégâts et lui posera 2 Gel. », en « Will attack the hero for 3 damage and apply 2 Freeze. »
  26. `la fiche : le vol de vie et le larcin` — fr « Attaquera le héros pour 4 dégâts et se soignera de 50 % des PV qu'il lui fera perdre. » et « Attaquera le héros pour 5 dégâts et lui volera 5 or. »
- [ ] **Step 2 : faire rougir.** Les six fichiers → échecs (compilation ou attentes).
- [ ] **Step 3 : implémenter** le modèle, les deux stratégies et leur registre, `statusOrChargeName`, les lecteurs, aux signatures ci-dessus ; les quatorze entrées ARB ; `flutter gen-l10n`.
- [ ] **Step 4 : vérifier.** Les six fichiers → verts ; `flutter test test/unit/enemy_phase_characterization_test.dart` → `+21`, fichier intact ; `dart analyze` → `No issues found!` ; `flutter test` → **2217** (2191 + 26) ; `git diff --stat -- assets` vide.
- [ ] **Step 5 : commit.** `feat(bestiaire): les complements d un coup, leurs strategies et leurs lecteurs` (les trois `app_localizations*.dart` compris).

### Task 4: Le prix d'un effet

**Files :**
- Modify : `lib/models/data/enemy_data.dart` ; `lib/game/systems/encounter_system.dart` (`calculateCombatRating`)
- Test : `test/encounter_system_test.dart`

**Interfaces :**
- Consumes : `EnemyEffect.line`, `CastableEffect.priced` (Task 3) ; `data.place` (Task 1).
- Produces : `bool get EnemyData.carriesEffect` — vrai si un effet d'une de ses intentions a une `line` `priced` ; la seule déclaration de la règle (spec §4.5) ; la Task 5 y ajoute les traits. `static const double EncounterSystem.effectPrice = 6.0` ; `calculateCombatRating` rend `(rating + (data.carriesEffect ? effectPrice : 0.0)) * data.place` — un prix fixe, qui ne suit pas l'acte (spec §5.1).

**Trous confiés à cette tâche :** le +6 compté une fois, rien pour la Puissance (Review Focus 5).

- [ ] **Step 1 : les tests rouges** (4), à la suite du groupe de la Task 1 :
  1. `un ennemi qui porte un effet paie 6, une fois` — `goblinData` avec `[coup 5, steal_gold 5]` → `closeTo(39.0, 0.01)` ; avec deux intentions qui en portent chacune → toujours 39,0.
  2. `la Puissance et l Armure ne paient rien` — une donnée de l'Orc avec un cycle `[coup, Armure, Puissance]` : même prix que sans ces deux intentions ; `carriesEffect` faux.
  3. `le prix d un effet ne suit pas l acte, la place le divise` — à l'acte 7, élite : écart avec et sans complément = 6 pour une place, 3 pour une demie.
  4. `carriesEffect : une ligne priced ; aucun des quatre ennemis livres en partie 1` — une donnée de test `[coup, poison 1 dur 3]` → vrai ; `slime`, `gobelin`, `squelette`, `orc` du registre → faux.
- [ ] **Step 2 : faire rougir.** `flutter test test/encounter_system_test.dart` → compilation (`carriesEffect`, `effectPrice`).
- [ ] **Step 3 : implémenter** aux signatures ci-dessus.
- [ ] **Step 4 : vérifier.** Le fichier → vert, `les quatre ennemis livres gardent leur prix` (Task 1) compris ; `dart analyze` → `No issues found!` ; `flutter test` → **2221** (2217 + 4).
- [ ] **Step 5 : commit.** `feat(bestiaire): le prix d un effet, six une fois par ennemi`.

### Task 5: Les traits — le modèle, les règles, le journal

**Files :**
- Create : `lib/models/enemy_trait.dart`, `lib/game/systems/enemy_trait_rules.dart` ; `test/unit/enemy_trait_test.dart`, `test/unit/trait_log_test.dart`, `test/unit/enemy_trait_rules_test.dart`
- Modify : `lib/models/data/enemy_data.dart` ; `lib/models/enemy_instance.dart` (`toJson`) ; `lib/models/entity_stats.dart` ; `lib/game/services/damage_pipeline.dart`

**Interfaces :**
- Produces — `lib/models/enemy_trait.dart` (importe `enemy_intent.dart`) :
  - `enum TraitKind { dodge, riposte }`.
  - `sealed class EnemyTrait { const EnemyTrait(); TraitKind get kind; int get chance; EnemyTrait withChance(int chance); Map<String, dynamic> toJson(); factory EnemyTrait.fromJson(Map<String, dynamic> json); }`.
  - `final class DodgeTrait extends EnemyTrait { final int chance; const DodgeTrait(this.chance); }` ; `final class RiposteTrait extends EnemyTrait { final int chance; final List<EnemyEffect> effects; const RiposteTrait(this.chance, this.effects); static Iterable<CastableEffect> get castable; }` — `castable` : les lignes `apply_status` → `hero` de `EnemyEffect.castable`. Les constructeurs `assert` une chance de 0 à 100 (spec §4.3 : 0 pour le debug).
  - `toJson` : `{'type': 'dodge', 'chance': 20}` ; `{'type': 'riposte', 'chance': 50, 'effects': [ … ]}`.
- `EnemyTrait.fromJson` refuse, dans cet ordre (D3) : une clé hors de `type`, `chance`, `effects` → « `` clé `<k>` refusée sur un trait — admises : `type`, `chance`, `effects` `` » ; un type absent ou inconnu → « `` type de trait `<t>` inconnu — admis : `dodge`, `riposte` `` » ; `chance` absente, non entière ou hors de 1 à 100 → « `` chance `<v>` — admise : de 1 à 100 `` » ; `effects` sur une esquive → « `` `effects` refusée sur une esquive `` » ; une riposte sans `effects`, ou vide → « `` `effects` est exigée sur une riposte, et non vide `` » ; plus d'un effet → « `<n> effets : une riposte en porte 1 en 0.6.4` » ; chaque effet par `EnemyEffect.fromJson` (ses refus, dont la `duration` du Poison), puis, hors de `RiposteTrait.castable` → « `` `<type>` vers `<cible>` n'est pas un effet de riposte — admis : `` » suivi des `label` de ces lignes.
- `EnemyData` : `final List<EnemyTrait> traits` (`const []` par défaut) ; `fromJson` lit `traits` (absente → vide), préfixe chaque faute de « `` `<id>`, trait <i> : `` », et refuse deux traits du même genre → « `` `<id>`, trait <i> : deux traits `<type>` — un seul par genre `` » ; `EnemyData withTraits(List<EnemyTrait> traits)` (D14) ; `carriesEffect` devient `traits.isNotEmpty || …`. `EnemyInstance.toJson` écrit `'traits'`.
- Produces — `lib/game/systems/enemy_trait_rules.dart` : `abstract final class EnemyTraitRules { static int dodgeChance(EnemyInstance enemy); static RiposteTrait? riposteOf(EnemyInstance enemy); static bool rolls(int chance, {Random? random}); }` — `dodgeChance` : la chance du `DodgeTrait` de `enemy.data.traits`, 0 sans lui, sans lire les charges (B144) ; `rolls` : faux sans tirer sous 1, sinon `(random ?? Random()).nextInt(100) < chance` (D8).
- `static bool DamagePipeline.dodges(int chance, {Random? random}) => EnemyTraitRules.rolls(chance, random: random);` — l'étape 0 du calcul partagé (A11) ; `calculate` ne change pas.
- `EntityStats.traitLog` : `List<TraitKind>`, `const []` par défaut, non modifiable comme `chargeHits` ; `copyWith({List<TraitKind>? traitLog})` le garde ; `clearCombatEffects` le vide ; ni `toJson` ni `fromJson` (spec §5.6).

**Trous confiés à cette tâche :** une riposte de Poison, sa durée comprise, admise au chargement ; le +6 une fois pour un slime qui pose et riposte (Review Focus 5) ; `dodges(0)` ne tire rien.

- [ ] **Step 1 : les tests rouges.** `test/unit/enemy_trait_test.dart` (10) — `enemy(Map traits…)` construit un `enemy.json` de `kobold_eclaireur` :
  1. `une esquive et une riposte font l aller-retour` — `fromJson(x).toJson()` égal à `x` pour `{type: dodge, chance: 20}` et `{type: riposte, chance: 50, effects: [freeze 1 → hero]}` ; `kind` et `chance` lus.
  2. `une riposte de Poison, sa duree comprise, est admise` — `effects: [poison 1 dur 3 → hero]` admis ; sans durée refusé (`` exige `duration` ``).
  3. `un type inconnu, une chance absente ou hors de 1 a 100 sont refuses` — `thorns` ; sans `chance` ; `0`, `101`, `'20'`.
  4. `une cle inconnue sur un trait est refusee, nommee` — `chanse` → `` clé `chanse` ``.
  5. `effects sur une esquive est refuse ; une riposte sans effets, vide ou de deux effets aussi` — quatre refus, leurs messages.
  6. `un damage, un steal_gold, un lifesteal de riposte sont refuses` — chacun : `` n'est pas un effet de riposte ``.
  7. `EnemyData : traits vide par defaut ; deux traits du meme genre refuses ; le message nomme l ennemi et l indice` — sans clé → `[]` ; deux `dodge` → `` deux traits `dodge` `` ; `chance: 0` au trait 0 → message exact « `` `kobold_eclaireur`, trait 0 : chance `0` — admise : de 1 à 100 `` ».
  8. `carriesEffect : un trait suffit, et le +6 ne se compte qu une fois` — un ennemi à une seule attaque et une esquive → `carriesEffect` vrai, prix d'acte 1 = prix sans trait + 6 ; un ennemi `[coup 3, freeze 2]` et une riposte de Gel → prix sans effet + 6, non + 12.
  9. `withChance garde le genre et les effets ; le constructeur admet 0` — `DodgeTrait(20).withChance(0).chance == 0` ; une riposte forcée à 100 garde ses `effects` ; `withTraits` garde les autres champs (`id`, `place`, `intents`).
  10. `les traits font l aller-retour par EnemyInstance` — `EnemyInstance.fromJson(i.toJson()).data.traits` : mêmes `toJson()`.

  `test/unit/trait_log_test.dart` (3) : 11. `traitLog est vide par defaut, copyWith le garde`. 12. `clearCombatEffects le vide`. 13. `toJson ne l ecrit pas, fromJson ne le lit pas` — aucune clé contenant `trait` ; un `fromJson` d'un état journalisé → vide.

  `test/unit/enemy_trait_rules_test.dart`, groupe `Les regles des traits` (3) :
  14. `dodgeChance : 0 sans esquive, sa chance sinon ; riposteOf` — sans trait → 0, `riposteOf` nul ; esquive 20 → 20 ; riposte → la riposte.
  15. `dodges : rien sous 1 % sans tirer, le jet compare sa chance` — `dodges(0, random: ScriptedRandom(const []))` faux sans lever (un tirage lèverait) ; `dodges(100)` vrai ; `dodges(20, random: ScriptedRandom([19]))` vrai, `[20]` faux.
  16. `un porteur gele garde ses traits (B144)` — Gel rompu en attente sur l'ennemi (`skipsAction` vrai) : `dodgeChance` 20, `riposteOf` non nul.
- [ ] **Step 2 : faire rougir.** Les trois fichiers → compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus.
- [ ] **Step 4 : vérifier.** Les trois fichiers et `test/encounter_system_test.dart` → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2237** (2221 + 16).
- [ ] **Step 5 : commit.** `feat(bestiaire): les traits d un ennemi, l esquive et la riposte en donnee`.

### Task 6: L'esquive et la riposte dans le coup du héros — *tâche à risque*

**L'esquive et son registre des coups (B4, B138, B143, B145) sont écrits dans la même tâche que la riposte** : tous deux entrent dans `_strike`, la riposte ne part pas d'un coup esquivé (B135), et l'éclaboussure comme la pose qui suit lisent ce que `_strike` rend. Le reste du chemin des cartes — runes, reliques, passifs, Puissance, critique, charges, vol de vie, écho — ne change pas : seuls bougent les endroits que la preuve de la Task 9 nomme.

**Ordre dans le coup du héros**, que le code ci-dessous tient : le jet d'esquive avant le pipeline (esquivé : une entrée `dodge` au journal, rien d'autre, ni critique ni `noteHit`) ; le pipeline et l'écriture du coup, inchangés ; puis, si les dégâts valent au moins 1, la riposte d'un porteur **relu** vivant, gelé ou non — avant le coup suivant, l'éclaboussure, l'effet suivant de la carte, l'écho, les passifs et les reliques de `_afterCardPlayed`, et avant le nettoyage des morts. Le héros gelé par une riposte suit ADR-117 sans code neuf : sa rupture passe en attente (B137). Une riposte ne porte aucun `damage` en `0.6.4` : la carte se résout jusqu'au bout.

**Symboles dont elle dépend** — noms exacts : `EnemyTraitRules.dodgeChance`, `.riposteOf`, `.rolls` ; `DamagePipeline.dodges` ; `TraitKind` ; `RiposteTrait.effects` ; `EntityStats.traitLog` (Task 5) ; `EnemyCast(…, inventory:)`, `EnemyEffectResolver.resolve` (Task 2) ; `inventoryProvider`.

**Files :**
- Modify : `lib/game/services/effects/effect_strategy.dart` ; `lib/game/services/effects/strategies.dart` ; `lib/game/services/effect_resolver.dart:132-214` ; `lib/game/controllers/combat_controller.dart:228-356` ; `lib/game/systems/passives/passive_strategy.dart:12-38` ; `lib/game/systems/passives/passive_strategies.dart:58-91`
- Test : `test/unit/enemy_trait_rules_test.dart` (deux groupes ajoutés)

**Trous confiés à cette tâche :** la riposte relit le porteur, encore présent à 0 PV (Review Focus 2) ; l'écho, registre neuf et jets neufs, d'esquive comme de riposte (Review Focus 3) ; P6 par une signature ; P8 sur une carte à plusieurs coups ; le coup esquivé sans `noteHit`, sans critique, sans riposte ; une riposte de Gel sur un héros en attente ; la Foudre d'une riposte, rompue à 3 puis remise à 0 à la fin du tour ; la riposte construit son `EnemyCast` hors de la phase ; aucun test du chemin du héros ne change.

- [ ] **Step 1 : le registre des coups.** Dans `lib/game/services/effects/effect_strategy.dart`, `import 'dart:math';` en tête, puis avant `EffectStrategy` :

```dart
/// Le registre des coups d'une résolution de carte (spec P-05 vague 4, §5.4) :
/// pour chaque ennemi qu'un effet de dégâts a visé, si un de ses coups au
/// moins l'a touché. L'écho est une seconde résolution, avec un registre neuf.
class StrikeLedger {
  StrikeLedger({Random? random}) : random = random ?? Random();

  /// La source des jets des traits — esquive et riposte — de la résolution.
  final Random random;

  final Map<String, bool> _lastDamage = {};
  final Set<String> _struck = {};
  final Set<String> _landed = {};

  /// Note un effet de dégâts : [landedOn] dit, pour chaque ennemi qu'il a
  /// visé, si un de ses coups au moins a porté.
  void noteDamageEffect(Map<String, bool> landedOn) {
    for (final MapEntry(key: id, value: landed) in landedOn.entries) {
      _lastDamage[id] = landed;
      _struck.add(id);
      if (landed) _landed.add(id);
    }
  }

  /// Vrai si le dernier effet de dégâts qui a visé [enemyId] l'a entièrement
  /// manqué : ce que la carte pose ensuite sur lui ne se pose pas (B138).
  bool missedByLastDamage(String enemyId) => _lastDamage[enemyId] == false;

  /// Les ennemis qu'un effet de dégâts de la résolution a visés.
  Set<String> get struck => Set.unmodifiable(_struck);

  /// Ceux qu'un coup au moins a touchés.
  Set<String> get landed => Set.unmodifiable(_landed);
}
```

  et `EffectStrategy.resolve` gagne, après `selectedEnemyId`, `required StrikeLedger ledger,`. `HealEffectStrategy`, `ArmorEffectStrategy`, `GainManaEffectStrategy` et `DrawEffectStrategy` reçoivent le paramètre et l'ignorent.

- [ ] **Step 2 : le coup du héros.** Dans `lib/game/services/effects/strategies.dart`, les imports gagnent `../../../models/enemy_trait.dart`, `../../controllers/inventory_controller.dart`, `../../systems/enemy_trait_rules.dart` et `../enemy_effects/enemy_effect_resolver.dart`. `DamageEffectStrategy.resolve` (`:23-92`) devient :

```dart
  @override
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  }) {
    int dealt = 0;
    // Les runes de la carte : critique, perforation, éclaboussure.
    final effective = card.effective;
    final charges = runController.ref.read(chargeCatalogProvider);
    // Par ennemi visé : un coup au moins a-t-il porté (B138, B143).
    final landedOn = <String, bool>{};

    for (var hit = 0; hit < effect.hits; hit++) {
      // Les ennemis sont relus à chaque coup : un mort ne reçoit plus rien.
      final living = combatController.currentState.enemies
          .where((e) => e.stats.currentPv > 0);
      final targets = switch (card.data.target) {
        CardTarget.singleEnemy =>
          living.where((e) => e.id == selectedEnemyId).toList(),
        CardTarget.allEnemies => living.toList(),
        _ => <EnemyInstance>[],
      };
      // Une cible unique morte ou absente : les coups restants sont perdus.
      if (targets.isEmpty) break;

      for (final enemy in targets) {
        final heroStats = runController.currentState.heroStats;
        // La part de Puissance du coup, arrondie vers le bas (A13).
        final might =
            effect.mightPerHit(heroStats.damageBonusFor(card.data.type));
        final initialDamage = scaledValue + might;
        final struck = _strike(
          runController,
          combatController,
          effective,
          enemy,
          heroStats,
          initialDamage,
          charges,
          ledger,
        );
        dealt += struck.dealt;
        landedOn[enemy.id] = (landedOn[enemy.id] ?? false) || struck.landed;
        // Ricochant : la cible frappée, les autres ennemis vivants prennent
        // leur part du coup (spec §4.6, A17). Un coup esquivé ne ricoche pas
        // (B145) ; chaque éclaboussure a son propre jet.
        if (card.data.target == CardTarget.singleEnemy &&
            effective.splashPercent > 0 &&
            struck.landed) {
          final base = max(
            1,
            (effective.splashPercent * initialDamage + 50) ~/ 100,
          );
          final others = combatController.currentState.enemies
              .where((e) => e.id != enemy.id && e.stats.currentPv > 0)
              .toList();
          for (final other in others) {
            final splash = _strike(
              runController,
              combatController,
              effective,
              other,
              heroStats,
              base,
              charges,
              ledger,
            );
            dealt += splash.dealt;
            landedOn[other.id] =
                (landedOn[other.id] ?? false) || splash.landed;
          }
        }
      }
    }

    ledger.noteDamageEffect(landedOn);
    _payLifesteal(runController, dealt);
    _payRuneLifesteal(runController, effective, dealt);
  }

  /// Un coup de [initialDamage] sur [enemy] (spec P-05 vague 4, §5.4, §5.5) :
  /// d'abord le jet d'esquive — esquivé, seul le journal des traits de
  /// l'ennemi change ; sinon le pipeline contre **ses** statuts, puis
  /// l'Armure, perforation de la carte comprise ; puis la riposte d'un porteur
  /// encore vivant. Rend les dégâts de pipeline — ceux que le vol de vie
  /// compte, 0 pour un coup esquivé — et si le coup a porté.
  ({int dealt, bool landed}) _strike(
    RunController runController,
    CombatController combatController,
    EffectiveCard effective,
    EnemyInstance enemy,
    EntityStats heroStats,
    int initialDamage,
    ChargeCatalog charges,
    StrikeLedger ledger,
  ) {
    if (DamagePipeline.dodges(
      EnemyTraitRules.dodgeChance(enemy),
      random: ledger.random,
    )) {
      combatController.updateEnemyStats(
        enemy.id,
        enemy.stats.copyWith(
          traitLog: [...enemy.stats.traitLog, TraitKind.dodge],
        ),
      );
      return (dealt: 0, landed: false);
    }
    final (finalDmg, isCrit) = DamagePipeline.calculate(
      initialDamage: initialDamage,
      attackerStats: heroStats,
      defenderStats: enemy.stats,
      charges: charges,
      critChanceBonus: effective.critChanceBonus,
    );
    combatController.updateEnemyStats(
      enemy.id,
      ChargeRules.noteHit(enemy.stats, charges).takeDamage(
        finalDmg,
        isCrit: isCrit,
        armorPiercePercent: effective.armorPiercePercent,
        armorPierceFloor: effective.armorPierceLevel,
      ),
    );
    // Tout coup de dégâts, absorbé ou non, déclenche la riposte (B133).
    if (finalDmg >= 1) {
      _riposte(runController, combatController, enemy.id, charges, ledger);
    }
    return (dealt: finalDmg, landed: true);
  }

  /// La riposte du porteur [enemyId], juste après le coup qu'il a reçu
  /// (B132 à B135, B144) : le porteur est relu après l'écriture du coup — un
  /// mort, encore sur le plateau jusqu'au nettoyage, ne riposte pas ; gelé, il
  /// riposte. Ses effets se résolvent par l'interprète côté ennemi, le porteur
  /// pour lanceur (spec P-05 vague 4, A12).
  void _riposte(
    RunController runController,
    CombatController combatController,
    String enemyId,
    ChargeCatalog charges,
    StrikeLedger ledger,
  ) {
    final carrier = combatController.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (carrier == null || carrier.stats.currentPv <= 0) return;
    final riposte = EnemyTraitRules.riposteOf(carrier);
    if (riposte == null ||
        !EnemyTraitRules.rolls(riposte.chance, random: ledger.random)) {
      return;
    }
    combatController.updateEnemyStats(
      enemyId,
      carrier.stats.copyWith(
        traitLog: [...carrier.stats.traitLog, TraitKind.riposte],
      ),
    );
    EnemyEffectResolver.resolve(
      EnemyCast(
        enemyId,
        combat: combatController,
        run: runController,
        inventory: runController.ref.read(inventoryProvider.notifier),
        charges: charges,
      ),
      [for (final effect in riposte.effects) carrier.effectiveEffect(effect)],
    );
  }
```

  `_payRuneLifesteal` et `_payLifesteal` ne changent pas.

- [ ] **Step 3 : ce qu'un coup esquivé ne pose pas (B138).** Dans `ApplyStatusEffectStrategy` (`:229-315`), `resolve` reçoit `required StrikeLedger ledger,` ; le bloc de `:264-281` — la branche de la cible unique et celle de `allEnemies`, jusqu'à la ligne 281, le `else if` de `CardTarget.self`, que le bloc reproduit telle quelle — devient :

```dart
    if (card.data.target == CardTarget.singleEnemy && selectedEnemyId != null) {
      final enemyIndex = combatController.currentState.enemies
          .indexWhere((e) => e.id == selectedEnemyId);
      // Un ennemi que le dernier effet de dégâts a entièrement manqué ne
      // reçoit pas ce que la carte pose ensuite sur lui (B138).
      if (enemyIndex != -1 && !ledger.missedByLastDamage(selectedEnemyId)) {
        final enemy = combatController.currentState.enemies[enemyIndex];
        combatController.updateEnemyStats(
          selectedEnemyId,
          enemy.stats.addStatus(status),
        );
      }
    } else if (card.data.target == CardTarget.allEnemies) {
      for (var enemy in combatController.currentState.enemies) {
        if (ledger.missedByLastDamage(enemy.id)) continue;
        combatController.updateEnemyStats(
          enemy.id,
          enemy.stats.addStatus(status),
        );
      }
    } else if (card.data.target == CardTarget.self) {
```

  L'appel de `_poseCharge` (`:249`) passe `ledger` en dernier ; `_poseCharge` le reçoit (`StrikeLedger ledger`) et son `poseOn` devient :

```dart
    void poseOn(EnemyInstance enemy) {
      // Comme un statut : rien sur un ennemi entièrement manqué (B138).
      if (ledger.missedByLastDamage(enemy.id)) return;
      combatController.updateEnemyStats(
        enemy.id,
        ChargeRules.pose(enemy.stats, charge, points, ChargeRules.bearerOf(enemy)),
      );
    }
```

  Ce qui précède tout coup — les runes ajoutées (`addedEffects`, résolues d'abord, `effect_resolver.dart:189`) comprises — ne trouve aucune entrée au registre et se pose.

- [ ] **Step 4 : la résolution et son collecteur (B143).** Dans `lib/game/services/effect_resolver.dart`, `resolveCard` gagne le paramètre nommé `Set<String>? dodgedEnemyIds` après `random`, et son doc dit : « [random] tire le jet de l'écho et ceux des traits ; [dodgedEnemyIds], s'il est donné, reçoit les ennemis que la carte a entièrement manqués, l'écho compris ». Ses étapes 3 et 4 (`:157-167`) deviennent :

```dart
    // 3. et 4. Une seconde résolution au plus, sans coût ni second jet (A19).
    // Elle ne rejoue pas la carte : les piles et les événements « carte
    // jouée » restent au contrôleur (P-3 (a)). Chaque résolution a son
    // registre des coups et ses jets (spec P-05 vague 4, §5.4).
    final effective = card.effective;
    final rng = random ?? Random();
    final ledgers = <StrikeLedger>[];
    void resolveOnce() => ledgers.add(_resolveEffects(card, effective,
        runController, deckController, combatController, selectedEnemyId,
        registry, rng));
    resolveOnce();
    if (effective.echoChance > 0 && rng.nextInt(100) < effective.echoChance) {
      resolveOnce();
    }
    // Les ennemis qu'aucune résolution n'a touchés (B143).
    if (dodgedEnemyIds != null) {
      final struck = {for (final ledger in ledgers) ...ledger.struck};
      final landed = {for (final ledger in ledgers) ...ledger.landed};
      dodgedEnemyIds.addAll(struck.difference(landed));
    }
```

  `_resolveEffects` reçoit `Random random` en dernier paramètre, rend `StrikeLedger` : `final ledger = StrikeLedger(random: random);` avant sa boucle, `ledger: ledger,` dans l'appel `registry.get(effect.type)?.resolve(…)` (`:204-212`), `return ledger;` après la boucle. Rien d'autre ne bouge dans ce fichier ; `resolveCard` rend toujours son `bool`.

- [ ] **Step 5 : le contrôleur et la Marque.** Dans `lib/game/systems/passives/passive_strategy.dart`, `PassiveEvent` gagne :

```dart
  /// Les ennemis que la carte jouée a entièrement manqués — tous ses coups sur
  /// eux esquivés, l'écho compris (spec P-05 vague 4, B143) ; vide sinon.
  final Set<String> dodgedEnemyIds;
```

  et `this.dodgedEnemyIds = const {},` dans son constructeur. Dans `MageMarkPassive.resolve` (`passive_strategies.dart:62-73`), après `if (enemyId == null) return;` :

```dart
    // Un ennemi qui a esquivé tous les coups de la carte n'est pas marqué, et
    // le compteur n'est pas consommé : la carte de dégâts suivante marque
    // (B143), comme sur une cible morte.
    if (event.dodgedEnemyIds.contains(enemyId)) return;
```

  Dans `lib/game/controllers/combat_controller.dart`, `applyPlayerCardPlay` (`:228-256`) crée `final dodged = <String>{};` avant `resolveCard`, lui passe `dodgedEnemyIds: dodged`, et passe `dodgedEnemyIds: dodged` à `_afterCardPlayed` ; `playSignature` (`:265-308`) fait de même autour de son `resolveCard` (`:288-295`) et de son `_afterCardPlayed` (`:306`). `_afterCardPlayed(CardInstance card, {required String? enemyId, required Set<String> dodgedEnemyIds})` passe `dodgedEnemyIds: dodgedEnemyIds` aux trois `PassiveEvent` qu'il construit (D9) ; le reste de `_afterCardPlayed`, reliques et `cleanDeadEnemies()` compris, ne change pas.

- [ ] **Step 6 : les tests.** Dans `test/unit/enemy_trait_rules_test.dart`, `TestWidgetsFlutterBinding.ensureInitialized();` en tête de `main`, comme `rune_resolution_test.dart:29` et `combat_signature_test.dart:29` : la fixture lit `rootBundle`. Le groupe de la Task 5 n'en a pas besoin — il ne lit que `shippedChargeCatalog()`, par `dart:io` (`shipped_data.dart:15-18`) — et l'appel ne le gêne pas. À la suite de ce groupe, la fixture :

```dart
  late GameDataRegistry registry;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUpAll(() async => registry = await loadGameDataRegistry(rootBundle));
  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
    // Le Paladin : ni Puissance ni critique au depart, les chiffres sont nets.
    run.startNewRun(registry.heroes.singleWhere((h) => h.id == 'paladin'));
  });
  tearDown(() => container.dispose());

  EnemyEffect posed(String id, int value, {int? duration}) => EnemyEffect(
        CardEffect(
            type: 'apply_status', value: value, statusId: id, duration: duration),
        EnemyEffectTarget.hero,
      );
  const dodger = DodgeTrait(100);
  final freezer = RiposteTrait(100, [posed('freeze', 1)]);

  EnemyInstance foe(String id,
          {List<EnemyTrait> traits = const [], int pv = 100, int armor = 0}) =>
      EnemyInstance(
        id: id,
        data: EnemyData(
            id: id, maxHp: 100, baseDamage: 1, spritePath: '', traits: traits),
        stats: EntityStats(maxPv: 100, currentPv: pv, armure: armor, might: 0),
      );

  void fight(List<EnemyInstance> enemies) => combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: enemies.first.id,
        turnPhase: TurnPhase.player,
      );

  CardInstance strike({
    int value = 5,
    int hits = 1,
    CardTarget target = CardTarget.singleEnemy,
    List<CardEffect> then = const [],
    List<String> runes = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'test',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: target,
          effects: [CardEffect(type: 'damage', value: value, hits: hits), ...then],
        ),
        forgeUpgrades: runes,
      );

  /// Joue [card] sur la sélection ; rend les ennemis entièrement manqués.
  Set<String> play(CardInstance card, {Random? random}) {
    final dodged = <String>{};
    expect(
      EffectResolver.resolveCard(card, run, deck, combat,
          combat.currentState.selectedEnemyId,
          container.read(effectRegistryProvider),
          random: random, dodgedEnemyIds: dodged),
      isTrue,
    );
    return dodged;
  }

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  EntityStats hero() => run.currentState.heroStats;
  int freezeOnHero() => ChargeRules.points(hero(), 'freeze');
```

  Groupe `L esquive dans le coup du heros` (16) :
  1. `a 100 % : rien n est ecrit que le journal — ni degats, ni noteHit, ni critique` — l'esquiveur porte la Foudre rompue (`shock` à 3) ; héros à 100 de critique ; `play(strike())` → PV 100, `chargeHits` vide, `lastActionWasCrit` faux, `traitLog == [TraitKind.dodge]`.
  2. `un jet par coup : trois coups, trois jets` — `strike(hits: 3)` à 100 → trois `dodge` ; esquive 50, `random: ScriptedRandom([0, 99, 0])` → deux `dodge`, PV 95.
  3. `une carte sur tous les ennemis : un jet par cible` — deux esquiveurs et un ennemi sans trait, `target: CardTarget.allEnemies` → seul le troisième à 95 ; chaque esquiveur un `dodge`.
  4. `a 0 %, le jeu d aujourd hui, aucun jet tire` — `DodgeTrait(0)` et `random: ScriptedRandom(const [])` → PV 95, `traitLog` vide, rien ne lève.
  5. `le Poison et le Feu deja poses touchent l esquiveur` — l'esquiveur porte `poison` 3 (durée 2) et 2 Feu posés par `ChargeRules.pose(…, ChargeBearer.enemy)` ; `runEnemyPhaseStart(combat)` (`enemy_phase_helper.dart`) → ses PV sous 97 (le Poison seul en laisserait 97), `traitLog` vide.
  6. `un esquiveur gele esquive (B144)` — Gel rompu en attente sur l'esquiveur ; `play(strike())` → PV 100, un `dodge`.
  7. `B138 : degats puis Poison ne posent rien sur l esquiveur, la rune posee avant se pose` — l'esquiveur `foe('d', traits: [dodger])` ; `strike(then: [poison 2 durée 3, CardEffect(type: 'apply_status', value: 2, statusId: 'burn')], runes: ['freezing:1'])` → aucune entrée `poison`, `ChargeRules.points(byId('d').stats, 'burn') == 0` (la charge, par `_poseCharge`), `ChargeRules.points(byId('d').stats, 'freeze') > 0`.
  8. `B138 : ce qui precede tout coup se pose ; l echo ouvre un registre neuf` — une carte `[poison 2 durée 3, damage 5]` sur l'esquiveur → `poison` 2 posé ; PV 100. Second cas, la même carte avec `runes: ['echo:7']` et `random: ScriptedRandom([0])` (l'écho part) → `poison` 4 sur l'esquiveur : la seconde résolution ne lit pas le coup manqué de la première (Review Focus 3 ; un registre partagé rendrait 2).
  9. `B138 : un coup qui porte sur trois laisse poser la suite` — esquive 50, `strike(hits: 3, then: [poison 2 durée 3])`, `ScriptedRandom([0, 0, 99])` → `poison` 2 posé.
  10. `B138 : une carte sur tous ne pose rien sur l esquiveur, tout sur les autres` — `target: allEnemies`, `then: [poison 2 durée 3]`, un esquiveur et un ennemi sans trait → `poison` sur le second seulement.
  11. `B145 : un coup esquive ne ricoche pas` — cible esquiveur, voisin sans trait, `runes: ['splash:1']` → voisin à 100.
  12. `B145 : une eclaboussure sur un esquiveur a son propre jet` — cible sans trait, voisin esquiveur, `splash:1` → cible à 95, voisin à 100 et un `dodge`.
  13. `B145 : sur deux coups, celui qui porte eclabousse` — cible à esquive 50, `strike(hits: 2, runes: ['splash:1'])`, voisin sans trait, `ScriptedRandom([0, 99])` → cible à 95, voisin frappé une fois.
  14. `B143 : la Marque ne se pose pas sur l ennemi entierement manque, son compteur reste` — `run.startNewRun(mage, mageMark())`, le `HeroData` et le `PassiveData` de `passives_mage_test.dart:28`, `:56-62` ; un esquiveur sélectionné et un ennemi sans trait ; `combat.applyPlayerCardPlay(strike())` → aucun `vulnerable` sur l'esquiveur ; `combat.selectEnemy` du second, une autre carte de dégâts → `vulnerable` 1 sur lui.
  15. `B143 par l echo : manque puis touche, l ennemi n est pas un manque` — esquive 50, `runes: ['echo:7']` : `ScriptedRandom([0, 0, 99])` (esquivé, écho, porté) → `play` rend `{}` ; `ScriptedRandom([99, 0, 0])` (porté, écho, esquivé) → `{}` (un collecteur qui ne lirait que la dernière résolution rendrait `{id}`) ; `ScriptedRandom([0, 0, 0])` → `{id}`.
  16. `B143 par une signature : playSignature suit le meme chemin` — la mise en place de `start` (`combat_signature_test.dart:57-85`) : un héros `paladin`, `withPassive: mageMark()`, ses vraies signatures ; l'esquiveur posé par `combat.updateState` en seul ennemi ; `combat.playSignature(smite, enemyId: id)` → vrai, aucun `vulnerable`.

  Groupe `La riposte dans le coup du heros` (15) :
  17. `a 100 % : la charge sur le heros, une entree riposte, le coup ecrit` — `foe('p', traits: [freezer])`, `play(strike())` → porteur à 95, `traitLog == [TraitKind.riposte]`, `freezeOnHero() == 1`.
  18. `un jet par coup` — `strike(hits: 3)` → `freezeOnHero() == 3`, trois `riposte` ; `RiposteTrait(50, …)` et `ScriptedRandom([0, 99, 0])` → 2.
  19. `d une signature` — la mise en place du 16, le porteur en seul ennemi ; `playSignature(smite, enemyId: 'p')` → `freezeOnHero() == 1`.
  20. `sur tous les ennemis : chaque porteur frappe riposte` — deux porteurs, `target: allEnemies` → `freezeOnHero() == 2`.
  21. `un porteur tue par le coup ne riposte pas, encore present a 0 PV` — porteur à 1 PV : après `resolveCard`, `byId('p').stats.currentPv == 0` (toujours dans `state.enemies`), `traitLog` vide, `freezeOnHero() == 0`.
  22. `un coup esquive ne riposte pas` — `traits: [dodger, freezer]` → `traitLog == [TraitKind.dodge]`, `freezeOnHero() == 0`.
  23. `un coup de 0 ne riposte pas` — `strike(value: 0)` → `traitLog` vide.
  24. `absorbe par l Armure, elle part` — porteur à 50 d'Armure → PV 100, `freezeOnHero() == 1`.
  25. `le heros gele par riposte : en attente, la suite du tour pleine` — héros à 4 Gel (`ChargeRules.pose(…, ChargeBearer.hero)`) ; `strike(hits: 2)` → porteur à 90 (deux coups pleins), piste du Gel du héros `brokenPending`, `ChargeRules.weakenPercent(hero()) == 0`, deux `riposte`.
  26. `un Gel deja en attente ne recoit rien, le journal note la riposte` — Gel du héros en attente ; `play(strike())` → piste inchangée, `freezeOnHero() == 0`, un `riposte`.
  27. `un porteur gele riposte (B144)` — Gel rompu en attente sur le porteur → `freezeOnHero() == 1`.
  28. `l echo : la seconde resolution a ses propres jets` — `runes: ['echo:7']` : à 100 → `freezeOnHero() == 2` ; `RiposteTrait(50, …)`, `ScriptedRandom([0, 0, 99])` → 1.
  29. `a 0 %, rien, aucun jet` — `RiposteTrait(0, …)`, `random: ScriptedRandom(const [])` → rien ne lève, `freezeOnHero() == 0`.
  30. `la Foudre d une riposte : rompue a 3 pendant le tour, remise a 0 a la fin du tour` — héros à 2 Foudre ; riposte `shock` 1 → `ChargeRules.points(hero(), 'shock') == 3`, piste `brokenActive` ; `combat.startEnemyTurn()` → 0.
  31. `une riposte de Poison pose sa duree` — `RiposteTrait(100, [posed('poison', 1, duration: 3)])` → une entrée `poison` sur le héros, valeur 1, durée 3.

- [ ] **Step 7 : vérifier.** `flutter test test/unit/enemy_trait_rules_test.dart` → vert ; puis le chemin du héros, sans en retoucher un test : `flutter test test/unit/effect_resolver_test.dart test/unit/rune_resolution_test.dart test/unit/multi_hit_test.dart test/unit/passives_mage_test.dart test/unit/combat_signature_test.dart test/unit/charge_symmetry_test.dart test/unit/tranche_2_cards_test.dart test/unit/tranche_3_cards_test.dart` → verts ; `git diff --stat HEAD -- test` ne nomme que `test/unit/enemy_trait_rules_test.dart` ; `dart analyze` → `No issues found!` ; `flutter test` → **2268** (2237 + 31).
- [ ] **Step 8 : commit.** `feat(bestiaire): l esquive et la riposte dans le coup du heros`.

### Task 7: Ce que le joueur lit des traits et du butin

**Files :**
- Modify : `lib/game/systems/status_readout.dart:17`, `:194-198` (et deux fonctions après `of`) ; `lib/game/systems/ornament_layout.dart:173-184` ; `lib/ui/widgets/hud/enemy_sheet_view.dart` ; `lib/ui/widgets/hud/enemy_sheet_panel.dart:98-109` ; `lib/game/components/entities/enemy_card.dart:216-221`, `:286-299` ; `lib/game/components/entities/combat_entity.dart:540-556`, `:627-664` ; `lib/l10n/app_fr.arb`, `app_en.arb` et les trois `app_localizations*.dart`
- Test : `test/unit/status_readout_test.dart`, `test/unit/ornament_layout_test.dart`, `test/unit/enemy_sheet_view_test.dart`

**Interfaces :**
- Consumes : `EnemyTrait`, `DodgeTrait`, `RiposteTrait`, `TraitKind`, `EntityStats.traitLog` (Task 5) ; `EnemyInstance.loot` (Task 2) ; `statusOrChargeName`, `l10n.intentPercent` (Task 3).
- Produces — `status_readout.dart` :
  - `enum ReadoutTone { buff, debuff, charged, trait, loot }` ; `toneColor` : `trait` → `Color(0xFF69F0AE)`, `loot` → `Color(0xFFFFD54F)`.
  - `static List<StatusReadout> StatusReadout.ofTraits(List<EnemyTrait> traits, ChargeCatalog charges, AppLocalizations l10n, String locale)` (D12) — une entrée par trait, dans l'ordre : `key` `'trait:<kind>'`, émoji `💨` (esquive) ou `↩️` (riposte), `restValue` `l10n.intentPercent(chance)`, ton `trait`, titre `traitDodgeTitle(chance)` ou `traitRiposteTitle(chance)`, aide `traitDodgeHint(chance)` ou `traitRiposteHint(chance, value, statusOrChargeName(statusId, …))` de son seul effet ; `turnsLeft` nul.
  - `static List<StatusReadout> StatusReadout.ofLoot(int loot, AppLocalizations l10n)` (D11) — vide à 0 ; sinon `key` `'loot'`, `💰`, `'$loot'`, ton `loot`, titre `lootTitle(loot)`, aide `lootHint`.
  - `StatusReadout.of` ne change pas.
- `statusIcons(readout, {List<StatusReadout> traits = const []})` (`ornament_layout.dart:176`) : les traits d'abord, tous montrés ; puis les altérations et les bonus dans l'ordre d'aujourd'hui, pour la place qui reste sur `shownStatusCount` (`max(0, 3 − traits.length)`) ; le reste caché (A20).
- `EnemySheetView` gagne `final List<SheetEntry> traits` (des `ofTraits`) ; `bonuses` finit par `ofLoot(enemy.loot, l10n)`. `EnemySheetPanel` dessine `l10n.sheetSectionTraits`, en `Color(0xFF69F0AE)`, avant les bonus, si `view.traits` n'est pas vide (B142).
- `EnemyCard._refreshStatuses` : `statusIcons((left: [...readout.left, ...StatusReadout.ofLoot(instance.loot, l10n)], right: readout.right), traits: StatusReadout.ofTraits(instance.data.traits, game.chargeCatalog, l10n, activeLocale))`.
- `EnemyCard._applyInstance` (D15), avant `instance = next` : `final stolen = next.loot - instance.loot;` ; si `stolen > 0`, `game.heroCard?.spawnFloatingText(l10n.floatGoldLost(stolen), const Color(0xFFFFD54F), <pileTop du héros>)`. Rien quand le butin ne monte pas (A17).
- `CombatEntity._spawnTraitTexts(EntityStats oldStats, EntityStats newStats)`, appelé dans `triggerHitReactions` à côté de `_spawnChargeHitBonuses` : une entrée de plus au `traitLog` → un texte, décalés de `chargeHitStaggerMs` comme les bonus de Foudre ; `dodge` → `l10n.floatDodge` à `pileTop` ; `riposte` → `l10n.floatRiposte` à côté du porteur (`bodyCenter` décalé vers le héros) ; couleur `Color(0xFF69F0AE)`. Le Corbeau qui se soigne ne montre rien de plus (B140).
- Les clés ARB, textes de spec §6.3 et §6.5 (« −5 or » s'écrit avec le signe moins U+2212, comme `statusWeaknessHint`) :

| Clé | Paramètres | Français · anglais |
|:---|:---|:---|
| `traitDodgeTitle` | `percent` | « Esquive {percent} % » · « Dodge {percent}% » |
| `traitDodgeHint` | `percent` | la phrase B138 de §6.3 |
| `traitRiposteTitle` | `percent` | « Riposte {percent} % » · « Riposte {percent}% » |
| `traitRiposteHint` | `percent`, `amount`, `status` | « Quand le héros le frappe : {percent} % de chances de lui poser {amount} {status}. » · « When the hero hits it: {percent}% chance to apply {amount} {status} to the hero. » |
| `lootTitle` | `gold` | « Butin : {gold} or » · « Loot: {gold} gold » |
| `lootHint` | — | « L'or volé est perdu. » · « Stolen gold is lost. » |
| `sheetSectionTraits` | — | « Traits » · « Traits » |
| `floatDodge`, `floatRiposte` | — | « Esquive ! » · « Dodge! » ; « Riposte ! » · « Riposte! » |
| `floatGoldLost` | `gold` | « −{gold} or » · « −{gold} gold » |

**Trous confiés à cette tâche :** `statusIcons` sans `traits` inchangé (`ornament_layout_test.dart:100-182`, intact) ; `flutter gen-l10n`. Ce qui se voit — « Esquive ! », « Riposte ! », « −5 or », l'ordre de la ligne — va aux tests manuels M4, M6, M7, M12 de la spec.

- [ ] **Step 1 : les tests rouges.** `test/unit/status_readout_test.dart` (4) :
  1. `ofTraits : l esquive, son pourcentage, en vert` — `DodgeTrait(20)` : `💨`, `'20 %'` (fr) et `'20%'` (en), ton `trait`, titre « Esquive 20 % », aide fr « Esquive 20 % des coups du héros : un coup esquivé n'inflige rien, et ne pose rien de ce que la carte pose ensuite sur lui. », en « Dodges 20% of the hero's hits: a dodged hit deals nothing, and applies nothing the card applies to it afterwards. »
  2. `ofTraits : la riposte et sa phrase, la charge nommee au catalogue` — `RiposteTrait(50, [freeze 1 → hero])` : `↩️`, `'50 %'`, « Riposte 50 % », aide « Quand le héros le frappe : 50 % de chances de lui poser 1 Gel. » ; en « When the hero hits it: 50% chance to apply 1 Freeze to the hero. »
  3. `ofLoot : rien a 0, le butin et sa phrase sinon` — `ofLoot(0, fr)` vide ; `ofLoot(5, fr)` : `💰`, `'5'`, ton `loot`, « Butin : 5 or », « L'or volé est perdu. » ; en « Loot: 5 gold », « Stolen gold is lost. »
  4. `toneColor : le vert des bonus pour un trait, l or pour le butin` — `0xFF69F0AE`, `0xFFFFD54F`.

  `test/unit/ornament_layout_test.dart` (1) : 5. `statusIcons : les traits d abord, toujours montres, jamais sous +N` — un trait, trois altérations, un bonus → montrés `[trait, d1, d2]`, cachés `[d3, b1]` ; quatre traits → les quatre montrés, tout le reste caché.

  `test/unit/enemy_sheet_view_test.dart` (1) : 6. `la fiche : la section des traits, le butin parmi les bonus` — un ennemi à `DodgeTrait(20)` et `loot: 5` : `traits.single.text == '💨 Esquive 20 %'`, son aide la phrase B138 ; `bonuses.last.text == '💰 Butin : 5 or'` ; un ennemi sans trait → `traits` vide.
- [ ] **Step 2 : faire rougir.** Les trois fichiers → compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus ; les vingt entrées ARB (dix clés, en français et en anglais) ; `flutter gen-l10n`.
- [ ] **Step 4 : vérifier.** Les trois fichiers → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2274** (2268 + 6) ; `BASE=0ce15c96; git diff $BASE -- test | grep -c '^+.*testWidgets(' || true` → `0` (`BASE` : Task 1, Step 0).
- [ ] **Step 5 : commit.** `feat(bestiaire): les traits et le butin a l ecran, la fiche et les textes flottants` (les trois `app_localizations*.dart` compris).

### Task 8: Les outils — l'éditeur et le menu de debug

**Files :**
- Modify : `lib/services/content_editor/entity_descriptor.dart:688-696` ; `lib/game/services/debug_actions.dart` (après `spawnEnemy`) ; `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` (après « Faire apparaitre », `:116-126`)
- Test : `test/unit/content_editor/entity_descriptor_test.dart`, `test/unit/content_editor/entity_validator_test.dart`, `test/unit/debug_actions_test.dart`

**Interfaces :**
- Consumes : `TraitKind`, `RiposteTrait.castable`, `EnemyTrait.withChance`, `EnemyData.withTraits` (Task 5) ; `CombatController.updateEnemy`.
- `enumKeys` de l'onglet Ennemi gagne, lus sur le modèle : `'traits[].type'` (`_names(TraitKind.values)`), `'traits[].effects[].type'`, `'.target'`, `'.statusId'` (les lignes de `RiposteTrait.castable`). Le gabarit ne change pas : `place` et `traits` y restent absentes.
- `static void DebugActions.setTraitChance(RefReader read, String enemyId, int? chance)` — rien hors de `_allowed`, ni pour un ennemi absent ; `chance` non nul → `combat.updateEnemy(enemy.copyWith(data: enemy.data.withTraits([for (final t in enemy.data.traits) t.withChance(chance)])))` ; nul → la donnée du registre chargé de même id (`read(gameDataLoaderProvider).valueOrNull?.enemies`, D13), rien sans elle.
- L'onglet Combat : pour chaque ennemi du plateau dont `data.traits` n'est pas vide, une ligne « `<n>. <nameFr>` » et trois boutons, « Trait 0 % », « normal », « 100 % » → `setTraitChance(ref.read, id, 0 | null | 100)`.

- [ ] **Step 1 : les tests rouges** (5) :
  1. `entity_descriptor_test.dart` — `les types, cibles et statuts d un trait et de sa riposte sont des enumerations imbriquees` : `traits[].type` `['dodge', 'riposte']` ; `traits[].effects[].type` `['apply_status']` ; `.target` `['hero']` ; `.statusId` `['poison', 'freeze', 'burn', 'shock']`.
  2. `entity_validator_test.dart` — `un type de trait inconnu et un vol d or de riposte sont refuses par les listes fermees` : `"traits": [{"type": "thorns", "chance": 20}]` → `faults.single.field == 'traits[0].type'` ; une riposte `[{"type": "steal_gold", "value": 5, "target": "hero"}]` → `faults.single.field == 'traits[0].effects[0].type'`.
  3. `entity_validator_test.dart` — `une riposte de deux effets est refusee par le modele` : deux `freeze` 1 → `hero`, chacun admis par les listes → le message contient `le modèle refuse ce document` et `2 effets : une riposte en porte 1`.
  4. `entity_validator_test.dart` — `le gabarit de l ennemi ne change pas` : `jsonDecode(template)` sans clé `place` ni `traits`, et validé sans faute.
  5. `debug_actions_test.dart` — `setTraitChance force la chance des traits d une instance, null rend la donnee chargee` : `gameDataLoaderProvider.overrideWith((ref) async => GameDataRegistry(enemies: [esquiveur], heroes: const [], cards: const [], events: const [], passives: const [], relics: const [], forgeUpgrades: const []))`, attendu par `.future` ; l'esquiveur (`DodgeTrait(20)`) sur le plateau → `100` : `dodgeChance == 100` ; `0` : le trait reste, chance 0 ; `null` : 20 ; un id absent : l'état ne change pas.
- [ ] **Step 2 : faire rougir.** Les trois fichiers → échecs.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus.
- [ ] **Step 4 : vérifier.** Les trois fichiers et `test/unit/content_editor/` → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2279** (2274 + 5).
- [ ] **Step 5 : commit.** `feat(bestiaire): les traits dans l editeur et le menu de debug`.

### Task 9: La vérification finale

Aucun code ; un correctif éventuel retourne à la tâche qui possède le fichier, puis ces contrôles se rejouent. **Chaque commande qui lit `$BASE` commence, dans le même appel de shell, par `BASE=0ce15c96;`** — le commit de départ du plan (Task 1, Step 0, qui donne aussi la commande qui le retrouve s'il a changé) : une variable ne passe pas d'un appel ni d'un sous-agent à l'autre.

- [ ] **Step 1 : l'analyse et la suite.** `dart analyze` → `No issues found!` ; `flutter test` → `+2279: All tests passed!`.
- [ ] **Step 2 : l'invariant de la partie 1.** `git diff --stat $BASE -- assets/data` → vide ; `git diff --stat $BASE -- test/unit/enemy_phase_characterization_test.dart` → vide ; `git diff --stat $BASE -- pubspec.yaml site` → vide ; `dart run tool/sync_assets.dart --check` → passe.
- [ ] **Step 3 : une seule règle du plateau.** `git grep -n "< 5" -- lib/game/controllers/combat_controller.dart` → rien ; `git grep -nE "enemies\.length (<|>=) " -- lib` → seulement `lib/game/services/debug_actions.dart` (`spawnEnemy`) et `lib/ui/widgets/debug/tabs/debug_combat_tab.dart`, tous deux contre `maxEnemiesOnBoard`.
- [ ] **Step 4 : la preuve que le chemin des cartes ne change qu'aux endroits nommés (spec §9).** `git diff --stat $BASE -- lib/game/services/effects lib/game/services/effect_resolver.dart` → exactement `effect_strategy.dart`, `strategies.dart`, `effect_resolver.dart`. Dans `git diff $BASE -- lib/game/services/effects lib/game/services/effect_resolver.dart`, le vérificateur ne trouve de hunk que dans : les imports ; `StrikeLedger` et le paramètre `ledger` d'`EffectStrategy.resolve` ; ce paramètre sur les `resolve` de `HealEffectStrategy`, `ArmorEffectStrategy`, `GainManaEffectStrategy`, `DrawEffectStrategy` ; `DamageEffectStrategy.resolve` (ses deux appels de `_strike`, la condition de l'éclaboussure, `landedOn`, `noteDamageEffect`), `_strike`, `_riposte` ; `ApplyStatusEffectStrategy.resolve` et `_poseCharge` ; dans `resolveCard`, `dodgedEnemyIds`, `rng` et les registres (D6), son `bool` gardé ; `_resolveEffects`, son registre créé et rendu. Hors de ces fichiers : `applyPlayerCardPlay`, `playSignature`, `_afterCardPlayed`, `PassiveEvent`, `MageMarkPassive`.
- [ ] **Step 5 : aucune assertion du chemin du héros ne bouge.** `for f in $(git diff --name-only $BASE -- test); do git diff $BASE -- "$f" | grep -q '^-.*expect(' && echo "$f"; done` → au plus `test/encounter_system_test.dart` (D2), `test/unit/enemy_intent_test.dart`, `test/unit/intent_texts_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart` (Tasks 1 et 3) ; `git diff $BASE -- test | grep -c '^-.*expect(played' || true` → `0` ; `BASE=0ce15c96; git diff $BASE -- test | grep -c '^+.*testWidgets(' || true` → `0` (`BASE` : Task 1, Step 0).
- [ ] **Step 6 : l'arbre propre.** `git status --short` ne montre ni `pubspec.lock`, ni les fichiers régénérés de `macos/`, `linux/`, `windows/` (restaurés par `git restore` s'ils paraissent), ni `docs/.obsidian/workspace.json`. Rien à commiter : la tâche ne fait pas de commit.
