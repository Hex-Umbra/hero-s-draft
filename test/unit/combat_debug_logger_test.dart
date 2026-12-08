import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/combat_debug_logger.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';

void main() {
  group('CombatDebugLogger Unit Tests', () {
    test('logCombatInitialization ecrit le m de l acte, la recompense, les '
        'places, et le tier, m, k, XP et or de chaque ennemi', () {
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
            coefficient: 2.2,
            reward: 472.5,
            places: 3,
            enemies: [
              EncounterShare(
                data: mockEnemy,
                coefficient: 8.25,
                attackRatio: 0.8,
                hpBonusRatio: 0.7,
                openTierSteps: 1,
                isChampion: true,
                xp: 473,
                gold: 123,
              ),
            ],
          ),
        );
      }, returnsNormally);

      final log = printed.toString();
      expect(log, contains('m 2.20 · recompense 472.5 · places 3'));
      expect(log, contains('Test Enemy (Tier 2) champion'));
      expect(log,
          contains('m 8.250, attaque 6.600, pv 6.075, k 1, xp 473, or 123'));
      expect(log, isNot(contains('budget')));
      expect(log, isNot(contains('part ')));
      expect(log, isNot(contains('Level')));
      expect(log, isNot(contains('PlayerPower')));
    });

    test('logCombatInitialization executes with null nodeType without errors', () {
      expect(() {
        CombatDebugLogger.logCombatInitialization(
          act: 1,
          nodeType: null,
          encounter: const Encounter(
            coefficient: 1,
            reward: 28,
            places: 1,
            enemies: [],
          ),
        );
      }, returnsNormally);
    });
  });
}
