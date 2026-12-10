import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

class LinearProgressBarComponent extends PositionComponent {
  double percentage;
  double armorPercentage;

  /// La part que couvre la traîne, sous le remplissage : la baisse animée de
  /// la barre du héros ; 0 pour un ennemi.
  double trailPercentage;
  final double borderRadius;
  final List<Color> fillColors;
  final List<Color> trailColors;

  /// Le rouge d'un ennemi : foncé, vif, corail.
  static const List<Color> enemyFill = [
    Color(0xFF8B0000),
    Color(0xFFE74C3C),
    Color(0xFFFF7675),
  ];

  LinearProgressBarComponent({
    required Vector2 size,
    required this.percentage,
    this.armorPercentage = 0.0,
    this.trailPercentage = 0.0,
    this.borderRadius = 4.0,
    this.fillColors = enemyFill,
    this.trailColors = const [],
  }) : super(size: size);

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // 1. Dessine l'arrière-plan sombre
    final bgPaint = Paint()..color = Colors.black.withAlpha(200);
    canvas.drawRRect(rrect, bgPaint);

    if (trailPercentage > 0 && trailColors.isNotEmpty) {
      _drawFill(canvas, rrect, trailPercentage, trailColors);
    }
    if (percentage > 0) {
      _drawFill(canvas, rrect, percentage, fillColors);
    }

    if (armorPercentage > 0) {
      canvas.save();
      canvas.clipRRect(rrect);

      // 3. Dessine l'armure superposée qui englobe la barre de vie (presque pleine hauteur)
      final double vertPad = 0.5;
      final double horizPad = 0.5;
      final double drawWidth =
          (size.x * armorPercentage.clamp(0.0, 1.0)) - (horizPad * 2);

      if (drawWidth > 0) {
        final armorRect = Rect.fromLTWH(
          horizPad,
          vertPad,
          drawWidth,
          size.y - (vertPad * 2),
        );
        final armorRRect = RRect.fromRectAndRadius(
          armorRect,
          const Radius.circular(3.5),
        );

        final armorPaint = Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.blueAccent.withValues(alpha: 0.45),
              Colors.lightBlueAccent.withValues(alpha: 0.65),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(armorRect);

        canvas.drawRRect(armorRRect, armorPaint);

        // Petite bordure bleu clair brillante sur la capsule d'armure qui englobe
        final armorBorderPaint = Paint()
          ..color = Colors.cyanAccent.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5;
        canvas.drawRRect(armorRRect, armorBorderPaint);
      }
      canvas.restore();
    }

    // 4. Dessine la bordure blanche translucide
    final borderPaint = Paint()
      ..color = Colors.white.withAlpha(80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(rrect, borderPaint);
  }

  /// Le remplissage intérieur, à [part] de la largeur, dans le dégradé [colors].
  void _drawFill(Canvas canvas, RRect frame, double part, List<Color> colors) {
    canvas.save();
    canvas.clipRRect(frame);
    const vertical = 2.0;
    const horizontal = 1.5;
    final fillRect = Rect.fromLTWH(
      horizontal,
      vertical,
      size.x * part.clamp(0.0, 1.0) - horizontal * 2,
      size.y - vertical * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(fillRect, const Radius.circular(2.0)),
      Paint()
        ..shader = LinearGradient(
          colors: colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(fillRect),
    );
    canvas.restore();
  }
}
