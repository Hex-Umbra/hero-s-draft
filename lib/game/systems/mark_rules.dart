import 'dart:math' as math;

import '../../models/entity_stats.dart';
import '../../models/status_effect.dart';

/// Les règles de la marque (bestiaire, vague 9, A12 à A15, A23), la même pour
/// le héros et pour un ennemi : elle compte les fins de tour de son porteur,
/// puis le frappe. Des fonctions pures : le contrôleur dit quand un tour
/// finit, et écrit.
abstract final class MarkRules {
  static bool isMark(StatusEffect status) =>
      StatusFamily.of(status.id) == StatusFamily.deadline;

  static bool isMarked(EntityStats stats) => stats.statuses.any(isMark);

  /// Les marques de [stats], la plus proche d'abord (A29) ; à la même date,
  /// dans l'ordre de la pose, celui où elles frappent.
  static List<StatusEffect> byDeadline(EntityStats stats) {
    final marks = stats.statuses.where(isMark).indexed.toList()
      ..sort((a, b) {
        final byTurns = a.$2.duration.compareTo(b.$2.duration);
        return byTurns != 0 ? byTurns : a.$1.compareTo(b.$1);
      });
    return [for (final (_, mark) in marks) mark];
  }

  /// Les tours restants que l'écran écrit, celui en cours compris : une
  /// marque due qui attend son coup se lit encore 1 (A30).
  static int shownTurns(StatusEffect mark) => math.max(1, mark.duration);

  /// La fin d'un tour du porteur : un tour de moins à chaque marque. Une
  /// marque à 0 est due ; elle reste jusqu'à [strike].
  static EntityStats countDown(EntityStats stats) => stats.copyWith(
        statuses: [
          for (final status in stats.statuses)
            isMark(status)
                ? status.copyWith(duration: status.duration - 1)
                : status,
        ],
      );

  /// La prochaine marque due, dans l'ordre de la pose ; nulle s'il n'y en a
  /// pas, ou si le porteur est mort : une marque ne frappe pas un mort.
  static StatusEffect? nextDue(EntityStats stats) => stats.currentPv <= 0
      ? null
      : stats.statuses
          .where((status) => isMark(status) && status.duration <= 0)
          .firstOrNull;

  /// [mark] sort et frappe, d'un seul tenant : l'Armure, puis les PV. Ni
  /// critique, ni Vulnérable, ni Foudre : la règle du Poison (A15). [sheltered],
  /// elle sort sans blesser son porteur, à l'abri (biomes, vague 3, M64).
  static EntityStats strike(
    EntityStats stats,
    StatusEffect mark, {
    bool sheltered = false,
  }) => stats
      .copyWith(
        statuses: [
          for (final status in stats.statuses)
            if (!identical(status, mark)) status,
        ],
      )
      .takeDamage(mark.value, sheltered: sheltered);

  /// La fin d'un tour d'un porteur dont les marques ne se montrent pas une à
  /// une, un ennemi, à l'abri si [sheltered] : le décompte, puis chaque marque
  /// due.
  static EntityStats endTurn(EntityStats stats, {required bool sheltered}) {
    var next = countDown(stats);
    for (var mark = nextDue(next); mark != null; mark = nextDue(next)) {
      next = strike(next, mark, sheltered: sheltered);
    }
    return next;
  }
}
