import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/tier_mark_data.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Ce que dit un boss, ce que dit un ennemi invoque seulement et les biomes d'un
/// ennemi ordinaire : des clés de `enemy.json`, refusees hors format, et gardees
/// par les copies.
void main() {
  Map<String, dynamic> file(Map<String, dynamic> extra) => {
        'id': 'mere_araignee',
        'name_en': 'Spider Mother',
        'name_fr': 'Mere des araignees',
        'maxHp': 100,
        'baseDamage': 8,
        'spritePath': 'assets/data/enemies/mere_araignee/sprite.png',
        'shadowPath': 'assets/data/enemies/mere_araignee/sprite_shadow.png',
        'intents': [
          {
            'effects': [
              {'type': 'damage', 'value': 8, 'target': 'hero'},
            ],
          },
        ],
        ...extra,
      };

  /// Un boss porte sa tête, exigée ; un ennemi ordinaire n'en a pas.
  EnemyData load(Map<String, dynamic> extra) => EnemyData.fromJson(
        file({
          if (extra['boss'] case final String place when place.isNotEmpty)
            'headPath': 'assets/data/enemies/mere_araignee/head.png',
          ...extra,
        }),
      );

  group('boss', () {
    test('un ennemi sans boss n en est pas un', () {
      expect(load({}).boss, isNull);
    });

    test('boss nomme le lieu du boss', () {
      expect(load({'boss': 'foret'}).boss, 'foret');
    });

    test('un boss de tier ou de place est refuse, l ennemi nomme', () {
      for (final extra in [
        {'boss': 'foret', 'tier': 2},
        {'boss': 'foret', 'place': 1},
        {'boss': 'foret', 'place': 0.5},
      ]) {
        expect(
          () => load(extra),
          throwsA(
            isA<FormatException>()
                .having((e) => e.message, 'message', contains('mere_araignee'))
                .having(
                  (e) => e.message,
                  'message',
                  contains(extra.containsKey('tier') ? 'tier' : 'place'),
                ),
          ),
          reason: '$extra',
        );
      }
    });

    test('un boss qui n entre qu invoque est refuse, l ennemi nomme', () {
      expect(
        () => load({'boss': 'foret', 'summonedOnly': true}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('mere_araignee'), contains('summonedOnly')),
          ),
        ),
      );
    });

    test('un lieu vide ou qui n est pas un texte est refuse, l ennemi nomme',
        () {
      for (final bad in ['', 3, true, null, const <String>[]]) {
        expect(
          () => load({'boss': bad}),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('mere_araignee'), contains('boss')),
            ),
          ),
          reason: '$bad',
        );
      }
    });

    test('withTraits et withSummon gardent le boss', () {
      final boss = load({'boss': 'foret'});
      final oeuf = load({'summonedOnly': true});

      expect(boss.withTraits(const [PackTrait(1)]).boss, 'foret');
      expect(boss.withSummon(SummonLink(oeuf, 3)).boss, 'foret');
    });
  });

  group('headPath', () {
    test('la tete d un boss se lit, et withTraits et withSummon la gardent',
        () {
      final boss = load({'boss': 'foret'});

      expect(boss.headPath, 'assets/data/enemies/mere_araignee/head.png');
      expect(boss.withTraits(const [PackTrait(1)]).headPath, boss.headPath);
      expect(boss.withSummon(SummonLink(load({}), 1)).headPath, boss.headPath);
      expect(load({}).headPath, isNull);
    });

    test('un boss sans tete, ou a la tete vide, est refuse, l ennemi nomme',
        () {
      for (final head in [null, '', 3]) {
        final json = file({'boss': 'foret', 'headPath': head});
        if (head == null) json.remove('headPath');
        expect(
          () => EnemyData.fromJson(json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('mere_araignee'), contains('headPath')),
            ),
          ),
          reason: '$head',
        );
      }
    });

    test('un ennemi ordinaire n a pas de tete : la refuser, l ennemi nomme',
        () {
      expect(
        () => EnemyData.fromJson(file({'headPath': 'head.png'})),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('mere_araignee'), contains('headPath')),
          ),
        ),
      );
    });
  });

  group('la piece qui balance', () {
    test('elle se lit avec le corps sans elle, et les copies la gardent', () {
      final swinging = load({'swingPath': 'cloche.png', 'stillPath': 'corps.png'});

      expect(swinging.swing, (swingPath: 'cloche.png', stillPath: 'corps.png'));
      expect(swinging.withTraits(const [PackTrait(1)]).swing, swinging.swing);
      expect(load({}).swing, isNull);
    });

    test('l une sans l autre, ou vide, est refusee, l ennemi nomme', () {
      for (final extra in [
        {'swingPath': 'cloche.png'},
        {'stillPath': 'corps.png'},
        {'swingPath': '', 'stillPath': 'corps.png'},
        {'swingPath': 'cloche.png', 'stillPath': 3},
      ]) {
        expect(
          () => load(extra),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('mere_araignee'),
                contains('swingPath'),
                contains('stillPath'),
              ),
            ),
          ),
          reason: '$extra',
        );
      }
    });
  });

  group('summonedOnly', () {
    test('absent, l ennemi se tire comme avant', () {
      expect(load({}).summonedOnly, isFalse);
    });

    test('true : l ennemi n entre qu invoque', () {
      expect(load({'summonedOnly': true}).summonedOnly, isTrue);
    });

    test('autre chose qu un booleen est refuse, l ennemi nomme', () {
      for (final bad in ['true', 1, null]) {
        expect(
          () => load({'summonedOnly': bad}),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('mere_araignee'), contains('summonedOnly')),
            ),
          ),
          reason: '$bad',
        );
      }
    });

    test('withTraits et withSummon le gardent', () {
      final oeuf = load({'summonedOnly': true});
      final parent = load({'boss': 'foret'});

      expect(oeuf.withTraits(const [PackTrait(1)]).summonedOnly, isTrue);
      expect(oeuf.withSummon(SummonLink(parent, 1)).summonedOnly, isTrue);
    });
  });

  group('`heirOf` et `taken`', () {
    Map<String, dynamic> taken([Map<String, dynamic> extra = const {}]) => {
          'path': 'pris.png',
          'threads': [
            for (var i = 0; i < 7; i++) [i / 10, 1],
          ],
          ...extra,
        };
    Map<String, dynamic> heir(Object? block) =>
        {'boss': 'foret', 'heirOf': 'mage', 'taken': block};

    test('se lisent, et suivent les copies', () {
      final read = load(heir(taken()));
      final EnemyData(:heirOf, taken: hero) =
          read.withTraits(const [PackTrait(1)]);
      expect(heirOf, 'mage');
      expect(hero, same(read.taken));
      expect(hero!.path, 'pris.png');
      expect(hero.threads.map((point) => point.x),
          [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6]);
      expect(load({}).taken, isNull);
    });

    test('`taken` est exigé avec `heirOf` et refusé sans lui', () {
      for (final extra in [
        {'boss': 'foret', 'heirOf': 'mage'},
        {'boss': 'foret', 'taken': taken()},
      ]) {
        expect(() => load(extra), throwsFormatException, reason: '$extra');
      }
    });

    test('un bloc fautif est refusé', () {
      for (final block in [
        null,
        taken({'path': ''}),
        taken({'tete': 'x.png'}),
        taken({'threads': <Object>[]}),
        taken({
          'threads': [
            for (var i = 0; i < 7; i++) [i, 0],
          ],
        }),
      ]) {
        expect(() => load(heir(block)), throwsFormatException,
            reason: '$block');
      }
      expect(() => load({...heir(taken()), 'heirOf': ''}),
          throwsFormatException);
    });
  });

  group('feminine_fr', () {
    test('absent, le nom est masculin ; ecrit, il dit le genre', () {
      expect(load({}).feminineFr, isFalse);
      expect(load({'feminine_fr': true}).feminineFr, isTrue);
    });

    test('autre chose qu un booleen est refuse, l ennemi nomme', () {
      for (final bad in ['true', 1, null]) {
        expect(
          () => load({'feminine_fr': bad}),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('mere_araignee'), contains('feminine_fr')),
            ),
          ),
          reason: '$bad',
        );
      }
    });

    test('withTraits et withSummon le gardent', () {
      final couvee = load({'feminine_fr': true});

      expect(couvee.withTraits(const [PackTrait(1)]).feminineFr, isTrue);
      expect(couvee.withSummon(SummonLink(load({}), 1)).feminineFr, isTrue);
    });
  });

  group('le lieu d un boss', () {
    final locations = LocationCatalog.fromAssetKeys(
      const ['assets/data/locations/foret/combat.png'],
    );
    EnemyData boss(String id, String place) =>
        load({'id': id, 'boss': place});

    test('un lieu du catalogue passe', () {
      expect(
        bossLocationFaults(
          enemies: [boss('mere_araignee', 'foret')],
          locations: locations,
        ),
        isEmpty,
      );
    });

    test('un lieu inconnu est refuse, le boss et le lieu nommes', () {
      final faults = bossLocationFaults(
        enemies: [boss('mere_araignee', 'foret'), boss('roi_slime', 'marais')],
        locations: locations,
      );

      expect(faults, hasLength(1));
      expect(faults.single, contains('roi_slime'));
      expect(faults.single, contains('marais'));
    });

    test('un ennemi ordinaire n a pas de lieu a verifier', () {
      expect(
        bossLocationFaults(
          enemies: [load({}), boss('mere_araignee', 'foret')],
          locations: locations,
        ),
        isEmpty,
      );
    });

    test('un lieu sans boss est refuse, le lieu nomme', () {
      final faults =
          bossLocationFaults(enemies: [load({})], locations: locations);

      expect(faults, hasLength(1));
      expect(faults.single, contains('assets/data/locations/foret'));
      expect(faults.single, contains('aucun boss'));
    });
  });

  group('les biomes d un ennemi (biomes, vague 1, L10)', () {
    void expectRefused(Map<String, dynamic> extra) => expect(
          () => load(extra),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('mere_araignee'), contains('locations')),
            ),
          ),
          reason: '$extra',
        );

    test('absente, la liste est vide ; ecrite, elle garde son ordre', () {
      expect(load({}).locations, isEmpty);
      expect(
        load({
          'locations': ['bois'],
        }).locations,
        ['bois'],
      );
      // 🔒 A10 : un ennemi peut vivre dans plusieurs biomes.
      expect(
        load({
          'locations': ['tombes', 'bois'],
        }).locations,
        ['tombes', 'bois'],
      );
    });

    test('une liste vide, un doublon, autre chose qu une liste d ids sont '
        'refuses, l ennemi nomme', () {
      for (final bad in [
        const <String>[],
        ['bois', 'tombes', 'bois'],
        'bois',
        null,
        {'bois': true},
        ['bois', 3],
        ['bois', ''],
      ]) {
        expectRefused({'locations': bad});
      }
    });

    test('une liste sur un boss ou sur un invoque seulement est refusee, '
        'l ennemi nomme', () {
      expectRefused({
        'boss': 'bois',
        'locations': ['bois'],
      });
      expectRefused({
        'summonedOnly': true,
        'locations': ['bois'],
      });
    });

    test('withTraits, withSummon et withEntrants les gardent', () {
      final wolf = load({
        'locations': ['bois', 'tombes'],
      });
      final egg = load({'id': 'oeuf', 'summonedOnly': true});

      expect(wolf.withTraits(const [PackTrait(1)]).locations, wolf.locations);
      expect(wolf.withSummon(SummonLink(egg, 1)).locations, wolf.locations);
      expect(wolf.withEntrants({egg.id: egg}).locations, wolf.locations);
    });
  });

  group('les biomes d un ennemi au registre (biomes, vague 1, L10)', () {
    final locations = LocationCatalog.fromAssetKeys([
      for (final id in ['bois', 'tombes', 'geole']) ...[
        'assets/data/locations/$id/combat.png',
        'assets/data/locations/$id/location.json',
      ],
    ]);
    List<String> faultsOf(Map<String, dynamic> extra) => enemyLocationFaults(
          enemies: [load(extra)],
          locations: locations,
        );

    test('des biomes faits passent, un seul ou plusieurs', () {
      for (final ids in [
        ['bois'],
        ['geole', 'tombes'],
      ]) {
        expect(faultsOf({'locations': ids}), isEmpty, reason: '$ids');
      }
    });

    test('une liste absente est une faute, l ennemi nomme', () {
      final faults = faultsOf({});

      expect(faults, hasLength(1));
      expect(
        faults.single,
        allOf(
          contains('assets/data/enemies/mere_araignee/enemy.json'),
          contains('locations'),
        ),
      );
    });

    test('un boss et un invoque seulement n en ont pas a donner', () {
      expect(faultsOf({'boss': 'bois'}), isEmpty);
      expect(faultsOf({'summonedOnly': true}), isEmpty);
    });

    test('un lieu sans dossier est une faute, l ennemi et l id nommes', () {
      final faults = faultsOf({
        'locations': ['bois', 'grenier'],
      });

      expect(faults, hasLength(1));
      expect(
        faults.single,
        allOf(
          contains('mere_araignee'),
          contains('`grenier`'),
          contains('absent de'),
        ),
      );
    });
  });

  // K4 : l'échelle des tiers que le tirage monte, lue sur les seuls ennemis
  // qui se tirent.
  group('l echelle des tiers au registre (biomes, vague 1, K4)', () {
    EnemyData wide(int tier) => load({'id': 'meute', 'tier': tier})
        .withSummon(SummonLink(load({'id': 'oeuf', 'summonedOnly': true}), 1));

    test('des tiers qui se suivent depuis le premier passent', () {
      expect(
        tierLadderFaults(enemies: [
          for (final tier in [3, 1, 2, 2]) load({'tier': tier}),
          wide(2),
        ]),
        isEmpty,
      );
    });

    test('un tier saute est une faute, le tier nomme', () {
      final faults = tierLadderFaults(enemies: [
        for (final tier in [2, 5]) load({'tier': tier}),
      ]);

      expect(faults, hasLength(3));
      for (final (i, tier) in [1, 3, 4].indexed) {
        expect(
          faults[i],
          allOf(contains('assets/data/enemies/'), contains('tier $tier')),
        );
      }
    });

    test('un tier dont aucun ennemi ne tient en une place est une faute, le '
        'tier nomme', () {
      final faults = tierLadderFaults(enemies: [load({'tier': 1}), wide(2)]);

      expect(faults, hasLength(1));
      expect(faults.single, allOf(contains('tier 2'), contains('une place')));
    });

    test('ni un boss ni un invoque seulement ne tiennent un tier', () {
      expect(
        tierLadderFaults(enemies: [
          load({'tier': 1}),
          load({'id': 'oeuf', 'tier': 2, 'summonedOnly': true}),
          load({'tier': 3}),
        ]),
        hasLength(1),
      );
      expect(
        tierLadderFaults(enemies: [load({'boss': 'bois'}), load({'tier': 2})]),
        hasLength(1),
      );
    });
  });

  group('un boss echappe au controle des marques', () {
    test('la marque d un tier ne lui est pas demandee', () {
      final plain = load({'id': 'rat', 'tier': 9});
      const boss = EnemyData(
        id: 'mere_araignee',
        maxHp: 100,
        baseDamage: 8,
        spritePath: 'x.png',
        tier: 9,
        boss: 'foret',
      );

      final marks = TierMarkCatalog.fromAssetKeys(const []);
      final faults = tierMarkFaults(enemies: [boss, plain], marks: marks);

      expect(faults, hasLength(1));
      expect(faults.single, contains('rat'));
    });
  });
}
