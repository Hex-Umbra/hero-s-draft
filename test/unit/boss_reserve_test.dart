import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// La reserve des boss et le tirage du combat : un boss et un invoque
/// seulement ne se tirent jamais au hasard, et le boss du noeud ouvre seul le
/// combat. Tout sur des fixtures : la reserve livree reste vide.
void main() {
  final rules = shippedEncounterRules();

  EnemyData enemy(
    String id, {
    int tier = 1,
    double place = 1.0,
    String? boss,
    bool summonedOnly = false,
  }) =>
      EnemyData(
        id: id,
        maxHp: 20,
        baseDamage: 4,
        spritePath: '$id.png',
        tier: tier,
        place: place,
        boss: boss,
        summonedOnly: summonedOnly,
        intents: [attackIntent(4)],
      );

  final rat = enemy('rat');
  final slime = enemy('slime');
  final mere = enemy('mere_araignee', boss: 'foret');
  final roi = enemy('roi_slime', boss: 'foret');
  final couvee = enemy('couvee', summonedOnly: true);
  final pool = [rat, slime, mere, roi, couvee];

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
        random: random ?? Random(7),
      );

  test('le predicat tirable : ni un boss ni un invoque seulement', () {
    expect(EncounterSystem.isDrawable(rat), isTrue);
    expect(EncounterSystem.isDrawable(mere), isFalse);
    expect(EncounterSystem.isDrawable(couvee), isFalse);
  });

  group('ni boss ni invoque seulement au tirage', () {
    for (final (label, isBoss, isElite) in [
      ('au combat', false, false),
      ('a l elite', false, true),
      ('au repli du noeud de boss', true, false),
    ]) {
      test(label, () {
        final random = Random(11);
        final seen = <String>{};
        for (var act = 1; act <= 12; act++) {
          for (var i = 0; i < 40; i++) {
            final encounter = compose(
              pool,
              isBoss: isBoss,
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
      expect(compose([mere, couvee], isBoss: true).enemies, isEmpty);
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

    test('prend le m du noeud tel qu il est, comme tout ennemi', () {
      final share = compose(pool, isBoss: true, bossId: 'mere_araignee', act: 4)
          .enemies
          .single;

      expect(
        share.coefficient,
        closeTo(EncounterSystem.nodeCoefficient(rules, 4, isBoss: true), 1e-9),
      );
    });

    test('un boss d une demie place ouvre quand meme le combat', () {
      final half = enemy('petit_boss', boss: 'foret', place: 0.5);
      final share = compose([rat, half], isBoss: true, bossId: 'petit_boss')
          .enemies
          .single;

      expect(share.data.id, 'petit_boss');
    });

    test('un bossId nul, inconnu ou qui n est pas un boss joue le repli', () {
      for (final bossId in [null, 'inconnu', 'rat', 'couvee']) {
        final random = Random(5);
        for (var i = 0; i < 30; i++) {
          final share =
              compose(pool, isBoss: true, bossId: bossId, random: random)
                  .enemies
                  .single;
          expect(share.data.id, isIn(['rat', 'slime']), reason: '$bossId');
        }
      }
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
