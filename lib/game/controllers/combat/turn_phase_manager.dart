import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/combat_state.dart';
import '../../../models/enemy_action.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../../models/entity_stats.dart';
import '../../../models/status_effect.dart';
import '../run_controller.dart';
import '../combat_controller.dart';
import '../deck_controller.dart';
import '../inventory_controller.dart';
import '../run_journal_controller.dart';
import 'status_effect_processor.dart';
import '../../systems/charge_rules.dart';
import '../../systems/collapse_rules.dart';
import '../../systems/contract_rules.dart';
import '../../systems/crossing_rules.dart';
import '../../systems/fault_rules.dart';
import '../../systems/mark_rules.dart';
import '../../systems/pack_rules.dart';
import '../../systems/stat_gains.dart';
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
  /// cooldowns et passifs, le mana de ses Contrats (biomes, vague 4, F18), puis
  /// pioche ; enfin la marque du porteur de la fosse, et le déterrement si
  /// l'ouverture a déjà fait le compte (vague 2, C4, C11) : la carte déterrée
  /// n'est donc jamais marquée ; puis les Contrats se tendent (vague 4, F17), et la
  /// main ouverte se note si Déjà-vu s'annonce. Celui du tour d'avant rend la
  /// sienne dans la pioche même (vague 6, W21).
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
    final mana = ContractRules.manaPerTurn(controller.currentState.enemies);
    if (mana > 0) {
      runController.grant(
        StatGain(GainResource.mana, mana, GainSource.contract),
      );
    }
    ref.read(deckProvider.notifier).drawCards(
          runController.currentState.cardsPerTurn,
          maxHandSize: runController.currentState.maxHandSize,
          recalled: controller.currentState.notedHand?.cardIds ?? const [],
        );
    controller.markCard();
    controller.unearthCard();
    controller.offerContracts();
    controller.noteHand();
  }

  /// Finit le tour du joueur, le seul chemin qui le fasse (biomes, vague 5, V20,
  /// M106) : l'obole d'abord, sur le mana que l'écran montre ; puis le passif et
  /// les reliques de fin de tour ; enfin la défausse de la main. La phase
  /// ennemie reste à la scène ([startEnemyTurn]). Sans effet hors du tour du
  /// joueur ou sur un combat fini.
  void endPlayerTurn() {
    if (controller.isCombatOver || _isEnemyPhaseOpen) return;
    final run = ref.read(runProvider.notifier);
    final combat = controller.currentState;
    final hero = run.currentState.heroStats;
    final fare = CrossingRules.fareDue(combat, hero);
    if (fare > 0) {
      controller.updateState(CrossingRules.paid(combat, hero));
      run.consumeResource(mana: fare);
    }
    run.endTurn();
    ref.read(deckProvider.notifier).discardHand();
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

  /// Ouvre la phase ennemie : l'armure des ennemis retombe, dans l'écriture
  /// même qui change la phase (spec P-05 vague 5, A12, B168) — séparée, elle
  /// passerait au journal pour de l'Armure absorbée (bestiaire, vague 9, A24).
  /// Un coup annulé l'est déjà : l'Armure qui tombe ici n'en annule aucun
  /// (vague 10, A28). Les entrants de la phase ennemie précédente y deviennent
  /// des ennemis comme les autres, et sa fermeture s'oublie.
  void _openEnemyPhase() {
    controller.updateState(
      controller.currentState.copyWith(
        turnPhase: TurnPhase.enemy,
        enemies: [
          for (final enemy in controller.currentState.enemies)
            enemy.stats.armure == 0
                ? enemy
                : enemy.copyWith(stats: enemy.stats.copyWith(armure: 0)),
        ],
        phaseEntrantIds: const {},
        clearPhaseClosing: true,
      ),
    );
  }

  bool get _isEnemyPhaseOpen =>
      controller.currentState.turnPhase == TurnPhase.enemy;

  /// Frappe la prochaine marque due du héros et dit s'il y en avait une
  /// (bestiaire, vague 9, A14) : la scène rejoue ce pas, une pause entre deux
  /// coups, après le Feu et le Poison des ennemis — les dégâts du joueur
  /// passent avant les siens (biomes, vague 2, M51). Il ne frappe que dans la
  /// phase ennemie, que [startEnemyTurn] ouvre en faisant tomber le décompte.
  /// Sans marque due, hors de la phase ou sur un combat fini, il n'écrit rien.
  bool strikeNextMark() {
    if (controller.isCombatOver || !_isEnemyPhaseOpen) return false;
    return ref.read(runProvider.notifier).strikeNextMark();
  }

  /// Début de la phase ennemie (spec P-53, A12) : son ouverture, qui fait
  /// tomber le décompte des marques du héros, la fermeture du tour du joueur
  /// et la première vague du Feu. Rend vrai si elle s'est jouée ; les
  /// suivantes passent par [resolveNextFireWave], le reste des statuts par
  /// [resolveEnemyStatuses], les marques dues par [strikeNextMark]. Sans
  /// effet sur un combat fini.
  bool startEnemyTurn() {
    if (controller.isCombatOver) return false;
    if (!_isEnemyPhaseOpen) {
      _openEnemyPhase();
      final run = ref.read(runProvider.notifier);
      if (MarkRules.isMarked(run.currentState.heroStats)) {
        run.updateHeroStats(MarkRules.countDown);
      }
    }
    _closePhase(endsPlayerTurn: true);
    return _playFireWave(bearerIds: null, wave: 1);
  }

  /// La vague suivante de la chaîne du Feu, sur les porteurs que la précédente
  /// a nommés ; faux, compte rendu effacé, quand la chaîne est finie. Sans
  /// effet sur un combat fini.
  bool resolveNextFireWave() {
    if (controller.isCombatOver) return false;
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
  /// P-53, A10). Sans effet sur un combat fini : le nettoyage donnerait la
  /// victoire à un héros mort.
  void resolveEnemyStatuses() {
    if (controller.isCombatOver) return;
    final charges = ref.read(chargeCatalogProvider);
    controller.updateState(
      controller.currentState.copyWith(
        enemies: [
          for (final enemy in controller.currentState.enemies)
            enemy.copyWith(
              stats: StatusEffectProcessor.processEnemyStatuses(
                enemy.stats,
                charges,
                sheltered: enemy.isSheltered,
              ),
            ),
        ],
        clearFireWaveReport: true,
      ),
    );

    controller.cleanDeadEnemies();
  }

  /// La fin du tour des ennemis marqués (bestiaire, vague 9, A23) : la même
  /// règle que le héros, leurs marques en une écriture, puis le nettoyage des
  /// morts. Sans marque, rien ne s'écrit.
  void _strikeEnemyMarks() {
    final enemies = controller.currentState.enemies;
    if (!enemies.any((enemy) => MarkRules.isMarked(enemy.stats))) return;
    controller.updateState(
      controller.currentState.copyWith(
        enemies: [
          for (final enemy in enemies)
            MarkRules.isMarked(enemy.stats)
                ? enemy.copyWith(
                    stats: MarkRules.endTurn(
                      enemy.stats,
                      sheltered: enemy.isSheltered,
                    ),
                  )
                : enemy,
        ],
      ),
    );
    controller.cleanDeadEnemies();
  }

  /// La fermeture de la phase ennemie, dans la phase, après toutes les actions
  /// (biomes, vague 3, M60, M68) : les marques des ennemis, la fermeture des
  /// charges (spec P-53, A9), puis le Feu et le Poison du héros, sur l'Armure qui
  /// lui reste, et enfin la dette de ses Contrats, sur ses PV seuls (vague 4,
  /// F21). Rend vrai s'il en a perdu de l'Armure ou des PV : la scène laisse
  /// alors un temps avant [endEnemyTurn]. Une fois par phase ; sans effet hors
  /// d'elle ou sur un combat fini. Une marque qui le finit n'inflige rien au
  /// héros.
  bool closeEnemyPhase() => _isEnemyPhaseOpen && _closeOnce();

  /// [closeEnemyPhase], si la phase ouverte ne l'a pas déjà jouée. Elle s'écrit
  /// dans l'état avant tout : un seuil que ses marques franchissent ne coupe
  /// aucune intention (biomes, vague 3, M66).
  bool _closeOnce() {
    if (controller.isCombatOver ||
        controller.currentState.phaseClosing != null) {
      return false;
    }
    final run = ref.read(runProvider.notifier);
    final poisoned =
        run.currentState.heroStats.statuses.any((s) => s.id == 'poison');
    void write({int debt = 0}) => controller.updateState(
          controller.currentState.copyWith(
            phaseClosing: PhaseClosing(poisoned: poisoned, debt: debt),
          ),
        );
    write();
    _strikeEnemyMarks();
    if (controller.isCombatOver) return false;
    _closePhase(endsPlayerTurn: false);
    final hurt = run.strikeOwnStatuses();
    final before = run.currentState.heroStats.currentPv;
    if (!run.strikeDebt(controller.currentState.owedDebt)) return hurt;
    write(debt: before - run.currentState.heroStats.currentPv);
    return true;
  }

  /// Fin de la phase ennemie : sa fermeture si la scène ne l'a pas jouée
  /// ([closeEnemyPhase]), l'éclosion des œufs au bout de leur compte (bestiaire,
  /// vague 10, A13), puis le tirage des seuls acteurs de la
  /// phase — un invoqué ou un entrant venu après le premier pas garde le pas
  /// que son entrée lui a donné (A21, B173) ; sans phase jouée (`phaseActorIds`
  /// nul), tous tirent, hors les entrants de la phase (`phaseEntrantIds`). Les
  /// cloches que leur glas avait fait taire reprennent avec le tour du joueur
  /// (biomes, vague 2, C16). L'ennemi tombé dont le compte finit se relève à la
  /// place de ses pièces debout, qui partent avec la sélection qui visait l'une
  /// d'elles ; il tire, et qui a gardé une pièce à Armure s'en recouvre (C21,
  /// C22). Sans effet sur un combat fini ; si sa fermeture le finit, ni
  /// relèvement, ni tirage, ni tour.
  void endEnemyTurn() {
    _closeOnce();
    if (controller.isCombatOver) return;
    final current = controller.currentState;
    final rising = [
      for (final fallen in current.fallen)
        if (fallen.risesOnTurn <= current.turnCount) fallen,
    ];
    final actors = current.phaseActorIds
        ?.toSet()
        .union({for (final fallen in rising) fallen.enemy.id});
    var board = [
      for (final enemy in CollapseRules.withRisen(current.enemies, rising))
        CollapseRules.covered(CombatController.hatched(enemy))
            .copyWith(bell: enemy.bell.resumed()),
    ];
    if (rising.isNotEmpty) {
      board = PackRules.refresh(board);
      controller.endContractsOf([
        for (final fallen in rising) ...fallen.pieces.keys,
      ]);
    }
    controller.updateState(
      current.copyWith(
        enemies: [
          for (final enemy in board)
            if (!current.phaseEntrantIds.contains(enemy.id) &&
                (actors == null || actors.contains(enemy.id)))
              controller.rollIntent(enemy, board: board)
            else
              enemy,
        ],
        divided: [
          for (final divided in current.divided)
            if (!rising.contains(divided)) divided,
        ],
        clearSelectedEnemy:
            !board.any((enemy) => enemy.id == current.selectedEnemyId),
        turnPhase: TurnPhase.player,
        turnCount: current.turnCount + 1,
        stealableIds: const [],
        clearPhaseActorIds: true,
        clearPhaseClosing: true,
      ),
    );
  }

  /// Applique l'intention d'un ennemi par l'interprète côté ennemi (spec P-05
  /// vague 3, A1) ; un ennemi gelé ne résout rien et dépense son gel, qu'il
  /// ait une intention ou non (spec P-53, A13). Un coup annulé ne résout rien
  /// non plus : le pas, avancé à l'annonce, ne revient pas (bestiaire, vague
  /// 10, A28), et ses fautes restent pour le coup suivant (biomes, vague 4,
  /// F13). Un ennemi qui éclôt compte ici le tour qu'il joue : gelé ou annulé,
  /// aucun (A12). Son intention jouée, le compte des fautes se juge
  /// ([FaultRules.judged]) sur l'intention écrite : un élan montre le prix du
  /// coup qui le suit et ne le pèse pas. Rien si elle vient de tuer le héros.
  /// Puis il signe le Contrat qu'il tendait et que le héros a laissé (vague 4,
  /// F19) ; un coup annulé ne l'en empêche pas, le gel éteint l'offre. Sa barque
  /// avance de même, ni gelé ni annulé ([CrossingRules.rowed] ; vague 5, V19). Sa
  /// Trahison jouée, gelée ou annulée, il rend la carte volée (vague 5, V13).
  /// Étourdi, il ne résout rien, ne dépense que son étourdissement, et garde
  /// l'intention qu'il annonçait (vague 6, W17). Appelé une seconde fois après
  /// l'attaque d'un `again`, il la rejoue, elle seule (W21).
  void resolveEnemyIntent(String enemyId) {
    final actor = controller.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (actor != null && actor.isStunned) {
      _spendStun(actor);
      return;
    }
    if (actor != null && actor.rewind.isReplaying) {
      _replay(actor);
      return;
    }
    final betrays = actor?.currentIntent?.betrays ?? false;
    _playIntent(enemyId);
    if (betrays) controller.returnStolenCards({enemyId});
  }

  /// [enemy] passe un tour étourdi : il sort des acteurs de la phase, dont
  /// [endEnemyTurn] tire l'intention, si bien que la sienne reste annoncée.
  void _spendStun(EnemyInstance enemy) {
    controller.updateEnemy(
      ContractRules.lapsed(enemy.withStunSpent()),
    );
    final actors = controller.currentState.phaseActorIds;
    if (actors == null) return;
    controller.updateState(
      controller.currentState.copyWith(
        phaseActorIds: [
          for (final id in actors)
            if (id != enemy.id) id,
        ],
      ),
    );
  }

  /// [enemy] rejoue l'attaque qui vient de partir, à ses valeurs de l'instant : ni
  /// faute, ni Contrat, ni tour compté une seconde fois.
  void _replay(EnemyInstance enemy) {
    controller.updateEnemy(enemy.copyWith(rewind: enemy.rewind.replayed()));
    final intent = enemy.effectiveIntent;
    if (intent != null) _cast(enemy.id, intent);
  }

  /// L'ennemi [enemyId] lance [intent], que le journal met à son compte.
  void _cast(String enemyId, EnemyIntent intent) {
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).enemyActs(enemyId);
    }
    castEffects(enemyId, intent.cast);
  }

  void _playIntent(String enemyId) {
    final index =
        controller.currentState.enemies.indexWhere((e) => e.id == enemyId);
    if (index == -1) return;
    final enemy = controller.currentState.enemies[index];

    if (enemy.skipsAction) {
      controller.updateEnemy(
        ContractRules.lapsed(
          enemy.copyWith(stats: ChargeRules.consumeSkip(enemy.stats)),
        ),
      );
      return;
    }

    final intent = enemy.effectiveIntent;
    if (intent == null) return;
    if (enemy.isCancelled) {
      final signed = ContractRules.signedByBearer(enemy);
      if (!identical(signed, enemy)) controller.updateEnemy(signed);
      return;
    }
    if (enemy.data.hatching != null) {
      controller.updateEnemy(
        enemy.copyWith(turnsPlayed: enemy.turnsPlayed + 1),
      );
    }

    _cast(enemy.id, intent);
    if (controller.isCombatOver) return;
    // Relu après le coup : ce qu'il a pu changer sur lui reste.
    final struck = controller.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (struck == null) return;
    var settled = CrossingRules.rowed(
      ContractRules.signedByBearer(
        FaultRules.judged(struck, enemy.currentIntent!),
      ),
    );
    if (settled.data.rewind != null &&
        !settled.isStunned &&
        intent.effects.any((effect) => effect.effect.type == 'damage')) {
      settled = settled.copyWith(rewind: settled.rewind.struck());
    }
    if (!identical(settled, struck)) controller.updateEnemy(settled);
  }

  /// L'ennemi [casterId] lance [effects], déjà effectifs, par l'interprète côté
  /// ennemi : son intention, ou son glas. Rend le coup que le héros en a pris.
  EnemyStrike castEffects(String casterId, List<EnemyEffect> effects) =>
      EnemyEffectResolver.resolve(
        EnemyCast(
          casterId,
          combat: controller,
          run: ref.read(runProvider.notifier),
          inventory: ref.read(inventoryProvider.notifier),
          charges: ref.read(chargeCatalogProvider),
        ),
        effects,
      );

  /// Les actions de la phase, dans l'ordre du plateau au premier pas ;
  /// chaque pas relit l'état : rien après la fin du combat ou la mort du
  /// héros, rien pour un ennemi parti, ni pour un ennemi entré après le
  /// premier pas (une invocation, un ajout du menu de debug), ni pour celui
  /// que le passage d'un autre a fait entrer dans cette phase, avant même ce
  /// pas (le Feu, le Poison ; bestiaire, vague 10, A20). Les acteurs
  /// figés s'écrivent dans l'état, que [endEnemyTurn] lit (A21), au premier
  /// pas et non à l'appel : le corps d'un `sync*` ne court qu'au premier
  /// `moveNext`, et un appel sans itération n'écrit rien. Un ennemi entré
  /// pendant la passe n'entre pas dans cette liste, même la passe finie. Le
  /// consommateur résout chaque action par [resolveEnemyIntent] avant de
  /// demander la suivante. L'attaque d'un `again`, partie, en donne une seconde du
  /// même ennemi, aussitôt (biomes, vague 6, W21). Les marques dues du
  /// héros qu'aucun pas n'a jouées frappent au premier pas, avant toute action
  /// (B276). Sans effet sur un combat fini, la marque qui vient de tuer le héros comprise (A20).
  Iterable<EnemyAction> enemyActions() sync* {
    while (strikeNextMark()) {}
    if (controller.isCombatOver) return;
    final opened = controller.currentState;
    final ids = [
      for (final enemy in opened.enemies)
        if (!opened.phaseEntrantIds.contains(enemy.id)) enemy.id,
    ];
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
      if (controller.isCombatOver) return;
      final replays = controller.currentState.enemies
          .any((e) => e.id == id && e.rewind.isReplaying);
      if (replays) yield EnemyAction(id, cue, isReplay: true);
    }
  }
}
