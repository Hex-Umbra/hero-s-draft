import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/enemy_values.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// La part d'un palier (biomes, vague 5, V3, V4) : un porteur de test de 48 PV,
/// à 75 % de ses valeurs, 100 % sous 67 % de ses PV, 125 % sous 34 %, à
/// l'échelle d'un boss de l'acte 5, m = 4 : ses coups × 2, son Armure × 8.
void main() {
  Map<String, dynamic> blow(int value, [Map<String, dynamic> more = const {}]) =>
      {'type': 'damage', 'value': value, 'target': 'hero', ...more};
  Map<String, dynamic> intent(List<Map<String, dynamic>> effects) =>
      {'effects': effects};
  Map<String, dynamic> bearer({
    int baseDamage = 3,
    List<Map<String, dynamic>>? intents,
    Map<String, dynamic> firstPhase = const {},
    Map<String, dynamic> lastPhase = const {},
    List<Object?> shares = const [75, 100, 125],
  }) {
    final list = intents ??
        [
          intent([blow(3)]),
        ];
    return {
      'id': 'porteur_test',
      'maxHp': 48,
      'baseDamage': baseDamage,
      'spritePath': 'porteur_test.png',
      'shadowPath': 'porteur_test_shadow.png',
      'share': ?shares[0],
      'intents': list,
      'phases': [
        {
          'below': 67,
          'share': ?shares[1],
          'intents': list,
          ...firstPhase,
        },
        {
          'below': 34,
          'share': ?shares[2],
          'intents': list,
          ...lastPhase,
        },
      ],
    };
  }

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 500, maxMana: 3),
    );
  });
  tearDown(() => container.dispose());

  EnemyInstance scaled(Map<String, dynamic> json, {double m = 4}) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: shippedEncounterRules().families,
        coefficient: m,
        hpExponent: 1.5,
        attackExponent: 0.5,
        softSteps: 1,
      ).copyWith(id: 'A');

  void fight(Map<String, dynamic> json) => combat.state =
      CombatState(enemies: [combat.rollIntent(scaled(json))]);
  EnemyInstance foe() => combat.currentState.enemies.single;
  int announced() => foe().effectiveIntent!.lead.effect.value;
  void fallTo(int percent) => combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: foe().stats.maxPv * percent ~/ 100),
      );
  void enemyTurn() {
    runEnemyPhase(combat);
    combat.endEnemyTurn();
  }

  /// [effect] à chacun des trois paliers.
  List<EnemyEffect> atEach(EnemyInstance enemy, Map<String, dynamic> effect) => [
        for (var phase = 0; phase < 3; phase++)
          enemy
              .copyWith(phaseIndex: phase)
              .effectiveEffect(EnemyEffect.fromJson(effect)),
      ];
  List<int> values(EnemyInstance enemy, Map<String, dynamic> effect) =>
      [for (final scaled in atEach(enemy, effect)) scaled.effect.value];

  group('🔒 V3 : la part multiplie avant le seul arrondi', () {
    test('un coup, une Armure, une Puissance donnee', () {
      final enemy = scaled(bearer(baseDamage: 1));
      expect(values(enemy, blow(3)), [5, 6, 8]);
      expect(values(enemy, blow(4)), [6, 8, 10]);
      expect(
        values(enemy, {'type': 'armor', 'value': 2, 'target': 'self'}),
        [12, 16, 20],
      );
      expect(
        values(enemy, {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 1,
          'target': 'allies',
        }),
        [2, 2, 3],
      );
    });

    test('ni une duree, ni une valeur amortie, douce ou telle qu ecrite', () {
      final enemy = scaled(bearer());
      for (final effect in [
        {
          'type': 'apply_status',
          'statusId': 'vulnerable',
          'value': 2,
          'duration': 2,
          'target': 'hero',
        },
        {
          'type': 'apply_status',
          'statusId': 'poison',
          'value': 3,
          'duration': 4,
          'target': 'hero',
        },
        {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 2,
          'target': 'self',
        },
      ]) {
        final [first, ...others] = atEach(enemy, effect);
        for (final other in others) {
          expect(other.toJson(), first.toJson());
        }
      }
      final hits = atEach(enemy, blow(3, {'hits': 2}));
      expect([for (final effect in hits) effect.effect.hits], [2, 2, 2]);
    });

    test('un effet `fixed` et les PV max n en suivent rien', () {
      final enemy = scaled(bearer());
      expect(
        values(enemy, {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 3,
          'fixed': true,
          'target': 'allies',
        }),
        [3, 3, 3],
      );
      expect(enemy.stats.maxPv, 48 * 8);
    });

    test('le plancher d un coup la prend, d un seul arrondi', () {
      // 4 x 4,4 = 17,6 : arrondi puis reduit, il vaudrait 14.
      final enemy = scaled(bearer(baseDamage: 4), m: 19.36);
      expect(values(enemy, blow(4)), [13, 18, 22]);
      expect(values(enemy, blow(1)), [13, 18, 22]);
      expect(
        [
          for (var phase = 0; phase < 3; phase++)
            enemy.copyWith(phaseIndex: phase).effectiveMight,
        ],
        [13, 18, 22],
      );
    });

    test('sans la cle, rien ne change', () {
      final enemy = scaled(bearer(shares: const [null, null, null]));
      expect(values(enemy, blow(3)), [6, 6, 6]);
      expect(enemy.effectiveMight, enemy.stats.might);
    });
  });

  group("🔒 V4 : l'annonce garde la part de son tirage", () {
    test('un palier franchi pendant le tour ne vaut qu au tirage suivant', () {
      fight(bearer());
      expect(announced(), 5);
      fallTo(60);
      expect(foe().phaseIndex, 1);
      expect(announced(), 5);
      // Hors de l'annonce, la part est celle du palier.
      expect(foe().effectiveEffect(foe().currentIntent!.lead).effect.value, 6);

      final before = run.currentState.heroStats.currentPv;
      enemyTurn();
      expect(before - run.currentState.heroStats.currentPv, 5);
      expect(announced(), 6);
    });

    test('deux paliers d un coup', () {
      fight(bearer());
      fallTo(20);
      expect(foe().phaseIndex, 2);
      expect(announced(), 5);
      enemyTurn();
      expect(announced(), 8);
    });

    test('un palier qui coupe annonce a sa propre part', () {
      fight(
        bearer(
          firstPhase: {
            'cutsIntent': true,
            'opening': [
              intent([blow(4)]),
            ],
          },
        ),
      );
      fallTo(60);
      expect(announced(), 8);
    });

    test('un elan montre le coup a la part ou il se tirera', () {
      fight(
        bearer(
          intents: [
            intent([
              {'type': 'wind_up', 'target': 'self'},
            ]),
            intent([blow(4)]),
          ],
          firstPhase: {'keepStep': true},
          lastPhase: {'keepStep': true},
        ),
      );
      expect(announced(), 6);
      fallTo(60);
      expect(announced(), 8);
      enemyTurn();
      expect(announced(), 8);
    });
  });

  group('la cle `share`', () {
    test('se relit, et survit aux copies', () {
      final json = bearer();
      final data = EnemyData.fromJson(json).withTraits(const []);
      expect([for (var i = 0; i < 3; i++) data.shareAt(i)], [75, 100, 125]);
      final phase = (json['phases'] as List).last as Map<String, dynamic>;
      expect(EnemyPhaseData.fromJson(phase).toJson(), phase);
      expect(
        EnemyPhaseData.fromJson({...phase}..remove('share')).toJson(),
        isNot(contains('share')),
      );
    });

    test('chaque refus la nomme', () {
      Matcher refused(String why) => throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('`porteur_test`'), contains('share'), contains(why)),
            ),
          );
      for (final bad in [0, -5, 7.5, '75']) {
        expect(
          () => EnemyData.fromJson(bearer(shares: [bad, 100, 125])),
          refused('au moins 1'),
        );
        expect(
          () => EnemyData.fromJson(bearer(shares: [75, bad, 125])),
          refused('au moins 1'),
        );
      }
      final parted = {
        'id': 'porteur_test',
        'spritePath': 'p.png',
        'shadowPath': 'p_shadow.png',
        'share': 75,
        'parts': <String, dynamic>{},
      };
      expect(() => EnemyData.fromJson(parted), refused('parts'));
    });

    test('des valeurs propres, deja arrondies, ne vont pas avec elle', () {
      const own = EnemyValues(enemyId: 'porteur_test', maxHp: 10, attack: 5);
      expect(
        () => own.checkSpecies(EnemyData.fromJson(bearer())),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('share')),
        ),
      );
      own.checkSpecies(
        EnemyData.fromJson(bearer(shares: const [100, null, null])),
      );
    });
  });
}
