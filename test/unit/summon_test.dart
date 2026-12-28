import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/inventory_state.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// L'invocation (spec P-05 vague 5, §5.4) : la résolution au registre, la
/// place à côté de l'invocateur, et les sept invariants d'ADR-122 sur un
/// invocateur de test — le Meneur et ses Rats.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const berserker = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 80,
    maxMana: 3,
  );

  const frenzy = PassiveData(
    id: 'frenzy',
    trigger: RelicTrigger.onEnemyKilled,
    effectType: 'frenzy',
    value: 2,
    duration: 1,
    draw: 1,
  );

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(berserker);
  });

  tearDown(() => container.dispose());

  /// Le Meneur [id], intention tirée : son premier pas, l'invocation.
  EnemyInstance leader([String id = 'S']) =>
      combat.rollIntent(instance(summonerTest, id: id));

  EnemyInstance rat(String id, {String? of = 'S'}) =>
      combat.rollIntent(instance(ratTest, id: id, summonerId: of));

  EnemyInstance slime(String id) => combat.rollIntent(instance(slimeTest, id: id));

  void pose(
    List<EnemyInstance> enemies, {
    List<EnemyInstance> pending = const [],
    TurnPhase phase = TurnPhase.player,
    CombatScale scale = const CombatScale(),
  }) {
    combat.state = CombatState(
      enemies: PackRules.refresh(enemies),
      pendingEnemies: pending,
      turnPhase: phase,
      scale: scale,
    );
  }

  List<String> ids() => [for (final e in combat.currentState.enemies) e.id];

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);

  void kill(String id) {
    combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: 0));
    combat.cleanDeadEnemies();
  }

  int temporaryMight() {
    var total = 0;
    for (final s in run.currentState.heroStats.statuses) {
      if (s.id == 'might') total += s.value;
    }
    return total;
  }

  group('La resolution au registre (A15)', () {
    test('resolveSummons : l invoque resolu, max garde', () {
      final result = resolveSummons([summonerSansLien, ratTest]);

      expect(result.faults, isEmpty);
      final summoner = result.enemies.first;
      expect(summoner.summon!.enemy.id, 'rat_test');
      expect(summoner.summon!.max, 2);
      expect(result.enemies.last.summon, isNull);
      expect(summonerTest.withTraits(const []).summon, isNotNull);
    });

    test('resolveSummons : un id inconnu et un invoque qui invoque, leves '
        'ensemble', () {
      final perdu = EnemyData(
        id: 'perdu',
        maxHp: 10,
        baseDamage: 2,
        spritePath: 'perdu.png',
        shadowPath: 'perdu_shadow.png',
        intents: [summonIntent(enemyId: 'inconnu')],
      );
      final ratQuiInvoque = EnemyData(
        id: 'rat_test',
        maxHp: 8,
        baseDamage: 3,
        spritePath: 'rat_test.png',
        shadowPath: 'rat_test_shadow.png',
        intents: [summonIntent(enemyId: 'slime_test')],
      );

      final result = resolveSummons(
        [perdu, summonerSansLien, ratQuiInvoque, slimeTest],
      );

      expect(result.faults, hasLength(2));
      expect(result.faults, contains(contains('`inconnu`')));
      expect(
        result.faults,
        contains('`rat_test`, invoqué par `meneur_test`, invoque à son tour'),
      );
    });

    test('resolveSummons : un porteur de pack qui n invoque pas, un invoque '
        'qui en porte un, leves ensemble (S8)', () {
      final result = resolveSummons([
        slimeTest.withTraits(const [PackTrait(1)]),
        summonerSansLien,
        ratTest.withTraits(const [PackTrait(1)]),
      ]);

      expect(result.faults, [
        '`slime_test` porte `pack` sans invoquer',
        '`rat_test`, invoqué par `meneur_test`, porte `pack`',
      ]);
      expect(result.enemies[1].summon, isNull);
    });
  });

  test('l invoque d une intention can_summon sans pluriel : faute du '
      'registre', () {
    final ratSansPluriel = EnemyData(
      id: 'rat_test',
      maxHp: 8,
      baseDamage: 3,
      spritePath: 'rat_test.png',
      shadowPath: 'rat_test_shadow.png',
      intents: ratTest.intents,
    );

    final result = resolveSummons([alphaTest, ratSansPluriel]);

    expect(result.faults, hasLength(1));
    expect(result.faults.single, contains('`rat_test`'));
    expect(result.faults.single, contains('`name_plural_fr`'));
    expect(resolveSummons([alphaTest, ratTest]).faults, isEmpty);
    expect(resolveSummons([summonerSansLien, ratSansPluriel]).faults, isEmpty);

    // Sous `skipUnless` aussi : la règle de la fiche dit le pluriel.
    final skipping = EnemyData(
      id: 'sauteur_test',
      maxHp: 10,
      baseDamage: 1,
      spritePath: '',
      intents: [
        EnemyIntent(
          summonIntent().effects,
          skipUnless: IntentCondition.canSummon,
        ),
        attackIntent(1),
      ],
    );
    expect(
      resolveSummons([skipping, ratSansPluriel]).faults.single,
      contains('`name_plural_fr`'),
    );
    expect(resolveSummons([skipping, ratTest]).faults, isEmpty);
  });

  group('La place a cote de l invocateur (A20)', () {
    test('B182 : premier a droite, second a gauche, puis le cote le moins '
        'garni', () {
      final a = instance(slimeTest, id: 'A');
      final s = instance(summonerTest, id: 'S');
      final b = instance(slimeTest, id: 'B');
      final r1 = instance(ratTest, id: 'r1', summonerId: 'S');
      final r2 = instance(ratTest, id: 'r2', summonerId: 'S');

      expect(CombatController.besideSummoner([a, s, b], 'S'), 2);
      expect(CombatController.besideSummoner([a, s, r1, b], 'S'), 1);
      expect(CombatController.besideSummoner([a, r2, s, r1, b], 'S'), 4);
      expect(CombatController.besideSummoner([a, r2, s, b], 'S'), 3);
    });

    test('la reinvocation revient du cote vide', () {
      pose([leader()]);

      expect(combat.summon('S'), isTrue);
      final right = ids()[1];
      expect(byId('S').livingSummons, 1);
      expect(combat.summon('S'), isTrue);
      expect(ids().indexOf('S'), 1);
      expect(byId('S').livingSummons, 2);

      kill(right);
      expect(byId('S').livingSummons, 1);
      expect(combat.summon('S'), isTrue);
      expect(ids(), hasLength(3));
      expect(ids().indexOf('S'), 1);
      expect(byId(ids()[2]).summonerId, 'S');
      expect(byId('S').livingSummons, 2);
    });
  });

  group('Les invariants (ADR-122, spec 5.4)', () {
    test('invariant 1 : un combat fini n invoque plus', () {
      combat.state = CombatState(
        enemies: [leader()],
        isCombatEnded: true,
        isVictory: true,
      );
      expect(combat.summon('S'), isFalse);
      expect(ids(), ['S']);

      pose([leader()]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 0));
      expect(combat.summon('S'), isFalse);
      expect(ids(), ['S']);
    });

    test('invariant 1 : la phase d un combat gagne ne tire rien et ne fait '
        'rien entrer', () {
      pose([leader(), rat('r')], phase: TurnPhase.enemy);
      combat.updateEnemyStats('S', byId('S').stats.copyWith(currentPv: 0));
      combat.updateEnemyStats('r', byId('r').stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
      expect(combat.currentState.isCombatEnded, isTrue);
      final won = combat.currentState;

      combat.endEnemyTurn();

      expect(combat.currentState, same(won));
      expect(combat.currentState.turnPhase, TurnPhase.enemy);
      expect(combat.enemyActions(), isEmpty);
    });

    test('invariant 2 : la victoire attend le dernier invoque', () {
      pose([leader(), rat('r')]);

      kill('S');
      expect(ids(), ['r']);
      expect(combat.currentState.isCombatEnded, isFalse);

      kill('r');
      expect(combat.currentState.isCombatEnded, isTrue);
      expect(combat.currentState.isVictory, isTrue);
    });

    test('invariant 3 : max invoques vivants, six ennemis, puis rien', () {
      pose([leader(), rat('r1'), rat('r2')]);
      expect(combat.summon('S'), isFalse);
      expect(ids(), hasLength(3));

      container.read(debugRunProvider.notifier).requestDebugRun();
      run.startNewRun(berserker);
      pose([leader()]);
      for (var i = 0; i < 5; i++) {
        DebugActions.spawnEnemy(container.read, slimeTest);
      }
      expect(ids(), hasLength(EncounterSystem.boardEnemies));
      expect(byId('S').livingSummons, 0);
      expect(combat.summon('S'), isFalse);
      expect(ids(), hasLength(EncounterSystem.boardEnemies));
    });

    test('invariant 3 : la place reservee recoit les invoques en jeu normal',
        () {
      expect(
        EncounterSystem.boardEntrants(const [], [
          leader(),
          for (var i = 0; i < 4; i++) slime('m$i'),
        ]),
        4,
      );

      pose([leader(), slime('m0'), slime('m1'), slime('m2')]);
      expect(combat.summon('S'), isTrue);
      expect(combat.summon('S'), isTrue);
      expect(ids(), hasLength(EncounterSystem.boardEnemies));
    });

    test('invariant 4 : l invoque n agit pas dans sa phase et garde son '
        'premier pas', () {
      pose([leader()]);
      final pvBefore = run.currentState.heroStats.currentPv;

      runEnemyPhaseStart(combat);
      final acted = <String>[];
      for (final action in combat.enemyActions()) {
        acted.add(action.enemyId);
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(acted, ['S']);
      expect(ids(), hasLength(2));
      expect(run.currentState.heroStats.currentPv, pvBefore);

      combat.endEnemyTurn();
      final ratId = ids().firstWhere((id) => id != 'S');
      expect(byId(ratId).currentIntent, same(ratTest.intents.first));
      expect(byId(ratId).intentStep, 1);

      for (final id in ['S', ratId]) {
        combat.updateEnemyStats(id, byId(id).stats.copyWith(critChance: 0));
      }
      runEnemyPhase(combat);
      expect(run.currentState.heroStats.currentPv, pvBefore - 6 - 3);
    });

    test('invariant 5 : un invoque ne rapporte rien et ne declenche ni '
        'Frenesie ni Croc vampirique ; un ennemi libre, si', () {
      run.startNewRun(berserker, frenzy);
      container
          .read(inventoryProvider.notifier)
          .hydrate(InventoryState(relics: [shippedRelic('vampiric_fang')]));
      run.updateHeroStats((s) => s.copyWith(currentPv: 50));
      expect(run.currentState.heroStats.maxPv, greaterThan(58));
      pose([leader(), rat('r'), rat('libre', of: null)]);

      kill('r');
      expect(combat.currentState.defeatedEnemies, isEmpty);
      expect(temporaryMight(), 0);
      expect(run.currentState.heroStats.currentPv, 50);

      kill('libre');
      expect(
        [for (final e in combat.currentState.defeatedEnemies) e.id],
        ['libre'],
      );
      expect(temporaryMight(), 2);
      expect(run.currentState.heroStats.currentPv, 58);
    });

    test('invariant 5 : l orphelin non plus', () {
      pose([leader(), rat('r')]);

      kill('S');
      kill('r');

      expect(
        [for (final e in combat.currentState.defeatedEnemies) e.id],
        ['S'],
      );
    });

    test('invariant 7 : la mort de l invocateur fait entrer la tete de la '
        'reserve', () {
      pose(
        [leader(), rat('r1'), rat('r2'), slime('m')],
        pending: [instance(summonerTest, id: 'S2')],
      );
      expect(
        EncounterSystem.fitsOnBoard(
          combat.currentState.enemies,
          instance(summonerTest, id: 'S2'),
        ),
        isFalse,
      );

      kill('S');

      expect(combat.currentState.pendingEnemies, isEmpty);
      expect(ids(), ['r1', 'r2', 'm', 'S2']);
      expect(byId('S2').currentIntent, same(summonerTest.intents.first));
      expect(byId('S2').intentStep, 1);
    });

    test('invariant 7 : la mort d un invoque dont l invocateur vit ne libere '
        'rien', () {
      pose(
        [
          leader(),
          rat('r1'),
          rat('r2'),
          slime('m0'),
          slime('m1'),
          slime('m2'),
        ],
        pending: [instance(slimeTest, id: 'attente')],
      );

      kill('r1');

      expect(
        [for (final e in combat.currentState.pendingEnemies) e.id],
        ['attente'],
      );
    });
  });

  group('L echelle, la strategie et les acteurs de la phase', () {
    test('l invoque prend le m de son invocateur', () {
      // Le Meneur a m = 2,5 et k = 1 : son Rat aussi, et il ne rapporte rien
      // (A16, C13).
      pose([
        leader().copyWith(
          coefficient: 2.5,
          softSteps: 1,
          xpReward: 157,
          goldReward: 41,
        ),
      ]);

      expect(combat.summon('S'), isTrue);

      final summoned = byId(ids()[1]);
      expect(summoned.coefficient, 2.5);
      expect(summoned.softSteps, 1);
      expect(summoned.stats.maxPv, 20); // 8 x 2,5
      expect(summoned.stats.might, 8); // 3 x 2,5, arrondi
      expect(summoned.xpReward, 0);
      expect(summoned.goldReward, 0);
      expect(summoned.isChampion, isFalse);

      // A l ouverture, le Meneur et ses Rats partagent son m.
      combat.initializeCombat(1, MapNodeType.elite, [summonerTest], act: 6);
      final opened = combat.currentState.enemies.first;
      expect(opened.coefficient, isNot(1));
      expect(combat.summon(opened.id), isTrue);
      final rat = combat.currentState.enemies
          .singleWhere((e) => e.summonerId == opened.id);
      expect(rat.coefficient, opened.coefficient);
      expect(rat.hpBonusRatio, opened.hpBonusRatio);
      expect(rat.stats.maxPv, (8 * opened.hpCoefficient).round());
      expect(
        combat.currentState.scale,
        CombatScale(stage: stageAt(shippedEncounterRules(), 6), isElite: true),
      );
    });

    // 🔒 M35 : un invoque a recu la force de son invocateur, et monte d'autant
    // de tiers que lui.
    test('🔒 l invoque recoit la promotion de son invocateur (M35)', () {
      const promotion = EnemyPromotion(tiers: 2, hp: 1.7, attack: 2.1);
      final summoner = CombatController.scaledEnemy(
        summonerTest,
        families: shippedEncounterRules().families,
        coefficient: 2.5,
        promotion: promotion,
      ).copyWith(id: 'S');
      pose([combat.rollIntent(summoner)]);

      expect(combat.summon('S'), isTrue);

      final summoned = byId(ids()[1]);
      expect(summoned.promotion, same(promotion));
      expect(summoned.stats.maxPv, (ratTest.maxHp * 2.5 * 1.7).round());
      expect(summoned.stats.might, (ratTest.baseDamage * 2.5 * 2.1).round());
    });

    test('le drapeau de boss de l invoque suit sa donnee, non le combat (A10)',
        () {
      // Un petit invoque dans un combat de boss a le rang ordinaire : la
      // charge le lit (charge_rules, porteur ennemi).
      pose([leader()], scale: CombatScale(stage: stageAt(shippedEncounterRules(), 10), isBoss: true));
      expect(combat.summon('S'), isTrue);
      expect(byId(ids()[1]).isBoss, isFalse);

      pose([leader()]);
      expect(combat.summon('S'), isTrue);
      expect(byId(ids()[1]).isBoss, isFalse);

      // Une donnee de boss invoquee porte le drapeau.
      final bossRat = EnemyData(
        id: 'rat_boss',
        maxHp: 8,
        baseDamage: 3,
        spritePath: 'rat_boss.png',
        boss: 'foret',
        intents: ratTest.intents,
      );
      pose([
        combat.rollIntent(
          instance(summonerSansLien.withSummon(SummonLink(bossRat, 2)), id: 'S'),
        ),
      ]);
      expect(combat.summon('S'), isTrue);
      expect(byId(ids()[1]).isBoss, isTrue);
    });

    test('SummonStrategy : value invocations, bornees par la garde', () {
      final twice = summonIntent(value: 2);
      pose([leader().copyWith(currentIntent: twice)]);
      combat.resolveEnemyIntent('S');
      expect(ids(), hasLength(3));
      expect(byId('S').livingSummons, 2);

      pose([leader().copyWith(currentIntent: twice), rat('r')]);
      combat.resolveEnemyIntent('S');
      expect(ids(), hasLength(3));
      expect(byId('S').livingSummons, 2);
    });

    test('phaseActorIds nul : endEnemyTurn tire pour tous', () {
      pose([rat('a', of: null), rat('b', of: null)], phase: TurnPhase.enemy);
      expect(combat.currentState.phaseActorIds, isNull);

      combat.endEnemyTurn();

      for (final id in ['a', 'b']) {
        expect(byId(id).currentIntent, same(ratTest.intents[1]), reason: id);
        expect(byId(id).intentStep, 0, reason: id);
      }
    });

    test('phaseActorIds : seuls les acteurs tirent, et le champ s efface', () {
      combat.state = CombatState(
        enemies: [rat('a', of: null), rat('b', of: null)],
        turnPhase: TurnPhase.enemy,
        phaseActorIds: const ['a'],
      );

      combat.endEnemyTurn();

      expect(byId('a').currentIntent, same(ratTest.intents[1]));
      expect(byId('a').intentStep, 0);
      expect(byId('b').currentIntent, same(ratTest.intents.first));
      expect(byId('b').intentStep, 1);
      expect(combat.currentState.phaseActorIds, isNull);
    });

    test('enemyActions : les acteurs s ecrivent au premier pas, non a '
        'l appel, et l invoque n y entre pas (S8)', () {
      pose([leader()], phase: TurnPhase.enemy);

      final actions = combat.enemyActions();
      expect(combat.currentState.phaseActorIds, isNull);

      final it = actions.iterator;
      expect(it.moveNext(), isTrue);
      expect(combat.currentState.phaseActorIds, ['S']);

      combat.resolveEnemyIntent('S');
      expect(ids(), hasLength(2));
      expect(combat.currentState.phaseActorIds, ['S']);

      expect(it.moveNext(), isFalse);
      expect(combat.currentState.phaseActorIds, ['S']);
    });
  });
}
