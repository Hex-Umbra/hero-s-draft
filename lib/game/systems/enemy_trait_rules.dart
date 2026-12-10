import 'dart:math';

import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';

/// Les règles des traits d'un ennemi (spec P-05 vague 4, §4.3, §4.4). Un trait
/// est permanent : un porteur gelé garde les siens (B144).
abstract final class EnemyTraitRules {
  /// La chance d'esquive de [enemy], à son rang ; 0 sans esquive.
  static int dodgeChance(EnemyInstance enemy) {
    for (final trait in enemy.data.traits) {
      if (trait is DodgeTrait) return trait.chanceAt(enemy.rank);
    }
    return 0;
  }

  /// La riposte de [enemy] ; nulle sans elle.
  static RiposteTrait? riposteOf(EnemyInstance enemy) {
    for (final trait in enemy.data.traits) {
      if (trait is RiposteTrait) return trait;
    }
    return null;
  }

  /// Le jet d'un trait : faux sans tirer sous 1 %, sinon vrai si le tirage
  /// tombe sous [chance].
  static bool rolls(int chance, {Random? random}) {
    if (chance < 1) return false;
    return (random ?? Random()).nextInt(100) < chance;
  }
}
