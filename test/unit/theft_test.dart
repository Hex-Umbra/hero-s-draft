import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/collapse_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/theft_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/gesture_table.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// Le vol et la Trahison (biomes, vague 5, V9 à V13) : une porteuse de test de
/// 40 PV qui alterne un coup qui vole et une Trahison, son pas gardé d'un palier
/// à l'autre, aux parts 75, 100 et 125 %, à l'échelle d'un boss de l'acte 5
/// (m = 4). Son coup vaut 3 dans la première phase ; par mana de la carte, un
/// coup y vaut 3, l'Armure 6, la Puissance 2 ; la Trahison sans carte, 6.
void main() {
  const kiss = {
    'effects': [
      {'type': 'damage', 'value': 2, 'target': 'hero'},
      {'type': 'steal_card', 'target': 'hero'},
    ],
  };
  const betrayal = {
    'effects': [
      {'type': 'betray', 'value': 4, 'target': 'hero'},
    ],
  };
  const plainBlow = {
    'effects': [
      {'type': 'damage', 'value': 2, 'target': 'hero'},
    ],
  };
  const theft = {
    'type': 'theft',
    'gestures': {'damage': 2, 'armor': 1, 'might': 1},
  };
  Map<String, dynamic> bearer({
    List<Object?> traits = const [theft],
    List<Object?> intents = const [kiss, betrayal],
  }) =>
      {
        'id': 'voleuse_test',
        'maxHp': 40,
        'baseDamage': 2,
        'spritePath': 'voleuse_test.png',
        'shadowPath': 'voleuse_test_shadow.png',
        'share': 75,
        'traits': traits,
        'intents': intents,
        'phases': [
          for (final (below, share) in const [(67, 100), (34, 125)])
            {
              'below': below,
              'share': share,
              'keepStep': true,
              'intents': intents,
            },
        ],
      };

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
    List<CardEffect> effects, {
    int cost = 1,
    int hpCost = 0,
    int armorCost = 0,
    CardType type = CardType.skill,
    bool isExhaust = false,
    List<CardDelta> deltas = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'carte_test',
          cost: cost,
          hpCost: hpCost,
          armorCost: armorCost,
          type: type,
          rarity: CardRarity.common,
          target: CardTarget.singleEnemy,
          isExhaust: isExhaust,
          effects: effects,
        ),
        extraDeltas: [for (final delta in deltas) (delta, 1)],
      );
  CardInstance blow({int cost = 1, int value = 1}) => card(
        [CardEffect(type: 'damage', value: value)],
        cost: cost,
        type: CardType.attack,
      );
  CardInstance guard({int cost = 1}) =>
      card(const [CardEffect(type: 'armor', value: 1)], cost: cost);
  CardInstance trick({int cost = 1}) =>
      card(const [CardEffect(type: 'draw', value: 0)], cost: cost);

  EnemyInstance scaled(Map<String, dynamic> json, {String id = 'A'}) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: shippedEncounterRules().families,
        coefficient: 4,
        hpExponent: 1.5,
        attackExponent: 0.5,
      ).copyWith(id: id);
  EnemyInstance? foeOf(String id) =>
      combat.currentState.enemies.where((e) => e.id == id).firstOrNull;
  EnemyInstance foe() => foeOf('A')!;
  EntityStats hero() => run.currentState.heroStats;
  List<CardInstance> discard() => deck.state.discardPile;

  /// Les quatre piles, la fosse et les cartes volées font le deck complet :
  /// aucune carte perdue, aucune en double.
  void expectWhole() {
    final state = combat.currentState;
    expect(
      [
        ...deck.state.drawPile,
        ...deck.state.hand,
        ...deck.state.discardPile,
        ...deck.state.exhaustPile,
        ...state.pit.buried,
        for (final enemy in state.enemies) ?enemy.stolen?.card,
      ].map((c) => c.uniqueId),
      unorderedEquals(deck.state.masterDeck.map((c) => c.uniqueId)),
    );
  }

  /// Un combat dont le deck est [cards], plus dix cartes de remplissage ; avec
  /// [ally], un second ennemi qui ne vole rien le fait durer après sa mort.
  void fight(
    List<CardInstance> cards, {
    bool ally = true,
    Map<String, dynamic>? json,
    List<SignatureData> signatures = const [],
  }) {
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 500, maxMana: 9),
      null,
      signatures,
    );
    deck.initializeStarterDeck([
      ...cards,
      for (var i = 0; i < 10; i++) trick(),
    ]);
    deck.startCombat(handSize: 0, maxHandSize: 10);
    final other = {
      ...bearer(traits: const [], intents: const [plainBlow]),
      'id': 'autre_test',
      'share': 100,
    }..remove('phases');
    combat.state = CombatState(
      enemies: [
        combat.rollIntent(scaled(json ?? bearer())),
        if (ally) scaled(other, id: 'B'),
      ],
    );
  }

  void bring(CardInstance wanted) {
    final taken = deck.takeCard(wanted.uniqueId)!;
    deck.returnCard(taken, maxHandSize: 99);
  }

  void play(CardInstance played, {String on = 'A'}) {
    bring(played);
    combat.selectEnemy(on);
    combat.applyPlayerCardPlay(played);
    expectWhole();
  }

  /// Le tour ennemi ; rend les PV que le héros y perd.
  int nextTurn() {
    final before = hero().currentPv;
    run.endTurn();
    deck.discardHand();
    runEnemyPhaseStart(combat);
    expectWhole();
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
      expectWhole();
    }
    combat.endEnemyTurn();
    expectWhole();
    final lost = before - hero().currentPv;
    combat.startPlayerTurn();
    return lost;
  }

  /// Un combat où elle vient de voler [taken], sa Trahison annoncée.
  void robbed(CardInstance taken, {bool ally = true}) {
    fight([taken], ally: ally);
    play(taken);
    nextTurn();
    expect(foe().stolen?.card.uniqueId, taken.uniqueId);
  }

  void freeze() => combat.updateEnemyStats(
        'A',
        ChargeRules.pose(
          foe().stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(foe()),
        ),
      );
  void weaken() => combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: 1),
      );
  (String, int) announced() {
    final effect = foe().effectiveIntent!.effects.single.effect;
    return (effect.type, effect.value);
  }

  group('🔒 V10 : la carte visee', () {
    CardInstance? aimed() =>
        TheftRules.aimed(combat.currentState, deck.state);
    test('la derniere jouee, et la cible change avec elle', () {
      final first = blow();
      final last = guard();
      fight([first, last]);
      expect(aimed(), isNull);
      play(first);
      expect(aimed()?.uniqueId, first.uniqueId);
      play(last);
      expect(aimed()?.uniqueId, last.uniqueId);
      nextTurn();
      expect(foe().stolen?.card.uniqueId, last.uniqueId);
      expect(foe().stolen?.gesture, CardGesture.armor);
      expect(aimed(), isNull);
    });

    test('un Pouvoir ou une carte epuisee laisse celle d avant', () {
      final first = blow();
      final power = card(
        const [CardEffect(type: 'draw', value: 0)],
        type: CardType.power,
      );
      final spent = card(
        const [CardEffect(type: 'armor', value: 1)],
        isExhaust: true,
      );
      fight([first, power, spent]);
      play(first);
      play(power);
      play(spent);
      expect(aimed()?.uniqueId, first.uniqueId);
      nextTurn();
      expect(foe().stolen?.card.uniqueId, first.uniqueId);
    });

    test('une signature ne se vole pas', () {
      final only = guard();
      fight(
        [only],
        signatures: const [
          SignatureData(
            id: 'sort_test',
            heroClass: 'h',
            nameEn: 'Test',
            nameFr: 'Test',
            cost: 0,
            cooldown: 1,
            type: CardType.skill,
            target: CardTarget.self,
            effects: [CardEffect(type: 'armor', value: 5)],
          ),
        ],
      );
      play(only);
      combat.playSignature(run.currentState.signatures.single);
      expect(aimed()?.uniqueId, only.uniqueId);
    });

    test('un tour sans carte, rien, meme apres un tour qui en a joue', () {
      final only = guard();
      // Deux coups qui volent d'affilee : le second suit un tour vide.
      fight([only], json: bearer(intents: const [betrayal, kiss]));
      play(only);
      nextTurn();
      expect(foe().effectiveIntent!.stealsCard, isTrue);
      expect(aimed(), isNull);
      nextTurn();
      expect(foe().stolen, isNull);
    });

    test('remelangee par une pioche de la phase ennemie, elle est prise', () {
      for (final maxHandSize in [0, 99]) {
        final only = guard();
        fight([only]);
        play(only);
        run.endTurn();
        deck.discardHand();
        runEnemyPhaseStart(combat);
        deck.state = deck.state.copyWith(
          drawPile: [...deck.state.drawPile, ...discard()],
          discardPile: const [],
        );
        deck.drawCards(99, maxHandSize: maxHandSize);
        combat.resolveEnemyIntent('A');
        expect(foe().stolen?.card.uniqueId, only.uniqueId);
        expectWhole();
      }
    });

    test('celle qui tient une carte n en prend pas d autre', () {
      final first = blow();
      final second = guard();
      fight(
        [first, second],
        json: bearer(intents: const [kiss, kiss, betrayal]),
      );
      play(first);
      nextTurn();
      expect(foe().stolen?.card.uniqueId, first.uniqueId);
      play(second);
      expect(aimed(), isNull);
      nextTurn();
      expect(foe().stolen?.card.uniqueId, first.uniqueId);
      expect(discard().map((c) => c.uniqueId), contains(second.uniqueId));
    });

    test('deux voleuses prennent deux cartes, et rendent chacune la leur', () {
      final first = blow();
      final last = guard();
      fight([first, last]);
      combat.state = combat.currentState.copyWith(
        enemies: [
          for (final id in const ['A', 'B'])
            combat.rollIntent(scaled(bearer(), id: id)),
        ],
      );
      play(first);
      play(last);
      nextTurn();
      expect(foeOf('A')!.stolen?.card.uniqueId, last.uniqueId);
      expect(foeOf('B')!.stolen?.card.uniqueId, first.uniqueId);

      Iterable<String> inDiscard() => discard().map((c) => c.uniqueId);
      combat.updateEnemyStats('A', foe().stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
      expectWhole();
      expect(inDiscard(), contains(last.uniqueId));
      expect(inDiscard(), isNot(contains(first.uniqueId)));
      nextTurn();
      expect(inDiscard(), contains(first.uniqueId));
    });

    test('gelee, elle ne vise ni ne vole', () {
      final only = guard();
      fight([only]);
      play(only);
      freeze();
      expect(aimed(), isNull);
      nextTurn();
      expect(foe().stolen, isNull);
    });
  });

  group('🔒 V9, V11, V12 : le vol et la Trahison', () {
    test('un Baiser absorbe vole quand meme', () {
      final only = guard();
      fight([only], ally: false);
      play(only);
      run.updateHeroStats((s) => s.copyWith(armure: 50));
      expect(nextTurn(), 0);
      expect(foe().stolen?.card.uniqueId, only.uniqueId);
    });

    test('un heros mort au Baiser ne perd pas de carte', () {
      final only = blow();
      fight([only], ally: false);
      play(only);
      run.updateHeroStats((s) => s.copyWith(currentPv: 1));
      run.endTurn();
      deck.discardHand();
      runEnemyPhase(combat);
      expect(run.currentState.isDead, isTrue);
      expect(foe().stolen, isNull);
      expectWhole();
    });

    test('le cout compte est celui que la carte affiche en mana, au moins 1',
        () {
      for (final (played, cost) in [
        (guard(cost: 0), 1),
        (guard(cost: 3), 3),
        // Une rune qui l'allège se compte.
        (
          card(
            const [CardEffect(type: 'armor', value: 1)],
            cost: 3,
            deltas: const [ReduceCostDelta(valuePerLevel: 1)],
          ),
          2,
        ),
        (card(const [CardEffect(type: 'armor', value: 1)], cost: 0, hpCost: 5), 1),
        (
          card(
            const [CardEffect(type: 'heal', value: 1)],
            cost: 0,
            armorCost: 2,
          ),
          1,
        ),
      ]) {
        fight([played]);
        run.updateHeroStats((s) => s.copyWith(armure: 5));
        play(played);
        nextTurn();
        expect(foe().stolen?.cost, cost);
      }
    });

    test('chaque geste vaut sa valeur arrondie, fois le cout', () {
      for (final (taken, said) in [
        (blow(cost: 3), ('damage', 9)),
        (guard(cost: 3), ('armor', 18)),
        (trick(cost: 3), ('apply_status', 6)),
      ]) {
        robbed(taken, ally: false);
        expect(announced(), said);
      }
    });

    test('un coup reste un seul coup, et prend la Puissance une fois', () {
      robbed(blow(cost: 2), ally: false);
      expect(foe().effectiveIntent!.effects.single.effect.hits, 1);
      combat.updateEnemyStats(
        'A',
        foe().stats.addStatus(EffectResolver.createStatus('might', 4, 9)!),
      );
      expect(announced(), ('damage', 10));
      expect(nextTurn(), 10);
    });

    test('la part est celle du tirage', () {
      robbed(blow(cost: 3), ally: false);
      combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: foe().stats.maxPv * 60 ~/ 100),
      );
      expect(foe().phaseIndex, 1);
      expect(foe().currentIntent!.betrays, isTrue);
      expect(announced(), ('damage', 9));
    });

    test('l Armure se gagne a son action', () {
      robbed(guard(cost: 2));
      expect(foe().stats.armure, 0);
      nextTurn();
      expect(foe().stats.armure, 12);
    });

    test('la Puissance vaut pour le Baiser suivant, et plus apres', () {
      robbed(trick(cost: 2), ally: false);
      expect(nextTurn(), 0);
      expect(foe().effectiveIntent!.lead.effect.value, 7);
      expect(nextTurn(), 7);
      expect(foe().effectiveMight, foe().strikeMight);
      expect(announced(), ('damage', 6));
    });

    test('sans carte volee, le coup ecrit', () {
      fight(const [], ally: false);
      nextTurn();
      expect(foe().currentIntent!.betrays, isTrue);
      expect(announced(), ('damage', 6));
      expect(EnemyActionCue.of(foe()), EnemyActionCue.strike);
      expect(nextTurn(), 6);
    });

    test("le signal de l'action suit la carte", () {
      for (final (taken, cue) in [
        (blow(), EnemyActionCue.strike),
        (guard(), EnemyActionCue.guard),
        (trick(), EnemyActionCue.empower),
      ]) {
        robbed(taken);
        expect(EnemyActionCue.of(foe()), cue);
      }
    });
  });

  group('🔒 V13 : la carte revient', () {
    void expectReturned(CardInstance taken) {
      expect(
        discard().where((c) => c.uniqueId == taken.uniqueId),
        hasLength(1),
      );
      expectWhole();
    }

    test('apres la Trahison', () {
      for (final taken in [blow(), guard(), trick()]) {
        robbed(taken);
        run.endTurn();
        deck.discardHand();
        runEnemyPhase(combat);
        expect(foe().stolen, isNull);
        expectReturned(taken);
        // Jouée, elle ne se montre plus, sans carte, au prix du coup écrit.
        expect(foe().effectiveIntent, isNull);
      }
    });

    test('gelee ou annulee a la Trahison, sans la jouer', () {
      for (final lose in [
        freeze,
        () => combat.updateEnemy(foe().copyWith(isCancelled: true)),
      ]) {
        final taken = blow(cost: 3);
        robbed(taken, ally: false);
        final before = hero().currentPv;
        run.endTurn();
        deck.discardHand();
        runEnemyPhaseStart(combat);
        lose();
        for (final action in combat.enemyActions()) {
          combat.resolveEnemyIntent(action.enemyId);
        }
        expect(hero().currentPv, before);
        expect(foe().stolen, isNull);
        expectReturned(taken);
      }
    });

    test('a sa mort par une carte', () {
      final taken = blow();
      final deadly = blow(value: 9999);
      fight([taken, deadly]);
      play(taken);
      nextTurn();
      play(deadly);
      expect(foeOf('A'), isNull);
      expectReturned(taken);
    });

    test('a sa mort par le Feu, par le Poison', () {
      for (final hurt in <EntityStats Function(EntityStats)>[
        (s) => ChargeRules.pose(
              s,
              shippedChargeCatalog()['burn']!,
              1,
              ChargeRules.bearerOf(foe()),
            ),
        (s) => s.addStatus(EffectResolver.createStatus('poison', 5, 3)!),
      ]) {
        final taken = guard();
        robbed(taken);
        weaken();
        combat.updateEnemyStats('A', hurt(foe().stats));
        run.endTurn();
        deck.discardHand();
        runEnemyPhaseStart(combat);
        expect(foeOf('A'), isNull);
        expectReturned(taken);
      }
    });

    test('a sa mort par une marque, dans la phase meme du vol', () {
      final taken = guard();
      fight([taken]);
      play(taken);
      run.endTurn();
      deck.discardHand();
      combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: 1).addStatus(
              EffectResolver.createStatus('mark', 99, 1)!,
            ),
      );
      runEnemyPhase(combat);
      expect(foe().stolen?.card.uniqueId, taken.uniqueId);
      combat.closeEnemyPhase();
      expect(foeOf('A'), isNull);
      expectReturned(taken);
    });

    test('devoree, ou tombee en pieces', () {
      final taken = guard();
      robbed(taken);
      expect(CollapseRules.stripped(foe()).stolen, isNull);
      combat.devour('B', 'A');
      expect(foeOf('A'), isNull);
      expectReturned(taken);
    });

    test('le combat fini, elle ne revient pas aux piles, le deck la garde', () {
      final taken = guard();
      robbed(taken, ally: false);
      weaken();
      combat.updateEnemyStats('A', foe().stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();
      expect(combat.currentState.isCombatEnded, isTrue);
      expect(discard().where((c) => c.uniqueId == taken.uniqueId), isEmpty);
      expect(
        deck.state.masterDeck.where((c) => c.uniqueId == taken.uniqueId),
        hasLength(1),
      );
    });
  });

  group('la donnee', () {
    test('le trait et ses effets se relisent, et survivent aux copies', () {
      final data = EnemyData.fromJson(bearer());
      expect(data.withTraits(data.traits).theft!.toJson(), theft);
      expect(data.intents[0].toJson(), kiss);
      expect(data.intents[1].toJson(), betrayal);
      robbed(guard());
      expect(foe().copyWith(faults: 1).stolen, same(foe().stolen));
      expect(foe().copyWith(clearIntent: true).stolen, same(foe().stolen));
      expect(foe().copyWith(clearStolen: true).stolen, isNull);
    });

    test('chaque refus dit pourquoi', () {
      void refused(Map<String, dynamic> json, String why) => expect(
            () => EnemyData.fromJson(json),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                allOf(contains('`voleuse_test`'), contains(why)),
              ),
            ),
            reason: why,
          );
      refused(bearer(traits: const []), '`theft`');
      refused(bearer(intents: const [kiss]), '`betray`');
      refused(bearer(intents: const [betrayal]), '`steal_card`');
      refused(bearer(intents: const [plainBlow]), '`theft`');
      // Une carte prise doit pouvoir revenir de toute phase qui suit le vol.
      const both = [kiss, betrayal];
      Map<String, dynamic> phased(List<List<Object?>> lists) => {
            ...bearer(intents: lists.first),
            'phases': [
              for (final (i, list) in lists.skip(1).indexed)
                {'below': 60 - 20 * i, 'intents': list},
            ],
          };
      refused(phased(const [both, [plainBlow]]), '`phases[0]`');
      refused(phased(const [both, both, [plainBlow, kiss]]), '`phases[1]`');
      refused(phased(const [[kiss], both]), 'la racine');
      expect(
        () => EnemyData.fromJson(phased(const [[plainBlow], both])),
        returnsNormally,
      );
      refused(
        {
          ...bearer(),
          'phases': [
            {
              'afterTurns': 2,
              'becomes': {
                'enemyId': 'autre_test',
                'maxHp': 10,
                'attack': 2,
                'shares': [100],
              },
            },
          ],
        },
        '`afterTurns`',
      );
      refused(
        bearer(intents: const [kiss, {...betrayal, 'shelter': true}]),
        '`shelter`',
      );
      for (final bad in <Object?>[
        null,
        const {'damage': 2, 'armor': 1},
        const {'damage': 2, 'armor': 1, 'might': 0},
      ]) {
        refused(
          bearer(
            traits: [
              {'type': 'theft', 'gestures': bad},
            ],
          ),
          '`gestures`',
        );
      }
      refused(
        bearer(
          traits: const [
            {...theft, 'memory': [1]},
          ],
        ),
        '`memory`',
      );
      Map<String, dynamic> alone(Map<String, Object> effect) => bearer(
            intents: [
              kiss,
              {
                'effects': [effect],
              },
            ],
          );
      refused(
        alone(const {'type': 'betray', 'value': 0, 'target': 'hero'}),
        '`betray`',
      );
      refused(
        alone(const {'type': 'betray', 'value': 4, 'hits': 2, 'target': 'hero'}),
        'hits',
      );
      refused(alone(const {'type': 'steal_card', 'target': 'hero'}), 'coup');
      refused(
        bearer(
          intents: const [
            {
              'effects': [
                {'type': 'damage', 'value': 2, 'target': 'hero'},
                {'type': 'steal_card', 'value': 1, 'target': 'hero'},
              ],
            },
            betrayal,
          ],
        ),
        '`value`',
      );
    });

    test('aucun lecteur ne leve, avec ou sans carte', () {
      final charges = shippedChargeCatalog();
      void readAll() {
        for (final locale in const ['fr', 'en']) {
          final l10n = lookupAppLocalizations(Locale(locale));
          IntentPips.of(foe().effectiveIntent, skipped: false, l10n: l10n);
          IntentTexts.label(l10n, foe().effectiveIntent);
          IntentTexts.explanation(
            l10n,
            intent: foe().effectiveIntent,
            enemyName: 'X',
          );
          EnemySheetView.of(
            foe(),
            board: [foe()],
            charges: charges,
            l10n: l10n,
            locale: locale,
          );
        }
      }

      for (final taken in [null, blow(), guard(), trick()]) {
        fight([?taken]);
        expect(readAll, returnsNormally);
        if (taken != null) play(taken);
        nextTurn();
        expect(readAll, returnsNormally);
      }
    });
  });
}
