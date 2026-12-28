import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/card_instance.dart';
import '../../models/data/card_data.dart';
import '../../models/missing_save_item.dart';
import '../../models/data/forge_upgrade_data.dart';
import '../../services/audio/audio_providers.dart';
import '../../services/audio/game_moment.dart';
import '../services/forge_rune_rules.dart';

class DeckState {
  final List<CardInstance> masterDeck;
  final List<CardInstance> drawPile;
  final List<CardInstance> hand;
  final List<CardInstance> discardPile;
  final List<CardInstance> exhaustPile;

  /// Nombre de remélanges défausse → pioche depuis le début du combat.
  /// Remis à 0 par `startCombat`. Observé par l'UI pour signaler l'événement.
  final int reshuffleCount;

  const DeckState({
    this.masterDeck = const [],
    this.drawPile = const [],
    this.hand = const [],
    this.discardPile = const [],
    this.exhaustPile = const [],
    this.reshuffleCount = 0,
  });

  DeckState copyWith({
    List<CardInstance>? masterDeck,
    List<CardInstance>? drawPile,
    List<CardInstance>? hand,
    List<CardInstance>? discardPile,
    List<CardInstance>? exhaustPile,
    int? reshuffleCount,
  }) {
    return DeckState(
      masterDeck: masterDeck ?? this.masterDeck,
      drawPile: drawPile ?? this.drawPile,
      hand: hand ?? this.hand,
      discardPile: discardPile ?? this.discardPile,
      exhaustPile: exhaustPile ?? this.exhaustPile,
      reshuffleCount: reshuffleCount ?? this.reshuffleCount,
    );
  }

  /// Cartes du master deck qu'une récompense peut copier : draft de boss,
  /// Miroir Magique, Miroir de montée de niveau, copie du deck en boutique.
  ///
  /// Le deck entier, en liste neuve et modifiable à chaque appel : ses
  /// appelants la mélangent ou y tirent sans toucher à l'état. Le seul point
  /// des quatre sources de copie.
  List<CardInstance> get copyableCards => List.of(masterDeck);

  /// La somme des rangs de fusion du master deck — 0 pour une commune : la
  /// difficulté en lit le double, à la place du nombre de cartes (spec P-43
  /// E3, §4.5, A12 ; D47, D59).
  int get fusionRankSum =>
      masterDeck.fold(0, (sum, card) => sum + card.rarity.fusionRank);

  Map<String, dynamic> toJson() => {
        'masterDeck': masterDeck.map((c) => c.toJson()).toList(),
        'drawPile': drawPile.map((c) => c.toJson()).toList(),
        'hand': hand.map((c) => c.toJson()).toList(),
        'discardPile': discardPile.map((c) => c.toJson()).toList(),
        'exhaustPile': exhaustPile.map((c) => c.toJson()).toList(),
        'reshuffleCount': reshuffleCount,
      };

  static (List<CardInstance>, List<MissingSaveItem>) _decodePile(
    List<dynamic>? rawPile,
  ) {
    final kept = <CardInstance>[];
    final missing = <MissingSaveItem>[];

    for (final entry in (rawPile ?? const [])) {
      final instance = CardInstance.fromJson(entry as Map<String, dynamic>);
      final freshData = CardData.getById(instance.data.id);
      if (freshData == null) {
        missing.add(
          MissingSaveItem(
            id: instance.data.id,
            nameFr: instance.data.nameFr,
            nameEn: instance.data.nameEn,
            category: 'card',
          ),
        );
        continue;
      }
      final (validUpgrades, upgradesMissing) =
          ForgeUpgradeData.filterValidRefs(instance.forgeUpgrades);
      missing.addAll(upgradesMissing);
      kept.add(instance.copyWith(data: freshData, forgeUpgrades: validUpgrades));
    }

    return (kept, missing);
  }

  static (DeckState, List<MissingSaveItem>) fromJsonWithReport(
    Map<String, dynamic> json,
  ) {
    final missing = <MissingSaveItem>[];

    final (masterDeck, m1) = _decodePile(json['masterDeck'] as List<dynamic>?);
    final (drawPile, m2) = _decodePile(json['drawPile'] as List<dynamic>?);
    final (hand, m3) = _decodePile(json['hand'] as List<dynamic>?);
    final (discardPile, m4) = _decodePile(json['discardPile'] as List<dynamic>?);
    final (exhaustPile, m5) = _decodePile(json['exhaustPile'] as List<dynamic>?);
    missing
      ..addAll(m1)
      ..addAll(m2)
      ..addAll(m3)
      ..addAll(m4)
      ..addAll(m5);

    return (
      DeckState(
        masterDeck: masterDeck,
        drawPile: drawPile,
        hand: hand,
        discardPile: discardPile,
        exhaustPile: exhaustPile,
        reshuffleCount: json['reshuffleCount'] as int? ?? 0,
      ),
      missing,
    );
  }
}

