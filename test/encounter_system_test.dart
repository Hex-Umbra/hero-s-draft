import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';

import 'unit/enemy_phase_helper.dart';
import 'unit/intent_fixtures.dart';
import 'unit/summon_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

    final squeletteData = EnemyData(
      id: 'squelette',
      nameEn: 'Skeleton',
      maxHp: 22,
      baseDamage: 8,
      spritePath: 'skeleton.png',
      tier: 2,
      critChance: 10,
      intents: [attackIntent(8)],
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

    test('calculateCombatRating computes threat score correctly', () {
      // Test rating for simple standard slime at level 1, act 1
      // Enemy Level: playerLevel 1 + (act 1 - 1) * 2 + nodeModifier 0 = 1
      // hpMultiplier = (1.0 + 0.06 * 0) * (1.0 + 0.20 * 0) * 1.0 = 1.0
      // damageMultiplier = (1.0 + 0.04 * 0) * (1.0 + 0.15 * 0) * 1.0 = 1.0
      // hpScale = 18 * 1.0 = 18
      // damageScale = 4 * 1.0 = 4
      // Rating = (tier 1 * 15.0) + (18 / 4.0) + 0 + (4 * 2.0) * (1.0 + 5 / 100) = 15 + 4.5 + 8.4 = 27.9
      final rating = EncounterSystem.calculateCombatRating(
        data: slimeData,
        enemyLevel: 1,
        act: 1,
        isBoss: false,
        isElite: false,
      );
      expect(rating, closeTo(27.9, 0.01));
    });

    test('generateEnemiesForLevel respects budget strictly', () {
      // Given player stats:
      // PlayerPower = 100 + (0 * 10) + (3 * 15) + (0 * 5) = 145
      // ExpectedPower = 145 + (0 * 15) + (0 * 20) = 145
      // BaseBudget = 40 + (0 * 10) + (0 * 25) = 40
      // PowerRatio = 145 / 145 = 1.0
      // PowerModifier = 1.0
      // FinalBudget = 40 * 1.0 * 1.0 = 40
      
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1, // level
        [slimeData, goblinData, squeletteData],
        nodeType: MapNodeType.combat,
        playerLevel: 1,
        act: 1,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
      );

      // Verify that the sum of ratings of all generated enemies is <= 40
      double totalRating = 0;
      for (var enemy in enemies) {
        totalRating += EncounterSystem.calculateCombatRating(
          data: enemy,
          enemyLevel: 1,
          act: 1,
          isBoss: false,
          isElite: false,
        );
      }
      expect(totalRating, lessThanOrEqualTo(40.0));
      expect(enemies, isNotEmpty);
    });

    test('generateEnemiesForLevel caps normal-combat enemy count at getMaxEnemiesForNormalCombat(act)', () {
      // Deliberately huge player stats so the budget alone would fit far more
      // than 1 Slime (CR ~27.9 unscaled) — only the new cap should stop it at 1.
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        List.generate(20, (index) => slimeData),
        nodeType: MapNodeType.combat,
        playerLevel: 1,
        act: 1,
        playerMaxHp: 500,
        playerMight: 20,
        playerMaxMana: 10,
        playerRelicsCount: 10,
        deckFusionRanks: 20,
      );
      expect(enemies.length, EncounterSystem.getMaxEnemiesForNormalCombat(1));
      expect(enemies.length, 1);
    });

    test('generateEnemiesForLevel caps normal-combat enemy count at act 3 (tracks the per-act formula, not just act 1)', () {
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        List.generate(20, (index) => slimeData),
        nodeType: MapNodeType.combat,
        playerLevel: 1,
        act: 3,
        playerMaxHp: 500,
        playerMight: 20,
        playerMaxMana: 10,
        playerRelicsCount: 10,
        deckFusionRanks: 20,
      );
      expect(enemies.length, EncounterSystem.getMaxEnemiesForNormalCombat(3));
      expect(enemies.length, 3);
    });

    test('generateEnemiesForLevel caps elite enemy count at getMaxEnemiesForElite(act)', () {
      // Same oversized budget, but at act 3 (elite cap = 2) and node type elite.
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        List.generate(20, (index) => slimeData),
        nodeType: MapNodeType.elite,
        playerLevel: 1,
        act: 3,
        playerMaxHp: 500,
        playerMight: 20,
        playerMaxMana: 10,
        playerRelicsCount: 10,
        deckFusionRanks: 20,
      );
      expect(enemies.length, EncounterSystem.getMaxEnemiesForElite(3));
      expect(enemies.length, 2);
    });

    test('generateEnemiesForLevel caps boss enemy count at getMaxEnemiesForBoss(act)', () {
      // Same oversized budget, node type boss, act 1 (boss cap = 1).
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        List.generate(20, (index) => slimeData),
        nodeType: MapNodeType.boss,
        playerLevel: 1,
        act: 1,
        playerMaxHp: 500,
        playerMight: 20,
        playerMaxMana: 10,
        playerRelicsCount: 10,
        deckFusionRanks: 20,
      );
      expect(enemies.length, EncounterSystem.getMaxEnemiesForBoss(1));
      expect(enemies.length, 1);
    });

    test('generateEnemiesForLevel excludes tier 2 enemies before act 6', () {
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        [slimeData, goblinData, squeletteData],
        nodeType: MapNodeType.combat,
        playerLevel: 5,
        act: 5,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
      );
      expect(enemies.any((e) => e.tier > 1), isFalse);
    });

    test('generateEnemiesForLevel allows tier 2 enemies starting at act 6', () {
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        [squeletteData],
        nodeType: MapNodeType.combat,
        playerLevel: 5,
        act: 6,
        playerMaxHp: 300,
        playerMight: 0,
        playerMaxMana: 10,
        playerRelicsCount: 10,
      );
      expect(enemies, isNotEmpty);
      expect(enemies.every((e) => e.id == 'squelette'), isTrue);
    });

    test('generateEnemiesForLevel falls back to the full pool if the tier filter would empty it', () {
      // Only a tier-2 enemy is available, but act 1 only unlocks tier 1 —
      // must not crash and must not return an empty list.
      final enemies = EncounterSystem.generateEnemiesForLevel(
        1,
        [squeletteData],
        nodeType: MapNodeType.combat,
        playerLevel: 5,
        act: 1,
        playerMaxHp: 300,
        playerMight: 0,
        playerMaxMana: 10,
        playerRelicsCount: 10,
      );
      expect(enemies, isNotEmpty);
    });

    test('isBoss calculation logic in generateEnemiesForLevel and CombatController', () {
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);

      // Case 1: Node type is combat, level is 10 (multiple of 10)
      // Since node type is explicitly MapNodeType.combat, isBoss should be false.
      combatController.initializeCombat(
        10,
        MapNodeType.combat,
        [slimeData],
        playerLevel: 1,
        act: 1,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
      );
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isFalse);

      // Case 2: Node type is null, level is 10 (multiple of 10)
      // Since node type is null and level is 10, isBoss should be true.
      combatController.initializeCombat(
        10,
        null,
        [slimeData],
        playerLevel: 1,
        act: 1,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
      );
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isTrue);

      // Case 3: Node type is boss, level is 9 (not multiple of 10)
      // Since node type is MapNodeType.boss, isBoss should be true.
      combatController.initializeCombat(
        9,
        MapNodeType.boss,
        [slimeData],
        playerLevel: 1,
        act: 1,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
      );
      expect(combatController.currentState.enemies.isNotEmpty, isTrue);
      expect(combatController.currentState.enemies.every((e) => e.isBoss), isTrue);
    });


    test('CombatController splits active and pending reserve enemies (wave reserve)', () {
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);

      combatController.initializeCombat(
        1,
        MapNodeType.combat,
        List.generate(20, (index) => slimeData), // 20 slimes available
        playerLevel: 1,
        act: 1,
        playerMaxHp: 200,
        playerMight: 10,
        playerMaxMana: 5,
        playerRelicsCount: 5,
      );

      // Active enemies should be max 5
      expect(combatController.currentState.enemies.length, lessThanOrEqualTo(5));
      // Remaining generated enemies should be placed in pendingEnemies
      expect(combatController.currentState.enemies.length + combatController.currentState.pendingEnemies.length, greaterThan(0));
    });

    test('CombatController wave-reserve split still works when the new act-scaled cap allows more than 5 enemies', () {
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);

      // At act 6, normal-combat cap is 6 (getMaxEnemiesForNormalCombat(6) == 6) —
      // with a big enough budget this should generate more than 5 enemies,
      // exercising the existing 5-active/reserve split with the new cap logic.
      combatController.initializeCombat(
        1,
        MapNodeType.combat,
        List.generate(20, (index) => slimeData),
        playerLevel: 1,
        act: 6,
        playerMaxHp: 500,
        playerMight: 20,
        playerMaxMana: 10,
        playerRelicsCount: 10,
        deckFusionRanks: 20,
      );

      expect(combatController.currentState.enemies.length, lessThanOrEqualTo(5));
      expect(combatController.currentState.pendingEnemies, isNotEmpty);
    });

    test('Wave replenishment pulls from reserve when active enemies are defeated', () {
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

  group('Act bracket factor & tier unlock helpers', () {
    test('getHpMultiplier no longer double-counts act — act only moves through the bracket factor', () {
      expect(
        EncounterSystem.getHpMultiplier(enemyLevel: 1, act: 1, isBoss: false, isElite: false),
        closeTo(1.0, 0.0001),
      );
      expect(
        EncounterSystem.getHpMultiplier(enemyLevel: 1, act: 3, isBoss: false, isElite: false),
        closeTo(1.35, 0.0001),
      );
    });

    test('getDamageMultiplier no longer double-counts act — act only moves through the bracket factor', () {
      expect(
        EncounterSystem.getDamageMultiplier(enemyLevel: 1, act: 1, isBoss: false, isElite: false),
        closeTo(1.0, 0.0001),
      );
      expect(
        EncounterSystem.getDamageMultiplier(enemyLevel: 1, act: 3, isBoss: false, isElite: false),
        closeTo(1.25, 0.0001),
      );
    });

    test('getHpMultiplier combines enemy level, act bracket and elite multiplier correctly', () {
      final enemyLevel = EncounterSystem.getEnemyLevel(
        playerLevel: 3,
        isBoss: false,
        isElite: true,
      );
      final result = EncounterSystem.getHpMultiplier(
        enemyLevel: enemyLevel,
        act: 11,
        isBoss: false,
        isElite: true,
      );
      // enemyLevel = 3 + 1 (elite) = 4
      // (1 + 0.06 * 3) * 4.4840334375 (act 11 bracket factor, 2-act bracket) * 1.5 (elite) = 7.936739184375
      expect(result, closeTo(7.936739184375, 0.0001));
    });

    test('getHpActFactor ramps gently within a 2-act bracket then jumps geometrically', () {
      expect(EncounterSystem.getHpActFactor(1), closeTo(1.0, 0.0001));
      expect(EncounterSystem.getHpActFactor(2), closeTo(1.05, 0.0001));
      expect(EncounterSystem.getHpActFactor(3), closeTo(1.35, 0.0001));
      expect(EncounterSystem.getHpActFactor(5), closeTo(1.8225, 0.0001));
      expect(EncounterSystem.getHpActFactor(6), closeTo(1.913625, 0.0001));
      expect(EncounterSystem.getHpActFactor(10), closeTo(3.4875815625, 0.0001));
      expect(EncounterSystem.getHpActFactor(11), closeTo(4.4840334375, 0.0001));
      expect(EncounterSystem.getHpActFactor(15), closeTo(8.1721509398, 0.0001));
    });

    test('getDamageActFactor ramps gently within a 2-act bracket then jumps geometrically', () {
      expect(EncounterSystem.getDamageActFactor(1), closeTo(1.0, 0.0001));
      expect(EncounterSystem.getDamageActFactor(2), closeTo(1.03, 0.0001));
      expect(EncounterSystem.getDamageActFactor(3), closeTo(1.25, 0.0001));
      expect(EncounterSystem.getDamageActFactor(5), closeTo(1.5625, 0.0001));
      expect(EncounterSystem.getDamageActFactor(6), closeTo(1.609375, 0.0001));
      expect(EncounterSystem.getDamageActFactor(10), closeTo(2.5146484375, 0.0001));
      expect(EncounterSystem.getDamageActFactor(11), closeTo(3.0517578125, 0.0001));
      expect(EncounterSystem.getDamageActFactor(15), closeTo(4.7683715820, 0.0001));
    });

    test('getUnlockedTier stays at 1 for acts 1-5, unlocks 2 at act 6, unlocks 3 at act 11, then caps', () {
      expect(EncounterSystem.getUnlockedTier(1), 1);
      expect(EncounterSystem.getUnlockedTier(5), 1);
      expect(EncounterSystem.getUnlockedTier(6), 2);
      expect(EncounterSystem.getUnlockedTier(10), 2);
      expect(EncounterSystem.getUnlockedTier(11), 3);
      expect(EncounterSystem.getUnlockedTier(15), 3);
      expect(EncounterSystem.getUnlockedTier(16), 3);
      expect(EncounterSystem.getUnlockedTier(100), 3);
    });

    test('getMaxEnemiesForNormalCombat grows by 1 every act, starting at 1, unbounded', () {
      expect(EncounterSystem.getMaxEnemiesForNormalCombat(1), 1);
      expect(EncounterSystem.getMaxEnemiesForNormalCombat(2), 2);
      expect(EncounterSystem.getMaxEnemiesForNormalCombat(5), 5);
      expect(EncounterSystem.getMaxEnemiesForNormalCombat(11), 11);
    });

    test('getMaxEnemiesForElite grows by 1 every 2 acts, starting at 1, unbounded', () {
      expect(EncounterSystem.getMaxEnemiesForElite(1), 1);
      expect(EncounterSystem.getMaxEnemiesForElite(2), 1);
      expect(EncounterSystem.getMaxEnemiesForElite(3), 2);
      expect(EncounterSystem.getMaxEnemiesForElite(5), 3);
      expect(EncounterSystem.getMaxEnemiesForElite(6), 3);
      expect(EncounterSystem.getMaxEnemiesForElite(11), 6);
    });

    test('getMaxEnemiesForBoss grows by 1 every 5 acts, starting at 1, unbounded', () {
      expect(EncounterSystem.getMaxEnemiesForBoss(1), 1);
      expect(EncounterSystem.getMaxEnemiesForBoss(5), 1);
      expect(EncounterSystem.getMaxEnemiesForBoss(6), 2);
      expect(EncounterSystem.getMaxEnemiesForBoss(10), 2);
      expect(EncounterSystem.getMaxEnemiesForBoss(11), 3);
    });

    test('getEnemyLevel depends only on player level and node type, never on act', () {
      expect(
        EncounterSystem.getEnemyLevel(playerLevel: 3, isBoss: false, isElite: false),
        3,
      );
      expect(
        EncounterSystem.getEnemyLevel(playerLevel: 3, isBoss: false, isElite: true),
        4,
      );
      expect(
        EncounterSystem.getEnemyLevel(playerLevel: 3, isBoss: true, isElite: false),
        5,
      );
    });

    test('calculateBudget counts 2 x deckFusionRanks in playerPower and the (act-1)*10 bonus in finalBudget', () {
      final budget = EncounterSystem.calculateBudget(
        playerLevel: 3,
        act: 2,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 2,
        deckFusionRanks: 10,
        isBoss: false,
        isElite: true,
      );

      // playerPower = 100 + (0*10) + (3*15) + (2*5) + 2 x 10 rangs = 175 :
      // dix rangs de fusion pesent 20 (spec P-43 E3, §4.5).
      expect(budget.playerPower, closeTo(175.0, 0.0001));
      // expectedPower = 145 + (3-1)*15 + (2-1)*20 = 195
      expect(budget.expectedPower, closeTo(195.0, 0.0001));
      // baseBudget = 40 + (3-1)*10 + (2-1)*25 = 85
      expect(budget.baseBudget, closeTo(85.0, 0.0001));
      // powerRatio = 175/195, powerModifier = 1 + (powerRatio-1)*0.5
      expect(budget.powerRatio, closeTo(175.0 / 195.0, 0.0001));
      expect(budget.powerModifier, closeTo(0.9487179487179488, 0.0001));
      expect(budget.nodeMultiplier, closeTo(1.5, 0.0001));
      // finalBudget = 85 * 0.9487179487179488 * 1.5 + (2-1)*10 = 130.9615384615385
      expect(budget.finalBudget, closeTo(130.9615384615385, 0.001));
    });

    test('calculateBudget matches the zero-fusion-rank, act-1 baseline used elsewhere', () {
      // Un deck de communes et de signatures : zero rang, donc zero terme de
      // deck, quelle que soit sa taille.
      final budget = EncounterSystem.calculateBudget(
        playerLevel: 1,
        act: 1,
        playerMaxHp: 100,
        playerMight: 0,
        playerMaxMana: 3,
        playerRelicsCount: 0,
        deckFusionRanks: 0,
        isBoss: false,
        isElite: false,
      );
      expect(budget.playerPower, closeTo(145.0, 0.0001));
      expect(budget.expectedPower, closeTo(145.0, 0.0001));
      expect(budget.baseBudget, closeTo(40.0, 0.0001));
      expect(budget.nodeMultiplier, closeTo(1.0, 0.0001));
      expect(budget.finalBudget, closeTo(40.0, 0.0001));
    });
  });

  group('La place, le prix et le plateau (P-05 vague 4)', () {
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

    double price(EnemyData data) => EncounterSystem.calculateCombatRating(
          data: data,
          enemyLevel: 1,
          act: 1,
          isBoss: false,
          isElite: false,
        );

    test('une demi-place coute la moitie du prix : le Rat a 11,65', () {
      expect(price(ratData), closeTo(11.65, 0.01));
      final full = EnemyData(
        id: 'rat',
        maxHp: 8,
        baseDamage: 3,
        spritePath: '',
        critChance: 5,
        place: 1,
        intents: [attackIntent(3)],
      );
      expect(price(full), closeTo(23.3, 0.01));
    });

    test('les quatre ennemis d aujourd hui : leur prix, le Gobelin a 39 avec son larcin, le Squelette a 59,1 avec sa Faiblesse', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      EnemyData shipped(String id) =>
          registry.enemies.firstWhere((enemy) => enemy.id == id);

      expect(price(shipped('slime')), closeTo(27.9, 0.01));
      expect(price(shipped('gobelin')), closeTo(39.0, 0.01));
      expect(price(shipped('squelette')), closeTo(59.1, 0.01));
      expect(price(shipped('orc')), closeTo(75.9, 0.01));
    });

    test(
        'B130 sur les vingt-trois ennemis livres : le prix de la spec 4.7 et de B193, l XP aux 5 du dessous, l or a 5 + XP / 5, l Orc et le Squelette exceptes',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      expect(registry.enemies, hasLength(23));
      const prices = {
        'rat': 11.65,
        'slime_givre': 31.8,
        'slime_braise': 31.8,
        'slime_orage': 33.9,
        'araignee_venimeuse': 29.2,
        'corbeau_charognard': 33.4,
        'kobold_eclaireur': 32.9,
        'gobelin': 39.0,
        'slime': 27.9,
        'squelette': 59.1,
        'orc': 75.9,
        'rat_alpha': 78.5,
        'zombie_enrage': 53.5,
        'loup_ombres': 48.9,
        'voleur_cryptes': 54.2,
        'golem_argile': 63.9,
        'harpie': 54.2,
        // Le tier 3 (B193), l Orc compris plus haut a son prix d aujourd hui.
        'squelette_faucheuse': 82.5,
        'necromancien_novice': 132.0,
        'chevalier_dechu': 81.7,
        'sorciere_marais': 71.2,
        'ogre_bourrin': 89.0,
        'gargouille_animee': 81.8,
      };
      for (final e in registry.enemies) {
        expect(price(e), closeTo(prices[e.id]!, 0.01), reason: e.id);
        if (e.id == 'orc' || e.id == 'squelette') continue;
        expect(e.xp, (price(e) / 5).floor() * 5, reason: e.id);
        expect(e.gold, 5 + e.xp ~/ 5, reason: e.id);
      }
      final orc = registry.enemies.firstWhere((e) => e.id == 'orc');
      expect((orc.xp, orc.gold), (100, 25));
      final squelette = registry.enemies.firstWhere((e) => e.id == 'squelette');
      expect((squelette.xp, squelette.gold), (50, 15));
    });

    test('le Necromancien livre : deux places, 132 avec son Squelette (B191, '
        'B193)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      EnemyData shipped(String id) =>
          registry.enemies.firstWhere((enemy) => enemy.id == id);
      final necro = shipped('necromancien_novice');

      expect(
        EncounterSystem.footprint(necro),
        (places: 2.0, enemies: 2),
      );
      // 72,9 propre (66,9 + 6 pour l invocation), plus un Squelette a 59,1.
      expect(price(necro), closeTo(132.0, 0.01));
      expect(price(necro) - price(shipped('squelette')), closeTo(72.9, 0.01));
      expect((necro.xp, necro.gold), (130, 31));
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

    test('le Voleur et la Harpie de test coutent 54,2', () {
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
      expect(price(voleur), closeTo(54.2, 0.01));
      expect(price(harpie), closeTo(54.2, 0.01));
    });

    test('un coup percant paie un effet : un Chevalier de test a 81,7', () {
      // B193 : 40 PV · 9 dégâts · 15 % ; Taille 9, Armure +12, Frappe
      // perçante 11 ; 75,7 sans effet, l'Armure ne payant rien.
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
      expect(price(knight(pierces: true)), closeTo(81.7, 0.01));
      expect(knight(pierces: false).carriesEffect, isFalse);
      expect(price(knight(pierces: false)), closeTo(75.7, 0.01));
    });

    test('un ennemi qui porte un effet paie 6, une fois', () {
      expect(
        price(withIntents([attackIntent(5), stealIntent()])),
        closeTo(39.0, 0.01),
      );
      expect(
        price(withIntents([attackIntent(5), stealIntent(), poisonIntent()])),
        closeTo(39.0, 0.01),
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
            EncounterSystem.calculateCombatRating(
              data: withIntents(intents, place: place),
              enemyLevel: 1,
              act: 7,
              isBoss: false,
              isElite: true,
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
          for (final enemy in EncounterSystem.generateEnemiesForLevel(
            1,
            [ratData, slimeData],
            nodeType: MapNodeType.combat,
            act: 1,
          ))
            enemy.id,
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
          final cap = switch (type) {
            MapNodeType.boss => EncounterSystem.getMaxEnemiesForBoss(act),
            MapNodeType.elite => EncounterSystem.getMaxEnemiesForElite(act),
            _ => EncounterSystem.getMaxEnemiesForNormalCombat(act),
          };
          for (var i = 0; i < 30; i++) {
            final drawn = EncounterSystem.generateEnemiesForLevel(
              1,
              [ratData, slimeData, goblinData],
              nodeType: type,
              act: act,
              playerMaxHp: 500,
            );
            final places = drawn.fold<double>(0, (sum, e) => sum + e.place);
            expect(places, lessThanOrEqualTo(cap), reason: '$type acte $act');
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

    test('prix : 55,2 propre, 78,5 avec ses deux invoques ; 55,2 sans '
        'invocation resolue', () {
      double price(EnemyData data) => EncounterSystem.calculateCombatRating(
            data: data,
            enemyLevel: 1,
            act: 1,
            isBoss: false,
            isElite: false,
          );

      expect(price(summonerTest), closeTo(78.5, 0.01));
      expect(price(summonerSansLien), closeTo(55.2, 0.01));
    });

    test('composition : un invocateur decompte place + max x place de l '
        'invoque', () {
      final cap = EncounterSystem.getMaxEnemiesForNormalCombat(6);
      var sawSummoner = false;
      for (var i = 0; i < 200; i++) {
        final drawn = EncounterSystem.generateEnemiesForLevel(
          1,
          [summonerTest, slimeTest],
          nodeType: MapNodeType.combat,
          act: 6,
          playerMaxHp: 500,
        );
        final places = drawn.fold<double>(
          0,
          (sum, e) => sum + EncounterSystem.footprint(e).places,
        );
        expect(places, lessThanOrEqualTo(cap));
        sawSummoner |= drawn.any((e) => e.id == summonerTest.id);
      }
      expect(sawSummoner, isTrue);
    });
  });
}
