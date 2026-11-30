# P-05 vague 3 — le socle : le langage des intentions — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** une intention ennemie devient une liste d'effets écrite avec les clés des effets de cartes, chaque effet portant sa cible vue de son lanceur ; un interprète côté ennemi la résout sur les couches pures partagées ; l'ordre de la phase ennemie passe du rendu au contrôleur ; les quatre ennemis migrent à valeurs identiques, et **le jeu ne change pas** — mêmes dégâts, même Armure, même Puissance, mêmes pastilles, mêmes phrases.

**Architecture :** le modèle (`lib/models/enemy_intent.dart`) gagne `EnemyEffect` (un `CardEffect` intact et sa cible), la table `EnemyEffect.castable` de ce qu'un ennemi porte, et `IntentKind`, la seule règle des paliers ; un interprète neuf, `EnemyEffectResolver`, et son registre de trois stratégies (`lib/game/services/enemy_effects/`) n'appellent que `DamagePipeline`, `ChargeRules`, `StatGains`, `EffectResolver.createStatus` et les deux contrôleurs ; `TurnPhaseManager.enemyActions()` rend la séquence, paresseuse et relue à chaque pas, que `HerosDraftGame` anime sans rien décider. Le chemin des cartes du héros ne change pas d'un octet : une liste fermée de fichiers permis le prouve (§5.2, §10 de la spec).

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test`.

**Spec :** `docs/superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md`, en entier — décisions B1, B6, B10, B13, B31, B42, B56, B62 (§1.1), arbitrages A1 à A17 (§1.2), mesures §2.1 et §2.2, découpage §11, contrôles §10 et §12, « Pour le Review Focus du plan » ; et ses vérifications, `docs/superpowers/specs/2026-11-27-p05-langage-des-intentions-design-verifications.md` §4. **Ne rouvrir aucun de ces arbitrages.**

Branche : `feat/v0.6.3-langage-des-intentions`, sans en créer, un commit par tâche. Base de tests : **2051** (re-mesurée le 27/11 sur `15a29c2c`, dont `lib/`, `test/` et `assets/` sont ceux de `725421fb` — `git diff --stat 725421fb -- lib test assets` est vide : `flutter test` → `+2051: All tests passed!`). Total attendu à la fin : **2121**. Toute référence `fichier:ligne` est lue le 27/11 sur la branche ; les Tasks 3 et 4 désignent aussi les endroits par symbole, leurs fichiers ayant bougé dans les tâches précédentes.

**Ordre d'exécution : 1 → 2 → 3 → 4 → 5.** Les Tasks 1 et 2 sont indépendantes ; la Task 3 dépend de 1 et 2 ; la Task 4 de 3.

| Après la tâche | 1 | 2 | 3 | 4 | 5 |
|:---|:---:|:---:|:---:|:---:|:---:|
| `flutter test` | 2072 | 2096 | 2110 | 2121 | 2121 |

---

## Contraintes globales

Recopiées du fichier d'orchestration (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md` §3.5) ; elles valent pour chaque tâche :

