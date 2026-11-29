import 'dart:ui';

import 'hand_geometry.dart';

// L'unité du plateau, en règles pures : la taille logique d'un pixel d'art et
// la netteté de son dessin (spec P-05 vague 3 bis, §5.1).

/// La tolérance de l'arrondi à l'entier le plus proche (B90) : 10 % de `n`.
const double boardSnapTolerance = 0.10;

/// L'erreur de flottant admise sur cette tolérance.
const double boardSnapEpsilon = 1e-9;

/// Les pieds du héros, en px réf depuis le haut de l'écran (B109).
const double heroFeetRefY = 940;

/// Les rangées d'ombre sous les pieds du héros.
const double heroShadowBelowFeet = 4;

/// La hauteur d'une carte en main, avant l'échelle de l'écran.
const double _handCardHeight = 196;

/// Le facteur de taille d'une carte en main, avant le repos (§5.11).
const double _handCardShare = 0.88;

/// L'échelle du plateau : `s`, la taille logique d'un pixel d'art, et `crisp`,
/// vrai quand `s · dpr` est entier.
class BoardUnit {
  final double s;
  final bool crisp;

  const BoardUnit({required this.s, required this.crisp});

  /// `s` pour un écran de taille logique [screen] et de rapport [devicePixelRatio].
  ///
  /// La cible est `t`, les pixels physiques par pixel d'art. Quand l'entier
  /// `n` le plus proche de `t` est à 10 % de lui et que l'ombre du héros, posée
  /// à `n`, reste au-dessus de la main au repos, l'échelle physique est `n`,
  /// nette ; sinon c'est `t`, lissée.
  factory BoardUnit.of(Size screen, double devicePixelRatio) {
    final t = screen.height * devicePixelRatio / 1080;
    final n = t.round();
    if (n >= 1 && (t - n).abs() <= boardSnapTolerance * n + boardSnapEpsilon) {
      final restingCardHeight = _handCardHeight *
          handScaleFor(screen.height) *
          _handCardShare *
          restingHandScale;
      final shadowBottom =
          (heroFeetRefY + heroShadowBelowFeet) * n / devicePixelRatio;
      if (shadowBottom <= screen.height - restingCardHeight / 2) {
        return BoardUnit(s: n / devicePixelRatio, crisp: true);
      }
    }
    return BoardUnit(s: t / devicePixelRatio, crisp: false);
  }

  /// Vrai si l'échelle physique [physicalScale] est entière à
  /// [boardSnapEpsilon] près, et d'au moins 1.
  static bool crispAt(double physicalScale) {
    final rounded = physicalScale.roundToDouble();
    return (physicalScale - rounded).abs() <= boardSnapEpsilon && rounded >= 1;
  }

  /// Le point de référence [ref] à l'écran : `(W/2 + (x − 960)·s, y·s)`, chaque
  /// coordonnée calée sur le pixel physique.
  Offset toScreen(
    Offset ref, {
    required double screenWidth,
    required double devicePixelRatio,
  }) {
    double snap(double v) => (v * devicePixelRatio).roundToDouble() / devicePixelRatio;
    return Offset(
      snap(screenWidth / 2 + (ref.dx - 960) * s),
      snap(ref.dy * s),
    );
  }
}
