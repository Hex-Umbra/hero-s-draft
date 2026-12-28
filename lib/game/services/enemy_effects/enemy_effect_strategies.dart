import 'dart:math' as math;

import '../../../models/data/charge_data.dart';
import '../../../models/enemy_intent.dart';
import '../../../models/entity_stats.dart';
import '../../../models/status_effect.dart';
import '../../systems/charge_rules.dart';
import '../../systems/phase_rules.dart';
import '../../systems/sack_rules.dart';
import '../../systems/stat_gains.dart';
import '../damage_pipeline.dart';
import '../effect_resolver.dart';
import 'enemy_effect_resolver.dart';

/// Ce qu'un type d'effet fait quand un ennemi le lance.
abstract class EnemyEffectStrategy {
  const EnemyEffectStrategy();

  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike);
}

/// `damage` vers le héros : un jet de dégâts par coup, et le héros mort n'en
/// reçoit pas un de plus. Chaque coup d'un coup perçant ignore sa part de
/// l'Armure sans la consommer (spec P-05 vague 6, A27).
class StrikeHeroStrategy extends EnemyEffectStrategy {
  const StrikeHeroStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target == EnemyEffectTarget.hero);
    final caster = cast.caster!;
    for (var hit = 0; hit < effect.effect.hits; hit++) {
      if (cast.run.currentState.heroStats.currentPv <= 0) return;
      final (dmg, isCrit) = DamagePipeline.calculate(
        initialDamage: effect.effect.value,
        attackerStats: caster.stats,
        defenderStats: cast.run.currentState.heroStats,
        charges: cast.charges,
      );
      cast.run.updateHeroStats((s) => ChargeRules.noteHit(s, cast.charges));
      final pvBefore = cast.run.currentState.heroStats.currentPv;
      cast.run.takeDamage(
        dmg,
        isCrit: isCrit,
        armorPiercePercent: effect.pierce ?? 0,
      );
      strike.hpLost += pvBefore - cast.run.currentState.heroStats.currentPv;
    }
  }
}

/// `armor` sur soi, ou à tous les autres (biomes, vague 4, F6).
class GainArmorStrategy extends EnemyEffectStrategy {
  const GainArmorStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(
      effect.target == EnemyEffectTarget.self ||
          effect.target == EnemyEffectTarget.allies,
    );
    EntityStats cover(EntityStats stats) => StatGains.apply(
          stats,
          StatGain(GainResource.armor, effect.effect.value, GainSource.enemyIntent),
          const [],
        );
    if (effect.target == EnemyEffectTarget.allies) {
      cast.updateOthers(cover);
      return;
    }
    final caster = cast.caster!;
    cast.combat.updateEnemy(caster.copyWith(stats: cover(caster.stats)));
  }
}

/// `apply_status` sur soi, vers le héros, vers l'allié que vise l'intention, ou
/// vers tous les autres (biomes, vague 4, F6) : la Puissance donnée porte le
/// nom du lanceur, comme celle
/// qu'il se donne (bestiaire, vague 8, A11). Le montant d'une marque se fige
/// ici : sa valeur effective, que la Faiblesse du lanceur réduit comme un coup
/// (vague 9, A17, A36).
class ApplyStatusStrategy extends EnemyEffectStrategy {
  const ApplyStatusStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    final statusId = effect.effect.statusId!;
    switch (effect.target) {
      case EnemyEffectTarget.self:
        final caster = cast.caster!;
        final status = EffectResolver.createStatus(
          statusId,
          effect.effect.value,
          effect.effect.duration ?? 1,
          sourceId: StatusSource.enemy(caster.data.id),
        )!;
        cast.combat.updateEnemy(
          caster.copyWith(stats: caster.stats.addStatus(status)),
        );
      case EnemyEffectTarget.ally:
        final target = cast.allyTarget;
        if (target == null) return;
        final status = EffectResolver.createStatus(
          statusId,
          effect.effect.value,
          effect.effect.duration ?? 1,
          sourceId: StatusSource.enemy(cast.caster!.data.id),
        )!;
        cast.combat.updateEnemy(
          target.copyWith(stats: target.stats.addStatus(status)),
        );
      case EnemyEffectTarget.allies:
        final status = EffectResolver.createStatus(
          statusId,
          effect.effect.value,
          effect.effect.duration ?? 1,
          sourceId: StatusSource.enemy(cast.caster!.data.id),
        )!;
        cast.updateOthers((stats) => stats.addStatus(status));
      case EnemyEffectTarget.hero:
        final charge = cast.charges[statusId];
        if (charge != null) {
          cast.run.updateHeroStats(
            (s) => ChargeRules.pose(
              s,
              charge,
              effect.effect.value,
              ChargeBearer.hero,
            ),
          );
          return;
        }
        cast.run.addStatus(
          EffectResolver.createStatus(
            statusId,
            effect.isMark
                ? DamagePipeline.weakened(
                    effect.effect.value,
                    cast.caster!.stats,
                  )
                : effect.effect.value,
            effect.effect.duration ?? 1,
          )!,
        );
    }
  }
}

/// `lifesteal` sur soi : le lanceur se soigne d'une part des PV que le coup
/// vient de faire perdre au héros, arrondie à la demie vers le haut (B140).
class DrainStrategy extends EnemyEffectStrategy {
  const DrainStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target == EnemyEffectTarget.self);
    final healed = (effect.effect.value * strike.hpLost + 50) ~/ 100;
    if (healed == 0) return;
    final caster = cast.caster!;
    final stats = caster.stats;
    cast.combat.updateEnemy(
      caster.copyWith(
        stats: stats.copyWith(
          currentPv: math.min(stats.maxPv, stats.currentPv + healed),
        ),
      ),
    );
  }
}

