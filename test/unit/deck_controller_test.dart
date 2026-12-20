import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';

import 'shipped_data.dart';

CardInstance _card(String id) => CardInstance(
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

/// Un exemplaire commun d'une même carte, portant [runes].
CardInstance _strikeWith(List<String> runes) =>
    CardInstance(data: _card('strike').data, forgeUpgrades: runes);

void main() {
  group('DeckNotifier Tests', () {
    late ProviderContainer container;
    late DeckNotifier notifier;

    setUp(() {
      container = ProviderContainer();
      notifier = container.read(deckProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('la défausse rejoint la pioche sans appel manuel', () {
      final cardA = _card('strike');
      final cardB = _card('defend');

      notifier.initializeStarterDeck([cardA, cardB]);
      notifier.state = notifier.state.copyWith(
        drawPile: [cardA],
        hand: [],
        discardPile: [cardB],
      );

      // Une seule carte demandée : la pioche se vide, pas de remélange.
      notifier.drawCards(1, maxHandSize: 10);
      expect(notifier.state.reshuffleCount, 0);
      expect(notifier.state.discardPile.length, 1);

      // La suivante déclenche le remélange.
      notifier.drawCards(1, maxHandSize: 10);
      expect(notifier.state.hand.length, 2);
      expect(notifier.state.discardPile, isEmpty);
      expect(notifier.state.reshuffleCount, 1);
    });

    test('mergeCards monte la rarete et reunit les runes des trois exemplaires',
        () {
      final baseCardData = const CardData(
        id: 'strike',
        nameEn: 'Strike',
        nameFr: 'Frappe',
        descriptionEn: 'd',
        descriptionFr: 'd',
        cost: 1,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: CardTarget.singleEnemy,
        effects: [],
      );

      final card1 = CardInstance(
        data: baseCardData,
        rarity: CardRarity.common,
        forgeUpgrades: ['sharp:1', 'hardened:1'],
      );
      final card2 = CardInstance(
        data: baseCardData,
        rarity: CardRarity.common,
        forgeUpgrades: ['sharp:1'],
      );
      final card3 = CardInstance(
        data: baseCardData,
        rarity: CardRarity.common,
        forgeUpgrades: [],
      );

      notifier.initializeStarterDeck([card1, card2, card3]);

      final merged =
          notifier.mergeCards([card1.uniqueId, card2.uniqueId, card3.uniqueId]);

      expect(notifier.state.masterDeck.length, 1);
      final mergedCard = notifier.state.masterDeck.first;
      // La carte rendue est celle que le deck porte : l'ecran de deck tire
      // l'offre sur elle (spec P-43 E2, §4.5).
      expect(merged, same(mergedCard));
      expect(mergedCard.rarity, CardRarity.uncommon);
      expect(mergedCard.forgeUpgrades, ['sharp:2', 'hardened:1']);
    });

    // D13 : aucun plafond de runes par carte (spec P-43 E2, §4.6).
    test('mergeCards garde toutes les runes des trois exemplaires', () {
      final trio = [
        _strikeWith(const ['sharp:1', 'hardened:1']),
        _strikeWith(const ['burning:1']),
        _strikeWith(const ['shocking:1']),
      ];
      notifier.initializeStarterDeck(trio);

      notifier.mergeCards(trio.map((c) => c.uniqueId).toList());

      expect(
        notifier.state.masterDeck.single.forgeUpgrades,
        ['sharp:1', 'hardened:1', 'burning:1', 'shocking:1'],
      );
    });

    test('mergeCards additionne les niveaux d une meme rune : sharp:3, sharp:1 '
        'et burning:1 donnent sharp:4 et burning:1', () {
      final trio = [
        _strikeWith(const ['sharp:3']),
        _strikeWith(const ['sharp:1']),
        _strikeWith(const ['burning:1']),
      ];
      notifier.initializeStarterDeck(trio);

      notifier.mergeCards(trio.map((c) => c.uniqueId).toList());

      expect(notifier.state.masterDeck.single.forgeUpgrades,
          ['sharp:4', 'burning:1']);
    });

    // E-S3 : l'heritage suit la regle d'exclusion de `consolidate` (spec P-43
    // E2, §1.1, §4.6).
    test('mergeCards ecarte une rune exclue par une rune gardee avant elle',
        () {
      addTearDown(
        () => GameDataRegistry(
          enemies: const [],
          heroes: const [],
          cards: const [],
          events: const [],
          passives: const [],
          relics: const [],
          forgeUpgrades: const [],
        ),
      );
      // Le catalogue livre : Persistant exclut Econome dans son fichier.
      shippedRuneRegistry(shippedRuneIds());
      final potions = [
        for (final runes in const [
          ['enduring:1'],
          ['eco:1'],
          <String>[],
        ])
          CardInstance(data: shippedCard('heal_potion'), forgeUpgrades: runes),
      ];
      notifier.initializeStarterDeck(potions);

      notifier.mergeCards(potions.map((c) => c.uniqueId).toList());

      expect(notifier.state.masterDeck.single.forgeUpgrades, ['enduring:1']);
    });

    test('mergeCards refuse un trio qui ne fusionne pas, sans toucher au deck',
        () {
      final data = _card('strike').data;
      final cases = <(String, List<CardInstance>)>[
        (
          'trois legendaires : aucune rarete au-dela',
          List.generate(
            3,
            (_) => CardInstance(data: data, rarity: CardRarity.legendary),
          ),
        ),
        (
          'trois raretes differentes',
          [
            CardInstance(data: data),
            CardInstance(data: data),
            CardInstance(data: data, rarity: CardRarity.epic),
          ],
        ),
        (
          'trois cartes differentes',
          [_card('strike'), _card('strike'), _card('defend')],
        ),
      ];
      for (final (label, trio) in cases) {
        notifier.initializeStarterDeck(trio);

        expect(notifier.mergeCards(trio.map((c) => c.uniqueId).toList()),
            isNull,
            reason: label);

        expect(notifier.state.masterDeck, hasLength(3), reason: label);
        expect(
          notifier.state.masterDeck.map((c) => c.rarity).toSet(),
          trio.map((c) => c.rarity).toSet(),
          reason: label,
        );
        expect(notifier.state.masterDeck, trio, reason: label);
      }
    });

    test('copyableCards rend tout le master deck, dans une liste neuve', () {
      final strike = _card('strike');
      final defend = _card('defend');
      final state = DeckState(masterDeck: [strike, defend]);

      final copyable = state.copyableCards;

      expect(copyable, [strike, defend]);
      expect(identical(copyable, state.masterDeck), isFalse);
      copyable.clear();
      expect(state.masterDeck, hasLength(2));
    });

    // Le terme de deck de la difficulte (spec P-43 E3, §4.5, A12) : la somme
    // des rangs de fusion, et non le nombre de cartes.
    test('fusionRankSum additionne les rangs de fusion du master deck', () {
      CardInstance strikeAt(CardRarity rarity) =>
          CardInstance(data: _card('strike').data, rarity: rarity);

      expect(const DeckState().fusionRankSum, 0);
      // Des communes : rang 0, quelle que soit la taille du deck.
      expect(
        DeckState(masterDeck: [
          for (var i = 0; i < 20; i++) _card('c$i'),
        ]).fusionRankSum,
        0,
      );
      // 1 + 2 + 3 + 4, de peu commune a legendaire ; la commune ne compte pas.
      expect(
        DeckState(masterDeck: [
          strikeAt(CardRarity.uncommon),
          strikeAt(CardRarity.rare),
          strikeAt(CardRarity.epic),
          strikeAt(CardRarity.legendary),
          _card('c'),
        ]).fusionRankSum,
        10,
      );
    });
  });

  group('DeckNotifier — aléatoire et compteur de remélange', () {
    test('deckRandomProvider rend le mélange déterministe', () {
      final cards = List.generate(10, (i) => _card('c$i'));

      List<String> orderWithSeed(int seed) {
        final container = ProviderContainer(
          overrides: [deckRandomProvider.overrideWithValue(Random(seed))],
        );
        addTearDown(container.dispose);
        final notifier = container.read(deckProvider.notifier);
        notifier.initializeStarterDeck(cards);
        // handSize: 0 — on veut observer l'ordre brut de la pioche, sans
        // qu'une main d'ouverture en retire les dernières cartes.
        notifier.startCombat(handSize: 0, maxHandSize: 10);
        return notifier.state.drawPile.map((c) => c.uniqueId).toList();
      }

      expect(orderWithSeed(42), equals(orderWithSeed(42)));
      expect(orderWithSeed(42), isNot(equals(orderWithSeed(7))));
    });

    test('reshuffleCount vaut 0 par défaut et survit à la sérialisation', () {
      const state = DeckState(reshuffleCount: 3);
      final json = state.toJson();
      expect(json['reshuffleCount'], 3);

      final (restored, missing) = DeckState.fromJsonWithReport(json);
      expect(restored.reshuffleCount, 3);
      expect(missing, isEmpty);
    });

    test('reshuffleCount vaut 0 sur une sauvegarde antérieure à P-02', () {
      const state = DeckState();
      final legacy = Map<String, dynamic>.from(state.toJson())
        ..remove('reshuffleCount');

      final (restored, _) = DeckState.fromJsonWithReport(legacy);
      expect(restored.reshuffleCount, 0);
    });
  });

  group('DeckNotifier — moteur de pioche', () {
    late ProviderContainer container;
    late DeckNotifier notifier;

    setUp(() {
      container = ProviderContainer(
        overrides: [deckRandomProvider.overrideWithValue(Random(42))],
      );
      notifier = container.read(deckProvider.notifier);
    });

    tearDown(() => container.dispose());

    /// Invariant central : aucune carte ne se perd ni ne se duplique.
    void expectConservation(DeckState s) {
      expect(
        s.drawPile.length + s.hand.length + s.discardPile.length + s.exhaustPile.length,
        s.masterDeck.length,
        reason: 'masterDeck != draw + hand + discard + exhaust',
      );
    }

    // Les deux gestes de la fosse (biomes, vague 2, C7).
    test('takeCard sort la carte de sa pile, sans toucher au deck complet', () {
      final cards = List.generate(3, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: [cards[0]],
        hand: [cards[1]],
        discardPile: [cards[2]],
      );

      expect(notifier.takeCard(cards[2].uniqueId), same(cards[2]));
      expect(notifier.state.discardPile, isEmpty);
      expect(notifier.takeCard(cards[0].uniqueId), same(cards[0]));
      expect(notifier.state.drawPile, isEmpty);
      expect(notifier.takeCard(cards[0].uniqueId), isNull);
      expect(notifier.state.hand, [cards[1]]);
      expect(notifier.state.masterDeck, cards);
    });

    test('returnCard rend la carte en main, ou en defausse si elle est pleine',
        () {
      final cards = List.generate(3, (i) => _card('c$i'));
      notifier.state = notifier.state.copyWith(hand: [cards[0]]);

      notifier.returnCard(cards[1], maxHandSize: 2);
      expect(notifier.state.hand, [cards[0], cards[1]]);
      notifier.returnCard(cards[2], maxHandSize: 2);
      expect(notifier.state.hand, hasLength(2));
      expect(notifier.state.discardPile, [cards[2]]);
    });

    test('remélange à sec au milieu d\'une pioche', () {
      final cards = List.generate(10, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: cards.sublist(0, 3),
        hand: [],
        discardPile: cards.sublist(3, 10),
      );

      notifier.drawCards(5, maxHandSize: 10);

      expect(notifier.state.hand.length, 5);
      expect(notifier.state.drawPile.length, 5);
      expect(notifier.state.discardPile, isEmpty);
      expect(notifier.state.reshuffleCount, 1);
      expectConservation(notifier.state);
    });

    test('deck totalement épuisé : sortie propre, aucune exception', () {
      final cards = List.generate(3, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: [],
        hand: [],
        discardPile: [],
        exhaustPile: cards,
      );

      notifier.drawCards(3, maxHandSize: 10);

      expect(notifier.state.hand, isEmpty);
      expect(notifier.state.reshuffleCount, 0);
      expectConservation(notifier.state);
    });

    test('arrêt net sur main pleine : aucune pile touchée, aucun remélange', () {
      final cards = List.generate(10, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: [],
        hand: cards.sublist(0, 3),
        discardPile: cards.sublist(3, 10),
      );

      notifier.drawCards(2, maxHandSize: 3);

      expect(notifier.state.hand.length, 3);
      expect(notifier.state.drawPile, isEmpty);
      expect(notifier.state.discardPile.length, 7);
      // L'assertion qui distingue « arrêt net » de « carte consommée vers la défausse » :
      // la seconde aurait remélangé les 7 cartes pour ne rien donner au joueur.
      expect(notifier.state.reshuffleCount, 0);
      expectConservation(notifier.state);
    });

    test('pioche partielle : on prend ce qui existe puis on s\'arrête', () {
      final cards = List.generate(4, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: cards.sublist(0, 2),
        hand: [],
        discardPile: [],
        exhaustPile: cards.sublist(2, 4),
      );

      notifier.drawCards(5, maxHandSize: 10);

      expect(notifier.state.hand.length, 2);
      expect(notifier.state.drawPile, isEmpty);
      expect(notifier.state.reshuffleCount, 0);
      expectConservation(notifier.state);
    });

    test('reshuffleCount s\'incrémente exactement une fois par remélange', () {
      final cards = List.generate(4, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);
      notifier.state = notifier.state.copyWith(
        drawPile: [],
        hand: [],
        discardPile: cards,
      );

      notifier.drawCards(4, maxHandSize: 10);
      expect(notifier.state.reshuffleCount, 1);

      // Tour suivant : on renvoie tout en défausse et on repioche.
      notifier.discardHand();
      notifier.drawCards(4, maxHandSize: 10);
      expect(notifier.state.reshuffleCount, 2);
      expectConservation(notifier.state);
    });

    test('startCombat constitue la pioche et tire la main d\'ouverture', () {
      final cards = List.generate(10, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);

      notifier.startCombat(handSize: 5, maxHandSize: 10);

      expect(notifier.state.hand.length, 5);
      expect(notifier.state.drawPile.length, 5);
      expect(notifier.state.discardPile, isEmpty);
      expect(notifier.state.exhaustPile, isEmpty);
      expect(notifier.state.reshuffleCount, 0);
      expectConservation(notifier.state);
    });

    test('startCombat repart d\'un état propre et remet reshuffleCount à 0', () {
      final cards = List.generate(6, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);

      // État sale hérité d'un combat précédent.
      notifier.state = notifier.state.copyWith(
        drawPile: [],
        hand: cards.sublist(0, 2),
        discardPile: cards.sublist(2, 4),
        exhaustPile: cards.sublist(4, 6),
        reshuffleCount: 4,
      );

      notifier.startCombat(handSize: 5, maxHandSize: 10);

      expect(notifier.state.hand.length, 5);
      expect(notifier.state.drawPile.length, 1);
      expect(notifier.state.discardPile, isEmpty);
      expect(notifier.state.exhaustPile, isEmpty);
      expect(notifier.state.reshuffleCount, 0);
      expectConservation(notifier.state);
    });

    test('startCombat respecte maxHandSize', () {
      final cards = List.generate(10, (i) => _card('c$i'));
      notifier.initializeStarterDeck(cards);

      notifier.startCombat(handSize: 5, maxHandSize: 3);

      expect(notifier.state.hand.length, 3);
      expect(notifier.state.drawPile.length, 7);
      expectConservation(notifier.state);
    });
  });

  group('DeckNotifier.playCard — epuisement', () {
    late ProviderContainer container;
    late DeckNotifier notifier;

    setUp(() {
      // Persistant, tel que le jeu le livre : l'épuisement lit la donnée de
      // la rune, plus son id (spec P-43 E1, §4.5).
      shippedRuneRegistry(const ['enduring', 'spectral']);
      container = ProviderContainer();
      notifier = container.read(deckProvider.notifier);
    });

    tearDown(() => container.dispose());

    CardInstance cardWith({
      CardType type = CardType.skill,
      bool isExhaust = true,
      List<String> runes = const [],
    }) =>
        CardInstance(
          data: CardData(
            id: 'heal_potion',
            cost: 1,
            type: type,
            rarity: CardRarity.common,
            target: CardTarget.self,
            isExhaust: isExhaust,
            effects: const [],
          ),
          forgeUpgrades: runes,
        );

    void play(CardInstance card) {
      notifier.state = notifier.state.copyWith(hand: [card]);
      notifier.playCard(card);
    }

    test('une carte isExhaust sans rune est epuisee', () {
      final card = cardWith();
      play(card);
      expect(notifier.state.exhaustPile, [card]);
      expect(notifier.state.discardPile, isEmpty);
    });

    test('Persistant envoie la carte en defausse, a tout niveau', () {
      final cases = <(String, List<String>)>[
        ('tier 1', const ['enduring:1']),
        ('tier 2, apres une autre rune', const ['sharp:1', 'enduring:2']),
      ];
      for (final (label, runes) in cases) {
        notifier.state = notifier.state.copyWith(discardPile: []);
        final card = cardWith(runes: runes);
        play(card);
        expect(notifier.state.discardPile, [card], reason: label);
        expect(notifier.state.exhaustPile, isEmpty, reason: label);
      }
    });

    // D33, A10 : la carte s'epuise, meme portant Persistant.
    test('Spectral epuise la carte, meme portant Persistant', () {
      final plain = cardWith(isExhaust: false, runes: const ['spectral:1']);
      final both =
          cardWith(runes: const ['enduring:1', 'spectral:1']);
      play(plain);
      play(both);
      expect(notifier.state.exhaustPile, [plain, both]);
      expect(notifier.state.discardPile, isEmpty);
    });

    test('un pouvoir est epuise meme s il porte Persistant', () {
      final card = cardWith(type: CardType.power, isExhaust: false, runes: const ['enduring:1']);
      play(card);
      expect(notifier.state.exhaustPile, [card]);
    });
  });

  // L'affûtage sans or, l'écriture que partagent le feu et les sources d'E3
  // (spec P-43 E3, §4.7, A13).
  group('DeckNotifier.raiseRuneLevel', () {
    late ProviderContainer container;
    late DeckNotifier notifier;

    setUp(() {
      shippedRuneRegistry(const ['burning', 'eco', 'sharp']);
      container = ProviderContainer();
      notifier = container.read(deckProvider.notifier);
    });

    tearDown(() => container.dispose());

    /// Une Frappe rare portant [runes], posée dans le deck.
    CardInstance seed(List<String> runes) {
      final card = CardInstance(
        data: shippedCard('strike_basic'),
        rarity: CardRarity.rare,
        forgeUpgrades: runes,
      );
      notifier.addCardToMasterDeck(card);
      return card;
    }

    List<String> runesOf(CardInstance card) => notifier.state.masterDeck
        .singleWhere((c) => c.uniqueId == card.uniqueId)
        .forgeUpgrades;

    test('reecrit id:n en id:n+1 a sa place', () {
      final card = seed(const ['burning:1', 'sharp:2', 'eco:1']);

      expect(notifier.raiseRuneLevel(card.uniqueId, 'sharp'), isTrue);

      expect(runesOf(card), ['burning:1', 'sharp:3', 'eco:1']);
    });

    test('refuse une rune a son plafond, sans rien toucher', () {
      final card = seed(const ['sharp:2', 'eco:1']);

      expect(notifier.raiseRuneLevel(card.uniqueId, 'eco'), isFalse);

      expect(runesOf(card), ['sharp:2', 'eco:1']);
    });

    test('refuse une carte absente, une rune non portee ou absente du '
        'registre, sans rien toucher', () {
      final card = seed(const ['sharp:2', 'legacy:1']);

      expect(notifier.raiseRuneLevel('absente', 'sharp'), isFalse);
      expect(notifier.raiseRuneLevel(card.uniqueId, 'burning'), isFalse);
      expect(notifier.raiseRuneLevel(card.uniqueId, 'legacy'), isFalse);

      expect(runesOf(card), ['sharp:2', 'legacy:1']);
    });

    // Le Rémouleur monte de `value` niveaux (spec P-43 E3, §4.9).
    test('monte de levels niveaux, bornes par le plafond de la rune', () {
      shippedRuneRegistry(const ['precise']);
      final low = seed(const ['precise:1']);
      final high = seed(const ['precise:9']);

      expect(notifier.raiseRuneLevel(low.uniqueId, 'precise', levels: 2),
          isTrue);
      expect(notifier.raiseRuneLevel(high.uniqueId, 'precise', levels: 3),
          isTrue);

      // Précis plafonne à 10 (D72).
      expect(runesOf(low), ['precise:3']);
      expect(runesOf(high), ['precise:10']);
    });

    // Le plafond effectif (spec P-43 E3, §4.7, §4.8 ; A17).
    test('monte une rune plafonnee sous un bonus de plafond, jusqu au plafond '
        'effectif', () {
      final card = seed(const ['eco:1']);

      expect(notifier.raiseRuneLevel(card.uniqueId, 'eco'), isFalse);
      expect(
          notifier.raiseRuneLevel(card.uniqueId, 'eco', capBonus: {'eco': 1}),
          isTrue);
      expect(runesOf(card), ['eco:2']);
      expect(
          notifier.raiseRuneLevel(card.uniqueId, 'eco', capBonus: {'eco': 1}),
          isFalse);
      expect(runesOf(card), ['eco:2']);
    });
  });
}
