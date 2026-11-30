import '../../../models/data/charge_data.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../controllers/combat_controller.dart';
import '../../controllers/run_controller.dart';
import 'enemy_effect_strategies.dart';

/// Un lancer d'ennemi : qui lance, et ce qu'il peut toucher.
class EnemyCast {
  final String casterId;
  final CombatController combat;
  final RunController run;
  final ChargeCatalog charges;

  const EnemyCast(
    this.casterId, {
    required this.combat,
    required this.run,
    required this.charges,
  });

  /// Le lanceur, relu dans l'état du combat à chaque appel ; `null` s'il n'y
  /// est plus.
  EnemyInstance? get caster {
    for (final enemy in combat.currentState.enemies) {
      if (enemy.id == casterId) return enemy;
    }
    return null;
  }
}

/// L'interprète côté ennemi : lance des effets déjà effectifs, un à un.
abstract final class EnemyEffectResolver {
  static void resolve(EnemyCast cast, List<EnemyEffect> effects) {
    for (final effect in effects) {
      if (cast.caster == null) return;
      final strategy = enemyEffectStrategies[effect.effect.type];
      if (strategy == null) {
        throw StateError(
          'aucune stratégie pour l\'effet d\'ennemi ${effect.effect.type}',
        );
      }
      strategy.resolve(cast, effect);
    }
  }
}
