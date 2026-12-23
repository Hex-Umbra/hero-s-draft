import 'dart:math';

import '../../models/data/card_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';
import '../../models/entity_stats.dart';
import '../../models/status_effect.dart';
import '../services/effect_resolver.dart';

/// Les règles pures de la loi (biomes, vague 4, F10 à F14) : qui interdit une
/// carte, la faute qu'elle compte, et ce que le coup qui les pèse en fait.
/// `CombatController` les applique à chaque carte et signature jouée,
/// `TurnPhaseManager` à chaque intention résolue.
abstract final class FaultRules {
  /// Les ids des ennemis de [enemies] dont la loi interdit [type].
  static Set<String> forbidding(Iterable<EnemyInstance> enemies, CardType type) =>
      {
        for (final enemy in enemies)
          if (enemy.forbiddenType == type) enemy.id,
      };

  /// [enemies], une faute de plus à chacun de [ids] qui vit encore, que la
  /// carte lui ait laissé sa loi ou non (F11). Rend [enemies] même quand aucun
  /// n'y est.
  static List<EnemyInstance> counted(
    List<EnemyInstance> enemies,
    Set<String> ids,
  ) {
    bool counts(EnemyInstance enemy) =>
        ids.contains(enemy.id) && enemy.stats.currentPv > 0;
    if (!enemies.any(counts)) return enemies;
    return [
      for (final enemy in enemies)
        counts(enemy) ? enemy.copyWith(faults: enemy.faults + 1) : enemy,
    ];
  }

  /// [enemy], son intention écrite [played] jouée : si un de ses coups pesait les
  /// fautes, le compte repart de zéro (F13), et sans aucune faute il prend
  /// l'altération de l'innocence (F14), telle qu'écrite, à la place de celle
  /// qu'une innocence d'avant lui a laissée. Lui-même sinon, ou à 0 PV.
  static EnemyInstance judged(EnemyInstance enemy, EnemyIntent played) {
    if (enemy.stats.currentPv <= 0 ||
        !played.effects.any((effect) => effect.perFault != null)) {
      return enemy;
    }
    final innocent = played.innocent;
    if (enemy.faults > 0 || innocent == null) return enemy.copyWith(faults: 0);
    return enemy.copyWith(
      acquittals: List.unmodifiable([...enemy.acquittals, innocent]),
      stats: _withInstead(
        enemy.stats,
        EffectResolver.createStatus(
          innocent.statusId,
          innocent.value,
          innocent.duration,
        )!
            .copyWith(sourceId: StatusSource.innocence(enemy.data.id)),
      ),
    );
  }

  /// [stats], [status] à la place de l'entrée qu'il aurait rejointe.
  static EntityStats _withInstead(EntityStats stats, StatusEffect status) =>
      stats.copyWith(
        statuses: [
          for (final other in stats.statuses)
            if (!other.mergesWith(status)) other,
          status,
        ],
      );

  /// Les fautes que la balance montre (F26) : le compte le plus lourd des ennemis
  /// de [enemies] encore en vie qui portent une loi ; nul s'il n'y en a aucun.
  static int? shownCount(Iterable<EnemyInstance> enemies) => [
        for (final enemy in enemies)
          if (enemy.data.bearsLaw && enemy.stats.currentPv > 0) enemy.faults,
      ].fold<int?>(null, (most, count) => max(most ?? 0, count));

  /// Les cris, dans [locale], des innocences prononcées entre [before] et
  /// [after], deux états du plateau (F14). Un ennemi absent de [before] entre ou
  /// se relève : ses innocences passées ne se recrient pas.
  static Set<String> cries(
    Iterable<EnemyInstance> before,
    Iterable<EnemyInstance> after,
    String locale,
  ) {
    final heard = {
      for (final enemy in before) enemy.id: enemy.acquittals.length,
    };
    return {
      for (final enemy in after)
        if (heard[enemy.id] case final count?)
          for (final innocent in enemy.acquittals.skip(count))
            innocent.shoutOf(locale),
    };
  }
}
