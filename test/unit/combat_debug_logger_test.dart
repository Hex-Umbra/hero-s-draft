import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/combat_debug_logger.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';

import 'shipped_data.dart';

void main() {
  group('CombatDebugLogger Unit Tests', () {
    test('logCombatInitialization executes with null nodeType without errors', () {
      expect(() {
        CombatDebugLogger.logCombatInitialization(
          rules: shippedEncounterRules(),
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
