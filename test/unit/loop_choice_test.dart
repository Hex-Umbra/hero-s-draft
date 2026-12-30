import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/checkpoint_controller.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/biome_rules.dart';
import 'package:roguelike_card_game/game/systems/portal_forecast.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'shipped_data.dart';

/// Le choix de fin de boucle et sa sauvegarde (biomes, vague 6, W8, W9, W11).
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];

EncounterRulesData _rules({required bool withFinale}) =>
    EncounterRulesData.fromJson({
      ...shippedEncounterRulesJson(
        loop: {'order': _order},
        finale: withFinale
            ? {
                'location': 'vide',
                'levelBonus': 2,
                'summitNodes': 1,
                'promotionCap': 5,
                'score': {
                  'finalBoss': 1000,
                  'loop': 1000,
                  'boss': 100,
                  'elite': 25,
                  'enemy': 5,
                },
              }
            : null,
      ),
      'levels': {
        'places': [1, 2, 2, 3, 3],
        'perLoop': 1,
      },
    });

/// Un coup assez grand pour que son arrondi ne pèse pas sur la hausse annoncée.
const _blow = 10000;

EnemyData _boss(String location) => EnemyData(
      id: 'boss_$location',
      maxHp: 73,
      baseDamage: 0,
      spritePath: 'x.png',
      boss: location,
      intents: [attackIntent(_blow)],
    );

GameDataRegistry _registry({bool withFinale = true}) {
  final places = [..._order, if (withFinale) 'vide'];
  return GameDataRegistry(
    enemies: [for (final id in places) _boss(id)],
    heroes: const [],
    cards: const [],
    events: const [],
    passives: const [],
    relics: const [_relic],
    forgeUpgrades: const [],
    encounterRules: _rules(withFinale: withFinale),
    locations: LocationCatalog.fromAssetKeys([
      for (final id in places) 'assets/data/locations/$id/combat.png',
    ]),
  );
}

const _paladin = HeroData(
  id: 'paladin',
  nameEn: 'Paladin',
  classCard: 'paladin.png',
  maxHp: 100,
  maxMana: 3,
);

const _relic = RelicData(
  id: 'iron_talisman',
  nameFr: 'Talisman',
  nameEn: 'Talisman',
  trigger: RelicTrigger.startOfCombat,
  effectType: 'gain_armor',
  value: 1,
  rarity: RelicRarity.common,
  emoji: 'x',
);

/// Un conteneur chargé, sauvegarde automatique et journal compris.
Future<ProviderContainer> _container({
  bool withFinale = true,
  int seed = 1,
  MemoryJournalSink? sink,
}) async {
  final registry = _registry(withFinale: withFinale);
  final container = journalContainer(sink: sink, overrides: [
    gameDataLoaderProvider.overrideWith((ref) async => registry),
    encounterRulesProvider.overrideWithValue(registry.encounterRules!),
    xpCurveProvider.overrideWithValue(_curve),
    biomeRandomProvider.overrideWithValue(Random(seed)),
  ]);
  await container.read(gameDataLoaderProvider.future);
  container.read(autosaveOrchestratorProvider);
  return container;
}

const _curve = XpCurveData([100], rewardAt: _flatReward);

double _flatReward(int act) => 1;

RunState _run(ProviderContainer container) => container.read(runProvider);

/// Laisse finir les sauvegardes parties.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

/// Une run au boss de l'acte [act], entrée sur son nœud et sauvée là.
Future<ProviderContainer> _atBoss(
  int act, {
  bool withFinale = true,
  int seed = 1,
  MemoryJournalSink? sink,
  bool debug = false,
}) async {
  final container =
      await _container(withFinale: withFinale, seed: seed, sink: sink);
  if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
  final run = container.read(runProvider.notifier)..startNewRun(_paladin);
  while (_run(container).act < act) {
    run.advanceToNextWorld();
  }
  container.read(runJournalProvider.notifier).openRun();
  run.travelToNode(
    _run(container)
        .mapNodes
        .firstWhere((n) => n.bossRewardType == BossRewardType.improvedRelic)
        .id,
  );
  container.read(checkpointProvider.notifier).bump();
  await _settle();
  return container;
}

