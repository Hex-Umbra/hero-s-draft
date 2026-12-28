import 'dart:math' show Random;

import '../../models/data/enemy_call.dart';
import '../../models/data/enemy_data.dart';
import 'encounter_system.dart';

/// Le tirage pur d'un `call` (biomes, vague 6, W18).
abstract final class CallRules {
  /// Les espèces de [call], tirées à parts égales dans [pool] : ordinaires, de
  /// son tier naturel, d'un lieu de [visited], jamais une de [called], et chacune
  /// d'un lieu différent — une espèce de deux lieux compte pour l'un ou l'autre.
  /// Un tirage qui ne laisserait aucune suite est écarté d'avance. Des lieux trop
  /// pauvres cèdent d'abord la différence des lieux, puis le nombre.
  static List<EnemyData> draw(
    EnemyCall call, {
    required Iterable<EnemyData> pool,
    required Iterable<String> visited,
    required Set<String> called,
    required Random random,
  }) {
    final left = [
      for (final species in pool)
        if (EncounterSystem.isDrawable(species) &&
            species.parts == null &&
            species.tier == call.tier &&
            !called.contains(species.id) &&
            species.locations.any(visited.contains))
          species,
    ];
    final drawn = <EnemyData>[];
    while (drawn.length < call.count && left.isNotEmpty) {
      final fitting = [
        for (final species in left)
          if (_completes([...drawn, species], left, call.count, visited))
            species,
      ];
      final among = fitting.isEmpty ? left : fitting;
      final species = among[random.nextInt(among.length)];
      drawn.add(species);
      left.remove(species);
    }
    return drawn;
  }

  /// Vrai si [drawn], complété par des espèces de [left], peut atteindre [count]
  /// espèces de lieux différents.
  static bool _completes(
    List<EnemyData> drawn,
    List<EnemyData> left,
    int count,
    Iterable<String> visited,
  ) =>
      haveOwnPlaces(drawn, visited) &&
      (drawn.length >= count ||
          left.any((next) =>
              !drawn.contains(next) &&
              _completes([...drawn, next], left, count, visited)));

  /// Vrai si chacune de [species] peut venir d'un lieu de [visited] qui n'est
  /// celui d'aucune autre.
  static bool haveOwnPlaces(
    List<EnemyData> species,
    Iterable<String> visited,
  ) {
    if (species.isEmpty) return true;
    final rest = species.sublist(1);
    return species.first.locations.any((place) =>
        visited.contains(place) &&
        haveOwnPlaces(rest, visited.where((other) => other != place)));
  }
}
