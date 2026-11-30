import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/enemy_effects/enemy_effect_resolver.dart';
import 'package:roguelike_card_game/game/services/enemy_effects/enemy_effect_strategies.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'shipped_data.dart';

void main() {
  final charges = shippedChargeCatalog();
  const orc = EnemyData(id: 'orc', maxHp: 50, baseDamage: 8, spritePath: '');

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3));
  });
  tearDown(() => container.dispose());

  void pose({EntityStats? stats}) => combat.updateState(CombatState(enemies: [
        EnemyInstance(
          id: 'o1',
          data: orc,
          stats:
              stats ?? EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0),
        ),
      ]));

  EnemyCast cast([String id = 'o1']) =>
      EnemyCast(id, combat: combat, run: run, charges: charges);

  EnemyEffect hit(int value) => EnemyEffect(
      CardEffect(type: 'damage', value: value), EnemyEffectTarget.hero);
  EnemyEffect armor(int value) => EnemyEffect(
      CardEffect(type: 'armor', value: value), EnemyEffectTarget.self);
  EnemyEffect might(int value, {int? duration}) => EnemyEffect(
      CardEffect(
          type: 'apply_status',
          value: value,
          statusId: 'might',
          duration: duration),
      EnemyEffectTarget.self);

  EntityStats caster() => combat.currentState.enemies.single.stats;
  int heroPv() => run.currentState.heroStats.currentPv;

  StatusEffect debuff(String id, int value) => StatusEffect(
        id: id,
        name: id,
        type: StatusType.debuff,
        value: value,
        duration: 3,
      );

  test('damage : la Vulnerabilite du heros, 10 font 15', () {
    pose();
    run.updateHeroStats((s) => s.addStatus(debuff('vulnerable', 2)));
    EnemyEffectResolver.resolve(cast(), [hit(10)]);
    expect(heroPv(), 100 - 15);
  });

  test('damage : la Foudre chargee du heros, +6 et le coup note', () {
    pose();
    run.updateHeroStats(
        (s) => ChargeRules.pose(s, charges['shock']!, 3, ChargeBearer.hero));
    EnemyEffectResolver.resolve(cast(), [hit(10)]);
    expect(heroPv(), 100 - 16);
    expect(run.currentState.heroStats.chargeHits, [const ChargeHit(6)]);
  });

  test('damage : la Faiblesse du lanceur, 10 font 8', () {
    pose(
      stats: EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0)
          .addStatus(debuff('weakness', 1)),
    );
    EnemyEffectResolver.resolve(cast(), [hit(10)]);
    expect(heroPv(), 100 - 8);
  });

  test('damage : le critique force a 100, 10 font 15', () {
    pose(
      stats: EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0, critChance: 100),
    );
    EnemyEffectResolver.resolve(cast(), [hit(10)]);
    expect(heroPv(), 100 - 15);
  });

  test('armor : l Armure du lanceur par StatGains, le heros intact', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [armor(6)]);
    expect(caster().armure, 6);
    expect(heroPv(), 100);
  });

  test('apply_status : la Puissance au nom de la donnee, 99 tours', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [might(2, duration: 99)]);
    final entry = caster().statuses.single;
    expect(entry.id, 'might');
    expect(entry.name, 'Puissance');
    expect(entry.type, StatusType.buff);
    expect(entry.value, 2);
    expect(entry.duration, 99);
    expect(entry.sourceId, 'enemy:orc');
  });

  test('apply_status : deux Puissances fusionnent en une entree', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [might(2, duration: 99)]);
    EnemyEffectResolver.resolve(cast(), [might(2, duration: 99)]);
    expect(caster().statuses.single.value, 4);
  });

  test('apply_status sans duree : un tour, comme une carte', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [might(2)]);
    expect(caster().statuses.single.duration, 1);
  });

  test(
      'deux effets se resolvent jusqu au dernier, meme si le premier tue le '
      'heros', () {
    pose();
    run.updateHeroStats((s) => s.copyWith(currentPv: 5));
    EnemyEffectResolver.resolve(cast(), [hit(10), armor(6)]);
    expect(run.currentState.isDead, isTrue);
    expect(caster().armure, 6);
  });

  test('le lanceur est relu a chaque effet', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [armor(6), armor(4)]);
    expect(caster().armure, 10);
  });

  test('un lanceur absent ne resout rien', () {
    pose();
    final before = combat.currentState;
    EnemyEffectResolver.resolve(cast('fantome'), [hit(10), armor(6)]);
    expect(heroPv(), 100);
    expect(identical(combat.currentState, before), isTrue);
  });

  test('chaque ligne de castable a sa strategie, et chaque strategie sa ligne',
      () {
    expect(
      {for (final c in EnemyEffect.castable) c.type},
      enemyEffectStrategies.keys.toSet(),
    );
  });
}
