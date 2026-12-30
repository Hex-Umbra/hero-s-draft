import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'phase_fixtures.dart' show mereJson, mereTest, oeufJson;
import 'summon_fixtures.dart';

/// Le format des phases (bestiaire, vague 6, tâche 1 ; A1 à A3, A9 à A12) :
/// la racine `intents` est la première phase, `phases` porte les suivantes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> damage(int value) =>
      {'type': 'damage', 'value': value, 'target': 'hero'};
  Map<String, dynamic> named(String fr, String en, int value) => {
        'name_fr': fr,
        'name_en': en,
        'effects': [damage(value)],
      };
  Map<String, dynamic> summon({int max = 2}) => {
        'type': 'summon',
        'value': 1,
        'enemyId': 'rat_test',
        'max': max,
        'target': 'self',
      };

  /// La rage de l'Ogre (B193) : sous 50 %, Massue 13 puis Frappe énorme 20.
  Map<String, dynamic> rage({int below = 50, List<Object?>? intents}) => {
        'below': below,
        'icon': '💢',
        'name_fr': 'la rage',
        'name_en': 'rage',
        'state_fr': 'En rage',
        'state_en': 'Enraged',
        'shout_fr': 'Rage !',
        'shout_en': 'Rage!',
        'intents': intents ??
            [
              named('Massue', 'Club', 13),
              named('Frappe énorme', 'Mighty Blow', 20),
            ],
      };

  /// L'Ogre de test aux valeurs de B193 : 60 PV, 10 de base, 15 % de
  /// critique, tier 3 ; Massue 10, Massue 10, Frappe énorme 16.
  Map<String, dynamic> ogre({Object? phases, List<Object?>? intents}) => {
        'id': 'ogre_test',
        'name_fr': 'Ogre bourrin',
        'name_en': 'Brute Ogre',
        'tier': 3,
        'maxHp': 60,
        'baseDamage': 10,
        'critChance': 15,
        'spritePath': 'ogre.png',
        'shadowPath': 'ogre_shadow.png',
        'intents': intents ??
            [
              named('Massue', 'Club', 10),
              named('Massue', 'Club', 10),
              named('Frappe énorme', 'Mighty Blow', 16),
            ],
        'phases': ?phases,
      };

  Matcher refusal(String text) => throwsA(isA<FormatException>()
      .having((e) => e.message, 'message', contains(text)));

  List<Object?> jsonOf(Iterable<EnemyIntent> intents) =>
      [for (final intent in intents) intent.toJson()];

  test('une phase se lit et s ecrit, l instance et son indice compris', () {
    final json = rage();
    final phase = EnemyPhaseData.fromJson(json);
    expect(phase.below, 50);
    expect(phase.icon, '💢');
    expect(phase.nameOf('fr'), 'la rage');
    expect(phase.nameOf('en'), 'rage');
    expect(phase.stateOf('fr'), 'En rage');
    expect(phase.stateOf('en'), 'Enraged');
    expect(phase.shoutOf('fr'), 'Rage !');
    expect(phase.shoutOf('en'), 'Rage!');
    expect(phase.spritePath, isNull);
    expect(phase.shadowPath, isNull);
    expect(phase.toJson(), json);

    final awake = {
      ...rage(below: 25),
      'spritePath': 'ogre_awake.png',
      'shadowPath': 'ogre_awake_shadow.png',
    };
    expect(EnemyPhaseData.fromJson(awake).toJson(), awake);

    // Trois phases : la racine, la rage sans sprite, l'éveil avec le sien,
    // puis une dernière sans sprite, qui garde celui de l'éveil (A12).
    final data = EnemyData.fromJson(ogre(phases: [
      rage(below: 75),
      awake,
      rage(below: 10, intents: [named('Massue', 'Club', 30)]),
    ]));
    expect(data.phases, hasLength(3));
    expect(data.spriteAt(0, heroClass: null), (spritePath: 'ogre.png', shadowPath: 'ogre_shadow.png'));
    expect(data.spriteAt(1, heroClass: null), (spritePath: 'ogre.png', shadowPath: 'ogre_shadow.png'));
    expect(data.spriteAt(2, heroClass: null),
        (spritePath: 'ogre_awake.png', shadowPath: 'ogre_awake_shadow.png'));
    expect(data.spriteAt(3, heroClass: null),
        (spritePath: 'ogre_awake.png', shadowPath: 'ogre_awake_shadow.png'));
    expect(jsonOf(data.intentsAt(0)), jsonOf(data.intents));
    expect(jsonOf(data.intentsAt(1)), rage()['intents']);
    expect(jsonOf(data.intentsAt(3)), [named('Massue', 'Club', 30)]);

    final enraged = instance(data).copyWith(phaseIndex: 1);
    expect(instance(data).phaseIndex, 0);
    expect(enraged.phaseIndex, 1);
    expect(enraged.copyWith(intentStep: 2).phaseIndex, 1);
    expect(jsonOf(enraged.currentIntents), rage()['intents']);
    expect(enraged.currentIntentMode, IntentMode.cycle);
  });

  group('la phase qui fait entrer (A18)', () {
    Map<String, dynamic> entrant({int attack = 3}) =>
        {'enemyId': 'rat_test', 'maxHp': 8, 'attack': attack};

    test('onEnter se lit et s ecrit ; hors de allIntents', () {
      final json = {
        ...rage(),
        'onEnter': [entrant(), entrant(attack: 5)],
      };
      final phase = EnemyPhaseData.fromJson(json);
      expect([for (final values in phase.onEnter) values.attack], [3, 5]);
      expect(phase.toJson(), json);
      expect(EnemyPhaseData.fromJson(rage()).onEnter, isEmpty);

      // Deux entrants n'engagent pas la règle de l'invocation unique.
      final data = EnemyData.fromJson(ogre(
        intents: [
          {
            'effects': [summon()],
          },
        ],
        phases: [json],
      ));
      expect(data.summonSpec, (enemyId: 'rat_test', max: 2));
    });

    test('refus, nommes', () {
      for (final (onEnter, message) in <(Object?, String)>[
        (null, '`onEnter` est une liste, non vide'),
        ([], '`onEnter` est une liste, non vide'),
        (entrant(), '`onEnter` est une liste, non vide'),
        (['rat_test'], '`onEnter[0]`'),
        ([entrant(), entrant(attack: 0)], '`onEnter[1]`'),
        ([{...entrant(), 'max': 1}], '`onEnter[0]`'),
      ]) {
        expect(
          () => EnemyData.fromJson(ogre(phases: [
            {...rage(), 'onEnter': onEnter},
          ])),
          refusal(message),
          reason: '$onEnter',
        );
        expect(
          () => EnemyData.fromJson(ogre(phases: [
            {...rage(), 'onEnter': onEnter},
          ])),
          refusal('`ogre_test`, `phases[0]`'),
        );
      }
    });
  });

  test('une phase muette : icone, nom, etat et cri absents ensemble, sauf sur '
      'un boss (A37)', () {
    final mute = {'below': 50, 'intents': rage()['intents']};
    final phase = EnemyPhaseData.fromJson(mute);
    expect(phase.isMute, isTrue);
    expect(phase.toJson(), mute);
    expect(EnemyPhaseData.fromJson(rage()).isMute, isFalse);
    expect(EnemyData.fromJson(ogre(phases: [mute])).phases.single.isMute, isTrue);

    expect(
      () => EnemyData.fromJson(
        ogre(phases: [mute])
          ..remove('tier')
          ..['boss'] = 'foret'
          ..['headPath'] = 'ogre_test_head.png',
      ),
      refusal('`ogre_test`, `phases[0]` : `icon`, son nom, son état et son cri '
          'sont exigés sur un boss'),
    );
  });

  group('la phase au bout d un nombre de tours (A11, A14, A15)', () {
    test('elle se lit hors des seuils : ni phase, ni intentions', () {
      final egg = EnemyData.fromJson(oeufJson());
      expect([for (final phase in egg.phases) phase.below], [67, 34]);
      expect(egg.allIntents, hasLength(3));
      expect(egg.hatching!.afterTurns, 2);
      expect(egg.hatching!.values.enemyId, 'eclose_test');
      expect(egg.hatching!.shares, [100, 80, 60]);
      expect(egg.summonSpec, isNull);
      expect(egg.callsEnemies, isFalse);
      expect(EnemyData.fromJson(ogre(phases: [rage()])).hatching, isNull);
    });

    test('refus, nommes', () {
      Map<String, dynamic> hatching([Map<String, dynamic> over = const {}]) =>
          {...(oeufJson()['phases'] as List).last as Map<String, dynamic>, ...over};
      Map<String, dynamic> becoming(Map<String, dynamic> over) => hatching({
            'becomes': {...hatching()['becomes'] as Map<String, dynamic>, ...over},
          });
      Map<String, dynamic> egg(List<Object?> phases) =>
          {...oeufJson(), 'phases': phases};
      final below = (oeufJson()['phases'] as List).sublist(0, 2);

      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'avec below',
          egg([...below, hatching({'below': 10})]),
          '`phases[2]` : exactement un de `below` ou `afterTurns`',
        ),
        (
          'ni l un ni l autre',
          egg([...below, hatching()..remove('afterTurns')]),
          '`phases[2]` : exactement un de `below` ou `afterTurns`',
        ),
        (
          'pas la derniere',
          egg([below.first, hatching(), below.last]),
          '`phases[1]` : une phase `afterTurns` est la dernière',
        ),
        (
          'deux',
          egg([...below, hatching(), hatching()]),
          '`phases[2]` : une phase `afterTurns` est la dernière',
        ),
        for (final turns in <Object?>[0, 1.5, '2', null])
          (
            'afterTurns $turns',
            {...oeufJson(afterTurns: turns)},
            '`phases[2]` : `afterTurns` est un entier, au moins 1',
          ),
        (
          'sans becomes',
          egg([...below, hatching()..remove('becomes')]),
          '`phases[2]` : `becomes` est exigé',
        ),
        (
          'des intentions',
          egg([...below, hatching({'intents': oeufJson()['intents']})]),
          '`phases[2]` : clé `intents` refusée',
        ),
        (
          'becomes : une cle de trop',
          egg([...below, becoming({'max': 1})]),
          '`phases[2]` : `becomes` : ',
        ),
        for (final shares in <Object?>[
          null,
          [],
          80,
          [100, 80, 0],
          [100, 80, 101],
          [100, 80, 60.5],
        ])
          (
            'shares $shares',
            egg([...below, becoming({'shares': shares})]),
            '`phases[2]` : `becomes` : `shares` est une liste',
          ),
        (
          'une part par phase quittee',
          egg([below.first, hatching()]),
          '`phases[1]` : 3 `shares` pour 2 phases à quitter',
        ),
        (
          'un compte a rebours sans eclosion',
          egg(below),
          '`oeuf_test` : un `countdown` exige une phase `afterTurns`',
        ),
        (
          'sur un boss',
          {
            ...oeufJson(),
            'boss': 'foret',
            'headPath': 'oeuf_test_head.png',
            'phases': [hatching()],
          },
          '`phases[0]` : une phase `afterTurns` ne va pas sur un boss',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(
          () => EnemyData.fromJson(json),
          throwsA(isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('`oeuf_test`'), contains(message)),
          )),
          reason: label,
        );
      }
    });
  });

  group('les deux phases soeurs et l ouverture (A16, A17)', () {
    test('elles se lisent au meme seuil, dans l ordre, l ouverture a part du '
        'cycle ; aller-retour toJson', () {
      final mother = EnemyData.fromJson(mereJson());
      expect([for (final phase in mother.phases) phase.below], [50, 50]);
      expect(
        [for (final phase in mother.phases) phase.when],
        [PhaseCondition.hasMinion, PhaseCondition.noMinion],
      );
      expect(mother.openingAt(0), isEmpty);
      expect(mother.openingAt(1).single.lead.isDevour, isTrue);
      expect(mother.intentsAt(1), hasLength(3));
      expect(mother.allIntents, hasLength(3 + 4 + 4));
      // Un ennemi qui devore n est pas un soutien (A23).
      expect(mother.isSupport, isFalse);
      expect(mother.summonSpec, (enemyId: 'oeuf_test', max: 2));
      expect(
        [for (final phase in mother.phases) phase.toJson()],
        mereJson()['phases'],
      );
    });

    test('cutsIntent se lit a cote d une ouverture, et se reecrit ; absente, '
        'la phase ne coupe rien', () {
      final [hungry, angry] =
          (mereJson()['phases'] as List).cast<Map<String, dynamic>>();
      final json = {
        ...mereJson(),
        'phases': [{...hungry, 'cutsIntent': true}, angry],
      };

      final mother = EnemyData.fromJson(json);

      expect([for (final phase in mother.phases) phase.cutsIntent],
          [true, false]);
      expect([for (final phase in mother.phases) phase.toJson()],
          json['phases']);
    });

    test('withTraits et withSummon gardent chaque cle neuve', () {
      for (final copy in [
        mereTest.withTraits(const [DodgeTrait(20)]),
        mereTest.withSummon(mereTest.summon!),
      ]) {
        expect(copy.phases, mereTest.phases);
        expect(copy.openingAt(1), same(mereTest.openingAt(1)));
        expect(copy.intents.first.skipUnless, IntentCondition.canSummon);
      }
    });

    test('refus, nommes', () {
      final [hungry, angry] =
          (mereJson()['phases'] as List).cast<Map<String, dynamic>>();
      Map<String, dynamic> mother(List<Object?> phases) =>
          {...mereJson(), 'phases': phases};
      Map<String, dynamic> windUp() => {
            'effects': [
              {'type': 'wind_up', 'target': 'self'},
            ],
          };
      final blow = {
        'effects': [damage(8)],
      };
      const pair = 'deux phases sœurs vont ensemble';

      final cases = <(String, Map<String, dynamic>, String)>[
        ('has_minion seule', mother([hungry]), '`phases[0]` : $pair'),
        ('no_minion seule', mother([angry]), '`phases[0]` : $pair'),
        ('a l envers', mother([angry, hungry]), '`phases[0]` : $pair'),
        (
          'a deux seuils',
          mother([hungry, {...angry, 'below': 40}]),
          '`phases[1]` : $pair',
        ),
        (
          'une soeur sans condition',
          mother([hungry, {...angry}..remove('when')]),
          '`phases[1]` : $pair',
        ),
        (
          'une troisieme phase au meme seuil',
          mother([hungry, angry, {...angry}..remove('when')]),
          '`phases[2]` : `below` 50 ne descend pas sous 50',
        ),
        (
          'une condition inconnue',
          mother([{...hungry, 'when': 'can_summon'}, angry]),
          '`phases[0]` : condition `can_summon` inconnue — admises : '
              '`has_minion`, `no_minion`',
        ),
        (
          'une entree sur une soeur',
          mother([
            {
              ...hungry,
              'onEnter': [
                {'enemyId': 'rat_test', 'maxHp': 4, 'attack': 2},
              ],
            },
            angry,
          ]),
          '`phases[0]` : `onEnter` ne va pas avec `when`',
        ),
        (
          'has_minion sans ouverture',
          mother([{...hungry}..remove('opening'), angry]),
          '`phases[0]` : `when: has_minion` exige `opening`',
        ),
        for (final opening in <Object?>[<Object?>[], 'festin', null])
          (
            'ouverture $opening',
            mother([{...hungry, 'opening': opening}, angry]),
            '`phases[0]` : `opening` est une liste, non vide',
          ),
        (
          'une intention fautive',
          mother([
            {
              ...hungry,
              'opening': [
                blow,
                {
                  'effects': [
                    {'type': 'draw', 'value': 1, 'target': 'hero'},
                  ],
                },
              ],
            },
            angry,
          ]),
          "`phases[0]` : `opening[1]` : `draw` vers `hero` n'est pas un effet",
        ),
        for (final over in <Map<String, dynamic>>[
          {'weight': 1},
          {
            'when': 'can_summon',
            'effects': [summon()],
          },
          {
            'skipUnless': 'can_summon',
            'effects': [summon()],
          },
        ])
          (
            'ouverture sous ${over.keys.first}',
            mother([
              {
                ...hungry,
                'opening': [
                  {...blow, ...over},
                ],
              },
              angry,
            ]),
            '`phases[0]` : `opening[0]` : une ouverture se joue toujours, sans '
                '`weight`, ni `when`, ni `skipUnless`',
          ),
        (
          'un elan ferme l ouverture, le cycle n ouvre pas par un coup',
          mother([
            {
              ...hungry,
              'opening': [windUp()],
            },
            angry,
          ]),
          '`phases[0]` : `opening[0]` : un élan (`wind_up`) montre le coup qui '
              "le suit — l'intention 0 n'ouvre pas",
        ),
        (
          'apres un elan, une ouverture sans coup',
          {
            ...mother([hungry, angry]),
            'intents': [windUp(), blow],
          },
          "`phases[0]` : après l'élan (`wind_up`) d'une liste précédente",
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(
          () => EnemyData.fromJson(json),
          throwsA(isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('`mere_test`'), contains(message)),
          )),
          reason: label,
        );
      }

      // Un elan peut fermer l ouverture quand un coup ouvre le cycle ; une
      // phase plus profonde peut suivre une paire.
      for (final json in [
        mother([
          {
            ...hungry,
            'opening': [windUp()],
            'intents': [blow],
          },
          {
            ...angry,
            'intents': [blow],
          },
        ]),
        mother([hungry, angry, rage(below: 20)]),
      ]) {
        expect(() => EnemyData.fromJson(json), returnsNormally);
      }
    });
  });

  test('chaque refus, nomme', () {
    final cases = <(Map<String, dynamic>, String)>[
      (ogre(phases: []), '`ogre_test` : `phases` est une liste, non vide'),
      (ogre(phases: 'rage'), '`ogre_test` : `phases` est une liste, non vide'),
      (ogre(phases: ['rage']), '`ogre_test`, `phases[0]` : une phase est un objet'),
      for (final below in <Object?>[0, 100, 50.5, '50', null])
        (
          ogre(phases: [rage()..['below'] = below]),
          '`ogre_test`, `phases[0]` : `below` est un entier de 1 à 99',
        ),
      (
        ogre(phases: [rage(), rage()]),
        '`ogre_test`, `phases[1]` : `below` 50 ne descend pas sous 50',
      ),
      (
        ogre(phases: [rage(below: 40), rage(below: 60)]),
        '`ogre_test`, `phases[1]` : `below` 60 ne descend pas sous 40',
      ),
      (
        ogre(phases: [rage()..remove('intents')]),
        '`ogre_test`, `phases[0]` : `intents` est exigée, et non vide',
      ),
      (
        ogre(phases: [rage(intents: [])]),
        '`ogre_test`, `phases[0]` : `intents` est exigée, et non vide',
      ),
      (
        ogre(phases: [
          rage(intents: [
            named('Massue', 'Club', 13),
            {
              'effects': [
                {'type': 'draw', 'value': 1, 'target': 'hero'},
              ],
            },
          ]),
        ]),
        "`ogre_test`, `phases[0]` : intention 1 : `draw` vers `hero` n'est pas "
            "un effet d'ennemi",
      ),
      (
        ogre(phases: [
          rage(intents: [
            {...named('Massue', 'Club', 13), 'weight': 2},
            named('Frappe énorme', 'Mighty Blow', 20),
          ]),
        ]),
        '`ogre_test`, `phases[0]` : `weight` est sur toutes les intentions, ou '
            'sur aucune',
      ),
      (
        ogre(phases: [
          rage(intents: [
            {
              'when': 'can_summon',
              'effects': [summon()],
            },
            {...named('Massue', 'Club', 13), 'weight': 1},
          ]),
        ]),
        '`ogre_test`, `phases[0]` : `weight` et `when` ne vont pas sur un même '
            'ennemi',
      ),
      for (final icon in <Object?>['', null])
        (
          ogre(phases: [rage()..['icon'] = icon]),
          '`ogre_test`, `phases[0]` : `icon` est exigée, un émoji non vide',
        ),
      for (final pair in ['name', 'state', 'shout'])
        for (final broken in <Map<String, dynamic> Function()>[
          () => rage()..remove('${pair}_fr'),
          () => rage()..remove('${pair}_en'),
          () => rage()
            ..remove('${pair}_fr')
            ..remove('${pair}_en'),
          () => rage()..['${pair}_fr'] = '',
          () => rage()..['${pair}_en'] = '',
        ])
          (
            ogre(phases: [broken()]),
            '`ogre_test`, `phases[0]` : `${pair}_fr` et `${pair}_en` sont '
                'exigés ensemble, non vides',
          ),
      for (final sprites in <Map<String, dynamic>>[
        {'spritePath': 'ogre_rage.png'},
        {'shadowPath': 'ogre_rage_shadow.png'},
        {'spritePath': '', 'shadowPath': 'ogre_rage_shadow.png'},
        {'spritePath': 'ogre_rage.png', 'shadowPath': ''},
      ])
        (
          ogre(phases: [
            {...rage(), ...sprites},
          ]),
          '`ogre_test`, `phases[0]` : `spritePath` et `shadowPath` vont '
              'ensemble, non vides',
        ),
      (
        ogre(phases: [rage()..['bellow'] = 50]),
        '`ogre_test`, `phases[0]` : clé `bellow` refusée sur une phase',
      ),
      (
        ogre(
          intents: [
            {
              'effects': [summon()],
            },
            named('Massue', 'Club', 10),
          ],
          phases: [
            rage(intents: [
              {
                'effects': [summon(max: 1)],
              },
            ]),
          ],
        ),
        '`ogre_test` : deux `summon` qui ne nomment pas le même `enemyId` et '
            'le même `max`',
      ),
    ];
    for (final (json, message) in cases) {
      expect(() => EnemyData.fromJson(json), refusal(message), reason: message);
    }
  });

  test(
      'chaque liste a son mode : une phase ponderee sous une racine en cycle '
      'est admise', () {
    final data = EnemyData.fromJson(ogre(phases: [
      rage(intents: [
        {...named('Massue', 'Club', 13), 'weight': 2},
        {...named('Frappe énorme', 'Mighty Blow', 20), 'weight': 1},
      ]),
      rage(below: 25, intents: [
        {
          'when': 'can_summon',
          'effects': [summon()],
        },
        named('Massue', 'Club', 13),
      ]),
    ]));
    expect(data.intentModeAt(0), IntentMode.cycle);
    expect(data.intentModeAt(0), IntentMode.cycle);
    expect(data.intentModeAt(1), IntentMode.weighted);
    expect(data.intentModeAt(2), IntentMode.conditional);
    final weighted = instance(data).copyWith(phaseIndex: 1);
    expect(weighted.currentIntentMode, IntentMode.weighted);

    // Et l'inverse : une racine pondérée sous laquelle une phase cycle.
    final inverse = EnemyData.fromJson(ogre(
      intents: [
        {...named('Massue', 'Club', 10), 'weight': 1},
        {...named('Frappe énorme', 'Mighty Blow', 16), 'weight': 1},
      ],
      phases: [rage()],
    ));
    expect(inverse.intentModeAt(0), IntentMode.weighted);
    expect(inverse.intentModeAt(1), IntentMode.cycle);
  });

  test('une invocation de phase est vue par summonSpec et resolveSummons', () {
    final data = EnemyData.fromJson(ogre(phases: [
      rage(intents: [
        {
          'effects': [summon(max: 1)],
        },
        named('Massue', 'Club', 13),
      ]),
    ]));
    expect(data.summonSpec, (enemyId: 'rat_test', max: 1));
    expect(data.allIntents, hasLength(5));

    final resolved = resolveSummons([data, ratTest]);
    expect(resolved.faults, isEmpty);
    final ogreResolved =
        resolved.enemies.firstWhere((enemy) => enemy.id == 'ogre_test');
    expect(ogreResolved.summon!.enemy.id, 'rat_test');
    expect(ogreResolved.summon!.max, 1);
    expect(ogreResolved.phases, hasLength(1));

    // Une invocation `can_summon` de phase exige le pluriel de l'invoqué,
    // comme à la racine : le Slime de test n'en a pas.
    final conditional = EnemyData.fromJson(ogre(phases: [
      rage(intents: [
        {
          'when': 'can_summon',
          'effects': [
            {...summon(), 'enemyId': 'slime_test'},
          ],
        },
        named('Massue', 'Club', 13),
      ]),
    ]));
    expect(
      resolveSummons([conditional, slimeTest]).faults,
      [
        '`slime_test`, invoqué par `ogre_test` sous `can_summon`, exige '
            '`name_plural_fr` et `name_plural_en`',
      ],
    );
  });

  test('sans phases, l ennemi d aujourd hui', () async {
    final data = EnemyData.fromJson(ogre());
    expect(data.phases, isEmpty);
    expect(jsonOf(data.allIntents), jsonOf(data.intents));
    expect(jsonOf(data.intentsAt(0)), jsonOf(data.intents));
    expect(data.spriteAt(0, heroClass: null),
        (spritePath: 'ogre.png', shadowPath: 'ogre_shadow.png'));

    final enemy = instance(data);
    expect(enemy.phaseIndex, 0);
    expect(jsonOf(enemy.currentIntents), jsonOf(data.intents));

    // Aucun des fichiers livrés ne porte de phase (A1), hors l'Ogre et la
    // Gargouille de la vague 6 (B10), le Démon de la vague 9 (B280), les
    // boss et la Couvée de la vague 10 (C3 à C6), deux des boss du
    // Cimetière (biomes, vague 2, M47), les trois du Donjon (vague 3), deux
    // de ceux des Enfers (vague 4), le Cultiste et les trois boss des Abysses
    // (vague 5), le boss final (vague 6), les heros vainqueurs (vague 7).
    final registry = await loadGameDataRegistry(rootBundle);
    expect(registry.enemies, isNotEmpty);
    expect(
      {
        for (final shipped in registry.enemies)
          if (shipped.phases.isNotEmpty) shipped.id,
      },
      {
        'ogre_bourrin',
        'gargouille_animee',
        'demon_enchaine',
        'mere_araignees',
        'roi_slimes',
        'seigneur_cornu',
        'couvee',
        'fossoyeur',
        'sonneur_glas',
        'bete_cage',
        'hobgobelin_pillard',
        'gardien_gouffre',
        'juge_damnes',
        'marchand_ames',
        'cultiste',
        'passeur',
        'reflet',
        'tentatrice',
        'premier_heros',
        'berserker_oublie',
        'mage_oubliee',
        'paladin_oublie',
      },
    );
    for (final shipped in registry.enemies) {
      expect(
          jsonOf(shipped.allIntents),
          jsonOf([
            ...shipped.intents,
            for (final phase in shipped.phases)
              ...[...phase.opening, ...phase.intents],
            ?shipped.crossing?.landing,
          ]),
          reason: shipped.id);
    }
  });

  test('withSummon et withTraits gardent les phases', () {
    final data = EnemyData.fromJson(ogre(phases: [
      rage(),
      {
        ...rage(below: 25),
        'spritePath': 'ogre_awake.png',
        'shadowPath': 'ogre_awake_shadow.png',
      },
    ]));
    final expected = [for (final phase in data.phases) phase.toJson()];
    for (final copy in [
      data.withTraits(const [DodgeTrait(20)]),
      data.withSummon(SummonLink(ratTest, 1)),
    ]) {
      expect([for (final phase in copy.phases) phase.toJson()], expected);
      expect(copy.spriteAt(2, heroClass: null),
          (spritePath: 'ogre_awake.png', shadowPath: 'ogre_awake_shadow.png'));
    }
  });
}
