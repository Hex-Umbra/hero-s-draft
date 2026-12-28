import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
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

import 'unit/boss_fixtures.dart';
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
      combatController.initializeCombat(10, null, [slimeData, bossTest]);
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isTrue);

      // Case 3: Node type is boss, level is 9 (not multiple of 10)
      // Since node type is MapNodeType.boss, isBoss should be true.
      combatController.initializeCombat(9, MapNodeType.boss, [slimeData, bossTest]);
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

  // Le moteur des rencontres (vague 7, lot 2, C3 a C5, C11 a C19 ; biomes,
  // vague 1) : les places, un tier voulu et un ennemi par place, la force de
  // chacun, puis la recompense.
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
    EncounterRulesData? custom,
    String? location,
  }) =>
      EncounterSystem.compose(
        rules: custom ?? rules,
        pool: pool,
        stage: stageAt(custom ?? rules, act),
        isBoss: type == MapNodeType.boss,
        isElite: type == MapNodeType.elite,
        location: location,
        random: random,
      );

  /// Des regles dont la boucle, la force, la promotion, les crans et l elite
  /// sont poses ici : une boucle de trois actes, de niveaux 1, 2 et 4, puis 3,
  /// 4 et 6.
  final posed = () {
    final json = shippedEncounterRulesJson(
      loop: {
        'order': ['bois', 'tombes', 'geole'],
      },
    );
    return EncounterRulesData.fromJson({
      ...json,
      'levels': {
        'places': [1, 2, 4],
        'perLoop': 2,
      },
      'tierTable': [
        {'-1': 0.5, '0': 0.5},
        {'0': 0.6, '1': 0.4},
      ],
      'strength': {'level': 2, 'tier': 3, 'act': 0.5, 'divisor': 4},
      'promotion': {'hp': 1.2, 'attack': 1.5},
      'nodeMultipliers': {'normal': 1.1, 'elite': 1.6},
      'attackRatios': {'normal': 0.9, 'elite': 0.7},
      'hpBonus': {...json['hpBonus'] as Map<String, dynamic>, 'ratio': 0.5},
      'champion': {
        ...json['champion'] as Map<String, dynamic>,
        'weight': 1.3,
      },
      'softSteps': {
        'acts': [3, 5, 8],
        'step': 2,
      },
    });
  }();

  /// Le tier sous lequel [share] est tire : le sien, plus les tiers gravis.
  int drawnTier(EncounterShare share) =>
      share.data.tier + share.promotion.tiers;

  /// La force M attendue au tier [tier] de l acte [act], celle de la donnee de
  /// [from] (M22), avant le noeud et le champion.
  double strength(EncounterRulesData from, int act, int tier) {
    final weights = from.strength;
    return (weights.levelWeight * stageAt(from, act).level +
            weights.tierWeight * tier +
            weights.actWeight * act) /
        weights.divisor;
  }

  /// Celle d un boss a l acte [act] (M29).
  double bossStrength(EncounterRulesData from, int act) =>
      (from.boss.levelWeight * stageAt(from, act).level +
          from.boss.actWeight * act) /
      from.boss.divisor;

  group('La force et le nombre (M22, M26, A8, C5)', () {
    // 🔒 M22, M26 : le niveau, le tier sous lequel l ennemi est tire et l acte,
    // chacun a son poids, sur le diviseur ; rien ne s arrondit.
    test('🔒 M suit le niveau, le tier tire et l acte, sans arrondi (M22, M26)',
        () {
      double m(int act, int tier) => EncounterSystem.scale(
            posed,
            [(enemy: slimeData, tier: tier)],
            stage: stageAt(posed, act),
          ).single.coefficient;

      // Au combat, fois 1,1. Acte 2, niveau 2 : (4 + 3 × tier + 1) / 4.
      expect(m(2, 1), closeTo(2 * 1.1, 1e-9));
      expect(m(2, 2), closeTo(2.75 * 1.1, 1e-9));
      // Acte 3, niveau 4 : (8 + 9 + 1,5) / 4.
      expect(m(3, 3), closeTo(4.625 * 1.1, 1e-9));
      // Acte 4, niveau 3, en seconde boucle : (6 + 9 + 2) / 4.
      expect(m(4, 3), closeTo(4.25 * 1.1, 1e-9));
      // Un acte sous 1 se lit comme l acte 1.
      expect(m(0, 1), m(1, 1));
    });

    // 🔒 A8 : l elite garde ses multiplicateurs, en plus de son tier.
    test('🔒 l elite et le champion gardent leurs multiplicateurs (A8)', () {
      final crowned = EncounterSystem.scale(
        posed,
        [(enemy: squeletteData, tier: 4), (enemy: squeletteData, tier: 4)],
        stage: stageAt(posed, 4),
        isElite: true,
        champion: 1,
      );
      // Acte 4, niveau 3, tier 4 : (6 + 12 + 2) / 4 = 5.
      expect(crowned[0].coefficient, closeTo(5 * 1.6, 1e-9));
      expect(crowned[1].coefficient, closeTo(5 * 1.6 * 1.3, 1e-9));
      expect([for (final e in crowned) e.isChampion], [false, true]);
      for (final e in crowned) {
        expect(e.attackRatio, 0.7);
        expect(e.attackCoefficient,
            closeTo(e.coefficient * 0.7 * e.promotion.attack, 1e-9));
      }
    });

    // 🔒 M26 : chaque tier gravi a sa hausse, en plus de M.
    test('🔒 un promu prend la hausse de chaque tier gravi (M26)', () {
      final [promoted, once, natural] = EncounterSystem.scale(
        posed,
        [
          (enemy: slimeData, tier: 3),
          (enemy: squeletteData, tier: 3),
          (enemy: squeletteData, tier: 2),
        ],
        stage: stageAt(posed, 4),
      );
      expect(promoted.promotion.tiers, 2);
      expect(promoted.promotion.hp, closeTo(1.2 * 1.2, 1e-9));
      expect(promoted.promotion.attack, closeTo(1.5 * 1.5, 1e-9));
      expect(once.promotion.tiers, 1);
      expect(once.promotion.hp, closeTo(1.2, 1e-9));
      expect(once.promotion.attack, closeTo(1.5, 1e-9));
      expect(natural.promotion.tiers, 0);
      expect(natural.promotion.hp, 1);
      expect(natural.promotion.attack, 1);

      // La hausse n est pas dans M : le meme tier tire donne le meme M.
      expect(promoted.coefficient, once.coefficient);
      expect(
        promoted.hpCoefficient,
        closeTo((1 + 0.5 * (promoted.coefficient - 1)) * 1.2 * 1.2, 1e-9),
      );
    });

    test('chaque tire d une composition a la force de son tier, le champion '
        'assis au milieu compris, et deux tiers d un meme combat n ont pas le '
        'meme M', () {
      final random = Random(41);
      var sawTwo = false;
      for (final type in [MapNodeType.combat, MapNodeType.elite]) {
        final isElite = type == MapNodeType.elite;
        final node = isElite ? 1.6 : 1.1;
        for (var act = 1; act <= 9; act++) {
          final wanted =
              TierRules.tierSharesAt(posed, stageAt(posed, act), isElite: isElite).keys;
          for (var i = 0; i < 30; i++) {
            final encounter = compose(
              [slimeData, goblinData, squeletteData],
              act: act,
              type: type,
              random: random,
              custom: posed,
            );
            expect(encounter.enemies, isNotEmpty);
            final escorts = <double>{};
            for (final e in encounter.enemies) {
              final tier = drawnTier(e);
              expect(wanted, contains(tier), reason: '$type acte $act');
              expect(
                e.coefficient,
                closeTo(
                  strength(posed, act, tier) * node * (e.isChampion ? 1.3 : 1),
                  1e-9,
                ),
                reason: '$type acte $act',
              );
              if (!e.isChampion) escorts.add(e.coefficient);
            }
            sawTwo |= escorts.length > 1;
          }
        }
      }
      expect(sawTwo, isTrue);
    });

    test('le nombre de places est le premier tirage de la graine', () {
      for (var seed = 0; seed < 50; seed++) {
        for (final type in [MapNodeType.combat, MapNodeType.elite]) {
          final range = EncounterSystem.placeRange(rules, 12);
          expect(
            compose([slimeData, squeletteData],
                    act: 12, type: type, random: Random(seed))
                .places,
            range.min + Random(seed).nextInt(range.max - range.min + 1),
            reason: '$type graine $seed',
          );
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

  group('Les tiers (M11, M14, M19, K2, K3)', () {
    test('la composition tire au lieu de l acte, selon la table, et un tier '
        'plus haut a l elite', () {
      EnemyData native(String id, int tier, String location) => EnemyData(
            id: id,
            maxHp: 10,
            baseDamage: 2,
            spritePath: '',
            tier: tier,
            locations: [location],
            intents: [attackIntent(2)],
          );
      final pool = [
        native('loup', 1, 'bois'),
        native('ours', 2, 'bois'),
        native('cerf', 3, 'bois'),
        native('goule', 1, 'tombes'),
        native('spectre', 2, 'tombes'),
      ];

      // Acte 2, niveau 2, une place : les tiers 1 et 2 a parts egales, 2 et 3
      // a l elite. En premiere boucle, rien ne vient d ailleurs.
      for (final (type, ids) in [
        (MapNodeType.combat, {'loup', 'ours'}),
        (MapNodeType.elite, {'ours', 'cerf'}),
      ]) {
        final random = Random(1);
        final counts = <String, int>{};
        for (var i = 0; i < 1000; i++) {
          final drawn = compose(
            pool,
            act: 2,
            type: type,
            location: 'bois',
            random: random,
            custom: posed,
          ).enemies.single;
          expect(drawn.promotion.tiers, 0);
          counts[drawn.data.id] = (counts[drawn.data.id] ?? 0) + 1;
        }
        expect(counts.keys.toSet(), ids, reason: '$type');
        for (final count in counts.values) {
          expect(count / 1000, closeTo(0.5, 0.06), reason: '$type');
        }
      }
    });

    // 🔒 K2, K3 : k lit l acte meme, elite comprise, et le tier naturel d un
    // promu, jamais celui sous lequel il est tire.
    test('🔒 k lit l acte meme et le tier naturel (K2, K3)', () {
      int k(EnemyData data, int act, {int? tier, bool isElite = false}) =>
          EncounterSystem.scale(
            posed,
            [(enemy: data, tier: tier ?? data.tier)],
            stage: stageAt(posed, act),
            isElite: isElite,
          ).single.softSteps;

      // Les crans aux actes 3, 5 et 8, de 2 chacun.
      for (final isElite in [false, true]) {
        expect(k(slimeData, 2, isElite: isElite), 0, reason: 'pas d avance');
        expect(k(slimeData, 3, isElite: isElite), 2);
        expect(k(slimeData, 5, isElite: isElite), 4);
        expect(k(slimeData, 8, isElite: isElite), 6);
        expect(k(squeletteData, 3, isElite: isElite), 0);
        expect(k(squeletteData, 5, isElite: isElite), 2);
        expect(k(squeletteData, 1, isElite: isElite), 0, reason: 'au moins 0');
        // Promu au tier 4, il garde le k de son tier 1.
        expect(k(slimeData, 5, tier: 4, isElite: isElite), 4);
      }

      // La composition le pose, promu ou non.
      final random = Random(43);
      var sawPromoted = false;
      for (final type in [MapNodeType.combat, MapNodeType.elite]) {
        for (final act in [2, 3, 5, 8]) {
          for (final e in compose(
            [slimeData, squeletteData],
            act: act,
            type: type,
            random: random,
            custom: posed,
          ).enemies) {
            expect(e.softSteps, k(e.data, act), reason: '$type acte $act');
            sawPromoted |= e.promotion.tiers > 0;
          }
        }
      }
      expect(sawPromoted, isTrue);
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
    test('les PV d un tire sont ceux du fichier fois M et la hausse de ses '
        'tiers, ceux du champion fois son poids en plus', () {
      final random = Random(47);
      for (final type in [MapNodeType.combat, MapNodeType.elite]) {
        final node = type == MapNodeType.elite ? 1.6 : 1.1;
        for (var i = 0; i < 20; i++) {
          for (final drawn in compose(
            [slimeData],
            act: 4,
            type: type,
            random: random,
            custom: posed,
          ).enemies) {
            final tier = drawnTier(drawn);
            expect(tier, greaterThan(1), reason: 'le plancher est au tier 3');
            final m = strength(posed, 4, tier) *
                node *
                (drawn.isChampion ? 1.3 : 1);
            expect(
              CombatController.scaledShare(drawn, families: posed.families)
                  .stats
                  .maxPv,
              // Le ratio de PV bonus pose, 0,5 (B228).
              (slimeData.maxHp * (1 + 0.5 * (m - 1)) * pow(1.2, tier - 1))
                  .round(),
              reason: '$type tier $tier',
            );
          }
        }
      }
    });

    test('l XP d une composition vaut la recompense du noeud, a un pres par '
        'ennemi, plateau, reserve et promus compris', () {
      final random = Random(5);
      var sawReserve = false;
      var sawPromoted = false;
      for (final type in [
        MapNodeType.combat,
        MapNodeType.elite,
        MapNodeType.boss,
      ]) {
        final isBoss = type == MapNodeType.boss;
        final isElite = type == MapNodeType.elite;
        for (final act in [1, 4, 6, 12, 21, 30]) {
          final encounter = compose(
            [
              ratData,
              slimeData,
              goblinData,
              squeletteData,
              summonerTest,
              bossTest,
            ],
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
          sawPromoted |= enemies.any((e) => e.promotion.tiers > 0);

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
      expect(sawPromoted, isTrue);
    });

    test('la recompense se partage au prorata des M, le champion a son poids, '
        'la hausse d un promu hors du partage (L26)', () {
      // Le meme tier tire, donc le meme M ; deux tiers gravis contre un.
      final scaled = EncounterSystem.scale(
        posed,
        [(enemy: slimeData, tier: 3), (enemy: squeletteData, tier: 3)],
        stage: stageAt(posed, 4),
        isElite: true,
        champion: 1,
      );
      final reward = EncounterSystem.nodeReward(posed, 4, isElite: true);
      final xp = reward * posed.reward.xpRate;
      final gold = reward * posed.reward.goldRate;
      expect([for (final e in scaled) e.promotion.tiers], [2, 1]);
      expect([for (final e in scaled) e.xp],
          [(xp / 2.3).round(), (xp * 1.3 / 2.3).round()]);
      expect([for (final e in scaled) e.gold],
          [(gold / 2.3).round(), (gold * 1.3 / 2.3).round()]);
    });

    test('la recompense a son propre noeud : doubler le M de l elite ne change '
        'ni la sienne, ni le boss', () {
      final json = shippedEncounterRulesJson();
      final nodes = json['nodeMultipliers'] as Map<String, dynamic>;
      nodes['elite'] = (nodes['elite'] as num) * 2;
      final heavy = EncounterRulesData.fromJson(json);

      EncounterShare elite(EncounterRulesData custom) =>
          EncounterSystem.alone(custom, slimeData, stage: stageAt(custom, 5), isElite: true);
      Encounter boss(EncounterRulesData custom) =>
          compose([bossTest], act: 5, type: MapNodeType.boss, custom: custom);

      expect(elite(heavy).coefficient,
          closeTo(2 * elite(rules).coefficient, 1e-9));
      final base = rules.rewardAt(5);
      final multipliers = rules.reward.nodeMultipliers;
      for (final custom in [rules, heavy]) {
        expect(elite(custom).xp, (base * multipliers.elite).round());
        expect(elite(custom).gold,
            (base * multipliers.elite * rules.reward.goldRate).round());
        final node = boss(custom);
        final share = node.enemies.single;
        expect(node.reward, base * multipliers.boss);
        expect(share.coefficient, closeTo(bossStrength(rules, 5), 1e-9));
        expect(share.xp, node.reward.round());
        expect(share.gold, (node.reward * rules.reward.goldRate).round());
      }
    });

    test('le Gobelin seul de l acte 1 est celui du fichier, et prend toute la '
        'recompense du noeud : 28 XP', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final gobelin =
          registry.enemies.firstWhere((enemy) => enemy.id == 'gobelin');

      final alone = EncounterSystem.alone(rules, gobelin, stage: stageAt(rules, 1));
      expect(alone.coefficient, closeTo(1, 1e-9));
      expect(alone.promotion.tiers, 0);
      expect(alone.softSteps, 0);
      expect(alone.xp, 28);
      expect(alone.gold, 7);
      expect(alone.isChampion, isFalse);

      final instance =
          CombatController.scaledShare(alone, families: rules.families);
      expect(instance.stats.maxPv, gobelin.maxHp);
      expect(instance.stats.might, gobelin.baseDamage);
      for (final intent in gobelin.intents) {
        expect(
          [
            for (final e in instance.effectiveIntentOf(intent).effects)
              (e.effect.value, e.effect.duration),
          ],
          [for (final e in intent.effects) (e.effect.value, e.effect.duration)],
        );
      }
    });

    test('le seul d un noeud prend le tier effectif de l acte : le plancher, '
        'que l elite ne monte pas, ou le sien (L18, L24, M32)', () {
      final giant = EnemyData(
        id: 'geant',
        maxHp: 40,
        baseDamage: 6,
        spritePath: '',
        tier: 5,
        intents: [attackIntent(6)],
      );
      // Acte 4, niveau 3 : le combat tire les tiers 3 et 4.
      for (final (isElite, node) in [(false, 1.1), (true, 1.6)]) {
        final raised =
            EncounterSystem.alone(posed, slimeData, stage: stageAt(posed, 4), isElite: isElite);
        expect(drawnTier(raised), 3);
        expect(raised.coefficient, closeTo(4.25 * node, 1e-9));
        expect(raised.promotion.hp, closeTo(1.2 * 1.2, 1e-9));
        expect(raised.isChampion, isFalse);
        expect(
          raised.xp,
          EncounterSystem.nodeReward(posed, 4, isElite: isElite).round(),
        );

        final natural =
            EncounterSystem.alone(posed, giant, stage: stageAt(posed, 4), isElite: isElite);
        expect(natural.promotion.tiers, 0);
        // (6 + 15 + 2) / 4.
        expect(natural.coefficient, closeTo(5.75 * node, 1e-9));
      }
    });

    test('un invoque prend le M et la promotion de son invocateur, champion '
        'd elite ou non', () {
      // L invocateur de test est du tier 2 : le plateau de l acte 6 n en tient
      // qu un, le champion de l elite.
      for (final (type, act) in [
        (MapNodeType.elite, 6),
        (MapNodeType.combat, 7),
      ]) {
        final combat = container().read(combatProvider.notifier);
        combat.initializeCombat(1, type, [summonerTest], act: act);
        final summoner = combat.currentState.enemies.first;
        final tier = summoner.data.tier + summoner.promotion.tiers;
        final multiplier = type == MapNodeType.elite
            ? rules.nodeMultipliers.elite * rules.championWeight
            : rules.nodeMultipliers.normal;
        expect(summoner.isChampion, type == MapNodeType.elite);
        expect(
          summoner.coefficient,
          closeTo(strength(rules, act, tier) * multiplier, 1e-9),
          reason: '$type',
        );
        expect(combat.summon(summoner.id), isTrue);
        final summoned = combat.currentState.enemies
            .firstWhere((e) => e.summonerId == summoner.id);
        expect(summoned.coefficient, summoner.coefficient, reason: '$type');
        expect(summoned.promotion, same(summoner.promotion), reason: '$type');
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
      // Le meme tirage, sans le champion : un seul tier, qui repond a tout tier
      // voulu, celui de l elite compris ; le champion se tire apres les ennemis.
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
            [ratData, slimeData, goblinData, bossTest],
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
    test('le boss seul, a sa propre force (M29), et toute la recompense du '
        'noeud', () {
      final random = Random(19);
      for (final act in [1, 4, 10]) {
        final encounter = compose(
          [slimeData, goblinData, squeletteData, bossTest],
          act: act,
          type: MapNodeType.boss,
          random: random,
        );
        final boss = encounter.enemies.single;
        expect(encounter.places, 1);
        expect(encounter.reward, rules.rewardAt(act) * 2);
        expect(boss.coefficient, closeTo(bossStrength(rules, act), 1e-9),
            reason: 'acte $act');
        expect(boss.promotion.tiers, 0);
        expect(boss.xp, encounter.reward.round());
      }
    });

    test('un id en boss_ n est pas un boss : il se tire au combat, et jamais '
        'au noeud de boss', () {
      final named = EnemyData(
        id: 'boss_liche',
        maxHp: 300,
        baseDamage: 20,
        spritePath: '',
        intents: [attackIntent(20)],
      );
      final pool = [named, bossTest];
      final random = Random(29);
      for (var i = 0; i < 30; i++) {
        expect(
          compose(pool, random: random).enemies.single.data.id,
          'boss_liche',
        );
        expect(
          compose(pool, type: MapNodeType.boss, random: random)
              .enemies
              .single
              .data
              .id,
          bossTest.id,
        );
      }
    });
  });

  group('L instance (A12, C3, C13, K2)', () {
    test('m, k, le champion, l XP et l or survivent a copyWith', () {
      final enemy = CombatController.scaledEnemy(
        slimeTest,
        families: rules.families,
        coefficient: 2.5,
        softSteps: 2,
        isChampion: true,
        xpReward: 101,
        goldReward: 26,
      );
      expect(enemy.stats.maxPv, 45); // 18 x 2,5
      expect(enemy.stats.might, 10); // 4 x 2,5

      void expectKept(EnemyInstance e) {
        expect(e.coefficient, 2.5);
        expect(e.softSteps, 2);
        expect(e.isChampion, isTrue);
        expect(e.xpReward, 101);
        expect(e.goldReward, 26);
      }

      expectKept(enemy.copyWith(loot: 3));

      final plain =
          CombatController.scaledEnemy(slimeTest, families: rules.families);
      expect(plain.coefficient, 1);
      expect(plain.softSteps, 0);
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
      final reward = EncounterSystem.nodeReward(rules, 6, isElite: true);
      for (final e in all) {
        // Le M de son tier a l elite de l acte 6, fois le poids au champion. Un
        // gobelin seul de son tier y est toujours promu.
        expect(e.promotion.tiers, greaterThan(0));
        expect(
          e.coefficient,
          closeTo(
            strength(rules, 6, e.data.tier + e.promotion.tiers) *
                rules.nodeMultipliers.elite *
                (e.isChampion ? rules.championWeight : 1),
            1e-9,
          ),
        );
        expect(
          e.stats.maxPv,
          (28 * e.coefficient * e.promotion.hp).round(),
        );
        expect(
          e.softSteps,
          rules.softSteps.acts.where((act) => act <= 6).length *
              rules.softSteps.step,
        );
        expect(
          e.xpReward,
          closeTo(reward * e.coefficient / total, 0.5 + 1e-9),
        );
        expect(
          e.goldReward,
          closeTo(
            reward * rules.reward.goldRate * e.coefficient / total,
            0.5 + 1e-9,
          ),
        );
        expect(e.stats.level, 1, reason: 'plus de niveau d ennemi');
        expect(e.isElite, isTrue, reason: 'le rang du noeud');
      }
      expect(
        state.scale,
        CombatScale(stage: stageAt(rules, 6), isElite: true),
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
      double vitality(double m, double ratio) =>
          EnemyInstance.hpCoefficientOf(m, ratio, 1, EnemyPromotion.none);
      expect(vitality(1, 0.7), 1);
      expect(vitality(7, 0.7), closeTo(5.2, 1e-9));
      expect(vitality(7, 1), 7, reason: 'a 1, les PV suivent m entier');

      // A l acte 4, la brute du tier 1 est promue : sa hausse s y ajoute.
      final drawn = EncounterSystem.alone(rules, brute, stage: stageAt(rules, 4));
      final m = drawn.coefficient;
      final raise = drawn.promotion;
      expect(drawn.hpCoefficient, closeTo(m * raise.hp, 1e-9));
      final enemy =
          CombatController.scaledShare(drawn, families: rules.families);
      expect(enemy.stats.maxPv, (30 * m * raise.hp).round());
      expect(enemy.stats.might, (5 * m * raise.attack).round());
      expect(enemy.hpBonusRatio, 1);
      expect(
        enemy.copyWith(coefficient: 3).hpCoefficient,
        closeTo(3 * raise.hp, 1e-9),
        reason: 'le ratio suit un m reecrit',
      );
    });
  });

  group('Le ratio d attaque (B226)', () {
    test('a l elite, chaque ennemi prend 0,8 x m en attaque ; au combat, m '
        'entier, la hausse d un promu en plus', () {
      final random = Random(31);
      for (final (type, ratio) in [
        (MapNodeType.combat, 1.0),
        (MapNodeType.elite, 0.8),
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
              closeTo(e.coefficient * ratio * e.promotion.attack, 1e-9),
              reason: '$type acte $act',
            );
          }
        }
      }
    });

    test('l elite seule de l acte 4 : PV a m, degats et Puissance de frappe a '
        '0,8 x m, le Feu et le Poison a racine de m (B227), sans la hausse du '
        'promu (M26)', () {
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
      final drawn = EncounterSystem.alone(rules, burner, stage: stageAt(rules, 4), isElite: true);
      final m = drawn.coefficient;
      final raise = drawn.promotion.attack;
      expect(drawn.attackCoefficient, closeTo(0.8 * m * raise, 1e-9));

      final enemy =
          CombatController.scaledShare(drawn, families: rules.families);
      expect(enemy.stats.maxPv, (18 * drawn.hpCoefficient).round());
      expect(enemy.stats.might, (3 * 0.8 * m * raise).round());
      List<int> shown(EnemyIntent intent) => [
            for (final e in enemy.copyWith(currentIntent: intent)
                .effectiveIntent!
                .effects)
              e.effect.value,
          ];
      expect(shown(burner.intents[0]),
          [(3 * 0.8 * m * raise).round(), (1 * sqrt(m)).round()]);
      expect(shown(burner.intents[1]),
          [(3 * 0.8 * m * raise).round(), (2 * sqrt(m)).round()]);
      expect(enemy.attackCoefficient, closeTo(0.8 * m * raise, 1e-9));
      expect(
        enemy.copyWith(coefficient: 2).attackCoefficient,
        closeTo(1.6 * raise, 1e-9),
        reason: 'le ratio suit un m reecrit',
      );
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
          expect(
            e.attackCoefficient,
            closeTo(e.coefficient * ratio * e.promotion.attack, 1e-9),
          );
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

    test('chaque tier livre sort a son tier des le premier acte qui le veut, '
        'au combat comme a l elite, jamais avant ; chaque composition remplit '
        'ses places', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final pool = registry.enemies;
      final top = pool
          .where(EncounterSystem.isDrawable)
          .fold(0, (top, e) => max(top, e.tier));

      for (final type in [MapNodeType.combat, MapNodeType.elite]) {
        final isElite = type == MapNodeType.elite;
        for (var tier = 1; tier <= top; tier++) {
          bool wants(int act) =>
              TierRules.tierSharesAt(rules, stageAt(rules, act), isElite: isElite)
                  .containsKey(tier);
          final opening =
              [for (var act = 1; act <= 25; act++) act].where(wants).firstOrNull;
          // L elite ne veut jamais du tier 1 (M28).
          if (opening == null) {
            expect((isElite, tier), (true, 1));
            continue;
          }

          for (var act = max(1, opening - 1); act <= opening; act++) {
            var native = 0;
            for (var seed = 0; seed < 300; seed++) {
              final encounter =
                  compose(pool, act: act, type: type, random: Random(seed));
              expect(placesOf(encounter), encounter.places,
                  reason: 'tier $tier $type acte $act graine $seed');
              native += encounter.enemies
                  .where((e) => e.data.tier == tier && e.promotion.tiers == 0)
                  .length;
            }
            expect(native, act < opening ? 0 : greaterThan(0),
                reason: 'tier $tier $type acte $act');
          }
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
              [ratData, slimeData, goblinData, bossTest],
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
