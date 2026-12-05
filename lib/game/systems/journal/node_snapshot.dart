import 'package:flutter/foundation.dart' show listEquals;

import '../../../models/card_instance.dart';
import '../../../models/data/relic_data.dart';
import '../../../models/shop_state.dart';

/// Ce qui a changé dans un deck : les ids de donnée des cartes apparues
/// ([added]) et disparues ([removed]), comparées par identifiant d'instance.
({List<String> added, List<String> removed}) deckDiff(
  Iterable<CardInstance> before,
  Iterable<CardInstance> after,
) {
  final beforeIds = {for (final card in before) card.uniqueId};
  final afterIds = {for (final card in after) card.uniqueId};
  return (
    added: [
      for (final card in after)
        if (!beforeIds.contains(card.uniqueId)) card.data.id,
    ],
    removed: [
      for (final card in before)
        if (!afterIds.contains(card.uniqueId)) card.data.id,
    ],
  );
}

/// La photo d'un nœud à son entrée — le deck, les reliques, les PV du héros —
/// et ce que la boutique y a montré. La fin du nœud la compare à l'état
/// d'arrivée pour écrire le choix du joueur : le repos et l'autel n'ont pas
/// de contrôleur, la boutique n'en garde pas l'historique. Une classe sans
/// Riverpod : le contrôleur du journal lui passe ce qu'il lit.
class NodeSnapshot {
  NodeSnapshot({
    required List<CardInstance> deck,
    required List<RelicData> relics,
    required this.hp,
  })  : _deck = List.of(deck),
        _relics = [for (final relic in relics) relic.id];

  final List<CardInstance> _deck;
  final List<String> _relics;

  /// Les PV du héros à l'entrée du nœud.
  final int hp;

  /// Les cartes vues en vente pendant le nœud, copie du deck comprise, par
  /// identifiant d'instance, dans l'ordre où elles sont apparues.
  final Map<String, CardInstance> _shopSeen = {};
  bool _deckCopyOffered = false;

  /// Retient les cartes de l'étal [shop] qui n'étaient pas encore vues.
  void sawShop(ShopState shop) {
    for (final card in shop.cardsForSale) {
      _shopSeen.putIfAbsent(card.uniqueId, () => card);
    }
    final copy = shop.deckCopy;
    if (copy != null) {
      _shopSeen.putIfAbsent(copy.uniqueId, () => copy);
      _deckCopyOffered = true;
    }
  }

  /// Le choix de la boutique : les cartes vues avec leur prix ([price]),
  /// `deck_copy` si une copie a été proposée, le soin ; pris, les cartes
  /// entrées dans le deck, le soin s'il est acheté, une purge par carte
  /// retirée.
  Map<String, Object?> shopChoice({
    required List<CardInstance> deck,
    required bool purchasedHeal,
    required int Function(CardInstance card) price,
  }) {
    final diff = deckDiff(_deck, deck);
    return _choice(
      'shop',
      offered: [
        for (final card in _shopSeen.values)
          {
            'id': card.data.id,
            'rarity': card.rarity.name,
            'price': price(card),
          },
        if (_deckCopyOffered) {'id': 'deck_copy'},
        {'id': 'heal'},
      ],
      taken: [
        ...diff.added,
        if (purchasedHeal) 'heal',
        for (final id in diff.removed) 'purge:$id',
      ],
    );
  }

  /// Le choix du repos, déduit de l'état d'arrivée : PV montés, carte
  /// retirée, rune changée ; rien de tout cela, un refus.
  Map<String, Object?> restChoice({
    required List<CardInstance> deck,
    required int hp,
  }) {
    final before = {for (final card in _deck) card.uniqueId: card};
    final sharpened = deck.any((card) {
      final old = before[card.uniqueId];
      return old != null && !listEquals(old.forgeUpgrades, card.forgeUpgrades);
    });
    return _choice(
      'rest',
      offered: [
        {'id': 'heal'},
        {'id': 'sharpen'},
        {'id': 'remove'},
      ],
      taken: [
        if (hp > this.hp) 'heal',
        if (deckDiff(_deck, deck).removed.isNotEmpty) 'remove',
        if (sharpened) 'sharpen',
      ],
    );
  }

  /// Le choix de l'autel : l'offre vit dans l'écran ; pris, les reliques
  /// gagnées puis un sacrifice par relique perdue.
  Map<String, Object?> altarChoice(List<RelicData> relics) {
    final lost = List.of(_relics);
    final gained = <String>[];
    for (final relic in relics) {
      if (!lost.remove(relic.id)) gained.add(relic.id);
    }
    return _choice(
      'altar',
      offered: const [],
      taken: [...gained, for (final id in lost) 'sacrifice:$id'],
    );
  }

  static Map<String, Object?> _choice(
    String kind, {
    required List<Map<String, Object?>> offered,
    required List<String> taken,
  }) =>
      {'kind': kind, 'offered': offered, 'taken': taken};
}
