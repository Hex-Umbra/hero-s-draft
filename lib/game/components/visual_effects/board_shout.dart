import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/hud_layout.dart';
import '../widgets/ornament_paint.dart';

/// Un cri du plateau, au milieu de l'écran (biomes, vague 2, C30) : il claque à
/// sa taille, se tient [hold] secondes, puis s'efface. Son haut est à [top], en
/// part de la hauteur de l'écran. Sur un écran plus étroit que la page du
/// combat, il se réduit s'il est trop long, et s'arrête au-dessus de l'Armure
/// et des PV du héros. [clearsBanner] vrai, il reste au-dessus du bandeau d'un
/// changement de tour.
class BoardShout extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  BoardShout(
    String text, {
    required this.top,
    this.hold = 1.2,
    this.clearsBanner = false,
  })  : _label = OutlinedLabel(
          text,
          fontSize: _fontSize,
          color: _color,
          stroke: 3,
        ),
        super(priority: GameConstants.priorityFloatingText);

  /// Le haut du cri d'un boss, sous ses pieds (biomes, vague 2, C46).
  static const double bossTop = 0.495;

  static const double _fontSize = 2.4 * hudCqw;
  static const Color _color = Color(0xFFFFCF7A);

  static const double _popSeconds = 0.15;
  static const double _fadeSeconds = 0.3;

  /// La part de la largeur de l'écran qu'un cri peut prendre.
  static const double _maxWidthShare = 0.92;

  /// Les proportions de la page du combat, d'où vient [top].
  static const double _pageRatio = 16 / 9;

  final double top;
  final double hold;
  final bool clearsBanner;
  final OutlinedLabel _label;
  double _age = 0;

  double get _pop =>
      Curves.easeOutCubic.transform(min(1, _age / _popSeconds));

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= hold + _fadeSeconds) {
      removeFromParent();
      return;
    }
    final unit = min(
      game.hudUnit,
      game.size.x * _maxWidthShare / _label.size.width,
    );
    final half = _label.size.height * unit / 2;
    var middle = game.size.y * top + half;
    if (game.heroCard case final hero?
        when game.size.x < game.size.y * _pageRatio) {
      middle = min(middle, hero.restPileTop - half);
    }
    if (clearsBanner) {
      middle = min(middle, (game.size.y - phaseBannerHeight) / 2 - half);
    }
    position = Vector2(game.size.x / 2, middle);
    scale = Vector2.all(unit * (1.5 - 0.5 * _pop));
  }

  @override
  void render(Canvas canvas) {
    final fade = ((_age - hold) / _fadeSeconds).clamp(0.0, 1.0);
    canvas.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, _pop * (1 - fade)),
    );
    _label.paintCentered(canvas, Offset.zero);
    canvas.restore();
  }
}
