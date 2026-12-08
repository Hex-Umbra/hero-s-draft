import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';

import 'summon_fixtures.dart';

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

    test('mightRatio et scaleWith sont refuses, hits admis', () {
      final extras = <String, Object>{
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

    test('hits : admis sur damage, entier >= 1', () {
      final json = {'type': 'damage', 'value': 3, 'hits': 2, 'target': 'hero'};
      final effect = EnemyEffect.fromJson(json);
      expect(effect.effect.hits, 2);
      expect(effect.toJson()['hits'], 2);
    });

    test('hits : refuse hors de damage, ou non entier, ou sous 1', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'armor', 'value': 5, 'hits': 2, 'target': 'self'}),
        refusing("\"hits\" n'est permis que sur un effet damage"),
      );
      for (final hits in <Object>[0, 1.5]) {
        expect(
          () => EnemyEffect.fromJson(
              {'type': 'damage', 'value': 3, 'hits': hits, 'target': 'hero'}),
          refusing('"hits" doit etre un entier >= 1'),
          reason: '$hits',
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
          '`apply_status` (`might`) → `self`, '
          '`apply_status` (`poison`, `weakness`, `vulnerable`) → `hero`, '
          '`apply_status` (`freeze`, `burn`, `shock`) → `hero`, '
          '`lifesteal` → `self`, `steal_gold` → `hero`, '
          '`break_armor` → `hero`, `summon` → `self`',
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

  group('IntentKind et valeur effective des coups multiples', () {
    EnemyEffect strikeOf(int value, [int hits = 1]) => EnemyEffect(
          CardEffect(type: 'damage', value: value, hits: hits),
          EnemyEffectTarget.hero,
        );

    test('IntentKind lit le palier du total : 3x2 est une Attaque, 3 une '
        'Attaque Rapide', () {
      expect(IntentKind.of(strikeOf(3, 2)), IntentKind.attack);
      expect(IntentKind.of(strikeOf(3)), IntentKind.quickAttack);
    });

    test('valeur effective : le Loup de test annonce 3x2 et 9 a l acte 1, '
        'sans plancher', () {
      final wolf = instance(wolfTest);
      final multi = wolf.effectiveEffect(strikeOf(3, 2));
      expect(multi.effect.value, 3);
      expect(multi.effect.hits, 2);
      expect(wolf.effectiveEffect(strikeOf(9)).effect.value, 9);
      expect(wolf.effectiveEffect(strikeOf(3)).effect.value, 6);
    });

    test('valeur effective a un acte haut : chaque coup prend la Puissance '
        'gagnee', () async {
      // Un acte haut : m = 2, la table des familles posee comme a la
      // composition (spec P-05 vague 7, A11, A22).
      final rules = (await loadGameDataRegistry(rootBundle)).encounterRules!;
      final base = CombatController.scaledEnemy(
        wolfTest,
        coefficient: 2,
        families: rules.families,
      );
      expect(base.stats.might, 12);
      final wolf = base.copyWith(
        stats: base.stats
            .addStatus(const StatusEffect(
              id: 'might',
              name: 'Puissance',
              type: StatusType.buff,
              value: 2,
              duration: 99,
            )),
      );
      final multi = wolf.effectiveEffect(strikeOf(3, 2));
      expect(multi.effect.value, 8);
      expect(multi.effect.hits, 2);
      expect(wolf.effectiveEffect(strikeOf(9)).effect.value, 20);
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

    test('trois effets sont refuses ; maxEffects vaut 2', () {
      expect(EnemyIntent.maxEffects, 2);
      expect(
        () => EnemyIntent.fromJson({
          'effects': [
            damage(8),
            {
              'type': 'apply_status',
              'statusId': 'freeze',
              'value': 2,
              'target': 'hero',
            },
            {
              'type': 'apply_status',
              'statusId': 'burn',
              'value': 1,
              'target': 'hero',
            },
          ],
        }),
        refusal('3 effets'),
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
            '`apply_status` (`might`) → `self`, '
            '`apply_status` (`poison`, `weakness`, `vulnerable`) → `hero`, '
            '`apply_status` (`freeze`, `burn`, `shock`) → `hero`, '
            '`lifesteal` → `self`, `steal_gold` → `hero`, '
            '`break_armor` → `hero`, `summon` → `self`'),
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
          'effects': [
            damage(5),
            {'type': 'steal_gold', 'value': 5, 'target': 'hero'},
          ],
        },
      ]);
      expect(cycleOf('squelette'), [
        {
          'effects': [
            damage(8),
            {
              'type': 'apply_status',
              'value': 1,
              'statusId': 'weakness',
              'duration': 1,
              'target': 'hero',
            },
          ],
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

    test(
        'les sept ennemis neufs : leurs valeurs, leur place, leurs intentions et leurs traits (spec 4.6)',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      Map<String, dynamic> status(String id, int value, {int? duration}) => {
            'type': 'apply_status',
            'statusId': id,
            'value': value,
            'duration': ?duration,
            'target': 'hero',
          };
      Map<String, dynamic> riposte(String statusId) => {
            'type': 'riposte',
            'chance': 50,
            'effects': [status(statusId, 1)],
          };
      Map<String, dynamic> strike(int value) =>
          {'type': 'damage', 'value': value, 'target': 'hero'};

      // id : (nameFr, nameEn, maxHp, baseDamage, place, intentions,
      // traits) ; critChance 5 et tier 1 pour tous.
      final expected = <String, (
        String,
        String,
        int,
        int,
        double,
        List<Object?>,
        List<Object?>,
      )>{
        'rat': ('Rat', 'Rat', 8, 3, 0.5, [
          {
            'effects': [strike(3)],
          },
        ], []),
        'slime_givre': ('Slime de givre', 'Frost Slime', 18, 3, 1.0, [
          {
            'effects': [strike(3), status('freeze', 2)],
          },
        ], [
          riposte('freeze'),
        ]),
        'slime_braise': ('Slime de braise', 'Ember Slime', 18, 3, 1.0, [
          {
            'effects': [strike(3), status('burn', 1)],
          },
        ], [
          riposte('burn'),
        ]),
        'slime_orage': ("Slime d'orage", 'Storm Slime', 18, 4, 1.0, [
          {
            'effects': [strike(4), status('shock', 1)],
          },
        ], [
          riposte('shock'),
        ]),
        'araignee_venimeuse': (
          'Araignée venimeuse',
          'Venomous Spider',
          16,
          2,
          1.0,
          [
            {
              'effects': [strike(2), status('poison', 1, duration: 3)],
            },
          ],
          [],
        ),
        'corbeau_charognard': (
          'Corbeau charognard',
          'Carrion Crow',
          16,
          4,
          1.0,
          [
            {
              'effects': [
                strike(4),
                {'type': 'lifesteal', 'value': 50, 'target': 'self'},
              ],
            },
          ],
          [],
        ),
        'kobold_eclaireur': (
          'Kobold éclaireur',
          'Kobold Scout',
          14,
          4,
          1.0,
          [
            {
              'effects': [strike(4)],
            },
          ],
          [
            {'type': 'dodge', 'chance': 20},
          ],
        ),
      };

      for (final entry in expected.entries) {
        final e = registry.enemies.firstWhere((e) => e.id == entry.key);
        final row = entry.value;
        expect(
          (e.nameFr, e.nameEn, e.maxHp, e.baseDamage, e.critChance, e.tier,
              e.place),
          (row.$1, row.$2, row.$3, row.$4, 5, 1, row.$5),
          reason: e.id,
        );
        expect([for (final i in e.intents) i.toJson()], row.$6,
            reason: e.id);
        expect([for (final t in e.traits) t.toJson()], row.$7, reason: e.id);
      }
    });

    test(
        'les six ennemis neufs du tier 2 : leurs valeurs, leurs intentions et leurs traits (spec 4.1, 4.6)',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      Map<String, dynamic> hit(int value, {int? hits}) => {
            'type': 'damage',
            'value': value,
            'hits': ?hits,
            'target': 'hero',
          };
      Map<String, dynamic> status(String id, int value, int duration) => {
            'type': 'apply_status',
            'statusId': id,
            'value': value,
            'duration': duration,
            'target': 'hero',
          };

      // id : (nameFr, nameEn, maxHp, baseDamage, critChance,
      // intentions, traits) ; tier 2 et place 1.0 pour tous.
      final expected = <String, (
        String,
        String,
        int,
        int,
        int,
        List<Object?>,
        List<Object?>,
      )>{
        'rat_alpha': ('Rat alpha', 'Alpha Rat', 24, 6, 10, [
          {
            'when': 'can_summon',
            'effects': [
              {
                'type': 'summon',
                'enemyId': 'rat',
                'value': 1,
                'max': 2,
                'target': 'self',
              },
            ],
          },
          {
            'name_fr': 'Morsure',
            'name_en': 'Bite',
            'effects': [hit(6)],
          },
        ], [
          {'type': 'pack', 'value': 1},
        ]),
        'zombie_enrage': (
          'Zombie enragé',
          'Raging Zombie',
          26,
          5,
          10,
          [
            {
              'effects': [hit(5), status('poison', 2, 3)],
            },
            {
              'effects': [hit(7), status('poison', 1, 3)],
            },
          ],
          [],
        ),
        'loup_ombres': ('Loup des ombres', 'Shadow Wolf', 18, 6, 20, [
          {
            'weight': 2,
            'name_fr': 'Morsures',
            'name_en': 'Bites',
            'effects': [hit(3, hits: 2)],
          },
          {
            'weight': 1,
            'name_fr': 'Croc',
            'name_en': 'Fang',
            'effects': [hit(9)],
          },
        ], []),
        'voleur_cryptes': (
          'Voleur des cryptes',
          'Crypt Thief',
          20,
          6,
          10,
          [
            {
              'effects': [
                {'type': 'break_armor', 'value': 8, 'target': 'hero'},
              ],
            },
            {
              'effects': [hit(6)],
            },
          ],
          [],
        ),
        'golem_argile': ("Golem d'argile", 'Clay Golem', 30, 12, 10, [
          {
            'effects': [
              {'type': 'armor', 'value': 10, 'target': 'self'},
            ],
          },
          {
            'effects': [hit(12)],
          },
        ], []),
        'harpie': ('Harpie', 'Harpy', 20, 6, 10, [
          {
            'effects': [hit(6), status('vulnerable', 1, 2)],
          },
          {
            'effects': [hit(7)],
          },
        ], []),
      };

      for (final entry in expected.entries) {
        final e = registry.enemies.firstWhere((e) => e.id == entry.key);
        final row = entry.value;
        expect(
          (e.nameFr, e.nameEn, e.maxHp, e.baseDamage, e.critChance, e.tier,
              e.place),
          (row.$1, row.$2, row.$3, row.$4, row.$5, 2, 1.0),
          reason: e.id,
        );
        expect([for (final i in e.intents) i.toJson()], row.$6,
            reason: e.id);
        expect([for (final t in e.traits) t.toJson()], row.$7, reason: e.id);
      }

      final alpha = registry.enemies.firstWhere((e) => e.id == 'rat_alpha');
      expect(alpha.summon!.enemy.id, 'rat');
      expect(alpha.summon!.max, 2);
      final rat = registry.enemies.firstWhere((e) => e.id == 'rat');
      expect(rat.pluralName('fr'), 'rats');
      expect(rat.pluralName('en'), 'rats');
    });

    test(
        'les six ennemis neufs du tier 3 : valeurs, intentions, phases (B193, '
        'vague 6, B1 a B12)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      Map<String, dynamic> hit(int value, {int? hits, int? pierce}) => {
            'type': 'damage',
            'value': value,
            'hits': ?hits,
            'pierce': ?pierce,
            'target': 'hero',
          };
      Map<String, dynamic> status(String id, int value, int duration) => {
            'type': 'apply_status',
            'statusId': id,
            'value': value,
            'duration': duration,
            'target': 'hero',
          };
      Map<String, dynamic> armor(int value) =>
          {'type': 'armor', 'value': value, 'target': 'self'};
      // B9 : seules les intentions qu'une ligne de la fiche cite portent un
      // nom — la liste de la rage, Griffes, Trait d'ombre (B180, B198).
      Map<String, dynamic> named(
        String fr,
        String en,
        List<Map<String, dynamic>> effects,
      ) =>
          {'name_fr': fr, 'name_en': en, 'effects': effects};

      // id : (nameFr, nameEn, maxHp, baseDamage, critChance,
      // intentions, phases) ; tier 3, place 1.0 et aucun trait pour tous.
      final expected = <String, (
        String,
        String,
        int,
        int,
        int,
        List<Object?>,
        List<Object?>,
      )>{
        'squelette_faucheuse': (
          'Squelette faucheuse',
          'Reaper Skeleton',
          34,
          10,
          15,
          [
            {
              'effects': [hit(10), status('weakness', 1, 2)],
            },
            {
              'effects': [hit(14)],
            },
          ],
          [],
        ),
        'necromancien_novice': (
          'Nécromancien novice',
          'Novice Necromancer',
          26,
          7,
          10,
          [
            {
              'when': 'can_summon',
              'effects': [
                {
                  'type': 'summon',
                  'enemyId': 'squelette',
                  'value': 1,
                  'max': 1,
                  'target': 'self',
                },
              ],
            },
            named("Trait d'ombre", 'Shadow Bolt', [hit(7)]),
          ],
          [],
        ),
        'chevalier_dechu': (
          'Chevalier déchu',
          'Fallen Knight',
          40,
          9,
          15,
          [
            {
              'effects': [hit(9)],
            },
            {
              'effects': [armor(12)],
            },
            {
              'effects': [hit(11, pierce: 100)],
            },
          ],
          [],
        ),
        'sorciere_marais': (
          'Sorcière des marais',
          'Swamp Witch',
          28,
          6,
          10,
          [
            {
              'effects': [hit(6), status('poison', 3, 3)],
            },
            {
              'effects': [
                hit(6),
                {
                  'type': 'apply_status',
                  'statusId': 'freeze',
                  'value': 2,
                  'target': 'hero',
                },
              ],
            },
          ],
          [],
        ),
        'ogre_bourrin': (
          'Ogre bourrin',
          'Brute Ogre',
          60,
          10,
          15,
          [
            {
              'effects': [hit(10)],
            },
            {
              'effects': [hit(10)],
            },
            {
              'effects': [hit(16)],
            },
          ],
          [
            {
              'below': 50,
              'icon': '💢',
              'name_fr': 'la rage',
              'name_en': 'rage',
              'state_fr': 'En rage',
              'state_en': 'Enraged',
              'shout_fr': 'Rage !',
              'shout_en': 'Rage!',
              'intents': [
                named('Massue', 'Club', [hit(13)]),
                named('Frappe énorme', 'Mighty Blow', [hit(20)]),
              ],
            },
          ],
        ),
        'gargouille_animee': (
          'Gargouille animée',
          'Animated Gargoyle',
          44,
          9,
          10,
          [
            {
              'effects': [armor(12)],
            },
            {
              'effects': [hit(9)],
            },
          ],
          [
            {
              'below': 50,
              'icon': '👁️',
              'name_fr': "l'éveil",
              'name_en': 'awakening',
              'state_fr': 'Éveillée',
              'state_en': 'Awakened',
              'shout_fr': 'Éveil !',
              'shout_en': 'Awaken!',
              'spritePath':
                  'assets/data/enemies/gargouille_animee/sprite_eveil.png',
              'shadowPath':
                  'assets/data/enemies/gargouille_animee/sprite_eveil_shadow.png',
              'intents': [
                named('Griffes', 'Claws', [hit(6, hits: 2)]),
              ],
            },
          ],
        ),
      };

      for (final entry in expected.entries) {
        final e = registry.enemies.firstWhere((e) => e.id == entry.key);
        final row = entry.value;
        expect(
          (e.nameFr, e.nameEn, e.maxHp, e.baseDamage, e.critChance, e.tier,
              e.place),
          (row.$1, row.$2, row.$3, row.$4, row.$5, 3, 1.0),
          reason: e.id,
        );
        expect(
          (e.spritePath, e.shadowPath),
          (
            'assets/data/enemies/${e.id}/sprite.png',
            'assets/data/enemies/${e.id}/sprite_shadow.png',
          ),
          reason: e.id,
        );
        expect([for (final i in e.intents) i.toJson()], row.$6,
            reason: e.id);
        expect([for (final p in e.phases) p.toJson()], row.$7, reason: e.id);
        expect(e.traits, isEmpty, reason: e.id);
      }

      final necro =
          registry.enemies.firstWhere((e) => e.id == 'necromancien_novice');
      expect(necro.summon!.enemy.id, 'squelette');
      expect(necro.summon!.max, 1);
      final squelette = registry.enemies.firstWhere((e) => e.id == 'squelette');
      expect(squelette.pluralName('fr'), 'squelettes');
      expect(squelette.pluralName('en'), 'skeletons');
    });

    test('la Puissance de l Orc dure 99 tours (A9)', () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final orc = registry.enemies.firstWhere((e) => e.id == 'orc');
      final might = orc.intents[1].lead.effect;
      expect(might.statusId, 'might');
      expect(might.duration, 99);
    });
  });

  group('Les complements (P-05 vague 4)', () {
    Map<String, dynamic> damage(int value) =>
        {'type': 'damage', 'value': value, 'target': 'hero'};
    Map<String, dynamic> follow(
      String type,
      int value, {
      String? statusId,
      int? duration,
      String target = 'hero',
    }) =>
        {
          'type': type,
          'value': value,
          'statusId': ?statusId,
          'duration': ?duration,
          'target': target,
        };
    Map<String, dynamic> status(String id, int value, {int? duration}) =>
        follow('apply_status', value, statusId: id, duration: duration);
    Matcher refusal(String text) => throwsA(isA<FormatException>()
        .having((e) => e.message, 'message', contains(text)));

    test('un coup puis un complement sont admis, dans l ordre', () {
      final json = {
        'effects': [damage(3), status('freeze', 2)],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(intent.effects, hasLength(2));
      expect(intent.effects[1].line!.role, CastableRole.follow);
      expect(intent.lead.effect.type, 'damage');
      expect(intent.toJson(), json);
    });

    test('A4 : un complement apres un coup de plusieurs coups est refuse', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [
            {'type': 'damage', 'value': 3, 'hits': 2, 'target': 'hero'},
            status('poison', 1, duration: 2),
          ],
        }),
        refusal('un complément ne suit pas un coup de plusieurs coups'),
      );
    });

    test('un complement seul ou en tete est refuse', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [status('poison', 1, duration: 3)],
        }),
        refusal('`apply_status` est un complément'),
      );
      expect(
        () => EnemyIntent.fromJson({
          'effects': [status('poison', 1, duration: 3), damage(3)],
        }),
        refusal('`apply_status` est un complément'),
      );
    });

    test('un complement apres autre chose qu un coup est refuse', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [
            {'type': 'armor', 'value': 5, 'target': 'self'},
            follow('steal_gold', 5),
          ],
        }),
        refusal('reçu après `armor`'),
      );
    });

    test('deux coups sont refuses', () {
      expect(
        () => EnemyIntent.fromJson({
          'effects': [damage(3), damage(3)],
        }),
        refusal("`damage` n'en est pas un"),
      );
      expect(
        () => EnemyIntent.fromJson({
          'effects': [
            {
              'type': 'apply_status',
              'statusId': 'might',
              'value': 2,
              'target': 'self',
            },
            {'type': 'armor', 'value': 5, 'target': 'self'},
          ],
        }),
        refusal("`armor` n'en est pas un"),
      );
    });

    test('les lignes neuves et leur role', () {
      const table = EnemyEffect.castable;
      expect(table.length, 9);
      expect([for (final l in table) l.role], [
        CastableRole.lead,
        CastableRole.lead,
        CastableRole.lead,
        CastableRole.follow,
        CastableRole.follow,
        CastableRole.follow,
        CastableRole.follow,
        CastableRole.lead,
        CastableRole.lead,
      ]);
      expect([for (final l in table) l.priced],
          [false, false, false, true, true, true, true, true, true]);
      expect([for (final l in table) l.needsDuration],
          [null, null, null, true, false, null, null, null, null]);
    });

    test('un statut vers le heros exige sa duree, une charge la refuse', () {
      expect(() => EnemyEffect.fromJson(status('poison', 1)),
          refusal('exige `duration`'));
      expect(() => EnemyEffect.fromJson(status('freeze', 2, duration: 2)),
          refusal('refuse `duration`'));
      expect(EnemyEffect.fromJson(status('poison', 1, duration: 3)).line,
          isNotNull);
      expect(EnemyEffect.fromJson(status('freeze', 2)).line, isNotNull);
    });

    test('Faiblesse et Vulnerable vers le heros sont admis, duree exigee', () {
      for (final id in ['weakness', 'vulnerable']) {
        expect(EnemyEffect.fromJson(status(id, 1, duration: 2)).line,
            isNotNull,
            reason: id);
        expect(() => EnemyEffect.fromJson(status(id, 1)),
            refusal('exige `duration`'),
            reason: id);
      }
    });

    test('break_armor : admis vers le heros, tete payante', () {
      final json = {'type': 'break_armor', 'value': 8, 'target': 'hero'};
      final line = EnemyEffect.fromJson(json).line!;
      expect(line.role, CastableRole.lead);
      expect(line.priced, isTrue);
      final data = EnemyData.fromJson({
        'id': 'voleur',
        'maxHp': 20,
        'baseDamage': 6,
        'spritePath': 'voleur.png',
        'shadowPath': 'voleur_shadow.png',
        'intents': [
          {
            'effects': [json],
          },
        ],
      });
      expect(data.carriesEffect, isTrue);
    });

    test('break_armor : refuse vers soi, et sous 1', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'break_armor', 'value': 8, 'target': 'self'}),
        refusal("n'est pas un effet d'ennemi"),
      );
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'break_armor', 'value': 0, 'target': 'hero'}),
        refusal("`break_armor` : `value` est l'Armure retirée, au moins 1 — "
            'reçu 0'),
      );
    });

    test('une valeur sous 1 est refusee, nommee, sur les champs des familles '
        'PV et douce (damage, armor, apply_status) et sur la duree de la '
        'Faiblesse et de la Vulnerabilite', () {
      for (final bad in [0, -3]) {
        expect(
          () => EnemyEffect.fromJson(
              {'type': 'damage', 'value': bad, 'target': 'hero'}),
          refusal('`damage` : `value` est lue par les familles, au moins 1 — '
              'reçu $bad'),
        );
        expect(
          () => EnemyEffect.fromJson(
              {'type': 'armor', 'value': bad, 'target': 'self'}),
          refusal('`armor` : `value` est lue par les familles, au moins 1 — '
              'reçu $bad'),
        );
        expect(
          () => EnemyEffect.fromJson(status('freeze', bad)),
          refusal('`apply_status` (`freeze`) : `value` est lue par les '
              'familles, au moins 1 — reçu $bad'),
        );
        expect(
          () => EnemyEffect.fromJson(status('weakness', 1, duration: bad)),
          refusal('`apply_status` (`weakness`) : `duration` est lue par les '
              'familles, au moins 1 — reçu $bad'),
        );
        expect(
          () => EnemyEffect.fromJson(status('vulnerable', 1, duration: bad)),
          refusal('`apply_status` (`vulnerable`) : `duration` est lue par les '
              'familles, au moins 1 — reçu $bad'),
        );
      }
      expect(EnemyEffect.fromJson(status('freeze', 1)).line, isNotNull);
      expect(
        EnemyEffect.fromJson(status('weakness', 1, duration: 1)).line,
        isNotNull,
      );
    });

    test('lifesteal de 1 a 100, steal_gold des 1', () {
      for (final bad in [0, 101]) {
        expect(() => EnemyEffect.fromJson(follow('lifesteal', bad, target: 'self')),
            refusal('`value` est un pourcentage, de 1 à 100 — reçu $bad'));
      }
      expect(
          EnemyEffect.fromJson(follow('lifesteal', 50, target: 'self')).line,
          isNotNull);
      expect(() => EnemyEffect.fromJson(follow('steal_gold', 0)),
          refusal("`value` est un nombre d'or, au moins 1 — reçu 0"));
      expect(EnemyEffect.fromJson(follow('steal_gold', 5)).line, isNotNull);
    });

    test('IntentFollow : afflict, drain, steal ; chaque genre leve sur l autre '
        'role', () {
      IntentFollow of(Map<String, dynamic> json) =>
          IntentFollow.of(EnemyEffect.fromJson(json));
      expect(of(status('poison', 1, duration: 3)), IntentFollow.afflict);
      expect(of(status('freeze', 2)), IntentFollow.afflict);
      expect(of(follow('lifesteal', 50, target: 'self')), IntentFollow.drain);
      expect(of(follow('steal_gold', 5)), IntentFollow.steal);
      expect(() => IntentFollow.of(EnemyEffect.fromJson(damage(3))),
          throwsArgumentError);
      expect(
        () => IntentKind.of(
            EnemyEffect.fromJson(follow('lifesteal', 50, target: 'self'))),
        throwsArgumentError,
      );
    });

    test('le message nomme l ennemi et l intention d un complement en tete', () {
      expect(
        () => EnemyData.fromJson({
          'id': 'orc',
          'maxHp': 50,
          'baseDamage': 8,
          'spritePath': 'orc.png',
          'shadowPath': 'orc_shadow.png',
          'intents': [
            {
              'effects': [status('poison', 1, duration: 3)],
            },
          ],
        }),
        throwsA(isA<FormatException>().having(
            (e) => e.message, 'message', startsWith('`orc`, intention 0 :'))),
      );
    });
  });

  group('L invocation (P-05 vague 5)', () {
    Map<String, dynamic> summon({
      Object? enemyId = 'rat_test',
      Object? max = 2,
      int value = 1,
      String target = 'self',
    }) =>
        {
          'type': 'summon',
          'value': value,
          'enemyId': ?enemyId,
          'max': ?max,
          'target': target,
        };
    Map<String, dynamic> meneur(List<Map<String, dynamic>> effects) => {
          'id': 'meneur',
          'maxHp': 24,
          'baseDamage': 6,
          'spritePath': 'meneur.png',
          'shadowPath': 'meneur_shadow.png',
          'intents': [
            for (final effect in effects)
              {
                'effects': [effect],
              },
          ],
        };
    Matcher refusal(String text) => throwsA(isA<FormatException>()
        .having((e) => e.message, 'message', contains(text)));

    test('summon : admis vers soi, avec enemyId et max, tete payante', () {
      final effect = summonIntent().lead;
      expect(effect.enemyId, 'rat_test');
      expect(effect.max, 2);
      expect(effect.line!.role, CastableRole.lead);
      expect(effect.line!.priced, isTrue);
      expect(effect.toJson(), summon());
      expect(effect.withValue(2).enemyId, 'rat_test');
      expect(effect.withValue(2).max, 2);
    });

    test('summon : enemyId et max hors d un summon, ou absents, refuses', () {
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'damage', 'value': 3, 'enemyId': 'rat', 'target': 'hero'}),
        refusal('`enemyId` et `max` ne se lisent que sur `summon`'),
      );
      expect(
        () => EnemyEffect.fromJson(
            {'type': 'armor', 'value': 3, 'max': 2, 'target': 'self'}),
        refusal('`enemyId` et `max` ne se lisent que sur `summon`'),
      );
      expect(() => EnemyEffect.fromJson(summon(max: null)),
          refusal('`summon` exige `enemyId` et `max`'));
      expect(() => EnemyEffect.fromJson(summon(enemyId: null)),
          refusal('`summon` exige `enemyId` et `max`'));
    });

    test('summon : max sous 1, value sous 1 ou au-dessus de max, vers le '
        'heros, refuses', () {
      expect(() => EnemyEffect.fromJson(summon(max: 0)),
          refusal('`summon` : `max` est le nombre d\'invoqués vivants, au '
              'moins 1 — reçu 0'));
      expect(() => EnemyEffect.fromJson(summon(value: 0)),
          refusal('`summon` : `value` invocations par lancer, de 1 à `max` '
              '(2) — reçu 0'));
      expect(() => EnemyEffect.fromJson(summon(value: 3)),
          refusal('`summon` : `value` invocations par lancer, de 1 à `max` '
              '(2) — reçu 3'));
      expect(() => EnemyEffect.fromJson(summon(target: 'hero')),
          refusal("`summon` vers `hero` n'est pas un effet d'ennemi"));
    });

    test('summon a la racine d un enemy.json : refuse, resolu au registre', () {
      expect(
        () => EnemyData.fromJson(meneur([summon()])
          ..['summon'] = {'enemyId': 'rat_test', 'max': 2}),
        refusal("`summon` est résolu au registre, jamais écrit"),
      );
      expect(EnemyData.fromJson(meneur([summon()])).summonSpec,
          (enemyId: 'rat_test', max: 2));
    });

    test('deux summon qui ne nomment pas le meme enemyId et le meme max : '
        'refuses', () {
      for (final other in [
        summon(enemyId: 'loup'),
        summon(max: 3),
      ]) {
        expect(
          () => EnemyData.fromJson(meneur([summon(), other])),
          refusal('deux `summon` qui ne nomment pas le même `enemyId` et le '
              'même `max`'),
          reason: '$other',
        );
      }
      expect(EnemyData.fromJson(meneur([summon(), summon()])).summonSpec,
          (enemyId: 'rat_test', max: 2));
    });
  });

  group('Le choix d intention (P-05 vague 5)', () {
    Map<String, dynamic> damage(int value) =>
        {'type': 'damage', 'value': value, 'target': 'hero'};
    Map<String, dynamic> summon() => {
          'type': 'summon',
          'value': 1,
          'enemyId': 'rat_test',
          'max': 2,
          'target': 'self',
        };
    Map<String, dynamic> intent(
      Map<String, dynamic> effect, {
      Object? weight,
      Object? when,
    }) =>
        {
          'weight': ?weight,
          'when': ?when,
          'effects': [effect],
        };
    Map<String, dynamic> enemy(List<Map<String, dynamic>> intents) => {
          'id': 'loup',
          'maxHp': 18,
          'baseDamage': 6,
          'spritePath': 'loup.png',
          'shadowPath': 'loup_shadow.png',
          'intents': intents,
        };
    Matcher refusal(String text) => throwsA(isA<FormatException>()
        .having((e) => e.message, 'message', contains(text)));

    test('weight : entier >= 1, sur toutes les intentions ou aucune', () {
      for (final weight in <Object>[0, 1.5]) {
        expect(
          () => EnemyIntent.fromJson(intent(damage(3), weight: weight)),
          refusal('`weight` est un entier, au moins 1'),
          reason: '$weight',
        );
      }
      expect(
        () => EnemyData.fromJson(
            enemy([intent(damage(3), weight: 2), intent(damage(9))])),
        refusal('`weight` est sur toutes les intentions, ou sur aucune'),
      );
      final read = EnemyIntent.fromJson(intent(damage(3), weight: 2));
      expect(read.weight, 2);
      expect(read.toJson(), intent(damage(3), weight: 2));
    });

    test('when : can_summon seule, jamais sur la derniere, seulement avec un '
        'summon', () {
      expect(
        () => EnemyIntent.fromJson(intent(summon(), when: 'hp_low')),
        refusal('condition `hp_low` inconnue — admise : `can_summon`'),
      );
      expect(
        () => EnemyData.fromJson(enemy([
          intent(damage(6)),
          intent(summon(), when: 'can_summon'),
        ])),
        refusal("la dernière intention n'a pas de `when` : elle est le repli"),
      );
      expect(
        () => EnemyData.fromJson(enemy([
          intent(summon(), when: 'can_summon'),
          intent(summon()),
          intent(damage(6)),
        ])),
        refusal('`when` est sur toutes les intentions sauf la dernière, ou '
            'sur aucune'),
      );
      expect(
        () => EnemyIntent.fromJson(intent(damage(6), when: 'can_summon')),
        refusal('`can_summon` ne se lit que sur une intention qui invoque'),
      );
      final read = EnemyIntent.fromJson(intent(summon(), when: 'can_summon'));
      expect(read.when, IntentCondition.canSummon);
      expect(read.toJson(), intent(summon(), when: 'can_summon'));
    });

    test('weight et when sur un meme ennemi : refuses', () {
      expect(
        () => EnemyData.fromJson(enemy([
          intent(summon(), when: 'can_summon'),
          intent(damage(6), weight: 1),
        ])),
        refusal('`weight` et `when` ne vont pas sur un même ennemi'),
      );
    });

    test('intentMode : cycle, tirage, condition', () {
      expect(
        EnemyData.fromJson(enemy([intent(damage(3)), intent(damage(9))]))
            .intentModeAt(0),
        IntentMode.cycle,
      );
      expect(
        EnemyData.fromJson(enemy([
          intent(damage(3), weight: 2),
          intent(damage(9), weight: 1),
        ])).intentModeAt(0),
        IntentMode.weighted,
      );
      expect(
        EnemyData.fromJson(enemy([
          intent(summon(), when: 'can_summon'),
          intent(damage(6)),
        ])).intentModeAt(0),
        IntentMode.conditional,
      );
    });

    test('name_fr et name_en d une intention : ensemble, non vides', () {
      for (final names in <Map<String, dynamic>>[
        {'name_fr': 'Morsure'},
        {'name_en': 'Bite'},
        {'name_fr': '', 'name_en': 'Bite'},
        {'name_fr': 'Morsure', 'name_en': ''},
      ]) {
        expect(
          () => EnemyIntent.fromJson({...intent(damage(3)), ...names}),
          refusal('`name_fr` et `name_en` vont ensemble, non vides'),
          reason: '$names',
        );
      }
      final named = {
        'name_fr': 'Morsure',
        'name_en': 'Bite',
        ...intent(damage(3)),
      };
      final read = EnemyIntent.fromJson(named);
      expect(read.nameOf('fr'), 'Morsure');
      expect(read.nameOf('en'), 'Bite');
      expect(read.toJson(), named);
      expect(EnemyIntent.fromJson(intent(damage(3))).nameOf('fr'), isNull);
    });

    test('name_plural_fr et name_plural_en a la racine : ensemble, non vides ;'
        ' gardes par les copies', () {
      for (final names in <Map<String, dynamic>>[
        {'name_plural_fr': 'rats'},
        {'name_plural_en': 'rats'},
        {'name_plural_fr': '', 'name_plural_en': 'rats'},
        {'name_plural_fr': 'rats', 'name_plural_en': ''},
      ]) {
        expect(
          () => EnemyData.fromJson({...enemy([intent(damage(3))]), ...names}),
          refusal('`name_plural_fr` et `name_plural_en` vont ensemble, non '
              'vides'),
          reason: '$names',
        );
      }
      final read = EnemyData.fromJson({
        ...enemy([intent(damage(3))]),
        'name_plural_fr': 'rats',
        'name_plural_en': 'rats',
      });
      expect(read.pluralName('fr'), 'rats');
      expect(read.pluralName('en'), 'rats');
      expect(EnemyData.fromJson(enemy([intent(damage(3))])).pluralName('fr'),
          isNull);
      for (final copy in [
        read.withTraits(const []),
        read.withSummon(SummonLink(read, 1)),
      ]) {
        expect(copy.namePluralFr, 'rats');
        expect(copy.namePluralEn, 'rats');
      }
    });
  });

  group('Le perce-armure (P-05 vague 6, A27)', () {
    Map<String, dynamic> strike({
      Object? pierce = 100,
      int value = 11,
      int hits = 1,
    }) =>
        {
          'type': 'damage',
          'value': value,
          if (hits > 1) 'hits': hits,
          'target': 'hero',
          'pierce': pierce,
        };
    Map<String, dynamic> attackJson() =>
        {'type': 'damage', 'value': 11, 'target': 'hero'};

    test('pierce refuse hors d un damage vers le heros et hors de 1 a 100', () {
      for (final json in <Map<String, dynamic>>[
        {'type': 'armor', 'value': 5, 'target': 'self', 'pierce': 100},
        {'type': 'break_armor', 'value': 8, 'target': 'hero', 'pierce': 100},
        {'type': 'damage', 'value': 5, 'target': 'self', 'pierce': 100},
        {
          'type': 'apply_status',
          'statusId': 'poison',
          'value': 1,
          'duration': 3,
          'target': 'hero',
          'pierce': 100,
        },
      ]) {
        expect(
          () => EnemyEffect.fromJson(json),
          refusing('`pierce` ne se lit que sur un `damage` vers `hero`'),
          reason: '$json',
        );
      }
      for (final bad in <Object>[0, 101, -5, 50.5, '100']) {
        expect(
          () => EnemyEffect.fromJson(strike(pierce: bad)),
          refusing(
            "`pierce` est la part de l'Armure ignorée, de 1 à 100 — reçu $bad",
          ),
          reason: '$bad',
        );
      }
      for (final good in [1, 50, 100]) {
        final json = strike(pierce: good);
        final effect = EnemyEffect.fromJson(json);
        expect(effect.pierce, good);
        expect(effect.toJson(), json);
      }
      expect(EnemyEffect.fromJson(attackJson()).pierce, isNull);
    });

    test('chaque coup d un coup multiple perce ; un complement peut suivre', () {
      final multi = EnemyEffect.fromJson(strike(hits: 2));
      expect((multi.effect.hits, multi.pierce), (2, 100));
      final intent = EnemyIntent.fromJson({
        'effects': [
          strike(),
          {
            'type': 'apply_status',
            'statusId': 'poison',
            'value': 2,
            'duration': 3,
            'target': 'hero',
          },
        ],
      });
      expect(intent.lead.pierce, 100);
      expect(intent.toJson()['effects'], [strike(), isA<Map>()]);
    });

    test('withValue et la valeur effective gardent la part ignoree', () async {
      final rules = (await loadGameDataRegistry(rootBundle)).encounterRules!;
      final effect = EnemyEffect.fromJson(strike(pierce: 60));
      expect(effect.withValue(14).pierce, 60);
      // m = 2 : la Puissance de frappe 9 x 2, la table posee comme a la
      // composition (spec P-05 vague 7, A11, A22).
      final knight = EnemyInstance(
        data: const EnemyData(
          id: 'chevalier',
          maxHp: 40,
          baseDamage: 9,
          spritePath: '',
        ),
        stats: EntityStats(maxPv: 40, currentPv: 40, armure: 0, might: 18),
        currentIntent: EnemyIntent([effect]),
        coefficient: 2,
        families: rules.families,
      );
      expect(knight.effectiveIntent!.lead.pierce, 60);
      expect(knight.effectiveIntent!.lead.effect.value, 22);
    });

    test('le genre : une Attaque percante a tout total, un coup sans pierce '
        'garde son palier', () {
      for (final (value, hits) in [(3, 1), (6, 1), (12, 1), (25, 1), (3, 2)]) {
        expect(
          IntentKind.of(
              EnemyEffect.fromJson(strike(value: value, hits: hits))),
          IntentKind.piercingAttack,
          reason: '$value×$hits',
        );
      }
      expect(IntentKind.of(EnemyEffect.fromJson(attackJson())),
          IntentKind.attack);
    });

    test('un ennemi qui perce porte un effet (B193) : sans ligne priced', () {
      EnemyData knight(Map<String, dynamic> hit) => EnemyData.fromJson({
            'id': 'chevalier',
            'maxHp': 40,
            'baseDamage': 9,
            'spritePath': 'chevalier.png',
            'shadowPath': 'chevalier_shadow.png',
            'intents': [
              {
                'effects': [hit],
              },
            ],
          });
      expect(knight(strike()).carriesEffect, isTrue);
      expect(knight(attackJson()).carriesEffect, isFalse);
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

    /// Passe l'intention par tous les lecteurs que le HUD appelle au build,
    /// portée par [caster] (la Sonde par défaut) : l'infobulle reçoit le
    /// compte de son invocation.
    void readEverywhere(
      EnemyIntent intent,
      ChargeCatalog charges, {
      EnemyInstance? caster,
    }) {
      final enemy = (caster ??
              EnemyInstance(
                data: data,
                stats:
                    EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
              ))
          .copyWith(currentIntent: intent);
      final kind = IntentKind.of(intent.lead);
      // Une Attaque perçante n'a pas de visuel de genre : sa pastille prend
      // la couleur du palier de son total (A29), lue par `IntentPips.of`.
      if (kind != IntentKind.piercingAttack) IntentPips.visuals(kind);
      for (final l10n in locales) {
        IntentPips.of(intent, skipped: false, l10n: l10n);
        for (final effect in intent.effects) {
          IntentTexts.compactValue(effect, l10n);
        }
        IntentTexts.label(l10n, intent);
        IntentTexts.explanation(
          l10n,
          intent: intent,
          enemyName: 'X',
          summon: IntentTexts.summonOf(enemy, l10n.localeName),
        );
        EnemySheetView.of(
          enemy,
          charges: charges,
          l10n: l10n,
          locale: l10n.localeName,
        );
      }
    }

    test('chaque ligne de castable est lue par tous les lecteurs', () async {
      final charges = (await loadGameDataRegistry(rootBundle)).charges;
      final strike = EnemyEffect(
        const CardEffect(type: 'damage', value: 3),
        EnemyEffectTarget.hero,
      );
      // Un `summon` se lit sur un lanceur à invocation résolue, un rat à ses
      // côtés : l'infobulle et la fiche disent son compte.
      final leader = instance(summonerTest, id: 'meneur');
      final summoner = PackRules.refresh([
        leader,
        instance(ratTest, summonerId: 'meneur'),
      ]).first;
      for (final line in EnemyEffect.castable) {
        final isSummon = line.type == 'summon';
        for (final statusId in line.statusIds ?? <String?>{null}) {
          final effect = EnemyEffect(
            CardEffect(
              type: line.type,
              value: 3,
              statusId: statusId,
              duration: line.needsDuration == true ? 99 : null,
            ),
            line.target,
            enemyId: isSummon ? 'rat_test' : null,
            max: isSummon ? 2 : null,
          );
          expect(line.admits(effect), isTrue, reason: line.label);
          final intent = line.role == CastableRole.follow
              ? EnemyIntent([strike, effect])
              : EnemyIntent([effect]);
          expect(
            () => readEverywhere(
              intent,
              charges,
              caster: isSummon ? summoner : null,
            ),
            returnsNormally,
            reason: line.label,
          );
          if (!isSummon) continue;
          for (final l10n in locales) {
            expect(
              IntentTexts.explanation(
                l10n,
                intent: intent,
                enemyName: 'X',
                summon: IntentTexts.summonOf(summoner, l10n.localeName),
              ),
              contains(l10n.localeName == 'fr' ? '1 sur 2' : '1 of 2'),
            );
          }
        }
      }
      final multi = multiHitIntent(3, 2);
      expect(() => readEverywhere(multi, charges), returnsNormally);
      for (final l10n in locales) {
        expect(IntentTexts.compactValue(multi.lead, l10n), '3×2');
      }
      for (final l10n in locales) {
        expect(
          IntentTexts.compactValue(
            EnemyEffect(
              const CardEffect(type: 'break_armor', value: 8),
              EnemyEffectTarget.hero,
            ),
            l10n,
          ),
          '8',
        );
      }
    });

    test('le genre neuf : un coup percant, a un ou deux coups, suivi de chaque '
        'complement, est lu par tous les lecteurs', () async {
      final charges = (await loadGameDataRegistry(rootBundle)).charges;
      final pierced = EnemyEffect(
        const CardEffect(type: 'damage', value: 11),
        EnemyEffectTarget.hero,
        pierce: 100,
      );
      final intents = [
        EnemyIntent([pierced]),
        EnemyIntent([
          EnemyEffect(
            const CardEffect(type: 'damage', value: 3, hits: 2),
            EnemyEffectTarget.hero,
            pierce: 50,
          ),
        ]),
        for (final line in EnemyEffect.castable)
          if (line.role == CastableRole.follow)
            for (final statusId in line.statusIds ?? <String?>{null})
              EnemyIntent([
                pierced,
                EnemyEffect(
                  CardEffect(
                    type: line.type,
                    value: 3,
                    statusId: statusId,
                    duration: line.needsDuration == true ? 99 : null,
                  ),
                  line.target,
                ),
              ]),
      ];
      expect(intents, hasLength(2 + 8));
      for (final intent in intents) {
        expect(IntentKind.of(intent.lead), IntentKind.piercingAttack);
        expect(() => readEverywhere(intent, charges), returnsNormally,
            reason: intent.effects.map((e) => e.effect.type).join(' + '));
      }
    });

    test('chaque intention et chaque trait de chaque ennemi livre sont lus',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      for (final enemy in registry.enemies) {
        final carrier = EnemyInstance(
          data: enemy,
          stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
          currentIntent: enemy.intents.first,
        );
        // Toutes les listes : la racine, puis celle de chaque phase.
        for (final intent in enemy.allIntents) {
          expect(
            () => readEverywhere(intent, registry.charges, caster: carrier),
            returnsNormally,
            reason: enemy.id,
          );
        }
        for (final l10n in locales) {
          expect(
            StatusReadout.ofTraits(
              carrier,
              registry.charges,
              l10n,
              l10n.localeName,
            ),
            hasLength(enemy.traits.length),
            reason: enemy.id,
          );
          final sheet = EnemySheetView.of(
            carrier,
            charges: registry.charges,
            l10n: l10n,
            locale: l10n.localeName,
          );
          expect(sheet.traits, hasLength(enemy.traits.length),
              reason: enemy.id);
        }
        for (final trait in enemy.traits.whereType<RiposteTrait>()) {
          for (final effect in trait.effects) {
            expect(
              RiposteTrait.castable.any((line) => line.admits(effect)),
              isTrue,
              reason: enemy.id,
            );
          }
        }
      }

      // Deux gardes contre un parcours vide.
      expect(
        {
          for (final e in registry.enemies)
            if (e.traits.isNotEmpty) e.id,
        },
        {
          'kobold_eclaireur',
          'rat_alpha',
          'slime_braise',
          'slime_givre',
          'slime_orage',
        },
      );
      expect(
        {
          for (final e in registry.enemies)
            if (e.allIntents.any((i) => i.effects.length == 2)) e.id,
        },
        {
          'araignee_venimeuse',
          'corbeau_charognard',
          'gobelin',
          'harpie',
          'slime_braise',
          'slime_givre',
          'slime_orage',
          'sorciere_marais',
          'squelette',
          'squelette_faucheuse',
          'zombie_enrage',
        },
      );
    });
  });
}
