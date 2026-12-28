import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/combat_state.dart';
import '../../models/event_state.dart';
import '../../models/inventory_state.dart';
import '../../models/journal/act_report.dart';
import '../../models/journal/combat_record.dart';
import '../../models/journal/journal_event.dart';
import '../../models/map_node.dart';
import '../../models/shop_state.dart';
import '../../services/content_editor/content_editor_providers.dart';
import '../../services/game_data_service.dart';
import '../services/journal/journal_files.dart';
import '../services/journal/journal_providers.dart';
import '../services/level_up_reward_service.dart';
import '../systems/biome_rules.dart';
import '../systems/journal/act_report_rules.dart';
import '../systems/journal/combat_tally.dart';
import '../systems/journal/encounter_record.dart';
import '../systems/journal/node_snapshot.dart';
import 'combat_controller.dart';
import 'deck_controller.dart';
import 'event_controller.dart';
import 'inventory_controller.dart';
import 'reward_controller.dart';
import 'run_controller.dart';
import 'run_location_providers.dart';
import 'shop_controller.dart';

/// Pourquoi une run se clot dans le journal.
enum RunEndCause { death, abandoned, reloaded, won }

/// Une ligne de la vue du combat en cours : un acteur et son état.
@immutable
class ActorLine {
  const ActorLine({
    required this.label,
    required this.hp,
    required this.maxHp,
    required this.armor,
    required this.detail,
  });

  final String label;
  final int hp;
  final int maxHp;
  final int armor;
  final String detail;
}

/// Le combat en cours, tel que l'onglet du journal le montre.
@immutable
class LiveCombatView {
  const LiveCombatView({
    required this.nodeType,
    required this.turn,
    required this.act,
    required this.actors,
    required this.recent,
  });

  final String nodeType;
  final int turn;

  /// L'acte du combat (biomes, L27) ; nul quand il ne se lit pas.
  final EncounterAct? act;
  final List<ActorLine> actors;
  final List<String> recent;
}

/// L'état du journal, lu par l'onglet de debug.
@immutable
class RunJournalState {
  const RunJournalState({
    this.active = false,
    this.fileName,
    this.eventCount = 0,
    this.resumed = false,
    this.heroClass,
    this.reports = const [],
    this.combat,
  });

  final bool active;
  final String? fileName;
  final int eventCount;
  final bool resumed;

  /// La classe du héros de la run, fixée à l'ouverture : c'est elle que les
  /// cibles de classe cherchent (A31).
  final String? heroClass;
  final List<ActReport> reports;
  final LiveCombatView? combat;

  RunJournalState copyWith({
    bool? active,
    String? fileName,
    int? eventCount,
    bool? resumed,
    List<ActReport>? reports,
    LiveCombatView? combat,
    bool clearCombat = false,
  }) {
    return RunJournalState(
      active: active ?? this.active,
      fileName: fileName ?? this.fileName,
      eventCount: eventCount ?? this.eventCount,
      resumed: resumed ?? this.resumed,
      heroClass: heroClass,
      reports: reports ?? this.reports,
      combat: clearCombat ? null : (combat ?? this.combat),
    );
  }
}

/// Le journal de run (debug) : il lit le jeu, n'écrit dans aucun autre
/// fournisseur. Les erreurs d'encodage et d'écriture sur disque sont
/// contenues ; les points d'entrée ne font que de l'arithmétique simple.
class RunJournalController extends Notifier<RunJournalState> {
  /// Les nœuds dont la fin écrit le bilan d'un combat gagné.
  static const _combatNodes = {
    MapNodeType.combat,
    MapNodeType.elite,
    MapNodeType.boss,
  };

  String _runId = '';
  int _seq = 0;

  /// Le combat de la dernière rencontre : ouvert, ou gagné et en attente de la
  /// fin de son nœud ; nul sinon.
  CombatTally? _combat;
  final List<CombatRecord> _actCombats = [];

