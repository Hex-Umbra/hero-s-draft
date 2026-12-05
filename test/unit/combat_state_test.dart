import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'summon_fixtures.dart';

/// La table de recharge des signatures (spec P-43 E4, §4.2).
void main() {
  test('la table est vide par defaut, et toute signature est prete', () {
    final state = CombatState();

    expect(state.signaturesReadyOn, isEmpty);
    expect(state.isSignatureReady('smite'), isTrue);
    expect(state.signatureTurnsLeft('smite'), 0);
  });

  test('signatureTurnsLeft se derive du tour courant, jamais negatif', () {
    CombatState at(int turn) =>
        CombatState(turnCount: turn, signaturesReadyOn: const {'smite': 3});

    expect(at(1).signatureTurnsLeft('smite'), 2);
    expect(at(2).signatureTurnsLeft('smite'), 1);
    expect(at(3).signatureTurnsLeft('smite'), 0);
    expect(at(3).isSignatureReady('smite'), isTrue);
    expect(at(5).signatureTurnsLeft('smite'), 0);
  });

  test('copyWith porte la table', () {
    final state = CombatState(signaturesReadyOn: const {'smite': 3});

    expect(state.copyWith(turnCount: 2).signaturesReadyOn, {'smite': 3});
    expect(state.copyWith(signaturesReadyOn: const {}).signaturesReadyOn,
        isEmpty);
  });

  test('l aller-retour d EnemyInstance garde shadowPath', () {
    final instance = EnemyInstance(
      data: EnemyData(
        id: 'orc',
        maxHp: 50,
        baseDamage: 8,
        spritePath: 'assets/data/enemies/orc/sprite.png',
        shadowPath: 'assets/data/enemies/orc/sprite_shadow.png',
        intents: [
          EnemyIntent.fromJson({
            'effects': [
              {'type': 'damage', 'value': 8, 'target': 'hero'},
            ],
          }),
        ],
      ),
      stats: EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0),
    );

    expect(EnemyInstance.fromJson(instance.toJson()).data.shadowPath,
        'assets/data/enemies/orc/sprite_shadow.png');
  });

  test('la place fait l aller-retour', () {
    final instance = EnemyInstance(
      data: EnemyData(
        id: 'rat',
        maxHp: 8,
        baseDamage: 3,
        spritePath: 'assets/data/enemies/rat/sprite.png',
        shadowPath: 'assets/data/enemies/rat/sprite_shadow.png',
        place: 0.5,
        intents: [
          EnemyIntent.fromJson({
            'effects': [
              {'type': 'damage', 'value': 3, 'target': 'hero'},
            ],
          }),
        ],
      ),
      stats: EntityStats(maxPv: 8, currentPv: 8, armure: 0, might: 0),
    );

    expect(EnemyInstance.fromJson(instance.toJson()).data.place, 0.5);
  });

  test('le butin fait l aller-retour, 0 par defaut', () {
    final instance = EnemyInstance(
      data: EnemyData(
        id: 'rat',
        maxHp: 8,
        baseDamage: 3,
        spritePath: 'assets/data/enemies/rat/sprite.png',
        shadowPath: 'assets/data/enemies/rat/sprite_shadow.png',
        intents: [
          EnemyIntent.fromJson({
            'effects': [
              {'type': 'damage', 'value': 3, 'target': 'hero'},
            ],
          }),
        ],
      ),
      stats: EntityStats(maxPv: 8, currentPv: 8, armure: 0, might: 0),
      loot: 7,
    );

    final json = instance.toJson();
    expect(EnemyInstance.fromJson(json).loot, 7);
    expect(EnemyInstance.fromJson(json..remove('loot')).loot, 0);
  });

  test('toJson n ecrit aucune cle de signature', () {
    final json =
        CombatState(signaturesReadyOn: const {'smite': 3}).toJson();

    expect(json.keys.any((k) => k.contains('signature')), isFalse);
    expect(jsonEncode(json).contains('smite'), isFalse);
  });

  test('l aller-retour : summonerId, livingSummons, l invoque resolu, '
      'l echelle, phaseActorIds', () {
    final board = PackRules.refresh([
      instance(alphaTest, id: 'S'),
      instance(ratTest.withTraits([const PackTrait(1)]),
          id: 'r', summonerId: 'S'),
    ]);
    const scale = CombatScale(enemyLevel: 3, act: 6, isElite: true);
    final state = CombatState(
      enemies: board,
      scale: scale,
      phaseActorIds: const ['S'],
    );

    final back = CombatState.fromJson(
      jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
    );

    final summoner = back.enemies.first;
    final rat = back.enemies.last;
    expect(rat.summonerId, 'S');
    expect(summoner.summonerId, isNull);
    expect(summoner.livingSummons, 1);
    expect(summoner.data.summon!.enemy.id, 'rat_test');
    expect(summoner.data.summon!.max, 2);
    expect(rat.data.summon, isNull);
    expect(summoner.auraMight, 1);
    expect(summoner.packRole, PackRole.leader);
    expect(rat.auraMight, 1);
    expect(rat.packRole, PackRole.member);
    expect(back.scale, scale);
    expect(back.phaseActorIds, ['S']);
    expect(CombatState.fromJson(CombatState().toJson()).phaseActorIds, isNull);
  });

  group('l aller-retour du choix d intention (P-05 vague 5)', () {
    /// [data] en instance annonçant son intention [announced], relue après un
    /// passage par JSON : le mode, chaque intention et l'intention annoncée,
    /// `weight` et `when` compris (`EnemyIntent` n'a pas d'`==`).
    void roundTrip(EnemyData data, int announced, IntentMode mode) {
      final sent = instance(data, id: 'E').copyWith(
        currentIntent: data.intents[announced],
      );

      final back = EnemyInstance.fromJson(
        jsonDecode(jsonEncode(sent.toJson())) as Map<String, dynamic>,
      );

      expect(back.data.intentModeAt(0), mode);
      expect(back.data.intentModeAt(0), sent.data.intentModeAt(0));
      expect(
        [for (final intent in back.data.intents) intent.toJson()],
        [for (final intent in sent.data.intents) intent.toJson()],
      );
      expect(back.currentIntent!.toJson(), sent.currentIntent!.toJson());
    }

    test('l aller-retour d une instance en cycle', () {
      roundTrip(ratTest, 1, IntentMode.cycle);
    });

    test('l aller-retour d une instance ponderee', () {
      roundTrip(wolfTest, 1, IntentMode.weighted);
      expect(wolfTest.intents.first.toJson()['weight'], 2);
      expect(
        instance(wolfTest)
            .copyWith(currentIntent: wolfTest.intents[0])
            .effectiveIntent!
            .weight,
        2,
      );
    });

    test('l aller-retour d une instance conditionnelle', () {
      roundTrip(alphaTest, 0, IntentMode.conditional);
      expect(alphaTest.intents.first.toJson()['when'], 'can_summon');
      expect(
        instance(alphaTest)
            .copyWith(currentIntent: alphaTest.intents.first)
            .effectiveIntent!
            .when,
        IntentCondition.canSummon,
      );
    });
  });

  test('l aller-retour garde les noms et les pluriels', () {
    final sent = instance(alphaTest, id: 'S')
        .copyWith(currentIntent: alphaTest.intents.last);

    final back = EnemyInstance.fromJson(
      jsonDecode(jsonEncode(sent.toJson())) as Map<String, dynamic>,
    );

    expect(back.data.intents.last.nameFr, 'Morsure');
    expect(back.data.intents.last.nameEn, 'Bite');
    expect(back.data.intents.first.nameOf('fr'), isNull);
    expect(back.currentIntent!.nameOf('en'), 'Bite');
    expect(back.data.summon!.enemy.namePluralFr, 'rats');
    expect(back.data.summon!.enemy.pluralName('en'), 'rats');
    final wolf = EnemyInstance.fromJson(
      jsonDecode(jsonEncode(instance(wolfTest).toJson()))
          as Map<String, dynamic>,
    );
    expect(wolf.data.intents.first.nameOf('fr'), 'Morsures');
    expect(wolf.data.intents.last.nameOf('en'), 'Fang');
    expect(wolf.data.pluralName('fr'), isNull);
  });

  group('les cartes jouees ce tour (P-44 lot 1, A12)', () {
    test('cardsPlayedThisTurn vaut 0 sur un etat neuf, et 0 au tour suivant',
        () {
      expect(CombatState().cardsPlayedThisTurn, 0);

      final played = CombatState().recordCardPlayed();
      expect(played.cardsPlayedThisTurn, 1);
      expect(played.copyWith(turnCount: 2).cardsPlayedThisTurn, 0);
    });

    test('recordCardPlayed compte dans le tour courant', () {
      final state = CombatState(turnCount: 3)
          .recordCardPlayed()
          .recordCardPlayed();

      expect(state.cardsPlayedThisTurn, 2);
      final json = state.toJson();
      expect(json.keys.any((k) => k.contains('layed')), isFalse);
    });
  });
}
