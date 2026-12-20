import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/hud_layout.dart';
import '../widgets/ornament_paint.dart';

/// Un cri du plateau, au milieu de l'écran (biomes, vague 2, C30) : il claque à
/// sa taille, se tient, puis s'efface. Son haut est à [top], en part de la
/// hauteur de l'écran ; trop long pour un écran étroit, il se réduit.
class BoardShout extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  BoardShout(String text, {required this.top})
      : _label = OutlinedLabel(
          text,
          fontSize: _fontSize,
          color: _color,
          stroke: 3,
        ),
        super(priority: GameConstants.priorityFloatingText);

  static const double _fontSize = 2.4 * hudCqw;
  static const Color _color = Color(0xFFFFCF7A);

  static const double _popSeconds = 0.15;
  static const double _holdSeconds = 1.2;
  static const double _fadeSeconds = 0.3;

  /// La part de la largeur de l'écran qu'un cri peut prendre.
  static const double _maxWidthShare = 0.92;

  final double top;
  final OutlinedLabel _label;
  double _age = 0;

  double get _pop =>
      Curves.easeOutCubic.transform(min(1, _age / _popSeconds));

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= _holdSeconds + _fadeSeconds) {
      removeFromParent();
      return;
    }
    final unit = min(
      game.hudUnit,
      game.size.x * _maxWidthShare / _label.size.width,
    );
    position = Vector2(
      game.size.x / 2,
      game.size.y * top + _label.size.height * unit / 2,
    );
    scale = Vector2.all(unit * (1.5 - 0.5 * _pop));
  }

  @override
  void render(Canvas canvas) {
    final fade = ((_age - _holdSeconds) / _fadeSeconds).clamp(0.0, 1.0);
    canvas.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, _pop * (1 - fade)),
    );
    _label.paintCentered(canvas, Offset.zero);
    canvas.restore();
  }
}