  /// Les combats finis de l'acte courant, dans l'ordre où ils ont fini.
  List<CombatRecord> get actCombats => List.unmodifiable(_actCombats);

  /// Le journal est-il ouvert ? Lu par les points d'appel lourds, qui ne
  /// calculent rien tant qu'il est fermé. Passer par le notifier évite la
  /// dépendance circulaire avec les contrôleurs que le journal écoute.
  bool get isActive => state.active;

  /// L'économie de l'acte courant.
  EconomyTally _economy = const EconomyTally();

  /// L'acte en cours à la reprise d'une sauvegarde : son point est partiel.
  /// Nul pour une run neuve.
  int? _resumedAct;

  /// La photo du nœud courant, prise à son entrée ; fixée par [openRun].
  late NodeSnapshot _node;

  @override
  RunJournalState build() {
    ref.listen<CombatState>(combatProvider, _onCombatWrite);
    ref.listen<RunState>(runProvider, _onRunWrite);
    ref.listen<InventoryState>(inventoryProvider, _onInventoryWrite);
    ref.listen<DeckState>(deckProvider, _onDeckWrite);
    ref.listen<EventState>(eventProvider, _onEventWrite);
    ref.listen<ShopState>(shopProvider, (_, next) {
      if (state.active) _node.sawShop(next);
    });
    return const RunJournalState();
  }

  /// Ouvre un fichier pour la run que les fournisseurs portent à cet instant
  /// et y écrit `run_start`. Une run illisible laisse le journal fermé : rien
  /// ne remonte à l'appelant, `SaveService.load` compris.
  void openRun({bool resumed = false}) {
    if (!ref.read(journalRecordingGateProvider)) {
      _combat = null;
      state = const RunJournalState();
      return;
    }
    try {
      final folder = ref.read(journalFolderProvider);
      final fs = ref.read(contentFileSystemProvider);
      if (folder != null && fs != null) pruneJournalFolder(fs, folder);
    } catch (error) {
      debugPrint('[journal] elagage impossible : $error');
    }
    final String runId;
    final String fileName;
    final String heroClass;
    final int act;
    final NodeSnapshot node;
    final Map<String, Object?> fields;
    try {
      final run = ref.read(runProvider);
      final deck = ref.read(deckProvider).masterDeck;
      final start = ref.read(journalClockProvider)();
      runId = '${_stamp(start)}-${run.heroClassId}';
      fileName = journalFileName(start, run.heroClassId);
      heroClass = run.heroClassId;
      act = run.act;
      node = _snapshot();
      fields = {
        'hero': run.heroClassId,
        'passive': run.activePassive?.id,
        'deck': [
          for (final card in deck)
            {'id': card.data.id, 'rarity': card.data.rarity.name},
        ],
        'signatures': [for (final s in run.signatures) s.data.id],
        'version': ref.read(journalVersionProvider),
        'resumed': resumed,
        'hp': run.heroStats.currentPv,
        'maxHp': run.heroStats.maxPv,
        'gold': ref.read(inventoryProvider).gold,
      };
    } catch (error) {
      debugPrint('[journal] run illisible, journal ferme : $error');
      _combat = null;
      state = const RunJournalState();
      return;
    }
    _runId = runId;
    _seq = 0;
    _combat = null;
    _actCombats.clear();
    _economy = const EconomyTally();
    _resumedAct = resumed ? act : null;
    _node = node;
    state = RunJournalState(
      active: true,
      fileName: fileName,
      resumed: resumed,
      heroClass: heroClass,
    );
    _emit('run_start', fields);
  }

  /// Écrit `run_end` puis ferme le journal ; sans effet s'il est déjà fermé. Une
  /// run gagnée y écrit son score et ses statistiques (biomes, vague 6, M154).
  void closeRun(RunEndCause cause) {
    if (!state.active) return;
    final run = ref.read(runProvider);
    _emit('run_end', {
      'cause': cause.name,
      'act': run.act,
      'level': run.heroStats.level,
      if (cause == RunEndCause.won) ...{
        'score': run.score!.toJson(),
        'stats': run.stats.toJson(),
      },
    });
    _combat = null;
    state = state.copyWith(active: false, clearCombat: true);
  }

