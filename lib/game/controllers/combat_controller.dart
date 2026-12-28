import 'dart:math' show Random, min;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart' show protected, visibleForTesting;
import '../../../models/entity_stats.dart';
import '../../../models/card_instance.dart';
import '../../../models/combat_state.dart';
import '../../../models/contract_ledger.dart';
import '../../../models/status_effect.dart';
import '../../../models/data/contract_data.dart';
import '../../../models/enemy_action.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../../models/fallen_enemy.dart';
import '../../../models/ferry_boat.dart';
import '../../../models/grave_pit.dart';
import '../../../models/data/card_data.dart';
import '../../../models/data/encounter_rules_data.dart';
import '../../../models/data/enemy_call.dart';
import '../../../models/data/enemy_collapse.dart';
import '../../../models/data/enemy_data.dart';
import '../../../models/data/enemy_values.dart';
import '../../../models/data/relic_data.dart';
import '../../../models/map_node.dart';
import '../../../models/seduced_play.dart';
import '../../../models/signature_instance.dart';
import '../../../models/stolen_card.dart';
import '../../services/game_data_service.dart';
import '../services/combat_debug_logger.dart';
import '../systems/biome_rules.dart';
import '../systems/call_rules.dart';
import '../systems/cancel_rules.dart';
import '../systems/collapse_rules.dart';
import '../systems/contract_rules.dart';
import '../systems/encounter_system.dart';
import '../systems/fault_rules.dart';
import '../systems/guard_rules.dart';
import '../systems/journal/encounter_record.dart';
import '../systems/mirror_rules.dart';
import '../systems/pack_rules.dart';
import '../systems/parts_rules.dart';
import '../systems/phase_rules.dart';
import '../systems/pit_rules.dart';
import '../systems/rewind_rules.dart';
import '../systems/sack_rules.dart';
import '../systems/seduction_rules.dart';
import '../systems/stat_gains.dart';
import '../systems/support_rules.dart';
import '../systems/theft_rules.dart';
import '../systems/passives/passive_strategy.dart';
import '../systems/trait_system.dart';
import '../services/effect_resolver.dart';
import '../services/effects/effect_strategy.dart';
import 'champion_reveal_guard_controller.dart';
import 'checkpoint_controller.dart';
import 'inventory_controller.dart';
import 'run_controller.dart';
import 'deck_controller.dart';
import 'run_journal_controller.dart';
import 'combat/turn_phase_manager.dart';

class CombatController extends Notifier<CombatState> {
  late final TurnPhaseManager _turnPhaseManager;

  @override
  CombatState build() {
    _turnPhaseManager = TurnPhaseManager(this, ref);
    return CombatState();
  }

  CombatState get currentState => state;

  /// Le seul point où le passage de phase se décide (bestiaire, vague 6,
  /// A5), où il fait entrer ses ennemis (vague 10, A19), et où la cible d'un
  /// soutien se redésigne (vague 8, A10), où un coup s'annule (vague 10, A28) :
  /// toute écriture de l'état, d'ici, des managers, des effets ou du debug,
  /// passe par le réglage des phases du plateau, puis par l'entrée, et l'oubli
  /// de la main que Déjà-vu ne rendra plus (biomes, vague 6, W21), puis par la
  /// garde et le plancher de PV des porteurs qui en ont (W15, W16), puis par le
  /// remplacement de l'intention de qui reste seul (vague 4, F7), puis par la
  /// fosse, qui compte ici ce que son porteur perd au tour du joueur (vague 2,
  /// C10), puis par le réglage des cibles, et enfin, au tour du joueur
  /// seul, par celui des coups annulés. Une phase ne coupe l'intention annoncée
  /// que tant que les ennemis n'ont pas commencé à agir, et jamais pendant la
  /// fermeture de leur phase (biomes, vague 3, M66). Avant tout, les coups
  /// qu'elle porte se comptent (vague 6, M149).
  @override
  @protected
  @visibleForTesting
  set state(CombatState written) {
    final value = written.countingHitsSince(super.state);
    final passed = PhaseRules.settle(
      value.enemies,
      cuts: value.phaseActorIds == null && value.phaseClosing == null,
    );
    final settled = identical(passed, value.enemies)
        ? value
        : value.copyWith(enemies: passed);
    final entered = RewindRules.settle(
      _withEntrants(settled, value.enemies),
      value.enemies,
    );
    final counted = PitRules.settle(
      super.state,
      _withoutLostOthers(GuardRules.settle(entered)),
    );
    final aimed = SupportRules.settle(counted.enemies);
    final enemies = counted.turnPhase == TurnPhase.player
        ? CancelRules.settle(aimed)
        : aimed;
    super.state = identical(enemies, counted.enemies)
        ? counted
        : counted.copyWith(enemies: enemies);
  }

  /// [passed], l'état dont les phases viennent d'être réglées, plus les ennemis
  /// que chaque seuil franchi depuis [before], le plateau d'avant ce réglage,
  /// fait entrer (bestiaire, vague 10, A18 à A20) : dans l'ordre du plateau,
  /// puis des seuils, puis de `onEnter`. Viennent ensuite ceux que tirent les
  /// `call`, de la racine pour qui arrive sur le plateau, puis des seuils
  /// (biomes, vague 6, W18, W20) ; leurs espèces ne reviennent plus de ce
  /// combat. Un seuil franchi l'est pour de bon : il n'en fait entrer qu'une
  /// fois, même refusé — combat fini, héros mort, ou six ennemis sur le plateau.
  /// La meute se recompte une fois tous entrés.
  CombatState _withEntrants(
    CombatState passed,
    List<EnemyInstance> before,
  ) {
    final calls = [
      for (final (i, caller) in passed.enemies.indexed)
        for (final phase in PhaseRules.crossed(before[i], caller))
          for (final values in phase.onEnter) (caller: caller, values: values),
    ];
    final draws = [
      for (final (i, caller) in passed.enemies.indexed) ...[
        if (_arrives(caller))
          if (caller.data.call case final call?) (caller: caller, call: call),
        for (final phase in PhaseRules.crossed(before[i], caller))
          if (phase.call case final call?) (caller: caller, call: call),
      ],
    ];
    if (calls.isEmpty && draws.isEmpty) return passed;
    if (passed.isCombatEnded || ref.read(runProvider).isDead) return passed;
    final board = [...passed.enemies];
    final entered = <String>[];
    for (final (:caller, :values) in calls) {
      final species = caller.data.entrants[values.enemyId];
      if (species == null || !PackRules.hasSeat(board)) continue;
      final entrant = _seatBeside(
        board,
        caller,
        scaledValues(
          values,
          _underPackOf(caller, species),
          families: caller.families,
          coefficient: caller.coefficient,
          attackRatio: caller.attackRatio,
          hpBonusRatio: caller.hpBonusRatio,
          hpExponent: caller.hpExponent,
          attackExponent: caller.attackExponent,
          softSteps: caller.softSteps,
          promotion: caller.promotion,
          isElite: caller.isElite,
        ),
      );
      entered.add(entrant.id);
    }
    final called = {...passed.calledSpecies};
    for (final (:caller, :call) in draws) {
      for (final species in _calledBy(call, called)) {
        if (!PackRules.hasSeat(board)) break;
        called.add(species.id);
        final entrant =
            _seatBeside(board, caller, _calledAt(call, species, passed.scale));
        entered.add(entrant.id);
      }
    }
    if (entered.isEmpty) return passed;
    return passed.copyWith(
      enemies: PackRules.refresh(board),
      calledSpecies: called,
      phaseEntrantIds: passed.turnPhase == TurnPhase.enemy
          ? {...passed.phaseEntrantIds, ...entered}
          : null,
    );
  }

