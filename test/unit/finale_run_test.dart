import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/checkpoint_controller.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/run_score.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'journal/journal_test_support.dart';

/// Une run entière sur la donnée livrée (biomes, vague 6, T13) : ses actes, le
/// choix, le Vide, le boss final, le score.
class _Journey {
  _Journey._(this.registry, this.container, this.random);

  final GameDataRegistry registry;
  final ProviderContainer container;

  /// Les chemins pris sur la carte.
  final Random random;

  /// Les nœuds de combat gagnés, par type, et les ennemis des nœuds ordinaires.
  final Map<MapNodeType, int> won = {};
  int ordinaryEnemies = 0;

  /// Ce que [RunState.isWon] a valu à chacun de ses changements.
  final List<bool> victories = [];

  RunController get run => container.read(runProvider.notifier);
  RunState get state => container.read(runProvider);
  CombatController get combat => container.read(combatProvider.notifier);
  String get finale => registry.encounterRules!.finale!.location;

  static Future<_Journey> start({required int seed}) async {
    final registry = await loadGameDataRegistry(rootBundle);
    final container = journalContainer(overrides: [
      gameDataLoaderProvider.overrideWith((ref) async => registry),
      intentRandomProvider.overrideWithValue(Random(seed)),
      deckRandomProvider.overrideWithValue(Random(seed)),
      biomeRandomProvider.overrideWithValue(Random(seed)),
    ]);
    await container.read(gameDataLoaderProvider.future);
    container.read(autosaveOrchestratorProvider);
    final journey = _Journey._(registry, container, Random(seed));
    container.listen(
      runProvider.select((run) => run.isWon),
      (_, isWon) => journey.victories.add(isWon),
    );
    journey.run.startNewRun(registry.heroes.first);
    return journey;
  }

  Future<void> checkpoint() async {
    container.read(checkpointProvider.notifier).bump();
    await Future<void>.delayed(Duration.zero);
  }

  /// Joue l'acte, de son premier étage à son sommet, une sauvegarde par nœud.
  Future<void> playAct() async {
    final nodes = {for (final node in state.mapNodes) node.id: node};
    var open = [for (final n in nodes.values) if (n.floor == 0) n.id];
    while (open.isNotEmpty) {
      final node = nodes[open[random.nextInt(open.length)]]!;
      open = node.connections;
      run.travelToNode(node.id);
      if (const {MapNodeType.combat, MapNodeType.elite, MapNodeType.boss}
          .contains(node.type)) {
        _fight(node);
        if (state.isWon) return;
        _collect(node);
        run.nextLevel();
      }
      run.completeCurrentNode();
      await checkpoint();
      expect(await SaveService.hasSave(), isTrue);
    }
  }

  void _fight(MapNode node) {
    combat
      ..startPlayerCombat()
      ..initializeCombat(
        state.currentLevel,
        node.type,
        registry.enemies,
        act: state.act,
        bossId: node.bossId,
        location: state.biome,
      );
    final inFinale = state.biome == finale;
    if (node.type != MapNodeType.boss) {
      for (final enemy in combat.currentState.enemies) {
        expect(
          enemy.data.locations.contains(finale),
          inFinale,
          reason: '${enemy.data.id}, ${state.biome}',
        );
      }
    }
    for (var blow = 0; !combat.currentState.isCombatEnded; blow++) {
      if (blow > 200) fail('${node.bossId ?? node.type} ne tombe pas');
      // Un porteur gardé tombe par des coups, seuil après seuil ; les autres
      // d'un trait, sans leurs phases.
      for (final enemy in combat.currentState.enemies) {
        combat.updateEnemyStats(
          enemy.id,
          enemy.data.bearsGuard
              ? enemy.stats.takeDamage(99999)
              : enemy.stats.copyWith(currentPv: 0),
        );
      }
      combat.cleanDeadEnemies();
    }
    expect(combat.currentState.isVictory, isTrue);
    won[node.type] = (won[node.type] ?? 0) + 1;
    if (node.type == MapNodeType.combat) {
      ordinaryEnemies += combat.currentState.defeatedEnemies.length;
    }
  }

  void _collect(MapNode node) {
    container.read(rewardProvider.notifier)
      ..handleVictory(
        defeatedEnemies: combat.currentState.defeatedEnemies,
        currentNode: node,
        allRelics: registry.relics,
        allCards: registry.cards,
        luck: 0,
        act: state.act,
      )
      ..collectRelic()
      ..collectGoldAndXp();
  }

  int countOf(ScoreSource source) =>
      state.score!.lines.singleWhere((line) => line.source == source).count;

  /// Joue [loops] boucles, puis la finale, et vérifie la fin.
  Future<void> playToTheEnd({required int loops}) async {
    final places = registry.encounterRules!.loop.order;
    for (var loop = 1; loop <= loops; loop++) {
      final visited = <String>[];
      for (final _ in places) {
        expect(state.awaitsLoopChoice, isFalse);
        visited.add(state.biome!);
        await playAct();
      }
      expect(visited, unorderedEquals(places));
      expect(state.awaitsLoopChoice, isTrue);
      if (loop < loops) run.continueLoop();
    }

    final visited = state.biomeOrder;
    run.enterFinale();
    await checkpoint();
    expect((await SaveService.load(container.read)).success, isTrue);
    expect(state.act, loops * places.length + 1);
    expect(state.biome, finale);
    expect(state.biomeOrder, visited);
    final summit =
        state.mapNodes.singleWhere((n) => n.type == MapNodeType.boss);
    expect(
      registry.enemies.singleWhere((e) => e.id == summit.bossId).boss,
      finale,
    );
    expect(victories, isEmpty);

    await playAct();
    await Future<void>.delayed(Duration.zero);

    expect(victories, [true]);
    expect(combat.currentState.calledSpecies, isNotEmpty);
    expect(await SaveService.hasSave(), isFalse);
    await checkpoint();
    expect(await SaveService.hasSave(), isFalse);
    expect(
      {
        for (final source in ScoreSource.values) source: countOf(source),
      },
      {
        ScoreSource.finalBoss: 1,
        ScoreSource.loop: loops - 1,
        ScoreSource.boss: loops * places.length,
        ScoreSource.elite: won[MapNodeType.elite] ?? 0,
        ScoreSource.enemy: ordinaryEnemies,
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('du premier acte aux scores, une run traverse le choix, le Vide et le '
      'boss, et s efface une fois', () async {
    for (var seed = 0; seed < 3; seed++) {
      final journey = await _Journey.start(seed: seed);
      await journey.playToTheEnd(loops: 1);
    }
  });

  test('deux boucles, puis la finale', () async {
    final journey = await _Journey.start(seed: 7);
    await journey.playToTheEnd(loops: 2);
  });
}
