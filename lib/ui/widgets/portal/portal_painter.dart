import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../../game/systems/board_unit.dart';
import '../../../game/systems/decor_fit.dart';
import '../../../game/systems/portal_shape.dart';
import '../../../game/systems/sprite_metrics.dart';
import 'portal_stage.dart';

/// Un décor de 640 × 360 posé à [fit].
void _paintDecor(Canvas canvas, ui.Image decor, DecorFit fit, Paint paint) =>
    canvas.drawImageRect(
      decor,
      Offset.zero & const Size(decorWidth, decorHeight),
      Rect.fromLTWH(
        fit.left,
        fit.top,
        decorWidth * fit.scale,
        decorHeight * fit.scale,
      ),
      paint..filterQuality = FilterQuality.none,
    );

/// L'arène du boss vaincu : son décor, les deux ouvertures, et le héros à sa
/// place de combat, sans rien d'autre (biomes, vague 6, M153).
class PortalPainter extends CustomPainter {
  PortalPainter({
    required this.stage,
    required this.layout,
    required this.devicePixelRatio,
  }) : super(repaint: stage);

  final PortalStage stage;
  final PortalLayout layout;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = layout.fit;
    canvas.clipRect(Offset.zero & size);
    _paintDecor(canvas, stage.scene.backdrop, fit, Paint());
    _paintAnimation(canvas);

    final u = size.height / 1080;
    for (final opening in stage.openings.values) {
      final image = opening.image;
      if (image == null) continue;
      if (opening.glow > 0) {
        _paintDecor(
          canvas,
          image,
          fit,
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, 0.8 * opening.glow * opening.opacity)
            ..colorFilter =
                const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcIn)
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: 8 * u,
              sigmaY: 8 * u,
              tileMode: TileMode.decal,
            ),
        );
      }
      final light = opening.light;
      _paintDecor(
        canvas,
        image,
        fit,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, opening.opacity)
          ..colorFilter = ColorFilter.matrix([
            light, 0, 0, 0, 0, //
            0, light, 0, 0, 0, //
            0, 0, light, 0, 0, //
            0, 0, 0, 1, 0, //
          ]),
      );
    }
    _paintHero(canvas, size);
  }

  void _paintAnimation(Canvas canvas) {
    final sheet = stage.scene.sheet;
    final animation = stage.scene.animation;
    // Sans fermeture, qui réduit les animations voit le décor fixe, comme en
    // combat. Une fermeture s'est jouée là-bas, à la chute du boss (A17).
    if (sheet == null ||
        animation == null ||
        (stage.still && animation.closing.isEmpty)) {
      return;
    }
    final (left, top) = animation.cornerOf(
      animation.closing.lastOrNull?.pose ??
          animation.poseAt(stage.ms.toDouble()),
      sheetWidth: sheet.width,
    );
    final size = Size(
      animation.poseWidth.toDouble(),
      animation.poseHeight.toDouble(),
    );
    final fit = layout.fit;
    canvas.drawImageRect(
      sheet,
      Offset(left.toDouble(), top.toDouble()) & size,
      Offset(
            fit.left + animation.left * fit.scale,
            fit.top + animation.top * fit.scale,
          ) &
          size * fit.scale,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  /// Le héros, aux pieds et à l'échelle du plateau de combat.
  void _paintHero(Canvas canvas, Size size) {
    final board = BoardUnit.of(size, devicePixelRatio);
    final feet = board.toScreen(
      const Offset(960, heroFeetRefY),
      screenWidth: size.width,
    );
    final paint = Paint()
      ..filterQuality =
          board.crisp ? FilterQuality.none : FilterQuality.medium;
    for (final image in [stage.scene.heroShadow, stage.scene.hero]) {
      final canvasSize = Size(image.width.toDouble(), image.height.toDouble());
      canvas.drawImageRect(
        image,
        Offset.zero & canvasSize,
        feet -
                Offset(
                  (image.width ~/ 2).toDouble(),
                  (image.height - spriteGroundMargin).toDouble(),
                ) *
                    board.s &
            canvasSize * board.s,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PortalPainter old) =>
      old.stage != stage ||
      old.layout != layout ||
      old.devicePixelRatio != devicePixelRatio;
}

/// Le passage : l'ouverture choisie grandit jusqu'à remplir l'écran, par-dessus
/// le héros et les plaques.
class PortalPassagePainter extends CustomPainter {
  PortalPassagePainter({required this.stage, required this.layout})
      : super(repaint: stage);

  final PortalStage stage;
  final PortalLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final side = stage.passing;
    if (side == null) return;
    final from = layout.passageFrom(right: side == PortalSide.finale);
    // De quoi couvrir le coin le plus loin, d'où que l'on parte.
    final radius = 0.85 * size.bottomRight(Offset.zero).distance;
    canvas
      ..clipRect(Offset.zero & size)
      ..clipPath(
        Path()
          ..addOval(Rect.fromCircle(
            center: from,
            radius: radius * stage.passage,
          )),
      );
    _paintDecor(canvas, stage.doorOf(side).decor, layout.fit, Paint());
  }

  @override
  bool shouldRepaint(PortalPassagePainter old) =>
      old.stage != stage || old.layout != layout;
}
