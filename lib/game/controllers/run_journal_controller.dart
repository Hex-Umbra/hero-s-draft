import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/journal/act_report.dart';
import '../../models/journal/journal_event.dart';
import '../services/journal/journal_providers.dart';
import 'deck_controller.dart';
import 'inventory_controller.dart';
import 'run_controller.dart';

/// Pourquoi une run se clot dans le journal.
enum RunEndCause { death, abandoned, reloaded }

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
    required this.finalBudget,
    required this.price,
    required this.actors,
    required this.recent,
  });

  final String nodeType;
  final int turn;
  final double finalBudget;
  final double price;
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
    this.reports = const [],
    this.combat,
  });

  final bool active;
  final String? fileName;
  final int eventCount;
  final bool resumed;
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
      reports: reports ?? this.reports,
      combat: clearCombat ? null : (combat ?? this.combat),
    );
  }
}

/// Le journal de run (debug) : il lit le jeu, n'écrit dans aucun autre
/// fournisseur, et ne laisse jamais une erreur remonter jusqu'au jeu.
class RunJournalController extends Notifier<RunJournalState> {
  String _runId = '';
  int _seq = 0;

  @override
  RunJournalState build() => const RunJournalState();

  /// Ouvre un fichier pour la run que les fournisseurs portent à cet instant
  /// et y écrit `run_start`.
  void openRun({bool resumed = false}) {
    final run = ref.read(runProvider);
    final deck = ref.read(deckProvider).masterDeck;
    final start = ref.read(journalClockProvider)();
    _runId = '${_stamp(start)}-${run.heroClassId}';
    _seq = 0;
    state = RunJournalState(
      active: true,
      fileName: journalFileName(start, run.heroClassId),
      resumed: resumed,
    );
    _emit('run_start', {
      'hero': run.heroClassId,
      'passive': run.activePassive?.id,
      'deck': [
        for (final card in deck)
          {'id': card.data.id, 'rarity': card.data.rarity.name},
      ],
      'signatures': [for (final s in run.signatures) s.data.id],
      'version': const String.fromEnvironment('FLUTTER_BUILD_NAME').isEmpty
          ? null
          : const String.fromEnvironment('FLUTTER_BUILD_NAME'),
      'resumed': resumed,
      'hp': run.heroStats.currentPv,
      'maxHp': run.heroStats.maxPv,
      'gold': ref.read(inventoryProvider).gold,
    });
  }

  /// Écrit `run_end` puis ferme le journal ; sans effet s'il est déjà fermé.
  void closeRun(RunEndCause cause) {
    if (!state.active) return;
    final run = ref.read(runProvider);
    _emit('run_end', {
      'cause': cause.name,
      'act': run.act,
      'level': run.heroStats.level,
    });
    state = state.copyWith(active: false, clearCombat: true);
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
