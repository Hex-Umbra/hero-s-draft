import '../../models/data/target_selector.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';

/// Les règles pures du soutien (bestiaire, vague 8, A2, A3, A7 à A10) : les
/// alliés d'un soutien, le classement d'un sélecteur et son seuil, et le
/// réglage des cibles d'une liste d'ennemis, que `CombatController` pose sur
/// chaque écriture de son état.
abstract final class SupportRules {
  /// Le sélecteur de l'effet vers un allié de [intent] ; nul sans intention
  /// ou sans un tel effet.
  static TargetSelector? selectorOf(EnemyIntent? intent) {
    if (intent == null) return null;
    for (final effect in intent.effects) {
      if (effect.target == EnemyEffectTarget.ally) return effect.select;
    }
    return null;
  }

  /// Les alliés de [support] sur [board], dans l'ordre du plateau (A3) : les
  /// autres ennemis, à PV > 0, qui ne sont pas des soutiens. Un soutien ne
  /// vise donc jamais un soutien (A9), ni la réserve, qui n'est pas le
  /// plateau.
  static Iterable<EnemyInstance> alliesOf(
    EnemyInstance support,
    Iterable<EnemyInstance> board,
  ) =>
      board.where(
        (enemy) =>
            enemy.id != support.id &&
            enemy.stats.currentPv > 0 &&
            !enemy.data.isSupport,
      );

  /// Le plus gros coup de [enemy] (A2) : parmi les effets `damage` de sa
  /// liste courante, la plus grande valeur effective — Puissance comprise —
  /// fois ses coups ; non une somme sur la liste. 0 sans coup.
  static int strikeOf(EnemyInstance enemy) {
    var strongest = 0;
    for (final intent in enemy.currentIntents) {
      for (final effect in intent.effects) {
        if (effect.effect.type != 'damage') continue;
        final effective = enemy.effectiveEffect(effect).effect;
        final strike = effective.value * effective.hits;
        if (strike > strongest) strongest = strike;
      }
    }
    return strongest;
  }

  /// Le candidat que [selector] classe premier parmi [candidates] (A2) ; à
  /// égalité, le premier, le plus à gauche du plateau. `most_wounded` : la
  /// plus grande part de PV perdue, au moins `minLost` % si [threshold] ;
  /// `strongest` : le plus gros coup ([strikeOf]). Nul sans candidat, ou
  /// sans candidat au seuil.
  static EnemyInstance? pick(
    TargetSelector selector,
    Iterable<EnemyInstance> candidates, {
    bool threshold = true,
  }) {
    EnemyInstance? best;
    switch (selector.rule) {
      case TargetRule.mostWounded:
        final minLost = threshold ? selector.minLost : null;
        for (final candidate in candidates) {
          final stats = candidate.stats;
          final lost = stats.maxPv - stats.currentPv;
          if (minLost != null && lost * 100 < minLost * stats.maxPv) continue;
          // Deux parts se comparent en produits croisés, sans division.
          if (best == null ||
              lost * best.stats.maxPv >
                  (best.stats.maxPv - best.stats.currentPv) * stats.maxPv) {
            best = candidate;
          }
        }
      case TargetRule.strongest:
        var bestStrike = 0;
        for (final candidate in candidates) {
          final strike = strikeOf(candidate);
          if (best == null || strike > bestStrike) {
            best = candidate;
            bestStrike = strike;
          }
        }
    }
    return best;
  }

  /// L'id de l'allié que vise [intent] de [support] sur [board] (A7, A8) :
  /// celui que le sélecteur de son effet vers un allié désigne, seuil compris
  /// si [threshold] ; nul sans un tel effet ou sans cible.
  static String? targetOf(
    EnemyInstance support,
    EnemyIntent? intent,
    Iterable<EnemyInstance> board, {
    bool threshold = true,
  }) {
    final selector = selectorOf(intent);
    if (selector == null) return null;
    return pick(selector, alliesOf(support, board), threshold: threshold)?.id;
  }

  /// [enemies] réglés (A10) : chaque soutien dont l'intention annoncée vise un
  /// allié, et dont la cible est absente, à 0 PV ou nulle, en reçoit une
  /// autre par la même règle sans son seuil — l'intention annoncée se joue
  /// même si son motif a disparu (B171) —, ou n'en a plus. Une cible vivante
  /// reste. Rend [enemies] même, sans copie, quand aucune cible ne change.
  static List<EnemyInstance> settle(List<EnemyInstance> enemies) {
    List<EnemyInstance>? settled;
    for (var i = 0; i < enemies.length; i++) {
      final support = enemies[i];
      final selector = selectorOf(support.currentIntent);
      if (selector == null) continue;
      final current = support.intentTargetId;
      if (current != null &&
          enemies.any((e) => e.id == current && e.stats.currentPv > 0)) {
        continue;
      }
      final target = pick(
        selector,
        alliesOf(support, enemies),
        threshold: false,
      )?.id;
      if (target == current) continue;
      settled ??= List.of(enemies);
      settled[i] = target == null
          ? support.copyWith(clearIntentTarget: true)
          : support.copyWith(intentTargetId: target);
    }
    return settled ?? enemies;
  }
}
