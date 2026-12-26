import '../../models/card_instance.dart';
import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../controllers/deck_controller.dart';

/// Les règles pures du vol (biomes, vague 5, V10) : quelle carte il prend. Le
/// contrôleur du combat l'exécute et rend la carte.
abstract final class TheftRules {
  /// La carte que [thief] prendrait à cet instant : la dernière que le héros a
  /// jouée ce tour et qui est encore dans la défausse, la pioche ou la main —
  /// une carte épuisée, enterrée ou déjà volée laisse celle d'avant. Nulle si le
  /// héros n'a rien joué, ou si [thief] tient déjà une carte.
  static CardInstance? targetOf(
    EnemyInstance thief,
    CombatState combat,
    DeckState deck,
  ) {
    if (thief.stolen != null) return null;
    final piles = [...deck.discardPile, ...deck.drawPile, ...deck.hand];
    for (final id in combat.stealableIds.reversed) {
      final card = piles.where((card) => card.uniqueId == id).firstOrNull;
      if (card != null) return card;
    }
    return null;
  }

  /// La carte que vise le vol annoncé sur le plateau, celle que l'écran montre ;
  /// nulle sans vol annoncé, si le voleur ne jouera pas, ou sans carte à prendre.
  static CardInstance? aimed(CombatState combat, DeckState deck) {
    final thief = combat.enemies
        .where(
          (enemy) =>
              enemy.stats.currentPv > 0 &&
              !enemy.losesAction &&
              (enemy.currentIntent?.stealsCard ?? false),
        )
        .firstOrNull;
    return thief == null ? null : targetOf(thief, combat, deck);
  }
}
