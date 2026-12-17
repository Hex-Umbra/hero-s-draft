import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/tier_mark_data.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'shipped_data.dart';

/// Ce que dit un boss et ce que dit un ennemi invoque seulement : deux clés
/// de `enemy.json`, refusees hors format, et gardees par les copies.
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

  group('un boss echappe aux controles de tier et de marque', () {
    test('ni l acte d ouverture ni la marque d un tier ne lui sont demandes',
        () {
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
      expect(
        tierWeightFaults(enemies: [boss], rules: shippedEncounterRules()),
        isEmpty,
      );
    });
  });
}
