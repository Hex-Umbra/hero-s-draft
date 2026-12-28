import '../../models/data/target_selector.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';
import 'pack_rules.dart';

/// Les règles pures du soutien (bestiaire, vague 8, A2, A3, A7 à A10) : les
/// alliés d'un soutien, le classement d'un sélecteur et son seuil, et le
/// réglage des cibles d'une liste d'ennemis, que `CombatController` pose sur
/// chaque écriture de son état. Le Festin les reprend, sur les petits de son
/// lanceur (vague 10, A23).
abstract final class SupportRules {
  /// L'effet vers un allié de [intent] ; nul sans intention ou sans un tel
  /// effet.
  static EnemyEffect? _allyEffectOf(EnemyIntent? intent) => intent?.effects
      .where((effect) => effect.target == EnemyEffectTarget.ally)
      .firstOrNull;

  /// Ceux que [effect], vers un allié, peut viser pour [caster] sur [board] :
  /// les petits vivants du lanceur pour un Festin, ses alliés sinon.
  static Iterable<EnemyInstance> _candidatesOf(
    EnemyInstance caster,
    EnemyEffect effect,
    Iterable<EnemyInstance> board,
  ) =>
      effect.isDevour
          ? PackRules.minionsOf(caster, board)
          : alliesOf(caster, board);

  /// Vrai si un autre ennemi peut aider [enemy] : jamais un porteur de
  /// `guarded`, gardé ou non (biomes, vague 6, W15 bis).
  static bool canBeHelped(EnemyInstance enemy) => !enemy.data.bearsGuard;

  /// Les autres ennemis de [enemy] sur [board], à PV > 0, soutiens compris,
  /// dans l'ordre du plateau : ceux que vise la cible `allies` (biomes, vague
  /// 4, F6), et qu'attend `has_others`. Celui que rien n'aide ([canBeHelped])
  /// n'en est jamais.
  static Iterable<EnemyInstance> othersOf(
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
  ) =>
      board.where((e) =>
          e.id != enemy.id && e.stats.currentPv > 0 && canBeHelped(e));

  /// Les alliés de [support] sur [board], dans l'ordre du plateau (A3) : les
  /// autres ennemis, à PV > 0, qui ne sont pas des soutiens. Un soutien ne
  /// vise donc jamais un soutien (A9), ni la réserve, qui n'est pas le
  /// plateau.
  static Iterable<EnemyInstance> alliesOf(
    EnemyInstance support,
    Iterable<EnemyInstance> board,
  ) =>
      othersOf(support, board).where((enemy) => !enemy.data.isSupport);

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
    final effect = _allyEffectOf(intent);
    if (effect == null) return null;
    return pick(
      effect.select!,
      _candidatesOf(support, effect, board),
      threshold: threshold,
    )?.id;
  }

  /// [enemies] réglés (A10) : chaque soutien dont l'intention annoncée vise un
  /// allié, et dont la cible est absente, à 0 PV ou nulle, en reçoit une
  /// autre par la même règle sans son seuil — l'intention annoncée se joue
  /// même si son motif a disparu (B171) —, ou n'en a plus. Une cible vivante
  /// reste. Un Festin y prend aussi les PV de sa proie, relus à chaque écriture
  /// (vague 10, A24). Rend [enemies] même, sans copie, quand rien ne change.
  static List<EnemyInstance> settle(List<EnemyInstance> enemies) {
    List<EnemyInstance>? settled;
    for (var i = 0; i < enemies.length; i++) {
      final support = enemies[i];
      final effect = _allyEffectOf(support.currentIntent);
      final target =
          effect == null ? null : _settledTarget(support, effect, enemies);
      final id = effect == null ? support.intentTargetId : target?.id;
      final preyPv = effect != null && effect.isDevour && target != null
          ? target.stats.currentPv
          : 0;
      if (id == support.intentTargetId && preyPv == support.preyPv) continue;
      settled ??= List.of(enemies);
      settled[i] = support.copyWith(
        intentTargetId: id,
        clearIntentTarget: id == null,
        preyPv: preyPv,
      );
    }
    return settled ?? enemies;
  }

  /// La cible de [effect], que [support] a annoncé, sur [enemies] : la sienne
  /// si elle vit, sinon une autre, sans seuil ; nulle sans candidat.
  static EnemyInstance? _settledTarget(
    EnemyInstance support,
    EnemyEffect effect,
    List<EnemyInstance> enemies,
  ) =>
      enemies
          .where((e) =>
              e.id == support.intentTargetId && e.stats.currentPv > 0)
          .firstOrNull ??
      pick(
        effect.select!,
        _candidatesOf(support, effect, enemies),
        threshold: false,
      );
}