  /// Ouvre le combat de [record] et écrit `encounter` ; la première écriture
  /// du combat qui suit en fixe les références.
  void encounter(EncounterRecord record) {
    if (!state.active) return;
    final run = ref.read(runProvider);
    final hero = run.heroStats;
    _combat = CombatTally(
      record,
      playerPower: ActReportRules.playerPower(
        maxHp: hero.maxPv,
        might: hero.might,
        maxMana: hero.maxMana,
        relics: ref.read(inventoryProvider).relics.length,
        fusionRanks: ref.read(deckProvider).fusionRankSum,
      ),
      expectedPower: ActReportRules.expectedPower(
        level: hero.level,
        act: run.act,
      ),
    );
    final act = _encounterAct();
    _emit('encounter', {
      'biome': act?.biome,
      'location': act?.location,
      'loop': act?.loop,
      'loopPlace': act?.loopPlace,
      'actLevel': act?.level,
      ...record.toJson(),
    });
  }

  /// L'acte de la run, tel que la rencontre le note (biomes, L27) ; nul sans
  /// registre chargé, sans règles de rencontre ou sans lieu.
  EncounterAct? _encounterAct() {
    final rules =
        ref.read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    final location = ref.read(currentLocationProvider);
    if (rules == null || location == null) return null;
    final run = ref.read(runProvider);
    final stage = BiomeRules.stageOf(rules, run.act, location: run.biome);
    return EncounterAct(
      biome: run.biome,
      location: location.id,
      loop: stage.loop,
      loopPlace: stage.place,
      level: stage.level,
    );
  }

  /// Une carte ou, si [signature], une signature jouée.
  void cardPlayed(String cardId, {required bool signature}) {
    final tally = _openCombat;
    if (tally == null) return;
    tally.cardPlayed(cardId, signature: signature);
    _refreshView(ref.read(combatProvider));
  }

  /// L'ennemi [enemyInstanceId] résout son intention : les coups qui suivent,
  /// pendant la phase ennemie, sont les siens.
  void enemyActs(String enemyInstanceId) {
    final tally = _openCombat;
    if (tally == null) return;
    final combat = ref.read(combatProvider);
    final enemy =
        combat.enemies.where((e) => e.id == enemyInstanceId).firstOrNull;
    tally.enemyActs(enemyInstanceId, enemy?.data.nameFr ?? enemyInstanceId);
    _refreshView(combat);
  }

  /// Un coup reçu par le héros : [raw] avant Armure, [absorbed] arrêté par
  /// elle, [hpLost] PV perdus. Son Feu, son Poison et la dette de ses Contrats
  /// ([ownStatus]) tombent dans la phase ennemie sans être le coup d'aucun
  /// ennemi : dans `other`, hors du pic, leur brut redit dans `ownStatusRaw`
  /// (biomes, vague 3, M60 ; vague 4, F21).
  void heroHit({
    required int raw,
    required int absorbed,
    required int hpLost,
    bool ownStatus = false,
  }) {
    final tally = _openCombat;
    if (tally == null) return;
    final combat = ref.read(combatProvider);
    tally.heroHit(
      raw: raw,
      absorbed: absorbed,
      hpLost: hpLost,
      enemyPhase: combat.turnPhase == TurnPhase.enemy,
      ownStatus: ownStatus,
    );
    _refreshView(combat);
  }

  /// Des PV payés pour une carte : ils ne comptent pas dans l'usure, ils se
  /// notent à part (A29).
  void hpPaid(int amount) {
    final tally = _openCombat;
    if (tally == null) return;
    tally.payHp(amount);
  }

