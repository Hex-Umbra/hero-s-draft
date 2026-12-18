import 'dart:math';

import '../../models/data/encounter_rules_data.dart';
import '../../models/data/location_data.dart';

/// Les règles pures des biomes d'une run (biomes, vague 1, L5 à L9) : la
/// boucle et la place d'un acte, l'ordre d'une boucle, et le lieu qui joue un
/// biome.
abstract final class BiomeRules {
  /// La boucle et la place de l'acte [act], comptées à partir de 1 ; une
  /// boucle a la longueur de l'ordre de [loop]. Un acte sous 1 se lit comme
  /// l'acte 1.
  static ({int loop, int place}) positionAt(int act, BiomeLoop loop) {
    final index = max(act, 1) - 1;
    final length = loop.order.length;
    return (loop: index ~/ length + 1, place: index % length + 1);
  }

  /// L'ordre des biomes de la boucle [number] : la première suit l'ordre écrit
  /// (M1) ; chaque suivante en est une permutation, les biomes en attente
  /// compris, équiprobable parmi celles qui ne s'ouvrent pas sur
  /// [previousLast], le dernier biome de la boucle d'avant (M21).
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

  /// L'ordre de la boucle de l'acte [act] qu'une run ouvre en quittant l'acte
  /// [from], nul pour une run neuve, et le biome de l'acte ouvert (L5, L6).
  /// Changer de boucle tire l'ordre de la nouvelle, [order] étant celui de la
  /// boucle quittée ; dans la même, [order] reste, et ne se tire que s'il n'a
  /// pas une place par acte : une run faite à la main.
  static ({List<String> order, String biome}) openAct(
    int act,
    BiomeLoop loop, {
    required int? from,
    required List<String> order,
    required Random random,
  }) {
    final (loop: number, :place) = positionAt(act, loop);
    final entered = from == null || positionAt(from, loop).loop != number;
    final opened = entered || order.length != loop.order.length
        ? orderOf(number, loop, previousLast: order.lastOrNull, random: random)
        : order;
    return (order: opened, biome: opened[place - 1]);
  }

  /// Le lieu de [locations] qui joue [biome] : le sien, ou celui du remplaçant
  /// quand [biome] est nul, inconnu ou sans lieu (A9). Seul endroit de ce
  /// remplacement. Nul sans lieu, ou sans règles de rencontre : [loop] est
  /// alors nul.
  static LocationAssets? locationOf(
    String? biome, {
    required BiomeLoop? loop,
    required LocationCatalog locations,
  }) {
    if (loop == null) return null;
    LocationAssets? named(String? id) =>
        locations.locations.where((location) => location.id == id).firstOrNull;
    return named(biome) ?? named(loop.standIn);
  }
}
