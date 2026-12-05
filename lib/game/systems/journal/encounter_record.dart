import 'package:meta/meta.dart';

import '../../../models/enemy_instance.dart';
import '../../../models/map_node.dart';
import '../encounter_system.dart';

/// Un ennemi tiré pour une rencontre, à l'échelle de son combat, et ce que le
/// budget le paie.
@immutable
class EncounterEnemy {
  const EncounterEnemy({
    required this.id,
    required this.tier,
    required this.hp,
    required this.damage,
    required this.rating,
  });

  final String id;
  final int tier;
  final int hp;
  final int damage;
  final double rating;

  Map<String, Object?> toJson() => {
    'id': id,
    'tier': tier,
    'hp': hp,
    'damage': damage,
    'rating': rating,
  };
}

/// La rencontre telle que `CombatController.initializeCombat` l'a composée :
/// le budget, l'échelle des ennemis et ce que chacun coûte.
@immutable
class EncounterRecord {
  const EncounterRecord({
    required this.nodeType,
    required this.budget,
    required this.enemyLevel,
    required this.hpMultiplier,
    required this.damageMultiplier,
    required this.maxEnemies,
    required this.enemies,
  });

  final MapNodeType nodeType;
  final BudgetBreakdown budget;
  final int enemyLevel;
  final double hpMultiplier;
  final double damageMultiplier;
  final int maxEnemies;
  final List<EncounterEnemy> enemies;

  /// Le prix de la rencontre : la somme des prix de ses ennemis.
  double get price => enemies.fold(0.0, (sum, e) => sum + e.rating);

  /// Les tirés [enemies] (plateau et réserve), lus à leur échelle ; un
  /// [nodeType] nul est un combat.
  static EncounterRecord of({
    required MapNodeType? nodeType,
    required int act,
    required BudgetBreakdown budget,
    required int enemyLevel,
    required double hpMultiplier,
    required double damageMultiplier,
    required int maxEnemies,
    required List<EnemyInstance> enemies,
    required bool isBoss,
    required bool isElite,
  }) {
    return EncounterRecord(
      nodeType: nodeType ?? MapNodeType.combat,
      budget: budget,
      enemyLevel: enemyLevel,
      hpMultiplier: hpMultiplier,
      damageMultiplier: damageMultiplier,
      maxEnemies: maxEnemies,
      enemies: [
        for (final enemy in enemies)
          EncounterEnemy(
            id: enemy.data.id,
            tier: enemy.data.tier,
            hp: enemy.stats.maxPv,
            damage: enemy.stats.might,
            rating: EncounterSystem.calculateCombatRating(
              data: enemy.data,
              enemyLevel: enemyLevel,
              act: act,
              isBoss: isBoss,
              isElite: isElite,
            ),
          ),
      ],
    );
  }

  /// Les champs de l'événement `encounter`.
  Map<String, Object?> toJson() => {
    'nodeType': nodeType.name,
    'budget': {
      'playerPower': budget.playerPower,
      'expectedPower': budget.expectedPower,
      'baseBudget': budget.baseBudget,
      'powerRatio': budget.powerRatio,
      'powerModifier': budget.powerModifier,
      'nodeMultiplier': budget.nodeMultiplier,
      'finalBudget': budget.finalBudget,
    },
    'enemyLevel': enemyLevel,
    'hpMultiplier': hpMultiplier,
    'damageMultiplier': damageMultiplier,
    'maxEnemies': maxEnemies,
    'enemies': [for (final e in enemies) e.toJson()],
    'price': price,
  };
}
