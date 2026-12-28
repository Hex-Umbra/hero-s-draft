import 'dart:math' show max;

import '../../models/combat_state.dart';
import '../../models/data/encounter_rules_data.dart';
import '../../models/run_score.dart';
import '../../models/run_stats.dart';

/// Les règles pures des statistiques et du score d'une run (biomes, vague 6,
/// W24, W28, M149).
abstract final class ScoreRules {
  /// Vrai si gagner [combat] gagne la run : c'est celui du boss de la finale.
  static bool endsRun(CombatState combat) =>
      combat.scale.stage.isFinale && combat.scale.isBoss;

  /// [stats], le combat gagné [won] compté. Une élite ou un boss est un nœud,
  /// en une ou plusieurs parties, et ses ennemis ne comptent pas en plus. Un
  /// invoqué, un petit ou une pièce ne compte jamais : il n'est pas dans
  /// `defeatedEnemies`.
  static RunStats afterCombat(RunStats stats, CombatState won) {
    final CombatScale(:isBoss, :isElite) = won.scale;
    return stats.copyWith(
      turns: stats.turns + won.turnCount,
      cardsPlayed: stats.cardsPlayed + won.cardsPlayed,
      damageDealt: stats.damageDealt + won.damageDealt,
      biggestHit: max(stats.biggestHit, won.biggestHit),
      enemies: stats.enemies +
          (isBoss || isElite ? 0 : won.defeatedEnemies.length),
      elites: stats.elites + (isElite ? 1 : 0),
      bosses: stats.bosses + (isBoss && !endsRun(won) ? 1 : 0),
    );
  }

  /// Le score d'une run gagnée aux statistiques [stats], après [loops] boucles
  /// accomplies : la première ne paie pas.
  static RunScore scoreOf(
    RunStats stats, {
    required int loops,
    required FinaleScore values,
  }) =>
      RunScore([
        for (final source in ScoreSource.values)
          switch (source) {
            ScoreSource.finalBoss =>
              ScoreLine(source: source, count: 1, points: values.finalBoss),
            ScoreSource.loop => ScoreLine(
                source: source,
                count: max(0, loops - 1),
                points: values.loop,
              ),
            ScoreSource.boss => ScoreLine(
                source: source,
                count: stats.bosses,
                points: values.boss,
              ),
            ScoreSource.elite => ScoreLine(
                source: source,
                count: stats.elites,
                points: values.elite,
              ),
            ScoreSource.enemy => ScoreLine(
                source: source,
                count: stats.enemies,
                points: values.enemy,
              ),
          },
      ]);
}
