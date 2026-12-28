import '../../models/card_instance.dart';
import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../../models/rewind_state.dart';

/// Les règles pures de Déjà-vu dans l'état du combat (biomes, vague 6, W21).
abstract final class RewindRules {
  /// La main que [state] note, le tour du joueur ouvert sur [hand] : celle qu'un
  /// ennemi vivant rendra par `deja_vu` ; nulle si aucun ne l'annonce.
  static NotedHand? notedIn(CombatState state, List<CardInstance> hand) {
    final bearer = state.enemies
        .where((e) =>
            e.stats.currentPv > 0 && e.rewind.act == RewindAct.dejaVu)
        .firstOrNull;
    return bearer == null
        ? null
        : NotedHand(bearer.id, [for (final card in hand) card.uniqueId]);
  }

  /// [state], la main notée oubliée si son porteur n'est plus là, ou s'il vient
  /// d'être étourdi depuis [before], ses ennemis d'avant le réglage de leurs
  /// phases (M147).
  static CombatState settle(CombatState state, List<EnemyInstance> before) {
    final noted = state.notedHand;
    if (noted == null) return state;
    int? stunOf(List<EnemyInstance> board) => board
        .where((e) => e.id == noted.bearerId && e.stats.currentPv > 0)
        .firstOrNull
        ?.stunTurns;
    final now = stunOf(state.enemies);
    final was = stunOf(before);
    return now != null && was != null && now <= was
        ? state
        : state.copyWith(clearNotedHand: true);
  }
}
