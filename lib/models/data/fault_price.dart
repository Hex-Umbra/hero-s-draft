import 'package:meta/meta.dart';

/// Ce qu'un coup gagne par faute comptée, le champ `perFault` (biomes, vague 4,
/// F12) : un nombre, le même dans toute phase, ou une liste d'un nombre par
/// phase, la racine comprise.
@immutable
class FaultPrice {
  final List<int> _prices;

  /// Vrai s'il s'écrit en liste : `EnemyData.fromJson` en vérifie la longueur.
  final bool isPerPhase;

  const FaultPrice._(this._prices, {required this.isPerPhase});

  /// Le même prix dans toute phase.
  FaultPrice.flat(int price) : this._([price], isPerPhase: false);

  /// Le nombre de prix écrits.
  int get count => _prices.length;

  /// Le prix d'une faute dans la phase [phase], 0 pour la racine.
  int at(int phase) => isPerPhase ? _prices[phase] : _prices.single;

  /// Ce prix, chacun de ses nombres passé par [scale].
  FaultPrice scaled(int Function(int price) scale) => FaultPrice._(
        [for (final price in _prices) scale(price)],
        isPerPhase: isPerPhase,
      );

  /// Lit un nombre d'au moins 1, ou une liste non vide de tels nombres.
  factory FaultPrice.fromJson(Object? json) {
    final prices = json is List ? json : [json];
    if (prices.isEmpty || prices.any((price) => price is! int || price < 1)) {
      throw FormatException(
        '`perFault` est ce que le coup gagne par faute, au moins 1, ou une '
        "liste d'un tel nombre par phase — reçu `$json`",
      );
    }
    return FaultPrice._(
      List.unmodifiable(prices.cast<int>()),
      isPerPhase: json is List,
    );
  }

  Object toJson() => isPerPhase ? _prices : _prices.single;
}
