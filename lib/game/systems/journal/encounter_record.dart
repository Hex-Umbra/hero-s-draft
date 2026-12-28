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
    required this.drawnTier,
    required this.hp,
    required this.damage,
    required this.coefficient,
    required this.softSteps,
    required this.isChampion,
    required this.xp,
    required this.gold,
  });

  final String id;

  /// Nul pour un boss, qui n'a pas de tier : le rapport écrit « — ».
  final int? tier;

  /// Le tier sous lequel il est tiré (biomes, L27) : son tier naturel, [tier],
  /// plus ceux qu'il a gravis, sans plafond ; dans la finale, celui de
  /// `promotionCap` au plus, et le sien au moins. Nul pour un boss.
  final int? drawnTier;
  final int hp;
  final int damage;

  /// m (C3).
  final double coefficient;

  /// k (biomes, K2, K3).
  final int softSteps;
  final bool isChampion;

  /// Sa part de la récompense du nœud (C13).
  final int xp;
  final int gold;

  Map<String, Object?> toJson() => {
    'id': id,
    'tier': tier,
    'drawnTier': drawnTier,
    'hp': hp,
    'damage': damage,
    'm': coefficient,
    'k': softSteps,
    'champion': isChampion,
    'xp': xp,
    'gold': gold,
  };
}

/// L'acte où se joue une rencontre (biomes, L27) : son biome tel que l'ordre de
/// la run le nomme, et nul pour une run faite à la main ; le lieu qui le joue ;
/// sa boucle et sa place ; son niveau, qui n'est pas celui du héros. Dans la
/// finale, la boucle est celle accomplie, et la place est nulle.
@immutable
class EncounterAct {
  const EncounterAct({
    required this.biome,
    required this.location,
    required this.loop,
    required this.loopPlace,
    required this.level,
  });

  final String? biome;
  final String location;
  final int loop;
  final int? loopPlace;
  final int level;
}

/// La rencontre telle que `CombatController.initializeCombat` l'a composée :
/// la récompense du nœud, les places tirées, et l'échelle de chaque ennemi
/// (A34, C18).
@immutable
class EncounterRecord {
  const EncounterRecord({
    required this.nodeType,
    required this.reward,
    required this.places,
    required this.enemies,
  });

  final MapNodeType nodeType;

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
      reward: encounter.reward,
      places: encounter.places,
      enemies: [
        for (final enemy in enemies)
          EncounterEnemy(
            id: enemy.data.id,
            tier: enemy.data.boss == null ? enemy.data.tier : null,
            drawnTier: enemy.data.boss == null
                ? enemy.data.tier + enemy.promotion.tiers
                : null,
            hp: enemy.stats.maxPv,
            damage: enemy.strikeMight,
            coefficient: enemy.coefficient,
            softSteps: enemy.softSteps,
            isChampion: enemy.isChampion,
            xp: enemy.xpReward,
            gold: enemy.goldReward,
          ),
      ],
    );
  }

  /// Les champs de l'événement `encounter` qui viennent de la rencontre ; le
  /// journal y joint ceux de l'acte, [EncounterAct].
  Map<String, Object?> toJson() => {
    'nodeType': nodeType.name,
    'reward': reward,
    'places': places,
    'enemies': [for (final e in enemies) e.toJson()],
  };
}
