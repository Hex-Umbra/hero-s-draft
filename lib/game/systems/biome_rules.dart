import 'dart:math';

import '../../models/act_stage.dart';
import '../../models/data/encounter_rules_data.dart';
import '../../models/data/location_data.dart';

/// Les règles pures des biomes d'une run (biomes, vague 1, L5 à L9) : la
/// boucle et la place d'un acte, son niveau, l'ordre d'une boucle, et le lieu qui
/// joue un biome.
abstract final class BiomeRules {
  /// La boucle et la place de l'acte [act], comptées à partir de 1 ; une
  /// boucle a la longueur de l'ordre de [loop]. Un acte sous 1 se lit comme
  /// l'acte 1. Fausses dans la finale : [stageOf] les dit pour une run.
  static ({int loop, int place}) positionAt(int act, BiomeLoop loop) {
    final index = max(act, 1) - 1;
    final length = loop.order.length;
    return (loop: index ~/ length + 1, place: index % length + 1);
  }

  /// L'acte [act] joué à [location], un biome ou le lieu qui le joue, nul s'il
  /// n'est pas connu. Son niveau est celui de sa place, plus la hausse de chaque
  /// boucle accomplie (M10). La finale, elle, prend le niveau de la dernière
  /// place de la boucle accomplie, plus son bonus (biomes, vague 6, W2, A12) :
  /// son acte est le premier d'une boucle qui ne s'ouvre pas.
  static ActStage stageOf(
    EncounterRulesData rules,
    int act, {
    required String? location,
  }) {
    final LevelRules(:places, :perLoop) = rules.levels;
    final (:loop, :place) = positionAt(act, rules.loop);
    final finale = rules.finale;
    if (finale == null || location != finale.location) {
      return ActStage(
        act: act,
        loop: loop,
        place: place,
        level: places[place - 1] + (loop - 1) * perLoop,
      );
    }
    final completed = max(loop - 1, 1);
    return ActStage.finale(
      act: act,
      loop: completed,
      level: places.last + (completed - 1) * perLoop + finale.levelBonus,
      promotionCap: finale.promotionCap,
    );
  }

  /// L'ordre des biomes de la boucle [number] : la première suit l'ordre écrit
  /// (M1) ; chaque suivante en est une permutation, équiprobable parmi celles
  /// qui ne s'ouvrent pas sur [previousLast], le dernier biome de la boucle
  /// d'avant (M21).
  static List<String> orderOf(
    int number,
    BiomeLoop loop, {
    String? previousLast,
    required Random random,
  }) {
    if (number <= 1) return loop.order;
    final openings = [
      for (final biome in loop.order)
        if (biome != previousLast) biome,
    ];
    final first = openings[random.nextInt(openings.length)];
    final rest = [
      for (final biome in loop.order)
        if (biome != first) biome,
    ]..shuffle(random);
    return [first, ...rest];
  }

  /// L'ordre de la boucle de l'acte [act] qu'une run ouvre en quittant la boucle
  /// [fromLoop], nulle pour une run neuve, et le biome de l'acte ouvert (L5, L6).
  /// Changer de boucle tire l'ordre de la nouvelle, [order] étant celui de la
  /// boucle quittée ; dans la même, [order] reste, et ne se tire que s'il n'a
  /// pas une place par acte : une run faite à la main.
  static ({List<String> order, String biome}) openAct(
    int act,
    BiomeLoop loop, {
    required int? fromLoop,
    required List<String> order,
    required Random random,
  }) {
    final (loop: number, :place) = positionAt(act, loop);
    final entered = fromLoop != number;
    final opened = entered || order.length != loop.order.length
        ? orderOf(number, loop, previousLast: order.lastOrNull, random: random)
        : order;
    return (order: opened, biome: opened[place - 1]);
  }

  /// Le lieu de [locations] qui joue [biome] : le sien, ou celui du premier
  /// biome de l'ordre pour une run sans biome, ou au biome inconnu (biomes,
  /// vague 5, M108). Nul sans lieu, ou sans règles de rencontre : [loop] est
  /// alors nul.
  static LocationAssets? locationOf(
    String? biome, {
    required BiomeLoop? loop,
    required LocationCatalog locations,
  }) {
    if (loop == null) return null;
    LocationAssets? named(String? id) =>
        locations.locations.where((location) => location.id == id).firstOrNull;
    return named(biome) ?? named(loop.order.first);
  }
}
