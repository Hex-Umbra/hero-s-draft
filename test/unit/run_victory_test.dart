import 'dart:convert';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/checkpoint_controller.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/event_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/run_clock.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/event_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/run_score.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'parts_fixtures.dart';
import 'shipped_data.dart';

/// La fin gagnante et les statistiques de la run (biomes, vague 6, W24 à W29).
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];

final EncounterRulesData _rules = EncounterRulesData.fromJson({
  ...shippedEncounterRulesJson(
    loop: {'order': _order},
    finale: {
      'location': 'vide',
      'levelBonus': 2,
      'summitNodes': 1,
      'promotionCap': 5,
      'score': {
        'finalBoss': 1000,
        'loop': 700,
        'boss': 100,
        'elite': 25,
        'enemy': 5,
      },
    },
  ),
});

EnemyData _boss(String location) => EnemyData(
      id: 'boss_$location',
      maxHp: 50,
      baseDamage: 0,
      spritePath: 'x.png',
      boss: location,
      intents: [attackIntent(1)],
    );

EnemyData _shade(String location) => EnemyData(
      id: 'ombre_$location',
      maxHp: 50,
      baseDamage: 0,
      spritePath: 'x.png',
      locations: [location],
      intents: [attackIntent(1)],
    );

final GameDataRegistry _registry = GameDataRegistry(
  enemies: [
    for (final id in [..._order, 'vide']) ...[_boss(id), _shade(id)],
  ],
  heroes: const [],
  cards: const [],
  events: const [],
  passives: const [],
  relics: const [],
  forgeUpgrades: const [],
  encounterRules: _rules,
  locations: LocationCatalog.fromAssetKeys([
    for (final id in [..._order, 'vide'])
      'assets/data/locations/$id/combat.png',
  ]),
);

const _paladin = HeroData(
  id: 'paladin',
  classCard: 'paladin.png',
  maxHp: 100,
  maxMana: 9,
);

/// Deux coups : le premier peut faire riposter, le second achever.
const _blows = [CardEffect(type: 'damage', value: 10, hits: 2)];

const _card = CardData(
  id: 'deux_coups',
  cost: 1,
  type: CardType.attack,
  rarity: CardRarity.common,
  target: CardTarget.singleEnemy,
  effects: _blows,
);

const _signature = SignatureData(
  id: 'deux_coups_signature',
  heroClass: 'paladin',
  cost: 1,
  cooldown: 1,
  type: CardType.attack,
  effects: _blows,
);

class _SetClock extends RunClock {
  Duration time = Duration.zero;

  @override
  Duration get elapsed => time;

  @override
  void restart() => time = Duration.zero;
}

/// Une riposte de [value] dégâts, à tout coup.
EnemyTrait _riposte(int value) => RiposteTrait(100, [
      EnemyEffect(
        CardEffect(type: 'damage', value: value),
        EnemyEffectTarget.hero,
      ),
    ]);

/// Une run et son combat en cours.
class _Game {
  _Game(this.container, this.sink);

  final ProviderContainer container;
  final MemoryJournalSink sink;

  RunController get run => container.read(runProvider.notifier);
  RunState get state => container.read(runProvider);
  CombatController get combat => container.read(combatProvider.notifier);
  EnemyInstance get enemy => combat.currentState.enemies.first;
  _SetClock get clock => container.read(runClockProvider) as _SetClock;

  /// Entre sur un nœud de type [type] de l'acte et ouvre son combat, où chaque
  /// ennemi a [hp] PV.
  void fight(MapNodeType type, {int hp = 15}) {
    final node = state.mapNodes.firstWhere(
      (n) => n.type == type && !n.isCompleted,
      orElse: () => state.mapNodes.firstWhere((n) => n.type == type),
    );
    run.travelToNode(node.id);
    combat
      ..startPlayerCombat()
      ..initializeCombat(
        state.currentLevel,
        type,
        _registry.enemies,
        act: state.act,
        bossId: node.bossId,
        location: state.biome,
      );
    for (final enemy in combat.currentState.enemies) {
      combat.updateEnemyStats(
        enemy.id,
        enemy.stats.copyWith(maxPv: 100, currentPv: hp),
      );
    }
  }

