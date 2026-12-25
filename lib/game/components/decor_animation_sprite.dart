import 'dart:ui';

import 'package:flame/components.dart';

import '../../models/data/location_data.dart';
import '../heros_draft_game.dart';
import '../systems/decor_fit.dart';

/// L'animation d'un décor de lieu (biomes, vague 5, V21) : enfant du décor,
/// elle repeint son cadre par-dessus lui, au même pixel et sous les mêmes
/// couches. Qui réduit les animations voit le décor fixe : elle ne se peint
/// pas, et repart du début de sa boucle si le réglage change (M107).
class DecorAnimationSprite extends Component
    with ParentIsA<SpriteComponent>, HasGameReference<HerosDraftGame> {
  final DecorAnimation animation;
  final Image sheet;

  DecorAnimationSprite({required this.animation, required this.sheet});

  final Paint _paint = Paint()..filterQuality = FilterQuality.none;

  double _elapsedMs = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsedMs = game.reducesAnimations
        ? 0
        : (_elapsedMs + dt * 1000) % animation.durationMs;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (game.reducesAnimations) return;
    final corner = animation.cornerOf(
      animation.poseAt(_elapsedMs),
      sheetWidth: sheet.width,
    );
    final width = animation.poseWidth.toDouble();
    final height = animation.poseHeight.toDouble();
    canvas
      ..save()
      ..scale(parent.size.x / decorWidth, parent.size.y / decorHeight)
      ..drawImageRect(
        sheet,
        Rect.fromLTWH(corner.$1.toDouble(), corner.$2.toDouble(), width, height),
        Rect.fromLTWH(
          animation.left.toDouble(),
          animation.top.toDouble(),
          width,
          height,
        ),
        _paint,
      )
      ..restore();
  }
}
