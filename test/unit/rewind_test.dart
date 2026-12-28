import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/rewind_state.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Le Recommencement (biomes, vague 6, W21, M147) : Encore et Déjà-vu, sur un
/// ennemi de 100 PV aux coups de 4, 5 et 6, étourdi un tour sous 50 %.
void main() {
  const hero = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );
  const handSize = 5;

  late ProviderContainer container;
  late CombatController combat;
  late DeckNotifier deck;
  late RunController run;

  Map<String, dynamic> blow(int value) => {
        'effects': [
          {'type': 'damage', 'value': value, 'target': 'hero'},
        ],
      };

  EnemyData rewinder({List<String> acts = const ['deja_vu', 'again']}) =>
      EnemyData.fromJson({
        'id': 'recommence_test',
        'maxHp': 100,
        'baseDamage': 1,
        'critChance': 0,
        'spritePath': 'r.png',
        'shadowPath': 'r_shadow.png',
        'traits': [
          {'type': 'rewind', 'acts': acts},
        ],
        'intents': [blow(4), blow(5), blow(6)],
        'phases': [
          {
            'below': 50,
            'stun': 1,
            'keepStep': true,
            'intents': [blow(4), blow(5), blow(6)],
          },
        ],
      });

  CardInstance card(int i, {bool exhausts = false}) => CardInstance(
        uniqueId: 'c$i',
        data: CardData(
          id: 'carte_$i',
          cost: 0,
          type: CardType.skill,
          rarity: CardRarity.common,
          target: CardTarget.self,
          isExhaust: exhausts,
          effects: const [],
        ),
      );

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
    run = container.read(runProvider.notifier)..startNewRun(hero);
    run.state = run.currentState.copyWith(cardsPerTurn: handSize);
  });
  tearDown(() => container.dispose());

  DeckState piles() => container.read(deckProvider);
  List<String> hand() => [for (final c in piles().hand) c.uniqueId];
  EnemyInstance bearer() => combat.currentState.enemies.single;
  int heroPv() => run.currentState.heroStats.currentPv;

  void fight({EnemyData? data, int cards = 20, int exhausting = -1}) {
    final all = [
      for (var i = 0; i < cards; i++) card(i, exhausts: i == exhausting),
    ];
    deck.state = DeckState(
      masterDeck: all,
      drawPile: all.sublist(0, cards - handSize),
      hand: all.sublist(cards - handSize),
      discardPile: const [],
      exhaustPile: const [],
    );
    final enemy = instance(data ?? rewinder(), id: 'R');
    combat.state = CombatState(
      enemies: [combat.rollIntent(enemy, board: [enemy])],
    );
    combat.noteHand();
  }

  /// La phase ennemie, puis le tour du joueur ouvert ; rend les actions jouées.
  List<bool> round() {
    combat.endPlayerTurn();
    runEnemyPhaseStart(combat);
    final replays = <bool>[];
    for (final action in combat.enemyActions()) {
      replays.add(bearer().rewind.isReplaying);
      combat.resolveEnemyIntent(action.enemyId);
    }
    combat.endEnemyTurn();
    combat.startPlayerTurn();
    return replays;
  }

  void freeze() => combat.updateEnemyStats(
        'R',
        ChargeRules.pose(
          bearer().stats,
          shippedChargeCatalog()['freeze']!,
          ChargeTrack.start(
            shippedChargeCatalog()['freeze']!,
            ChargeBearer.enemy,
          ).threshold,
          ChargeBearer.enemy,
        ),
      );

  test('le trait se relit, et refuse une liste vide, inconnue ou doublee', () {
    final json = {
      'type': 'rewind',
      'acts': ['deja_vu', 'again'],
    };
    expect(EnemyTrait.fromJson(json).toJson(), json);
    for (final acts in <Object?>[
      null,
      <String>[],
      ['autre'],
      ['again', 'again'],
    ]) {
      expect(
        () => EnemyTrait.fromJson({'type': 'rewind', 'acts': acts}),
        throwsFormatException,
      );
    }
  });

  group('l alternance', () {
    test('Deja-vu, puis Encore, puis Deja-vu', () {
      fight();
      final acts = [bearer().rewind.act];
      for (var i = 0; i < 3; i++) {
        round();
        acts.add(bearer().rewind.act);
      }
      expect(acts, [
        RewindAct.dejaVu,
        RewindAct.again,
        RewindAct.dejaVu,
        RewindAct.again,
      ]);
    });

    test('sans attaque depuis le reveil, Deja-vu revient', () {
      fight();
      freeze();
      final before = heroPv();
      round();
      expect((heroPv(), bearer().rewind.act), (before, RewindAct.dejaVu));
      round();
      expect((heroPv(), bearer().rewind.act), (before - 5, RewindAct.again));
    });

    test('un etourdissement la remet a Deja-vu', () {
      fight();
      round();
      expect(bearer().rewind.act, RewindAct.again);
      combat.updateEnemyStats('R', bearer().stats.copyWith(currentPv: 40));
      expect(bearer().rewind.act, isNull);
      round();
      expect(bearer().rewind.act, RewindAct.dejaVu);
    });
  });

  group('Encore', () {
    test('rejoue le coup joue, une fois, sans avancer le cycle', () {
      fight();
      round();
      final before = heroPv();
      expect(round(), [false, true]);
      expect(heroPv(), before - 10);
      expect(bearer().currentIntent!.lead.effect.value, 6);
    });

    test('ne rejoue rien s il est gele', () {
      fight();
      round();
      freeze();
      final before = heroPv();
      expect(round(), [false]);
      expect(heroPv(), before);
      expect(bearer().rewind.act, RewindAct.dejaVu, reason: 'son tour a passe');
    });

    test('ne rejoue rien sur un heros tombe', () {
      fight();
      round();
      run.updateHeroStats((s) => s.copyWith(currentPv: 1));
      runEnemyPhaseStart(combat);
      var played = 0;
      for (final action in combat.enemyActions()) {
        played++;
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect((played, run.currentState.isDead), (1, true));
    });
  });

  group('Deja-vu', () {
    test('rend la main du debut du tour', () {
      fight();
      final noted = hand();
      deck.drawCards(2, maxHandSize: 10);
      round();
      expect(hand(), noted);
    });

    test('ne rend la main qu une fois', () {
      fight();
      final noted = hand();
      round();
      round();
      expect(hand().toSet().intersection(noted.toSet()), isEmpty);
    });

    test('sans les cartes epuisees, comblee par la pioche', () {
      fight(exhausting: 19);
      final noted = hand();
      deck.playCard(piles().hand.singleWhere((c) => c.uniqueId == 'c19'));
      expect(piles().exhaustPile, hasLength(1));
      round();
      expect(hand(), hasLength(handSize));
      expect(hand().take(4), noted.where((id) => id != 'c19'));
      expect(hand(), isNot(contains('c19')));
    });

    test('sous la main maximale', () {
      fight();
      final noted = hand();
      run.state = run.currentState.copyWith(maxHandSize: 3);
      round();
      expect(hand(), noted.take(3));
    });

    test('un seuil franchi l annule', () {
      fight();
      final noted = hand();
      combat.updateEnemyStats('R', bearer().stats.copyWith(currentPv: 40));
      expect(combat.currentState.notedHand, isNull);
      round();
      expect(hand().toSet().intersection(noted.toSet()), isEmpty);
    });

    test('un porteur gele la rend quand meme', () {
      fight();
      final noted = hand();
      freeze();
      round();
      expect(hand(), noted);
    });

    test('les piles font toujours le deck complet', () {
      fight(cards: 9, exhausting: 8);
      deck.playCard(piles().hand.singleWhere((c) => c.uniqueId == 'c8'));
      for (var i = 0; i < 12; i++) {
        round();
        final all = [
          for (final pile in [
            piles().drawPile,
            piles().hand,
            piles().discardPile,
            piles().exhaustPile,
          ])
            for (final c in pile) c.uniqueId,
        ];
        expect(all, hasLength(9));
        expect(all.toSet(), hasLength(9));
      }
    });
  });
}
