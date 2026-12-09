import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:flame/extensions.dart';

import 'intent_fixtures.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';
import 'xp_curve_fixtures.dart';

void main() {
  group('RewardController Unit Tests', () {
    late ProviderContainer container;
    late RewardController rewardController;
    late RunController runController;
    late InventoryController inventoryController;
    late DeckNotifier deckNotifier;

    const dummyHero = HeroData(
      id: 'paladin',
      nameEn: 'Paladin',
      nameFr: 'Paladin',
      classCard: 'paladin.png',
      maxHp: 100,
      maxMana: 3,
      luck: 0,
      mastery: 0,
    );

    EnemyInstance makeEnemy({
      required int xp,
      required int gold,
      int level = 1,
    }) {
      return EnemyInstance(
        data: EnemyData(
          id: 'slime',
          maxHp: 20,
          baseDamage: 5,
          spritePath: 'slime.png',
        ),
        stats: EntityStats(
          maxPv: 20,
          currentPv: 0,
          armure: 0,
          might: 5,
          level: level,
        ),
        xpReward: xp,
        goldReward: gold,
      );
    }

    MapNode makeNode({
      MapNodeType type = MapNodeType.combat,
      BossRewardType? bossRewardType,
    }) {
      return MapNode(
        id: 'node_0_0',
        floor: 0,
        type: type,
        connections: const [],
        position: Vector2.zero(),
        bossRewardType: bossRewardType,
      );
    }

    const allRelics = [
      RelicData(id: 'r_common', rarity: RelicRarity.common, trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1, emoji: '🪙'),
      RelicData(id: 'r_uncommon', rarity: RelicRarity.uncommon, trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1, emoji: '🪙'),
      RelicData(id: 'r_rare', rarity: RelicRarity.rare, trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1, emoji: '🪙'),
      RelicData(id: 'r_epic', rarity: RelicRarity.epic, trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1, emoji: '🪙'),
      RelicData(id: 'r_legendary', rarity: RelicRarity.legendary, trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1, emoji: '🪙'),
    ];

    const allCards = [
      CardData(
        id: 'c_normal',
        cost: 1,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: CardTarget.singleEnemy,
        effects: [],
      ),
      CardData(
        id: 'c_status',
        cost: 1,
        type: CardType.status,
        rarity: CardRarity.common,
        target: CardTarget.self,
        effects: [],
      ),
    ];

    /// Le nombre de cartes trouvées à une victoire sur [node], les tirages de
    /// la trouvaille écrits d'avance par [script] (spec P-43 E3, §8).
    int foundOn(MapNode node, List<int> script) {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: node,
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
        random: ScriptedRandom(script),
      );
      return rewardController.state.foundCards.length;
    }

    setUp(() {
      // `collectGoldAndXp` appelle `gainXp`, qui lit le palier : un conteneur
      // nu reçoit la courbe surchargée (spec P-43 E3, §8, « Le piège du
      // montage »).
      container = ProviderContainer(
        overrides: [
          xpCurveProvider.overrideWithValue(const XpCurveData([115, 200], rewardAt: flatReward)),
        ],
      );
      rewardController = container.read(rewardProvider.notifier);
      runController = container.read(runProvider.notifier);
      inventoryController = container.read(inventoryProvider.notifier);
      deckNotifier = container.read(deckProvider.notifier);

      runController.startNewRun(dummyHero);
    });

    tearDown(() {
      container.dispose();
    });

    test('handleVictory sums what the defeated enemies carry, with no relic nor boss clone but one found card on a normal combat node', () {
      rewardController.handleVictory(
        defeatedEnemies: [
          makeEnemy(xp: 20, gold: 10),
          makeEnemy(xp: 24, gold: 12),
        ],
        currentNode: makeNode(),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );

      expect(rewardController.state.xpGained, 44);
      expect(rewardController.state.goldGained, 22);
      expect(rewardController.state.rolledRelic, isNull);
      expect(rewardController.state.rolledCards, isEmpty);
      // Hors d'un boss « XP », aucune rune ne monte (spec P-43 E3, §4.6).
      expect(rewardController.state.sharpenedRunes, isNull);
      // La trouvaille (spec P-43 E3, §4.1) : `c_normal`, la seule carte que
      // le paladin puisse recevoir — `c_status` est un statut.
      expect(
        rewardController.state.foundCards.map((c) => c.data.id),
        ['c_normal'],
      );
    });

    group('le revenu suit la table (B232)', () {
      final rules = shippedEncounterRules();

      EnemyData fighter(String id, int maxHp, int hit) => EnemyData(
            id: id,
            maxHp: maxHp,
            baseDamage: hit,
            spritePath: '$id.png',
            intents: [attackIntent(hit)],
          );

      /// Les ennemis [drawn] qu'un nœud de l'acte [act] pose, mis à
      /// l'échelle comme le moteur les met, leur XP et leur or posés sur
      /// l'instance.
      List<EnemyInstance> shared(
        int act,
        List<EnemyData> drawn, {
        bool isElite = false,
      }) =>
          [
            for (final part in EncounterSystem.scale(
              rules,
              drawn,
              act: act,
              isElite: isElite,
            ))
              CombatController.scaledShare(part, families: rules.families),
          ];

      void win(List<EnemyInstance> enemies, {MapNode? node, int act = 1}) =>
          rewardController.handleVictory(
            defeatedEnemies: enemies,
            currentNode: node ?? makeNode(),
            allRelics: allRelics,
            allCards: allCards,
            luck: 0,
            act: act,
          );

      test('l XP et l or d un combat valent sa recompense x taux, arrondis '
          'par ennemi', () {
        final enemies = shared(2, [
          fighter('rat', 8, 2),
          fighter('gobelin', 28, 4),
          fighter('ogre', 60, 10),
        ]);
        win(enemies, act: 2);

        final total = enemies.fold<double>(0, (sum, e) => sum + e.coefficient);
        expect(
          rewardController.state.xpGained,
          enemies.fold<int>(
            0,
            (sum, e) => sum + (61 * e.coefficient / total).round(),
          ),
        );
        expect(
          rewardController.state.goldGained,
          enemies.fold<int>(
            0,
            (sum, e) => sum + (61 * 0.26 * e.coefficient / total).round(),
          ),
        );
        // Trois arrondis : l'écart à la récompense reste sous un point par
        // ennemi.
        expect(rewardController.state.xpGained, closeTo(61, 1.5));
        expect(rewardController.state.goldGained, closeTo(61 * 0.26, 1.5));
      });

      test('l elite rapporte 1,5 fois le combat normal de son acte', () {
        final goblin = fighter('gobelin', 28, 4);
        win(shared(3, [goblin]), act: 3);
        final normalXp = rewardController.state.xpGained;
        final normalGold = rewardController.state.goldGained;
        win(shared(3, [goblin], isElite: true),
            node: makeNode(type: MapNodeType.elite), act: 3);

        expect(normalXp, 122);
        expect(rewardController.state.xpGained, 183);
        expect(rewardController.state.xpGained, normalXp * 1.5);
        expect(rewardController.state.goldGained, closeTo(normalGold * 1.5, 1));
      });

      test('le niveau du heros ne change plus le revenu', () {
        win([makeEnemy(xp: 40, gold: 10)]);
        final xpAtLevelOne = rewardController.state.xpGained;
        final goldAtLevelOne = rewardController.state.goldGained;

        win([makeEnemy(xp: 40, gold: 10, level: 5)]);

        expect(rewardController.state.xpGained, xpAtLevelOne);
        expect(rewardController.state.goldGained, goldAtLevelOne);
        expect(xpAtLevelOne, 40);
        expect(goldAtLevelOne, 10);
      });

      test('un invoque ne rapporte rien', () {
        win([makeEnemy(xp: 30, gold: 8), makeEnemy(xp: 0, gold: 0)]);

        expect(rewardController.state.xpGained, 30);
        expect(rewardController.state.goldGained, 8);
      });

      test('le seuil d un niveau suit la recompense au-dela de l acte 15', () {
        final curve = XpCurveData.fromJson(
          jsonDecode(File('assets/data/xp_curve.json').readAsStringSync())
              as Map<String, dynamic>,
          rewardAt: rules.rewardAt,
        );
        final threshold = curve.thresholdFor(16);
        final leveling = ProviderContainer(
          overrides: [xpCurveProvider.overrideWithValue(curve)],
        );
        addTearDown(leveling.dispose);

        void collect(int xp) {
          final run = leveling.read(runProvider.notifier);
          run.startNewRun(dummyHero);
          run.updateState(run.currentState.copyWith(act: 16));
          final reward = leveling.read(rewardProvider.notifier);
          reward.handleVictory(
            defeatedEnemies: [makeEnemy(xp: xp, gold: 0)],
            currentNode: makeNode(),
            allRelics: allRelics,
            allCards: allCards,
            luck: 0,
            act: 16,
          );
          reward.collectGoldAndXp();
        }

        collect(threshold - 1);
        expect(leveling.read(runProvider).heroStats.level, 1);
        collect(threshold);
        expect(leveling.read(runProvider).heroStats.level, 2);
        expect(threshold, greaterThan(curve.thresholdFor(15)));
      });
    });

    test('handleVictory triples gold and xp for a doubleXp boss reward node', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 20, gold: 10, level: 1)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.doubleXp),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );

      expect(rewardController.state.xpGained, 60);
      expect(rewardController.state.goldGained, 30);
    });

    test('handleVictory rolls a relic on an elite node but not on a plain combat node', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.elite),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledRelic, isNotNull);

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledRelic, isNull);
    });

    test('handleVictory only rolls a relic on a boss node when bossRewardType is improvedRelic', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.improvedRelic),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledRelic, isNotNull);

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.cards),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledRelic, isNull);

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.doubleXp),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledRelic, isNull);
    });

    test('handleVictory relic roll never crashes and can land on any rarity across acts / improvedRelic branches', () {
      final seenRarities = <RelicRarity>{};
      for (var act = 1; act <= 6; act++) {
        for (var i = 0; i < 60; i++) {
          rewardController.handleVictory(
            defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
            currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.improvedRelic),
            allRelics: allRelics,
            allCards: allCards,
            luck: 0,
            act: act,
          );
          final relic = rewardController.state.rolledRelic;
          expect(relic, isNotNull);
          seenRarities.add(relic!.rarity);
        }
      }
      // With commonChance decaying to 0 by act 5 and every tier present in the
      // pool, a wide sweep across acts should surface more than a single rarity.
      expect(seenRarities.length, greaterThan(1));
    });

    test('handleVictory rolls up to 5 cards from the master deck only when bossRewardType is cards', () {
      for (var i = 0; i < 7; i++) {
        deckNotifier.addCardToMasterDeck(CardInstance(data: allCards[0]));
      }

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(bossRewardType: BossRewardType.cards),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledCards.length, 5);

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.rolledCards, isEmpty);
    });

    test('le boss XP ne donne plus de carte : sa victoire attend la collecte '
        'pour monter une rune, et rien ne monte hors de lui', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.doubleXp),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.foundCards, isEmpty);
      expect(rewardController.state.rolledCards, isEmpty);
      // Vide, et non nulle : le discriminant d'un boss « XP » (C1.1).
      expect(rewardController.state.sharpenedRunes, isEmpty);

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      expect(rewardController.state.sharpenedRunes, isNull);
    });

    test('collectGoldAndXp applies gold/xp once, resolves immediately with nothing else pending, and is idempotent', () {
      final initialGold = inventoryController.state.gold;

      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 15)],
        currentNode: makeNode(),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );

      rewardController.collectGoldAndXp();
      expect(inventoryController.state.gold, initialGold + 15);
      expect(rewardController.state.isGoldXpCollected, isTrue);
      expect(rewardController.state.isResolved, isTrue);

      // Idempotent: calling again must not double-grant gold.
      final leveledUpAgain = rewardController.collectGoldAndXp();
      expect(leveledUpAgain, isFalse);
      expect(inventoryController.state.gold, initialGold + 15);
    });

    test('collectGoldAndXp reports whether the player leveled up, and the XP '
        'boss adds no card', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 500, gold: 0)],
        currentNode: makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.doubleXp),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );

      final deckSizeBefore = container.read(deckProvider).masterDeck.length;
      final leveledUp = rewardController.collectGoldAndXp();

      expect(leveledUp, isTrue);
      expect(container.read(runProvider).heroStats.level, greaterThan(1));
      expect(container.read(deckProvider).masterDeck.length, deckSizeBefore);
    });

    test('resolution stays pending until the rolled relic is collected or skipped', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.elite),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );

      rewardController.collectGoldAndXp();
      expect(rewardController.state.isResolved, isFalse);

      rewardController.collectRelic();
      expect(rewardController.state.isRelicCollected, isTrue);
      expect(rewardController.state.isResolved, isTrue);
      expect(
        container.read(inventoryProvider).relics.map((r) => r.id),
        contains(rewardController.state.rolledRelic!.id),
      );

      // Idempotent: collecting again must not duplicate the relic in inventory.
      final relicCountBefore = container.read(inventoryProvider).relics.length;
      rewardController.collectRelic();
      expect(container.read(inventoryProvider).relics.length, relicCountBefore);
    });

    test('skipRelic resolves without granting the relic, and is mutually exclusive with collectRelic', () {
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(type: MapNodeType.elite),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      rewardController.collectGoldAndXp();

      rewardController.skipRelic();
      expect(rewardController.state.isRelicSkipped, isTrue);
      expect(rewardController.state.isResolved, isTrue);
      expect(container.read(inventoryProvider).relics, isEmpty);

      // Once skipped, collecting must no-op (mutually exclusive guard).
      rewardController.collectRelic();
      expect(rewardController.state.isRelicCollected, isFalse);
      expect(container.read(inventoryProvider).relics, isEmpty);
    });

    test('chooseCards clones only the selected cards into the master deck and resolves; skipCards leaves the deck untouched', () {
      for (var i = 0; i < 5; i++) {
        deckNotifier.addCardToMasterDeck(CardInstance(data: allCards[0]));
      }
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(bossRewardType: BossRewardType.cards),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      rewardController.collectGoldAndXp();
      expect(rewardController.state.isResolved, isFalse);

      final deckSizeBefore = container.read(deckProvider).masterDeck.length;
      final rolled = rewardController.state.rolledCards;
      rewardController.chooseCards([rolled[0], rolled[1]]);

      expect(container.read(deckProvider).masterDeck.length, deckSizeBefore + 2);
      expect(rewardController.state.isCardsProcessed, isTrue);
      expect(rewardController.state.isResolved, isTrue);

      // Idempotent: a second call must not add more clones.
      rewardController.chooseCards([rolled[2]]);
      expect(container.read(deckProvider).masterDeck.length, deckSizeBefore + 2);
    });

    test('skipCards resolves the cards step without adding any card to the deck', () {
      for (var i = 0; i < 5; i++) {
        deckNotifier.addCardToMasterDeck(CardInstance(data: allCards[0]));
      }
      rewardController.handleVictory(
        defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
        currentNode: makeNode(bossRewardType: BossRewardType.cards),
        allRelics: allRelics,
        allCards: allCards,
        luck: 0,
        act: 1,
      );
      rewardController.collectGoldAndXp();

      final deckSizeBefore = container.read(deckProvider).masterDeck.length;
      rewardController.skipCards();

      expect(container.read(deckProvider).masterDeck.length, deckSizeBefore);
      expect(rewardController.state.isCardsProcessed, isTrue);
      expect(rewardController.state.isResolved, isTrue);
    });

    // La trouvaille (spec P-43 E3, §4.1, §8 ; D1, D31).
    group('la trouvaille', () {
      test('une carte en combat, une ou deux en elite, aucune au boss', () {
        expect(foundOn(makeNode(), [99]), 1);
        expect(foundOn(makeNode(type: MapNodeType.elite), [24]), 2);
        expect(foundOn(makeNode(type: MapNodeType.elite), [25]), 1);
        for (final reward in BossRewardType.values) {
          expect(
            foundOn(
              makeNode(type: MapNodeType.boss, bossRewardType: reward),
              [0],
            ),
            0,
            reason: reward.name,
          );
        }
      });

      test('les cartes trouvees sont communes et sans rune', () {
        const rare = CardData(
          id: 'c_rare',
          cost: 1,
          type: CardType.attack,
          rarity: CardRarity.rare,
          target: CardTarget.singleEnemy,
          effects: [],
        );
        final rng = Random(3);
        final seen = <String>{};

        for (var i = 0; i < 100; i++) {
          rewardController.handleVictory(
            defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
            currentNode: makeNode(),
            allRelics: allRelics,
            allCards: [...allCards, rare],
            luck: 0,
            act: 1,
            random: rng,
          );
          for (final card in rewardController.state.foundCards) {
            expect(card.rarity, CardRarity.common, reason: card.data.id);
            expect(card.forgeUpgrades, isEmpty, reason: card.data.id);
            seen.add(card.data.id);
          }
        }

        // La rare de la donnee est trouvee, et trouvee commune.
        expect(seen, {'c_normal', 'c_rare'});
      });

      test('collectGoldAndXp ajoute les cartes trouvees au deck, une seule '
          'fois', () {
        expect(foundOn(makeNode(type: MapNodeType.elite), [24]), 2);
        final found = rewardController.state.foundCards;

        rewardController.collectGoldAndXp();
        expect(
          container.read(deckProvider).masterDeck.map((c) => c.uniqueId),
          found.map((c) => c.uniqueId),
        );

        // Idempotent : un second appel n'ajoute rien.
        rewardController.collectGoldAndXp();
        expect(container.read(deckProvider).masterDeck, hasLength(2));
      });

      test('deux cents trouvailles n offrent jamais la carte d un autre lot', () {
        CardData lotCard(String id, String passive) => CardData(
              id: id,
              cost: 1,
              type: CardType.attack,
              rarity: CardRarity.common,
              target: CardTarget.singleEnemy,
              effects: const [],
              passive: passive,
            );
        final registry = [
          ...allCards,
          lotCard('rage_1', 'rage'),
          lotCard('rage_2', 'rage'),
          lotCard('fervor_1', 'fervor'),
          lotCard('fervor_2', 'fervor'),
        ];
        runController.startNewRun(
          dummyHero,
          const PassiveData(
            id: 'rage',
            trigger: RelicTrigger.endOfTurn,
            effectType: 'gain_armor',
            value: 1,
          ),
        );
        final rng = Random(5);
        final seen = <String?>{};

        for (var i = 0; i < 200; i++) {
          rewardController.handleVictory(
            defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
            currentNode: makeNode(),
            allRelics: allRelics,
            allCards: registry,
            luck: 0,
            act: 1,
            random: rng,
          );
          seen.addAll(rewardController.state.foundCards.map((c) => c.data.passive));
        }

        expect(seen, isNot(contains('fervor')));
        expect(seen, contains('rage'));
      });

      test('la trouvaille ne tire que des cartes offertes, jamais un statut',
          () {
        const mixedCards = [
          ...allCards,
          CardData(
            id: 'c_rare_x',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.rare,
            target: CardTarget.singleEnemy,
            effects: [],
          ),
          CardData(
            id: 'c_power',
            cost: 1,
            type: CardType.power,
            rarity: CardRarity.common,
            target: CardTarget.self,
            effects: [],
          ),
        ];
        final rng = Random(11);
        final seen = <String>{};

        for (var i = 0; i < 200; i++) {
          rewardController.handleVictory(
            defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
            currentNode: makeNode(),
            allRelics: allRelics,
            allCards: mixedCards,
            luck: 0,
            act: 1,
            random: rng,
          );
          for (final card in rewardController.state.foundCards) {
            seen.add(card.data.id);
          }
        }

        expect(seen, everyElement(isIn(['c_normal', 'c_rare_x', 'c_power'])));
        expect(seen, isNot(contains('c_status')));
        expect(seen, containsAll(['c_rare_x', 'c_power']));
      });

      test('sans carte offerte, la trouvaille ne donne rien, sans lever', () {
        // Seulement un statut : aucune carte offerte.
        rewardController.handleVictory(
          defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
          currentNode: makeNode(type: MapNodeType.elite),
          allRelics: allRelics,
          allCards: [allCards[1]],
          luck: 0,
          act: 1,
          random: ScriptedRandom([0]),
        );
        expect(rewardController.state.foundCards, isEmpty);

        rewardController.collectGoldAndXp();
        expect(container.read(deckProvider).masterDeck, isEmpty);
      });
    });

    // Les bonus des reliques, lus par `handleVictory` (spec P-43 E3, §4.1) :
    // C ne touche que le combat normal, A que l'élite (D31, D57).
    group('les reliques de la trouvaille', () {
      test('la Sacoche du glaneur ajoute une carte au combat normal, jamais a '
          'l elite', () {
        inventoryController.addRelic(shippedRelic('gleaners_pouch'));

        expect(foundOn(makeNode(), [99]), 2);
        expect(foundOn(makeNode(type: MapNodeType.elite), [25]), 1);
      });

      test('trois Registres des primes portent le jet d elite a 100, jamais '
          'le combat normal', () {
        for (var i = 0; i < 3; i++) {
          inventoryController.addRelic(shippedRelic('bounty_ledger'));
        }
        expect(runController.state.eliteCardChanceBonus, 75);

        // 99 rate a 25, passe a 100.
        expect(foundOn(makeNode(type: MapNodeType.elite), [99]), 2);
        expect(foundOn(makeNode(), [0]), 1);
      });

      test('aucune des deux ne fait trouver une carte au boss', () {
        inventoryController.addRelic(shippedRelic('gleaners_pouch'));
        inventoryController.addRelic(shippedRelic('bounty_ledger'));

        for (final reward in BossRewardType.values) {
          expect(
            foundOn(
              makeNode(type: MapNodeType.boss, bossRewardType: reward),
              [0],
            ),
            0,
            reason: reward.name,
          );
        }
      });
    });

    // Le boss « XP » : plus de carte, une rune du deck monte d'un niveau, sans
    // or (spec P-43 E3, §4.6, §8 ; D42(a), A5, A14).
    group('le boss XP', () {
      setUp(() {
        shippedRuneRegistry(const ['eco', 'sharp']);
      });

      final xpBoss = makeNode(
        type: MapNodeType.boss,
        bossRewardType: BossRewardType.doubleXp,
      );

      /// Une Frappe rare portant [runes], posée dans le deck.
      CardInstance seedRare(List<String> runes) {
        final card = CardInstance(
          data: shippedCard('strike_basic'),
          rarity: CardRarity.rare,
          forgeUpgrades: runes,
        );
        deckNotifier.addCardToMasterDeck(card);
        return card;
      }

      List<String> runesOf(CardInstance card) => container
          .read(deckProvider)
          .masterDeck
          .singleWhere((c) => c.uniqueId == card.uniqueId)
          .forgeUpgrades;

      /// Une victoire sur [node], puis l'or et l'XP collectés.
      void winAndCollect(MapNode node) {
        rewardController.handleVictory(
          defeatedEnemies: [makeEnemy(xp: 10, gold: 10)],
          currentNode: node,
          allRelics: allRelics,
          allCards: allCards,
          luck: 0,
          act: 1,
        );
        rewardController.collectGoldAndXp();
      }

      test('une rune sous son plafond monte d un niveau, jamais une rune '
          'plafonnee', () {
        final capped = seedRare(const ['eco:1']);
        final sharp = seedRare(const ['sharp:1']);

        // Chaque tirage voit le précédent : Tranchant monte à chaque boss.
        for (var i = 0; i < 5; i++) {
          winAndCollect(xpBoss);
          expect(rewardController.state.sharpenedRunes, [
            (cardUniqueId: sharp.uniqueId, runeId: 'sharp', level: i + 2),
          ]);
        }

        expect(runesOf(sharp), ['sharp:6']);
        expect(runesOf(capped), ['eco:1']);
      });

      // A5 : fréquent en début de run, le deck n'a pas de rune affûtable.
      test('sans rune qui puisse monter, rien ne monte, et la liste vide le '
          'dit', () {
        final capped = seedRare(const ['eco:1']);

        winAndCollect(xpBoss);

        expect(rewardController.state.sharpenedRunes, isEmpty);
        expect(runesOf(capped), ['eco:1']);
      });

      test('hors du boss XP, aucune rune ne monte', () {
        final sharp = seedRare(const ['sharp:1']);

        for (final node in [
          makeNode(),
          makeNode(type: MapNodeType.elite),
          makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.cards),
          makeNode(
            type: MapNodeType.boss,
            bossRewardType: BossRewardType.improvedRelic,
          ),
        ]) {
          winAndCollect(node);
          expect(rewardController.state.sharpenedRunes, isNull,
              reason: '${node.type.name} ${node.bossRewardType?.name}');
        }
        expect(runesOf(sharp), ['sharp:1']);
      });

      // La *Meule*, lue par la récompense (spec P-43 E3, §4.6, §8 ; A3).
      test('la Meule monte une rune de plus au boss XP', () {
        inventoryController.addRelic(shippedRelic('grindstone'));
        final sharp = seedRare(const ['sharp:1']);

        winAndCollect(xpBoss);

        // Deux tirages, le second voit le premier.
        expect(rewardController.state.sharpenedRunes, [
          (cardUniqueId: sharp.uniqueId, runeId: 'sharp', level: 2),
          (cardUniqueId: sharp.uniqueId, runeId: 'sharp', level: 3),
        ]);
        expect(runesOf(sharp), ['sharp:3']);
      });

      // Transcendance, lue par le tirage (spec P-43 E3, §4.8, §8 ; A17).
      test('un plafond releve rend une rune plafonnee de nouveau tirable', () {
        final capped = seedRare(const ['eco:1']);

        winAndCollect(xpBoss);
        expect(rewardController.state.sharpenedRunes, isEmpty);

        runController.raiseRuneCap('eco');
        winAndCollect(xpBoss);
        expect(rewardController.state.sharpenedRunes, [
          (cardUniqueId: capped.uniqueId, runeId: 'eco', level: 2),
        ]);
        expect(runesOf(capped), ['eco:2']);
      });

      test('la Meule ne monte rien hors du boss XP', () {
        inventoryController.addRelic(shippedRelic('grindstone'));
        final sharp = seedRare(const ['sharp:1']);

        for (final node in [
          makeNode(),
          makeNode(type: MapNodeType.boss, bossRewardType: BossRewardType.cards),
          makeNode(
            type: MapNodeType.boss,
            bossRewardType: BossRewardType.improvedRelic,
          ),
        ]) {
          winAndCollect(node);
          expect(rewardController.state.sharpenedRunes, isNull,
              reason: '${node.type.name} ${node.bossRewardType?.name}');
        }
        expect(runesOf(sharp), ['sharp:1']);
      });
    });
  });
}
