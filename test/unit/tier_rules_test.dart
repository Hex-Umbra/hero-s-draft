import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';

import 'shipped_data.dart';

/// Les règles d'un petit monde : trois lieux, une boucle de trois actes, de
/// niveaux 1, 2 et 3, et deux lignes à la table des tiers. Chaque bloc se
/// remplace.
EncounterRulesData _rules({
  Map<String, dynamic> levels = const {
    'places': [1, 2, 3],
    'perLoop': 1,
  },
  List<Map<String, dynamic>> tierTable = const [
    {'-1': 0.6, '0': 0.4},
    {'-1': 0.5, '0': 0.3, '1': 0.2},
  ],
  int eliteOffset = 1,
  Map<String, dynamic> everywhere = const {'start': 0, 'perLoop': 0.4},
}) =>
    EncounterRulesData.fromJson({
      ...shippedEncounterRulesJson(
        loop: {
          'order': ['bois', 'tombes', 'geole'],
        },
      ),
      'levels': levels,
      'tierTable': tierTable,
      'elite': {'tierOffset': eliteOffset},
      'everywhere': everywhere,
    });

EnemyData _enemy(
  String id,
  int tier, [
  List<String> locations = const ['bois'],
]) =>
    EnemyData(
      id: id,
      maxHp: 10,
      baseDamage: 1,
      spritePath: 'x.png',
      tier: tier,
      locations: locations,
    );

/// Le même, dont l'empreinte prend deux places : la sienne et celle de
/// l'invoqué qu'il appelle.
EnemyData _wide(String id, int tier, [List<String> locations = const ['bois']]) =>
    _enemy(id, tier, locations)
        .withSummon(SummonLink(_enemy('oeuf', 1, const []), 1));

List<String> _ids(Iterable<EnemyData> enemies) =>
    [for (final enemy in enemies) enemy.id];