class DeckNotifier extends Notifier<DeckState> {
  late final Random _random;

  @override
  DeckState build() {
    _random = ref.read(deckRandomProvider);
    return const DeckState();
  }

  /// Vide complètement le deck (pour une nouvelle run)
  void clearDeck() {
    state = const DeckState();
  }

  /// Remplace intégralement l'état par une sauvegarde chargée
  void hydrate(DeckState savedState) {
    state = savedState;
  }

  /// Initialise le master deck au début d'une run
  void initializeStarterDeck(List<CardInstance> initialDeck) {
    state = state.copyWith(masterDeck: initialDeck);
  }

  /// Prépare les piles pour un nouveau combat et tire la main d'ouverture,
  /// en une seule affectation d'état. La main de départ respecte exactement
  /// les mêmes invariants que toutes les pioches suivantes.
  void startCombat({required int handSize, required int maxHandSize}) {
    final result = _drawInto(
      draw: List<CardInstance>.from(state.masterDeck)..shuffle(_random),
      hand: <CardInstance>[],
      discard: <CardInstance>[],
      amount: handSize,
      maxHandSize: maxHandSize,
      random: _random,
    );

    state = state.copyWith(
      drawPile: result.draw,
      hand: result.hand,
      discardPile: result.discard,
      exhaustPile: [],
      reshuffleCount: 0,
    );
  }

  /// Cœur de la pioche. Fonction pure : ne touche pas à `state`, mute les
  /// listes qu'on lui passe et rend le nombre de remélanges effectués.
  ///
  /// Deux conditions d'arrêt, dans cet ordre :
  ///  1. la main a atteint [maxHandSize] — on s'arrête sans consommer de carte
  ///     ni déclencher de remélange ;
  ///  2. pioche ET défausse vides — le deck est épuisé, sortie propre.
  static ({
    List<CardInstance> draw,
    List<CardInstance> hand,
    List<CardInstance> discard,
    int reshuffles,
  }) _drawInto({
    required List<CardInstance> draw,
    required List<CardInstance> hand,
    required List<CardInstance> discard,
    required int amount,
    required int maxHandSize,
    required Random random,
  }) {
    var reshuffles = 0;

    for (var i = 0; i < amount; i++) {
      if (hand.length >= maxHandSize) break;
      if (draw.isEmpty) {
        if (discard.isEmpty) break;
        draw
          ..addAll(discard)
          ..shuffle(random);
        discard.clear();
        reshuffles++;
      }
      hand.add(draw.removeLast());
    }

    return (draw: draw, hand: hand, discard: discard, reshuffles: reshuffles);
  }

  /// Pioche [amount] cartes. Remélange la défausse dans la pioche dès que
  /// celle-ci est vide, y compris au milieu d'une pioche. Une seule
  /// affectation de `state`, donc une seule notification Riverpod.
  ///
  /// [recalled], les ids d'une main que Déjà-vu rend (biomes, vague 6, W21) :
  /// celles de ces cartes qui sont encore dans la pioche ou la défausse
  /// viennent d'abord, dans leur ordre, et comptent dans [amount], que la pioche
  /// ordinaire complète.
  void drawCards(
    int amount, {
    required int maxHandSize,
    List<String> recalled = const [],
  }) {
    final initialHandSize = state.hand.length;
    final draw = List<CardInstance>.from(state.drawPile);
    final discard = List<CardInstance>.from(state.discardPile);
    final hand = List<CardInstance>.from(state.hand);
    for (final id in recalled) {
      if (hand.length >= maxHandSize) break;
      final pile =
          draw.any((card) => card.uniqueId == id) ? draw : discard;
      final at = pile.indexWhere((card) => card.uniqueId == id);
      if (at != -1) hand.add(pile.removeAt(at));
    }
    final result = _drawInto(
      draw: draw,
      hand: hand,
      discard: discard,
      amount: amount - (hand.length - initialHandSize),
      maxHandSize: maxHandSize,
      random: _random,
    );

    state = state.copyWith(
      drawPile: result.draw,
      hand: result.hand,
      discardPile: result.discard,
      reshuffleCount: state.reshuffleCount + result.reshuffles,
    );

    // Un seul son par appel, meme si plusieurs cartes sont piochees d'un
    // coup ("Piocher 2"), et seulement si au moins une carte a rejoint la
    // main (pioche ET defausse vides, ou main deja pleine : silence).
    if (result.hand.length > initialHandSize) {
      ref.read(audioDirectorProvider).onMoment(GameMoment.cardDraw);
    }
  }

