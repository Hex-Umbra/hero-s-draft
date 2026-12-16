import '../../models/data/enemy_phase_data.dart';
import '../../models/enemy_instance.dart';

/// Les règles pures des phases d'un ennemi (bestiaire, vague 6, A3 à A8,
/// A15, A16) : la phase qu'il atteint, le réglage d'une liste d'ennemis, que
/// `CombatController` pose sur chaque écriture de son état (A5), et les
/// fractions de l'encoche.
abstract final class PhaseRules {
  /// La phase que [enemy] atteint : la plus profonde de celles dont le seuil
  /// est tombé, `PV × 100 < below × PV max` (A3), jamais en deçà de la
  /// sienne — rien ne recule (A4). Un ennemi aux PV nuls reste dans la sienne :
  /// un coup mortel ne fait pas passer (A7, B195).
  static int reached(EnemyInstance enemy) {
    final stats = enemy.stats;
    var phase = enemy.phaseIndex;
    if (stats.currentPv <= 0) return phase;
    final phases = enemy.data.phases;
    for (var i = enemy.phaseIndex; i < phases.length; i++) {
      if (stats.currentPv * 100 < phases[i].below * stats.maxPv) phase = i + 1;
    }
    return phase;
  }

  /// [enemies] réglés : chaque ennemi qui atteint une phase plus profonde y
  /// passe, son pas à 0 sur la liste neuve, son intention annoncée intacte —
  /// elle se joue, la liste neuve ne sert qu'au tirage suivant (A6, B189).
  /// Rend [enemies] même, sans copie, quand aucun ne passe.
  static List<EnemyInstance> settle(List<EnemyInstance> enemies) {
    List<EnemyInstance>? settled;
    for (var i = 0; i < enemies.length; i++) {
      final enemy = enemies[i];
      final phase = reached(enemy);
      if (phase == enemy.phaseIndex) continue;
      settled ??= List.of(enemies);
      settled[i] = enemy.copyWith(phaseIndex: phase, intentStep: 0);
    }
    return settled ?? enemies;
  }

  /// Les phases que [after] vient de passer depuis [before], la même instance
  /// avant le réglage, dans l'ordre de leurs seuils : toutes celles qu'un seul
  /// coup franchit (bestiaire, vague 10, A19).
  static List<EnemyPhaseData> crossed(
    EnemyInstance before,
    EnemyInstance after,
  ) =>
      after.data.phases.sublist(before.phaseIndex, after.phaseIndex);

  /// La phase que l'écran montre après l'état [applied], quand il montrait
  /// [shown] : celle de l'état s'il est vivant, sinon [shown]. Un état aux PV
  /// nuls peut porter un indice avancé — une carte à deux coups, le premier
  /// fait passer, le second tue (A7) — : ni cri, ni icône, ni sprite sur un
  /// ennemi qui meurt (A14, B195). Un passage se montre quand elle dépasse
  /// [shown].
  static int shownPhase({required int shown, required EnemyInstance applied}) =>
      applied.stats.currentPv > 0 ? applied.phaseIndex : shown;

  /// Les fractions de PV max où l'encoche se marque sur la barre de [enemy] :
  /// les seuils encore devant lui seulement, du plus haut au plus bas — un
  /// seuil franchi n'est plus marqué (A15, B194).
  static List<double> notchFractions(EnemyInstance enemy) => [
        for (final phase in enemy.data.phases.skip(enemy.phaseIndex))
          phase.below / 100,
      ];
}
