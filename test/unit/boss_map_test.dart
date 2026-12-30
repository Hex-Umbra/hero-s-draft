import 'dart:convert';
import 'dart:math';

import 'package:flame/extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/map/map_content_placer.dart';
import 'package:roguelike_card_game/services/map_generator_service.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Le choix des boss d'un acte, gardé avec la carte : trois noeuds de boss,
/// un boss par noeud, et le `bossId` qui fait l'aller-retour de la sauvegarde.
void main() {
  List<MapNode> bossNodesOf(List<MapNode> nodes) =>
      nodes.where((n) => n.type == MapNodeType.boss).toList();

  List<MapNode> threeBossNodes() => [
        for (var i = 0; i < 3; i++)
          MapNode(
            id: 'node_9_$i',
            floor: 9,
            type: MapNodeType.boss,
            connections: const [],
            position: Vector2(i * 100.0, 0),
          ),
        MapNode(
          id: 'node_8_0',
          floor: 8,
          type: MapNodeType.rest,
          connections: const ['node_9_0'],
          position: Vector2(0, 200),
        ),
      ];

  List<String?> place(List<String> bossIds, {int seed = 1}) {
    final nodes = threeBossNodes();
    MapContentPlacer.placeBosses(
      allNodes: nodes,
      bossIds: bossIds,
      random: Random(seed),
    );
    expect(nodes.last.bossId, isNull, reason: 'un noeud qui n est pas un boss');
    return [for (final node in bossNodesOf(nodes)) node.bossId];
  }

  group('le tirage des boss de l acte (A4)', () {
    test('trois boss, trois noeuds, trois ids', () {
      for (var seed = 0; seed < 20; seed++) {
        expect(
          place(['mere', 'roi', 'seigneur'], seed: seed)..sort(),
          ['mere', 'roi', 'seigneur'],
          reason: 'graine $seed',
        );
      }
    });

    test('plus de trois boss : trois ids distincts de la reserve', () {
      final reserve = ['a', 'b', 'c', 'd', 'e'];
      for (var seed = 0; seed < 20; seed++) {
        final ids = place(reserve, seed: seed);
        expect(ids.toSet(), hasLength(3), reason: 'graine $seed');
        expect(ids, everyElement(isIn(reserve)));
      }
    });

    test('deux boss : chacun au moins une fois, aucun oublie', () {
      for (var seed = 0; seed < 20; seed++) {
        final ids = place(['mere', 'roi'], seed: seed);
        expect(ids.toSet(), {'mere', 'roi'}, reason: 'graine $seed');
        expect(ids, hasLength(3));
      }
    });

    test('un seul boss tient les trois noeuds', () {
      expect(place(['mere']), ['mere', 'mere', 'mere']);
    });

    test('aucun boss : bossId reste nul', () {
      expect(place(const []), [null, null, null]);
    });

    test('l ordre des noeuds change avec le tirage', () {
      final orders = {
        for (var seed = 0; seed < 30; seed++)
          place(['mere', 'roi', 'seigneur'], seed: seed).join(','),
      };

      expect(orders.length, greaterThan(1));
    });

    test('la carte generee porte le tirage, sans reserve elle n en porte aucun',
        () {
      final withBosses = MapGeneratorService.generateMap(
        act: 2,
        bossIds: const ['mere', 'roi', 'seigneur'],
      );
      expect(
        [for (final n in bossNodesOf(withBosses)) n.bossId]..sort(),
        ['mere', 'roi', 'seigneur'],
      );
      expect(
        withBosses.where((n) => n.type != MapNodeType.boss && n.bossId != null),
        isEmpty,
      );

      final without = MapGeneratorService.generateMap(act: 2);
      expect(without.where((n) => n.bossId != null), isEmpty);
    });
  });

  group('bossId dans la sauvegarde', () {
    MapNode node(String? bossId) => MapNode(
          id: 'node_9_0',
          floor: 9,
          type: MapNodeType.boss,
          connections: const [],
          position: Vector2(0, 0),
        )..bossId = bossId;

    MapNode roundTrip(MapNode source) => MapNode.fromJson(
          jsonDecode(jsonEncode(source.toJson())) as Map<String, dynamic>,
        );

    test('un id fait l aller-retour', () {
      expect(roundTrip(node('mere_araignee')).bossId, 'mere_araignee');
    });

    test('nul fait l aller-retour', () {
      expect(roundTrip(node(null)).bossId, isNull);
    });

    test('une sauvegarde sans la cle se relit nulle', () {
      final json = node('mere_araignee').toJson()..remove('bossId');

      expect(MapNode.fromJson(json).bossId, isNull);
    });

    test('un id inconnu du registre se garde tel quel', () {
      expect(roundTrip(node('disparu')).bossId, 'disparu');
    });

    test('la carte d une run fait l aller-retour', () {
      final nodes = MapGeneratorService.generateMap(
        bossIds: const ['mere', 'roi', 'seigneur'],
      );
      final state = RunState(
        currentLevel: 1,
        heroClassId: 'paladin',
        heroStats: EntityStats(
          maxPv: 100,
          currentPv: 100,
          armure: 0,
          might: 0,
        ),
        mapNodes: nodes,
      );

      final back = RunState.fromJsonWithReport(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
      ).$1;

      expect(
        [for (final n in bossNodesOf(back.mapNodes)) n.bossId],
        [for (final n in bossNodesOf(nodes)) n.bossId],
      );
    });
  });

  group('la reserve d un registre', () {
    EnemyData enemy(String id, {String? boss}) => EnemyData(
          id: id,
          maxHp: 30,
          baseDamage: 5,
          spritePath: '$id.png',
          boss: boss,
          intents: [attackIntent(5)],
        );

    GameDataRegistry registry() => GameDataRegistry(
          enemies: [
            enemy('rat'),
            enemy('mere', boss: 'foret'),
            enemy('roi', boss: 'foret'),
            enemy('liche', boss: 'crypte'),
          ],
          heroes: const [],
          cards: const [],
          events: const [],
          passives: const [],
          relics: const [],
          forgeUpgrades: const [],
          encounterRules: shippedEncounterRules(
            loop: {
              'order': ['foret', 'crypte'],
            },
          ),
          locations: LocationCatalog.fromAssetKeys(
            const [
              'assets/data/locations/foret/combat.png',
              'assets/data/locations/crypte/combat.png',
            ],
          ),
        );

    const paladin = HeroData(
      id: 'paladin',
      nameEn: 'Paladin',
      classCard: 'paladin.png',
      maxHp: 100,
      maxMana: 3,
      luck: 0,
      mastery: 0,
    );

    ProviderContainer containerOf(GameDataRegistry registry) {
      final container = ProviderContainer(overrides: [
        gameDataLoaderProvider.overrideWith((ref) async => registry),
      ]);
      addTearDown(container.dispose);
      return container;
    }

    test('les boss d un lieu, et eux seuls', () {
      expect(
        registry().bossIdsOf('foret', finalBossClass: null),
        unorderedEquals(['mere', 'roi']),
      );
      expect(registry().bossIdsOf('crypte', finalBossClass: null), ['liche']);
    });

    test('sans lieu, aucun boss', () {
      expect(registry().bossIdsOf(null, finalBossClass: null), isEmpty);
    });

    test('la run neuve pose un boss par noeud, tires de la reserve', () async {
      final container = containerOf(registry());
      await container.read(gameDataLoaderProvider.future);

      container.read(runProvider.notifier).startNewRun(paladin);

      final ids = [
        for (final n in bossNodesOf(container.read(runProvider).mapNodes))
          n.bossId,
      ];
      expect(ids, hasLength(3));
      expect(ids.toSet(), {'mere', 'roi'});
    });

    test('un nouvel acte retire : sa carte porte ses propres boss', () async {
      final container = containerOf(registry());
      await container.read(gameDataLoaderProvider.future);
      final run = container.read(runProvider.notifier);
      run.startNewRun(paladin);
      final firstMap = container.read(runProvider).mapNodes;

      run.advanceToNextWorld();

      final state = container.read(runProvider);
      expect(state.act, 2);
      expect(identical(state.mapNodes, firstMap), isFalse);
      final ids = [for (final n in bossNodesOf(state.mapNodes)) n.bossId];
      expect(ids, hasLength(3));
      expect(ids.toSet(), {'liche'});
    });

    test('sans registre charge, bossId reste nul', () {
      final container = ProviderContainer(overrides: [
        gameDataLoaderProvider.overrideWith(
          (ref) => Future<GameDataRegistry>.delayed(const Duration(days: 1)),
        ),
      ]);
      addTearDown(container.dispose);

      container.read(runProvider.notifier).startNewRun(paladin);

      expect(
        bossNodesOf(container.read(runProvider).mapNodes)
            .where((n) => n.bossId != null),
        isEmpty,
      );
    });

    test('le noeud courant donne son boss au combat', () async {
      final container = containerOf(registry());
      await container.read(gameDataLoaderProvider.future);
      final run = container.read(runProvider.notifier);
      run.startNewRun(paladin);
      final boss = bossNodesOf(container.read(runProvider).mapNodes).first;

      run.travelToNode(boss.id);

      expect(container.read(runProvider).currentNodeBossId, boss.bossId);
    });
  });
}
