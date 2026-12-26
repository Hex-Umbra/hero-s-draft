import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../../models/entity_stats.dart';

/// Les règles pures de la traversée et de l'obole (biomes, vague 5, V19, V20) :
/// qui avance, qui se fait payer. `EnemyInstance` annonce la rive ;
/// `TurnPhaseManager` prend le mana et joue les actions.
abstract final class CrossingRules {
  /// Le mana que l'obole prendra si [hero] finit son tour dans [combat] : ce que
  /// l'écran annonce, et ce que la réserve de *Canalisation* ne gardera pas. 0
  /// hors de son tour, sur un combat fini, ou sans porteur à payer.
  static int fareDue(CombatState combat, EntityStats hero) =>
      _payees(combat, hero)
          .fold(0, (sum, enemy) => sum + enemy.data.crossing!.fare);

  /// [combat], l'obole payée par [hero] : la barque de chaque porteur payé est
  /// retenue. [combat] même quand personne ne l'est.
  static CombatState paid(CombatState combat, EntityStats hero) {
    final ids = {for (final enemy in _payees(combat, hero)) enemy.id};
    if (ids.isEmpty) return combat;
    return combat.copyWith(
      enemies: [
        for (final enemy in combat.enemies)
          ids.contains(enemy.id) ? enemy.heldBack() : enemy,
      ],
    );
  }

  /// Les porteurs que [hero] paie en finissant son tour, dans l'ordre du
  /// plateau : vivants, sur le point d'agir, pas encore payés, tant que son mana
  /// suffit au prix entier du suivant.
  static List<EnemyInstance> _payees(CombatState combat, EntityStats hero) {
    if (combat.turnPhase != TurnPhase.player ||
        combat.isCombatEnded ||
        hero.currentPv <= 0) {
      return const [];
    }
    final payees = <EnemyInstance>[];
    var mana = hero.currentMana;
    for (final enemy in combat.enemies) {
      final fare = enemy.data.crossing?.fare;
      if (fare == null ||
          fare > mana ||
          enemy.stats.currentPv <= 0 ||
          enemy.currentIntent == null ||
          enemy.losesAction ||
          enemy.boat.isHeld) {
        continue;
      }
      mana -= fare;
      payees.add(enemy);
    }
    return payees;
  }

  /// [enemy], son intention jouée : sa rive a frappé, et il repart pour une
  /// traversée à la longueur de sa phase ; sinon, sa barque avance d'un cran,
  /// sauf retenue. Lui-même sans traversée.
  static EnemyInstance rowed(EnemyInstance enemy) {
    final crossing = enemy.data.crossing;
    if (crossing == null || enemy.boat.isHeld) return enemy;
    return enemy.copyWith(
      boat: enemy.isLanding
          ? enemy.boat.landed(crossing.turnsAt(enemy.phaseIndex))
          : enemy.boat.advanced(),
    );
  }
}
