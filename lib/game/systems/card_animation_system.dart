import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import '../heros_draft_game.dart';
import '../game_constants.dart';
import '../components/card_component.dart';
import 'hand_frame.dart';
import '../../models/data/card_data.dart';

class CardAnimationSystem extends Component with HasGameReference<HerosDraftGame> {
  /// La carte dont l'infobulle se lit au survol en ce moment.
  CardComponent? _told;

  /// L'infobulle d'une carte survolée qui en montre une ([CardComponent.tellsOnHover]) ;
  /// celle d'une carte focalisée passe devant.
  void _refreshHoverTooltip() {
    final hovered = game.hoveredCard;
    final card = game.focusedCard == null && (hovered?.tellsOnHover ?? false)
        ? hovered
        : null;
    if (card == _told) return;
    _told = card;
    if (card != null) {
      _showTooltip(card);
    } else if (game.focusedCard == null) {
      game.onHideTooltip();
    }
  }

  void _showTooltip(CardComponent card) => game.onShowTooltip(
        card.card.data.getName(card.activeLocale),
        card.buildDetailedDescription(),
        card.card.data.type,
        game.cardTooltipAnchor(card),
      );

  void setHoveredCard(CardComponent? card) {
    final hoveredCard = game.hoveredCard;
    final focusedCard = game.focusedCard;
    if (hoveredCard == card) return;

    game.hoveredCard = card;
    final frame = game.handFrame();

    // Seule une carte encore en main reprend sa pose : une carte jouée garde
    // son animation, une carte défaussée n'est plus dessinée.
    if (hoveredCard != null &&
        hoveredCard != focusedCard &&
        game.handCards.contains(hoveredCard)) {
      hoveredCard.priority = hoveredCard.basePriority;
      hoveredCard.refreshVisuals();
      if (!hoveredCard.isDragging) {
        _moveToPose(hoveredCard, frame, Curves.easeIn);
      }
    }

    if (card != null && card != focusedCard) {
      card.priority = GameConstants.priorityCardHovered;
      card.refreshVisuals();
      if (!card.isDragging) {
        _moveToPose(card, frame, Curves.easeOut);
      }
    }
    _refreshHoverTooltip();
  }

  /// La carte rejoint sa pose de la main en 0,1 s : le déplacement, l'angle
  /// et l'échelle, au lieu de grossir sur place.
  void _moveToPose(CardComponent card, HandFrame frame, Curve curve) {
    final target = game.handTarget(card, frame);
    card.animateToPose(
      target.position,
      angle: target.angle,
      scale: target.scale,
      duration: 0.1,
      curve: curve,
    );
  }

  void setFocusedCard(CardComponent? card) {
    final focusedCard = game.focusedCard;
    if (focusedCard == card) return;

    if (focusedCard != null) {
      final oldFocused = focusedCard;
      oldFocused.priority = oldFocused.basePriority;
      oldFocused.clearEffects();
      oldFocused.refreshVisuals();
      if (!oldFocused.isDragging) {
        oldFocused.add(
          MoveEffect.to(
            oldFocused.originalPosition,
            EffectController(duration: 0.15, curve: Curves.easeIn),
          ),
        );
        oldFocused.add(
          ScaleEffect.to(
            Vector2.all(game.handCardScale),
            EffectController(duration: 0.15, curve: Curves.easeIn),
          ),
        );
      }
      game.targetingLine.hide();
      clearTargetHighlights();
      game.onHideTooltip();
    }

    game.focusedCard = card;

    if (card != null) {
      card.priority = GameConstants.priorityCardFocused;
      card.clearEffects();
      card.refreshVisuals();
      if (!card.isDragging) {
        card.add(
          MoveEffect.to(
            card.originalPosition + Vector2(0, -GameConstants.cardFocusLift),
            EffectController(duration: 0.2, curve: Curves.easeOut),
          ),
        );
        card.add(
          ScaleEffect.to(
            Vector2.all(game.handCardScale * GameConstants.cardFocusScale),
            EffectController(duration: 0.2, curve: Curves.easeOut),
          ),
        );
      }
      game.targetingLine.color = card.getElementalColor();
      applyTargetHighlights(card.card.data.target);
      _showTooltip(card);
    }
    _refreshHoverTooltip();
  }

  void clearTargetHighlights() {
    for (var enemy in game.enemyCards) {
      enemy.setHighlight(false);
    }
    game.heroCard?.setHighlight(false);
  }

  void applyTargetHighlights(CardTarget target) {
    if (target == CardTarget.singleEnemy || target == CardTarget.allEnemies) {
      for (var enemy in game.enemyCards) {
        enemy.setHighlight(true);
      }
    } else if (target == CardTarget.self) {
      game.heroCard?.setHighlight(true);
    }
  }
}