  /// Vrai si [enemy] vient d'arriver sur le plateau : relevé de ses pièces, il
  /// n'arrive pas.
  bool _arrives(EnemyInstance enemy) =>
      !enemy.hasRisen && !super.state.enemies.any((e) => e.id == enemy.id);

  /// Les espèces que tire [call], hors de [called], parmi les ennemis du jeu et
  /// les lieux que la run a visités.
  List<EnemyData> _calledBy(EnemyCall call, Set<String> called) =>
      CallRules.draw(
        call,
        pool: ref.read(gameDataLoaderProvider).requireValue.enemies,
        visited: ref.read(runProvider).biomeOrder,
        called: called,
        random: ref.read(intentRandomProvider),
      );

  /// Un ennemi de [species] que fait venir [call] (biomes, vague 6, W18) : la
  /// force d'un ennemi de son tier à un nœud ordinaire de l'acte de [scale], ses
  /// PV et ses coups à la part de l'appel, sans rien rapporter.
  EnemyInstance _calledAt(
    EnemyCall call,
    EnemyData species,
    CombatScale scale,
  ) {
    final rules = ref.read(encounterRulesProvider);
    final drawn = EncounterSystem.scale(
      rules,
      [(enemy: species, tier: call.tier)],
      stage: scale.stage,
    ).single;
    return scaledEnemy(
      species,
      families: rules.families,
      coefficient: drawn.coefficient,
      attackRatio: drawn.attackRatio,
      hpBonusRatio: drawn.hpBonusRatio,
      softSteps: drawn.softSteps,
      promotion: drawn.promotion.at(call.share),
    );
  }

  /// [next], l'intention `has_others` de qui vient de rester seul, ou seul avec un
  /// porteur de `guarded`, que rien n'aide (vague 6, W15 bis), remplacée par celle
  /// que son cycle annonce sans elle, le pas avec (biomes, vague 4, F7, exception
  /// à B171) : tant que les ennemis n'ont pas commencé à agir, jamais
  /// pendant la fermeture de leur phase, que suit un tirage. Un mort encore sur
  /// le plateau fait attendre son nettoyage : ses pièces ou la réserve peuvent
  /// prendre sa place.
  CombatState _withoutLostOthers(CombatState next) {
    if (next.phaseActorIds != null || next.phaseClosing != null) return next;
    final board = next.enemies;
    bool isLost(EnemyInstance enemy) =>
        enemy.currentIntent?.skipUnless == IntentCondition.hasOthers &&
        board.every((e) => e.id == enemy.id || !SupportRules.canBeHelped(e));
    if (!board.any(isLost)) return next;
    return next.copyWith(
      enemies: [
        for (final enemy in board)
          isLost(enemy) ? rollIntent(enemy, board: board) : enemy,
      ],
    );
  }

  /// [species], le trait de meute de [summoner] en plus des siens.
  static EnemyData _underPackOf(EnemyInstance summoner, EnemyData species) {
    final pack = PackRules.packOf(summoner.data);
    return pack == null
        ? species
        : species.withTraits([...species.traits, pack]);
  }

  /// Fait entrer [entrant] sur [board], à la place que [besideSummoner] donne à
  /// un invoqué de [summoner], marqué de son id, son intention tirée sur le
  /// plateau d'avant son entrée ; rend l'instance entrée.
  EnemyInstance _seatBeside(
    List<EnemyInstance> board,
    EnemyInstance summoner,
    EnemyInstance entrant,
  ) {
    final seated =
        rollIntent(entrant.copyWith(summonerId: summoner.id), board: board);
    board.insert(besideSummoner(board, summoner.id), seated);
    return seated;
  }

  /// Permet aux managers de mettre à jour l'état du combat
  void updateState(CombatState newState) {
    state = newState;
  }

