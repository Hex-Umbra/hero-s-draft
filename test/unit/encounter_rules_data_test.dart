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

  test('un ennemi d un tier sans poids est refuse, l ennemi et le tier nommes',
      () {
    final r = rules();
    EnemyData enemy(String id, int tier) => EnemyData(
          id: id,
          maxHp: 10,
          baseDamage: 1,
          spritePath: 'x.png',
          tier: tier,
        );

    expect(tierWeightFaults(enemies: [enemy('rat', 3)], rules: r), isEmpty);

    final faults = tierWeightFaults(
      enemies: [enemy('rat', 1), enemy('chimere', 4)],
      rules: r,
    );

    expect(faults, hasLength(1));
    expect(faults.single, contains('chimere'));
    expect(faults.single, contains('tier 4'));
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
