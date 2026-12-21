import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// La fin du tour ennemi (biomes, vague 3, M60, M68) : les marques des
/// ennemis, la fermeture de la phase, puis le Feu et le Poison du héros, sur
/// l'Armure qui lui reste.
void main() {
  const paladin = HeroData(
    id: 'paladin',
    classCard: 'paladin.png',
    maxHp: 100,
    maxMana: 3,
  );
  final goblin = EnemyData(
    id: 'goblin',
    maxHp: 50,
    baseDamage: 5,
    spritePath: '',
    intents: [attackIntent(5)],
  );
  final burn = shippedChargeCatalog()['burn']!;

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
    run.startNewRun(paladin);
    deck.initializeStarterDeck([
      for (var i = 0; i < 10; i++)
        CardInstance(data: shippedCard('strike_basic')),
    ]);
    deck.startCombat(
      handSize: 0,
      maxHandSize: GameConstants.startingMaxHandSize,
    );
  });
  tearDown(() => container.dispose());

  EntityStats hero() => run.currentState.heroStats;

  void pose(String id, int value, int duration) =>
      run.addStatus(EffectResolver.createStatus(id, value, duration)!);

  void ignite(int points) => run.updateHeroStats(
        (s) => ChargeRules.pose(s, burn, points, ChargeBearer.hero),
      );

  void arm(int armor, {int pv = 100}) => run.updateHeroStats(
        (s) => s.copyWith(armure: armor, currentPv: pv),
      );

  List<(int, int)> poison() => [
        for (final s in hero().statuses)
          if (s.id == 'poison') (s.value, s.duration),
      ];

  void fight({EntityStats? foe}) => combat.state = CombatState(
        enemies: [
          EnemyInstance(
            id: 'A',
            data: goblin,
            stats: foe ??
                EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0),
            currentIntent: guardIntent(1),
          ),
        ],
      );

  /// Ouvre la phase ennemie et en joue les actions, sans la fermer.
  void enemiesPlay({EntityStats? foe}) {
    fight(foe: foe);
    runEnemyPhase(combat);
  }

  group('🔒 M60, l Armure restante protege du Feu et du Poison', () {
    test('le Feu entame l Armure d abord, le Poison ce qu il en reste, puis '
        'les PV', () {
      ignite(3);
      pose('poison', 5, 2);
      arm(14);
      enemiesPlay();

      expect(combat.closeEnemyPhase(), isTrue);

      // Trois points de Feu, une tranche : 12. Puis 5 de Poison sur 2 d Armure.
      expect(hero().armure, 0);
      expect(hero().currentPv, 100 - 3);
      expect(ChargeRules.points(hero(), 'burn'), 0);
      expect(poison(), [(5, 1)]);
      expect(combat.currentState.turnPhase, TurnPhase.enemy);
    });

    test('l Armure qui prend tout blesse : la scene attend', () {
      pose('poison', 5, 2);
      arm(8);
      enemiesPlay();

      expect(combat.closeEnemyPhase(), isTrue);

      expect(hero().armure, 3);
      expect(hero().currentPv, 100);
      expect(combat.currentState.phaseClosing!.poisoned, isTrue);
    });

    test('sans Feu ni Poison, le heros ne change pas', () {
      arm(8);
      pose('mana_regen', 1, 3);
      enemiesPlay();
      final before = hero().toJson();

      expect(combat.closeEnemyPhase(), isFalse);

      expect(hero().toJson(), before);
      expect(combat.currentState.phaseClosing!.poisoned, isFalse);
    });

    test('le Poison perd son tour une fois, et le debut du tour ne le rejoue '
        'pas', () {
      pose('poison', 5, 2);
      enemiesPlay();
      combat.closeEnemyPhase();
      combat.endEnemyTurn();
      combat.startPlayerTurn();
      expect(hero().currentPv, 95);
      expect(poison(), [(5, 1)]);

      runEnemyPhase(combat);
      combat.endEnemyTurn();
      combat.startPlayerTurn();
      expect(hero().currentPv, lessThanOrEqualTo(90));
      expect(poison(), isEmpty);
    });

    test('les regenerations et leur tic restent au debut du tour', () {
      pose('hp_regen', 2, 3);
      pose('armor_regen', 3, 3);
      pose('poison', 5, 3);
      arm(0, pv: 50);
      enemiesPlay();

      combat.closeEnemyPhase();
      expect(hero().currentPv, 45);
      expect(hero().armure, 0);
      for (final id in ['hp_regen', 'armor_regen']) {
        expect(hero().statuses.singleWhere((s) => s.id == id).duration, 3);
      }

      combat.endEnemyTurn();
      combat.startPlayerTurn();
      expect(hero().currentPv, 47);
      expect(hero().armure, 3);
      for (final id in ['hp_regen', 'armor_regen']) {
        expect(hero().statuses.singleWhere((s) => s.id == id).duration, 2);
      }
    });

    test('y mourir est une defaite : ni tirage, ni tour, ni pioche', () {
      pose('poison', 5, 2);
      pose('hp_regen', 9, 2);
      arm(0, pv: 5);
      enemiesPlay();

      expect(combat.closeEnemyPhase(), isTrue);

      expect(run.currentState.isDead, isTrue);
      final combatThen = combat.currentState;
      final runThen = run.currentState;
      expect(combat.closeEnemyPhase(), isFalse);
      combat.endEnemyTurn();
      combat.startPlayerTurn();
      expect(combat.currentState, same(combatThen));
      expect(run.currentState, same(runThen));
      expect(combat.currentState.isVictory, isFalse);
      expect(deck.state.hand, isEmpty);
    });

    test('Ferveur ne repond ni au Feu ni au Poison absorbes', () {
      run.startNewRun(
        paladin,
        PassiveData(
          id: 'fervor',
          trigger: RelicTrigger.onDamageTaken,
          effectType: 'fervor',
          value: 1,
          duration: 2,
        ),
      );
      ignite(3);
      pose('poison', 5, 2);
      arm(30);
      enemiesPlay();

      combat.closeEnemyPhase();

      expect(hero().armure, 30 - 12 - 5);
      expect(hero().statuses.where((s) => s.id == 'might'), isEmpty);
    });
  });

  group('🔒 M68, l ordre de la fin du tour ennemi', () {
    test('Benediction ne convertit que l Armure qui reste apres eux', () {
      run.startNewRun(
        paladin,
        PassiveData(
          id: 'blessing',
          trigger: RelicTrigger.startOfTurn,
          effectType: 'blessing',
          value: 1,
          threshold: 5,
        ),
      );
      pose('poison', 5, 2);
      arm(15, pv: 50);
      enemiesPlay();

      combat.endEnemyTurn();
      combat.startPlayerTurn();

      expect(hero().currentPv, 50 + 2);
    });

    test('une marque qui tue le dernier ennemi donne la victoire, et le heros '
        'ne prend rien', () {
      ignite(3);
      pose('poison', 5, 2);
      arm(0, pv: 5);
      enemiesPlay(
        foe: EntityStats(maxPv: 50, currentPv: 10, armure: 0, might: 0)
            .addStatus(EffectResolver.createStatus('mark', 40, 1)!),
      );

      expect(combat.closeEnemyPhase(), isFalse);

      expect(combat.currentState.isVictory, isTrue);
      expect(hero().currentPv, 5);
      expect(poison(), [(5, 2)]);
    });
  });

  group('une fois, et une seule (E5)', () {
    test('joue par la scene, puis par la fin du tour : les marques des ennemis '
        'non plus ne se jouent pas deux fois', () {
      ignite(3);
      pose('poison', 5, 3);
      enemiesPlay(
        foe: EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0)
            .addStatus(EffectResolver.createStatus('mark', 10, 3)!),
      );

      expect(combat.closeEnemyPhase(), isTrue);
      expect(combat.closeEnemyPhase(), isFalse);
      combat.endEnemyTurn();

      expect(hero().currentPv, 100 - 12 - 5);
      expect(poison(), [(5, 2)]);
      expect(
        combat.currentState.enemies.single.stats.statuses.single.duration,
        2,
      );
    });

    test('la fin du tour le joue si la scene ne l a pas fait, et l oublie', () {
      pose('poison', 5, 3);
      enemiesPlay();

      combat.endEnemyTurn();

      expect(hero().currentPv, 95);
      expect(combat.currentState.turnPhase, TurnPhase.player);
      expect(combat.currentState.phaseClosing, isNull);
    });

    test('un pas reste d une phase interrompue ne prive pas la suivante', () {
      pose('poison', 5, 3);
      enemiesPlay();
      combat.closeEnemyPhase();
      combat.updateState(
        combat.currentState.copyWith(turnPhase: TurnPhase.player),
      );

      combat.startEnemyTurn();

      expect(combat.closeEnemyPhase(), isTrue);
      expect(hero().currentPv, 90);
    });

    test('hors de la phase ennemie, la scene ne joue rien', () {
      pose('poison', 5, 3);
      fight();
      final before = combat.currentState;

      expect(combat.closeEnemyPhase(), isFalse);

      expect(combat.currentState, same(before));
      expect(hero().currentPv, 100);
    });
  });
}
