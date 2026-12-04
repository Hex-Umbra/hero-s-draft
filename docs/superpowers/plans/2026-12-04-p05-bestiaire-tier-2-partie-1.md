# P-05 vague 5, partie 1 — les mécanismes du tier 2 — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** le moteur du tier 2, sans aucun ennemi neuf — la durée des statuts en deux familles et l'armure d'un ennemi qui retombe ; Faiblesse et Vulnérable posés sur le héros, le Brise-armure ; le coup multiple ; l'invocation (l'effet `summon`, l'empreinte, le prix, la place, `phaseActorIds`, l'ordre de l'arc) ; la meute ; le choix d'intention (`weight`, `when`, le dé) et la règle que la fiche en dit — chaque mécanisme gardé par un test sur un ennemi de test, et **les onze ennemis d'aujourd'hui jouant comme en `0.6.4`, hors la durée des statuts (B167)**.

**Architecture :** `StatusEffect` déclare deux familles ; `EntityStats.tickStatuses` vieillit l'une ou l'autre ; les périodiques vieillissent où ils agissent, les durables à la fermeture de phase de leur porteur (`TurnPhaseManager._closePhase`). La table `EnemyEffect.castable` gagne `break_armor` et `summon` et étend la ligne des statuts posés ; `EnemyData` porte son invocation résolue au registre (`SummonLink`, A15) ; `EnemyInstance` porte `summonerId`, `livingSummons`, `auraMight`, `packRole` ; `CombatState` porte l'échelle du combat et `phaseActorIds`. `EncounterSystem` compte l'empreinte des instances (une seule règle du plateau) ; `CombatController.summon` est le seul écrivain d'un invoqué ; `PackRules` (`lib/game/systems/pack_rules.dart`, neuf) recalcule la meute à chaque écrivain de la liste. Flame réordonne l'arc sur l'état par une fonction pure. Le choix d'intention vit dans `CombatController.rollIntent`, son dé dans `intentRandomProvider`.

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test`.

**Spec :** `docs/superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md`, en entier — décisions §1.1, arbitrages A1 à A35 (§1.2), état mesuré §2.1, contenu §4 à §9, **découpage §10 (partie 1)**, « Pour le Review Focus du plan » ; les décisions **B180 à B183** (cadrage `docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md` §1.17) tranchent ses quatre questions P, comme la spec les applique. **Ne rouvrir aucun de ces arbitrages.**

Branche : `feat/v0.6.5-bestiaire-tier-2`, sans en créer, un commit par tâche. Base de tests : **2337** (mesurée par l'orchestrateur sur `4342262e`). Total attendu à la fin : **2455**. Toute référence `fichier:ligne` est lue le 04/12 sur `4342262e` ; les tâches tardives désignent aussi les endroits par symbole, leurs fichiers ayant bougé avant elles.

**Ordre d'exécution : 1 → 2 → … → 9**, strictement : chaque tâche s'écrit sur le code que la précédente a laissé.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 12 | 10 | 12 | 31 | 3 | 22 | 18 | 10 | 0 |
| `flutter test` | 2349 | 2359 | 2371 | 2402 | 2405 | 2427 | 2445 | 2455 | 2455 |

Aucun test n'est retiré. Des tests sont réécrits sans changer le compte, chacun nommé dans sa tâche avec sa seule cause.

---

## Contraintes globales

Elles valent pour chaque tâche :

- `dart analyze` doit rendre `No issues found!` et `flutter test` être entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- Jamais `dart format` ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (`git add` par chemin, jamais `git add -A`), les restaurer par `git restore` s'ils apparaissent modifiés ; `pubspec.lock` ne s'indexe pas non plus.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit (Tasks 2, 3, 4, 6, 8).
- Après une suppression ou un déplacement sous `assets/` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge (aucun n'est prévu en partie 1).
- Tout texte joueur d'un JSON porte `_fr` et `_en` ; un id est le nom de son fichier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart` (aucun n'est prévu en partie 1).
- Les trois couches de `CLAUDE.md` ne se mélangent pas ; pas de code sans lecteur, pas de code mort.
- Tests : calculs, données, contrôleurs seulement (ADR-113, D77), aucun test de widget.
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/`.
- **(propre à la partie 1)** aucun fichier sous `assets/data/` ne change ; chaque mécanisme se prouve sur un ennemi de test. **Pour chaque tâche qui change un comportement, l'implémenteur montre le rouge avant le code** : le test écrit, lancé, rouge pour la bonne raison (une assertion, ou une compilation qui échoue sur le symbole neuf et lui seul), puis le code.

## Review Focus

Les cinq modes d'échec les plus graves que la spec implique et qu'aucun test du dépôt ne garde encore ; chacun a son test dans la tâche nommée. Les autres points de « Pour le Review Focus du plan » (spec, fin) qui touchent la partie 1 sont confiés un à un à leur tâche, ligne « Trous confiés » ; ceux qui ne touchent que la partie 2 sont listés en fin de plan.

1. **Un invoqué payé ou fêté** : `onEnemyKilled` appelé ou `defeatedEnemies` rempli pour un invoqué — orphelin compris — donne de l'XP, de l'or, la Puissance de *Frénésie* et le soin du *Croc vampirique* à chaque rat que l'alpha rappelle (invariant 5, A25). L'exclusion se lit dans `cleanDeadEnemies` et nulle part ailleurs. → **Task 4** : `invariant 5 : un invoque ne rapporte rien et ne declenche ni Frenesie ni Croc vampirique ; un ennemi libre, si` et `invariant 5 : l orphelin non plus` ; **Task 9** : le grep d'`onEnemyKilled`.
2. **Un pas sauté** : un `endEnemyTurn` qui tire pour tout le plateau fait passer l'invoqué entré pendant la phase au second pas de son cycle sans avoir joué le premier (invariant 4, B173) ; un `phaseActorIds` nul qui ne tirerait pour personne figerait tous les tests qui appellent `endEnemyTurn` sans jouer la phase. → **Task 4** : `invariant 4 : l invoque n agit pas dans sa phase et garde son premier pas`, `phaseActorIds nul : endEnemyTurn tire pour tous`, `phaseActorIds : seuls les acteurs tirent, et le champ s efface`.
3. **Le vieillissement qui bouge autre chose que la durée** : un tic laissé au début du tour du héros pour les durables, ou porté sur les charges, change des dégâts et non des durées ; le filet de la vague 3 doit ne bouger que par B167. → **Task 1** : `Frenesie gagnee en phase ennemie sert au tour du heros`, `Ferveur sert deux tours du heros`, `tickStatuses ne vieillit que la famille demandee, les charges jamais`, et la commande de normalisation du filet (Step 7).
4. **La meute non recalculée** par un écrivain de la liste, ou un rôle nul rendu sans entrée : un rat à 4 après la mort de son alpha, un alpha à 6 avec deux rats, ou une fiche dont la section « Traits » perd sa patte. → **Task 6** : les quatre tests `refresh …` (ouverture, mort, invocation, `spawnEnemy`) et `setTraitChance(null) sur un rat invoque garde pack et relance la meute`, `effectiveEffect a l acte 1 : orphelin 3, alpha seul 6, membre 4, alpha et deux rats 8`, `roleOf par defaut, sans refresh : chef si data.summon, sinon orphelin`.
5. **L'aller-retour de l'instance qui perd un mode** : `EnemyIntent.toJson` n'écrit qu'`effects` (`enemy_intent.dart:73-75`) et `EnemyInstance.toJson` construit `data` à la main (`enemy_instance.dart:108-130`) ; sans les clés neuves, un ennemi pondéré ou conditionnel revient en cycle, un invocateur sans son invoqué, sans faute. → **Task 4** : `l aller-retour : summonerId, livingSummons, l invoque resolu, l echelle, phaseActorIds` ; **Task 7** : les trois tests `l aller-retour d une instance : …` ; **Task 8** : `l aller-retour garde les noms et les pluriels`.

## Décisions du plan

Classe T, tranchées par l'arbre du fichier d'orchestration §5 (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md` ; « le brainstorm » s'y lit « le cadrage ») ; aucune n'est visible du joueur. Deux questions visibles du joueur que la spec ne tranche pas sont **signalées, non tranchées**, sous la table.

| # | Question | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---:|
| D1 | La forme des deux familles | Deux méthodes de tic ; un paramètre facultatif qui vieillirait tout par défaut (un chemin sans lecteur) | `enum StatusFamily { periodic, lasting }` dans `status_effect.dart`, avec `StatusFamily.of(id)` ; `tickStatuses(chargeIds, {required StatusFamily family})` | 5, puis 8 |
| D2 | Où vieillissent les durables | Dans `RunController.startTurn` et `resolveEnemyStatuses`, comme aujourd'hui | Dans `TurnPhaseManager._closePhase` : le héros quand `endsPlayerTurn`, les ennemis sinon — les deux moments du tableau de spec §5.3 | 1, puis 5 |
| D3 | L'ordre de la retombée de l'armure ennemie dans `startEnemyTurn` | Une écriture à part après `_closePhase` (le drapeau muet de Flame serait consommé par la mise à jour du seul `turnPhase`) | La retombée part dans la **même écriture** que `turnPhase: enemy`, avant `_closePhase(endsPlayerTurn: true)` et le Feu : la première mise à jour que voit une carte est celle qui porte la retombée. Équivalent à A12 de la spec : la fermeture de phase (`ChargeRules.closePhase`, `charge_rules.dart:324-353`) ne lit ni n'écrit l'armure | 6, puis 8 |
| D4 | La règle « combat fini » que lit l'invocation | Recopier `_isCombatOver` (`turn_phase_manager.dart:27-28`) dans le contrôleur | `CombatController.isCombatOver` (public), que `TurnPhaseManager` lit à la place de son getter privé | 5 |
| D5 | D'où l'invocation tire l'échelle du combat | La garder sur l'instance de l'invocateur ; la recalculer depuis la run | `CombatScale` sur `CombatState` (`scale`), écrite par `initializeCombat` ; spec §8 la nomme dans l'aller-retour | 1, puis 5 |
| D6 | Quand naît `PackRules` | Tout en Task 6 (l'invocation compterait ses vivants à part) | `PackRules` naît en Task 4 avec `livingSummonsOf`, `hasRoomToSummon` et un `refresh` qui pose `livingSummons` ; la Task 6 l'étend à `auraMight` et `packRole` | 8 (spec §10 : l'invocation avant la meute) |
| D7 | Ce que lisent `fitsOnBoard` et `boardEntrants` | Garder des `EnemyData` (un invoqué et un orphelin s'y confondent) | Des `EnemyInstance` ; la composition, qui n'a que des données, lit `EncounterSystem.footprint(EnemyData)` | 5 |
| D8 | Où s'écrit l'invoqué résolu dans l'aller-retour | Sous la clé `summon` de `data` (que `EnemyData.fromJson` refuse, A15) | Sous la clé d'instance `'summon': {'data': …, 'max': n}`, par un assistant privé `_dataJson(EnemyData)` que `data` réutilise | 1 (spec §8) |
| D9 | Où se résout l'invocation | Dans `EnemyData.fromJson` (il ne connaît pas les autres ennemis) | `resolveSummons(List<EnemyData>)`, fonction pure de premier niveau dans `game_data_service.dart`, appelée après le chargement des ennemis ; ses fautes passent par `loader.fault`, comme `tierMarkFaults` (`game_data_service.dart:236-248`) | 5 |
| D10 | Comment Flame réordonne l'arc | Insérer la carte à l'index de l'état au seul ajout | `arcOrder(cardIds, stateIds, pendingDeathIds)`, fonction pure dans `arc_layout.dart`, appliquée par `_applyCombatState` à chaque mise à jour, avant `repositionEnemies` | 5 ; D77 (un calcul se teste, un écran non) |
| D11 | La chance d'un trait | Une chance nullable sur `EnemyTrait` | `sealed class ChanceTrait extends EnemyTrait` (esquive, riposte) ; `PackTrait` hors d'elle | 5 |
| D12 | Le rôle de meute d'une instance jamais recalculée | Aucune entrée (rougit `enemy_intent_test.dart:794-815` à la partie 2) | `PackRules.roleOf` : `packRole` s'il est posé, sinon chef si `data.summon != null`, orphelin sinon | 8 (spec, Review Focus : « le plan fixe le rôle par défaut ») |
| D13 | Le plateau que lit le tirage | Un paramètre obligatoire | `rollIntent(enemy, {Iterable<EnemyInstance>? board})`, `state.enemies` par défaut ; l'ouverture passe ses entrants, la réserve le plateau restant | 5 |
| D14 | Le tirage pondéré | Un `nextDouble` | Un seul `nextInt(somme des poids)`, puis l'intention dont l'intervalle cumulé, dans l'ordre du fichier, le contient | 8 |
| D15 | La source du dé | Un `Random()` dans le contrôleur | `intentRandomProvider = Provider<Random>((ref) => Random())` dans `combat_controller.dart`, sur le modèle de `deckRandomProvider` (`deck_controller.dart:416`) | 1 (spec, Review Focus) |
| D16 | Le compte de l'infobulle et de la fiche | Lire l'instance dans `IntentTexts` | Un paramètre `({String name, int current, int max})? summon` sur `IntentTexts.explanation` et `EnemySheetView._sentence`, construit par `IntentTexts.summonOf(EnemyInstance, String locale)` | 5 |
| D17 | La retombée muette dans Flame | Un test de widget | `EnemyCard.suppressArmorChangeAnimation`, consommé dans les deux branches d'`updateStats`, comme `HeroCard` (`hero_card.dart:31`, `:164-178`) ; vérifié au test manuel M7 de la partie 2 | 5 ; D77 |

**Signalées, non tranchées** (visibles du joueur, aucun contenu de `0.6.5` ne les atteint) :

- **`intentSummonExplanation` en anglais pour `value` > 1** : la spec (§6.6) donne une variante française (« {value} {summoned} »), aucune anglaise. Le plan écrit l'anglais tel que la spec le donne, sans branche de pluriel ; l'alpha invoque un rat à la fois.
- **La règle d'un tirage à trois options ou plus** : la spec ne dit que la phrase à deux options (« … ou … »). Le plan joint les options par `intentRuleOr` entre chaque paire ; le Loup en a deux.

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 04/12 sur `4342262e` : toutes les références `fichier:ligne` que le plan cite. Prémisses de la spec à compléter, sans écart de décision :

- **Le filet de la vague 3 bouge plus que les quatre traces que la spec nomme** (`enemy_phase_characterization_test.dart:242`, `:268`, `:527`, `:565`). Son `play()` n'appelle que `resolveEnemyIntent` et `endEnemyTurn` : les statuts du héros n'y vieillissent jamais, avant comme après ; mais les durables des ennemis vieillissent désormais dans `endEnemyTurn` (D2), si bien que **toute trace qui imprime la Puissance de l'Orc** (`might valeur:durée:source`, durée 99) bouge — le calcul en prévoit quinze clés de `_measured` (`:312`), dans douze tests. Chaque ligne ne change que par sa durée : la commande de la Task 1, Step 7, le prouve.
- **Cinq tests existants rougissent par B167 au-delà de la durée lue** : les deux compteurs de passif d'un tour (`passives_mage_test.dart:327-336`, `passive_triggers_test.dart:207-220`, qui enchaînent `run.startTurn()` sans fin de tour, Task 1, Step 7), et `stat_gains_characterization_test.dart`, « Eveil de Puissance d un ennemi : ne rejoint plus l intention Buff » (la Puissance d'un tour sert désormais l'action : 2 → 3, deux entrées) ; `passives_berserker_test.dart`, « Rage ne rejoint pas une Forme Demoniaque, et expire au tic suivant » (deux `startTurn` sans fin de tour ne vieillissent plus rien) ; `tranche_3_cards_test.dart`, « Sommation : … » (*Sommation* pose Faiblesse 1 pendant **3** tours, `assets/data/cards/summons.json` : elle affaiblit désormais trois attaques, non deux). Le commentaire de `passives_paladin_test.dart:115` (« le tic : l'entree passe a 1 tour ») devient faux sans que l'assertion bouge.
- **Huit appels de `tickStatuses` dans les tests** prennent `family:` (D1) : `charge_rules_test.dart:144`, `:177`, `:234` ; `effect_resolver_test.dart:88`, `:91` ; `status_source_test.dart:118`, `:160`, `:196`.
- **A21 vaut pour tout entrant, pas seulement l'invoqué** : un ennemi de la réserve entré après le premier pas de `enemyActions` (une mort pendant les actions) n'est plus re-tiré par `endEnemyTurn` ; il garde l'intention que son entrée lui a donnée. Aucun test d'aujourd'hui ne l'atteint (mesure de la Task 4, Step 8).
- **`onEnemyKilled` côté Flame est mort** : déclaré (`heros_draft_game.dart:296`, `:411`) et câblé (`game_screen.dart:336-337`), jamais appelé. L'exclusion de l'invoqué n'a donc qu'un lieu, `cleanDeadEnemies` (`combat_controller.dart:438`) ; le plan n'y touche pas. De même `rollIntentForEnemy` (`combat_controller.dart:418-425`) n'a aucun lecteur ; hors périmètre.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `lib/models/status_effect.dart` | 1 | `StatusFamily` |
| `lib/models/entity_stats.dart` | 1 | `tickStatuses(…, family:)` |
| `lib/game/controllers/combat/status_effect_processor.dart` | 1 | Les tics périodiques ; `might_regen` du héros à 2 tours |
| `lib/game/controllers/combat/turn_phase_manager.dart` | 1, 4, 7 | `_closePhase` vieillit les durables, la retombée de l'armure (1) ; `isCombatOver`, `phaseActorIds`, le tirage des acteurs (4) ; le plateau du tirage (7) |
| `lib/game/components/entities/enemy_card.dart` | 1, 6 | La retombée muette (1) ; `ofTraits` sur l'instance (6) |
| `lib/game/heros_draft_game.dart` | 1 | Arme la retombée muette |
| `lib/game/systems/passives/passive_counters.dart` | 1 | Commentaires seuls (B167) |
| `lib/game/services/debug_actions.dart` | 1, 4, 6 | Le commentaire de `skipEnemyPhase` (1) ; `spawnEnemy` recompte (4) ; `setTraitChance` (6) |
| `lib/models/enemy_intent.dart` | 2, 3, 4, 7, 8 | La table, `IntentKind.breakArmor` (2) ; `hits`, A4 (3) ; `summon`, `enemyId`, `max`, `IntentKind.summon` (4) ; `weight`, `when`, `IntentMode` (7) ; `name_fr`, `name_en` (8) |
| `lib/game/services/enemy_effects/enemy_effect_strategies.dart` | 2, 3, 4 | `BreakArmorStrategy` (2) ; la boucle de `StrikeHeroStrategy` (3) ; `SummonStrategy` (4) |
| `lib/models/enemy_action.dart` | 2 | `break_armor` est un coup |
| `lib/game/systems/intent_texts.dart`, `lib/models/data/model_extensions.dart` | 2, 3, 4 | Pastilles, libellés, phrases |
| `lib/ui/widgets/hud/enemy_sheet_view.dart` | 2, 3, 4, 6, 8 | Les phrases de la fiche (2-4) ; Puissance et traits sur l'instance (6) ; `intentRule` (8) |
| `lib/ui/widgets/hud/intent_tooltip.dart` | 4 | Passe le compte de l'invocation |
| `lib/ui/widgets/hud/enemy_sheet_panel.dart` | 8 | Dessine la règle |
| `lib/l10n/app_fr.arb`, `app_en.arb`, `app_localizations*.dart` | 2, 3, 4, 6, 8 | Les clés de spec §6.6 |
| `lib/models/enemy_instance.dart` | 3, 4, 6, 7, 8 | A2 (3) ; `summonerId`, `livingSummons`, l'aller-retour (4) ; `auraMight`, `packRole`, `effectiveMight`, leur aller-retour (6) ; `effectiveIntent` garde `weight` et `when` (7) ; `_dataJson` écrit les pluriels (8) |
| `lib/models/data/enemy_data.dart` | 4, 6, 7, 8 | `SummonLink`, `summon`, `withSummon`, `summonSpec`, ses refus (4) ; les refus de `pack` (6) ; `intentMode` et ses refus (7) ; `name_plural_*` (8) |
| `lib/services/game_data_service.dart` | 4, 8 | `resolveSummons` (4) ; la faute du pluriel (8) |
| `lib/models/combat_state.dart` | 4 | `CombatScale`, `scale`, `phaseActorIds` |
| `lib/game/systems/encounter_system.dart` | 4, 6 | `footprint`, l'empreinte des instances, le prix, la composition (4) ; un seul chef de meute (6) |
| `lib/game/controllers/combat_controller.dart` | 4, 6, 7 | `isCombatOver`, `summon`, `besideSummoner`, l'ouverture, `cleanDeadEnemies` (4) ; l'invoqué reçoit `pack` (6) ; `rollIntent(…, board:)`, `intentRandomProvider` (7) |
| `lib/game/systems/pack_rules.dart` *(neuf)* | 4, 6, 7 | `livingSummonsOf`, `hasRoomToSummon`, `refresh` (4) ; `auraOf`, `roleOf`, `isPackLeader`, `packOf` (6) ; `canSummon` (7) |
| `lib/game/systems/arc_layout.dart`, `lib/game/systems/state_sync_system.dart` | 5 | `arcOrder` et son application |
| `lib/models/enemy_trait.dart` | 6 | `ChanceTrait`, `PackTrait`, `TraitKind.pack`, `PackRole` |
| `lib/game/systems/status_readout.dart`, `lib/game/components/entities/combat_entity.dart` | 6 | `ofTraits(EnemyInstance, …)`, `ofSummoned` ; le cas `pack` du `switch` (`enemy_trait_rules.dart` ne change pas) |
| `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` | 6 | Les boutons de chance d'un trait qui en porte une |
| `lib/services/content_editor/entity_descriptor.dart` | 7 | `intents[].when` |
| `test/unit/status_family_test.dart`, `summon_fixtures.dart`, `summon_test.dart`, `pack_rules_test.dart` *(neufs)* | 1, 3, 4, 6 | Les familles (1) ; les fixtures, nées avec le Loup et `instance(…)` (3), complétées (4, 6 à 8) ; l'invocation (4) ; la meute (6) |
| `test/unit/enemy_intent_test.dart`, `enemy_effect_resolver_test.dart`, `intent_pips_test.dart`, `intent_texts_test.dart`, `enemy_sheet_view_test.dart`, `status_readout_test.dart` | 2-8 | Le format, l'interprète, les lecteurs |
| `test/unit/combat_controller_test.dart`, `combat_state_test.dart`, `debug_actions_test.dart`, `arc_layout_test.dart`, `enemy_trait_test.dart`, `test/encounter_system_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart` | 1-8 | Le contrôleur, l'aller-retour, le debug, l'arc, les traits, le plateau et le prix, l'éditeur |
| `test/unit/enemy_phase_characterization_test.dart` et les tests du vieillissement de spec §9 | 1 | Ré-enregistrés par B167 seule |

Fixtures de test communes (`test/unit/summon_fixtures.dart`, né à la Task 3, étendu aux Tasks 4 et 6 à 8) :

- **chaque fixture porte un `spritePath` et un `shadowPath` non vides** (`'rat_test.png'`, `'rat_test_shadow.png'`…) : `EnemyData.fromJson` exige `shadowPath` (`enemy_data.dart:132-137`), et les allers-retours (Task 4 test 28, Task 7 tests 16 à 18, Task 8 test 10) relisent la donnée par lui ;
- `ratTest` : `EnemyData(id: 'rat_test', nameFr: 'Rat test', nameEn: 'Test Rat', maxHp: 8, baseDamage: 3, critChance: 5, place: 0.5, intents: [attackIntent(3), guardIntent(1)], …)` — un cycle de deux pas, pour voir le premier ;
- `summonIntent({String enemyId = 'rat_test', int value = 1, int max = 2})` : l'intention `{effects: [{type: summon, value, enemyId, max, target: self}]}` lue par `EnemyIntent.fromJson` ;
- `summonerTest` : `EnemyData(id: 'meneur_test', nameFr: 'Meneur', nameEn: 'Leader', tier: 2, maxHp: 24, baseDamage: 6, critChance: 10, intents: [summonIntent(), attackIntent(6)], …).withSummon(SummonLink(ratTest, 2))` — les valeurs du Rat alpha (spec §4.6), pour que ses prix soient ceux de §4.7 ;
- `slimeTest` : un ennemi d'une place, sans invocation ;
- `wolfTest` : le Loup de test (18 PV, 6 de base, crit 20, `[damage 3 × 2]`, `[damage 9]`), ajouté par la Task 3 et lu par les Tasks 3, 7 et 8 ;
- `instance(EnemyData, {String? id, int act = 1})` : `CombatController.scaledEnemy(…, enemyLevel: 1, act: act, isBoss: false, isElite: false)` puis `copyWith(id:)` (Task 3) ; la Task 4 lui ajoute `String? summonerId`, passé à `copyWith(summonerId:)`, quand `EnemyInstance` le gagne.
- Task 6 ajoute `alphaTest` (= `summonerTest` + `PackTrait(1)`) ; Task 7 lui donne `when: can_summon` sur l'invocation et au Loup ses poids `[2, 1]` ; Task 8 donne à `ratTest` ses pluriels, à la morsure et au Loup leurs noms.
- Le fichier naît à la Task 3 avec `wolfTest` et `instance(…)`, que ses tests 5 et 6 lisent aux actes 1 et haut ; la Task 4 y ajoute le reste.

---

### Task 1: Le vieillissement en deux familles et l'armure d'un ennemi — *tâche à risque*

Le seul changement de cette tâche que le joueur d'aujourd'hui sent : il touche des cartes, deux passifs et le filet de la vague 3. Il se mesure en rouge d'abord ; **chaque ligne qui bouge s'explique par B167, B168 ou A11, aucune autre**.

**Files :**
- Modify : `lib/models/status_effect.dart` ; `lib/models/entity_stats.dart:171-184` ; `lib/game/controllers/combat/status_effect_processor.dart:50-74`, `:126-151` ; `lib/game/controllers/combat/turn_phase_manager.dart:72-89`, `:114-120` ; `lib/game/components/entities/enemy_card.dart:268-322` ; `lib/game/heros_draft_game.dart:1243-1251` ; `lib/game/services/debug_actions.dart:377-379` ; `lib/game/systems/passives/passive_counters.dart:7`, `:17-21` (commentaires)
- Test : `test/unit/status_family_test.dart` *(neuf)*, `test/unit/combat_controller_test.dart` ; réécrits : `charge_rules_test.dart`, `effect_resolver_test.dart`, `status_source_test.dart`, `stat_gains_characterization_test.dart`, `passives_berserker_test.dart`, `passives_paladin_test.dart` (commentaire), `passives_mage_test.dart`, `passive_triggers_test.dart`, `tranche_3_cards_test.dart`, `enemy_phase_characterization_test.dart`

**Interfaces :**
- Produces : `enum StatusFamily { periodic, lasting }`, `StatusFamily.periodicIds` (`{'poison', 'might_regen', 'armor_regen', 'mana_regen', 'hp_regen'}`), `StatusFamily.of(String id) → StatusFamily` ; `EntityStats.tickStatuses(Set<String> chargeIds, {required StatusFamily family}) → EntityStats` ; `EnemyCard.suppressArmorChangeAnimation` (`bool`).

**Trous confiés à cette tâche :** Review Focus 3 ; « le vieillissement » (spec, Review Focus : `might_regen` à 2, `armor_regen` inchangée, charges exemptées, *Ferveur* un tour de plus, le Vulnérable de la Harpie) ; « B168 hors de la liste du §9 » (`charge_symmetry_test`, `combat_signature_test`, `enemy_trait_rules_test`, `combat_controller_test` se mesurent avec elle) ; « `skipEnemyPhase` » ; « la retombée muette » (branche différée : M7, partie 2).

- [ ] **Step 0 : le commit de départ.** Le plan part de `4342262e`, nommé en clair : partout où une commande lit `$BASE` (Tasks 1 et 9), elle commence par `BASE=4342262e;` dans le même appel de shell. Si l'exécution part d'un autre commit (le plan commité au-dessus), `BASE=$(git log --format=%H -1 --grep 'le vieillissement en deux familles')^` le retrouve : le parent du commit de cette tâche.

- [ ] **Step 1 : les tests de comportement, sans symbole neuf.** `test/unit/status_family_test.dart`, groupe `Le vieillissement en deux familles (P-05 vague 5, B167)`, tests 3 à 10 — un `ProviderContainer(overrides: [shippedChargeOverride()])`, une run lancée, un combat posé par `combat.state = CombatState(enemies: …, turnPhase: TurnPhase.player)` ; les statuts par `EffectResolver.createStatus(id, valeur, durée)` ; la phase par `runEnemyPhaseStart(combat)` (`enemy_phase_helper.dart:7`), `combat.resolveEnemyIntent(id)`, `combat.endEnemyTurn()`, `run.startTurn()`. Dans `test/unit/combat_controller_test.dart`, groupe `Les charges au tour ennemi` (`:587`, ses `foe`, `fight`, `byId`), les tests 11 et 12.
  3. `la fin du tour du heros vieillit ses durables, la fin de la phase ennemie ceux des ennemis` — Faiblesse (1, 2 tours) sur le héros et sur l'ennemi ; `combat.startEnemyTurn()` → héros 1, ennemi 2 ; `combat.resolveEnemyStatuses()` → ennemi 2 ; `combat.endEnemyTurn()` → héros 1, ennemi 1.
  4. `Faiblesse 1 (1 tour) posee en phase ennemie : sert au tour suivant du heros, puis expire` — après `startEnemyTurn`, `run.addStatus(Faiblesse 1, 1 tour)` ; `endEnemyTurn` ; `run.startTurn()` → la Faiblesse est sur le héros ; `startEnemyTurn` → elle n'y est plus.
  5. `Edit : Faiblesse 2 (2 tours) sur un ennemi affaiblit deux de ses actions` — un ennemi `might == baseDamage == 8`, `critChance` 0, Faiblesse (2, 2 tours) posée sur lui ; trois phases, `currentIntent: attackIntent(8)` à chacune, comme « Sommation » (`tranche_3_cards_test.dart`) → `lost[0] == lost[1]`, `lost[0] < lost[2]`, `lost[2] == 8`.
  6. `Frenesie gagnee en phase ennemie sert au tour du heros` — un berserker à *Frénésie* (valeur 2, durée 1, comme `passives_berserker_test.dart:48`) ; deux ennemis, l'un à 1 PV sous Poison 5 ; `runEnemyPhaseStart` → Puissance temporaire 2 ; `endEnemyTurn` ; `run.startTurn()` → **2** ; `startEnemyTurn` → 0.
  7. `Ferveur sert deux tours du heros` — un paladin à *Ferveur* (valeur 1, durée 2, `passives_paladin_test.dart:31`) ; après `startEnemyTurn`, armure 10, `run.takeDamage(2)` → Puissance 1 ; puis `endEnemyTurn`, `startTurn` → 1 ; `startEnemyTurn`, `endEnemyTurn`, `startTurn` → **1** ; `startEnemyTurn` → 0.
  8. `might_regen du heros : nait a 2 tours, sert deux tours comme avant` — `might_regen` (1, 1 tour) ; `run.startTurn()` → `might` (1, **2** tours, source `status:might_regen`) ; une phase ennemie (`runEnemyPhaseStart`, `endEnemyTurn`), `startTurn` → toujours là ; une autre phase, `startTurn` → partie. *Caractérisation : vert avant et après (aujourd'hui 3 vieilli à 2 dans le même appel).*
  9. `la Puissance d armor_regen nait apres le tic et garde sa duree` — `processPlayerStatuses(stats + armor_regen 3, [armorToMight], …)` comme `stat_rule_conversion_test.dart:144` → la Puissance créée a la durée de la règle. *Caractérisation.*
  10. `Vulnerable 1 (2 tours) pose en phase : les ennemis suivants, puis la phase d apres` — deux ennemis à `critChance` 0, `attackIntent(8)` ; Vulnérable (1, 2 tours) posé sur le héros après l'action du premier ; le second frappe amplifié ; phase suivante : amplifié ; phase d'après : 8. *Caractérisation (spec §5.3 : « comme aujourd'hui »).*
  11. `l armure d un ennemi retombe a 0 avant le Feu` — `foe('A', burning: 3, pv: 20)`, mis à 5 d'armure par `copyWith(stats: …copyWith(armure: 5))` ; `combat.startEnemyTurn()` → `armure 0`, `currentPv 20 - 12` (les 12 du Feu, comme `le Feu se resout avant le Poison`, `:654`).
  12. `l armure gagnee en phase protege le tour du heros qui suit` — `foe('A')` à 10 d'armure, phase ennemie ; `endEnemyTurn` → 10 ; `startEnemyTurn` → 0.

- [ ] **Step 2 : faire rougir.** `flutter test test/unit/status_family_test.dart test/unit/combat_controller_test.dart` → rouges **3, 4, 5, 6, 7, 11, 12**, chacun sur son assertion ; **8, 9, 10 verts**. Puis écrire les tests 1 et 2 :
  1. `StatusFamily.of : les cinq periodiques, tout le reste durable` — `poison`, `might_regen`, `armor_regen`, `mana_regen`, `hp_regen` → `periodic` ; `might`, `weakness`, `vulnerable`, `lifesteal`, `burn` → `lasting`.
  2. `tickStatuses ne vieillit que la famille demandee, les charges jamais` — Poison (3, 2), Faiblesse (1, 2) et une piste de `burn` posée par `ChargeRules.pose` ; `periodic` → Poison 1, Faiblesse 2 ; `lasting` → Poison 2, Faiblesse 1 ; la piste identique dans les deux cas.
  Relancer → échec de compilation sur `StatusFamily` et `family:`, rien d'autre.

- [ ] **Step 3 : les familles et le tic.** Dans `lib/models/status_effect.dart`, après `enum StatusType` :

```dart
/// Les deux familles d'un statut (spec P-05 vague 5, A11, B167) : un
/// périodique agit au début du tour de son porteur et y vieillit ; un durable
/// vieillit à la fin du tour de son porteur. Les charges ne vieillissent pas.
enum StatusFamily {
  periodic,
  lasting;

  static const Set<String> periodicIds = {
    'poison',
    'might_regen',
    'armor_regen',
    'mana_regen',
    'hp_regen',
  };

  static StatusFamily of(String id) =>
      periodicIds.contains(id) ? periodic : lasting;
}
```

  `EntityStats.tickStatuses` (`entity_stats.dart:171-184`) devient :

```dart
  /// Décrémente la durée des statuts de [family] et supprime ceux expirés.
  /// Les entrées des charges de [chargeIds] passent intactes : leurs points
  /// ne vieillissent pas, ils se règlent par les règles des charges.
  EntityStats tickStatuses(
    Set<String> chargeIds, {
    required StatusFamily family,
  }) {
    final newStatuses = [
      for (final s in statuses)
        if (chargeIds.contains(s.id) || StatusFamily.of(s.id) != family)
          s
        else
          s.copyWith(duration: s.duration - 1),
    ].where((s) => s.duration > 0).toList();

    return copyWith(statuses: newStatuses);
  }
```

- [ ] **Step 4 : les deux processeurs.** `status_effect_processor.dart` : côté héros, la Puissance de `might_regen` (`:50-63`) naît à `duration: 2` ; le commentaire `:64-73` est réécrit — « La Puissance de `might_regen` naît à 2 tours : ce tic ne la vieillit plus, la fin du tour du héros le fera ; elle sert ce tour et le suivant, comme avant (B167). Celle d'`armor_regen` naît après ce tic et garde la durée de sa règle. » ; le tic `:74` devient `tickStatuses(charges.ids, family: StatusFamily.periodic)`. Côté ennemi, le tic `:151` prend `family: StatusFamily.periodic`, et le commentaire de la Puissance d'un tour (`:126-140`) dit désormais qu'elle sert l'action de la phase, puis vieillit à sa fin (A11).

- [ ] **Step 5 : la fermeture de phase et la retombée de l'armure.** `turn_phase_manager.dart` — `_closePhase` (`:72-89`) :

```dart
  /// Une fermeture de phase chez tous les porteurs, héros et ennemis (spec
  /// P-53, A9), puis le vieillissement des durables du camp dont le tour
  /// finit : le héros à la fin du sien, les ennemis à la fin de leur phase
  /// (spec P-05 vague 5, B167).
  void _closePhase({required bool endsPlayerTurn}) {
    final chargeIds = ref.read(chargeCatalogProvider).ids;
    EntityStats close(EntityStats stats, {required bool ages}) {
      final closed =
          ChargeRules.closePhase(stats, endsPlayerTurn: endsPlayerTurn);
      return ages
          ? closed.tickStatuses(chargeIds, family: StatusFamily.lasting)
          : closed;
    }

    ref
        .read(runProvider.notifier)
        .updateHeroStats((s) => close(s, ages: endsPlayerTurn));
    controller.updateState(
      controller.currentState.copyWith(
        enemies: [
          for (final enemy in controller.currentState.enemies)
            enemy.copyWith(stats: close(enemy.stats, ages: !endsPlayerTurn)),
        ],
      ),
    );
  }
```

  `startEnemyTurn` (`:114-120`), D3 :

```dart
  /// Début de la phase ennemie (spec P-53, A12) : l'armure des ennemis
  /// retombe, dans l'écriture même qui ouvre la phase (spec P-05 vague 5,
  /// A12, B168) ; puis la fermeture du tour du joueur et la première vague du
  /// Feu. Rend vrai si elle s'est jouée ; les suivantes passent par
  /// [resolveNextFireWave], le reste des statuts par [resolveEnemyStatuses].
  bool startEnemyTurn() {
    controller.updateState(
      controller.currentState.copyWith(
        turnPhase: TurnPhase.enemy,
        enemies: [
          for (final enemy in controller.currentState.enemies)
            enemy.stats.armure == 0
                ? enemy
                : enemy.copyWith(stats: enemy.stats.copyWith(armure: 0)),
        ],
      ),
    );
    _closePhase(endsPlayerTurn: true);
    return _playFireWave(bearerIds: null, wave: 1);
  }
```

  Le commentaire de `skipEnemyPhase` (`debug_actions.dart:377-379`) se complète : le raccourci saute aussi le vieillissement de fin de tour du héros (B167) et la retombée de l'armure ennemie (B168), qui vivent dans `startEnemyTurn`.

- [ ] **Step 6 : la retombée muette (B183).** `EnemyCard` gagne `bool suppressArmorChangeAnimation = false;` et `bool _pendingSuppressArmorChange = false;`. `updateStats` (`enemy_card.dart:268-275`) lit le drapeau puis le remet à faux **avant** ses deux branches ; la branche différée le cumule, `_pendingSuppressArmorChange = _pendingSuppressArmorChange || suppress`, comme `_pendingFireDamage`, et `resolvePendingVisualStats` le rend puis le remet à faux ; `_applyInstance(next, {fireDamage, suppressArmorChange = false})` le passe à `triggerHitReactions(…, suppressArmorChange:)` (`combat_entity.dart:659`). Dans `_playEnemyPhase` (`heros_draft_game.dart:1243`), juste avant `onStartEnemyTurn()` (`:1251`) :

```dart
    // La retombée de l'armure ennemie est muette (spec P-05 vague 5, A13,
    // B183) : la première mise à jour de la phase la porte (D3).
    for (final card in enemyCards) {
      if (card.stats.armure > 0) card.suppressArmorChangeAnimation = true;
    }
```

  Aucun test : écran (D77) ; M7 de la partie 2.

- [ ] **Step 7 : mesurer le rouge des tests existants, puis les réécrire.** `flutter test` → la compilation échoue aux huit appels de `tickStatuses` (re-mesure) : chacun prend `family: StatusFamily.periodic` là où un Poison doit vieillir (`effect_resolver_test.dart:88`, `:91` ; `charge_rules_test.dart:144`, où un Poison d'un tour expire à côté d'une piste `burn`), `StatusFamily.lasting` pour la Puissance et les charges seules (`status_source_test.dart:118`, `:160`, `:196` ; `charge_rules_test.dart:177`, `:234`), assertions inchangées. Relancer : **la liste des rouges attendue, et seule admise** :
  - `stat_gains_characterization_test.dart`, « Eveil de Puissance d un ennemi : ne rejoint plus l intention Buff » → `effectiveMight` **3**, deux entrées `might` ; son commentaire dit que la Puissance d'un tour sert l'action (A11) ;
  - `passives_berserker_test.dart`, « Rage ne rejoint pas une Forme Demoniaque, et expire au tic suivant » → entre les deux `run.startTurn()`, `seedEnemy()` puis `combat.startEnemyTurn()` (la fin du tour du héros) ; la Forme `(2, 3)`, Rage `(1, 1)`, `temporaryMight` `2 + 1` ;
  - `tranche_3_cards_test.dart`, « Sommation : … » → quatre phases, `[6, 6, 6, 8]`, renommé `Sommation : la Faiblesse de 3 tours reduit les trois attaques suivantes de la cible, pas la quatrieme (B167)` ;
  - `passives_mage_test.dart`, « au tour suivant, la marque revient » (`:327-336`), et `passive_triggers_test.dart`, « un compteur de tour disparait au tour suivant » (`:207-220`) → un `combat.startEnemyTurn();` avant leur `run.startTurn()` : les statuts cachés `<passif>_count` d'un tour (`passive_counters.dart:51`) sont durables et vieillissent désormais à la fin du tour du héros ; le jeu, qui passe toujours par `startEnemyTurn`, ne change pas. Les commentaires devenus faux de `lib/game/systems/passives/passive_counters.dart:7` et `:17-21` (« remis à zéro / décrémentés au début du tour ») disent la fin du tour du héros (B167) ;
  - `enemy_phase_characterization_test.dart` : les traces de `_measured` (`:312`) se ré-enregistrent ;
  - **tout autre rouge** — `charge_symmetry_test`, `combat_signature_test`, `enemy_trait_rules_test`, `combat_controller_test` compris — s'arrête : il s'explique par B167, B168 ou A11, et le rapport de tâche le dit, ou c'est un défaut à corriger dans le code.
  Le commentaire de `passives_paladin_test.dart:115` devient « l'entree garde ses 2 tours : le tic vient a la fin du tour du heros (B167) ».

  **La preuve du filet :** `BASE=4342262e; git diff -U0 $BASE -- test/unit/enemy_phase_characterization_test.dart | grep '^[-+]t' | sed -E 's/^[-+]//; s/:[0-9]+:(enemy:orc|null)/:D:\1/g' | sort | uniq -u` → **vide** : chaque ligne retirée a sa jumelle ajoutée, à la durée près. `git diff --stat $BASE -- test/unit/enemy_phase_characterization_test.dart` → seules les chaînes de `_measured` bougent.

- [ ] **Step 8 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2349: All tests passed!`.

- [ ] **Step 9 : commit.** Par chemin, les fichiers de la tâche. Message : `feat(bestiaire): le vieillissement en deux familles, l armure ennemie retombe` + ligne `Co-Authored-By`.

---

### Task 2: La ligne étendue et le Brise-armure

**Files :**
- Modify : `lib/models/enemy_intent.dart:137-174` (table), `:240-262` (`_checkLine`), `:274-314` (`IntentKind`) ; `lib/game/services/enemy_effects/enemy_effect_strategies.dart:141-147` ; `lib/models/enemy_action.dart:15-23` ; `lib/game/systems/intent_texts.dart:73-162` ; `lib/models/data/model_extensions.dart:89-110` ; `lib/ui/widgets/hud/enemy_sheet_view.dart:115-143` ; ARB
- Test : `test/unit/enemy_intent_test.dart`, `test/encounter_system_test.dart`, `test/unit/enemy_effect_resolver_test.dart`, `test/unit/intent_pips_test.dart`, `test/unit/intent_texts_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart`

**Interfaces :**
- Produces : la ligne `apply_status` `{poison, weakness, vulnerable}` → `hero` (follow, payante, durée exigée) ; `CastableEffect('break_armor', EnemyEffectTarget.hero, role: CastableRole.lead, priced: true)`, **ajoutée en fin de table** ; `IntentKind.breakArmor` ; `BreakArmorStrategy` (registre : `'break_armor'`) ; `EnemyActionCue.of` → `strike` pour `break_armor`.

**Trous confiés à cette tâche :** « les listes exactes » de `entity_descriptor_test.dart` (la part de cette tâche) ; « les lecteurs de `castable` » (`break_armor` lu « 8 », non « +8 ») ; les couleurs côte à côte (M10) restent manuelles.

- [ ] **Step 1 : les tests rouges.**
  `test/unit/enemy_intent_test.dart` (2) :
  1. `break_armor : admis vers le heros, tete payante` — `{type: break_armor, value: 8, target: hero}` → `line.role == CastableRole.lead`, `line.priced` ; un `EnemyData` qui le porte a `carriesEffect`.
  2. `break_armor : refuse vers soi, et sous 1` — `target: self` → `refusal("n'est pas un effet d'ennemi")` ; `value: 0` → ``refusal("`break_armor` : `value` est l'Armure retirée, au moins 1 — reçu 0")``, accentué comme ses voisins de `_checkLine`.

  `test/encounter_system_test.dart` (1) : 3. `le Voleur et la Harpie de test coutent 54,2` — tier 2, 20 PV, 6 de base, crit 10 ; l'un `[break_armor 8]`, `[attack 6]`, l'autre `[attack 6 + vulnerable 1 (2 tours)]`, `[attack 7]` ; acte 1, niveau 1 → `closeTo(54.2, 0.01)` chacun (spec §4.7).

  `test/unit/enemy_effect_resolver_test.dart` (4) :
  4. `Brise-armure : retire min(N, armure), sans toucher PV ni Ferveur` — un paladin à *Ferveur* ; armure 12, Brise-armure 8 → armure 4, PV et Puissance inchangés ; armure 5 → 0.
  5. `Brise-armure sans armure : rien ne change` — armure 0 → `heroStats` égales avant et après (PV, armure, statuts).
  6. `Faiblesse et Vulnerable poses sur le heros, a leur duree` — `[attack 8 + weakness 1 (1 tour)]` → le héros porte `weakness` (1, 1) ; `vulnerable 1 (2 tours)` → (1, 2).
  7. `EnemyActionCue : le Brise-armure est un coup` — `EnemyActionCue.of(ennemi à [break_armor 8])` → `strike`.

  `test/unit/intent_pips_test.dart` (2) :
  8. `Brise-armure : remove_moderator, 0xFFFF6E40, 8 sans signe` — icône `Icons.remove_moderator`, couleur `Color(0xFFFF6E40)`, valeur `'8'`.
  9. `Faiblesse et Vulnerable en complement : leurs pastilles` — `(Icons.trending_down_rounded, Colors.purpleAccent, '1')` ; `(Icons.gps_fixed_rounded, Colors.deepOrangeAccent, '1')`.

  `test/unit/intent_texts_test.dart` (1) : 10. `Brise-armure et Faiblesse posee : libelles et phrases, FR et EN` — libellé « Brise-armure : 8 » / « Armor Break: 8 » ; phrase « À son tour, Voleur brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV. » / « On its turn, Voleur will break up to 8 of the hero's Armor, without touching their HP. » ; fiche « Brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV. » ; `[attack 8 + weakness 1]` → « À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. » (spec §6.2).

  **Réécrits sans changer le compte** : `Faiblesse et Vulnerable vers le heros sont refuses` (`enemy_intent_test.dart:655`) devient `Faiblesse et Vulnerable vers le heros sont admis, duree exigee` (admis avec `duration`, ``refusal('exige `duration`')`` sans) ; `les lignes neuves et leur role` (`:627`) — huit lignes, la dernière `(lead, priced: true, needsDuration: null)` ; les messages de la table aux tests de `:108` et `:338` (la ligne étendue et `break_armor` dans `admis : …`) ; `chaque ligne de castable est lue par tous les lecteurs` (`:751-778`) lit `break_armor` à « 8 » ; `entity_descriptor_test.dart:521-540` : types `['damage', 'armor', 'apply_status', 'lifesteal', 'steal_gold', 'break_armor']`, `statusId` des intentions `['might', 'poison', 'weakness', 'vulnerable', 'freeze', 'burn', 'shock']`, d'une riposte `['poison', 'weakness', 'vulnerable', 'freeze', 'burn', 'shock']`.

- [ ] **Step 2 : faire rougir.** `flutter test` sur les six fichiers → échec de compilation sur `IntentKind.breakArmor`, ou assertions des tests 1 à 10 ; rien d'autre.

- [ ] **Step 3 : la table et le format.** La ligne `{'poison'}` devient `{'poison', 'weakness', 'vulnerable'}` ; `break_armor` s'ajoute en fin de table ; `_checkLine` refuse `break_armor` sous 1 par le message du test 2. `IntentKind` gagne `breakArmor` ; `IntentKind.of` : `case 'break_armor': return breakArmor;`.

- [ ] **Step 4 : la stratégie.** `BreakArmorStrategy.resolve` (spec §5.2) : `retrait = min(valeur, armure du héros)` ; si `retrait > 0`, `cast.run.updateHeroStats((s) => s.copyWith(armure: s.armure - retrait))`. Ni pipeline, ni critique, ni `takeDamage`. `EnemyActionCue.of` range `break_armor` avec `damage` (`strike`).

- [ ] **Step 5 : les lecteurs.** `IntentPips.visuals` : `IntentKind.breakArmor => (Icons.remove_moderator, Color(0xFFFF6E40))` ; `followVisuals` : `'weakness' => (Icons.trending_down_rounded, Colors.purpleAccent)`, `'vulnerable' => (Icons.gps_fixed_rounded, Colors.deepOrangeAccent)` (les valeurs d'`effect_icons.json:13-14`) ; `compactValue` rend la valeur nue pour `damage` **et** `break_armor` ; `IntentKindLabels` : `breakArmor` → `intentBreakArmor(value)` et `intentNameBreakArmor` ; `explanation` → `intentBreakArmorExplanation(enemyName, value)` ; `_sentence` → `sheetIntentBreakArmor(value)`. ARB : `intentNameBreakArmor`, `intentBreakArmor`, `intentBreakArmorExplanation`, `sheetIntentBreakArmor`, textes exacts de spec §6.6 ; `flutter gen-l10n`.

- [ ] **Step 6 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2359: All tests passed!`.

- [ ] **Step 7 : commit.** `feat(bestiaire): Faiblesse et Vulnerable poses sur le heros, le Brise-armure` + `Co-Authored-By`.

---

### Task 3: Plusieurs coups

**Files :**
- Modify : `lib/models/enemy_intent.dart` (`fromJson` `:21-71`, `_admittedKeys` `:180-186`, `IntentKind.of` `:299-313`) ; `lib/models/enemy_instance.dart:41-52` ; `lib/game/services/enemy_effects/enemy_effect_strategies.dart:20-39` ; `lib/game/systems/intent_texts.dart` ; `lib/ui/widgets/hud/enemy_sheet_view.dart` ; ARB
- Create : `test/unit/summon_fixtures.dart` (`wolfTest` et `instance(…)` ; la Task 4 le complète)
- Test : `test/unit/enemy_intent_test.dart`, `test/unit/enemy_effect_resolver_test.dart`, `test/unit/intent_texts_test.dart`

**Interfaces :**
- Consumes : `CardEffect.hits` (`card_data.dart:147-265`, que `CardEffect.fromJson` valide déjà : `damage` seul, entier ≥ 1 ; `copyWithValue` le garde ; `toJson` l'écrit s'il diffère de 1).
- Produces : `hits` admis sur un effet d'ennemi ; `IntentKind.of` d'un `damage` = `ofDamage(value × hits)`.

**Trous confiés à cette tâche :** « le plancher » (sans A2, le Loup annonce « 6×2 ») ; « plusieurs coups à l'écran » (critique à 0 % et à 100 %, deux `ChargeHit`) ; « les lecteurs de `castable` » (`damage` à `hits` 2 lu « 3×2 », palier du total).

- [ ] **Step 1 : les tests rouges.**
  `test/unit/enemy_intent_test.dart` (6) :
  1. `hits : admis sur damage, entier >= 1` — `{type: damage, value: 3, hits: 2, target: hero}` → `effect.effect.hits == 2` ; `toJson()['hits'] == 2`.
  2. `hits : refuse hors de damage, ou non entier, ou sous 1` — les messages de `CardEffect.fromJson` (`card_data.dart:174-185`, guillemets droits), aucun refus ajouté côté ennemi : sur `armor` → `'"hits" n\'est permis que sur un effet damage'` ; `hits: 0` et `hits: 1.5` → `'"hits" doit etre un entier >= 1'`. Rouge avant (c'est `_admittedKeys`, `enemy_intent.dart:194-197`, qui refuse alors, par un autre message), vert après.
  3. `A4 : un complement apres un coup de plusieurs coups est refuse` — `[damage 3 × 2, poison 1 (2 tours)]` → `refusal("un complément ne suit pas un coup de plusieurs coups")`.
  4. `IntentKind lit le palier du total : 3x2 est une Attaque, 3 une Attaque Rapide` — `IntentKind.of(damage 3 × 2) == IntentKind.attack` ; `damage 3` → `quickAttack`.
  5. `valeur effective : le Loup de test annonce 3x2 et 9 a l acte 1, sans plancher` — `wolfTest` (`summon_fixtures.dart`) à l'acte 1 : `effectiveEffect(3 × 2)` → valeur **3**, `hits` 2 ; `damage 9` → 9 ; `damage 3` à un coup → **6** (le plancher garde le coup unique).
  6. `valeur effective a un acte haut : chaque coup prend la Puissance gagnee` — Puissance de combat 12 (deux fois la base), plus 2 de Puissance temporaire : `3 × 2` → **8** par coup (`round(3 × 12 / 6) + 2`) ; `damage 9` → 20.

  `test/unit/enemy_effect_resolver_test.dart` (5) — le lanceur à `[damage 3 × 2]`, Puissance 6, **`critChance` 0** (sauf le test 8, qui le règle) ; pas `wolfTest`, à 20 % : `DamagePipeline` tire un `Random()` neuf (`damage_pipeline.dart:44`), et tout test qui lit des PV après le coup d'un ennemi met son critique à 0 :
  7. `deux coups : deux jets, deux noteHit, deux ChargeHit sous la Foudre` — une piste de `shock` sur le héros, posée comme `charge_rules_test.dart:205` (`pose(fresh(), shock, 2)`) → `heroStats.chargeHits` de longueur 2.
  8. `critique a 0 % puis a 100 % : lastActionWasCrit suit le dernier coup` — `critChance` 0 → `lastActionWasCrit` faux, 6 PV perdus ; 100 → vrai, plus de 6 PV perdus (`DamagePipeline` tire un `Random()` neuf, `damage_pipeline.dart:44` : seuls 0 % et 100 % se testent).
  9. `Ferveur par coup encaisse par l armure` — paladin à *Ferveur*, armure 10 → Puissance temporaire **2** (1 + 1).
  10. `hpLost additionne les PV perdus des deux coups` — sans armure : `strike.hpLost == 6`.
  11. `le heros mort au premier coup n en recoit pas un second` — héros à 3 PV, sous la Foudre → PV 0, `strike.hpLost == 3`, un seul `ChargeHit`.

  `test/unit/intent_texts_test.dart` (1) : 12. `3x2 : pastille du palier du total, libelle et phrases FR et EN, 1 degat au singulier` — pastille `(Icons.flash_on, Color(0xFFFF7675), '3×2')` ; libellé « Attaque : 3×2 » / « Attack: 3×2 » ; phrase « À son tour, Loup attaquera le héros 2 fois, pour 3 dégâts par coup. » / « On its turn, Loup will attack the hero 2 times, for 3 damage per hit. » ; fiche « Attaquera le héros 2 fois, pour 3 dégâts par coup. » ; à 1 : « pour 1 dégât par coup ».

  **Réécrits sans changer le compte** : `hits, mightRatio et scaleWith sont refuses` (`enemy_intent_test.dart:88`) devient `mightRatio et scaleWith sont refuses, hits admis` ; `chaque ligne de castable est lue par tous les lecteurs` (`:751-778`) lit aussi un `damage` à `hits` 2 (« 3×2 »).

- [ ] **Step 2 : faire rougir.** `flutter test` sur les trois fichiers → les tests 1 à 12 rouges sur leurs assertions (`clé hits refusée`, valeur 6 au lieu de 3, un seul `ChargeHit`…), rien d'autre.

- [ ] **Step 3 : le format.** `hits` rejoint `_admittedKeys` ; `EnemyIntent.fromJson` refuse un complément après un `damage` dont `hits > 1`, par le message du test 3 ; `IntentKind.of` lit `ofDamage(value * hits)`.

- [ ] **Step 4 : la valeur effective (A2).** Dans `effectiveEffect`, avec `M` = `stats.might`, `M'` = `stats.effectiveMight`, `v` la valeur écrite : un coup multiple vaut `round(v × M / base) + (M' − M)` **sans plancher** ; le coup unique garde `max(M', round(v × M / base) + (M' − M))`. La Task 6 y ajoute l'aura, aux deux termes.

- [ ] **Step 5 : la boucle (A3, algorithme imposé par spec §5.1).** `StrikeHeroStrategy.resolve` :

```dart
    final caster = cast.caster!;
    for (var hit = 0; hit < effect.effect.hits; hit++) {
      if (cast.run.currentState.heroStats.currentPv <= 0) return;
      final (dmg, isCrit) = DamagePipeline.calculate(
        initialDamage: effect.effect.value,
        attackerStats: caster.stats,
        defenderStats: cast.run.currentState.heroStats,
        charges: cast.charges,
      );
      cast.run.updateHeroStats((s) => ChargeRules.noteHit(s, cast.charges));
      final pvBefore = cast.run.currentState.heroStats.currentPv;
      cast.run.takeDamage(dmg, isCrit: isCrit);
      strike.hpLost += pvBefore - cast.run.currentState.heroStats.currentPv;
    }
```

- [ ] **Step 6 : les lecteurs.** `compactValue` d'un `damage` à `hits > 1` : `'$value×$hits'` ; `IntentTexts.label` d'une tête à `hits > 1` : `intentLabelHits(kind.title(l10n), value, hits)` ; `explanation` → `intentMultiAttackExplanation(enemyName, value, hits)` ; `_sentence` → `sheetIntentMultiAttack(value, hits)`. ARB : `intentLabelHits`, `intentMultiAttackExplanation`, `sheetIntentMultiAttack` (spec §6.6) ; en français, `{value, plural, =1{1 dégât} other{{value} dégâts}}`, comme les clés d'attaque voisines ; `flutter gen-l10n`.

- [ ] **Step 7 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2371: All tests passed!`.

- [ ] **Step 8 : commit.** `feat(bestiaire): un ennemi frappe plusieurs fois, sans plancher` + `Co-Authored-By`.

---

### Task 4: L'invocation — *tâche à risque*

Les sept invariants de spec §5.4 et ADR-122 (un combat gagné ne rouvre aucun tour). `CombatController.summon` est le seul écrivain d'un invoqué ; `cleanDeadEnemies` le seul lieu de son exclusion ; `EncounterSystem.fitsOnBoard` la seule règle du plateau.

**Files :**
- Create : `lib/game/systems/pack_rules.dart`, `test/unit/summon_test.dart`
- Modify : `test/unit/summon_fixtures.dart` ; `lib/models/enemy_intent.dart` ; `lib/models/data/model_extensions.dart:89-110` (`IntentKindLabels.label` et `title`, switches exhaustifs, gagnent `IntentKind.summon`) ; `lib/models/data/enemy_data.dart:63-165` ; `lib/services/game_data_service.dart:160-163` ; `lib/models/enemy_instance.dart` ; `lib/models/combat_state.dart` ; `lib/game/systems/encounter_system.dart:186-249`, `:311-331` ; `lib/game/controllers/combat_controller.dart:144-166`, `:428-475` ; `lib/game/controllers/combat/turn_phase_manager.dart:27-28`, `:163-177`, `:216-227` ; `lib/game/services/enemy_effects/enemy_effect_strategies.dart` ; `lib/game/services/debug_actions.dart:229-252` ; `lib/game/systems/intent_texts.dart` ; `lib/ui/widgets/hud/enemy_sheet_view.dart` ; `lib/ui/widgets/hud/intent_tooltip.dart:85-91` ; ARB
- Test : `test/unit/summon_test.dart`, `test/unit/enemy_intent_test.dart`, `test/encounter_system_test.dart`, `test/unit/combat_state_test.dart`, `test/unit/intent_pips_test.dart`, `test/unit/intent_texts_test.dart`, `test/unit/enemy_sheet_view_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart`

**Interfaces :**
- Produces :
  - `EnemyEffect(CardEffect effect, EnemyEffectTarget target, {String? enemyId, int? max})` ; `withValue` et `toJson` gardent `enemyId` et `max` ; `CastableEffect('summon', EnemyEffectTarget.self, role: CastableRole.lead, priced: true)`, en fin de table ; `IntentKind.summon`.
  - `class SummonLink { final EnemyData enemy; final int max; const SummonLink(this.enemy, this.max); }` (`enemy_data.dart`) ; `EnemyData.summon` (`SummonLink?`, résolu, jamais lu d'un JSON) ; `EnemyData.withSummon(SummonLink) → EnemyData` ; `EnemyData.summonSpec → ({String enemyId, int max})?` (lu des intentions) ; **toutes les copies d'`EnemyData`** (`withTraits`, `withSummon`, celles des tâches suivantes) passent par un seul constructeur de copie privé et gardent `summon`.
  - `({List<EnemyData> enemies, List<String> faults}) resolveSummons(List<EnemyData> enemies)` (`game_data_service.dart`).
  - `EnemyInstance.summonerId` (`String?`), `EnemyInstance.livingSummons` (`int`, 0 par défaut) ; `copyWith` les prend.
  - `class CombatScale { final int enemyLevel; final int act; final bool isBoss; final bool isElite; }` (défauts 1, 1, faux, faux ; `toJson`/`fromJson`) ; `CombatState.scale`, `CombatState.phaseActorIds` (`List<String>?`), `copyWith(…, scale:, phaseActorIds:, clearPhaseActorIds:)`.
  - `EncounterSystem.footprint(EnemyData) → ({double places, int enemies})` ; `fitsOnBoard(Iterable<EnemyInstance> board, EnemyInstance incoming) → bool` ; `boardEntrants(Iterable<EnemyInstance> board, List<EnemyInstance> queue) → int`.
  - `CombatController.isCombatOver` (`bool`) ; `CombatController.summon(String summonerId) → bool` ; `static int CombatController.besideSummoner(List<EnemyInstance> enemies, String summonerId)`.
  - `PackRules.livingSummonsOf(String summonerId, Iterable<EnemyInstance> board) → int` ; `PackRules.hasRoomToSummon(EnemyInstance summoner, Iterable<EnemyInstance> board) → bool` ; `PackRules.refresh(List<EnemyInstance> board) → List<EnemyInstance>`.
  - `IntentTexts.summonOf(EnemyInstance enemy, String locale) → ({String name, int current, int max})?` ; `explanation(…, {({String name, int current, int max})? summon})`.

**Trous confiés à cette tâche :** Review Focus 1, 2 et 5 (sa part) ; « une seule règle du plateau » ; « le prix propre × place, la meute en plus » (78,5) ; « `phaseActorIds` nul » ; « la victoire » ; « la mort de l'alpha, de bout en bout » ; « A16 » ; « les copies d'`EnemyData` » (`summon`) ; « B130 sur les dix-sept » (un `EnemyData` sans invocation résolue paie 55,2) ; « les lecteurs lisent l'instance » (le compte de l'infobulle) ; « les listes exactes » (`summon`) ; « `enemy_intent_test.dart:282-290` » reste vert.

- [ ] **Step 1 : les fixtures.** `test/unit/summon_fixtures.dart` gagne ce que la carte des fichiers décrit (`ratTest`, `summonIntent`, `summonerTest`, `slimeTest`), chacun avec son `shadowPath` ; `instance(…)`, né à la Task 3, gagne `String? summonerId`, passé à `copyWith(summonerId:)`.

- [ ] **Step 2 : les tests rouges.**
  `test/unit/enemy_intent_test.dart` (5) :
  1. `summon : admis vers soi, avec enemyId et max, tete payante` — `summonIntent()` lu : `enemyId 'rat_test'`, `max 2`, `line.role` lead, `priced` ; `toJson` les rend.
  2. `summon : enemyId et max hors d un summon, ou absents, refuses` — `enemyId` sur un `damage` ; un `summon` sans `max` ; sans `enemyId` → messages ``"`enemyId` et `max` ne se lisent que sur `summon`"`` et ``"`summon` exige `enemyId` et `max`"``.
  3. `summon : max sous 1, value sous 1 ou au-dessus de max, vers le heros, refuses` — `max 0`, `value 0`, `value 3` à `max 2`, `target: hero`.
  4. `summon a la racine d un enemy.json : refuse, resolu au registre` — `EnemyData.fromJson({…, 'summon': …})` → ``refusal("`summon` est résolu au registre, jamais écrit")``.
  5. `deux summon qui ne nomment pas le meme enemyId et le meme max : refuses`.

  `test/unit/summon_test.dart` (18) — les tests de contrôleur ouvrent une run (un berserker), posent `combat.state = CombatState(enemies: PackRules.refresh([...]), pendingEnemies: …, turnPhase: …)` ; un mort par `updateEnemyStats(id, stats.copyWith(currentPv: 0))` puis `cleanDeadEnemies()` :
  6. `resolveSummons : l invoque resolu, max garde` — `[summonerSansLien, ratTest]` → l'invocateur rendu a `summon.enemy.id == 'rat_test'`, `summon.max == 2` ; `faults` vide ; et `summonerTest.withTraits(const []).summon` n'est pas nul (les copies gardent l'invocation).
  7. `resolveSummons : un id inconnu et un invoque qui invoque, leves ensemble` — `faults` de longueur 2, l'une nommant `` `inconnu` ``, l'autre l'invoqué qui invoque.
  8. `B182 : premier a droite, second a gauche, puis le cote le moins garni` — `besideSummoner` sur `[A, S, B]` → 2 ; sur `[A, S, r1, B]` → 1 ; sur `[A, r2, S, r1, B]` → 4 ; sur `[A, r2, S, B]` (r1 mort) → 3.
  9. `invariant 1 : un combat fini n invoque plus` — `isCombatEnded` vrai → `summon` faux, liste inchangée ; de même héros à 0 PV.
  10. `invariant 1 : la phase d un combat gagne ne tire rien et ne fait rien entrer` — le dernier ennemi meurt en phase, réserve vide ; `endEnemyTurn()` → `turnPhase` reste `enemy`, aucune intention ne change.
  11. `invariant 2 : la victoire attend le dernier invoque` — `[S, r]` ; S meurt → combat non fini ; r meurt → `isCombatEnded` et `isVictory`.
  12. `invariant 3 : max invoques vivants, six ennemis, puis rien` — S à deux vivants → `summon` faux ; six ennemis posés par le debug, S sans invoqué → faux.
  13. `invariant 3 : la place reservee recoit les invoques en jeu normal` — `boardEntrants([], [S, slime × 4])` → **4** (S, trois slimes : 5 places, 6 ennemis) ; sur ce plateau, deux `summon` → vrais ; six ennemis.
  14. `invariant 4 : l invoque n agit pas dans sa phase et garde son premier pas` — S annonce l'invocation ; `runEnemyPhase(combat)` (`enemy_phase_helper.dart:15`) : seule l'action de S paraît ; après `endEnemyTurn`, le rat a `currentIntent` `same(ratTest.intents.first)` (`EnemyIntent` n'a pas d'`==`) et `intentStep == 1` ; avant la phase suivante, le `critChance` du Meneur et du rat est mis à 0 par `updateEnemyStats` (`DamagePipeline` tire un `Random()` neuf, `damage_pipeline.dart:44`) ; à cette phase, le héros perd les 6 du Meneur et les **3** du rat (l'assertion sur les PV prouve que le rat agit).
  15. `invariant 5 : un invoque ne rapporte rien et ne declenche ni Frenesie ni Croc vampirique ; un ennemi libre, si` — berserker à *Frénésie*, `vampiric_fang` à l'inventaire (`inventory.hydrate(InventoryState(relics: …))`), héros à 50 PV, son maximum au-dessus de 58 ; le rat invoqué meurt → `defeatedEnemies` vide, Puissance temporaire 0, PV 50 ; un `ratTest` libre meurt → `defeatedEnemies` le contient, Puissance 2, PV 58.
  16. `invariant 5 : l orphelin non plus` — S meurt, puis son rat → `defeatedEnemies` `[S]`.
  17. `invariant 7 : la mort de l invocateur fait entrer la tete de la reserve` — `[S, r, r, slime]`, réserve `[S2]` : S2 n'entre pas (5 places, 7 ennemis) ; S meurt → S2 entre (4 places, 6 ennemis), intention tirée.
  18. `invariant 7 : la mort d un invoque dont l invocateur vit ne libere rien` — `[S, r, r, slime × 3]` (5 places, 6 ennemis), réserve `[slime]` ; un rat meurt → réserve inchangée.
  19. `la reinvocation revient du cote vide` — deux `summon`, le rat de droite meurt, `summon` → le nouveau est à droite de S ; `livingSummons` de S suit : 1, 2, 1, 2.
  20. `A16 : en elite, l invoque prend les multiplicateurs du combat` — `scale: CombatScale(enemyLevel: 3, act: 6, isElite: true)` → `maxPv` et `might` du rat = ceux de `scaledEnemy(ratTest, …)` à cette échelle, et différents de l'acte 1 ; et l'écrivain de l'échelle : après `initializeCombat(…, MapNodeType.elite, [summonerTest], act: 6)`, `state.scale` vaut `CombatScale(enemyLevel:` le niveau d'ennemi que le jeu calcule`, act: 6, isElite: true)` (D5 ; sans `scale:` dans l'ouverture, ce test rougit).
  21. `SummonStrategy : value invocations, bornees par la garde` — `summonIntent(value: 2)` résolu par `resolveEnemyIntent` : 0 vivant → deux rats ; 1 vivant → un.
  22. `phaseActorIds nul : endEnemyTurn tire pour tous` — sans phase jouée, deux ennemis en cycle → tous deux au pas suivant.
  23. `phaseActorIds : seuls les acteurs tirent, et le champ s efface` — `phaseActorIds: ['a']`, ennemis `a` et `b` → seul `a` avance ; après, `phaseActorIds` nul.

  `test/encounter_system_test.dart` (4) :
  24. `empreinte : invocateur 2 places et 3 ennemis, invoque 0, orphelin sa place` — `footprint(summonerTest)` → `(places: 2.0, enemies: 3)` ; `fitsOnBoard([S, r, r, slime, slime], slime)` → vrai (les rats comptent 0 : 5 places, 6 ennemis) ; `fitsOnBoard([r, r, slime × 4], slime)`, les rats orphelins → faux (6 places).
  25. `fitsOnBoard : un invocateur dont les invoques reserves debordent ne tient pas` — `([slime × 4], S)` → faux ; `([slime × 3], S)` → vrai.
  26. `prix : 55,2 propre, 78,5 avec ses deux invoques ; 55,2 sans invocation resolue` — acte 1, niveau 1 : `summonerTest` → `closeTo(78.5, 0.01)` ; la même donnée sans `withSummon` → `closeTo(55.2, 0.01)`.
  27. `composition : un invocateur decompte place + max x place de l invoque` — 200 tirages, acte 6, combat, pool `[summonerTest, slimeTest]`, joueur à 500 PV : `Σ footprint(e).places <= ` le plafond du nœud.

  `test/unit/combat_state_test.dart` (1) : 28. `l aller-retour : summonerId, livingSummons, l invoque resolu, l echelle, phaseActorIds` — `CombatState.fromJson(state.toJson())` : le rat garde `summonerId` ; S garde `livingSummons` et `data.summon` (`enemy.id`, `max`) ; `scale` et `phaseActorIds` égaux.

  Lecteurs (3) : 29. `Invocation : group_add, 0xFFE040FB, +1 ; libelle Invocation : +1 et Summon: +1` (`intent_pips_test.dart`) ; 30. `l infobulle compte : 0 sur 2, 1 sur 2 apres une invocation, puis apres la mort d un rat, FR et EN` (`intent_texts_test.dart`) — « À son tour, Meneur invoquera un Rat test à ses côtés (il en a 0 sur 2). » / « On its turn, Leader will summon a Test Rat at its side (it has 0 of 2). », par `explanation(…, summon: IntentTexts.summonOf(s, locale))` ; 31. `la fiche : Invoquera un Rat test a ses cotes (il en a 0 sur 2)` (`enemy_sheet_view_test.dart`).

  **Réécrits sans changer le compte** : les tests de la vague 4 sur `fitsOnBoard` (`test/encounter_system_test.dart:826`) et `boardEntrants` (`:846`) passent aux instances (`test/encounter_system_test.dart:826-874` : chaque `EnemyData` nu devient `instance(…)`, dans l'assistant `many` comme ailleurs), attentes inchangées ; `les lignes neuves et leur role` (`enemy_intent_test.dart:627`) — neuf lignes ; les messages de table (`:108`, `:338`) ; `chaque ligne de castable est lue par tous les lecteurs` (`:751-778`) lit `summon` sur un lanceur à invocation résolue, avec son compte ; `entity_descriptor_test.dart:521-540`, types `[…, 'break_armor', 'summon']`.

- [ ] **Step 3 : faire rougir.** `flutter test` sur les huit fichiers → échec de compilation sur `SummonLink`, `summon`, `summonerId`, `footprint`, `phaseActorIds`, `CombatScale`, `PackRules`, `besideSummoner` ; rien d'autre.

- [ ] **Step 4 : le format et la résolution.** Les refus de spec §4.5 qui touchent `summon` (tests 2 à 5), aux messages des tests ; `summonSpec` lit l'unique couple `(enemyId, max)` des intentions. `resolveSummons` rend chaque invocateur `withSummon(SummonLink(invoqué, max))` ; il lève, toutes ensemble, un `enemyId` inconnu (`` "`<id>` invoque `<enemyId>`, inconnu au registre" ``) et un invoqué qui invoque (`` "`<enemyId>`, invoqué par `<id>`, invoque à son tour" ``). Le chargement (`game_data_service.dart:160-163`) l'appelle sur les ennemis chargés et passe chaque faute à `loader.fault`, avant `throwIfFailed`.

- [ ] **Step 5 : l'instance et l'état.** `EnemyInstance` : `summonerId`, `livingSummons` dans le constructeur, `copyWith`, `fromJson`, `toJson` ; `toJson` construit `data` par `_dataJson(EnemyData)` et écrit, pour un invocateur, `'summon': {'data': _dataJson(link.enemy), 'max': link.max}` ; `fromJson` le relit par `withSummon` (D8). `CombatState` : `CombatScale scale` (défaut `const CombatScale()`) et `phaseActorIds`, dans `copyWith`, `fromJson`, `toJson`.

- [ ] **Step 6 : le plateau et le prix.** `encounter_system.dart` :

```dart
  /// L'empreinte d'un ennemi à la composition (spec §5.4, A18) : sa place,
  /// plus celle des invoqués qu'il appellera, et autant d'ennemis.
  static ({double places, int enemies}) footprint(EnemyData data) {
    final link = data.summon;
    return link == null
        ? (places: data.place, enemies: 1)
        : (
            places: data.place + link.max * link.enemy.place,
            enemies: 1 + link.max,
          );
  }

  /// La charge d'un ennemi sur [board] : un invoqué dont l'invocateur est sur
  /// le plateau ne compte rien, sa place est déjà réservée.
  static ({double places, int enemies}) _charge(
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
  ) {
    final summonerId = enemy.summonerId;
    if (summonerId != null && board.any((e) => e.id == summonerId)) {
      return (places: 0, enemies: 0);
    }
    return footprint(enemy.data);
  }

  /// Vrai si [incoming] entre sur [board] : places au plus [boardPlaces],
  /// ennemis au plus [boardEnemies], empreintes comprises (A5, A18).
  static bool fitsOnBoard(
    Iterable<EnemyInstance> board,
    EnemyInstance incoming,
  ) {
    final all = [...board, incoming];
    var places = 0.0;
    var count = 0;
    for (final enemy in all) {
      final charge = _charge(enemy, all);
      places += charge.places;
      count += charge.enemies;
    }
    return places <= boardPlaces && count <= boardEnemies;
  }
```

  `boardEntrants` garde son corps sur des instances. `calculateCombatRating` rend `(rating + effet) × place + (link == null ? 0 : link.max × calculateCombatRating(data: link.enemy, …mêmes paramètres))`. La composition (`:311-331`) décompte `footprint(enemy).places`, au filtre comme au retrait.

- [ ] **Step 7 : `PackRules`, première forme.** `lib/game/systems/pack_rules.dart` : `livingSummonsOf` compte les instances de `board` dont `summonerId == summonerId` ; `hasRoomToSummon` = `livingSummonsOf(…) < summoner.data.summon!.max && board.length < EncounterSystem.boardEnemies` ; `refresh` rend chaque instance `copyWith(livingSummons: livingSummonsOf(e.id, board))`.

- [ ] **Step 8 : le contrôleur.** `combat_controller.dart` — le getter que la phase lit aussi (D4), puis l'invocation :

```dart
  /// Vrai dès qu'un camp a perdu : le dernier ennemi est mort, ou le héros.
  /// Plus aucun tour ne s'ouvre, aucune invocation n'a lieu (ADR-122).
  bool get isCombatOver =>
      state.isCombatEnded || ref.read(runProvider).isDead;

  /// Invoque un ennemi à côté de [summonerId] (spec §5.4) ; faux si la garde
  /// le refuse : combat fini, invocateur absent, mort ou sans invocation,
  /// `max` invoqués vivants, six ennemis sur le plateau (A22, invariants 1
  /// et 3). Le seul écrivain d'un invoqué.
  bool summon(String summonerId) {
    if (isCombatOver) return false;
    final summoner =
        state.enemies.where((e) => e.id == summonerId).firstOrNull;
    final link = summoner?.data.summon;
    if (summoner == null || link == null || summoner.stats.currentPv <= 0) {
      return false;
    }
    if (!PackRules.hasRoomToSummon(summoner, state.enemies)) return false;
    final scale = state.scale;
    final entrant = rollIntent(
      scaledEnemy(
        link.enemy,
        enemyLevel: scale.enemyLevel,
        act: scale.act,
        isBoss: scale.isBoss,
        isElite: scale.isElite,
      ).copyWith(summonerId: summonerId),
    );
    final enemies = [...state.enemies];
    enemies.insert(besideSummoner(enemies, summonerId), entrant);
    state = state.copyWith(enemies: PackRules.refresh(enemies));
    return true;
  }

  /// L'index où entre un invoqué (B182) : à droite si ses invoqués vivants à
  /// droite ne sont pas plus nombreux qu'à gauche, sinon à gauche ; collé au
  /// lanceur ou au dernier invoqué de ce côté.
  static int besideSummoner(List<EnemyInstance> enemies, String summonerId) {
    final at = enemies.indexWhere((e) => e.id == summonerId);
    final left = [
      for (var i = 0; i < at; i++)
        if (enemies[i].summonerId == summonerId) i,
    ];
    final right = [
      for (var i = at + 1; i < enemies.length; i++)
        if (enemies[i].summonerId == summonerId) i,
    ];
    return right.length <= left.length
        ? (right.isEmpty ? at : right.last) + 1
        : (left.isEmpty ? at : left.first);
  }
```

  L'ouverture (`:144-166`) : `boardEntrants(const [], allEnemyInstances)` ; `enemies: PackRules.refresh(activeEnemies)` ; `scale: CombatScale(enemyLevel: enemyLevel, act: act, isBoss: isBoss, isElite: isElite)`. `cleanDeadEnemies` (`:428-475`) :

```dart
  /// Nettoie les morts : un ennemi libre est vaincu et fêté ; un invoqué,
  /// orphelin compris, part sans rien rapporter ni déclencher (spec §5.4,
  /// invariant 5, A25) — l'exclusion se lit ici et nulle part ailleurs.
  /// Puis la réserve avance, la meute se recompte, la victoire attend que
  /// plateau et réserve soient vides, invoqués compris (invariant 2).
  void cleanDeadEnemies() {
    final runController = ref.read(runProvider.notifier);
    final List<EnemyInstance> remainingEnemies = [];
    final List<EnemyInstance> defeated = [];
    var anyDead = false;

    for (final enemy in state.enemies) {
      if (enemy.stats.currentPv > 0) {
        remainingEnemies.add(enemy);
        continue;
      }
      anyDead = true;
      if (enemy.summonerId != null) continue;
      defeated.add(enemy);
      runController.onEnemyKilled();
    }
    if (!anyDead) return;

    // La file avance tant que sa tête tient sur le plateau restant (A5, A18).
    final List<EnemyInstance> nextPending = List.from(state.pendingEnemies);
    final entering =
        EncounterSystem.boardEntrants(remainingEnemies, nextPending);
    for (final incoming in nextPending.sublist(0, entering)) {
      remainingEnemies.add(rollIntent(incoming));
    }
    nextPending.removeRange(0, entering);

    String? nextSelected = state.selectedEnemyId;
    if (nextSelected != null &&
        !remainingEnemies.any((e) => e.id == nextSelected)) {
      nextSelected = null;
    }

    final bool isCombatEnded = remainingEnemies.isEmpty && nextPending.isEmpty;

    state = state.copyWith(
      enemies: PackRules.refresh(remainingEnemies),
      pendingEnemies: nextPending,
      defeatedEnemies: [...state.defeatedEnemies, ...defeated],
      selectedEnemyId: nextSelected,
      clearSelectedEnemy: nextSelected == null,
      isCombatEnded: isCombatEnded,
      isVictory: isCombatEnded,
    );
  }
```

- [ ] **Step 9 : la phase.** `turn_phase_manager.dart` : `_isCombatOver` (`:27-28`) disparaît, ses lecteurs lisent `controller.isCombatOver`. `enemyActions` (`:216-227`) écrit les acteurs au premier pas, juste après avoir figé `ids` :

```dart
    controller.updateState(
      controller.currentState.copyWith(phaseActorIds: ids),
    );
```

  `endEnemyTurn` (`:163-177`) :

```dart
  /// Fin de la phase ennemie : sa fermeture (spec P-53, A9), puis le tirage
  /// des seuls acteurs de la phase — un invoqué ou un entrant venu après le
  /// premier pas garde le pas que son entrée lui a donné (A21, B173) ; sans
  /// phase jouée (`phaseActorIds` nul), tous tirent. Sans effet sur un combat
  /// fini.
  void endEnemyTurn() {
    if (controller.isCombatOver) return;
    _closePhase(endsPlayerTurn: false);
    final current = controller.currentState;
    final actors = current.phaseActorIds?.toSet();
    controller.updateState(
      current.copyWith(
        enemies: [
          for (final enemy in current.enemies)
            if (actors == null || actors.contains(enemy.id))
              controller.rollIntent(enemy)
            else
              enemy,
        ],
        turnPhase: TurnPhase.player,
        turnCount: current.turnCount + 1,
        clearPhaseActorIds: true,
      ),
    );
  }
```

  `SummonStrategy` (registre : `'summon'`) appelle `cast.combat.summon(cast.casterId)` `effect.effect.value` fois, et s'arrête au premier refus. `DebugActions.spawnEnemy` (`:229-252`) écrit `PackRules.refresh(…)` ; son plafond de six reste. **Mesure (re-mesure, A21)** : `flutter test` entier — si un test existant rougit parce qu'un entrant n'est plus re-tiré, il s'explique par A21 et le rapport le nomme.

- [ ] **Step 10 : les lecteurs.** `IntentKind.summon` ; `IntentPips.visuals` : `(Icons.group_add, Color(0xFFE040FB))` ; `compactValue` : `'+$value'` (inchangé) ; libellés `intentSummon(value)`, `intentNameSummon` ; `summonOf` rend `(name: link.enemy.getName(locale), current: enemy.livingSummons, max: link.max)` pour un ennemi à invocation, nul sinon ; `explanation` → `intentSummonExplanation(enemyName, summon.name, summon.current, summon.max, value)` ; `_sentence` → `sheetIntentSummon(…)` ; `IntentTooltip` (`intent_tooltip.dart:85-91`) et `EnemySheetView.of` passent `summonOf(enemy, locale)`. ARB : `intentNameSummon`, `intentSummon`, `intentSummonExplanation`, `sheetIntentSummon` ; le français de l'explication porte `{value, plural, =1{un {summoned}} other{{value} {summoned}}}` (spec §6.6), l'anglais le texte de la spec tel quel (signalé, D-table) ; `flutter gen-l10n`.

- [ ] **Step 11 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2402: All tests passed!` ; `git grep -n "runController.onEnemyKilled()" -- lib` → une seule ligne, dans `cleanDeadEnemies`.

- [ ] **Step 12 : commit.** `feat(bestiaire): l invocation, son empreinte, son prix et ses invariants` + `Co-Authored-By`.

---

### Task 5: L'ordre de l'arc — *tâche à risque*

L'invariant 6 de spec §5.4 : l'ordre des cartes de Flame est celui de `state.enemies`, après chaque invocation, mort ou entrée. `StateSyncSystem` ajoute aujourd'hui en fin de liste (`state_sync_system.dart:174`).

**Files :**
- Modify : `lib/game/systems/arc_layout.dart` ; `lib/game/systems/state_sync_system.dart:102-182`
- Test : `test/unit/arc_layout_test.dart`

**Interfaces :**
- Produces : `List<String> arcOrder(List<String> cardIds, List<String> stateIds, Set<String> pendingDeathIds)` (premier niveau, `arc_layout.dart`).

**Trous confiés à cette tâche :** « l'ordre de Flame » (réordonné avant `repositionEnemies`, `:182`, sur chaque mise à jour).

- [ ] **Step 1 : les tests rouges.** `test/unit/arc_layout_test.dart`, groupe `L ordre de l arc (P-05 vague 5)` (3) :
  1. `arcOrder : un invoque insere au milieu de l etat l est aussi dans l arc` — cartes `['a', 's', 'b', 'r']`, état `['a', 's', 'r', 'b']` → `['a', 's', 'r', 'b']`.
  2. `arcOrder : une carte mourante garde son rang, les vivantes suivent l etat` — cartes `['a', 'x', 's', 'r']`, `x` mourante, état `['a', 'r', 's']` → `['a', 'x', 'r', 's']`.
  3. `arcOrder : un etat inchange rend la liste telle quelle` — égale à `cardIds`.

- [ ] **Step 2 : faire rougir.** `flutter test test/unit/arc_layout_test.dart` → échec de compilation sur `arcOrder`, rien d'autre.

- [ ] **Step 3 : la fonction.**

```dart
/// L'ordre des cartes d'ennemis sur l'arc (spec P-05 vague 5, §5.4,
/// invariant 6) : une carte mourante garde son rang le temps de sa mort ; les
/// autres rangs se remplissent dans l'ordre de l'état. [cardIds] contient
/// chaque id de [stateIds], plus les mourantes.
List<String> arcOrder(
  List<String> cardIds,
  List<String> stateIds,
  Set<String> pendingDeathIds,
) {
  final living = stateIds.iterator;
  return [
    for (final id in cardIds)
      if (pendingDeathIds.contains(id)) id else (living..moveNext()).current,
  ];
}
```

- [ ] **Step 4 : l'application.** Dans `_applyCombatState`, après l'étape 2 (la boucle des apparitions, `:149-177`) et avant l'étape 3 : l'ordre voulu est `arcOrder` des ids de `game.enemyCards`, des ids de `state.enemies` et des ids des cartes `isPendingDeath` ; s'il diffère de l'ordre courant, `game.enemyCards` est trié sur lui et `listChanged = true`, si bien que `repositionEnemies` (`:182`, qui suit l'ordre de la liste, `layout_system.dart:51-82`) fait glisser les voisins (B174).

- [ ] **Step 5 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2405: All tests passed!`.

- [ ] **Step 6 : commit.** `feat(bestiaire): l arc suit l ordre de l etat` + `Co-Authored-By`.

---

### Task 6: La meute

**Files :**
- Modify : `lib/models/enemy_trait.dart` ; `lib/models/data/enemy_data.dart` ; `lib/game/systems/pack_rules.dart` ; `lib/models/enemy_instance.dart` ; `lib/game/systems/encounter_system.dart` ; `lib/game/controllers/combat_controller.dart` (`summon`) ; `lib/game/systems/status_readout.dart:196-232` ; `lib/ui/widgets/hud/enemy_sheet_view.dart:78`, `:91-99` ; `lib/game/components/entities/enemy_card.dart:224` ; `lib/game/components/entities/combat_entity.dart:573-584` ; `lib/game/services/debug_actions.dart:258-277` ; `lib/ui/widgets/debug/tabs/debug_combat_tab.dart:129-147` ; ARB
- Create : `test/unit/pack_rules_test.dart`
- Test : `test/unit/enemy_trait_test.dart`, `test/unit/status_readout_test.dart`, `test/unit/enemy_sheet_view_test.dart`, `test/unit/debug_actions_test.dart`, `test/unit/enemy_intent_test.dart`, `test/encounter_system_test.dart`, `test/unit/combat_state_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart`

**Interfaces :**
- Produces :
  - `enum TraitKind { dodge, riposte, pack }` ; `sealed class ChanceTrait extends EnemyTrait` (`int get chance`, `ChanceTrait withChance(int)`) ; `DodgeTrait` et `RiposteTrait` l'étendent ; `class PackTrait extends EnemyTrait { final int value; }` ; `enum PackRole { leader, member, orphan }` (`enemy_trait.dart`). `EnemyTrait` ne porte plus `chance`.
  - `EnemyInstance.auraMight` (`int`, 0), `EnemyInstance.packRole` (`PackRole?`), `EnemyInstance.effectiveMight` (`stats.effectiveMight + auraMight`) ; `effectiveEffect` lit l'aura (A2 : `+ aura` aux deux termes).
  - `PackRules.packOf(EnemyData) → PackTrait?` ; `PackRules.auraOf(EnemyInstance, Iterable<EnemyInstance>) → int` ; `PackRules.roleOf(EnemyInstance) → PackRole?` (D12) ; `PackRules.isPackLeader(EnemyData) → bool` (`summon != null && packOf(data) != null`) ; `refresh` pose aussi `auraMight` et `packRole`.
  - `StatusReadout.ofTraits(EnemyInstance enemy, ChargeCatalog charges, AppLocalizations l10n, String locale)` ; `StatusReadout.ofSummoned(EnemyInstance, AppLocalizations) → List<StatusReadout>` (vide hors invoqué ; dans la fiche seulement).
  - `EnemyInstance.toJson` écrit `auraMight` et `packRole` (son `name`), `fromJson` les relit (spec §8).

**Trous confiés à cette tâche :** Review Focus 4 ; « `EnemyTrait.chance` descend » ; « le rôle de meute par défaut » ; « les lecteurs lisent l'instance » (`ofTraits`, le rôle de la fiche, `hasLength(enemy.traits.length)` face à « Invoqué ») ; « les copies d'`EnemyData` » (`withTraits` sur un invoqué ajoute `pack`) ; le second chef de meute (§5.4, `tient`) ; « les listes exactes » (genres de trait + `pack`).

- [ ] **Step 1 : les tests rouges.** `alphaTest` rejoint les fixtures.
  `test/unit/enemy_trait_test.dart` (4) :
  1. `pack : value entier >= 1, lu` — `{type: pack, value: 1}` → `PackTrait`, `value 1`, `kind == TraitKind.pack`.
  2. `pack : chance ou effects refuses ; value absente, sous 1, ou hors de pack, refusee` — messages ``"`pack` refuse `chance` et `effects`"``, ``"`pack` exige `value`, au moins 1"``, ``"`value` ne se lit que sur `pack`"``.
  3. `pack : aller-retour JSON` — `EnemyTrait.fromJson(t.toJson()).toJson()` égal à `t.toJson()` (`EnemyTrait` n'a pas d'`==`).
  4. `seuls les traits a chance en portent une : ChanceTrait` — `DodgeTrait` et `RiposteTrait` sont des `ChanceTrait`, `PackTrait` non ; `fromJson` d'une esquive sans `chance` refusé, comme aujourd'hui.

  `test/unit/pack_rules_test.dart` (12) — instances par `instance(…)`, acte 1, puis `PackRules.refresh` :
  5. `auraOf : l invocateur au trait, value x invoques vivants` — alpha seul 0 ; un rat 1 ; deux rats 2.
  6. `auraOf : l invoque au trait, value tant que l invocateur vit, 0 orphelin` — 1, puis 0 sans l'alpha.
  7. `auraOf : sans trait, 0 ; un ennemi libre n a pas de role` — `ratTest` libre : aura 0, `packRole` nul.
  8. `effectiveEffect a l acte 1 : orphelin 3, alpha seul 6, membre 4, alpha et deux rats 8` (spec, Review Focus) ; et, pour un membre (base 3, aura 1), deux valeurs qui diffèrent de la base, pour que l'aura tienne dans les deux termes : une attaque 6 → **7** (le bonus), une attaque 1 → **4** (le plancher).
  9. `roleOf par defaut, sans refresh : chef si data.summon, sinon orphelin` — `alphaTest` sans `refresh` → `leader` ; un rat au trait sans `refresh` → `orphan`.
  10. `l invoque recoit pack en plus de ses traits` — un invoqué de test à esquive, invoqué par l'alpha → ses traits `[DodgeTrait, PackTrait(1)]`.
  11. `refresh a l ouverture` — `initializeCombat` d'un alpha → `packRole leader`, aura 0.
  12. `refresh a la mort : l alpha tombe, ses rats a +0 et 3` — `orphan`, aura 0, `effectiveIntent` 3.
  13. `refresh a l invocation` — après `summon`, alpha aura 1, rat `member` aura 1.
  14. `refresh par spawnEnemy` — `DebugActions.spawnEnemy` d'un alpha → `leader`.
  15. `un second chef de meute n entre pas tant que le premier vit, entre apres` — `fitsOnBoard([alpha], alpha2)` faux même avec la place ; `boardEntrants` en réserve : il entre à la mort du premier.
  16. `+6 une fois : l alpha au trait et a l invocation coute 78,5` — `closeTo(78.5, 0.01)` (spec §4.7).

  Lecteurs (4) :
  17. `ofTraits sur l instance : patte +2, +1, +0, ton trait, hints par role FR et EN` (`status_readout_test.dart`) — l'alpha à deux rats : « 🐾 », « +2 », ton des traits, titre « Meute +2 », hint `traitPackLeaderHint` (« +1 Puissance par invoqué vivant (2 sur 2). … ») ; un rat : « +1 », `traitPackMemberHint` ; un orphelin : « +0 », `traitPackOrphanHint` (spec §6.4, §6.6).
  18. `ofTraits : un rat libre sans trait n a pas d entree` (`status_readout_test.dart`).
  19. `la fiche : Puissance meute comprise, Meute puis Invoque, FR et EN` (`enemy_sheet_view_test.dart`) — rat d'un alpha à deux rats : `might` « Puissance 4 » / « Might 4 » (`sheetMight` de `effectiveMight`, `app_fr.arb:379`) ; `traits` = l'entrée de meute puis « 🔗 Invoqué — Ne rapporte ni XP ni or, … » (`sheetSummonedTitle`, `sheetSummonedHint`).
  20. `Invoque n est pas dans ofTraits : traits.length + 1 dans la fiche d un invoque` (`enemy_sheet_view_test.dart`).

  `test/unit/debug_actions_test.dart` (2) :
  21. `setTraitChance(null) sur un rat invoque garde pack et relance la meute` — traits du rat `[PackTrait(1)]`, `packRole member`, aura 1.
  22. `setTraitChance force la chance sans toucher pack ; aucun trait a chance, rien` — un invoqué à esquive : `setTraitChance(id, 100)` → esquive 100, `pack` intact ; sur l'alpha → instance inchangée.

  **Réécrits sans changer le compte** : `enemy_intent_test.dart:781-816` (`ofTraits` et la fiche des ennemis livrés) passe l'instance à `ofTraits` ; ses `hasLength(enemy.traits.length)` restent ; les tests qui lisent `trait.chance` sur un `EnemyTrait` le lisent sur `ChanceTrait` ; `status_readout_test.dart:383-420` (`ofTraits` en `:384`, `:386`, `:415`, `:416`) passe l'instance ; `enemy_trait_test.dart:108` (le préfixe des clés admises) : `value` s'ajoute **en fin** de `_admittedKeys` ; `entity_descriptor_test.dart:521-540`, genres de trait `['dodge', 'riposte', 'pack']` ; le test 28 de la Task 4 (`combat_state_test.dart`) est rebâti sur `alphaTest` et un rat qu'il a invoqué — `instance(ratTest.withTraits([PackTrait(1)]), summonerId: <id de l'alpha>)`, le `pack` que `summon` donne à l'invoqué (Step 4), le fichier n'ayant pas de contrôleur —, puis `PackRules.refresh([alpha, rat])` : après l'aller-retour, l'alpha a `auraMight == 1` et `packRole == PackRole.leader`, le rat `auraMight == 1` et `packRole == PackRole.member` (des valeurs que les défauts de `fromJson`, 0 et nul, ne rendent pas).

- [ ] **Step 2 : faire rougir.** `flutter test` sur les neuf fichiers (les huit de « Test » et `pack_rules_test.dart`) → échec de compilation sur `PackTrait`, `ChanceTrait`, `auraMight`, `PackRole`, `ofSummoned` et la signature neuve d'`ofTraits` ; rien d'autre.

- [ ] **Step 3 : le modèle.** `enemy_trait.dart` : la hiérarchie des Interfaces ; `fromJson` exige `chance` sur `dodge` et `riposte` seuls, lit `pack` et ses refus (test 2). `combat_entity.dart:573-584` : le `switch` exhaustif sur `TraitKind` gagne `TraitKind.pack => …` qui ne produit aucun texte, commenté : « la meute n'écrit jamais dans le journal des traits ». Le debug et l'éditeur lisent `chance` sur `ChanceTrait` ; `EnemyTraitRules` ne change pas (il trie déjà par type, `enemy_trait_rules.dart:12`). `EnemyInstance` écrit et relit `auraMight` et `packRole`.

- [ ] **Step 4 : la meute.** `PackRules.auraOf` (spec §5.5) : `value × invoqués vivants` pour l'invocateur au trait, `value` pour l'invoqué au trait dont l'invocateur est sur `board`, 0 sinon ; `refresh` pose `livingSummons`, `auraMight` et `packRole` (`leader` pour un invocateur au trait, `member` ou `orphan` pour un invoqué au trait, nul sinon). `CombatController.summon` passe à `scaledEnemy` la donnée `link.enemy.withTraits([...link.enemy.traits, pack])` quand `PackRules.packOf(summoner.data)` n'est pas nul. `EncounterSystem.fitsOnBoard` refuse un `incoming` chef de meute (`isPackLeader`) tant qu'un chef vit sur `board`.

- [ ] **Step 5 : les lecteurs.** `ofTraits(EnemyInstance …)` : pour un `PackTrait`, l'entrée 🐾 « +`auraMight` », ton des traits, titre `traitPackTitle(auraMight)`, hint selon `PackRules.roleOf` (`traitPackLeaderHint(value, livingSummons, max)`, `traitPackMemberHint(value)`, `traitPackOrphanHint`) ; les autres traits comme aujourd'hui. `ofSummoned` : l'entrée 🔗 `sheetSummonedTitle` / `sheetSummonedHint` pour un invoqué. `EnemySheetView.of` : `might: l10n.sheetMight(enemy.effectiveMight)` ; `traits` = `ofTraits(enemy, …)` puis `ofSummoned(enemy, l10n)` ; `EnemyCard._refreshStatuses` (`:224`) passe l'instance. ARB : `traitPackTitle`, `traitPackLeaderHint`, `traitPackMemberHint`, `traitPackOrphanHint`, `sheetSummonedTitle`, `sheetSummonedHint` (spec §6.6) ; `flutter gen-l10n`.

- [ ] **Step 6 : le debug.** `setTraitChance` (`debug_actions.dart:258-277`) ne force que les `ChanceTrait` ; sa branche `null` (`:270-274`) rend la donnée du registre **plus** le `pack` reçu (`withTraits([...registre.traits, if (reçu) pack])`) ; puis `PackRules.refresh`. L'onglet (`debug_combat_tab.dart:129-147`) ne montre ses boutons que si `traits.whereType<ChanceTrait>()` n'est pas vide.

- [ ] **Step 7 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2427: All tests passed!`.

- [ ] **Step 8 : commit.** `feat(bestiaire): la meute, sa Puissance et son role` + `Co-Authored-By`.

---

### Task 7: Le choix d'intention

**Files :**
- Modify : `lib/models/enemy_intent.dart` ; `lib/models/data/enemy_data.dart` ; `lib/models/enemy_instance.dart` (`effectiveIntent` garde `weight` et `when`) ; `lib/game/controllers/combat_controller.dart` (`rollIntent` `:489-496`, l'ouverture, `cleanDeadEnemies`, `summon`, provider) ; `lib/game/controllers/combat/turn_phase_manager.dart` (`endEnemyTurn`) ; `lib/game/systems/pack_rules.dart` ; `lib/services/content_editor/entity_descriptor.dart:704-724`
- Test : `test/unit/enemy_intent_test.dart`, `test/unit/combat_controller_test.dart`, `test/unit/combat_state_test.dart`, `test/unit/content_editor/entity_descriptor_test.dart`

**Interfaces :**
- Produces : `enum IntentCondition { canSummon }` (écrit `can_summon`) ; `enum IntentMode { cycle, weighted, conditional }` ; `EnemyIntent(List<EnemyEffect> effects, {int? weight, IntentCondition? when})` ; `EnemyIntent.toJson` écrit `weight` et `when` ; `EnemyInstance.effectiveIntent` les garde ; `EnemyData.intentMode` ; `final intentRandomProvider = Provider<Random>((ref) => Random());` ; `CombatController.rollIntent(EnemyInstance enemy, {Iterable<EnemyInstance>? board})` ; `PackRules.canSummon(EnemyInstance enemy, Iterable<EnemyInstance> board) → bool`.

**Trous confiés à cette tâche :** Review Focus 5 (sa part) ; « la condition » (ne lit que `state.enemies`, B166) ; « le dé » ; « `can_summon` d'un second alpha » (par `summonerId`, et la garde des six, A27) ; « B171 » ; « un alpha gelé » (B144) ; « `enemy_intent_test.dart:282-290` » ; « les listes exactes » (`intents[].when`).

- [ ] **Step 1 : les tests rouges.**
  `test/unit/enemy_intent_test.dart` (4) :
  1. `weight : entier >= 1, sur toutes les intentions ou aucune` — `weight: 0`, `weight: 1.5` refusés (``"`weight` est un entier, au moins 1"``) ; deux intentions dont une seule pondérée → ``refusal("`weight` est sur toutes les intentions, ou sur aucune")``.
  2. `when : can_summon seule, jamais sur la derniere, seulement avec un summon` — `when: 'hp_low'` → ``"condition `hp_low` inconnue — admise : `can_summon`"`` ; `when` sur la dernière → ``"la dernière intention n'a pas de `when` : elle est le repli"`` ; `can_summon` sur une intention sans `summon` → ``"`can_summon` ne se lit que sur une intention qui invoque"``.
  3. `weight et when sur un meme ennemi : refuses` — ``"`weight` et `when` ne vont pas sur un même ennemi"``.
  4. `intentMode : cycle, tirage, condition` — sans clé → `cycle` ; `weight` → `weighted` ; `when` → `conditional`. Et `clé name refusée` (`:282-290`) reste vert.

  `test/unit/combat_controller_test.dart`, groupe `Le choix d intention (P-05 vague 5)` (11) — `ProviderContainer(overrides: [intentRandomProvider.overrideWithValue(…)])` :
  5. `pondere sur graine : la suite exacte` — `wolfTest`, poids `[2, 1]` ; `ScriptedRandom` (`test/unit/scripted_random.dart:12`) rendant `0, 1, 2, 0` → les intentions `same(…)` à `wolfTest.intents[i]` pour `i` dans `[0, 0, 1, 0]` (morsures, morsures, croc, morsures).
  6. `pondere : frequences 2/3 et 1/3 sur 3000 tirages` — `Random(42)` → Morsures dans `[0.63, 0.70]`.
  7. `cycle inchange : le pas suivant, modulo` — un ennemi en cycle de deux pas : 0, 1, 0.
  8. `condition a l ouverture : l invocateur entre en annoncant l invocation` — `initializeCombat` d'un pool `[alphaTest]` → `currentIntent` est l'invocation.
  9. `condition en fin de phase : deux invoques vivants, il mord` — alpha à deux rats ; `endEnemyTurn` → la morsure.
  10. `B171 : un invoque tue au tour du heros ne retire pas l intention annoncee` — alpha à deux rats annonçant la morsure ; un rat meurt (`cleanDeadEnemies`) → toujours la morsure.
  11. `condition apres une mort en phase : l entrant de la reserve tire sur le plateau restant` — un alpha en réserve entre → il annonce l'invocation.
  12. `can_summon d un second invocateur ne compte pas les orphelins du premier` — deux orphelins du premier sur le plateau, le second sans invoqué → invocation.
  13. `can_summon lit la garde des six ennemis` — six ennemis, l'alpha à un rat → la morsure.
  14. `la condition ne lit ni l armure ni les statuts du heros` — même plateau, héros à 0 ou 30 d'armure, sous Faiblesse ou non → même intention.
  15. `B144 : un invocateur gele n invoque pas, sa meute compte, il tire en fin de phase` — alpha au gel rompu (`skipsAction`) annonçant l'invocation : la phase ne crée aucun rat, son aura reste, `endEnemyTurn` lui tire une intention.

  `test/unit/combat_state_test.dart` (3) : 16. `l aller-retour d une instance en cycle` ; 17. `l aller-retour d une instance ponderee` ; 18. `l aller-retour d une instance conditionnelle` — après `EnemyInstance.fromJson(toJson())` : `data.intentMode` égal ; les `toJson()` de chaque intention et de `currentIntent` égaux, `weight` et `when` compris (`EnemyIntent` n'a pas d'`==`).

  **Réécrit sans changer le compte** : `entity_descriptor_test.dart:521-540`, `enumKeys` gagne `intents[].when: ['can_summon']`.

- [ ] **Step 2 : faire rougir.** `flutter test` sur les quatre fichiers → échec de compilation sur `weight`, `IntentCondition`, `intentMode`, `intentRandomProvider` ; rien d'autre.

- [ ] **Step 3 : le format.** `EnemyIntent.fromJson` admet `effects`, `weight`, `when` (`:27-33`) ; `EnemyData.fromJson` lit `intentMode` et refuse les mélanges (spec §4.5, tests 1 à 3) ; l'éditeur ajoute `intents[].when` à ses `enumKeys` (`entity_descriptor.dart:704-724`).

- [ ] **Step 4 : le tirage.** `rollIntent(enemy, {board})` (`board ?? state.enemies`) : `cycle` — inchangé ; `weighted` — un seul `ref.read(intentRandomProvider).nextInt(somme)`, l'intention dont l'intervalle cumulé, dans l'ordre du fichier, le contient (D14), `intentStep` inchangé ; `conditional` — la première dont `when` tient (`PackRules.canSummon` : `data.summon != null && hasRoomToSummon(enemy, board)` — une seule règle de place, celle de l'invocation), sinon la dernière. Les appelants passent leur plateau : l'ouverture ses entrants, `cleanDeadEnemies` le plateau restant, `summon` le plateau courant, `endEnemyTurn` `current.enemies`.

- [ ] **Step 5 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2445: All tests passed!` ; `git grep -n "Random()" -- lib/game/controllers/combat_controller.dart` → la seule ligne d'`intentRandomProvider`.

- [ ] **Step 6 : commit.** `feat(bestiaire): le choix d intention, au tirage ou sous condition` + `Co-Authored-By`.

---

### Task 8: Les noms, les pluriels et la règle de la fiche

**Files :**
- Modify : `lib/models/enemy_intent.dart` ; `lib/models/data/enemy_data.dart` ; `lib/models/enemy_instance.dart` (`_dataJson`) ; `lib/services/game_data_service.dart` (`resolveSummons`) ; `lib/ui/widgets/hud/enemy_sheet_view.dart` ; `lib/ui/widgets/hud/enemy_sheet_panel.dart:194` ; ARB
- Test : `test/unit/enemy_intent_test.dart`, `test/unit/summon_test.dart`, `test/unit/enemy_sheet_view_test.dart`, `test/unit/combat_state_test.dart`

**Interfaces :**
- Produces : `EnemyIntent.nameFr`, `nameEn` (`String?`), `String? nameOf(String locale)` ; `EnemyData.namePluralFr`, `namePluralEn` (`String?`), `String? pluralName(String locale)`, gardés par la copie privée ; `EnemySheetView.intentRule` (`String?`).

**Trous confiés à cette tâche :** « la règle de la fiche » (valeurs effectives, alpha à deux rats « Morsure 8 », Loup à un acte haut ; repli sur le libellé du genre) ; « `flutter gen-l10n` » (pluriels ICU au milieu de la phrase) ; « les copies d'`EnemyData` » (le pluriel) ; la faute du registre du pluriel (§4.5).

- [ ] **Step 1 : les tests rouges.**
  `test/unit/enemy_intent_test.dart` (2) :
  1. `name_fr et name_en d une intention : ensemble, non vides` — l'un sans l'autre, ou vide → ``refusal("`name_fr` et `name_en` vont ensemble, non vides")``.
  2. `name_plural_fr et name_plural_en a la racine : ensemble, non vides ; gardes par les copies` — l'un sans l'autre, ou vide → ``refusal("`name_plural_fr` et `name_plural_en` vont ensemble, non vides")`` ; `withTraits` et `withSummon` gardent les deux.

  `test/unit/summon_test.dart` (1) : 3. `l invoque d une intention can_summon sans pluriel : faute du registre` — `resolveSummons` → une faute nommant l'invoqué et `name_plural_fr`.

  `test/unit/enemy_sheet_view_test.dart` (6) — le Loup de test nommé (« Morsures » / « Bites », « Croc » / « Fang ») ; l'alpha de test conditionnel, sa morsure nommée « Morsure » / « Bite », `ratTest` aux pluriels « rats » / « rats » :
  4. `regle ponderee : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3), FR et EN` — « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3). » / « Picks at random: Bites 3×2 (2 in 3) or Fang 9 (1 in 3). »
  5. `regle ponderee a un acte haut : valeurs effectives` — Puissance de combat 12 → « Morsures 6×2 … Croc 18 ».
  6. `regle conditionnelle : Morsure 6 seul, Morsure 8 avec deux rats, FR et EN` — « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » ; avec deux rats, « … Morsure 8. » ; « Summons while it has fewer than two rats; otherwise, Bite 6. ».
  7. `une option sans nom retombe sur le libelle de son genre` — Croc sans nom → « … ou Attaque : 9 (1 sur 3). ».
  8. `un ennemi en cycle n a pas de regle` — `intentRule` nul.
  9. `regle : le pluriel ICU au milieu de la phrase` — `sheetIntentRuleConditional` à `max` 3 → « moins de trois rats », à 4 → « moins de 4 rats » ; `intentRuleOptionFirst` à `weight` 1 → « (1 chance sur 3) ».

  `test/unit/combat_state_test.dart` (1) : 10. `l aller-retour garde les noms et les pluriels`.

- [ ] **Step 2 : faire rougir.** `flutter test` sur les quatre fichiers → échec de compilation sur `nameFr`, `namePluralFr`, `intentRule` ; rien d'autre.

- [ ] **Step 3 : le format et le registre.** `EnemyIntent.fromJson` admet `name_fr`, `name_en` (refus du test 1) ; `toJson` les écrit. `EnemyData.fromJson` lit `name_plural_fr`, `name_plural_en` (refus du test 2) ; `_dataJson` les écrit. `resolveSummons` lève, avec les autres, l'invoqué d'une intention `can_summon` sans pluriel. Ces clés ne sont pas des `bilingualBases` (`entity_descriptor.dart:696`).

- [ ] **Step 4 : la règle (A29, B180).** `EnemySheetView.of` calcule `intentRule` : nul en `cycle` ; sinon, pour chaque intention de `data.intents`, son libellé `{label}` = « `nameOf(locale)` `compactValue(effectiveEffect(lead))` » si elle porte un nom, sinon le libellé de son genre à la valeur effective (`IntentTexts.label`) ; `weighted` → `sheetIntentRuleWeighted(options)`, la première option par `intentRuleOptionFirst(label, weight, total)`, les autres par `intentRuleOption`, jointes par « ` ${intentRuleOr} ` » (signalé, D-table) ; `conditional` → `sheetIntentRuleConditional(max, summonedPlural, label de la dernière)`. `enemy_sheet_panel.dart` la dessine sous la phrase de l'intention (`:194`) quand elle n'est pas nulle. ARB : `sheetIntentRuleWeighted`, `intentRuleOptionFirst`, `intentRuleOption`, `intentRuleOr`, `sheetIntentRuleConditional`, textes exacts de spec §6.6 ; `flutter gen-l10n`.

- [ ] **Step 5 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → `+2455: All tests passed!`.

- [ ] **Step 6 : commit.** `feat(bestiaire): les noms des intentions et la regle de la fiche` + `Co-Authored-By`.

---

### Task 9: La vérification finale

Aucun code ; un correctif éventuel retourne à la tâche qui possède le fichier, puis ces contrôles se rejouent. **Chaque commande qui lit `$BASE` commence, dans le même appel de shell, par `BASE=4342262e;`** (Task 1, Step 0, donne la commande qui le retrouve s'il a changé).

- [ ] **Step 1 : l'analyse et la suite.** `dart analyze` → `No issues found!` ; `flutter test` → `+2455: All tests passed!`.
- [ ] **Step 2 : l'invariant de la partie 1.** `git diff --stat $BASE -- assets/data` → vide ; `git diff --stat $BASE -- pubspec.yaml site` → vide ; `dart run tool/sync_assets.dart --check` → passe ; aucun test d'écran neuf : `git diff $BASE -- test | grep -c '^+.*testWidgets(' || true` → `0`.
- [ ] **Step 3 : le filet ne bouge que par B167.** La commande de normalisation de la Task 1, Step 7 → vide.
- [ ] **Step 4 : une seule exclusion, un seul dé, une seule règle du plateau.** `git grep -n "runController.onEnemyKilled()" -- lib` → une ligne, dans `cleanDeadEnemies` ; `git grep -n "Random()" -- lib/game/controllers/combat_controller.dart` → une ligne, `intentRandomProvider` ; `git grep -n "\.place\b" -- lib` → hors des `.place(` de Flame (`hero_card.dart`, `layout_system.dart`), seulement `enemy_data.dart`, `enemy_instance.dart` (`_dataJson`) et, dans `encounter_system.dart`, `footprint` et le `× place` de `calculateCombatRating` — ni `fitsOnBoard` ni la composition ne lisent plus `place` seuls (A18) ; `git grep -nE "enemies\.length (<|>=) " -- lib` → seulement `debug_actions.dart` et `debug_combat_tab.dart`, contre `maxEnemiesOnBoard`, comme le 04/12.
- [ ] **Step 5 : aucune assertion hors du périmètre ne bouge.** `for f in $(git diff --name-only $BASE -- test); do git diff $BASE -- "$f" | grep -q '^-.*expect(' && echo "$f"; done` → au plus les fichiers que les tâches nomment « réécrits » : `charge_rules_test.dart`, `effect_resolver_test.dart`, `status_source_test.dart`, `stat_gains_characterization_test.dart`, `passives_berserker_test.dart`, `tranche_3_cards_test.dart`, `enemy_phase_characterization_test.dart`, `enemy_intent_test.dart`, `test/encounter_system_test.dart`, `entity_descriptor_test.dart`, `passives_mage_test.dart`, `passive_triggers_test.dart`, `status_readout_test.dart`, `enemy_trait_test.dart`, les fichiers où un test ne change que d'appel (`ofTraits` sur l'instance, `ChanceTrait`), plus les fichiers nommés par les rapports des Tasks 1 et 4 sous B167, B168, A11 ou A21.
- [ ] **Step 6 : l'arbre propre.** `git status --short` ne montre ni `pubspec.lock`, ni les fichiers régénérés de `macos/`, `linux/`, `windows/` (restaurés par `git restore` s'ils paraissent), ni `docs/.obsidian/workspace.json`. Rien à commiter : la tâche ne fait pas de commit.

---

## Pour le plan de la partie 2

Les points de spec §9, §10 et « Pour le Review Focus du plan » qui ne se vérifient que sur les vraies données :

- les sept sprites exportés, `dart run tool/sync_assets.dart`, puis les six dossiers neufs (`rat_alpha`, `zombie_enrage`, `loup_ombres`, `voleur_cryptes`, `golem_argile`, `harpie`) et le `squelette/` repris (son `enemy.json`, ses deux images) ; les deux clés de pluriel du Rat (P1) ; les noms d'intention du Loup et de la morsure de l'alpha (P1) ;
- le Squelette : prix 53,1 → 59,1, `carriesEffect` vrai (A35) ; ses traces du filet ré-enregistrées (`enemy_phase_characterization_test.dart:355-393`, `:664-702`), chaque ligne par B179 et A35 seuls ; son cycle exact (`enemy_intent_test.dart:381-388`) ;
- `enemy_intent_test.dart:829-849`, les deux ensembles de garde (traits : + `rat_alpha` ; deux effets : + `squelette`, `zombie_enrage`, `harpie`) ; l'entrée 🐾 de l'alpha livré face à `hasLength(enemy.traits.length)` (`:794-815`), que le rôle par défaut (D12) tient ;
- `test/encounter_system_test.dart:648-657` (les ennemis d'aujourd'hui), `:659-685` (B130 sur les dix-sept, l'Orc et le Squelette exceptés ; le prix de l'alpha par son invocation résolue au registre), `:767` (`carriesEffect`) ; les prix de spec §4.7 ;
- `test/unit/real_bundle_load_test.dart:129` → 17 ennemis ; un `enemyId` inconnu et un invoqué qui invoque levés ensemble, sur le registre réel ;
- le contrôle strict des sept sprites (`_spriteFaults` sans tolérance, un test neuf), re-mesuré sur les vrais exports après avoir vidé `build/unit_test_assets` — surtout pour le sprite remplacé du Squelette ;
- la ligne « parcours » : chaque intention et chaque trait des ennemis livrés lus par tous leurs lecteurs, l'aller-retour de l'éditeur à l'identique, clés neuves comprises (`shipped_entities_round_trip_test.dart`) ;
- les tests manuels M1 à M10 (spec §9.2), M5 (le texte agrégé et le critique du dernier coup, P4) et M7 (la retombée muette, branche différée comprise) en tête.
