import 'dart:ui';

/// L'icône propre du coup perçant : une flèche qui traverse un bouclier, de
/// gauche à droite (spec P-05 vague 6, A29, B197). Aucune icône Material ne la
/// donne : c'est un chemin pur, dessiné comme `pierce_icon` de la maquette
/// (`docs/presentations/2026-12-05_vague_6_questions_lot/maquettes_lot.py`),
/// sur sa grille de [grid] × [grid]. Le plateau la peint par `Glyph.pierce`,
/// la pastille de la fiche et de l'infobulle par un `CustomPaint`.
abstract final class PierceGlyph {
  /// Le côté de la grille de la maquette, celui d'une icône de pastille.
  static const double grid = 22;

  /// Le contour du bouclier, évidé, et ouvert d'une bande autour de la hampe
  /// pour qu'elle passe au travers ; puis la flèche : empennage à gauche, fer
  /// qui ressort à droite. En unités de la grille.
  static final Path _path = () {
    Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

    var shield = Path.combine(
      PathOperation.difference,
      polygon(const [
        Offset(5, 2),
        Offset(17, 2),
        Offset(17, 11),
        Offset(11, 20),
        Offset(5, 11),
      ]),
      polygon(const [
        Offset(7, 4),
        Offset(15, 4),
        Offset(15, 10.5),
        Offset(11, 16),
        Offset(7, 10.5),
      ]),
    );
    shield = Path.combine(
      PathOperation.difference,
      shield,
      Path()..addRect(const Rect.fromLTRB(4, 9, 18, 13)),
    );
    final arrow = Path()
      ..addRect(const Rect.fromLTRB(2, 10, 17, 12))
      ..addPath(
        polygon(const [
          Offset(15, 6),
          Offset(22, 10),
          Offset(22, 12),
          Offset(15, 16),
        ]),
        Offset.zero,
      )
      ..addPath(
        polygon(const [
          Offset(0, 7),
          Offset(2, 7),
          Offset(5, 10),
          Offset(3, 10),
        ]),
        Offset.zero,
      )
      ..addPath(
        polygon(const [
          Offset(0, 15),
          Offset(3, 12),
          Offset(5, 12),
          Offset(2, 15),
        ]),
        Offset.zero,
      );
    return Path.combine(PathOperation.union, shield, arrow);
  }();

  /// Peint l'icône de côté [size], centrée en [center], à [color].
  static void paint(Canvas canvas, Offset center, double size, Color color) {
    canvas
      ..save()
      ..translate(center.dx - size / 2, center.dy - size / 2)
      ..scale(size / grid)
      ..drawPath(_path, Paint()..color = color)
      ..restore();
  }
}
