import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';

/// La courbe d'XP (spec P-43 E3, §3.2, §8 ; D24, D58, D67), remise sur le
/// budget par la vague 7 (A27).
void main() {
  const d67 = [
    115, 200, 310, 480, 590, 775, 955, 1100, //
    1040, 1185, 1370, 1370, 1300, 1375, 1015,
  ];

  /// La table livree : 115 x B(a) / 28, aux 5 pres (A27).
  const shipped = [
    115, 250, 500, 725, 1140, 1295, 1520, 1745, //
    1970, 2195, 2425, 2650, 2875, 3100, 3325,
  ];

  EncounterRulesData rules() => EncounterRulesData.fromJson(
        jsonDecode(File('assets/data/encounters.json').readAsStringSync())
            as Map<String, dynamic>,
      );

  Matcher refused() => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('xpPerLevelByAct'),
        ),
      );

  test('la table d XP : 115 a l acte 1, et au-dela de l acte 15 elle suit le '
      'budget, 3 551 a l acte 16', () {
    final json = jsonDecode(File('assets/data/xp_curve.json').readAsStringSync())
        as Map<String, dynamic>;
    final shippedRules = rules();
    final curve = XpCurveData.fromJson(json, budgetAt: shippedRules.budgetAt);

    expect(curve.xpPerLevelByAct, shipped);
    expect(curve.thresholdFor(1), 115);
    expect(curve.thresholdFor(15), 3325);
    expect(curve.thresholdFor(16), 3551);
    expect(curve.thresholdFor(21), 4680);
    expect(curve.thresholdFor(0), 115);
  });

  test('un budget recalibre deplace la table au-dela de l acte 15', () {
    final curve = XpCurveData.fromJson(
      {'xpPerLevelByAct': shipped},
      budgetAt: (act) => act * 100.0,
    );

    expect(curve.thresholdFor(15), 3325);
    expect(curve.thresholdFor(30), 6650);
  });

  test('lit la table par acte : 115 a l acte 1, 1015 a l acte 15', () {
    final curve = XpCurveData.fromJson({'xpPerLevelByAct': d67});

    expect(curve.xpPerLevelByAct, d67);
    expect(curve.thresholdFor(1), 115);
    expect(curve.thresholdFor(15), 1015);
  });

  test('au-dela de la table, la derniere valeur ; en dessous de l acte 1, '
      'la premiere', () {
    final curve = XpCurveData.fromJson({'xpPerLevelByAct': d67});

    expect(curve.thresholdFor(16), 1015);
    expect(curve.thresholdFor(40), 1015);
    expect(curve.thresholdFor(0), 115);
  });

  test('refuse une table absente ou vide', () {
    expect(() => XpCurveData.fromJson(const {}), refused());
    expect(
      () => XpCurveData.fromJson(const {'xpPerLevelByAct': []}),
      refused(),
    );
  });

  test('refuse un palier nul ou negatif : gainXp bouclerait sans fin', () {
    for (final bad in [0, -5]) {
      expect(
        () => XpCurveData.fromJson({
          'xpPerLevelByAct': [115, bad],
        }),
        refused(),
        reason: '$bad',
      );
    }
  });

  test('refuse un palier non entier', () {
    for (final bad in <Object?>[115.5, '115', null]) {
      expect(
        () => XpCurveData.fromJson({
          'xpPerLevelByAct': [bad],
        }),
        refused(),
        reason: '$bad',
      );
    }
  });
}
