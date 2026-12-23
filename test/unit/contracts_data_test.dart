import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/contract_ledger.dart';
import 'package:roguelike_card_game/models/data/contract_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'contracts_fixtures.dart';
import 'shipped_data.dart';

/// Les Contrats en donnée (biomes, vague 4, F15, F20, F21) : le trait
/// `contracts`, `offers` et `perContract`, leur échelle, leurs copies, leurs
/// refus et ce que la fiche en dit.
void main() {
  EnemyInstance peddler({
    Map<String, dynamic>? json,
    int intent = 0,
    double coefficient = 1,
    ContractLedger ledger = const ContractLedger(),
  }) {
    final data = EnemyData.fromJson(json ?? peddlerJson());
    return CombatController.scaledEnemy(
      data,
      families: const EffectFamilyTable([
        EffectFamilyLine('damage', null, {'value': EffectFamily.attack}),
        EffectFamilyLine('contracts', null, {'value': EffectFamily.attack}),
      ]),
      coefficient: coefficient,
    ).copyWith(
      currentIntent: data.intents[intent],
      intentStep: 1,
      ledger: ledger,
    );
  }

  ContractLedger signed(List<(int, ContractParty)> entries) {
    final list = EnemyData.fromJson(peddlerJson()).contracts!.list;
    return ContractLedger(
      offered: entries.length,
      signed: [for (final (at, party) in entries) SignedContract(list[at], party)],
    );
  }

  test('le trait, offers et perContract se relisent par toJson', () {
    final trait = EnemyData.fromJson(peddlerJson()).contracts!;
    expect(trait.toJson(), contractsTraitJson());
    expect(trait.shoutOf('fr'), 'Signé pour toi !');
    expect(trait.shoutOf('en'), 'Signed for you!');

    for (final json in [offeringJson(), smallBlowJson()]) {
      final intent = EnemyIntent.fromJson(json);
      expect(intent.toJson()['offers'], json['offers']);
      expect(
        intent.lead.toJson()['perContract'],
        (json['effects'] as List).first['perContract'],
      );
      expect(EnemyIntent.fromJson(intent.toJson()).toJson(), intent.toJson());
    }
  });

  test('l intention effective d un ennemi a l echelle garde offers et '
      'perContract', () {
    final intent = peddler(
      json: peddlerJson(
        intents: [offeringJson(perContract: true), smallBlowJson()],
      ),
      coefficient: 3.5,
    ).effectiveIntent!;
    expect(intent.offers, isTrue);
    expect(intent.lead.perContract, isTrue);
  });

  test('chaque Contrat a hits que le porteur a signe ajoute un coup, sans '
      'changer le degat de chacun ; les autres Contrats, rien', () {
    for (final (entries, hits) in [
      (<(int, ContractParty)>[], 1),
      ([(1, ContractParty.bearer)], 2),
      ([(1, ContractParty.bearer), (1, ContractParty.bearer)], 3),
      ([(1, ContractParty.hero), (2, ContractParty.bearer)], 1),
    ]) {
      final lead = peddler(
        intent: 1,
        coefficient: 1.5,
        ledger: signed(entries),
      ).effectiveIntent!.lead;
      // 5 x 1,5 = 7,5, arrondi a 8.
      expect((lead.effect.value, lead.effect.hits), (8, hits));
    }
    final light = peddler(ledger: signed([(1, ContractParty.bearer)]));
    expect(light.effectiveIntent!.lead.effect.hits, 1);
  });

  test('un petit coup sous la Puissance de frappe garde son degat quand il se '
      'multiplie', () {
    final json = {...peddlerJson(), 'baseDamage': 9};
    for (final entries in [
      <(int, ContractParty)>[],
      [(1, ContractParty.bearer)],
    ]) {
      expect(
        peddler(json: json, intent: 1, ledger: signed(entries))
            .effectiveIntent!
            .lead
            .effect
            .value,
        9,
      );
    }
  });

  test('un elan montre les coups que les Contrats ajoutent', () {
    final json = peddlerJson(
      intents: [
        {
          'offers': true,
          'effects': [
            {'type': 'wind_up', 'target': 'self'},
          ],
        },
        smallBlowJson(),
      ],
    )..remove('phases');
    final lead = peddler(
      json: json,
      ledger: signed([(1, ContractParty.bearer)]),
    ).effectiveIntent!.lead;
    expect(lead.isWindUp, isTrue);
    expect((lead.effect.value, lead.effect.hits), (5, 2));
    expect(lead.perContract, isTrue);
  });

  test('la dette suit la famille attack, arrondie d abord, multipliee '
      'ensuite, par Contrat du heros seul', () {
    final enemy = peddler(
      coefficient: 1.6,
      ledger: signed([
        (0, ContractParty.hero),
        (2, ContractParty.hero),
        (1, ContractParty.bearer),
      ]),
    );
    // 4 x 1,6 = 6,4, arrondi a 6.
    expect(enemy.contractDebt, 6);
    expect(enemy.owedDebt, 12);
    expect(
      enemy.copyWith(stats: enemy.stats.copyWith(currentPv: 0)).owedDebt,
      0,
    );
  });

  test('les signes se groupent par sorte, avec leur nombre, de chaque cote', () {
    final ledger = signed([
      (2, ContractParty.hero),
      (0, ContractParty.hero),
      (1, ContractParty.bearer),
      (2, ContractParty.hero),
    ]);
    List<(String, int)> read(ContractParty party) => [
          for (final (:contract, :count) in ledger.groupsOf(party))
            (contract.id, count),
        ];
    expect(read(ContractParty.hero), [('sang', 2), ('force', 1)]);
    expect(read(ContractParty.bearer), [('mana', 1)]);
  });

  test('les trois images de chaque Contrat se prechargent', () {
    final registry = GameDataRegistry(
      heroes: const [],
      enemies: [EnemyData.fromJson(peddlerJson())],
      cards: const [],
      relics: const [],
      passives: const [],
      events: const [],
      forgeUpgrades: const [],
    );
    expect(
      registry.imagesToPreload,
      containsAll([
        for (final id in ['force', 'mana', 'sang'])
          for (final kind in ['carte', 'heros', 'porteur']) '${id}_$kind.png',
      ]),
    );
  });

  group('Les refus nomment la cle', () {
    void refused(
      String label,
      Map<String, dynamic> json,
      String key,
      String why,
    ) =>
        expect(
          () => EnemyData.fromJson(json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('`colporteur_test`'), contains('`$key`'),
                  contains(why)),
            ),
          ),
          reason: label,
        );

    test('dans le trait', () {
      Map<String, dynamic> trait(Map<String, Object?> changes) =>
          peddlerJson(traits: [
            {...contractsTraitJson(), ...changes},
          ]);
      Map<String, dynamic> first(Map<String, Object?> changes) => trait({
            'list': [
              {...mightContractJson(), ...changes},
              manaContractJson(),
            ],
          });
      for (final debt in [0, -1, 2.5, '4', null]) {
        refused('la dette `$debt`', trait({'debt': debt}), 'debt', 'au moins 1');
      }
      for (final list in [null, <Object>[], 3]) {
        refused('la liste `$list`', trait({'list': list}), 'list', 'non vide');
      }
      refused('un cri vide', trait({'shout_en': ''}), 'shout_en', 'non vides');
      refused('une cle de trop', trait({'chance': 20}), 'chance', '`contracts`');
      refused('un id en double', first({'id': 'mana'}), 'list[1]', 'deux');
      refused('un id vide', first({'id': ''}), 'id', 'non vide');
      refused('un nom qui manque', first({'name_en': null}), 'name_en',
          'non vides');
      refused('une cle inconnue', first({'debt': 3}), 'debt', 'refusée');
      for (final image in ['cardPath', 'heroSheetPath', 'bearerSheetPath']) {
        for (final path in ['', null, 3]) {
          refused('$image `$path`', first({image: path}), image, 'non vide');
        }
      }
      for (final (side, type) in [
        ('hero', 'hits'),
        ('hero', 'armor'),
        ('bearer', 'mana'),
        ('bearer', null),
      ]) {
        refused('le gain `$type` de $side', first({side: gainJson(type, 1)}),
            side, 'admis');
      }
      for (final value in [0, -2, 1.5, null]) {
        refused('un gain de `$value`', first({'hero': gainJson('might', value)}),
            'hero', 'au moins 1');
      }
      refused('un soin de plus que tous ses PV',
          first({'hero': gainJson('heal', 101)}), 'hero', 'de 1 à 100');
      refused('un gain absent', first({'bearer': null}), 'bearer', 'un objet');
      refused(
        'les cles des Contrats sur un autre trait',
        peddlerJson(traits: [
          {'type': 'dodge', 'chance': 20, 'debt': 4},
        ]),
        'debt',
        '`contracts`',
      );
    });

    test('dans les intentions, et entre elles et le trait', () {
      Map<String, dynamic> only(
        List<Map<String, dynamic>> intents, {
        Object? traits,
      }) =>
          peddlerJson(intents: intents, traits: traits)..remove('phases');
      Map<String, dynamic> strike(Map<String, Object?> changes) => {
            'effects': [
              {'type': 'damage', 'value': 5, 'target': 'hero', ...changes},
            ],
          };
      for (final offers in [false, 1, 'true', null]) {
        refused(
          'offers `$offers`',
          only([
            {...offeringJson(), 'offers': offers},
            smallBlowJson(),
          ]),
          'offers',
          '`true`',
        );
      }
      for (final value in [false, 1, null]) {
        refused(
          'perContract `$value`',
          only([offeringJson(), strike({'perContract': value})]),
          'perContract',
          '`true`',
        );
      }
      refused(
        'perContract hors d un coup',
        only([
          offeringJson(),
          {
            'effects': [
              {
                'type': 'armor',
                'value': 3,
                'perContract': true,
                'target': 'self',
              },
            ],
          },
        ]),
        'perContract',
        '`damage` vers `hero`',
      );
      refused(
        'un complement apres un coup qui se multiplie',
        only([
          offeringJson(),
          {
            'effects': [
              ...(smallBlowJson()['effects'] as List),
              {'type': 'lifesteal', 'value': 50, 'target': 'self'},
            ],
          },
        ]),
        'perContract',
        'complément',
      );
      refused('offers sans le trait', only([offeringJson()], traits: const []),
          'offers', 'exige le trait `contracts`');
      refused('perContract sans le trait',
          only([smallBlowJson()], traits: const []), 'perContract',
          'exige le trait `contracts`');
      refused('le trait sans offers', only([smallBlowJson()]), 'contracts',
          'exige une intention qui porte `offers`');
      refused('hits sans perContract', only([offeringJson(), strike({})]),
          'hits', 'exige un coup à `perContract`');
      refused(
        'perContract sans hits',
        only([
          offeringJson(),
          smallBlowJson(),
        ], traits: [
          contractsTraitJson(list: [mightContractJson()]),
        ]),
        'perContract',
        'exige un Contrat à `hits`',
      );
      refused(
        'perContract sur un glas',
        peddlerJson(traits: [
          contractsTraitJson(),
          {
            'type': 'toll',
            'every': [3, 2],
            'effects': smallBlowJson()['effects'],
          },
        ]),
        'perContract',
        '`toll`',
      );
    });
  });

  test('la fiche dit le trait, ce qu il tend et qui a signe, en deux langues',
      () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));
    String entry(EnemyInstance enemy, AppLocalizations l10n) {
      final view = EnemySheetView.of(
        enemy,
        board: [enemy],
        charges: shippedChargeCatalog(),
        l10n: l10n,
        locale: l10n.localeName,
      );
      return view.traits.single.hint!;
    }

    final bare = peddler();
    expect(entry(bare, fr), contains('4 PV'));
    expect(entry(bare, en), contains('4 HP'));
    expect(entry(bare, fr), isNot(contains('Contrat de force')));

    final list = bare.data.contracts!.list;
    final busy = peddler(
      ledger: ContractLedger(
        offer: list[0],
        offered: 4,
        signed: [
          SignedContract(list[2], ContractParty.hero),
          SignedContract(list[2], ContractParty.hero),
          SignedContract(list[1], ContractParty.bearer),
        ],
      ),
    );
    final said = entry(busy, fr);
    expect(said, contains('Contrat de force'));
    expect(said, contains('+5 Puissance'));
    expect(said, contains('+3 Puissance'));
    expect(said, contains('Contrat de sang ×2'));
    expect(said, contains('8 PV'));
    expect(said, contains('Contrat de mana'));
    final told = entry(busy, en);
    expect(told, contains('force Contract'));
    expect(told, contains('+5 Might'));
    expect(told, contains('sang Contract ×2'));
    expect(told, contains('8 HP'));
  });

  test('chaque gain a sa phrase, en deux langues', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));
    for (final (l10n, kind, value, text) in [
      (fr, ContractGainKind.might, 5, '+5 Puissance'),
      (fr, ContractGainKind.mana, 1, '+1 mana par tour'),
      (fr, ContractGainKind.heal, 15, 'Rend 15 % des PV max'),
      (fr, ContractGainKind.hits, 1, '+1 coup'),
      (fr, ContractGainKind.hits, 2, '+2 coups'),
      (en, ContractGainKind.might, 5, '+5 Might'),
      (en, ContractGainKind.mana, 1, '+1 mana per turn'),
      (en, ContractGainKind.hits, 1, '+1 hit'),
      (en, ContractGainKind.heal, 10, 'Restores 10% of max HP'),
    ]) {
      expect(IntentTexts.contractGain(l10n, ContractGain(kind, value)), text);
    }
  });
}
