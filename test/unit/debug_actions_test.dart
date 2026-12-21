import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/controllers/checkpoint_controller.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_skills_link.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/biome_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/enemy_trait_rules.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'shipped_data.dart';
import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'phase_fixtures.dart';
import 'summon_fixtures.dart';
import 'xp_curve_fixtures.dart';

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

/// La courbe de D67 : `gainLevel` lit le palier de l'acte courant (spec P-43
/// E3, §4.4).
const _d67 = XpCurveData([
  115, 200, 310, 480, 590, 775, 955, 1100, //
  1040, 1185, 1370, 1370, 1300, 1375, 1015,
], rewardAt: flatReward);

/// Une run *debug*, seule dans laquelle `DebugActions` accepte d'agir.
ProviderContainer _startedRun() {
  final container = ProviderContainer(
    overrides: [
      xpCurveProvider.overrideWithValue(_d67),
      shippedChargeOverride(),
      shippedEncounterRulesOverride(),
    ],
  );
  container.read(debugRunProvider.notifier).requestDebugRun();
  container.read(runProvider.notifier).startNewRun(paladin);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DebugActions — run et heros', () {
    test('updateHeroStats ecrit les PV du heros', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      expect(container.read(debugRunProvider).isDebugRun, isTrue);

      DebugActions.updateHeroStats(
        container.read,
        (s) => s.copyWith(currentPv: 42),
      );

      expect(container.read(runProvider).heroStats.currentPv, 42);
    });

    test('setGold fixe l or a la valeur exacte, a la hausse comme a la baisse', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      expect(container.read(inventoryProvider).gold, 50);

      DebugActions.setGold(container.read, 999);
      expect(container.read(inventoryProvider).gold, 999);

      DebugActions.setGold(container.read, 7);
      expect(container.read(inventoryProvider).gold, 7);
    });

    test('updateRun force l acte sans toucher a la carte ni a la position', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final mapBefore = container.read(runProvider).mapNodes;
      final nodeBefore = container.read(runProvider).currentNodeId;

      DebugActions.updateRun(container.read, (s) => s.copyWith(act: 3));

      expect(container.read(runProvider).act, 3);
      expect(container.read(runProvider).mapNodes, same(mapBefore));
      expect(container.read(runProvider).currentNodeId, nodeBefore);
    });

    test('advanceToNextAct incremente l acte ET regenere la carte', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final mapBefore = container.read(runProvider).mapNodes;

      DebugActions.advanceToNextAct(container.read);

      expect(container.read(runProvider).act, 2);
      expect(container.read(runProvider).mapNodes, isNot(same(mapBefore)));
      expect(container.read(runProvider).currentNodeId, isNull);
    });

    test('gainLevel fait gagner exactement un niveau, au palier de l acte '
        'courant', () {
      final container = _startedRun();
      addTearDown(container.dispose);

      DebugActions.gainLevel(container.read);
      expect(container.read(runProvider).heroStats.level, 2);
      expect(container.read(runProvider).heroStats.xp, 0);
      expect(container.read(runProvider).pendingDrafts, 1);

      // A l'acte 9, le palier vaut 1040 : un niveau, ni moins, ni plus.
      DebugActions.updateRun(container.read, (s) => s.copyWith(act: 9));
      DebugActions.gainLevel(container.read);
      expect(container.read(runProvider).heroStats.level, 3);
      expect(container.read(runProvider).heroStats.xp, 0);
      expect(container.read(runProvider).pendingDrafts, 2);
    });
  });

  group('DebugActions — deck et reliques', () {
    const strike = CardData(
      id: 'strike_basic',
      nameEn: 'Strike',
      nameFr: 'Frappe',
      descriptionEn: 'Deals 6 damage.',
      descriptionFr: 'Inflige 6 degats.',
      cost: 1,
      type: CardType.attack,
      rarity: CardRarity.common,
      target: CardTarget.singleEnemy,
      effects: [CardEffect(type: 'damage', value: 6)],
    );

    test('addCard ajoute une instance au deck maitre', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      expect(container.read(deckProvider).masterDeck, isEmpty);

      DebugActions.addCard(container.read, strike);

      expect(container.read(deckProvider).masterDeck.length, 1);
      expect(
        container.read(deckProvider).masterDeck.first.data.id,
        'strike_basic',
      );
    });

    test('removeCard retire exactement l instance visee', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      DebugActions.addCard(container.read, strike);
      DebugActions.addCard(container.read, strike);
      final victim = container.read(deckProvider).masterDeck.first.uniqueId;

      DebugActions.removeCard(container.read, victim);

      final remaining = container.read(deckProvider).masterDeck;
      expect(remaining.length, 1);
      expect(remaining.first.uniqueId, isNot(victim));
    });
  });

  group('DebugActions — combat', () {
    final goblinData = EnemyData(
      id: 'goblin',
      nameEn: 'Goblin',
      nameFr: 'Gobelin',
      maxHp: 20,
      baseDamage: 5,
      spritePath: 'goblin.png',
      tier: 1,
      intents: [attackIntent(5)],
    );

    EnemyInstance freshGoblin() => EnemyInstance(
      data: goblinData,
      stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
    );

    test('setEnemyHp a 0 tue la cible et laisse les autres intacts', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      final a = freshGoblin();
      final b = freshGoblin();
      final c = freshGoblin();
      combat.updateState(CombatState(enemies: [a, b, c]));

      DebugActions.setEnemyHp(container.read, b.id, 0);

      final remaining = container.read(combatProvider).enemies;
      expect(remaining.length, 2);
      expect(remaining.map((e) => e.id), containsAll([a.id, c.id]));
      expect(remaining.every((e) => e.stats.currentPv == 20), isTrue);
      expect(container.read(combatProvider).isCombatEnded, isFalse);
    });

    test('setEnemyHp a une valeur non nulle laisse la cible en vie', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      final a = freshGoblin();
      combat.updateState(CombatState(enemies: [a]));

      DebugActions.setEnemyHp(container.read, a.id, 3);

      final enemies = container.read(combatProvider).enemies;
      expect(enemies.length, 1);
      expect(enemies.first.stats.currentPv, 3);
      expect(container.read(combatProvider).isCombatEnded, isFalse);
    });

    test('killAllEnemies fait apparaitre la vague suivante sans finir le combat', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(
        CombatState(
          enemies: [freshGoblin()],
          pendingEnemies: [freshGoblin()],
        ),
      );

      DebugActions.killAllEnemies(container.read);

      expect(container.read(combatProvider).enemies.length, 1);
      expect(container.read(combatProvider).pendingEnemies, isEmpty);
      expect(container.read(combatProvider).isCombatEnded, isFalse);
    });

    test('winCombat court-circuite tout, files comprises', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(
        CombatState(
          enemies: [freshGoblin()],
          pendingEnemies: [freshGoblin()],
        ),
      );

      DebugActions.winCombat(container.read);

      expect(container.read(combatProvider).enemies, isEmpty);
      expect(container.read(combatProvider).pendingEnemies, isEmpty);
      expect(container.read(combatProvider).isCombatEnded, isTrue);
      expect(container.read(combatProvider).isVictory, isTrue);
    });

    test('loseCombat met le heros a 0 PV', () {
      final container = _startedRun();
      addTearDown(container.dispose);

      DebugActions.loseCombat(container.read);

      expect(container.read(runProvider).heroStats.currentPv, 0);
      expect(container.read(runProvider).isDead, isTrue);
    });

    test('poseCharge suit la regle : le Gel plafonne, la rupture au seuil', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [a]));

      for (var i = 0; i < 3; i++) {
        DebugActions.poseCharge(container.read, 'freeze', enemyId: a.id);
      }
      EnemyInstance foe() => container.read(combatProvider).enemies.single;
      expect(foe().skipsAction, isTrue);
      final frozen = foe().stats;

      DebugActions.poseCharge(container.read, 'freeze', enemyId: a.id);
      expect(foe().stats, same(frozen));

      for (var i = 0; i < 3; i++) {
        DebugActions.poseCharge(container.read, 'shock');
      }
      final hero = container.read(runProvider).heroStats;
      expect(hero.charges['shock']!.state, ChargeState.brokenActive);
    });

    test('hors d une run debug, aucune action n ecrit rien', () {
      final container = ProviderContainer(overrides: [
        xpCurveProvider.overrideWithValue(_d67),
        shippedChargeOverride(),
      ]);
      addTearDown(container.dispose);
      container.read(debugRunProvider.notifier).requestNormalRun();
      container.read(runProvider.notifier).startNewRun(paladin);
      final a = freshGoblin();
      // Un Ogre de test intact, rage sous 50 %, pour passThreshold.
      final ogre = EnemyInstance(
        data: ogreTest,
        stats: EntityStats(maxPv: 60, currentPv: 60, armure: 0, might: 0),
        currentIntent: ogreTest.intents.first,
        intentStep: 2,
      );
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [a, ogre]));
      // Une charge deja posee sur le heros, que clearCharges ne vide pas.
      container.read(runProvider.notifier).updateHeroStats(
        (s) => ChargeRules.pose(
          s,
          shippedChargeCatalog()['shock']!,
          1,
          ChargeBearer.hero,
        ),
      );

      final cases = <(String, void Function())>[
        ('poseCharge sur le heros',
            () => DebugActions.poseCharge(container.read, 'shock')),
        ('poseCharge sur l ennemi',
            () => DebugActions.poseCharge(container.read, 'freeze',
                enemyId: a.id)),
        ('clearCharges', () => DebugActions.clearCharges(container.read)),
        ('spawnEnemy',
            () => DebugActions.spawnEnemy(container.read, goblinData)),
        ('passThreshold',
            () => DebugActions.passThreshold(container.read, ogre.id)),
        ('poseBuff sur le heros',
            () => DebugActions.poseBuff(container.read, 'might')),
        ('poseBuff sur l ennemi',
            () => DebugActions.poseBuff(container.read, 'might',
                enemyId: a.id)),
        ('poseMark sur le heros',
            () => DebugActions.poseMark(container.read)),
        ('poseMark sur l ennemi',
            () => DebugActions.poseMark(container.read, enemyId: a.id)),
      ];
      for (final (label, act) in cases) {
        final heroBefore = container.read(runProvider).heroStats;
        final combatBefore = container.read(combatProvider);

        act();

        final combatAfter = container.read(combatProvider);
        expect(container.read(runProvider).heroStats, same(heroBefore),
            reason: label);
        expect(combatAfter, same(combatBefore), reason: label);
        expect(combatAfter.enemies.length, 2, reason: label);
        expect(combatAfter.enemies.singleWhere((e) => e.id == a.id).stats,
            same(a.stats),
            reason: label);
      }
    });

    test('l ennemi du debug prend la force du noeud courant, au tier effectif '
        'de l acte', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      container.read(combatProvider.notifier).updateState(
            CombatState(
              enemies: [a],
              scale: const CombatScale(act: 4, isElite: true),
            ),
          );

      DebugActions.spawnEnemy(container.read, goblinData);

      final enemies = container.read(combatProvider).enemies;
      expect(enemies.length, 2);
      expect(enemies.first.id, a.id);
      final spawned = enemies.last;
      expect(spawned.id, isNot(a.id));
      // Seul, il prend la force du noeud, sans champion, et toute la
      // recompense (C17) ; sous le plancher, il y est promu (L24).
      final rules = shippedEncounterRules();
      final tier = TierRules.effectiveTier(
        goblinData.tier,
        floor: TierRules.floorAt(rules, 4),
      );
      expect(goblinData.tier + spawned.promotion.tiers, tier);
      final weights = rules.strength;
      final m = (weights.levelWeight * TierRules.levelAt(rules, 4) +
              weights.tierWeight * tier +
              weights.actWeight * 4) /
          weights.divisor *
          rules.nodeMultipliers.elite;
      expect(spawned.coefficient, closeTo(m, 1e-9));
      // B235 : les PV suivent m entier.
      expect(
        spawned.stats.maxPv,
        (goblinData.maxHp * m * spawned.promotion.hp).round(),
      );
      expect(spawned.stats.currentPv, spawned.stats.maxPv);
      // B226 : a l elite, la Puissance de frappe prend sa part de m.
      expect(
        spawned.stats.might,
        (goblinData.baseDamage *
                m *
                rules.attackRatios.elite *
                spawned.promotion.attack)
            .round(),
      );
      // k a l acte meme, sans l avance de l elite (K2).
      expect(
        spawned.softSteps,
        rules.softSteps.acts.where((act) => act <= 4).length *
            rules.softSteps.step,
      );
      final reward = rules.rewardAt(4) * rules.reward.nodeMultipliers.elite;
      expect(spawned.xpReward, reward.round());
      expect(spawned.goldReward, (reward * rules.reward.goldRate).round());
      expect(spawned.isChampion, isFalse);
      expect(spawned.currentIntent?.lead.effect.type, 'damage');
    });

    test('spawnEnemy s arrete a six ennemis et hors d un combat en cours', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(CombatState(enemies: [freshGoblin()]));

      for (var i = 0; i < 8; i++) {
        DebugActions.spawnEnemy(container.read, goblinData);
      }
      expect(
        container.read(combatProvider).enemies.length,
        DebugActions.maxEnemiesOnBoard,
      );

      // A27 : ajouté à cinq ennemis, l'alpha est le sixième ; il tire sur le
      // plateau où il arrive, et n'annonce pas une invocation sans effet.
      combat.updateState(
        CombatState(enemies: [for (var i = 0; i < 5; i++) freshGoblin()]),
      );
      DebugActions.spawnEnemy(container.read, alphaTest);
      final alpha = container.read(combatProvider).enemies.last;
      expect(alpha.data.id, alphaTest.id);
      expect(alpha.currentIntent, same(alphaTest.intents.last));

      combat.updateState(
        CombatState(enemies: [freshGoblin()], isCombatEnded: true),
      );
      DebugActions.spawnEnemy(container.read, goblinData);
      expect(container.read(combatProvider).enemies.length, 1);
    });

    test('setTraitChance force la chance des traits d une instance, null rend '
        'la donnee chargee', () async {
      final esquiveur = EnemyData(
        id: 'esquiveur',
        nameEn: 'Dodger',
        nameFr: 'Esquiveur',
        maxHp: 20,
        baseDamage: 5,
        spritePath: 'esquiveur.png',
        tier: 1,
        intents: [attackIntent(5)],
        traits: const [DodgeTrait(20)],
      );
      final container = ProviderContainer(
        overrides: [
          xpCurveProvider.overrideWithValue(_d67),
          shippedChargeOverride(),
          gameDataLoaderProvider.overrideWith(
            (ref) async => GameDataRegistry(
              enemies: [esquiveur],
              heroes: const [],
              cards: const [],
              events: const [],
              passives: const [],
              relics: const [],
              forgeUpgrades: const [],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(debugRunProvider.notifier).requestDebugRun();
      container.read(runProvider.notifier).startNewRun(paladin);
      await container.read(gameDataLoaderProvider.future);
      final enemy = EnemyInstance(
        data: esquiveur,
        stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
      );
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [enemy]));
      EnemyInstance current() => container.read(combatProvider).enemies.single;

      DebugActions.setTraitChance(container.read, enemy.id, 100);
      expect(EnemyTraitRules.dodgeChance(current()), 100);

      DebugActions.setTraitChance(container.read, enemy.id, 0);
      expect(current().data.traits, hasLength(1));
      expect(EnemyTraitRules.dodgeChance(current()), 0);

      DebugActions.setTraitChance(container.read, enemy.id, null);
      expect(EnemyTraitRules.dodgeChance(current()), 20);

      DebugActions.setTraitChance(container.read, enemy.id, 100);
      final before = container.read(combatProvider);
      DebugActions.setTraitChance(container.read, 'absent', 0);
      expect(container.read(combatProvider), same(before));
    });

    /// Une run debug dont le registre chargé porte [enemies].
    Future<ProviderContainer> withRegistry(List<EnemyData> enemies) async {
      final container = ProviderContainer(
        overrides: [
          xpCurveProvider.overrideWithValue(_d67),
          shippedChargeOverride(),
          gameDataLoaderProvider.overrideWith(
            (ref) async => GameDataRegistry(
              enemies: enemies,
              heroes: const [],
              cards: const [],
              events: const [],
              passives: const [],
              relics: const [],
              forgeUpgrades: const [],
            ),
          ),
        ],
      );
      container.read(debugRunProvider.notifier).requestDebugRun();
      container.read(runProvider.notifier).startNewRun(paladin);
      await container.read(gameDataLoaderProvider.future);
      return container;
    }

    test('setTraitChance(null) sur un rat invoque garde pack et relance la '
        'meute', () async {
      final container = await withRegistry([alphaTest, ratTest]);
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(
        CombatState(enemies: [combat.rollIntent(instance(alphaTest, id: 'A'))]),
      );
      expect(combat.summon('A'), isTrue);
      EnemyInstance rat() => container
          .read(combatProvider)
          .enemies
          .singleWhere((e) => e.summonerId == 'A');

      DebugActions.setTraitChance(container.read, rat().id, null);

      expect(rat().data.traits, hasLength(1));
      expect(rat().data.traits.single, isA<PackTrait>());
      expect((rat().data.traits.single as PackTrait).value, 1);
      expect(rat().packRole, PackRole.member);
      expect(rat().auraMight, 1);
    });

    test('setTraitChance force la chance sans toucher pack ; aucun trait a '
        'chance, rien', () async {
      final dodgingRat = ratTest.withTraits(const [DodgeTrait(20)]);
      final dodgingAlpha =
          alphaTest.withSummon(SummonLink(dodgingRat, 2));
      final container = await withRegistry([dodgingAlpha, dodgingRat]);
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(CombatState(
        enemies: [combat.rollIntent(instance(dodgingAlpha, id: 'A'))],
      ));
      expect(combat.summon('A'), isTrue);
      EnemyInstance rat() => container
          .read(combatProvider)
          .enemies
          .singleWhere((e) => e.summonerId == 'A');

      DebugActions.setTraitChance(container.read, rat().id, 100);

      expect(EnemyTraitRules.dodgeChance(rat()), 100);
      expect(rat().data.traits.last, isA<PackTrait>());
      expect((rat().data.traits.last as PackTrait).value, 1);
      expect(rat().packRole, PackRole.member);

      final alpha = container
          .read(combatProvider)
          .enemies
          .singleWhere((e) => e.id == 'A');
      DebugActions.setTraitChance(container.read, 'A', 100);
      expect(
        container.read(combatProvider).enemies.singleWhere((e) => e.id == 'A'),
        same(alpha),
      );
    });

    test('maxEnemiesOnBoard vaut EncounterSystem.boardEnemies', () {
      expect(DebugActions.maxEnemiesOnBoard, EncounterSystem.boardEnemies);
      expect(DebugActions.maxEnemiesOnBoard, 6);
    });

    group('passer le seuil (A30)', () {
      /// Un Ogre de test (60 PV, rage sous 50 %) intact, son intention
      /// annoncée posée, seul sur le plateau d'une run debug.
      (ProviderContainer, EnemyInstance) ogreOnBoard() {
        final container = ProviderContainer(overrides: [
          xpCurveProvider.overrideWithValue(_d67),
          shippedChargeOverride(),
        ]);
        addTearDown(container.dispose);
        container.read(debugRunProvider.notifier).requestDebugRun();
        container.read(runProvider.notifier).startNewRun(paladin);
        final ogre = EnemyInstance(
          data: ogreTest,
          stats: EntityStats(maxPv: 60, currentPv: 60, armure: 0, might: 0),
          currentIntent: ogreTest.intents.first,
          intentStep: 2,
        );
        container
            .read(combatProvider.notifier)
            .updateState(CombatState(enemies: [ogre]));
        return (container, ogre);
      }

      test('passer le seuil : PV juste sous le seuil, phase passee, '
          'intention annoncee gardee', () {
        final (container, ogre) = ogreOnBoard();

        DebugActions.passThreshold(container.read, ogre.id);

        final after = container.read(combatProvider).enemies.single;
        // Sous 50 % de 60 : 29 PV tombent (2900 < 3000), 30 non.
        expect(after.stats.currentPv, 29);
        expect(after.phaseIndex, 1);
        expect(after.intentStep, 0);
        expect(after.currentIntent, same(ogre.currentIntent));
        expect(after.currentIntents, same(ogreTest.phases.first.intents));
      });

      test('le seuil vise est le prochain, un par un', () {
        final container = ProviderContainer(overrides: [
          xpCurveProvider.overrideWithValue(_d67),
          shippedChargeOverride(),
        ]);
        addTearDown(container.dispose);
        container.read(debugRunProvider.notifier).requestDebugRun();
        container.read(runProvider.notifier).startNewRun(paladin);
        final ogre = EnemyInstance(
          data: ogreDeuxSeuils,
          stats: EntityStats(maxPv: 60, currentPv: 60, armure: 0, might: 0),
        );
        container
            .read(combatProvider.notifier)
            .updateState(CombatState(enemies: [ogre]));

        DebugActions.passThreshold(container.read, ogre.id);
        expect(container.read(combatProvider).enemies.single.phaseIndex, 1);
        expect(container.read(combatProvider).enemies.single.stats.currentPv,
            29);

        DebugActions.passThreshold(container.read, ogre.id);
        final after = container.read(combatProvider).enemies.single;
        // Sous 25 % de 60 : 14 PV (1400 < 1500).
        expect(after.stats.currentPv, 14);
        expect(after.phaseIndex, 2);

        final before = container.read(combatProvider);
        DebugActions.passThreshold(container.read, ogre.id);
        expect(container.read(combatProvider), same(before),
            reason: 'plus de phase devant : rien');
      });

      test('le seuil visé n existe que pour un ennemi qui a une phase devant '
          'lui et au moins 1 PV sous le seuil', () {
        EnemyInstance withPv(EnemyData data, int maxPv, {int phase = 0}) =>
            EnemyInstance(
              data: data,
              stats: EntityStats(
                maxPv: maxPv,
                currentPv: maxPv,
                armure: 0,
                might: 0,
              ),
              phaseIndex: phase,
            );

        expect(DebugActions.thresholdHp(withPv(ogreTest, 60)), 29);
        expect(DebugActions.thresholdHp(withPv(ogreTest, 100)), 49);
        expect(DebugActions.thresholdHp(withPv(ogreDeuxSeuils, 60, phase: 1)),
            14);
        // Plus de phase devant.
        expect(DebugActions.thresholdHp(withPv(ogreTest, 60, phase: 1)), isNull);
        // Un ennemi d'aujourd'hui.
        expect(DebugActions.thresholdHp(withPv(goblinData, 20)), isNull);
        // 50 % de 2 PV : aucun entier ne tient sous le seuil.
        expect(DebugActions.thresholdHp(withPv(ogreTest, 2)), isNull);
        expect(DebugActions.thresholdHp(withPv(ogreTest, 3)), 1);
      });
    });

    test('chaque bonus du menu est un buff que createStatus sait creer', () {
      for (final id in DebugActions.buffIds) {
        final buff = DebugActions.buffOf(id);
        expect(buff, isNotNull, reason: id);
        expect(buff!.type, StatusType.buff, reason: id);
        expect(buff.id, id);
      }
      expect(DebugActions.buffOf('poison'), isNull);
    });

    test('poseBuff ajoute un point au heros ou a l ennemi vise, qui s additionne', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      final b = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [a, b]));

      DebugActions.poseBuff(container.read, 'might', enemyId: b.id);
      DebugActions.poseBuff(container.read, 'might', enemyId: b.id);
      DebugActions.poseBuff(container.read, 'armor_regen');
      DebugActions.poseBuff(container.read, 'poison', enemyId: a.id);

      final enemies = container.read(combatProvider).enemies;
      expect(enemies.first.stats.statuses, isEmpty);
      final might = enemies.last.stats.statuses.single;
      expect((might.id, might.type, might.value), ('might', StatusType.buff, 2));
      final hero = container.read(runProvider).heroStats.statuses;
      expect(hero.map((s) => s.id), contains('armor_regen'));
    });

    test('poseMark pose une marque au heros ou a l ennemi vise, une entree par appui', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      final b = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [a, b]));

      DebugActions.poseMark(container.read);
      DebugActions.poseMark(container.read);
      DebugActions.poseMark(container.read, enemyId: b.id);
      DebugActions.poseMark(container.read, enemyId: 'absent');

      final hero = container.read(runProvider).heroStats.statuses;
      expect(hero.where((s) => s.id == 'mark').length, 2);
      final mark = hero.firstWhere((s) => s.id == 'mark');
      expect((mark.type, mark.value, mark.duration),
          (StatusType.debuff, DebugActions.markValue, DebugActions.markTurns));
      final enemies = container.read(combatProvider).enemies;
      expect(enemies.first.stats.statuses, isEmpty);
      expect(enemies.last.stats.statuses.where((s) => s.id == 'mark').length, 1);
    });

    test('clearBuffs retire les bonus et laisse les alterations', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final poisoned = freshGoblin().copyWith(
        stats: EntityStats(
          maxPv: 20,
          currentPv: 20,
          armure: 0,
          might: 5,
          statuses: const [
            StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 3,
              duration: 3,
            ),
          ],
        ),
      );
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [poisoned]));
      DebugActions.poseBuff(container.read, 'hp_regen', enemyId: poisoned.id);
      DebugActions.poseBuff(container.read, 'might');

      DebugActions.clearBuffs(container.read);

      final statuses =
          container.read(combatProvider).enemies.single.stats.statuses;
      expect(statuses.map((s) => s.id), ['poison']);
      expect(
        container.read(runProvider).heroStats.statuses
            .where((s) => s.type == StatusType.buff),
        isEmpty,
      );
    });

    test('clearCharges vide les points et les pistes du heros et des ennemis', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [a]));
      final poison = StatusEffect(
        id: 'poison',
        name: 'Poison',
        type: StatusType.debuff,
        value: 2,
        duration: 3,
      );
      container.read(combatProvider.notifier).updateEnemyStats(
        a.id,
        a.stats.copyWith(statuses: [poison]),
      );
      for (var i = 0; i < 3; i++) {
        DebugActions.poseCharge(container.read, 'freeze', enemyId: a.id);
      }
      DebugActions.poseCharge(container.read, 'burn');
      DebugActions.poseCharge(container.read, 'shock');

      DebugActions.clearCharges(container.read);

      final hero = container.read(runProvider).heroStats;
      final foe = container.read(combatProvider).enemies.single.stats;
      expect(hero.charges, isEmpty);
      expect(hero.statuses, isEmpty);
      expect(foe.charges, isEmpty);
      expect(foe.statuses.map((s) => s.id), ['poison']);
    });

    test('skipEnemyPhase ne joue aucune fermeture de phase', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final a = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(
            enemies: [a],
            turnPhase: TurnPhase.enemy,
            phaseActorIds: [a.id],
            phaseClosing: const PhaseClosing(poisoned: false),
          ));
      for (var i = 0; i < 3; i++) {
        DebugActions.poseCharge(container.read, 'shock', enemyId: a.id);
      }

      DebugActions.skipEnemyPhase(container.read);

      final foe = container.read(combatProvider).enemies.single.stats;
      expect(foe.charges['shock']!.state, ChargeState.brokenActive);
      expect(container.read(combatProvider).turnPhase, TurnPhase.player);
      expect(container.read(combatProvider).phaseActorIds, isNull);
      // La garde de la fermeture reste : la scène, qui attend, finit la phase.
      expect(container.read(combatProvider).phaseClosing, isNotNull);
    });

    test('skipEnemyPhase pendant l attente de la fermeture : le Poison du heros '
        'ne frappe pas deux fois', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      combat.updateState(CombatState(enemies: [freshGoblin()]));
      final run = container.read(runProvider.notifier);
      run.addStatus(EffectResolver.createStatus('poison', 5, 3)!);
      final before = run.currentState.heroStats.currentPv;

      combat.startEnemyTurn();
      expect(combat.closeEnemyPhase(), isTrue);
      DebugActions.skipEnemyPhase(container.read);
      combat.endEnemyTurn();

      expect(run.currentState.heroStats.currentPv, before - 5);
    });
  });

  group('DebugActions — les boss (A43)', () {
    final goblinData = EnemyData(
      id: 'goblin',
      maxHp: 20,
      baseDamage: 5,
      spritePath: 'goblin.png',
      intents: [attackIntent(5)],
    );
    EnemyInstance freshGoblin() => EnemyInstance(
          data: goblinData,
          stats: EntityStats(maxPv: 20, currentPv: 20, armure: 0, might: 5),
        );

    List<MapNode> bossNodes(ProviderContainer c) => [
          for (final n in c.read(runProvider).mapNodes)
            if (n.type == MapNodeType.boss) n,
        ];

    test('choisir un boss l ecrit sur les trois noeuds de boss, et pose la '
        'position au repos d avant, fait, que le boss rend atteignable', () {
      final container = _startedRun();
      addTearDown(container.dispose);

      DebugActions.chooseBoss(container.read, 'mere_araignees');

      final run = container.read(runProvider);
      expect(bossNodes(container), hasLength(3));
      expect(bossNodes(container).map((n) => n.bossId),
          everyElement('mere_araignees'));
      expect(
        [
          for (final n in run.mapNodes)
            if (n.type != MapNodeType.boss) n.bossId,
        ],
        everyElement(isNull),
      );
      final rest = run.mapNodes.singleWhere((n) => n.id == run.currentNodeId);
      expect(rest.type, MapNodeType.rest);
      expect(rest.isCompleted, isTrue);
      expect(
        rest.connections.any(
          (id) => run.mapNodes.singleWhere((n) => n.id == id).type ==
              MapNodeType.boss,
        ),
        isTrue,
      );
    });

    test('hors d une run debug, choisir un boss n ecrit rien', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(debugRunProvider.notifier).requestNormalRun();
      container.read(runProvider.notifier).startNewRun(paladin);
      final before = container.read(runProvider);

      DebugActions.chooseBoss(container.read, 'mere_araignees');

      expect(container.read(runProvider), same(before));
      expect(bossNodes(container).map((n) => n.bossId), everyElement(isNull));
    });

    test('le bouton de seuil saute la soeur et vise le seuil plus bas', () {
      final json = mereJson();
      (json['phases'] as List).add({
        ...(json['phases'] as List).first as Map<String, dynamic>,
        'below': 25,
      }..remove('when')..remove('opening'));
      final mere = EnemyData.fromJson(json);
      EnemyInstance at(int phase) => EnemyInstance(
            data: mere,
            stats: EntityStats(maxPv: 200, currentPv: 200, armure: 0, might: 0),
            phaseIndex: phase,
          );

      // Avant tout seuil : le premier, 50 %.
      expect(DebugActions.thresholdHp(at(0)), 99);
      // Dans la phase has_minion, sa soeur no_minion est au meme seuil : elle
      // se saute, le seuil vise est celui de 25 %.
      expect(DebugActions.thresholdHp(at(1)), 49);
      expect(DebugActions.thresholdHp(at(2)), 49);
      expect(DebugActions.thresholdHp(at(3)), isNull);
    });

    test('eclore fait eclore l oeuf, sans attendre son compte', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final egg = instance(oeufTest, id: 'oeuf');
      final other = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [egg, other]));
      expect(egg.turnsToHatch, greaterThan(0));

      DebugActions.hatch(container.read, 'oeuf');

      final board = container.read(combatProvider).enemies;
      expect(board.map((e) => e.id), ['oeuf', other.id]);
      expect(board.first.data.id, ecloseTest.id);
      expect(board.last, same(other));
    });

    test('eclore ne fait rien d un ennemi qui n eclot pas, ni hors d une run '
        'debug', () {
      final container = _startedRun();
      addTearDown(container.dispose);
      final goblin = freshGoblin();
      container
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [goblin]));
      final before = container.read(combatProvider);

      DebugActions.hatch(container.read, goblin.id);
      expect(container.read(combatProvider), same(before));

      final normal = ProviderContainer();
      addTearDown(normal.dispose);
      normal.read(debugRunProvider.notifier).requestNormalRun();
      normal.read(runProvider.notifier).startNewRun(paladin);
      final egg = instance(oeufTest, id: 'oeuf');
      normal
          .read(combatProvider.notifier)
          .updateState(CombatState(enemies: [egg]));
      final eggBefore = normal.read(combatProvider);
      DebugActions.hatch(normal.read, 'oeuf');
      expect(normal.read(combatProvider), same(eggBefore));
    });

    test('l ajout propose la Couvee, pas les boss', () {
      final boss = EnemyData.fromJson(mereJson());

      expect(
        DebugActions.spawnable([goblinData, oeufTest, boss]).map((e) => e.id),
        [goblinData.id, oeufTest.id],
      );
    });
  });

  group('DebugActions — l acte et son biome (biomes, vague 1, L13)', () {
    // Un petit monde : cinq biomes a l'ordre, trois lieux faits, deux en
    // attente que le bois joue, et un boss par lieu.
    const order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];
    const made = ['bois', 'tombes', 'geole'];
    final rules = shippedEncounterRules(loop: {
      'order': order,
      'pending': ['braises', 'fosse'],
      'standIn': 'bois',
    });
    GameDataRegistry world() => GameDataRegistry(
          enemies: [
            for (final id in made)
              EnemyData(
                id: 'boss_$id',
                maxHp: 30,
                baseDamage: 5,
                spritePath: '$id.png',
                boss: id,
                intents: [attackIntent(5)],
              ),
          ],
          heroes: const [],
          cards: const [],
          events: const [],
          passives: const [],
          relics: const [],
          forgeUpgrades: const [],
          encounterRules: rules,
          locations: LocationCatalog.fromAssetKeys([
            for (final id in made) 'assets/data/locations/$id/combat.png',
          ]),
        );

    /// Une run neuve du petit monde, posee sur un noeud ; le tirage des
    /// boucles suit [seed].
    Future<ProviderContainer> runOf({
      int seed = 1,
      bool debug = true,
      MemoryJournalSink? sink,
    }) async {
      final container = journalContainer(sink: sink, overrides: [
        gameDataLoaderProvider.overrideWith((ref) async => world()),
        biomeRandomProvider.overrideWithValue(Random(seed)),
      ]);
      await container.read(gameDataLoaderProvider.future);
      final mode = container.read(debugRunProvider.notifier);
      debug ? mode.requestDebugRun() : mode.requestNormalRun();
      final run = container.read(runProvider.notifier)..startNewRun(paladin);
      run.travelToNode(run.currentState.mapNodes.first.id);
      return container;
    }

    /// Joue [action], et rend la run qu'elle ecrit, en une seule fois.
    RunState written(ProviderContainer container, void Function() action) {
      final states = <RunState>[];
      final listening = container.listen(runProvider, (_, s) => states.add(s));
      action();
      listening.close();
      return states.single;
    }

    Set<String?> bossesOf(RunState run) => {
          for (final node in run.mapNodes)
            if (node.type == MapNodeType.boss) node.bossId,
        };

    /// La run est a l'ouverture de [act], au biome [biome] joue par
    /// [location], sur une carte neuve et sans position.
    void expectOpened(
      RunState run, {
      required int act,
      required String biome,
      required String location,
      required RunState from,
    }) {
      expect(run.act, act);
      expect(run.biome, biome);
      expect(bossesOf(run), {'boss_$location'});
      expect(run.mapNodes, isNot(same(from.mapNodes)));
      expect(run.currentNodeId, isNull);
    }

    test('aller a un acte de la boucle garde l ordre, et pose le biome, la '
        'carte et la position', () async {
      final container = await runOf();
      for (final (act, biome, location) in [
        (4, 'braises', 'bois'),
        (2, 'tombes', 'tombes'),
        (1, 'bois', 'bois'),
      ]) {
        final before = container.read(runProvider);

        final run = written(
          container,
          () => DebugActions.goToAct(container.read, act),
        );

        expect(run.biomeOrder, order, reason: 'acte $act');
        expectOpened(run,
            act: act, biome: biome, location: location, from: before);
      }
    });

    // 🔒 M1, M4, M21 : chaque boucle a son ordre, qui ne s'ouvre pas sur le
    // dernier biome de l'ordre garde ; la premiere suit l'ordre ecrit.
    test('aller a un acte d une autre boucle tire l ordre de celle-ci, meme '
        'hors de sa premiere place', () async {
      for (var seed = 0; seed < 10; seed++) {
        final dice = Random(seed);
        final second = BiomeRules.orderOf(2, rules.loop,
            previousLast: order.last, random: dice);
        final third = BiomeRules.orderOf(3, rules.loop,
            previousLast: second.last, random: dice);
        final container = await runOf(seed: seed);
        RunState goTo(int act) => written(
              container,
              () => DebugActions.goToAct(container.read, act),
            );

        for (final (act, drawn) in [
          (8, second),
          // Dans la boucle, sa premiere place comprise, l'ordre reste.
          (6, second),
          (10, second),
          (13, third),
          // La boucle 1 reprend l'ordre ecrit.
          (3, order),
        ]) {
          final run = goTo(act);
          expect(run.biomeOrder, drawn, reason: 'graine $seed, acte $act');
          expect(run.biome, drawn[(act - 1) % 5],
              reason: 'graine $seed, acte $act');
        }
      }
    });

    test('un acte sous 1 ouvre l acte 1', () async {
      final container = await runOf();

      DebugActions.goToAct(container.read, 0);

      expect(container.read(runProvider).act, 1);
      expect(container.read(runProvider).currentNodeId, isNull);
    });

    test('aller a l acte clot l acte quitte au journal, choisir un biome non',
        () async {
      final sink = MemoryJournalSink();
      final container = await runOf(sink: sink);
      container.read(runJournalProvider.notifier).openRun();
      List<Object?> ended() => [
            for (final event in sink.events)
              if (event['type'] == 'act_end') event['act'],
          ];

      DebugActions.chooseBiome(container.read, 'geole');
      expect(ended(), isEmpty);

      DebugActions.goToAct(container.read, 4);
      expect(ended(), [1]);
    });

    test('choisir un biome echange sa place avec celui de l acte : l ordre '
        'reste une permutation, et la carte prend ses boss', () async {
      final container = await runOf();
      DebugActions.goToAct(container.read, 2);

      for (final (biome, location, swapped) in [
        ('geole', 'geole', ['bois', 'geole', 'tombes', 'braises', 'fosse']),
        ('fosse', 'bois', ['bois', 'fosse', 'tombes', 'braises', 'geole']),
      ]) {
        final before = container.read(runProvider);

        final run = written(
          container,
          () => DebugActions.chooseBiome(container.read, biome),
        );

        expect(run.biomeOrder, swapped);
        expectOpened(run,
            act: 2, biome: biome, location: location, from: before);
      }

      // La suite de la boucle joue l'ordre echange.
      DebugActions.advanceToNextAct(container.read);
      expect(container.read(runProvider).biome, 'tombes');
    });

    test('a la premiere place d une boucle, choisir un biome garde l ordre '
        'tire', () async {
      final container = await runOf();
      DebugActions.goToAct(container.read, 6);
      final drawn = container.read(runProvider).biomeOrder;

      DebugActions.chooseBiome(container.read, drawn[3]);

      expect(
        container.read(runProvider).biomeOrder,
        [drawn[3], drawn[1], drawn[2], drawn[0], drawn[4]],
      );
      expect(container.read(runProvider).biome, drawn[3]);
    });

    test('un biome hors de l ordre ne se choisit pas', () async {
      final container = await runOf();
      final before = container.read(runProvider);

      DebugActions.chooseBiome(container.read, 'grenier');

      expect(container.read(runProvider), same(before));
    });

    test('hors d une run debug, ni l acte ni le biome ne changent', () async {
      final container = await runOf(debug: false);
      final before = container.read(runProvider);

      DebugActions.goToAct(container.read, 4);
      DebugActions.chooseBiome(container.read, 'geole');

      expect(container.read(runProvider), same(before));
    });
  });

  group('DebugActions — evolutions de signature (P-7 (a))', () {
    late GameDataRegistry registry;
    setUpAll(() async {
      registry = await loadGameDataRegistry(rootBundle);
    });

    /// Une run de la classe livrée [classId], debug ou non.
    ProviderContainer start(String classId, {bool debug = true}) {
      final container = ProviderContainer();
      final debugRun = container.read(debugRunProvider.notifier);
      debug ? debugRun.requestDebugRun() : debugRun.requestNormalRun();
      final hero = registry.heroes.singleWhere((h) => h.id == classId);
      container
          .read(runProvider.notifier)
          .startNewRun(hero, null, hero.getSignatures(registry));
      addTearDown(container.dispose);
      return container;
    }

    List<String> taken(ProviderContainer container, String signatureId) =>
        container
            .read(runProvider)
            .signatures
            .singleWhere((s) => s.data.id == signatureId)
            .evolutions;

    bool take(ProviderContainer c, String signatureId, String evolutionId) =>
        DebugActions.takeSignatureEvolution(c.read, signatureId, evolutionId);

    test(
      'takeSignatureEvolution suit le palier : une majeure refusee d abord, '
      'admise apres une mineure',
      () {
        final c = start('paladin');

        expect(take(c, 'smite', 'haste'), isFalse);
        expect(taken(c, 'smite'), isEmpty);
        expect(take(c, 'smite', 'zeal'), isTrue);
        expect(taken(c, 'smite'), ['zeal:1']);
        expect(take(c, 'smite', 'haste'), isTrue);
        expect(taken(c, 'smite'), ['zeal:1', 'haste:1']);
      },
    );

    test(
      'une mineure reprise monte a sa place ; une majeure prise ou exclue est '
      'refusee',
      () {
        final c = start('berserker');

        expect(take(c, 'reckless_strike', 'brutality'), isTrue);
        expect(take(c, 'reckless_strike', 'haste'), isTrue);
        expect(take(c, 'reckless_strike', 'brutality'), isTrue);
        expect(taken(c, 'reckless_strike'), ['brutality:2', 'haste:1']);

        expect(take(c, 'reckless_strike', 'devastation'), isFalse);
        expect(take(c, 'reckless_strike', 'haste'), isFalse);
        expect(taken(c, 'reckless_strike'), ['brutality:2', 'haste:1']);
        expect(take(c, 'reckless_strike', 'cleave'), isTrue);
        expect(
          taken(c, 'reckless_strike'),
          ['brutality:2', 'haste:1', 'cleave:1'],
        );
      },
    );

    test(
      'l attente n est pas exigee : acceptee au niveau 1, le niveau du heros '
      'ne bouge pas, rien n est sauve',
      () {
        final c = start('paladin');
        final smite = c
            .read(runProvider)
            .signatures
            .singleWhere((s) => s.data.id == 'smite');
        expect(smite.pendingFor(c.read(runProvider).heroStats.level), 0);

        expect(take(c, 'smite', 'zeal'), isTrue);

        expect(c.read(runProvider).heroStats.level, 1);
        expect(c.read(checkpointProvider), 0);
      },
    );

    test(
      'hors du pool, hors de la run ou hors d une run debug, rien n est ecrit',
      () {
        final c = start('paladin');
        final before = [for (final s in c.read(runProvider).signatures) s.evolutions];

        expect(take(c, 'smite', 'ghost'), isFalse);
        expect(take(c, 'reckless_strike', 'zeal'), isFalse);
        final normal = start('paladin', debug: false);
        final normalBefore = [
          for (final s in normal.read(runProvider).signatures) s.evolutions,
        ];
        expect(take(normal, 'smite', 'zeal'), isFalse);

        expect([for (final s in c.read(runProvider).signatures) s.evolutions],
            before);
        expect([
          for (final s in normal.read(runProvider).signatures) s.evolutions,
        ], normalBefore);
      },
    );

    test(
      'clearSignatureEvolutions rend la signature sans evolution, et elle '
      'seule',
      () {
        final c = start('paladin');
        take(c, 'smite', 'zeal');
        take(c, 'smite', 'haste');
        take(c, 'holy_shield', 'ward');
        expect(taken(c, 'smite'), ['zeal:1', 'haste:1']);
        expect(taken(c, 'holy_shield'), ['ward:1']);

        DebugActions.clearSignatureEvolutions(c.read, 'smite');

        expect(taken(c, 'smite'), isEmpty);
        expect(taken(c, 'holy_shield'), ['ward:1']);
      },
    );
  });
}
