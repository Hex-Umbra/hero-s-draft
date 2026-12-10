import 'package:material_ui/material_ui.dart';

// Les pièces communes des quatre schémas de la scène neuve du tutoriel (spec
// P-05 vague 3 bis, §8, B123) : le fond, le sol et les deux silhouettes.
// Flutter seul, aucun composant Flame : le tutoriel ne monte pas le jeu.

const Color sceneBackdropColor = Color(0xFF1E212D);
const Color sceneFloorColor = Color(0xFF33483A);
const Color heroSilhouetteColor = Color(0xFFB0BED6);
const Color enemySilhouetteColor = Color(0xFF977A7C);

/// Le fond de la scène : le décor sombre, et le sol, une ellipse dont le haut
/// est à [horizon], part de la hauteur de la toile.
class SceneBackdropPainter extends CustomPainter {
  final double horizon;

  const SceneBackdropPainter({required this.horizon});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = sceneBackdropColor);
    final top = size.height * horizon;
    canvas.drawOval(
      Rect.fromLTRB(-size.width * 0.3, top, size.width * 1.3, size.height * 2),
      Paint()..color = sceneFloorColor,
    );
  }

  @override
  bool shouldRepaint(SceneBackdropPainter oldDelegate) =>
      oldDelegate.horizon != horizon;
}

/// La silhouette du héros dans [box] : le heaume, la cape, le bouclier et
/// l'épée, d'un seul aplat. Posée par ses pieds au bas de [box].
Path heroSilhouettePath(Rect box) {
  Offset at(double x, double y) =>
      Offset(box.left + box.width * x, box.top + box.height * y);
  Rect oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(
        center: at(cx, cy),
        width: box.width * rx * 2,
        height: box.height * ry * 2,
      );

  return Path()
    ..addOval(oval(0.5, 0.1, 0.17, 0.09))
    ..addPolygon([
      at(0.24, 0.2),
      at(0.76, 0.2),
      at(0.66, 0.55),
      at(0.92, 1.0),
      at(0.08, 1.0),
      at(0.34, 0.55),
    ], true)
    ..addOval(oval(0.8, 0.55, 0.17, 0.2))
    ..addRect(Rect.fromPoints(at(0.06, 0.4), at(0.13, 0.75)));
}

/// La silhouette d'une créature générique dans [box] : la tête aux longues
/// oreilles, le corps et les deux jambes, d'un seul aplat.
Path creatureSilhouettePath(Rect box) {
  Offset at(double x, double y) =>
      Offset(box.left + box.width * x, box.top + box.height * y);

  return Path()
    ..addOval(Rect.fromCenter(
      center: at(0.5, 0.3),
      width: box.width * 0.44,
      height: box.height * 0.34,
    ))
    ..addPolygon([at(0.3, 0.26), at(0.0, 0.14), at(0.32, 0.4)], true)
    ..addPolygon([at(0.7, 0.26), at(1.0, 0.14), at(0.68, 0.4)], true)
    ..addPolygon([
      at(0.3, 0.45),
      at(0.7, 0.45),
      at(0.8, 0.85),
      at(0.2, 0.85),
    ], true)
    ..addRect(Rect.fromPoints(at(0.28, 0.84), at(0.44, 1.0)))
    ..addRect(Rect.fromPoints(at(0.56, 0.84), at(0.72, 1.0)));
}

/// Un peintre à une silhouette : [pathOf] donne la forme dans la toile
/// entière, [color] la remplit, [outline] la cerne quand il est donné (la
/// cible qu'on désigne).
class SilhouettePainter extends CustomPainter {
  final Path Function(Rect box) pathOf;
  final Color color;
  final Color? outline;

  const SilhouettePainter({
    required this.pathOf,
    required this.color,
    this.outline,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = pathOf(Offset.zero & size);
    final edge = outline;
    if (edge != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SilhouettePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.outline != outline;
}
