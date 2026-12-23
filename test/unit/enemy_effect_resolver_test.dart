import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/enemy_effects/enemy_effect_resolver.dart';
import 'package:roguelike_card_game/game/services/enemy_effects/enemy_effect_strategies.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/target_selector.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/inventory_state.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';

void main() {
  final charges = shippedChargeCatalog();
  const orc = EnemyData(id: 'orc', maxHp: 50, baseDamage: 8, spritePath: '');

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late InventoryController inventory;

  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    inventory = container.read(inventoryProvider.notifier);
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

  EnemyCast cast([String id = 'o1']) => EnemyCast(id,
      combat: combat, run: run, inventory: inventory, charges: charges);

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

  EnemyEffect posed(String id, int value, {int? duration}) => EnemyEffect(
      CardEffect(
          type: 'apply_status',
          value: value,
          statusId: id,
          duration: duration),
      EnemyEffectTarget.hero);

  EnemyEffect drain(int percent) => EnemyEffect(
      CardEffect(type: 'lifesteal', value: percent), EnemyEffectTarget.self);
  EnemyEffect steal(int gold) => EnemyEffect(
      CardEffect(type: 'steal_gold', value: gold), EnemyEffectTarget.hero);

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

  EntityStats heroStats() => run.currentState.heroStats;

  test('apply_status vers le heros : le statut pose a sa duree', () {
    final cases = <(String, List<EnemyEffect>, String, int, int)>[
      ('Poison', [posed('poison', 1, duration: 3)], 'poison', 1, 3),
      (
        'Faiblesse',
        [hit(8), posed('weakness', 1, duration: 1)],
        'weakness',
        1,
        1,
      ),
      (
        'Vulnerable',
        [hit(8), posed('vulnerable', 1, duration: 2)],
        'vulnerable',
        1,
        2,
      ),
    ];
    pose();
    for (final (label, effects, id, value, duration) in cases) {
      run.updateHeroStats((s) => s.copyWith(statuses: const []));
      EnemyEffectResolver.resolve(cast(), effects);
      final entry = heroStats().statuses.single;
      expect(entry.id, id, reason: label);
      expect(entry.value, value, reason: label);
      expect(entry.duration, duration, reason: label);
      expect(entry.sourceId, isNull, reason: label);
    }
  });

  test('apply_status vers le heros : le Gel par sa regle, rompu en attente a 5',
      () {
    pose();
    EnemyEffectResolver.resolve(cast(), [posed('freeze', 2)]);
    expect(ChargeRules.points(heroStats(), 'freeze'), 2);
    expect(heroStats().charges['freeze']!.state, ChargeState.none);

    EnemyEffectResolver.resolve(cast(), [posed('freeze', 3)]);
    expect(heroStats().charges['freeze']!.state, ChargeState.brokenPending);
    expect(ChargeRules.weakenPercent(heroStats()), 0);
  });

  test('apply_status vers le heros : le Feu et la Foudre par leur regle', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [posed('burn', 1), posed('shock', 1)]);
    expect(ChargeRules.points(heroStats(), 'burn'), 1);
    expect(ChargeRules.points(heroStats(), 'shock'), 1);
  });

  test('un Gel deja en attente ne recoit rien', () {
    pose();
    EnemyEffectResolver.resolve(cast(), [posed('freeze', 5)]);
    expect(heroStats().charges['freeze']!.state, ChargeState.brokenPending);
    final before = heroStats();

    EnemyEffectResolver.resolve(cast(), [posed('freeze', 2)]);
    expect(identical(heroStats().charges, before.charges), isTrue);
    expect(identical(heroStats().statuses, before.statuses), isTrue);
  });

  test('la frappe note les PV perdus : l Armure ne compte pas, Ferveur ne '
      's intercale pas', () {
    int lostWithArmor(int armure) {
      pose();
      run.updateHeroStats((s) => s.copyWith(armure: armure));
      final strike = EnemyStrike();
      const StrikeHeroStrategy().resolve(cast(), hit(10), strike);
      return strike.hpLost;
    }

    expect(lostWithArmor(0), 10);
    run.startNewRun(HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3));
    expect(lostWithArmor(4), 6);
    run.startNewRun(HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3));
    expect(lostWithArmor(20), 0);

    run.startNewRun(
      HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3),
      const PassiveData(
        id: 'fervor',
        trigger: RelicTrigger.onDamageTaken,
        effectType: 'fervor',
        value: 1,
        duration: 2,
      ),
    );
    expect(lostWithArmor(4), 6);
    expect(heroStats().statuses.any((s) => s.id == 'might'), isTrue);
  });

  EntityStats woundedCaster(int pv) =>
      EntityStats(maxPv: 16, currentPv: pv, armure: 0, might: 0);

  test('lifesteal : la demie vers le haut sur les PV perdus', () {
    pose(stats: woundedCaster(10));
    EnemyEffectResolver.resolve(cast(), [hit(3), drain(50)]);
    expect(caster().currentPv, 12);

    pose(stats: woundedCaster(10));
    EnemyEffectResolver.resolve(cast(), [hit(4), drain(50)]);
    expect(caster().currentPv, 12);
  });

  test('lifesteal : l Armure ne compte pas, rien sans PV perdus', () {
    pose(stats: woundedCaster(10));
    run.updateHeroStats((s) => s.copyWith(armure: 10));
    EnemyEffectResolver.resolve(cast(), [hit(4), drain(50)]);
    expect(caster().currentPv, 10);
  });

  test('lifesteal : borne aux PV max', () {
    pose(stats: woundedCaster(15));
    EnemyEffectResolver.resolve(cast(), [hit(8), drain(50)]);
    expect(caster().currentPv, 16);
  });

  test('steal_gold : 5 or par coup, cumule au butin', () {
    pose();
    inventory.hydrate(const InventoryState(gold: 50));
    EnemyEffectResolver.resolve(cast(), [hit(1), steal(5)]);
    EnemyEffectResolver.resolve(cast(), [hit(1), steal(5)]);
    expect(container.read(inventoryProvider).gold, 40);
    expect(combat.currentState.enemies.single.loot, 10);
  });

  test('steal_gold : plafonne a l or du heros, rien a 0', () {
    pose();
    inventory.hydrate(const InventoryState(gold: 3));
    EnemyEffectResolver.resolve(cast(), [hit(1), steal(5)]);
    expect(combat.currentState.enemies.single.loot, 3);
    expect(container.read(inventoryProvider).gold, 0);

    EnemyEffectResolver.resolve(cast(), [hit(1), steal(5)]);
    expect(combat.currentState.enemies.single.loot, 3);
    expect(container.read(inventoryProvider).gold, 0);
  });

  test('le larcin et le Poison se posent meme quand l Armure prend tout le '
      'coup', () {
    pose();
    inventory.hydrate(const InventoryState(gold: 50));
    run.updateHeroStats((s) => s.copyWith(armure: 20));
    EnemyEffectResolver.resolve(cast(), [hit(5), steal(5)]);
    expect(combat.currentState.enemies.single.loot, 5);

    EnemyEffectResolver.resolve(
        cast(), [hit(2), posed('poison', 1, duration: 3)]);
    expect(heroStats().statuses.single.id, 'poison');
    expect(heroPv(), 100);
  });

  EnemyEffect breakArmor(int value) => EnemyEffect(
      CardEffect(type: 'break_armor', value: value), EnemyEffectTarget.hero);

  test('Brise-armure : retire min(N, armure), sans toucher PV ni Ferveur', () {
    pose();
    run.startNewRun(
      HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3),
      const PassiveData(
        id: 'fervor',
        trigger: RelicTrigger.onDamageTaken,
        effectType: 'fervor',
        value: 1,
        duration: 2,
      ),
    );
    run.updateHeroStats((s) => s.copyWith(armure: 12));
    final before = heroStats();
    EnemyEffectResolver.resolve(cast(), [breakArmor(8)]);
    expect(heroStats().armure, 4);
    expect(heroStats().currentPv, before.currentPv);
    expect(heroStats().might, before.might);
    expect(heroStats().statuses, before.statuses);

    run.updateHeroStats((s) => s.copyWith(armure: 5));
    EnemyEffectResolver.resolve(cast(), [breakArmor(8)]);
    expect(heroStats().armure, 0);
    expect(heroPv(), 100);
  });

  test('Brise-armure sans armure : rien ne change', () {
    pose();
    final before = heroStats();
    EnemyEffectResolver.resolve(cast(), [breakArmor(8)]);
    expect(identical(heroStats(), before), isTrue);
    expect(heroStats().armure, 0);
    expect(heroPv(), 100);
    expect(heroStats().statuses, before.statuses);
  });

  EnemyEffect twice(int value) => EnemyEffect(
      CardEffect(type: 'damage', value: value, hits: 2),
      EnemyEffectTarget.hero);

  EntityStats mightyCaster({int critChance = 0}) => EntityStats(
      maxPv: 50, currentPv: 50, armure: 0, might: 6, critChance: critChance);

  test('deux coups : deux jets, deux noteHit, deux ChargeHit sous la Foudre',
      () {
    pose(stats: mightyCaster());
    run.updateHeroStats(
        (s) => ChargeRules.pose(s, charges['shock']!, 2, ChargeBearer.hero));
    EnemyEffectResolver.resolve(cast(), [twice(3)]);
    expect(heroStats().chargeHits, hasLength(2));
  });

  test('critique a 0 % puis a 100 % : lastActionWasCrit suit le dernier coup',
      () {
    pose(stats: mightyCaster());
    EnemyEffectResolver.resolve(cast(), [twice(3)]);
    expect(heroStats().lastActionWasCrit, isFalse);
    expect(heroPv(), 100 - 6);

    run.startNewRun(HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3));
    pose(stats: mightyCaster(critChance: 100));
    EnemyEffectResolver.resolve(cast(), [twice(3)]);
    expect(heroStats().lastActionWasCrit, isTrue);
    expect(100 - heroPv(), greaterThan(6));
  });

  test('Ferveur par coup encaisse par l armure', () {
    run.startNewRun(
      HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3),
      const PassiveData(
        id: 'fervor',
        trigger: RelicTrigger.onDamageTaken,
        effectType: 'fervor',
        value: 1,
        duration: 2,
      ),
    );
    pose(stats: mightyCaster());
    run.updateHeroStats((s) => s.copyWith(armure: 10));
    EnemyEffectResolver.resolve(cast(), [twice(3)]);
    expect(heroPv(), 100);
    expect(heroStats().statuses.singleWhere((s) => s.id == 'might').value, 2);
  });

  test('hpLost additionne les PV perdus des deux coups', () {
    pose(stats: mightyCaster());
    final strike = EnemyStrike();
    const StrikeHeroStrategy().resolve(cast(), twice(3), strike);
    expect(strike.hpLost, 6);
  });

  test('le heros mort au premier coup n en recoit pas un second', () {
    pose(stats: mightyCaster());
    run.updateHeroStats((s) => ChargeRules.pose(
        s.copyWith(currentPv: 3), charges['shock']!, 2, ChargeBearer.hero));
    final strike = EnemyStrike();
    const StrikeHeroStrategy().resolve(cast(), twice(3), strike);
    expect(heroPv(), 0);
    expect(strike.hpLost, 3);
    expect(heroStats().chargeHits, hasLength(1));
  });

  EnemyEffect pierced(int value, int percent, {int hits = 1}) => EnemyEffect(
      CardEffect(type: 'damage', value: value, hits: hits),
      EnemyEffectTarget.hero,
      pierce: percent);

  void startWithFervor() => run.startNewRun(
        HeroData(id: 'h', classCard: '', maxHp: 100, maxMana: 3),
        const PassiveData(
          id: 'fervor',
          trigger: RelicTrigger.onDamageTaken,
          effectType: 'fervor',
          value: 1,
          duration: 2,
        ),
      );
  bool fervorFed() => heroStats().statuses.any((s) => s.id == 'might');

  test('coup percant a 100 : 11 contre 12 d armure, 11 PV perdus, l armure '
      'gardee, Ferveur sans rien', () {
    startWithFervor();
    pose();
    run.updateHeroStats((s) => s.copyWith(armure: 12));
    final strike = EnemyStrike();
    const StrikeHeroStrategy().resolve(cast(), pierced(11, 100), strike);
    expect(heroPv(), 89);
    expect(strike.hpLost, 11);
    expect(heroStats().armure, 12);
    expect(fervorFed(), isFalse);
  });

  test('a 50 : la moitie ignoree, comme la rune, Ferveur nourrie de la seule '
      'part d armure qui protege', () {
    startWithFervor();
    pose();
    run.updateHeroStats((s) => s.copyWith(armure: 12));
    final rune = heroStats().takeDamage(11, armorPiercePercent: 50);
    EnemyEffectResolver.resolve(cast(), [pierced(11, 50)]);
    expect((heroPv(), heroStats().armure), (rune.currentPv, rune.armure));
    expect((heroPv(), heroStats().armure), (95, 6));
    expect(fervorFed(), isTrue);

    // Une Armure de 1 : la moitié, arrondie, l'ignore toute ; rien ne
    // protège, Ferveur ne reçoit rien — quand un coup ordinaire la nourrit.
    startWithFervor();
    pose();
    run.updateHeroStats((s) => s.copyWith(armure: 1));
    EnemyEffectResolver.resolve(cast(), [pierced(11, 50)]);
    expect((heroPv(), heroStats().armure), (89, 1));
    expect(fervorFed(), isFalse);
    EnemyEffectResolver.resolve(cast(), [hit(11)]);
    expect(fervorFed(), isTrue);
  });

  test('chaque coup d un coup multiple perce ; un complement suit', () {
    pose(stats: woundedCaster(10));
    run.updateHeroStats((s) => s.copyWith(armure: 10));
    EnemyEffectResolver.resolve(cast(), [pierced(3, 100, hits: 2)]);
    expect((heroPv(), heroStats().armure), (94, 10));

    EnemyEffectResolver.resolve(cast(), [pierced(4, 100), drain(50)]);
    expect((heroPv(), heroStats().armure), (90, 10));
    expect(caster().currentPv, 12);

    EnemyEffectResolver.resolve(
        cast(), [pierced(2, 100), posed('poison', 1, duration: 3)]);
    expect(heroPv(), 88);
    expect(heroStats().statuses.single.id, 'poison');
  });

  // Un soutien et ses alliés (vague 8, A11, A12) : la cible est posée à la
  // main sur le lanceur, comme l'annonce l'écrira (tâche 2).
  const shaman = EnemyData(id: 'chaman', maxHp: 40, baseDamage: 4, spritePath: '');
  EnemyEffect heal(int value) => EnemyEffect(
        CardEffect(type: 'heal', value: value),
        EnemyEffectTarget.ally,
        select: const TargetSelector(TargetRule.mostWounded, minLost: 25),
      );
  EnemyEffect boost(int value) => EnemyEffect(
        CardEffect(
            type: 'apply_status', value: value, statusId: 'might', duration: 99),
        EnemyEffectTarget.ally,
        select: const TargetSelector(TargetRule.strongest),
      );
  EnemyInstance support({String? target, double coefficient = 1}) =>
      EnemyInstance(
        id: 's',
        data: shaman,
        stats: EntityStats(maxPv: 40, currentPv: 40, armure: 0, might: 4),
        intentTargetId: target,
        coefficient: coefficient,
      );
  EnemyInstance ally(String id, {int pv = 30, EnemyData data = orc}) =>
      EnemyInstance(
        id: id,
        data: data,
        stats: EntityStats(maxPv: 50, currentPv: pv, armure: 0, might: 0),
      );
  void board(List<EnemyInstance> enemies) =>
      combat.updateState(CombatState(enemies: enemies));
  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((enemy) => enemy.id == id);

  test('le soin borne aux PV max ; rien sans cible ni sur un ennemi a 0 PV ; '
      'la phase ne recule pas', () {
    board([support(target: 'o1'), ally('o1'), ally('o2', pv: 10)]);
    EnemyEffectResolver.resolve(cast('s'), [heal(12)]);
    expect(byId('o1').stats.currentPv, 42);
    expect(byId('o2').stats.currentPv, 10, reason: 'seule la cible lue');
    expect(byId('s').stats.currentPv, 40);
    EnemyEffectResolver.resolve(cast('s'), [heal(12)]);
    expect(byId('o1').stats.currentPv, 50, reason: 'borne aux PV max');

    // Sans cible, une cible partie ou à 0 PV : l'action se perd, rien ne
    // lève (A13).
    for (final (label, enemies) in <(String, List<EnemyInstance>)>[
      ('sans cible', [support(), ally('o1')]),
      ('une cible partie', [support(target: 'fantome'), ally('o1')]),
      ('une cible a 0 PV', [support(target: 'o1'), ally('o1', pv: 0)]),
    ]) {
      board(enemies);
      final before = combat.currentState;
      expect(() => EnemyEffectResolver.resolve(cast('s'), [heal(12)]),
          returnsNormally,
          reason: label);
      expect(identical(combat.currentState, before), isTrue, reason: label);
    }

    // Un allié passé en phase 1 sous 50 % y reste, soigné au-dessus.
    final ogre = EnemyData(
      id: 'ogre',
      maxHp: 50,
      baseDamage: 6,
      spritePath: '',
      intents: [attackIntent(6)],
      phases: [phaseTest(below: 50, intents: [attackIntent(13)])],
    );
    board([support(target: 'g'), ally('g', pv: 20, data: ogre)]);
    expect(byId('g').phaseIndex, 1);
    EnemyEffectResolver.resolve(cast('s'), [heal(40)]);
    expect(byId('g').stats.currentPv, 50);
    expect(byId('g').phaseIndex, 1);
  });

  EnemyEffect healSelf(int value) => EnemyEffect(
        CardEffect(type: 'heal', value: value),
        EnemyEffectTarget.self,
      );

  test('le soin de soi : borne aux PV max, perdu a pleine vie, aucune phase ne '
      'recule', () {
    EnemyInstance healer({required int pv, String? target}) => EnemyInstance(
          id: 's',
          data: shaman,
          stats: EntityStats(maxPv: 40, currentPv: pv, armure: 3, might: 4),
          intentTargetId: target,
        );

    // Le lanceur seul, ses PV plus la valeur ; l'Armure reste.
    board([healer(pv: 10), ally('o1', pv: 20)]);
    EnemyEffectResolver.resolve(cast('s'), [healSelf(12)]);
    expect(byId('s').stats.currentPv, 22);
    expect(byId('s').stats.armure, 3);
    expect(byId('o1').stats.currentPv, 20, reason: 'aucun allie soigne');

    // Borne aux PV max.
    EnemyEffectResolver.resolve(cast('s'), [healSelf(100)]);
    expect(byId('s').stats.currentPv, 40);

    // A pleine vie, le soin est perdu : l'état ne bouge pas.
    board([healer(pv: 40)]);
    EnemyEffectResolver.resolve(cast('s'), [healSelf(12)]);
    expect(byId('s').stats.currentPv, 40);

    // Il ne lit pas la cible d'un allié : il se soigne même avec une cible
    // posée sur l'instance.
    board([healer(pv: 10, target: 'o1'), ally('o1', pv: 20)]);
    EnemyEffectResolver.resolve(cast('s'), [healSelf(5)]);
    expect(byId('s').stats.currentPv, 15);
    expect(byId('o1').stats.currentPv, 20);

    // Un lanceur passé en phase 1 sous 50 % y reste, soigné au-dessus.
    final lich = EnemyData(
      id: 'lich',
      maxHp: 50,
      baseDamage: 6,
      spritePath: '',
      intents: [attackIntent(6)],
      phases: [phaseTest(below: 50, intents: [attackIntent(13)])],
    );
    board([
      EnemyInstance(
        id: 's',
        data: lich,
        stats: EntityStats(maxPv: 50, currentPv: 20, armure: 0, might: 0),
      ),
    ]);
    expect(byId('s').phaseIndex, 1);
    EnemyEffectResolver.resolve(cast('s'), [healSelf(40)]);
    expect(byId('s').stats.currentPv, 50);
    expect(byId('s').phaseIndex, 1);
  });

  test('le renfort : une Puissance au nom du lanceur, a sa valeur effective, '
      'cumulable', () {
    // Le lanceur à m = 2,5, la famille `attack` posée sur la ligne vers un
    // allié ; l'allié à m = 1 : la valeur est celle du lanceur (A12).
    const families = EffectFamilyTable([
      EffectFamilyLine(
        'apply_status',
        'might',
        {'value': EffectFamily.attack},
        target: EnemyEffectTarget.ally,
      ),
    ]);
    final caster = CombatController.scaledEnemy(
      shaman,
      families: families,
      coefficient: 2.5,
    );
    final effective = caster.effectiveEffect(boost(2));
    expect(effective.effect.value, 5);
    board([
      caster.copyWith(id: 's', intentTargetId: 'o1'),
      ally('o1').copyWith(
        stats: ally('o1').stats.addStatus(const StatusEffect(
              id: 'might',
              name: 'Puissance',
              type: StatusType.buff,
              value: 2,
              duration: 99,
              sourceId: 'enemy:orc',
            )),
      ),
    ]);

    EnemyEffectResolver.resolve(cast('s'), [effective]);
    EnemyEffectResolver.resolve(cast('s'), [effective]);

    final statuses = byId('o1').stats.statuses;
    final given = statuses.singleWhere((s) => s.sourceId == 'enemy:chaman');
    expect(given.id, 'might');
    expect(given.value, 10, reason: 'deux renforts cumules');
    expect(given.duration, 99);
    expect(
      statuses.singleWhere((s) => s.sourceId == 'enemy:orc').value,
      2,
      reason: 'une entree a part de la sienne',
    );
    expect(byId('s').stats.statuses, isEmpty);

    // Sa cible effacée, ou avec son intention : rien.
    expect(byId('s').copyWith(clearIntent: true).intentTargetId, isNull);
    board([byId('s').copyWith(clearIntentTarget: true), ally('o1')]);
    final before = combat.currentState;
    EnemyEffectResolver.resolve(cast('s'), [effective]);
    expect(identical(combat.currentState, before), isTrue);
  });

  test('la marque se fige a la pose : le m d attaque, la Puissance recue et la '
      'Faiblesse du lanceur, ni critique, ni Vulnerable, ni Foudre du heros', () {
    // Un lanceur d'élite à m = 10 et au ratio d'attaque 0,8 : 18 devient 144.
    // Sa Puissance de frappe, 240, n'est pas un plancher (spec, C4).
    const families = EffectFamilyTable([
      EffectFamilyLine('apply_status', 'mark', {
        'value': EffectFamily.attack,
        'duration': EffectFamily.asWritten,
      }),
    ]);
    final rider = CombatController.scaledEnemy(
      const EnemyData(
        id: 'cavalier',
        maxHp: 60,
        baseDamage: 30,
        spritePath: '',
        critChance: 100,
      ),
      families: families,
      coefficient: 10,
      attackRatio: 0.8,
    );
    final mark = posed('mark', 18, duration: 2);
    expect(rider.effectiveEffect(mark).effect.value, 144);

    const given = StatusEffect(
      id: 'might',
      name: 'Puissance',
      type: StatusType.buff,
      value: 6,
      duration: 99,
      sourceId: 'enemy:chaman',
    );
    final weakened = rider.copyWith(
      id: 's',
      stats: rider.stats.addStatus(given).addStatus(debuff('weakness', 1)),
    );
    // Le nombre annoncé : la Puissance y est, la Faiblesse non (A36).
    final announced = weakened.effectiveEffect(mark);
    expect(announced.effect.value, 150);
    expect(announced.effect.duration, 2);

    board([weakened]);
    run.updateHeroStats((s) => ChargeRules.pose(
          s.addStatus(debuff('vulnerable', 4)),
          charges['shock']!,
          3,
          ChargeBearer.hero,
        ));
    EnemyEffectResolver.resolve(cast('s'), [announced]);

    // Le nombre posé : 150 moins 25 %, arrondi comme un coup.
    final hero = run.currentState.heroStats;
    StatusEffect posedMark() => run.currentState.heroStats.statuses
        .singleWhere((s) => s.id == 'mark');
    expect((posedMark().value, posedMark().duration), (113, 2));
    expect(posedMark().type, StatusType.debuff);
    expect(posedMark().sourceId, isNull);
    expect(hero.currentPv, 100, reason: 'posee, elle ne frappe pas');
    expect(hero.chargeHits, isEmpty);
    expect(hero.lastActionWasCrit, isFalse);

    // Figé : ce que le lanceur gagne ensuite n'y change rien.
    board([byId('s').copyWith(stats: byId('s').stats.addStatus(given))]);
    expect(posedMark().value, 113);
  });

  test('chaque ligne de castable a sa strategie, et chaque strategie sa ligne',
      () {
    expect(
      {for (final c in EnemyEffect.castable) c.type},
      enemyEffectStrategies.keys.toSet(),
    );
  });
}
