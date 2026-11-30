import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' hide Image;
import '../heros_draft_game.dart';
import 'arc_layout.dart';
import 'ornament_layout.dart';

class LayoutSystem extends Component with HasGameReference<HerosDraftGame> {
  void layoutHand() {
    final handCards = game.handCards;
    if (handCards.isEmpty) return;

    final frame = game.handFrame();

    for (int i = 0; i < handCards.length; i++) {
      final card = handCards[i];
      card.basePriority = 10 + i;

      card.originalPosition = Vector2(frame.raised[i].x, frame.raised[i].y);
      card.originalAngle = frame.raised[i].angle;

      if (card.isDragging) continue;

      final target = game.handTarget(card, frame);
      final targetPos = target.position;
      final targetAngle = target.angle;
      final targetScale = Vector2.all(target.scale);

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