- `dart analyze` rend `No issues found!` et `flutter test` est entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, ne rien commiter sur `main`, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- **Jamais `dart format`** ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (**`git add` par chemin, jamais `git add -A`**), les restaurer par `git restore` s'ils apparaissent modifiés. Ne jamais indexer `docs/.obsidian/workspace.json`.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit. **Aucune n'est prévue** (spec §3, §6) : `git diff 725421fb -- lib/l10n` reste vide.
- Après une suppression ou un déplacement sous `assets/`, ou un changement de format d'un `enemy.json` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge — `flutter test` ne purge jamais ce dossier.
- Tout texte joueur d'un JSON porte `_fr` et `_en` (aucun n'est ajouté) ; un id est le nom de son fichier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart` (aucun n'est ajouté).
- Les trois couches de `CLAUDE.md` ne se mélangent pas : Flame lit ce qu'il reçoit et ne décide rien ; aucun widget dans Flame, aucun composant Flame dans `lib/ui/`. Pas de code sans lecteur, pas de code mort, pas de bloc commenté.
- **Aucun test d'écran neuf** (ADR-113, D77) : aucun `testWidgets(` ajouté ; les calculs, les données, les contrôleurs, la sauvegarde. Ce que verrait un écran est aux tests manuels de la spec, §10.2 (M1 à M9).
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/` : ils appartiennent à `patch-notes-writer`.
- **La liste fermée des fichiers permis sous `lib/`** (spec §5.2) : les 15 fichiers de §2.2 qui changent — `models/enemy_intent.dart`, `models/enemy_instance.dart`, `models/data/enemy_data.dart`, `game/controllers/combat_controller.dart`, `game/controllers/combat/turn_phase_manager.dart`, `game/heros_draft_game.dart`, `game/components/entities/enemy_card.dart`, `ui/screens/game_screen.dart`, `models/data/model_extensions.dart`, `ui/widgets/hud/intent_pips.dart`, `ui/widgets/hud/enemy_intents_panel.dart`, `ui/widgets/hud/enemy_sheet_view.dart`, `tutorial/tutorial_engine.dart`, `tutorial/widgets/tutorial_enemy_intents_widget.dart`, `services/content_editor/entity_descriptor.dart` — et les trois neufs, `models/enemy_action.dart`, `game/services/enemy_effects/enemy_effect_resolver.dart`, `game/services/enemy_effects/enemy_effect_strategies.dart`. **Aucun autre fichier de `lib/` ne change**, et dans les quatre qui portent aussi le chemin du héros, seules les plages de spec §5.2 bougent.

## Review Focus

Les cinq modes d'échec les plus probables que la spec implique et qu'aucun test du dépôt ne garde encore ; chacun a son test dans la tâche nommée. Les autres trous remontés — la section « Pour le Review Focus du plan » de la spec (neuf points) et le §4 de ses vérifications (quatre points au tour 2, sept au tour 1) — sont confiés un à un à leur tâche, ligne « Trous confiés » ; aucun ne reste orphelin.

1. **Le héros meurt dans le filet du boss** : au niveau 8, acte 10, le multiplicateur vaut environ 9,6 (l'Orc y a 77 de Puissance pour 8 de `baseDamage`) ; avec un critique à 100, l'Orc fait plus de 70 par coup, et `endEnemyTurn` ne fait rien sur un héros mort (`turn_phase_manager.dart:165`) — le filet mesurerait un état figé, et le croirait juste. → **Task 1** : le héros de chaque scénario à 5000 PV, et `expect(run.currentState.isDead, isFalse)` à chaque tour.
2. **Le renfort tiré par les statuts ne joue pas, ou l'ennemi entré en cours de phase joue** : un renfort que `resolveEnemyStatuses` tire de la réserve (`combat_controller.dart:418-426`) est sur le plateau au premier pas et agit, comme aujourd'hui ; un ennemi ajouté après le premier pas n'agit pas. → **Task 4**, `enemy_phase_sequence_test.dart` : `un renfort tire par les statuts agit dans la meme phase` et `un ennemi entre apres le premier pas n agit pas`.
3. **La légende du tutoriel garde ses bornes recopiées** : la recherche de spec §12, `>= ?(6|12|20)`, ne voit pas les bornes en texte (« < 6 », « 6–11 », « 12–19 », « ≥ 20 », `tutorial_enemy_intents_widget.dart:47-68`). → **Task 3**, `intent_pips_test.dart` : `la legende du tutoriel lit ses bornes et ses couleurs` (tiret demi-cadratin et « ≥ » compris) ; **Task 5**, une recherche sur ces chaînes dans `lib/`.
4. **Une faute d'écriture perdue en silence** : aujourd'hui un type d'intention inconnu devient une attaque (`enemy_intent.dart:11-14`), et `CardEffect.fromJson` ignore une clé inconnue. Une clé `targte`, une intention de deux effets ou l'ancien format doivent faire échouer le chargement par un message qui les nomme. → **Task 2** (`une cle mal ecrite est refusee, nommee`, `hits, mightRatio et scaleWith sont refuses`) ; **Task 3** (`l ancien format est refuse et nomme`, `deux effets sont refuses en 0.6.3`, `le message nomme l ennemi, l intention et l effet`).
5. **La Puissance de l'Orc posée autrement** : `EffectResolver.createStatus('might', …)` doit rendre le statut que `turn_phase_manager.dart:224-233` écrit en ligne — id `might`, nom `Puissance`, type `buff`, durée 99, source `enemy:orc` — et deux Puissances fusionner en une entrée (`status_effect.dart:105-106`). → **Task 2**, `enemy_effect_resolver_test.dart` : `apply_status : la Puissance au nom de la donnee, 99 tours` et `apply_status : deux Puissances fusionnent en une entree`.

## Décisions du plan

Classe T, tranchées par les filtres de §5 du fichier d'orchestration ; aucune n'est visible du joueur.

- **D1 — La grille du filet** (*filtre 8* ; la spec nomme les axes et les variantes, pas leur produit). Douze tests de base, un par ennemi et par combat (normal : niveau 1, acte 1 ; élite : niveau 6, acte 7 ; boss : niveau 8, acte 10), chacun joué à critique 0 puis à 100. Neuf tests de variante, chacun sur un seul scénario : l'Orc en élite à critique 0 pour l'Armure du héros, sa Vulnérabilité, la Foudre à 2 et à 3 points, la Faiblesse de l'ennemi, sa Puissance négative et le Paladin de *Ferveur* ; l'Orc normal gelé à 3 points ; l'Orc boss gelé à 6 (`bossThreshold`). L'Orc est le seul cycle qui porte une attaque et une Puissance ; l'élite, un multiplicateur non entier.
- **D2 — Les littéraux du filet sont une trace, mesurée une fois** (*filtre 8*). Chaque scénario rend une `List<String>` — par tour, deux lignes de lecture (français, anglais) puis une ligne d'état —, comparée à `_measured[clé]`, une `const Map<String, List<String>>` du même fichier. On l'obtient en jouant le test sur le code de la branche avant toute retouche de `lib/` hors de `label` : la `reason` de chaque `expect` imprime la trace en littéral Dart, qu'on recopie. Elle sert ensuite de diff à toute divergence ; elle n'est donc pas du code mort.
- **D3 — Les messages de refus** (*filtre 5*). L'indice d'intention compte depuis 0, comme le chemin `intents[0]` de l'éditeur ; le message de spec §4.3, « `orc`, intention 1 : … », désigne donc la deuxième. Textes exacts : Task 2 (effet) et Task 3 (intention, ennemi).
- **D4 — `EnemyIntent.fromJson` refuse toute clé de racine autre que `effects`** (*filtre 5*, A2 et A15 : rien ne se perd en silence), et la borne de A5 s'écrit une fois, `EnemyIntent.maxEffects = 1`, que la vague 4 portera à deux.
- **D5 — `rollIntent` sur une liste vide rend `enemy.copyWith(clearIntent: true)`** (*filtre 1*, A10 : « laisse l'ennemi sans intention »).
- **D6 — Deux fonctions pures pour la légende du tutoriel** (*filtre 5*, A8) : `IntentPips.visuals(IntentKind)`, publique, qui rend l'icône et la couleur d'un genre, et `TutorialEnemyIntentsWidget.attackRanges(List<int> thresholds)`, statique, qui rend les quatre bornes en texte. Les libellés de la légende (« Rapide », « Quick »…) restent ses littéraux bilingues : ils ne sont ni un seuil, ni une icône, ni dans l'ARB.
- **D7 — `IntentKindLabels.label(l10n, value)` et `.title(l10n)`** : `name` est pris par `Enum`.
- **D8 — `CastableEffect` porte `admits(EnemyEffect)` et `label`** : la vérification du chargement et le texte « admis : … » du message, ses deux lecteurs ; `IntentKind.of` lève une `ArgumentError` sur un effet hors de la table, qu'aucun chargement ne laisse passer.
- **D9 — Chaque stratégie `assert` sa cible** : la table l'a vérifiée au chargement (spec §5.2, « Chaque stratégie lit la cible de l'effet ») ; `ApplyStatusStrategy` lit `duration ?? 1`, la valeur par défaut des cartes (A9).
- **D10 — Une carte introuvable n'anime rien et ne joue aucun bruitage** ; les délais restent, et l'action se résout (spec §5.3). Le bruitage `enemyAttack` lit la donnée de la carte, comme aujourd'hui.
- **D11 — `onEnemyActions` est un paramètre requis de `HerosDraftGame`**, comme les autres rappels de la phase ; les deux tests qui construisent le jeu passent `() => const []`.
- **D12 — `EnemyIntent` n'a pas d'égalité** : les tests comparent par `toJson`, ou par identité (`combat_controller_test.dart:840`, où `rollIntent` pose l'objet même de la donnée).
- **D13 — Le tutoriel prend `data.intents.firstOrNull`** (`tutorial_engine.dart:320`) : la liste n'est plus nullable, et `tutorial_fixtures_test.dart:112-117` garde que le Slime en a une.
- **D14 — Les tests de `IntentKind` seul vivent dans `enemy_intent_test.dart`**, à côté de son modèle ; `intent_pips_test.dart` garde les paliers rendus en pastilles (spec §10, « `IntentKind` et les pastilles »).

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 27/11 : les comptes de §2.2 (21 et 29 fichiers ; 26 fichiers importent `enemy_intent.dart`), les 32 constructions dans 13 fichiers, le dernier ADR (123), les 17 fichiers qui jouent une carte : tous justes. Trois précisions, sans écart de décision :

- **Deux lectures du type d'intention de plus** que celles que §10 nomme (`:175-176`, `:192-193`) : `combat_controller_test.dart:90` et `debug_actions_test.dart:358` lisent `currentIntent?.type`. Tous deux dans les fichiers de §2.2 ; réécrits sur `lead` à la Task 3.
- **`intent_pips_test.dart:87-97`** (« of ne rend jamais plus d une pastille en 0.6.1 ») itère sur `IntentType.values` : il ne survit pas à la bascule ; le test de deux effets que §10 demande le remplace (compte inchangé).
- **Sept fichiers de test construisent un `EnemyData` sans intention** hors de ceux que §2.2 nomme (`charge_rules_test`, `combat_debug_logger_test`, `combat_tap_forwarding_test`, `game_data_registry_preload_test`, `heros_draft_game_targeting_test`, `reward_controller_test`, `xp_scaling_test`) : aucun n'appelle `resolveEnemyIntent` ni ne lit `currentIntent` (grep), la prémisse de §2.2 tient. Si l'un rougit sous A10, il reçoit une intention dans sa donnée, et rien d'autre.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `test/unit/enemy_phase_characterization_test.dart` *(neuf)* | 1 | Le filet, figé après la Task 1 |
| `lib/ui/widgets/hud/enemy_intents_panel.dart` | 1, 3 | `label` extrait (1) ; `compactValue`, `explanation`, `label` sur `IntentKind` (3) |
| `lib/models/enemy_intent.dart` | 2, 3 | `EnemyEffectTarget`, `CastableEffect`, `EnemyEffect`, `IntentKind` à côté de l'ancien (2) ; `EnemyIntent` sur ses effets, `IntentType` part (3) |
| `lib/game/services/enemy_effects/enemy_effect_resolver.dart` *(neuf)* | 2 | `EnemyCast`, `EnemyEffectResolver` |
| `lib/game/services/enemy_effects/enemy_effect_strategies.dart` *(neuf)* | 2 | `EnemyEffectStrategy`, les trois stratégies, `enemyEffectStrategies` |
| `CLAUDE.md` | 2 | `lib/game/services/` gagne `enemy_effects/` (spec §12) |
| `test/unit/enemy_intent_test.dart` *(neuf)* | 2, 3 | L'effet et `IntentKind` (2) ; l'intention, l'ennemi, les quatre livrés (3) |
| `test/unit/enemy_effect_resolver_test.dart` *(neuf)* | 2 | L'interprète |
| `lib/models/data/enemy_data.dart`, `lib/models/enemy_instance.dart` | 3 | Les refus ; `effectiveEffect`, `effectiveIntent` |
| `assets/data/enemies/{slime,gobelin,squelette,orc}/enemy.json` | 3 | La migration (§4.4) |
| `lib/game/controllers/combat/turn_phase_manager.dart` | 3, 4 | `resolveEnemyIntent` sur l'interprète (3) ; `enemyActions` (4) |
| `lib/game/controllers/combat_controller.dart` | 3, 4 | `rollIntent` sans tirage (3) ; la délégation `enemyActions` (4) |
| `lib/models/data/model_extensions.dart`, `lib/ui/widgets/hud/intent_pips.dart`, `lib/ui/widgets/hud/enemy_sheet_view.dart` | 3 | Les lecteurs sur `IntentKind` |
| `lib/tutorial/tutorial_engine.dart`, `lib/tutorial/widgets/tutorial_enemy_intents_widget.dart` | 3 | Le tutoriel et sa légende |
| `lib/services/content_editor/entity_descriptor.dart` | 3 | L'onglet Ennemi |
| `lib/game/heros_draft_game.dart`, `lib/game/components/entities/enemy_card.dart` | 3, 4 | L'élan provisoire sur `IntentKind` (3) ; `_playEnemyPhase`, l'indice, les getters partent (4) |
| `test/unit/intent_fixtures.dart` *(neuf)* | 3 | `attackIntent`, `guardIntent`, `mightIntent` |
| Tests retouchés à la Task 3 | 3 | `combat_controller_test`, `effect_resolver_test`, `intent_pips_test`, `enemy_intents_panel_texts_test`, `enemy_sheet_view_test`, `charge_symmetry_test`, `debug_actions_test`, `might_orientation_test`, `passive_triggers_test`, `passives_berserker_test`, `passives_mage_test`, `tranche_3_cards_test`, `content_editor/entity_descriptor_test`, `content_editor/entity_validator_test`, `content_editor/field_kind_test` (sous `test/unit/`) ; `test/encounter_system_test.dart` ; `test/tutorial/tutorial_fixtures_test.dart` ; `test/unit/tier_frames_test.dart` ; `test/unit/audio/audio_source_models_test.dart` ; `test/widget/content_editor_screen_test.dart`, `test/widget/debug_drawer_test.dart` (constructions seulement) |
| `lib/models/enemy_action.dart` *(neuf)* | 4 | `EnemyActionCue`, `EnemyAction` |
| `lib/ui/screens/game_screen.dart` | 4 | Le rappel `onEnemyActions` |
| `test/unit/enemy_phase_sequence_test.dart` *(neuf)* ; `test/unit/enemy_phase_helper.dart` ; `test/unit/flame_image_prefix_test.dart`, `test/unit/heros_draft_game_targeting_test.dart` | 4 | La séquence ; `runEnemyPhase` ; `onEnemyActions` |

---

### Task 1: Le filet

**Files :**
- Create : `test/unit/enemy_phase_characterization_test.dart`
- Modify : `lib/ui/widgets/hud/enemy_intents_panel.dart:257-259` (et une fonction statique dans `EnemyIntentsPanel`, après `explanation`, `:33-49`)

**Interfaces :**
- Produces : `static String EnemyIntentsPanel.label(AppLocalizations l10n, EnemyIntent? intent)` — `l10n.waitingIntents` sans intention, sinon le libellé d'aujourd'hui (`intent.type.getLabel(l10n, intent.value)`). `_IntentPipRowState.build` (`:257-259`) l'appelle : aucun changement de rendu. Sa signature survit à la Task 3, qui n'en change que le corps.
- Le filet ne lit que des API dont la signature survit à la bascule : `loadGameDataRegistry(rootBundle)`, `CombatController.scaledEnemy`, `rollIntent`, `resolveEnemyIntent`, `endEnemyTurn`, `updateState`, `RunController.startNewRun` / `updateHeroStats`, `ChargeRules.pose` / `points`, `EffectResolver.createStatus`, `IntentPips.of`, `EnemyIntentsPanel.label` / `explanation`, `EnemySheetView.of`. **Il ne nomme ni `IntentType`, ni `EnemyIntent(`, ni `.type` ou `.value` d'une intention, et ne lit pas `EnemyData.intents`, dont le type change** (`List<EnemyIntent>?` aujourd'hui, `enemy_data.dart:15` ; non nulle après la Task 3).

**Trous confiés à cette tâche :** le filet d'abord et figé (spec, « Pour le Review Focus », 1er point) ; le critique forcé par la chance de l'ennemi, 0 ou 100, sans graine (2e) ; l'arrondi de l'échelle couvert en élite et en boss (3e) ; le héros mort au boss (Review Focus 1) ; les variantes du tour 1 — la Foudre chargée à 3 points, le Paladin de *Ferveur* et ses statuts relevés à chaque tour, une Puissance négative, le Gel d'un boss à 6 points.

- [ ] **Step 1 : extraire `label`.** Écrire `EnemyIntentsPanel.label` et remplacer `:257-259` par son appel. `flutter test test/unit/enemy_intents_panel_texts_test.dart` → vert.

- [ ] **Step 2 : écrire le filet** (`TestWidgetsFlutterBinding.ensureInitialized()`, registre chargé une fois en `setUpAll`). Un scénario :
  1. `ProviderContainer(overrides: [chargeCatalogProvider.overrideWithValue(registry.charges)])`, `addTearDown(dispose)` ;
  2. `run.startNewRun(héros)` — un `HeroData(id: 'filet', classCard: '', maxHp: 5000, maxMana: 3)`, sauf la variante Paladin : `registry.heroes` `paladin` et `registry.passives` `fervor` — puis `run.updateHeroStats((s) => s.copyWith(maxPv: 5000, currentPv: 5000))` ;
  3. l'ennemi : `CombatController.scaledEnemy(registry.enemies` de l'id`, enemyLevel:, act:, isBoss:, isElite:)`, sa `critChance` posée à 0 ou 100 par `copyWith`, sa variante appliquée, puis `combat.rollIntent(...)`, et `combat.updateState(CombatState(enemies: [ennemi], turnPhase: TurnPhase.enemy))` ;
  4. `2 ×` la longueur du cycle, lue dans une table littérale du filet, `const {'slime': 1, 'gobelin': 1, 'squelette': 2, 'orc': 3}`, jamais sur `EnemyData.intents` (son type change à la Task 3 : un `!` ou un `?.` écrit aujourd'hui y deviendrait un avertissement d'analyse, et le corriger retoucherait le filet) ; à chacun : la variante d'Armure remet l'Armure du héros à 5 ; deux lignes de lecture sur l'ennemi courant, en `fr` puis en `en` ; `combat.resolveEnemyIntent(id)` ; `expect(run.currentState.isDead, isFalse, reason: clé)` ; une ligne d'état ; `combat.endEnemyTurn()`.

  **Ligne de lecture**, avant la résolution — `skippedState` calculé comme le panneau (`enemy_intents_panel.dart:71-74`), `skipped = intent != null && skippedState != null` :
  `t<n> <fr|en> | <pastille>;<pastille>… | <label> | <explanation> | <intentName> | <intentSentence>`, une pastille s'écrivant `<icon.codePoint en hex>/<color.toARGB32() en hex>/<value>/<struck>/<waiting>`, sur `IntentPips.of(effectiveIntent, skipped:, l10n:)`, `EnemyIntentsPanel.label`, `EnemyIntentsPanel.explanation(l10n, intent:, enemyName: data.getName(locale), skippedState:)` et les deux champs de `EnemySheetView.of(enemy, charges:, l10n:, locale:)`.

  **Ligne d'état**, après la résolution :
  `t<n> | heros <currentPv>/<armure> statuts <id>:<value>:<duration>,… charges <id>:<points>,… coups <bonus>,… | ennemi <currentPv> arm <armure> M <effectiveMight> might <value>:<duration>:<sourceId>,… gel <skipsAction>` — statuts dans l'ordre de la liste, charges triées par id (`ChargeRules.points`), coups = `heroStats.chargeHits`, `might` = les entrées `might` de l'ennemi.

  **Les scénarios** (D1) et leurs clés :
  - base, 12 tests, `'<id> <normal|elite|boss> : deux cycles, critique 0 puis 100'`, clés `'<id> <combat> crit0'` et `'<id> <combat> crit100'`, pour `slime`, `gobelin`, `squelette`, `orc` ;
  - variantes, 9 tests, sur l'Orc élite à critique 0 sauf mention : `orc elite armure 5` (Armure remise à 5 à chaque tour) ; `orc elite vulnerable 2` (`createStatus('vulnerable', 2, 99)` par `run.addStatus`) ; `orc elite foudre 2` et `orc elite foudre 3` (`ChargeRules.pose(heroStats, shock, n, ChargeBearer.hero)`) ; `orc elite faiblesse 1` (`createStatus('weakness', 1, 99)` sur l'ennemi) ; `orc elite puissance -3` (`createStatus('might', -3, 99)`, sans source, sur l'ennemi) ; `orc elite paladin ferveur` (Armure remise à 5 à chaque tour) ; `orc normal gele` (`ChargeRules.pose(stats, freeze, 3, ChargeBearer.enemy)`) ; `orc boss gele 6` (`ChargeRules.pose(stats, freeze, 6, ChargeBearer.boss)`).

  Chaque test : `expect(trace, _measured[clé], reason: <la trace en littéral Dart>)` (D2).

- [ ] **Step 3 : mesurer.** `flutter test test/unit/enemy_phase_characterization_test.dart` avec `_measured` vide → 21 échecs ; un test de base porte deux traces (critique 0 puis 100) et son premier `expect` rouge l'arrête : **33 traces, en deux passes** — la première imprime 21 traces (les 12 à critique 0 et les 9 variantes), la seconde, ces 21 recopiées, rend `+9 -12` et imprime les 12 traces à critique 100. Recopier chaque trace dans `_measured`, telle quelle. Troisième passe → `+21: All tests passed!`. Relire trois traces à la main contre le code de `725421fb` : le Slime normal à critique 0 perd 4 PV au héros par tour (« Attaque Rapide : 4 ») ; l'Orc normal pose `2:99:enemy:orc` au deuxième tour, puis `4:99:enemy:orc` au cinquième ; l'Orc normal gelé ne fait rien au premier tour — ses pastilles y sont barrées, le héros reste à 5000 PV, et sa ligne d'état porte `gel false`, le gel dépensé.
- [ ] **Step 4 : vérifier.** `git diff --stat -- lib` ne nomme que `lib/ui/widgets/hud/enemy_intents_panel.dart` ; `dart analyze` → `No issues found!` ; `flutter test` → **2072** (2051 + 21).
- [ ] **Step 5 : commit.** `test(bestiaire): le filet de la phase ennemie, mesure avant la bascule`. **À partir d'ici, aucune tâche ne retouche ce fichier** : un écart est un écart de jeu, il se corrige dans `lib/`.

### Task 2: Les pièces neuves

**Files :**
- Modify : `lib/models/enemy_intent.dart` (ajouts ; `IntentType` et l'ancien `EnemyIntent` restent) ; `CLAUDE.md:29`
- Create : `lib/game/services/enemy_effects/enemy_effect_resolver.dart`, `lib/game/services/enemy_effects/enemy_effect_strategies.dart` ; `test/unit/enemy_intent_test.dart`, `test/unit/enemy_effect_resolver_test.dart`

**Interfaces :**
- Produces — `lib/models/enemy_intent.dart` (importe `package:meta/meta.dart` et `data/card_data.dart`) :
  - `enum EnemyEffectTarget { hero, self }`.
  - `@immutable class CastableEffect { final String type; final EnemyEffectTarget target; final Set<String>? statusIds; const CastableEffect(this.type, this.target, {this.statusIds}); bool admits(EnemyEffect effect); String get label; }` — `admits` : même type, même cible, et, si `statusIds` n'est pas nul, `effect.effect.statusId` parmi eux ; `label` : `` `damage` → `hero` ``, `` `apply_status` (`might`) → `self` `` (D8).
  - `@immutable class EnemyEffect { final CardEffect effect; final EnemyEffectTarget target; const EnemyEffect(this.effect, this.target); factory EnemyEffect.fromJson(Map<String, dynamic> json); Map<String, dynamic> toJson(); EnemyEffect withValue(int value); static const List<CastableEffect> castable; }` — `castable` vaut exactement les trois lignes de spec §4.2 : `CastableEffect('damage', EnemyEffectTarget.hero)`, `CastableEffect('armor', EnemyEffectTarget.self)`, `CastableEffect('apply_status', EnemyEffectTarget.self, statusIds: {'might'})`. `toJson` : `{...effect.toJson(), 'target': target.name}`. `withValue` : `EnemyEffect(effect.copyWithValue(value), target)`.
  - `EnemyEffect.fromJson` lève une `FormatException`, dans cet ordre (D3) : une clé hors de `type`, `value`, `statusId`, `duration`, `target` → « clé `<clé>` refusée sur un effet d'ennemi — admises : `type`, `value`, `statusId`, `duration`, `target` » (A6 : `hits`, `mightRatio`, `scaleWith` y tombent) ; `target` absente → « `target` est exigée sur un effet d'ennemi : `hero` ou `self` » ; inconnue → « cible `<valeur>` inconnue : `hero` ou `self` » ; puis `CardEffect.fromJson(json)` ; puis aucune ligne de `castable` qui l'admette → « `<type>`[ (`<statusId>`)] vers `<cible>` n'est pas un effet d'ennemi — admis : » suivi des `label` de `castable`, joints par « , ».
  - `enum IntentKind { quickAttack, attack, heavyAttack, devastatingAttack, defend, buff; static const List<int> attackThresholds = [6, 12, 20]; static IntentKind ofDamage(int damage); static IntentKind of(EnemyEffect effect); }` — `ofDamage` : le palier d'indice « nombre de seuils ≤ `damage` » parmi les quatre premiers ; `of` : `damage` → `ofDamage(value)`, `armor` → `defend`, `apply_status` `might` → `buff`, tout autre → `ArgumentError` (D8).
- Produces — `enemy_effect_resolver.dart` : `class EnemyCast { final String casterId; final CombatController combat; final RunController run; final ChargeCatalog charges; const EnemyCast(this.casterId, {required this.combat, required this.run, required this.charges}); EnemyInstance? get caster; }` — `caster` relit `combat.currentState.enemies` à chaque appel, `null` si l'id n'y est plus. `abstract final class EnemyEffectResolver { static void resolve(EnemyCast cast, List<EnemyEffect> effects); }` — dans l'ordre, jusqu'au dernier ; avant chaque effet, rien de plus si `cast.caster` est nul ; la stratégie de `effect.effect.type` dans `enemyEffectStrategies`, `StateError` nommant le type sinon. Il ne lit aucune intention : il reçoit des effets déjà effectifs.
- Produces — `enemy_effect_strategies.dart` : `abstract class EnemyEffectStrategy { const EnemyEffectStrategy(); void resolve(EnemyCast cast, EnemyEffect effect); }` ; `const Map<String, EnemyEffectStrategy> enemyEffectStrategies = {'damage': StrikeHeroStrategy(), 'armor': GainArmorStrategy(), 'apply_status': ApplyStatusStrategy()};`. Chacune refait à l'opération près une branche de `turn_phase_manager.dart:198-238`, sur `cast.caster!` relu à son appel, et `assert` sa cible (D9) :
  - `StrikeHeroStrategy` (`hero`) : `DamagePipeline.calculate(initialDamage: effect.effect.value, attackerStats: caster.stats, defenderStats: cast.run.currentState.heroStats, charges: cast.charges)`, puis `cast.run.updateHeroStats((s) => ChargeRules.noteHit(s, cast.charges))`, puis `cast.run.takeDamage(dmg, isCrit: isCrit)` — l'ordre de `:201-209` ;
  - `GainArmorStrategy` (`self`) : `cast.combat.updateEnemy(caster.copyWith(stats: StatGains.apply(caster.stats, StatGain(GainResource.armor, effect.effect.value, GainSource.enemyIntent), const [])))` ;
  - `ApplyStatusStrategy` (`self`) : `EffectResolver.createStatus(statusId!, value, duration ?? 1, sourceId: StatusSource.enemy(caster.data.id))!`, posé par `caster.stats.addStatus`, écrit par `cast.combat.updateEnemy`.
- Rien de `lib/` n'appelle encore ces pièces que leurs tests.

**Trous confiés à cette tâche :** `createStatus` pour la Puissance, nom français compris (Review Focus 5) ; une clé `targte` et les clés `hits`, `mightRatio`, `scaleWith` (Review Focus 4, part effet) ; le critique forcé à 100 dans l'interprète ; la Foudre chargée et le coup noté, sur le modèle de `charge_symmetry_test.dart:219-229` ; « chaque ligne de `castable` a sa stratégie, et chaque stratégie sa ligne » ; un effet résolu jusqu'au dernier même si le premier tue le héros (spec §7, « Une supposition commune ») ; aucune addition en ligne dans les stratégies (`stat_gain_single_passage_test.dart`, qui parcourt tout `lib/`, reste vert).

- [ ] **Step 1 : écrire les tests rouges.**
  - `test/unit/enemy_intent_test.dart`, groupes `EnemyEffect` et `IntentKind` (12) :
    1. `un effet admis se lit : damage vers le heros` — `{"type":"damage","value":8,"target":"hero"}` → `effect.type == 'damage'`, `effect.value == 8`, `target == EnemyEffectTarget.hero`, et `toJson()` égal à l'entrée ;
    2. `la Puissance sur soi garde son statut et sa duree` — `{"type":"apply_status","statusId":"might","value":2,"duration":99,"target":"self"}` → `statusId == 'might'`, `duration == 99`, aller-retour égal ;
    3. `une cible absente est refusee` — `throwsA(isA<FormatException>())`, message contenant `` `target` est exigée `` ;
    4. `une cible inconnue est refusee` — `"target":"ally"` → message contenant `` cible `ally` inconnue `` ;
    5. `une cle mal ecrite est refusee, nommee` — `"targte":"hero"` → message contenant `` clé `targte` `` ;
    6. `hits, mightRatio et scaleWith sont refuses` — chacun sur un `damage` vers `hero`, chacun refusé, son nom dans le message ;
    7. `draw et gain_mana sont refuses, le message dit la table` — `draw` vers `hero` → le message contient `` `draw` vers `hero` n'est pas un effet d'ennemi `` et `` admis : `damage` → `hero`, `armor` → `self`, `apply_status` (`might`) → `self` `` ; `gain_mana` vers `self` refusé ;
    8. `hors de la table : soin, statut vers le heros, autre statut, charge, coup sur soi, Armure vers le heros` — `heal` → `self`, `apply_status` `might` → `hero`, `apply_status` `poison` → `self`, `apply_status` `freeze` → `self`, `damage` → `self`, `armor` → `hero` : six refus ;
    9. `withValue garde la cible, le statut et la duree` — la Puissance du 2, `withValue(5)` → valeur 5, `statusId`, `duration` et `target` inchangés ;
    10. `les seuils sont 6, 12 et 20` — `IntentKind.attackThresholds == [6, 12, 20]` ;
    11. `ofDamage : 6, 12 et 20 ouvrent le palier suivant` — 5, 6, 11, 12, 19, 20 → `quickAttack`, `attack`, `attack`, `heavyAttack`, `heavyAttack`, `devastatingAttack` ;
    12. `of : un coup a son palier, l Armure defend, la Puissance buff` — `damage` 15 → `heavyAttack`, `armor` → `defend`, `apply_status` `might` → `buff` ; `apply_status` `poison` → `throwsArgumentError`.
  - `test/unit/enemy_effect_resolver_test.dart` (12) — un `ProviderContainer(overrides: [shippedChargeOverride()])`, `run.startNewRun(HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3))`, un ennemi `EnemyData(id: 'orc', maxHp: 50, baseDamage: 8, spritePath: '')` posé par `combat.updateState(CombatState(enemies: [...]))`, critique 0 sauf mention ; `EnemyCast(id, combat:, run:, charges: shippedChargeCatalog())` :
    1. `damage : la Vulnerabilite du heros, 10 font 15` (Vulnérable 2, +50 %) ;
    2. `damage : la Foudre chargee du heros, +6 et le coup note` — `shock` à 3 points sur le héros → PV 100 − 16, `chargeHits == [ChargeHit(6)]` ;
    3. `damage : la Faiblesse du lanceur, 10 font 8` (Faiblesse 1, −25 %, `round(7,5)` = 8) ;
    4. `damage : le critique force a 100, 10 font 15` ;
    5. `armor : l Armure du lanceur par StatGains, le heros intact` — `armor` 6 → `self` : Armure 0 → 6, PV du héros 100 ;
    6. `apply_status : la Puissance au nom de la donnee, 99 tours` — une entrée `might`, nom `'Puissance'`, `StatusType.buff`, valeur 2, durée 99, `sourceId == 'enemy:orc'` ;
    7. `apply_status : deux Puissances fusionnent en une entree` — deux résolutions → une entrée, valeur 4 ;
    8. `apply_status sans duree : un tour, comme une carte` — sans `duration` → durée 1 (A9) ;
    9. `deux effets se resolvent jusqu au dernier, meme si le premier tue le heros` — héros à 5 PV, `[damage 10 → hero, armor 6 → self]` → héros mort, Armure du lanceur 6 ;
    10. `le lanceur est relu a chaque effet` — `[armor 6 → self, armor 4 → self]` → Armure 10 ;
    11. `un lanceur absent ne resout rien` — `EnemyCast('fantome', …)` → PV du héros et état du combat inchangés ;
    12. `chaque ligne de castable a sa strategie, et chaque strategie sa ligne` — `{for (final c in EnemyEffect.castable) c.type}` égal à `enemyEffectStrategies.keys.toSet()`.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/enemy_intent_test.dart test/unit/enemy_effect_resolver_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter** le modèle, l'interprète, les stratégies et leur registre, aux signatures ci-dessus. `IntentType` et l'ancien `EnemyIntent` ne bougent pas.
- [ ] **Step 4 : `CLAUDE.md:29`** devient : `` - `lib/game/services/` (incl. `effects/` and `enemy_effects/`, the enemy-side interpreter of intent effects) — game-level services. `` (spec §12).
- [ ] **Step 5 : vérifier.** Les deux fichiers → `+24` ; `flutter test test/unit/stat_gain_single_passage_test.dart test/unit/enemy_phase_characterization_test.dart` → vert ; `dart analyze` → `No issues found!` ; `flutter test` → **2096** (2072 + 24) ; `git status --short -- lib` ne nomme que `lib/models/enemy_intent.dart` (modifié) et le dossier neuf `lib/game/services/enemy_effects/` (non suivi : `git diff --stat` ne le montrerait pas).
- [ ] **Step 6 : commit.** `feat(bestiaire): les effets d ennemi, IntentKind et l interprete cote ennemi`.

### Task 3: La bascule — *tâche à risque*

La donnée, le chemin de la phase ennemie et ses lecteurs changent ensemble, sous le filet de la Task 1, qui passe sans être retouché. Le chemin des cartes du héros — runes, reliques, passifs, Puissance, critique, charges, vol de vie — ne change pas d'un point : aucun fichier hors de la liste fermée des Contraintes globales n'est ouvert, et dans `combat_controller.dart`, `turn_phase_manager.dart` et `heros_draft_game.dart` seules les plages nommées ci-dessous bougent.

**Symboles des Tasks 1 et 2 dont elle dépend** — noms exacts, à ne pas renommer :
- Task 1 : `EnemyIntentsPanel.label(AppLocalizations l10n, EnemyIntent? intent)` ; `test/unit/enemy_phase_characterization_test.dart`, à ne pas modifier.
- Task 2 : `EnemyEffectTarget { hero, self }` ; `EnemyEffect(CardEffect effect, EnemyEffectTarget target)`, `.effect`, `.target`, `EnemyEffect.fromJson`, `.toJson()`, `.withValue(int)`, `EnemyEffect.castable` ; `CastableEffect.type`, `.target`, `.statusIds` ; `IntentKind { quickAttack, attack, heavyAttack, devastatingAttack, defend, buff }`, `IntentKind.attackThresholds`, `IntentKind.ofDamage(int)`, `IntentKind.of(EnemyEffect)` ; `EnemyCast(String casterId, {required CombatController combat, required RunController run, required ChargeCatalog charges})` ; `EnemyEffectResolver.resolve(EnemyCast cast, List<EnemyEffect> effects)`.

**Files :**
- Modify (`lib/`) : `models/enemy_intent.dart` ; `models/data/enemy_data.dart` ; `models/enemy_instance.dart:33-51`, `:106` ; `game/controllers/combat/turn_phase_manager.dart:1-16`, `:180-239` ; `game/controllers/combat_controller.dart:1-21`, `:458-486` ; `models/data/model_extensions.dart:89-108` ; `ui/widgets/hud/intent_pips.dart:29-81` ; `ui/widgets/hud/enemy_intents_panel.dart:26-49` et `label` ; `ui/widgets/hud/enemy_sheet_view.dart:1-9`, `:63-106` ; `tutorial/widgets/tutorial_enemy_intents_widget.dart:1-128`, `:178` ; `tutorial/tutorial_engine.dart:320` ; `services/content_editor/entity_descriptor.dart:126`, `:673`, `:681-693` ; `game/heros_draft_game.dart:766-774` ; `game/components/entities/enemy_card.dart:453-460`
- Modify (`assets/`) : les quatre `assets/data/enemies/*/enemy.json`
- Create : `test/unit/intent_fixtures.dart`
- Modify (`test/`) : `test/unit/enemy_intent_test.dart` (groupe ajouté) et les fichiers du Step 9

**Trous confiés à cette tâche :** l'arrondi de l'échelle recopié, `round()` de Dart compris (spec, Review Focus, 3e point) ; les constructions d'intention — 32 dans 13 fichiers de `test/` par l'aide de test, en `lib/` celles du tutoriel et de l'échelle, aucun constructeur de commodité dans `lib/` (5e) ; `build/unit_test_assets` (8e) ; le formulaire à deux niveaux de liste de l'éditeur, gardé par le validateur, relu au test manuel M9 (9e) ; `shipped_entities_round_trip_test.dart`, qui relit les quatre `enemy.json` migrés par le gabarit et reste vert avec les `statusId` et `duration` de l'Orc, absents du gabarit (tour 2) ; `compactValue(EnemyEffect)` lu par `.lead` dans `enemy_intents_panel_texts_test.dart:47-54` (tour 2) ; les assertions d'effet de `combat_controller_test.dart:150-201`, seul garde de la Défense, mot pour mot (tour 1) ; la légende du tutoriel (Review Focus 3) ; l'ancien format, deux effets, le message (Review Focus 4, part intention) ; `dart analyze` — l'import `dart:math` de `combat_controller.dart`, les `!` et `?.` sur `intents` (tour 1).

**Ordre des pas :** Steps 1 à 2 (les tests rouges), puis 3 à 9, puis 10 à 12.

- [ ] **Step 1 : l'aide de test**, `test/unit/intent_fixtures.dart` :

```dart
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

/// Les intentions d'un effet que les tests construisent (spec P-05 vague 3,
/// §10) : une attaque vers le héros, de l'Armure sur soi, la Puissance sur soi
/// pour tout le combat — les trois lignes de `EnemyEffect.castable`.
EnemyIntent attackIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value),
        EnemyEffectTarget.hero,
      ),
    ]);

EnemyIntent guardIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'armor', value: value),
        EnemyEffectTarget.self,
      ),
    ]);

EnemyIntent mightIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(
          type: 'apply_status',
          value: value,
          statusId: 'might',
          duration: 99,
        ),
        EnemyEffectTarget.self,
      ),
    ]);
```

- [ ] **Step 2 : les tests neufs, rouges.**

  `test/unit/enemy_intent_test.dart`, à la suite des groupes de la Task 2 (importe `package:flutter/services.dart`, `game_data_service.dart`, `enemy_data.dart` ; `TestWidgetsFlutterBinding.ensureInitialized()` en tête de `main`) :

```dart
  group('EnemyIntent et EnemyData', () {
    Map<String, dynamic> damage(int value) =>
        {'type': 'damage', 'value': value, 'target': 'hero'};
    Map<String, dynamic> enemy(List<Object?>? intents) => {
          'id': 'orc',
          'maxHp': 50,
          'baseDamage': 8,
          'spritePath': 'orc.png',
          'intents': ?intents,
        };
    Matcher refusal(String text) => throwsA(isA<FormatException>()
        .having((e) => e.message, 'message', contains(text)));

    test('une intention se lit et s ecrit : aller-retour toJson', () {
      final json = {
        'effects': [damage(8)],
      };
      expect(EnemyIntent.fromJson(json).toJson(), json);
      expect(EnemyIntent.fromJson(json).lead.effect.value, 8);
    });

    test('effects absente ou vide est refusee', () {
      expect(() => EnemyIntent.fromJson({}), refusal('`effects` est exigée'));
      expect(() => EnemyIntent.fromJson({'effects': []}),
          refusal('`effects` est exigée'));
    });

    test('deux effets sont refuses en 0.6.3', () {
      expect(EnemyIntent.maxEffects, 1);
      expect(
        () => EnemyIntent.fromJson({
          'effects': [damage(8), damage(4)],
        }),
        refusal('2 effets'),
      );
    });

    test('l ancien format est refuse et nomme', () {
      expect(() => EnemyIntent.fromJson({'type': 'attack', 'value': 5}),
          refusal("format d'avant `0.6.3` : écrire `effects`"));
      expect(() => EnemyIntent.fromJson({'value': 5}),
          refusal("format d'avant `0.6.3`"));
    });

    test('une autre cle a la racine est refusee', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [damage(8)],
          'name': 'Morsure',
        }),
        refusal('clé `name` refusée sur une intention'),
      );
    });

    test('un ennemi sans intention est refuse', () {
      expect(() => EnemyData.fromJson(enemy(null)), refusal('`orc`'));
      expect(() => EnemyData.fromJson(enemy([])),
          refusal('`intents` est exigée'));
    });

    test('le message nomme l ennemi, l intention et l effet', () {
      expect(
        () => EnemyData.fromJson(enemy([
          {
            'effects': [damage(8)],
          },
          {
            'effects': [
              {'type': 'draw', 'value': 1, 'target': 'hero'},
            ],
          },
        ])),
        refusal("`orc`, intention 1 : `draw` vers `hero` n'est pas un effet "
            "d'ennemi — admis : `damage` → `hero`, `armor` → `self`, "
            '`apply_status` (`might`) → `self`'),
      );
    });

    test('les quatre ennemis livres : leurs intentions telles que la spec 4.4',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      List<Object?> cycleOf(String id) => [
            for (final intent
                in registry.enemies.firstWhere((e) => e.id == id).intents)
              intent.toJson(),
          ];

      expect(cycleOf('slime'), [
        {
          'effects': [damage(4)],
        },
      ]);
      expect(cycleOf('gobelin'), [
        {
          'effects': [damage(5)],
        },
      ]);
      expect(cycleOf('squelette'), [
        {
          'effects': [damage(8)],
        },
        {
          'effects': [damage(10)],
        },
      ]);
      expect(cycleOf('orc'), [
        {
          'effects': [damage(8)],
        },
        {
          'effects': [
            {
              'type': 'apply_status',
              'value': 2,
              'statusId': 'might',
              'duration': 99,
              'target': 'self',
            },
          ],
        },
        {
          'effects': [damage(12)],
        },
      ]);
    });

    test('la Puissance de l Orc dure 99 tours (A9)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final orc = registry.enemies.firstWhere((e) => e.id == 'orc');
      final might = orc.intents[1].lead.effect;
      expect(might.statusId, 'might');
      expect(might.duration, 99);
    });
  });
```

  `test/unit/effect_resolver_test.dart`, dans le groupe de `:119-281`, après `:256` :

```dart
    test('une Armure et une Puissance gardent leur valeur ecrite sous un '
        'multiplicateur de 2,25', () {
      final elite = EnemyInstance(
        stats: EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 18),
        data: const EnemyData(
          id: 'orc',
          maxHp: 50,
          baseDamage: 8,
          spritePath: '',
        ),
      );
      expect(
        elite.copyWith(currentIntent: guardIntent(6)).effectiveIntent
            ?.lead.effect.value,
        6,
      );
      final might =
          elite.copyWith(currentIntent: mightIntent(2)).effectiveIntent?.lead;
      expect(might?.effect.value, 2);
      expect(might?.effect.duration, 99);
      expect(might?.target, EnemyEffectTarget.self);
    });
```

  `test/unit/intent_pips_test.dart` : le test de `:87-97` est **remplacé** par le premier ci-dessous ; le second s'ajoute (importe `card_data.dart` et `tutorial_enemy_intents_widget.dart`) :

```dart
  test('une intention de deux effets rend deux pastilles dans l ordre de ses '
      'effets', () {
    final pips = IntentPips.of(
      EnemyIntent([
        EnemyEffect(
          const CardEffect(type: 'armor', value: 6),
          EnemyEffectTarget.self,
        ),
        EnemyEffect(
          const CardEffect(type: 'damage', value: 8),
          EnemyEffectTarget.hero,
        ),
      ]),
      skipped: false,
      l10n: fr,
    );
    expect([for (final pip in pips) pip.icon], [Icons.shield, Icons.flash_on]);
    expect([for (final pip in pips) pip.value], ['+6', '8']);
  });

  test('la legende du tutoriel lit ses bornes et ses couleurs', () {
    expect(
      TutorialEnemyIntentsWidget.attackRanges(IntentKind.attackThresholds),
      ['< 6', '6–11', '12–19', '≥ 20'],
    );
    expect(
      [
        for (final lower in [0, ...IntentKind.attackThresholds])
          IntentPips.visuals(IntentKind.ofDamage(lower)),
      ],
      [
        (Icons.bolt, const Color(0xFFF39C12)),
        (Icons.flash_on, const Color(0xFFFF7675)),
        (Icons.whatshot, const Color(0xFFE74C3C)),
        (Icons.gavel, const Color(0xFFC0392B)),
      ],
    );
  });
```

  `test/unit/combat_controller_test.dart`, après le test de `:205-231` :

```dart
    test('rollIntent sans intention laisse l ennemi sans intention (A10)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      final idle = EnemyInstance(
        data: const EnemyData(
          id: 'idle',
          maxHp: 10,
          baseDamage: 3,
          spritePath: '',
        ),
        stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 3),
        currentIntent: attackIntent(3),
        intentStep: 0,
      );

      final rolled = combat.rollIntent(idle);

      expect(rolled.currentIntent, isNull);
      expect(rolled.intentStep, 0);
    });
```

  `test/unit/content_editor/entity_validator_test.dart`, après le test de `:872-882` :

```dart
    test('un effet draw est refuse par la liste fermee des types', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final faults = validatorWith().validate(EntityDraft(
        descriptor: enemy,
        id: 'troll',
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": [{"effects": '
            '[{"type": "draw", "value": 1, "target": "hero"}]}]}',
      ));
      expect(faults.single.field, 'intents[0].effects[0].type');
    });

    test('une Puissance posee sur le heros est refusee par le modele', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final faults = validatorWith().validate(EntityDraft(
        descriptor: enemy,
        id: 'troll',
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": [{"effects": '
            '[{"type": "apply_status", "statusId": "might", "value": 2, '
            '"target": "hero"}]}]}',
      ));
      expect(faults.single.message, contains('le modèle refuse ce document'));
      expect(faults.single.message,
          contains('`apply_status` (`might`) vers `hero`'));
    });
```

  `flutter test test/unit/enemy_intent_test.dart` → échec de compilation (`EnemyIntent.maxEffects`, `lead`).

- [ ] **Step 3 : le modèle.** Dans `lib/models/enemy_intent.dart`, supprimer `enum IntentType { attack, defend, buff }` (`:1`) et l'ancien `class EnemyIntent` (`:3-23`), et écrire à leur place, à côté des pièces de la Task 2 :

```dart
/// Une intention : ses effets, dans l'ordre où ils se résolvent (spec P-05
/// vague 3, §4.2). Le cycle d'un ennemi est sa liste `intents` (A2).
@immutable
class EnemyIntent {
  /// Le nombre d'effets qu'une intention porte au plus en `0.6.3` (A5) ; la
  /// vague 4 le porte à deux, avec la phrase d'une intention à deux effets.
  static const int maxEffects = 1;

  final List<EnemyEffect> effects;

  const EnemyIntent(this.effects);

  /// Refuse l'ancien format — `type` ou `value` à la racine (A15) —, toute
  /// autre clé que `effects`, et `effects` absente, vide ou de plus de
  /// [maxEffects] effets (A5).
  factory EnemyIntent.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('type') || json.containsKey('value')) {
      throw const FormatException(
        "format d'avant `0.6.3` : écrire `effects`",
      );
    }
    for (final key in json.keys) {
      if (key != 'effects') {
        throw FormatException(
          'clé `$key` refusée sur une intention — admise : `effects`',
        );
      }
    }
    final raw = json['effects'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`effects` est exigée, et non vide');
    }
    if (raw.length > maxEffects) {
      throw FormatException(
        '${raw.length} effets : une intention en porte $maxEffects en `0.6.3`',
      );
    }
    return EnemyIntent([
      for (final effect in raw)
        EnemyEffect.fromJson(effect as Map<String, dynamic>),
    ]);
  }

  Map<String, dynamic> toJson() => {
        'effects': [for (final effect in effects) effect.toJson()],
      };

  /// L'effet qui nomme l'intention et dit sa phrase : le premier (§6.2).
  EnemyEffect get lead => effects.first;
}
```

  `lib/models/data/enemy_data.dart`, en entier :

```dart
import '../../services/audio/audio_source.dart';
import '../enemy_intent.dart';

class EnemyData implements AudioSource {
  final String id;
  final String nameEn;
  final String nameFr;
  final int maxHp;
  final int baseDamage;
  final String spritePath;
  final int tier;
  final int xp;
  final int critChance;
  final int gold;

  /// Le cycle des intentions, dans l'ordre (A2). Le chargement en exige une
  /// au moins (A10) ; `const []` ne sert qu'aux registres des tests, et un
  /// ennemi sans intention ne fait rien.
  final List<EnemyIntent> intents;
  @override
  final String? sfx; // Identifiant de son propre a l'ennemi (voir audio.json)

  @override
  String? get animation => null;

  const EnemyData({
    required this.id,
    this.nameEn = '',
    this.nameFr = '',
    required this.maxHp,
    required this.baseDamage,
    required this.spritePath,
    this.tier = 1,
    this.xp = 20,
    this.critChance = 0,
    this.gold = 10,
    this.intents = const [],
    this.sfx,
  });

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Refuse un ennemi sans intention (A10) ; une faute d'intention remonte
  /// nommée par l'ennemi et l'indice de l'intention, compté depuis 0 comme le
  /// chemin `intents[0]` de l'éditeur.
  factory EnemyData.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final rawIntents = json['intents'];
    if (rawIntents is! List || rawIntents.isEmpty) {
      throw FormatException(
        '`$id` : `intents` est exigée, et non vide — un ennemi sans '
        'intention ne fait rien',
      );
    }
    final intents = <EnemyIntent>[];
    for (var i = 0; i < rawIntents.length; i++) {
      try {
        intents.add(
          EnemyIntent.fromJson(rawIntents[i] as Map<String, dynamic>),
        );
      } on FormatException catch (e) {
        throw FormatException('`$id`, intention $i : ${e.message}');
      }
    }

    final nEn = json['name_en'] as String? ?? json['name'] as String? ?? '';
    final nFr = json['name_fr'] as String? ?? json['name'] as String? ?? '';

    return EnemyData(
      id: id,
      nameEn: nEn,
      nameFr: nFr,
      maxHp: json['maxHp'] as int,
      baseDamage: json['baseDamage'] as int,
      spritePath: json['spritePath'] as String,
      tier: json['tier'] as int? ?? 1,
      xp: json['xp'] as int? ?? 20,
      critChance: json['critChance'] as int? ?? 0,
      gold: json['gold'] as int? ?? 10,
      intents: intents,
      sfx: json['sfx'] as String?,
    );
  }
}
```

  `lib/models/enemy_instance.dart` : `effectiveIntent` (`:33-51`) devient les deux membres ci-dessous — la formule de `:36-44`, recopiée sans changement, arrondi de Dart compris (spec §5.1) — et `:106` devient `'intents': data.intents.map((i) => i.toJson()).toList(),`.

```dart
  /// La valeur jouée et affichée de [effect] (spec P-05 vague 3, §5.1) : sur
  /// un `damage`, l'échelle d'apparition et la Puissance de combat ; tout
  /// autre effet tel qu'écrit (A7). La riposte s'en servira hors des
  /// intentions.
  EnemyEffect effectiveEffect(EnemyEffect effect) {
    if (effect.effect.type != 'damage') return effect;
    final double spawnMultiplier = data.baseDamage > 0
        ? stats.might / data.baseDamage
        : 1.0;
    final int scaledValue = (effect.effect.value * spawnMultiplier).round();
    final int inBattleBonus = stats.effectiveMight - stats.might;
    final int finalValue = (stats.effectiveMight > (scaledValue + inBattleBonus))
        ? stats.effectiveMight
        : (scaledValue + inBattleBonus);
    return effect.withValue(finalValue);
  }

  /// L'intention courante, chaque effet à sa valeur effective.
  EnemyIntent? get effectiveIntent {
    final intent = currentIntent;
    if (intent == null) return null;
    return EnemyIntent([
      for (final effect in intent.effects) effectiveEffect(effect),
    ]);
  }
```

- [ ] **Step 4 : les quatre ennemis** (spec §4.4). Dans chaque `assets/data/enemies/<id>/enemy.json`, seule la valeur de `intents` change, à l'indentation du fichier (deux espaces), un effet par intention, chaque effet sur une ligne :
  - `slime` : `[{ "effects": [{ "type": "damage", "value": 4, "target": "hero" }] }]` ;
  - `gobelin` : `[{ "effects": [{ "type": "damage", "value": 5, "target": "hero" }] }]` ;
  - `squelette` : `damage` 8 puis `damage` 10, vers `hero` ;
  - `orc` : le JSON de spec §4.1, tel quel.

  `id`, `maxHp`, `baseDamage`, `tier`, `xp`, `critChance`, `gold`, `spritePath` ne bougent pas.

- [ ] **Step 5 : le contrôleur.**

  `lib/game/controllers/combat/turn_phase_manager.dart` — les imports (`:1-16`) deviennent :

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/combat_state.dart';
import '../../../models/enemy_instance.dart';
import '../run_controller.dart';
import '../combat_controller.dart';
import '../deck_controller.dart';
import 'status_effect_processor.dart';
import '../../systems/charge_rules.dart';
import '../../services/enemy_effects/enemy_effect_resolver.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/game_data_service.dart';
import '../../../services/audio/game_moment.dart';
```

  et `resolveEnemyIntent` (`:180-239`) devient — même nom, même signature, même ordre (spec §5.2) :

```dart
  /// Applique l'intention d'un ennemi par l'interprète côté ennemi (spec P-05
  /// vague 3, A1) ; un ennemi gelé ne résout rien et dépense son gel, qu'il
  /// ait une intention ou non (spec P-53, A13).
  void resolveEnemyIntent(String enemyId) {
    final index =
        controller.currentState.enemies.indexWhere((e) => e.id == enemyId);
    if (index == -1) return;
    final enemy = controller.currentState.enemies[index];

    if (enemy.skipsAction) {
      controller.updateEnemy(
        enemy.copyWith(stats: ChargeRules.consumeSkip(enemy.stats)),
      );
      return;
    }

    final intent = enemy.effectiveIntent;
    if (intent == null) return;

    EnemyEffectResolver.resolve(
      EnemyCast(
        enemy.id,
        combat: controller,
        run: ref.read(runProvider.notifier),
        charges: ref.read(chargeCatalogProvider),
      ),
      intent.effects,
    );
  }
```

  `lib/game/controllers/combat_controller.dart` : supprimer `import 'dart:math';` (`:1`, `Random` n'était lu qu'en `:468`) et `import '../../../models/enemy_intent.dart';` (`:7`, plus aucun nom du fichier n'y est lu) ; `rollIntent` (`:458-486`) devient :

```dart
  /// L'intention suivante d'un ennemi : celle du pas de son cycle, puis le pas
  /// suivant modulo la longueur (spec P-05 vague 3, §5.4). Sans intention, il
  /// n'en a pas, et ne fait rien (A10).
  EnemyInstance rollIntent(EnemyInstance enemy) {
    final intents = enemy.data.intents;
    if (intents.isEmpty) return enemy.copyWith(clearIntent: true);
    return enemy.copyWith(
      currentIntent: intents[enemy.intentStep],
      intentStep: (enemy.intentStep + 1) % intents.length,
    );
  }
```

  Rien d'autre ne bouge dans ces deux fichiers : `combat_controller.dart:22-457` et `turn_phase_manager.dart:17-179` sont intacts.

- [ ] **Step 6 : les lecteurs.**

  `lib/models/data/model_extensions.dart:89-108` — `IntentTypeExtension` devient :

```dart
extension IntentKindLabels on IntentKind {
  /// Le libellé avec sa valeur : « Attaque Lourde : 15 », « Défense : +6 »,
  /// « Buff Puissance : +2 » (spec P-05 vague 3, §6.2).
  String label(AppLocalizations l10n, int value) => switch (this) {
        IntentKind.quickAttack => l10n.intentQuickAttack(value),
        IntentKind.attack => l10n.intentAttack(value),
        IntentKind.heavyAttack => l10n.intentHeavyAttack(value),
        IntentKind.devastatingAttack => l10n.intentDevastatingAttack(value),
        IntentKind.defend => l10n.intentDefend(value),
        IntentKind.buff => l10n.intentBuff(value),
      };

  /// Le nom sans valeur, celui de la fiche.
  String title(AppLocalizations l10n) => switch (this) {
        IntentKind.quickAttack => l10n.intentNameQuickAttack,
        IntentKind.attack => l10n.intentNameAttack,
        IntentKind.heavyAttack => l10n.intentNameHeavyAttack,
        IntentKind.devastatingAttack => l10n.intentNameDevastatingAttack,
        IntentKind.defend => l10n.intentNameDefend,
        IntentKind.buff => l10n.intentNameBuff,
      };
}
```

  `lib/ui/widgets/hud/intent_pips.dart:29-81` — `IntentPips` devient :

```dart
/// Les pastilles d'une intention, que le panneau et la fiche dessinent sans
/// rien savoir de plus.
abstract final class IntentPips {
  /// Une pastille par effet, dans l'ordre des effets (B6) ; sans intention,
  /// la pastille d'attente. Le « +1 » n'est pas construit (B56).
  static List<IntentPip> of(
    EnemyIntent? intent, {
    required bool skipped,
    required AppLocalizations l10n,
  }) {
    if (intent == null) {
      return [
        IntentPip(
          icon: Icons.hourglass_empty,
          color: Colors.white30,
          value: l10n.waitingIntents,
          struck: false,
          waiting: true,
        ),
      ];
    }
    return [for (final effect in intent.effects) _pip(effect, skipped)];
  }

  static IntentPip _pip(EnemyEffect effect, bool skipped) {
    final (icon, color) = visuals(IntentKind.of(effect));
    return IntentPip(
      icon: icon,
      color: skipped ? Colors.white38 : color,
      value: EnemyIntentsPanel.compactValue(effect),
      struck: skipped,
      waiting: false,
    );
  }

  /// L'icône et la couleur d'un genre d'intention ; les quatre paliers
  /// d'attaque suivent `IntentKind.attackThresholds`. La légende du tutoriel
  /// les lit ici.
  static (IconData, Color) visuals(IntentKind kind) => switch (kind) {
        IntentKind.quickAttack => (Icons.bolt, const Color(0xFFF39C12)),
        IntentKind.attack => (Icons.flash_on, const Color(0xFFFF7675)),
        IntentKind.heavyAttack => (Icons.whatshot, const Color(0xFFE74C3C)),
        IntentKind.devastatingAttack => (Icons.gavel, const Color(0xFFC0392B)),
        IntentKind.defend => (Icons.shield, const Color(0xFF448AFF)),
        IntentKind.buff => (Icons.trending_up, const Color(0xFFE040FB)),
      };
}
```

  `lib/ui/widgets/hud/enemy_intents_panel.dart` — `compactValue` (`:26-31`), `explanation` (`:33-49`) et le corps de `label` (Task 1) deviennent :

```dart
  /// La valeur affichée dans la pastille d'un effet : les dégâts nus d'un
  /// `damage`, un gain signé pour tout autre effet.
  static String compactValue(EnemyEffect effect) =>
      effect.effect.type == 'damage'
          ? '${effect.effect.value}'
          : '+${effect.effect.value}';

  /// La phrase de l'infobulle d'une intention, sous son libellé complet,
  /// choisie sur le genre de son premier effet (B10). [skippedState] est le
  /// nom de l'état rompu d'un ennemi qui ne fera rien ce tour : sa phrase
  /// remplace l'explication de l'intention.
  static String explanation(
    AppLocalizations l10n, {
    required EnemyIntent? intent,
    required String enemyName,
    String? skippedState,
  }) {
    if (intent == null) return l10n.intentWaitingExplanation(enemyName);
    if (skippedState != null) return l10n.intentSkipped(skippedState);
    final value = intent.lead.effect.value;
    return switch (IntentKind.of(intent.lead)) {
      IntentKind.quickAttack ||
      IntentKind.attack ||
      IntentKind.heavyAttack ||
      IntentKind.devastatingAttack =>
        l10n.intentAttackExplanation(enemyName, value),
      IntentKind.defend => l10n.intentDefendExplanation(enemyName, value),
      IntentKind.buff => l10n.intentBuffExplanation(enemyName, value),
    };
  }

  /// Le libellé de l'infobulle : celui du premier effet, avec sa valeur.
  static String label(AppLocalizations l10n, EnemyIntent? intent) =>
      intent == null
          ? l10n.waitingIntents
          : IntentKind.of(intent.lead).label(l10n, intent.lead.effect.value);
```

  `lib/ui/widgets/hud/enemy_sheet_view.dart` — un import de plus, `import '../../../models/data/model_extensions.dart';` ; dans `of`, `intentName` et `intentSentence` (`:74-85`) deviennent les lignes ci-dessous, et `_intentName` (`:95-106`) laisse place à `_sentence` :

```dart
      intentName: intent == null ? '' : IntentKind.of(intent.lead).title(l10n),
      intentSentence: switch (intent) {
        null => l10n.sheetIntentWaiting,
        _ when skippingCharge != null => l10n.intentSkipped(
            charges[skippingCharge]?.brokenName(locale) ?? ''),
        EnemyIntent(:final lead) => _sentence(lead, l10n),
      },
```

```dart
  /// La phrase de la fiche, sur le genre du premier effet (B13).
  static String _sentence(EnemyEffect lead, AppLocalizations l10n) {
    final value = lead.effect.value;
    return switch (IntentKind.of(lead)) {
      IntentKind.quickAttack ||
      IntentKind.attack ||
      IntentKind.heavyAttack ||
      IntentKind.devastatingAttack =>
        l10n.sheetIntentAttack(value),
      IntentKind.defend => l10n.sheetIntentDefend(value),
      IntentKind.buff => l10n.sheetIntentBuff(value),
    };
  }
```

- [ ] **Step 7 : le tutoriel.**

  `lib/tutorial/tutorial_engine.dart:320` devient `currentIntent: data.intents.firstOrNull,` (D13).

  `lib/tutorial/widgets/tutorial_enemy_intents_widget.dart` — deux imports de plus, `import '../../models/data/card_data.dart';` et `import '../../ui/widgets/hud/intent_pips.dart';` ; `_IntentTierLegend` (`:9-27`), `_tiers` (`:41-70`), `_sample` et son commentaire (`:72-89`) et `_legendRow` (`:91-128`) deviennent ce qui suit, et `:178` devient `for (final (i, tier) in _tiers.indexed) _legendRow(isFrench, tier, i),`.

```dart
/// Le libellé bilingue d'un palier d'attaque, dans l'ordre des paliers. Son
/// icône, sa couleur et ses bornes se lisent sur `IntentKind` et `IntentPips`,
/// jamais recopiées ici (spec P-05 vague 3, A8).
class _IntentTierLegend {
  final String labelFr;
  final String labelEn;

  const _IntentTierLegend(this.labelFr, this.labelEn);
}
```

```dart
  static const List<_IntentTierLegend> _tiers = [
    _IntentTierLegend('Rapide', 'Quick'),
    _IntentTierLegend('Attaque', 'Attack'),
    _IntentTierLegend('Lourde', 'Heavy'),
    _IntentTierLegend('Dévastatrice', 'Devastating'),
  ];

  /// Les bornes de chaque palier d'attaque, en texte, lues sur [thresholds] :
  /// la première sous le premier seuil, la dernière à partir du dernier.
  static List<String> attackRanges(List<int> thresholds) => [
        '< ${thresholds.first}',
        for (var i = 1; i < thresholds.length; i++)
          '${thresholds[i - 1]}–${thresholds[i] - 1}',
        '≥ ${thresholds.last}',
      ];

  /// Ennemi d'entraînement dont l'intention d'attaque affichée vaut [value].
  ///
  /// `might: data.baseDamage` annule le multiplicateur de mise à l'échelle
  /// d'`EnemyInstance.effectiveIntent` (`stats.might / data.baseDamage`) :
  /// la valeur rendue par le panneau est bien [value].
  EnemyInstance _sample(int value) {
    final data = engine.fixtures.trainingEnemy;
    return EnemyInstance(
      data: data,
      stats: EntityStats(
        maxPv: data.maxHp,
        currentPv: data.maxHp,
        armure: 0,
        might: data.baseDamage,
      ),
      currentIntent: EnemyIntent([
        EnemyEffect(
          CardEffect(type: 'damage', value: value),
          EnemyEffectTarget.hero,
        ),
      ]),
    );
  }

  /// La ligne du palier d'indice [index] : son icône et sa couleur sont celles
  /// d'une attaque à sa borne basse.
  Widget _legendRow(bool isFrench, _IntentTierLegend tier, int index) {
    final label = isFrench ? tier.labelFr : tier.labelEn;
    final lower = [0, ...IntentKind.attackThresholds][index];
    final (icon, color) = IntentPips.visuals(IntentKind.ofDamage(lower));
    final range = attackRanges(IntentKind.attackThresholds)[index];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            range,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
```

- [ ] **Step 8 : l'éditeur et le rendu provisoire.**

  `lib/services/content_editor/entity_descriptor.dart`, le commentaire de `enumKeys` (`:126`) cite en exemple la clé qui part : `` (`intents[].type`) `` y devient `` (`intents[].effects[].type`) ``. Dans l'onglet Ennemi, `requiredKeys` (`:673`) devient `const {'maxHp', 'baseDamage', 'intents'}` ; `enumKeys` et le gabarit (`:681-693`) deviennent :

```dart
    // Ce qu'un ennemi porte : la table du modele, lue une fois (A14).
    enumKeys: {
      'intents[].effects[].type': [
        ...{for (final row in EnemyEffect.castable) row.type},
      ],
      'intents[].effects[].target': _names(EnemyEffectTarget.values),
      'intents[].effects[].statusId': [
        ...{for (final row in EnemyEffect.castable) ...?row.statusIds},
      ],
    },
    template: '''
{
  "maxHp": 30,
  "baseDamage": 5,
  "tier": 1,
  "xp": 35,
  "critChance": 0,
  "gold": 10,
  "intents": [
    { "effects": [ { "type": "damage", "value": 5, "target": "hero" } ] }
  ]
}''',
```

  `lib/game/heros_draft_game.dart:766-774` — l'élan provisoire, que la Task 4 remplace par l'indice (l'import `:27` reste : `IntentKind` y vit) :

```dart
      final intent = enemy.effectiveIntent;
      if (intent == null) continue;

      final kind = IntentKind.of(intent.lead);
      if (kind == IntentKind.defend || kind == IntentKind.buff) {
        enemy.buffAnimation(kind);
      } else {
        audio.onMoment(GameMoment.enemyAttack, source: enemy.data);
        enemy.dashAnimation();
      }
```

  `lib/game/components/entities/enemy_card.dart:453-460` :

```dart
  void buffAnimation(IntentKind kind) {
    final effectIcon = EffectIcon(
      iconType: kind == IntentKind.defend ? 'defend' : 'buff',
      position: position + Vector2(0, -anchorLocalRect.height * scale.y / 2),
    );
    effectIcon.priority = 200;
    game.add(effectIcon);
  }
```

- [ ] **Step 9 : les tests existants.** **Seules les lignes qui construisent une intention ou un ennemi changent**, plus les lectures du type et de la valeur d'une intention, réécrites sur `lead` ; un import de `enemy_intent.dart` devenu inutile part, `import 'intent_fixtures.dart';` (ou `'../unit/intent_fixtures.dart'`, `'unit/intent_fixtures.dart'`) s'ajoute où l'aide sert. La règle des 32 constructions : `EnemyIntent(type: IntentType.attack, value: v)` → `attackIntent(v)`, `.defend` → `guardIntent(v)`, `.buff` → `mightIntent(v)`.

| Fichier | Ce qui change |
|:---|:---|
| `test/unit/combat_controller_test.dart` | `:41-42`, `:54`, `:164`, `:214` et les deux autres constructions → l'aide ; `:90` → `expect(goblinInstance.currentIntent?.lead.effect.type, 'damage');` ; `:175-176` → `.lead.effect.type` vaut `'damage'`, `.lead.effect.value` vaut 5 ; `:192-193` → `'armor'`, 6 ; `:840` → `goblinData.intents[1]`. **`:183-186`, `:194`, `:200` restent mot pour mot.** Le test neuf du Step 2 |
| `test/unit/effect_resolver_test.dart` | Les neuf constructions → `attackIntent(v)` ; chaque `effectiveIntent?.value` → `effectiveIntent?.lead.effect.value`, **mêmes attendus** (8, 10, 15, 14, 10, 18, 20, 25, 29, et 10 sous le Gel, `:279`) ; le test neuf du Step 2 |
| `test/unit/intent_pips_test.dart` | `attack(v)` (`:12-13`) → `attackIntent(v)` ; `:49` → `guardIntent(3)` ; `:54` → `mightIntent(2)` ; `:87-97` remplacé, et le test de la légende ajouté (Step 2) |
| `test/unit/enemy_intents_panel_texts_test.dart` | L'aide locale `intent(IntentType, int)` (`:15-16`) part ; `compactValue(...)` (`:49-54`) → `compactValue(attackIntent(12).lead)`, `guardIntent(10).lead`, `mightIntent(2).lead` ; les `intent:` de `explanation` → l'aide. **Chaînes attendues inchangées** |
| `test/unit/enemy_sheet_view_test.dart` | `attack(v)` (`:74-75`, sa seule construction) → `attackIntent(v)` ; chaînes inchangées |
| `test/unit/debug_actions_test.dart` | La construction → l'aide ; `:358` → `expect(spawned.currentIntent?.lead.effect.type, 'damage');` |
| `test/unit/charge_symmetry_test.dart` (3), `might_orientation_test.dart`, `passive_triggers_test.dart`, `passives_berserker_test.dart`, `passives_mage_test.dart`, `tranche_3_cards_test.dart` (1 chacun) ; `test/widget/debug_drawer_test.dart:92` | Les constructions → l'aide ; rien d'autre |
| `test/unit/content_editor/entity_descriptor_test.dart:486-493` | Le test devient `les types, cibles et statuts d un effet d intention sont des enumerations imbriquees` : `enumKeys['intents[].effects[].type'] == ['damage', 'armor', 'apply_status']`, `['intents[].effects[].target'] == ['hero', 'self']`, `['intents[].effects[].statusId'] == ['might']`, et `enumKeys.containsKey('intents[].type')` faux |
| `test/unit/content_editor/entity_validator_test.dart:878-881` | `"intents": [{"effects": [{"type": "fly", "value": 5, "target": "hero"}]}]` → `faults.single.field == 'intents[0].effects[0].type'` ; les deux tests neufs du Step 2 |
| `test/unit/content_editor/field_kind_test.dart:53` | `kindOf(enemy, const ['intents', 0, 'effects', 0, 'type'], 'damage')` → `FieldKind.enumChoice` |
| `test/widget/content_editor_screen_test.dart:714-716` | `'intents': [{'effects': [{'type': 'damage', 'value': 5, 'target': 'hero'}]}]` — aucun test neuf |
| `test/encounter_system_test.dart:17-45` | Les trois `const EnemyData` deviennent `final` et reçoivent `intents: [attackIntent(4)]`, `[attackIntent(5)]`, `[attackIntent(8)]` ; `:391` attend toujours `isNotNull` |
| `test/unit/tier_frames_test.dart:29-30` | Le rat reçoit `"intents":[{"effects":[{"type":"damage","value":1,"target":"hero"}]}]` ; il attend toujours `rat` et `tier 2` |
| `test/unit/audio/audio_source_models_test.dart:47-54` | L'ennemi reçoit `'intents': [{'effects': [{'type': 'damage', 'value': 5, 'target': 'hero'}]}]` ; il attend toujours son `sfx` |
| `test/tutorial/tutorial_fixtures_test.dart:114-115` | Une seule ligne : `expect(slime.intents, isNotEmpty);` |

- [ ] **Step 10 : purger et jouer le filet.** Supprimer `build/unit_test_assets` (PowerShell : `Remove-Item -Recurse -Force build/unit_test_assets`), le format des `enemy.json` ayant changé. Puis `flutter test test/unit/enemy_phase_characterization_test.dart` → `+21: All tests passed!`, **sans que le fichier ait été touché** (`git status --short test/unit/enemy_phase_characterization_test.dart` → rien). Une trace qui diverge est un écart de jeu : il se corrige dans `lib/`.
- [ ] **Step 11 : vérifier.**
  - `flutter test test/unit/enemy_intent_test.dart test/unit/effect_resolver_test.dart test/unit/intent_pips_test.dart test/unit/combat_controller_test.dart test/unit/content_editor test/unit/real_bundle_load_test.dart test/unit/stat_gain_single_passage_test.dart test/unit/tier_frames_test.dart test/unit/audio test/encounter_system_test.dart test/tutorial` → vert ; `shipped_entities_round_trip_test.dart` (dans `test/unit/content_editor`) relit les quatre `enemy.json` migrés et reste vert ;
  - `git grep -n -e IntentType -e "EnemyIntent(type" -- lib test` → rien ;
  - `git grep -n -E "intents(\?\.|!)" -- lib test` → rien ;
  - `git diff --name-only -- lib` ne nomme que des fichiers de la liste fermée ; `git diff -U0 -- lib/game/controllers/combat_controller.dart lib/game/controllers/combat/turn_phase_manager.dart lib/game/heros_draft_game.dart | grep '^@@'` : aucun bloc hors de `combat_controller.dart:1-21`, `:458-486`, `turn_phase_manager.dart:1-16`, `:180-239`, `heros_draft_game.dart:766-774` ;
  - `git diff --stat -- assets` → les quatre `enemy.json` seulement ; `dart run tool/sync_assets.dart --check` → code 0 ;
  - `dart analyze` → `No issues found!` ; `flutter test` → **2110** (2096 + 14 : 9 dans `enemy_intent_test`, 1 dans `effect_resolver_test`, 1 dans `intent_pips_test` — le test de `:87-97` remplacé —, 1 dans `combat_controller_test`, 2 dans `entity_validator_test`).
- [ ] **Step 12 : commit.** `feat(bestiaire): les intentions en listes d effets, la bascule`.

### Task 4: La séquence du tour ennemi

**Files :**
- Create : `lib/models/enemy_action.dart` ; `test/unit/enemy_phase_sequence_test.dart`
- Modify : `lib/game/controllers/combat/turn_phase_manager.dart` (un import, `enemyActions` après `resolveEnemyIntent`) ; `lib/game/controllers/combat_controller.dart` (un import dans `:1-21`, la délégation après celle de `resolveEnemyIntent`, `:358-361`) ; `lib/game/heros_draft_game.dart:27`, `:143-152`, `:195-218`, `:731`, `:734-786` ; `lib/game/components/entities/enemy_card.dart:8`, `:41-43`, `buffAnimation` ; `lib/ui/screens/game_screen.dart` (après `onResolveEnemyIntent`, `:375-379`) ; `test/unit/enemy_phase_helper.dart` ; `test/unit/flame_image_prefix_test.dart:27` ; `test/unit/heros_draft_game_targeting_test.dart:92`

**Interfaces :**
- Consumes : `EnemyIntent.effects`, `EnemyInstance.currentIntent`, `skipsAction` ; `resolveEnemyIntent` (Task 3).
- Produces — `lib/models/enemy_action.dart` (importe `enemy_instance.dart`) :
  - `enum EnemyActionCue { strike, guard, empower, frozen; static EnemyActionCue? of(EnemyInstance enemy); }` — `frozen` si `enemy.skipsAction`, avec ou sans intention ; sinon `null` sans `currentIntent` ; sinon `strike` si l'un de ses effets est un `damage`, `guard` si l'un est un `armor`, `empower` sinon (A12). Elle lit l'intention courante : ses types ne dépendent pas de l'échelle.
  - `class EnemyAction { final String enemyId; final EnemyActionCue cue; const EnemyAction(this.enemyId, this.cue); }`.
- Produces — `Iterable<EnemyAction> TurnPhaseManager.enemyActions() sync*`, délégué par `Iterable<EnemyAction> CombatController.enemyActions() => _turnPhaseManager.enemyActions();`. Le corps d'un `sync*` ne s'exécute qu'au premier `moveNext` : il y copie les ids de `controller.currentState.enemies` (l'ordre du plateau au premier pas, après les statuts) ; puis, pour chaque id : rien de plus si `_isCombatOver` ; l'id absent de l'état courant est sauté ; `EnemyActionCue.of` sur l'instance courante, `null` sauté ; sinon `yield EnemyAction(id, cue)`. Aucun curseur n'entre dans `CombatState` (A11).
- Produces — `HerosDraftGame` : `final Iterable<EnemyAction> Function() onEnemyActions;`, documenté avec les rappels de `:143-152`, requis au constructeur (D11) ; `_enemyRipostePhase` devient `_playEnemyPhase` (A16), appelé en `:731`. Son ouverture ne bouge pas (`:735-750` : bannière, chaîne du Feu, statuts, délais) ; la boucle de `:752-781` devient : `for (final action in onEnemyActions())`, la carte d'id `action.enemyId` dans `enemyCards` (`firstOrNull`) ; `frozen` → `frozenTurnAnimation()`, délai `combatDelayFrozenShakeMs` ; `strike` → `audio.onMoment(GameMoment.enemyAttack, source: carte.data)` et `dashAnimation()`, délai `combatDelayEnemyDashMs` ; `guard`, `empower` → `buffAnimation(action.cue)`, délai `combatDelayEnemyDashMs` ; puis `onResolveEnemyIntent(action.enemyId)` et le délai `combatDelayAfterIntentResolveMs`. Une carte introuvable n'anime rien et ne fait aucun bruit, les délais restent (D10). L'arrêt sur un héros mort n'est plus lu ici : `enemyActions` l'applique. La fin (`:783-785`) ne bouge pas.
- Produces — `EnemyCard.buffAnimation(EnemyActionCue cue)` : l'icône `'defend'` pour `guard`, `'buff'` sinon. `currentIntent`, `effectiveIntent` et `skipsAction` (`:41-43`) partent, sans lecteur ; l'import `:8` devient `enemy_action.dart`, et celui de `heros_draft_game.dart:27` aussi.
- Produces — `GameScreen` : `onEnemyActions: () => ref.read(combatProvider.notifier).enemyActions(),`, à côté de `onResolveEnemyIntent`. Rien d'autre ne bouge dans `game_screen.dart`.
- Produces — `test/unit/enemy_phase_helper.dart` : `void runEnemyPhase(CombatController combat)` — `runEnemyPhaseStart(combat)`, puis `combat.resolveEnemyIntent(action.enemyId)` pour chaque action de `combat.enemyActions()`, chacune résolue avant de demander la suivante.

**Trous confiés à cette tâche :** le générateur relit l'état entre deux pas, le rendu attend entre l'animation et la résolution (spec, Review Focus, 6e point) — et un `GameScreen` reconstruit ne relance pas la séquence : `_game` naît une fois, dans `initState` (`game_screen.dart:283-313`), et `onEnemyActions` n'est appelé que par `_playEnemyPhase` ; sans test d'écran, la revue et le test manuel M6 le gardent ; `flame_image_prefix_test.dart:27` et `heros_draft_game_targeting_test.dart:92` reçoivent `onEnemyActions` (7e) ; `enemy_phase_helper.dart` gagne `runEnemyPhase`, à compter dans la preuve 3 (tour 2) ; le renfort tiré par les statuts (Review Focus 2, tour 2) ; le test de la séquence du tour 1 — l'ordre sur plusieurs ennemis, le héros tué par le premier, un combat fini pendant les statuts.

- [ ] **Step 1 : écrire les tests rouges**, `test/unit/enemy_phase_sequence_test.dart` (11) — un `ProviderContainer(overrides: [shippedChargeOverride()])`, un héros à 100 PV, des ennemis `EnemyData(id: 'foe', maxHp: 20, baseDamage: 5, spritePath: '', intents: [attackIntent(5)])` aux ids `A`, `B`, `C` posés par `updateState`, critique 0, la phase ouverte par `runEnemyPhaseStart` :
  1. `l ordre est celui du plateau au premier pas` — A, B, C à `attackIntent(5)` : les ids des actions, résolues une à une, valent `['A', 'B', 'C']`, et le héros perd 15 ;
  2. `chaque genre a son indice` — `attackIntent`, `guardIntent`, `mightIntent` → `strike`, `guard`, `empower` ;
  3. `l indice lit tous les effets de l intention` — `EnemyActionCue.of` : `[armor → self, damage → hero]` → `strike` ; `[might → self, armor → self]` → `guard` ; sans intention → `null` ;
  4. `un ennemi gele rend frozen, et sa resolution depense le gel` — `freeze` posé à 3 : l'action vaut `frozen` ; résolue, `skipsAction` devient faux et le héros n'a rien perdu ;
  5. `un ennemi sans intention ne rend rien` — `currentIntent` nul, non gelé : aucune action ;
  6. `le heros tue par le premier, plus rien` — héros à 5 PV, A et B à `attackIntent(5)` : une seule action, celle de A ;
  7. `un ennemi entre apres le premier pas n agit pas` — après la résolution de A, `updateState` ajoute D à `attackIntent(5)` : les actions valent A, B, C ;
  8. `un renfort tire par les statuts agit dans la meme phase` — A à 1 PV et 5 de Poison, R en réserve (`pendingEnemies`) : `runEnemyPhaseStart` tue A et tire R, qui reçoit son intention par `rollIntent` ; les actions valent `['B', 'R']` (Review Focus 2) ;
  9. `un combat fini pendant les statuts ne rend aucune action` — le seul ennemi meurt de son Poison, réserve vide : `enemyActions()` est vide ;
  10. `un ennemi parti avant son tour ne joue pas` — après la résolution de A, B passe à 0 PV et `cleanDeadEnemies` le retire : les actions valent A, C ;
  11. `runEnemyPhase joue la phase entiere` — A et B à `attackIntent(5)`, `runEnemyPhase(combat)` → le héros perd 10.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/enemy_phase_sequence_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter** `enemy_action.dart`, `enemyActions` et sa délégation, `runEnemyPhase`, puis le rendu — `onEnemyActions`, `_playEnemyPhase`, `buffAnimation(EnemyActionCue)`, les getters d'`EnemyCard` retirés, le câblage de `GameScreen` — et les deux tests qui construisent le jeu (`onEnemyActions: () => const []`).
- [ ] **Step 4 : vérifier.** `flutter test test/unit/enemy_phase_sequence_test.dart test/unit/enemy_phase_characterization_test.dart test/unit/flame_image_prefix_test.dart test/unit/heros_draft_game_targeting_test.dart` → vert, le filet toujours intact (`git status --short test/unit/enemy_phase_characterization_test.dart` → rien) ; `git grep -n -e _enemyRipostePhase -e "enemy.skipsAction" -e "enemy.effectiveIntent" -- lib/game/heros_draft_game.dart` → rien ; `git grep -n -e "get currentIntent" -e "get effectiveIntent" -e "get skipsAction" -- lib/game/components` → rien ; `dart analyze` → `No issues found!` ; `flutter test` → **2121** (2110 + 11).
- [ ] **Step 5 : commit.** `feat(bestiaire): la sequence du tour ennemi au controleur`.

### Task 5: La vérification finale

**Files :** aucun, sauf correction d'un écart trouvé ici, par un commit de correction au nom de la tâche fautive. Le filet ne se corrige jamais.

- [ ] **Step 1 : les commandes.** `dart analyze` → `No issues found!` ; supprimer `build/unit_test_assets`, puis `flutter test` → `+2121: All tests passed!` ; `dart run tool/sync_assets.dart --check` → code 0.
- [ ] **Step 2 : les trois preuves du chemin du héros (spec §10).**
  1. **La liste fermée** : `git diff --name-only 725421fb -- lib` → exactement les 18 fichiers de la liste fermée des Contraintes globales, ni plus ni moins.
  2. **La part du héros des quatre fichiers permis qui la portent**, sur les en-têtes `@@ -<début>,<longueur>` de l'ancien fichier :
     - `git diff -U0 725421fb -- lib/game/controllers/combat_controller.dart | grep '^@@'` → aucun bloc dans `:229-356` ; seuls `:1-21` (imports), `:358-389` (la délégation de `enemyActions`) et `:458-486` (`rollIntent`) ;
     - `git diff -U0 725421fb -- lib/game/controllers/combat/turn_phase_manager.dart | grep '^@@'` → aucun bloc dans `:31-178` ; seuls les imports (`:1-16`), `resolveEnemyIntent` (`:180-239`) et `enemyActions`, après ;
     - `git diff -U0 725421fb -- lib/ui/screens/game_screen.dart | grep '^@@'` → aucun bloc dans `:343-374` ni `:470-491` ;
     - `git diff -U0 725421fb -- lib/game/heros_draft_game.dart | grep '^@@'` → aucun bloc hors de `:27`, `:143-152`, `:195-218`, `:731`, `:734-786`.
  3. **Les tests** : `git diff --stat 725421fb -- test/unit/card_costs_test.dart test/unit/combat_signature_test.dart test/unit/displayed_effect_value_test.dart test/unit/hand_size_bound_test.dart test/unit/multi_hit_test.dart test/unit/rune_resolution_test.dart test/unit/scale_with_test.dart test/unit/stat_gains_characterization_test.dart test/unit/tranche_2_cards_test.dart` → rien. `git diff 725421fb -- test/unit/charge_symmetry_test.dart test/unit/combat_controller_test.dart test/unit/effect_resolver_test.dart test/unit/might_orientation_test.dart test/unit/passive_triggers_test.dart test/unit/passives_berserker_test.dart test/unit/passives_mage_test.dart test/unit/tranche_3_cards_test.dart`, relu ligne à ligne : ne changent que des imports, des constructions d'intention ou d'ennemi, les lectures de type et de valeur réécrites sur `lead`, et les tests d'intention nommés en Task 3 — aucun `expect` sur les PV, l'Armure, le Mana, la Puissance, les statuts ou les charges que pose une carte ou une signature, ni sur la main et les piles. `git diff 725421fb -- test/unit/enemy_phase_helper.dart` → `runEnemyPhase` ajoutée, rien d'autre.
- [ ] **Step 3 : ce que le vérificateur contrôle (spec §12).**
  - `git diff 725421fb -- lib/l10n` → rien ;
  - `git grep -n -e IntentType -e _enemyRipostePhase -- lib test` → rien ;
  - `git grep -n -E '>= ?(6|12|20)\b' -- lib/ui/widgets/hud lib/models/data/model_extensions.dart lib/tutorial` → rien d'une intention ; et `git grep -n -e "'< 6'" -e "6–11" -e "12–19" -e "≥ 20" -- lib` → rien (Review Focus 3) ;
  - `git diff 725421fb -- test | grep -c '^+.*testWidgets(' || true` → `0` ;
  - `git diff --stat 725421fb -- assets/data` → les quatre `enemies/*/enemy.json` seulement (la note de version n'est pas de ce plan) ;
  - `git log --oneline 725421fb..HEAD -- test/unit/enemy_phase_characterization_test.dart` → **une seule** ligne, le commit de la Task 1 (le filet figé) ;
  - `git grep -n -E "(^|[^A-Za-z])EnemyIntent\(\[" -- lib` → seulement `lib/models/enemy_intent.dart`, `lib/models/enemy_instance.dart` (`effectiveIntent`) et `lib/tutorial/widgets/tutorial_enemy_intents_widget.dart` (`_sample`) : aucun constructeur de commodité dans `lib/` ;
  - `git grep -n "enemy_effects/" -- CLAUDE.md` → la ligne de la Task 2 ;
  - `git status --short` → rien que `docs/.obsidian/workspace.json` ; aucun `generated_plugin*` ni `GeneratedPluginRegistrant.swift` modifié.
- [ ] **Step 4 : rendre** le total de tests (2121), la sortie de chaque contrôle des Steps 2 et 3, et les tests manuels M1 à M9 de la spec (§10.2), à reprendre dans le fichier de tests manuels de la vague (`bestiaire-vague-3`).