/// Prend la récompense du boss, [xp] et 40 d'or, sans quitter le combat.
void _collect(ProviderContainer container, {int xp = 1}) {
  container.read(rewardProvider.notifier)
    ..handleVictory(
      defeatedEnemies: [
        CombatController.scaledEnemy(
          _boss('fosse'),
          families: container.read(encounterRulesProvider).families,
          xpReward: xp,
          goldReward: 40,
        ),
      ],
      currentNode: _run(container)
          .mapNodes
          .firstWhere((n) => n.id == _run(container).currentNodeId),
      allRelics: const [_relic],
      allCards: const [],
      luck: 0,
      act: _run(container).act,
    )
    ..collectRelic()
    ..collectGoldAndXp();
}

/// Quitte le combat gagné, comme l'écran de combat.
void _leave(ProviderContainer container) {
  container.read(runProvider.notifier)
    ..nextLevel()
    ..completeCurrentNode();
}

/// Une run devant le choix, sa sauvegarde faite.
Future<ProviderContainer> _atChoice({
  int act = 5,
  int seed = 1,
  int xp = 1,
  MemoryJournalSink? sink,
  bool debug = false,
}) async {
  final container = await _atBoss(act, seed: seed, sink: sink, debug: debug);
  _collect(container, xp: xp);
  _leave(container);
  await _settle();
  return container;
}

/// Le jeu fermé puis rouvert : la sauvegarde du disque, dans un conteneur neuf
/// aux tirages [seed].
Future<ProviderContainer> _reopen({int seed = 99}) async {
  final container = await _container(seed: seed);
  expect((await SaveService.load(container.read)).success, isTrue);
  return container;
}

Future<Map<String, dynamic>> _disk() async =>
    jsonDecode((await SharedPreferences.getInstance()).getString('run_save')!)
        as Map<String, dynamic>;

/// Le boss de la finale tel que le combat l'ouvre pour la run de [container].
EnemyInstance _finalBoss(ProviderContainer container) {
  final run = _run(container);
  final node = run.mapNodes.singleWhere((n) => n.type == MapNodeType.boss);
  final combat = container.read(combatProvider.notifier)
    ..initializeCombat(
      run.currentLevel,
      node.type,
      container.read(gameDataLoaderProvider).requireValue.enemies,
      act: run.act,
      bossId: node.bossId,
      location: run.biome,
    );
  return combat.currentState.enemies.single;
}

