import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/might_target.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';
import 'boss_fixtures.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'summon_fixtures.dart';
import 'support_fixtures.dart';

void main() {
  group('CombatController Tests', () {
    final goblinData = EnemyData(
      id: 'goblin',
      nameEn: 'Goblin',
      nameFr: 'Gobelin',
      maxHp: 20,
      baseDamage: 5,
      spritePath: 'goblin.png',
      tier: 1,
      intents: [
        attackIntent(5),
        guardIntent(6),
      ],
    );

    final orcData = EnemyData(
      id: 'orc',
      nameEn: 'Orc',
      nameFr: 'Orque',
      maxHp: 30,
      baseDamage: 8,
      spritePath: 'orc.png',
      tier: 2,
      intents: [attackIntent(8)],
    );

    final paladinHero = HeroData(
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

    test(
      'initializeCombat sets state, scales hp/attack for standard/elite/boss nodes, and rolls first intent',
      () {
        final container =
            ProviderContainer(overrides: [shippedEncounterRulesOverride()]);
        final combatController = container.read(combatProvider.notifier);

        // Standard Node : l acte 1, au tier 1, m = 1 (M22).
        combatController.initializeCombat(1, MapNodeType.combat, [goblinData]);
        expect(combatController.currentState.enemies.length, 1);

        final goblinInstance = combatController.currentState.enemies.first;
        expect(goblinInstance.stats.maxPv, 20);
        expect(goblinInstance.stats.might, 5);
        expect(goblinInstance.currentIntent?.lead.effect.type, 'damage');
        expect(goblinInstance.intentStep, 1); // incremented step
        expect(combatController.currentState.selectedEnemyId, isNull);
        expect(combatController.currentState.turnPhase, TurnPhase.player);
        expect(combatController.currentState.isCombatEnded, isFalse);

        // Elite Node : seul, il est le champion, et promu au tier 2 (M28) ; sa
        // force est celle de ce tier, fois l elite et le poids du champion.
        combatController.initializeCombat(1, MapNodeType.elite, [goblinData]);
        final eliteGoblin = combatController.currentState.enemies.first;
        final rules = container.read(encounterRulesProvider);
        final weights = rules.strength;
        final crowned =
            (weights.levelWeight + weights.tierWeight * 2 + weights.actWeight) /
                weights.divisor *
                rules.nodeMultipliers.elite *
                rules.championWeight;
        final promotion = eliteGoblin.promotion;
        expect(promotion.tiers, 1);
        expect(eliteGoblin.coefficient, closeTo(crowned, 1e-9));
        // B235 : les PV suivent m entier.
        expect(eliteGoblin.stats.maxPv, (20 * crowned * promotion.hp).round());
        // B226 : a l elite, la Puissance de frappe prend sa part de m.
        expect(
          eliteGoblin.stats.might,
          (5 * crowned * rules.attackRatios.elite * promotion.attack).round(),
        );
        expect(eliteGoblin.isChampion, isTrue);

        // Boss Node : le boss seul, a sa propre force, 1 a l acte 1 (M29), sans
        // multiplicateur de noeud (A5, A6).
        combatController.initializeCombat(
          1,
          MapNodeType.boss,
          [goblinData, bossTest],
        );
        final boss = combatController.currentState.enemies.single;
        expect(boss.data.id, bossTest.id);
        expect(boss.stats.maxPv, bossTest.maxHp);
        expect(boss.stats.might, bossTest.baseDamage);
      },
    );

    test('selectEnemy updates targeted enemy and handles null selection', () {
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);

      final enemy1 = EnemyInstance(
        data: goblinData,
        stats: EntityStats(
          maxPv: 20,
          currentPv: 20,
          armure: 0,
          might: 5,
        ),
      );
      final enemy2 = EnemyInstance(
        data: orcData,
        stats: EntityStats(
          maxPv: 30,
          currentPv: 30,
          armure: 0,
          might: 8,
        ),
      );

      combatController.state = CombatState(
        enemies: [enemy1, enemy2],
        selectedEnemyId: enemy1.id,
        turnPhase: TurnPhase.player,
      );

      expect(combatController.currentState.enemies.length, 2);
      expect(combatController.currentState.selectedEnemyId, enemy1.id);

      combatController.selectEnemy(enemy2.id);
      expect(combatController.currentState.selectedEnemyId, enemy2.id);

      combatController.selectEnemy(null);
      expect(combatController.currentState.selectedEnemyId, isNull);
    });

    test('resolveEnemyIntent applies intent effects to the player and self', () {
      final container = ProviderContainer();
      final combatController = container.read(combatProvider.notifier);
      final runController = container.read(runProvider.notifier);
      runController.startNewRun(paladinHero);

      final enemy = EnemyInstance(
        data: goblinData,
        stats: EntityStats(
          maxPv: 20,
          currentPv: 20,
          armure: 0,
          might: 5,
        ),
        currentIntent: attackIntent(5),
        intentStep: 1,
      );

      combatController.state = CombatState(
        enemies: [enemy],
        selectedEnemyId: enemy.id,
        turnPhase: TurnPhase.enemy,
      );

      // Intent 1: Attack 5
      expect(enemy.currentIntent?.lead.effect.type, 'damage');
      expect(enemy.currentIntent?.lead.effect.value, 5);

      final playerHpBefore =
          runController.currentState.heroStats.currentPv; // 100
      combatController.resolveEnemyIntent(enemy.id);

      // Player HP should decrease by 5
      expect(
        runController.currentState.heroStats.currentPv,
        playerHpBefore - 5,
      );

      // Roll intent to defend
      combatController
          .endEnemyTurn(); // goblin step 1 -> step 2 (defend) -> step 0 (wrapped since intents length is 2)
      final updatedEnemy = combatController.currentState.enemies.first;
      expect(updatedEnemy.currentIntent?.lead.effect.type, 'armor');
      expect(updatedEnemy.currentIntent?.lead.effect.value, 6);
      expect(updatedEnemy.stats.armure, 0);

      // Apply defense intent
      combatController.resolveEnemyIntent(updatedEnemy.id);
      final defendedEnemy = combatController.currentState.enemies.first;
      // Enemy armor should increase by 6
      expect(defendedEnemy.stats.armure, 6);
    });

    // P-43 E0 (spec, A2) : l'intention Buff pose sa Puissance au nom de
    // l'ennemi, par l'id de sa donnee ; deux Buff font une entree.
    test('l intention Buff pose une Puissance au nom de l ennemi', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final combatController = container.read(combatProvider.notifier);
      container.read(runProvider.notifier).startNewRun(paladinHero);

      final orc = EnemyInstance(
        data: orcData,
        stats: EntityStats(maxPv: 30, currentPv: 30, armure: 0, might: 8),
        currentIntent: mightIntent(2),
      );
      combatController.state = CombatState(
        enemies: [orc],
        selectedEnemyId: orc.id,
        turnPhase: TurnPhase.enemy,
      );

      combatController.resolveEnemyIntent(orc.id);
      combatController.resolveEnemyIntent(orc.id);

      final might = combatController.currentState.enemies.single.stats.statuses
          .where((s) => s.id == 'might')
          .toList();
      expect(might, hasLength(1));
      expect(might.single.sourceId, 'enemy:orc');
      expect(might.single.value, 2 + 2);
    });

    test('rollIntent sans intention laisse l ennemi sans intention (A10)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      final idle = EnemyInstance(
        data: const EnemyData(
          id: 'idle',
          maxHp: 10,
          baseDamage: 3,
          spritePath: '',
        ),
        stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 3),
        currentIntent: attackIntent(3),
        intentStep: 0,
      );

      final rolled = combat.rollIntent(idle);

      expect(rolled.currentIntent, isNull);
      expect(rolled.intentStep, 0);
    });

    test(
      'startEnemyTurn ticks statuses (Poison) on all enemies and cleans up dead ones',
      () {
        final container = ProviderContainer();
        final combatController = container.read(combatProvider.notifier);
        final runController = container.read(runProvider.notifier);
        runController.startNewRun(paladinHero);

        final enemy1 = EnemyInstance(
          data: goblinData,
          stats: EntityStats(
            maxPv: 20,
            currentPv: 20,
            armure: 0,
            might: 5,
          ),
        );
        final enemy2 = EnemyInstance(
          data: orcData,
          stats: EntityStats(
            maxPv: 30,
            currentPv: 30,
            armure: 0,
            might: 8,
          ),
        );

        combatController.state = CombatState(
          enemies: [enemy1, enemy2],
          selectedEnemyId: enemy1.id,
          turnPhase: TurnPhase.player,
        );

        // Add Poison: goblin gets 3 poison, orc gets 50 poison (lethal)
        combatController.updateEnemyStats(
          enemy1.id,
          enemy1.stats.addStatus(
            const StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 3,
              duration: 2,
            ),
          ),
        );

        combatController.updateEnemyStats(
          enemy2.id,
          enemy2.stats.addStatus(
            const StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 50,
              duration: 2,
            ),
          ),
        );

        // Verify states before turn start
        expect(combatController.currentState.enemies.length, 2);
        expect(combatController.currentState.enemies[0].stats.currentPv, 20);
        expect(combatController.currentState.enemies[1].stats.currentPv, 30);

        // Act
        runEnemyPhaseStart(combatController);

        // Assert: Orc should be dead (cleared), goblin should take 3 poison damage (current HP: 17)
        expect(combatController.currentState.enemies.length, 1);
        expect(combatController.currentState.enemies.first.id, enemy1.id);
        expect(combatController.currentState.enemies.first.stats.currentPv, 17);
        // Poison duration ticked down by 1 (2 -> 1)
        expect(
          combatController
              .currentState
              .enemies
              .first
              .stats
              .statuses
              .first
              .duration,
          1,
        );
      },
    );

    test(
      'applyPlayerCardPlay plays Strike card, consumes mana, resolves damage, and cleans dead enemies',
      () {
        final container = ProviderContainer();
        final combatController = container.read(combatProvider.notifier);
        final runController = container.read(runProvider.notifier);
        final deckNotifier = container.read(deckProvider.notifier);

        runController.startNewRun(paladinHero);

        // Inject +5 strength to player hero to test force bonus scaling (Strike 6 + 5 = 11 dmg)
        runController.addStatus(
          const StatusEffect(
            id: 'might',
            name: 'Puissance',
            type: StatusType.buff,
            value: 5,
            duration: 99,
          ),
        );

        final enemy = EnemyInstance(
          data: goblinData,
          stats: EntityStats(
            maxPv: 20,
            currentPv: 20,
            armure: 0,
            might: 5,
          ),
        );

        combatController.state = CombatState(
          enemies: [enemy],
          selectedEnemyId: enemy.id,
          turnPhase: TurnPhase.player,
        );

        final strikeCard = CardInstance(
          data: const CardData(
            id: 'strike',
            nameEn: 'Strike',
            nameFr: 'Frappe',
            descriptionEn: 'Deals 6 damage.',
            descriptionFr: 'Inflige 6 dégâts.',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [CardEffect(type: 'damage', value: 6, mightRatio: 1)],
          ),
        );

        deckNotifier.initializeStarterDeck([strikeCard]);
        deckNotifier.startCombat(handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
        deckNotifier.state = deckNotifier.state.copyWith(hand: [strikeCard]);

        expect(runController.currentState.heroStats.currentMana, 3);
        expect(combatController.currentState.enemies.first.stats.currentPv, 20);

        // Play strike: hero effectiveMight is 5, card damage is 6, total damage is 6 + 5 = 11.
        combatController.applyPlayerCardPlay(
          strikeCard,
        );

        expect(
          runController.currentState.heroStats.currentMana,
          2,
        ); // cost 1 mana
        expect(
          combatController.currentState.enemies.first.stats.currentPv,
          9,
        ); // 20 - 11 = 9
        expect(combatController.currentState.isCombatEnded, isFalse);

        // Re-add to hand for the second play (since the first play discarded it)
        deckNotifier.state = deckNotifier.state.copyWith(hand: [strikeCard]);

        // Play strike again: HP 9 - 11 <= 0. Enemy should die, combat should end.
        combatController.applyPlayerCardPlay(
          strikeCard,
        );

        expect(combatController.currentState.enemies.isEmpty, isTrue);
        expect(combatController.currentState.isCombatEnded, isTrue);
        expect(combatController.currentState.isVictory, isTrue);
      },
    );

    test(
      'applyPlayerCardPlay declenche les reliques de la carte et du type, '
      'puis retire les ennemis morts',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final combatController = container.read(combatProvider.notifier);
        final runController = container.read(runProvider.notifier);
        final deckNotifier = container.read(deckProvider.notifier);
        runController.startNewRun(paladinHero);

        final inventory = container.read(inventoryProvider.notifier);
        inventory.addRelic(const RelicData(
          id: 'amulette_test',
          trigger: RelicTrigger.onCardPlayed,
          effectType: 'gain_armor',
          value: 1,
          rarity: RelicRarity.common,
          emoji: 'A',
        ));
        inventory.addRelic(const RelicData(
          id: 'shuriken_test',
          trigger: RelicTrigger.onAttackPlayed,
          effectType: 'charge_might_combat',
          value: 1,
          rarity: RelicRarity.common,
          emoji: 'S',
        ));

        final frail = EnemyInstance(
          data: goblinData,
          stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
        );
        final sturdy = EnemyInstance(
          data: orcData,
          stats: EntityStats(maxPv: 500, currentPv: 500, armure: 0, might: 0),
        );
        combatController.state = CombatState(
          enemies: [frail, sturdy],
          selectedEnemyId: frail.id,
          turnPhase: TurnPhase.player,
        );

        final attack = CardInstance(
          data: CardData.fromJson({
            'id': 'attaque_test',
            'name_en': 'Test',
            'name_fr': 'Test',
            'description_en': 'Test',
            'description_fr': 'Test',
            'cost': 0,
            'type': 'attack',
            'rarity': 'common',
            'target': 'singleEnemy',
            'effects': [
              {'type': 'damage', 'value': 999},
            ],
          }),
        );
        final skill = CardInstance(
          data: CardData.fromJson({
            'id': 'competence_test',
            'name_en': 'Test',
            'name_fr': 'Test',
            'description_en': 'Test',
            'description_fr': 'Test',
            'cost': 0,
            'type': 'skill',
            'rarity': 'common',
            'target': 'self',
            'effects': [
              {'type': 'armor', 'value': 0},
            ],
          }),
        );

        deckNotifier.initializeStarterDeck([attack, skill]);
        deckNotifier.startCombat(
            handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
        deckNotifier.state =
            deckNotifier.state.copyWith(hand: [attack, skill]);

        combatController.applyPlayerCardPlay(attack);

        int charge() => runController.currentState.heroStats.statuses
            .singleWhere((s) => s.id == 'shuriken_charge')
            .value;
        expect(runController.currentState.heroStats.armure, 1);
        expect(charge(), 1);
        expect(combatController.currentState.enemies.map((e) => e.id),
            [sturdy.id]);
        expect(combatController.currentState.defeatedEnemies.map((e) => e.id),
            [frail.id]);
        expect(
            container.read(deckProvider).discardPile.map((c) => c.data.id),
            contains('attaque_test'));

        combatController.applyPlayerCardPlay(skill);

        expect(runController.currentState.heroStats.armure, 2);
        expect(charge(), 1);
      },
    );

    test(
      'initializeCombat has null selectedEnemyId and does not auto-select on enemy death',
      () {
        final container = ProviderContainer();
        final combatController = container.read(combatProvider.notifier);
        final runController = container.read(runProvider.notifier);
        runController.startNewRun(paladinHero);

        final enemy1 = EnemyInstance(
          data: goblinData,
          stats: EntityStats(
            maxPv: 20,
            currentPv: 20,
            armure: 0,
            might: 5,
          ),
        );
        final enemy2 = EnemyInstance(
          data: orcData,
          stats: EntityStats(
            maxPv: 30,
            currentPv: 30,
            armure: 0,
            might: 8,
          ),
        );

        combatController.state = CombatState(
          enemies: [enemy1, enemy2],
          selectedEnemyId: null,
          turnPhase: TurnPhase.player,
        );
        expect(combatController.currentState.selectedEnemyId, isNull);

        // Explicitly select enemy1
        final actualEnemy1Id = enemy1.id;
        combatController.selectEnemy(actualEnemy1Id);
        expect(combatController.currentState.selectedEnemyId, actualEnemy1Id);

        // Kill enemy1
        combatController.updateEnemyStats(
          actualEnemy1Id,
          EntityStats(maxPv: 20, currentPv: 0, armure: 0, might: 5),
        );
        runEnemyPhaseStart(combatController); // This will clean up dead enemies (enemy1)

        // enemy1 is dead, selectedEnemyId should now be null, NOT fallback to enemy2
        expect(combatController.currentState.selectedEnemyId, isNull);
      },
    );

    // P-53 (spec §4.7, §4.10) : la fermeture du tour du joueur, la chaîne du
    // Feu vague par vague, puis les autres statuts et le nettoyage des morts.
    group('Les charges au tour ennemi', () {
      final shipped = shippedChargeCatalog();
      final burn = shipped['burn']!;
      final shock = shipped['shock']!;

      late ProviderContainer container;
      late CombatController combat;
      late RunController run;

      setUp(() {
        container = ProviderContainer(
          overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
        );
        combat = container.read(combatProvider.notifier);
        run = container.read(runProvider.notifier);
        run.startNewRun(paladinHero);
      });

      tearDown(() => container.dispose());

      EnemyInstance foe(
        String id, {
        int burning = 0,
        int poison = 0,
        int pv = 200,
      }) {
        var stats = EntityStats(maxPv: pv, currentPv: pv, armure: 0, might: 0);
        if (burning > 0) {
          stats = ChargeRules.pose(stats, burn, burning, ChargeBearer.enemy);
        }
        if (poison > 0) {
          stats = stats.addStatus(StatusEffect(
            id: 'poison',
            name: 'Poison',
            type: StatusType.debuff,
            value: poison,
            duration: 2,
          ));
        }
        return EnemyInstance(id: id, data: goblinData, stats: stats);
      }

      void fight(List<EnemyInstance> row, {String? selected}) {
        combat.state = CombatState(
          enemies: row,
          selectedEnemyId: selected,
          turnPhase: TurnPhase.player,
        );
      }

      EnemyInstance byId(String id) =>
          combat.currentState.enemies.singleWhere((e) => e.id == id);
      int lost(String id) => 200 - byId(id).stats.currentPv;
      int fireOn(String id) => ChargeRules.points(byId(id).stats, 'burn');
      Iterable<String> rowIds() => combat.currentState.enemies.map((e) => e.id);

      void resolveRemainingWaves() {
        while (combat.resolveNextFireWave()) {}
      }

      void play(CardInstance card) {
        final deck = container.read(deckProvider.notifier);
        deck.initializeStarterDeck([card]);
        deck.startCombat(
            handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
        deck.state = deck.state.copyWith(hand: [card]);
        combat.applyPlayerCardPlay(card);
      }

      test('le Feu se resout avant le Poison', () {
        fight([foe('B', burning: 3, poison: 3, pv: 20)]);

        combat.startEnemyTurn();
        expect(byId('B').stats.currentPv, 20 - 12);
        final poison =
            byId('B').stats.statuses.singleWhere((s) => s.id == 'poison');
        expect((poison.value, poison.duration), (3, 2));

        resolveRemainingWaves();
        combat.resolveEnemyStatuses();
        expect(byId('B').stats.currentPv, 20 - 12 - 3);
      });

      // B168 : l'armure d'un ennemi retombe au début de son tour, dans
      // l'écriture même qui ouvre la phase (spec P-05 vague 5, A12).
      test('l armure d un ennemi retombe a 0 avant le Feu', () {
        final burning = foe('A', burning: 3, pv: 20);
        fight([
          burning.copyWith(stats: burning.stats.copyWith(armure: 5)),
        ]);

        combat.startEnemyTurn();
        expect(byId('A').stats.armure, 0);
        expect(byId('A').stats.currentPv, 20 - 12);
      });

      test('l armure gagnee en phase protege le tour du heros qui suit', () {
        fight([foe('A').copyWith(currentIntent: guardIntent(10))]);

        runEnemyPhaseStart(combat);
        combat.resolveEnemyIntent('A');
        expect(byId('A').stats.armure, 10);

        combat.endEnemyTurn();
        expect(byId('A').stats.armure, 10);

        combat.startEnemyTurn();
        expect(byId('A').stats.armure, 0);
      });

      test('les vagues une a une', () {
        fight([foe('A'), foe('B', burning: 9), foe('C')]);

        expect(combat.startEnemyTurn(), isTrue);
        final first = combat.currentState.fireWaveReport!;
        expect(first.wave, 1);
        final resolution = first.resolved.single;
        expect(
          (resolution.bearerId, resolution.tranches),
          ('B', 3),
        );
        expect(
          resolution.splashes.map((s) => (s.targetId, s.charge)),
          [('A', 3), ('C', 3)],
        );
        expect([lost('A'), lost('B'), lost('C')], [36, 36, 36]);

        expect(combat.resolveNextFireWave(), isTrue);
        expect(combat.currentState.fireWaveReport!.wave, 2);
        expect(combat.resolveNextFireWave(), isTrue);
        expect(combat.currentState.fireWaveReport!.wave, 3);
        expect(combat.resolveNextFireWave(), isFalse);
        expect(combat.currentState.fireWaveReport, isNull);
        expect([lost('A'), lost('B'), lost('C')], [48, 64, 48]);
      });

      test('cleanDeadEnemies apres les statuts, la rangee se resserre', () {
        fight([foe('A', pv: 20), foe('B', burning: 9), foe('C')]);

        combat.startEnemyTurn();
        expect(byId('A').stats.currentPv, 0);
        resolveRemainingWaves();
        expect(rowIds(), ['A', 'B', 'C']);

        combat.resolveEnemyStatuses();
        expect(rowIds(), ['B', 'C']);
        expect(
          combat.currentState.defeatedEnemies.map((e) => e.id),
          ['A'],
        );
      });

      test('un porteur que son Poison acheve a son tour explose quand meme',
          () {
        fight([
          foe('A'),
          foe('B', burning: 3, poison: 15, pv: 20),
          foe('C'),
        ]);

        combat.startEnemyTurn();
        expect([lost('A'), lost('C')], [12, 12]);
        expect([fireOn('A'), fireOn('C')], [1, 1]);
        expect(byId('B').stats.currentPv, greaterThan(0));

        resolveRemainingWaves();
        combat.resolveEnemyStatuses();

        // Le point de Feu de chaque voisin, sous le seuil, fait
        // halfUp(1 × 4, 50) = 2 à la vague 2.
        expect([lost('A'), lost('C')], [12 + 2, 12 + 2]);
        expect([fireOn('A'), fireOn('C')], [0, 0]);
        expect(rowIds(), ['A', 'C']);
        expect(
          combat.currentState.defeatedEnemies.map((e) => e.id),
          ['B'],
        );
      });

      test('un ennemi tue par une carte perd son Feu sans exploser', () {
        fight(
          [foe('A'), foe('B', burning: 3, pv: 6), foe('C')],
          selected: 'B',
        );

        play(CardInstance(
          data: const CardData(
            id: 'strike',
            nameEn: 'Strike',
            nameFr: 'Frappe',
            cost: 0,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [CardEffect(type: 'damage', value: 6)],
          ),
        ));
        expect(rowIds(), ['A', 'C']);

        expect(combat.startEnemyTurn(), isFalse);
        expect([lost('A'), lost('C')], [0, 0]);
      });

      test('les deux fermetures de phase', () {
        fight([foe('A')]);
        void charge() {
          combat.updateEnemyStats(
            'A',
            ChargeRules.pose(byId('A').stats, shock, 3, ChargeBearer.enemy),
          );
          run.updateHeroStats(
            (s) => ChargeRules.pose(s, shock, 3, ChargeBearer.hero),
          );
        }

        (int, ChargeState) onFoe() => (
              ChargeRules.points(byId('A').stats, 'shock'),
              byId('A').stats.charges['shock']!.state,
            );
        (int, ChargeState) onHero() => (
              ChargeRules.points(run.currentState.heroStats, 'shock'),
              run.currentState.heroStats.charges['shock']!.state,
            );

        charge();
        expect(onFoe(), (3, ChargeState.brokenActive));
        expect(onHero(), (3, ChargeState.brokenActive));

        combat.startEnemyTurn();
        expect(onFoe(), (0, ChargeState.none));
        expect(onHero(), (0, ChargeState.none));

        charge();
        expect(onFoe(), (3, ChargeState.brokenActive));
        expect(onHero(), (3, ChargeState.brokenActive));

        combat.endEnemyTurn();
        expect(onFoe(), (0, ChargeState.none));
        expect(onHero(), (0, ChargeState.none));
      });

      test('le Feu d une explosion ne recoit aucun bonus de Puissance', () {
        run.updateHeroStats(
          (s) => s.copyWith(might: 2, mightTargets: {MightTarget.alteration}),
        );
        fight([foe('A'), foe('B'), foe('C')], selected: 'B');

        play(CardInstance(
          data: const CardData(
            id: 'allumage_test',
            cost: 0,
            type: CardType.skill,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [
              CardEffect(
                  type: 'apply_status',
                  value: 3,
                  statusId: 'burn',
                  mightRatio: 1),
            ],
          ),
        ));
        expect(fireOn('B'), 3 + 2);

        combat.startEnemyTurn();
        expect([fireOn('A'), fireOn('C')], [1, 1]);
      });

      // Un ennemi qui porte déjà `points` de Gel, et une intention en cours.
      EnemyInstance frozenFoe(
        String id, {
        int points = 3,
        bool withIntent = true,
        int burning = 0,
        int poison = 0,
      }) {
        final base = foe(id, burning: burning, poison: poison);
        return base.copyWith(
          stats: ChargeRules.pose(
            base.stats,
            shipped['freeze']!,
            points,
            ChargeBearer.enemy,
          ),
          currentIntent: attackIntent(10),
          clearIntent: !withIntent,
          intentStep: 1,
        );
      }

      test('l ennemi gele ne resout rien et consomme son gel', () {
        fight([
          frozenFoe('A'),
          frozenFoe('B', points: 2),
        ]);
        final pv = run.currentState.heroStats.currentPv;
        expect(byId('A').skipsAction, isTrue);

        runEnemyPhaseStart(combat);
        // Un Gel sous le seuil décline d'un point, à la phase de son porteur.
        expect(ChargeRules.points(byId('B').stats, 'freeze'), 1);

        combat.resolveEnemyIntent('A');
        expect(run.currentState.heroStats.currentPv, pv);
        expect(byId('A').skipsAction, isFalse);

        combat.endEnemyTurn();
        expect(byId('A').currentIntent, goblinData.intents[1]);
      });

      test('ses statuts se resolvent quand meme', () {
        fight([frozenFoe('A', burning: 3, poison: 3)]);
        final pv = run.currentState.heroStats.currentPv;

        runEnemyPhaseStart(combat);
        expect(lost('A'), 15);

        combat.resolveEnemyIntent('A');
        expect(run.currentState.heroStats.currentPv, pv);
        expect(lost('A'), 15);
      });

      test('un ennemi gele sans intention consomme son gel', () {
        fight([frozenFoe('A', withIntent: false)]);
        expect(byId('A').currentIntent, isNull);
        expect(byId('A').skipsAction, isTrue);

        combat.resolveEnemyIntent('A');

        expect(byId('A').skipsAction, isFalse);
      });

      test('un combat de boss : chaque ennemi a 6 ; une elite a 3', () {
        List<int> thresholds(MapNodeType type, int act) {
          combat.initializeCombat(1, type, [goblinData, bossTest], act: act);
          return [
            for (final enemy in combat.currentState.enemies)
              ChargeRules.linesFor(
                ChargeRules.pose(
                  enemy.stats,
                  shipped['freeze']!,
                  2,
                  ChargeRules.bearerOf(enemy),
                ),
              ).single.threshold,
          ];
        }

        final boss = thresholds(MapNodeType.boss, 6);
        expect(boss, isNotEmpty);
        expect(boss.every((t) => t == 6), isTrue);

        final elite = thresholds(MapNodeType.elite, 1);
        expect(elite, isNotEmpty);
        expect(elite.every((t) => t == 3), isTrue);
      });

      test('Nova de givre pose le Gel sur chaque ennemi, au seuil de son porteur',
          () {
        final json = jsonDecode(
          File('assets/data/cards/mana_flux/frost_nova.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        final nova = CardData.fromJson(json);
        final points = nova.effects.single.value;
        fight([foe('A'), foe('B').copyWith(isBoss: true)]);

        play(CardInstance(data: nova));

        (String, int, int) freezeOn(String id) {
          final line = ChargeRules.linesFor(byId(id).stats).single;
          return (line.chargeId, line.points, line.threshold);
        }

        expect(freezeOn('A'), ('freeze', points, 3));
        expect(freezeOn('B'), ('freeze', points, 6));
      });
    });

    group('Un combat fini a la phase ennemie ne rouvre aucun tour', () {
      late ProviderContainer container;
      late CombatController combat;
      late RunController run;
      late DeckNotifier deck;

      setUp(() {
        container = ProviderContainer(
          overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
        );
        combat = container.read(combatProvider.notifier);
        run = container.read(runProvider.notifier);
        deck = container.read(deckProvider.notifier);
        run.startNewRun(paladinHero);
        deck.initializeStarterDeck([
          for (var i = 0; i < 10; i++)
            CardInstance(
              data: CardData(
                id: 'c$i',
                nameEn: 'c$i',
                nameFr: 'c$i',
                cost: 1,
                type: CardType.skill,
                rarity: CardRarity.common,
                target: CardTarget.self,
                effects: const [],
              ),
            ),
        ]);
        deck.startCombat(
            handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
      });

      tearDown(() => container.dispose());

      StatusEffect status(String id, int value) => StatusEffect(
            id: id,
            name: id,
            type: id == 'poison' ? StatusType.debuff : StatusType.buff,
            value: value,
            duration: 3,
          );

      /// Le dernier ennemi, que son Poison acheve au debut de la phase
      /// ennemie : la victoire est constatee par le nettoyage des morts.
      void winByPoison() {
        combat.state = CombatState(
          enemies: [
            EnemyInstance(
              id: 'A',
              data: goblinData,
              stats: EntityStats(maxPv: 3, currentPv: 3, armure: 0, might: 0)
                  .addStatus(status('poison', 3)),
            ),
          ],
          turnPhase: TurnPhase.player,
        );
        runEnemyPhaseStart(combat);
        expect(combat.currentState.isCombatEnded, isTrue);
        expect(combat.currentState.isVictory, isTrue);
      }

      /// Le heros, a 3 PV, que l attaque du seul ennemi acheve.
      void dieFromIntent() {
        run.updateHeroStats((s) => s.copyWith(currentPv: 3, currentMana: 0));
        combat.state = CombatState(
          enemies: [
            EnemyInstance(
              id: 'A',
              data: goblinData,
              stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
              currentIntent: attackIntent(5),
            ),
          ],
          turnPhase: TurnPhase.player,
        );
        runEnemyPhaseStart(combat);
        combat.resolveEnemyIntent('A');
        expect(run.currentState.isDead, isTrue);
      }

      /// La fin de phase ennemie telle que l ecran l enchaine.
      void endEnemyPhase() {
        combat.endEnemyTurn();
        combat.startPlayerTurn();
      }

      test('le compte des tours ne bouge plus', () {
        winByPoison();
        final turn = combat.currentState.turnCount;

        endEnemyPhase();

        expect(combat.currentState.turnCount, turn);
      });

      test('le Poison du heros ne le tue pas apres sa victoire', () {
        run.updateHeroStats((s) => s.copyWith(currentPv: 2));
        run.addStatus(status('poison', 5));
        winByPoison();

        endEnemyPhase();

        expect(run.currentState.heroStats.currentPv, 2);
        expect(run.currentState.isDead, isFalse);
      });

      test('la Source de Vie ne soigne pas un tour de trop', () {
        run.updateHeroStats((s) => s.copyWith(currentPv: 50));
        run.addStatus(status('hp_regen', 2));
        winByPoison();

        endEnemyPhase();

        expect(run.currentState.heroStats.currentPv, 50);
        final regen = run.currentState.heroStats.statuses
            .singleWhere((s) => s.id == 'hp_regen');
        expect(regen.duration, 3);
      });

      test('aucune carte n est piochee', () {
        winByPoison();

        endEnemyPhase();

        expect(deck.state.hand, isEmpty);
      });

      test('le heros mort ne recoit ni tour, ni Mana, ni pioche', () {
        dieFromIntent();
        final turn = combat.currentState.turnCount;

        endEnemyPhase();

        expect(combat.currentState.turnCount, turn);
        expect(run.currentState.heroStats.currentMana, 0);
        expect(deck.state.hand, isEmpty);
      });

      test('un soin de debut de tour ne ranime pas le heros mort', () {
        container.read(inventoryProvider.notifier).addRelic(const RelicData(
              id: 'soin_de_debut_de_tour',
              nameEn: 'Start of turn heal',
              nameFr: 'Soin de debut de tour',
              trigger: RelicTrigger.startOfTurn,
              effectType: 'heal',
              value: 5,
              rarity: RelicRarity.common,
              emoji: '+',
            ));
        dieFromIntent();

        endEnemyPhase();

        expect(run.currentState.heroStats.currentPv, 0);
        expect(run.currentState.isDead, isTrue);
      });

      test('un combat qui continue rouvre bien le tour', () {
        combat.state = CombatState(
          enemies: [
            EnemyInstance(
              id: 'A',
              data: goblinData,
              stats: EntityStats(maxPv: 30, currentPv: 30, armure: 0, might: 0),
            ),
          ],
          turnPhase: TurnPhase.player,
        );
        run.updateHeroStats((s) => s.copyWith(currentPv: 50));
        run.addStatus(status('hp_regen', 2));
        runEnemyPhaseStart(combat);
        final turn = combat.currentState.turnCount;

        endEnemyPhase();

        expect(combat.currentState.turnCount, turn + 1);
        expect(run.currentState.heroStats.currentPv, 52);
        expect(deck.state.hand, hasLength(5));
      });

      StatusEffect mark(int value, int duration) =>
          EffectResolver.createStatus('mark', value, duration)!;

      /// [stats], 3 points de Feu poses : 12 degats a la premiere vague.
      EntityStats burning(EntityStats stats) => ChargeRules.pose(
            stats,
            shippedChargeCatalog()['burn']!,
            3,
            ChargeBearer.enemy,
          );

      void oneFoe(EntityStats stats, {EnemyIntent? intent}) =>
          combat.state = CombatState(
            enemies: [
              EnemyInstance(
                id: 'A',
                data: goblinData,
                stats: stats,
                currentIntent: intent,
              ),
            ],
            turnPhase: TurnPhase.player,
          );

      test(
          'le Feu et le Poison du heros passent avant la marque : le dernier '
          'ennemi tue, la marque ne frappe pas, meme due et mortelle', () {
        run.updateHeroStats((s) => s.copyWith(currentPv: 10));
        run.addStatus(mark(40, 1));
        oneFoe(
          burning(EntityStats(maxPv: 5, currentPv: 5, armure: 0, might: 5)
              .addStatus(status('poison', 3))),
          intent: attackIntent(5),
        );

        runEnemyPhaseStart(combat);

        expect(combat.currentState.isVictory, isTrue);
        expect(run.currentState.isDead, isFalse);
        expect(run.currentState.heroStats.currentPv, 10);
        expect(combat.enemyActions(), isEmpty);
      });

      test(
          'le dernier ennemi survit au Feu et au Poison, la marque tue le '
          'heros : ni marque de plus, ni action, ni tour', () {
        run.updateHeroStats((s) => s.copyWith(currentPv: 10, currentMana: 0));
        run.addStatus(mark(40, 1));
        oneFoe(
          burning(EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5)
              .addStatus(status('poison', 3))),
          intent: attackIntent(5),
        );

        expect(combat.startEnemyTurn(), isTrue);
        while (combat.resolveNextFireWave()) {}
        combat.resolveEnemyStatuses();
        expect(combat.currentState.enemies.single.stats.currentPv, 5);
        expect(run.currentState.heroStats.currentPv, 10);

        expect(combat.strikeNextMark(), isTrue);
        expect(run.currentState.isDead, isTrue);
        final combatThen = combat.currentState;
        final runThen = run.currentState;

        expect(combat.strikeNextMark(), isFalse);
        expect(combat.enemyActions(), isEmpty);
        endEnemyPhase();

        // Plus aucun pas n ecrit, ni chez les ennemis ni chez le heros.
        expect(combat.currentState, same(combatThen));
        expect(run.currentState, same(runThen));
        expect(combat.currentState.enemies.single.stats.currentPv, 5);
        expect(combat.currentState.isCombatEnded, isFalse);
        expect(combat.currentState.isVictory, isFalse);
        expect(deck.state.hand, isEmpty);
      });

      test('le dernier ennemi mort au tour du heros, la marque ne frappe pas',
          () {
        run.addStatus(mark(40, 1));
        oneFoe(EntityStats(maxPv: 20, currentPv: 0, armure: 0, might: 0));
        combat.cleanDeadEnemies();
        expect(combat.currentState.isVictory, isTrue);
        final combatThen = combat.currentState;
        final runThen = run.currentState;

        runEnemyPhase(combat);
        endEnemyPhase();

        expect(combat.currentState, same(combatThen));
        expect(run.currentState, same(runThen));
        expect(run.currentState.heroStats.currentPv, 100);
      });

      test(
          'sur un ennemi, la meme regle a la fin de sa phase ; le dernier '
          'mort, ni tirage, ni tour', () {
        final announced = guardIntent(10);
        oneFoe(
          EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0)
              .addStatus(mark(30, 2))
              .addStatus(mark(60, 3)),
          intent: announced,
        );
        EnemyInstance a() => combat.currentState.enemies.single;
        void phase({EnemyIntent? intent}) {
          if (intent != null) {
            combat.updateEnemy(a().copyWith(currentIntent: intent));
          }
          runEnemyPhase(combat);
          expect(a().stats.statuses.map((s) => s.value).last, 60);
          endEnemyPhase();
        }

        phase();
        expect(a().stats.currentPv, 50);

        // Son Armure, gagnee dans la phase, en absorbe 10.
        phase(intent: guardIntent(10));
        expect(a().stats.currentPv, 30);
        expect(a().stats.armure, 0);
        expect(a().stats.statuses.single.duration, 1);

        final turn = combat.currentState.turnCount;
        final hand = deck.state.hand;
        phase(intent: guardIntent(10));
        expect(combat.currentState.enemies, isEmpty);
        expect(combat.currentState.isVictory, isTrue);
        expect(combat.currentState.turnCount, turn);
        expect(deck.state.hand, same(hand));
      });

      test('une marque tue un ennemi : il part avant le tirage des autres',
          () {
        final announced = attackIntent(5);
        combat.state = CombatState(
          enemies: [
            for (final id in ['A', 'B'])
              EnemyInstance(
                id: id,
                data: goblinData,
                stats:
                    EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
                currentIntent: announced,
              ),
          ],
          turnPhase: TurnPhase.player,
        );
        combat.updateEnemyStats(
          'A',
          combat.currentState.enemies.first.stats.addStatus(mark(20, 1)),
        );
        final turn = combat.currentState.turnCount;

        runEnemyPhase(combat);
        endEnemyPhase();

        expect(combat.currentState.enemies.single.id, 'B');
        expect(combat.currentState.defeatedEnemies.single.id, 'A');
        expect(
          combat.currentState.enemies.single.currentIntent,
          same(goblinData.intents.first),
        );
        expect(combat.currentState.turnCount, turn + 1);
      });
    });

    group('La marque', () {
      late ProviderContainer container;
      late CombatController combat;
      late RunController run;

      setUp(() {
        container = ProviderContainer(
          overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
        );
        combat = container.read(combatProvider.notifier);
        run = container.read(runProvider.notifier);
        run.startNewRun(paladinHero);
      });

      tearDown(() => container.dispose());

      EnemyIntent markIntent(int value, int duration) => EnemyIntent([
            EnemyEffect(
              CardEffect(
                type: 'apply_status',
                value: value,
                statusId: 'mark',
                duration: duration,
              ),
              EnemyEffectTarget.hero,
            ),
          ]);

      EnemyInstance foe(String id, {EnemyIntent? intent, int armor = 0}) =>
          EnemyInstance(
            id: id,
            data: goblinData,
            stats:
                EntityStats(maxPv: 20, currentPv: 20, armure: armor, might: 0),
            currentIntent: intent,
          );

      void fight(List<EnemyInstance> row) => combat.state =
          CombatState(enemies: row, turnPhase: TurnPhase.player);

      void markHero(int value, int duration) =>
          run.addStatus(EffectResolver.createStatus('mark', value, duration)!);

      EntityStats hero() => run.currentState.heroStats;
      List<(int, int)> marks() => [
            for (final s in hero().statuses)
              if (s.id == 'mark') (s.value, s.duration),
          ];

      for (final stepped in [true, false]) {
        test(
            'posee en phase ennemie pour deux tours, elle frappe a la fin du '
            'deuxieme tour du heros, pas avant, que le pas soit appele apres '
            'les statuts ennemis ou que les actions la frappent '
            '(${stepped ? 'le pas' : 'les actions'})', () {
          /// La fin du tour du heros ; rend le nombre de coups vus par le pas.
          int endHeroTurn() {
            combat.startEnemyTurn();
            while (combat.resolveNextFireWave()) {}
            combat.resolveEnemyStatuses();
            var struck = 0;
            if (stepped) {
              while (combat.strikeNextMark()) {
                struck++;
              }
            } else {
              combat.enemyActions().toList();
            }
            // Un pas de plus ne frappe plus, ni ne decompte.
            expect(combat.strikeNextMark(), isFalse);
            return struck;
          }

          void nextTurn() {
            combat.endEnemyTurn();
            combat.startPlayerTurn();
          }

          fight([foe('A', intent: markIntent(40, 2))]);
          endHeroTurn();
          combat.resolveEnemyIntent('A');
          expect(marks(), [(40, 2)]);
          nextTurn();
          expect(marks(), [(40, 2)]);

          expect(endHeroTurn(), 0);
          expect(marks(), [(40, 1)]);
          expect(hero().currentPv, 100);
          nextTurn();

          expect(endHeroTurn(), stepped ? 1 : 0);
          expect(marks(), isEmpty);
          expect(hero().currentPv, 60);
        });
      }

      // Le pas court a chaque fin de tour : il ne fait que frapper, et
      // `startEnemyTurn` ouvre la phase.
      test('sans marque, le pas n ecrit rien', () {
        fight([foe('A', armor: 5)]);
        final combatThen = combat.currentState;
        final runThen = run.currentState;

        expect(combat.strikeNextMark(), isFalse);

        expect(combat.currentState, same(combatThen));
        expect(run.currentState, same(runThen));
      });

      test(
          'l Armure du tour l absorbe ; ni critique, ni Vulnerable, ni '
          'Foudre, ni Ferveur', () {
        run.startNewRun(
          paladinHero,
          PassiveData(
            id: 'fervor',
            trigger: RelicTrigger.onDamageTaken,
            effectType: 'fervor',
            value: 1,
            duration: 2,
          ),
        );
        run.updateHeroStats(
          (s) => ChargeRules.pose(
            s.copyWith(armure: 26, critChance: 100),
            shippedChargeCatalog()['shock']!,
            3,
            ChargeBearer.hero,
          ),
        );
        run.addStatus(EffectResolver.createStatus('vulnerable', 2, 3)!);
        markHero(40, 1);
        fight([foe('A')]);
        combat.startEnemyTurn();

        expect(combat.strikeNextMark(), isTrue);

        expect(hero().armure, 0);
        expect(hero().currentPv, 100 - (40 - 26));
        expect(hero().lastActionWasCrit, isFalse);
        expect(hero().chargeHits, isEmpty);
        expect(hero().statuses.where((s) => s.id == 'might'), isEmpty);
      });

      test(
          'deux marques du meme soir frappent en deux pas, dans l ordre de '
          'pose ; la seconde ne frappe pas un mort', () {
        markHero(10, 1);
        markHero(5, 2);
        markHero(20, 1);
        fight([foe('A')]);
        combat.startEnemyTurn();

        expect(combat.strikeNextMark(), isTrue);
        expect(hero().currentPv, 90);
        expect(marks(), [(5, 1), (20, 0)]);
        expect(combat.strikeNextMark(), isTrue);
        expect(hero().currentPv, 70);
        expect(marks(), [(5, 1)]);
        expect(combat.strikeNextMark(), isFalse);

        run.updateHeroStats(
          (s) => s.copyWith(statuses: const [], currentPv: 10, armure: 0),
        );
        markHero(10, 1);
        markHero(20, 1);
        fight([foe('A')]);
        combat.startEnemyTurn();

        expect(combat.strikeNextMark(), isTrue);
        expect(run.currentState.isDead, isTrue);
        final dead = run.currentState;
        expect(combat.strikeNextMark(), isFalse);
        expect(combat.startEnemyTurn(), isFalse);
        expect(run.currentState, same(dead));
      });

      test('elle frappe apres la mort de celui qui l a posee', () {
        fight([foe('A', intent: markIntent(40, 1)), foe('B')]);
        combat.startEnemyTurn();
        combat.resolveEnemyIntent('A');
        combat.endEnemyTurn();
        combat.updateEnemyStats(
          'A',
          combat.currentState.enemies.first.stats.copyWith(currentPv: 0),
        );
        combat.cleanDeadEnemies();
        expect(combat.currentState.enemies.single.id, 'B');

        runEnemyPhaseStart(combat);

        expect(hero().currentPv, 60);
      });
    });
  });

  group('CombatController — moitié joueur du cycle de tour', () {
    // `paladinHero`, `goblinData` et `orcData` sont déclarés à l'intérieur du
    // groupe `CombatController Tests`. Ce groupe étant un frère, il ne les voit
    // pas : il déclare donc son propre héros.
    final paladinHero = HeroData(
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

    const ironTalisman = RelicData(
      id: 'iron_talisman',
      nameEn: 'Iron Talisman',
      nameFr: 'Talisman de Fer',
      trigger: RelicTrigger.startOfTurn,
      effectType: 'gain_armor',
      value: 2,
      rarity: RelicRarity.common,
      emoji: '🪙',
    );

    CardInstance card(String id) => CardInstance(
          data: CardData(
            id: id,
            nameEn: id,
            nameFr: id,
            cost: 1,
            type: CardType.skill,
            rarity: CardRarity.common,
            target: CardTarget.self,
            effects: const [],
          ),
        );

    test('startPlayerTurn exécute la relique startOfTurn ET la pioche', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final runController = container.read(runProvider.notifier);
      final deckNotifier = container.read(deckProvider.notifier);
      final combatController = container.read(combatProvider.notifier);

      runController.startNewRun(paladinHero);
      container.read(inventoryProvider.notifier).addRelic(ironTalisman);
      deckNotifier.initializeStarterDeck(List.generate(10, (i) => card('c$i')));
      deckNotifier.startCombat(handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);

      combatController.startPlayerTurn();

      // Moitié « run » : mana restauré au max et armure de la relique appliquée.
      expect(runController.currentState.heroStats.currentMana,
          runController.currentState.heroStats.maxMana);
      expect(runController.currentState.heroStats.armure, 2);
      // Moitié « deck » : la main vaut cardsPerTurn.
      expect(deckNotifier.state.hand.length, 5);
    });

    test('startPlayerTurn pioche cardsPerTurn, pas 5 en dur', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final runController = container.read(runProvider.notifier);
      final deckNotifier = container.read(deckProvider.notifier);
      final combatController = container.read(combatProvider.notifier);

      runController.startNewRun(paladinHero);
      runController.applyRunRuleModifier(cardsPerTurnAcc: 1);
      deckNotifier.initializeStarterDeck(List.generate(10, (i) => card('c$i')));
      deckNotifier.startCombat(handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);

      combatController.startPlayerTurn();

      expect(deckNotifier.state.hand.length, 6);
    });

    test('startPlayerCombat ouvre le combat et tire la main de départ', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final runController = container.read(runProvider.notifier);
      final deckNotifier = container.read(deckProvider.notifier);
      final combatController = container.read(combatProvider.notifier);

      runController.startNewRun(paladinHero);
      deckNotifier.initializeStarterDeck(List.generate(10, (i) => card('c$i')));
      // Statut résiduel d'un combat précédent : startCombat doit le nettoyer.
      runController.addStatus(const StatusEffect(
        id: 'poison',
        name: 'Poison',
        type: StatusType.debuff,
        value: 3,
        duration: 3,
      ));

      combatController.startPlayerCombat();

      // Cible le poison plutôt que `isEmpty` : le test resterait vrai si un
      // passif ou une relique ajoutait un statut au début du combat.
      expect(
        runController.currentState.heroStats.statuses
            .any((s) => s.id == 'poison'),
        isFalse,
      );
      expect(runController.currentState.heroStats.currentMana,
          runController.currentState.heroStats.maxMana);
      expect(deckNotifier.state.hand.length, 5);
      expect(deckNotifier.state.drawPile.length, 5);
      expect(deckNotifier.state.reshuffleCount, 0);
    });
  });

  group('Le plateau a cinq places et six ennemis (P-05 vague 4)', () {
    final paladinHero = HeroData(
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
    final pion = EnemyData(
      id: 'pion',
      maxHp: 4,
      baseDamage: 1,
      spritePath: '',
      intents: [attackIntent(1)],
    );
    final ratPion = EnemyData(
      id: 'pion',
      maxHp: 4,
      baseDamage: 1,
      spritePath: '',
      place: 0.5,
      intents: [attackIntent(1)],
    );
    final slime = EnemyData(
      id: 'slime',
      maxHp: 18,
      baseDamage: 4,
      spritePath: '',
      intents: [attackIntent(4)],
    );
    final rat = EnemyData(
      id: 'rat',
      maxHp: 8,
      baseDamage: 3,
      spritePath: '',
      place: 0.5,
      intents: [attackIntent(3)],
    );

    late ProviderContainer container;
    late CombatController combat;

    setUp(() {
      container =
          ProviderContainer(overrides: [shippedEncounterRulesOverride()]);
      addTearDown(container.dispose);
      container.read(runProvider.notifier).startNewRun(paladinHero);
      combat = container.read(combatProvider.notifier);
    });

    EnemyInstance instance(String id, EnemyData data) => EnemyInstance(
          id: id,
          data: data,
          stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0),
        );

    List<EnemyInstance> row(String prefix, EnemyData data, int n) =>
        [for (var i = 1; i <= n; i++) instance('$prefix$i', data)];

    void setBoard(List<EnemyInstance> enemies, List<EnemyInstance> pending) {
      combat.state = CombatState(
        enemies: enemies,
        pendingEnemies: pending,
        turnPhase: TurnPhase.player,
      );
    }

    void kill(String id) {
      final target = combat.currentState.enemies.firstWhere((e) => e.id == id);
      combat.updateEnemyStats(id, target.stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
    }

    List<String> ids(List<EnemyInstance> list) => [for (final e in list) e.id];

    test('l ouverture : cinq ennemis d une place, les suivants en reserve', () {
      // A l acte 30, six places au moins (A5).
      combat.initializeCombat(1, MapNodeType.combat, [pion], act: 30);

      final state = combat.currentState;
      expect(state.enemies.length, 5);
      expect(state.enemies.every((e) => e.currentIntent != null), isTrue);
      expect(state.pendingEnemies, isNotEmpty);
      expect(state.pendingEnemies.every((e) => e.currentIntent == null), isTrue);
    });

    test('l ouverture : six rats sur le plateau, les autres en reserve', () {
      combat.initializeCombat(1, MapNodeType.combat, [ratPion], act: 30);

      final state = combat.currentState;
      expect(state.enemies.length, 6);
      expect(state.pendingEnemies.length, greaterThanOrEqualTo(6));
    });

    test('un mort d une place fait entrer deux rats', () {
      setBoard(
        row('s', slime, 5),
        [instance('r1', rat), instance('r2', rat), instance('s6', slime)],
      );

      kill('s1');

      final state = combat.currentState;
      expect(ids(state.enemies), ['s2', 's3', 's4', 's5', 'r1', 'r2']);
      expect(ids(state.pendingEnemies), ['s6']);
    });

    test('la file stricte : une tete d une place bloque les rats qui la suivent', () {
      setBoard(
        [...row('s', slime, 4), instance('r1', rat), instance('r2', rat)],
        [instance('s5', slime), instance('r3', rat)],
      );

      kill('r1');

      final state = combat.currentState;
      expect(state.enemies.length, 5);
      expect(ids(state.pendingEnemies), ['s5', 'r3']);
    });

    test('un ennemi d une place attend la place que deux rats liberent', () {
      setBoard(
        [...row('s', slime, 4), instance('r1', rat), instance('r2', rat)],
        [instance('s5', slime), instance('r3', rat)],
      );
      kill('r1');

      kill('r2');

      final state = combat.currentState;
      expect(state.enemies.any((e) => e.id == 's5'), isTrue);
      expect(
        state.enemies.firstWhere((e) => e.id == 's5').currentIntent,
        isNotNull,
      );
      expect(ids(state.pendingEnemies), ['r3']);
    });

    test('six ennemis d une place poses par le debug, puis un mort : personne n entre', () {
      setBoard(row('s', slime, 6), [instance('s7', slime)]);

      kill('s1');

      final state = combat.currentState;
      expect(state.enemies.length, 5);
      expect(state.pendingEnemies.length, 1);
    });

    test('la victoire attend la reserve vide', () {
      setBoard([instance('r1', rat)], [instance('r2', rat)]);

      kill('r1');

      expect(combat.currentState.isCombatEnded, isFalse);
      expect(ids(combat.currentState.enemies), ['r2']);

      kill('r2');

      expect(combat.currentState.isCombatEnded, isTrue);
      expect(combat.currentState.isVictory, isTrue);
    });
  });

  group('Le choix d intention (P-05 vague 5)', () {
    const berserker = HeroData(
      id: 'berserker',
      classCard: 'berserker.png',
      maxHp: 80,
      maxMana: 3,
    );

    /// Le Rat de test tel que l'alpha l'invoque : le `pack` de l'alpha en plus.
    final EnemyData packRat = ratTest.withTraits([const PackTrait(1)]);

    late ProviderContainer container;
    late CombatController combat;

    /// Un combat neuf, son dé remplacé par [dice].
    void start([Random? dice]) {
      container = ProviderContainer(overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(dice ?? Random(0)),
      ]);
      container.read(runProvider.notifier).startNewRun(berserker);
      combat = container.read(combatProvider.notifier);
    }

    tearDown(() => container.dispose());

    void pose(
      List<EnemyInstance> enemies, {
      List<EnemyInstance> pending = const [],
    }) {
      combat.state = CombatState(
        enemies: PackRules.refresh(enemies),
        pendingEnemies: pending,
      );
    }

    EnemyInstance byId(String id) =>
        combat.currentState.enemies.singleWhere((e) => e.id == id);

    List<String> ids() => [for (final e in combat.currentState.enemies) e.id];

    void kill(String id) {
      combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
    }

    EnemyIntent summoning() => alphaTest.intents.first;
    EnemyIntent biting() => alphaTest.intents.last;

    /// L'alpha [id], son intention [announced] posée telle quelle.
    EnemyInstance alpha(String id, EnemyIntent announced) =>
        instance(alphaTest, id: id).copyWith(currentIntent: announced);

    EnemyInstance rat(String id, {String? of = 'A'}) =>
        combat.rollIntent(instance(packRat, id: id, summonerId: of));

    test('pondere sur graine : la suite exacte', () {
      start(ScriptedRandom([0, 1, 2, 0]));
      expect([for (final intent in wolfTest.intents) intent.weight], [2, 1]);

      var wolf = instance(wolfTest, id: 'W');
      final drawn = <EnemyIntent>[];
      for (var i = 0; i < 4; i++) {
        wolf = combat.rollIntent(wolf);
        drawn.add(wolf.currentIntent!);
      }

      const expected = [0, 0, 1, 0];
      for (var i = 0; i < expected.length; i++) {
        expect(drawn[i], same(wolfTest.intents[expected[i]]), reason: '$i');
      }
      expect(wolf.intentStep, 0);
    });

    test('pondere : frequences 2/3 et 1/3 sur 3000 tirages', () {
      start(Random(42));
      final wolf = instance(wolfTest, id: 'W');

      var bites = 0;
      for (var i = 0; i < 3000; i++) {
        if (identical(combat.rollIntent(wolf).currentIntent,
            wolfTest.intents[0])) {
          bites++;
        }
      }

      expect(bites / 3000, inInclusiveRange(0.63, 0.70));
    });

    test('cycle inchange : le pas suivant, modulo', () {
      // Un dé vide lève à son premier tirage : le cycle ne le lit pas.
      start(ScriptedRandom(const []));
      expect(ratTest.intentModeAt(0), IntentMode.cycle);

      var rat = instance(ratTest, id: 'r');
      final steps = <int>[];
      for (var i = 0; i < 3; i++) {
        rat = combat.rollIntent(rat);
        steps.add(ratTest.intents.indexOf(rat.currentIntent!));
      }

      expect(steps, [0, 1, 0]);
      expect(rat.intentStep, 1);
    });

    test('condition a l ouverture : l invocateur entre en annoncant '
        'l invocation', () {
      start();
      // Un état périmé de six ennemis : l'alpha ne doit tirer que sur le
      // plateau des entrants, où il a la place.
      combat.state = CombatState(enemies: [
        for (var i = 0; i < 6; i++) instance(slimeTest, id: 'vieux$i'),
      ]);

      // L alpha de test prend deux places, ses Rats compris : l acte 6 en tire
      // deux au moins.
      combat.initializeCombat(1, MapNodeType.combat, [alphaTest], act: 6);

      final opened = combat.currentState.enemies.first;
      expect(opened.data.id, alphaTest.id);
      expect(opened.currentIntent, same(summoning()));
    });

    test('condition en fin de phase : deux invoques vivants, il mord', () {
      start();
      pose([alpha('A', summoning()), rat('r1'), rat('r2')]);

      combat.endEnemyTurn();

      expect(byId('A').currentIntent, same(biting()));
    });

    test('B171 : un invoque tue au tour du heros ne retire pas l intention '
        'annoncee', () {
      start();
      pose([alpha('A', biting()), rat('r1'), rat('r2')]);

      kill('r1');

      expect(ids(), ['A', 'r2']);
      expect(byId('A').currentIntent, same(biting()));
    });

    test('condition apres une mort en phase : l entrant de la reserve tire sur '
        'le plateau ou il arrive', () {
      start();
      // Au pas 1 de son cycle, il mordrait : la condition seule le fait
      // invoquer.
      final waiting = instance(alphaTest, id: 'A2').copyWith(intentStep: 1);
      pose(
        [
          for (final id in ['m1', 'm2', 'm3', 'm4'])
            combat.rollIntent(instance(slimeTest, id: id)),
        ],
        pending: [waiting],
      );

      kill('m1');

      expect(ids(), ['m2', 'm3', 'm4', 'A2']);
      expect(byId('A2').currentIntent, same(summoning()));
    });

    test('can_summon d un second invocateur ne compte pas les orphelins du '
        'premier', () {
      start();
      final second = instance(alphaTest, id: 'A2').copyWith(intentStep: 1);
      final board = [rat('r1'), rat('r2'), second];

      final rolled = combat.rollIntent(second, board: board);

      expect(PackRules.livingSummonsOf('A', board), 2);
      expect(PackRules.canSummon(second, board), isTrue);
      expect(rolled.currentIntent, same(summoning()));
    });

    test('can_summon lit la garde des six ennemis', () {
      start();
      final a = instance(alphaTest, id: 'A');
      final board = [
        a,
        rat('r1'),
        for (final id in ['f1', 'f2', 'f3', 'f4'])
          combat.rollIntent(instance(ratTest, id: id)),
      ];

      final rolled = combat.rollIntent(a, board: board);

      expect(board, hasLength(6));
      expect(PackRules.livingSummonsOf('A', board), 1);
      expect(PackRules.canSummon(a, board), isFalse);
      expect(rolled.currentIntent, same(biting()));
    });

    test('la condition ne lit ni l armure ni les statuts du heros', () {
      start();
      final run = container.read(runProvider.notifier);
      const weakness = StatusEffect(
        id: 'weakness',
        name: 'Faiblesse',
        type: StatusType.debuff,
        value: 1,
        duration: 2,
      );

      for (final (rats, expected) in [
        (['r1'], summoning()),
        (['r1', 'r2'], biting()),
      ]) {
        pose([alpha('A', biting()), for (final id in rats) rat(id)]);
        for (final armor in [0, 30]) {
          for (final weak in [false, true]) {
            run.updateHeroStats((stats) {
              final armored = stats.copyWith(
                armure: armor,
                statuses: const [],
              );
              return weak ? armored.addStatus(weakness) : armored;
            });

            combat.state = combat.currentState.copyWith(
              enemies: [
                for (final e in combat.currentState.enemies)
                  e.id == 'A' ? combat.rollIntent(e) : e,
              ],
            );

            expect(byId('A').currentIntent, same(expected),
                reason: '$rats, armure $armor, faiblesse $weak');
          }
        }
      }
    });

    test('B144 : un invocateur gele n invoque pas, sa meute compte, il tire '
        'en fin de phase', () {
      start();
      final a = instance(alphaTest, id: 'A');
      // Une invocation annoncée, autre objet que celle du fichier : le
      // tirage de fin de phase se voit à l'identité.
      final announced = summonIntent();
      pose([
        a.copyWith(
          stats: ChargeRules.pose(
            a.stats,
            shippedChargeCatalog()['freeze']!,
            3,
            ChargeRules.bearerOf(a),
          ),
          currentIntent: announced,
        ),
        rat('r1'),
      ]);
      expect(byId('A').skipsAction, isTrue);
      expect(byId('A').auraMight, 1);

      runEnemyPhase(combat);

      expect(ids(), ['A', 'r1']);
      expect(byId('A').auraMight, 1);
      expect(byId('A').currentIntent, same(announced));

      combat.endEnemyTurn();

      expect(byId('A').currentIntent, same(summoning()));
    });
  });

  // Bestiaire, vague 6, A3 à A9 : le passage se règle en un seul point,
  // l'écriture de l'état ; l'intention annoncée se joue toujours (B189), un
  // coup mortel ne fait pas passer (B195).
  group('Le passage de phase (bestiaire, vague 6)', () {
    const berserker = HeroData(
      id: 'berserker',
      classCard: 'berserker.png',
      maxHp: 80,
      maxMana: 3,
    );
    final rage = ogreTest.phases.single.intents;

    late ProviderContainer container;
    late CombatController combat;
    late RunController run;

    /// Un combat neuf, son dé remplacé par [dice] ; [debug] en fait une run
    /// de debug, que le menu de debug exige.
    void start({Random? dice, bool debug = false}) {
      container = ProviderContainer(overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(dice ?? Random(0)),
      ]);
      addTearDown(container.dispose);
      if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
      run = container.read(runProvider.notifier);
      run.startNewRun(berserker);
      combat = container.read(combatProvider.notifier);
    }

    void pose(List<EnemyInstance> enemies) {
      combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: enemies.first.id,
        turnPhase: TurnPhase.player,
      );
    }

    EnemyInstance byId(String id) =>
        combat.currentState.enemies.singleWhere((e) => e.id == id);

    int heroPv() => run.currentState.heroStats.currentPv;

    /// L'Ogre de test entré sur le plateau : son intention tirée, Massue 10,
    /// au pas 1 de son cycle.
    EnemyInstance ogre() => combat.rollIntent(instance(ogreTest, id: 'O'));

    /// Une attaque de [hits] coups de [value] sur l'ennemi sélectionné.
    CardInstance strike(int value, {int hits = 1}) => CardInstance(
          data: CardData(
            id: 'coup_test',
            nameEn: 'Hit',
            nameFr: 'Coup',
            descriptionEn: '',
            descriptionFr: '',
            cost: 0,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [CardEffect(type: 'damage', value: value, hits: hits)],
          ),
        );

    /// Joue [card] par le vrai chemin d'une carte, depuis la main.
    void play(CardInstance card) {
      final deck = container.read(deckProvider.notifier);
      deck.initializeStarterDeck([card]);
      deck.startCombat(
          handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
      deck.state = deck.state.copyWith(hand: [card]);
      combat.applyPlayerCardPlay(card);
    }

    test('B189 : un coup de carte qui franchit le seuil laisse l intention '
        'annoncee, et la phase ennemie resout celle-la', () {
      start();
      pose([ogre()]);
      final announced = byId('O').currentIntent;
      expect(announced, same(ogreTest.intents[0]));
      expect(byId('O').intentStep, 1);

      play(strike(31));

      final hit = byId('O');
      expect(hit.stats.currentPv, 29);
      expect(hit.phaseIndex, 1);
      expect(hit.intentStep, 0);
      expect(hit.currentIntent, same(announced));

      final before = heroPv();
      runEnemyPhase(combat);

      // Massue 10 de la racine, non Massue 13 de la rage.
      expect(before - heroPv(), 10);
      expect(byId('O').currentIntent, same(announced));
    });

    test('B189 : l annonce suivante est la premiere de la liste neuve, puis '
        'son cycle', () {
      start();
      pose([ogre()]);
      play(strike(31));

      final announced = <EnemyIntent?>[];
      for (var turn = 0; turn < 3; turn++) {
        runEnemyPhase(combat);
        combat.endEnemyTurn();
        announced.add(byId('O').currentIntent);
      }

      expect(announced[0], same(rage[0]));
      expect(announced[1], same(rage[1]));
      expect(announced[2], same(rage[0]));
      expect(byId('O').intentStep, 1);
    });

    // Une décision du propriétaire (M44, B189) : ce test ne se modifie
    // qu'avec son accord.
    test('avec keepStep, le cycle garde son pas au passage, et l annoncee se '
        'joue (B189)', () {
      /// Joue [card] après [turns] tours, puis rend les deux annonces d'après.
      ({int lost, List<EnemyIntent?> next}) crossed(
        EnemyData data, {
        required int turns,
        required CardInstance card,
      }) {
        start();
        pose([combat.rollIntent(instance(data, id: 'O'))]);
        for (var turn = 0; turn < turns; turn++) {
          runEnemyPhase(combat);
          combat.endEnemyTurn();
        }
        final announced = byId('O').currentIntent;
        play(card);
        expect(byId('O').currentIntent, same(announced));
        final before = heroPv();
        runEnemyPhase(combat);
        final lost = before - heroPv();
        final next = <EnemyIntent?>[];
        for (var turn = 0; turn < 2; turn++) {
          combat.endEnemyTurn();
          next.add(byId('O').currentIntent);
          runEnemyPhase(combat);
        }
        return (lost: lost, next: next);
      }

      EnemyData twoSteps(List<EnemyPhaseData> phases) => EnemyData(
            id: 'deux_pas_test',
            maxHp: 100,
            baseDamage: 1,
            spritePath: 'deux_pas_test.png',
            intents: [attackIntent(4), attackIntent(14)],
            phases: phases,
          );
      final fifty = phaseTest(
        below: 50,
        intents: [attackIntent(5), attackIntent(15)],
        keepStep: true,
      );
      final kept = twoSteps([fifty]);

      // Le petit coup annoncé se joue, le gros de la liste neuve suit ; et
      // l'inverse un tour plus tard.
      final small = crossed(kept, turns: 0, card: strike(60));
      expect(small.lost, 4);
      expect(small.next[0], same(fifty.intents[1]));
      expect(small.next[1], same(fifty.intents[0]));
      final big = crossed(kept, turns: 1, card: strike(60));
      expect(big.lost, 14);
      expect(big.next[0], same(fifty.intents[0]));
      expect(big.next[1], same(fifty.intents[1]));

      // Deux seuils d'un coup : le pas tient si chaque phase franchie le
      // garde, et repart du début dès que l'une ne le garde pas.
      final twenty = phaseTest(
        below: 20,
        intents: [attackIntent(6), attackIntent(16)],
        keepStep: true,
      );
      final reset = phaseTest(
        below: 50,
        intents: [attackIntent(5), attackIntent(15)],
      );
      final both =
          crossed(twoSteps([fifty, twenty]), turns: 0, card: strike(90));
      expect(both.next[0], same(twenty.intents[1]));
      final broken =
          crossed(twoSteps([reset, twenty]), turns: 0, card: strike(90));
      expect(broken.next[0], same(twenty.intents[0]));

      // L'ouverture de la phase quittée ne compte pas dans le pas gardé.
      final opened = EnemyPhaseData(
        below: 50,
        opening: [attackIntent(9)],
        intents: [attackIntent(5), attackIntent(15)],
      );
      final past =
          crossed(twoSteps([opened, twenty]), turns: 0, card: strike(60));
      expect(past.next[0], same(opened.opening.single));
      expect(past.next[1], same(opened.intents[0]));
      play(strike(30));
      combat.endEnemyTurn();
      expect(byId('O').currentIntent, same(twenty.intents[1]));
    });

    test('le Feu en debut de phase ennemie fait passer, l annoncee se joue, '
        'la liste neuve tire', () {
      start();
      final entered = ogre();
      pose([
        entered.copyWith(
          stats: ChargeRules.pose(
            entered.stats.copyWith(currentPv: 40),
            shippedChargeCatalog()['burn']!,
            3,
            ChargeRules.bearerOf(entered),
          ),
        ),
      ]);
      final announced = byId('O').currentIntent;

      combat.startEnemyTurn();

      expect(byId('O').stats.currentPv, 40 - 12);
      expect(byId('O').phaseIndex, 1);
      expect(byId('O').currentIntent, same(announced));

      final before = heroPv();
      while (combat.resolveNextFireWave()) {}
      combat.resolveEnemyStatuses();
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(before - heroPv(), 10);

      combat.endEnemyTurn();

      expect(byId('O').currentIntent, same(rage[0]));
    });

    test('des PV rendus au-dessus du seuil ne ramenent pas la phase', () {
      start();
      pose([ogre()]);
      play(strike(31));
      expect(byId('O').phaseIndex, 1);

      combat.updateEnemyStats('O', byId('O').stats.copyWith(currentPv: 60));

      expect(byId('O').phaseIndex, 1);
      runEnemyPhase(combat);
      combat.endEnemyTurn();
      expect(byId('O').currentIntent, same(rage[0]));
    });

    test('deux seuils d un coup menent a la plus profonde', () {
      start();
      pose([combat.rollIntent(instance(ogreDeuxSeuils, id: 'O'))]);

      play(strike(46));

      expect(byId('O').stats.currentPv, 14);
      expect(byId('O').phaseIndex, 2);
      runEnemyPhase(combat);
      combat.endEnemyTurn();
      expect(
        byId('O').currentIntent,
        same(ogreDeuxSeuils.phases.last.intents.single),
      );
    });

    test('un coup mortel ne fait pas passer', () {
      start();
      pose([ogre()]);

      play(strike(70));

      expect(combat.currentState.enemies, isEmpty);
      expect(combat.currentState.defeatedEnemies.single.phaseIndex, 0);

      // Deux coups : le premier fait passer, le second tue ; l'état garde le
      // passage, l'écran ne le montrera pas (A7, A14).
      start();
      pose([ogre()]);

      play(strike(31, hits: 2));

      expect(combat.currentState.enemies, isEmpty);
      expect(combat.currentState.defeatedEnemies.single.phaseIndex, 1);
    });

    test('une liste de phase ponderee tire sur le de, une liste sous '
        'condition lit le plateau', () {
      start(dice: ScriptedRandom([0, 2]));
      final bite = EnemyIntent(attackIntent(7).effects, weight: 2);
      final fang = EnemyIntent(attackIntent(9).effects, weight: 1);
      final drawing = EnemyData(
        id: 'tirant_test',
        maxHp: 60,
        baseDamage: 5,
        spritePath: 'tirant_test.png',
        intents: [attackIntent(5)],
        phases: [phaseTest(below: 50, intents: [bite, fang])],
      );
      expect(drawing.intentModeAt(0), IntentMode.cycle);
      expect(drawing.intentModeAt(1), IntentMode.weighted);

      var drawer = instance(drawing, id: 'T').copyWith(phaseIndex: 1);
      drawer = combat.rollIntent(drawer);
      expect(drawer.currentIntent, same(bite));
      drawer = combat.rollIntent(drawer);
      expect(drawer.currentIntent, same(fang));
      expect(drawer.intentStep, 0);

      final raising =
          EnemyIntent(summonIntent(max: 1).effects, when: IntentCondition.canSummon);
      final bolt = attackIntent(7);
      final caller = EnemyData(
        id: 'appelant_test',
        maxHp: 60,
        baseDamage: 5,
        spritePath: 'appelant_test.png',
        intents: [attackIntent(5)],
        phases: [phaseTest(below: 50, intents: [raising, bolt])],
      ).withSummon(SummonLink(ratTest, 1));
      expect(caller.intentModeAt(1), IntentMode.conditional);

      final summoner = instance(caller, id: 'N').copyWith(phaseIndex: 1);
      final raised = instance(ratTest, id: 'r', summonerId: 'N');
      expect(
        combat.rollIntent(summoner, board: [summoner]).currentIntent,
        same(raising),
      );
      expect(
        combat.rollIntent(summoner, board: [summoner, raised]).currentIntent,
        same(bolt),
      );
      expect(
        combat
            .rollIntent(summoner.copyWith(phaseIndex: 0), board: [summoner])
            .currentIntent,
        same(caller.intents.single),
      );
    });

    test('updateEnemy, updateEnemyStats et updateState reglent les phases', () {
      start(debug: true);
      EnemyInstance hurt(EnemyInstance enemy) =>
          enemy.copyWith(stats: enemy.stats.copyWith(currentPv: 29));

      final writers = <String, void Function(EnemyInstance)>{
        'updateEnemy': (o) => combat.updateEnemy(hurt(o)),
        'updateEnemyStats': (o) => combat.updateEnemyStats(o.id, hurt(o).stats),
        'updateState': (o) => combat.updateState(
              combat.currentState.copyWith(enemies: [hurt(o)]),
            ),
        'state': (o) => combat.state = CombatState(enemies: [hurt(o)]),
        'setEnemyHp (debug)': (o) =>
            DebugActions.setEnemyHp(container.read, o.id, 29),
      };

      for (final MapEntry(key: writer, value: write) in writers.entries) {
        final entered = ogre();
        pose([entered]);
        expect(byId('O').phaseIndex, 0, reason: writer);

        write(entered);

        final passed = byId('O');
        expect(passed.stats.currentPv, 29, reason: writer);
        expect(passed.phaseIndex, 1, reason: writer);
        expect(passed.intentStep, 0, reason: writer);
        expect(passed.currentIntent, same(entered.currentIntent),
            reason: writer);
      }
    });
  });

  // Bestiaire, vague 9, A5 à A9 : l'élan montre le coup qui le suit dans la
  // liste de sa phase, recalculé à chaque lecture, et n'écrit rien.
  group('L elan (bestiaire, vague 9)', () {
    const berserker = HeroData(
      id: 'berserker',
      classCard: 'berserker.png',
      maxHp: 80,
      maxMana: 3,
    );

    /// Élan, 19, élan, 3×2 ; puis, sous 50 %, 25 et 6 ; sous 25 %, 40.
    final bourreau = EnemyData(
      id: 'bourreau_test',
      maxHp: 60,
      baseDamage: 1,
      spritePath: 'bourreau_test.png',
      intents: [
        windUpIntent(),
        attackIntent(19),
        windUpIntent(),
        multiHitIntent(3, 2),
      ],
      phases: [
        phaseTest(below: 50, intents: [attackIntent(25), attackIntent(6)]),
        phaseTest(below: 25, intents: [attackIntent(40)]),
      ],
    );

    late CombatController combat;
    late RunController run;

    setUp(() {
      final container = ProviderContainer(overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
      ]);
      addTearDown(container.dispose);
      run = container.read(runProvider.notifier);
      run.startNewRun(berserker);
      combat = container.read(combatProvider.notifier);
      combat.state = CombatState(
        enemies: [combat.rollIntent(instance(bourreau, id: 'B'))],
      );
    });

    EnemyInstance foe() => combat.currentState.enemies.single;
    int heroPv() => run.currentState.heroStats.currentPv;

    /// Le premier effet de l'intention effective : type, montant, coups.
    (String, int, int) shown() {
      final effect = foe().effectiveIntent!.lead.effect;
      return (effect.type, effect.value, effect.hits);
    }

    /// Lui donne [points] de Puissance, comme un renfort.
    void empower(int points) => combat.updateEnemyStats(
          'B',
          foe().stats.addStatus(
                StatusEffect(
                  id: 'might',
                  name: 'Puissance',
                  type: StatusType.buff,
                  value: points,
                  duration: 99,
                ),
              ),
        );

    /// Une phase ennemie entière, puis l'annonce du tour d'après.
    void playTurn() {
      runEnemyPhase(combat);
      combat.endEnemyTurn();
    }

    test('l elan montre le coup qui le suit, Puissance recue entre-temps '
        'comprise, et n ecrit rien', () {
      expect(foe().currentIntent, same(bourreau.intents[0]));
      expect(shown(), ('wind_up', 19, 1));

      final before = combat.currentState;
      final pv = heroPv();
      combat.resolveEnemyIntent('B');
      expect(identical(combat.currentState, before), isTrue);
      expect(heroPv(), pv);

      // Le même nombre à chaque lecture, celui du coup qui viendra.
      empower(4);
      expect(shown(), ('wind_up', 23, 1));

      playTurn();
      expect(heroPv(), pv);
      expect(shown(), ('damage', 23, 1));
      playTurn();
      expect(pv - heroPv(), 23);
      // À plusieurs coups, il les montre aussi.
      expect(shown(), ('wind_up', 7, 2));
    });

    test('gele au tour de l elan, le coup vient ; gele au tour du coup, il est '
        'perdu et l elan revient', () {
      void freeze() => combat.updateEnemyStats(
            'B',
            ChargeRules.pose(
              foe().stats,
              shippedChargeCatalog()['freeze']!,
              3,
              ChargeRules.bearerOf(foe()),
            ),
          );
      final pv = heroPv();

      freeze();
      expect(foe().skipsAction, isTrue);
      expect(shown(), ('wind_up', 19, 1));
      playTurn();
      expect(foe().skipsAction, isFalse);
      expect(foe().currentIntent, same(bourreau.intents[1]));
      playTurn();
      expect(pv - heroPv(), 19);

      // L'élan du second coup se joue ; gelé ensuite, 3×2 ne vient pas.
      playTurn();
      expect(foe().currentIntent, same(bourreau.intents[3]));
      // Rompre relève le seuil : la piste repart neuve.
      combat.updateEnemyStats('B', foe().stats.copyWith(charges: const {}));
      freeze();
      expect(foe().skipsAction, isTrue);
      playTurn();
      expect(pv - heroPv(), 19);
      expect(shown(), ('wind_up', 19, 1));
    });

    test('un passage de phase sous l elan : il montre le premier coup de la '
        'liste neuve', () {
      final pv = heroPv();
      combat.updateEnemyStats('B', foe().stats.copyWith(currentPv: 29));
      expect(foe().phaseIndex, 1);
      expect(foe().currentIntent, same(bourreau.intents[0]));
      expect(shown(), ('wind_up', 25, 1));

      playTurn();
      expect(heroPv(), pv);
      expect(shown(), ('damage', 25, 1));

      // Au second passage, la liste est encore la neuve.
      combat.state = CombatState(
        enemies: [combat.rollIntent(instance(bourreau, id: 'B'))],
      );
      expect(shown(), ('wind_up', 19, 1));
      combat.updateEnemyStats('B', foe().stats.copyWith(currentPv: 14));
      expect(foe().phaseIndex, 2);
      expect(shown(), ('wind_up', 40, 1));
    });
  });

  // Bestiaire, vague 8, A2 à A13 : l'annonce écrit la cible d'un soutien sur
  // le plateau du tirage ; toute écriture de l'état redésigne, sans seuil, la
  // cible d'un soutien qui vise un allié parti ou qui n'en a pas.
  group('Le soutien (bestiaire, vague 8)', () {
    const berserker = HeroData(
      id: 'berserker',
      classCard: 'berserker.png',
      maxHp: 80,
      maxMana: 3,
    );

    late ProviderContainer container;
    late CombatController combat;
    late RunController run;

    void start({bool debug = false}) {
      container = ProviderContainer(overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(Random(0)),
      ]);
      addTearDown(container.dispose);
      if (debug) container.read(debugRunProvider.notifier).requestDebugRun();
      run = container.read(runProvider.notifier);
      run.startNewRun(berserker);
      combat = container.read(combatProvider.notifier);
    }

    void pose(
      List<EnemyInstance> enemies, {
      List<EnemyInstance> pending = const [],
    }) {
      combat.state = CombatState(
        enemies: PackRules.refresh(enemies),
        pendingEnemies: pending,
        selectedEnemyId: enemies.first.id,
        turnPhase: TurnPhase.player,
      );
    }

    EnemyInstance byId(String id) =>
        combat.currentState.enemies.singleWhere((e) => e.id == id);

    int heroPv() => run.currentState.heroStats.currentPv;

    /// Le Chaman [id], son intention [announced] et sa cible [target] posées
    /// telles quelles.
    EnemyInstance shaman(
      String id, {
      EnemyIntent? announced,
      String? target,
    }) =>
        instance(shamanTest, id: id)
            .copyWith(currentIntent: announced, intentTargetId: target);

    /// Une brute [id] à [pv] PV sur 100, son attaque de 6 annoncée.
    EnemyInstance brute(String id, {int pv = 100}) =>
        wounded(combat.rollIntent(instance(bruteTest, id: id)), pv);

    void kill(String id) {
      combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
    }

    test('deux Chamans seuls annoncent leur Coup de baton', () {
      start();
      pose([
        wounded(shaman('S1', announced: shamanHeal), 10),
        wounded(shaman('S2', announced: shamanHeal), 10),
      ]);
      expect(byId('S1').intentTargetId, isNull);

      combat.endEnemyTurn();

      for (final id in ['S1', 'S2']) {
        expect(byId(id).currentIntent, same(shamanStrike), reason: id);
        expect(byId(id).intentTargetId, isNull, reason: id);
      }
      final before = heroPv();
      runEnemyPhase(combat);
      expect(before - heroPv(), 10);
      expect([byId('S1').stats.currentPv, byId('S2').stats.currentPv],
          [10, 10]);
    });

    test('deux soigneurs et un allie : seul l allie est soigne, les PV des '
        'soigneurs ne remontent jamais', () {
      start();
      pose([
        wounded(shaman('S1', announced: shamanStrike), 10),
        brute('B', pv: 50),
        wounded(shaman('S2', announced: shamanStrike), 10),
      ]);
      combat.endEnemyTurn();

      final announced = <EnemyIntent?>[];
      final brutePv = <int>[];
      for (var turn = 0; turn < 3; turn++) {
        for (final id in ['S1', 'S2']) {
          expect(byId(id).intentTargetId, 'B', reason: '$id, tour $turn');
        }
        announced.add(byId('S1').currentIntent);
        runEnemyPhase(combat);
        brutePv.add(byId('B').stats.currentPv);
        expect([byId('S1').stats.currentPv, byId('S2').stats.currentPv],
            [10, 10], reason: 'tour $turn');
        combat.endEnemyTurn();
      }

      // 50 + 2 × 12 ; 74 a perdu 26 % : soigné encore, 98 ; puis à 2 %
      // perdus, le renfort.
      expect(brutePv, [74, 98, 98]);
      expect(announced[0], same(shamanHeal));
      expect(announced[1], same(shamanHeal));
      expect(announced[2], same(shamanBoost));
      expect(byId('S2').currentIntent, same(shamanBoost));
    });

    test('l annonce ecrit la cible a l ouverture, en fin de phase, a '
        'l invocation, a l entree de la reserve et par le debug', () {
      start();
      final s = shaman('S');
      final rolled = combat.rollIntent(s, board: [s, brute('B', pv: 50)]);
      expect(rolled.currentIntent, same(shamanHeal));
      expect(rolled.intentTargetId, 'B');
      final striking = combat.rollIntent(
        s.copyWith(intentTargetId: 'ancienne'),
        board: [s],
      );
      expect(striking.currentIntent, same(shamanStrike));
      expect(striking.intentTargetId, isNull,
          reason: 'une intention sans effet vers un allie efface la cible');

      // L'ouverture, à l'acte 10, où trois places au moins se tirent : à PV
      // pleins, le renfort va à la brute qui frappe le plus fort, la plus à
      // gauche de son tier ; sans brute, le Coup de bâton.
      var opened = 0;
      for (var i = 0; i < 50; i++) {
        combat.initializeCombat(
          1,
          MapNodeType.combat,
          [shamanTest, bruteTest],
          act: 10,
        );
        final board = combat.currentState.enemies;
        final allies = board.where((e) => e.data.id == bruteTest.id);
        for (final support in board.where((e) => e.data.isSupport)) {
          if (allies.isEmpty) {
            expect(support.currentIntent, same(shamanStrike));
            expect(support.intentTargetId, isNull);
          } else {
            expect(support.currentIntent, same(shamanBoost));
            final strongest = [for (final e in allies) e.stats.might].reduce(max);
            expect(
              support.intentTargetId,
              allies.firstWhere((e) => e.stats.might == strongest).id,
            );
            opened++;
          }
        }
      }
      expect(opened, greaterThan(0));

      // La fin de phase.
      pose([shaman('S', announced: shamanStrike), brute('B', pv: 50)]);
      combat.endEnemyTurn();
      expect(byId('S').currentIntent, same(shamanHeal));
      expect(byId('S').intentTargetId, 'B');

      // L'invocation : le Chaman invoqué tire sur le plateau où il entre.
      final caller = summonerSansLien.withSummon(SummonLink(shamanTest, 1));
      pose([combat.rollIntent(instance(caller, id: 'M'))]);
      expect(combat.summon('M'), isTrue);
      final summoned =
          combat.currentState.enemies.singleWhere((e) => e.summonerId == 'M');
      expect(summoned.currentIntent, same(shamanBoost));
      expect(summoned.intentTargetId, 'M');

      // L'entrée de la réserve.
      pose(
        [brute('B', pv: 50), brute('K')],
        pending: [instance(shamanTest, id: 'S')],
      );
      kill('K');
      expect(byId('S').currentIntent, same(shamanHeal));
      expect(byId('S').intentTargetId, 'B');

      // Le debug.
      start(debug: true);
      pose([brute('B', pv: 50)]);
      DebugActions.spawnEnemy(container.read, shamanTest);
      final spawned = combat.currentState.enemies.last;
      expect(spawned.data.id, shamanTest.id);
      expect(spawned.currentIntent, same(shamanHeal));
      expect(spawned.intentTargetId, 'B');
    });

    test('has_target lit le plateau du tirage, jamais le heros', () {
      start();
      final s = shaman('S');
      final hurt = brute('B', pv: 50);

      pose([s, hurt]);
      final alone = combat.rollIntent(s, board: [s]);
      expect(alone.currentIntent, same(shamanStrike));
      expect(alone.intentTargetId, isNull);

      pose([s]);
      final healing = combat.rollIntent(s, board: [s, hurt]);
      expect(healing.currentIntent, same(shamanHeal));
      expect(healing.intentTargetId, 'B');

      for (final pv in [80, 1]) {
        for (final armor in [0, 30]) {
          run.updateHeroStats(
            (stats) => stats.copyWith(currentPv: pv, armure: armor),
          );
          final rolled = combat.rollIntent(s, board: [s, brute('B', pv: 80)]);
          expect(rolled.currentIntent, same(shamanBoost),
              reason: 'heros a $pv PV, armure $armor');
          expect(rolled.intentTargetId, 'B');
        }
      }
    });

    test('la cible tuee au tour du heros : une autre, par la meme regle sans '
        'seuil, dans la meme ecriture ; l intention annoncee ne change pas '
        '(B171)', () {
      start();
      pose([
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('X', pv: 40),
        brute('Y', pv: 80),
        brute('Z', pv: 95),
      ]);
      expect(byId('S').intentTargetId, 'X');

      combat.updateEnemyStats('X', byId('X').stats.copyWith(currentPv: 0));

      // Y a perdu 20 %, sous le seuil de 25 : la redésignation ne le lit pas.
      expect(byId('S').intentTargetId, 'Y');
      expect(byId('S').currentIntent, same(shamanHeal));

      combat.cleanDeadEnemies();
      expect(byId('S').intentTargetId, 'Y');
      runEnemyPhase(combat);
      expect(byId('Y').stats.currentPv, 92);

      // Par une carte, depuis la main.
      start();
      pose([
        brute('X', pv: 40),
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('Y', pv: 90),
      ]);
      final card = CardInstance(
        data: CardData(
          id: 'coup_test',
          nameEn: 'Hit',
          nameFr: 'Coup',
          descriptionEn: '',
          descriptionFr: '',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: CardTarget.singleEnemy,
          effects: [CardEffect(type: 'damage', value: 100)],
        ),
      );
      final deck = container.read(deckProvider.notifier);
      deck.initializeStarterDeck([card]);
      deck.startCombat(
          handSize: 0, maxHandSize: GameConstants.startingMaxHandSize);
      deck.state = deck.state.copyWith(hand: [card]);
      combat.applyPlayerCardPlay(card);

      expect(combat.currentState.enemies.map((e) => e.id), ['S', 'Y']);
      expect(byId('S').intentTargetId, 'Y');
      expect(byId('S').currentIntent, same(shamanHeal));
    });

    test('la cible tuee, le seul allie restant a PV pleins recoit le soin',
        () {
      start();
      pose([
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('X', pv: 40),
        brute('Y'),
      ]);

      kill('X');
      expect(byId('S').intentTargetId, 'Y');

      final before = heroPv();
      runEnemyPhase(combat);

      // Le soin s'est joué sur Y, borné à ses PV max ; le héros ne prend que
      // l'attaque de Y, non le Coup de bâton.
      expect(byId('Y').stats.currentPv, 100);
      expect(before - heroPv(), 6);
    });

    test('la cible tuee par le Feu du debut de phase : le soin va a la '
        'nouvelle', () {
      start();
      final x = brute('X', pv: 1);
      pose([
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('Y', pv: 60),
        x.copyWith(
          stats: ChargeRules.pose(
            x.stats,
            shippedChargeCatalog()['burn']!,
            3,
            ChargeRules.bearerOf(x),
          ),
        ),
      ]);

      combat.startEnemyTurn();

      expect(byId('X').stats.currentPv, 0);
      expect(byId('S').intentTargetId, 'Y');
      while (combat.resolveNextFireWave()) {}
      combat.resolveEnemyStatuses();
      final burnt = byId('Y').stats.currentPv;
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(byId('Y').stats.currentPv, burnt + 12);
    });

    test('le Chaman reste seul : l action est depensee, rien ne leve ; un '
        'allie entre de la reserve ou invoque avant qu il agisse devient sa '
        'cible', () {
      start();
      pose([
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('X', pv: 40),
      ]);
      kill('X');
      expect(byId('S').intentTargetId, isNull);
      expect(byId('S').currentIntent, same(shamanHeal));

      final before = heroPv();
      expect(() => runEnemyPhase(combat), returnsNormally);
      expect(heroPv(), before);
      expect(byId('S').stats.currentPv, 40);
      expect(byId('S').currentIntent, same(shamanHeal));

      // Un allié entré de la réserve, dans l'écriture même du nettoyage.
      start();
      pose(
        [shaman('S', announced: shamanHeal, target: 'X'), brute('X', pv: 40)],
        pending: [brute('P')],
      );
      combat.updateEnemyStats('X', byId('X').stats.copyWith(currentPv: 0));
      expect(byId('S').intentTargetId, isNull);
      combat.cleanDeadEnemies();
      expect(byId('S').intentTargetId, 'P');

      // Un allié invoqué par un soutien qui joue avant lui.
      start();
      pose([
        instance(invokingSupportTest, id: 'I')
            .copyWith(currentIntent: invokingSupportTest.intents.first),
        shaman('S', announced: shamanHeal, target: 'X'),
        brute('X', pv: 40),
      ]);
      kill('X');
      expect(byId('S').intentTargetId, isNull, reason: 'un soutien ne vise '
          'pas un soutien');

      runEnemyPhase(combat);

      final raised =
          combat.currentState.enemies.singleWhere((e) => e.summonerId == 'I');
      expect(byId('S').intentTargetId, raised.id);
    });

    test('un Chaman gele depense son gel, sa cible reste, il retire au tour '
        'suivant', () {
      start();
      final s = shaman('S');
      // Un soin annoncé, autre objet que celui du fichier : le tirage de fin
      // de phase se voit à l'identité.
      final announced =
          EnemyIntent(shamanHeal.effects, when: IntentCondition.hasTarget);
      pose([
        s.copyWith(
          stats: ChargeRules.pose(
            s.stats,
            shippedChargeCatalog()['freeze']!,
            3,
            ChargeRules.bearerOf(s),
          ),
          currentIntent: announced,
          intentTargetId: 'X',
        ),
        brute('X', pv: 50),
      ]);
      expect(byId('S').skipsAction, isTrue);

      runEnemyPhase(combat);

      expect(byId('S').skipsAction, isFalse);
      expect(byId('X').stats.currentPv, 50);
      expect(byId('S').intentTargetId, 'X');
      expect(byId('S').currentIntent, same(announced));

      combat.endEnemyTurn();

      expect(byId('S').currentIntent, same(shamanHeal));
      expect(byId('S').intentTargetId, 'X');
    });
  });
}
