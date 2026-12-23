import 'dart:ui';

/// Le sceau rouge d'une loi sur une carte ou une signature qu'elle interdit
/// (biomes, vague 4, F25). Il prévient d'une faute et n'empêche rien : ce qu'il
/// marque garde ses couleurs.
abstract final class ForbiddenSeal {
  static const Color _wax = Color(0xFFA3201C);
  static const Color _rim = Color(0xFFF0B9A0);
  static const Color _cross = Color(0xFFFFFFFF);

  // En parts de la largeur d'une carte, comme la maquette.
  static const double _cardRadius = 23 / 133;
  static const Offset _cardCenter = Offset(0.5, 49 / 133);

  /// Peint le sceau d'une carte large de [cardWidth].
  static void paintOnCard(Canvas canvas, double cardWidth, double opacity) =>
      paint(
        canvas,
        _cardCenter * cardWidth,
        _cardRadius * cardWidth,
        opacity: opacity,
      );

  static void paint(
    Canvas canvas,
    Offset center,
    double radius, {
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final arm = radius * 0.43;
    final cross = Paint()
      ..color = _cross.withValues(alpha: opacity)
      ..strokeWidth = radius * 0.22;
    canvas
      ..drawCircle(center, radius, Paint()..color = _wax.withValues(alpha: opacity))
      ..drawCircle(
        center,
        radius * 0.93,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.13
          ..color = _rim.withValues(alpha: opacity),
      )
      ..drawLine(center + Offset(-arm, -arm), center + Offset(arm, arm), cross)
      ..drawLine(center + Offset(-arm, arm), center + Offset(arm, -arm), cross);
  }
}
