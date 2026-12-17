import 'package:meta/meta.dart';

import '../../../models/enemy_instance.dart';
import '../../../models/map_node.dart';
import '../encounter_system.dart';

/// Un ennemi tiré pour une rencontre, à son échelle, et ce qu'il rapporte
/// (spec P-05 vague 7, A34 ; lot 2, C18).
@immutable
class EncounterEnemy {
  const EncounterEnemy({
    required this.id,
    required this.tier,
    required this.hp,
    required this.damage,
    required this.coefficient,
    required this.openTierSteps,
    required this.isChampion,
    required this.xp,
    required this.gold,
  });

  final String id;

  /// Nul pour un boss, qui n'a pas de tier : le rapport écrit « — ».
  final int? tier;
  final int hp;
  final int damage;

  /// m (C3).
  final double coefficient;

  /// k (C9).
  final int openTierSteps;
  final bool isChampion;

  /// Sa part de la récompense du nœud (C13).
  final int xp;
  final int gold;

  Map<String, Object?> toJson() => {
    'id': id,
    'tier': tier,
    'hp': hp,
    'damage': damage,
    'm': coefficient,
    'k': openTierSteps,
    'champion': isChampion,
    'xp': xp,
    'gold': gold,
  };
}

/// La rencontre telle que `CombatController.initializeCombat` l'a composée :
/// le m de l'acte, la récompense du nœud, les places tirées, et l'échelle de
/// chaque ennemi (A34, C18).
@immutable
class EncounterRecord {
  const EncounterRecord({
    required this.nodeType,
    required this.coefficient,
    required this.reward,
    required this.places,
    required this.enemies,
  });

  final MapNodeType nodeType;

  /// Le m de l'acte, avant le nœud (C1).
  final double coefficient;

  /// La récompense du nœud (C11, C12).
  final double reward;
  final int places;
  final List<EncounterEnemy> enemies;

  /// Les tirés [enemies] (plateau et réserve) de [encounter], lus à leur
  /// échelle ; un [nodeType] nul est un combat.
  static EncounterRecord of({
    required MapNodeType? nodeType,
    required Encounter encounter,
    required List<EnemyInstance> enemies,
  }) {
    return EncounterRecord(
      nodeType: nodeType ?? MapNodeType.combat,
      coefficient: encounter.coefficient,
      reward: encounter.reward,
      places: encounter.places,
      enemies: [
        for (final enemy in enemies)
          EncounterEnemy(
            id: enemy.data.id,
            tier: enemy.data.boss == null ? enemy.data.tier : null,
            hp: enemy.stats.maxPv,
            damage: enemy.stats.might,
            coefficient: enemy.coefficient,
            openTierSteps: enemy.openTierSteps,
            isChampion: enemy.isChampion,
            xp: enemy.xpReward,
            gold: enemy.goldReward,
          ),
      ],
    );
  }

  /// Les champs de l'événement `encounter`.
  Map<String, Object?> toJson() => {
    'nodeType': nodeType.name,
    'm': coefficient,
    'reward': reward,
    'places': places,
    'enemies': [for (final e in enemies) e.toJson()],
  };
}