int _blowOf(EnemyInstance boss) =>
    boss.effectiveIntent!.effects.single.effect.value;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('la naissance du choix (W8)', () {
    test('le boss de la dernière place ouvre un choix, pas un acte', () async {
      for (final act in [5, 10]) {
        final container = await _atBoss(act);
        final before = _run(container);

        _collect(container);
        _leave(container);

        final run = _run(container);
        expect(run.nextLoopOrder, unorderedEquals(_order));
        expect(run.nextLoopOrder!.first, isNot(run.biomeOrder.last));
        expect(run.awaitsLoopChoice, isTrue);
        expect((run.act, run.biome), (act, before.biome));
        expect(run.biomeOrder, before.biomeOrder);
        expect(run.currentNodeId, before.currentNodeId);
      }
    });

    test('un boss d une autre place ouvre l acte suivant', () async {
      for (final act in [1, 4, 6]) {
        final container = await _atBoss(act);

        _leave(container);

        expect(_run(container).act, act + 1);
        expect(_run(container).nextLoopOrder, isNull);
      }
    });

    test('sans finale, il ouvre l acte suivant', () async {
      final container = await _atBoss(5, withFinale: false);

      _leave(container);

      expect(_run(container).act, 6);
      expect(_run(container).nextLoopOrder, isNull);
    });

    test('le même nœud résolu deux fois ne retire pas l ordre', () async {
      for (var seed = 0; seed < 5; seed++) {
        final container = await _atChoice(seed: seed);
        final announced = _run(container).nextLoopOrder;

        container.read(runProvider.notifier).completeCurrentNode();

        expect(_run(container).nextLoopOrder, announced);
      }
    });

    test('au debug, l acte suivant est celui du choix annoncé', () async {
      final sink = MemoryJournalSink();
      final container = await _atChoice(sink: sink, debug: true);
      final announced = _run(container).nextLoopOrder;

      DebugActions.advanceToNextAct(container.read);

      expect(_run(container).act, 6);
      expect(_run(container).biomeOrder, announced);
    });

    test('quitter le choix pour un autre acte ne le clôt pas deux fois',
        () async {
      final sink = MemoryJournalSink();
      final container = await _atChoice(sink: sink);

      container.read(runProvider.notifier).goToAct(3);

      expect(sink.events.where((e) => e['type'] == 'act_end'), hasLength(1));
      expect(_run(container).awaitsLoopChoice, isFalse);
    });
  });

  group('la sauvegarde du choix', () {
    test('une partie écrite sans la clé du choix n en a pas', () async {
      final container = await _atChoice();
      final json = _run(container).toJson()..remove('nextLoopOrder');

      final (run, _) = RunState.fromJsonWithReport(json);

      expect(run.awaitsLoopChoice, isFalse);
    });

    test('la récompense et le choix sont dans la même sauvegarde', () async {
      final container = await _atBoss(5);
      final gold = container.read(inventoryProvider).gold;
      final saved = await _disk();

      // La récompense prise, le combat pas encore quitté : fermer ici rejoue le
      // boss, sans rien garder de la récompense.
      _collect(container);
      await _settle();
      expect(await _disk(), saved);
      expect((saved['run'] as Map)['nextLoopOrder'], isNull);

      _leave(container);
      await _settle();
      final written = await _disk();
      expect(
        (written['run'] as Map)['nextLoopOrder'],
        _run(container).nextLoopOrder,
      );

      final reopened = await _reopen();
      expect(reopened.read(inventoryProvider).gold, gold + 40);
      expect(
        [for (final r in reopened.read(inventoryProvider).relics) r.id],
        [for (final r in container.read(inventoryProvider).relics) r.id],
      );
      expect(_run(reopened).heroStats.xp, _run(container).heroStats.xp);
      expect(
        _run(reopened)
            .mapNodes
            .singleWhere((n) => n.id == _run(reopened).currentNodeId)
            .isCompleted,
        isTrue,
      );
    });

    test('fermée avant la sortie du combat, la partie retrouve le boss',
        () async {
      final container = await _atBoss(5);
      _collect(container);
      await _settle();

      final reopened = await _reopen();

      final run = _run(reopened);
      expect(run.nextLoopOrder, isNull);
      expect(run.currentNodeType, MapNodeType.boss);
      expect(
        run.mapNodes.singleWhere((n) => n.id == run.currentNodeId).isCompleted,
        isFalse,
      );
      expect(reopened.read(inventoryProvider).relics, isEmpty);
    });

    test('une partie reprise devant le choix retrouve le même lieu', () async {
      for (var seed = 0; seed < 5; seed++) {
        final kept = await _atChoice(seed: seed);

        // Fermée deux fois de suite, à d'autres tirages.
        await _reopen(seed: seed + 50);
        final reopened = await _reopen(seed: seed + 100);

        final announced = _run(kept).nextLoopOrder;
        expect(_run(reopened).nextLoopOrder, announced);
        reopened.read(runProvider.notifier).continueLoop();
        expect(_run(reopened).biomeOrder, announced);
        expect(_run(reopened).biome, announced!.first);
      }
    });

    test('fermée juste après un choix, la partie rouvre sur l acte choisi',
        () async {
      for (final enters in [false, true]) {
        final container = await _atChoice();
        _choose(container, enters: enters);
        await _settle();

        final reopened = await _reopen();

        final run = _run(reopened);
        expect((run.act, run.biome), (6, _run(container).biome));
        expect(run.biomeOrder, _run(container).biomeOrder);
        expect(run.nextLoopOrder, isNull);
        expect(run.currentNodeId, isNull);
        expect(
          [for (final node in run.mapNodes) node.toJson()],
          [for (final node in _run(container).mapNodes) node.toJson()],
        );
      }
    });

    test('un niveau gagné contre ce boss attend avec le choix, puis après lui',
        () async {
      for (final enters in [false, true]) {
        await _atChoice(xp: _curve.thresholdFor(5));
        final reopened = await _reopen();
        expect(_run(reopened).pendingDrafts, 1);
        expect(_run(reopened).nextLoopOrder, isNotNull);

        _choose(reopened, enters: enters);
        expect(_run(reopened).act, 6);
        expect(_run(reopened).pendingDrafts, 1);

        reopened.read(runProvider.notifier).decrementPendingDrafts();
        await _settle();
        final after = await _reopen();
        expect((_run(after).act, _run(after).pendingDrafts), (6, 0));
        expect(_run(after).biome, _run(reopened).biome);
      }
    });
  });

  group('les deux ouvertures (W9)', () {
    test('continuer suit l ordre annoncé, celui que la boucle aurait eu',
        () async {
      for (var seed = 0; seed < 10; seed++) {
        final container = await _atChoice(seed: seed);
        final announced = _run(container).nextLoopOrder!;
        expect(
          announced,
          BiomeRules.orderOf(
            2,
            _rules(withFinale: true).loop,
            previousLast: _order.last,
            random: Random(seed),
          ),
        );

        container.read(runProvider.notifier).continueLoop();

        final run = _run(container);
        expect((run.act, run.biome), (6, announced.first));
        expect(run.biomeOrder, announced);
        expect(run.actAnnounced, isFalse);
        final bosses =
            run.mapNodes.where((n) => n.type == MapNodeType.boss).toList();
        expect(bosses, hasLength(3));
        expect({for (final n in bosses) n.bossId}, {'boss_${announced.first}'});

        container.read(runProvider.notifier).advanceToNextWorld();
        expect(_run(container).biome, announced[1]);
      }
    });

    test('entrer garde l ordre de la boucle accomplie', () async {
      for (final act in [5, 10]) {
        final container = await _atChoice(act: act);
        final completed = _run(container).biomeOrder;

        container.read(runProvider.notifier).enterFinale();

        final run = _run(container);
        expect((run.act, run.biome), (act + 1, 'vide'));
        expect(run.biomeOrder, completed);
        expect(run.actAnnounced, isFalse);
        expect(run.currentNodeId, isNull);
        final summit =
            run.mapNodes.singleWhere((n) => n.type == MapNodeType.boss);
        expect(summit.bossId, 'boss_vide');
      }
    });

    test('chaque ouverture est une seule écriture', () async {
      for (final enters in [false, true]) {
        final container = await _atChoice();
        final written = <RunState>[];
        container.listen(runProvider, (_, run) => written.add(run));

        _choose(container, enters: enters);

        expect(written.single.act, 6);
        expect(written.single.nextLoopOrder, isNull);
      }
    });

    test('choisir deux fois n ouvre qu un acte', () async {
      for (final first in [false, true]) {
        for (final second in [false, true]) {
          final container = await _atChoice();
          _choose(container, enters: first);
          final opened = _run(container);
          final checkpoints = container.read(checkpointProvider);

          _choose(container, enters: second);

          expect(_run(container), same(opened));
          expect(container.read(checkpointProvider), checkpoints);
        }
      }
    });

    test('sans choix en attente, les deux ne font rien', () async {
      final container = await _atBoss(5);
      final before = _run(container);

      _choose(container, enters: false);
      _choose(container, enters: true);

      expect(_run(container), same(before));
    });

    test('le journal clôt l acte une fois, choix et reprise compris', () async {
      final sink = MemoryJournalSink();
      final container = await _atChoice(sink: sink);
      Iterable<Object?> ended(MemoryJournalSink sink) => [
            for (final e in sink.events)
              if (e['type'] == 'act_end') e['act'],
          ];
      expect(ended(sink), [5]);

      container.read(runProvider.notifier).enterFinale();
      expect(ended(sink), [5]);

      await _atChoice();
      final resumedSink = MemoryJournalSink();
      final resumed = await _container(sink: resumedSink);
      await SaveService.load(resumed.read);
      resumed.read(runProvider.notifier).continueLoop();
      expect(ended(resumedSink), isEmpty);
    });
  });

  group('les chiffres des plaques (W11)', () {
    test('les chiffres annoncés sont ceux du combat qui suit', () async {
      for (final act in [5, 10]) {
        final container = await _atChoice(act: act);
        final forecast = PortalForecast.of(
          container.read(gameDataLoaderProvider).requireValue,
          act: act,
          finalBossClass: _run(container).finalBossClass,
        )!;

        container.read(runProvider.notifier).enterFinale();
        final now = _finalBoss(container);
        final floors = {
          for (final node in _run(container).mapNodes) node.floor,
        };

        final later = await _atChoice(act: act + _order.length);
        later.read(runProvider.notifier).enterFinale();
        final next = _finalBoss(later);

        expect(forecast.bossHp, now.stats.maxPv);
        expect(forecast.bossHpNextLoop, next.stats.maxPv);
        expect(
          forecast.blowRisePercent,
          ((_blowOf(next) / _blowOf(now) - 1) * 100).round(),
        );
        expect(forecast.floors, floors.length);
      }
    });

    test('sans finale, rien à annoncer', () {
      expect(
        PortalForecast.of(
          _registry(withFinale: false),
          act: 5,
          finalBossClass: null,
        ),
        isNull,
      );
    });
  });
}

void _choose(ProviderContainer container, {required bool enters}) {
  final run = container.read(runProvider.notifier);
  enters ? run.enterFinale() : run.continueLoop();
}
