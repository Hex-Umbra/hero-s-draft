import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/effect_icon_table.dart';

void main() {
  group('EffectIconTable.fromJson', () {
    test('une cle hors des sortes est refusee, nommee, apply_status nu compris',
        () {
      for (final key in ['apply_status', 'status:Weakness', 'poison', 'target:self']) {
        expect(
          () => EffectIconTable.fromJson({
            key: {'icon': 'hardware_rounded', 'color': 'redAccent'},
          }),
          throwsA(
            isA<FormatException>().having((e) => e.message, 'message', contains(key)),
          ),
          reason: key,
        );
      }
    });

    test('une valeur sans icon ou color, vide, ou a une cle de plus est refusee',
        () {
      final bad = <Object?>[
        {'color': 'redAccent'},
        {'icon': 'hardware_rounded'},
        {'icon': '', 'color': 'redAccent'},
        {'icon': 'hardware_rounded', 'color': 'redAccent', 'size': 3},
      ];
      for (final value in bad) {
        expect(
          () => EffectIconTable.fromJson({'damage': value}),
          throwsA(
            isA<FormatException>().having((e) => e.message, 'message', contains('damage')),
          ),
          reason: '$value',
        );
      }
    });
  });
}
