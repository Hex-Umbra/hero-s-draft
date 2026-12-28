import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import 'phase_rules.dart';

/// Les règles pures de la garde et du coup arrêté (biomes, vague 6, W15, W16),
/// que `CombatController` pose sur chaque écriture de son état.
abstract final class GuardRules {
  /// [state] réglé : chaque ennemi y prend sa garde ([_isGuarded]) et son
  /// plancher de PV ([_floorOf]). Rend [state] même, sans copie, quand rien ne
  /// change.
  static CombatState settle(CombatState state) {
    List<EnemyInstance>? settled;
    for (final (i, enemy) in state.enemies.indexed) {
      final guarded = _isGuarded(enemy, state);
      final floor = _floorOf(enemy);
      if (guarded == enemy.isGuarded && floor == enemy.stats.hpFloor) continue;
      settled ??= List.of(state.enemies);
      settled[i] = enemy.copyWith(
        isGuarded: guarded,
        stats: enemy.stats.copyWith(hpFloor: floor),
      );
    }
    return settled == null ? state : state.copyWith(enemies: settled);
  }

  /// Vrai si [enemy], porteur de `guarded`, n'est pas seul dans [state] : un
  /// autre est au plateau, mort pas encore nettoyé compris, ou attend d'y
  /// venir, en réserve ou divisé.
  static bool _isGuarded(EnemyInstance enemy, CombatState state) =>
      enemy.data.bearsGuard &&
      (state.enemies.any((other) => other.id != enemy.id) ||
          state.pendingEnemies.isNotEmpty ||
          state.divided.any((divided) => !divided.holds(enemy.id)));

  /// Les PV où s'arrête un coup sur [enemy] : les plus hauts qui franchissent son
  /// prochain seuil, s'il est `stopsBlow` ; 0 sans un tel seuil.
  static int _floorOf(EnemyInstance enemy) {
    final next = enemy.data.phases.elementAtOrNull(enemy.phaseIndex);
    return next != null && next.stopsBlow
        ? PhaseRules.highestUnder(next.below, enemy.stats.maxPv)
        : 0;
  }
}
