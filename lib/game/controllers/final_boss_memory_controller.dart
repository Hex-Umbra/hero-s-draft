import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/data/enemy_dialogues.dart';
import '../../models/final_boss_memory.dart';
import '../../services/final_boss_memory_service.dart';
import '../../services/game_data_service.dart';
import 'checkpoint_controller.dart';
import 'combat_controller.dart';
import 'debug_run_controller.dart';
import 'run_controller.dart';

/// La mémoire du boss final (biomes, vague 6, W30). Une run de debug la lit sans
/// jamais l'écrire (M154) : le verrou est ici, et non chez les appelants.
class FinalBossMemoryNotifier extends Notifier<FinalBossMemory> {
  @override
  FinalBossMemory build() => const FinalBossMemory();

  /// Relit la mémoire persistée. Appelé une seule fois, au démarrage.
  Future<void> hydrate() async {
    state = await FinalBossMemoryService.load();
  }

  /// Vrai si le boss de la run est celui dont cette mémoire garde le passé. Un
  /// autre vient d'une partie née avant la dernière victoire, ou du menu de debug
  /// (biomes, vague 7, H9 bis).
  bool get _knowsBoss {
    final registry = ref.read(gameDataLoaderProvider).valueOrNull;
    return identical(
      registry?.finalBossOf(ref.read(runProvider).finalBossClass),
      registry?.finalBossOf(state.lastVictor),
    );
  }

  /// Le combat contre le boss de la run s'ouvre, noté avant toute scène (M138).
  /// Rend ce qu'il dit : le dialogue que choisit le menu de debug, sinon celui du
  /// passé du joueur ; un autre boss que celui de la mémoire n'a pas de passé.
  DialogueSituation enterFight() {
    final chosen = ref.read(debugRunProvider).dialogue;
    if (!_knowsBoss) return chosen ?? DialogueSituation.firstFight;
    final greeting = chosen ?? state.greeting;
    _write(state.entered());
    return greeting;
  }

  void lost() {
    if (_knowsBoss) _write(state.lost());
  }

  /// Un héros de la classe [heroClass] a vaincu le boss final, quel qu'il soit :
  /// il prend sa place, sans rien savoir du joueur (vague 7, M172).
  void won(String heroClass) =>
      _write(FinalBossMemory(lastVictor: heroClass));

  /// Une run naît : le combat laissé ouvert n'est plus à reprendre.
  void newRun() => _write(state.forNewRun());

  void _write(FinalBossMemory memory) {
    if (ref.read(debugRunProvider).isDebugRun) return;
    if (identical(memory, state)) return;
    state = memory;
    FinalBossMemoryService.save(memory);
  }
}

final finalBossMemoryProvider =
    NotifierProvider<FinalBossMemoryNotifier, FinalBossMemory>(
  FinalBossMemoryNotifier.new,
);

/// Charge la mémoire persistée une seule fois, au démarrage, puis y écrit la fin
/// des combats contre le boss final : la victoire quand la run est gagnée, la
/// défaite quand le héros meurt pour de bon, la résolution en cours finie comme
/// pour `autosaveOrchestratorProvider`. Tombés ensemble, c'est une victoire et
/// aucune défaite (M142). À lire une fois au démarrage de l'app (voir
/// main.dart).
final finalBossMemoryOrchestratorProvider = FutureProvider<void>((ref) {
  final memory = ref.read(finalBossMemoryProvider.notifier);
  void judge() {
    final run = ref.read(runProvider);
    if (run.isDead && !run.isWon) memory.lost();
  }

  ref.listen<bool>(runProvider.select((run) => run.isDead), (_, isDead) {
    if (isDead && !ref.read(combatProvider.notifier).isResolving) judge();
  });
  ref.listen<int>(combatVerdictProvider, (_, _) => judge());
  ref.listen<bool>(runProvider.select((run) => run.isWon), (_, isWon) {
    if (isWon) memory.won(ref.read(runProvider).heroClassId);
  });
  return memory.hydrate();
});
