import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/game_data_service.dart';
import 'final_boss_memory_controller.dart';

/// Le jeu est prêt : ses données sont chargées et la mémoire du boss final est
/// lue (biomes, vague 7, H9 ter). L'accueil l'attend : une run naît face au boss
/// que la mémoire désigne, et ne doit jamais la devancer.
final gameReadyProvider = FutureProvider<void>((ref) async {
  final memory = ref.watch(finalBossMemoryOrchestratorProvider.future);
  await ref.watch(gameDataLoaderProvider.future);
  await memory;
});