/// `heal` vers le lanceur ou vers l'allié que vise l'intention (bestiaire,
/// vague 8, A11 ; vague 9, A1) : les PV de la cible plus la valeur, bornés à
/// ses PV max comme le vol de vie ; à pleine vie, le soin est perdu. Vers un
/// allié, rien sans cible ni sur une cible à 0 PV (A13). Un soin ne fait
/// reculer aucune phase.
class HealStrategy extends EnemyEffectStrategy {
  const HealStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target != EnemyEffectTarget.hero);
    final target = effect.target == EnemyEffectTarget.self
        ? cast.caster
        : cast.allyTarget;
    if (target == null) return;
    final stats = target.stats;
    cast.combat.updateEnemy(
      target.copyWith(
        stats: stats.copyWith(
          currentPv: math.min(stats.maxPv, stats.currentPv + effect.effect.value),
        ),
      ),
    );
  }
}

/// `devour` vers un petit du lanceur, celui que vise l'intention (bestiaire,
/// vague 10, A23, A24) : mangé, il rend ses PV au lanceur. Sans proie, le tour
/// est perdu, et une phase qui en voulait une cède à sa sœur (A26, B298) : lu
/// quand il agit, donc jamais sur un lanceur gelé (B312).
class DevourStrategy extends EnemyEffectStrategy {
  const DevourStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.isDevour);
    final prey = cast.allyTarget;
    if (prey != null) {
      cast.combat.devour(cast.casterId, prey.id);
    } else {
      cast.combat.updateEnemy(PhaseRules.withoutPrey(cast.caster!));
    }
  }
}

/// `steal_gold` vers le héros : l'or pris, plafonné à celui du héros, passe au
/// butin du lanceur.
class StealGoldStrategy extends EnemyEffectStrategy {
  const StealGoldStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target == EnemyEffectTarget.hero);
    final stolen = cast.inventory.loseGold(effect.effect.value);
    if (stolen == 0) return;
    final caster = cast.caster!;
    cast.combat.updateEnemy(caster.copyWith(loot: caster.loot + stolen));
  }
}

/// `burst_sack` sur soi, après le coup, absorbé ou non (biomes, vague 3, M57,
/// M65) : le sac se vide, la moitié revient au héros, sans bonus de gain, et le
/// reste est perdu.
class BurstSackStrategy extends EnemyEffectStrategy {
  const BurstSackStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.isSackBurst);
    final caster = cast.caster!;
    if (caster.loot == 0) return;
    cast.inventory.returnGold(SackRules.returnedOnBurst(caster.loot));
    cast.combat.updateEnemy(caster.copyWith(loot: 0));
  }
}

/// `break_armor` vers le héros : l'Armure retirée, plafonnée à celle qu'il a ;
/// ni critique, ni pipeline de dégâts, aucun PV perdu (B169).
class BreakArmorStrategy extends EnemyEffectStrategy {
  const BreakArmorStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target == EnemyEffectTarget.hero);
    final removed = math.min(
      effect.effect.value,
      cast.run.currentState.heroStats.armure,
    );
    if (removed <= 0) return;
    cast.run.updateHeroStats((s) => s.copyWith(armure: s.armure - removed));
  }
}

/// `summon` sur soi : `value` invocations, chacune par le seul écrivain d'un
/// invoqué ; la première que la garde refuse arrête le lancer (A22).
class SummonStrategy extends EnemyEffectStrategy {
  const SummonStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.target == EnemyEffectTarget.self);
    for (var i = 0; i < effect.effect.value; i++) {
      if (!cast.combat.summon(cast.casterId)) return;
    }
  }
}

/// `bury` vers le héros, après son coup : la carte marquée part dans la fosse
/// (biomes, vague 2, C5).
class BuryStrategy extends EnemyEffectStrategy {
  const BuryStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.isBury);
    cast.combat.buryMarkedCard(cast.casterId);
  }
}

/// `steal_card` vers le héros, après son coup, absorbé ou non (biomes, vague 5,
/// V9 à V11).
class StealCardStrategy extends EnemyEffectStrategy {
  const StealCardStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {
    assert(effect.isCardTheft);
    cast.combat.stealCard(cast.casterId);
  }
}

/// `wind_up` et `countdown` sur soi, et un `reflect` sans geste à renvoyer
/// (biomes, vague 5, V8) : ils annoncent, et n'écrivent rien. Le
/// coup d'un élan vient au tour d'après (bestiaire, vague 9, A9) ; l'éclosion,
/// à la fin de la phase (vague 10, A13).
class AnnounceStrategy extends EnemyEffectStrategy {
  const AnnounceStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike) {}
}

/// La stratégie de chaque effet qu'un ennemi lance. Une Trahison y est le coup
/// que son fichier écrit ; l'ennemi lance des effets effectifs, où elle est déjà
/// ce que fait la carte volée (biomes, vague 5, V12).
const Map<String, EnemyEffectStrategy> enemyEffectStrategies = {
  'damage': StrikeHeroStrategy(),
  'armor': GainArmorStrategy(),
  'apply_status': ApplyStatusStrategy(),
  'lifesteal': DrainStrategy(),
  'steal_gold': StealGoldStrategy(),
  'burst_sack': BurstSackStrategy(),
  'bury': BuryStrategy(),
  'steal_card': StealCardStrategy(),
  'break_armor': BreakArmorStrategy(),
  'summon': SummonStrategy(),
  'heal': HealStrategy(),
  'devour': DevourStrategy(),
  'wind_up': AnnounceStrategy(),
  'countdown': AnnounceStrategy(),
  'reflect': AnnounceStrategy(),
  'betray': StrikeHeroStrategy(),
};
