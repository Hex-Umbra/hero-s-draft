import '../../models/enemy_instance.dart';
import 'encounter_system.dart';

/// Les règles pures de l'invocation sur le plateau (spec P-05 vague 5, A22,
/// A23) : le compte des invoqués, la garde d'une invocation, et les champs
/// calculés que chaque écrivain de la liste des ennemis relance.
abstract final class PackRules {
  /// Les invoqués vivants de [summonerId] sur [board], lus par `summonerId`.
  static int livingSummonsOf(
    String summonerId,
    Iterable<EnemyInstance> board,
  ) =>
      board.where((e) => e.summonerId == summonerId).length;

  /// Vrai si [summoner], un invocateur, peut invoquer sur [board] : moins de
  /// `max` invoqués vivants, et moins de six ennemis sur le plateau (A22).
  static bool hasRoomToSummon(
    EnemyInstance summoner,
    Iterable<EnemyInstance> board,
  ) =>
      livingSummonsOf(summoner.id, board) < summoner.data.summon!.max &&
      board.length < EncounterSystem.boardEnemies;

  /// [board], chaque instance à son compte d'invoqués vivants.
  static List<EnemyInstance> refresh(List<EnemyInstance> board) => [
        for (final enemy in board)
          enemy.copyWith(livingSummons: livingSummonsOf(enemy.id, board)),
      ];
}
