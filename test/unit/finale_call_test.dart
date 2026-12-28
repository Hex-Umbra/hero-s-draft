import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/call_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_call.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/rewind_state.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Les ennemis tirés au sort d'un `call` (biomes, vague 6, W18 à W20) : la règle
/// du tirage sur la donnée livrée, puis le combat du boss de la finale.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const hero = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 5000,
    maxMana: 3,
  );

  Map<String, dynamic> bossJson() => jsonDecode(
        File('assets/data/enemies/premier_heros/enemy.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;

  late GameDataRegistry registry;
  late List<String> places;
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
    places = registry.encounterRules!.loop.order;
  });

  late ProviderContainer container;
  late CombatController combat;
  late RunController run;

  /// Une run de tous les lieux ; [species] remplace les ennemis livrés.
  Future<void> open({int seed = 1, List<EnemyData>? species}) async {
    final world = species == null
        ? registry
        : GameDataRegistry(
            enemies: species,
            heroes: const [],
            cards: const [],
            events: const [],
            passives: const [],
            relics: const [],
            forgeUpgrades: const [],
            encounterRules: registry.encounterRules,
          );
    container = ProviderContainer(
      overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        gameDataLoaderProvider.overrideWith((ref) async => world),
        intentRandomProvider.overrideWithValue(Random(seed)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(gameDataLoaderProvider.future);
    combat = container.read(combatProvider.notifier);
    run = container.read(runProvider.notifier)..startNewRun(hero);
    run.state = run.currentState.copyWith(biomeOrder: places);
  }

  EnemyInstance bearer() => combat.currentState.enemies
      .singleWhere((e) => e.data.bearsGuard);
  List<EnemyInstance> others() => [
        for (final enemy in combat.currentState.enemies)
          if (!enemy.data.bearsGuard) enemy,
      ];

  void fight({EnemyData? data, int act = 6}) {
    final boss = CombatController.scaledShare(
      EncounterSystem.scale(
        registry.encounterRules!,
        [(enemy: data ?? EnemyData.fromJson(bossJson()), tier: 1)],
        stage: stageAt(registry.encounterRules!, act),
        isBoss: true,
      ).single,
      families: registry.encounterRules!.families,
    );
    combat.state = CombatState(
      enemies: [combat.rollIntent(boss, board: [boss])],
      scale: CombatScale(
        stage: stageAt(registry.encounterRules!, act),
        isBoss: true,
      ),
    );
  }

  void hurt(String id, int pv) => combat.updateEnemyStats(
        id,
        combat.currentState.enemies
            .singleWhere((e) => e.id == id)
            .stats
            .copyWith(currentPv: pv),
      );

  /// Vide le plateau autour du porteur, puis lui porte un coup énorme.
  void crossNext() {
    while (others().isNotEmpty) {
      hurt(others().first.id, 0);
      combat.cleanDeadEnemies();
    }
    combat.updateEnemyStats(bearer().id, bearer().stats.takeDamage(9999));
  }

  void enemyTurn() {
    runEnemyPhase(combat);
    combat.endEnemyTurn();
  }

  EnemyData plain(
    String id, {
    int tier = 1,
    List<String> locations = const ['forest'],
  }) =>
      EnemyData(
        id: id,
        maxHp: 40,
        baseDamage: 1,
        tier: tier,
        locations: locations,
        spritePath: '',
        intents: [attackIntent(8)],
      );

  group('la donnee', () {
    test('la cle se relit et survit aux copies', () {
      final data = EnemyData.fromJson(bossJson());
      expect(data.call!.toJson(), {'tier': 1, 'count': 2, 'share': 25});
      expect(data.phases.first.toJson()['call'],
          {'tier': 2, 'count': 2, 'share': 25});
      expect(data.withTraits(const []).call, same(data.call));
      expect(data.callsEnemies, isTrue);
    });

    test('les fautes', () {
      for (final call in <Object?>[
        null,
        3,
        {'tier': 1, 'count': 2},
        {'tier': 0, 'count': 2, 'share': 25},
        {'tier': 1, 'count': 2, 'share': 25, 'autre': 1},
      ]) {
        expect(() => EnemyData.fromJson({...bossJson(), 'call': call}),
            throwsFormatException);
      }
    });
  });

  group('le tirage', () {
    List<EnemyData> draw(
      List<EnemyData> pool, {
      int seed = 1,
      Set<String> called = const {},
      List<String> visited = const ['forest', 'hell'],
    }) =>
        CallRules.draw(
          const EnemyCall(tier: 1, count: 2, share: 25),
          pool: pool,
          visited: visited,
          called: called,
          random: Random(seed),
        );

    test('ordinaires, du tier, d un lieu visite, jamais deja tirees', () {
      final drawn = draw(
        [
          plain('a'),
          plain('b', locations: ['hell']),
          plain('deja', locations: ['hell']),
          plain('ailleurs', locations: ['abyss']),
          plain('haut', tier: 2),
        ],
        called: {'deja'},
      );
      expect({for (final s in drawn) s.id}, {'a', 'b'});
    });

    test('une espece de deux lieux compte pour l un ou l autre', () {
      final pool = [
        plain('double', locations: ['forest', 'hell']),
        plain('a'),
        plain('b'),
      ];
      for (var seed = 0; seed < 30; seed++) {
        final ids = [for (final s in draw(pool, seed: seed)) s.id];
        expect(ids, hasLength(2));
        expect(ids, contains('double'));
      }
    });

    test('sans deux lieux possibles, deux du meme, jamais un seul', () {
      for (var seed = 0; seed < 10; seed++) {
        final drawn = draw(
          [plain('a'), plain('b'), plain('ailleurs', locations: ['abyss'])],
          seed: seed,
        );
        expect({for (final s in drawn) s.id}, {'a', 'b'});
      }
      expect(draw([plain('a')]), hasLength(1));
    });

    test('donnee livree : possible a chaque seuil, quel que soit le premier',
        () {
      final boss = EnemyData.fromJson(bossJson());
      for (final call in [
        boss.call!,
        for (final phase in boss.phases) phase.call!,
      ]) {
        final species = [
          for (final enemy in registry.enemies)
            if (EncounterSystem.isDrawable(enemy) &&
                enemy.parts == null &&
                enemy.tier == call.tier &&
                enemy.locations.any(places.contains))
              enemy,
        ];
        for (final first in species) {
          expect(
            species.any((second) =>
                second != first &&
                CallRules.haveOwnPlaces([first, second], places)),
            isTrue,
            reason: '${first.id} au tier ${call.tier}',
          );
        }
      }
    });
  });

  group('le combat', () {
    test('a l entree puis a chaque seuil, deux du tier, de deux lieux, '
        'jamais les memes', () async {
      for (var seed = 0; seed < 12; seed++) {
        await open(seed: seed);
        fight();
        final seen = <String>{};
        for (var tier = 1; tier <= 5; tier++) {
          if (tier > 1) crossNext();
          final called = [for (final enemy in others()) enemy.data];
          expect(called, hasLength(2), reason: 'graine $seed, tier $tier');
          expect(called.map((e) => e.tier), everyElement(tier));
          expect(CallRules.haveOwnPlaces(called, places), isTrue);
          for (final enemy in called) {
            expect(seen.add(enemy.id), isTrue);
          }
          expect((bearer().isGuarded, bearer().isStunned), (true, tier > 1));
        }
        expect(combat.currentState.calledSpecies, seen);
      }
    });

    test('l appel d entree ne l etourdit pas : il frappe des son premier tour, '
        'Deja-vu annonce', () async {
      await open(species: [
        plain('a'),
        plain('b', locations: ['hell']),
      ]);
      fight();
      expect(bearer().rewind.act, RewindAct.dejaVu);
      runEnemyPhaseStart(combat);
      final own = combat
          .enemyActions()
          .singleWhere((action) => action.enemyId == bearer().id);
      expect(own.cue, EnemyActionCue.strike);
      final before = run.currentState.heroStats.currentPv;
      combat.resolveEnemyIntent(own.enemyId);
      expect(run.currentState.heroStats.currentPv, lessThan(before));
    });

    test('une autre ecriture n en rappelle pas', () async {
      await open();
      fight();
      combat.updateState(combat.currentState.copyWith(turnCount: 2));
      expect(others(), hasLength(2));
    });

    test('la part porte sur les PV et les coups, avant le seul arrondi',
        () async {
      await open(species: [
        plain('a'),
        plain('b', locations: ['hell']),
      ]);
      fight();
      final rules = registry.encounterRules!;
      final alone = EncounterSystem.scale(
        rules,
        [(enemy: plain('a'), tier: 1)],
        stage: stageAt(rules, 6),
      ).single;
      final called = others().first;
      expect(called.stats.maxPv, (40 * alone.hpCoefficient / 4).round());
      expect(
        called.effectiveIntent!.lead.effect.value,
        (8 * alone.attackCoefficient / 4).round(),
      );
      expect((called.xpReward, called.goldReward, called.summonerId),
          (0, 0, bearer().id));
    });

    test('au tour du joueur ils agissent aussitot, a la phase ennemie au '
        'tour d apres', () async {
      await open(species: [
        for (final tier in [1, 2, 3]) ...[
          plain('a$tier', tier: tier),
          plain('b$tier', tier: tier, locations: ['hell']),
        ],
      ]);
      fight();
      crossNext();
      runEnemyPhaseStart(combat);
      final early = [for (final e in others()) e.id];
      expect(
        [for (final action in combat.enemyActions()) action.enemyId],
        containsAll(early),
      );
      crossNext();
      final late = [for (final e in others()) e.id];
      expect(
        [for (final action in combat.enemyActions()) action.enemyId],
        isNot(contains(anyOf(late))),
      );
      expect(combat.currentState.phaseEntrantIds, containsAll(late));
    });

    test('un soutien appele ne rend jamais de PV au porteur', () async {
      // Elle soigne dès 1 % de PV perdus : la perte du porteur suffit donc.
      final healer =
          registry.enemies.singleWhere((e) => e.id == 'meduse_luisante');
      await open(species: [
        plain('a', tier: healer.tier),
        healer,
        plain('b', tier: healer.tier, locations: ['hell']),
      ]);
      fight(
        data: EnemyData.fromJson({
          ...bossJson(),
          'call': {'tier': healer.tier, 'count': 3, 'share': 25},
        }),
      );
      expect(others().map((e) => e.data.id), contains(healer.id));
      final left = bearer().stats.maxPv * 9 ~/ 10;
      hurt(bearer().id, left);
      for (var turn = 0; turn < 6; turn++) {
        enemyTurn();
        expect(bearer().stats.currentPv, left);
      }
    });

    test('un chef de meute appele compte ses petits, a sa part, et ils '
        'tiennent le bouclier', () async {
      final leader = registry.enemies.singleWhere((e) =>
          EncounterSystem.isDrawable(e) && PackRules.packOf(e) != null);
      await open(species: [
        leader,
        plain('b', tier: leader.tier, locations: [
          places.firstWhere((p) => !leader.locations.contains(p)),
        ]),
      ]);
      fight(
        data: EnemyData.fromJson({
          ...bossJson(),
          'call': {'tier': leader.tier, 'count': 2, 'share': 25},
        }),
      );
      EnemyInstance chief() =>
          others().singleWhere((e) => e.data.id == leader.id);
      expect(PackRules.roleOf(chief()),
          PackRole.leader);
      expect(PackRules.auraOf(chief(), combat.currentState.enemies), 0);

      expect(combat.summon(chief().id), isTrue);
      final small =
          others().singleWhere((e) => e.summonerId == chief().id);
      expect(PackRules.auraOf(chief(), combat.currentState.enemies),
          PackRules.packOf(leader)!.value);
      expect(small.promotion.hp, chief().promotion.hp);
      expect(small.promotion.attack, chief().promotion.attack);
      expect(combat.currentState.calledSpecies, isNot(contains(small.data.id)));

      for (final enemy in others()) {
        if (enemy.id != small.id) hurt(enemy.id, 0);
      }
      combat.cleanDeadEnemies();
      expect(others().single.id, small.id);
      expect(bearer().isGuarded, isTrue);
    });

    test('le plateau ne depasse jamais six', () async {
      for (var seed = 0; seed < 8; seed++) {
        await open(seed: seed);
        fight();
        for (var step = 0; step < 5; step++) {
          if (step > 0) crossNext();
          for (var turn = 0; turn < 8; turn++) {
            enemyTurn();
            expect(combat.currentState.enemies.length, lessThanOrEqualTo(6));
          }
        }
      }
    });
  });

  test('un invoque de test sans `call` n appelle personne', () async {
    await open();
    final wolf = instance(wolfTest, id: 'loup');
    combat.state = CombatState(enemies: [wolf]);
    expect(combat.currentState.enemies, hasLength(1));
  });
}
