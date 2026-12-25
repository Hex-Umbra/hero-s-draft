import 'package:meta/meta.dart';

import 'card_instance.dart';

/// Ce que la Séduction a fait d'une carte ou d'une signature (biomes, vague 5,
/// V15 à V17) : une neuve à chaque fois, que l'écran reconnaît à son identité.
@immutable
class SeducedPlay {
  /// La carte, ou la vue de carte de la signature.
  final CardInstance card;

  /// Le coup que le héros s'est donné, avant son Armure ; nul s'il a refusé.
  final int? damage;

  const SeducedPlay.refused(this.card) : damage = null;

  const SeducedPlay.turned(this.card, int this.damage);

  bool get isRefused => damage == null;
}
