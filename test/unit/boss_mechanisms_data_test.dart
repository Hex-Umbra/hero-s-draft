import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'summon_fixtures.dart' show instance, ratTest;

/// Les mécanismes des boss du Cimetière, en donnée (biomes, vague 2, C1 à C3) :
/// l'enterrement, le déterrement, le glas, le pas gardé et la chute en pièces.
/// Aucun ennemi livré ne les écrit : ceux d'ici n'existent que pour les tests.
void main() {
  Map<String, dynamic> blow(int value, {int? perBuried, int? hits}) => {
        'type': 'damage',
        'value': value,
        'hits': ?hits,
        'perBuried': ?perBuried,
        'target': 'hero',
      };
  Map<String, dynamic> bury({Object? value = 1, Object? max = 3}) =>
      {'type': 'bury', 'value': value, 'max': max, 'target': 'hero'};
  Map<String, dynamic> intent(List<Map<String, dynamic>> effects) =>
      {'effects': effects};

  Map<String, dynamic> phase(
    List<Map<String, dynamic>> intents, {
    int below = 50,
    Object? keepStep,
    Object? cutsIntent,
    Object? opening,
  }) =>
      {
        'below': below,
        'keepStep': ?keepStep,
        'cutsIntent': ?cutsIntent,
        'icon': '⚰️',
        'name_fr': 'la fosse ouverte',
        'name_en': 'the open grave',
        'state_fr': 'Fosse ouverte',
        'state_en': 'Open grave',
        'shout_fr': 'La terre pèse !',
        'shout_en': 'The earth weighs!',
        'opening': ?opening,
        'intents': intents,
      };

  Map<String, dynamic> unearth({Object? value = 20}) =>
      {'type': 'unearth', 'value': value};
  Map<String, dynamic> toll({Object? every, Object? effects}) => {
        'type': 'toll',
        'every': every ?? [6, 4],
        'effects': effects ?? [blow(30)],
      };

  Map<String, dynamic> enemy({
    String id = 'porteur_test',
    Object? intents,
    Object? phases,
    Object? traits,
    Object? collapse,
  }) =>
      {
        'id': id,
        'name_fr': 'Porteur',
        'name_en': 'Bearer',
        'maxHp': 100,
        'baseDamage': 5,
        'spritePath': 'porteur_test.png',
        'shadowPath': 'porteur_test_shadow.png',
        'intents': intents ??
            [
              intent([blow(5), bury()]),
              intent([blow(9)]),
            ],
        'phases': ?phases,
        'traits': ?traits,
        'collapse': ?collapse,
      };

  /// Une pièce et ce qu'elle coûte, son cri compris.
  Map<String, dynamic> piece(String enemyId, Map<String, Object> cost) => {
        'enemyId': enemyId,
        ...cost,
        'broken_fr': 'La pièce se brise !',
        'broken_en': 'The piece shatters!',
      };

  Map<String, dynamic> collapse({
    Object? afterTurns = 2,
    Object? share = 50,
    Object? pieces,
  }) =>
      {
        'afterTurns': afterTurns,
        'share': share,
        'pieces': pieces ??
            [
              piece('crane_test', {'brokenShare': 25}),
              piece('cotes_test', {'armor': 6}),
              piece('epee_test', {'brokenAttack': 50}),
            ],
        'rise_fr': 'Il se relève !',
        'rise_en': 'It rises!',
        'defeat_fr': 'Il est vaincu',
        'defeat_en': 'It is defeated',
      };

  /// Un os : invoqué seulement, sans coup ni intention.
  Map<String, dynamic> bone(
    String id, {
    bool summonedOnly = true,
    int baseDamage = 0,
    Object? intents,
    Object? phases,
    Object? traits,
    Object? collapse,
  }) =>
      {
        'id': id,
        'name_fr': 'Os',
        'name_en': 'Bone',
        'maxHp': 10,
        'baseDamage': baseDamage,
        'summonedOnly': summonedOnly,
        'spritePath': '$id.png',
        'shadowPath': '${id}_shadow.png',
        'intents': ?intents,
        'phases': ?phases,
        'traits': ?traits,
        'collapse': ?collapse,
      };

  /// Le porteur de tous les mécanismes à la fois.
  Map<String, dynamic> bearer() => enemy(
        phases: [
          phase(
            [
              intent([blow(5), bury()]),
              intent([blow(9, perBuried: 2)]),
            ],
            keepStep: true,
          ),
        ],
        traits: [unearth(), toll()],
        collapse: collapse(),
      );

  Matcher refusing(String id, String key, String why) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          allOf(contains('`$id`'), contains('`$key`'), contains(why)),
        ),
      );

  test('chaque refus de bury, toll, unearth, perBuried, keepStep et collapse '
      'nomme l ennemi et la cle', () {
    final plain = [
      intent([blow(5)]),
      intent([blow(9)]),
    ];
    final hidden = [
      for (final i in plain) {...i, 'shelter': true},
    ];
    // (cas, fichier, clé nommée, raison).
    final cases = <(String, Map<String, dynamic>, String, String)>[
      // bury : un complément de coup.
      (
        'bury en tete',
        enemy(intents: [
          intent([bury()]),
        ]),
        'bury',
        'est un complément',
      ),
      (
        'bury apres autre chose qu un coup',
        enemy(intents: [
          intent([
            {'type': 'armor', 'value': 3, 'target': 'self'},
            bury(),
          ]),
        ]),
        'armor',
        "un complément ne suit qu'un `damage`",
      ),
      (
        'bury sans max',
        enemy(intents: [
          intent([
            blow(5),
            {'type': 'bury', 'value': 1, 'target': 'hero'},
          ]),
        ]),
        'max',
        '`bury` exige',
      ),
      (
        'une fosse sans place',
        enemy(intents: [
          intent([blow(5), bury(max: 0)]),
        ]),
        'max',
        'au moins 1',
      ),
      for (final value in [0, 2])
        (
          '$value carte par coup',
          enemy(intents: [
            intent([blow(5), bury(value: value)]),
          ]),
          'value',
          'une seule carte',
        ),
      (
        'deux fosses de tailles differentes',
        enemy(intents: [
          intent([blow(5), bury()]),
          intent([blow(5), bury(max: 2)]),
        ]),
        'bury',
        'le même `max`',
      ),
      // perBuried : un champ de coup.
      (
        'perBuried hors d un coup',
        enemy(intents: [
          intent([
            {'type': 'armor', 'value': 3, 'perBuried': 2, 'target': 'self'},
          ]),
        ]),
        'perBuried',
        'ne se lit que sur un `damage`',
      ),
      (
        'perBuried sous 1',
        enemy(intents: [
          intent([blow(5, perBuried: 0), bury()]),
        ]),
        'perBuried',
        'au moins 1',
      ),
      (
        'perBuried sans bury',
        enemy(intents: [
          intent([blow(5, perBuried: 2)]),
        ]),
        'perBuried',
        'exige un `bury`',
      ),
      // unearth : un trait chiffré.
      (
        'unearth sous 1',
        enemy(traits: [unearth(value: 0)]),
        'unearth',
        'au moins 1',
      ),
      (
        'unearth a chance',
        enemy(traits: [
          {...unearth(), 'chance': 20},
        ]),
        'unearth',
        'refuse `chance`',
      ),
      (
        'unearth sans bury',
        enemy(intents: plain, traits: [unearth()]),
        'unearth',
        'exige un `bury`',
      ),
      // toll : un trait au compte de cartes par phase.
      (
        'every hors du glas',
        enemy(traits: [
          {...unearth(), 'every': [6]},
        ]),
        'every',
        'ne se lit que sur `toll`',
      ),
      for (final every in <Object>[
        6,
        <int>[],
        [0],
        ['6'],
      ])
        (
          'un compte fautif : $every',
          enemy(traits: [toll(every: every)]),
          'every',
          'au moins 1',
        ),
      (
        'un compte de trop pour les phases',
        enemy(traits: [
          toll(every: [6, 4]),
        ]),
        'every',
        '2 valeurs pour 1 phase',
      ),
      (
        'un compte manquant pour les phases',
        enemy(phases: [phase(plain)], traits: [
          toll(every: [6]),
        ]),
        'every',
        '1 valeur pour 2 phases',
      ),
      for (final (label, effects) in [
        ('absent', <Object>[]),
        ('double', [blow(3), blow(3)]),
        ('a deux coups', [blow(3, hits: 2)]),
        (
          'qui n est pas un coup',
          [
            {
              'type': 'apply_status',
              'statusId': 'freeze',
              'value': 1,
              'target': 'hero',
            },
          ],
        ),
      ])
        (
          'un glas $label',
          enemy(traits: [
            toll(every: [6], effects: effects),
          ]),
          'toll',
          'un unique coup vers le héros',
        ),
      (
        'un glas sous 1',
        enemy(traits: [
          toll(every: [6], effects: [blow(0)]),
        ]),
        'damage',
        'au moins 1',
      ),
      (
        'un glas qui compte une fosse sans bury',
        enemy(intents: plain, traits: [
          toll(every: [6], effects: [blow(3, perBuried: 2)]),
        ]),
        'perBuried',
        'exige un `bury`',
      ),
      // keepStep : une clé de phase.
      (
        'keepStep qui n est pas un booleen',
        enemy(phases: [phase(plain, keepStep: 1)]),
        'keepStep',
        'un booléen',
      ),
      // cutsIntent : une clé de phase, qui exige une ouverture.
      (
        'cutsIntent qui n est pas un booleen',
        enemy(phases: [
          phase(plain, cutsIntent: 1, opening: [
            intent([blow(3)]),
          ]),
        ]),
        'cutsIntent',
        'un booléen',
      ),
      (
        'cutsIntent sans ouverture',
        enemy(phases: [phase(plain, cutsIntent: true)]),
        'cutsIntent',
        '`opening`',
      ),
      (
        'cutsIntent vers un coup qui a besoin d Armure',
        enemy(phases: [
          phase(plain, cutsIntent: true, opening: [
            {
              ...intent([blow(3)]),
              'needs': 'armor',
              'broken_fr': 'Brisé !',
              'broken_en': 'Broken!',
            },
          ]),
        ]),
        'needs',
        '`cutsIntent`',
      ),
      // shelter : jamais toute une liste, l'ouverture à part.
      for (final (where, json) in [
        ('`porteur_test`', enemy(intents: hidden)),
        (
          '`phases[0]`',
          enemy(phases: [
            phase(hidden, opening: [
              intent([blow(3)]),
            ]),
          ]),
        ),
      ])
        ('un cycle tout a l abri : $where', json, 'shelter', where),
      (
        'keepStep avec une ouverture',
        enemy(phases: [
          phase(plain, keepStep: true, opening: [
            intent([blow(3)]),
          ]),
        ]),
        'keepStep',
        '`opening`',
      ),
      (
        'keepStep sur une liste tiree',
        enemy(phases: [
          phase(
            [
              for (final i in plain) {...i, 'weight': 1},
            ],
            keepStep: true,
          ),
        ]),
        'keepStep',
        "d'un cycle à un autre",
      ),
      (
        'keepStep apres une liste tiree',
        enemy(
          intents: [
            for (final i in plain) {...i, 'weight': 1},
          ],
          phases: [phase(plain, keepStep: true)],
        ),
        'keepStep',
        "d'un cycle à un autre",
      ),
      (
        'keepStep vers une liste d une autre longueur',
        enemy(phases: [
          phase([plain.first], keepStep: true),
        ]),
        'keepStep',
        '1 intention pour 2',
      ),
      (
        'keepStep qui ferait montrer a un elan autre chose qu un coup',
        enemy(
          intents: [
            intent([
              {'type': 'wind_up', 'target': 'self'},
            ]),
            intent([blow(9)]),
          ],
          phases: [
            phase(
              [
                intent([blow(5)]),
                intent([
                  {'type': 'armor', 'value': 3, 'target': 'self'},
                ]),
              ],
              keepStep: true,
            ),
          ],
        ),
        'wind_up',
        'intention 1',
      ),
      // collapse : un bloc d'ennemi.
      (
        'collapse qui n est pas un objet',
        enemy(collapse: [1]),
        'collapse',
        'un objet',
      ),
      (
        'une cle inconnue',
        enemy(collapse: {...collapse(), 'turns': 2}),
        'turns',
        'refusée sur `collapse`',
      ),
      (
        'afterTurns sous 1',
        enemy(collapse: collapse(afterTurns: 0)),
        'afterTurns',
        'au moins 1',
      ),
      for (final share in [0, 101])
        (
          'une part de $share',
          enemy(collapse: collapse(share: share)),
          'share',
          'de 1 à 100',
        ),
      (
        'sans piece',
        enemy(collapse: collapse(pieces: <Object>[])),
        'pieces',
        'non vide',
      ),
      (
        'une piece a la cle inconnue',
        enemy(collapse: collapse(pieces: [
          {'enemyId': 'crane_test', 'hp': 5},
        ])),
        'hp',
        'refusée sur une pièce',
      ),
      (
        'une piece sans espece',
        enemy(collapse: collapse(pieces: [
          {'armor': 5},
        ])),
        'enemyId',
        'exigé',
      ),
      (
        'une piece qui ne coute rien',
        enemy(collapse: collapse(pieces: [
          {'enemyId': 'crane_test'},
        ])),
        'pieces[0]',
        'ce que la briser coûte',
      ),
      for (final (key, value) in [
        ('brokenShare', 0),
        ('brokenShare', 101),
        ('armor', 0),
        ('brokenAttack', 0),
        ('brokenAttack', 101),
      ])
        (
          'une piece a $key $value',
          enemy(collapse: collapse(pieces: [
            {'enemyId': 'crane_test', key: value},
          ])),
          key,
          'reçu `$value`',
        ),
      (
        'deux fois la meme piece',
        enemy(collapse: collapse(pieces: [
          piece('crane_test', {'armor': 5}),
          piece('crane_test', {'brokenShare': 25}),
        ])),
        'crane_test',
        'deux pièces',
      ),
    ];
    for (final (label, json, key, why) in cases) {
      expect(
        () => EnemyData.fromJson(json),
        refusing('porteur_test', key, why),
        reason: label,
      );
    }
  });

  test('un cri manquant est refuse, la cle nommee', () {
    for (final cry in ['rise', 'defeat']) {
      for (final key in ['${cry}_fr', '${cry}_en']) {
        for (final (label, json) in [
          ('absent', {...collapse()}..remove(key)),
          ('vide', {...collapse(), key: ''}),
        ]) {
          expect(
            () => EnemyData.fromJson(enemy(collapse: json)),
            refusing('porteur_test', key, 'exigés ensemble, non vides'),
            reason: '$key $label',
          );
        }
      }
    }
    for (final key in ['broken_fr', 'broken_en']) {
      final bone = piece('crane_test', {'armor': 5});
      for (final (label, json) in [
        ('absent', {...bone}..remove(key)),
        ('vide', {...bone, key: ''}),
      ]) {
        expect(
          () => EnemyData.fromJson(enemy(collapse: collapse(pieces: [json]))),
          refusing('porteur_test', key, 'exigés ensemble, non vides'),
          reason: '$key $label',
        );
      }
    }
  });

  test('un aller-retour garde chaque mecanisme, copies de l ennemi comprises',
      () {
    final json = bearer();
    final read = EnemyData.fromJson(json);
    for (final (label, copy) in [
      ('lu', read),
      ('withTraits', read.withTraits(read.traits)),
      ('withSummon', read.withSummon(SummonLink(ratTest, 1))),
      ('withEntrants', read.withEntrants({ratTest.id: ratTest})),
    ]) {
      expect([for (final i in copy.intents) i.toJson()], json['intents'],
          reason: label);
      expect([for (final p in copy.phases) p.toJson()], json['phases'],
          reason: label);
      expect([for (final t in copy.traits) t.toJson()], json['traits'],
          reason: label);
      expect(copy.collapse!.toJson(), json['collapse'], reason: label);
    }

    expect(read.pitSize, 3);
    final bell = read.traits.whereType<TollTrait>().single;
    expect([bell.cardsAt(0), bell.cardsAt(1)], [6, 4]);
    final fall = read.collapse!;
    expect([fall.riseOf('fr'), fall.riseOf('en')],
        ['Il se relève !', 'It rises!']);
    expect([fall.defeatOf('fr'), fall.defeatOf('en')],
        ['Il est vaincu', 'It is defeated']);
    expect([fall.pieces.first.brokenOf('fr'), fall.pieces.first.brokenOf('en')],
        ['La pièce se brise !', 'The piece shatters!']);
    final plain = EnemyData.fromJson(enemy(intents: [
      intent([blow(5)]),
    ]));
    expect(plain.pitSize, isNull);
    expect(plain.collapse, isNull);
  });

  group('les os d un collapse, au registre', () {
    Map<String, dynamic> king() => enemy(
          id: 'roi_test',
          intents: [
            intent([blow(14)]),
          ],
          collapse: collapse(),
        );
    Map<String, dynamic> summoner(String enemyId) => enemy(
          id: 'appelant_test',
          intents: [
            intent([
              {
                'type': 'summon',
                'value': 1,
                'enemyId': enemyId,
                'max': 1,
                'target': 'self',
              },
            ]),
          ],
        );

    ({List<EnemyData> enemies, List<String> faults}) resolved(
      List<Map<String, dynamic>> files,
    ) =>
        resolveSummons([for (final json in files) EnemyData.fromJson(json)]);

    test('sans intents : admis pour l os d un collapse, refuse pour tout autre '
        'ennemi, un invoque compris', () {
      final (:enemies, :faults) = resolved([
        king(),
        bone('crane_test'),
        bone('cotes_test'),
        bone('epee_test'),
      ]);
      expect(faults, isEmpty);
      expect(enemies.first.entrants.keys,
          ['crane_test', 'cotes_test', 'epee_test']);

      // Lu seul, un ennemi qui se tire ou un boss n'a pas cette tolérance, et
      // une liste vide n'est pas une clé absente.
      for (final json in [
        bone('libre_test', summonedOnly: false),
        bone('vide_test', intents: <Object>[]),
      ]) {
        expect(
          () => EnemyData.fromJson(json),
          refusing(json['id'] as String, 'intents', 'est exigée'),
        );
      }

      // Un invoqué sans intention, qu'aucun collapse ne nomme.
      expect(
        resolved([summoner('muet_test'), bone('muet_test')]).faults.single,
        allOf(contains('`muet_test`'), contains('`intents`'),
            contains('`collapse`')),
      );
    });

    test('chaque espece fautive est une faute, le porteur et l os nommes', () {
      final strike = [
        intent([blow(3)]),
      ];
      // (cas, fichier du crâne ou rien, raison).
      final cases = <(String, Map<String, dynamic>?, String)>[
        ('inconnue', null, 'inconnu au registre'),
        (
          'qui se tire',
          bone('crane_test', summonedOnly: false, intents: strike),
          "n'est pas `summonedOnly`",
        ),
        (
          'a intentions',
          bone('crane_test', intents: strike),
          'écrit des `intents`',
        ),
        (
          'a intentions de phase',
          bone('crane_test', phases: [phase(strike)]),
          'écrit des `intents`',
        ),
        (
          'a Puissance de frappe',
          bone('crane_test', baseDamage: 3),
          'frappe',
        ),
        (
          'a glas',
          bone('crane_test', traits: [
            toll(every: [6]),
          ]),
          'frappe',
        ),
        (
          'qui eclot',
          bone('crane_test', phases: [
            {
              'afterTurns': 2,
              'becomes': {
                'enemyId': 'cotes_test',
                'maxHp': 5,
                'attack': 1,
                'shares': [100],
              },
            },
          ]),
          'éclôt',
        ),
        (
          'qui tombe a son tour',
          bone('crane_test', collapse: collapse()),
          'tombe à son tour',
        ),
      ];
      for (final (label, skull, why) in cases) {
        final (:enemies, :faults) = resolved([
          king(),
          ?skull,
          bone('cotes_test'),
          bone('epee_test'),
        ]);
        expect(
          faults,
          contains(allOf(
            contains('`roi_test`'),
            contains('`collapse`'),
            contains('`crane_test`'),
            contains(why),
          )),
          reason: label,
        );
        expect(enemies.first.entrants.keys, ['cotes_test', 'epee_test'],
            reason: label);
      }
    });
  });

  test('l annonce, la fiche et les icones lisent chaque genre neuf', () {
    final data = EnemyData.fromJson(bearer()).withEntrants({
      for (final id in ['crane_test', 'cotes_test', 'epee_test'])
        id: EnemyData.fromJson(bone(id, intents: [intent([blow(1)])])),
    });
    final carrier = instance(data).copyWith(currentIntent: data.intents.first);
    for (final language in ['fr', 'en']) {
      final l10n = lookupAppLocalizations(Locale(language));
      final sentence = IntentTexts.explanation(
        l10n,
        intent: carrier.effectiveIntent,
        enemyName: 'X',
      );
      expect(sentence, endsWith(l10n.intentThenBuries));
      final sheet = EnemySheetView.of(
        carrier,
        board: [carrier],
        charges: const ChargeCatalog.empty(),
        l10n: l10n,
        locale: language,
      );
      expect(sheet.intentSentence, endsWith(l10n.intentThenBuries));
      expect(sheet.pips, hasLength(2));
      expect(sheet.traits, hasLength(3));

      // Le compte du glas suit la phase.
      String bell(EnemyInstance enemy) => StatusReadout.ofTraits(
            enemy,
            const ChargeCatalog.empty(),
            l10n,
            language,
          ).last.restValue;
      expect(bell(carrier), '6');
      expect(bell(carrier.copyWith(phaseIndex: 1)), '4');
    }
  });
}
