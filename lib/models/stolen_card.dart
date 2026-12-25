import 'dart:math' show max;

import 'package:meta/meta.dart';

import 'card_instance.dart';
import 'data/gesture_table.dart';

/// La carte qu'un ennemi a volée au héros (biomes, vague 5, V11) : elle-même,
/// sortie de toute pile, et ce que la Trahison en lit, figé au vol.
@immutable
class StolenCard {
  final CardInstance card;
  final CardGesture gesture;

  /// Le mana que la carte affichait, runes comprises ; au moins 1 : une carte
  /// gratuite, ou payée en PV ou en Armure, compte pour 1.
  final int cost;

  StolenCard.of(this.card)
      : gesture = CardGesture.of(card.effective),
        cost = max(1, card.currentCost);
}
