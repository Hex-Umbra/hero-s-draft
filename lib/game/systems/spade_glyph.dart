import 'dart:ui';

/// La pelle de la fosse (biomes, vague 2, C8, C30) : la marque de la carte qui
/// partira et la pastille de l'enterrement. Un chemin pur, celui que dessine la
/// page du combat (`docs/presentations/2026-12-19_fossoyeur_combat`, tracé
/// `pelle`), sur sa grille de [grid] × [grid].
abstract final class SpadeGlyph {
  /// Le côté de la grille de la page.
  static const double grid = 24;

  /// Le fer en bas à gauche, le manche, la poignée en haut à droite.
  static final Path _path = Path()
    ..addPolygon(
      const [
        Offset(15, 1),
        Offset(23, 9),
        Offset(21, 11),
        Offset(18.4, 8.4),
        Offset(11.6, 15.2),
        Offset(13.4, 17),
        Offset(8.4, 22.5),
        Offset(1, 23),
        Offset(1.5, 15.6),
        Offset(7, 10.6),
        Offset(8.8, 12.4),
        Offset(15.6, 5.6),
        Offset(13, 3),
      ],
      true,
    );

  /// Peint la pelle de côté [size], centrée en [center], à [color].
  static void paint(Canvas canvas, Offset center, double size, Color color) {
    canvas
      ..save()
      ..translate(center.dx - size / 2, center.dy - size / 2)
      ..scale(size / grid)
      ..drawPath(_path, Paint()..color = color)
      ..restore();
  }
}
