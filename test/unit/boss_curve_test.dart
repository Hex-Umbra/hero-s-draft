import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La courbe d'un boss (bestiaire, vague 10, A6, A7, A10 ; biomes, M29) : sa
/// force est la somme du niveau et de l'acte, sans tier ni multiplicateur de
/// nœud ; PV et Armure à m^e₁, coup à m^e₂, Poison amorti, Gel + k à l'acte
/// même ; ses petits la prennent aussi. Poids, exposants et crans sont posés
/// ici : aucun chiffre livré n'est affirmé.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const hpExponent = 3.0;
  const attackExponent = 0.25;

  /// Les règles livrées : le niveau, la courbe du boss et les crans posés par
  /// le test, et un multiplicateur de nœud, un ratio d'attaque et de PV bonus
  /// qu'un boss ne doit pas prendre.
  EncounterRulesData rulesWith({
    double hp = hpExponent,
    double attack = attackExponent,
  }) {
    final json = jsonDecode(File('assets/data/encounters.json').readAsStringSync())
        as Map<String, dynamic>;
    json['boss'] = {
      'level': 3,
      'act': 0.5,
      'divisor': 4,
      'hpExponent': hp,
      'attackExponent': attack,
    };
    json['levels'] = {
      'places': [1, 2, 2, 3, 5],
      'perLoop': 2,
    };
    json['softSteps'] = {
      'acts': [4, 7],
      'step': 2,
    };
    (json['nodeMultipliers'] as Map<String, dynamic>)['normal'] = 3;
    (json['hpBonus'] as Map<String, dynamic>)['ratio'] = 0.5;
    (json['attackRatios'] as Map<String, dynamic>)['normal'] = 0.5;
    return EncounterRulesData.fromJson(json);
  }

  final rules = rulesWith();

  EnemyData species(String id, {String? boss, int tier = 1}) => EnemyData(
        id: id,
        maxHp: 20,
        baseDamage: 4,
        spritePath: '$id.png',
        tier: boss == null ? tier : 1,
        boss: boss,
        intents: [attackIntent(4)],
      );

  EnemyEffect effect(Map<String, dynamic> json) => EnemyEffect.fromJson(json);

  group('le bloc boss', () {
    test('ses exposants, ses poids et son diviseur se lisent, et se refusent '
        'hors format (B307, M29)', () {
      final json = jsonDecode(File('assets/data/encounters.json').readAsStringSync())
          as Map<String, dynamic>;
      json['boss'] = {
        'level': 2,
        'act': 0.5,
        'divisor': 4,
        'hpExponent': hpExponent,
        'attackExponent': attackExponent,
      };
      final read = EncounterRulesData.fromJson(json).boss;
      expect(read.levelWeight, 2);
      expect(read.actWeight, 0.5);
      expect(read.divisor, 4);
      expect(read.hpExponent, hpExponent);
      expect(read.attackExponent, attackExponent);

      for (final key in [
        'level',
        'act',
        'divisor',
        'hpExponent',
        'attackExponent',
      ]) {
        final broken = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
        (broken['boss'] as Map<String, dynamic>).remove(key);
        expect(
          () => EncounterRulesData.fromJson(broken),
          throwsA(
            isA<FormatException>()
                .having((e) => e.message, 'message', contains('boss.$key')),
          ),
          reason: key,
        );
        final zero = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
        (zero['boss'] as Map<String, dynamic>)[key] = 0;
        expect(
          () => EncounterRulesData.fromJson(zero),
          throwsA(
            isA<FormatException>()
                .having((e) => e.message, 'message', contains('boss.$key')),
          ),
          reason: key,
        );
      }
    });
  });

  group('l instance d un boss', () {
    const m = 1.7;
    const k = 2;

    EnemyInstance boss() => CombatController.scaledEnemy(
          species('boss_test', boss: 'foret'),
          families: rules.families,
          coefficient: m,
          hpBonusRatio: 1,
          hpExponent: hpExponent,
          attackExponent: attackExponent,
          softSteps: k,
        );

    test('PV et Armure suivent m^e1, le coup m^e2', () {
      final enemy = boss();
      expect(enemy.stats.maxPv, (20 * pow(m, hpExponent)).round());
      expect(enemy.stats.might, (4 * pow(m, attackExponent)).round());

      int played(Map<String, dynamic> json) =>
          enemy.effectiveEffect(effect(json)).effect.value;
      expect(
        played({'type': 'armor', 'value': 5, 'target': 'self'}),
        (5 * pow(m, hpExponent)).round(),
      );
      expect(
        played({'type': 'damage', 'value': 4, 'target': 'hero'}),
        (4 * pow(m, attackExponent)).round(),
      );
    });

    test('le Poison est amorti, le Gel et la Faiblesse prennent + k', () {
      final enemy = boss();
      final poison = enemy.effectiveEffect(effect({
        'type': 'apply_status',
        'statusId': 'poison',
        'value': 3,
        'duration': 3,
        'target': 'hero',
      })).effect;
      expect(poison.value, (3 * pow(m, rules.families.dampingExponent)).round());
      expect(poison.duration, 3);

      expect(
        enemy.effectiveEffect(effect({
          'type': 'apply_status',
          'statusId': 'freeze',
          'value': 2,
          'target': 'hero',
        })).effect.value,
        2 + k,
      );
      expect(
        enemy.effectiveEffect(effect({
          'type': 'apply_status',
          'statusId': 'weakness',
          'value': 1,
          'duration': 2,
          'target': 'hero',
        })).effect.duration,
        2 + k,
      );
    });

    test('un ennemi ordinaire garde des exposants de 1, et copyWith les garde',
        () {
      final plain = CombatController.scaledEnemy(
        species('plain'),
        families: rules.families,
        coefficient: m,
      );
      expect(plain.hpExponent, 1);
      expect(plain.attackExponent, 1);
      expect(plain.stats.maxPv, (20 * m).round());
      expect(boss().copyWith(loot: 1).hpExponent, hpExponent);
      expect(boss().copyWith(loot: 1).attackExponent, attackExponent);
    });
  });

  group('la rencontre d un nœud de boss', () {
    EncounterShare shareAt(int act) => EncounterSystem.compose(
          rules: rules,
          pool: [species('mere', boss: 'foret'), species('rat')],
          stage: stageAt(rules, act),
          isBoss: true,
          bossId: 'mere',
          random: Random(3),
        ).enemies.single;

    // 🔒 M29 : la force d'un boss ne lit que le niveau et l'acte.
    test('🔒 le boss nomme a la force du niveau et de l acte, sans tier ni '
        'arrondi, ni multiplicateur, ni ratio, ni promotion (M29)', () {
      // Acte 4, niveau 3 : (9 + 2) / 4. Acte 5, niveau 5 : (15 + 2,5) / 4.
      // Acte 6, en seconde boucle, niveau 3 : (9 + 3) / 4.
      for (final (act, m) in [(4, 2.75), (5, 4.375), (6, 3.0)]) {
        final share = shareAt(act);
        expect(share.coefficient, closeTo(m, 1e-9), reason: 'acte $act');
        expect(share.attackRatio, 1);
        expect(share.hpBonusRatio, 1);
        expect(share.hpExponent, hpExponent);
        expect(share.attackExponent, attackExponent);
        expect(share.promotion.tiers, 0);
        expect(share.hpCoefficient, closeTo(pow(m, hpExponent), 1e-9));
        expect(share.attackCoefficient, closeTo(pow(m, attackExponent), 1e-9));
      }
    });

    test('un boss seul hors d un nœud de boss, celui du debug, garde sa courbe '
        'et aucune promotion, meme sous le plancher de l acte (M29)', () {
      final share = EncounterSystem.alone(
        rules,
        species('mere', boss: 'foret'),
        stage: stageAt(rules, 5),
      );
      expect(TierRules.floorAt(rules, stageAt(rules, 5)), greaterThan(1));
      expect(share.coefficient, closeTo(4.375, 1e-9));
      expect(share.promotion.tiers, 0);
      expect(share.attackRatio, 1);
      expect(share.hpExponent, hpExponent);
    });

    test('k se lit a l acte meme (K2)', () {
      // Les crans aux actes 4 et 7, de 2 chacun.
      for (final (act, k) in [(3, 0), (4, 2), (6, 2), (7, 4)]) {
        expect(shareAt(act).softSteps, k, reason: 'acte $act');
      }
    });
  });

  group('en combat', () {
    late ProviderContainer container;
    late CombatController combat;

    setUp(() {
      container = ProviderContainer(
        overrides: [shippedChargeOverride(), encounterRulesProvider.overrideWithValue(rules)],
      );
      container.read(runProvider.notifier).startNewRun(
            const HeroData(
              id: 'berserker',
              classCard: 'berserker.png',
              maxHp: 80,
              maxMana: 3,
            ),
          );
      combat = container.read(combatProvider.notifier);
    });
    tearDown(() => container.dispose());

    EnemyData summoningBoss() => EnemyData(
          id: 'mere_test',
          maxHp: 30,
          baseDamage: 5,
          spritePath: 'mere_test.png',
          shadowPath: 'mere_test_shadow.png',
          boss: 'foret',
          intents: [summonIntent(), attackIntent(5)],
        ).withSummon(SummonLink(ratTest, 2));

    test('le petit prend m, exposants et k du boss, mais gele au rang ordinaire',
        () {
      combat.initializeCombat(
        1,
        MapNodeType.boss,
        [summoningBoss()],
        act: 5,
        bossId: 'mere_test',
      );
      final boss = combat.currentState.enemies.single;
      expect(boss.isBoss, isTrue);
      expect(boss.coefficient, closeTo(4.375, 1e-9));

      expect(combat.summon(boss.id), isTrue);
      final petit = combat.currentState.enemies
          .singleWhere((e) => e.summonerId == boss.id);

      expect(petit.isBoss, isFalse);
      expect(petit.coefficient, boss.coefficient);
      expect(petit.hpExponent, hpExponent);
      expect(petit.attackExponent, attackExponent);
      expect(petit.softSteps, boss.softSteps);
      expect(petit.stats.maxPv, (8 * pow(boss.coefficient, hpExponent)).round());

      final freeze = shippedChargeCatalog()['freeze']!;
      final bossThreshold =
          ChargeTrack.start(freeze, ChargeRules.bearerOf(boss)).threshold;
      final petitThreshold =
          ChargeTrack.start(freeze, ChargeRules.bearerOf(petit)).threshold;
      expect(bossThreshold, freeze.bossThreshold);
      expect(petitThreshold, freeze.threshold);
      expect(bossThreshold, isNot(petitThreshold));
    });
  });
}
