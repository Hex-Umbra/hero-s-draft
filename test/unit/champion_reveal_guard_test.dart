import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/champion_reveal_guard_controller.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/champion_reveal.dart';
import 'package:roguelike_card_game/game/systems/player_agency.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'boss_fixtures.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// La garde de la selection du champion (spec P-05 vague 7, B2, B15, B171) :
/// le drapeau hors de l'etat du combat, la regle qui l'appelle, et le point
/// unique « le joueur peut agir ».
void main() {
  const goblin = EnemyData(
    id: 'goblin',
    nameEn: 'Goblin',
    nameFr: 'Gobelin',
    maxHp: 20,
    baseDamage: 5,
    spritePath: 'goblin.png',
    tier: 1,
    intents: [],
  );
  final rat = EnemyData(
    id: 'rat',
    nameEn: 'Rat',
    nameFr: 'Rat',
    maxHp: 8,
    baseDamage: 2,
    spritePath: 'rat.png',
    tier: 1,
    intents: [attackIntent(2), guardIntent(3)],
  );

  EnemyInstance enemy(String id, {bool champion = false}) => EnemyInstance(
        id: id,
        data: goblin,
        stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
        isChampion: champion,
      );

  ProviderContainer container() {
    final c = ProviderContainer(overrides: [shippedEncounterRulesOverride()]);
    addTearDown(c.dispose);
    return c;
  }

  group('La regle de l ouverture', () {
    test('la garde se leve a l elite a champion, jamais au combat normal ni '
        'au boss', () {
      final elite = CombatState(
        enemies: [enemy('a'), enemy('b', champion: true), enemy('c')],
        scale: const CombatScale(isElite: true),
      );
      expect(ChampionReveal.applies(elite), isTrue);

      // Une elite sans champion sur le plateau : rien a reveler.
      expect(
        ChampionReveal.applies(CombatState(
          enemies: [enemy('a'), enemy('b')],
          scale: const CombatScale(isElite: true),
        )),
        isFalse,
      );
      expect(
        ChampionReveal.applies(CombatState(
          enemies: [enemy('a', champion: true), enemy('b')],
        )),
        isFalse,
      );
      expect(
        ChampionReveal.applies(CombatState(
          enemies: [enemy('a', champion: true)],
          scale: const CombatScale(isBoss: true),
        )),
        isFalse,
      );
      expect(
        ChampionReveal.applies(CombatState(
          enemies: [enemy('a', champion: true)],
          scale: const CombatScale(isBoss: true, isElite: true),
        )),
        isFalse,
      );
    });

    test('la garde est levee des initializeCombat d une elite a champion',
        () {
      final c = container();
      c.read(combatProvider.notifier)
          .initializeCombat(1, MapNodeType.elite, [rat]);

      // Aucune fenetre : levee au point meme ou l'etat du combat s'ecrit,
      // avant que la sequence ne joue son premier geste.
      expect(ChampionReveal.applies(c.read(combatProvider)), isTrue);
      expect(c.read(championRevealGuardProvider), isTrue);
      expect(canPlayerAct(
        turnPhase: c.read(combatProvider).turnPhase,
        combatEnded: c.read(combatProvider).isCombatEnded,
        revealGuarded: c.read(championRevealGuardProvider),
        heroDead: false,
      ), isFalse);
    });

    test('elle n est jamais levee au combat normal ni au boss', () {
      final c = container();
      final combat = c.read(combatProvider.notifier);

      for (final act in [1, 6]) {
        for (final node in [MapNodeType.combat, MapNodeType.boss]) {
          combat.initializeCombat(1, node, [rat, bossTest], act: act);
          expect(c.read(championRevealGuardProvider), isFalse,
              reason: '$node a l acte $act');
          // Meme apres une elite, dont la garde etait levee.
          combat.initializeCombat(1, MapNodeType.elite, [rat], act: act);
          expect(c.read(championRevealGuardProvider), isTrue);
          combat.initializeCombat(1, node, [rat, bossTest], act: act);
          expect(c.read(championRevealGuardProvider), isFalse,
              reason: '$node apres une elite, a l acte $act');
        }
      }
    });
  });

  group('La garde (B2)', () {
    test('elle tombe une fois, a la fin du deroule', () {
      final c = container();
      c.read(combatProvider.notifier)
          .initializeCombat(1, MapNodeType.elite, [rat]);
      final guard = c.read(championRevealGuardProvider.notifier);
      final seen = <bool>[];
      c.listen<bool>(championRevealGuardProvider, (_, next) => seen.add(next));

      // Deja levee par l'ouverture : une levee de plus ne change rien.
      expect(guard.raise(), isTrue);
      guard.lower();
      // Une seconde baisse non plus.
      guard.lower();

      expect(seen, [false]);
      expect(c.read(championRevealGuardProvider), isFalse);
    });

    test('une baisse sans levee ne change rien', () {
      final c = container();
      final seen = <bool>[];
      c.listen<bool>(championRevealGuardProvider, (_, next) => seen.add(next));

      expect(c.read(championRevealGuardProvider), isFalse);
      c.read(championRevealGuardProvider.notifier).lower();

      expect(seen, isEmpty);
      expect(c.read(championRevealGuardProvider), isFalse);
    });

    test('un nouveau combat la baisse : une garde restee levee ne bloque pas '
        'le combat suivant', () {
      final c = container();
      final combat = c.read(combatProvider.notifier);

      combat.initializeCombat(1, MapNodeType.elite, [rat]);
      expect(c.read(championRevealGuardProvider), isTrue);

      // Le joueur quitte l'elite en pleine selection ; le combat suivant
      // s'ouvre.
      combat.initializeCombat(1, MapNodeType.combat, [rat]);
      expect(c.read(championRevealGuardProvider), isFalse);

      // Une elite suivie d'une elite : la seconde la baisse, puis sa propre
      // ouverture la releve.
      combat.initializeCombat(1, MapNodeType.elite, [rat]);
      final seen = <bool>[];
      c.listen<bool>(championRevealGuardProvider, (_, next) => seen.add(next));
      combat.initializeCombat(1, MapNodeType.elite, [rat]);
      expect(seen, [false, true]);
    });

    test('lever puis baisser la garde ne tire ni ne change aucune intention, '
        'l annoncee reste (B171)', () {
      final c = container();
      c.read(combatProvider.notifier)
          .initializeCombat(1, MapNodeType.elite, [rat], act: 6);
      final before = c.read(combatProvider);
      expect(before.enemies.where((e) => e.isChampion), hasLength(1));
      final announced = [
        for (final e in before.enemies) (e.id, e.currentIntent, e.intentStep),
      ];
      var combatWrites = 0;
      c.listen<CombatState>(combatProvider, (_, _) => combatWrites++);

      final guard = c.read(championRevealGuardProvider.notifier);
      expect(guard.raise(), isTrue);
      guard.lower();

      final after = c.read(combatProvider);
      expect(combatWrites, 0);
      expect(identical(after, before), isTrue);
      expect([
        for (final e in after.enemies) (e.id, e.currentIntent, e.intentStep),
      ], announced);
    });
  });

  group('Le joueur peut agir (B2, B15)', () {
    test('au tour du joueur, combat en cours, garde baissee, heros vivant, et '
        'seulement alors : un heros mort ne peut pas agir', () {
      for (final phase in TurnPhase.values) {
        for (final ended in [false, true]) {
          for (final guarded in [false, true]) {
            for (final dead in [false, true]) {
              expect(
                canPlayerAct(
                  turnPhase: phase,
                  combatEnded: ended,
                  revealGuarded: guarded,
                  heroDead: dead,
                ),
                phase == TurnPhase.player && !ended && !guarded && !dead,
                reason: '$phase, fini : $ended, garde : $guarded, mort : $dead',
              );
            }
          }
        }
      }
    });
  });
}
