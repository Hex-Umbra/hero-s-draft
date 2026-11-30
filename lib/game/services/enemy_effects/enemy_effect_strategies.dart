import '../../../models/enemy_intent.dart';
import '../../../models/status_effect.dart';
import '../../systems/charge_rules.dart';
import '../../systems/stat_gains.dart';
import '../damage_pipeline.dart';
import '../effect_resolver.dart';
import 'enemy_effect_resolver.dart';

/// Ce qu'un type d'effet fait quand un ennemi le lance.
abstract class EnemyEffectStrategy {
  const EnemyEffectStrategy();

  void resolve(EnemyCast cast, EnemyEffect effect);
}

/// `damage` vers le héros.
class StrikeHeroStrategy extends EnemyEffectStrategy {
  const StrikeHeroStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect) {
    assert(effect.target == EnemyEffectTarget.hero);
    final caster = cast.caster!;
    final (dmg, isCrit) = DamagePipeline.calculate(
      initialDamage: effect.effect.value,
      attackerStats: caster.stats,
      defenderStats: cast.run.currentState.heroStats,
      charges: cast.charges,
    );

    cast.run.updateHeroStats((s) => ChargeRules.noteHit(s, cast.charges));
    cast.run.takeDamage(dmg, isCrit: isCrit);
  }
}

/// `armor` sur soi.
class GainArmorStrategy extends EnemyEffectStrategy {
  const GainArmorStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect) {
    assert(effect.target == EnemyEffectTarget.self);
    final caster = cast.caster!;
    cast.combat.updateEnemy(
      caster.copyWith(
        stats: StatGains.apply(
          caster.stats,
          StatGain(GainResource.armor, effect.effect.value, GainSource.enemyIntent),
          const [],
        ),
      ),
    );
  }
}

/// `apply_status` sur soi.
class ApplyStatusStrategy extends EnemyEffectStrategy {
  const ApplyStatusStrategy();

  @override
  void resolve(EnemyCast cast, EnemyEffect effect) {
    assert(effect.target == EnemyEffectTarget.self);
    final caster = cast.caster!;
    final status = EffectResolver.createStatus(
      effect.effect.statusId!,
      effect.effect.value,
      effect.effect.duration ?? 1,
      sourceId: StatusSource.enemy(caster.data.id),
    )!;
    cast.combat.updateEnemy(
      caster.copyWith(stats: caster.stats.addStatus(status)),
    );
  }
}

const Map<String, EnemyEffectStrategy> enemyEffectStrategies = {
  'damage': StrikeHeroStrategy(),
  'armor': GainArmorStrategy(),
  'apply_status': ApplyStatusStrategy(),
};
