import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/fault_rules.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';

import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'faults_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La loi au combat (biomes, vague 4, F10 à F14) : le Magistrat de test
/// interdit les Attaques, puis les Compétences ; son Verdict de 10 pèse les
/// fautes, 3 chacune, 6 sous 50 % de ses PV ; sans faute, il prend 2
/// Vulnérable.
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

  CardInstance card(
    CardType type, {
    CardTarget target = CardTarget.self,
    List<CardEffect> effects = const [],
    List<(CardDelta, int)> deltas = const [],
    int cost = 0,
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
  CardInstance strike(int value, {List<(CardDelta, int)> deltas = const []}) =>
      card(
        CardType.attack,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: value)],
        deltas: deltas,
      );
  CardInstance skill({int cost = 0}) => card(CardType.skill, cost: cost);

  EnemyInstance foe([String id = 'E0']) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  int announced([String id = 'E0']) =>
      foe(id).effectiveIntent!.lead.effect.value;
  int heroPv() => run.currentState.heroStats.currentPv;
  EnemyData magistrate([Map<String, dynamic>? json]) =>
      EnemyData.fromJson(json ?? magistrateJson());

  void pose(
    List<EnemyData> enemies, {
    int pv = 500,
    List<SignatureData> signatures = const [],
  }) {
    run.startNewRun(
      HeroData(id: 'berserker', classCard: 'b.png', maxHp: pv, maxMana: 3),
      null,
      signatures,
    );
    deck.initializeStarterDeck([for (var i = 0; i < 10; i++) skill()]);
    deck.startCombat(handSize: 0, maxHandSize: 10);
    combat.state = CombatState(
      enemies: [
        for (final (i, data) in enemies.indexed)
          combat.rollIntent(instance(data, id: 'E$i')),
      ],
    );
  }

  void play(CardInstance played, {String target = 'E0'}) {
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, played]);
    combat.selectEnemy(target);
    combat.applyPlayerCardPlay(played);
  }

  /// La phase ennemie entière et l'ouverture du tour suivant ; rend les PV que
  /// le héros y perd.
  int nextTurn() {
    final before = heroPv();
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    final lost = before - heroPv();
    combat.startPlayerTurn();
    return lost;
  }

  void freeze([String id = 'E0']) => combat.updateEnemyStats(
        id,
        ChargeRules.pose(
          foe(id).stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(foe(id)),
        ),
      );

  StatusEffect? innocence([String id = 'E0']) => foe(id)
      .stats
      .statuses
      .where((s) => s.sourceId == StatusSource.innocence('magistrat_test'))
      .firstOrNull;

  group('Une faute (F10, F11)', () {
    test('la loi est celle de l intention annoncee, lue a chaque tour', () {
      pose([magistrate()]);
      expect(foe().forbiddenType, CardType.attack);
      expect(combat.currentState.forbids(CardType.attack), isTrue);
      expect(combat.currentState.forbids(CardType.skill), isFalse);

      nextTurn();
      expect(foe().forbiddenType, CardType.skill);
      expect(combat.currentState.forbids(CardType.attack), isFalse);
      expect(combat.currentState.forbids(CardType.skill), isTrue);
    });

    test('chaque carte du type interdit en compte une, a 0 de mana comprise, '
        'et fait son effet', () {
      pose([magistrate()]);
      play(strike(5));
      expect(foe().stats.currentPv, 95);
      expect(foe().faults, 1);

      play(skill());
      play(card(CardType.power));
      expect(foe().faults, 1);

      nextTurn();
      play(skill(cost: 1));
      play(skill());
      play(strike(5));
      play(card(CardType.power));
      expect(foe().faults, 3);
    });

    test('une signature du type interdit en compte une, d un autre type '
        'aucune', () {
      SignatureData signature(String id, CardType type) => SignatureData(
            id: id,
            heroClass: 'berserker',
            nameEn: id,
            nameFr: id,
            cost: 0,
            cooldown: 1,
            type: type,
            target: CardTarget.self,
            effects: const [CardEffect(type: 'armor', value: 1)],
          );
      pose([magistrate()], signatures: [
        signature('frappe_test', CardType.attack),
        signature('garde_test', CardType.skill),
        signature('don_test', CardType.power),
      ]);
      for (final signature in run.currentState.signatures) {
        expect(combat.playSignature(signature), isTrue);
      }
      expect(foe().faults, 1);
    });

    test('un effet repete n en compte qu une', () {
      pose([magistrate()]);
      play(strike(5,
          deltas: const [(EchoChanceDelta(valuePercentPerLevel: 100), 1)]));
      expect(foe().stats.currentPv, 90);
      expect(foe().faults, 1);
    });

    test('chacun compte selon sa loi ; un ennemi sans loi, rien', () {
      final reversed = magistrate(
        magistrateJson(intents: [weighingJson(), lightJson()]),
      );
      pose([magistrate(), reversed, slimeTest]);
      play(strike(5));
      play(skill());
      play(skill());
      expect([for (final id in ['E0', 'E1', 'E2']) foe(id).faults], [1, 2, 0]);
    });

    test('un porteur que la carte tue ne compte rien, ni la carte qui gagne le '
        'combat', () {
      pose([magistrate(), magistrate()]);
      play(strike(999));
      expect(combat.currentState.enemies.single.faults, 1);

      play(strike(999), target: 'E1');
      expect(combat.currentState.isVictory, isTrue);
      expect(combat.currentState.enemies, isEmpty);
    });
  });

  group('Le prix (F12, F13)', () {
    test('le coup annonce monte a chaque faute, celles des deux tours '
        'comprises ; apres lui, le compte repart de zero', () {
      pose([magistrate()]);
      play(strike(5));
      expect(announced(), 7);
      expect(nextTurn(), 7);
      expect(foe().faults, 1);

      expect(announced(), 13);
      play(skill());
      expect(announced(), 16);
      expect(nextTurn(), 16);
      expect(foe().faults, 0);
      expect(innocence(), isNull);
    });

    // M77, B189.
    test('🔒 au passage de phase, les fautes deja comptees prennent le nouveau '
        'prix, l intention annoncee reste la meme', () {
      pose([magistrate()]);
      play(strike(5));
      nextTurn();
      play(skill());
      expect(announced(), 16);
      final before = foe().currentIntent;

      play(strike(60));

      expect(foe().phaseIndex, 1);
      expect(foe().currentIntent, same(before));
      expect(foe().faults, 2);
      expect(announced(), 22);
      expect(nextTurn(), 22);
    });

    test('la carte interdite qui fait passer la phase est une faute, meme si '
        'le passage coupe la loi', () {
      pose([magistrate()]);
      play(strike(60));
      expect(foe().phaseIndex, 1);
      expect(foe().faults, 1);

      final cut = magistrateJson(phases: [
        phaseJson(
          [lightJson(), weighingJson()],
          opening: {
            'effects': [blowJson(1)],
          },
        ),
      ]);
      pose([magistrate(cut)]);
      play(strike(60));
      expect(foe().forbiddenType, isNull);
      expect(foe().faults, 1);
      play(strike(1));
      expect(foe().faults, 1);
    });

    test('gele, sa loi compte, son coup ne part pas, ses fautes restent pour '
        'le suivant', () {
      pose([magistrate()]);
      nextTurn();
      freeze();
      expect(foe().skipsAction, isTrue);
      expect(combat.currentState.forbids(CardType.skill), isTrue);
      play(skill());
      play(skill());

      expect(nextTurn(), 0);
      expect(foe().faults, 2);
      expect(innocence(), isNull);

      expect(nextTurn(), 7);
      expect(announced(), 16);
      expect(nextTurn(), 16);
      expect(foe().faults, 0);
    });

    test('un elan ne pese rien : les fautes qu il voit restent pour le coup '
        'qui le suit', () {
      final winding = magistrateJson(
        intents: [
          {
            'forbids': 'attack',
            'effects': [
              {'type': 'wind_up', 'target': 'self'},
            ],
          },
          weighingJson(perFault: 3),
        ],
      )..remove('phases');
      pose([magistrate(winding)]);
      play(strike(5));
      play(strike(5));
      expect(announced(), 16);

      expect(nextTurn(), 0);
      expect(foe().faults, 2);
      expect(announced(), 16);

      expect(nextTurn(), 16);
      expect(foe().faults, 0);
      expect(foe().acquittals, isEmpty);
    });

    test('un coup annule ne pese rien : ses fautes restent, sans faute il '
        'n est pas innocent', () {
      final needy = magistrateJson(
        intents: [
          {
            ...weighingJson(perFault: 3),
            'needs': 'armor',
            'broken_fr': 'Il cède !',
            'broken_en': 'It gives way!',
          },
        ],
      )..remove('phases');
      for (final faults in [0, 1]) {
        pose([magistrate(needy)]);
        for (var i = 0; i < faults; i++) {
          play(skill());
        }
        expect(foe().isCancelled, isTrue);
        expect(nextTurn(), 0);
        expect(foe().faults, faults);
        expect(foe().acquittals, isEmpty);
      }
    });
  });

  group('L innocence (F14)', () {
    // M86.
    test('🔒 sans rien jouer, le coup tombe a sa base, puis le Vulnerable '
        'couvre deux tours entiers du heros, et pas le troisieme', () {
      final fr = lookupAppLocalizations(const Locale('fr'));
      List<int?> turnsRead() => [
            for (final readout in StatusReadout.of(
              foe().stats,
              shippedChargeCatalog(),
              fr,
              'fr',
            ).right)
              readout.turnsLeft,
          ];
      int lostTo(int value) {
        final before = foe().stats.currentPv;
        play(strike(value));
        return before - foe().stats.currentPv;
      }

      pose([magistrate(magistrateJson(maxHp: 1000))]);
      nextTurn();
      expect(lostTo(10), 10);
      expect(nextTurn(), 10);

      expect(turnsRead(), [2]);
      expect(innocence()!.value, 2);
      expect([lostTo(10), lostTo(10)], [15, 15]);

      nextTurn();
      expect(turnsRead(), [1]);
      expect([lostTo(10), lostTo(10)], [15, 15]);

      nextTurn();
      expect(turnsRead(), isEmpty);
      expect(lostTo(10), 10);
    });

    test('une seule faute de l un des deux tours l en prive ; un coup qui ne '
        'pese rien n en donne pas', () {
      pose([magistrate()]);
      nextTurn();
      expect(foe().acquittals, isEmpty);
      expect(innocence(), isNull);

      pose([magistrate()]);
      play(strike(1));
      nextTurn();
      nextTurn();
      expect(foe().acquittals, isEmpty);
      expect(innocence(), isNull);
    });

    test('deux de suite : la valeur reste celle ecrite, la duree repart ; le '
        'Vulnerable venu d ailleurs reste a part', () {
      pose([magistrate()]);
      nextTurn();
      nextTurn();
      nextTurn();
      expect(innocence()!.duration, 1);
      combat.updateEnemyStats(
        'E0',
        foe()
            .stats
            .addStatus(EffectResolver.createStatus('vulnerable', 1, 9)!),
      );

      nextTurn();
      expect((innocence()!.value, innocence()!.duration), (2, 2));
      expect(foe().acquittals, hasLength(2));
      expect(
        [
          for (final status in foe().stats.statuses)
            if (status.sourceId == null) (status.value, status.duration),
        ],
        [(1, 8)],
      );
    });

    test('prononcee a chaque tour, elle remplace celle qui court encore', () {
      pose([
        magistrate(
          magistrateJson(intents: [weighingJson(perFault: 3)])
            ..remove('phases'),
        ),
      ]);
      nextTurn();
      nextTurn();
      expect(foe().acquittals, hasLength(2));
      expect(
        [for (final s in foe().stats.statuses) (s.id, s.value, s.duration)],
        [('vulnerable', 2, 2)],
      );
    });

    test('elle ne suit pas l echelle du porteur', () {
      pose([magistrate()]);
      final data = magistrate();
      combat.state = CombatState(enemies: [
        combat.rollIntent(
          CombatController.scaledEnemy(
            data,
            coefficient: 3.5,
            softSteps: 4,
            families: container.read(encounterRulesProvider).families,
          ).copyWith(id: 'E0'),
        ),
      ]);
      nextTurn();
      nextTurn();
      expect((innocence()!.value, innocence()!.duration), (2, 2));
    });

    test('aucune si le coup tue le heros', () {
      pose([magistrate()], pv: 15);
      nextTurn();
      runEnemyPhase(combat);
      expect(run.currentState.isDead, isTrue);
      expect(foe().acquittals, isEmpty);
      expect(innocence(), isNull);
    });

    test('le compte a montrer : celui d un vivant qui porte une loi, meme a un '
        'tour ou il n interdit rien ; le plus lourd de plusieurs', () {
      final lawless = {
        'effects': [blowJson(4)],
      };
      EnemyInstance playing(List<Map<String, dynamic>> intents) => instance(
            magistrate(magistrateJson(intents: intents)..remove('phases')),
            id: 'E0',
          );
      final sometimes =
          playing([lawless, lightJson(), weighingJson(perFault: 3)]);
      final never = playing([lawless]);
      expect(FaultRules.shownCount([]), isNull);
      expect(FaultRules.shownCount([never]), isNull);
      expect(FaultRules.shownCount([never, sometimes]), 0);
      expect(
        FaultRules.shownCount([
          sometimes.copyWith(faults: 1),
          sometimes.copyWith(faults: 3),
        ]),
        3,
      );
      final dead = sometimes.copyWith(
        faults: 2,
        stats: sometimes.stats.copyWith(currentPv: 0),
      );
      expect(FaultRules.shownCount([dead]), isNull);
    });

    test('elle se crie une fois, dans la langue du joueur', () {
      pose([magistrate()]);
      nextTurn();
      final before = combat.currentState.enemies;
      nextTurn();
      final after = combat.currentState.enemies;
      expect(FaultRules.cries(before, after, 'fr'), {'Blanchi !'});
      expect(FaultRules.cries(before, after, 'en'), {'Cleared!'});
      expect(FaultRules.cries(after, after, 'fr'), isEmpty);
      // Relevé, il revient sur un plateau d'où il était absent.
      expect(FaultRules.cries(const [], after, 'fr'), isEmpty);
      nextTurn();
      expect(
        FaultRules.cries(after, combat.currentState.enemies, 'fr'),
        isEmpty,
      );
    });
  });
}
