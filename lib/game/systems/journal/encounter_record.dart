import 'package:meta/meta.dart';

import '../../../models/enemy_instance.dart';
import '../../../models/map_node.dart';
import '../encounter_system.dart';

/// Un ennemi tiré pour une rencontre, à son échelle, et sa part du budget
/// (spec P-05 vague 7, A34).
@immutable
class EncounterEnemy {
  const EncounterEnemy({
    required this.id,
    required this.tier,
    required this.hp,
    required this.damage,
    required this.share,
    required this.coefficient,
    required this.openTierSteps,
    required this.isChampion,
  });

  final String id;
  final int tier;
  final int hp;
  final int damage;
  final double share;

  /// m (A11).
  final double coefficient;

  /// k (A19).
  final int openTierSteps;
  final bool isChampion;

  Map<String, Object?> toJson() => {
    'id': id,
    'tier': tier,
    'hp': hp,
    'damage': damage,
    'share': share,
    'm': coefficient,
    'k': openTierSteps,
    'champion': isChampion,
  };
}

/// La rencontre telle que `CombatController.initializeCombat` l'a composée :
/// le budget du nœud, les places tirées, et la part de chaque ennemi (A34).
@immutable
class EncounterRecord {
  const EncounterRecord({
    required this.nodeType,
    required this.budget,
    required this.places,
    required this.enemies,
  });

  final MapNodeType nodeType;
  final double budget;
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
      budget: encounter.budget,
      places: encounter.places,
      enemies: [
        for (final enemy in enemies)
          EncounterEnemy(
            id: enemy.data.id,
            tier: enemy.data.tier,
            hp: enemy.stats.maxPv,
            damage: enemy.stats.might,
            share: enemy.share,
            coefficient: enemy.coefficient,
            openTierSteps: enemy.openTierSteps,
            isChampion: enemy.isChampion,
          ),
      ],
    );
  }

  /// Les champs de l'événement `encounter`.
  Map<String, Object?> toJson() => {
    'nodeType': nodeType.name,
    'budget': budget,
    'places': places,
    'enemies': [for (final e in enemies) e.toJson()],
  };
}
