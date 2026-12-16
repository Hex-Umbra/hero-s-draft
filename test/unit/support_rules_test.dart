import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/support_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/target_selector.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'intent_fixtures.dart';
import 'summon_fixtures.dart';
import 'support_fixtures.dart';

void main() {
  const wounded25 = TargetSelector(TargetRule.mostWounded, minLost: 25);
  const strongest = TargetSelector(TargetRule.strongest);

  EnemyInstance shaman([String id = 'S']) => instance(shamanTest, id: id);
  EnemyInstance brute(String id, {int pv = 100}) =>
      wounded(instance(bruteTest, id: id), pv);

  test('le plus blesse en part de PV : a 75 % pile il est soigne, a 76 % non',
      () {
    final s = shaman();

    final atThreshold = [s, brute('a', pv: 75)];
    expect(SupportRules.targetOf(s, shamanHeal, atThreshold), 'a');

    final above = [s, brute('a', pv: 76)];
    expect(SupportRules.targetOf(s, shamanHeal, above), isNull);
    expect(
      SupportRules.targetOf(s, shamanHeal, above, threshold: false),
      'a',
      reason: 'sans seuil, tout allie vivant compte, a 0 % perdu compris',
    );
    expect(
      SupportRules.pick(
        const TargetSelector(TargetRule.mostWounded),
        [brute('a')],
      )?.id,
      'a',
      reason: 'sans minLost, un allie a PV pleins est un candidat',
    );

    // La part, non les PV : 30 sur 40 perdent 25 %, 70 sur 100 en perdent
    // 30 % ; à part égale, le plus à gauche.
    final rat = wounded(instance(slimeTest, id: 'r'), 9);
    expect(rat.stats.maxPv, 18);
    expect(
      SupportRules.pick(wounded25, [rat, brute('a', pv: 70)])?.id,
      'r',
      reason: '9 sur 18 : 50 % perdus',
    );
    expect(
      SupportRules.pick(wounded25, [brute('a', pv: 50), rat])?.id,
      'a',
      reason: 'a egalite, le plus a gauche',
    );
  });

  test('le plus fort : le plus gros coup effectif (valeur × coups) de sa '
      'liste, Puissance comprise ; a egalite, le plus a gauche', () {
    // Le Loup de test : morsures 3 × 2, croc 9 ; le plus gros coup est 9,
    // non la somme 15 de sa liste.
    final wolf = instance(wolfTest, id: 'w');
    expect(SupportRules.strikeOf(wolf), 9);
    // Deux coups de 5 valent 10 : ils passent le croc.
    final twice = EnemyData(
      id: 'double_test',
      maxHp: 20,
      baseDamage: 1,
      spritePath: 'double_test.png',
      intents: [multiHitIntent(5, 2), guardIntent(3)],
    );
    final twin = instance(twice, id: 'd');
    expect(SupportRules.strikeOf(twin), 10);
    expect(SupportRules.pick(strongest, [wolf, twin])?.id, 'd');

    // La Puissance gagnée en combat s'ajoute à chaque coup : 9 + 2 = 11.
    final mighty = wolf.copyWith(
      stats: wolf.stats.addStatus(const StatusEffect(
        id: 'might',
        name: 'Puissance',
        type: StatusType.buff,
        value: 2,
        duration: 99,
      )),
    );
    expect(SupportRules.strikeOf(mighty), 11);
    expect(SupportRules.pick(strongest, [twin, mighty])?.id, 'w');

    // À égalité, le plus à gauche ; un candidat sans coup compte 0.
    final other = instance(wolfTest, id: 'w2');
    expect(SupportRules.pick(strongest, [other, wolf])?.id, 'w2');
    expect(SupportRules.pick(strongest, [wolf, other])?.id, 'w');
    final idle = EnemyData(
      id: 'garde_test',
      maxHp: 20,
      baseDamage: 1,
      spritePath: 'garde_test.png',
      intents: [guardIntent(3)],
    );
    expect(SupportRules.strikeOf(instance(idle, id: 'g')), 0);
    expect(SupportRules.pick(strongest, [instance(idle, id: 'g')])?.id, 'g');
  });

  test('un soutien ne vise ni lui-meme, ni un soutien, ni la reserve, ni un '
      'ennemi a 0 PV', () {
    final s = shaman();
    final other = wounded(shaman('S2'), 1);
    final dead = brute('mort', pv: 0);
    final board = [wounded(s, 1), other, dead];

    expect(shamanTest.isSupport, isTrue);
    expect(SupportRules.alliesOf(s, board), isEmpty);
    for (final intent in [shamanHeal, shamanBoost]) {
      expect(
        SupportRules.targetOf(s, intent, board, threshold: false),
        isNull,
      );
    }
    expect(SupportRules.alliesOf(s, [...board, brute('b')]).single.id, 'b');

    // La réserve n'est pas le plateau : un allié qui attend n'est pas visé.
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final combat = container.read(combatProvider.notifier);
    combat.state = CombatState(
      enemies: [s],
      pendingEnemies: [brute('attend', pv: 10)],
    );
    final rolled = combat.rollIntent(combat.currentState.enemies.single);
    expect(rolled.currentIntent, same(shamanStrike));
    expect(rolled.intentTargetId, isNull);
  });

  test('un ennemi qui se soigne lui-meme n est pas un soutien : un soutien '
      'peut le viser', () {
    final healer = instance(selfHealerTest, id: 'g');
    expect(selfHealerTest.isSupport, isFalse);

    final s = shaman();
    final hurt = wounded(healer, 10);
    expect(SupportRules.alliesOf(s, [s, hurt]).single.id, 'g');
    expect(SupportRules.targetOf(s, shamanHeal, [s, hurt]), 'g');
    expect(SupportRules.targetOf(s, shamanBoost, [s, hurt]), 'g');

    // Lui-même, il ne cherche aucune cible : son soin n'a pas de sélecteur.
    final selfHeal = hurt.copyWith(currentIntent: selfHealerTest.intents[1]);
    final board = [selfHeal, brute('a', pv: 10)];
    expect(identical(SupportRules.settle(board), board), isTrue);
    expect(SupportRules.targetOf(selfHeal, selfHealerTest.intents[1], board),
        isNull);
  });

  test('settle : une cible vivante reste ; partie ou nulle, la meme regle '
      'sans seuil ; rend la liste meme sans changement', () {
    final s = shaman().copyWith(currentIntent: shamanHeal, intentTargetId: 'a');
    final a = brute('a', pv: 50);
    final b = brute('b', pv: 90);

    final kept = [s, a, b];
    expect(identical(SupportRules.settle(kept), kept), isTrue);

    final changed = SupportRules.settle([s, brute('a', pv: 0), b]);
    expect(changed.first.intentTargetId, 'b', reason: '10 % perdus, sous '
        'le seuil : la redesignation ne le lit pas');
    expect(changed.first.currentIntent, same(shamanHeal));

    final alone = SupportRules.settle([s, brute('a', pv: 0)]);
    expect(alone.first.intentTargetId, isNull);

    final untargeted = s.copyWith(clearIntentTarget: true);
    expect(SupportRules.settle([untargeted, b]).first.intentTargetId, 'b');

    // Une intention sans effet vers un allié ne cherche rien.
    final striking = shaman().copyWith(currentIntent: shamanStrike);
    final board = [striking, b];
    expect(identical(SupportRules.settle(board), board), isTrue);
  });
}
