import 'dart:ui';

/// Le jeton de la Séduction (biomes, vague 5, V29) : la chance, en %, qu'une
/// carte ou une signature qui blesse soit séduite. Demandé seulement quand elle
/// n'est pas nulle. Rien encore.
abstract final class SeductionToken {
  /// Sur une carte large de [cardWidth], dans son repère.
  static void paintOnCard(
    Canvas canvas,
    double cardWidth, {
    required int chance,
    required double opacity,
  }) {}

  /// Sur le médaillon d'une signature, de milieu [center] et de rayon
  /// `medallionRadius`.
  static void paintOnMedallion(
    Canvas canvas,
    Offset center, {
    required int chance,
  }) {}
}
