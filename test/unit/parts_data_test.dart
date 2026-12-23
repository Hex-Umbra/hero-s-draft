import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'parts_fixtures.dart';

/// Le bloc `parts` (biomes, vague 4, F3) : sa lecture, ses copies, et ce que le
/// registre en fait et en refuse.
void main() {
  Matcher refusing(String key, String why) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          allOf(contains('`hydre`'), contains(key), contains(why)),
        ),
      );

  ({List<EnemyData> enemies, List<String> faults}) resolved(
    List<Map<String, dynamic>> files,
  ) =>
      resolveSummons([for (final json in files) EnemyData.fromJson(json)]);

  Matcher faulted(String member, String why) => contains(allOf(
        contains('`hydre`'),
        contains('`parts`'),
        contains('`$member`'),
        contains(why),
      ));

  group('le fichier', () {
    test('le bloc se lit, se rend par `toJson` et survit a chaque copie', () {
      final json = bodyJson();
      final read = EnemyData.fromJson(json);
      for (final (label, copy) in [
        ('lu', read),
        ('withTraits', read.withTraits(read.traits)),
        ('withEntrants', read.withEntrants(const {})),
        ('resolu', resolved(hydraJson()).enemies.last),
      ]) {
        expect(copy.parts!.toJson(), json['parts'], reason: label);
      }
      expect([read.parts!.shoutOf('fr'), read.parts!.shoutOf('en')],
          ['Elles enragent !', 'They rage!']);
      expect(EnemyData.fromJson(headJson('gauche')).parts, isNull);
    });

    test('un bloc fautif est refuse, la cle nommee', () {
      final sound = partsJson();
      final cases = <(String, Object?, String, String)>[
        ('pas un objet', [1], '`parts`', 'un objet'),
        ('cle inconnue', {...sound, 'heads': 3}, '`heads`', 'refusée'),
        ('sans membre', {...sound}..remove('members'), '`members`', 'deux'),
        (
          'un seul membre',
          {...sound, 'members': ['gauche']},
          '`members`',
          'au moins deux',
        ),
        (
          'un membre qui n est pas un id',
          {...sound, 'members': ['gauche', 3]},
          '`members[1]`',
          'reçu `3`',
        ),
        (
          'un membre en double',
          {...sound, 'members': ['gauche', 'droite', 'gauche']},
          '`members[2]`',
          'deux membres `gauche`',
        ),
        ('rage a 0', {...sound, 'rage': 0}, '`rage`', 'au moins 1'),
        ('rage absente', {...sound}..remove('rage'), '`rage`', 'au moins 1'),
        for (final key in ['shout_fr', 'shout_en']) ...[
          ('sans $key', {...sound}..remove(key), key, 'exigés ensemble'),
          ('$key vide', {...sound, key: ''}, key, 'non vides'),
        ],
      ];
      for (final (label, parts, key, why) in cases) {
        expect(
          () => EnemyData.fromJson({...bodyJson(), 'parts': parts}),
          refusing(key, why),
          reason: label,
        );
      }
    });

    test('le porteur n ecrit rien de ce que ses membres sont', () {
      for (final MapEntry(:key, :value) in <String, Object>{
        'intents': [
          intentJson(blowJson(5)),
        ],
        'maxHp': 30,
        'baseDamage': 5,
        'phases': <Object>[],
        'traits': <Object>[],
        'collapse': <String, Object>{},
      }.entries) {
        expect(
          () => EnemyData.fromJson({...bodyJson(), key: value}),
          refusing('`$key`', '`parts`'),
          reason: key,
        );
      }
    });

    test('tout autre ennemi ecrit ses PV, sa frappe et ses intentions', () {
      for (final key in ['maxHp', 'baseDamage', 'intents']) {
        expect(
          () => EnemyData.fromJson({
            ...headJson('hydre'),
            'summonedOnly': false,
          }..remove(key)),
          refusing('`$key`', 'exigé'),
          reason: key,
        );
      }
    });
  });

  group('au registre', () {
    test('les membres se relient, et le porteur a pour PV leur somme', () {
      final (:enemies, :faults) = resolved(hydraJson());
      expect(faults, isEmpty);
      expect(enemies.last.entrants.keys, ['gauche', 'milieu', 'droite']);
      expect(enemies.last.maxHp, 20 + 30 + 40);
      expect(enemies.last.baseDamage, 0);
    });

    test('les controles des tiers admettent un membre, qui ne se tire pas', () {
      final enemies = [
        ...resolved(hydraJson()).enemies,
        EnemyData.fromJson({...headJson('rat'), 'summonedOnly': false}),
      ];
      expect(tierLadderFaults(enemies: enemies), isEmpty);
      expect([
        for (final enemy in enemies)
          if (EncounterSystem.isDrawable(enemy)) enemy.id,
      ], ['rat']);
    });

    test('un porteur prend la place de ses membres', () {
      final (:enemies, faults: _) = resolved([
        for (final id in ['gauche', 'milieu', 'droite'])
          headJson(id, more: {'place': 0.5}),
        bodyJson(),
      ]);
      expect(
        EncounterSystem.footprint(enemies.last),
        (places: 1.5, enemies: 3),
      );
    });

    test('un membre fautif est refuse, nomme', () {
      Map<String, dynamic> summoning(String id) => headJson(id, intents: [
            intentJson({
              'type': 'summon',
              'value': 1,
              'enemyId': 'rat',
              'max': 1,
              'target': 'self',
            }),
          ]);
      final rat = headJson('rat');
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        ('inconnu', const [], 'inconnu au registre'),
        (
          'pas summonedOnly',
          [
            {...headJson('milieu'), 'summonedOnly': false},
          ],
          '`summonedOnly`',
        ),
        (
          'sans intentions',
          [headJson('milieu')..remove('intents')],
          '`intents`',
        ),
        ('qui invoque', [rat, summoning('milieu')], 'en fait venir'),
        (
          'qui porte des parties',
          [
            {
              ...bodyJson(id: 'milieu', boss: false),
              'summonedOnly': true,
              'parts': partsJson(members: ['gauche', 'droite']),
            },
          ],
          'porte lui-même `parts`',
        ),
        (
          'qui tombe en pieces',
          [
            {
              ...headJson('os', more: {'baseDamage': 0}),
            }..remove('intents'),
            headJson('milieu', more: {
              'collapse': {
                'afterTurns': 1,
                'share': 50,
                'pieces': [
                  {
                    'enemyId': 'os',
                    'armor': 1,
                    'broken_fr': 'Crac',
                    'broken_en': 'Crack',
                  },
                ],
                'rise_fr': 'Debout',
                'rise_en': 'Up',
                'defeat_fr': 'Fini',
                'defeat_en': 'Over',
              },
            }),
          ],
          'tombe en pièces',
        ),
      ];
      for (final (label, files, why) in cases) {
        final (:enemies, :faults) = resolved([
          headJson('gauche'),
          headJson('droite'),
          ...files,
          bodyJson(),
        ]);
        expect(faults, faulted('milieu', why), reason: label);
        expect(enemies.last.entrants.keys, ['gauche', 'droite'], reason: label);
      }
    });

    test('un porteur n est ni invoque, ni une piece', () {
      final summoned = resolved([
        ...hydraJson(),
        {
          ...headJson('appelant', intents: [
            intentJson({
              'type': 'summon',
              'value': 1,
              'enemyId': 'hydre',
              'max': 1,
              'target': 'self',
            }),
          ]),
        },
      ]);
      expect(
        summoned.faults,
        contains(allOf(contains('`hydre`'), contains('`appelant`'))),
      );

      final broken = resolved([
        ...hydraJson(),
        headJson('roi', more: {
          'collapse': {
            'afterTurns': 1,
            'share': 50,
            'pieces': [
              {
                'enemyId': 'corps',
                'armor': 1,
                'broken_fr': 'Crac',
                'broken_en': 'Crack',
              },
            ],
            'rise_fr': 'Debout',
            'rise_en': 'Up',
            'defeat_fr': 'Fini',
            'defeat_en': 'Over',
          },
        }),
        {...bodyJson(id: 'corps', boss: false), 'summonedOnly': true},
      ]);
      expect(
        broken.faults,
        contains(allOf(
          contains('`roi`'),
          contains('`corps`'),
          contains('`parts`'),
        )),
      );
    });

    test('des membres qui ne tiennent pas ensemble sur le plateau sont refuses',
        () {
      final ids = [for (var i = 0; i < 6; i++) 'tete_$i'];
      final (enemies: _, :faults) = resolved([
        for (final id in ids) headJson(id),
        {...bodyJson(), 'parts': partsJson(members: ids)},
      ]);
      expect(
        faults.single,
        allOf(contains('`hydre`'), contains('`parts`'), contains('plateau')),
      );
    });
  });
}
