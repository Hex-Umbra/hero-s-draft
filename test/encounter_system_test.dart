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

    test('CombatController splits active and pending reserve enemies (wave reserve)', () {
      final combatController = container().read(combatProvider.notifier);

      combatController.initializeCombat(
        1,
        MapNodeType.combat,
        List.generate(20, (index) => slimeData), // 20 slimes available
        act: 1,
      );

      // Active enemies should be max 5
      expect(combatController.currentState.enemies.length, lessThanOrEqualTo(5));
      // Remaining generated enemies should be placed in pendingEnemies
      expect(combatController.currentState.enemies.length + combatController.currentState.pendingEnemies.length, greaterThan(0));
    });

    test('CombatController wave-reserve split still works when the drawn places exceed the board', () {
      final combatController = container().read(combatProvider.notifier);

      // A l acte 30, le budget normal vaut 1 635 : seize places au plus, six
      // au moins — plus que les cinq du plateau.
      combatController.initializeCombat(
        1,
        MapNodeType.combat,
        List.generate(20, (index) => slimeData),
        act: 30,
      );

      expect(combatController.currentState.enemies.length, lessThanOrEqualTo(5));
      expect(combatController.currentState.pendingEnemies, isNotEmpty);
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

  // Le moteur des rencontres (spec P-05 vague 7, A2 a A16) : le budget, les
  // places, un tier et un ennemi par place, puis le partage.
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

  group('Le budget et le nombre (A2, A3, A5)', () {
    test('le budget ne lit que l acte et le noeud', () {
      expect(EncounterSystem.nodeBudget(rules, 1), 28);
      expect(EncounterSystem.nodeBudget(rules, 1, isElite: true), 42);
      expect(EncounterSystem.nodeBudget(rules, 10, isElite: true), 802.5);
      expect(EncounterSystem.nodeBudget(rules, 6, isBoss: true), 630);
    });

    test('les places tirees restent entre ⌈max/3⌉ et 1 + ⌊B/100⌋', () {
      expect(
        [for (var act = 1; act <= 6; act++) EncounterSystem.placeRange(rules, act)],
        [
          (min: 1, max: 1),
          (min: 1, max: 1),
          (min: 1, max: 2),
          (min: 1, max: 2),
          (min: 1, max: 3),
          (min: 2, max: 4),
        ],
      );
      expect(EncounterSystem.placeRange(rules, 21), (min: 4, max: 12));

      final random = Random(7);
      for (final act in [1, 3, 6, 21]) {
        final range = EncounterSystem.placeRange(rules, act);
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

    test('l elite tire son nombre comme le combat normal de son acte', () {
      // L elite de l acte 5 a 417 de budget, cinq places si elle les lisait
      // sur le sien ; elle en tire une a trois, comme le combat normal.
      final random = Random(3);
      final seen = <int>{};
      for (var i = 0; i < 200; i++) {
        final encounter = compose(
          [slimeData, goblinData],
          act: 5,
          type: MapNodeType.elite,
          random: random,
        );
        expect(encounter.budget, 417);
        seen.add(encounter.places);
      }
      expect(seen, {1, 2, 3});
    });
  });

  group('Les tiers (A6 a A9)', () {
    test('un tier pese 0 sous 80 % de son seuil et plein a 120 %', () {
      double weight(int tier, double budget) =>
          EncounterSystem.tierWeight(rules, tier, budget);

      expect(weight(2, 0.79 * 315), 0);
      expect(weight(2, 0.8 * 315), 0);
      expect(weight(2, 315), closeTo(0.5, 1e-9));
      expect(weight(2, 1.2 * 315), closeTo(1, 1e-9));
      expect(weight(3, 590), closeTo(0.5, 1e-9));
      // Le tier 1 n'a pas de fondu.
      expect(weight(1, 28), 1);
    });

    test('la projection a l acte 21 : 9/16/26/33/16 sur cinq tiers', () {
      final weights = [
        for (var tier = 1; tier <= 5; tier++)
          EncounterSystem.tierWeight(rules, tier, 1140),
      ];
      expect(weights[0], closeTo(0.282, 0.001));
      expect(weights[1], closeTo(0.478, 0.001));
      expect(weights[2], closeTo(0.810, 0.001));
      expect(weights[3], closeTo(1, 1e-9));
      expect(weights[4], closeTo(0.5, 1e-9));
      final total = weights.fold<double>(0, (sum, w) => sum + w);
      expect(
        [for (final w in weights) (100 * w / total).round()],
        [9, 16, 26, 33, 16],
      );
    });

    test('l age se lit a l acte equivalent du noeud : l elite de l acte 10 a '
        '14,86', () {
      expect(EncounterSystem.equivalentAct(rules, 535), closeTo(10, 1e-9));
      expect(EncounterSystem.equivalentAct(rules, 802.5), closeTo(14.86, 0.005));
      // Entre deux actes de la table, sans arrondi.
      expect(EncounterSystem.equivalentAct(rules, 42), closeTo(1 + 14 / 33, 1e-9));
      expect(EncounterSystem.equivalentAct(rules, 296.5), closeTo(5.5, 1e-9));

      final age = EncounterSystem.equivalentAct(rules, 802.5) - 1;
      expect(
        EncounterSystem.tierWeight(rules, 1, 802.5),
        closeTo(pow(0.9, age - 8), 1e-9),
      );
      expect(EncounterSystem.tierWeight(rules, 1, 535), closeTo(0.9, 1e-9));
    });

    test('un tier sans ennemi qui tienne ne se tire pas', () {
      // Le seul ennemi du tier 2 prend sept places, une de plus que le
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

  group('Le partage (A10, A11)', () {
    double sumOf(List<EncounterShare> shares) =>
        shares.fold<double>(0, (sum, s) => sum + s.share);

    test('la somme des parts vaut le budget, champion compris', () {
      final random = Random(5);
      for (final type in [
        MapNodeType.combat,
        MapNodeType.elite,
        MapNodeType.boss,
      ]) {
        for (final act in [1, 4, 6, 12, 21]) {
          final encounter = compose(
            [ratData, slimeData, goblinData, squeletteData, summonerTest],
            act: act,
            type: type,
            random: random,
          );
          expect(encounter.enemies, isNotEmpty);
          expect(
            sumOf(encounter.enemies),
            closeTo(encounter.budget, 1e-9),
            reason: '$type acte $act',
          );
          for (final e in encounter.enemies) {
            expect(
              e.coefficient,
              closeTo(e.share / EncounterSystem.basePrice(rules, e.data), 1e-9),
            );
          }
        }
      }
    });

    test('le m du champion vaut 2,5 fois celui d un ennemi d escorte du meme '
        'tier', () {
      final shares = EncounterSystem.share(
        rules,
        200,
        [slimeData, goblinData, slimeData],
        champion: 2,
      );
      expect(shares.map((s) => s.isChampion), [false, false, true]);
      expect(shares[2].coefficient, closeTo(2.5 * shares[0].coefficient, 1e-9));
      expect(shares[1].coefficient, closeTo(shares[0].coefficient, 1e-9));
      expect(sumOf(shares), closeTo(200, 1e-9));
    });

    test('un Rat reste plus faible qu un Slime, un Slime qu un Squelette', () {
      final shares =
          EncounterSystem.share(rules, 370, [ratData, slimeData, squeletteData]);
      final enemies = [
        for (final s in shares)
          CombatController.scaledShare(s, families: rules.families),
      ];
      expect(shares[0].share, lessThan(shares[1].share));
      expect(shares[1].share, lessThan(shares[2].share));
      expect(enemies[0].stats.maxPv, lessThan(enemies[1].stats.maxPv));
      expect(enemies[1].stats.maxPv, lessThan(enemies[2].stats.maxPv));
      expect(enemies[0].stats.might, lessThan(enemies[1].stats.might));
      expect(enemies[1].stats.might, lessThan(enemies[2].stats.might));
      // Le tier 2 pese 1,25 : son m vaut 1,25 fois celui du tier 1.
      expect(
        shares[2].coefficient,
        closeTo(1.25 * shares[1].coefficient, 1e-9),
      );
    });

    // Le Rat tient une place entiere depuis le playtest du 08/12 : il vient
    // seul, au prix plein, et une place de Rat vaut son budget.
    test('a l acte 1, un Gobelin seul prend m = 28 / 40,5, un Rat seul '
        'm = 28 / 17,75', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      EnemyData shipped(String id) =>
          registry.enemies.firstWhere((enemy) => enemy.id == id);

      final goblin = EncounterSystem.share(rules, 28, [shipped('gobelin')]);
      expect(goblin.single.coefficient, closeTo(28 / 40.5, 1e-9));
      expect(goblin.single.share, 28);

      final rats = EncounterSystem.share(rules, 28, [shipped('rat')]);
      expect(rats.single.coefficient, closeTo(28 / 17.75, 1e-9));
      expect(rats.single.share, 28);
      // Les PV : le fichier fois 1 + 0,7 x (m - 1) (B228) ; la Puissance de
      // frappe : le fichier fois m ; arrondis.
      final gobelin = CombatController.scaledShare(
        goblin.single,
        families: rules.families,
      );
      expect(gobelin.stats.maxPv, 22); // 28 x (1 + 0,7 x (0,691 - 1))
      expect(gobelin.stats.might, 3); // 5 x 0,691
      final rat = CombatController.scaledShare(
        rats.first,
        families: rules.families,
      );
      expect(rat.stats.maxPv, 11); // 8 x (1 + 0,7 x 0,577)
      expect(rat.stats.might, 5); // 3 x 1,577
    });

    test('k : un cran par tier ouvert au-dessus du sien, au budget du noeud '
        '(A19)', () {
      int k(int tier, double budget) =>
          EncounterSystem.openTierSteps(rules, tier, budget);

      expect(k(1, 278), 0, reason: 'combat normal, acte 5');
      expect(k(1, 315), 1, reason: 'combat normal, acte 6');
      expect(k(1, 278 * 1.5), 1, reason: 'elite, acte 5');
      expect(k(1, 176 * 1.5), 0, reason: 'elite, acte 4');
      expect(k(1, 176 * 2), 1, reason: 'boss, acte 4');
      expect(k(1, 122 * 2), 0, reason: 'boss, acte 3');
      expect(k(2, 315), 0);
      expect(k(1, 1140), 4);
      expect(k(3, 1140), 2);
      expect(k(3, 315), 0, reason: 'au moins 0');
    });

    test('l XP et l or d un ennemi : sa part fois le taux, arrondie (A23)', () {
      final shares =
          EncounterSystem.share(rules, 61, [ratData, ratData, slimeData]);
      for (final s in shares) {
        expect(s.xp, (s.share * 1).round());
        expect(s.gold, (s.share * 0.26).round());
      }
    });

    test('un ennemi seul prend tout le budget de son noeud (A16)', () {
      // Elite de l acte 4 : 176 x 1,5.
      final alone =
          EncounterSystem.alone(rules, slimeData, act: 4, isElite: true);
      expect(alone.share, 264);
      expect(
        alone.coefficient,
        closeTo(264 / EncounterSystem.basePrice(rules, slimeData), 1e-9),
      );
      expect(alone.isChampion, isFalse);
      expect(EncounterSystem.alone(rules, slimeData, act: 4).share, 176);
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
      // Le meme tirage, sans le champion : un seul tier, donc le budget n'y
      // change rien ; le champion se tire apres les ennemis.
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

  group('Le boss (A14, A15)', () {
    test('un seul ennemi, tout le budget', () {
      final random = Random(19);
      for (final act in [1, 4, 10]) {
        final encounter = compose(
          [slimeData, goblinData, squeletteData],
          act: act,
          type: MapNodeType.boss,
          random: random,
        );
        final boss = encounter.enemies.single;
        expect(encounter.budget, rules.budgetAt(act) * 2);
        expect(boss.share, encounter.budget);
        expect(
          boss.coefficient,
          closeTo(encounter.budget / EncounterSystem.basePrice(rules, boss.data), 1e-9),
        );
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
      expect(encounter.enemies.single.share, 630);
      // A l acte 6, le budget du boss (630) passe les seuils des actes 6 et
      // 11 : la regle generale donnerait k = 2 a un tier 1. Ses stats
      // ecrites couvrent ses effets (A14).
      expect(EncounterSystem.openTierSteps(rules, 1, 630), 2);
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

  group('L instance (A11, A12, A19, A23)', () {
    test('m, k, la part, le champion, l XP et l or survivent a copyWith et a '
        'l aller-retour JSON', () {
      final enemy = CombatController.scaledEnemy(
        slimeTest,
        families: rules.families,
        coefficient: 2.5,
        openTierSteps: 2,
        share: 101.25,
        isChampion: true,
        xpReward: 101,
        goldReward: 26,
      );
      expect(enemy.stats.maxPv, 45); // 18 x 2,5
      expect(enemy.stats.might, 10); // 4 x 2,5

      void expectKept(EnemyInstance e) {
        expect(e.coefficient, 2.5);
        expect(e.openTierSteps, 2);
        expect(e.share, 101.25);
        expect(e.isChampion, isTrue);
        expect(e.xpReward, 101);
        expect(e.goldReward, 26);
      }

      expectKept(enemy.copyWith(loot: 3));
      expectKept(EnemyInstance.fromJson(enemy.toJson()));

      final plain = EnemyInstance.fromJson(
        CombatController.scaledEnemy(slimeTest, families: rules.families).toJson(),
      );
      expect(plain.coefficient, 1);
      expect(plain.openTierSteps, 0);
      expect(plain.share, 0);
      expect(plain.isChampion, isFalse);
      expect(plain.xpReward, 0);
      expect(plain.goldReward, 0);
    });

    test('l ouverture pose chaque part sur son instance', () {
      final combat = container().read(combatProvider.notifier);
      combat.initializeCombat(1, MapNodeType.elite, [goblinData], act: 6);
      final state = combat.currentState;
      final all = [...state.enemies, ...state.pendingEnemies];
      expect(
        all.fold<double>(0, (sum, e) => sum + e.share),
        closeTo(315 * 1.5, 1e-9),
      );
      expect(all.where((e) => e.isChampion), hasLength(1));
      for (final e in all) {
        expect(e.stats.maxPv, (28 * e.hpCoefficient).round());
        expect(e.openTierSteps, 1);
        expect(e.xpReward, e.share.round());
        expect(e.goldReward, (e.share * 0.26).round());
        expect(e.stats.level, 1, reason: 'plus de niveau d ennemi');
      }
      expect(
        state.scale,
        const CombatScale(act: 6, isElite: true),
      );
    });
  });

  group('Le ratio de PV bonus (B228)', () {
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

    test('les PV prennent le fichier plus 0,7 du bonus de m ; la Puissance '
        'de frappe ne change pas', () {
      expect(rules.hpBonusRatio, 0.7);
      expect(EnemyInstance.hpCoefficientOf(1, 0.7), 1);
      expect(EnemyInstance.hpCoefficientOf(7, 0.7), closeTo(5.2, 1e-9));
      expect(EnemyInstance.hpCoefficientOf(7, 1), 7,
          reason: 'a 1, les PV suivent m entier');

      final drawn = EncounterSystem.alone(rules, brute, act: 4);
      final m = drawn.coefficient;
      expect(drawn.hpCoefficient, closeTo(1 + 0.7 * (m - 1), 1e-9));
      final enemy =
          CombatController.scaledShare(drawn, families: rules.families);
      expect(enemy.stats.maxPv, (30 * drawn.hpCoefficient).round());
      expect(enemy.stats.maxPv, lessThan((30 * m).round()));
      expect(enemy.stats.might, (5 * m).round());
      expect(EnemyInstance.fromJson(enemy.toJson()).hpBonusRatio, 0.7);
      expect(enemy.copyWith(coefficient: 3).hpCoefficient, closeTo(2.4, 1e-9),
          reason: 'le ratio suit un m reecrit');
    });

    test('un ennemi boss_ garde ses PV ecrits', () {
      final custom = EnemyData(
        id: 'boss_liche',
        maxHp: 300,
        baseDamage: 20,
        spritePath: '',
        intents: [attackIntent(20)],
      );
      final drawn =
          EncounterSystem.alone(rules, custom, act: 6, isBoss: true);
      expect(drawn.hpCoefficient, 1);
      expect(
        CombatController.scaledShare(drawn, families: rules.families)
            .stats
            .maxPv,
        300,
      );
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
      expect(EnemyInstance.fromJson(enemy.toJson()).attackCoefficient,
          closeTo(0.8 * m, 1e-9));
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

  group('La place, le prix et le plateau (P-05 vague 4)', () {
    double price(EnemyData data) => EncounterSystem.basePrice(rules, data);

    test('une demi-place coute la moitie du prix : 8,875 aux stats du Rat',
        () {
      expect(price(ratData), closeTo(8.875, 1e-9));
      final full = EnemyData(
        id: 'rat',
        maxHp: 8,
        baseDamage: 3,
        spritePath: '',
        critChance: 5,
        place: 1,
        intents: [attackIntent(3)],
      );
      expect(price(full), closeTo(17.75, 1e-9));
    });

    test('Rat 17,75, Gobelin 40,5, alpha 80,5 avec sa meute, Necromancien '
        '117,5 avec son Squelette, Ogre 136 sur le coup de sa phase', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      EnemyData shipped(String id) =>
          registry.enemies.firstWhere((enemy) => enemy.id == id);

      expect(price(shipped('rat')), closeTo(17.75, 1e-9));
      expect(price(shipped('gobelin')), closeTo(40.5, 1e-9));
      // 45 propre (6 + 33 + 6 pour l invocation), plus deux Rats a 17,75.
      expect(price(shipped('rat_alpha')), closeTo(80.5, 1e-9));
      expect(price(shipped('necromancien_novice')), closeTo(117.5, 1e-9));
      expect(price(shipped('ogre_bourrin')), closeTo(136, 1e-9));
    });

    test('le Necromancien livre : deux places, 117,5 avec son Squelette '
        '(B191, A10)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      EnemyData shipped(String id) =>
          registry.enemies.firstWhere((enemy) => enemy.id == id);
      final necro = shipped('necromancien_novice');

      expect(
        EncounterSystem.footprint(necro),
        (places: 2.0, enemies: 2),
      );
      // 51 propre (6,5 + 38,5 + 6 pour l invocation), plus un Squelette a
      // 66,5 sur son coup de 10.
      expect(price(necro), closeTo(117.5, 1e-9));
      expect(price(shipped('squelette')), closeTo(66.5, 1e-9));
      expect(price(necro) - price(shipped('squelette')), closeTo(51, 1e-9));
    });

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

    EnemyIntent stealIntent() => EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'damage', value: 5),
            EnemyEffectTarget.hero,
          ),
          EnemyEffect(
            CardEffect(type: 'steal_gold', value: 5),
            EnemyEffectTarget.hero,
          ),
        ]);

    EnemyIntent poisonIntent() => EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'damage', value: 1),
            EnemyEffectTarget.hero,
          ),
          EnemyEffect(
            CardEffect(
              type: 'apply_status',
              value: 1,
              statusId: 'poison',
              duration: 3,
            ),
            EnemyEffectTarget.hero,
          ),
        ]);

    EnemyData withIntents(
      List<EnemyIntent> intents, {
      String id = 'goblin',
      double place = 1.0,
    }) =>
        EnemyData(
          id: id,
          maxHp: 28,
          baseDamage: 5,
          spritePath: '',
          critChance: 10,
          place: place,
          intents: intents,
        );

    test('le Voleur a 44 et la Harpie a 49,5', () {
      EnemyData tier2(String id, List<EnemyIntent> intents) => EnemyData(
            id: id,
            maxHp: 20,
            baseDamage: 6,
            spritePath: '',
            critChance: 10,
            tier: 2,
            intents: intents,
          );
      final voleur = tier2('voleur', [
        EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'break_armor', value: 8),
            EnemyEffectTarget.hero,
          ),
        ]),
        attackIntent(6),
      ]);
      final harpie = tier2('harpie', [
        EnemyIntent([
          EnemyEffect(
            CardEffect(type: 'damage', value: 6),
            EnemyEffectTarget.hero,
          ),
          EnemyEffect(
            CardEffect(
              type: 'apply_status',
              value: 1,
              statusId: 'vulnerable',
              duration: 2,
            ),
            EnemyEffectTarget.hero,
          ),
        ]),
        attackIntent(7),
      ]);
      expect(voleur.carriesEffect, isTrue);
      expect(harpie.carriesEffect, isTrue);
      // 20/4 + 5 x 6 x 1,1 + 6 ; la Harpie paie son plus gros coup, 7.
      expect(price(voleur), closeTo(44, 1e-9));
      expect(price(harpie), closeTo(49.5, 1e-9));
    });

    test('un coup percant paie un effet : un Chevalier de test a 79,25', () {
      // 40 PV · 11 au plus gros coup · 15 % ; Taille 9, Armure +12, Frappe
      // perçante 11 ; 73,25 sans effet, l'Armure ne payant rien.
      EnemyData knight({required bool pierces}) => EnemyData(
            id: 'chevalier',
            maxHp: 40,
            baseDamage: 9,
            spritePath: '',
            critChance: 15,
            tier: 3,
            intents: [
              attackIntent(9),
              guardIntent(12),
              EnemyIntent([
                EnemyEffect(
                  CardEffect(type: 'damage', value: 11),
                  EnemyEffectTarget.hero,
                  pierce: pierces ? 100 : null,
                ),
              ]),
            ],
          );
      expect(knight(pierces: true).carriesEffect, isTrue);
      expect(price(knight(pierces: true)), closeTo(79.25, 1e-9));
      expect(knight(pierces: false).carriesEffect, isFalse);
      expect(price(knight(pierces: false)), closeTo(73.25, 1e-9));
    });

    test('le prix de base lit ses poids dans les regles (B205)', () {
      final json = jsonDecode(
        File('assets/data/encounters.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      json['price'] = {'hpDivisor': 2, 'hitWeight': 1, 'effectPrice': 10};
      final custom = EncounterRulesData.fromJson(json);

      // 28/2 + 1 x 5 x 1,1 + 10.
      expect(
        EncounterSystem.basePrice(
          custom,
          withIntents([attackIntent(5), stealIntent()]),
        ),
        closeTo(29.5, 1e-9),
      );
    });

    test('un ennemi qui porte un effet paie 6, une fois', () {
      // 28/4 + 5 x 5 x 1,1 + 6.
      expect(
        price(withIntents([attackIntent(5), stealIntent()])),
        closeTo(40.5, 1e-9),
      );
      expect(
        price(withIntents([attackIntent(5), stealIntent(), poisonIntent()])),
        closeTo(40.5, 1e-9),
      );
    });

    test('un coup multiple paie son coup, pas son total (B54)', () {
      expect(
        price(withIntents([multiHitIntent(3, 3)])),
        closeTo(7 + 5 * 3 * 1.1, 1e-9),
      );
    });

    test('la Puissance et l Armure ne paient rien', () {
      final plain = withIntents([attackIntent(5)], id: 'orc');
      final buffed = withIntents(
        [attackIntent(5), guardIntent(5), mightIntent(1)],
        id: 'orc',
      );
      expect(buffed.carriesEffect, isFalse);
      expect(price(buffed), closeTo(price(plain), 0.001));
    });

    test('le prix d un effet ne suit pas l acte, la place le divise', () {
      double gap(double place) {
        double at(List<EnemyIntent> intents) =>
            EncounterSystem.basePrice(
              rules,
              withIntents(intents, place: place),
            );
        return at([attackIntent(5), stealIntent()]) - at([attackIntent(5)]);
      }

      expect(gap(1.0), closeTo(6.0, 0.001));
      expect(gap(0.5), closeTo(3.0, 0.001));
    });

    test('carriesEffect : une ligne priced ; des quatre ennemis d aujourd hui, le Gobelin et le Squelette', () async {
      expect(withIntents([attackIntent(1), poisonIntent()]).carriesEffect, isTrue);
      expect(withIntents([attackIntent(5)]).carriesEffect, isFalse);

      final registry = await loadGameDataRegistry(rootBundle);
      for (final id in ['slime', 'gobelin', 'squelette', 'orc']) {
        expect(
          registry.enemies.firstWhere((enemy) => enemy.id == id).carriesEffect,
          id == 'gobelin' || id == 'squelette' ? isTrue : isFalse,
          reason: id,
        );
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

    test('prix : 45 propre, 62,75 avec ses deux invoques ; 45 sans '
        'invocation resolue', () {
      expect(price(summonerTest), closeTo(62.75, 1e-9));
      expect(price(summonerSansLien), closeTo(45, 1e-9));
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
