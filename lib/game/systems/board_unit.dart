import 'dart:ui';

import 'hand_geometry.dart';

// L'unité du plateau, en règles pures : la taille logique d'un pixel d'art et
// la netteté de son dessin (spec P-05 vague 3 bis, §5.1).

/// La tolérance de l'arrondi à l'entier le plus proche (B90) : 10 % de `n`.
const double boardSnapTolerance = 0.10;

/// L'erreur de flottant admise sur cette tolérance.
const double boardSnapEpsilon = 1e-9;

/// L'entier `n ≥ 1` le plus proche de [t] quand il en est à 10 % près (B90),
/// `null` sinon.
int? nearestCrispScale(double t) {
  final n = t.round();
  if (n >= 1 && (t - n).abs() <= boardSnapTolerance * n + boardSnapEpsilon) {
    return n;
  }
  return null;
}

/// Les pieds du héros, en px réf depuis le haut de l'écran (B109).
const double heroFeetRefY = 940;

/// Les rangées d'ombre sous les pieds du héros.
const double heroShadowBelowFeet = 4;

/// L'échelle du plateau : `s`, la taille logique d'un pixel d'art, `crisp`,
/// vrai quand `s · dpr` est entier, et le rapport de pixels `devicePixelRatio`
/// sur lequel `s` a été calculé.
class BoardUnit {
  final double s;
  final bool crisp;
  final double devicePixelRatio;

  const BoardUnit({
    required this.s,
    required this.crisp,
    required this.devicePixelRatio,
  });

  /// La marge que l'ombre du héros garde au-dessus du bord bas, sur un jeu de
  /// hauteur [logicalHeight] : le quart d'une carte en main, ce que la main au
  /// repos dépassait du bord à 0,5 (B109). Elle ne suit pas [restingHandScale] :
  /// la main au repos agrandie passe devant les pieds du héros plutôt que de
  /// lisser le plateau (30/11).
  static double heroShadowClearance(double logicalHeight) =>
      handCardHeight * handCardScaleFor(logicalHeight) / 4;

  /// `s` pour un écran de taille logique [screen] et de rapport [devicePixelRatio].
  ///
  /// La cible est `t`, les pixels physiques par pixel d'art. Quand l'entier
  /// `n` le plus proche de `t` est à 10 % de lui et que l'ombre du héros, posée
  /// à `n`, garde sa marge [heroShadowClearance] au-dessus du bord bas,
  /// l'échelle physique est `n`, nette ; sinon c'est `t`, lissée.
  factory BoardUnit.of(Size screen, double devicePixelRatio) {
    final t = screen.height * devicePixelRatio / 1080;
    final n = nearestCrispScale(t);
    if (n != null) {
      final shadowBottom =
          (heroFeetRefY + heroShadowBelowFeet) * n / devicePixelRatio;
      if (shadowBottom <= screen.height - heroShadowClearance(screen.height)) {
        return BoardUnit(
            s: n / devicePixelRatio,
            crisp: true,
            devicePixelRatio: devicePixelRatio);
      }
    }
    return BoardUnit(
        s: t / devicePixelRatio,
        crisp: false,
        devicePixelRatio: devicePixelRatio);
  }

  /// Vrai si l'échelle physique [physicalScale] est entière à
  /// [boardSnapEpsilon] près, et d'au moins 1.
  static bool crispAt(double physicalScale) {
    final rounded = physicalScale.roundToDouble();
    return (physicalScale - rounded).abs() <= boardSnapEpsilon && rounded >= 1;
  }

  /// Le point de référence [ref] à l'écran : `(W/2 + (x − 960)·s, y·s)`, chaque
  /// coordonnée calée sur le pixel physique.
  Offset toScreen(Offset ref, {required double screenWidth}) {
    double snap(double v) => (v * devicePixelRatio).roundToDouble() / devicePixelRatio;
    return Offset(
      snap(screenWidth / 2 + (ref.dx - 960) * s),
      snap(ref.dy * s),
    );
  }

  /// Le point de référence que [toScreen] pose en [screen].
  Offset toReference(Offset screen, {required double screenWidth}) =>
      Offset(960 + (screen.dx - screenWidth / 2) / s, screen.dy / s);
}
