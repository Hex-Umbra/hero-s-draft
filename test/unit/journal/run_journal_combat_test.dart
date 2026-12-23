import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat/status_effect_processor.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/reward_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_collapse.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/data/xp_curve_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import '../contracts_fixtures.dart';
import '../enemy_phase_helper.dart';
import '../intent_fixtures.dart';
import '../shipped_data.dart';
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
  final weakGoblin = EnemyData(
    id: 'weak_goblin',
    nameEn: 'Weak goblin',
    nameFr: 'Gobelin faible',
    maxHp: 5,
    baseDamage: 5,
    spritePath: 'goblin.png',
    tier: 1,
    intents: [attackIntent(5)],
  );
  final pion = EnemyData(
    id: 'pion',
    maxHp: 4,
    baseDamage: 1,
    spritePath: '',
    intents: [attackIntent(1)],
  );
  final paladin = HeroData(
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

  group('RunJournal, les combats', () {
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

    List<Map<String, Object?>> actors(Map<String, Object?> event) =>
        (event['actors'] as List).cast<Map<String, Object?>>();

    Map<String, Object?> actor(Map<String, Object?> event, String id) =>
        actors(event).firstWhere((a) => a['id'] == id);

    void enterCombatNode() {
      final node = run.currentState.mapNodes
          .firstWhere((n) => n.type == MapNodeType.combat);
      run.travelToNode(node.id);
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

    test('la rencontre porte la recompense, les places, et les tiers, m, k, XP '
        'et or de chaque ennemi, sans m d acte (L27)', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      final e = ofType('encounter').single;
      expect(e['nodeType'], 'combat');
      expect(e.containsKey('m'), isFalse);
      // La recompense du noeud (C18).
      expect(e['reward'], 28);
      expect(e['places'], 1);
      expect(e.containsKey('budget'), isFalse);
      expect(e.containsKey('enemyLevel'), isFalse);
      expect(e.containsKey('price'), isFalse);
      // Sans registre charge, les cles de l acte sont la, nulles (L27).
      expect(e, containsPair('loop', isNull));
      expect(e, containsPair('actLevel', isNull));
      final enemies = (e['enemies'] as List).cast<Map<String, Object?>>();
      expect(enemies, hasLength(1));
      // Seul au combat de l acte 1 : m = 1, toute la recompense.
      expect(enemies.single, {
        'id': 'goblin',
        'tier': 1,
        'drawnTier': 1,
        'hp': 20,
        'damage': 5,
        'm': closeTo(1, 1e-9),
        'k': 0,
        'champion': false,
        'xp': 28,
        'gold': 7,
      });
    });

    test('la rencontre d un boss ne porte aucun des deux tiers : un boss n en a '
        'pas', () {
      final mere = EnemyData(
        id: 'mere',
        maxHp: 100,
        baseDamage: 8,
        spritePath: 'mere.png',
        boss: 'foret',
        headPath: 'mere_head.png',
        intents: [attackIntent(8)],
      );

      combat.initializeCombat(1, MapNodeType.boss, [goblin, mere], bossId: 'mere');

      final enemies = (ofType('encounter').single['enemies'] as List)
          .cast<Map<String, Object?>>();
      expect(enemies.single['id'], 'mere');
      for (final key in ['tier', 'drawnTier']) {
        expect(enemies.single, containsPair(key, isNull));
      }
    });

    test('un ennemi tombe en os puis releve n a qu une ligne par fin de tour, '
        'les degats de ses deux vies reunis sous son id ; chaque os a la sienne',
        () {
      final king = EnemyData(
        id: 'roi',
        maxHp: 40,
        baseDamage: 1,
        spritePath: '',
        intents: [attackIntent(1)],
        collapse: const EnemyCollapse(
          afterTurns: 1,
          share: 50,
          riseFr: 'Il se relève !',
          riseEn: 'It rises!',
          defeatFr: 'Il est vaincu',
          defeatEn: 'It is defeated',
          pieces: [
            CollapsePiece(
              enemyId: 'crane',
              brokenShare: 25,
              brokenFr: 'La pièce se brise !',
              brokenEn: 'The piece shatters!',
            ),
            CollapsePiece(
              enemyId: 'cotes',
              armor: 4,
              brokenFr: 'La pièce se brise !',
              brokenEn: 'The piece shatters!',
            ),
          ],
        ),
      ).withEntrants({
        for (final id in ['crane', 'cotes'])
          id: EnemyData(
            id: id,
            maxHp: 10,
            baseDamage: 0,
            spritePath: '',
            summonedOnly: true,
          ),
      });
      combat.initializeCombat(1, MapNodeType.combat, [king]);
      final id = combat.currentState.enemies.single.id;
      void hit(String actor, int amount) {
        final enemy = combat.currentState.enemies
            .firstWhere((e) => e.id == actor || e.data.id == actor);
        combat.updateEnemyStats(enemy.id, enemy.stats.takeDamage(amount));
        combat.cleanDeadEnemies();
      }

      void endTurn() {
        runEnemyPhase(combat);
        combat.endEnemyTurn();
        combat.startPlayerTurn();
      }

      hit(id, 99);
      endTurn();
      hit('crane', 99);
      endTurn();
      // Relevé à 10 PV et 4 d'Armure.
      hit(id, 99);
      expect(combat.currentState.isVictory, isTrue);

      final turns = ofType('turn_end');
      var taken = 0;
      for (final turn in turns) {
        final lines = [
          for (final line in actors(turn))
            if (line['id'] == id) line,
        ];
        expect(lines.length, lessThanOrEqualTo(1));
        for (final line in lines) {
          taken += line['taken']! as int;
        }
      }
      expect(taken, 40 + 10);
      expect(actor(turns.first, id)['hp'], 0);
      expect(
        [for (final line in actors(turns.first)) line['actor']],
        ['hero', 'crane', 'cotes', 'roi'],
      );
      expect(
        [for (final line in actors(turns.last)) line['actor']],
        ['hero', 'roi'],
      );
    });

    test('la fin du tour du heros porte ses degats et ceux de l ennemi', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      final enemy = combat.currentState.enemies.first;

      combat.updateEnemyStats(enemy.id, enemy.stats.takeDamage(12));
      combat.startEnemyTurn();

      final end = ofType('turn_end').single;
      expect(end['side'], 'hero');
      expect(end['turn'], 1);
      expect(actors(end).first['actor'], 'hero');
      expect(actors(end).first['dealt'], 12);
      expect(actors(end).first['raw'], 12);
      expect(actor(end, enemy.id)['taken'], 12);
    });

    test('un coup de l ennemi qui agit lui est attribue, armure comprise', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      final enemy = combat.currentState.enemies.first;
      combat.startEnemyTurn();
      run.updateHeroStats((s) => s.copyWith(armure: 4));

      journal.enemyActs(enemy.id);
      run.takeDamage(10);
      combat.endEnemyTurn();

      final end = ofType('turn_end').last;
      expect(end['side'], 'enemies');
      expect(actor(end, enemy.id)['raw'], 10);
      expect(actor(end, enemy.id)['dealt'], 6);
      expect(actors(end).first['taken'], 6);
      expect(actors(end).first['absorbed'], 4);
      expect((end['other'] as Map)['raw'], 0);
    });

    test('l excedent du coup mortel ne compte pas', () {
      combat.initializeCombat(1, MapNodeType.combat, [weakGoblin]);
      final enemy = combat.currentState.enemies.first;

      combat.updateEnemyStats(enemy.id, enemy.stats.takeDamage(12));
      combat.startEnemyTurn();

      final end = ofType('turn_end').single;
      expect(actors(end).first['dealt'], 5);
      expect(actor(end, enemy.id)['taken'], 5);
    });

    test('un coup hors action ennemie va dans other', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      run.takeDamage(3);
      combat.startEnemyTurn();

      final end = ofType('turn_end').single;
      expect((end['other'] as Map)['raw'], 3);
      expect((end['other'] as Map)['dealt'], 3);
      for (final a in actors(end).skip(1)) {
        expect(a['dealt'], 0);
        expect(a['raw'], 0);
      }
    });

    test('les statuts du heros comptent leurs degats bruts', () {
      final stats = EntityStats(
        maxPv: 50,
        currentPv: 40,
        armure: 0,
        might: 0,
        statuses: const [
          StatusEffect(
            id: 'poison',
            name: 'Poison',
            type: StatusType.debuff,
            value: 4,
            duration: 3,
          ),
          StatusEffect(
            id: 'hp_regen',
            name: 'Regeneration',
            type: StatusType.buff,
            value: 2,
            duration: 3,
          ),
        ],
      );

      expect(
        StatusEffectProcessor.playerStatusDamage(
          stats,
          const ChargeCatalog.empty(),
        ),
        4,
      );
    });

    test('le pic : le plus gros tour, avant l Armure, sur les PV max', () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      final enemy = combat.currentState.enemies.first;

      // Premiere phase ennemie : 10 + 8 bruts, dont 12 arretes par l Armure.
      combat.startEnemyTurn();
      run.updateHeroStats((s) => s.copyWith(armure: 12));
      journal.enemyActs(enemy.id);
      run.takeDamage(10);
      run.takeDamage(8);
      combat.endEnemyTurn();
      // Seconde phase, plus douce : 5 bruts.
      combat.startEnemyTurn();
      journal.enemyActs(enemy.id);
      run.takeDamage(5);
      combat.endEnemyTurn();
      winAndLeave();

      final record = journal.actCombats.single;
      expect(record.peakRaw, 18);
      expect(record.heroMaxHp, 100);
    });

    test('le Poison du heros, tombe a la fin de la phase ennemie, reste hors '
        'du pic et hors du compte de l ennemi qui vient d agir (M60)', () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      final enemy = combat.currentState.enemies.first;
      combat.startEnemyTurn();
      journal.enemyActs(enemy.id);
      run.takeDamage(7);
      run.updateHeroStats(
        (s) => s.copyWith(
          statuses: const [
            StatusEffect(
              id: 'poison',
              name: 'Poison',
              type: StatusType.debuff,
              value: 9,
              duration: 3,
            ),
          ],
        ),
      );
      combat.endEnemyTurn();
      run.startTurn();

      final end = ofType('turn_end').last;
      expect(end['side'], 'enemies');
      expect(actor(end, enemy.id)['raw'], 7);
      expect(end['other'], {'raw': 9, 'dealt': 9, 'absorbed': 0});
      winAndLeave();

      final record = journal.actCombats.single;
      expect(record.peakRaw, 7);
      // Le Poison use pourtant le heros : il compte dans l usure.
      expect(record.hpLost, 16);
    });

    void markHero(int value) =>
        run.addStatus(EffectResolver.createStatus('mark', value, 1)!);

    test(
        'la marque compte au pic et a l usure, dans other ; l Armure ennemie '
        'qui retombe le meme soir n est pas absorbee', () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      final enemy = combat.currentState.enemies.first;
      combat.updateEnemyStats(enemy.id, enemy.stats.copyWith(armure: 7));
      run.updateHeroStats((s) => s.copyWith(armure: 30));
      markHero(40);

      runEnemyPhaseStart(combat);
      expect(combat.currentState.enemies.single.stats.armure, 0);
      combat.endEnemyTurn();

      final ends = ofType('turn_end');
      expect(ends.map((e) => e['side']), ['hero', 'enemies']);
      expect((ends.first['other'] as Map)['raw'], 0);
      expect(ends.last['other'], {'raw': 40, 'dealt': 10, 'absorbed': 30});
      for (final end in ends) {
        expect(actor(end, enemy.id)['absorbed'], 0);
        expect(actor(end, enemy.id)['dealt'], 0);
      }

      winAndLeave();
      final record = journal.actCombats.single;
      expect(record.peakRaw, 40);
      expect(record.hpLost, 10);
    });

    test('mortelle, elle est dans le combat que la mort clot, une seule fois',
        () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 10));
      final turn = combat.currentState.turnCount;
      markHero(40);
      markHero(40);

      runEnemyPhase(combat);
      combat.endEnemyTurn();
      combat.startPlayerTurn();

      final ends = ofType('turn_end');
      expect(ends.map((e) => e['side']), ['hero', 'enemies']);
      expect(ends.last['other'], {'raw': 40, 'dealt': 10, 'absorbed': 0});
      final end = ofType('combat_end').single;
      expect(end['outcome'], 'defeat');
      expect(end['turns'], turn);
      expect(end['peakRaw'], 40);
      expect(end['enemyRaw'], 40);
      expect(end['hpEnd'], 0);
      expect(end['enemyActed'], false);
      expect(ofType('run_end').single['cause'], 'death');
    });

    test('un Poison mortel est dans le combat que la mort clot, une seule fois '
        '(M60)', () {
      enterCombatNode();
      run.updateHeroStats((s) => s.copyWith(currentPv: 6, armure: 3));
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      run.addStatus(EffectResolver.createStatus('poison', 20, 2)!);

      combat.startEnemyTurn();
      combat.closeEnemyPhase();
      combat.endEnemyTurn();
      combat.startPlayerTurn();

      expect(
        ofType('turn_end').last['other'],
        {'raw': 20, 'dealt': 6, 'absorbed': 3},
      );
      // Sa part à part, que la page retire du pic : par camp, 0 hors d'elle.
      expect([for (final e in ofType('turn_end')) e['ownStatusRaw']], [0, 20]);
      final end = ofType('combat_end').single;
      expect(end['outcome'], 'defeat');
      expect(end['hpLost'], 6);
      expect(end['enemyRaw'], 20);
      expect(end['peakRaw'], 0);
    });

    test('la dette des Contrats se note comme le Poison, hors du pic, mortelle '
        'comprise (biomes, vague 4, F21)', () {
      enterCombatNode();
      run.updateHeroStats((s) => s.copyWith(currentPv: 3, armure: 50));
      final peddler = EnemyData.fromJson({...peddlerJson(), 'tier': 1});
      combat.initializeCombat(1, MapNodeType.combat, [peddler]);
      combat.signContract(combat.currentState.enemies.single.id);

      combat.startEnemyTurn();
      combat.closeEnemyPhase();

      expect(
        ofType('turn_end').last['other'],
        {'raw': 4, 'dealt': 3, 'absorbed': 0},
      );
      expect(ofType('turn_end').last['ownStatusRaw'], 4);
      final end = ofType('combat_end').single;
      expect(end['outcome'], 'defeat');
      expect(end['hpLost'], 3);
      expect(end['peakRaw'], 0);
    });

    test('le Poison qui tue ne laisse aucune dette se noter apres lui', () {
      enterCombatNode();
      run.updateHeroStats((s) => s.copyWith(currentPv: 6));
      final peddler = EnemyData.fromJson({...peddlerJson(), 'tier': 1});
      combat.initializeCombat(1, MapNodeType.combat, [peddler]);
      combat.signContract(combat.currentState.enemies.single.id);
      run.addStatus(EffectResolver.createStatus('poison', 20, 2)!);

      combat.startEnemyTurn();
      combat.closeEnemyPhase();

      expect(combat.currentState.owedDebt, 4);
      expect(
        ofType('turn_end').last['other'],
        {'raw': 20, 'dealt': 6, 'absorbed': 0},
      );
      expect(ofType('turn_end').last['ownStatusRaw'], 20);
      expect(ofType('combat_end').single['hpLost'], 6);
    });

    test('les PV payes pour une carte se notent a part', () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      expect(run.consumeResource(hp: 6), isTrue);
      run.takeDamage(4);
      winAndLeave();

      final record = journal.actCombats.single;
      expect(record.hpPaid, 6);
      expect(record.hpLost, 10);
      expect(ofType('combat_end').single['hpPaid'], 6);
      expect(ofType('combat_end').single['peakRaw'], 0);
    });

    test('la classe du run est gardee a l ouverture du journal', () {
      expect(container.read(runJournalProvider).heroClass, 'paladin');
    });

    test('les PV de depart comptent la reserve, pas les invoques', () {
      enterCombatNode();
      // A l acte 30, six places au moins : la reserve se remplit (A5).
      combat.initializeCombat(1, MapNodeType.combat, [pion], act: 30);
      final state = combat.currentState;
      expect(state.pendingEnemies, isNotEmpty);
      final expected = [...state.enemies, ...state.pendingEnemies]
          .fold<int>(0, (sum, e) => sum + e.stats.currentPv);

      winAndLeave();

      expect(ofType('combat_end').single['enemyHpStart'], expected);
    });

    test('une victoire avant toute action ennemie ecrit combat_end a la fin '
        'du noeud', () {
      enterCombatNode();
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      winAndLeave();

      final end = ofType('combat_end').single;
      expect(end['outcome'], 'victory');
      expect(end['enemyActed'], false);
      expect(end['turns'], 1);
      expect(end['heroTurns'], 1);
      expect(end['enemyTurns'], 0);
      final rewards = end['rewards'] as Map;
      expect(rewards['gold'], container.read(rewardProvider).goldGained);
      expect(rewards['relic'], isNull);
      expect(rewards['bossCards'], isNull);
      expect(journal.actCombats, hasLength(1));
      expect(journal.actCombats.single.victory, isTrue);
      expect(container.read(runJournalProvider).combat, isNull);
    });

    test('la vue du combat en cours suit les acteurs et garde cinq lignes', () {
      combat.initializeCombat(1, MapNodeType.combat, [goblin]);

      for (var i = 1; i <= 7; i++) {
        journal.cardPlayed('carte_$i', signature: false);
      }

      final view = container.read(runJournalProvider).combat!;
      expect(view.recent, hasLength(5));
      expect(view.recent.last, 'Carte carte_7');
      expect(view.actors.first.label, 'Héros');
      expect(view.actors[1].label, 'Gobelin');
      expect(view.nodeType, 'combat');
      expect(view.turn, 1);
    });

    test('sans run ouverte, un combat n ecrit rien', () {
      journal.closeRun(RunEndCause.abandoned);

      combat.initializeCombat(1, MapNodeType.combat, [goblin]);
      combat.startEnemyTurn();

      expect(sink.events.last['type'], 'run_end');
      expect(sink.events, hasLength(2));
      expect(container.read(runJournalProvider).combat, isNull);
    });
  });

  group('RunJournal, l acte de la rencontre (biomes, L27)', () {
    /// Deux biomes, le second sans lieu : le premier le joue. A l acte 4, la
    /// seconde place de la boucle 2, au niveau 9 + 1.
    final rules = EncounterRulesData.fromJson({
      ...shippedEncounterRulesJson(
        loop: {
          'order': ['bois', 'tombes'],
          'pending': ['tombes'],
          'standIn': 'bois',
        },
      ),
      'levels': {
        'places': [1, 9],
        'perLoop': 1,
      },
    });

    /// Une rencontre de [goblin] a l acte 4, sur un registre qui porte
    /// [registryRules] et, si [withLocation], le lieu du bois.
    Future<(ProviderContainer, Map<String, Object?>)> encounterAtActFour({
      required EncounterRulesData? registryRules,
      bool withLocation = true,
    }) async {
      final sink = MemoryJournalSink();
      final container = journalContainer(
        sink: sink,
        overrides: [
          encounterRulesProvider.overrideWithValue(rules),
          gameDataLoaderProvider.overrideWith(
            (ref) async => GameDataRegistry(
              enemies: [goblin],
              heroes: const [],
              cards: const [],
              events: const [],
              passives: const [],
              relics: const [],
              forgeUpgrades: const [],
              encounterRules: registryRules,
              locations: withLocation
                  ? LocationCatalog.fromAssetKeys(
                      const ['assets/data/locations/bois/combat.png'],
                    )
                  : const LocationCatalog.empty(),
            ),
          ),
        ],
      );
      await container.read(gameDataLoaderProvider.future);
      final run = container.read(runProvider.notifier)..startNewRun(paladin);
      container.read(runJournalProvider.notifier).openRun();
      for (var act = 1; act < 4; act++) {
        run.advanceToNextWorld();
      }
      container
          .read(combatProvider.notifier)
          .initializeCombat(1, MapNodeType.combat, [goblin], act: 4);
      return (
        container,
        sink.events.singleWhere((e) => e['type'] == 'encounter'),
      );
    }

    test('elle porte le biome nomme par l ordre, le lieu qui le joue, la '
        'boucle, la place et le niveau de l acte ; level reste celui du heros',
        () async {
      final (container, e) = await encounterAtActFour(registryRules: rules);

      expect(e['act'], 4);
      expect(e['biome'], 'tombes');
      expect(e['location'], 'bois');
      expect(e['loop'], 2);
      expect(e['loopPlace'], 2);
      expect(e['actLevel'], 10);
      expect(e['level'], container.read(runProvider).heroStats.level);
      expect(e['level'], isNot(e['actLevel']));
    });

    test('un promu porte son tier naturel et celui sous lequel il est tire, '
        'sans plafond', () async {
      final (container, e) = await encounterAtActFour(registryRules: rules);

      final combat = container.read(combatProvider);
      final drawn = [...combat.enemies, ...combat.pendingEnemies];
      final enemies = (e['enemies'] as List).cast<Map<String, Object?>>();
      expect(enemies.map((enemy) => enemy['tier']).toSet(), {goblin.tier});
      expect(
        enemies.map((enemy) => enemy['drawnTier']).toList()..sort(),
        [for (final enemy in drawn) goblin.tier + enemy.promotion.tiers]
          ..sort(),
      );
      for (final enemy in enemies) {
        // Le plancher de l acte : un niveau sous le sien.
        expect(enemy['drawnTier'], greaterThanOrEqualTo(9));
      }
    });

    test('sans regles ou sans lieu, les cles de l acte sont nulles, et rien ne '
        'leve', () async {
      final (_, unruled) = await encounterAtActFour(registryRules: null);
      final (_, nowhere) = await encounterAtActFour(
        registryRules: rules,
        withLocation: false,
      );

      for (final e in [unruled, nowhere]) {
        for (final key in [
          'biome',
          'location',
          'loop',
          'loopPlace',
          'actLevel',
        ]) {
          expect(e, containsPair(key, isNull));
        }
      }
    });
  });
}
