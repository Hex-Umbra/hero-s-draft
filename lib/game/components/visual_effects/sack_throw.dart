import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';

import '../../../models/data/enemy_piece.dart';
import '../../game_constants.dart';

/// Un sac plein qui vole de [from] à [to], en arc et en tournant (biomes, vague
/// 3, E25, M72), en [GameConstants.combatDelaySackFlightMs]. Arrivé, il attend
/// que la séquence de la phase ennemie, qui tient l'instant du coup, le retire.
class SackFlight extends SpriteComponent {
  SackFlight({
    required Sprite sack,
    required this.from,
    required this.to,
    required this.fromScale,
    required this.toScale,
    required FilterQuality filterQuality,
  }) : super(
          sprite: sack,
          position: from,
          anchor: Anchor.center,
          scale: Vector2.all(fromScale),
          priority: GameConstants.priorityFloatingText,
        ) {
    paint.filterQuality = filterQuality;
  }

  /// Du lanceur à la cible, à l'écran, et la taille d'un pixel d'art aux deux.
  final Vector2 from;
  final Vector2 to;
  final double fromScale;
  final double toScale;

  static const double _seconds = GameConstants.combatDelaySackFlightMs / 1000;
  static const double _turns = 1.25;

  /// Le sommet de l'arc au-dessus de la droite, en part de la distance.
  static const double _archShare = 0.55;

  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    final t = min(1.0, _age / _seconds);
    position = from + (to - from) * t
      ..y -= 4 * t * (1 - t) * _archShare * from.distanceTo(to);
    angle = (to.x < from.x ? -1 : 1) * _turns * 2 * pi * t;
    scale = Vector2.all(fromScale + (toScale - fromScale) * t);
  }
}

/// Le sac crevé, posé au sol en [position] : il y reste, s'efface, puis part.
class BurstSack extends SpriteComponent {
  BurstSack({
    required Sprite sack,
    required super.position,
    required double pixelScale,
    required FilterQuality filterQuality,
  }) : super(
          sprite: sack,
          anchor: Anchor(0.5, 1 - EnemyPiece.defaultGround / sack.srcSize.y),
          scale: Vector2.all(pixelScale),
          priority: GameConstants.priorityBurstSack,
        ) {
    paint.filterQuality = filterQuality;
  }

  static const double _restSeconds = 1.5;
  static const double _fadeSeconds = 0.4;

  @override
  void onLoad() {
    add(
      OpacityEffect.to(
        0,
        EffectController(startDelay: _restSeconds, duration: _fadeSeconds),
        onComplete: removeFromParent,
      ),
    );
  }
}
