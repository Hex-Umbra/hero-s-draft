import 'package:meta/meta.dart';

import '../effective_card.dart';

/// Ce qu'un ennemi retient d'une carte jouée (biomes, vague 5, V5) : un coup,
/// de l'Armure ou de la Puissance.
enum CardGesture {
  damage,
  armor,
  might;

  static const List<String> _covering = ['armor', 'heal'];

  /// Les statuts qui donnent de l'Armure ou des PV à chaque tour.
  static const List<String> _regenerating = ['armor_regen', 'hp_regen'];

  /// Le geste de [card], lu sur ses effets en vigueur, runes comprises, jamais
  /// sur son type : un `damage` est un coup ; sinon, ce qui protège ou soigne,
  /// de l'Armure ; toute autre carte, de la Puissance.
  static CardGesture of(EffectiveCard card) {
    if (card.dealsDamage) return damage;
    final covers = [...card.addedEffects, ...card.effects].any(
      (effect) =>
          _covering.contains(effect.type) ||
          (effect.type == 'apply_status' &&
              _regenerating.contains(effect.statusId)),
    );
    return covers ? armor : might;
  }
}

/// Ce que vaut chaque geste chez un ennemi, tel qu'écrit sous `gestures`
/// (biomes, vague 5, V5). `EnemyInstance.gestureValue` le met à l'échelle, par
/// la ligne `gestures` de la table des familles.
@immutable
final class GestureTable {
  final int damage;
  final int armor;
  final int might;

  const GestureTable({
    required this.damage,
    required this.armor,
    required this.might,
  });

  /// Lit une table : les trois gestes, chacun un entier d'au moins 1, et aucune
  /// autre clé.
  factory GestureTable.fromJson(Object? raw) {
    final names = {for (final gesture in CardGesture.values) gesture.name};
    if (raw is! Map ||
        raw.length != names.length ||
        raw.keys.any((key) => !names.contains(key)) ||
        raw.values.any((value) => value is! int || value < 1)) {
      throw FormatException(
        '`gestures` porte ${names.map((name) => '`$name`').join(', ')}, chacun '
        'au moins 1, et rien d\'autre — reçu `$raw`',
      );
    }
    int read(CardGesture gesture) => raw[gesture.name] as int;
    return GestureTable(
      damage: read(CardGesture.damage),
      armor: read(CardGesture.armor),
      might: read(CardGesture.might),
    );
  }

  /// La valeur écrite de [gesture].
  int of(CardGesture gesture) => switch (gesture) {
        CardGesture.damage => damage,
        CardGesture.armor => armor,
        CardGesture.might => might,
      };

  Map<String, dynamic> toJson() => {
        for (final gesture in CardGesture.values) gesture.name: of(gesture),
      };
}
