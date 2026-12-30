import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/final_boss_memory_controller.dart';
import 'package:roguelike_card_game/game/controllers/game_ready_provider.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_location_providers.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/portal_forecast.dart';
import 'package:roguelike_card_game/models/act_stage.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_dialogues.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/taken_hero.dart';
import 'package:roguelike_card_game/models/final_boss_memory.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/final_boss_memory_service.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'shipped_data.dart';

/// Le héros vainqueur devient le boss final des runs suivantes (biomes, vague 7,
/// M112, M171), sur un registre à quatre boss de la finale.
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];
const _classes = ['paladin', 'mage', 'berserker'];

final EncounterRulesData _rules = EncounterRulesData.fromJson(
  shippedEncounterRulesJson(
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
);

EnemyData _boss(String id, String location, {int maxHp = 50, String? heirOf}) =>
    EnemyData(
      id: id,
      maxHp: maxHp,
      baseDamage: 0,
      spritePath: 'x.png',
      boss: location,
      heirOf: heirOf,
      taken: heirOf == null
          ? null
          : const TakenHero(path: 'pris.png', threads: []),
      intents: [attackIntent(1)],
    );

/// Les PV disent quel boss une plaque annonce.
final GameDataRegistry _registry = GameDataRegistry(
  enemies: [
    for (final id in _order) _boss('boss_$id', id),
    for (final (i, id) in _classes.indexed)
      _boss('ancien_$id', 'vide', maxHp: 200 + 100 * i, heirOf: id),
    _boss('premier', 'vide'),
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

const _mage = HeroData(id: 'mage', classCard: 'x.png', maxHp: 100, maxMana: 9);

/// Une mémoire lente à lire.
class _SlowMemory extends FinalBossMemoryNotifier {
  @override
  Future<void> hydrate() async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await super.hydrate();
  }
}

ProviderContainer _container([List<Override> overrides = const []]) =>
    journalContainer(overrides: [
      gameDataLoaderProvider.overrideWith((ref) async => _registry),
      encounterRulesProvider.overrideWithValue(_rules),
      shippedChargeOverride(),
      ...overrides,
    ]);

/// Le jeu prêt, sa mémoire celle que garde le disque.
Future<ProviderContainer> _open([List<Override> overrides = const []]) async {
  final container = _container(overrides);
  await container.read(gameReadyProvider.future);
  return container;
}

RunState _run(ProviderContainer container) => container.read(runProvider);

void _start(ProviderContainer container) =>
    container.read(runProvider.notifier).startNewRun(_mage);

/// Devant le choix de fin de boucle.
void _toChoice(ProviderContainer container) {
  final run = container.read(runProvider.notifier);
  while (_run(container).act < _order.length) {
    run.advanceToNextWorld();
  }
  run
    ..travelToNode(_summit(container).id)
    ..completeCurrentNode();
}

MapNode _summit(ProviderContainer container) =>
    _run(container).mapNodes.firstWhere((n) => n.type == MapNodeType.boss);

/// Le combat du boss de la finale, ouvert depuis le choix, comme l'écran l'ouvre.
CombatController _fight(ProviderContainer container) {
  container.read(runProvider.notifier)
    ..enterFinale()
    ..travelToNode(_summit(container).id);
  return _openFight(container);
}

CombatController _openFight(ProviderContainer container) {
  final run = _run(container);
  return container.read(combatProvider.notifier)
    ..startPlayerCombat()
    ..initializeCombat(
      1,
      MapNodeType.boss,
      _registry.enemies,
      act: run.act,
      bossId: run.currentNodeBossId,
      location: run.biome,
    );
}

String _facing(CombatController combat) =>
    combat.currentState.enemies.single.data.id;

Future<void> _remember(FinalBossMemory memory) =>
    FinalBossMemoryService.save(memory);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('une run née après une victoire affronte l héritier de ce vainqueur, '
      'jusqu à sa fin (M112, M171)', () async {
    for (final victor in _classes) {
      await _remember(FinalBossMemory(lastVictor: victor));
      final container = await _open();
      _start(container);
      _toChoice(container);
      container.read(runProvider.notifier).continueLoop();
      while (!_run(container).awaitsLoopChoice) {
        container.read(runProvider.notifier)
          ..travelToNode(_summit(container).id)
          ..completeCurrentNode();
      }

      expect(_facing(_fight(container)), 'ancien_$victor');
    }
  });

  test('la victoire donne sa classe à la run suivante, pas à celle qui finit',
      () async {
    await _remember(const FinalBossMemory(lastVictor: 'paladin'));
    final container = await _open();
    _start(container);
    _toChoice(container);
    final combat = _fight(container);
    combat.winCombat(combat.currentState);

    // Le livre d'une run gagnée nomme le vaincu, la mémoire déjà réécrite.
    expect(container.read(finalBossMemoryProvider).lastVictor, 'mage');
    expect(_registry.finalBossOf(_run(container).finalBossClass)!.id,
        'ancien_paladin');

    _start(container);
    expect(_run(container).finalBossClass, 'mage');
  });

  test('la carte, le combat, la plaque et les scores nomment le même boss',
      () async {
    for (final (victor, id) in const [
      ('berserker', 'ancien_berserker'),
      (null, 'premier'),
    ]) {
      await _remember(FinalBossMemory(lastVictor: victor));
      final container = await _open();
      _start(container);
      _toChoice(container);
      final plaque = PortalForecast.of(
        _registry,
        act: _run(container).act,
        finalBossClass: _run(container).finalBossClass,
      )!;
      final combat = _fight(container);

      expect(_facing(combat), id);
      expect(
        combat.currentState.enemies.single.stats.maxPv,
        plaque.bossHp,
      );
      expect(_run(container).mapNodes.map((node) => node.bossId).nonNulls,
          [id]);
      expect(container.read(currentBossIdsProvider), [id]);
      expect(_registry.finalBossOf(_run(container).finalBossClass)!.id, id);
    }
  });

  test('une partie reprise garde son boss, même si la mémoire a changé '
      'entre-temps', () async {
    await _remember(const FinalBossMemory(lastVictor: 'paladin'));
    final first = await _open();
    _start(first);
    _toChoice(first);
    await SaveService.save(first.read);

    await _remember(const FinalBossMemory(lastVictor: 'berserker'));
    final later = await _open();
    expect((await SaveService.load(later.read)).success, isTrue);
    expect(_facing(_fight(later)), 'ancien_paladin');
  });

  test('une partie sans boss écrit, ou d une classe inconnue, affronte le '
      'Premier Héros', () async {
    await _remember(const FinalBossMemory(lastVictor: 'paladin'));
    for (final (edit, reason) in <(void Function(Map<String, dynamic>), String)>[
      ((json) => json.remove('finalBossClass'), 'sans la clé'),
      ((json) => json['finalBossClass'] = 'barde', 'classe inconnue'),
    ]) {
      final container = await _open();
      _start(container);
      _toChoice(container);
      final json = _run(container).toJson();
      edit(json);
      container
          .read(runProvider.notifier)
          .hydrate(RunState.fromJsonWithReport(json).$1);

      expect(_facing(_fight(container)), 'premier', reason: reason);
    }
  });

  test('un combat sans boss nommé ne tire jamais un héros vainqueur', () {
    for (var draw = 0; draw < 40; draw++) {
      final encounter = EncounterSystem.compose(
        rules: _rules,
        pool: _registry.enemies,
        stage: const ActStage.finale(
          act: 6,
          loop: 1,
          level: 5,
          promotionCap: 5,
        ),
        isBoss: true,
        location: 'vide',
      );
      expect(encounter.enemies.single.data.id, 'premier');
    }
  });

  test('une run lancée dès que le jeu est prêt, la mémoire lente à lire, '
      'affronte le bon boss', () async {
    await _remember(const FinalBossMemory(lastVictor: 'mage'));
    final container =
        await _open([finalBossMemoryProvider.overrideWith(_SlowMemory.new)]);
    _start(container);

    expect(_run(container).finalBossClass, 'mage');
  });

  group('le menu de debug (M179)', () {
    const past = FinalBossMemory(defeats: 1, lastVictor: 'berserker');

    Future<ProviderContainer> debugRun({bool debug = true}) async {
      await _remember(past);
      final container = await _open();
      if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
      _start(container);
      return container;
    }

    test('choisir le boss final change la carte et le combat, et n écrit pas la '
        'mémoire', () async {
      for (final inFinale in [false, true]) {
        for (final (heroClass, id) in const [
          ('paladin', 'ancien_paladin'),
          (null, 'premier'),
        ]) {
          final container = await debugRun();
          expect(_run(container).finalBossClass, 'berserker');
          if (inFinale) DebugActions.enterFinale(container.read);
          DebugActions.chooseFinalBoss(container.read, heroClass);
          DebugActions.faceFinalBoss(container.read);

          final reason = '$id, choisi ${inFinale ? 'dans' : 'avant'} le Vide';
          expect(container.read(currentBossIdsProvider), [id], reason: reason);
          expect(_summit(container).bossId, id, reason: reason);
          container
              .read(runProvider.notifier)
              .travelToNode(_summit(container).id);
          expect(_facing(_openFight(container)), id, reason: reason);
          container.read(finalBossMemoryProvider.notifier).enterFight();
          await pumpEventQueue();
          expect((await FinalBossMemoryService.load()).toJson(), past.toJson());
        }
      }
    });

    test('hors d une run debug, le boss final ne se choisit pas', () async {
      final container = await debugRun(debug: false);
      DebugActions.chooseFinalBoss(container.read, 'paladin');
      expect(_run(container).finalBossClass, 'berserker');
    });

    test('les scores montrent la classe demandée, sans changer la run',
        () async {
      final container = await debugRun();
      final won =
          DebugActions.scoredRun(container.read, heroClass: 'paladin')!;
      expect(won.heroClassId, 'paladin');
      expect(won.isWon, isTrue);
      expect(_run(container).heroClassId, 'mage');
      expect(_run(container).isWon, isFalse);
    });
  });

  group('un autre boss que celui de la mémoire', () {
    const past = FinalBossMemory(
      defeats: 2,
      returnHeard: true,
      fightOpen: true,
      lastVictor: 'berserker',
    );

    /// Une partie face au Premier Héros, la mémoire au nom du Berserker.
    Future<(ProviderContainer, CombatController)> facingAnother() async {
      final container = await _open();
      _start(container);
      _toChoice(container);
      await _remember(past);
      await container.read(finalBossMemoryProvider.notifier).hydrate();
      return (container, _fight(container));
    }

    test('il dit son premier dialogue, et mourir n y écrit rien', () async {
      final (container, combat) = await facingAnother();
      expect(_facing(combat), 'premier');
      expect(
        container.read(finalBossMemoryProvider.notifier).enterFight(),
        DialogueSituation.firstFight,
      );
      container.read(runProvider.notifier).takeDamage(999);
      await pumpEventQueue();

      expect(_run(container).isDead, isTrue);
      expect((await FinalBossMemoryService.load()).toJson(), past.toJson());
    });

    test('le vaincre écrit toujours', () async {
      final (container, combat) = await facingAnother();
      container.read(finalBossMemoryProvider.notifier).enterFight();
      combat.winCombat(combat.currentState);
      await pumpEventQueue();

      expect(
        (await FinalBossMemoryService.load()).toJson(),
        const FinalBossMemory(lastVictor: 'mage').toJson(),
      );
    });
  });
}
