import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/toll_bell.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Le glas (biomes, vague 2, C12 à C16) sur un sonneur de test : 100 PV, un
/// glas de 20 à la troisième carte, à la deuxième sous 50 % de ses PV.
void main() {
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
  });

  tearDown(() => container.dispose());

  final ringer = EnemyData(
    id: 'sonneur_test',
    nameFr: 'Sonneur',
    nameEn: 'Ringer',
    maxHp: 100,
    baseDamage: 1,
    spritePath: 'sonneur_test.png',
    shadowPath: 'sonneur_test_shadow.png',
    intents: [attackIntent(1)],
    phases: [
      phaseTest(below: 50, intents: [attackIntent(1)]),
    ],
    traits: [
      TollTrait(const [3, 2], attackIntent(20).effects),
    ],
  );

  CardInstance card({
    List<CardEffect> effects = const [],
    CardType type = CardType.skill,
    CardTarget target = CardTarget.self,
    int cost = 0,
    List<(CardDelta, int)> deltas = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'carte_test',
          cost: cost,
          type: type,
          rarity: CardRarity.common,
          target: target,
          effects: effects,
        ),
        extraDeltas: deltas,
      );
  CardInstance strike(
    int value, {
    int hits = 1,
    List<(CardDelta, int)> deltas = const [],
  }) =>
      card(
        type: CardType.attack,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: value, hits: hits)],
        deltas: deltas,
      );
  CardInstance guard(int value) =>
      card(effects: [CardEffect(type: 'armor', value: value)]);

  EntityStats hero() => run.currentState.heroStats;
  EnemyInstance enemy([String id = 'E0']) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  TollBell bell([String id = 'E0']) => enemy(id).bell;

  /// Un combat ouvert sur [enemies], le héros à [pv] PV et sans main.
  void pose(
    List<EnemyData> enemies, {
    List<EnemyData> reserve = const [],
    int pv = 200,
    PassiveData? passive,
    List<SignatureData> signatures = const [],
  }) {
    run.startNewRun(
      HeroData(id: 'berserker', classCard: 'b.png', maxHp: pv, maxMana: 3),
      passive,
      signatures,
    );
    deck.initializeStarterDeck([for (var i = 0; i < 10; i++) card()]);
    deck.startCombat(handSize: 0, maxHandSize: 10);
    combat.state = CombatState(
      enemies: [
        for (final (i, data) in enemies.indexed)
          combat.rollIntent(instance(data, id: 'E$i')),
      ],
      pendingEnemies: [
        for (final (i, data) in reserve.indexed) instance(data, id: 'R$i'),
      ],
    );
  }

  /// Joue [played] sur [target] ; rend les PV que le héros y perd.
  int play(CardInstance played, {String target = 'E0'}) {
    final before = hero().currentPv;
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, played]);
    combat.selectEnemy(target);
    combat.applyPlayerCardPlay(played);
    return before - hero().currentPv;
  }

  void nextTurn() {
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    combat.startPlayerTurn();
  }

  // M44 : au seuil, aussitôt, une fois la carte finie.
  test("🔒 le glas tombe a la carte du seuil, sur l'Armure qu'elle vient de "
      'donner', () {
    pose([ringer]);
    expect(play(card()), 0);
    expect(play(card()), 0);
    expect(bell().count, 2);
    expect(bell().tolls, 0);

    expect(play(guard(8)), 12);
    expect(hero().armure, 0);
    expect(bell().count, 0);
    expect(bell().isSilent, isTrue);
    expect(bell().tolls, 1);
    expect(bell().lastHpLost, 12);
  });

  // M44 : toute carte compte, même à 0 de mana ; une répétition, une fois.
  // Q-P1 : ce qui écoute une carte écoute une signature.
  test('🔒 une signature et une carte gratuite comptent, un effet repete '
      'compte une fois', () {
    const spell = SignatureData(
      id: 'sort_test',
      heroClass: 'berserker',
      nameEn: 'Test',
      nameFr: 'Test',
      cost: 0,
      cooldown: 1,
      type: CardType.skill,
      target: CardTarget.self,
      effects: [CardEffect(type: 'armor', value: 5)],
    );
    pose([ringer], signatures: const [spell]);

    // Trois coups, et l'Écho sûr qui les rejoue.
    play(strike(1,
        hits: 3, deltas: const [(EchoChanceDelta(valuePercentPerLevel: 100), 1)]));
    expect(enemy().stats.currentPv, 100 - 6);
    expect(bell().count, 1);

    play(card(cost: 1));
    expect(bell().count, 2);

    // La signature du seuil : le glas tombe sur son Armure.
    final before = hero().currentPv;
    expect(combat.playSignature(run.currentState.signatures.single), isTrue);
    expect(before - hero().currentPv, 15);
    expect(bell().tolls, 1);
  });

  // M44 : la cloche se tait jusqu'à la fin du tour, et se garde d'un tour à
  // l'autre.
  test("🔒 jamais deux glas dans un tour ; le compte se garde d'un tour a "
      "l'autre et repart de zero apres un glas", () {
    pose([ringer]);
    play(card());
    nextTurn();
    expect(bell().count, 1);
    play(card());
    expect(play(card()), 20);

    for (var i = 0; i < 4; i++) {
      expect(play(card()), 0);
    }
    expect(bell().count, 0);
    expect(bell().tolls, 1);

    nextTurn();
    expect(bell().isSilent, isFalse);
    expect(bell().count, 0);
    expect(play(card()), 0);
    expect(play(card()), 0);
    expect(play(card()), 20);
    expect(bell().tolls, 2);
  });

  group('Le passage de phase (C13)', () {
    // M44 : le seuil neuf ne vaut pas pour la carte qui le fait paraître.
    test('🔒 passe sous le seuil avec un compte deja atteint, il tombe a la '
        'carte suivante', () {
      pose([ringer]);
      play(card());
      expect(enemy().cardsToToll, 3);

      expect(play(strike(60)), 0);
      expect(enemy().cardsToToll, 2);
      expect(bell().count, 2);

      expect(play(card()), 20);
    });

    test('passe avant la carte, le seuil neuf vaut pour elle', () {
      pose([ringer]);
      play(card());
      combat.updateEnemyStats('E0', enemy().stats.takeDamage(60));

      expect(play(card()), 20);
    });
  });

  // M44 : un mort ne sonne pas.
  test("🔒 la carte qui l'acheve ne le declenche pas", () {
    pose([ringer]);
    play(card());
    play(card());
    expect(play(strike(999)), 0);
    expect(combat.currentState.isVictory, isTrue);

    pose([ringer, slimeTest]);
    play(card());
    play(card());
    expect(play(strike(999)), 0);
    expect(combat.currentState.isCombatEnded, isFalse);
  });

  test('un sonneur entre pendant la carte ne la compte pas', () {
    pose([slimeTest], reserve: [ringer]);
    // La mort du Slime fait avancer la réserve, pendant la carte.
    play(strike(999));

    expect(bell('R0').count, 0);
    play(card(), target: 'R0');
    expect(bell('R0').count, 1);
  });

  test('gele, il sonne', () {
    pose([ringer]);
    combat.updateEnemyStats(
      'E0',
      ChargeRules.pose(
        enemy().stats,
        shippedChargeCatalog()['freeze']!,
        3,
        ChargeBearer.enemy,
      ),
    );
    expect(enemy().skipsAction, isTrue);

    play(card());
    play(card());
    expect(play(card()), 20);
    expect(enemy().skipsAction, isTrue);
  });

  test('il suit la Faiblesse du sonneur et le Vulnerable du heros', () {
    int tollWith(void Function() prepare) {
      pose([ringer]);
      prepare();
      play(card());
      play(card());
      return play(card());
    }

    expect(
      tollWith(() => combat.updateEnemyStats(
            'E0',
            enemy()
                .stats
                .addStatus(EffectResolver.createStatus('weakness', 2, 3)!),
          )),
      allOf(greaterThan(0), lessThan(20)),
    );
    expect(
      tollWith(() =>
          run.addStatus(EffectResolver.createStatus('vulnerable', 2, 3)!)),
      greaterThan(20),
    );
  });

  test("absorbe par l'Armure, il declenche Ferveur une fois, au tour du "
      'joueur', () {
    pose(
      [ringer],
      passive: const PassiveData(
        id: 'fervor',
        trigger: RelicTrigger.onDamageTaken,
        effectType: 'fervor',
        value: 1,
        duration: 2,
      ),
    );
    play(card());
    play(card());
    expect(hero().statuses, isEmpty);

    expect(play(guard(30)), 0);
    expect(combat.currentState.turnPhase, TurnPhase.player);
    expect(hero().armure, 10);
    expect(hero().statuses.singleWhere((s) => s.id == 'might').value, 1);
    expect(bell().tolls, 1);
    expect(bell().lastHpLost, 0);
  });

  test('le heros tue par le glas : ni victoire, ni tour, ni pioche ensuite',
      () {
    const spell = SignatureData(
      id: 'sort_test',
      heroClass: 'berserker',
      nameEn: 'Test',
      nameFr: 'Test',
      cost: 0,
      cooldown: 1,
      type: CardType.attack,
      target: CardTarget.singleEnemy,
      effects: [CardEffect(type: 'damage', value: 999)],
    );
    pose([ringer], pv: 15, signatures: const [spell]);
    play(card());
    play(card());
    play(card());
    expect(run.currentState.isDead, isTrue);
    expect(bell().tolls, 1);
    expect(bell().lastHpLost, 15);

    // Une carte et une signature qui achèveraient le sonneur.
    play(strike(999));
    expect(
      combat.playSignature(run.currentState.signatures.single, enemyId: 'E0'),
      isFalse,
    );
    expect(enemy().stats.currentPv, 100);
    expect(combat.currentState.isVictory, isFalse);

    final turn = combat.currentState.turnCount;
    nextTurn();
    expect(combat.currentState.turnCount, turn);
    expect(combat.currentState.isCombatEnded, isFalse);
    expect(deck.state.hand, isEmpty);
  });

  // C14 : le déterrement d'abord, le glas ensuite, sur la fosse allégée.
  test('le deterrement passe avant le glas', () {
    final digger = EnemyData.fromJson({
      'id': 'sonneur_fossoyeur_test',
      'name_fr': 'Sonneur',
      'name_en': 'Ringer',
      'maxHp': 300,
      'baseDamage': 5,
      'spritePath': 'sonneur_test.png',
      'shadowPath': 'sonneur_test_shadow.png',
      'intents': [
        {
          'effects': [
            {'type': 'damage', 'value': 5, 'target': 'hero'},
            {'type': 'bury', 'value': 1, 'max': 2, 'target': 'hero'},
          ],
        },
      ],
      'traits': [
        {'type': 'unearth', 'value': 20},
        {
          'type': 'toll',
          'every': [1],
          'effects': [
            {'type': 'damage', 'value': 10, 'perBuried': 3, 'target': 'hero'},
          ],
        },
      ],
    });
    pose([digger]);
    combat.startPlayerTurn();
    nextTurn();
    expect(combat.currentState.pit.buried, hasLength(1));

    expect(play(strike(20)), 10);
    expect(combat.currentState.pit.buried, isEmpty);
  });

  test('chaque cloche a son compte, qui part avec son porteur', () {
    pose([ringer, ringer, slimeTest]);
    play(card());
    play(strike(999));
    expect(bell('E1').count, 2);
    expect(play(card(), target: 'E1'), 20);
  });
}
