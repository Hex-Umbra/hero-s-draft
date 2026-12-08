import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les regles des rencontres (spec P-05 vague 7, A1 a A3, A7 a A9, A17 a A19,
/// A25, A26) : `assets/data/encounters.json` et son modele.
void main() {
  Map<String, dynamic> shipped() =>
      jsonDecode(File('assets/data/encounters.json').readAsStringSync())
          as Map<String, dynamic>;

  EncounterRulesData rules() => EncounterRulesData.fromJson(shipped());

  /// Le JSON livre, une fois [mutate] passe dessus (copie profonde).
  Map<String, dynamic> mutated(void Function(Map<String, dynamic> json) mutate) {
    final json = jsonDecode(jsonEncode(shipped())) as Map<String, dynamic>;
    mutate(json);
    return json;
  }

  void expectRefused(
    void Function(Map<String, dynamic> json) mutate,
    String named,
  ) {
    expect(
      () => EncounterRulesData.fromJson(mutated(mutate)),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(named),
        ),
      ),
      reason: named,
    );
  }

  List<Map<String, dynamic>> families(Map<String, dynamic> json) =>
      (json['families'] as List).cast<Map<String, dynamic>>();

  test('les regles livrees se lisent : budget 28 a l acte 1, 315 a l acte 6, '
      'seuils aux actes 6, 11, 16, 21, soit 315, 590, 865, 1 140', () {
    final r = rules();

    expect([for (var a = 1; a <= 5; a++) r.budgetAt(a)], [28, 61, 122, 176, 278]);
    expect(r.budgetAt(6), 315);
    expect(r.budgetAt(10), 535);
    expect(r.budgetAt(21), 1140);

    expect(r.tierOpeningActs, [6, 11, 16, 21]);
    expect(r.tierThresholdBudgets, [315, 590, 865, 1140]);

    expect(r.nodeMultipliers.normal, 1);
    expect(r.nodeMultipliers.elite, 1.5);
    expect(r.nodeMultipliers.boss, 2);

    expect(r.attackRatios.normal, 1);
    expect(r.attackRatios.elite, 0.8);
    expect(r.attackRatios.boss, 1);

    expect(r.families.dampingExponent, 0.5);
    expect(r.hpBonusRatio, 0.7);

    expect(r.tierShareWeights, {1: 1.0, 2: 1.25, 3: 1.5});
    expect(r.weightCurve.floor, 0.25);
    expect(r.weightCurve.blendFrom, 0.8);
    expect(r.weightCurve.blendSpan, 0.4);
    expect(r.weightCurve.decay, 0.9);
    expect(r.weightCurve.decayAfterActs, 8);
    expect(r.openTierStep, 1);

    expect(r.revenue.xpPerBudget, 1);
    expect(r.revenue.goldPerBudget, 0.26);
  });

  test('les regles livrees se lisent : m 1 a l acte 1, 1,8 a l acte 5, 2,2 a '
      'l acte 6, 4,6 a l acte 11, 31,8 a l acte 25 (C1, C2)', () {
    final r = rules();

    expect(r.coefficient.start, 1);
    expect(r.coefficient.slope, 0.2);
    expect(r.coefficient.slopeFactor, 2);
    const expected = {
      1: 1.0, 2: 1.2, 3: 1.4, 4: 1.6, 5: 1.8, 6: 2.2, 7: 2.6, 10: 3.8, //
      11: 4.6, 15: 7.8, 16: 9.4, 20: 15.8, 21: 19.0, 25: 31.8,
    };
    for (final entry in expected.entries) {
      expect(r.coefficientAt(entry.key), closeTo(entry.value, 1e-9),
          reason: 'acte ${entry.key}');
    }
    expect(r.coefficientAt(0), closeTo(1, 1e-9), reason: 'sous 1 : l acte 1');
    expect(r.coefficientAt(-3), closeTo(1, 1e-9));
  });

  test('au-dela du dernier acte d ouverture, la pente reste la derniere : '
      '35,0 a l acte 26', () {
    final r = rules();

    expect(r.coefficientAt(26), closeTo(35.0, 1e-9));
    expect(r.coefficientAt(30), closeTo(31.8 + 5 * 3.2, 1e-9));
  });

  test('un acte d ouverture recalibre deplace la marche du m', () {
    final moved = EncounterRulesData.fromJson(mutated((json) {
      (json['tiers'] as Map<String, dynamic>)['openingActs'] = [4, 11, 16, 21];
    }));

    expect(moved.coefficientAt(3), closeTo(1.4, 1e-9));
    expect(moved.coefficientAt(4), closeTo(1.8, 1e-9), reason: 'pente 0,4');
    expect(moved.coefficientAt(5), closeTo(2.2, 1e-9));
    expect(moved.coefficientAt(6), closeTo(2.6, 1e-9));
  });

  test('la table de recompense : 28 a l acte 1, 315 a l acte 6, 1 360 a '
      'l acte 25 (C11, C12)', () {
    final r = rules();

    expect([for (var a = 1; a <= 5; a++) r.rewardAt(a)], [28, 61, 122, 176, 278]);
    expect(r.rewardAt(0), 28);
    expect(r.rewardAt(6), 315);
    expect(r.rewardAt(7), 370);
    expect(r.rewardAt(10), 535);
    expect(r.rewardAt(21), 1140);
    expect(r.rewardAt(25), 1360);
    expect(r.rewardAt(26), 1415);

    expect(r.reward.nodeMultipliers.normal, 1);
    expect(r.reward.nodeMultipliers.elite, 1.5);
    expect(r.reward.nodeMultipliers.boss, 2);
    expect(r.reward.xpRate, 1);
    expect(r.reward.goldRate, 0.26);
  });

  test('les places par acte : max = 1 + (a - 1) / 2, min = 1 + (a - 1) / 3 '
      'sous le max (C5)', () {
    final r = rules();
    const expected = [
      [1, 1], [1, 1], [1, 2], [2, 2], [2, 3], [2, 3], [3, 4], [3, 4], [3, 5], //
      [4, 5], [4, 6], [4, 6], [5, 7], [5, 7], [5, 8], [6, 8], [6, 9], [6, 9],
      [7, 10], [7, 10], [7, 11], [8, 11], [8, 12], [8, 12], [9, 13],
    ];

    for (var act = 1; act <= expected.length; act++) {
      expect([r.minPlacesAt(act), r.maxPlacesAt(act)], expected[act - 1],
          reason: 'acte $act');
    }
    expect([r.minPlacesAt(0), r.maxPlacesAt(0)], [1, 1]);
    expect(r.places.maxEvery, 2);
    expect(r.places.minEvery, 3);
  });

  test('les decalages de nœud et les tiers : fondu, vieillissement, k '
      '(C6 a C9)', () {
    final r = rules();

    expect(r.nodeActOffsets.normal, 0);
    expect(r.nodeActOffsets.elite, 3);
    expect(r.nodeActOffsets.boss, 3);
    expect(r.weightCurve.fadeActs, 1);

    // Le fondu : 0 a l ouverture - 1, 0,5 a l ouverture, 1 a l ouverture + 1.
    expect(r.tierFadeAt(1, 1), 1);
    expect(r.tierFadeAt(2, 5), closeTo(0, 1e-9));
    expect(r.tierFadeAt(2, 6), closeTo(0.5, 1e-9));
    expect(r.tierFadeAt(2, 7), closeTo(1, 1e-9));
    expect(r.tierFadeAt(2, 12), closeTo(1, 1e-9));
    expect(r.tierFadeAt(2, 1), closeTo(0, 1e-9));

    // L acte de tier de l elite de l acte 3 : l acte 6, tier 2 a mi-poids.
    final elite3 = 3 + r.nodeActOffsets.elite;
    expect(
      r.tierWeightAt(1, elite3) /
          (r.tierWeightAt(1, elite3) + r.tierWeightAt(2, elite3)),
      closeTo(2 / 3, 1e-9),
    );

    // Les parts de tirage, en pour cent, par acte de tier.
    String shares(int act) {
      final weights = [for (var t = 1; t <= 5; t++) r.tierWeightAt(t, act)];
      final total = weights.reduce((a, b) => a + b);
      return [for (final w in weights) (100 * w / total).round()].join('/');
    }

    expect(shares(1), '100/0/0/0/0');
    expect(shares(5), '100/0/0/0/0');
    expect(shares(7), '50/50/0/0/0');
    expect(shares(10), '47/53/0/0/0');
    expect(shares(11), '35/43/22/0/0');
    expect(shares(15), '22/37/41/0/0');
    expect(shares(16), '17/29/36/18/0');
    expect(shares(21), '9/16/26/33/16');
    expect(shares(25), '8/10/18/30/33');
    expect(r.tierWeightAt(6, 25), 0, reason: 'un tier sans acte d ouverture');

    // Les tiers ouverts, et k.
    expect(
      [for (final a in [1, 5, 6, 11, 16, 21, 30]) r.openTiersAt(a)],
      [1, 1, 2, 3, 4, 5, 5],
    );
    expect(r.openStepsAt(1, 5), 0);
    expect(r.openStepsAt(1, 6), 1);
    expect(r.openStepsAt(1, 3 + 3), 1, reason: 'l elite de l acte 3');
    expect(r.openStepsAt(1, 3), 0, reason: 'le combat de l acte 3');
    expect(r.openStepsAt(1, 25), 4);
    expect(r.openStepsAt(3, 25), 2);
    expect(r.openStepsAt(5, 25), 0);
    expect(r.openStepsAt(5, 1), 0, reason: 'jamais negatif');
  });

  test('le nombre, le champion et le boss livres : 100 de budget par place, '
      'le minimum au tiers du maximum, le champion a 2,5, le boss sur une '
      'place au moins (A5, A11, A12, B218)', () {
    final r = rules();

    expect(r.places.budgetPerPlace, 100);
    expect(r.places.minDivisor, 3);
    expect(r.championWeight, 2.5);
    expect(r.bossMinPlace, 1);
  });

  test('le prix de base livre : PV / 4, 5 fois le plus gros coup, 6 pour un '
      'effet (A10, B205, B58)', () {
    final price = rules().price;

    expect(price.hpDivisor, 4);
    expect(price.hitWeight, 5);
    expect(price.effectPrice, 6);
  });

  test('les familles livrees : A17, A18, A35, A36, B226, B227', () {
    final r = rules();
    const hp = EffectFamily.hp;
    const attack = EffectFamily.attack;
    const damped = EffectFamily.damped;
    const soft = EffectFamily.soft;
    const written = EffectFamily.asWritten;

    expect(r.families.familyOf('damage', null, 'value'), attack);
    expect(r.families.familyOf('damage', null, 'hits'), written);
    expect(r.families.familyOf('damage', null, 'pierce'), written);
    expect(r.families.familyOf('armor', null, 'value'), hp);
    expect(r.families.familyOf('break_armor', null, 'value'), hp);
    expect(r.families.familyOf('apply_status', 'poison', 'value'), damped);
    expect(r.families.familyOf('apply_status', 'poison', 'duration'), written);
    expect(r.families.familyOf('apply_status', 'burn', 'value'), damped);
    expect(r.families.familyOf('apply_status', 'freeze', 'value'), soft);
    expect(r.families.familyOf('apply_status', 'shock', 'value'), soft);
    expect(r.families.familyOf('apply_status', 'might', 'value'), soft);
    expect(r.families.familyOf('apply_status', 'weakness', 'value'), written);
    expect(r.families.familyOf('apply_status', 'weakness', 'duration'), soft);
    expect(r.families.familyOf('apply_status', 'vulnerable', 'value'), written);
    expect(r.families.familyOf('apply_status', 'vulnerable', 'duration'), soft);
    expect(r.families.familyOf('lifesteal', null, 'value'), written);
    expect(r.families.familyOf('steal_gold', null, 'value'), written);
    expect(r.families.familyOf('summon', null, 'value'), written);
    expect(r.families.familyOf('apply_status', 'poison', 'hits'), isNull);
  });

  test('un seuil suit la courbe : un budget recalibre deplace le sien', () {
    final recalibrated = EncounterRulesData.fromJson(mutated((json) {
      (json['budget'] as Map<String, dynamic>)['perAct'] = 60;
    }));

    expect(recalibrated.tierOpeningActs, [6, 11, 16, 21]);
    expect(recalibrated.tierThresholdBudgets, [340, 640, 940, 1240]);
    expect(recalibrated.budgetAt(5), 278, reason: 'les cinq premiers actes');
  });

  test('chaque refus, nomme', () {
    expectRefused((j) => j['inconnue'] = 1, 'inconnue');
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['bonus'] = 1,
      'bonus',
    );
    expectRefused((j) => j.remove('budget'), 'budget');
    expectRefused((j) => j.remove('families'), 'families');

    // Un nombre negatif ou nul la ou il en faut un positif.
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['perAct'] = 0,
      'perAct',
    );
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['firstActs'] = [28, -1],
      'firstActs',
    );
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['firstActs'] = [],
      'firstActs',
    );
    // La courbe ne recule ni ne stagne, et elle reste sous la droite qui la
    // prolonge : 40 + 55 x 5 = 315 a l'acte 6.
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['firstActs'] =
          [28, 61, 61, 176, 278],
      'firstActs',
    );
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['firstActs'] =
          [28, 61, 122, 300, 278],
      'firstActs',
    );
    expectRefused(
      (j) => (j['budget'] as Map<String, dynamic>)['firstActs'] =
          [28, 61, 122, 176, 315],
      'firstActs',
    );
    expectRefused(
      (j) => (j['nodeMultipliers'] as Map<String, dynamic>)['elite'] = -1.5,
      'elite',
    );
    expectRefused((j) => j.remove('attackRatios'), 'attackRatios');
    expectRefused(
      (j) => (j['attackRatios'] as Map<String, dynamic>)['elite'] = 0,
      'attackRatios.elite',
    );
    expectRefused(
      (j) => (j['attackRatios'] as Map<String, dynamic>).remove('boss'),
      'boss',
    );
    expectRefused((j) => j.remove('damping'), 'damping');
    expectRefused((j) => j.remove('hpBonus'), 'hpBonus');
    expectRefused(
      (j) => (j['hpBonus'] as Map<String, dynamic>)['ratio'] = 0,
      'hpBonus.ratio',
    );
    expectRefused(
      (j) => (j['damping'] as Map<String, dynamic>)['exponent'] = 0,
      'damping.exponent',
    );
    expectRefused(
      (j) => (j['damping'] as Map<String, dynamic>)['exposant'] = 0.5,
      'exposant',
    );
    expectRefused(
      (j) => (j['tiers'] as Map<String, dynamic>)['openStep'] = 0,
      'openStep',
    );
    expectRefused(
      (j) => (j['revenue'] as Map<String, dynamic>)['goldPerBudget'] = 0,
      'goldPerBudget',
    );
    expectRefused(
      (j) => (j['revenue'] as Map<String, dynamic>)['xpPerBudget'] = -1,
      'xpPerBudget',
    );
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['weightCurve']
          as Map<String, dynamic>)['floor'] = 0,
      'floor',
    );
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['shareWeights']
          as Map<String, dynamic>)['2'] = -1,
      'shareWeights',
    );

    expectRefused((j) => j.remove('places'), 'places');
    expectRefused((j) => j.remove('champion'), 'champion');
    expectRefused((j) => j.remove('boss'), 'boss');
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['budgetPerPlace'] = 0,
      'budgetPerPlace',
    );
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['minDivisor'] = 1.5,
      'minDivisor',
    );
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['parNoeud'] = 1,
      'parNoeud',
    );
    expectRefused(
      (j) => (j['champion'] as Map<String, dynamic>)['weight'] = -2.5,
      'weight',
    );
    expectRefused(
      (j) => (j['boss'] as Map<String, dynamic>)['minPlace'] = 0,
      'minPlace',
    );
    expectRefused(
      (j) => (j['champion'] as Map<String, dynamic>).remove('reveal'),
      'reveal',
    );
    expectRefused((j) => j.remove('price'), 'price');
    expectRefused(
      (j) => (j['price'] as Map<String, dynamic>)['hpDivisor'] = 0,
      'hpDivisor',
    );
    expectRefused(
      (j) => (j['price'] as Map<String, dynamic>)['hitWeight'] = -5,
      'hitWeight',
    );
    expectRefused(
      (j) => (j['price'] as Map<String, dynamic>)['effectPrice'] = 'six',
      'effectPrice',
    );
    expectRefused(
      (j) => (j['price'] as Map<String, dynamic>)['parPlace'] = 1,
      'parPlace',
    );

    // Le schema sans budget (C1 a C12) : chaque cle neuve, nommee.
    Map<String, dynamic> block(Map<String, dynamic> j, String key) =>
        j[key] as Map<String, dynamic>;
    Map<String, dynamic> tiers(Map<String, dynamic> j) => block(j, 'tiers');
    expectRefused((j) => j.remove('coefficient'), 'coefficient');
    expectRefused((j) => block(j, 'coefficient')['pente'] = 1, 'pente');
    expectRefused((j) => block(j, 'coefficient').remove('start'), 'start');
    expectRefused((j) => block(j, 'coefficient')['start'] = 0, 'start');
    expectRefused((j) => block(j, 'coefficient')['slope'] = -0.2, 'slope');
    expectRefused((j) => block(j, 'coefficient')['slopeFactor'] = 0.5, 'slopeFactor');
    expectRefused((j) => block(j, 'coefficient')['slopeFactor'] = 'deux', 'slopeFactor');
    expectRefused((j) => block(j, 'places').remove('maxEvery'), 'maxEvery');
    expectRefused((j) => block(j, 'places')['maxEvery'] = 0, 'maxEvery');
    expectRefused((j) => block(j, 'places')['minEvery'] = 1.5, 'minEvery');
    expectRefused((j) => block(j, 'places').remove('minEvery'), 'minEvery');
    expectRefused((j) => tiers(j).remove('nodeActOffsets'), 'nodeActOffsets');
    expectRefused((j) => block(tiers(j), 'nodeActOffsets')['elite'] = -1, 'elite');
    expectRefused((j) => block(tiers(j), 'nodeActOffsets')['boss'] = 1.5, 'boss');
    expectRefused((j) => block(tiers(j), 'nodeActOffsets').remove('normal'), 'normal');
    expectRefused((j) => block(tiers(j), 'nodeActOffsets')['parNoeud'] = 1, 'parNoeud');
    expectRefused((j) => block(tiers(j), 'weightCurve').remove('fadeActs'), 'fadeActs');
    expectRefused((j) => block(tiers(j), 'weightCurve')['fadeActs'] = 0, 'fadeActs');
    expectRefused((j) => block(tiers(j), 'weightCurve')['fadeActs'] = 0.5, 'fadeActs');
    expectRefused((j) => j.remove('reward'), 'reward');
    expectRefused((j) => block(j, 'reward')['bonus'] = 1, 'bonus');
    expectRefused((j) => block(j, 'reward').remove('xpRate'), 'xpRate');
    expectRefused((j) => block(j, 'reward')['xpRate'] = 0, 'xpRate');
    expectRefused((j) => block(j, 'reward')['goldRate'] = -0.26, 'goldRate');
    expectRefused((j) => block(j, 'reward')['firstActs'] = [], 'firstActs');
    expectRefused((j) => block(j, 'reward')['firstActs'] = [28, 61, 61], 'firstActs');
    expectRefused((j) => block(j, 'reward')['firstActs'] = [28, 61, 122, 176, 315], 'firstActs');
    expectRefused((j) => block(j, 'reward')['base'] = 0, 'base');
    expectRefused((j) => block(j, 'reward')['perAct'] = 0, 'perAct');
    expectRefused((j) => block(block(j, 'reward'), 'nodeMultipliers')['elite'] = 0, 'elite');
    expectRefused((j) => block(block(j, 'reward'), 'nodeMultipliers').remove('boss'), 'boss');
    expectRefused((j) => block(j, 'reward').remove('nodeMultipliers'), 'nodeMultipliers');

    // Des actes de seuil non croissants, ou hors du premier acte.
    expectRefused(
      (j) => (j['tiers'] as Map<String, dynamic>)['openingActs'] =
          [6, 11, 11, 21],
      'openingActs',
    );
    expectRefused(
      (j) => (j['tiers'] as Map<String, dynamic>)['openingActs'] =
          [6, 16, 11, 21],
      'openingActs',
    );
    expectRefused(
      (j) => (j['tiers'] as Map<String, dynamic>)['openingActs'] =
          [1, 11, 16, 21],
      'openingActs',
    );

    // Un poids pour un tier qui n'existe pas.
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['shareWeights']
          as Map<String, dynamic>)['9'] = 2,
      'shareWeights',
    );
  });

  test('un ennemi d un tier sans acte d ouverture est refuse, l ennemi et le '
      'tier nommes (C10)', () {
    final r = rules();
    EnemyData enemy(String id, int tier) => EnemyData(
          id: id,
          maxHp: 10,
          baseDamage: 1,
          spritePath: 'x.png',
          tier: tier,
        );

    expect(tierWeightFaults(enemies: [enemy('rat', 5)], rules: r), isEmpty);

    final faults = tierWeightFaults(
      enemies: [enemy('rat', 1), enemy('chimere', 6)],
      rules: r,
    );

    expect(faults, hasLength(1));
    expect(faults.single, contains('chimere'));
    expect(faults.single, contains('tier 6'));
    expect(faults.single, contains('encounters.json'));
  });

  test('chaque ligne de castable a sa famille, et chaque famille sa ligne', () {
    final r = rules();

    for (final line in EnemyEffect.castable) {
      for (final status in line.statusIds ?? <String?>{null}) {
        final label = '${line.type}/$status';
        expect(
          r.families.familyOf(line.type, status, 'value'),
          isNotNull,
          reason: label,
        );
        expect(
          r.families.familyOf(line.type, status, 'duration') != null,
          line.needsDuration == true,
          reason: label,
        );
      }
    }
    for (final family in r.families.lines) {
      final admitted = EnemyEffect.castable.any(
        (line) =>
            line.type == family.type &&
            (family.statusId == null
                ? line.statusIds == null
                : line.statusIds?.contains(family.statusId) ?? false),
      );
      expect(admitted, isTrue, reason: '${family.type}/${family.statusId}');
    }
  });

  test('une ligne de castable sans famille est refusee, la ligne nommee', () {
    expectRefused(
      (j) => families(j).removeWhere((f) => f['type'] == 'break_armor'),
      'break_armor',
    );
    expectRefused(
      (j) => families(j).removeWhere((f) => f['statusId'] == 'shock'),
      'shock',
    );
  });

  test('une famille pour un type ou un statut inconnu est refusee', () {
    expectRefused(
      (j) => families(j).add({'type': 'teleport', 'value': 'hp'}),
      'teleport',
    );
    expectRefused(
      (j) => families(j).add(
        {'type': 'apply_status', 'statusId': 'rage', 'value': 'hp'},
      ),
      'rage',
    );
  });

  test('une famille mal formee est refusee', () {
    // Deux fois la meme ligne.
    expectRefused(
      (j) => families(j).add(
        {'type': 'damage', 'value': 'hp', 'hits': 'asWritten'},
      ),
      'damage',
    );
    // Une famille inconnue.
    expectRefused(
      (j) => families(j).first['value'] = 'huge',
      'huge',
    );
    // Une duree sur une ligne qui n'en a pas, ou manquante sur celle qui en exige une.
    expectRefused(
      (j) => families(j).firstWhere((f) => f['type'] == 'armor')['duration'] =
          'soft',
      'duration',
    );
    expectRefused(
      (j) => families(j)
          .firstWhere((f) => f['statusId'] == 'weakness')
          .remove('duration'),
      'duration',
    );
    // Un champ que la table ne porte pas.
    expectRefused(
      (j) => families(j).first['chance'] = 'soft',
      'chance',
    );
  });

  group('Le deroule du champion, bloc champion.reveal (B16, B17)', () {
    Map<String, dynamic> reveal(Map<String, dynamic> json) =>
        (json['champion'] as Map<String, dynamic>)['reveal']
            as Map<String, dynamic>;

    test('le bloc reveal livre se lit : les temps et la taille de la video', () {
      final reveal = rules().championReveal;

      expect(reveal.startDelay, 0.8);
      expect(reveal.hops, [0.14, 0.14, 0.15, 0.17, 0.20, 0.24, 0.30, 0.38, 0.50]);
      expect(reveal.stopHold, 0.58);
      expect(reveal.swapDuration, 1.0);
      expect(reveal.growDuration, 0.7);
      expect(reveal.growScale, 1.15);
      expect(reveal.handDelay, 0.5);
    });

    test('chaque refus du bloc reveal est nomme', () {
      expectRefused((j) => reveal(j)['parNoeud'] = 1, 'parNoeud');
      for (final key in [
        'startDelay',
        'hops',
        'stopHold',
        'swapDuration',
        'growDuration',
        'growScale',
        'handDelay',
      ]) {
        expectRefused((j) => reveal(j).remove(key), key);
      }
      for (final key in [
        'startDelay',
        'stopHold',
        'swapDuration',
        'growDuration',
        'handDelay',
      ]) {
        expectRefused((j) => reveal(j)[key] = -0.1, key);
      }
      expectRefused((j) => reveal(j)['hops'] = <double>[], 'hops');
      expectRefused((j) => reveal(j)['hops'] = [0.14, -0.2], 'hops');
      expectRefused((j) => reveal(j)['hops'] = 0.14, 'hops');
      expectRefused((j) => reveal(j)['growScale'] = 0.99, 'growScale');
      expectRefused((j) => j['champion'] = {'weight': 2.5}, 'reveal');
    });

    test('une taille de 1 et des durees nulles se lisent', () {
      final r = EncounterRulesData.fromJson(
        mutated((j) {
          reveal(j)['growScale'] = 1;
          reveal(j)['swapDuration'] = 0;
        }),
      );
      expect(r.championReveal.growScale, 1);
      expect(r.championReveal.swapDuration, 0);
    });
  });
}
