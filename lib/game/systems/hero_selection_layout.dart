import 'dart:math' show min;
import 'dart:ui';

import 'board_unit.dart' show nearestCrispScale;
import 'sprite_metrics.dart' show spriteGroundMargin;

// La sélection du héros en règles pures : la scène de référence, son facteur,
// le seuil des trois colonnes, l'échelle et la place du portrait (spec P-05
// vague 4 bis, A1, A2, §4.2, §5 ; B154, B158).

/// La scène de référence, sous l'en-tête (A1).
const double heroSceneWidth = 1920;
const double heroSceneHeight = 1024;

/// Le facteur sous lequel la scène cède la place à la disposition étroite (B154).
const double threeColumnsMinScale = 0.6;

/// Les pieds du héros dans la scène : la fiche en (298, 20), le centre de son
/// ombre en (175, 603) de la fiche (B158).
const Offset heroPortraitFeet = Offset(473, 623);

/// `k`, le facteur unique de la scène dans un corps de taille logique [body] (A1).
double heroSceneScale(Size body) =>
    min(body.width / heroSceneWidth, body.height / heroSceneHeight);

/// Trois colonnes tant que `k ≥ 0,6` (A2, B154).
bool showsThreeColumns(double k) => k >= threeColumnsMinScale;

/// L'échelle du portrait : [physical] pixels physiques par pixel d'art, nette
/// (dessinée sans lissage) quand [crisp].
class PortraitScale {
  final double physical;
  final bool crisp;

  const PortraitScale({required this.physical, required this.crisp});
}

/// La règle de B105, que B158 étend au portrait : l'entier `n ≥ 1` le plus
/// proche de [t] quand il en est à 10 % près, net ; [t], lissé, sinon.
PortraitScale portraitScaleAt(double t) {
  final n = nearestCrispScale(t);
  return n == null
      ? PortraitScale(physical: t, crisp: false)
      : PortraitScale(physical: n.toDouble(), crisp: true);
}

/// Dans la scène : un pixel d'art par pixel de scène, `t = k × dpr` (§4.2).
PortraitScale widePortraitScale(double k, double dpr) => portraitScaleAt(k * dpr);

/// En disposition étroite, sans `k` (§5) : `s = min(1, zone / largeur)`,
/// `t = s × dpr` ; net seulement si le sprite à `n` tient dans [zone].
PortraitScale narrowPortraitScale({
  required double zone,
  required int spriteWidth,
  required double dpr,
}) {
  final t = min(1.0, zone / spriteWidth) * dpr;
  final snapped = portraitScaleAt(t);
  if (snapped.crisp && snapped.physical / dpr * spriteWidth <= zone) {
    return snapped;
  }
  return PortraitScale(physical: t, crisp: false);
}

/// Les pieds d'un sprite de [width] × [height], depuis ses seules dimensions :
/// la convention du combat (`SpriteMetrics.fromRgba`, B94).
({int x, int y}) portraitFeet(int width, int height) =>
    (x: width ~/ 2, y: height - spriteGroundMargin);

/// [v] calé sur le pixel physique, [toPhysical] pixels physiques par unité.
double snapToPhysical(double v, double toPhysical) =>
    (v * toPhysical).roundToDouble() / toPhysical;

/// La place du portrait dans la scène : ses pieds sur [feetAt], son coin calé
/// sur le pixel physique, à l'échelle [scale] (B158).
Rect portraitRect({
  required int spriteWidth,
  required int spriteHeight,
  required PortraitScale scale,
  required double k,
  required double dpr,
  Offset feetAt = heroPortraitFeet,
}) {
  final toPhysical = k * dpr;
  final unit = scale.physical / toPhysical;
  final feet = portraitFeet(spriteWidth, spriteHeight);
  return Rect.fromLTWH(
    snapToPhysical(feetAt.dx - feet.x * unit, toPhysical),
    snapToPhysical(feetAt.dy - feet.y * unit, toPhysical),
    spriteWidth * unit,
    spriteHeight * unit,
  );
}
