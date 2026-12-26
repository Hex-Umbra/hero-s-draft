import 'dart:math' show Random, max, min;

import '../../models/card_instance.dart';
import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';
import '../../models/entity_stats.dart';
import '../../models/seduced_play.dart';
import '../services/displayed_effect_value.dart';

/// Les règles pures de la Séduction (biomes, vague 5, V14 à V17). Elle ne se
/// stocke nulle part : elle se lit sur les porteurs vivants, et s'éteint avec
/// eux. Le contrôleur du combat tire et exécute.
abstract final class SeductionRules {
  static Iterable<(EnemyInstance, SeductionTrait)> _bearers(
    Iterable<EnemyInstance> enemies,
  ) sync* {
    for (final enemy in enemies) {
      if (enemy.stats.currentPv <= 0) continue;
      if (enemy.data.seduction case final trait?) yield (enemy, trait);
    }
  }

  /// La Séduction du héros, en % : ce que montre l'écran parmi ses statuts ; 0
  /// sans porteur vivant.
  static int chanceOf(Iterable<EnemyInstance> enemies) => min(
        100,
        _bearers(enemies).fold(
          0,
          (sum, bearer) => sum + bearer.$2.chanceAt(bearer.$1.phaseIndex),
        ),
      );

  /// La chance, en %, que [card], une carte ou la vue de carte d'une signature,
  /// soit séduite si elle se joue : [chanceOf], ou 0 si elle ne blesse pas. Ce
  /// que montre son jeton.
  static int chanceFor(CardInstance card, Iterable<EnemyInstance> enemies) =>
      card.effective.dealsDamage ? chanceOf(enemies) : 0;

  /// Ce que devient [card], jouée par [hero] dans [combat] : un jet de [die]
  /// pour sa chance, un second pour l'issue ; nul si elle se joue. Lu avant toute
  /// écriture, le coût compris, et sans aucun jet si elle ne risque rien. De
  /// deux porteurs, le premier dit l'issue.
  static SeducedPlay? draw(
    CardInstance card, {
    required EntityStats hero,
    required CombatState combat,
    required Random die,
  }) {
    final chance = chanceFor(card, combat.enemies);
    if (chance == 0 || die.nextInt(100) >= chance) return null;
    final (_, trait) = _bearers(combat.enemies).first;
    if (die.nextInt(100) < trait.refusal) return SeducedPlay.refused(card);
    final shown = shownDamage(card, hero: hero, combat: combat);
    return SeducedPlay.turned(
      card,
      max(1, (shown * trait.selfShare + 50) ~/ 100),
    );
  }

  /// Les dégâts que [card] affiche en main, effets des runes, croissance et
  /// Puissance compris : tous ses coups additionnés, comptés une fois même sur
  /// un groupe (V17).
  static int shownDamage(
    CardInstance card, {
    required EntityStats hero,
    required CombatState combat,
  }) {
    final effective = card.effective;
    final order = [...effective.addedEffects, ...effective.effects];
    return [
      for (final (i, effect) in order.indexed)
        if (effect.type == 'damage')
          effect.hits *
              DisplayedEffectValue.inPlay(
                effect,
                i,
                effective: effective,
                type: card.data.type,
                target: card.data.target,
                hero: hero,
                combat: combat,
              ),
    ].fold(0, (sum, damage) => sum + damage);
  }
}
