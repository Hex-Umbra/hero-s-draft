import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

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
    test('une esquive et une riposte font l aller-retour', () {
      for (final json in [
        {'type': 'dodge', 'chance': 20},
        freezeRiposte(),
      ]) {
        expect(EnemyTrait.fromJson(json).toJson(), json);
      }
      final dodge = EnemyTrait.fromJson({'type': 'dodge', 'chance': 20});
      expect(dodge.kind, TraitKind.dodge);
      expect((dodge as ChanceTrait).chance, 20);
      final riposte = EnemyTrait.fromJson(freezeRiposte());
      expect(riposte.kind, TraitKind.riposte);
      expect((riposte as ChanceTrait).chance, 50);
    });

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

    test('un type inconnu, une chance absente ou hors de 1 a 100 sont refuses',
        () {
      expect(
        () => EnemyTrait.fromJson({'type': 'thorns', 'chance': 20}),
        refusing('type de trait `thorns` inconnu — admis : `dodge`, `riposte`'),
      );
      expect(
        () => EnemyTrait.fromJson({'type': 'dodge'}),
        refusing('chance `null` — admise : de 1 à 100'),
      );
      for (final chance in [0, 101, '20']) {
        expect(
          () => EnemyTrait.fromJson({'type': 'dodge', 'chance': chance}),
          refusing('chance `$chance` — admise : de 1 à 100'),
          reason: '$chance',
        );
      }
    });

    test('une cle inconnue sur un trait est refusee, nommee', () {
      expect(
        () => EnemyTrait.fromJson({'type': 'dodge', 'chanse': 20}),
        refusing(
          'clé `chanse` refusée sur un trait — admises : '
          '`type`, `chance`, `effects`, `value`',
        ),
      );
    });

    test(
        'effects sur une esquive est refuse ; une riposte sans effets, vide ou '
        'de deux effets aussi', () {
      expect(
        () => EnemyTrait.fromJson(
            {'type': 'dodge', 'chance': 20, 'effects': <Object>[]}),
        refusing('`effects` refusée sur une esquive'),
      );
      expect(
        () => EnemyTrait.fromJson({'type': 'riposte', 'chance': 20}),
        refusing('`effects` est exigée sur une riposte, et non vide'),
      );
      expect(
        () => EnemyTrait.fromJson(
            {'type': 'riposte', 'chance': 20, 'effects': <Object>[]}),
        refusing('`effects` est exigée sur une riposte, et non vide'),
      );
      final one = (freezeRiposte()['effects'] as List).first;
      expect(
        () => EnemyTrait.fromJson(
            {'type': 'riposte', 'chance': 20, 'effects': [one, one]}),
        refusing('2 effets : une riposte en porte 1 en 0.6.4'),
      );
    });

    test('un damage, un steal_gold, un lifesteal de riposte sont refuses', () {
      final effects = [
        {'type': 'damage', 'value': 3, 'target': 'hero'},
        {'type': 'steal_gold', 'value': 2, 'target': 'hero'},
        {'type': 'lifesteal', 'value': 50, 'target': 'self'},
      ];
      for (final effect in effects) {
        expect(
          () => EnemyTrait.fromJson(
              {'type': 'riposte', 'chance': 20, 'effects': [effect]}),
          refusing("`${effect['type']}` vers `${effect['target']}` "
              "n'est pas un effet de riposte — admis : "),
          reason: '${effect['type']}',
        );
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

    test('carriesEffect : un trait suffit, et le +6 ne se compte qu une fois',
        () {
      double price(EnemyData data) => EncounterSystem.calculateCombatRating(
            data: data,
            enemyLevel: 1,
            act: 1,
            isBoss: false,
            isElite: false,
          );

      final plain = EnemyData.fromJson(enemy(null));
      final dodging = EnemyData.fromJson(enemy([
        {'type': 'dodge', 'chance': 20},
      ]));
      expect(plain.carriesEffect, isFalse);
      expect(dodging.carriesEffect, isTrue);
      expect(price(dodging), closeTo(price(plain) + 6, 0.001));

      final freezeHit = {
        'effects': [
          {'type': 'damage', 'value': 3, 'target': 'hero'},
          {
            'type': 'apply_status',
            'value': 2,
            'statusId': 'freeze',
            'target': 'hero',
          },
        ],
      };
      final bare = EnemyData.fromJson(enemy(null, intents: [
        {
          'effects': [
            {'type': 'damage', 'value': 3, 'target': 'hero'},
          ],
        },
      ]));
      final both = EnemyData.fromJson(enemy([freezeRiposte()], intents: [
        freezeHit,
      ]));
      expect(price(both), closeTo(price(bare) + 6, 0.001));
    });

    test('withChance garde le genre et les effets ; le constructeur admet 0',
        () {
      expect(const DodgeTrait(20).withChance(0).chance, 0);
      final riposte = EnemyTrait.fromJson(freezeRiposte()) as RiposteTrait;
      final forced = riposte.withChance(100);
      expect(forced, isA<RiposteTrait>());
      expect(forced.chance, 100);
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
      expect((carried.traits.single as ChanceTrait).chance, 10);
      expect(carried.id, 'rat');
      expect(carried.place, 0.5);
      expect(carried.intents, data.intents);
    });

    test('les traits font l aller-retour par EnemyInstance', () {
      final data = EnemyData(
        id: 'kobold_eclaireur',
        maxHp: 12,
        baseDamage: 3,
        spritePath: 'a.png',
        shadowPath: 'b.png',
        intents: [attackIntent(3)],
        traits: [
          const DodgeTrait(20),
          RiposteTrait(50, [
            EnemyEffect(
              CardEffect(type: 'apply_status', value: 1, statusId: 'freeze'),
              EnemyEffectTarget.hero,
            ),
          ]),
        ],
      );
      final instance = EnemyInstance(
        data: data,
        stats: EntityStats(maxPv: 12, currentPv: 12, armure: 0, might: 3),
      );
      final back = EnemyInstance.fromJson(instance.toJson());
      expect(
        [for (final t in back.data.traits) t.toJson()],
        [for (final t in data.traits) t.toJson()],
      );
    });

    test('pack : value entier >= 1, lu', () {
      final trait = EnemyTrait.fromJson({'type': 'pack', 'value': 1});

      expect(trait, isA<PackTrait>());
      expect((trait as PackTrait).value, 1);
      expect(trait.kind, TraitKind.pack);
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

    test('pack : aller-retour JSON', () {
      const trait = PackTrait(2);

      expect(EnemyTrait.fromJson(trait.toJson()).toJson(), trait.toJson());
      expect(trait.toJson(), {'type': 'pack', 'value': 2});
    });

    test('seuls les traits a chance en portent une : ChanceTrait', () {
      expect(const DodgeTrait(20), isA<ChanceTrait>());
      expect(EnemyTrait.fromJson(freezeRiposte()), isA<ChanceTrait>());
      expect(const PackTrait(1), isNot(isA<ChanceTrait>()));
      expect(
        () => EnemyTrait.fromJson({'type': 'dodge'}),
        refusing('chance `null` — admise : de 1 à 100'),
      );
    });
  });
}