  /// La fin du nœud [node] : le bilan du combat qu'il a gagné et les choix de
  /// sa récompense, ou le choix fait à la boutique, au repos, à l'autel.
  void nodeCompleted(MapNode node) {
    if (!state.active) return;
    _closeCombat(node);
    final deck = ref.read(deckProvider).masterDeck;
    final choice = switch (node.type) {
      MapNodeType.shop => _node.shopChoice(
          deck: deck,
          purchasedHeal: ref.read(shopProvider).purchasedHeal,
          price: ShopController.getCardPrice,
        ),
      MapNodeType.rest => _node.restChoice(
          deck: deck,
          hp: ref.read(runProvider).heroStats.currentPv,
        ),
      MapNodeType.relicExchange =>
        _node.altarChoice(ref.read(inventoryProvider).relics),
      _ => null,
    };
    if (choice != null) _emit('choice', choice);
  }

  /// L'XP gagnée : [amount], et [levelsGained] niveaux.
  void xpGained(int amount, int levelsGained) {
    if (!state.active) return;
    _emit('economy', {
      'source': _source(),
      'resource': 'xp',
      'delta': amount,
      'balance': ref.read(runProvider).heroStats.xp,
      'levelsGained': levelsGained,
    });
  }

  /// La récompense de niveau [taken], prise parmi [offered] : leurs raretés
  /// comptent dans l'économie de l'acte.
  void levelUpChosen(DraftChoice taken, List<DraftChoice> offered) {
    if (!state.active) return;
    final counts = Map.of(_economy.levelUpOffered);
    for (final choice in offered) {
      counts[choice.rarity] = (counts[choice.rarity] ?? 0) + 1;
    }
    _economy = _economy.copyWith(levelUpOffered: counts);
    _emit('choice', {
      'kind': 'levelUp',
      'offered': [
        for (final choice in offered)
          {
            'id': choice.data.id,
            'rarity': choice.rarity.name,
            'amount': choice.amount,
          },
      ],
      'taken': [taken.data.id],
    });
  }

  /// Le choix de fin de boucle (biomes, vague 6, M154) : entrer dans la finale,
  /// ou repartir. Il s'écrit après l'`act_end` de l'acte qui l'a ouvert.
  void loopChosen({required bool enters}) {
    if (!state.active) return;
    _emit('choice', {
      'kind': 'loop',
      'offered': [
        {'id': 'continue'},
        {'id': 'enter'},
      ],
      'taken': [enters ? 'enter' : 'continue'],
    });
  }

  /// L'acte se termine : son point, partiel s'il a été repris en cours.
  void actEnded() {
    if (!state.active) return;
    _endAct(partial: ref.read(runProvider).act == _resumedAct);
  }

  /// Écrit `act_end`, garde le point et remet l'acte à zéro.
  void _endAct({required bool partial}) {
    final report = ActReportRules.compute(
      act: ref.read(runProvider).act,
      partial: partial,
      combats: _actCombats,
      economy: _economy.copyWith(
        deckSize: ref.read(deckProvider).masterDeck.length,
      ),
      targets: ref.read(difficultyTargetsProvider),
      heroClass: state.heroClass,
    );
    _emit('act_end', report.toJson(previous: state.reports));
    state = state.copyWith(reports: [...state.reports, report]);
    _actCombats.clear();
    _economy = const EconomyTally();
  }

  /// Une résolution du combat vient de finir, morts comprises des deux côtés :
  /// la run gagnée ou perdue se clôt ici, une fois, et la victoire l'emporte
  /// (biomes, vague 6, W26).
  void combatJudged() {
    if (!state.active) return;
    final run = ref.read(runProvider);
    if (run.isWon) {
      _endRun(victory: true);
    } else if (run.isDead) {
      _endRun(victory: false);
    }
  }

