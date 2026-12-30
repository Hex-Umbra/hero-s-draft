import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/final_boss_memory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/score_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_dialogues.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/final_boss_memory.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/final_boss_memory_service.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'shipped_data.dart';

/// La memoire du boss final (biomes, vague 6, W30, M151), et les raccourcis de
/// debug qui menent a lui (M154).
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];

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

final GameDataRegistry _registry = GameDataRegistry(
  enemies: [
    for (final id in [..._order, 'vide'])
      EnemyData(
        id: 'boss_$id',
        maxHp: 50,
        baseDamage: 0,
        spritePath: 'x.png',
        boss: id,
        intents: [attackIntent(1)],
      ),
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

const _card = CardData(
  id: 'deux_coups',
  cost: 1,
  type: CardType.attack,
  rarity: CardRarity.common,
  target: CardTarget.singleEnemy,
  effects: [CardEffect(type: 'damage', value: 10, hits: 2)],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('quel dialogue pour quel passe (M151)', () {
    for (final (name, memory, expected) in const [
      ('rien', FinalBossMemory(), DialogueSituation.firstFight),
      ('une defaite', FinalBossMemory(defeats: 1), DialogueSituation.firstReturn),
      (
        'une defaite, le retour entendu',
        FinalBossMemory(defeats: 1, returnHeard: true),
        DialogueSituation.secret,
      ),
      (
        'une victoire',
        FinalBossMemory(lastVictor: 'mage'),
        DialogueSituation.firstFight,
      ),
      (
        'une victoire puis une defaite',
        FinalBossMemory(lastVictor: 'mage', defeats: 1),
        DialogueSituation.firstReturn,
      ),
      (
        'un premier combat abandonne',
        FinalBossMemory(fightOpen: true),
        DialogueSituation.abandoned,
      ),
      (
        'un retour abandonne avant d etre entendu',
        FinalBossMemory(defeats: 2, fightOpen: true),
        DialogueSituation.abandoned,
      ),
      (
        'un combat abandonne apres le secret',
        FinalBossMemory(
          defeats: 2,
          lastVictor: 'mage',
          returnHeard: true,
          fightOpen: true,
        ),
        DialogueSituation.abandoned,
      ),
    ]) {
      test(name, () => expect(memory.greeting, expected));
    }

    test('l abandon ne fait pas passer pour entendu le premier retour', () {
      final back = const FinalBossMemory(defeats: 1, fightOpen: true).entered();
      expect(back.returnHeard, isFalse);
      expect(back.lost().greeting, DialogueSituation.firstReturn);
    });
  });

  /// Une run de la Mage, la memoire a l'ecoute.
  Future<ProviderContainer> open({bool debug = false}) async {
    final container = journalContainer(overrides: [
      gameDataLoaderProvider.overrideWith((ref) async => _registry),
      encounterRulesProvider.overrideWithValue(_rules),
      shippedChargeOverride(),
    ]);
    await container.read(gameDataLoaderProvider.future);
    await container.read(finalBossMemoryOrchestratorProvider.future);
    if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
    container.read(runProvider.notifier).startNewRun(_mage);
    return container;
  }

  /// La run devant le boss de la finale, son combat ouvert et note, le boss a
  /// [hp] PV.
  void fight(ProviderContainer container, {int hp = 15}) {
    final run = container.read(runProvider.notifier);
    while (run.currentState.act < _order.length) {
      run.advanceToNextWorld();
    }
    run
      ..travelToNode(
        run.currentState.mapNodes
            .firstWhere((n) => n.type == MapNodeType.boss)
            .id,
      )
      ..completeCurrentNode()
      ..enterFinale();
    final node = run.currentState.mapNodes
        .firstWhere((n) => n.type == MapNodeType.boss);
    run.travelToNode(node.id);
    final combat = container.read(combatProvider.notifier)
      ..startPlayerCombat()
      ..initializeCombat(
        1,
        MapNodeType.boss,
        _registry.enemies,
        act: run.currentState.act,
        bossId: node.bossId,
        location: run.currentState.biome,
      );
    expect(ScoreRules.endsRun(combat.currentState), isTrue);
    container.read(finalBossMemoryProvider.notifier).enterFight();
    final boss = combat.currentState.enemies.single;
    combat.updateEnemyStats(boss.id, boss.stats.copyWith(currentPv: hp));
  }

  /// Joue une carte sur le boss, dont la riposte tue.
  void playInto(ProviderContainer container) {
    final combat = container.read(combatProvider.notifier);
    final boss = combat.currentState.enemies.single;
    combat
      ..updateEnemy(
        boss.copyWith(
          data: boss.data.withTraits(const [
            RiposteTrait(100, [
              EnemyEffect(
                CardEffect(type: 'damage', value: 999),
                EnemyEffectTarget.hero,
              ),
            ]),
          ]),
        ),
      )
      ..selectEnemy(boss.id)
      ..applyPlayerCardPlay(CardInstance(data: _card));
  }

  FinalBossMemory memoryOf(ProviderContainer container) =>
      container.read(finalBossMemoryProvider);

  group('le combat ouvert', () {
    test('se note a l entree, et survit a la fermeture du jeu', () async {
      final container = await open();
      fight(container);
      expect(memoryOf(container).fightOpen, isTrue);
      await pumpEventQueue();

      expect(
        (await FinalBossMemoryService.load()).greeting,
        DialogueSituation.abandoned,
      );
    });

    test('se ferme a la mort, une defaite comptee', () async {
      final container = await open();
      fight(container, hp: 90);
      container.read(runProvider.notifier).takeDamage(999);

      expect(memoryOf(container).fightOpen, isFalse);
      expect(memoryOf(container).defeats, 1);
      expect(memoryOf(container).lastVictor, isNull);
    });

    test('se ferme a la mort pendant sa propre carte, une seule defaite',
        () async {
      final container = await open();
      fight(container, hp: 90);
      playInto(container);

      expect(container.read(runProvider).isDead, isTrue);
      expect(memoryOf(container).defeats, 1);
    });

    test('se ferme a la victoire, la classe retenue', () async {
      final container = await open();
      fight(container);
      final combat = container.read(combatProvider.notifier);
      combat.winCombat(combat.currentState);
      await pumpEventQueue();

      final read = await FinalBossMemoryService.load();
      expect(read.fightOpen, isFalse);
      expect(read.lastVictor, 'mage');
      expect(read.greeting, DialogueSituation.firstFight);
    });

    test('se ferme a une nouvelle run, sans rien compter', () async {
      final container = await open();
      fight(container);
      container.read(runProvider.notifier).startNewRun(_mage);

      expect(memoryOf(container).fightOpen, isFalse);
      expect(memoryOf(container).defeats, 0);
      expect(memoryOf(container).greeting, DialogueSituation.firstFight);
    });

    test('mourir ailleurs ne compte pas', () async {
      final container = await open();
      container.read(runProvider.notifier).takeDamage(999);
      expect(memoryOf(container).defeats, 0);
    });
  });

  test('chaque victoire rend une memoire neuve, meme gagnee par la meme classe '
      '(M169, M172)', () async {
    for (final victor in ['paladin', 'mage']) {
      await FinalBossMemoryService.save(
        FinalBossMemory(defeats: 3, returnHeard: true, lastVictor: victor),
      );
      final container = await open();
      fight(container);
      expect(memoryOf(container).greeting, DialogueSituation.abandoned);
      final combat = container.read(combatProvider.notifier);
      combat.winCombat(combat.currentState);
      await pumpEventQueue();

      expect(
        (await FinalBossMemoryService.load()).toJson(),
        const FinalBossMemory(lastVictor: 'mage').toJson(),
        reason: victor,
      );
    }
  });

  test('une memoire de la 0.7.6 avec un vainqueur donne son premier dialogue ; '
      'sans vainqueur, elle garde ses defaites', () {
    FinalBossMemory read(String? lastVictor, {required int victories}) =>
        FinalBossMemory.fromJson({
          'defeats': 2,
          'victories': victories,
          'returnHeard': true,
          'fightOpen': true,
          'lastVictor': lastVictor,
        });

    expect(
      read('mage', victories: 1).toJson(),
      const FinalBossMemory(lastVictor: 'mage').toJson(),
    );
    expect(
      read(null, victories: 0).toJson(),
      const FinalBossMemory(defeats: 2, returnHeard: true, fightOpen: true)
          .toJson(),
    );
  });

  test('a egalite, une victoire et aucune defaite (M142)', () async {
    final container = await open();
    fight(container);
    playInto(container);

    expect(container.read(runProvider).isDead, isTrue);
    expect(container.read(runProvider).isWon, isTrue);
    expect(memoryOf(container).defeats, 0);
    expect(memoryOf(container).lastVictor, 'mage');
    expect(memoryOf(container).greeting, DialogueSituation.firstFight);
  });

  group('une run de debug (M154)', () {
    test('n ecrit rien, ni entree, ni mort, ni victoire', () async {
      const past = FinalBossMemory(defeats: 1, fightOpen: true);
      await FinalBossMemoryService.save(past);
      final container = await open(debug: true);
      fight(container);
      final combat = container.read(combatProvider.notifier);
      combat.winCombat(combat.currentState);
      container.read(runProvider.notifier).takeDamage(999);
      await pumpEventQueue();

      expect(memoryOf(container).toJson(), past.toJson());
      expect((await FinalBossMemoryService.load()).toJson(), past.toJson());
    });

    test('dit le dialogue choisi, sinon celui du passe', () async {
      final container = await open(debug: true);
      final memory = container.read(finalBossMemoryProvider.notifier);
      expect(memory.enterFight(), DialogueSituation.firstFight);
      DebugActions.chooseDialogue(container.read, DialogueSituation.secret);
      expect(memory.enterFight(), DialogueSituation.secret);
      DebugActions.chooseDialogue(container.read, null);
      expect(memory.enterFight(), DialogueSituation.firstFight);
    });

    test('ouvre le choix, la finale, puis le repos devant son boss', () async {
      final container = await open(debug: true);
      RunState run() => container.read(runProvider);

      DebugActions.openLoopChoice(container.read);
      expect(run().awaitsLoopChoice, isTrue);
      DebugActions.faceFinalBoss(container.read);

      expect(run().biome, 'vide');
      expect(run().act, _order.length + 1);
      final here =
          run().mapNodes.firstWhere((n) => n.id == run().currentNodeId);
      final boss = run().mapNodes.firstWhere((n) => n.type == MapNodeType.boss);
      expect(here.connections, contains(boss.id));
      expect(boss.bossId, 'boss_vide');
    });

    test('montre un score sans gagner la run', () async {
      final container = await open(debug: true);
      expect(DebugActions.scoredRun(container.read)!.isWon, isTrue);
      expect(container.read(runProvider).isWon, isFalse);
    });
  });

  test('une run normale n a aucun de ces raccourcis', () async {
    final container = await open();
    DebugActions.openLoopChoice(container.read);
    DebugActions.enterFinale(container.read);
    DebugActions.faceFinalBoss(container.read);
    expect(container.read(runProvider).act, 1);
    expect(DebugActions.scoredRun(container.read), isNull);
  });

  test('une memoire illisible est une memoire vide', () async {
    for (final raw in ['pas du json', '[]', '{"defeats":"deux"}', '{}']) {
      SharedPreferences.setMockInitialValues({'final_boss_memory_v1': raw});
      final read = await FinalBossMemoryService.load();
      expect(read.toJson(), const FinalBossMemory().toJson(), reason: raw);
    }
  });
}
