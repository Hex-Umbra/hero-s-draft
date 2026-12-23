import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'faults_fixtures.dart';
import 'shipped_data.dart';

/// La loi en donnée (biomes, vague 4, F10, F12, F14) : `forbids`, `perFault` et
/// `innocent`, leur échelle, leurs copies, leurs refus et leurs phrases.
void main() {
  EnemyInstance magistrate({
    Map<String, dynamic>? json,
    int intent = 0,
    int phase = 0,
    int faults = 0,
    double coefficient = 1,
  }) {
    final data = EnemyData.fromJson(json ?? magistrateJson());
    return CombatController.scaledEnemy(
      data,
      families: const EffectFamilyTable([
        EffectFamilyLine('damage', null, {
          'value': EffectFamily.attack,
          'perFault': EffectFamily.attack,
        }),
      ]),
      coefficient: coefficient,
    ).copyWith(
      currentIntent: data.intents[intent],
      intentStep: 1,
      phaseIndex: phase,
      faults: faults,
    );
  }

  test('la loi, le prix et l innocence se relisent par toJson', () {
    for (final json in [
      lightJson(),
      weighingJson(),
      weighingJson(perFault: 4),
    ]) {
      final intent = EnemyIntent.fromJson(json);
      expect(intent.toJson()['forbids'], json['forbids']);
      expect(intent.toJson()['innocent'], json['innocent']);
      expect(
        intent.lead.toJson()['perFault'],
        (json['effects'] as List).first['perFault'],
      );
      expect(EnemyIntent.fromJson(intent.toJson()).toJson(), intent.toJson());
    }
  });

  test('l intention effective d un ennemi a l echelle garde la loi et '
      'l innocence, telle qu ecrite', () {
    final intent = magistrate(intent: 1, coefficient: 3.5).effectiveIntent!;
    expect(intent.forbids, CardType.skill);
    expect(intent.innocent!.toJson(), innocentJson());
  });

  test('chaque faute pese son prix a l echelle : arrondi d abord, multiplie '
      'ensuite, au prix de la phase', () {
    for (final (phase, faults, price, value) in [
      (0, 0, 5, 15),
      (0, 3, 5, 30),
      (1, 3, 9, 42),
    ]) {
      // 10 x 1,5 ; 3 x 1,5 = 4,5, arrondi a 5 ; 6 x 1,5.
      final lead = magistrate(
        intent: 1,
        phase: phase,
        faults: faults,
        coefficient: 1.5,
      ).effectiveIntent!.lead;
      expect(lead.effect.value, value, reason: '$phase, $faults');
      expect(lead.perFault!.at(phase), price, reason: '$phase, $faults');
    }
  });

  test('un prix seul vaut dans toute phase ; les fautes ne pesent rien sur un '
      'coup sans prix', () {
    final flat = magistrateJson(
      intents: [lightJson(), weighingJson(perFault: 4)],
    );
    for (final phase in [0, 1]) {
      expect(
        magistrate(json: flat, intent: 1, phase: phase, faults: 2)
            .effectiveIntent!
            .lead
            .effect
            .value,
        18,
      );
    }
    expect(magistrate(faults: 2).effectiveIntent!.lead.effect.value, 7);
  });

  test('un elan montre le coup pese, et le prix d une faute', () {
    final json = magistrateJson(
      intents: [
        {
          'effects': [
            {'type': 'wind_up', 'target': 'self'},
          ],
        },
        weighingJson(perFault: 3),
      ],
      phases: const <Object>[],
    )..remove('phases');
    final lead = magistrate(json: json, faults: 2).effectiveIntent!.lead;
    expect(lead.isWindUp, isTrue);
    expect(lead.effect.value, 16);
    expect(lead.perFault!.at(0), 3);
  });

  test('chaque refus de forbids, perFault et innocent nomme la cle', () {
    Map<String, dynamic> weighing(Map<String, Object?> changes) =>
        {...weighingJson(), ...changes};
    Map<String, dynamic> innocent(Map<String, Object?> changes) => weighing({
          'innocent': {...innocentJson(), ...changes},
        });
    // (cas, intentions de la racine, clé nommée, raison).
    final cases = <(String, List<Map<String, dynamic>>, String, String)>[
      for (final type in ['power', 'status', 'Attack', 3, null])
        ('la loi `$type`', [weighing({'forbids': type})], 'forbids', '`attack`'),
      for (final price in [
        0,
        -1,
        2.5,
        '3',
        null,
        <int>[],
        [3, 0],
      ])
        (
          'le prix `$price`',
          [
            weighing({
              'effects': [
                {...blowJson(10), 'perFault': price},
              ],
            }),
          ],
          'perFault',
          'au moins 1',
        ),
      (
        'un prix hors d un coup',
        [
          weighing({
            'effects': [
              {'type': 'armor', 'value': 3, 'perFault': 2, 'target': 'self'},
            ],
          }),
        ],
        'perFault',
        'ne se lit que sur un `damage` vers `hero`',
      ),
      (
        'un prix sans loi',
        [weighingJson()..remove('forbids')],
        'perFault',
        'exige un `forbids`',
      ),
      (
        'un prix de trop',
        [
          weighingJson(perFault: [3, 6, 9]),
        ],
        'perFault',
        '3 valeurs pour 2 phases',
      ),
      (
        'un prix qui manque',
        [
          weighingJson(perFault: [3]),
        ],
        'perFault',
        '1 valeur pour 2 phases',
      ),
      (
        'l innocence sans prix',
        [
          {...lightJson(), 'innocent': innocentJson()},
        ],
        'innocent',
        'exige un coup à `perFault`',
      ),
      ('une innocence qui n est pas un objet', [weighing({'innocent': 2})],
          'innocent', 'un objet'),
      ('une cle inconnue', [innocent({'chance': 20})], 'chance', 'refusée'),
      for (final id in ['might', 'freeze', 'mark', null])
        ('le statut `$id`', [innocent({'statusId': id})], 'statusId',
            'altération à durée'),
      ('une valeur sous 1', [innocent({'value': 0})], 'value', 'au moins 1'),
      ('une duree sous 1', [innocent({'duration': 0})], 'duration',
          'au moins 1'),
      ('un cri vide', [innocent({'shout_en': ''})], 'shout_en', 'non vides'),
    ];
    for (final (label, intents, key, why) in cases) {
      expect(
        // Aucune autre loi que celle du cas : la phase n'en écrit pas.
        () => EnemyData.fromJson(magistrateJson(
          intents: intents,
          phases: [
            phaseJson([
              {
                'effects': [blowJson(7)],
              },
            ])..remove('keepStep'),
          ],
        )),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('`magistrat_test`'), contains('`$key`'),
                contains(why)),
          ),
        ),
        reason: label,
      );
    }
  });

  test('un glas ne porte pas de prix : aucune intention ne le remettrait a '
      'zero', () {
    expect(
      () => EnemyData.fromJson(magistrateJson(traits: [
        {
          'type': 'toll',
          'every': [3, 2],
          'effects': [blowJson(5, perFault: 2)],
        },
      ])),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'message',
        allOf(contains('`perFault`'), contains('`toll`')),
      )),
    );
  });

  group('Ce que l intention en dit', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));
    final charges = shippedChargeCatalog();

    String tooltip(EnemyInstance enemy, AppLocalizations l10n) =>
        IntentTexts.explanation(
          l10n,
          intent: enemy.effectiveIntent,
          enemyName: 'X',
          skippedState: enemy.skipsAction ? 'Gelé' : null,
          faults: enemy.faults,
          faultCost: IntentTexts.faultCostOf(enemy, l10n),
        );
    EnemySheetView sheet(EnemyInstance enemy, AppLocalizations l10n) =>
        EnemySheetView.of(
          enemy,
          board: [enemy],
          charges: charges,
          l10n: l10n,
          locale: l10n.localeName,
        );

    test('la loi et le prix de la phase, en deux langues, dans l infobulle et '
        'la fiche', () {
      final light = magistrate();
      for (final read in [
        tooltip,
        (EnemyInstance e, AppLocalizations l) => sheet(e, l).intentSentence,
      ]) {
        expect(read(light, fr), contains(' Interdit : Attaques. '));
        expect(read(light, en), contains(' Forbidden: Attacks. '));
        expect(read(light, fr), isNot(contains('Dont')));
        for (final (phase, price) in [(0, 3), (1, 6)]) {
          final weighing = magistrate(intent: 1, phase: phase, faults: 1);
          expect(
            read(weighing, fr),
            endsWith(' Dont $price par faute. Interdit : Compétences.'),
          );
          expect(
            read(weighing, en),
            endsWith(' Includes $price per fault. Forbidden: Skills.'),
          );
        }
      }
    });

    test('la loi qui ne pese rien dit ce qu une faute coutera au coup qui les '
        'pese, au prix de la phase et a l echelle, gelee comprise', () {
      for (final read in [
        tooltip,
        (EnemyInstance e, AppLocalizations l) => sheet(e, l).intentSentence,
      ]) {
        // 3 x 1,5 = 4,5, arrondi a 5 ; 6 x 1,5.
        for (final (phase, price) in [(0, 5), (1, 9)]) {
          final light = magistrate(phase: phase, coefficient: 1.5);
          expect(
            read(light, fr),
            endsWith(' Verdict : +$price dégâts par faute.'),
          );
          expect(
            read(light, en),
            endsWith(' Verdict: +$price damage per fault.'),
          );
        }
        final light = magistrate();
        final frozen = light.copyWith(
          stats: ChargeRules.pose(
            light.stats,
            charges['freeze']!,
            3,
            ChargeBearer.enemy,
          ),
        );
        expect(
          read(frozen, fr),
          endsWith('ce tour. Interdit : Attaques. Verdict : +3 dégâts par '
              'faute.'),
        );
      }
    });

    test('une loi que nul coup ne pese ne promet aucun prix', () {
      final only = magistrateJson(intents: [lightJson()])..remove('phases');
      expect(
        tooltip(magistrate(json: only), fr),
        endsWith(' Interdit : Attaques.'),
      );
    });

    test('le coup qui pese dit ce que l innocence rapporte, tant qu aucune '
        'faute ne l a otee', () {
      for (final read in [
        tooltip,
        (EnemyInstance e, AppLocalizations l) => sheet(e, l).intentSentence,
      ]) {
        final clean = magistrate(intent: 1);
        expect(read(clean, fr), contains(' Sans faute : 2 Vulnérable sur lui. '));
        expect(read(clean, en), contains(' No faults: 2 Vulnerable on it. '));
        expect(
          read(magistrate(intent: 1, faults: 1), fr),
          isNot(contains('Sans faute')),
        );
      }
    });

    test('gele, la loi se dit encore, le prix non', () {
      final weighing = magistrate(intent: 1);
      final frozen = weighing.copyWith(
        stats: ChargeRules.pose(
          weighing.stats,
          charges['freeze']!,
          3,
          ChargeBearer.enemy,
        ),
      );
      expect(frozen.skipsAction, isTrue);
      for (final said in [
        tooltip(frozen, fr),
        sheet(frozen, fr).intentSentence,
      ]) {
        expect(said, endsWith(' Interdit : Compétences.'));
        expect(said, isNot(contains('par faute')));
      }
    });

    test('la ligne de la phase a venir compte les fautes a son prix', () {
      final lines = sheet(magistrate(faults: 1), fr).phaseLines;
      expect(lines.single, contains('Verdict 16'));
      expect(lines.single, isNot(contains('Verdict 13')));
    });
  });
}
