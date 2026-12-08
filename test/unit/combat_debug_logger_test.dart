import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/combat_debug_logger.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';

void main() {
  group('CombatDebugLogger Unit Tests', () {
    test('logCombatInitialization ecrit le budget, les places, et le tier, m '
        'et k de chaque ennemi (A34)', () {
      // Le journal passe par `debugPrint` : on le capture pour lire ce qu'il
      // ecrit.
      final printed = StringBuffer();
      final original = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) =>
          printed.writeln(message);
      addTearDown(() => debugPrint = original);

      final mockEnemy = EnemyData(
        id: 'test_enemy',
        nameEn: 'Test Enemy',
        nameFr: 'Ennemi Test',
        maxHp: 50,
        baseDamage: 10,
        spritePath: 'enemy.png',
        tier: 2,
      );

      expect(() {
        CombatDebugLogger.logCombatInitialization(
          act: 6,
          nodeType: MapNodeType.elite,
          encounter: Encounter(
            budget: 472.5,
            places: 3,
            enemies: [
              EncounterShare(
                data: mockEnemy,
                share: 472.5,
                coefficient: 7.875,
                attackRatio: 0.8,
                hpBonusRatio: 0.6,
                openTierSteps: 0,
                isChampion: true,
                xp: 473,
                gold: 123,
              ),
            ],
          ),
        );
      }, returnsNormally);

      final log = printed.toString();
      expect(log, contains('budget 472.50 · places 3'));
      expect(log, contains('Test Enemy (Tier 2) champion'));
      expect(log, contains('m 7.875, attaque 6.300, pv 5.125, k 0'));
      expect(log, isNot(contains('Level')));
      expect(log, isNot(contains('PlayerPower')));
    });

    test('logCombatInitialization executes with null nodeType without errors', () {
      expect(() {
        CombatDebugLogger.logCombatInitialization(
          act: 1,
          nodeType: null,
          encounter: const Encounter(budget: 28, places: 1, enemies: []),
        );
      }, returnsNormally);
    });
  });
}