  /// La fin de la run en combat : son combat se clôt, puis l'acte, partiel après
  /// une mort, puis la run.
  void _endRun({required bool victory}) {
    final tally = _combat;
    if (tally != null && tally.started) {
      if (!tally.finished) {
        final combat = ref.read(combatProvider);
        _closeInterval(tally, combat, combat);
        tally.finish(turns: combat.turnCount);
      }
      _combat = null;
      _emit(
        'combat_end',
        tally.endFields(
          victory: victory,
          hpEnd: ref.read(runProvider).heroStats.currentPv,
          rewards: null,
        ),
      );
      _actCombats.add(tally.toRecord(victory: victory));
    }
    _endAct(
      partial: !victory || ref.read(runProvider).act == _resumedAct,
    );
    closeRun(victory ? RunEndCause.won : RunEndCause.death);
  }

  /// Ferme le combat de la dernière rencontre à la fin de [node]. Gagné sur
  /// un nœud de combat : écrit `combat_end`, garde le bilan et écrit les
  /// choix de la récompense. Sinon (gagné ailleurs, ou jamais fini) : oublié.
  void _closeCombat(MapNode node) {
    final tally = _combat;
    if (tally == null) return;
    _combat = null;
    if (tally.finished && _combatNodes.contains(node.type)) {
      _emit(
        'combat_end',
        tally.endFields(
          victory: true,
          hpEnd: ref.read(runProvider).heroStats.currentPv,
          rewards: _rewards(),
        ),
      );
      _actCombats.add(tally.toRecord(victory: true));
      _rewardChoices();
    }
    state = state.copyWith(clearCombat: true);
  }

  /// Les choix de la récompense : la relique tirée, les cartes du boss.
  void _rewardChoices() {
    final rewards = ref.read(rewardProvider);
    final relic = rewards.rolledRelic;
    if (relic != null) {
      _emit('choice', {
        'kind': 'relic',
        'offered': [
          {'id': relic.id, 'rarity': relic.rarity.name},
        ],
        'taken': [if (rewards.isRelicCollected) relic.id],
      });
    }
    if (rewards.rolledCards.isNotEmpty) {
      _emit('choice', {
        'kind': 'bossCards',
        'offered': [
          for (final card in rewards.rolledCards)
            {'id': card.data.id, 'rarity': card.rarity.name},
        ],
        'taken': [for (final card in rewards.selectedCards) card.data.id],
      });
    }
  }

  /// Les récompenses de la victoire, lues dans `rewardProvider`.
  Map<String, Object?> _rewards() {
    final rewards = ref.read(rewardProvider);
    final relic = rewards.rolledRelic;
    return {
      'gold': rewards.goldGained,
      'xp': rewards.xpGained,
      'foundCards': [for (final card in rewards.foundCards) card.data.id],
      'relic': relic == null
          ? null
          : {
              'id': relic.id,
              'rarity': relic.rarity.name,
              'taken': rewards.isRelicCollected,
            },
      'bossCards': rewards.rolledCards.isEmpty
          ? null
          : {
              'offered': [for (final card in rewards.rolledCards) card.data.id],
              'taken': [for (final card in rewards.selectedCards) card.data.id],
            },
    };
  }

  /// Le combat ouvert, références fixées et pas encore gagné ; nul sinon, ou
  /// si le journal est fermé.
  CombatTally? get _openCombat {
    final tally = _combat;
    if (!state.active || tally == null || !tally.started || tally.finished) {
      return null;
    }
    return tally;
  }

  /// Une écriture du combat : les références à la première, sinon les coups
  /// sur les ennemis, puis les passages de phase et la victoire.
  void _onCombatWrite(CombatState? prev, CombatState next) {
    final tally = _combat;
    if (!state.active || tally == null || tally.finished) return;
    final run = ref.read(runProvider);
    if (!tally.started) {
      tally.start(
        enemyHpStart: [...next.enemies, ...next.pendingEnemies]
            .fold(0, (sum, e) => sum + e.stats.currentPv),
        heroHpStart: run.heroStats.currentPv,
        heroMaxHp: run.heroStats.maxPv,
      );
      _refreshView(next);
      return;
    }
    if (prev == null) return;
    final phaseChanged = prev.turnPhase != next.turnPhase;
    tally.observeEnemies(
      prev.enemies,
      next.enemies,
      phaseChanged: phaseChanged,
    );
    if (!prev.isCombatEnded && next.isCombatEnded) {
      _closeInterval(tally, prev, next);
      tally.finish(turns: next.turnCount);
    } else if (phaseChanged) {
      _closeInterval(tally, prev, next);
      if (next.turnPhase == TurnPhase.enemy) tally.countEnemyTurn();
    }
    _refreshView(next);
  }

