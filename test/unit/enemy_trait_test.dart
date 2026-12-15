import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';

import 'intent_fixtures.dart';

void main() {
  Matcher refusing(Pattern message) => throwsA(
        isA<FormatException>()
            .having((e) => e.message, 'message', contains(message)),
      );

  Map<String, dynamic> freezeRiposte([int chance = 50]) => {
        'type': 'riposte',
        'chance': chance,
        'effects': [
          {
            'type': 'apply_status',
            'value': 1,
            'statusId': 'freeze',
            'target': 'hero',
          },
        ],
      };

  Map<String, dynamic> enemy(
    List<Map<String, dynamic>>? traits, {
    List<Map<String, dynamic>>? intents,
  }) =>
      {
        'id': 'kobold_eclaireur',
        'name_fr': 'Kobold',
        'name_en': 'Kobold',
        'maxHp': 12,
        'baseDamage': 3,
        'spritePath': 'a.png',
        'shadowPath': 'b.png',
        'intents': intents ??
            [
              {
                'effects': [
                  {'type': 'damage', 'value': 3, 'target': 'hero'},
                ],
              },
            ],
        'traits': ?traits,
      };

  group('Les traits', () {
    test('une riposte de Poison, sa duree comprise, est admise', () {
      Map<String, dynamic> poison({int? duration}) => {
            'type': 'riposte',
            'chance': 30,
            'effects': [
              {
                'type': 'apply_status',
                'value': 1,
                'statusId': 'poison',
                'target': 'hero',
                'duration': ?duration,
              },
            ],
          };
      expect(EnemyTrait.fromJson(poison(duration: 3)).toJson(),
          poison(duration: 3));
      expect(() => EnemyTrait.fromJson(poison()), refusing('exige `duration`'));
    });

    test('un trait mal forme est refuse, nomme : type, chance ou cle', () {
      // (cas, trait, message attendu).
      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'un type inconnu',
          {'type': 'thorns', 'chance': 20},
          'type de trait `thorns` inconnu — admis : `dodge`, `riposte`',
        ),
        (
          'une chance absente',
          {'type': 'dodge'},
          'chance `null` — admise : de 1 à 100',
        ),
        for (final chance in [0, 101, '20'])
          (
            'une chance $chance',
            {'type': 'dodge', 'chance': chance},
            'chance `$chance` — admise : de 1 à 100',
          ),
        (
          'une cle inconnue',
          {'type': 'dodge', 'chanse': 20},
          'clé `chanse` refusée sur un trait — admises : '
              '`type`, `chance`, `effects`, `value`',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyTrait.fromJson(json), refusing(message),
            reason: label);
      }
    });

    test('les effets d un trait sont refuses hors de ce qu une riposte porte',
        () {
      final one = (freezeRiposte()['effects'] as List).first;
      // (cas, trait, message attendu).
      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'effects sur une esquive',
          {'type': 'dodge', 'chance': 20, 'effects': <Object>[]},
          '`effects` refusée sur une esquive',
        ),
        (
          'une riposte sans effets',
          {'type': 'riposte', 'chance': 20},
          '`effects` est exigée sur une riposte, et non vide',
        ),
        (
          'une riposte aux effets vides',
          {'type': 'riposte', 'chance': 20, 'effects': <Object>[]},
          '`effects` est exigée sur une riposte, et non vide',
        ),
        (
          'une riposte de deux effets',
          {'type': 'riposte', 'chance': 20, 'effects': [one, one]},
          '2 effets : une riposte en porte 1 en 0.6.4',
        ),
        for (final effect in [
          {'type': 'damage', 'value': 3, 'target': 'hero'},
          {'type': 'steal_gold', 'value': 2, 'target': 'hero'},
          {'type': 'lifesteal', 'value': 50, 'target': 'self'},
        ])
          (
            'une riposte de ${effect['type']}',
            {'type': 'riposte', 'chance': 20, 'effects': [effect]},
            "`${effect['type']}` vers `${effect['target']}` "
                "n'est pas un effet de riposte — admis : ",
          ),
        (
          'une riposte de marque',
          {
            'type': 'riposte',
            'chance': 20,
            'effects': [
              {
                'type': 'apply_status',
                'statusId': 'mark',
                'value': 18,
                'duration': 2,
                'target': 'hero',
              },
            ],
          },
          "`apply_status` (`mark`) vers `hero` n'est pas un effet de riposte — "
              'admis : `apply_status` (`poison`, `weakness`, `vulnerable`) → '
              '`hero`, `apply_status` (`freeze`, `burn`, `shock`) → `hero`',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyTrait.fromJson(json), refusing(message),
            reason: label);
      }
    });

    test(
        'EnemyData : traits vide par defaut ; deux traits du meme genre '
        'refuses ; le message nomme l ennemi et l indice', () {
      expect(EnemyData.fromJson(enemy(null)).traits, isEmpty);
      expect(
        () => EnemyData.fromJson(enemy([
          {'type': 'dodge', 'chance': 10},
          {'type': 'dodge', 'chance': 20},
        ])),
        refusing(
          '`kobold_eclaireur`, trait 1 : deux traits `dodge` — un seul par '
          'genre',
        ),
      );
      expect(
        () => EnemyData.fromJson(enemy([
          {'type': 'dodge', 'chance': 0},
        ])),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            '`kobold_eclaireur`, trait 0 : chance `0` — admise : de 1 à 100',
          ),
        ),
      );
    });

    test('une chance par rang : un entier vaut a tout rang, une table nomme '
        'les trois, et chacune se relit telle qu ecrite', () {
      expect(TraitChance.fromJson(20), const TraitChance.flat(20));
      expect(const TraitChance.flat(20).toJson(), 20);

      final table = {'normal': 10, 'elite': 20, 'champion': 33};
      final chance = TraitChance.fromJson(table);
      expect(chance.at(EnemyRank.normal), 10);
      expect(chance.at(EnemyRank.elite), 20);
      expect(chance.at(EnemyRank.champion), 33);
      expect(chance.toJson(), table);

      final riposte =
          EnemyTrait.fromJson({...freezeRiposte(), 'chance': table})
              as RiposteTrait;
      expect(riposte.chanceAt(EnemyRank.elite), 20);
      expect(riposte.toJson()['chance'], table);
      final dodge = EnemyTrait.fromJson({'type': 'dodge', 'chance': table})
          as DodgeTrait;
      expect(dodge.chanceAt(EnemyRank.champion), 33);
    });

    test('une table de chance mal formee est refusee, nommee : rang absent, '
        'inconnu ou hors de 1 a 100', () {
      // (cas, chance, message attendu).
      final cases = <(String, Map<String, Object?>, String)>[
        (
          'un rang absent',
          {'normal': 10, 'elite': 20},
          'chance `null` au rang `champion` — admise : de 1 à 100',
        ),
        (
          'un rang inconnu',
          {'normal': 10, 'elite': 20, 'champion': 33, 'boss': 50},
          'rang `boss` refusé dans une chance — admis : '
              '`normal`, `elite`, `champion`',
        ),
        (
          'une chance hors de 1 a 100',
          {'normal': 10, 'elite': 0, 'champion': 33},
          'chance `0` au rang `elite` — admise : de 1 à 100',
        ),
      ];
      for (final (label, chance, message) in cases) {
        expect(
          () => EnemyTrait.fromJson({...freezeRiposte(), 'chance': chance}),
          refusing(message),
          reason: label,
        );
      }
    });

    test('withChance garde le genre et les effets ; le constructeur admet 0',
        () {
      expect(const DodgeTrait(20).withChance(0).chances,
          const TraitChance.flat(0));
      final riposte = EnemyTrait.fromJson(freezeRiposte()) as RiposteTrait;
      final forced = riposte.withChance(100);
      expect(forced, isA<RiposteTrait>());
      expect(forced.chances, const TraitChance.flat(100));
      expect(forced.effects, riposte.effects);

      final data = EnemyData(
        id: 'rat',
        maxHp: 5,
        baseDamage: 1,
        spritePath: '',
        place: 0.5,
        intents: [attackIntent(1)],
      );
      final carried = data.withTraits(const [DodgeTrait(10)]);
      expect((carried.traits.single as ChanceTrait).chances,
          const TraitChance.flat(10));
      expect(carried.id, 'rat');
      expect(carried.place, 0.5);
      expect(carried.intents, data.intents);
    });

    test('pack : chance ou effects refuses ; value absente, sous 1, ou hors de '
        'pack, refusee', () {
      expect(
        () => EnemyTrait.fromJson({'type': 'pack', 'value': 1, 'chance': 20}),
        refusing('`pack` refuse `chance` et `effects`'),
      );
      expect(
        () => EnemyTrait.fromJson(
            {'type': 'pack', 'value': 1, 'effects': <Object>[]}),
        refusing('`pack` refuse `chance` et `effects`'),
      );
      for (final value in [null, 0, -1, '1']) {
        expect(
          () => EnemyTrait.fromJson({'type': 'pack', 'value': ?value}),
          refusing('`pack` exige `value`, au moins 1'),
          reason: '$value',
        );
      }
      expect(
        () => EnemyTrait.fromJson({'type': 'dodge', 'chance': 20, 'value': 1}),
        refusing('`value` ne se lit que sur `pack`'),
      );
    });
  });
}
