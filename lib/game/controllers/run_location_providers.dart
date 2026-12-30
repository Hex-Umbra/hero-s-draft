import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/data/location_data.dart';
import '../../services/game_data_service.dart';
import '../systems/biome_rules.dart';
import 'run_controller.dart';

/// Le lieu où se joue l'acte de la run (biomes, vague 1, L7) : celui de son
/// biome (`BiomeRules.locationOf`). Nul tant que le registre n'est pas chargé :
/// les écrans gardent alors leur fond d'origine (spec P-05, vague 2, B76).
///
/// L'ouverture d'un acte ne lit ni ce provider ni le suivant : ils décrivent
/// l'acte quitté jusqu'à ce que la run s'écrive (L8).
final currentLocationProvider = Provider<LocationAssets?>((ref) {
  final registry = ref.watch(gameDataLoaderProvider).valueOrNull;
  if (registry == null) return null;
  return BiomeRules.locationOf(
    ref.watch(runProvider.select((run) => run.biome)),
    loop: registry.encounterRules?.loop,
    locations: registry.locations,
  );
});

/// Les boss du lieu où se joue l'acte, le seul de la run dans la finale ; vide
/// sans lieu.
final currentBossIdsProvider = Provider<List<String>>(
  (ref) =>
      ref
          .watch(gameDataLoaderProvider)
          .valueOrNull
          ?.bossIdsOf(
            ref.watch(currentLocationProvider)?.id,
            finalBossClass:
                ref.watch(runProvider.select((run) => run.finalBossClass)),
          ) ??
      const [],
);
