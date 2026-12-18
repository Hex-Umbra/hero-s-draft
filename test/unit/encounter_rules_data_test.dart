import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les regles des rencontres (spec P-05 vague 7, A1, A17, A18 ; lot 2, C1 a
/// C19) : `assets/data/encounters.json` et son modele.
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

  test('chaque refus, nomme', () {
    expectRefused((j) => j['inconnue'] = 1, 'inconnue');
    expectRefused((j) => j.remove('families'), 'families');

    // Les blocs sortis avec le budget (C15, §2.4) : des cles inconnues.
    for (final removed in ['budget', 'price', 'revenue']) {
      expectRefused((j) => j[removed] = <String, dynamic>{}, removed);
    }
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['minDivisor'] = 3,
      'minDivisor',
    );
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['weightCurve']
          as Map<String, dynamic>)['blendFrom'] = 0.8,
      'blendFrom',
    );
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['weightCurve']
          as Map<String, dynamic>)['blendSpan'] = 0.4,
      'blendSpan',
    );

    // La table de recompense : un nombre negatif, une courbe qui recule ou
    // stagne, ou qui passe la droite qui la prolonge — 40 + 55 x 5 = 315 a
    // l'acte 6 (les refus de l'ancien budget, deplaces).
    Map<String, dynamic> reward(Map<String, dynamic> j) =>
        j['reward'] as Map<String, dynamic>;
    expectRefused((j) => reward(j)['firstActs'] = [28, -1], 'firstActs');
    expectRefused(
      (j) => reward(j)['firstActs'] = [28, 61, 122, 300, 278],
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
      (j) => (j['attackRatios'] as Map<String, dynamic>).remove('normal'),
      'attackRatios.normal',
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
      (j) => ((j['tiers'] as Map<String, dynamic>)['weightCurve']
          as Map<String, dynamic>)['floor'] = 0,
      'floor',
    );

    expectRefused((j) => j.remove('places'), 'places');
    expectRefused((j) => j.remove('champion'), 'champion');
    expectRefused((j) => j.remove('boss'), 'boss');
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['parNoeud'] = 1,
      'parNoeud',
    );
    expectRefused(
      (j) => (j['champion'] as Map<String, dynamic>)['weight'] = -2.5,
      'weight',
    );
    // Un boss ne prend ni multiplicateur, ni ratio, ni decalage de noeud :
    // seule la recompense a une part `boss` (A5).
    expectRefused(
      (j) => (j['boss'] as Map<String, dynamic>)['minPlace'] = 1,
      'encounters.boss : cle "minPlace" refusee',
    );
    for (final removed in ['nodeMultipliers', 'attackRatios']) {
      expectRefused(
        (j) => (j[removed] as Map<String, dynamic>)['boss'] = 1,
        'encounters.$removed : cle "boss" refusee',
      );
    }
    expectRefused(
      (j) => ((j['tiers'] as Map<String, dynamic>)['nodeActOffsets']
          as Map<String, dynamic>)['boss'] = 3,
      'encounters.tiers.nodeActOffsets : cle "boss" refusee',
    );
    expectRefused(
      (j) => (j['champion'] as Map<String, dynamic>).remove('reveal'),
      'reveal',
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
    expectRefused((j) => block(tiers(j), 'nodeActOffsets')['elite'] = 1.5, 'elite');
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
      final ally = line.target == EnemyEffectTarget.ally;
      for (final status in line.statusIds ?? <String?>{null}) {
        final label = '${line.type}/$status${ally ? ' → ally' : ''}';
        expect(
          r.families.familyOf(line.type, status, 'value', ally: ally),
          isNotNull,
          reason: label,
        );
        expect(
          r.families.familyOf(line.type, status, 'duration', ally: ally) !=
              null,
          line.needsDuration == true,
          reason: label,
        );
      }
    }
    for (final family in r.families.lines) {
      final admitted = EnemyEffect.castable.any(
        (line) =>
            line.type == family.type &&
            (line.target == EnemyEffectTarget.ally) == family.ally &&
            (family.statusId == null
                ? line.statusIds == null
                : line.statusIds?.contains(family.statusId) ?? false),
      );
      expect(admitted, isTrue, reason: family.label);
    }
    // La cible compte dans la clé : la Puissance qu'on se donne et celle
    // qu'on donne à un allié sont deux lignes (A6).
    expect(
      r.families.lines.where((line) => line.statusId == 'might'),
      hasLength(2),
    );
  });

  test('une ligne ally sans ligne de castable, ou deux fois, refusee', () {
    // (cas, mutation du JSON livre, ce que le message nomme).
    final cases = <(String, void Function(Map<String, dynamic>), String)>[
      (
        'une Armure vers un allie',
        (j) => families(j).add({'type': 'armor', 'target': 'ally', 'value': 'hp'}),
        '`armor → ally`, un effet que `EnemyEffect.castable` ne connait pas',
      ),
      (
        'un Poison vers un allie',
        (j) => families(j).add({
              'type': 'apply_status',
              'statusId': 'poison',
              'target': 'ally',
              'value': 'hp',
            }),
        '`apply_status/poison → ally`, un effet que',
      ),
      (
        'deux fois le soin',
        (j) => families(j).add({'type': 'heal', 'target': 'ally', 'value': 'hp'}),
        '"families" porte `heal → ally` deux fois',
      ),
      (
        'le soin sans sa cible',
        (j) => families(j)
            .firstWhere((f) => f['type'] == 'heal')
            .remove('target'),
        '"families" porte `heal` deux fois',
      ),
      (
        'une cible autre qu ally',
        (j) => families(j)
            .firstWhere((f) => f['type'] == 'armor')['target'] = 'self',
        '"target" porte "self" ; seule `ally` s ecrit',
      ),
      (
        'la Puissance vers un allie absente',
        (j) => families(j).removeWhere(
              (f) => f['statusId'] == 'might' && f['target'] == 'ally',
            ),
        'pas de ligne pour `apply_status/might → ally`',
      ),
    ];
    for (final (label, mutate, named) in cases) {
      expect(
        () => EncounterRulesData.fromJson(mutated(mutate)),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains(named),
          ),
        ),
        reason: label,
      );
    }
  });

  test('un bloc des familles fautif est refuse, la ligne ou le champ nomme',
      () {
    // (cas, mutation du JSON livre, ce que le message nomme).
    final cases = <(String, void Function(Map<String, dynamic>), String)>[
      (
        'une ligne de castable sans famille : un type',
        (j) => families(j).removeWhere((f) => f['type'] == 'break_armor'),
        'break_armor',
      ),
      (
        'une ligne de castable sans famille : un statut',
        (j) => families(j).removeWhere((f) => f['statusId'] == 'shock'),
        'shock',
      ),
      (
        'une famille pour un type inconnu',
        (j) => families(j).add({'type': 'teleport', 'value': 'hp'}),
        'teleport',
      ),
      (
        'une famille pour un statut inconnu',
        (j) => families(j).add(
              {'type': 'apply_status', 'statusId': 'rage', 'value': 'hp'},
            ),
        'rage',
      ),
      (
        'deux fois la meme ligne',
        (j) => families(j).add(
              {'type': 'damage', 'value': 'hp', 'hits': 'asWritten'},
            ),
        'damage',
      ),
      (
        'une famille inconnue',
        (j) => families(j).first['value'] = 'huge',
        'huge',
      ),
      (
        'une duree sur une ligne qui n en a pas',
        (j) => families(j).firstWhere((f) => f['type'] == 'armor')['duration'] =
            'soft',
        'duration',
      ),
      (
        'une duree manquante sur une ligne qui en exige une',
        (j) => families(j)
            .firstWhere((f) => f['statusId'] == 'weakness')
            .remove('duration'),
        'duration',
      ),
      (
        'un champ que la table ne porte pas',
        (j) => families(j).first['chance'] = 'soft',
        'chance',
      ),
    ];
    for (final (label, mutate, named) in cases) {
      expect(
        () => EncounterRulesData.fromJson(mutated(mutate)),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains(named),
          ),
        ),
        reason: label,
      );
    }
  });

  group('Le deroule du champion, bloc champion.reveal (B16, B17)', () {
    Map<String, dynamic> reveal(Map<String, dynamic> json) =>
        (json['champion'] as Map<String, dynamic>)['reveal']
            as Map<String, dynamic>;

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

  group('la difficulte par niveau (biomes, vague 1, L15)', () {
    /// Les blocs neufs, chaque valeur posee ici, types comme un JSON lu.
    Map<String, dynamic> blocks() => jsonDecode(jsonEncode({
          'levels': {
            'places': [1, 1, 2, 4, 4],
            'perLoop': 2,
          },
          'tierTable': [
            {'-1': 0.6, '0': 0.4},
            {'-1': 0.3, '0': 0.3, '1': 0.4},
          ],
          'elite': {'tierOffset': 2},
          'everywhere': {'start': 0.2, 'perLoop': 0.25},
          'strength': {'level': 2, 'tier': 1.5, 'act': 0.5, 'divisor': 4},
          'promotion': {'hp': 1.1, 'attack': 1.2},
          'softSteps': {
            'acts': [3, 8],
            'step': 2,
          },
        })) as Map<String, dynamic>;

    /// Les regles, [mutate] passe sur les blocs poses.
    EncounterRulesData read([void Function(Map<String, dynamic> json)? mutate]) =>
        EncounterRulesData.fromJson(mutated((j) {
          j.addAll(blocks());
          mutate?.call(j);
        }));

    void refused(void Function(Map<String, dynamic> json) mutate, String named) =>
        expectRefused(
          (j) {
            j.addAll(blocks());
            mutate(j);
          },
          named,
        );

    Map<String, dynamic> block(Map<String, dynamic> j, String key) =>
        j[key] as Map<String, dynamic>;

    test('chaque bloc se lit', () {
      final r = read();

      expect(r.levels.places, [1, 1, 2, 4, 4]);
      expect(r.levels.perLoop, 2);
      expect(r.tierTable, [
        {-1: 0.6, 0: 0.4},
        {-1: 0.3, 0: 0.3, 1: 0.4},
      ]);
      expect(r.eliteTierOffset, 2);
      expect(r.everywhere.start, 0.2);
      expect(r.everywhere.perLoop, 0.25);
      expect(r.strength.levelWeight, 2);
      expect(r.strength.tierWeight, 1.5);
      expect(r.strength.actWeight, 0.5);
      expect(r.strength.divisor, 4);
      expect(r.promotion.hp, 1.1);
      expect(r.promotion.attack, 1.2);
      expect(r.softSteps.acts, [3, 8]);
      expect(r.softSteps.step, 2);
    });

    // 🔒 M13 : d autres tiers, d autres niveaux, d autres lignes de boucle
    // s ajoutent en donnee.
    test('une ligne, un tier ou une place de plus se lisent', () {
      final r = read((j) {
        j['loop'] = {
          'order': ['bois', 'tombes', 'geole', 'braises', 'fosse', 'grenier'],
          'pending': <String>[],
          'standIn': 'bois',
        };
        block(j, 'levels')['places'] = [1, 1, 2, 4, 4, 7];
        (j['tierTable'] as List).add({'-2': 0.1, '0': 0.4, '3': 0.5});
        block(j, 'softSteps')['acts'] = [3, 8, 9];
      });

      expect(r.levels.places, [1, 1, 2, 4, 4, 7]);
      expect(r.tierTable, hasLength(3));
      expect(r.tierTable.last, {-2: 0.1, 0: 0.4, 3: 0.5});
      expect(r.softSteps.acts, [3, 8, 9]);
    });

    // 🔒 A2 : chaque reglage est un bloc de la donnee, sans valeur de repli.
    test('chaque bloc et chaque cle est exige, toute autre cle refusee', () {
      for (final MapEntry(key: name, :value) in blocks().entries) {
        refused((j) => j.remove(name), '"$name"');
        refused((j) => j[name] = 1, '"$name"');
        if (value is! Map<String, dynamic>) continue;
        refused(
          (j) => block(j, name)['surplus'] = 1,
          'encounters.$name : cle "surplus" refusee',
        );
        for (final key in value.keys) {
          refused((j) => block(j, name).remove(key), '"$name.$key"');
          refused((j) => block(j, name)[key] = 'deux', '"$name.$key"');
        }
      }
    });

    test('un niveau par biome de l ordre, un entier d au moins 1 qui ne baisse '
        'pas', () {
      for (final places in [
        <Object>[],
        [1, 1, 2, 4],
        [1, 1, 2, 4, 4, 4],
        [1, 1, 2, 4, 3],
        [0, 1, 2, 4, 4],
        [1, 1, 2.5, 4, 4],
      ]) {
        refused((j) => block(j, 'levels')['places'] = places, '"levels.places"');
      }
      for (final perLoop in [-1, 0.5]) {
        refused(
          (j) => block(j, 'levels')['perLoop'] = perLoop,
          '"levels.perLoop"',
        );
      }
    });

    test('un ordre fautif se dit avant les niveaux', () {
      refused(
        (j) => block(j, 'loop')['order'] = ['forest'],
        '"loop.order" doit porter',
      );
    });

    test('la table : au moins une ligne, des decalages entiers, des parts '
        'positives de somme 1, la ligne nommee', () {
      refused((j) => j['tierTable'] = <Object>[], '"tierTable"');
      for (final line in <Object>[
        3,
        <String, dynamic>{},
        {'un': 1},
        {'0.5': 1},
        {'+1': 1},
        {'-1': 0, '0': 1},
        {'-1': -0.5, '0': 1.5},
        {'-1': 'moitie', '0': 0.5},
        {'-1': 0.5, '0': 0.4},
        {'-1': 0.5, '0': 0.6},
      ]) {
        refused((j) => (j['tierTable'] as List)[1] = line, '"tierTable[2]');
      }
    });

    test('une erreur de flottant ne refuse pas une ligne de somme 1', () {
      const parts = {'-1': 0.6, '0': 0.3, '1': 0.1};
      expect(parts.values.reduce((a, b) => a + b), isNot(1));

      final r = read((j) => (j['tierTable'] as List)[0] = parts);

      expect(r.tierTable.first, {-1: 0.6, 0: 0.3, 1: 0.1});
    });

    test('la part tiree partout va de 0 a 1, bornes admises', () {
      for (final key in ['start', 'perLoop']) {
        for (final value in [-0.1, 1.1]) {
          refused((j) => block(j, 'everywhere')[key] = value, '"everywhere.$key"');
        }
      }
      final r = read((j) => j['everywhere'] = {'start': 0, 'perLoop': 1});
      expect(r.everywhere.start, 0);
      expect(r.everywhere.perLoop, 1);
    });

    test('des poids et un diviseur positifs, une promotion d au moins 1, un '
        'decalage d elite d au moins 0', () {
      for (final key in ['level', 'tier', 'act', 'divisor']) {
        for (final value in [0, -1]) {
          refused((j) => block(j, 'strength')[key] = value, '"strength.$key"');
        }
      }
      for (final key in ['hp', 'attack']) {
        refused((j) => block(j, 'promotion')[key] = 0.9, '"promotion.$key"');
      }
      expect(
        read((j) => j['promotion'] = {'hp': 1, 'attack': 1}).promotion.hp,
        1,
      );
      for (final value in [-1, 0.5]) {
        refused(
          (j) => block(j, 'elite')['tierOffset'] = value,
          '"elite.tierOffset"',
        );
      }
    });

    test('les actes des crans croissent strictement depuis l acte 2, leur pas '
        'est un entier d au moins 1', () {
      for (final acts in [
        [1, 8],
        [8, 8],
        [8, 3],
        [3, 8.5],
      ]) {
        refused((j) => block(j, 'softSteps')['acts'] = acts, '"softSteps.acts"');
      }
      for (final step in [0, 1.5]) {
        refused((j) => block(j, 'softSteps')['step'] = step, '"softSteps.step"');
      }
    });
  });

  group('la boucle des biomes (biomes, vague 1, L4)', () {
    Map<String, dynamic> loopJson({
      Object? order = const ['bois', 'tombes', 'geole', 'braises', 'fosse'],
      Object? pending = const ['braises', 'fosse'],
      Object? standIn = 'bois',
    }) =>
        {'order': order, 'pending': pending, 'standIn': standIn};

    BiomeLoop loop({
      List<String> order = const ['bois', 'tombes', 'geole', 'braises', 'fosse'],
      List<String> pending = const ['braises', 'fosse'],
      String standIn = 'bois',
    }) =>
        EncounterRulesData.fromJson(
          mutated((j) => j['loop'] =
              loopJson(order: order, pending: pending, standIn: standIn)),
        ).loop;

    LocationCatalog catalog(List<String> ids) => LocationCatalog.fromAssetKeys([
          for (final id in ids) ...[
            'assets/data/locations/$id/combat.png',
            'assets/data/locations/$id/location.json',
          ],
        ]);

    test('l ordre, les biomes en attente et le remplacant se lisent', () {
      final read = loop();

      expect(read.order, ['bois', 'tombes', 'geole', 'braises', 'fosse']);
      expect(read.pending, ['braises', 'fosse']);
      expect(read.standIn, 'bois');
      expect(loop(pending: const []).pending, isEmpty);
    });

    test('le bloc et ses trois cles sont exiges, toute autre refusee', () {
      expectRefused((j) => j.remove('loop'), '"loop"');
      for (final key in ['order', 'pending', 'standIn']) {
        expectRefused((j) => j['loop'] = loopJson()..remove(key), key);
      }
      expectRefused((j) => j['loop'] = {...loopJson(), 'finale': 'x'}, 'finale');
      expectRefused((j) => j['loop'] = loopJson(order: ['bois', 3]), 'loop.order');
      expectRefused((j) => j['loop'] = loopJson(pending: ['']), 'loop.pending');
      expectRefused((j) => j['loop'] = loopJson(standIn: 2), 'loop.standIn');
    });

    // 🔒 M21 : une boucle d un seul biome le rejouerait deux actes de suite.
    test('un ordre de moins de deux biomes est refuse', () {
      for (final order in [<String>[], ['bois']]) {
        expectRefused(
          (j) => j['loop'] = loopJson(order: order, pending: <String>[]),
          'loop.order',
        );
      }
    });

    test('un doublon est refuse, l id nomme', () {
      expectRefused(
        (j) => j['loop'] = loopJson(
          order: ['bois', 'tombes', 'geole', 'braises', 'fosse', 'tombes'],
        ),
        '`tombes`',
      );
      expectRefused(
        (j) => j['loop'] = loopJson(pending: ['braises', 'fosse', 'braises']),
        '`braises`',
      );
    });

    test('un biome en attente hors de l ordre est refuse, l id nomme', () {
      expectRefused(
        (j) => j['loop'] = loopJson(pending: ['braises', 'fosse', 'grenier']),
        '`grenier`',
      );
    });

    test('un ordre dont chaque biome est fait ou en attente n a pas de faute',
        () {
      expect(
        biomeLoopFaults(
          loop: loop(),
          locations: catalog(['bois', 'geole', 'tombes']),
        ),
        isEmpty,
      );
    });

    test('chaque faute entre l ordre et les dossiers nomme l id', () {
      for (final (broken, folders, id, message) in [
        (loop(), ['bois', 'tombes'], 'geole', 'sans dossier'),
        (
          loop(),
          ['bois', 'braises', 'geole', 'tombes'],
          'braises',
          'en attente',
        ),
        (
          loop(),
          ['bois', 'geole', 'grenier', 'tombes'],
          'grenier',
          'absent de',
        ),
        (
          loop(standIn: 'braises'),
          ['bois', 'geole', 'tombes'],
          'braises',
          'remplaçant',
        ),
      ]) {
        final faults =
            biomeLoopFaults(loop: broken, locations: catalog(folders));

        expect(faults, hasLength(1), reason: message);
        expect(faults.single, contains(id));
        expect(faults.single, contains(message));
        expect(faults.single, contains('encounters.json'));
      }
    });
  });
}
