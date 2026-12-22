import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_skills_link.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// L'abri (biomes, vague 3, M56, M64) : tant que l'intention annoncée le porte,
/// aucun dégât, d'aucune source, n'ôte ni PV ni Armure à son porteur ; ce que la
/// carte pose d'autre se pose. Le porteur de test, « A », annonce l'abri puis
/// deux coups ; « B », son voisin, n'en a pas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> shelterJson({Object? shelter = true}) => {
        'shelter': shelter,
        'effects': [
          {
            'type': 'apply_status',
            'statusId': 'might',
            'value': 3,
            'duration': 99,
            'target': 'self',
          },
        ],
      };

  late GameDataRegistry registry;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUpAll(() async => registry = await loadGameDataRegistry(rootBundle));
  setUp(() {
    container = ProviderContainer(
      overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
      ],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    final paladin = registry.heroes.singleWhere((h) => h.id == 'paladin');
    run.startNewRun(paladin, null, paladin.getSignatures(registry));
  });
  tearDown(() => container.dispose());

  ChargeData charge(String id) => shippedChargeCatalog()[id]!;

  EnemyInstance foe(
    String id, {
    List<EnemyIntent>? intents,
    List<EnemyTrait> traits = const [],
    List<EnemyPhaseData> phases = const [],
    int armor = 0,
  }) =>
      EnemyInstance(
        id: id,
        data: EnemyData(
          id: id.toLowerCase(),
          maxHp: 200,
          baseDamage: 1,
          spritePath: '',
          intents: intents ?? [attackIntent(1)],
          traits: traits,
          phases: phases,
        ),
        stats: EntityStats(maxPv: 200, currentPv: 200, armure: armor, might: 0),
      );

  EnemyInstance sheltered({
    List<EnemyTrait> traits = const [],
    int armor = 7,
    Map<String, dynamic>? intent,
  }) =>
      foe(
        'A',
        traits: traits,
        armor: armor,
        intents: [
          EnemyIntent.fromJson(intent ?? shelterJson()),
          attackIntent(1),
          attackIntent(1),
        ],
      );

  /// [enemies] au combat, leur première intention annoncée, « A » visé.
  void fight(List<EnemyInstance> enemies) => combat.state = CombatState(
        enemies: [
          for (final enemy in enemies) combat.rollIntent(enemy, board: enemies),
        ],
        selectedEnemyId: 'A',
        turnPhase: TurnPhase.player,
      );

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);

  void change(String id, EntityStats Function(EntityStats) edit) =>
      combat.updateEnemyStats(id, edit(byId(id).stats));

  void pose(String id, String chargeId, int points) => change(
        id,
        (s) => ChargeRules.pose(s, charge(chargeId), points, ChargeBearer.enemy),
      );

  void status(String id, String statusId, int value, int turns) => change(
        id,
        (s) => s.addStatus(
          EffectResolver.createStatus(statusId, value, turns)!,
        ),
      );

  void play({
    int value = 9,
    int hits = 1,
    CardTarget target = CardTarget.singleEnemy,
    List<CardEffect> then = const [],
    List<String> runes = const [],
  }) {
    final card = CardInstance(
      data: CardData(
        id: 'test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: target,
        effects: [CardEffect(type: 'damage', value: value, hits: hits), ...then],
      ),
      forgeUpgrades: runes,
    );
    expect(
      EffectResolver.resolveCard(
        card,
        run,
        container.read(deckProvider.notifier),
        combat,
        combat.currentState.selectedEnemyId,
        container.read(effectRegistryProvider),
      ),
      isTrue,
    );
  }

  /// « A » n'a perdu ni PV ni Armure, et [hits] coups se sont arrêtés.
  void expectUntouched({int armor = 7, required int hits}) {
    final stats = byId('A').stats;
    expect(
      (stats.currentPv, stats.armure, stats.shelteredHits),
      (200, armor, hits),
    );
  }

  int statusValue(String id, String statusId) => byId(id)
      .stats
      .statuses
      .where((s) => s.id == statusId)
      .fold(0, (sum, s) => sum + s.value);

  group('🔒 M64, un coup du heros sur un ennemi a l abri', () {
    test('ni PV ni Armure, un arret par coup, la perforation comprise', () {
      fight([sheltered()]);
      play(hits: 3);
      expectUntouched(hits: 3);
      play(value: 300, runes: ['piercing:1']);
      expectUntouched(hits: 4);
    });

    test('ce que la carte pose ensuite se pose, statut et charge', () {
      fight([sheltered()]);
      play(
        then: const [
          CardEffect(
            type: 'apply_status',
            statusId: 'poison',
            value: 4,
            duration: 3,
          ),
          CardEffect(type: 'apply_status', statusId: 'burn', value: 2),
        ],
      );
      expectUntouched(hits: 1);
      expect(statusValue('A', 'poison'), 4);
      expect(ChargeRules.points(byId('A').stats, 'burn'), 2);
    });

    test('une carte de zone frappe les autres', () {
      fight([sheltered(), foe('B')]);
      play(target: CardTarget.allEnemies);
      expectUntouched(hits: 1);
      expect(byId('B').stats.currentPv, 191);
    });

    test('le ricochet part vers les autres, et s arrete sur lui', () {
      fight([sheltered(), foe('B')]);
      play(value: 100, runes: ['splash:1']);
      expectUntouched(hits: 1);
      final once = byId('B').stats.currentPv;
      expect(once, lessThan(200));

      combat.selectEnemy('B');
      play(value: 100, runes: ['splash:1']);
      expectUntouched(hits: 2);
      expect(byId('B').stats.currentPv, once - 100);
    });

    test('ni riposte, ni vol de vie, ni bonus de Foudre', () {
      final riposte = RiposteTrait(100, const [
        EnemyEffect(
          CardEffect(type: 'apply_status', value: 1, statusId: 'freeze'),
          EnemyEffectTarget.hero,
        ),
      ]);
      fight([
        sheltered(traits: [riposte]),
      ]);
      pose('A', 'shock', 2);
      run.updateHeroStats((s) => s.copyWith(currentPv: 10));
      run.applyLifestealBuff(value: 5, duration: 2);
      play(runes: ['lifesteal:1']);

      expectUntouched(hits: 1);
      expect(run.currentState.heroStats.currentPv, 10);
      expect(ChargeRules.points(run.currentState.heroStats, 'freeze'), 0);
      expect(byId('A').stats.traitLog, isEmpty);
      expect(byId('A').stats.chargeHits, isEmpty);
    });

    test('une signature de meme', () {
      fight([sheltered()]);
      final smite =
          run.currentState.signatures.singleWhere((s) => s.data.id == 'smite');
      expect(combat.playSignature(smite, enemyId: 'A'), isTrue);
      expectUntouched(hits: 1);
    });

    test('un seuil franchi qui coupe vers l abri arrete les coups suivants',
        () {
      fight([
        foe(
          'A',
          phases: [
            EnemyPhaseData(
              below: 90,
              cutsIntent: true,
              opening: [EnemyIntent.fromJson(shelterJson())],
              intents: [attackIntent(1)],
            ),
          ],
        ),
      ]);
      play(value: 30, hits: 3);
      expect(byId('A').stats.currentPv, 170);
      expect(byId('A').stats.shelteredHits, 2);
    });
  });

  group('🔒 M64, le Feu, le Poison et les marques', () {
    /// Assez de Feu pour une explosion.
    int blast() =>
        ChargeTrack.start(charge('burn'), ChargeBearer.enemy).threshold;

    test('son Feu s ecoule sans le blesser, et explose sur son voisin', () {
      fight([sheltered(armor: 0), foe('B')]);
      pose('A', 'burn', blast());
      combat.startEnemyTurn();
      expectUntouched(armor: 0, hits: 1);
      expect(ChargeRules.points(byId('A').stats, 'burn'), 0);
      expect(byId('B').stats.currentPv, lessThan(200));
      expect(byId('B').stats.shelteredHits, 0);
    });

    test('l explosion d un voisin ne le blesse pas, mais lui pose son Feu', () {
      fight([sheltered(armor: 0), foe('B')]);
      pose('B', 'burn', blast());
      combat.startEnemyTurn();
      expectUntouched(armor: 0, hits: 1);
      expect(ChargeRules.points(byId('A').stats, 'burn'), greaterThan(0));
    });

    test('le Poison perd son tour sans blesser', () {
      fight([sheltered(armor: 0), foe('B')]);
      status('A', 'poison', 6, 3);
      status('B', 'poison', 6, 3);
      runEnemyPhaseStart(combat);
      expectUntouched(armor: 0, hits: 1);
      expect(byId('B').stats.currentPv, 194);
      int turns(String id) => byId(id)
          .stats
          .statuses
          .singleWhere((s) => s.id == 'poison')
          .duration;
      expect(turns('A'), 2);
      expect(turns('A'), turns('B'));
    });

    test('la marque due frappe dans le vide, avant le tirage', () {
      fight([sheltered(armor: 0), foe('B')]);
      status('A', 'mark', 20, 1);
      status('B', 'mark', 20, 1);
      runEnemyPhase(combat);
      combat.closeEnemyPhase();
      expectUntouched(armor: 0, hits: 1);
      expect(statusValue('A', 'mark'), 0);
      expect(byId('B').stats.currentPv, 180);
    });
  });

  group('🔒 M56, l abri tient de l annonce au tirage', () {
    test('joue, il tient encore ; le tirage de fin de phase l ouvre', () {
      fight([sheltered(armor: 0)]);
      expect(byId('A').isSheltered, isTrue);
      runEnemyPhase(combat);
      expect(byId('A').isSheltered, isTrue);
      expect(statusValue('A', 'might'), 3);
      combat.endEnemyTurn();
      expect(byId('A').isSheltered, isFalse);
      play();
      expect(byId('A').stats.currentPv, 191);
      expect(byId('A').stats.shelteredHits, 0);
    });

    test('gele, il garde l abri ce tour-la, et le perd au tirage', () {
      fight([sheltered(armor: 0)]);
      pose(
        'A',
        'freeze',
        ChargeTrack.start(charge('freeze'), ChargeBearer.enemy).threshold,
      );
      expect(byId('A').skipsAction, isTrue);
      play();
      runEnemyPhase(combat);
      expect(byId('A').isSheltered, isTrue);
      expectUntouched(armor: 0, hits: 1);
      expect(statusValue('A', 'might'), 0);
      combat.endEnemyTurn();
      expect(byId('A').isSheltered, isFalse);
    });

    test('annule, il garde l abri ce tour-la', () {
      fight([
        sheltered(
          armor: 0,
          intent: {
            'shelter': true,
            'needs': 'armor',
            'broken_fr': 'Brisé',
            'broken_en': 'Broken',
            'effects': [
              {'type': 'damage', 'value': 5, 'target': 'hero'},
            ],
          },
        ),
      ]);
      expect(byId('A').isCancelled, isTrue);
      play();
      expectUntouched(armor: 0, hits: 1);
    });
  });

  group('Ce que l abri n arrete pas', () {
    test('un petit a l abri se laisse devorer', () {
      fight([sheltered(), foe('B')]);
      change('B', (s) => s.copyWith(currentPv: 1));
      combat.devour('B', 'A');
      expect(combat.currentState.enemies.map((e) => e.id), ['B']);
      expect(byId('B').stats.currentPv, 200);
    });

    test('les raccourcis de debug tuent toujours', () {
      container.read(debugRunProvider.notifier).requestDebugRun();
      run.startNewRun(registry.heroes.first);
      fight([sheltered(), foe('B')]);
      DebugActions.setEnemyHp(container.read, 'A', 0);
      expect(combat.currentState.enemies.map((e) => e.id), ['B']);

      fight([sheltered(), foe('B')]);
      DebugActions.killAllEnemies(container.read);
      expect(combat.isCombatOver, isTrue);
    });
  });

  group('La cle `shelter` (E1, E2)', () {
    test('se lit, se reecrit, et vaut faux sans elle', () {
      final intent = EnemyIntent.fromJson(shelterJson());
      expect(intent.shelter, isTrue);
      expect(intent.toJson(), shelterJson());
      final bare = EnemyIntent.fromJson(shelterJson()..remove('shelter'));
      expect(bare.shelter, isFalse);
      expect(bare.toJson().containsKey('shelter'), isFalse);
    });

    test('toute autre valeur que true est refusee', () {
      for (final value in [false, 1, 'true', null]) {
        expect(
          () => EnemyIntent.fromJson(shelterJson(shelter: value)),
          throwsA(
            isA<FormatException>()
                .having((e) => e.message, 'message', contains('`shelter`')),
          ),
          reason: '$value',
        );
      }
    });

    test('survit a l echelle', () {
      fight([sheltered().copyWith(coefficient: 3)]);
      expect(byId('A').effectiveIntent!.shelter, isTrue);
    });
  });

  test('le journal des coups arretes : garde par copie, vide a la fin du '
      'combat, hors sauvegarde', () {
    final stats = EntityStats(maxPv: 9, currentPv: 9, armure: 2, might: 0)
        .takeDamage(5, sheltered: true);
    expect((stats.currentPv, stats.armure, stats.shelteredHits), (9, 2, 1));
    expect(stats.copyWith(armure: 0).shelteredHits, 1);
    expect(stats.takeDamage(0, sheltered: true).shelteredHits, 1);
    expect(stats.clearCombatEffects().shelteredHits, 0);
    expect(EntityStats.fromJson(stats.toJson()).shelteredHits, 0);
    expect(stats.toJson().containsKey('shelteredHits'), isFalse);
  });
}
