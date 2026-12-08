import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';

import 'xp_curve_fixtures.dart';

/// La courbe d'XP (spec P-43 E3, §3.2, §8 ; D24, D58, D67), remise sur la
/// recompense par la vague 7 (A27).
void main() {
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

  test('la table d XP au-dela de l acte 15 suit la recompense : 115 a l acte 1 '
      'et 3 551 a l acte 16', () {
    final json = jsonDecode(File('assets/data/xp_curve.json').readAsStringSync())
        as Map<String, dynamic>;
    final shippedRules = rules();
    final curve = XpCurveData.fromJson(json, rewardAt: shippedRules.rewardAt);

    expect(curve.xpPerLevelByAct, shipped);
    expect(curve.thresholdFor(1), 115);
    expect(curve.thresholdFor(15), 3325);
    expect(curve.thresholdFor(16), 3551);
    expect(curve.thresholdFor(21), 4680);
    expect(curve.thresholdFor(0), 115);
  });

  test('une recompense recalibree deplace la table au-dela de l acte 15', () {
    final curve = XpCurveData.fromJson(
      {'xpPerLevelByAct': shipped},
      rewardAt: (act) => act * 100.0,
    );

    expect(curve.thresholdFor(15), 3325);
    expect(curve.thresholdFor(30), 6650);
  });

  test('refuse une table absente ou vide', () {
    expect(() => XpCurveData.fromJson(const {}, rewardAt: flatReward), refused());
    expect(
      () => XpCurveData.fromJson(const {'xpPerLevelByAct': []}, rewardAt: flatReward),
      refused(),
    );
  });

  test('refuse un palier nul ou negatif : gainXp bouclerait sans fin', () {
    for (final bad in [0, -5]) {
      expect(
        () => XpCurveData.fromJson({
          'xpPerLevelByAct': [115, bad],
        }, rewardAt: flatReward),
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
        }, rewardAt: flatReward),
        refused(),
        reason: '$bad',
      );
    }
  });
}
