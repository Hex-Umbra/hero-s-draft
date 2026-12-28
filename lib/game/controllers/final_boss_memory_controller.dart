import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/data/enemy_dialogues.dart';
import '../../models/final_boss_memory.dart';
import '../../services/final_boss_memory_service.dart';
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

  /// Le combat contre lui s'ouvre, noté avant toute scène (M138). Rend ce qu'il
  /// dit : le dialogue que choisit le menu de debug, sinon celui du passé du
  /// joueur.
  DialogueSituation enterFight() {
    final greeting = ref.read(debugRunProvider).dialogue ?? state.greeting;
    _write(state.entered());
    return greeting;
  }

  void lost() => _write(state.lost());

  void won(String heroClass) => _write(state.won(heroClass));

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
