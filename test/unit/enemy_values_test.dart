import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_values.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Les valeurs propres d'un ennemi du jeu (bestiaire, vague 10, A8, A9) :
/// `{enemyId, maxHp, attack}`, à l'acte 1, que l'instance porte au lieu de la
/// donnée. La part et le coefficient ne s'arrondissent qu'une fois. Toutes les
/// valeurs sont posées par le test.
void main() {
  final EffectFamilyTable families = shippedEncounterRules().families;

  /// Un ennemi dont chaque coup vaut [hit], PV et frappe du fichier loin de
  /// celles des valeurs propres.
  EnemyData species({int hit = 5, List<EnemyIntent>? intents}) => EnemyData(
        id: 'araignee_test',
        maxHp: 40,
        baseDamage: hit,
        spritePath: 'araignee_test.png',
        intents: intents ?? [attackIntent(hit)],
      );

  EnemyEffect poison(int value) => EnemyEffect.fromJson({
        'type': 'apply_status',
        'statusId': 'poison',
        'value': value,
        'duration': 3,
        'target': 'hero',
      });

  group('le modele', () {
    test('se lit, et refuse tout ce qui n est pas {enemyId, maxHp, attack}', () {
      final values = EnemyValues.fromJson(
        {'enemyId': 'araignee_test', 'maxHp': 12, 'attack': 4},
      );
      expect(values.enemyId, 'araignee_test');
      expect(values.maxHp, 12);
      expect(values.attack, 4);

      void refused(Map<String, dynamic> json, String named) => expect(
            () => EnemyValues.fromJson(json),
            throwsA(
              isA<FormatException>()
                  .having((e) => e.message, 'message', contains(named)),
            ),
            reason: named,
          );
      refused({'maxHp': 12, 'attack': 4}, 'enemyId');
      refused({'enemyId': 'a', 'attack': 4}, 'maxHp');
      refused({'enemyId': 'a', 'maxHp': 12}, 'attack');
      refused({'enemyId': 'a', 'maxHp': 0, 'attack': 4}, 'maxHp');
      refused({'enemyId': 'a', 'maxHp': 12, 'attack': 1.5}, 'attack');
      refused({'enemyId': '', 'maxHp': 12, 'attack': 4}, 'enemyId');
      refused(
        {'enemyId': 'a', 'maxHp': 12, 'attack': 4, 'tier': 2},
        'tier',
      );
    });
  });

  group('l arrondi unique', () {
    // 6 x 0,6 x 1,8 = 6,48 -> 6 ; arrondi au m puis a la part, 11 x 0,6 -> 7.
    const values = EnemyValues(enemyId: 'araignee_test', maxHp: 6, attack: 6);
    const share = 0.6;
    const m = 1.8;

    test('PV et attaque : valeur de l acte 1 x part x coefficient', () {
      expect(values.hpAt(share, m), 6);
      expect(values.attackAt(share, m), 6);
      expect((6 * m).round() * share, closeTo(6.6, 1e-9));
      expect(((6 * m).round() * share).round(), 7);
      expect(((6 * share).round() * m).round(), 7);
    });

    test('au moins 1, et la part de 1 rend l acte 1 puis x coefficient', () {
      expect(values.hpAt(0.01, 1), 1);
      expect(values.attackAt(0.01, 1), 1);
      expect(values.hpAt(1, 2.5), 15);
    });

    test('l instance porte la valeur arrondie une fois, PV et coup', () {
      final enemy = CombatController.scaledValues(
        values,
        species(),
        families: families,
        share: share,
        coefficient: m,
      );
      expect(enemy.stats.maxPv, 6);
      expect(enemy.stats.currentPv, 6);
      expect(enemy.stats.might, 6);
      final hit = enemy.effectiveEffect(
        EnemyEffect.fromJson({'type': 'damage', 'value': 5, 'target': 'hero'}),
      );
      expect(hit.effect.value, 6);
    });
  });

  group('l instance', () {
    const values = EnemyValues(enemyId: 'araignee_test', maxHp: 9, attack: 3);

    test('le coup remplace la valeur du fichier, la donnee n y est pour rien',
        () {
      final enemy = CombatController.scaledValues(
        values,
        species(hit: 20),
        families: families,
        coefficient: 2,
        attackExponent: 0.5,
        hpExponent: 2,
      );
      expect(enemy.stats.maxPv, (9 * pow(2, 2)).round());
      expect(enemy.stats.might, (3 * pow(2, 0.5)).round());
      // Le debug reecrit la donnee : le coup suit l instance.
      final rewritten = enemy.copyWith(data: species(hit: 99));
      expect(
        rewritten
            .effectiveEffect(
              EnemyEffect.fromJson(
                {'type': 'damage', 'value': 99, 'target': 'hero'},
              ),
            )
            .effect
            .value,
        enemy.stats.might,
      );
    });

    test('Poison, Gel et Armure restent ceux de l espece : la part n y touche '
        'pas', () {
      at(double share) => CombatController.scaledValues(
            values,
            species(),
            families: families,
            share: share,
            coefficient: 3,
            openTierSteps: 1,
          );
      final full = at(1);
      final half = at(0.5);
      expect(
        half.effectiveEffect(poison(2)).effect.value,
        full.effectiveEffect(poison(2)).effect.value,
      );
      expect(
        half.effectiveEffect(poison(2)).effect.value,
        (2 * pow(3, families.dampingExponent)).round(),
      );
      final armor = EnemyEffect.fromJson(
        {'type': 'armor', 'value': 4, 'target': 'self'},
      );
      expect(
        half.effectiveEffect(armor).effect.value,
        full.effectiveEffect(armor).effect.value,
      );
      expect(half.stats.maxPv, lessThan(full.stats.maxPv));
    });

    test('la promotion les hausse une fois, au meme arrondi que la part et m',
        () {
      const raised = EnemyValues(enemyId: 'araignee_test', maxHp: 8, attack: 7);
      final enemy = CombatController.scaledValues(
        raised,
        species(),
        families: families,
        share: 0.6,
        coefficient: 1.8,
        promotion: const EnemyPromotion(tiers: 1, hp: 1.3, attack: 1.45),
      );
      // 8 x 0,6 x 1,8 = 8,64 et 7 x 0,6 x 1,8 = 7,56 : arrondis avant la
      // hausse, 9 et 8 donneraient 12 et 12.
      expect(enemy.stats.maxPv, 11);
      expect(enemy.stats.might, 11);
      expect(
        enemy
            .effectiveEffect(
              EnemyEffect.fromJson(
                {'type': 'damage', 'value': 5, 'target': 'hero'},
              ),
            )
            .effect
            .value,
        11,
      );
      expect(enemy.promotion.tiers, 1);
    });

    test('un ennemi sans valeurs propres garde la valeur de son fichier', () {
      final plain = CombatController.scaledEnemy(
        species(),
        families: families,
        coefficient: 2,
      );
      expect(
        plain
            .effectiveEffect(
              EnemyEffect.fromJson(
                {'type': 'damage', 'value': 5, 'target': 'hero'},
              ),
            )
            .effect
            .value,
        10,
      );
    });
  });

  group('un seul coup par espece', () {
    const values = EnemyValues(enemyId: 'araignee_test', maxHp: 9, attack: 3);

    test('deux coups de valeurs differentes sont refuses', () {
      final twoHits = species(intents: [attackIntent(5), attackIntent(7)]);
      expect(
        () => CombatController.scaledValues(
          values,
          twoHits,
          families: families,
        ),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('araignee_test')),
        ),
      );
    });

    test('des coups egaux, multiples compris, passent', () {
      final same = species(
        intents: [attackIntent(5), pierceIntent(5, hits: 3)],
      );
      expect(
        CombatController.scaledValues(values, same, families: families)
            .stats
            .might,
        3,
      );
    });

    test('des valeurs d une autre espece sont refusees', () {
      expect(
        () => CombatController.scaledValues(
          const EnemyValues(enemyId: 'autre', maxHp: 9, attack: 3),
          species(),
          families: families,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('un Rat de test, d un seul coup, passe', () {
      expect(
        CombatController.scaledValues(
          const EnemyValues(enemyId: 'rat_test', maxHp: 4, attack: 2),
          ratTest,
          families: families,
        ).stats.maxPv,
        4,
      );
    });
  });
}
