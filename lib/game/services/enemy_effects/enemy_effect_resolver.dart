import '../../../models/data/charge_data.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../../models/entity_stats.dart';
import '../../controllers/combat_controller.dart';
import '../../controllers/inventory_controller.dart';
import '../../controllers/run_controller.dart';
import '../../systems/support_rules.dart';
import 'enemy_effect_strategies.dart';

/// Le coup qu'un ennemi porte au héros pendant un lancer : ce que les effets
/// suivants en lisent. Neuf à chaque [EnemyEffectResolver.resolve].
class EnemyStrike {
  /// Les PV réellement perdus par le héros, l'Armure déjà passée ; *Ferveur*,
  /// qui donne de la Force, ne la change pas.
  int hpLost = 0;
}

/// Un lancer d'ennemi : qui lance, et ce qu'il peut toucher.
class EnemyCast {
  final String casterId;
  final CombatController combat;
  final RunController run;
  final InventoryController inventory;
  final ChargeCatalog charges;

  const EnemyCast(
    this.casterId, {
    required this.combat,
    required this.run,
    required this.inventory,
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

  /// L'allié que vise l'intention annoncée du lanceur, lu sur son instance et
  /// relu dans l'état du combat (bestiaire, vague 8, A11) ; `null` sans
  /// cible, si elle n'y est plus, ou à 0 PV : l'effet se perd (A13).
  EnemyInstance? get allyTarget {
    final id = caster?.intentTargetId;
    if (id == null) return null;
    for (final enemy in combat.currentState.enemies) {
      if (enemy.id == id) return enemy.stats.currentPv > 0 ? enemy : null;
    }
    return null;
  }

  /// Change par [change] les statistiques de tous les autres ennemis vivants,
  /// en une écriture (biomes, vague 4, F6) ; rien si le lanceur est seul.
  void updateOthers(EntityStats Function(EntityStats stats) change) {
    final state = combat.currentState;
    final others = {
      for (final enemy in SupportRules.othersOf(caster!, state.enemies))
        enemy.id,
    };
    if (others.isEmpty) return;
    combat.updateState(
      state.copyWith(
        enemies: [
          for (final enemy in state.enemies)
            others.contains(enemy.id)
                ? enemy.copyWith(stats: change(enemy.stats))
                : enemy,
        ],
      ),
    );
  }
}

/// L'interprète côté ennemi : lance des effets déjà effectifs, un à un, et rend
/// le coup que le héros en a pris.
abstract final class EnemyEffectResolver {
  static EnemyStrike resolve(EnemyCast cast, List<EnemyEffect> effects) {
    final strike = EnemyStrike();
    for (final effect in effects) {
      if (cast.caster == null) break;
      final strategy = enemyEffectStrategies[effect.effect.type];
      if (strategy == null) {
        throw StateError(
          'aucune stratégie pour l\'effet d\'ennemi ${effect.effect.type}',
        );
      }
      strategy.resolve(cast, effect, strike);
    }
    return strike;
  }
}
