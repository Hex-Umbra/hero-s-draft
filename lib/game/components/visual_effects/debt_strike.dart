import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../game_constants.dart';
import '../entities/hero_card.dart';
import '../floating_text.dart';

/// La dette des Contrats part de son total, à l'encre rouge, et tombe sur
/// [hero] (biomes, vague 4, F21, F29) ; [onLand] à l'arrivée, une fois.
class DebtStrike extends TextComponent {
  DebtStrike({
    required int debt,
    required this.from,
    required this.hero,
    required this.onLand,
  }) : super(
          text: '-$debt',
          position: Vector2(from.dx, from.dy),
          anchor: Anchor.center,
          priority: GameConstants.priorityFloatingText,
          textRenderer: FloatingText.debtPaint(),
        );

  /// Plus court que la pause qui suit la fermeture de la phase.
  static const double _seconds = 0.32;

  final Offset from;
  final HeroCard hero;
  final VoidCallback onLand;

  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    final t = Curves.easeInQuad.transform((_age / _seconds).clamp(0.0, 1.0));
    position = Vector2(from.dx, from.dy) * (1 - t) + hero.bodyCenter * t;
    if (_age < _seconds) return;
    onLand();
    removeFromParent();
  }
}