  void change(EntityStats Function(EntityStats stats) change) =>
      combat.updateEnemyStats(enemy.id, change(enemy.stats));

  void playCard() {
    combat
      ..selectEnemy(enemy.id)
      ..applyPlayerCardPlay(CardInstance(data: _card));
  }

  /// Tue tout le plateau, réserve comprise, par des coups.
  void clear() {
    while (!combat.currentState.isCombatEnded) {
      for (final enemy in combat.currentState.enemies) {
        combat.updateEnemyStats(enemy.id, enemy.stats.takeDamage(9999));
      }
      combat.cleanDeadEnemies();
    }
  }

  List<Map<String, Object?>> journal(String type) =>
      [for (final e in sink.events) if (e['type'] == type) e];
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

Future<_Game> _open({bool debug = false}) async {
  final sink = MemoryJournalSink();
  final container = journalContainer(sink: sink, overrides: [
    gameDataLoaderProvider.overrideWith((ref) async => _registry),
    encounterRulesProvider.overrideWithValue(_rules),
    shippedChargeOverride(),
    runClockProvider.overrideWithValue(_SetClock()),
  ]);
  await container.read(gameDataLoaderProvider.future);
  container.read(autosaveOrchestratorProvider);
  if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
  return _Game(container, sink);
}

/// Une run dans la finale, après [loops] boucles, sauvée devant son boss.
Future<_Game> _inFinale({int loops = 1, bool debug = false}) async {
  final game = await _open(debug: debug);
  game.run.startNewRun(_paladin, null, const [_signature]);
  while (game.state.act < loops * _order.length) {
    game.run.advanceToNextWorld();
  }
  game.container.read(runJournalProvider.notifier).openRun();
  game.run
    ..travelToNode(
      game.state.mapNodes.firstWhere((n) => n.type == MapNodeType.boss).id,
    )
    ..completeCurrentNode()
    ..enterFinale();
  await _settle();
  return game;
}

/// Les six chemins qui finissent un combat.
final Map<String, void Function(_Game game)> _paths = {
  'une carte': (game) => game.playCard(),
  'une signature': (game) => game.combat.playSignature(
        game.state.signatures.single,
        enemyId: game.enemy.id,
      ),
  'le Feu': (game) {
    final burn = shippedChargeCatalog()['burn']!;
    game.change(
      (s) => ChargeRules.pose(s, burn, 30, ChargeRules.bearerOf(game.enemy))
          .copyWith(currentPv: 1),
    );
    runEnemyPhase(game.combat);
  },
  'le Poison': (game) {
    game.change(
      (s) => s.addStatus(EffectResolver.createStatus('poison', 99, 3)!),
    );
    runEnemyPhase(game.combat);
  },
  'une marque': (game) {
    game.change((s) => s.addStatus(EffectResolver.createStatus('mark', 99, 1)!));
    runEnemyPhase(game.combat);
    game.combat.closeEnemyPhase();
  },
  'le bouton de debug': (game) => DebugActions.winCombat(game.container.read),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  void expectWonOnce(_Game game) {
    expect(game.state.isWon, isTrue);
    expect(game.combat.currentState.isVictory, isTrue);
    expect(game.journal('run_end').single['cause'], 'won');
    expect(game.journal('combat_end').single['outcome'], 'victory');
    expect([
      for (final e in game.sink.events.skip(game.sink.events.length - 3))
        e['type'],
    ], ['combat_end', 'act_end', 'run_end']);
  }

  group('la mort du boss final gagne la run (W24)', () {
    for (final MapEntry(key: name, value: finish) in _paths.entries) {
      test('par $name', () async {
        final game = await _inFinale(debug: name == 'le bouton de debug');
        game.fight(MapNodeType.boss);
        expect(game.state.isWon, isFalse);

        finish(game);

        expectWonOnce(game);
        expect(game.state.isDead, isFalse);
      });
    }

    test('un autre combat de la finale, ou un autre boss, ne la gagne pas',
        () async {
      final game = await _inFinale();
      game
        ..fight(MapNodeType.combat)
        ..clear();
      expect(game.combat.currentState.isVictory, isTrue);
      expect(game.state.isWon, isFalse);

      final other = await _open();
      other.run.startNewRun(_paladin);
      other
        ..fight(MapNodeType.boss)
        ..clear();
      expect(other.combat.currentState.isVictory, isTrue);
      expect(other.state.isWon, isFalse);
    });

    test('elle est écrite avant que la fin du combat s apprenne', () async {
      final game = await _inFinale();
      game.fight(MapNodeType.boss);
      final wonAtEnd = <bool>[];
      game.container.listen<CombatState>(combatProvider, (before, after) {
        if (after.isCombatEnded) wonAtEnd.add(game.state.isWon);
      });

      game.playCard();

      expect(wonAtEnd, [true]);
    });

    test('une fois écrite, elle ne se réécrit pas', () async {
      final game = await _inFinale();
      game
        ..fight(MapNodeType.boss)
        ..playCard();
      final won = game.state;

      game.combat.winCombat(game.combat.currentState);
      game.container.read(inventoryProvider.notifier).gainGold(10);

      expect(game.state, same(won));
    });
  });

  group('le héros et le boss tombés ensemble (W26, M142)', () {
    for (final name in ['une carte', 'une signature']) {
      test('par $name : une victoire, une seule fin', () async {
        final game = await _inFinale();
        game.fight(MapNodeType.boss);
        game.combat.updateEnemy(
          game.enemy.copyWith(
            data: game.enemy.data.withTraits([_riposte(999)]),
          ),
        );

        _paths[name]!(game);
        await _settle();

        expect(game.state.isDead, isTrue);
        expectWonOnce(game);
        expect(await SaveService.hasSave(), isFalse);
      });
    }

    test('par le bouton de debug, héros déjà à terre', () async {
      final game = await _inFinale(debug: true);
      game.fight(MapNodeType.boss);
      game.run.updateHeroStats((s) => s.copyWith(currentPv: 0));

      DebugActions.winCombat(game.container.read);

      // Il est mort hors de toute résolution : la défaite s'est jugée avant.
      expect(game.state.isWon, isTrue);
      expect(game.journal('run_end').single['cause'], 'death');
    });

    for (final name in ['le Feu', 'le Poison', 'une marque']) {
      test('par $name, le héros condamné la même phase est épargné', () async {
        final game = await _inFinale();
        game.fight(MapNodeType.boss);
        game.run
          ..updateHeroStats((s) => s.copyWith(currentPv: 5, armure: 0))
          ..addStatus(EffectResolver.createStatus('poison', 99, 3)!);

        _paths[name]!(game);
        game.combat
          ..closeEnemyPhase()
          ..endEnemyTurn();

        expect(game.state.isDead, isFalse);
        expectWonOnce(game);
      });
    }

    test('le héros seul tombé pendant sa carte a perdu', () async {
      final game = await _inFinale();
      game.fight(MapNodeType.boss, hp: 90);
      game.combat.updateEnemy(
        game.enemy.copyWith(data: game.enemy.data.withTraits([_riposte(999)])),
      );

      game.playCard();

      expect(game.state.isDead, isTrue);
      expect(game.state.isWon, isFalse);
      expect(game.journal('run_end').single['cause'], 'death');
      expect(game.journal('combat_end').single['outcome'], 'defeat');
      expect(game.journal('turn_end').last['cards'], hasLength(1));
    });

    test('hors de la finale, tomber avec le dernier ennemi est une défaite',
        () async {
      final game = await _open();
      game.run.startNewRun(_paladin);
      game.container.read(runJournalProvider.notifier).openRun();
      game.fight(MapNodeType.boss);
      game.combat.updateEnemy(
        game.enemy.copyWith(data: game.enemy.data.withTraits([_riposte(999)])),
      );

      game.playCard();

      expect(game.combat.currentState.isCombatEnded, isTrue);
      expect(game.state.isWon, isFalse);
      expect(game.journal('run_end').single['cause'], 'death');
      expect(game.journal('combat_end').single['outcome'], 'defeat');
    });
  });

  group('la sauvegarde attend la fin de la carte (W26)', () {
    /// Une run sauvée, son combat ouvert contre un ennemi à la riposte mortelle.
    Future<_Game> condemned() async {
      final game = await _open();
      game.run.startNewRun(_paladin);
      await SaveService.save(game.container.read);
      game.fight(MapNodeType.combat, hp: 90);
      game.combat.updateEnemy(
        game.enemy.copyWith(data: game.enemy.data.withTraits([_riposte(999)])),
      );
      return game;
    }

    test('tombé puis relevé par son Vol de vie, le héros la garde', () async {
      final game = await condemned();
      game.run.applyLifestealBuff(value: 100, duration: 2);
      final fell = <bool>[];
      game.container.listen(
        runProvider.select((run) => run.isDead),
        (_, isDead) => fell.add(isDead),
      );

      game.playCard();
      await _settle();

      expect(fell, contains(true));
      expect(game.state.isDead, isFalse);
      expect(await SaveService.hasSave(), isTrue);
    });

    test('tombé pour de bon, il la perd', () async {
      final game = await condemned();

      game.playCard();
      await _settle();

      expect(game.state.isDead, isTrue);
      expect(await SaveService.hasSave(), isFalse);
    });
  });

  group('la partie gagnée (W25, W27)', () {
    test('elle est effacée à cet instant, et aucun checkpoint ne la récrit',
        () async {
      final game = await _inFinale();
      game.fight(MapNodeType.boss);
      expect(await SaveService.hasSave(), isTrue);

      game.playCard();
      await _settle();
      expect(await SaveService.hasSave(), isFalse);

      game.container.read(checkpointProvider.notifier).bump();
      await _settle();
      expect(await SaveService.hasSave(), isFalse);
    });

    test('un checkpoint pris juste avant ne la fait pas renaître', () async {
      final game = await _inFinale();
      game.fight(MapNodeType.boss);

      game.container.read(checkpointProvider.notifier).bump();
      game.playCard();
      await _settle();

      expect(await SaveService.hasSave(), isFalse);
    });

    test('elle ne donne ni récompense ni acte', () async {
      final game = await _inFinale();
      final gold = game.container.read(inventoryProvider).gold;
      final deck = game.container.read(deckProvider).masterDeck.length;
      game
        ..fight(MapNodeType.boss)
        ..playCard();
      final won = game.state;
      final reward = game.container.read(rewardProvider);

      game.container.read(rewardProvider.notifier).handleVictory(
            defeatedEnemies: game.combat.currentState.defeatedEnemies,
            currentNode:
                won.mapNodes.firstWhere((n) => n.id == won.currentNodeId),
            allRelics: const [],
            allCards: const [],
            luck: 0,
            act: won.act,
          );
      game.run.completeCurrentNode();

      expect(game.container.read(rewardProvider), same(reward));

      expect(game.state, same(won));
      expect(won.awaitsLoopChoice, isFalse);
      expect(won.heroStats.xp, 0);
      expect(game.container.read(inventoryProvider).gold, gold);
      expect(game.container.read(deckProvider).masterDeck, hasLength(deck));
    });

    test('une run de debug gagnée n efface rien', () async {
      final kept = await _open();
      kept.run.startNewRun(_paladin);
      await SaveService.save(kept.container.read);
      final saved =
          (await SharedPreferences.getInstance()).getString('run_save');

      final game = await _inFinale(debug: true);
      game
        ..fight(MapNodeType.boss)
        ..playCard();
      await _settle();

      expect(game.state.isWon, isTrue);
      expect(
        (await SharedPreferences.getInstance()).getString('run_save'),
        saved,
      );
    });

    test('le journal porte le score, les statistiques et le choix', () async {
      final game = await _inFinale();
      game
        ..fight(MapNodeType.boss)
        ..playCard();

      final end = game.journal('run_end').single;
      expect((end['score'] as Map)['total'], game.state.score!.total);
      expect(end['stats'], game.state.stats.toJson());
      final choice =
          game.journal('choice').singleWhere((e) => e['kind'] == 'loop');
      expect(choice['act'], 5);
      expect(choice['taken'], ['enter']);
    });

    test('repartir se note aussi', () async {
      final game = await _open();
      game.run.startNewRun(_paladin);
      while (game.state.act < _order.length) {
        game.run.advanceToNextWorld();
      }
      game.container.read(runJournalProvider.notifier).openRun();
      game.run
        ..travelToNode(
          game.state.mapNodes.firstWhere((n) => n.type == MapNodeType.boss).id,
        )
        ..completeCurrentNode()
        ..continueLoop();
      await _settle();

      expect(game.journal('choice').single['taken'], ['continue']);
    });
  });

  group('les statistiques (W28, M149)', () {
    Future<_Game> started() async {
      final game = await _open();
      game.run.startNewRun(_paladin, null, const [_signature]);
      return game;
    }

    test('un combat quitté puis rejoué ne compte qu une fois', () async {
      final game = await started();
      game.container.read(checkpointProvider.notifier).bump();
      await _settle();
      game.fight(MapNodeType.combat, hp: 90);
      game
        ..playCard()
        ..run.takeDamage(7);
      expect(game.state.stats.damageTaken, 7);

      final again = await _open();
      expect((await SaveService.load(again.container.read)).success, isTrue);
      expect(again.state.stats.toJson().values, everyElement(0));
      again.fight(MapNodeType.combat);
      final foes = again.combat.currentState.enemies.length +
          again.combat.currentState.pendingEnemies.length;
      again
        ..run.takeDamage(7)
        ..clear()
        ..run.completeCurrentNode();
      await _settle();

      final reopened = await _open();
      await SaveService.load(reopened.container.read);
      expect(reopened.state.stats.enemies, foes);
      expect(reopened.state.stats.damageTaken, 7);
    });

    test('une partie sans statistiques part de zéro', () async {
      final game = await started();
      final json = jsonDecode(jsonEncode(game.state.toJson()))
          as Map<String, dynamic>
        ..remove('stats');
      final (run, _) = RunState.fromJsonWithReport(json);
      expect(run.stats.toJson().values, everyElement(0));
    });

    test('une élite et un boss sont des nœuds, leurs ennemis ne comptent pas',
        () async {
      final game = await started();
      game
        ..fight(MapNodeType.elite)
        ..clear();
      expect((game.state.stats.elites, game.state.stats.enemies), (1, 0));
      game
        ..fight(MapNodeType.boss)
        ..clear();
      expect((game.state.stats.bosses, game.state.stats.enemies), (1, 0));
    });

    test('un invoqué ne rapporte aucun point', () async {
      final game = await started();
      game.fight(MapNodeType.combat);
      final foes = game.combat.currentState.enemies.length +
          game.combat.currentState.pendingEnemies.length;
      game.combat.updateState(
        game.combat.currentState.copyWith(
          enemies: [
            ...game.combat.currentState.enemies,
            CombatController.scaledEnemy(
              _shade('bois'),
              families: _rules.families,
            ).copyWith(summonerId: game.enemy.id),
          ],
        ),
      );

      game.clear();

      expect(game.state.stats.enemies, foes);
    });

    test('un ennemi en plusieurs parties, ou qui se relève, ne compte qu une '
        'fois', () async {
      final hydra = resolveSummons([
        for (final json in hydraJson(boss: false)) EnemyData.fromJson(json),
      ]).enemies.last;
      final riser = EnemyData.fromJson({
        'id': 'relevant',
        'maxHp': 20,
        'baseDamage': 1,
        'spritePath': 'x.png',
        'shadowPath': 'x_shadow.png',
        'intents': [
          {'effects': [blowJson(1)]},
        ],
        'collapse': {
          'afterTurns': 2,
          'share': 50,
          'pieces': [
            for (final id in ['gauche', 'milieu'])
              {
                'enemyId': id,
                'armor': 1,
                'broken_fr': 'Brisé',
                'broken_en': 'Broken',
              },
          ],
          'rise_fr': 'Debout',
          'rise_en': 'Up',
          'defeat_fr': 'Vaincu',
          'defeat_en': 'Defeated',
        },
      }).withEntrants(hydra.entrants);

      for (final (i, species) in [hydra, riser].indexed) {
        final game = await started();
        game.fight(MapNodeType.combat);
        final (:enemies, :bearers) = CombatController.opened([
          CombatController.scaledEnemy(species, families: _rules.families),
        ]);
        game.combat.updateState(
          game.combat.currentState.copyWith(
            enemies: enemies,
            pendingEnemies: const [],
            divided: bearers,
          ),
        );
        expect(game.combat.currentState.enemies, hasLength([3, 1][i]));

        game.clear();

        expect(game.state.stats.enemies, 1, reason: species.id);
      }
    });

    test('le boss final n est pas compté parmi les boss', () async {
      final game = await _inFinale();
      game
        ..fight(MapNodeType.boss)
        ..playCard();
      expect(game.state.stats.bosses, 0);
      final lines = {
        for (final line in game.state.score!.lines) line.source: line.count,
      };
      expect(lines[ScoreSource.finalBoss], 1);
      expect(lines[ScoreSource.boss], 0);
    });

    test('la première boucle ne paie pas de boucle osée', () async {
      for (final loops in [1, 2, 3]) {
        final game = await _inFinale(loops: loops);
        game
          ..fight(MapNodeType.boss)
          ..playCard();
        expect(
          game.state.score!.lines
              .singleWhere((l) => l.source == ScoreSource.loop)
              .total,
          (loops - 1) * 700,
        );
      }
    });

    test('les PV payés pour une carte ne sont pas des dégâts subis', () async {
      final game = await started();
      game.fight(MapNodeType.combat);

      game.run.consumeResource(hp: 12);
      expect(game.state.stats.damageTaken, 0);
      game.run
        ..updateHeroStats((s) => s.copyWith(armure: 3))
        ..takeDamage(10);
      expect(game.state.stats.damageTaken, 7);
    });

    test('le Poison, une marque et une dette sont des dégâts subis ; un '
        'événement, non', () async {
      final game = await started();
      game.fight(MapNodeType.combat);
      game.run
        ..addStatus(EffectResolver.createStatus('poison', 4, 2)!)
        ..strikeOwnStatuses()
        ..strikeDebt(5)
        ..addStatus(EffectResolver.createStatus('mark', 6, 0)!)
        ..strikeNextMark();
      expect(game.state.stats.damageTaken, 15);

      final before = game.state.heroStats.currentPv;
      final event = game.container.read(eventProvider.notifier);
      event.selectChoice(
        EventChoice(
          textEn: 'Bleed',
          textFr: 'Saigner',
          actions: [EventAction(type: 'take_damage', value: 20)],
        ),
        const [],
      );
      expect(game.state.heroStats.currentPv, before - 20);
      expect(game.state.stats.damageTaken, 15);
    });

    test('les dégâts infligés : PV et Armure ôtés, sans l excédent, statuts '
        'compris', () async {
      final game = await _inFinale();
      game.fight(MapNodeType.boss, hp: 60);
      game.change((s) => s.copyWith(armure: 4));

      // Deux coups de 10, dont 4 d'Armure.
      game.playCard();
      expect(game.combat.currentState.damageDealt, 20);
      expect(game.combat.currentState.biggestHit, 10);

      // L'Armure que la phase ennemie fait tomber n'est pas un dégât.
      game
        ..change((s) => s.copyWith(armure: 9))
        ..change(
          (s) => s.addStatus(EffectResolver.createStatus('poison', 30, 9)!),
        );
      runEnemyPhase(game.combat);
      expect(game.combat.currentState.damageDealt, 50);
      expect(game.combat.currentState.biggestHit, 30);
      game.combat.endEnemyTurn();

      // Il reste 14 PV : le reste du coup est perdu.
      game.clear();
      final stats = game.state.stats;
      expect((stats.damageDealt, stats.biggestHit), (64, 30));
      expect((stats.turns, stats.cardsPlayed), (2, 1));
    });

    test('l or gagné ne perd pas les achats', () async {
      final game = await started();
      game.container.read(inventoryProvider.notifier)
        ..gainGold(30)
        ..spendGold(60);
      expect(game.state.stats.goldGained, 30);
    });

    // M161 : l'or rendu par un sac était déjà celui du héros.
    test('l or repris à un voleur n est pas un or gagné', () async {
      final game = await started();
      game.fight(MapNodeType.combat);
      final before = game.container.read(inventoryProvider).gold;
      void robWith(List<CardEffect> effects) => game.combat
        ..updateEnemy(
          game.enemy.copyWith(
            data: game.enemy.data.withTraits(const [SackTrait()]),
            currentIntent: EnemyIntent([
              EnemyEffect(effects.first, EnemyEffectTarget.hero),
              for (final effect in effects.skip(1))
                EnemyEffect(effect, EnemyEffectTarget.self),
            ]),
          ),
        )
        ..resolveEnemyIntent(game.enemy.id);

      robWith(const [CardEffect(type: 'steal_gold', value: 20)]);
      robWith(const [
        CardEffect(type: 'damage', value: 1),
        CardEffect(type: 'burst_sack', value: 0),
      ]);
      expect(game.container.read(inventoryProvider).gold, before - 10);
      robWith(const [CardEffect(type: 'steal_gold', value: 4)]);
      game.clear();

      expect(game.container.read(inventoryProvider).gold, before - 10);
      expect(game.state.stats.goldGained, 0);
    });

    test('le temps de jeu se sauve, reprend, et se fige à la victoire',
        () async {
      final game = await _inFinale();
      game.clock.time = const Duration(minutes: 3);
      game.container.read(checkpointProvider.notifier).bump();
      await _settle();
      // Un combat quitté : ce temps-là se rejoue.
      game.clock.time = const Duration(minutes: 30);

      final again = await _open();
      await SaveService.load(again.container.read);
      again.clock.time = const Duration(minutes: 2);
      again
        ..fight(MapNodeType.boss)
        ..clear();
      again.clock.time = const Duration(hours: 1);

      expect(again.state.stats.playTime, const Duration(minutes: 5));
      expect(again.run.timedState.stats.playTime, const Duration(minutes: 5));
    });

    test('recharger dans la même application ne compte que le temps sauvé',
        () async {
      final game = await _inFinale();
      game.clock.time = const Duration(minutes: 3);
      game.container.read(checkpointProvider.notifier).bump();
      await _settle();
      game.clock.time = const Duration(minutes: 30);

      await SaveService.load(game.container.read);
      expect(
        game.run.timedState.stats.playTime,
        const Duration(minutes: 3),
      );

      game.clock.time = const Duration(minutes: 30);
      game.run.startNewRun(_paladin);
      expect(game.run.timedState.stats.playTime, Duration.zero);
    });

    test('le temps passé en arrière-plan ne compte pas', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(runClockLifecycleProvider);
      final clock = container.read(runClockProvider);
      void pass(List<AppLifecycleState> states) =>
          states.forEach(TestWidgetsFlutterBinding
              .instance.handleAppLifecycleStateChanged);
      const wait = Duration(milliseconds: 20);

      pass(const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      final left = clock.elapsed;
      await Future<void>.delayed(wait);
      expect(clock.elapsed, left);

      pass(const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await Future<void>.delayed(wait);
      expect(clock.elapsed, greaterThan(left));
    });
  });
}
