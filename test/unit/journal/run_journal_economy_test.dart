import 'package:flame/extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/event_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/controllers/shop_controller.dart';
import 'package:roguelike_card_game/game/services/level_up_reward_service.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/event_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/level_up_reward_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/reward_rarity.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import '../boss_fixtures.dart';
import '../intent_fixtures.dart';
import 'journal_test_support.dart';
import '../xp_curve_fixtures.dart';

void main() {
  final goblin = EnemyData(
    id: 'goblin',
    nameEn: 'Goblin',
    nameFr: 'Gobelin',
    maxHp: 20,
    baseDamage: 5,
    spritePath: 'goblin.png',
    tier: 1,
    intents: [attackIntent(5), guardIntent(6)],
  );
  const paladin = HeroData(
    id: 'paladin',
    nameEn: 'Paladin',
    nameFr: 'Paladin',
    descriptionEn: 'A holy knight',
    descriptionFr: 'Un saint chevalier',
    classCard: 'paladin.png',
    maxHp: 100,
    maxMana: 3,
    luck: 0,
    mastery: 0,
  );
  const strike = CardData(
    id: 'strike',
    nameEn: 'Strike',
    nameFr: 'Frappe',
    cost: 1,
    type: CardType.attack,
    rarity: CardRarity.common,
    target: CardTarget.singleEnemy,
    effects: [],
  );
  const pool = [
    strike,
    CardData(
      id: 'defend',
      nameEn: 'Defend',
      nameFr: 'Défense',
      cost: 1,
      type: CardType.skill,
      rarity: CardRarity.common,
      target: CardTarget.self,
      effects: [],
    ),
    CardData(
      id: 'bash',
      nameEn: 'Bash',
      nameFr: 'Coup',
      cost: 2,
      type: CardType.attack,
      rarity: CardRarity.uncommon,
      target: CardTarget.singleEnemy,
      effects: [],
    ),
  ];
  const relic = RelicData(
    id: 'iron_talisman',
    trigger: RelicTrigger.startOfCombat,
    effectType: 'gain_armor',
    value: 2,
    rarity: RelicRarity.rare,
    emoji: '',
  );

  LevelUpRewardData reward(String id) => LevelUpRewardData(
        id: id,
        nameFr: id,
        nameEn: id,
        descriptionFr: id,
        descriptionEn: id,
        effect: RewardEffect.stat,
        stat: RewardStat.might,
        pool: RewardPool.draft,
      );

  group('RunJournal, la run et l acte', () {
    late MemoryJournalSink sink;
    late ProviderContainer container;
    late RunJournalController journal;
    late CombatController combat;
    late RunController run;

    setUp(() {
      sink = MemoryJournalSink();
      container = journalContainer(
        sink: sink,
        overrides: [
          xpCurveProvider.overrideWithValue(const XpCurveData([115, 200], rewardAt: flatReward)),
        ],
      );
      run = container.read(runProvider.notifier);
      run.startNewRun(paladin);
      journal = container.read(runJournalProvider.notifier);
      journal.openRun();
      combat = container.read(combatProvider.notifier);
    });

    List<Map<String, Object?>> ofType(String type) =>
        sink.events.where((e) => e['type'] == type).toList();

    List<String> types() => [for (final e in sink.events) e['type'] as String];

    Map<String, Object?> economy(String resource) =>
        ofType('economy').lastWhere((e) => e['resource'] == resource);

    /// Entre dans un nœud de la carte, retypé en [type].
    MapNode enterNode(MapNodeType type) {
      final node = run.currentState.mapNodes.first;
      node.type = type;
      run.travelToNode(node.id);
      return node;
    }

    void killAll() {
      while (combat.currentState.enemies.isNotEmpty) {
        for (final enemy in [...combat.currentState.enemies]) {
          combat.updateEnemyStats(
            enemy.id,
            enemy.stats.copyWith(currentPv: 0),
          );
        }
        combat.cleanDeadEnemies();
      }
    }

    void winAndLeave() {
      killAll();
      final node = run.currentState.mapNodes
          .firstWhere((n) => n.id == run.currentState.currentNodeId);
      final rewards = container.read(rewardProvider.notifier);
      rewards.handleVictory(
        defeatedEnemies: combat.currentState.defeatedEnemies,
        currentNode: node,
        allRelics: const [],
        allCards: const [],
        luck: 0,
        act: 1,
      );
      rewards.collectGoldAndXp();
      run.completeCurrentNode();
    }

    test('un gain et une depense d or ecrivent leur mouvement et le solde',
        () {
      enterNode(MapNodeType.shop);
      final inventory = container.read(inventoryProvider.notifier);

      inventory.gainGold(30);
      inventory.spendGold(20);

      final gold =
          ofType('economy').where((e) => e['resource'] == 'gold').toList();
      expect(gold, hasLength(2));
      expect(gold[0]['delta'], 30);
      expect(gold[0]['balance'], 80);
      expect(gold[1]['delta'], -20);
      expect(gold[1]['balance'], 60);
      expect(gold.every((e) => e['source'] == 'shop'), isTrue);
    });

    test('une carte ajoutee puis retiree ecrit le deck et sa taille', () {
      final deck = container.read(deckProvider.notifier);
      final card = CardInstance(data: strike);

      deck.addCardToMasterDeck(card);
      final added = economy('deck');
      deck.removeCardById(card.uniqueId);
      final removed = economy('deck');

      expect(added['added'], ['strike']);
      expect(added['removed'], isEmpty);
      expect(added['balance'], 1);
      expect(removed['added'], isEmpty);
      expect(removed['removed'], ['strike']);
      expect(removed['balance'], 0);
      expect(added['source'], 'map');
    });

    test('l XP gagnee ecrit son mouvement et les niveaux', () {
      run.gainXp(115 + 5);

      final xp = economy('xp');
      expect(xp['delta'], 120);
      expect(xp['balance'], 5);
      expect(xp['levelsGained'], 1);
    });

    test('la recompense de niveau ecrit l offre, sa rarete et la prise', () {
      final choices = [
        DraftChoice(
          data: reward('a'),
          rarity: RewardRarity.epic,
          amount: 6,
        ),
        DraftChoice(
          data: reward('b'),
          rarity: RewardRarity.rare,
          amount: 4,
        ),
        DraftChoice(
          data: reward('c'),
          rarity: RewardRarity.common,
          amount: 2,
        ),
      ];

      run.applyLevelUpReward(choices[1], offered: choices);

      final choice = ofType('choice').single;
      expect(choice['kind'], 'levelUp');
      final offered = (choice['offered'] as List).cast<Map<String, Object?>>();
      expect(offered, hasLength(3));
      expect(offered.map((o) => o['rarity']), ['epic', 'rare', 'common']);
      expect(offered.first['amount'], 6);
      expect(choice['taken'], [choices[1].data.id]);

      run.advanceToNextWorld();

      final criteria =
          (ofType('act_end').single['criteria'] as List).cast<Map>();
      final economyCells =
          criteria.firstWhere((c) => c['id'] == 'economy')['cells'] as Map;
      expect((economyCells['offered_epic'] as Map)['value'], 1);
    });

    test('un choix d evenement ecrit les options et celle prise', () {
      final event = EventData(
        id: 'old_well',
        choices: [
          EventChoice(actions: []),
          EventChoice(actions: []),
          EventChoice(actions: []),
        ],
      );
      final events = container.read(eventProvider.notifier);

      events.setEvent(event);
      events.selectChoice(event.choices[1], []);

      final choice = ofType('choice').single;
      expect(choice['kind'], 'event');
      expect(choice['offered'], hasLength(3));
      expect(choice['taken'], ['old_well#1']);
    });

    test('la boutique ecrit a sa sortie les cartes vues et les achats', () {
      enterNode(MapNodeType.shop);
      container.read(inventoryProvider.notifier).gainGold(1000);
      final shop = container.read(shopProvider.notifier);
      shop.initializeShop(pool, 0);
      final card = container.read(shopProvider).cardsForSale.first;

      shop.buyCard(card, ShopController.getCardPrice(card));
      shop.buyHeal(20, 10);
      run.completeCurrentNode();

      final choice = ofType('choice').single;
      expect(choice['kind'], 'shop');
      final offered = (choice['offered'] as List).cast<Map<String, Object?>>();
      expect(offered.where((o) => o['price'] != null), hasLength(3));
      expect(offered.map((o) => o['id']), contains('heal'));
      expect(choice['taken'], containsAll([card.data.id, 'heal']));
    });

    test('le repos deduit le soin pris', () {
      run.takeDamage(30);
      enterNode(MapNodeType.rest);

      run.heal(20);
      run.completeCurrentNode();

      final choice = ofType('choice').single;
      expect(choice['kind'], 'rest');
      expect(
        (choice['offered'] as List).map((o) => (o as Map)['id']),
        ['heal', 'sharpen', 'remove'],
      );
      expect(choice['taken'], ['heal']);
    });

    test('des PV perdus puis rendus hors combat ecrivent leur source et le '
        'solde', () {
      enterNode(MapNodeType.rest);

      run.takeDamage(30);
      run.heal(20);

      final hp =
          ofType('economy').where((e) => e['resource'] == 'hp').toList();
      expect(hp, hasLength(2));
      expect(hp[0]['delta'], -30);
      expect(hp[0]['balance'], 70);
      expect(hp[1]['delta'], 20);
      expect(hp[1]['balance'], 90);
      expect(hp.every((e) => e['source'] == 'rest'), isTrue);
      expect(hp.every((e) => e['maxDelta'] == 0 && e['maxHp'] == 100), isTrue);
    });

    test('des PV max gagnes hors combat ecrivent leur ecart', () {
      run.updateHeroStats((s) => s.copyWith(maxPv: s.maxPv + 10));

      final hp = economy('hp');
      expect(hp['delta'], 0);
      expect(hp['maxDelta'], 10);
      expect(hp['maxHp'], 110);
      expect(hp['source'], 'map');
    });

    test('les PV du combat restent dans son bilan, pas dans l economie', () {
      enterNode(MapNodeType.combat);
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      run.takeDamage(10);
      run.heal(5);

      expect(
        ofType('economy').where((e) => e['resource'] == 'hp'),
        isEmpty,
      );
    });

    test('passer l acte ecrit le point d acte et le remet a zero', () {
      enterNode(MapNodeType.combat);
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      winAndLeave();

      run.advanceToNextWorld();

      final end = ofType('act_end').single;
      expect(end['act'], 1);
      expect(end['combats'], 1);
      expect(end['criteria'], hasLength(8));
      expect(end['partial'], false);
      expect(container.read(runJournalProvider).reports, hasLength(1));
      expect(journal.actCombats, isEmpty);

      journal.openRun(resumed: true);
      run.advanceToNextWorld();

      final resumed = ofType('act_end').last;
      expect(resumed['act'], 2);
      expect(resumed['partial'], true);
    });

    test('le boss ecrit combat_end, ses choix, puis act_end', () {
      enterNode(MapNodeType.boss);
      combat.initializeCombat(1, MapNodeType.boss, [goblin, bossTest]);
      killAll();
      final rewards = container.read(rewardProvider.notifier);
      rewards.handleVictory(
        defeatedEnemies: combat.currentState.defeatedEnemies,
        currentNode: MapNode(
          id: 'boss',
          floor: 9,
          type: MapNodeType.boss,
          connections: const [],
          position: Vector2.zero(),
          bossRewardType: BossRewardType.improvedRelic,
        ),
        allRelics: const [relic],
        allCards: const [],
        luck: 0,
        act: 1,
      );

      rewards.collectRelic();
      rewards.collectGoldAndXp();
      run.completeCurrentNode();

      final all = types();
      expect(
        all.sublist(all.indexOf('combat_end')),
        ['combat_end', 'choice', 'act_end'],
      );
      final choice = ofType('choice').single;
      expect(choice['kind'], 'relic');
      expect(choice['taken'], ['iron_talisman']);
    });

    test('la mort en combat ecrit la defaite, le point partiel et la fin de '
        'run', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      run.takeDamage(999);

      final all = types();
      expect(all.sublist(all.length - 3), ['combat_end', 'act_end', 'run_end']);
      final end = ofType('combat_end').single;
      expect(end['outcome'], 'defeat');
      expect(end['rewards'], isNull);
      expect(end['hpLost'], 100);
      expect(end['enemyRaw'], 999);
      expect(ofType('act_end').single['partial'], true);
      expect(ofType('run_end').single['cause'], 'death');
      expect(container.read(runJournalProvider).active, isFalse);
    });
  });
}
