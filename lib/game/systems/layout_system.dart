import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import '../components/entities/enemy_card.dart';
import '../heros_draft_game.dart';
import 'arc_layout.dart';
import 'ornament_layout.dart';

/// L'échange de la sélection du champion (spec P-05 vague 7, B4, B12) : les
/// ennemis partent de leur place dans [from], l'ordre affiché au départ, vers
/// la leur dans l'ordre de l'état, que l'arc suit ; [progress], déjà adouci,
/// de 0 à 1. Seule la séquence de la sélection l'écrit.
class EnemySwap {
  EnemySwap(this.from);

  final List<EnemyCard> from;
  double progress = 0;
}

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
      card.animateToPose(
        target.position,
        angle: target.angle,
        scale: target.scale,
        duration: card.isEnteringHand ? 0.7 : 0.35,
        curve: Curves.easeOutCubic,
        onComplete: card.isEnteringHand ? () {
          card.isEnteringHand = false;
          // Arrivée en main, la carte devient survolable : le pointeur
          // immobile au-dessus d'elle doit la désigner sans bouger.
          game.refreshHover();
        } : null,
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
    ArcPlacement placeAll(List<EnemyCard> cards) => placeOnArc(
          [
            for (final enemy in cards)
              ArcEntity(
                left: enemy.metrics.left.toDouble(),
                right: enemy.metrics.right.toDouble(),
                height: enemy.metrics.height.toDouble(),
                stack: EnemyStackLayout.stackFor(enemy.markPixels),
                scale: enemy.growth,
              ),
          ],
          bandHalfWidth: arcBandHalfWidth(game.size.x, unit.s),
          guard: game.boardGuard,
        );
    final placement = placeAll(enemyCards);
    var places = placement.feet;
    var k = placement.k;

    // Pendant l'échange, chacun glisse de sa place dans l'ordre du départ à
    // la sienne dans l'ordre de l'état.
    final swap = game.enemySwap;
    if (swap != null &&
        swap.progress < 1 &&
        swap.from.length == enemyCards.length &&
        enemyCards.every(swap.from.contains)) {
      final from = placeAll(swap.from);
      final p = swap.progress;
      places = [
        for (var i = 0; i < enemyCards.length; i++)
          Offset.lerp(
            from.feet[swap.from.indexOf(enemyCards[i])],
            placement.feet[i],
            p,
          )!,
      ];
      k = from.k + (placement.k - from.k) * p;
    }

    game.boardK = k;
    final ranks = depthRanks([for (final feet in places) feet.dy]);
    for (var i = 0; i < enemyCards.length; i++) {
      final feet = unit.toScreen(places[i], screenWidth: game.size.x);
      enemyCards[i].place(Vector2(feet.dx, feet.dy), depth: ranks[i]);
    }

    // Le plateau vient de changer sous un pointeur peut-être immobile :
    // l'arbitre du survol relit les entités.
    game.refreshEntityHover();
  }
}
