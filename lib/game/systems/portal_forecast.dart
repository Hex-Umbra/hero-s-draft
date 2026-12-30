import 'package:meta/meta.dart';

import '../../models/data/game_data_registry.dart';
import '../../models/enemy_instance.dart';
import '../../services/map_generator_service.dart';
import 'biome_rules.dart';
import 'encounter_system.dart';

/// Ce que les deux ouvertures de fin de boucle annoncent (biomes, vague 6,
/// W11) : le boss de la finale maintenant, et après une boucle de plus. Calculé
/// par les règles du combat, jamais écrit.
@immutable
class PortalForecast {
  const PortalForecast({
    required this.bossHp,
    required this.bossHpNextLoop,
    required this.blowRisePercent,
    required this.floors,
  });

  /// Les PV du boss final, si le joueur entre maintenant.
  final int bossHp;

  /// Ses PV, si le joueur entre une boucle plus tard.
  final int bossHpNextLoop;

  /// La hausse de ses coups après cette boucle, en %, arrondie.
  final int blowRisePercent;

  /// Les étages de la carte de la finale, celui du boss compris.
  final int floors;

  /// Les chiffres du choix qui suit l'acte [act], le dernier de sa boucle, face au
  /// boss que [finalBossClass] donne à la run ; nul sans finale dans [registry].
  static PortalForecast? of(
    GameDataRegistry registry, {
    required int act,
    required String? finalBossClass,
  }) {
    final rules = registry.encounterRules;
    final finale = rules?.finale;
    final boss = registry.finalBossOf(finalBossClass);
    if (rules == null || finale == null || boss == null) return null;

    EncounterShare shareAt(int act) => EncounterSystem.alone(
          rules,
          boss,
          stage: BiomeRules.stageOf(rules, act, location: finale.location),
          isBoss: true,
        );
    final now = shareAt(act + 1);
    final later = shareAt(act + 1 + rules.loop.order.length);
    final rise = later.attackCoefficient / now.attackCoefficient - 1;

    return PortalForecast(
      bossHp: EnemyInstance.maxPvOf(boss.maxHp, now.hpCoefficient),
      bossHpNextLoop: EnemyInstance.maxPvOf(boss.maxHp, later.hpCoefficient),
      blowRisePercent: (rise * 100).round(),
      floors: MapGeneratorService.actFloors,
    );
  }
}
