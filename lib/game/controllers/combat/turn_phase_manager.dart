import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/combat_state.dart';
import '../../../models/enemy_action.dart';
import '../../../models/entity_stats.dart';
import '../../../models/status_effect.dart';
import '../run_controller.dart';
import '../combat_controller.dart';
import '../deck_controller.dart';
import '../inventory_controller.dart';
import '../run_journal_controller.dart';
import 'status_effect_processor.dart';
import '../../systems/charge_rules.dart';
import '../../services/enemy_effects/enemy_effect_resolver.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/game_data_service.dart';
import '../../../services/audio/game_moment.dart';

class TurnPhaseManager {
  final CombatController controller;
  final Ref ref;

  TurnPhaseManager(this.controller, this.ref);

  /// Ouvre le combat côté joueur : nettoyage des statuts, mana au max,
  /// reliques `startOfCombat`, puis main d'ouverture.
  ///
  /// L'ordre est celui d'avant P-02 et doit le rester : `startCombat()`
  /// déclenche les reliques, la pioche vient après.
  void startPlayerCombat() {
    final runController = ref.read(runProvider.notifier);
    final deckController = ref.read(deckProvider.notifier);

    if (kDebugMode && ref.read(deckProvider).masterDeck.isEmpty) {
      debugPrint('startPlayerCombat: masterDeck vide — '
          'HeroSelectionScreen a-t-il été court-circuité ?');
    }

    runController.startCombat();
    deckController.startCombat(
      handSize: runController.currentState.cardsPerTurn,
      maxHandSize: runController.currentState.maxHandSize,
    );
  }

  /// Ouvre un tour joueur : mana, armure, reliques `startOfTurn`, statuts,
  /// cooldowns et passifs, puis pioche.
  ///
  /// L'ordre est celui d'avant P-02 et doit le rester : inverser les deux
  /// appels décalerait toute relique `startOfTurn` d'un tour.
  ///
  /// Sans effet sur un combat fini.
  void startPlayerTurn() {
    if (controller.isCombatOver) return;
    ref.read(audioDirectorProvider).onMoment(GameMoment.turnStart);
    final runController = ref.read(runProvider.notifier);

    runController.startTurn();
    ref.read(deckProvider.notifier).drawCards(
          runController.currentState.cardsPerTurn,
          maxHandSize: runController.currentState.maxHandSize,
        );
  }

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

  /// Écrit une vague du Feu dans l'état, ou efface le compte rendu s'il n'y
  /// en a pas eu ; rend vrai si la vague s'est jouée.
  bool _playFireWave({required Set<String>? bearerIds, required int wave}) {
    final (row, report) = ChargeRules.fireWave(
      controller.currentState.enemies,
      bearerIds: bearerIds,
      wave: wave,
      charges: ref.read(chargeCatalogProvider),
    );
    controller.updateState(
      controller.currentState.copyWith(
        enemies: row,
        fireWaveReport: report,
        clearFireWaveReport: report == null,
      ),
    );
    return report != null;
  }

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

  /// La vague suivante de la chaîne du Feu, sur les porteurs que la précédente
  /// a nommés ; faux, compte rendu effacé, quand la chaîne est finie.
  bool resolveNextFireWave() {
    final report = controller.currentState.fireWaveReport;
    if (report == null || report.nextBearerIds.isEmpty) {
      controller.updateState(
        controller.currentState.copyWith(clearFireWaveReport: true),
      );
      return false;
    }
    return _playFireWave(
      bearerIds: report.nextBearerIds,
      wave: report.wave + 1,
    );
  }

  /// Les autres statuts de chaque ennemi, après la chaîne du Feu, puis le
  /// nettoyage des morts, une seule fois — ceux de la chaîne compris (spec
  /// P-53, A10).
  void resolveEnemyStatuses() {
    final charges = ref.read(chargeCatalogProvider);
    controller.updateState(
      controller.currentState.copyWith(
        enemies: [
          for (final enemy in controller.currentState.enemies)
            enemy.copyWith(
              stats: StatusEffectProcessor.processEnemyStatuses(
                enemy.stats,
                charges,
              ),
            ),
        ],
        clearFireWaveReport: true,
      ),
    );

    controller.cleanDeadEnemies();
  }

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
              controller.rollIntent(enemy, board: current.enemies)
            else
              enemy,
        ],
        turnPhase: TurnPhase.player,
        turnCount: current.turnCount + 1,
        clearPhaseActorIds: true,
      ),
    );
  }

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
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).enemyActs(enemyId);
    }

    EnemyEffectResolver.resolve(
      EnemyCast(
        enemy.id,
        combat: controller,
        run: ref.read(runProvider.notifier),
        inventory: ref.read(inventoryProvider.notifier),
        charges: ref.read(chargeCatalogProvider),
      ),
      intent.effects,
    );
  }

  /// Les actions de la phase, dans l'ordre du plateau au premier pas ;
  /// chaque pas relit l'état : rien après la fin du combat ou la mort du
  /// héros, rien pour un ennemi parti, ni pour un ennemi entré après le
  /// premier pas (une invocation, un ajout du menu de debug). Les acteurs
  /// figés s'écrivent dans l'état, que [endEnemyTurn] lit (A21), au premier
  /// pas et non à l'appel : le corps d'un `sync*` ne court qu'au premier
  /// `moveNext`, et un appel sans itération n'écrit rien. Un ennemi entré
  /// pendant la passe n'entre pas dans cette liste, même la passe finie. Le
  /// consommateur résout chaque action par [resolveEnemyIntent] avant de
  /// demander la suivante.
  Iterable<EnemyAction> enemyActions() sync* {
    final ids = [for (final enemy in controller.currentState.enemies) enemy.id];
    controller.updateState(
      controller.currentState.copyWith(phaseActorIds: ids),
    );
    for (final id in ids) {
      if (controller.isCombatOver) return;
      final enemy =
          controller.currentState.enemies.where((e) => e.id == id).firstOrNull;
      if (enemy == null) continue;
      final cue = EnemyActionCue.of(enemy);
      if (cue == null) continue;
      yield EnemyAction(id, cue);
    }
  }
}