/// Les fréquences de [draws] tirages d'une place, par ennemi et tier voulu
/// (`loup@2`) ; `rien` quand la place reste vide.
Map<String, double> _frequencies(
  EncounterRulesData rules,
  List<EnemyData> pool, {
  required int act,
  bool isElite = false,
  String? location = 'bois',
  double placesLeft = 5,
  int draws = 40000,
}) {
  final random = Random(20261219);
  final counts = <String, int>{};
  for (var i = 0; i < draws; i++) {
    final drawn = TierRules.drawOne(
      rules,
      pool,
      stage: stageAt(rules, act),
      isElite: isElite,
      location: location,
      placesLeft: placesLeft,
      random: random,
    );
    final key = drawn == null ? 'rien' : '${drawn.enemy.id}@${drawn.tier}';
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return {
    for (final MapEntry(:key, :value) in counts.entries) key: value / draws,
  };
}

/// Les fréquences attendues, et aucune autre issue.
Map<String, Matcher> _near(Map<String, double> expected) =>
    expected.map((key, value) => MapEntry(key, closeTo(value, 0.015)));

Map<int, Matcher> _shares(Map<int, double> expected) =>
    expected.map((key, value) => MapEntry(key, closeTo(value, 1e-9)));

/// Le niveau d'un acte, les tiers qu'il veut, qui leur répond, et le tirage
/// d'une place (biomes, vague 1, L16 à L20, L30).
void main() {
  group('le niveau d un acte', () {
    // 🔒 M10 : la place donne le niveau, chaque boucle accomplie en ajoute.
    test('celui de sa place, monte a chaque boucle accomplie', () {
      const expected = {1: 1, 2: 2, 3: 3, 4: 2, 6: 4, 7: 3, 12: 6};
      final rules = _rules();

      for (final MapEntry(key: act, value: level) in expected.entries) {
        expect(stageAt(rules, act).level, level, reason: 'acte $act');
      }
    });

    test('la hausse par boucle se lit en donnee', () {
      final rules = _rules(levels: {
        'places': [1, 1, 4],
        'perLoop': 2,
      });

      expect(stageAt(rules, 3).level, 4);
      expect(stageAt(rules, 4).level, 3);
      expect(stageAt(rules, 9).level, 8);
    });
  });

  group('les tiers voulus', () {
    test('la ligne de la boucle, relative au niveau', () {
      final rules = _rules();

      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 3)),
        _shares({2: 0.6, 3: 0.4}),
      );
      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 5)),
        _shares({2: 0.5, 3: 0.3, 4: 0.2}),
      );
    });

    // 🔒 M11 : la part d'un tier sous le tier 1 revient au tier 1.
    test('la part sous le tier 1 lui revient', () {
      expect(TierRules.tierSharesAt(_rules(), stageAt(_rules(), 1)), _shares({1: 1}));

      final deep = _rules(tierTable: [
        {'-3': 0.2, '-2': 0.1, '-1': 0.3, '0': 0.4},
      ]);
      expect(
        TierRules.tierSharesAt(deep, stageAt(deep, 2)),
        _shares({1: 0.6, 2: 0.4}),
      );
    });

    // 🔒 M14, M28 : l'élite monte la loi entière, la part sous le tier 1 déjà
    // rendue : au premier acte, elle ne veut que du tier 2.
    test('puis l elite monte tout d un tier', () {
      final rules = _rules();

      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 1), isElite: true),
        _shares({2: 1}),
      );
      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 4), isElite: true),
        _shares({2: 0.5, 3: 0.3, 4: 0.2}),
      );
      expect(
        TierRules.tierSharesAt(_rules(eliteOffset: 2), stageAt(_rules(eliteOffset: 2), 1), isElite: true),
        _shares({3: 1}),
      );
    });

    // 🔒 M27 : au-delà de la dernière ligne, elle se répète.
    test('la derniere ligne se repete', () {
      final rules = _rules();

      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 7)),
        _shares({2: 0.5, 3: 0.3, 4: 0.2}),
      );
      expect(
        TierRules.tierSharesAt(rules, stageAt(rules, 12)),
        _shares({5: 0.5, 6: 0.3, 7: 0.2}),
      );
    });
  });

  group('le plancher et qui repond a un tier', () {
    final rat = _enemy('rat', 1);
    final loup = _enemy('loup', 2);
    final orc = _enemy('orc', 3);
    final golem = _enemy('golem', 3, ['geole']);
    final world = [rat, loup, orc, golem];

    // 🔒 M25 : le plancher est le tier le plus bas de cet acte en combat, lu à
    // chaque acte et non à la première place de sa boucle.
    test('le plancher se lit a chaque acte, dans sa ligne', () {
      const expected = {1: 1, 2: 1, 3: 2, 4: 1, 5: 2, 6: 3, 9: 4};
      final rules = _rules();
      for (final MapEntry(key: act, value: floor) in expected.entries) {
        expect(TierRules.floorAt(rules, stageAt(rules, act)), floor, reason: 'acte $act');
      }

      final deep = _rules(tierTable: [
        {'0': 0.5, '-2': 0.5},
        {'1': 1},
      ]);
      expect(TierRules.floorAt(deep, stageAt(deep, 3)), 1);
      expect(TierRules.floorAt(deep, stageAt(deep, 4)), 3);
    });

    // 🔒 M15, M25 : sous le plancher, promu au plancher, jamais au-dessus ; au
    // plancher et plus haut, chacun garde son tier.
    test('un ennemi sous le plancher repond au plancher, a lui seul', () {
      List<String> answering(int tier) =>
          _ids(TierRules.answering(tier, world, floor: 2));

      expect(answering(1), isEmpty);
      expect(answering(2), ['rat', 'loup']);
      expect(answering(3), ['orc', 'golem']);

      expect(TierRules.effectiveTier(1, floor: 2), 2);
      expect(TierRules.effectiveTier(2, floor: 2), 2);
      expect(TierRules.effectiveTier(3, floor: 2), 3);
    });

    // 🔒 M17 : un tier hors de l'échelle prend le tier le plus haut du jeu.
    test('un tier au dela de l echelle prend le plus haut', () {
      for (final tier in [4, 5, 9]) {
        expect(
          _ids(TierRules.answering(tier, world, floor: 2)),
          ['orc', 'golem'],
          reason: 'tier $tier',
        );
      }
    });

    // 🔒 M34 : un plancher au-dessus de l'échelle promeut tout le monde ; plus
    // haut encore, le tier le plus haut seul.
    test('au plancher tous repondent, meme au dela de l echelle', () {
      expect(
        _ids(TierRules.answering(4, world, floor: 4)),
        ['rat', 'loup', 'orc', 'golem'],
      );
      expect(
        _ids(TierRules.answering(5, world, floor: 4)),
        ['orc', 'golem'],
      );
    });

    test('un tier de l echelle sans ennemi ne prend personne d autre', () {
      expect(TierRules.answering(2, [rat, orc], floor: 1), isEmpty);
    });
  });

  group('la part tiree partout', () {
    // 🔒 M18 : rien en première boucle, une part de plus à chaque boucle, tout
    // au plus.
    test('monte a chaque boucle, 1 au plus', () {
      final rules = _rules();

      const expected = {1: 0.0, 3: 0.0, 4: 0.4, 9: 0.8, 10: 1.0, 40: 1.0};
      for (final MapEntry(key: act, value: share) in expected.entries) {
        expect(
          TierRules.everywhereShareAt(rules, act),
          closeTo(share, 1e-9),
          reason: 'acte $act',
        );
      }
    });

    test('la part de depart se lit en donnee', () {
      final rules = _rules(everywhere: {'start': 0.3, 'perLoop': 0});

      expect(TierRules.everywhereShareAt(rules, 1), closeTo(0.3, 1e-9));
      expect(TierRules.everywhereShareAt(rules, 40), closeTo(0.3, 1e-9));
    });
  });

  group('le tirage d une place', () {
    // Acte 2 de [_rules] : tier 1 à 60 %, tier 2 à 40 %,
    // rien tiré partout.
    test('le tier selon sa part, puis l ennemi, uniforme dans le lieu', () {
      final world = [
        _enemy('rat', 1),
        _enemy('slime', 1),
        _enemy('corbeau', 1),
        _enemy('loup', 2),
        _enemy('spectre', 1, ['tombes']),
        _enemy('zombie', 2, ['tombes']),
      ];

      expect(
        _frequencies(_rules(), world, act: 2),
        _near({'rat@1': 0.2, 'slime@1': 0.2, 'corbeau@1': 0.2, 'loup@2': 0.4}),
      );
    });

    // 🔒 M19 : le tier d'abord, la provenance ensuite. La part de chaque tier
    // ne bouge pas, quoi que le lieu et l'ailleurs en aient, et un venu
    // d'ailleurs est du tier voulu.
    test('le tier d abord, la provenance ensuite', () {
      final world = [
        _enemy('rat', 1),
        _enemy('loup', 2),
        _enemy('spectre', 1, ['tombes']),
        _enemy('goule', 1, ['tombes']),
        _enemy('geolier', 1, ['geole']),
        _enemy('zombie', 2, ['tombes']),
      ];
      final rules = _rules(everywhere: {'start': 0.5, 'perLoop': 0});

      // Tier 1 : la moitié au lieu, l'autre entre les quatre, rat compris.
      expect(
        _frequencies(rules, world, act: 2),
        _near({
          'rat@1': 0.6 * (0.5 + 0.5 / 4),
          'spectre@1': 0.6 * 0.5 / 4,
          'goule@1': 0.6 * 0.5 / 4,
          'geolier@1': 0.6 * 0.5 / 4,
          'loup@2': 0.4 * (0.5 + 0.5 / 2),
          'zombie@2': 0.4 * 0.5 / 2,
        }),
      );
    });

    // 🔒 M18 : la part suit la boucle de l'acte, la même au combat et à
    // l'élite.
    test('la part tiree partout est celle de la boucle, a l elite aussi', () {
      final world = [_enemy('rat', 2), _enemy('spectre', 2, ['tombes'])];
      final rules = _rules(tierTable: [{'0': 1}]);

      expect(
        _frequencies(rules, world, act: 4),
        _near({'rat@2': 0.8, 'spectre@2': 0.2}),
      );
      expect(
        _frequencies(rules, world, act: 4, isElite: true),
        _near({'rat@3': 0.8, 'spectre@3': 0.2}),
      );
    });

    // 🔒 M18 : à 100 %, le lieu ne décide plus de rien.
    test('a part entiere, le lieu ne decide plus', () {
      final world = [
        _enemy('rat', 1),
        _enemy('spectre', 1, ['tombes']),
        _enemy('geolier', 1, ['geole']),
      ];
      final rules = _rules(everywhere: {'start': 1, 'perLoop': 0});

      expect(
        _frequencies(rules, world, act: 1),
        _near({'rat@1': 1 / 3, 'spectre@1': 1 / 3, 'geolier@1': 1 / 3}),
      );
    });

    // 🔒 M19 : un lieu sans ce tier le prend ailleurs, la part du tier tenue.
    test('un lieu sans ce tier le prend dans les autres', () {
      final world = [
        _enemy('rat', 1),
        _enemy('orc', 3),
        _enemy('zombie', 2, ['tombes']),
        _enemy('golem', 2, ['geole']),
      ];

      expect(
        _frequencies(_rules(), world, act: 2),
        _near({'rat@1': 0.6, 'zombie@2': 0.2, 'golem@2': 0.2}),
      );
    });

    // 🔒 M36 : de même quand ceux du lieu sont trop gros pour la place.
    test('un lieu dont ce tier est trop gros le prend dans les autres', () {
      final world = [
        _enemy('rat', 1),
        _wide('meute', 2),
        _enemy('zombie', 2, ['tombes']),
        _wide('horde', 2, ['tombes']),
      ];

      expect(
        _frequencies(_rules(), world, act: 2, placesLeft: 1),
        _near({'rat@1': 0.6, 'zombie@2': 0.4}),
      );
      expect(
        _frequencies(_rules(), world, act: 2, placesLeft: 2),
        _near({'rat@1': 0.6, 'meute@2': 0.4}),
      );
    });

    // L19 : un tier que personne, nulle part, ne tient dans la place.
    test('un tier sans candidat nulle part rend sa part aux autres', () {
      final world = [
        _enemy('rat', 1),
        _wide('meute', 2),
        _enemy('orc', 3),
      ];

      // Acte 4 : tier 1 à 50 %, tier 2 à 30 %, tier 3 à 20 %.
      expect(
        _frequencies(_rules(), world, act: 4, placesLeft: 1),
        _near({'rat@1': 5 / 7, 'orc@3': 2 / 7}),
      );
      expect(
        _frequencies(_rules(), world, act: 4, placesLeft: 0.5, draws: 10),
        {'rien': 1},
      );
    });

    // 🔒 M17 : le tier le plus haut est celui du jeu, ni celui du lieu, ni
    // celui des ennemis qui tiennent.
    test('au dela de l echelle, le plus haut du jeu, promu', () {
      final rules = _rules(tierTable: [
        {'0': 0.5, '1': 0.5},
      ]);

      // Acte 3 : plancher 3, où tous répondent ; le tier 4 sort de l'échelle.
      expect(
        _frequencies(
          rules,
          [
            _enemy('rat', 1),
            _enemy('loup', 2),
            _enemy('golem', 3, ['geole']),
          ],
          act: 3,
        ),
        _near({'rat@3': 0.25, 'loup@3': 0.25, 'golem@4': 0.5}),
      );
      expect(
        _frequencies(
          rules,
          [_enemy('rat', 1), _enemy('loup', 2), _wide('orc', 3)],
          act: 3,
          placesLeft: 1,
        ),
        _near({'rat@3': 0.5, 'loup@3': 0.5}),
      );
    });

    // 🔒 M32 : l'élite garde le plancher de l'acte, et ne tire aucun promu
    // venu d'en bas.
    test('l elite ne tire aucun promu venu d en bas', () {
      final world = [
        _enemy('rat', 1),
        _enemy('loup', 2),
        _enemy('orc', 3),
      ];

      // Acte 3, plancher 2 : le combat promeut le rat, l'élite non.
      expect(
        _frequencies(_rules(), world, act: 3),
        _near({'rat@2': 0.3, 'loup@2': 0.3, 'orc@3': 0.4}),
      );
      expect(
        _frequencies(_rules(), world, act: 3, isElite: true),
        _near({'orc@3': 0.6, 'orc@4': 0.4}),
      );
    });

    // 🔒 K5 : un ennemi de deux biomes compte une fois.
    test('un ennemi de deux biomes compte une fois', () {
      final world = [
        _enemy('rat', 1, ['bois', 'tombes', 'geole']),
        _enemy('spectre', 1, ['tombes']),
      ];
      final rules = _rules(everywhere: {'start': 1, 'perLoop': 0});

      expect(
        _frequencies(rules, world, act: 1),
        _near({'rat@1': 0.5, 'spectre@1': 0.5}),
      );
    });

    // L20 : tous les biomes, ce sont ceux de l'ordre.
    test('un lieu hors de l ordre ne prete personne aux autres', () {
      final world = [
        _enemy('rat', 1),
        _enemy('ombre', 1, ['neant']),
        _enemy('titan', 2, ['neant']),
      ];

      // Ni par la part tirée partout, ni par le repli, ni par le haut de
      // l'échelle, qui reste ici au tier 1.
      for (final share in [0, 1]) {
        expect(
          _frequencies(
            _rules(everywhere: {'start': share, 'perLoop': 0}),
            world,
            act: 2,
          ),
          _near({'rat@1': 0.6, 'rat@2': 0.4}),
          reason: 'part partout $share',
        );
      }
    });

    // L30 : les fixtures sans biome.
    test('sans biome il vit partout, sans lieu tous en sont', () {
      final rules = _rules();
      final rat = _enemy('rat', 1, const []);
      final spectre = _enemy('spectre', 1, ['tombes']);

      expect(
        _frequencies(rules, [rat, spectre], act: 1, location: 'geole'),
        {'rat@1': 1},
      );
      expect(
        _frequencies(rules, [rat, spectre], act: 1, location: null),
        _near({'rat@1': 0.5, 'spectre@1': 0.5}),
      );
    });

    test('ni boss ni invoque, pas meme pour le haut de l echelle', () {
      final world = [
        _enemy('rat', 1),
        const EnemyData(
          id: 'mere',
          maxHp: 10,
          baseDamage: 1,
          spritePath: 'x.png',
          tier: 2,
          boss: 'bois',
        ),
        const EnemyData(
          id: 'oeuf',
          maxHp: 10,
          baseDamage: 1,
          spritePath: 'x.png',
          tier: 2,
          summonedOnly: true,
        ),
      ];

      expect(
        _frequencies(_rules(), world, act: 2),
        _near({'rat@1': 0.6, 'rat@2': 0.4}),
      );
    });
  });
}
