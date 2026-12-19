import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La meute (spec P-05 vague 5, §5.5) : l'aura de l'alpha et de ses rats, le
/// rôle de chacun, et chaque écrivain de la liste des ennemis qui la relance.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const berserker = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 80,
    maxMana: 3,
  );

  late ProviderContainer container;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    combat = container.read(combatProvider.notifier);
    container.read(runProvider.notifier).startNewRun(berserker);
  });

  tearDown(() => container.dispose());

  /// Le Rat de test tel que l'alpha l'invoque : le `pack` de l'alpha en plus.
  final EnemyData packRat = ratTest.withTraits([const PackTrait(1)]);

  EnemyInstance alpha([String id = 'A']) =>
      combat.rollIntent(instance(alphaTest, id: id));

  EnemyInstance rat(String id, {String? of = 'A'}) =>
      combat.rollIntent(instance(packRat, id: id, summonerId: of));

  void pose(
    List<EnemyInstance> enemies, {
    List<EnemyInstance> pending = const [],
  }) {
    combat.state = CombatState(
      enemies: PackRules.refresh(enemies),
      pendingEnemies: pending,
    );
  }

  List<String> ids() => [for (final e in combat.currentState.enemies) e.id];

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);

  void kill(String id) {
    combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: 0));
    combat.cleanDeadEnemies();
  }

  int attack(EnemyInstance enemy, int value) =>
      enemy.effectiveEffect(attackIntent(value).lead).effect.value;

  EnemyInstance on(List<EnemyInstance> board, String id) =>
      board.singleWhere((e) => e.id == id);

  group('L aura (spec 5.5)', () {
    test('auraOf : l invocateur au trait, value x invoques vivants', () {
      final a = instance(alphaTest, id: 'A');
      final r1 = instance(packRat, id: 'r1', summonerId: 'A');
      final r2 = instance(packRat, id: 'r2', summonerId: 'A');

      expect(PackRules.auraOf(a, [a]), 0);
      expect(PackRules.auraOf(a, [a, r1]), 1);
      expect(PackRules.auraOf(a, [a, r1, r2]), 2);
    });

    test('auraOf : l invoque au trait, value tant que l invocateur vit, 0 '
        'orphelin', () {
      final a = instance(alphaTest, id: 'A');
      final r = instance(packRat, id: 'r', summonerId: 'A');

      expect(PackRules.auraOf(r, [a, r]), 1);
      expect(PackRules.auraOf(r, [r]), 0);
    });

    test('auraOf : sans trait, 0 ; un ennemi libre n a pas de role', () {
      final free = instance(ratTest, id: 'f');
      final board = PackRules.refresh([instance(alphaTest, id: 'A'), free]);

      expect(PackRules.auraOf(free, board), 0);
      expect(on(board, 'f').auraMight, 0);
      expect(on(board, 'f').packRole, isNull);
      expect(PackRules.roleOf(on(board, 'f')), isNull);
    });

    test('effectiveEffect a l acte 1 : orphelin 3, alpha seul 6, membre 4, '
        'alpha et deux rats 8', () {
      final a = instance(alphaTest, id: 'A');
      final r1 = instance(packRat, id: 'r1', summonerId: 'A');
      final r2 = instance(packRat, id: 'r2', summonerId: 'A');

      expect(attack(on(PackRules.refresh([r1]), 'r1'), 3), 3);
      expect(attack(on(PackRules.refresh([a]), 'A'), 6), 6);
      final pair = PackRules.refresh([a, r1]);
      expect(attack(on(pair, 'r1'), 3), 4);
      expect(attack(on(PackRules.refresh([a, r1, r2]), 'A'), 6), 8);

      // Un membre, base 3 et aura 1 : l'aura tient dans le bonus et dans le
      // plancher.
      final member = on(pair, 'r1');
      expect(member.stats.might, 3);
      expect(member.auraMight, 1);
      expect(member.effectiveMight, 4);
      expect(attack(member, 6), 7);
      expect(attack(member, 1), 4);
    });
  });

  group('Le role (D12)', () {
    test('roleOf par defaut, sans refresh : chef si data.summon, sinon '
        'orphelin', () {
      final a = instance(alphaTest, id: 'A');
      final r = instance(packRat, id: 'r', summonerId: 'A');

      expect(a.packRole, isNull);
      expect(PackRules.roleOf(a), PackRole.leader);
      expect(r.packRole, isNull);
      expect(PackRules.roleOf(r), PackRole.orphan);
    });

    test('l invoque recoit pack en plus de ses traits', () {
      final dodgingRat = ratTest.withTraits([const DodgeTrait(20)]);
      final a = combat.rollIntent(instance(
        alphaTest.withSummon(SummonLink(dodgingRat, 2)),
        id: 'A',
      ));
      pose([a]);

      expect(combat.summon('A'), isTrue);

      final summoned = combat.currentState.enemies
          .singleWhere((e) => e.summonerId == 'A');
      expect(summoned.data.traits, hasLength(2));
      expect(summoned.data.traits.first, isA<DodgeTrait>());
      expect((summoned.data.traits.first as DodgeTrait).chances,
          const TraitChance.flat(20));
      expect(summoned.data.traits.last, isA<PackTrait>());
      expect((summoned.data.traits.last as PackTrait).value, 1);
    });

    test('l invoque d un champion prend son rang d elite, jamais celui de '
        'champion', () {
      final a = combat.rollIntent(instance(
        alphaTest.withSummon(SummonLink(ratTest, 2)),
        id: 'A',
      ).copyWith(isElite: true, isChampion: true));
      pose([a]);

      expect(combat.summon('A'), isTrue);

      final summoned = combat.currentState.enemies
          .singleWhere((e) => e.summonerId == 'A');
      expect(summoned.isChampion, isFalse);
      expect(summoned.rank, EnemyRank.elite);
    });
  });

  group('Chaque ecrivain relance la meute (A23)', () {
    test('refresh a l ouverture', () {
      // L alpha de test est du tier 2 et prend deux places, ses Rats compris :
      // l acte 6 veut ce tier, et tire deux places au moins.
      combat.initializeCombat(1, MapNodeType.combat, [alphaTest], act: 6);

      final opened = combat.currentState.enemies.first;
      expect(opened.data.id, alphaTest.id);
      expect(opened.packRole, PackRole.leader);
      expect(opened.auraMight, 0);
    });

    test('refresh a la mort : l alpha tombe, ses rats a +0 et 3', () {
      pose([alpha(), rat('r1'), rat('r2')]);
      expect(byId('r1').packRole, PackRole.member);
      expect(byId('A').auraMight, 2);

      kill('A');

      expect(ids(), ['r1', 'r2']);
      for (final id in ['r1', 'r2']) {
        expect(byId(id).packRole, PackRole.orphan);
        expect(byId(id).auraMight, 0);
        expect(byId(id).effectiveIntent!.lead.effect.value, 3);
      }
    });

    test('refresh a l invocation', () {
      pose([alpha()]);

      expect(combat.summon('A'), isTrue);

      final summoned = combat.currentState.enemies
          .singleWhere((e) => e.summonerId == 'A');
      expect(byId('A').auraMight, 1);
      expect(byId('A').packRole, PackRole.leader);
      expect(summoned.packRole, PackRole.member);
      expect(summoned.auraMight, 1);
    });

    test('refresh par spawnEnemy', () {
      container.read(debugRunProvider.notifier).requestDebugRun();
      container.read(runProvider.notifier).startNewRun(berserker);
      pose(const []);

      DebugActions.spawnEnemy(container.read, alphaTest);

      final spawned = combat.currentState.enemies.single;
      expect(spawned.packRole, PackRole.leader);
      expect(spawned.auraMight, 0);
    });
  });

  group('Le second chef de meute (spec 5.4, tient)', () {
    test('un second chef de meute n entre pas tant que le premier vit, entre '
        'apres', () {
      final a2 = instance(alphaTest, id: 'A2');
      expect(PackRules.isPackLeader(alphaTest), isTrue);
      expect(PackRules.isPackLeader(summonerTest), isFalse);
      expect(PackRules.isPackLeader(packRat), isFalse);
      expect(
        EncounterSystem.fitsOnBoard([instance(alphaTest, id: 'A')], a2),
        isFalse,
      );
      expect(
        EncounterSystem.fitsOnBoard(
          [instance(alphaTest, id: 'A')],
          instance(summonerTest, id: 'S'),
        ),
        isTrue,
      );

      pose([alpha(), rat('r1')], pending: [a2]);
      expect(
        EncounterSystem.boardEntrants(combat.currentState.enemies, [a2]),
        0,
      );

      kill('r1');
      expect(combat.currentState.pendingEnemies, hasLength(1));

      kill('A');
      expect(combat.currentState.pendingEnemies, isEmpty);
      expect(ids(), ['A2']);
      expect(byId('A2').packRole, PackRole.leader);
    });
  });
}