  /// Compose la rencontre du nœud (vague 7, lot 2, C3 à C5, C13) et ouvre le
  /// combat : la force d'un ennemi ne lit que l'acte, son lieu, son tier et le nœud,
  /// jamais le héros. [bossId] est le boss que le nœud de boss nomme ; nul,
  /// inconnu ou d'un autre lieu que [location], il se tire parmi ceux du lieu.
  /// La main d'ouverture est déjà piochée : le porteur de la fosse y marque sa
  /// carte (biomes, vague 2, C4).
  void initializeCombat(
    int level,
    MapNodeType? nodeType,
    List<EnemyData> availableEnemies, {
    int act = 1,
    String? bossId,
    String? location,
  }) {
    final bool isBoss = nodeType == MapNodeType.boss || (nodeType == null && level > 0 && level % 10 == 0);
    final bool isElite = nodeType == MapNodeType.elite;

    final rules = ref.read(encounterRulesProvider);
    final stage = BiomeRules.stageOf(rules, act, location: location);
    final encounter = EncounterSystem.compose(
      rules: rules,
      pool: availableEnemies,
      stage: stage,
      isBoss: isBoss,
      isElite: isElite,
      bossId: bossId,
      location: location,
      random: ref.read(intentRandomProvider),
    );

    CombatDebugLogger.logCombatInitialization(
      stage: stage,
      nodeType: nodeType,
      encounter: encounter,
    );

    final List<EnemyInstance> allEnemyInstances = [
      for (final drawn in encounter.enemies)
        scaledShare(drawn, families: rules.families, isElite: isElite),
    ];

    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).encounter(
            EncounterRecord.of(
              nodeType: nodeType,
              encounter: encounter,
              enemies: allEnemyInstances,
            ),
          );
    }

    // Le plateau se remplit dans l'ordre du tirage tant que `fitsOnBoard` le
    // permet ; le premier qui ne tient pas et ceux qui le suivent attendent
    // (spec P-05 vague 4, A5). Un porteur de `parts` y laisse sa place à ses
    // membres (biomes, vague 4, F4). Chacun tire sur le plateau des entrants
    // (A27).
    final entering =
        EncounterSystem.boardEntrants(const [], allEnemyInstances);
    final (enemies: entrants, :bearers) =
        opened(allEnemyInstances.take(entering));
    final List<EnemyInstance> activeEnemies = [
      for (final enemy in entrants) rollIntent(enemy, board: entrants),
    ];
    final List<EnemyInstance> pendingEnemies =
        allEnemyInstances.skip(entering).toList();

    // Une garde de sélection restée levée, le joueur parti en plein déroulé,
    // ne bloque pas ce combat (B2) : chacun s'ouvre garde baissée ; l'élite
    // à champion la relève aussitôt son état écrit, si bien qu'aucune image
    // ne laisse le joueur agir avant le premier geste de la sélection. La
    // séquence Flame la baisse à chacune de ses sorties.
    final guard = ref.read(championRevealGuardProvider.notifier);
    guard.lower();
    state = CombatState(
      enemies: PackRules.refresh(activeEnemies),
      pendingEnemies: pendingEnemies,
      defeatedEnemies: const [],
      divided: bearers,
      turnPhase: TurnPhase.player,
      turnCount: 1,
      selectedEnemyId: null,
      isCombatEnded: false,
      isVictory: false,
      scale: CombatScale(stage: stage, isBoss: isBoss, isElite: isElite),
    );
    guard.raise();
    markCard();
    offerContracts();
    noteHand();
  }

  /// Vrai dès qu'un camp a perdu : le dernier ennemi est mort, ou le héros.
  /// Plus aucun tour ne s'ouvre, aucune invocation n'a lieu (ADR-122).
  bool get isCombatOver =>
      state.isCombatEnded || ref.read(runProvider).isDead;

  /// Vrai pendant qu'une carte, une signature ou la fin du combat se résout : le
  /// héros et le dernier ennemi peuvent y tomber tous les deux.
  bool get isResolving => _isResolving;
  bool _isResolving = false;

  /// Joue [resolution], puis fait juger le combat, morts comprises des deux
  /// côtés (biomes, vague 6, W26) : le journal et la sauvegarde l'apprennent là.
  /// Une résolution dans une autre n'est pas jugée à part.
  T _judgedAfter<T>(T Function() resolution) {
    if (_isResolving) return resolution();
    _isResolving = true;
    final T result;
    try {
      result = resolution();
    } finally {
      _isResolving = false;
    }
    ref.read(runJournalProvider.notifier).combatJudged();
    ref.read(combatVerdictProvider.notifier).judged();
    return result;
  }

  /// Gagne le combat dans l'état [won] : le seul chemin qui le fasse (biomes,
  /// vague 6, W24). La run compte d'abord sa victoire, et la sienne si c'était
  /// le boss de la finale : qui apprend la fin du combat la trouve écrite. Sans
  /// effet sur un combat déjà fini.
  void winCombat(CombatState won) {
    if (state.isCombatEnded) return;
    _judgedAfter(() {
      ref.read(runProvider.notifier).combatWon(won);
      state = won.copyWith(isCombatEnded: true, isVictory: true);
    });
  }

  /// Invoque un ennemi à côté de [summonerId] (spec §5.4), le trait de meute
  /// de l'invocateur en plus des siens ; faux si la garde le refuse : combat
  /// fini, invocateur absent, mort ou sans invocation, `max` invoqués
  /// vivants, six ennemis sur le plateau (A22, invariants 1 et 3). Le seul
  /// écrivain d'un invoqué d'intention ; ceux d'un passage de phase entrent au
  /// réglage de l'état ([_withEntrants]).
  bool summon(String summonerId) {
    if (isCombatOver) return false;
    final summoner =
        state.enemies.where((e) => e.id == summonerId).firstOrNull;
    final link = summoner?.data.summon;
    if (summoner == null || link == null || summoner.stats.currentPv <= 0) {
      return false;
    }
    if (!PackRules.hasRoomToSummon(summoner, state.enemies)) return false;
    final enemies = [...state.enemies];
    _seatBeside(
      enemies,
      summoner,
      _scaledLike(summoner, _underPackOf(summoner, link.enemy)),
    );
    state = state.copyWith(enemies: PackRules.refresh(enemies));
    return true;
  }

  /// [entrants] tels qu'ils entrent sur le plateau (biomes, vague 4, F4, F5) :
  /// chaque porteur de `parts` y laisse sa place à ses membres, dans l'ordre de
  /// son fichier, à son échelle, marqués de son id et de son rang de boss, sans
  /// intention ; [bearers], ces porteurs, attendent hors du plateau.
  static ({List<EnemyInstance> enemies, List<PartedEnemy> bearers}) opened(
    Iterable<EnemyInstance> entrants,
  ) {
    final enemies = <EnemyInstance>[];
    final bearers = <PartedEnemy>[];
    for (final entrant in entrants) {
      if (entrant.data.parts == null) {
        enemies.add(entrant);
        continue;
      }
      final members = [
        for (final species in entrant.data.members)
          _scaledLike(entrant, species)
              .copyWith(isBoss: entrant.isBoss, summonerId: entrant.id),
      ];
      enemies.addAll(members);
      bearers.add(
        PartedEnemy(
          enemy: entrant,
          memberIds: [for (final member in members) member.id],
        ),
      );
    }
    return (enemies: enemies, bearers: bearers);
  }

  /// Un ennemi de [species] que [parent] fait venir, par son invocation, par sa
  /// chute ou par ses parties : il prend son m, son k et sa table des familles,
  /// ses exposants de boss, sa promotion (M35), et ne rapporte rien (A16, C13) :
  /// il ne compte pas dans le partage de la récompense. Son drapeau de boss suit
  /// sa donnée (A10), sauf d'un membre, qui prend celui de [parent] ([opened]) ;
  /// et il prend le rang d'élite de [parent], jamais celui de champion.
  static EnemyInstance _scaledLike(EnemyInstance parent, EnemyData species) =>
      scaledEnemy(
        species,
        coefficient: parent.coefficient,
        attackRatio: parent.attackRatio,
        hpBonusRatio: parent.hpBonusRatio,
        hpExponent: parent.hpExponent,
        attackExponent: parent.attackExponent,
        softSteps: parent.softSteps,
        promotion: parent.promotion,
        isBoss: species.boss != null,
        isElite: parent.isElite,
        families: parent.families,
      );

  /// [eaterId] dévore [preyId], un de ses petits (bestiaire, vague 10, A24) :
  /// il regagne les PV qui restent à la proie, bornés à ses PV max, et elle
  /// quitte le plateau dans la même écriture, la meute recomptée. Ce n'est pas
  /// une mort : ni récompense, ni passif, et sa place se libère aussitôt ; seul
  /// l'or de son sac revient au héros (biomes, vague 3, M65). Le
  /// Festin joué ne se montre plus : il viserait le petit suivant, qu'il ne
  /// mangera pas.
  void devour(String eaterId, String preyId) {
    returnStolenCards({preyId});
    final pit = _pitOnceGone({preyId});
    final enemies = state.enemies;
    final prey = enemies.firstWhere((e) => e.id == preyId);
    _returnSack(prey);
    endContractsOf([preyId]);
    state = state.copyWith(
      enemies: PackRules.refresh([
        for (final enemy in enemies)
          if (enemy.id == eaterId)
            enemy.copyWith(
              stats: enemy.stats.copyWith(
                currentPv: min(
                  enemy.stats.maxPv,
                  enemy.stats.currentPv + prey.stats.currentPv,
                ),
              ),
              clearIntent: true,
            )
          else if (enemy.id != preyId)
            enemy,
      ]),
      clearSelectedEnemy: state.selectedEnemyId == preyId,
      pit: pit,
    );
  }

  /// Le porteur de la fosse marque une carte de la main, au hasard, s'il annonce
  /// un enterrement et qu'il lui reste une place (biomes, vague 2, C4). Appelé
  /// une fois la pioche du tour finie, et jamais ensuite.
  void markCard() {
    final hand = ref.read(deckProvider).hand;
    if (isCombatOver || hand.isEmpty || !PitRules.canMark(state)) return;
    final at = ref.read(intentRandomProvider).nextInt(hand.length);
    state = state.copyWith(
      pit: state.pit.copyWith(markedCardId: hand[at].uniqueId),
    );
  }

  /// Chaque porteur de Contrats tend le sien, ou n'en tend plus (biomes, vague
  /// 4, F17). Appelé une fois à l'ouverture de chaque tour du héros, et jamais
  /// ensuite.
  void offerContracts() {
    if (isCombatOver) return;
    final enemies = [
      for (final enemy in state.enemies) ContractRules.opened(enemy),
    ];
    if (listEquals(enemies, state.enemies)) return;
    state = state.copyWith(enemies: enemies);
  }

  /// Note la main que Déjà-vu rendra au tour suivant, ou oublie celle qu'il vient
  /// de rendre (biomes, vague 6, W21). Appelé une fois à l'ouverture de chaque
  /// tour du héros, la pioche finie, et jamais ensuite.
  void noteHand() {
    if (isCombatOver) return;
    final noted = RewindRules.notedIn(state, ref.read(deckProvider).hand);
    if (noted == null && state.notedHand == null) return;
    state = state.copyWith(notedHand: noted, clearNotedHand: noted == null);
  }

  /// Le héros signe le Contrat que lui tend [bearerId] (biomes, vague 4, F18) :
  /// gratuit, il n'est ni une carte ni une signature, et rien de ce qui les
  /// écoute ne l'entend. Rend les PV qu'il y a repris ; nul, sans rien toucher,
  /// si le tour n'est pas au joueur, si le combat est fini, ou si ce porteur,
  /// vivant, ne tend rien.
  int? signContract(String bearerId) {
    if (state.turnPhase != TurnPhase.player || isCombatOver) return null;
    final bearer = state.enemies.where((e) => e.id == bearerId).firstOrNull;
    final gain = bearer?.ledger.offer?.hero;
    if (bearer == null || gain == null || bearer.stats.currentPv <= 0) {
      return null;
    }
    updateEnemy(
      bearer.copyWith(ledger: bearer.ledger.signedBy(ContractParty.hero)),
    );
    final run = ref.read(runProvider.notifier);
    final before = run.currentState.heroStats.currentPv;
    switch (gain.kind) {
      case ContractGainKind.might:
        run.addStatus(ContractRules.might(gain.value, bearerId));
      case ContractGainKind.mana:
        run.grant(
          StatGain(GainResource.mana, gain.value, GainSource.contract),
        );
      case ContractGainKind.heal:
        run.heal(ContractRules.healOf(run.currentState.heroStats, gain.value));
      case ContractGainKind.hits:
        throw StateError('le héros ne gagne pas de coups');
    }
    return run.currentState.heroStats.currentPv - before;
  }

  /// La Puissance que le héros tient des Contrats de [goneIds], partis du
  /// plateau, s'éteint avec eux (biomes, vague 4, F22) ; la dette et le mana, qui
  /// se lisent sur eux, partent d'eux-mêmes.
  void endContractsOf(Iterable<String> goneIds) =>
      ref.read(runProvider.notifier).removeStatusesFrom({
        for (final id in goneIds) StatusSource.contract(id),
      });

  /// Retire sa marque à la carte qui n'est plus en main : sortie avant la fin du
  /// tour, elle est sauvée, même si elle y revient (C5).
  void releaseLostMark() {
    final marked = state.pit.markedCardId;
    if (marked == null ||
        ref.read(deckProvider).hand.any((card) => card.uniqueId == marked)) {
      return;
    }
    state = state.copyWith(pit: state.pit.copyWith(clearMark: true));
  }

  /// [casterId] enterre la carte marquée, s'il porte la fosse (C5, C6) ; sans
  /// marque, rien.
  void buryMarkedCard(String casterId) {
    final marked = state.pit.markedCardId;
    if (marked == null || PitRules.bearerOf(state.enemies)?.id != casterId) {
      return;
    }
    final card = ref.read(deckProvider.notifier).takeCard(marked);
    state = state.copyWith(
      pit: state.pit.copyWith(
        buried: [...state.pit.buried, ?card],
        clearMark: true,
      ),
    );
  }

  /// Rend la dernière carte enterrée si le compte du tour y est (C11) : le seul
  /// point où un déterrement se résout, à la fin d'une carte, d'une signature ou
  /// de l'ouverture du tour. Sans effet sur un combat fini.
  void unearthCard() {
    if (isCombatOver || !PitRules.canUnearth(state)) return;
    final buried = state.pit.buried;
    state = state.copyWith(
      pit: state.pit.copyWith(
        buried: buried.sublist(0, buried.length - 1),
        hasUnearthed: true,
      ),
    );
    ref.read(deckProvider.notifier).returnCard(
          buried.last,
          maxHandSize: ref.read(runProvider).maxHandSize,
        );
  }

  /// La fosse une fois les ennemis [goneIds] partis, le combat continuant (C6) :
  /// si son porteur en est, elle rend ses cartes à la défausse et repart à neuf,
  /// marque comprise ; sinon, la même.
  GravePit _pitOnceGone(Set<String> goneIds) {
    if (!goneIds.contains(PitRules.bearerOf(state.enemies)?.id)) {
      return state.pit;
    }
    final deck = ref.read(deckProvider.notifier);
    state.pit.buried.forEach(deck.addCardToDiscardPile);
    return GravePit();
  }

  /// [thiefId] vole au héros la carte que [TheftRules.targetOf] lui désigne
  /// (biomes, vague 5, V10, V11) : elle sort des piles et vit sur lui. Sans carte
  /// à voler, ou sur un combat fini, le héros qu'il vient de tuer compris, rien.
  void stealCard(String thiefId) {
    if (isCombatOver) return;
    final thief = state.enemies.where((e) => e.id == thiefId).firstOrNull;
    if (thief == null) return;
    final target = TheftRules.targetOf(thief, state, ref.read(deckProvider));
    if (target == null) return;
    final card = ref.read(deckProvider.notifier).takeCard(target.uniqueId)!;
    updateEnemy(thief.copyWith(stolen: StolenCard.of(card)));
  }

  /// La carte qu'a volée chacun de [thiefIds] revient à la défausse (biomes,
  /// vague 5, V13) : la seule sortie d'une carte volée, sa Trahison passée ou le
  /// voleur sur le point de quitter le plateau. Son intention s'efface avec
  /// elle : elle se lirait comme une Trahison sans carte. Sur un combat fini,
  /// rien : les piles ne servent plus, et le deck complet garde la carte.
  void returnStolenCards(Set<String> thiefIds) {
    final returned = [
      for (final enemy in state.enemies)
        if (thiefIds.contains(enemy.id)) ?enemy.stolen?.card,
    ];
    if (isCombatOver || returned.isEmpty) return;
    returned.forEach(ref.read(deckProvider.notifier).addCardToDiscardPile);
    state = state.copyWith(
      enemies: [
        for (final enemy in state.enemies)
          thiefIds.contains(enemy.id) && enemy.stolen != null
              ? enemy.copyWith(clearStolen: true, clearIntent: true)
              : enemy,
      ],
    );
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

  /// Un ennemi de [data] à son coefficient m (vague 7, lot 2, C4) : PV du
  /// fichier fois 1 + [hpBonusRatio] × (m − 1) (B228), Puissance de frappe
  /// fois m × [attackRatio] (B226), arrondis, au moins 1 ; PV et frappe sont
  /// élevés à [hpExponent] et [attackExponent], 1 hors d'un boss et de ses
  /// petits (B307), et haussés de [promotion] (biomes, M26), dans le même
  /// arrondi ; sa marque de champion, son nœud d'élite, k, l'XP et l'or posés
  /// tels quels. Étourdi des tours que son fichier écrit à la racine (vague 6,
  /// W14). Sans intention : c'est l'entrée sur le plateau qui la tire.
  static EnemyInstance scaledEnemy(
    EnemyData data, {
    required EffectFamilyTable families,
    double coefficient = 1,
    double attackRatio = 1,
    double hpBonusRatio = 1,
    double hpExponent = 1,
    double attackExponent = 1,
    int softSteps = 0,
    EnemyPromotion promotion = EnemyPromotion.none,
    bool isChampion = false,
    int xpReward = 0,
    int goldReward = 0,
    bool isBoss = false,
    bool isElite = false,
  }) {
    final attack = EnemyInstance.attackCoefficientOf(
      coefficient,
      attackRatio,
      attackExponent,
      promotion,
    );
    final vitality = EnemyInstance.hpCoefficientOf(
      coefficient,
      hpBonusRatio,
      hpExponent,
      promotion,
    );
    final int maxPv = EnemyInstance.maxPvOf(data.maxHp, vitality);
    return EnemyInstance(
      data: data,
      stats: EntityStats(
        maxPv: maxPv,
        currentPv: maxPv,
        armure: 0,
        might: EnemyInstance.mightOf(data.baseDamage, attack),
        critChance: data.critChance,
      ),
      stunTurns: data.stun,
      isBoss: isBoss,
      coefficient: coefficient,
      attackRatio: attackRatio,
      hpBonusRatio: hpBonusRatio,
      hpExponent: hpExponent,
      attackExponent: attackExponent,
      softSteps: softSteps,
      promotion: promotion,
      isChampion: isChampion,
      isElite: isElite,
      xpReward: xpReward,
      goldReward: goldReward,
      families: families,
    );
  }

  /// Un ennemi aux valeurs propres [values] (A8, A9), à l'échelle de son
  /// invocateur ou de son boss : ses PV et son coup valent la valeur de
  /// l'acte 1 fois [share] fois leur coefficient, arrondis une seule fois ;
  /// ses statuts, sa charge, son critique et ses traits restent ceux de
  /// l'espèce, que la part ne touche pas. Le coup se joue à cette valeur,
  /// portée par l'instance et non par [data]. Refuse des valeurs d'une autre
  /// espèce, ou une espèce aux coups de valeurs différentes.
  static EnemyInstance scaledValues(
    EnemyValues values,
    EnemyData data, {
    required EffectFamilyTable families,
    double share = 1,
    double coefficient = 1,
    double attackRatio = 1,
    double hpBonusRatio = 1,
    double hpExponent = 1,
    double attackExponent = 1,
    int softSteps = 0,
    EnemyPromotion promotion = EnemyPromotion.none,
    bool isBoss = false,
    bool isElite = false,
  }) {
    values.checkSpecies(data);
    final scaled = scaledEnemy(
      data,
      families: families,
      coefficient: coefficient,
      attackRatio: attackRatio,
      hpBonusRatio: hpBonusRatio,
      hpExponent: hpExponent,
      attackExponent: attackExponent,
      softSteps: softSteps,
      promotion: promotion,
      isBoss: isBoss,
      isElite: isElite,
    );
    final maxPv = values.hpAt(share, scaled.hpCoefficient);
    final attack = values.attackAt(share, scaled.attackCoefficient);
    return scaled.copyWith(
      stats: scaled.stats.copyWith(maxPv: maxPv, currentPv: maxPv, might: attack),
      ownAttack: attack,
    );
  }

  /// [enemy] éclos, si son compte à rebours est fini et qu'il vit (bestiaire,
  /// vague 10, A14) ; sinon lui-même. L'espèce neuve prend ses valeurs propres,
  /// à la part de la phase qu'il quitte et à l'échelle de l'œuf, à pleins PV,
  /// et repart de sa première intention. Tout le reste est gardé : id,
  /// invocateur, rang, récompense, statuts et charges (B318), et le trait de
  /// meute reçu de l'invocateur.
  static EnemyInstance hatched(EnemyInstance enemy) {
    final hatching = enemy.data.hatching;
    if (hatching == null ||
        enemy.turnsToHatch != 0 ||
        enemy.stats.currentPv <= 0) {
      return enemy;
    }
    final species = enemy.data.entrants[hatching.values.enemyId];
    if (species == null) return enemy;
    final born = scaledValues(
      hatching.values,
      _underPackOf(enemy, species),
      families: enemy.families,
      share: hatching.shares[enemy.phaseIndex] / 100,
      coefficient: enemy.coefficient,
      attackRatio: enemy.attackRatio,
      hpBonusRatio: enemy.hpBonusRatio,
      hpExponent: enemy.hpExponent,
      attackExponent: enemy.attackExponent,
      promotion: enemy.promotion,
    );
    return enemy.copyWith(
      data: born.data,
      stats: enemy.stats.copyWith(
        maxPv: born.stats.maxPv,
        currentPv: born.stats.currentPv,
        might: born.stats.might,
        critChance: born.stats.critChance,
      ),
      ownAttack: born.ownAttack,
      phaseIndex: 0,
      intentStep: 0,
      turnsPlayed: 0,
      boat: const FerryBoat(),
    );
  }

  /// Un ennemi tiré, à son échelle : [drawn] porte m, k, la promotion, la
  /// marque de champion, l'XP et l'or, que [scaledEnemy] pose sur l'instance ;
  /// son drapeau de boss suit sa donnée (A10).
  static EnemyInstance scaledShare(
    EncounterShare drawn, {
    required EffectFamilyTable families,
    bool isElite = false,
  }) =>
      scaledEnemy(
        drawn.data,
        families: families,
        coefficient: drawn.coefficient,
        attackRatio: drawn.attackRatio,
        hpBonusRatio: drawn.hpBonusRatio,
        hpExponent: drawn.hpExponent,
        attackExponent: drawn.attackExponent,
        softSteps: drawn.softSteps,
        promotion: drawn.promotion,
        isChampion: drawn.isChampion,
        xpReward: drawn.xp,
        goldReward: drawn.gold,
        isBoss: drawn.data.boss != null,
        isElite: isElite,
      );

  /// Sélectionne l'ennemi ciblé par le joueur
  void selectEnemy(String? enemyId) {
    state = state.copyWith(
      selectedEnemyId: enemyId,
      clearSelectedEnemy: enemyId == null,
    );
  }

  /// Met à jour les statistiques d'un ennemi spécifique
  void updateEnemyStats(String enemyId, EntityStats newStats) {
    state = state.copyWith(
      enemies: state.enemies.map((enemy) {
        if (enemy.id != enemyId) return enemy;
        return enemy.copyWith(stats: newStats);
      }).toList(),
    );
  }

  /// Vrai si [card], carte ou vue d'une signature, peut se jouer sur [enemyId] :
  /// ses règles propres, et une cible unique encore au combat. L'écran montre
  /// un ennemi tombé le temps que la carte de sa chute se pose : un coup qui le
  /// vise encore partirait, payé, sans toucher personne.
  bool canPlay(CardInstance card, String? enemyId) =>
      EffectResolver.canPlayCard(card, ref.read(runProvider), enemyId) &&
      (card.data.target != CardTarget.singleEnemy ||
          state.enemies.any((enemy) => enemy.id == enemyId));

  /// Tire, avant toute autre écriture, ce que la Séduction fait de [card], carte
  /// ou vue d'une signature, et l'écrit pour l'écran (biomes, vague 5, V15) ; nul
  /// si elle se joue.
  SeducedPlay? _drawSeduction(CardInstance card) {
    final seduced = SeductionRules.draw(
      card,
      hero: ref.read(runProvider).heroStats,
      combat: state,
      die: ref.read(intentRandomProvider),
    );
    if (seduced != null || state.seducedPlay != null) {
      state = state.copyWith(
        seducedPlay: seduced,
        clearSeducedPlay: seduced == null,
      );
    }
    return seduced;
  }

  /// Le héros retourne contre lui la carte de [seduced] (biomes, vague 5, V17) :
  /// il la paie, puis un seul coup remplace tous ses effets, par le chemin
  /// ordinaire de ses dégâts. Ni écho, ni remboursement. Rend les ennemis
  /// qu'elle a manqués : tous.
  Set<String> _turnOnHero(SeducedPlay seduced) {
    final runController = ref.read(runProvider.notifier);
    EffectResolver.pay(seduced.card, runController);
    runController.takeDamage(seduced.damage!);
    return {for (final enemy in state.enemies) enemy.id};
  }

  /// Applique le jeu d'une carte par le joueur ; sans effet sur un combat fini,
  /// le héros qu'un glas vient de tuer compris (biomes, vague 2, C15), ni quand
  /// [canPlay] la refuse. Séduite et refusée, elle part à la défausse sans être
  /// jouée : rien n'est payé, rien ne l'entend, et elle reste volable ;
  /// retournée, elle est jouée, mais ne touche que le héros, et rien ne la suit
  /// s'il en meurt (vague 5, V16, V17).
  void applyPlayerCardPlay(CardInstance card) =>
      _judgedAfter(() => _playCard(card));

  void _playCard(CardInstance card) {
    if (isCombatOver || !canPlay(card, state.selectedEnemyId)) return;
    final runController = ref.read(runProvider.notifier);
    final deckController = ref.read(deckProvider.notifier);
    final seduced = _drawSeduction(card);
    final stealableIds = [...state.stealableIds, card.uniqueId];
    if (seduced != null && seduced.isRefused) {
      deckController.discardRefused(card);
      state = state.copyWith(stealableIds: stealableIds);
      releaseLostMark();
      return;
    }
    final shownTolls = _shownTolls();
    final forbidding = FaultRules.forbidding(state.enemies, card.data.type);

    // 1. Résolution des effets
    final dodged = <String>{};
    if (seduced != null) {
      dodged.addAll(_turnOnHero(seduced));
    } else if (!EffectResolver.resolveCard(
      card,
      runController,
      deckController,
      this,
      state.selectedEnemyId,
      ref.read(effectRegistryProvider),
      dodgedEnemyIds: dodged,
    )) {
      return;
    }

    // 2. Transmettre au deck que la carte est jouée
    deckController.playCard(card);
    state = state.copyWith(stealableIds: stealableIds);
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).cardPlayed(card.data.id, signature: false);
    }
    if (seduced != null && isCombatOver) return;

    // 3. La suite commune. `enemyId` n'est renseigné que pour une carte qui
    // vise un seul ennemi (contrat de `PassiveEvent.enemyId`) : une carte à
    // portée de groupe laisserait sinon une sélection résiduelle marquer un
    // seul ennemi.
    _afterCardPlayed(
      card,
      enemyId: card.data.target == CardTarget.singleEnemy
          ? state.selectedEnemyId
          : null,
      dodgedEnemyIds: dodged,
      shownTolls: shownTolls,
      forbidding: forbidding,
    );
  }

  /// Joue une signature (spec P-43 E4, §4.3) : résolue comme une carte, par
  /// sa vue de carte, puis mise en recharge ; elle n'entre dans aucune pile.
  ///
  /// Rend `false` sans rien toucher si le tour n'est pas au joueur, si le
  /// combat est fini, si la signature n'est pas de la run, si elle recharge,
  /// si elle vise un seul ennemi sans [enemyId] — jamais la sélection
  /// restante d'une carte précédente —, ou si [canPlay] la refuse. Séduite, elle
  /// suit la règle d'une carte ([applyPlayerCardPlay]) ; refusée, elle part quand
  /// même en recharge, et rend `true` (biomes, vague 5, V16).
  bool playSignature(SignatureInstance signature, {String? enemyId}) =>
      _judgedAfter(() => _playSignature(signature, enemyId));

  bool _playSignature(SignatureInstance signature, String? enemyId) {
    final runController = ref.read(runProvider.notifier);
    final runState = runController.currentState;
    final id = signature.data.id;
    final card = signature.asCard;
    final isSingleTarget = card.data.target == CardTarget.singleEnemy;

    // 1. Les refus sans effet. La run se compare par id : une run rechargée
    // reconstruit ses instances (A8).
    if (state.turnPhase != TurnPhase.player || isCombatOver) {
      return false;
    }
    if (!runState.signatures.any((s) => s.data.id == id)) return false;
    if (!state.isSignatureReady(id)) return false;
    if (isSingleTarget && enemyId == null) return false;

    // 2. Mana et cible, avant toute écriture.
    if (!canPlay(card, enemyId)) return false;

    // Le tour à partir duquel elle se rejoue.
    void recharge() => state = state.copyWith(
          signaturesReadyOn: {
            ...state.signaturesReadyOn,
            id: state.turnCount + signature.cooldown,
          },
        );
    final seduced = _drawSeduction(card);
    if (seduced != null && seduced.isRefused) {
      recharge();
      return true;
    }

    // 3. La cible, comme l'écran la pose avant de jouer une carte, puis la
    // résolution, qui paie le mana. Le contrôle de l'étape 2 porte sur le
    // même état : elle réussit.
    if (isSingleTarget) selectEnemy(enemyId);
    final shownTolls = _shownTolls();
    final forbidding = FaultRules.forbidding(state.enemies, card.data.type);
    final dodged = <String>{};
    if (seduced != null) {
      dodged.addAll(_turnOnHero(seduced));
    } else {
      EffectResolver.resolveCard(
        card,
        runController,
        ref.read(deckProvider.notifier),
        this,
        enemyId,
        ref.read(effectRegistryProvider),
        dodgedEnemyIds: dodged,
      );
    }

    // 4. La recharge.
    recharge();
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).cardPlayed(id, signature: true);
    }
    if (seduced != null && isCombatOver) return true;

    // 5. Aucune pile. 6. La suite commune.
    _afterCardPlayed(
      card,
      enemyId: isSingleTarget ? enemyId : null,
      dodgedEnemyIds: dodged,
      shownTolls: shownTolls,
      forbidding: forbidding,
    );
    return true;
  }

  /// Ce qui suit le jeu d'une carte comme celui d'une signature : les
  /// passifs (l'événement générique, celui du type, puis celui de la carte de
  /// dégâts, qui n'atteint pas les reliques), les reliques des deux premiers
  /// événements, puis le nettoyage des morts, la faute que comptent ceux de
  /// [forbidding], dont la loi l'interdisait avant elle (biomes, vague 4, F11),
  /// le déterrement, et enfin le glas, aux seuils [shownTolls] (vague 2, C11,
  /// C14). La marque d'une carte
  /// sortie de la main tombe d'abord, avant qu'un passif la fasse repiocher (C5),
  /// puis chaque miroir note son geste (vague 5, V7).
  /// Un seul chemin : tout ce qui écoute une carte jouée voit une signature jouée
  /// (spec P-43 E4, §4.4 ; Q-P1).
  void _afterCardPlayed(
    CardInstance card, {
    required String? enemyId,
    required Set<String> dodgedEnemyIds,
    required Map<String, int> shownTolls,
    required Set<String> forbidding,
  }) {
    final runController = ref.read(runProvider.notifier);
    releaseLostMark();

    // Une signature compte, résolue comme une carte (A12) ; le compte se
    // remet à zéro de lui-même au tour suivant.
    state = state.recordCardPlayed();
    final watching = MirrorRules.watching(state.enemies, card.effective);
    if (!identical(watching, state.enemies)) {
      state = state.copyWith(enemies: watching);
    }

    TraitSystem.dispatch(
      runController,
      PassiveEvent(
        RelicTrigger.onCardPlayed,
        card: card,
        enemyId: enemyId,
        dodgedEnemyIds: dodgedEnemyIds,
      ),
    );
    final typedTrigger = switch (card.data.type) {
      CardType.attack => RelicTrigger.onAttackPlayed,
      CardType.skill => RelicTrigger.onSkillPlayed,
      CardType.power => RelicTrigger.onPowerPlayed,
      // Une carte Statut ne se joue pas (`EffectResolver.canPlayCard`).
      CardType.status => null,
    };
    if (typedTrigger != null) {
      TraitSystem.dispatch(
        runController,
        PassiveEvent(
          typedTrigger,
          card: card,
          enemyId: enemyId,
          dodgedEnemyIds: dodgedEnemyIds,
        ),
      );
    }
    if (card.effective.dealsDamage) {
      TraitSystem.dispatch(
        runController,
        PassiveEvent(
          RelicTrigger.onDamagingCardPlayed,
          card: card,
          enemyId: enemyId,
          dodgedEnemyIds: dodgedEnemyIds,
        ),
      );
    }

    runController.applyRelics(RelicTrigger.onCardPlayed);
    if (typedTrigger != null) runController.applyRelics(typedTrigger);

    cleanDeadEnemies();
    final counted = FaultRules.counted(state.enemies, forbidding);
    if (!identical(counted, state.enemies)) {
      state = state.copyWith(enemies: counted);
    }
    unearthCard();
    _ringBells(shownTolls);
  }

  /// Le compte que demande chaque cloche du plateau, par id de porteur : lu
  /// avant la carte, c'est celui qui vaut pour elle, même si elle fait passer
  /// le porteur de phase (biomes, vague 2, C13).
  Map<String, int> _shownTolls() => {
        for (final enemy in state.enemies) enemy.id: ?enemy.cardsToToll,
      };

  /// La carte finie, chaque cloche de [shownTolls] qui ne se tait pas la
  /// compte, et sonne si le compte y est (biomes, vague 2, C12 à C16) : le glas
  /// frappe le héros comme tout coup d'ennemi, gel ou non. Rien pour un porteur
  /// parti ou entré pendant la carte, ni sur un combat fini.
  void _ringBells(Map<String, int> shownTolls) {
    for (final MapEntry(key: id, value: threshold) in shownTolls.entries) {
      if (isCombatOver) return;
      final bearer = state.enemies.where((e) => e.id == id).firstOrNull;
      final toll = bearer?.toll;
      if (bearer == null || toll == null || bearer.bell.isSilent) continue;
      final counted = bearer.bell.counted();
      if (counted.count < threshold) {
        updateEnemy(bearer.copyWith(bell: counted));
        continue;
      }
      final strike = _turnPhaseManager.castEffects(
        id,
        [for (final effect in toll.effects) bearer.effectiveEffect(effect)],
      );
      // Relu après le coup : ce que le glas a pu changer sur lui reste.
      state = state.copyWith(
        enemies: [
          for (final enemy in state.enemies)
            enemy.id == id
                ? enemy.copyWith(bell: counted.tolled(strike.hpLost))
                : enemy,
        ],
      );
    }
  }

  /// Applique l'effet de l'intention d'un ennemi
  void resolveEnemyIntent(String enemyId) {
    _turnPhaseManager.resolveEnemyIntent(enemyId);
  }

  /// Les actions de la phase ennemie, une à une (voir [TurnPhaseManager])
  Iterable<EnemyAction> enemyActions() => _turnPhaseManager.enemyActions();

  /// Ouvre le combat côté joueur (statuts, mana, reliques, main d'ouverture)
  void startPlayerCombat() {
    _turnPhaseManager.startPlayerCombat();
  }

  /// Ouvre un tour joueur (mana, reliques, statuts, pioche)
  void startPlayerTurn() {
    _turnPhaseManager.startPlayerTurn();
  }

  /// La fin du tour du joueur : l'obole, le passif et les reliques, la défausse
  /// (biomes, vague 5, V20).
  void endPlayerTurn() => _turnPhaseManager.endPlayerTurn();

  /// Les marques dues du héros le frappent, une par appel, dans la phase
  /// ennemie, après le Feu et le Poison des ennemis ; faux quand il n'y en a
  /// plus (bestiaire, vague 9, A14 ; biomes, vague 2, M51).
  bool strikeNextMark() => _turnPhaseManager.strikeNextMark();

  /// Début de la phase ennemie : son ouverture et le décompte des marques du
  /// héros, la fermeture du tour du joueur et la première vague du Feu ;
  /// vrai si elle s'est jouée (spec P-53, A12).
  bool startEnemyTurn() => _turnPhaseManager.startEnemyTurn();

  /// La vague suivante du Feu ; faux quand la chaîne est finie.
  bool resolveNextFireWave() => _turnPhaseManager.resolveNextFireWave();

  /// Les autres statuts des ennemis, puis le nettoyage des morts.
  void resolveEnemyStatuses() {
    _turnPhaseManager.resolveEnemyStatuses();
  }

  /// La fermeture de la phase ennemie : les marques des ennemis, puis le Feu et
  /// le Poison du héros, et la dette de ses Contrats ; vrai si l'un d'eux l'a
  /// blessé, Armure comprise (biomes, vague 3, M60 ; vague 4, F21).
  bool closeEnemyPhase() => _turnPhaseManager.closeEnemyPhase();

  /// Fin de la phase ennemie : sa fermeture si elle n'est pas jouée, puis roll
  /// intents et retour au joueur
  void endEnemyTurn() {
    _turnPhaseManager.endEnemyTurn();
  }

  /// Calcule et attribue la prochaine intention de l'ennemi
  void rollIntentForEnemy(String enemyId) {
    state = state.copyWith(
      enemies: state.enemies.map((enemy) {
        if (enemy.id != enemyId) return enemy;
        return rollIntent(enemy);
      }).toList(),
    );
  }

  /// Nettoie les morts : un ennemi libre est vaincu et fêté ; un invoqué,
  /// orphelin compris, part sans rien rapporter ni déclencher (spec §5.4,
  /// invariant 5, A25) — l'exclusion se lit ici et nulle part ailleurs.
  /// Celui qui porte un `collapse` tombe, la première fois, au lieu de mourir :
  /// ses pièces prennent sa place, et il n'est vaincu qu'à la dernière brisée
  /// (biomes, vague 2, C18 à C20, C23). Le porteur de `parts` ne l'est de même
  /// qu'à son dernier membre, et chaque membre perdu enrage ceux qui restent
  /// (vague 4, F8, F9). Puis la réserve avance, la meute se recompte, la
  /// victoire attend que plateau et réserve soient vides, invoqués compris
  /// (invariant 2), et que [CombatState.divided] le soit. Le combat continuant,
  /// le porteur mort ou tombé rend les cartes de sa fosse (C6), le voleur celle
  /// qu'il tient (vague 5, V13), et ses Contrats
  /// s'éteignent ([endContractsOf]). Un porteur de
  /// sac, invoqué ou membre compris, rend son or à sa mort, avant la récompense
  /// (vague 3, M65).
  void cleanDeadEnemies() {
    final runController = ref.read(runProvider.notifier);
    final List<EnemyInstance> standing = [];
    final List<EnemyInstance> defeated = [];
    final divided = [...state.divided];
    final goneIds = <String>{};

    void defeat(EnemyInstance enemy) {
      _returnSack(enemy);
      if (enemy.summonerId != null) return;
      defeated.add(enemy);
      runController.onEnemyKilled();
    }

    for (final enemy in state.enemies) {
      if (enemy.stats.currentPv > 0) {
        standing.add(enemy);
        continue;
      }
      goneIds.add(enemy.id);
      final at = divided.indexWhere((d) => d.holds(enemy.id));
      if (at != -1) {
        _returnSack(enemy);
        final broken = divided[at].withBroken(enemy.id);
        if (broken.isDefeated) {
          divided.removeAt(at);
          defeat(broken.enemy);
        } else {
          divided[at] = broken;
        }
      } else if (CollapseRules.falls(enemy)) {
        final pieces = _piecesOf(enemy);
        standing.addAll([for (final (entrant, _) in pieces) entrant]);
        divided.add(
          FallenEnemy(
            enemy: CollapseRules.stripped(enemy),
            fellOnTurn: state.turnCount,
            pieces: {for (final (entrant, piece) in pieces) entrant.id: piece},
          ),
        );
      } else {
        defeat(enemy);
      }
    }
    if (goneIds.isEmpty) return;
    endContractsOf(goneIds);
    final remainingEnemies = PartsRules.enraged(
      standing,
      PartsRules.rages(state.divided, divided),
    );

    // La file avance tant que sa tête tient sur le plateau restant (A5, A18) ;
    // chaque entrant tire sur le plateau où il arrive (A27). Les survivants
    // gardent l'intention annoncée (B171).
    final List<EnemyInstance> nextPending = List.from(state.pendingEnemies);
    final entering = _reserveEntrants(
      remainingEnemies,
      divided.whereType<FallenEnemy>(),
      nextPending,
    );
    final (enemies: entrants, :bearers) =
        opened(nextPending.take(entering));
    divided.addAll(bearers);
    final arrival = [...remainingEnemies, ...entrants];
    for (final incoming in entrants) {
      remainingEnemies.add(rollIntent(incoming, board: arrival));
    }
    nextPending.removeRange(0, entering);

    String? nextSelected = state.selectedEnemyId;
    if (nextSelected != null &&
        !remainingEnemies.any((e) => e.id == nextSelected)) {
      nextSelected = null;
    }

    final bool isCombatEnded =
        remainingEnemies.isEmpty && nextPending.isEmpty && divided.isEmpty;
    if (!isCombatEnded) returnStolenCards(goneIds);

    final cleaned = state.copyWith(
      enemies: PackRules.refresh(remainingEnemies),
      pendingEnemies: nextPending,
      defeatedEnemies: [...state.defeatedEnemies, ...defeated],
      divided: divided,
      selectedEnemyId: nextSelected,
      clearSelectedEnemy: nextSelected == null,
      pit: isCombatEnded ? null : _pitOnceGone(goneIds),
    );
    if (isCombatEnded) {
      winCombat(cleaned);
    } else {
      state = cleaned;
    }
  }

  /// L'or du sac de [enemy], qui meurt, revient au héros (biomes, vague 3, M57,
  /// M65), sans bonus de gain ; celui d'un voleur sans sac est perdu (B57).
  void _returnSack(EnemyInstance enemy) {
    final gold = SackRules.returnedOnDeath(enemy);
    if (gold > 0) ref.read(inventoryProvider.notifier).returnGold(gold);
  }

  /// Les pièces de [enemy], qui tombe (biomes, vague 2, C19, C20), dans l'ordre
  /// de son `collapse`, chacune avec ce que la briser lui coûte : à son échelle,
  /// marquées de son id comme des invoqués, et sans intention. Les six ennemis
  /// du plateau n'en refusent aucune.
  static List<(EnemyInstance, CollapsePiece)> _piecesOf(EnemyInstance enemy) =>
      [
        for (final piece in enemy.data.collapse!.pieces)
          (
            _scaledLike(enemy, enemy.data.entrants[piece.enemyId]!)
                .copyWith(summonerId: enemy.id),
            piece,
          ),
      ];

  /// Combien de têtes de [queue] entrent sur [board] : autant qu'il en tient à
  /// côté des pièces des ennemis [fallen], et qu'il en tiendra une fois ceux-ci
  /// relevés à leur place — leur chute ne libère rien.
  static int _reserveEntrants(
    List<EnemyInstance> board,
    Iterable<FallenEnemy> fallen,
    List<EnemyInstance> queue,
  ) {
    final now = EncounterSystem.boardEntrants(board, queue);
    if (fallen.isEmpty) return now;
    final risen = [
      for (final enemy in board)
        if (!fallen.any((f) => f.holds(enemy.id))) enemy,
      for (final f in fallen) f.enemy,
    ];
    return min(now, EncounterSystem.boardEntrants(risen, queue));
  }

  /// Met à jour l'instance interne d'un ennemi
  void updateEnemy(EnemyInstance updatedEnemy) {
    state = state.copyWith(
      enemies: state.enemies
          .map((e) => e.id == updatedEnemy.id ? updatedEnemy : e)
          .toList(),
    );
  }

  /// L'intention suivante d'un ennemi, tirée dans la liste de sa phase et
  /// selon le mode de cette liste (bestiaire, vague 6, A9 ; spec P-05 vague
  /// 5, §4.3) : l'ouverture de la phase d'abord, une fois (vague 10, A17) ; puis,
  /// en cycle, celle de son pas, ou la première après elle que `skipUnless` ne
  /// fait pas sauter (A22), et le pas suivant modulo la longueur ; pondéré, un
  /// tirage du dé, le pas inchangé ; sous condition, la première dont la
  /// condition tient sur [board] (le plateau courant par défaut), sinon la
  /// dernière. Sans intention, il n'en a pas, et ne fait rien (A10). L'annonce
  /// écrit aussi la cible d'une intention qui vise un allié, lue sur [board],
  /// seuil compris, nulle sinon (vague 8, A7), et le reste de ce qu'une annonce
  /// fige ([EnemyInstance.announcing]).
  EnemyInstance rollIntent(
    EnemyInstance enemy, {
    Iterable<EnemyInstance>? board,
  }) {
    final intents = enemy.currentIntents;
    if (intents.isEmpty) return enemy.copyWith(clearIntent: true);
    final onBoard = board ?? state.enemies;
    final opening = enemy.data.openingAt(enemy.phaseIndex);
    final (intent, step) = enemy.intentStep < opening.length
        ? (opening[enemy.intentStep], enemy.intentStep + 1)
        : switch (enemy.currentIntentMode) {
            IntentMode.cycle => _nextInCycle(enemy, opening.length, onBoard),
            IntentMode.weighted => (_drawn(intents), enemy.intentStep),
            IntentMode.conditional => (
                intents.firstWhere(
                  (intent) =>
                      intent.when == null ||
                      _holds(intent.when!, intent, enemy, onBoard),
                ),
                enemy.intentStep,
              ),
          };
    final target = SupportRules.targetOf(enemy, intent, onBoard);
    return enemy.announcing(intent, step: step, targetId: target);
  }

  /// L'intention que le cycle de [enemy], ses [opening] pas d'ouverture passés,
  /// annonce sur [board], et le pas qui la suit. Le chargement garantit une
  /// intention qui ne se saute pas.
  static (EnemyIntent, int) _nextInCycle(
    EnemyInstance enemy,
    int opening,
    Iterable<EnemyInstance> board,
  ) {
    final intents = enemy.currentIntents;
    final from = enemy.intentStep - opening;
    final at = Iterable.generate(
      intents.length,
      (i) => (from + i) % intents.length,
    ).firstWhere((i) {
      final needed = intents[i].skipUnless;
      return needed == null || _holds(needed, intents[i], enemy, board);
    });
    return (intents[at], opening + (at + 1) % intents.length);
  }

  /// Un seul jet du dé sous la somme des poids : l'intention dont
  /// l'intervalle cumulé, dans l'ordre du fichier, le contient (D14).
  EnemyIntent _drawn(List<EnemyIntent> intents) {
    final total = intents.fold(0, (sum, intent) => sum + intent.weight!);
    var roll = ref.read(intentRandomProvider).nextInt(total);
    for (final intent in intents) {
      roll -= intent.weight!;
      if (roll < 0) return intent;
    }
    return intents.last;
  }

  /// Vrai si [condition], écrite sur [intent], tient pour [enemy] sur
  /// [board] : l'état des seuls ennemis, jamais celui du héros (B166).
  static bool _holds(
    IntentCondition condition,
    EnemyIntent intent,
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
  ) =>
      switch (condition) {
        IntentCondition.canSummon => PackRules.canSummon(enemy, board),
        IntentCondition.hasTarget =>
          SupportRules.targetOf(enemy, intent, board) != null,
        IntentCondition.hasOthers =>
          SupportRules.othersOf(enemy, board).isNotEmpty,
      };
}

/// Le dé du tirage pondéré des intentions (spec P-05 vague 5, A28) : les
/// tests le remplacent par une graine.
final intentRandomProvider = Provider<Random>((ref) => Random());

final combatProvider = NotifierProvider<CombatController, CombatState>(CombatController.new);
