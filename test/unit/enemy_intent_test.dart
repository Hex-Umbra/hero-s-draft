import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Matcher refusing(Pattern message) => throwsA(
        isA<FormatException>()
            .having((e) => e.message, 'message', contains(message)),
      );

  group('EnemyEffect', () {
    test('statusId et duration sont refuses hors apply_status', () {
      for (final key in ['statusId', 'duration']) {
        expect(
          () => EnemyEffect.fromJson({
            'type': 'damage',
            'value': 4,
            'target': 'hero',
            key: key == 'duration' ? 3 : 'poison',
          }),
          refusing('clé `$key` refusée sur un effet `damage`'),
          reason: key,
        );
      }
    });

    test('un effet admis se lit : damage vers le heros', () {
      final json = {'type': 'damage', 'value': 8, 'target': 'hero'};
      final effect = EnemyEffect.fromJson(json);
      expect(effect.effect.type, 'damage');
      expect(effect.effect.value, 8);
      expect(effect.target, EnemyEffectTarget.hero);
      expect(effect.toJson(), json);
    });

    test('la Puissance sur soi garde son statut et sa duree', () {
      final json = {
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'duration': 99,
        'target': 'self',
      };
      final effect = EnemyEffect.fromJson(json);
      expect(effect.effect.statusId, 'might');
      expect(effect.effect.duration, 99);
      expect(effect.toJson(), json);
    });

    test('une cible absente est refusee', () {
      expect(
        () => EnemyEffect.fromJson({'type': 'damage', 'value': 8}),
        refusing('`target` est exigée'),
      );
    });

    test('une cible inconnue est refusee', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'damage', 'value': 8, 'target': 'ally'}),
        refusing('cible `ally` inconnue'),
      );
    });

    test('une cle mal ecrite est refusee, nommee', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'damage', 'value': 8, 'targte': 'hero'}),
        refusing('clé `targte`'),
      );
    });

    test('hits, mightRatio et scaleWith sont refuses', () {
      final extras = <String, Object>{
        'hits': 2,
        'mightRatio': 0.5,
        'scaleWith': {'source': 'might'},
      };
      for (final entry in extras.entries) {
        expect(
          () => EnemyEffect.fromJson({
            'type': 'damage',
            'value': 8,
            'target': 'hero',
            entry.key: entry.value,
          }),
          refusing('`${entry.key}`'),
          reason: entry.key,
        );
      }
    });

    test('draw et gain_mana sont refuses, le message dit la table', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'draw', 'value': 1, 'target': 'hero'}),
        refusing(
          "`draw` vers `hero` n'est pas un effet d'ennemi — admis : "
          '`damage` → `hero`, `armor` → `self`, '
          '`apply_status` (`might`) → `self`',
        ),
      );
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'gain_mana', 'value': 1, 'target': 'self'}),
        refusing('`gain_mana` vers `self`'),
      );
    });

    test(
        'hors de la table : soin, statut vers le heros, autre statut, charge, '
        'coup sur soi, Armure vers le heros', () {
      final refused = <Map<String, dynamic>>[
        {'type': 'heal', 'value': 5, 'target': 'self'},
        {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 2,
          'target': 'hero',
        },
        {
          'type': 'apply_status',
          'statusId': 'poison',
          'value': 2,
          'target': 'self',
        },
        {
          'type': 'apply_status',
          'statusId': 'freeze',
          'value': 2,
          'target': 'self',
        },
        {'type': 'damage', 'value': 5, 'target': 'self'},
        {'type': 'armor', 'value': 5, 'target': 'hero'},
      ];
      for (final json in refused) {
        expect(
          () => EnemyEffect.fromJson(json),
          refusing("n'est pas un effet d'ennemi"),
          reason: '$json',
        );
      }
    });

    test('withValue garde la cible, le statut et la duree', () {
      final effect = EnemyEffect.fromJson({
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'duration': 99,
        'target': 'self',
      }).withValue(5);
      expect(effect.effect.value, 5);
      expect(effect.effect.statusId, 'might');
      expect(effect.effect.duration, 99);
      expect(effect.target, EnemyEffectTarget.self);
    });
  });

  group('IntentKind', () {
    EnemyEffect hit(int value) => EnemyEffect.fromJson(
        {'type': 'damage', 'value': value, 'target': 'hero'});

    test('les seuils sont 6, 12 et 20', () {
      expect(IntentKind.attackThresholds, [6, 12, 20]);
    });

    test('ofDamage : 6, 12 et 20 ouvrent le palier suivant', () {
      expect([for (final d in [5, 6, 11, 12, 19, 20]) IntentKind.ofDamage(d)], [
        IntentKind.quickAttack,
        IntentKind.attack,
        IntentKind.attack,
        IntentKind.heavyAttack,
        IntentKind.heavyAttack,
        IntentKind.devastatingAttack,
      ]);
    });

    test('of : un coup a son palier, l Armure defend, la Puissance buff', () {
      expect(IntentKind.of(hit(15)), IntentKind.heavyAttack);
      expect(
        IntentKind.of(EnemyEffect.fromJson(
            {'type': 'armor', 'value': 5, 'target': 'self'})),
        IntentKind.defend,
      );
      expect(
        IntentKind.of(EnemyEffect.fromJson({
          'type': 'apply_status',
          'statusId': 'might',
          'value': 2,
          'target': 'self',
        })),
        IntentKind.buff,
      );
      expect(
        () => IntentKind.of(const EnemyEffect(
          CardEffect(type: 'apply_status', value: 1, statusId: 'poison'),
          EnemyEffectTarget.self,
        )),
        throwsArgumentError,
      );
    });
  });

  group('EnemyIntent et EnemyData', () {
    Map<String, dynamic> damage(int value) =>
        {'type': 'damage', 'value': value, 'target': 'hero'};
    Map<String, dynamic> enemy(List<Object?>? intents) => {
          'id': 'orc',
          'maxHp': 50,
          'baseDamage': 8,
          'spritePath': 'orc.png',
          'shadowPath': 'orc_shadow.png',
          'intents': ?intents,
        };
    Matcher refusal(String text) => throwsA(isA<FormatException>()
        .having((e) => e.message, 'message', contains(text)));

    test('une intention se lit et s ecrit : aller-retour toJson', () {
      final json = {
        'effects': [damage(8)],
      };
      expect(EnemyIntent.fromJson(json).toJson(), json);
      expect(EnemyIntent.fromJson(json).lead.effect.value, 8);
    });

    test('effects absente ou vide est refusee', () {
      expect(() => EnemyIntent.fromJson({}), refusal('`effects` est exigée'));
      expect(() => EnemyIntent.fromJson({'effects': []}),
          refusal('`effects` est exigée'));
    });

    test('deux effets sont refuses en 0.6.3', () {
      expect(EnemyIntent.maxEffects, 1);
      expect(
        () => EnemyIntent.fromJson({
          'effects': [damage(8), damage(4)],
        }),
        refusal('2 effets'),
      );
    });

    test('l ancien format est refuse et nomme', () {
      expect(() => EnemyIntent.fromJson({'type': 'attack', 'value': 5}),
          refusal("format d'avant `0.6.3` : écrire `effects`"));
      expect(() => EnemyIntent.fromJson({'value': 5}),
          refusal("format d'avant `0.6.3`"));
    });

    test('une autre cle a la racine est refusee', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [damage(8)],
          'name': 'Morsure',
        }),
        refusal('clé `name` refusée sur une intention'),
      );
    });

    test('un ennemi sans intention est refuse', () {
      expect(() => EnemyData.fromJson(enemy(null)), refusal('`orc`'));
      expect(() => EnemyData.fromJson(enemy([])),
          refusal('`intents` est exigée'));
    });

    test('shadowPath absent fait echouer la lecture, nomme', () {
      expect(
        () => EnemyData.fromJson(enemy([
          {
            'effects': [damage(8)],
          },
        ])..remove('shadowPath')),
        throwsA(isA<FormatException>().having((e) => e.message, 'message',
            allOf(contains('shadowPath'), contains('orc')))),
      );
    });

    test('place : 1 par defaut, 0.5 admise', () {
      final intents = [
        {
          'effects': [damage(8)],
        },
      ];

      expect(EnemyData.fromJson(enemy(intents)).place, 1.0);
      expect(EnemyData.fromJson(enemy(intents)..['place'] = 0.5).place, 0.5);
      expect(EnemyData.fromJson(enemy(intents)..['place'] = 1).place, 1.0);
    });

    test('place : toute autre valeur est refusee, nommee', () {
      final intents = [
        {
          'effects': [damage(8)],
        },
      ];

      for (final bad in <Object>[0.25, 2, 0, '1']) {
        expect(
          () => EnemyData.fromJson(enemy(intents)..['place'] = bad),
          refusal('`orc` : place `$bad` — admises : `1` ou `0.5`'),
          reason: '$bad',
        );
      }
    });

    test('le message nomme l ennemi, l intention et l effet', () {
      expect(
        () => EnemyData.fromJson(enemy([
          {
            'effects': [damage(8)],
          },
          {
            'effects': [
              {'type': 'draw', 'value': 1, 'target': 'hero'},
            ],
          },
        ])),
        refusal("`orc`, intention 1 : `draw` vers `hero` n'est pas un effet "
            "d'ennemi — admis : `damage` → `hero`, `armor` → `self`, "
            '`apply_status` (`might`) → `self`'),
      );
    });

    test('les quatre ennemis livres : leurs intentions telles que la spec 4.4',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      List<Object?> cycleOf(String id) => [
            for (final intent
                in registry.enemies.firstWhere((e) => e.id == id).intents)
              intent.toJson(),
          ];

      expect(cycleOf('slime'), [
        {
          'effects': [damage(4)],
        },
      ]);
      expect(cycleOf('gobelin'), [
        {
          'effects': [damage(5)],
        },
      ]);
      expect(cycleOf('squelette'), [
        {
          'effects': [damage(8)],
        },
        {
          'effects': [damage(10)],
        },
      ]);
      expect(cycleOf('orc'), [
        {
          'effects': [damage(8)],
        },
        {
          'effects': [
            {
              'type': 'apply_status',
              'value': 2,
              'statusId': 'might',
              'duration': 99,
              'target': 'self',
            },
          ],
        },
        {
          'effects': [damage(12)],
        },
      ]);
    });

    test('la Puissance de l Orc dure 99 tours (A9)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final orc = registry.enemies.firstWhere((e) => e.id == 'orc');
      final might = orc.intents[1].lead.effect;
      expect(might.statusId, 'might');
      expect(might.duration, 99);
    });
  });

  group('les lecteurs d une intention', () {
    final locales = [
      lookupAppLocalizations(const Locale('fr')),
      lookupAppLocalizations(const Locale('en')),
    ];
    const data = EnemyData(
      id: 'probe',
      nameFr: 'Sonde',
      nameEn: 'Probe',
      maxHp: 10,
      baseDamage: 1,
      spritePath: '',
    );

    /// Passe l'intention par tous les lecteurs que le HUD appelle au build.
    void readEverywhere(EnemyIntent intent, ChargeCatalog charges) {
      final kind = IntentKind.of(intent.lead);
      IntentPips.visuals(kind);
      for (final l10n in locales) {
        IntentPips.of(intent, skipped: false, l10n: l10n);
        IntentTexts.compactValue(intent.lead);
        IntentTexts.label(l10n, intent);
        IntentTexts.explanation(l10n, intent: intent, enemyName: 'X');
        EnemySheetView.of(
          EnemyInstance(
            data: data,
            stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
            currentIntent: intent,
          ),
          charges: charges,
          l10n: l10n,
          locale: l10n.localeName,
        );
      }
    }

    test('chaque ligne de castable est lue par tous les lecteurs', () async {
      final charges = (await loadGameDataRegistry(rootBundle)).charges;
      for (final line in EnemyEffect.castable) {
        for (final statusId in line.statusIds ?? <String?>{null}) {
          final effect = EnemyEffect(
            CardEffect(
              type: line.type,
              value: 3,
              statusId: statusId,
              duration: statusId == null ? null : 99,
            ),
            line.target,
          );
          expect(line.admits(effect), isTrue, reason: line.label);
          expect(
            () => readEverywhere(EnemyIntent([effect]), charges),
            returnsNormally,
            reason: line.label,
          );
        }
      }
    });

    test('chaque intention de chaque ennemi livre est lue', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      for (final enemy in registry.enemies) {
        for (final intent in enemy.intents) {
          expect(
            () => readEverywhere(intent, registry.charges),
            returnsNormally,
            reason: enemy.id,
          );
        }
      }
    });
  });
}