  /// Écrit le `turn_end` du camp dont [prev] porte la phase.
  void _closeInterval(CombatTally tally, CombatState prev, CombatState next) {
    final run = ref.read(runProvider);
    _emit(
      'turn_end',
      tally.closeInterval(
        side: prev.turnPhase == TurnPhase.player ? 'hero' : 'enemies',
        turn: prev.turnCount,
        heroId: run.heroClassId,
        hero: run.heroStats,
        enemies: next.enemies,
      ),
    );
  }

  /// Une écriture de la run : la photo d'un nœud où l'on entre ; pendant un
  /// combat ouvert, PV du héros perdus ou rendus, Mana dépensé pendant son
  /// tour ; hors combat, un mouvement de PV ou de PV max ; puis la mort du
  /// héros, que la résolution en cours laisse juger à sa fin ([combatJudged]).
  void _onRunWrite(RunState? prev, RunState next) {
    if (!state.active || prev == null) return;
    if (prev.currentNodeId != next.currentNodeId) _node = _snapshot();
    final pending = _combat;
    if (pending == null || pending.finished) _hpOutsideCombat(prev, next);
    final tally = _openCombat;
    if (tally != null) {
      final hpDelta = next.heroStats.currentPv - prev.heroStats.currentPv;
      final manaSpent = prev.heroStats.currentMana - next.heroStats.currentMana;
      final combat = ref.read(combatProvider);
      if (hpDelta != 0) tally.heroHpChanged(hpDelta);
      if (manaSpent > 0 && combat.turnPhase == TurnPhase.player) {
        tally.spendMana(manaSpent);
      }
      if (hpDelta != 0 || prev.heroStats.armure != next.heroStats.armure) {
        _refreshView(combat, run: next);
      }
    }
    if (!prev.isDead &&
        next.isDead &&
        !ref.read(combatProvider.notifier).isResolving) {
      _endRun(victory: false);
    }
  }

  /// Des PV ou des PV max qui bougent hors d'un combat ouvert : repos,
  /// boutique, événement, niveau, récompense. Ceux du combat vont dans son
  /// bilan.
  void _hpOutsideCombat(RunState prev, RunState next) {
    final delta = next.heroStats.currentPv - prev.heroStats.currentPv;
    final maxDelta = next.heroStats.maxPv - prev.heroStats.maxPv;
    if (delta == 0 && maxDelta == 0) return;
    _emit('economy', {
      'source': _source(),
      'resource': 'hp',
      'delta': delta,
      'balance': next.heroStats.currentPv,
      'maxDelta': maxDelta,
      'maxHp': next.heroStats.maxPv,
    });
  }

  /// Un mouvement d'or.
  void _onInventoryWrite(InventoryState? prev, InventoryState next) {
    if (!state.active || prev == null) return;
    final delta = next.gold - prev.gold;
    if (delta == 0) return;
    _economy = delta > 0
        ? _economy.copyWith(goldGained: _economy.goldGained + delta)
        : _economy.copyWith(goldSpent: _economy.goldSpent - delta);
    _emit('economy', {
      'source': _source(),
      'resource': 'gold',
      'delta': delta,
      'balance': next.gold,
    });
  }