  /// Défausse toute la main à la fin du tour
  void discardHand() {
    final currentHand = List<CardInstance>.from(state.hand);
    final currentDiscardPile = List<CardInstance>.from(state.discardPile);

    if (currentHand.isEmpty) return;

    currentDiscardPile.addAll(currentHand);

    state = state.copyWith(hand: [], discardPile: currentDiscardPile);
  }

  /// Joue une carte : la retire de la main et l'envoie dans la défausse, ou l'épuise (voir `CardInstance.exhaustsOnPlay`)
  void playCard(CardInstance card) {
    var currentHand = List<CardInstance>.from(state.hand);
    var currentDiscardPile = List<CardInstance>.from(state.discardPile);
    var currentExhaustPile = List<CardInstance>.from(state.exhaustPile);

    // Trouver l'index pour ne supprimer qu'un seul exemplaire si doublons (sécurité)
    final index = currentHand.indexWhere((c) => c.uniqueId == card.uniqueId);

    if (index != -1) {
      final cardToPlay = currentHand.removeAt(index);

      if (cardToPlay.exhaustsOnPlay) {
        currentExhaustPile.add(cardToPlay);
      } else {
        currentDiscardPile.add(cardToPlay);
      }

      state = state.copyWith(
        hand: currentHand,
        discardPile: currentDiscardPile,
        exhaustPile: currentExhaustPile,
      );
    }
  }

  /// La carte [card], que le héros refuse de jouer, passe de la main à la
  /// défausse, même si la jouer l'épuiserait (biomes, vague 5, V16).
  void discardRefused(CardInstance card) {
    bool isRefused(CardInstance other) => other.uniqueId == card.uniqueId;
    state = state.copyWith(
      hand: [
        for (final held in state.hand)
          if (!isRefused(held)) held,
      ],
      discardPile: [...state.discardPile, ...state.hand.where(isRefused)],
    );
  }

  /// Ajoute une carte au Master Deck
  void addCardToMasterDeck(CardInstance newCard) {
    state = state.copyWith(masterDeck: [...state.masterDeck, newCard]);
  }

  /// Fusionne trois exemplaires d'une même carte, à une même rareté, en une
  /// carte de la rareté suivante, qui garde toutes leurs runes (D13 ; spec
  /// P-43 E2, §4.6) : `ForgeRuneRules.consolidate` additionne les niveaux
  /// d'une même rune, bornés par son plafond effectif — [capBonus], le bonus
  /// de la run que passe l'écran de deck (spec P-43 E3, A17) —, et écarte une
  /// rune exclue par une rune gardée avant elle ; aucun plafond de runes par
  /// carte. Rend la carte créée — l'écran de deck tire sur elle l'offre de
  /// runes (§4.5) —, ou `null` si la fusion est refusée.
  CardInstance? mergeCards(
    List<String> selectedIds, {
    Map<String, int> capBonus = const {},
  }) {
    if (selectedIds.length != 3) return null;
    final selectedCards = [
      for (final id in selectedIds)
        ...state.masterDeck.where((c) => c.uniqueId == id),
    ];
    if (selectedCards.length != 3) return null;

    // Trois exemplaires d'une même carte à une même rareté, qui en a une
    // au-delà : une légendaire n'en a pas.
    final first = selectedCards.first;
    final nextRarity = first.rarity.next;
    if (nextRarity == null ||
        selectedCards.any((c) => c.data.id != first.data.id || c.rarity != first.rarity)) {
      return null;
    }

    final merged = CardInstance(
      data: first.data,
      rarity: nextRarity,
      forgeUpgrades: ForgeRuneRules.consolidate(
        selectedCards.expand((card) => card.forgeUpgrades),
        capBonus: capBonus,
      ),
    );
    // Retire les 3 exemplaires ; la carte fusionnée rejoint la fin du deck.
    state = state.copyWith(masterDeck: [
      ...state.masterDeck.where((c) => !selectedIds.contains(c.uniqueId)),
      merged,
    ]);
    return merged;
  }

  /// Retire une carte spécifique du Master Deck (ex: Boutique ou Oubli)
  void removeCardById(String uniqueId) {
    var currentMasterDeck = List<CardInstance>.from(state.masterDeck);
    currentMasterDeck.removeWhere((c) => c.uniqueId == uniqueId);
    state = state.copyWith(masterDeck: currentMasterDeck);
  }

