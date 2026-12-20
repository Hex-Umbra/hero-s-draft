import 'dart:ui';

/// Le sablier d'un ennemi tombé en pièces (biomes, vague 2, C33) : les tours qui
/// lui restent avant de se relever. Un chemin pur, celui que dessine la page du
/// combat (`docs/presentations/2026-12-19_roi_combat`, tracé `temps`), sur sa
/// grille de [grid] × [grid].
abstract final class HourglassGlyph {
  /// Le côté de la grille de la page.
  static const double grid = 24;

  static final Path _path = Path()
    ..addPolygon(
      const [
        Offset(5, 1),
        Offset(19, 1),
        Offset(19, 4),
        Offset(14, 12),
        Offset(19, 20),
        Offset(19, 23),
        Offset(5, 23),
        Offset(5, 20),
        Offset(10, 12),
        Offset(5, 4),
      ],
      true,
    );

  /// Peint le sablier de côté [size], centré en [center], à [color].
  static void paint(Canvas canvas, Offset center, double size, Color color) {
    canvas
      ..save()
      ..translate(center.dx - size / 2, center.dy - size / 2)
      ..scale(size / grid)
      ..drawPath(_path, Paint()..color = color)
      ..restore();
  }
}
