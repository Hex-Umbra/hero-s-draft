import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

void main() {
  EntityStats fresh() =>
      EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0);

  group('Le journal des traits', () {
    test('traitLog est vide par defaut, copyWith le garde', () {
      final stats = fresh();
      expect(stats.traitLog, isEmpty);
      final logged = stats.copyWith(traitLog: [TraitKind.dodge]);
      expect(logged.traitLog, [TraitKind.dodge]);
      expect(logged.copyWith(currentPv: 5).traitLog, [TraitKind.dodge]);
      expect(() => logged.traitLog.add(TraitKind.riposte),
          throwsUnsupportedError);
    });

    test('clearCombatEffects le vide', () {
      final logged =
          fresh().copyWith(traitLog: [TraitKind.dodge, TraitKind.riposte]);
      expect(logged.clearCombatEffects().traitLog, isEmpty);
    });

    test('toJson ne l ecrit pas, fromJson ne le lit pas', () {
      final logged = fresh().copyWith(traitLog: [TraitKind.dodge]);
      final json = logged.toJson();
      expect(json.keys.where((k) => k.toLowerCase().contains('trait')),
          isEmpty);
      expect(
        EntityStats.fromJson({
          ...json,
          'traitLog': ['dodge'],
        }).traitLog,
        isEmpty,
      );
    });
  });
}