  /// Ajoute une amélioration de forge à une carte spécifique du Master Deck
  void addForgeUpgrade(String uniqueId, String upgrade) {
    state = state.copyWith(
      masterDeck: state.masterDeck.map((c) {
        if (c.uniqueId == uniqueId) {
          final updatedUpgrades = List<String>.from(c.forgeUpgrades)..add(upgrade);
          return c.copyWith(forgeUpgrades: updatedUpgrades);
        }
        return c;
      }).toList(),
    );
  }

  /// Met à jour les runes d'une carte après fusion
  void setForgeUpgrades(String uniqueId, List<String> upgrades) {
    state = state.copyWith(
      masterDeck: state.masterDeck.map((c) {
        if (c.uniqueId == uniqueId) {
          return c.copyWith(forgeUpgrades: upgrades);
        }
        return c;
      }).toList(),
    );
  }

  /// Monte de [levels] niveaux — un par défaut — la rune [runeId] de la
  /// carte [cardId] du master deck, sans or (spec P-43 E3, §4.7, A13) :
  /// l'écriture que partagent le feu — `GoldManager.sharpenRune`, qui paie
  /// d'abord — et les sources d'E3. Les niveaux montés sont bornés par le
  /// plafond effectif de la rune — `maxLevel` plus [capBonus] pour son id
  /// (D72, A17). Refuse — sans rien toucher — si la carte n'est pas dans le
  /// deck, ne porte pas la rune, si la rune est absente du registre, ou si
  /// son plafond ne la laisse pas monter ; sinon réécrit `id:n` en `id:n+k`
  /// à sa place, `k` le nombre borné. Rend vrai si la rune a monté.
  bool raiseRuneLevel(
    String cardId,
    String runeId, {
    int levels = 1,
    Map<String, int> capBonus = const {},
  }) {
    final card =
        state.masterDeck.where((c) => c.uniqueId == cardId).firstOrNull;
    final level = card == null
        ? null
        : ForgeUpgradeData.levelsOf(card.forgeUpgrades)[runeId];
    final rune = ForgeUpgradeData.getById(runeId);
    if (card == null || level == null || rune == null) return false;
    final raised = rune.boundLevel(levels,
        carried: level, capBonus: capBonus[runeId] ?? 0);
    if (raised == 0) return false;
    setForgeUpgrades(
      cardId,
      ForgeRuneRules.replaceRune(
        card.forgeUpgrades,
        runeId,
        '$runeId:${level + raised}',
      ),
    );
    return true;
  }

  /// Retire une carte spécifique du Master Deck (ex: Boutique)
  void removeCardFromMasterDeck(CardInstance cardToRemove) {
    removeCardById(cardToRemove.uniqueId);
  }

  /// Ajoute une carte spécifique directement dans la défausse (ex: blessure d'ennemi)
  void addCardToDiscardPile(CardInstance newCard) {
    var currentDiscardPile = List<CardInstance>.from(state.discardPile);
    currentDiscardPile.add(newCard);
    state = state.copyWith(discardPile: currentDiscardPile);
  }

  /// Retire du combat la carte [uniqueId], que la fosse emporte (biomes, vague
  /// 2, C7), et la rend ; nulle si elle n'est dans aucune pile. Elle est dans la
  /// défausse, où la fin du tour a mis la main, sauf si une pioche de la phase
  /// ennemie (*Frénésie*) l'a remélangée. Le deck complet ne change pas.
  CardInstance? takeCard(String uniqueId) {
    bool isTaken(CardInstance card) => card.uniqueId == uniqueId;
    List<CardInstance> without(List<CardInstance> pile) =>
        pile.where((card) => !isTaken(card)).toList();
    final taken = state.discardPile
        .followedBy(state.drawPile)
        .followedBy(state.hand)
        .where(isTaken)
        .firstOrNull;
    if (taken == null) return null;
    state = state.copyWith(
      discardPile: without(state.discardPile),
      drawPile: without(state.drawPile),
      hand: without(state.hand),
    );
    return taken;
  }

  /// Rend [card], sortie de la fosse, en main, ou en défausse si la main a déjà
  /// [maxHandSize] cartes (biomes, vague 2, C7).
  void returnCard(CardInstance card, {required int maxHandSize}) {
    if (state.hand.length >= maxHandSize) return addCardToDiscardPile(card);
    state = state.copyWith(hand: [...state.hand, card]);
  }
}

/// Source d'aléatoire de la pioche. Surchargeable en test via
/// `deckRandomProvider.overrideWithValue(Random(42))` pour rendre les
/// séquences de pioche reproductibles.
final deckRandomProvider = Provider<Random>((ref) => Random());

final deckProvider = NotifierProvider<DeckNotifier, DeckState>(DeckNotifier.new);
