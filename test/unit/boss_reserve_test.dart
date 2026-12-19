import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// La reserve des boss et le tirage du combat : un boss et un invoque
/// seulement ne se tirent jamais au combat ni a l elite, et le boss du noeud,
/// ou a defaut un boss du lieu, ouvre seul le sien. Tout sur des fixtures.
void main() {
  final rules = shippedEncounterRules();

  EnemyData enemy(
    String id, {
    String? boss,
    bool summonedOnly = false,
  }) =>
      EnemyData(
        id: id,
        maxHp: 20,
        baseDamage: 4,
        spritePath: '$id.png',
        boss: boss,
        summonedOnly: summonedOnly,
        intents: [attackIntent(4)],
      );

  final rat = enemy('rat');
  final slime = enemy('slime');
  final mere = enemy('mere_araignee', boss: 'foret');
  final roi = enemy('roi_slime', boss: 'foret');
  final golem = enemy('golem', boss: 'mine');
  final couvee = enemy('couvee', summonedOnly: true);
  final pool = [rat, slime, golem, mere, roi, couvee];

  Encounter compose(
    List<EnemyData> from, {
    bool isBoss = false,
    bool isElite = false,
    String? bossId,
    int act = 1,
    Random? random,
  }) =>
      EncounterSystem.compose(
        rules: rules,
        pool: from,
        act: act,
        isBoss: isBoss,
        isElite: isElite,
        bossId: bossId,
        location: 'foret',
        random: random ?? Random(7),
      );

  test('le predicat tirable : ni un boss ni un invoque seulement', () {
    expect(EncounterSystem.isDrawable(rat), isTrue);
    expect(EncounterSystem.isDrawable(mere), isFalse);
    expect(EncounterSystem.isDrawable(couvee), isFalse);
  });

  group('ni boss ni invoque seulement au tirage', () {
    for (final (label, isElite) in [
      ('au combat', false),
      ('a l elite', true),
    ]) {
      test(label, () {
        final random = Random(11);
        final seen = <String>{};
        for (var act = 1; act <= 12; act++) {
          for (var i = 0; i < 40; i++) {
            final encounter = compose(
              pool,
              isElite: isElite,
              act: act,
              random: random,
            );
            seen.addAll(encounter.enemies.map((e) => e.data.id));
          }
        }
        expect(seen, isNotEmpty);
        expect(seen, everyElement(isIn(['rat', 'slime'])));
      });
    }

    test('un pool de boss seulement ne tire rien', () {
      expect(compose([mere, couvee]).enemies, isEmpty);
    });
  });

  group('le boss du noeud', () {
    test('ouvre seul le combat, avec toute la recompense du noeud', () {
      for (final act in [1, 4, 9]) {
        final encounter = compose(pool, isBoss: true, bossId: 'roi_slime', act: act);
        final share = encounter.enemies.single;

        expect(share.data.id, 'roi_slime', reason: 'acte $act');
        expect(encounter.places, 1);
        expect(share.xp, (encounter.reward * rules.reward.xpRate).round());
        expect(share.gold, (encounter.reward * rules.reward.goldRate).round());
      }
    });

    test('prend sa propre force, sans le multiplicateur du noeud (A6, M29)', () {
      final share = compose(pool, isBoss: true, bossId: 'mere_araignee', act: 4)
          .enemies
          .single;

      final curve = rules.boss;
      expect(
        share.coefficient,
        closeTo(
          (curve.levelWeight * TierRules.levelAt(rules, 4) +
                  curve.actWeight * 4) /
              curve.divisor,
          1e-9,
        ),
      );
    });

    test('un bossId nul, inconnu, d un autre lieu ou qui n est pas un boss se '
        'tire parmi ceux du lieu', () {
      for (final bossId in [null, 'inconnu', 'golem', 'rat', 'couvee']) {
        final random = Random(5);
        final seen = <String>{
          for (var i = 0; i < 30; i++)
            compose(pool, isBoss: true, bossId: bossId, random: random)
                .enemies
                .single
                .data
                .id,
        };
        expect(seen, {'mere_araignee', 'roi_slime'}, reason: '$bossId');
      }
    });

    /// Les boss ouverts par le controleur, un par graine de sa source de hasard.
    List<String> openedOver20Seeds({String? bossId}) => [
          for (var seed = 0; seed < 20; seed++)
            () {
              final container = ProviderContainer(
                overrides: [
                  shippedEncounterRulesOverride(),
                  intentRandomProvider.overrideWithValue(Random(seed)),
                ],
              );
              addTearDown(container.dispose);
              container.read(combatProvider.notifier).initializeCombat(
                    1,
                    MapNodeType.boss,
                    pool,
                    location: 'foret',
                    bossId: bossId,
                  );
              final boss = container.read(combatProvider).enemies.single;
              expect(boss.isBoss, isTrue);
              return boss.data.id;
            }(),
        ];

    test('a l entree du combat, le boss manquant se tire a la source de hasard '
        'du controleur', () {
      final drawn = openedOver20Seeds();
      expect(drawn.toSet(), {'mere_araignee', 'roi_slime'});
      expect(openedOver20Seeds(), drawn);
    });

    test('a l entree du combat, le boss nomme par le noeud ouvre toujours', () {
      expect(
        openedOver20Seeds(bossId: 'roi_slime'),
        everyElement('roi_slime'),
      );
    });

    test('hors d un noeud de boss, bossId ne change rien', () {
      final random = Random(3);
      for (var i = 0; i < 30; i++) {
        final ids = compose(pool, bossId: 'roi_slime', random: random)
            .enemies
            .map((e) => e.data.id);
        expect(ids, everyElement(isIn(['rat', 'slime'])));
      }
    });
  });
}
