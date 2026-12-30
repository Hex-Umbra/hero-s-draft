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
import 'package:roguelike_card_game/models/data/target_selector.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';

import 'phase_fixtures.dart';
import 'summon_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Matcher refusing(Pattern message) => throwsA(
        isA<FormatException>()
            .having((e) => e.message, 'message', contains(message)),
      );

  group('EnemyEffect', () {
    test('une cle ou une cible fautive est refusee, nommee', () {
      // (cas, effet, ce que le message nomme).
      final cases = <(String, Map<String, dynamic>, String)>[
        for (final key in ['statusId', 'duration'])
          (
            '$key hors apply_status',
            {
              'type': 'damage',
              'value': 4,
              'target': 'hero',
              key: key == 'duration' ? 3 : 'poison',
            },
            'clé `$key` refusée sur un effet `damage`',
          ),
        (
          'une cible absente',
          {'type': 'damage', 'value': 8},
          '`target` est exigée',
        ),
        (
          'une cible inconnue',
          {'type': 'damage', 'value': 8, 'target': 'foes'},
          'cible `foes` inconnue',
        ),
        (
          'une cle mal ecrite',
          {'type': 'damage', 'value': 8, 'targte': 'hero'},
          'clé `targte`',
        ),
        (
          'mightRatio',
          {'type': 'damage', 'value': 8, 'target': 'hero', 'mightRatio': 0.5},
          '`mightRatio`',
        ),
        (
          'scaleWith',
          {
            'type': 'damage',
            'value': 8,
            'target': 'hero',
            'scaleWith': {'source': 'might'},
          },
          '`scaleWith`',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyEffect.fromJson(json), refusing(message),
            reason: label);
      }
    });

    test('ally exige select ; select refuse ailleurs ; chaque faute du '
        'selecteur, nommee', () {
      Map<String, dynamic> heal(Object? select) => {
            'type': 'heal',
            'value': 12,
            'target': 'ally',
            'select': ?select,
          };
      // (cas, effet, ce que le message nomme).
      final cases = <(String, Map<String, dynamic>, String)>[
        ('ally sans select', heal(null), '`ally` exige `select`'),
        (
          'select vers le heros',
          {
            'type': 'damage',
            'value': 8,
            'target': 'hero',
            'select': {'rule': 'strongest'},
          },
          '`select` ne se lit que sur un effet vers `ally`',
        ),
        (
          'select vers soi',
          {
            'type': 'armor',
            'value': 5,
            'target': 'self',
            'select': {'rule': 'most_wounded'},
          },
          '`select` ne se lit que sur un effet vers `ally`',
        ),
        (
          'select qui n est pas un objet',
          heal('strongest'),
          '`select` est un objet',
        ),
        ('select sans regle', heal(<String, dynamic>{}), '`select` exige `rule`'),
        (
          'une regle inconnue',
          heal({'rule': 'random'}),
          'règle `random` inconnue — admises : `most_wounded`, `strongest`',
        ),
        (
          'une cle inconnue',
          heal({'rule': 'most_wounded', 'seuil': 25}),
          'clé `seuil` refusée sur `select`',
        ),
        for (final bad in <Object>[0, 100, -5, 25.5, '25'])
          (
            'minLost $bad',
            heal({'rule': 'most_wounded', 'minLost': bad}),
            '`minLost` est un entier de 1 à 99',
          ),
        (
          'minLost sur strongest',
          {
            'type': 'apply_status',
            'statusId': 'might',
            'value': 2,
            'target': 'ally',
            'select': {'rule': 'strongest', 'minLost': 25},
          },
          '`minLost` ne se lit que sur `most_wounded`',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyEffect.fromJson(json), refusing(message),
            reason: label);
      }

      // (selecteur ecrit, regle lue, seuil lu).
      final admitted = <(Map<String, dynamic>, TargetRule, int?)>[
        ({'rule': 'most_wounded'}, TargetRule.mostWounded, null),
        ({'rule': 'most_wounded', 'minLost': 1}, TargetRule.mostWounded, 1),
        ({'rule': 'most_wounded', 'minLost': 99}, TargetRule.mostWounded, 99),
        ({'rule': 'strongest'}, TargetRule.strongest, null),
      ];
      for (final (select, rule, minLost) in admitted) {
        final effect = EnemyEffect.fromJson(heal(select));
        expect(effect.target, EnemyEffectTarget.ally, reason: '$select');
        expect(effect.select!.rule, rule, reason: '$select');
        expect(effect.select!.minLost, minLost, reason: '$select');
        expect(effect.toJson(), heal(select), reason: '$select');
        expect(effect.withValue(30).select, same(effect.select));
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

    test('un effet hors de la table est refuse, le message dit la table', () {
      // (cas, effet, ce que le message dit).
      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'draw',
          {'type': 'draw', 'value': 1, 'target': 'hero'},
          "`draw` vers `hero` n'est pas un effet d'ennemi — admis : "
              '`damage` → `hero`, `armor` → `self`, '
              '`apply_status` (`might`) → `self`, '
              '`apply_status` (`poison`, `weakness`, `vulnerable`) → `hero`, '
              '`apply_status` (`freeze`, `burn`, `shock`) → `hero`, '
              '`lifesteal` → `self`, `steal_gold` → `hero`, `bury` → `hero`, '
              '`break_armor` → `hero`, `summon` → `self`, `heal` → `ally`, '
              '`apply_status` (`might`) → `ally`, `armor` → `allies`, '
              '`apply_status` (`might`) → `allies`, `heal` → `self`, '
              '`wind_up` → `self`, `apply_status` (`mark`) → `hero`, '
              '`countdown` → `self`, `devour` → `ally`',
        ),
        (
          'gain_mana',
          {'type': 'gain_mana', 'value': 1, 'target': 'self'},
          '`gain_mana` vers `self`',
        ),
        for (final (label, json) in <(String, Map<String, dynamic>)>[
          (
            'une Puissance vers le heros',
            {
              'type': 'apply_status',
              'statusId': 'might',
              'value': 2,
              'target': 'hero',
            },
          ),
          (
            'un autre statut sur soi',
            {
              'type': 'apply_status',
              'statusId': 'poison',
              'value': 2,
              'target': 'self',
            },
          ),
          (
            'une charge sur soi',
            {
              'type': 'apply_status',
              'statusId': 'freeze',
              'value': 2,
              'target': 'self',
            },
          ),
          ('un coup sur soi', {'type': 'damage', 'value': 5, 'target': 'self'}),
          (
            'une Armure vers le heros',
            {'type': 'armor', 'value': 5, 'target': 'hero'},
          ),
        ])
          (label, json, "n'est pas un effet d'ennemi"),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyEffect.fromJson(json), refusing(message),
            reason: label);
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

    test('une intention mal formee est refusee, nommee', () {
      // (cas, intention, ce que le message dit).
      final cases = <(String, Map<String, dynamic>, String)>[
        ('effects absente', {}, '`effects` est exigée'),
        ('effects vide', {'effects': []}, '`effects` est exigée'),
        (
          'l ancien format',
          {'type': 'attack', 'value': 5},
          "format d'avant `0.6.3` : écrire `effects`",
        ),
        ('l ancien format, sans type', {'value': 5}, "format d'avant `0.6.3`"),
        (
          'une autre cle a la racine',
          {
            'effects': [damage(8)],
            'name': 'Morsure',
          },
          'clé `name` refusée sur une intention',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyIntent.fromJson(json), refusal(message),
            reason: label);
      }
    });

    test('un coup et deux alterations distinctes a duree : admis ; quatre '
        'effets, un vol de vie, un larcin ou une charge en deuxieme suivi d une '
        'alteration, une charge en troisieme, deux fois le meme statut : '
        'refuses', () {
      Map<String, dynamic> afflict(String id) => {
            'type': 'apply_status',
            'statusId': id,
            'value': 1,
            'duration': 2,
            'target': 'hero',
          };
      Map<String, dynamic> charge(String id) => {
            'type': 'apply_status',
            'statusId': id,
            'value': 2,
            'target': 'hero',
          };
      final drain = {'type': 'lifesteal', 'value': 50, 'target': 'self'};
      final steal = {'type': 'steal_gold', 'value': 5, 'target': 'hero'};

      expect(EnemyIntent.maxEffects, 3);
      final json = {
        'effects': [damage(8), afflict('vulnerable'), afflict('weakness')],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(intent.effects, hasLength(3));
      expect(intent.toJson(), json);

      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'quatre effets',
          [
            damage(8),
            afflict('poison'),
            afflict('weakness'),
            afflict('vulnerable'),
          ],
          '4 effets : une intention en porte 3 au plus',
        ),
        (
          'un vol de vie en deuxieme',
          [damage(8), drain, afflict('poison')],
          'à trois effets, le deuxième et le troisième sont des altérations '
              'à durée vers le héros — `lifesteal` n\'en est pas une',
        ),
        (
          'un larcin en deuxieme',
          [damage(8), steal, afflict('poison')],
          '`steal_gold` n\'en est pas une',
        ),
        (
          'une charge en deuxieme',
          [damage(8), charge('freeze'), afflict('poison')],
          '`apply_status` (`freeze`) n\'en est pas une',
        ),
        (
          'une charge en troisieme',
          [damage(8), afflict('poison'), charge('burn')],
          '`apply_status` (`burn`) n\'en est pas une',
        ),
        (
          'deux fois le meme statut',
          [damage(8), afflict('poison'), afflict('poison')],
          'à trois effets, deux altérations distinctes — `poison` deux fois',
        ),
        (
          'un coup de plusieurs coups en tete',
          [
            {'type': 'damage', 'value': 3, 'hits': 2, 'target': 'hero'},
            afflict('poison'),
            afflict('weakness'),
          ],
          'un complément ne suit pas un coup de plusieurs coups',
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('heal et la Puissance vers un allie : en tete, seuls', () {
      final heal = {
        'type': 'heal',
        'value': 12,
        'target': 'ally',
        'select': {'rule': 'most_wounded', 'minLost': 25},
      };
      final boost = {
        'type': 'apply_status',
        'statusId': 'might',
        'value': 2,
        'duration': 99,
        'target': 'ally',
        'select': {'rule': 'strongest'},
      };
      final poison = {
        'type': 'apply_status',
        'statusId': 'poison',
        'value': 1,
        'duration': 3,
        'target': 'hero',
      };

      final healing = EnemyIntent.fromJson({
        'effects': [heal],
      });
      expect(healing.lead.line!.role, CastableRole.lead);
      expect(IntentKind.of(healing.lead), IntentKind.heal);
      final boosting = EnemyIntent.fromJson({
        'effects': [boost],
      });
      expect(boosting.lead.line!.role, CastableRole.lead);
      expect(IntentKind.of(boosting.lead), IntentKind.buff);

      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'un soin suivi d une alteration',
          [heal, poison],
          "un complément ne suit qu'un `damage` → `hero` — reçu après `heal`",
        ),
        (
          'un renfort suivi d une alteration',
          [boost, poison],
          'reçu après `apply_status`',
        ),
        ('un coup puis un soin', [damage(8), heal], "`heal` n'en est pas un"),
        (
          'un soin puis un renfort',
          [heal, boost],
          "`apply_status` n'en est pas un",
        ),
        (
          'un soin vers le heros',
          [
            {'type': 'heal', 'value': 12, 'target': 'hero'},
          ],
          "`heal` vers `hero` n'est pas un effet d'ennemi",
        ),
        (
          'un soin sous 1',
          [
            {...heal, 'value': 0},
          ],
          '`heal` : `value` est lue par les familles, au moins 1 — reçu 0',
        ),
        (
          'une Armure vers un allie',
          [
            {
              'type': 'armor',
              'value': 5,
              'target': 'ally',
              'select': {'rule': 'most_wounded'},
            },
          ],
          "`armor` vers `ally` n'est pas un effet d'ennemi",
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('heal vers soi : admis, seul, sans select', () {
      final heal = {'type': 'heal', 'value': 12, 'target': 'self'};
      final healing = EnemyIntent.fromJson({
        'effects': [heal],
      });
      expect(healing.lead.line!.role, CastableRole.lead);
      expect(healing.lead.target, EnemyEffectTarget.self);
      expect(healing.lead.select, isNull);
      expect(IntentKind.of(healing.lead), IntentKind.heal);
      expect(healing.toJson()['effects'], [heal]);

      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'un select',
          [
            {
              ...heal,
              'select': {'rule': 'most_wounded'},
            },
          ],
          '`select` ne se lit que sur un effet vers `ally`',
        ),
        (
          'suivi d une alteration',
          [
            heal,
            {
              'type': 'apply_status',
              'statusId': 'poison',
              'value': 1,
              'duration': 3,
              'target': 'hero',
            },
          ],
          "un complément ne suit qu'un `damage` → `hero` — reçu après `heal`",
        ),
        ('apres un coup', [damage(8), heal], "`heal` n'en est pas un"),
        (
          'sous 1',
          [
            {...heal, 'value': 0},
          ],
          '`heal` : `value` est lue par les familles, au moins 1 — reçu 0',
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('un elan : vers soi, seul ; value et tout autre champ refuses ; '
        'aller-retour toJson', () {
      final windUp = {'type': 'wind_up', 'target': 'self'};
      final json = {
        'name_fr': 'Hache levée',
        'name_en': 'Raised Axe',
        'effects': [windUp],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(intent.lead.line!.role, CastableRole.lead);
      expect(intent.lead.target, EnemyEffectTarget.self);
      expect(IntentKind.of(intent.lead), IntentKind.windUp);
      expect(intent.toJson(), json);

      final poison = {
        'type': 'apply_status',
        'statusId': 'poison',
        'value': 1,
        'duration': 3,
        'target': 'hero',
      };
      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        for (final (key, value) in <(String, Object)>[
          ('value', 19),
          ('hits', 2),
          ('statusId', 'might'),
          ('duration', 2),
          ('enemyId', 'rat_test'),
          ('max', 2),
          ('pierce', 50),
          ('select', {'rule': 'strongest'}),
        ])
          (
            key,
            [
              {...windUp, key: value},
            ],
            'clé `$key` refusée sur `wind_up`',
          ),
        (
          'vers le heros',
          [
            {'type': 'wind_up', 'target': 'hero'},
          ],
          "`wind_up` vers `hero` n'est pas un effet d'ennemi",
        ),
        (
          'suivi d une alteration',
          [windUp, poison],
          "un complément ne suit qu'un `damage` → `hero` — reçu après "
              '`wind_up`',
        ),
        ('apres un coup', [damage(8), windUp], "`wind_up` n'en est pas un"),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('un compte a rebours : vers soi, seul, sans montant', () {
      final countdown = {'type': 'countdown', 'target': 'self'};
      final json = {
        'effects': [countdown],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(intent.lead.isCountdown, isTrue);
      expect(intent.lead.line!.role, CastableRole.lead);
      expect(IntentKind.of(intent.lead), IntentKind.countdown);
      expect(intent.toJson(), json);

      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'un montant',
          [
            {...countdown, 'value': 2},
          ],
          'clé `value` refusée sur `countdown`',
        ),
        (
          'vers le heros',
          [
            {'type': 'countdown', 'target': 'hero'},
          ],
          "`countdown` vers `hero` n'est pas un effet d'ennemi",
        ),
        (
          'apres un coup',
          [damage(8), countdown],
          "`countdown` n'en est pas un",
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('un Festin : vers un allie, au selecteur, seul, sans montant, jamais '
        'sous has_target', () {
      final devour = {
        'type': 'devour',
        'target': 'ally',
        'select': {'rule': 'strongest'},
      };
      final json = {
        'effects': [devour],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(intent.lead.isDevour, isTrue);
      expect(intent.lead.line!.role, CastableRole.lead);
      expect(IntentKind.of(intent.lead), IntentKind.devour);
      expect(intent.toJson(), json);

      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'un montant',
          [
            {...devour, 'value': 12},
          ],
          'clé `value` refusée sur `devour` — admises : `type`, `target`, '
              '`select`',
        ),
        (
          'sans selecteur',
          [
            {...devour}..remove('select'),
          ],
          '`ally` exige `select`',
        ),
        (
          'vers soi',
          [
            {'type': 'devour', 'target': 'self'},
          ],
          "`devour` vers `self` n'est pas un effet d'ennemi",
        ),
        (
          'un autre selecteur',
          [
            {
              ...devour,
              'select': {'rule': 'most_wounded'},
            },
          ],
          '`devour` ne se règle que sur `strongest` — reçu `most_wounded`',
        ),
        ('apres un coup', [damage(8), devour], "`devour` n'en est pas un"),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
      expect(
        () => EnemyIntent.fromJson({...json, 'when': 'has_target'}),
        refusal('`has_target` ne se lit que sur une intention qui vise un '
            'allié'),
      );
    });

    test('la marque : vers le heros, seule, sa duree exigee et au moins 1', () {
      final mark = {
        'type': 'apply_status',
        'statusId': 'mark',
        'value': 18,
        'duration': 2,
        'target': 'hero',
      };
      final marking = EnemyIntent.fromJson({
        'effects': [mark],
      });
      expect(marking.lead.line!.role, CastableRole.lead);
      expect(marking.lead.target, EnemyEffectTarget.hero);
      expect(IntentKind.of(marking.lead), IntentKind.mark);
      expect(() => IntentFollow.of(marking.lead), throwsArgumentError);
      expect(marking.toJson()['effects'], [mark]);
      expect(
        EnemyEffect.fromJson({...mark, 'duration': 1}).effect.duration,
        1,
      );

      final poison = {...mark, 'statusId': 'poison', 'value': 1};
      // (cas, effets, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'sans duree',
          [{...mark}..remove('duration')],
          '`apply_status` (`mark`) vers `hero` exige `duration`',
        ),
        for (final bad in [0, -1])
          (
            'duree $bad',
            [
              {...mark, 'duration': bad},
            ],
            '`apply_status` (`mark`) : `duration` compte les tours du '
                'porteur, au moins 1 — reçu $bad',
          ),
        (
          'montant 0',
          [
            {...mark, 'value': 0},
          ],
          '`apply_status` (`mark`) : `value` est lue par les familles, au '
              'moins 1 — reçu 0',
        ),
        (
          'vers soi',
          [
            {...mark, 'target': 'self'},
          ],
          "`apply_status` (`mark`) vers `self` n'est pas un effet d'ennemi",
        ),
        (
          'vers un allie',
          [
            {
              ...mark,
              'target': 'ally',
              'select': {'rule': 'strongest'},
            },
          ],
          "`apply_status` (`mark`) vers `ally` n'est pas un effet d'ennemi",
        ),
        (
          'suivie d une alteration',
          [mark, poison],
          "un complément ne suit qu'un `damage` → `hero` — reçu après "
              '`apply_status`',
        ),
        (
          'apres un coup',
          [damage(8), mark],
          "`apply_status` n'en est pas un",
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('un elan sans coup derriere lui est refuse, nomme : en fin de liste, '
        'sous weight ou when, devant autre chose qu un coup, ou avec une phase '
        'ulterieure qui n ouvre pas par un coup, ou ponderee, ou sous '
        'condition, meme si sa premiere intention est un coup', () {
      Map<String, dynamic> intent(
        Map<String, dynamic> effect, {
        int? weight,
        String? when,
      }) =>
          {
            'weight': ?weight,
            'when': ?when,
            'effects': [effect],
          };
      final windUp = intent({'type': 'wind_up', 'target': 'self'});
      final blow = intent(damage(19));
      final guard = intent({'type': 'armor', 'value': 5, 'target': 'self'});
      final summon = {
        'type': 'summon',
        'value': 1,
        'enemyId': 'rat_test',
        'max': 2,
        'target': 'self',
      };
      Map<String, dynamic> phase(int below, List<Object?> intents) => {
            ...phaseTest(below: below, intents: const []).toJson(),
            'intents': intents,
          };
      Map<String, dynamic> phased(
        List<Object?> root,
        List<Map<String, dynamic>> phases,
      ) =>
          {...enemy(root), 'phases': phases};

      // Admis : un coup derrière chaque élan, la phase d'après ouvre par un
      // coup ; une phase d'avant l'élan choisit comme elle veut.
      for (final (label, json) in [
        ('un cycle', enemy([windUp, blow])),
        ('deux elans', enemy([guard, windUp, blow, windUp, blow])),
        (
          'une phase ulterieure en cycle qui ouvre par un coup',
          phased([windUp, blow], [
            phase(50, [blow, windUp, blow]),
          ]),
        ),
        (
          'une phase d avant l elan, ponderee',
          phased([
            intent(damage(5), weight: 1),
          ], [
            phase(50, [windUp, blow]),
          ]),
        ),
      ]) {
        expect(() => EnemyData.fromJson(json), returnsNormally, reason: label);
      }

      const last = 'un élan (`wind_up`) ne ferme pas sa liste : le coup '
          "qu'il montre le suit";
      const notCycle = 'un élan (`wind_up`) ne va que dans un cycle, sans '
          '`weight` ni `when`';
      const opening = "`orc`, `phases[1]` : après l'élan (`wind_up`) d'une "
          'liste précédente, un cycle qui ouvre par un `damage` → `hero` est '
          'exigé';
      // (cas, ennemi, ce que le message dit).
      final cases = <(String, Map<String, dynamic>, String)>[
        ('en fin de liste', enemy([blow, windUp]), '`orc`, intention 1 : $last'),
        (
          'en fin de la liste d une phase',
          phased([blow], [
            phase(50, [blow, windUp]),
          ]),
          '`orc`, `phases[0]` : intention 1 : $last',
        ),
        (
          'sous weight',
          enemy([
            intent({'type': 'wind_up', 'target': 'self'}, weight: 1),
            intent(damage(19), weight: 1),
          ]),
          '`orc`, intention 0 : $notCycle',
        ),
        (
          'sous when, en repli',
          enemy([intent(summon, when: 'can_summon'), windUp]),
          '`orc`, intention 1 : $notCycle',
        ),
        for (final (label, next) in [
          ('une Armure', guard),
          ('un autre elan', windUp),
        ])
          (
            'devant $label',
            enemy([windUp, next, blow]),
            '`orc`, intention 0 : un élan (`wind_up`) montre le coup qui le '
                "suit — l'intention 1 n'ouvre pas par un `damage` → `hero`",
          ),
        for (final (label, intents) in [
          ('n ouvre pas par un coup', [guard, blow]),
          // Son premier effet est un coup, mais le dé choisit l'annonce.
          ('ponderee, un coup en tete', [intent(damage(19), weight: 1)]),
          ('sous condition', [intent(summon, when: 'can_summon'), blow]),
        ])
          (
            'une phase ulterieure $label',
            phased([windUp, blow], [
              phase(60, [blow]),
              phase(30, intents),
            ]),
            opening,
          ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyData.fromJson(json), refusal(message), reason: label);
      }
    });

    test('un soutien se lit et s ecrit : aller-retour toJson', () {
      final intents = [
        {
          'effects': [
            {
              'type': 'heal',
              'value': 12,
              'target': 'ally',
              'select': {'rule': 'most_wounded', 'minLost': 25},
            },
          ],
        },
        {
          'effects': [
            {
              'type': 'apply_status',
              'statusId': 'might',
              'value': 2,
              'duration': 99,
              'target': 'ally',
              'select': {'rule': 'strongest'},
            },
          ],
        },
        {
          'effects': [damage(8)],
        },
      ];
      final shaman = EnemyData.fromJson(enemy(intents));
      expect(shaman.isSupport, isTrue);
      for (var i = 0; i < intents.length; i++) {
        expect(shaman.intents[i].toJson(), intents[i], reason: 'intention $i');
      }

      // Un ennemi sans effet `ally` n'est pas un soutien ; un effet `ally`
      // dans la liste d'une phase seule suffit.
      final orc = EnemyData.fromJson(enemy([
        {
          'effects': [damage(8)],
        },
      ]));
      expect(orc.isSupport, isFalse);
      final phased = EnemyData(
        id: 'tardif',
        maxHp: 10,
        baseDamage: 1,
        spritePath: '',
        intents: orc.intents,
        phases: [phaseTest(below: 50, intents: [shaman.intents.first])],
      );
      expect(phased.isSupport, isTrue);
    });

    test('un ennemi sans intention ou sans shadowPath est refuse, nomme', () {
      // (cas, ennemi, ce que le message porte).
      final cases = <(String, Map<String, dynamic>, Matcher)>[
        ('sans intents', enemy(null), contains('`orc`')),
        ('intents vide', enemy([]), contains('`intents` est exigée')),
        (
          'shadowPath absent',
          enemy([
            {
              'effects': [damage(8)],
            },
          ])
            ..remove('shadowPath'),
          allOf(contains('shadowPath'), contains('orc')),
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(
          () => EnemyData.fromJson(json),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', message)),
          reason: label,
        );
      }
    });

    test('place : 1 par defaut, 0.5 admise, toute autre valeur refusee', () {
      final intents = [
        {
          'effects': [damage(8)],
        },
      ];

      // (place ecrite, null : absente ; place lue, null : refusee).
      final cases = <(Object?, double?)>[
        (null, 1.0),
        (0.5, 0.5),
        (1, 1.0),
        (0.25, null),
        (2, null),
        (0, null),
        ('1', null),
      ];
      for (final (written, read) in cases) {
        final json = enemy(intents);
        if (written != null) json['place'] = written;
        if (read != null) {
          expect(EnemyData.fromJson(json).place, read, reason: '$written');
        } else {
          expect(
            () => EnemyData.fromJson(json),
            refusal('`orc` : place `$written` — admises : `1` ou `0.5`'),
            reason: '$written',
          );
        }
      }
    });

    test('le message nomme l ennemi et l intention, et l effet refuse', () {
      // (cas, intentions, ce que le message porte).
      final cases = <(String, List<Object?>, Matcher)>[
        (
          'un effet hors de la table',
          [
            {
              'effects': [damage(8)],
            },
            {
              'effects': [
                {'type': 'draw', 'value': 1, 'target': 'hero'},
              ],
            },
          ],
          contains("`orc`, intention 1 : `draw` vers `hero` n'est pas un effet "
              "d'ennemi — admis : `damage` → `hero`, `armor` → `self`, "
              '`apply_status` (`might`) → `self`, '
              '`apply_status` (`poison`, `weakness`, `vulnerable`) → `hero`, '
              '`apply_status` (`freeze`, `burn`, `shock`) → `hero`, '
              '`lifesteal` → `self`, `steal_gold` → `hero`, `bury` → `hero`, '
              '`break_armor` → `hero`, `summon` → `self`, `heal` → `ally`, '
              '`apply_status` (`might`) → `ally`, `armor` → `allies`, '
              '`apply_status` (`might`) → `allies`, `heal` → `self`, '
              '`wind_up` → `self`'),
        ),
        (
          'un complement en tete',
          [
            {
              'effects': [
                {
                  'type': 'apply_status',
                  'value': 1,
                  'statusId': 'poison',
                  'duration': 3,
                  'target': 'hero',
                },
              ],
            },
          ],
          startsWith('`orc`, intention 0 :'),
        ),
      ];
      for (final (label, intents, message) in cases) {
        expect(
          () => EnemyData.fromJson(enemy(intents)),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', message)),
          reason: label,
        );
      }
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

    test('un coup peut aussi couvrir : l Armure sur soi derriere lui (vague '
        '10, A30), seule ou non', () {
      final json = {
        'effects': [damage(10), follow('armor', 24, target: 'self')],
      };
      final intent = EnemyIntent.fromJson(json);
      expect(IntentFollow.of(intent.effects[1]), IntentFollow.cover);
      expect(intent.toJson(), json);
      expect(
        () => EnemyIntent.fromJson({
          'effects': [
            {...damage(10), 'hits': 2},
            follow('armor', 24, target: 'self'),
          ],
        }),
        refusal('un complément ne suit pas un coup de plusieurs coups'),
      );
      // Seule, elle reste une intention de tete.
      expect(
        EnemyIntent.fromJson({
          'effects': [follow('armor', 24, target: 'self')],
        }).lead.effect.type,
        'armor',
      );
    });

    test('needs : un coup et ses deux textes, ensemble ; aller-retour (vague '
        '10, A28, B315)', () {
      final antlers = {
        'needs': 'armor',
        'broken_fr': "L'écorce cède !",
        'broken_en': 'The bark gives way!',
        'effects': [damage(28)],
      };
      final intent = EnemyIntent.fromJson(antlers);
      expect(intent.needs, IntentNeed.armor);
      expect(intent.brokenOf('fr'), "L'écorce cède !");
      expect(intent.brokenOf('en'), 'The bark gives way!');
      expect(intent.toJson(), antlers);

      // (cas, intention, ce que le message dit).
      const together = '`needs`, `broken_fr` et `broken_en` vont ensemble';
      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'un besoin inconnu',
          {...antlers, 'needs': 'might'},
          'besoin `might` inconnu — admis : `armor`',
        ),
        ('sans texte', {...antlers}..remove('broken_en'), together),
        ('un texte vide', {...antlers, 'broken_fr': ''}, together),
        ('un texte sans besoin', {...antlers}..remove('needs'), together),
        (
          'hors d un coup',
          {
            ...antlers,
            'effects': [follow('armor', 5, target: 'self')],
          },
          '`needs` ne se lit que sur une intention qui ouvre par un `damage` '
              '→ `hero`',
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyIntent.fromJson(json), refusal(message),
            reason: label);
      }
    });

    test('A4 : une composition fautive est refusee, nommee', () {
      // (cas, effets de l intention, ce que le message dit).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        (
          'un complement apres un coup de plusieurs coups',
          [
            {'type': 'damage', 'value': 3, 'hits': 2, 'target': 'hero'},
            status('poison', 1, duration: 2),
          ],
          'un complément ne suit pas un coup de plusieurs coups',
        ),
        (
          'un complement seul',
          [status('poison', 1, duration: 3)],
          '`apply_status` est un complément',
        ),
        (
          'un complement en tete',
          [status('poison', 1, duration: 3), damage(3)],
          '`apply_status` est un complément',
        ),
        (
          'un complement apres autre chose qu un coup',
          [
            {'type': 'armor', 'value': 5, 'target': 'self'},
            follow('steal_gold', 5),
          ],
          'reçu après `armor`',
        ),
        ('deux coups', [damage(3), damage(3)], "`damage` n'en est pas un"),
        (
          'deux effets de tete',
          [
            {
              'type': 'apply_status',
              'statusId': 'might',
              'value': 2,
              'target': 'self',
            },
            {'type': 'armor', 'value': 5, 'target': 'self'},
          ],
          'reçu après `apply_status`',
        ),
        (
          'l Armure entre deux alterations',
          [
            damage(3),
            follow('armor', 5, target: 'self'),
            status('poison', 1, duration: 2),
          ],
          "`armor` n'en est pas une",
        ),
      ];
      for (final (label, effects, message) in cases) {
        expect(() => EnemyIntent.fromJson({'effects': effects}),
            refusal(message),
            reason: label);
      }
    });

    test('un statut vers le heros exige sa duree, une charge la refuse', () {
      // (statut, valeur, duree ecrite quand on l ecrit, duree exigee).
      final cases = <(String, int, int, bool)>[
        ('poison', 1, 3, true),
        ('weakness', 1, 2, true),
        ('vulnerable', 1, 2, true),
        ('freeze', 2, 2, false),
      ];
      for (final (id, value, duration, required) in cases) {
        final withDuration = status(id, value, duration: duration);
        final without = status(id, value);
        if (required) {
          expect(EnemyEffect.fromJson(withDuration).line, isNotNull,
              reason: id);
          expect(() => EnemyEffect.fromJson(without),
              refusal('exige `duration`'),
              reason: id);
        } else {
          expect(() => EnemyEffect.fromJson(withDuration),
              refusal('refuse `duration`'),
              reason: id);
          expect(EnemyEffect.fromJson(without).line, isNotNull, reason: id);
        }
      }
    });

    test('break_armor : admis vers le heros, en tete ; refuse vers soi, et '
        'sous 1', () {
      // (cas, effet, message du refus ; null : admis en tete).
      final cases = <(String, Map<String, dynamic>, String?)>[
        (
          'vers le heros',
          {'type': 'break_armor', 'value': 8, 'target': 'hero'},
          null,
        ),
        (
          'vers soi',
          {'type': 'break_armor', 'value': 8, 'target': 'self'},
          "n'est pas un effet d'ennemi",
        ),
        (
          'sous 1',
          {'type': 'break_armor', 'value': 0, 'target': 'hero'},
          "`break_armor` : `value` est l'Armure retirée, au moins 1 — reçu 0",
        ),
      ];
      for (final (label, json, message) in cases) {
        if (message == null) {
          expect(EnemyEffect.fromJson(json).line!.role, CastableRole.lead,
              reason: label);
        } else {
          expect(() => EnemyEffect.fromJson(json), refusal(message),
              reason: label);
        }
      }
    });

    test('les bornes de valeur des effets : sous 1 sur les champs des familles '
        'PV et douce et sur la duree de la Faiblesse et de la Vulnerabilite, '
        'lifesteal de 1 a 100, steal_gold des 1', () {
      // (cas, effet, message du refus).
      final refused = <(String, Map<String, dynamic>, String)>[
        for (final bad in [0, -3]) ...[
          (
            'damage $bad',
            {'type': 'damage', 'value': bad, 'target': 'hero'},
            '`damage` : `value` est lue par les familles, au moins 1 — '
                'reçu $bad',
          ),
          (
            'armor $bad',
            {'type': 'armor', 'value': bad, 'target': 'self'},
            '`armor` : `value` est lue par les familles, au moins 1 — '
                'reçu $bad',
          ),
          (
            'freeze $bad',
            status('freeze', bad),
            '`apply_status` (`freeze`) : `value` est lue par les '
                'familles, au moins 1 — reçu $bad',
          ),
          (
            'duree de weakness $bad',
            status('weakness', 1, duration: bad),
            '`apply_status` (`weakness`) : `duration` est lue par les '
                'familles, au moins 1 — reçu $bad',
          ),
          (
            'duree de vulnerable $bad',
            status('vulnerable', 1, duration: bad),
            '`apply_status` (`vulnerable`) : `duration` est lue par les '
                'familles, au moins 1 — reçu $bad',
          ),
        ],
        for (final bad in [0, 101])
          (
            'lifesteal $bad',
            follow('lifesteal', bad, target: 'self'),
            '`value` est un pourcentage, de 1 à 100 — reçu $bad',
          ),
        (
          'steal_gold 0',
          follow('steal_gold', 0),
          "`value` est un nombre d'or, au moins 1 — reçu 0",
        ),
      ];
      for (final (label, json, message) in refused) {
        expect(() => EnemyEffect.fromJson(json), refusal(message),
            reason: label);
      }
      // (cas, effet admis a la borne).
      final admitted = <(String, Map<String, dynamic>)>[
        ('freeze 1', status('freeze', 1)),
        ('duree de weakness 1', status('weakness', 1, duration: 1)),
        ('lifesteal 50', follow('lifesteal', 50, target: 'self')),
        ('steal_gold 5', follow('steal_gold', 5)),
      ];
      for (final (label, json) in admitted) {
        expect(EnemyEffect.fromJson(json).line, isNotNull, reason: label);
      }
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

    test('summon : admis vers soi, avec enemyId et max, en tete', () {
      final effect = summonIntent().lead;
      expect(effect.enemyId, 'rat_test');
      expect(effect.max, 2);
      expect(effect.line!.role, CastableRole.lead);
      expect(effect.toJson(), summon());
      expect(effect.withValue(2).enemyId, 'rat_test');
      expect(effect.withValue(2).max, 2);
    });

    test('summon : enemyId et max hors d un summon ou absents, max sous 1, '
        'value sous 1 ou au-dessus de max, vers le heros, refuses', () {
      // (cas, effet, ce que le message dit).
      final cases = <(String, Map<String, dynamic>, String)>[
        (
          'enemyId hors d un summon',
          {'type': 'damage', 'value': 3, 'enemyId': 'rat', 'target': 'hero'},
          '`enemyId` et `max` ne se lisent que sur `summon`',
        ),
        (
          'max hors d un summon',
          {'type': 'armor', 'value': 3, 'max': 2, 'target': 'self'},
          '`enemyId` et `max` ne se lisent que sur `summon`',
        ),
        (
          'max absent',
          summon(max: null),
          '`summon` exige `enemyId` et `max`',
        ),
        (
          'enemyId absent',
          summon(enemyId: null),
          '`summon` exige `enemyId` et `max`',
        ),
        (
          'max sous 1',
          summon(max: 0),
          '`summon` : `max` est le nombre d\'invoqués vivants, au '
              'moins 1 — reçu 0',
        ),
        (
          'value sous 1',
          summon(value: 0),
          '`summon` : `value` invocations par lancer, de 1 à `max` '
              '(2) — reçu 0',
        ),
        (
          'value au-dessus de max',
          summon(value: 3),
          '`summon` : `value` invocations par lancer, de 1 à `max` '
              '(2) — reçu 3',
        ),
        (
          'vers le heros',
          summon(target: 'hero'),
          "`summon` vers `hero` n'est pas un effet d'ennemi",
        ),
      ];
      for (final (label, json, message) in cases) {
        expect(() => EnemyEffect.fromJson(json), refusal(message),
            reason: label);
      }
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

    test('when : une condition connue, jamais sur la derniere, can_summon '
        'seulement avec un summon', () {
      expect(
        () => EnemyIntent.fromJson(intent(summon(), when: 'hp_low')),
        refusal('condition `hp_low` inconnue — admises : `can_summon`, '
            '`has_target`'),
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

    test('skipUnless : can_summon seul, sur une invocation d un cycle ; une '
        'intention sans condition au moins ; gardee par la valeur effective',
        () {
      Map<String, dynamic> skipped([Object? condition = 'can_summon']) =>
          {...intent(summon()), 'skipUnless': condition};
      final read = EnemyIntent.fromJson(skipped());
      expect(read.skipUnless, IntentCondition.canSummon);
      expect(read.when, isNull);
      expect(read.toJson(), skipped());
      final leader = EnemyData.fromJson(enemy([skipped(), intent(damage(6))]));
      expect(leader.intentModeAt(0), IntentMode.cycle);
      expect(
        instance(leader).effectiveIntentOf(leader.intents.first).skipUnless,
        IntentCondition.canSummon,
      );

      for (final condition in ['has_target', 'has_minion', 3]) {
        expect(
          () => EnemyIntent.fromJson(skipped(condition)),
          refusal('`skipUnless` ne lit que `can_summon`'),
          reason: '$condition',
        );
      }
      expect(
        () => EnemyIntent.fromJson(
            {...intent(damage(6)), 'skipUnless': 'can_summon'}),
        refusal('`can_summon` ne se lit que sur une intention qui invoque'),
      );
      expect(
        () => EnemyData.fromJson(enemy([skipped(), skipped()])),
        refusal('une intention sans `skipUnless` au moins'),
      );
      for (final mixed in [
        [
          {...skipped(), 'weight': 1},
          intent(damage(6), weight: 1),
        ],
        [intent(summon(), when: 'can_summon'), {...skipped()}, intent(damage(6))],
      ]) {
        expect(
          () => EnemyData.fromJson(enemy(mixed)),
          refusal('`skipUnless` ne va que dans un cycle'),
        );
      }
    });

    test('has_target : seulement avec un effet ally ; mele a can_summon, '
        'refuse', () {
      final heal = {
        'type': 'heal',
        'value': 12,
        'target': 'ally',
        'select': {'rule': 'most_wounded', 'minLost': 25},
      };
      for (final effect in [damage(6), summon()]) {
        expect(
          () => EnemyIntent.fromJson(intent(effect, when: 'has_target')),
          refusal('`has_target` ne se lit que sur une intention qui vise un '
              'allié'),
          reason: '${effect['type']}',
        );
      }
      final read = EnemyIntent.fromJson(intent(heal, when: 'has_target'));
      expect(read.when, IntentCondition.hasTarget);
      expect(read.toJson(), intent(heal, when: 'has_target'));

      final shaman = EnemyData.fromJson(enemy([
        intent(heal, when: 'has_target'),
        intent(damage(5)),
      ]));
      expect(shaman.intentModeAt(0), IntentMode.conditional);
      expect(shaman.isSupport, isTrue);

      expect(
        () => EnemyData.fromJson(enemy([
          intent(summon(), when: 'can_summon'),
          intent(heal, when: 'has_target'),
          intent(damage(5)),
        ])),
        refusal('`can_summon` et `has_target` ne vont pas dans une même liste '
            "d'intentions"),
      );
      // Sous une phase aussi : chaque liste se lit à part.
      final mixed = phaseTest(below: 50, intents: [
        EnemyIntent.fromJson(intent(heal, when: 'has_target')),
        EnemyIntent.fromJson(intent(summon(), when: 'can_summon')),
        EnemyIntent.fromJson(intent(damage(5))),
      ]);
      expect(
        () => EnemyData.fromJson({
          ...enemy([intent(damage(5))]),
          'phases': [mixed.toJson()],
        }),
        refusal('`loup`, `phases[0]` : `can_summon` et `has_target` ne vont '
            "pas dans une même liste d'intentions"),
      );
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
    /// compte de son invocation et celui qui sortira de son œuf.
    void readEverywhere(
      EnemyIntent intent,
      ChargeCatalog charges, {
      EnemyInstance? caster,
      List<EnemyInstance> board = const [],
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
          hatchling: IntentTexts.hatchlingOf(enemy, l10n.localeName),
          targetName: IntentTexts.targetNameOf(enemy, board, l10n),
          noPreyBlow: IntentTexts.noPreyBlowOf(enemy, l10n),
        );
        EnemySheetView.of(
          enemy,
          board: board,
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
      // Un compte à rebours se lit sur un œuf, dont l'espèce est résolue.
      final egg = instance(oeufTest, id: 'oeuf');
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
            // Un effet vers un allié porte son sélecteur ; sa cible n'est
            // pas posée : les phrases sans cible sont lues.
            select: line.target == EnemyEffectTarget.ally
                ? const TargetSelector(TargetRule.mostWounded, minLost: 25)
                : null,
          );
          expect(line.admits(effect), isTrue, reason: line.label);
          final intent = line.role == CastableRole.follow
              ? EnemyIntent([strike, effect])
              : EnemyIntent([effect]);
          expect(
            () => readEverywhere(
              intent,
              charges,
              caster: switch (line.type) {
                'summon' => summoner,
                'countdown' => egg,
                _ => null,
              },
            ),
            returnsNormally,
            reason: line.label,
          );
          if (line.alsoFollows) {
            expect(
              () => readEverywhere(EnemyIntent([strike, effect]), charges),
              returnsNormally,
              reason: line.label,
            );
          }
          if (line.target == EnemyEffectTarget.ally) {
            // La cible est posée : l'infobulle et la fiche la nomment.
            final ally = EnemyInstance(
              data: data,
              stats: EntityStats(maxPv: 10, currentPv: 4, armure: 0, might: 0),
            ).copyWith(id: 'allie');
            final support = EnemyInstance(
              data: data,
              stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
            ).copyWith(id: 'soutien', intentTargetId: 'allie');
            expect(
              () => readEverywhere(
                intent,
                charges,
                caster: support,
                board: [ally, support],
              ),
              returnsNormally,
              reason: line.label,
            );
          }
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
      // Les trois lignes vers un allié sont parcourues, le Festin compris.
      expect(
        [
          for (final line in EnemyEffect.castable)
            if (line.target == EnemyEffectTarget.ally) line.label,
        ],
        hasLength(3),
      );
      // Un coup et deux altérations à durée (A15) : aucun lecteur ne lève.
      EnemyEffect afflict(String id) => EnemyEffect(
            CardEffect(type: 'apply_status', value: 1, statusId: id, duration: 2),
            EnemyEffectTarget.hero,
          );
      expect(
        () => readEverywhere(
          EnemyIntent([strike, afflict('vulnerable'), afflict('weakness')]),
          charges,
        ),
        returnsNormally,
      );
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
      expect(intents, hasLength(2 + 11));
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
          // Un os n'a pas d'intention (biomes, vague 2, C2), ni un porteur de
          // `parts` (vague 4, F3).
          currentIntent: enemy.intents.firstOrNull,
        );
        // Toutes les listes : la racine, puis celle de chaque phase.
        for (final intent in enemy.allIntents) {
          expect(
            () => readEverywhere(intent, registry.charges, caster: carrier),
            returnsNormally,
            reason: enemy.id,
          );
        }
        // La garde se dit quand elle tient, l'acte du Recommencement à côté de
        // l'intention (vague 6) : ni l'un ni l'autre parmi les traits.
        final said = enemy.traits
            .where((trait) => trait is! GuardedTrait && trait is! RewindTrait)
            .length;
        for (final l10n in locales) {
          expect(
            StatusReadout.ofTraits(
              carrier,
              registry.charges,
              l10n,
              l10n.localeName,
            ),
            hasLength(said),
            reason: enemy.id,
          );
          final sheet = EnemySheetView.of(
            carrier,
            board: const [],
            charges: registry.charges,
            l10n: l10n,
            locale: l10n.localeName,
          );
          // La fiche ajoute la chute de qui tombe en pièces (C43).
          expect(
            sheet.traits,
            hasLength(said + (enemy.collapse == null ? 0 : 1)),
            reason: enemy.id,
          );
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
          'berserker_oublie',
          'cavalier_mort',
          'damne',
          'etoile_tombee',
          'fossoyeur',
          'gardien_gouffre',
          'hobgobelin_pillard',
          'kobold_eclaireur',
          'mage_oubliee',
          'marchand_ames',
          'murene_etoiles',
          'paladin_oublie',
          'passeur',
          'premier_heros',
          'rat_alpha',
          'reflet',
          'ronce',
          'slime_braise',
          'slime_givre',
          'slime_orage',
          'sonneur_glas',
          'tentatrice',
        },
      );
      expect(
        {
          for (final e in registry.enemies)
            if (e.allIntents.any((i) => i.effects.length == 2)) e.id,
        },
        {
          'araignee_venimeuse',
          'chien_enfers',
          'corbeau_charognard',
          'cornu',
          'elementaire_feu',
          'elementaire_foudre',
          'elementaire_givre',
          'fossoyeur',
          'gardien_gouffre',
          'gobelin',
          'golem_moine',
          'harpie',
          'hobgobelin_pillard',
          'main_rampante',
          'mere_araignees',
          'noye',
          'oeil_errant',
          'pleureuse',
          'roi_slimes',
          'roue_yeux',
          'seigneur_cornu',
          'slime_braise',
          'slime_givre',
          'slime_orage',
          'sorciere_marais',
          'squelette',
          'squelette_faucheuse',
          'tentacule',
          'tentatrice',
          'tourmenteur',
          'zombie_enrage',
        },
      );
    });
  });
}
