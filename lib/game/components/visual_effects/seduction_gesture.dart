import 'dart:ui' show VoidCallback;

import '../../../models/seduced_play.dart';
import '../card_component.dart';
import '../entities/hero_card.dart';

/// Les gestes d'une carte ou d'une signature séduite (biomes, vague 5, V16,
/// V17, V29), à la place de l'élan du héros et du vol de la carte. Rien encore :
/// la carte quitte l'écran aussitôt.
abstract final class SeductionGesture {
  /// Le héros refuse, ou se frappe : une fois par carte ou signature séduite,
  /// l'état déjà écrit, juste avant [ofCard] pour une carte.
  static void ofHero(HeroCard hero, SeducedPlay seduced) {}

  /// [card] quitte la main sans voler vers sa cible. [onImpact] montre ce que
  /// l'état retient ; [onComplete] ôte la carte et rend la main au joueur :
  /// l'écran attend tant qu'il n'est pas venu.
  static void ofCard(
    CardComponent card,
    SeducedPlay seduced, {
    required VoidCallback onImpact,
    required VoidCallback onComplete,
  }) {
    onImpact();
    onComplete();
  }
}
