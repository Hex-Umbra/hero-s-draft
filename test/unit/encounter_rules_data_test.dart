import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/gesture_table.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Les regles des rencontres (spec P-05 vague 7, A1, A17, A18 ; lot 2, C3 a
/// C5, C11 a C19) : `assets/data/encounters.json` et son modele.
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

    // Les blocs sortis avec le budget (C15, §2.4), puis avec le m de l acte et
    // l ouverture des tiers (biomes, L15) : des cles inconnues.
    for (final removed in [
      'budget',
      'price',
      'revenue',
      'coefficient',
      'tiers',
    ]) {
      expectRefused((j) => j[removed] = <String, dynamic>{}, removed);
    }
    expectRefused(
      (j) => (j['places'] as Map<String, dynamic>)['minDivisor'] = 3,
      'minDivisor',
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
    // Un boss ne prend ni multiplicateur ni ratio de noeud : seule la
    // recompense a une part `boss` (A5).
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
      (j) => (j['champion'] as Map<String, dynamic>).remove('reveal'),
      'reveal',
    );

    // Les places et la recompense (C5, C11, C12) : chaque cle, nommee.
    Map<String, dynamic> block(Map<String, dynamic> j, String key) =>
        j[key] as Map<String, dynamic>;
    expectRefused((j) => block(j, 'places').remove('maxEvery'), 'maxEvery');
    expectRefused((j) => block(j, 'places')['maxEvery'] = 0, 'maxEvery');
    expectRefused((j) => block(j, 'places')['minEvery'] = 1.5, 'minEvery');
    expectRefused((j) => block(j, 'places').remove('minEvery'), 'minEvery');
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
  });

  test('chaque ligne de castable et chaque trait chiffre a sa famille, et '
      'chaque famille sa ligne, son trait ou les gestes', () {
    final r = rules();

    for (final line in EnemyEffect.castable) {
      for (final status in line.statusIds ?? <String?>{null}) {
        final label = '${line.type}/$status → ${line.target.name}';
        expect(
          r.families.familyOf(line.type, status, 'value', target: line.target),
          isNotNull,
          reason: label,
        );
        expect(
          r.families.familyOf(
                line.type,
                status,
                'duration',
                target: line.target,
              ) !=
              null,
          line.needsDuration == true,
          reason: label,
        );
      }
    }
    for (final kind in EnemyTrait.scaled) {
      expect(r.families.familyOf(kind.name, null, 'value'), isNotNull,
          reason: kind.name);
    }
    for (final CardGesture(:name) in CardGesture.values) {
      expect(
        r.families.familyOf(EffectFamilyLine.gestures, null, name),
        isNotNull,
        reason: name,
      );
    }
    for (final family in r.families.lines) {
      final admitted = EnemyEffect.castable.any(
        (line) =>
            line.type == family.type &&
            EffectFamilyLine.keyed(line.target) == family.target &&
            (family.statusId == null
                ? line.statusIds == null
                : line.statusIds?.contains(family.statusId) ?? false),
      );
      final scaled =
          EnemyTrait.scaled.any((kind) => kind.name == family.label);
      final ofGestures = family.type == EffectFamilyLine.gestures;
      expect(admitted || scaled || ofGestures, isTrue, reason: family.label);
    }
    // La cible compte dans la clé : la Puissance qu'on se donne, celle qu'on
    // donne à un allié (A6) et celle qu'on donne à tous les autres (biomes,
    // vague 4, F6) sont trois lignes.
    expect(
      r.families.lines.where((line) => line.statusId == 'might'),
      hasLength(3),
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
        '"target" porte "self" ; seules `ally` et `allies` s ecrivent',
      ),
      (
        'l Armure vers tous les autres absente',
        (j) => families(j).removeWhere(
              (f) => f['type'] == 'armor' && f['target'] == 'allies',
            ),
        'pas de ligne pour `armor → allies`',
      ),
      (
        'un soin vers tous les autres',
        (j) =>
            families(j).add({'type': 'heal', 'target': 'allies', 'value': 'hp'}),
        '`heal → allies`, un effet que `EnemyEffect.castable` ne connait pas',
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
      (
        'un trait chiffre sans famille',
        (j) => families(j).removeWhere((f) => f['type'] == 'unearth'),
        'pas de ligne pour `unearth`, un trait chiffre',
      ),
      (
        'la dette des Contrats sans famille',
        (j) => families(j).removeWhere((f) => f['type'] == 'contracts'),
        'pas de ligne pour `contracts`, un trait chiffre',
      ),
      (
        'une famille pour un trait sans famille',
        (j) => families(j).add({'type': 'pack', 'value': 'hp'}),
        'pack',
      ),
      (
        'une duree sur un trait chiffre',
        (j) => families(j)
            .firstWhere((f) => f['type'] == 'unearth')['duration'] = 'soft',
        'duration',
      ),
      (
        'un supplement par carte enterree hors d un coup',
        (j) => families(j)
            .firstWhere((f) => f['type'] == 'armor')['perBuried'] = 'hp',
        'perBuried',
      ),
      (
        'un prix par faute hors d un coup',
        (j) => families(j)
            .firstWhere((f) => f['type'] == 'armor')['perFault'] = 'hp',
        'perFault',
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
