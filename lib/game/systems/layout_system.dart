import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' hide Image;
import '../heros_draft_game.dart';
import '../game_constants.dart';
import 'arc_layout.dart';
import 'ornament_layout.dart';
import 'hand_geometry.dart';

class LayoutSystem extends Component with HasGameReference<HerosDraftGame> {
  void layoutHand() {
    final handCards = game.handCards;
    if (handCards.isEmpty) return;

    final int count = handCards.length;
    final double radius = game.size.y * 1.5;

    final double angleStep = handAngleStep(
      count: count,
      availableWidth: game.size.x - 2 * GameConstants.handSideReserve,
      cardWidth: GameConstants.cardWidth * game.handCardScale,
      radius: radius,
    );

    final double totalAngle = (count - 1) * angleStep;
    final double startAngle = -totalAngle / 2;

    final Vector2 centerPoint = Vector2(
      game.size.x / 2,
      game.size.y + radius - (game.size.y * 0.23),
    );

    for (int i = 0; i < count; i++) {
      final card = handCards[i];
      card.basePriority = 10 + i;

      final double angle = startAngle + (i * angleStep);

      final double x = centerPoint.x + radius * sin(angle);
      final double y = centerPoint.y - radius * cos(angle);

      card.originalPosition = Vector2(x, y);
      card.originalAngle = angle;

      if (card.isDragging) continue;

      final Vector2 targetPos;
      final double targetAngle = angle;
      final Vector2 targetScale;

      if (card == game.focusedCard) {
        targetPos = Vector2(x, y) + Vector2(0, -60);
        targetScale = Vector2.all(game.handCardScale * 1.25);
      } else if (card == game.hoveredCard) {
        targetPos = Vector2(x, y);
        targetScale = Vector2.all(
          game.handCardScale * GameConstants.cardHoverScale,
        );
      } else {
        targetPos = Vector2(x, y);
        targetScale = Vector2.all(game.handCardScale);
      }

      final double duration = card.isEnteringHand ? 0.7 : 0.35;

      card.removeAll(card.children.whereType<MoveEffect>());
      card.removeAll(card.children.whereType<RotateEffect>());
      card.removeAll(card.children.whereType<ScaleEffect>());

      card.add(
        MoveEffect.to(
          targetPos,
          EffectController(duration: duration, curve: Curves.easeOutCubic),
        ),
      );
      card.add(
        RotateEffect.to(
          targetAngle,
          EffectController(duration: duration, curve: Curves.easeOutCubic),
        ),
      );
      card.add(
        ScaleEffect.to(
          targetScale,
          EffectController(duration: duration, curve: Curves.easeOutCubic),
          onComplete: card.isEnteringHand ? () {
            card.isEnteringHand = false;
            // Arrivée en main, la carte devient survolable : le pointeur
            // immobile au-dessus d'elle doit la désigner sans bouger.
            game.refreshHover();
          } : null,
        ),
      );

      if (card != game.hoveredCard && card != game.focusedCard) {
        card.priority = card.basePriority;
      }
    }

    // Les places au repos viennent de changer sous un pointeur peut-être
    // immobile : l'arbitre du survol relit la main.
    game.refreshHover();
  }

  /// Pose les ennemis sur l'arc (spec P-05 vague 3 bis, §5.3) : leurs pieds,
  /// le facteur commun `k`, le rang de profondeur de chacun (A6). Le seul
  /// écrivain de la place d'un ennemi.
  void repositionEnemies() {
    final enemyCards = game.enemyCards;
    if (enemyCards.isEmpty) {
      // Le dernier ennemi vient de partir : il ne reste pas survolé.
      game.refreshEntityHover();
      return;
    }

    final unit = game.boardUnit;
    final placement = placeOnArc(
      [
        for (final enemy in enemyCards)
          ArcEntity(
            left: enemy.metrics.left.toDouble(),
            right: enemy.metrics.right.toDouble(),
            height: enemy.metrics.height.toDouble(),
            stack: EnemyStackLayout.stackFor(enemy.markPixels),
          ),
      ],
      bandHalfWidth: arcBandHalfWidth(game.size.x, unit.s),
      guard: game.boardGuard,
    );
    game.boardK = placement.k;
    final ranks = depthRanks([for (final feet in placement.feet) feet.dy]);
    for (var i = 0; i < enemyCards.length; i++) {
      final feet = unit.toScreen(placement.feet[i], screenWidth: game.size.x);
      enemyCards[i].place(Vector2(feet.dx, feet.dy), depth: ranks[i]);
    }

    // Le plateau vient de changer sous un pointeur peut-être immobile :
    // l'arbitre du survol relit les entités.
    game.refreshEntityHover();
  }
}