  /// Un mouvement du deck : des cartes entrées ou sorties du `masterDeck`.
  void _onDeckWrite(DeckState? prev, DeckState next) {
    if (!state.active ||
        prev == null ||
        identical(prev.masterDeck, next.masterDeck)) {
      return;
    }
    final diff = deckDiff(prev.masterDeck, next.masterDeck);
    if (diff.added.isEmpty && diff.removed.isEmpty) return;
    _economy = _economy.copyWith(
      cardsAdded: _economy.cardsAdded + diff.added.length,
      cardsRemoved: _economy.cardsRemoved + diff.removed.length,
    );
    _emit('economy', {
      'source': _source(),
      'resource': 'deck',
      'added': diff.added,
      'removed': diff.removed,
      'balance': next.masterDeck.length,
    });
  }

  /// Le choix d'un événement, au moment où il se résout.
  void _onEventWrite(EventState? prev, EventState next) {
    final event = next.activeEvent;
    final taken = next.selectedChoice;
    if (!state.active ||
        (prev?.isResolved ?? false) ||
        !next.isResolved ||
        event == null ||
        taken == null) {
      return;
    }
    _emit('choice', {
      'kind': 'event',
      'offered': [
        for (var i = 0; i < event.choices.length; i++) {'id': '${event.id}#$i'},
      ],
      'taken': ['${event.id}#${event.choices.indexOf(taken)}'],
    });
  }

  /// D'où vient un mouvement d'économie : le combat ouvert, sa récompense,
  /// sinon le type du nœud courant, sinon la carte.
  String _source() {
    final tally = _combat;
    if (tally != null) return tally.finished ? 'reward' : 'combat';
    return ref.read(runProvider).currentNodeType?.name ?? 'map';
  }

  /// La photo du nœud courant, lue dans le deck, l'inventaire et la run.
  NodeSnapshot _snapshot() => NodeSnapshot(
        deck: ref.read(deckProvider).masterDeck,
        relics: ref.read(inventoryProvider).relics,
        hp: ref.read(runProvider).heroStats.currentPv,
      );

  /// La vue du combat en cours, lue dans [combat] et dans la run ([run] si
  /// elle vient d'être écrite).
  void _refreshView(CombatState combat, {RunState? run}) {
    final tally = _combat;
    if (tally == null) return;
    final stats = run?.heroStats ?? ref.read(runProvider).heroStats;
    state = state.copyWith(
      combat: LiveCombatView(
        nodeType: tally.record.nodeType.name,
        turn: combat.turnCount,
        act: _encounterAct(),
        actors: [
          ActorLine(
            label: 'Héros',
            hp: stats.currentPv,
            maxHp: stats.maxPv,
            armor: stats.armure,
            detail: 'Puissance ${stats.might}',
          ),
          for (final enemy in combat.enemies)
            ActorLine(
              label: enemy.data.nameFr,
              hp: enemy.stats.currentPv,
              maxHp: enemy.stats.maxPv,
              armor: enemy.stats.armure,
              detail: enemy.effectiveIntent?.nameFr ?? '—',
            ),
        ],
        recent: tally.recent,
      ),
    );
  }

  void _emit(String type, Map<String, Object?> fields) {
    if (!state.active) return;
    final String line;
    try {
      final run = ref.read(runProvider);
      line = JournalEvent(
        seq: _seq + 1,
        at: ref.read(journalClockProvider)(),
        runId: _runId,
        act: run.act,
        level: run.heroStats.level,
        nodeId: run.currentNodeId,
        type: type,
        fields: fields,
      ).toJsonLine();
    } catch (error) {
      debugPrint('[journal] evenement illisible : $type : $error');
      return;
    }
    _seq++;
    final fileName = state.fileName!;
    for (final sink in ref.read(journalSinksProvider)) {
      sink.write(fileName, line);
    }
    state = state.copyWith(eventCount: state.eventCount + 1);
  }

  /// `aaaammjj-hhmmss`.
  static String _stamp(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year.toString().padLeft(4, '0')}${two(t.month)}${two(t.day)}-'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }
}

final runJournalProvider =
    NotifierProvider<RunJournalController, RunJournalState>(
      RunJournalController.new,
    );
