import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';

import 'unit/enemy_phase_helper.dart';
import 'unit/intent_fixtures.dart';
import 'unit/shipped_data.dart';
import 'unit/summon_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final EncounterRulesData rules = shippedEncounterRules();

  ProviderContainer container() =>
      ProviderContainer(overrides: [shippedEncounterRulesOverride()]);

  group('EncounterSystem & Wave Reserve Tests', () {
    final slimeData = EnemyData(
      id: 'slime',
      nameEn: 'Slime',
      maxHp: 18,
      baseDamage: 4,
      spritePath: 'slime.png',
      tier: 1,
      critChance: 5,
      intents: [attackIntent(4)],
    );

    final paladinHero = HeroData(
      id: 'paladin',
      nameEn: 'Paladin',
      classCard: 'paladin.png',
      maxHp: 100,
      maxMana: 3,
      luck: 0,
      mastery: 0,
    );

    test('isBoss calculation logic in CombatController', () {
      final combatController = container().read(combatProvider.notifier);

      // Case 1: Node type is combat, level is 10 (multiple of 10)
      // Since node type is explicitly MapNodeType.combat, isBoss should be false.
      combatController.initializeCombat(10, MapNodeType.combat, [slimeData]);
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isFalse);

      // Case 2: Node type is null, level is 10 (multiple of 10)
      // Since node type is null and level is 10, isBoss should be true.
      combatController.initializeCombat(10, null, [slimeData]);
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isTrue);

      // Case 3: Node type is boss, level is 9 (not multiple of 10)
      // Since node type is MapNodeType.boss, isBoss should be true.
      combatController.initializeCombat(9, MapNodeType.boss, [slimeData]);
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isTrue);
    });

    test('Wave replenishment pulls from reserve when active enemies are defeated', () {
      final goblinData = EnemyData(
        id: 'goblin',
        nameEn: 'Goblin',
        maxHp: 28,
        baseDamage: 5,
        spritePath: 'goblin.png',
        tier: 1,
        critChance: 10,
        intents: [attackIntent(5)],
      );
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);
      final runController = container.read(runProvider.notifier);
      runController.startNewRun(paladinHero);

      // Le plateau est plein : cinq slimes d'une place, deux en réserve.
      final actives = [
        for (var i = 1; i <= 5; i++)
          EnemyInstance(
            id: 'active_$i',
            data: slimeData,
            stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
          ),
      ];
      final reserve1 = EnemyInstance(
        id: 'reserve_1',
        data: goblinData,
        stats: EntityStats(maxPv: 28, currentPv: 28, armure: 0, might: 5),
      );
      final reserve2 = EnemyInstance(
        id: 'reserve_2',
        data: goblinData,
        stats: EntityStats(maxPv: 28, currentPv: 28, armure: 0, might: 5),
      );

      combatController.state = CombatState(
        enemies: actives,
        pendingEnemies: [reserve1, reserve2],
        defeatedEnemies: const [],
        turnPhase: TurnPhase.player,
        isCombatEnded: false,
        isVictory: false,
      );

      // 1. Defeat active_1 (set its PV to 0)
      combatController.updateEnemyStats(
        'active_1',
        EntityStats(maxPv: 18, currentPv: 0, armure: 0, might: 4),
      );

      // Trigger cleanDeadEnemies by starting enemy turn
      runEnemyPhaseStart(combatController);

      // Since active_1 was defeated, it should be in defeatedEnemies,
      // and reserve_1 (first in pending list) should be pulled into enemies!
      expect(combatController.currentState.enemies.any((e) => e.id == 'active_2'), isTrue);
      expect(combatController.currentState.enemies.any((e) => e.id == 'reserve_1'), isTrue);
      expect(combatController.currentState.enemies.any((e) => e.id == 'active_1'), isFalse);
      expect(combatController.currentState.enemies.length, 5);

      expect(combatController.currentState.pendingEnemies.length, 1);
      expect(combatController.currentState.pendingEnemies.first.id, 'reserve_2');

      expect(combatController.currentState.defeatedEnemies.length, 1);
      expect(combatController.currentState.defeatedEnemies.first.id, 'active_1');

      // The pulled enemy should have its initial intent rolled
      final pulledEnemy = combatController.currentState.enemies.firstWhere((e) => e.id == 'reserve_1');
      expect(pulledEnemy.currentIntent, isNotNull);

      // 2. Defeat both remaining enemies
      combatController.updateEnemyStats(
        'active_2',
        EntityStats(maxPv: 18, currentPv: 0, armure: 0, might: 4),
      );
      combatController.updateEnemyStats(
        'reserve_1',
        EntityStats(maxPv: 28, currentPv: 0, armure: 0, might: 5),
      );

      runEnemyPhaseStart(combatController);

      // Both active_2 and reserve_1 died. Since reserve_2 is in pending,
      // reserve_2 should be pulled, and the combat should NOT be ended yet.
      expect(combatController.currentState.enemies.length, 4);
      expect(combatController.currentState.enemies.any((e) => e.id == 'reserve_2'), isTrue);
      expect(combatController.currentState.pendingEnemies.isEmpty, isTrue);
      expect(combatController.currentState.isCombatEnded, isFalse);

      // 3. Defeat the four remaining enemies
      for (final enemy in combatController.currentState.enemies) {
        combatController.updateEnemyStats(
          enemy.id,
          EntityStats(maxPv: enemy.stats.maxPv, currentPv: 0, armure: 0, might: 0),
        );
      }
      runEnemyPhaseStart(combatController);

      // All enemies dead and no pending. Victory!
      expect(combatController.currentState.enemies.isEmpty, isTrue);
      expect(combatController.currentState.isCombatEnded, isTrue);
      expect(combatController.currentState.isVictory, isTrue);
    });
  });

  // Le moteur des rencontres (vague 7, lot 2, C1 a C19) : le m d un noeud,
  // les places, un tier et un ennemi par place, puis la recompense.
  final ratData = EnemyData(
    id: 'rat',
    maxHp: 8,
    baseDamage: 3,
    spritePath: '',
    critChance: 5,
    place: 0.5,
    intents: [attackIntent(3)],
  );
  final slimeData = EnemyData(
    id: 'slime',
    maxHp: 18,
    baseDamage: 4,
    spritePath: '',
    critChance: 5,
    intents: [attackIntent(4)],
  );
  final goblinData = EnemyData(
    id: 'goblin',
    maxHp: 28,
    baseDamage: 5,
    spritePath: '',
    critChance: 10,
    intents: [attackIntent(5)],
  );
  final squeletteData = EnemyData(
    id: 'squelette',
    maxHp: 22,
    baseDamage: 8,
    spritePath: '',
    tier: 2,
    critChance: 10,
    intents: [attackIntent(8)],
  );

  double placesOf(Encounter encounter) => encounter.enemies.fold<double>(
        0,
        (sum, e) => sum + EncounterSystem.footprint(e.data).places,
      );

  Encounter compose(
    List<EnemyData> pool, {
    int act = 1,
    MapNodeType type = MapNodeType.combat,
    Random? random,
  }) =>
      EncounterSystem.compose(
        rules: rules,
        pool: pool,
        act: act,
        isBoss: type == MapNodeType.boss,
        isElite: type == MapNodeType.elite,
        random: random,
      );

  group('Le m et le nombre (C1 a C5)', () {
    test('le m d un noeud : 1,6 au combat, 2,4 a l elite, 3,2 au boss de l '
        'acte 4 ; au champion, 2,4 fois son poids', () {
      expect(EncounterSystem.nodeCoefficient(rules, 4), closeTo(1.6, 1e-9));
      expect(EncounterSystem.nodeCoefficient(rules, 4, isElite: true),
          closeTo(2.4, 1e-9));
      expect(EncounterSystem.nodeCoefficient(rules, 4, isBoss: true),
          closeTo(3.2, 1e-9));
      final crowned = EncounterSystem.scale(
        rules,
        [slimeData, slimeData],
        act: 4,
        isElite: true,
        champion: 1,
      );
      expect(crowned[0].coefficient, closeTo(2.4, 1e-9));
      expect(crowned[1].coefficient,
          closeTo(2.4 * rules.championWeight, 1e-9));

      // La composition pose le m de son noeud, et le m de l acte sur la
      // rencontre (C18).
      final random = Random(41);
      for (final (type, m) in [
        (MapNodeType.combat, 1.6),
        (MapNodeType.elite, 2.4),
        (MapNodeType.boss, 3.2),
      ]) {
        for (var i = 0; i < 30; i++) {
          final encounter =
              compose([slimeData], act: 4, type: type, random: random);
          expect(encounter.coefficient, closeTo(1.6, 1e-9));
          expect(encounter.enemies, isNotEmpty);
          for (final e in encounter.enemies) {
            expect(
              e.coefficient,
              closeTo(e.isChampion ? m * rules.championWeight : m, 1e-9),
              reason: '$type',
            );
          }
        }
      }
    });

    test('les places tirees restent entre 1 + ⌊(a−1)/3⌋ et 1 + ⌊(a−1)/2⌋, '
        'acte par acte de 1 a 25', () {
      const expected = [
        [1, 1], [1, 1], [1, 2], [2, 2], [2, 3], [2, 3], [3, 4], [3, 4], //
        [3, 5], [4, 5], [4, 6], [4, 6], [5, 7], [5, 7], [5, 8], [6, 8],
        [6, 9], [6, 9], [7, 10], [7, 10], [7, 11], [8, 11], [8, 12], [8, 12],
        [9, 13],
      ];
      final random = Random(7);
      for (var act = 1; act <= expected.length; act++) {
        final range = EncounterSystem.placeRange(rules, act);
        expect([range.min, range.max], expected[act - 1], reason: 'acte $act');
        expect(range.min, 1 + (act - 1) ~/ 3, reason: 'acte $act');
        expect(range.max, 1 + (act - 1) ~/ 2, reason: 'acte $act');

        final seen = <int>{};
        for (var i = 0; i < 200; i++) {
          final encounter = compose(
            [ratData, slimeData, goblinData],
            act: act,
            random: random,
          );
          expect(encounter.places, inInclusiveRange(range.min, range.max));
          expect(placesOf(encounter), encounter.places, reason: 'acte $act');
          seen.add(encounter.places);
        }
        expect(seen, {for (var n = range.min; n <= range.max; n++) n},
            reason: 'acte $act');
      }
    });

    test('l elite tire ses places comme le combat de son acte', () {
      final random = Random(3);
      for (final (act, places) in [
        (3, {1, 2}),
        (5, {2, 3}),
        (10, {4, 5}),
      ]) {
        final seen = <int>{};
        for (var i = 0; i < 200; i++) {
          final encounter = compose(
            [slimeData, goblinData],
            act: act,
            type: MapNodeType.elite,
            random: random,
          );
          seen.add(encounter.places);
        }
        expect(seen, places, reason: 'acte $act');
      }
    });
  });

  group('Les tiers (C6 a C10)', () {
    /// Les parts de tirage des tiers 1 a 5 d un noeud, en pour cent.
    String draws(int act, {bool isBoss = false, bool isElite = false}) {
      final weights = [
        for (var tier = 1; tier <= 5; tier++)
          EncounterSystem.tierWeight(
            rules,
            tier,
            act,
            isBoss: isBoss,
            isElite: isElite,
          ),
      ];
      final total = weights.fold<double>(0, (sum, w) => sum + w);
      return [for (final w in weights) (100 * w / total).round()].join('/');
    }

    /// La part du tier 2 parmi [n] ennemis tires a un noeud de l acte [act],
    /// sur un Slime du tier 1 et un Squelette du tier 2.
    double tierTwoShare(int act, MapNodeType type, int seed, {int n = 600}) {
      final random = Random(seed);
      var tierTwo = 0;
      var drawn = 0;
      while (drawn < n) {
        for (final e in compose(
          [slimeData, squeletteData],
          act: act,
          type: type,
          random: random,
        ).enemies) {
          drawn++;
          if (e.data.tier == 2) tierTwo++;
        }
      }
      return tierTwo / drawn;
    }

    test('un tier pese 0 a l ouverture − 1, la moitie a l ouverture, plein a '
        'l ouverture + 1', () {
      double weight(int tier, int act) =>
          EncounterSystem.tierWeight(rules, tier, act);

      expect(weight(2, 5), 0);
      expect(weight(2, 6), closeTo(0.5, 1e-9));
      expect(weight(2, 7), closeTo(1, 1e-9));
      expect(weight(3, 10), 0);
      expect(weight(3, 11), closeTo(0.5, 1e-9));
      expect(weight(3, 12), closeTo(1, 1e-9));
      // Le tier 1 n'a pas de fondu.
      expect(weight(1, 1), 1);
    });

    test('la projection a l acte 21 : 9/16/26/33/16 sur cinq tiers', () {
      final weights = [
        for (var tier = 1; tier <= 5; tier++)
          EncounterSystem.tierWeight(rules, tier, 21),
      ];
      expect(weights[0], closeTo(0.282, 0.001));
      expect(weights[1], closeTo(0.478, 0.001));
      expect(weights[2], closeTo(0.810, 0.001));
      expect(weights[3], closeTo(1, 1e-9));
      expect(weights[4], closeTo(0.5, 1e-9));
      expect(draws(21), '9/16/26/33/16');
    });

    test('l elite et le boss lisent les tiers trois actes en avance : tier 2 '
        'a mi-poids a l acte 3', () {
      expect(EncounterSystem.tierAct(rules, 3), 3);
      expect(EncounterSystem.tierAct(rules, 3, isElite: true), 6);
      expect(EncounterSystem.tierAct(rules, 3, isBoss: true), 6);
      expect(draws(3), '100/0/0/0/0');
      expect(draws(3, isElite: true), '67/33/0/0/0');
      expect(draws(3, isBoss: true), '67/33/0/0/0');

      // La composition tire a l acte de tier de son noeud.
      expect(tierTwoShare(3, MapNodeType.combat, 1), 0);
      expect(tierTwoShare(3, MapNodeType.elite, 2), closeTo(1 / 3, 0.05));
      expect(tierTwoShare(3, MapNodeType.boss, 3, n: 400),
          closeTo(1 / 3, 0.06));
    });

    test('l elite de l acte 18 tire comme le combat de l acte 21 : '
        '9/16/26/33/16', () {
      for (var tier = 1; tier <= 5; tier++) {
        final combat = EncounterSystem.tierWeight(rules, tier, 21);
        expect(
          EncounterSystem.tierWeight(rules, tier, 18, isElite: true),
          closeTo(combat, 1e-9),
          reason: 'tier $tier, l age et le fondu',
        );
        expect(
          EncounterSystem.tierWeight(rules, tier, 18, isBoss: true),
          closeTo(combat, 1e-9),
          reason: 'tier $tier',
        );
      }
      expect(draws(18, isElite: true), '9/16/26/33/16');
      expect(draws(18, isBoss: true), '9/16/26/33/16');
      expect(draws(18), isNot('9/16/26/33/16'));
    });

    test('k : 0 au combat de l acte 5, 1 a l acte 6 ; 1 a l elite et au boss '
        'de l acte 3', () {
      int k(int tier, int act, {bool isBoss = false, bool isElite = false}) =>
          EncounterSystem.openTierSteps(
            rules,
            tier,
            act,
            isBoss: isBoss,
            isElite: isElite,
          );

      expect(k(1, 5), 0, reason: 'combat, acte 5');
      expect(k(1, 6), 1, reason: 'combat, acte 6');
      expect(k(1, 3), 0, reason: 'combat, acte 3');
      expect(k(1, 3, isElite: true), 1, reason: 'elite, acte 3');
      expect(k(1, 3, isBoss: true), 1, reason: 'boss, acte 3');
      expect(k(1, 2, isElite: true), 0, reason: 'elite, acte 2');
      expect(k(2, 6), 0);
      expect(k(1, 21), 4);
      expect(k(3, 21), 2);
      expect(k(3, 6), 0, reason: 'au moins 0');

      // La composition pose le k de son noeud.
      final random = Random(43);
      for (final (act, type, steps) in [
        (3, MapNodeType.combat, 0),
        (3, MapNodeType.elite, 1),
        (3, MapNodeType.boss, 1),
        (5, MapNodeType.combat, 0),
        (6, MapNodeType.combat, 1),
      ]) {
        final encounter =
            compose([slimeData], act: act, type: type, random: random);
        expect(encounter.enemies, isNotEmpty);
        for (final e in encounter.enemies) {
          expect(e.openTierSteps, steps, reason: '$type acte $act');
        }
      }
    });

    test('un tier sans ennemi qui tienne ne se tire pas', () {
      // Le seul ennemi du tier 2 prend sept places, deux de plus que le
      // maximum de l acte 10 : il ne tient jamais, et son tier ne fait perdre
      // aucune place.
      final giant = EnemyData(
        id: 'geant',
        maxHp: 40,
        baseDamage: 6,
        spritePath: '',
        tier: 2,
        intents: [summonIntent(), attackIntent(6)],
      ).withSummon(SummonLink(slimeData, 6));
      expect(EncounterSystem.footprint(giant).places, 7);

      final random = Random(11);
      for (var i = 0; i < 100; i++) {
        final encounter = compose([slimeData, giant], act: 10, random: random);
        expect(encounter.enemies.map((e) => e.data.id).toSet(), {'slime'});
        expect(placesOf(encounter), encounter.places);
      }
      // Sans ennemi qui tienne dans aucun tier, rien ne se tire.
      expect(compose([giant], act: 10).enemies, isEmpty);
    });
  });

  group('L echelle et la recompense (C3, C4, C11 a C13, C17)', () {
    test('un Slime au combat de l acte 4 a 29 PV ; champion d elite de l acte '
        '4, ses PV fois 2,4 fois le poids du champion', () {
      final random = Random(47);
      for (var i = 0; i < 20; i++) {
        for (final drawn in compose([slimeData], act: 4, random: random)
            .enemies) {
          expect(
            CombatController.scaledShare(drawn, families: rules.families)
                .stats
                .maxPv,
            29,
          );
        }
        final elite = compose(
          [slimeData],
          act: 4,
          type: MapNodeType.elite,
          random: random,
        );
        final champion =
            elite.enemies.singleWhere((e) => e.isChampion);
        expect(
          CombatController.scaledShare(champion, families: rules.families)
              .stats
              .maxPv,
          (slimeData.maxHp *
                  EnemyInstance.hpCoefficientOf(
                    2.4 * rules.championWeight,
                    rules.hpBonusRatio,
                  ))
              .round(),
        );
      }
    });

    test('l XP d une composition vaut la recompense du noeud, a un pres par '
        'ennemi, plateau et reserve compris', () {
      final random = Random(5);
      var sawReserve = false;
      for (final type in [
        MapNodeType.combat,
        MapNodeType.elite,
        MapNodeType.boss,
      ]) {
        final isBoss = type == MapNodeType.boss;
        final isElite = type == MapNodeType.elite;
        for (final act in [1, 4, 6, 12, 21, 30]) {
          final encounter = compose(
            [ratData, slimeData, goblinData, squeletteData, summonerTest],
            act: act,
            type: type,
            random: random,
          );
          final reward = EncounterSystem.nodeReward(
            rules,
            act,
            isBoss: isBoss,
            isElite: isElite,
          );
          expect(encounter.reward, reward);
          final enemies = encounter.enemies;
          expect(enemies, isNotEmpty);
          final entrants = EncounterSystem.boardEntrants(const [], [
            for (final e in enemies)
              CombatController.scaledShare(e, families: rules.families),
          ]);
          sawReserve |= entrants < enemies.length;

          final xp = enemies.fold<int>(0, (sum, e) => sum + e.xp);
          final gold = enemies.fold<int>(0, (sum, e) => sum + e.gold);
          expect((xp - reward).abs(), lessThanOrEqualTo(0.5 * enemies.length),
              reason: '$type acte $act');
          expect((gold - reward * 0.26).abs(),
              lessThanOrEqualTo(0.5 * enemies.length),
              reason: '$type acte $act');
          final total =
              enemies.fold<double>(0, (sum, e) => sum + e.coefficient);
          // A un demi pres : l ordre de la somme des m, que l assise du
          // champion change, peut faire tomber une demie d un cote ou de
          // l autre.
          for (final e in enemies) {
            expect(e.xp, closeTo(reward * e.coefficient / total, 0.5 + 1e-9));
            expect(e.gold,
                closeTo(reward * 0.26 * e.coefficient / total, 0.5 + 1e-9));
          }
        }
      }
      expect(sawReserve, isTrue);
    });

    test('l elite de l acte 4 : 264 XP et 68,64 or partages au prorata des m, '
        'le champion a son poids', () {
      final w = rules.championWeight;
      final xp = (
        escort: (264 / (1 + w)).round(),
        champion: (264 * w / (1 + w)).round(),
      );
      final gold = (
        escort: (264 * 0.26 / (1 + w)).round(),
        champion: (264 * 0.26 * w / (1 + w)).round(),
      );
      final scaled = EncounterSystem.scale(
        rules,
        [slimeData, slimeData],
        act: 4,
        isElite: true,
        champion: 1,
      );
      expect([for (final e in scaled) e.xp], [xp.escort, xp.champion]);
      expect([for (final e in scaled) e.gold], [gold.escort, gold.champion]);

      // La composition : deux places a l acte 4, un champion et une escorte.
      final random = Random(53);
      for (var i = 0; i < 20; i++) {
        final encounter = compose(
          [slimeData],
          act: 4,
          type: MapNodeType.elite,
          random: random,
        );
        expect(encounter.reward, 264);
        final champion = encounter.enemies.singleWhere((e) => e.isChampion);
        final escort = encounter.enemies.singleWhere((e) => !e.isChampion);
        expect((champion.xp, escort.xp), (xp.champion, xp.escort));
        expect((champion.gold, escort.gold), (gold.champion, gold.escort));
      }
    });

    test('la recompense a son propre noeud : un m de boss a 3 laisse 556 XP au '
        'boss de l acte 5', () {
      final json = jsonDecode(
        File('assets/data/encounters.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      (json['nodeMultipliers'] as Map<String, dynamic>)['boss'] = 3;
      final heavy = EncounterRulesData.fromJson(json);

      for (final (custom, m) in [(rules, 3.6), (heavy, 5.4)]) {
        final boss = EncounterSystem.compose(
          rules: custom,
          pool: [slimeData],
          act: 5,
          isBoss: true,
        );
        expect(boss.reward, 556);
        expect(boss.enemies.single.coefficient, closeTo(m, 1e-9));
        expect(boss.enemies.single.xp, 556);
        expect(boss.enemies.single.gold, 145);
      }
    });

    test('un ennemi seul prend le m de son noeud et toute sa recompense : 28 '
        'XP pour le Gobelin de l acte 1', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final gobelin =
          registry.enemies.firstWhere((enemy) => enemy.id == 'gobelin');

      final alone = EncounterSystem.alone(rules, gobelin, act: 1);
      expect(alone.coefficient, closeTo(1, 1e-9));
      expect(alone.xp, 28);
      expect(alone.gold, 7);
      expect(alone.isChampion, isFalse);

      // L elite de l acte 4 : m 2,4, sans champion, 264 XP.
      final elite =
          EncounterSystem.alone(rules, slimeData, act: 4, isElite: true);
      expect(elite.coefficient, closeTo(2.4, 1e-9));
      expect(elite.openTierSteps, 1);
      expect(elite.isChampion, isFalse);
      expect(elite.xp, 264);
      expect(elite.gold, 69);
      expect(
        EncounterSystem.alone(rules, slimeData, act: 5, isBoss: true)
            .coefficient,
        closeTo(3.6, 1e-9),
      );
    });

    test('un invoque prend le m de son invocateur : 3,3 fois le poids au '
        'champion d elite de l acte 6, 2,6 au combat de l acte 7, 3,2 au boss '
        'de l acte 4', () {
      // L invocateur de test est du tier 2 : ouvert au combat de l acte 7,
      // et des l acte 3 a l elite et au boss.
      for (final (type, act, m) in [
        (MapNodeType.elite, 6, 3.3 * rules.championWeight),
        (MapNodeType.combat, 7, 2.6),
        (MapNodeType.boss, 4, 3.2),
      ]) {
        final combat = container().read(combatProvider.notifier);
        combat.initializeCombat(1, type, [summonerTest], act: act);
        final summoner = combat.currentState.enemies.first;
        expect(summoner.coefficient, closeTo(m, 1e-9), reason: '$type');
        expect(combat.summon(summoner.id), isTrue);
        final summoned = combat.currentState.enemies
            .firstWhere((e) => e.summonerId == summoner.id);
        expect(summoned.coefficient, closeTo(m, 1e-9), reason: '$type');
        expect(summoned.xpReward, 0);
      }
    });
  });

  group('Le champion (A12, A13)', () {
    test('le champion est un entrant, assis a l indice ⌊n/2⌋ des entrants '
        '(B11)', () {
      final random = Random(13);
      final seats = <int>{};
      for (var i = 0; i < 300; i++) {
        // A l acte 30, six places au moins : la reserve se remplit.
        final encounter = compose(
          [slimeData, ratData, goblinData],
          act: 30,
          type: MapNodeType.elite,
          random: random,
        );
        final champions = [
          for (var j = 0; j < encounter.enemies.length; j++)
            if (encounter.enemies[j].isChampion) j,
        ];
        final entrants = EncounterSystem.boardEntrants(const [], [
          for (final e in encounter.enemies)
            CombatController.scaledShare(e, families: rules.families),
        ]);
        expect(champions, hasLength(1));
        expect(champions.single, entrants ~/ 2);
        seats.add(entrants);
      }
      expect(seats.length, greaterThan(1));
    });

    test('le reste de l ordre et la reserve ne bougent pas : l ordre de l elite '
        'est celui du combat normal, a l echange pres (B11)', () {
      // Le meme tirage, sans le champion : un seul tier, donc l acte de tier
      // n'y change rien ; le champion se tire apres les ennemis.
      for (var seed = 0; seed < 200; seed++) {
        final act = [2, 3, 30][seed % 3];
        final pool = [ratData, slimeData, goblinData];
        final plain = compose(pool, act: act, random: Random(seed));
        final elite = compose(
          pool,
          act: act,
          type: MapNodeType.elite,
          random: Random(seed),
        );
        final ids = [for (final e in plain.enemies) e.data.id];
        final eliteIds = [for (final e in elite.enemies) e.data.id];
        final entrants = EncounterSystem.boardEntrants(const [], [
          for (final e in elite.enemies)
            CombatController.scaledShare(e, families: rules.families),
        ]);
        final middle = entrants ~/ 2;

        // L'ancre : les deux tirages ont les memes ennemis et le meme nombre
        // d'entrants ; un ecart ici est un tirage qui diverge, pas l'echange.
        expect(eliteIds, hasLength(ids.length), reason: 'seed $seed');
        expect(
          EncounterSystem.boardEntrants(const [], [
            for (final e in plain.enemies)
              CombatController.scaledShare(e, families: rules.families),
          ]),
          entrants,
          reason: 'seed $seed : le meme nombre d entrants',
        );
        expect(elite.enemies[middle].isChampion, isTrue, reason: 'seed $seed');
        // La reserve : intacte.
        expect(eliteIds.skip(entrants), ids.skip(entrants), reason: 'seed $seed');
        // Les entrants : au plus deux places changent, le milieu et celle du
        // champion tire, qui echangent leur ennemi.
        final moved = [
          for (var i = 0; i < entrants; i++)
            if (eliteIds[i] != ids[i]) i,
        ];
        expect(moved.length, anyOf(0, 2), reason: 'seed $seed');
        if (moved.isNotEmpty) {
          expect(moved, contains(middle), reason: 'seed $seed');
          final other = moved.firstWhere((i) => i != middle);
          expect(eliteIds[middle], ids[other], reason: 'seed $seed');
          expect(eliteIds[other], ids[middle], reason: 'seed $seed');
        }
      }
    });

    test('le champion est un entrant, et chacun peut l etre (B217)', () {
      // L'indice tire avant l'echange : l'autre place de l'echange, ou le
      // milieu quand rien n'a bouge (ambigu si un autre entrant porte le meme
      // ennemi que le milieu : alors on ne compte pas).
      final drawn = <int, Map<int, int>>{};
      final pool = [ratData, slimeData, goblinData];
      for (var seed = 0; seed < 1500; seed++) {
        final plain = compose(pool, act: 30, random: Random(seed));
        final elite = compose(
          pool,
          act: 30,
          type: MapNodeType.elite,
          random: Random(seed),
        );
        final ids = [for (final e in plain.enemies) e.data.id];
        final eliteIds = [for (final e in elite.enemies) e.data.id];
        final entrants = EncounterSystem.boardEntrants(const [], [
          for (final e in elite.enemies)
            CombatController.scaledShare(e, families: rules.families),
        ]);
        final middle = entrants ~/ 2;
        final moved = [
          for (var i = 0; i < entrants; i++)
            if (eliteIds[i] != ids[i]) i,
        ];
        int? before;
        if (moved.isNotEmpty) {
          before = moved.firstWhere((i) => i != middle);
        } else if (!{
          for (var i = 0; i < entrants; i++)
            if (i != middle) ids[i],
        }.contains(ids[middle])) {
          before = middle;
        }
        if (before == null) continue;
        final counts = drawn.putIfAbsent(entrants, () => {});
        counts[before] = (counts[before] ?? 0) + 1;
      }
      expect(drawn.keys.any((n) => n >= 3), isTrue);
      for (final MapEntry(key: entrants, value: counts) in drawn.entries) {
        if (entrants < 2) continue;
        expect(counts.keys.toSet(), {for (var i = 0; i < entrants; i++) i},
            reason: '$entrants entrants : $counts');
      }
    });

    test('pas de champion hors de l elite', () {
      final random = Random(17);
      for (final type in [MapNodeType.combat, MapNodeType.boss]) {
        for (var i = 0; i < 50; i++) {
          final encounter = compose(
            [ratData, slimeData, goblinData],
            act: 8,
            type: type,
            random: random,
          );
          expect(encounter.enemies.any((e) => e.isChampion), isFalse);
        }
      }
    });
  });

  group('Le boss (A14, A15, B233)', () {
    test('un seul ennemi, le m du boss et toute la recompense du noeud', () {
      final random = Random(19);
      for (final (act, m) in [(1, 2.0), (4, 3.2), (10, 7.6)]) {
        final encounter = compose(
          [slimeData, goblinData, squeletteData],
          act: act,
          type: MapNodeType.boss,
          random: random,
        );
        final boss = encounter.enemies.single;
        expect(encounter.places, 1);
        expect(encounter.reward, rules.rewardAt(act) * 2);
        expect(boss.coefficient, closeTo(m, 1e-9), reason: 'acte $act');
        expect(boss.xp, encounter.reward.round());
      }
    });

    test('le boss ne tire jamais un ennemi de moins d une place', () {
      final random = Random(23);
      for (var i = 0; i < 100; i++) {
        final encounter = compose(
          [ratData, slimeData],
          type: MapNodeType.boss,
          random: random,
        );
        expect(encounter.enemies.single.data.id, 'slime');
      }
    });

    test('un boss_ garde ses stats ecrites', () {
      final custom = EnemyData(
        id: 'boss_liche',
        maxHp: 300,
        baseDamage: 20,
        spritePath: '',
        intents: [attackIntent(20)],
      );
      final encounter = compose([custom], act: 6, type: MapNodeType.boss);
      expect(encounter.enemies.single.coefficient, 1);
      expect(encounter.enemies.single.xp, 630);
      // Le boss de l acte 6 lit les tiers a l acte 9, ou le tier 2 est
      // ouvert : la regle generale donnerait k = 1 a un tier 1. Ses stats
      // ecrites couvrent ses effets (A14, B233).
      expect(EncounterSystem.openTierSteps(rules, 1, 6, isBoss: true), 1);
      expect(encounter.enemies.single.openTierSteps, 0);

      final combat = container().read(combatProvider.notifier);
      combat.initializeCombat(1, MapNodeType.boss, [custom], act: 6);
      final boss = combat.currentState.enemies.single;
      expect(boss.stats.maxPv, 300);
      expect(boss.stats.might, 20);
      expect(boss.openTierSteps, 0);
      expect(boss.isBoss, isTrue);
    });
  });

  group('L instance (A12, A19, C3, C13)', () {
    test('m, k, le champion, l XP et l or survivent a copyWith', () {
      final enemy = CombatController.scaledEnemy(
        slimeTest,
        families: rules.families,
        coefficient: 2.5,
        openTierSteps: 2,
        isChampion: true,
        xpReward: 101,
        goldReward: 26,
      );
      expect(enemy.stats.maxPv, 45); // 18 x 2,5
      expect(enemy.stats.might, 10); // 4 x 2,5

      void expectKept(EnemyInstance e) {
        expect(e.coefficient, 2.5);
        expect(e.openTierSteps, 2);
        expect(e.isChampion, isTrue);
        expect(e.xpReward, 101);
        expect(e.goldReward, 26);
      }

      expectKept(enemy.copyWith(loot: 3));

      final plain =
          CombatController.scaledEnemy(slimeTest, families: rules.families);
      expect(plain.coefficient, 1);
      expect(plain.openTierSteps, 0);
      expect(plain.isChampion, isFalse);
      expect(plain.xpReward, 0);
      expect(plain.goldReward, 0);
    });

    test('l ouverture pose sur chaque instance son m, k, son XP et son or', () {
      final combat = container().read(combatProvider.notifier);
      combat.initializeCombat(1, MapNodeType.elite, [goblinData], act: 6);
      final state = combat.currentState;
      final all = [...state.enemies, ...state.pendingEnemies];
      expect(all.where((e) => e.isChampion), hasLength(1));
      final total = all.fold<double>(0, (sum, e) => sum + e.coefficient);
      for (final e in all) {
        // L elite de l acte 6 : m 3,3, fois le poids au champion ; 472,5 de
        // recompense.
        expect(
          e.coefficient,
          closeTo(e.isChampion ? 3.3 * rules.championWeight : 3.3, 1e-9),
        );
        expect(e.stats.maxPv, (28 * e.hpCoefficient).round());
        expect(e.openTierSteps, 1);
        expect(e.xpReward, (472.5 * e.coefficient / total).round());
        expect(e.goldReward, (472.5 * 0.26 * e.coefficient / total).round());
        expect(e.stats.level, 1, reason: 'plus de niveau d ennemi');
      }
      expect(
        state.scale,
        const CombatScale(act: 6, isElite: true),
      );
    });
  });

  group('Le ratio de PV bonus (B228, B235)', () {
    final brute = EnemyData(
      id: 'brute_test',
      maxHp: 30,
      baseDamage: 5,
      spritePath: 'brute.png',
      shadowPath: 'brute_shadow.png',
      intents: [
        EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'damage', value: 5),
            EnemyEffectTarget.hero,
          ),
        ]),
      ],
    );

    test('le ratio livre vaut 1 : les PV suivent m entier (B235) ; a 0,7, ils '
        'ne prendraient que 0,7 du bonus de m', () {
      expect(rules.hpBonusRatio, 1);
      expect(EnemyInstance.hpCoefficientOf(1, 0.7), 1);
      expect(EnemyInstance.hpCoefficientOf(7, 0.7), closeTo(5.2, 1e-9));
      expect(EnemyInstance.hpCoefficientOf(7, 1), 7,
          reason: 'a 1, les PV suivent m entier');

      final drawn = EncounterSystem.alone(rules, brute, act: 4);
      final m = drawn.coefficient;
      expect(drawn.hpCoefficient, closeTo(m, 1e-9));
      final enemy =
          CombatController.scaledShare(drawn, families: rules.families);
      expect(enemy.stats.maxPv, (30 * m).round());
      expect(enemy.stats.might, (5 * m).round());
      expect(enemy.hpBonusRatio, 1);
      expect(enemy.copyWith(coefficient: 3).hpCoefficient, closeTo(3, 1e-9),
          reason: 'le ratio suit un m reecrit');
    });
  });

  group('Le ratio d attaque (B226)', () {
    test('a l elite, chaque ennemi prend 0,8 x m en attaque ; au combat et au '
        'boss, m entier ; un boss_ garde 1', () {
      final random = Random(31);
      for (final (type, ratio) in [
        (MapNodeType.combat, 1.0),
        (MapNodeType.elite, 0.8),
        (MapNodeType.boss, 1.0),
      ]) {
        for (final act in [1, 4, 6, 12]) {
          final encounter = compose(
            [ratData, slimeData, goblinData, squeletteData],
            act: act,
            type: type,
            random: random,
          );
          for (final e in encounter.enemies) {
            expect(
              e.attackCoefficient,
              closeTo(e.coefficient * ratio, 1e-9),
              reason: '$type acte $act',
            );
          }
        }
      }
      final custom = EnemyData(
        id: 'boss_liche',
        maxHp: 300,
        baseDamage: 20,
        spritePath: '',
        intents: [attackIntent(20)],
      );
      expect(
        compose([custom], act: 6, type: MapNodeType.boss)
            .enemies
            .single
            .attackCoefficient,
        1,
      );
    });

    test('l elite seule de l acte 4 : PV a m, degats et Puissance de frappe a '
        '0,8 x m, le Feu et le Poison a racine de m (B227)', () {
      // Les PV au ratio de PV bonus (B228).
      final burner = EnemyData(
        id: 'braise_test',
        maxHp: 18,
        baseDamage: 3,
        spritePath: 'braise.png',
        shadowPath: 'braise_shadow.png',
        intents: [
          EnemyIntent([
            EnemyEffect(
              CardEffect(type: 'damage', value: 3),
              EnemyEffectTarget.hero,
            ),
            EnemyEffect(
              CardEffect(type: 'apply_status', value: 1, statusId: 'burn'),
              EnemyEffectTarget.hero,
            ),
          ]),
          EnemyIntent([
            EnemyEffect(
              CardEffect(type: 'damage', value: 3),
              EnemyEffectTarget.hero,
            ),
            EnemyEffect(
              CardEffect(
                type: 'apply_status',
                value: 2,
                statusId: 'poison',
                duration: 3,
              ),
              EnemyEffectTarget.hero,
            ),
          ]),
        ],
      );
      final drawn = EncounterSystem.alone(rules, burner, act: 4, isElite: true);
      final m = drawn.coefficient;
      expect(drawn.attackCoefficient, closeTo(0.8 * m, 1e-9));

      final enemy =
          CombatController.scaledShare(drawn, families: rules.families);
      expect(enemy.stats.maxPv, (18 * drawn.hpCoefficient).round());
      expect(enemy.stats.might, (3 * 0.8 * m).round());
      List<int> shown(EnemyIntent intent) => [
            for (final e in enemy.copyWith(currentIntent: intent)
                .effectiveIntent!
                .effects)
              e.effect.value,
          ];
      expect(shown(burner.intents[0]),
          [(3 * 0.8 * m).round(), (1 * sqrt(m)).round()]);
      expect(shown(burner.intents[1]),
          [(3 * 0.8 * m).round(), (2 * sqrt(m)).round()]);
      expect(enemy.attackCoefficient, closeTo(0.8 * m, 1e-9));
      expect(enemy.copyWith(coefficient: 2).attackCoefficient, closeTo(1.6, 1e-9),
          reason: 'le ratio suit un m reecrit');
    });

    test('l ouverture d une elite pose le coefficient d attaque ; un combat '
        'normal garde m', () {
      for (final (type, ratio) in [
        (MapNodeType.elite, 0.8),
        (MapNodeType.combat, 1.0),
      ]) {
        final combat = container().read(combatProvider.notifier);
        combat.initializeCombat(1, type, [goblinData], act: 6);
        final state = combat.currentState;
        for (final e in [...state.enemies, ...state.pendingEnemies]) {
          expect(e.attackCoefficient, closeTo(e.coefficient * ratio, 1e-9));
          expect(e.stats.might, (5 * e.attackCoefficient).round());
          expect(e.stats.maxPv, (28 * e.hpCoefficient).round());
        }
      }
    });

    test('un invoque prend le coefficient d attaque de son invocateur', () {
      final combat = container().read(combatProvider.notifier);
      combat.initializeCombat(1, MapNodeType.elite, [summonerTest], act: 6);
      final summoner = combat.currentState.enemies
          .firstWhere((e) => e.data.summon != null);
      expect(combat.summon(summoner.id), isTrue);
      final summoned = combat.currentState.enemies
          .firstWhere((e) => e.summonerId == summoner.id);
      expect(summoned.attackCoefficient, summoner.attackCoefficient);
      expect(summoned.coefficient, summoner.coefficient);
    });
  });

  group('La place et le plateau (P-05 vague 4)', () {
    // Le Rat tient une place entiere depuis le playtest du 08/12 : il ne vient
    // plus en paire, et le Rat alpha reserve une place par Rat qu il appelle.
    test('le Rat livre vient seul ; le Rat alpha livre tient trois places avec '
        'ses deux Rats et sort toujours a l acte 6', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final pool = registry.enemies;
      final alpha = pool.firstWhere((enemy) => enemy.id == 'rat_alpha');

      expect(EncounterSystem.footprint(alpha), (places: 3.0, enemies: 3));

      for (var seed = 0; seed < 300; seed++) {
        final encounter = compose(pool, act: 1, random: Random(seed));
        final rats = encounter.enemies.where((e) => e.data.id == 'rat');
        if (rats.isNotEmpty) {
          expect(encounter.enemies, hasLength(1), reason: 'graine $seed');
        }
      }

      var withAlpha = 0;
      for (var seed = 0; seed < 1000; seed++) {
        final encounter = compose(pool, act: 6, random: Random(seed));
        expect(placesOf(encounter), lessThanOrEqualTo(encounter.places),
            reason: 'graine $seed');
        if (encounter.enemies.any((e) => e.data.id == 'rat_alpha')) {
          withAlpha++;
          expect(encounter.places, greaterThanOrEqualTo(3),
              reason: 'graine $seed');
        }
      }
      expect(withAlpha, greaterThan(0));
    });

    test('les tiers 4 et 5 livres se tirent des leur ouverture : au combat de '
        'l acte d ouverture et du suivant, et a l elite qui la lit en avance, '
        'un ennemi du tier sort et chaque composition remplit ses places ; au '
        'combat de l acte d avant, jamais', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final pool = registry.enemies;
      final offsets = rules.nodeActOffsets;

      for (final tier in const [4, 5]) {
        final opening = rules.tierOpeningActs[tier - 2];

        // Les actes se lisent dans les regles livrees : l ouverture, et l acte
        // dont l elite lit l ouverture en avance (B11).
        final openingCombat = opening - offsets.normal;
        final openingElite = opening - offsets.elite;
        final cases = [
          (act: openingCombat, type: MapNodeType.combat),
          (act: openingCombat + 1, type: MapNodeType.combat),
          (act: openingElite, type: MapNodeType.elite),
        ];

        expect(pool.where((e) => e.tier == tier), isNotEmpty,
            reason: 'tier $tier');

        for (final c in cases) {
          final isElite = c.type == MapNodeType.elite;
          expect(
              EncounterSystem.tierWeight(rules, tier, c.act, isElite: isElite),
              greaterThan(0),
              reason: 'tier $tier acte ${c.act} ${c.type}');
          var withTier = 0;
          for (var seed = 0; seed < 300; seed++) {
            final encounter =
                compose(pool, act: c.act, type: c.type, random: Random(seed));
            expect(placesOf(encounter), encounter.places,
                reason: 'tier $tier acte ${c.act} graine $seed');
            if (encounter.enemies.any((e) => e.data.tier == tier)) withTier++;
          }
          expect(withTier, greaterThan(0),
              reason: 'tier $tier acte ${c.act} ${c.type}');
        }

        final before = openingCombat - 1;
        expect(EncounterSystem.tierWeight(rules, tier, before), 0,
            reason: 'tier $tier acte $before');
        for (var seed = 0; seed < 300; seed++) {
          final encounter = compose(pool, act: before, random: Random(seed));
          expect(encounter.enemies.where((e) => e.data.tier == tier), isEmpty,
              reason: 'tier $tier acte $before graine $seed');
        }
      }
    });

    test('a l acte 1, un Rat tire ne laisse tirer qu un Rat', () {
      final seen = <String>{};
      for (var i = 0; i < 200; i++) {
        final ids = [
          for (final enemy in compose([ratData, slimeData]).enemies)
            enemy.data.id,
        ];
        expect(ids, anyOf(equals(['slime']), equals(['rat', 'rat'])));
        seen.add(ids.join(','));
      }
      expect(seen, {'slime', 'rat,rat'});
    });

    test('la somme des places ne depasse jamais maxEnemies', () {
      for (var act = 1; act <= 8; act++) {
        for (final type in [
          MapNodeType.combat,
          MapNodeType.elite,
          MapNodeType.boss,
        ]) {
          final cap = type == MapNodeType.boss
              ? 1
              : EncounterSystem.placeRange(rules, act).max;
          for (var i = 0; i < 30; i++) {
            final drawn = compose(
              [ratData, slimeData, goblinData],
              act: act,
              type: type,
            );
            expect(placesOf(drawn), lessThanOrEqualTo(cap),
                reason: '$type acte $act');
          }
        }
      }
    });

    test('fitsOnBoard : cinq places et six ennemis', () {
      List<EnemyInstance> many(EnemyData data, int n) =>
          List.filled(n, instance(data));
      final slime = instance(slimeData);
      final rat = instance(ratData);

      expect(EncounterSystem.fitsOnBoard(const [], slime), isTrue);
      expect(EncounterSystem.fitsOnBoard(many(slimeData, 4), slime), isTrue);
      expect(EncounterSystem.fitsOnBoard(many(slimeData, 5), rat), isFalse);
      expect(
        EncounterSystem.fitsOnBoard([...many(slimeData, 4), rat], rat),
        isTrue,
      );
      expect(
        EncounterSystem.fitsOnBoard(
          [...many(slimeData, 3), ...many(ratData, 3)],
          rat,
        ),
        isFalse,
      );
      expect(EncounterSystem.fitsOnBoard(many(ratData, 6), rat), isFalse);
    });

    test('boardEntrants : la file avance tant que sa tete tient, aucun ne passe devant', () {
      List<EnemyInstance> many(EnemyData data, int n) =>
          List.filled(n, instance(data));
      final slime = instance(slimeData);
      final rat = instance(ratData);

      expect(EncounterSystem.boardEntrants(const [], many(slimeData, 6)), 5);
      expect(
        EncounterSystem.boardEntrants(
          const [],
          [...many(slimeData, 4), ...many(ratData, 2)],
        ),
        6,
      );
      expect(
        EncounterSystem.boardEntrants(
          const [],
          [...many(slimeData, 3), ...many(ratData, 4)],
        ),
        6,
      );
      expect(
        EncounterSystem.boardEntrants(
          [...many(slimeData, 4), rat],
          [slime, rat],
        ),
        0,
      );
      expect(
        EncounterSystem.boardEntrants(
          many(slimeData, 3),
          [rat, rat, slime, slime],
        ),
        3,
      );
    });

    test('empreinte : invocateur 2 places et 3 ennemis, invoque 0, orphelin '
        'sa place', () {
      final footprint = EncounterSystem.footprint(summonerTest);
      expect(footprint.places, 2.0);
      expect(footprint.enemies, 3);
      expect(EncounterSystem.footprint(slimeTest), (places: 1.0, enemies: 1));

      final s = instance(summonerTest, id: 'S');
      final r1 = instance(ratTest, id: 'r1', summonerId: 'S');
      final r2 = instance(ratTest, id: 'r2', summonerId: 'S');
      List<EnemyInstance> slimes(int n) => [
            for (var i = 0; i < n; i++) instance(slimeTest, id: 'm$i'),
          ];
      final incoming = instance(slimeTest, id: 'entrant');

      expect(
        EncounterSystem.fitsOnBoard([s, r1, r2, ...slimes(2)], incoming),
        isTrue,
      );
      expect(
        EncounterSystem.fitsOnBoard([r1, r2, ...slimes(4)], incoming),
        isFalse,
      );
    });

    test('fitsOnBoard : un invocateur dont les invoques reserves debordent ne '
        'tient pas', () {
      List<EnemyInstance> slimes(int n) => [
            for (var i = 0; i < n; i++) instance(slimeTest, id: 'm$i'),
          ];
      final s = instance(summonerTest, id: 'S');

      expect(EncounterSystem.fitsOnBoard(slimes(4), s), isFalse);
      expect(EncounterSystem.fitsOnBoard(slimes(3), s), isTrue);
    });

    test('composition : un invocateur decompte place + max x place de l '
        'invoque', () {
      final cap = EncounterSystem.placeRange(rules, 6).max;
      var sawSummoner = false;
      for (var i = 0; i < 200; i++) {
        final drawn = compose([summonerTest, slimeTest], act: 6);
        expect(placesOf(drawn), lessThanOrEqualTo(cap));
        sawSummoner |= drawn.enemies.any((e) => e.data.id == summonerTest.id);
      }
      expect(sawSummoner, isTrue);
    });
  });
}
