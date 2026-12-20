import 'dart:ui';

import 'hud_layout.dart';
import 'ornament_layout.dart';

/// L'écart entre deux os côte à côte, d'axe en axe, et la part de la hauteur de
/// l'écran où ils posent leur bas (biomes, vague 2, C32), en mesures de la page.
const double bonePitch = 10.4 * hudCqw;
const double boneBottomShare = 0.482;

/// La part de la largeur de l'écran qu'une rangée d'os peut prendre : sur un
/// écran étroit, os, écart et pile se réduisent ensemble pour y tenir.
const double _boneRowShare = 0.96;

/// Ce facteur pour [count] os sur un écran large de [screenWidth], à l'unité
/// [u] du HUD.
double boneShrink({
  required int count,
  required double screenWidth,
  required double u,
}) {
  final fit = screenWidth * _boneRowShare / (count * bonePitch * u);
  return fit < 1 ? fit : 1;
}

/// La pile au-dessus d'un os, de bas en haut : sa barre, le sablier s'il le
/// porte, son nom, ses statuts ; brisé, sa seule étiquette. En px réf de HUD,
/// la couronne en (0, 0).
class BoneLayout implements CrestLayout {
  factory BoneLayout({required bool hourglass, required bool broken}) {
    const bar = Rect.fromLTWH(
      -boneBarWidth / 2,
      -_aboveCrown - boneBarHeight,
      boneBarWidth,
      boneBarHeight,
    );
    var bottom = broken ? -_aboveCrown : bar.top - _gap;
    final hourglassY = bottom - hourglassHeight / 2;
    if (hourglass) bottom -= hourglassHeight + _gap;
    return BoneLayout._(
      bar: bar,
      hourglassY: hourglassY,
      nameY: bottom - nameHeight / 2,
      top: bottom - nameHeight,
    );
  }

  const BoneLayout._({
    required this.bar,
    required this.hourglassY,
    required this.nameY,
    required this.top,
  });

  static const double boneBarWidth = 8.6 * hudCqw;
  static const double boneBarHeight = 1.35 * hudCqw;
  static const double nameFontSize = 1.25 * hudCqw;
  static const double namePadding = 0.5 * hudCqw;
  static const double nameHeight = 1.6 * hudCqw;
  static const double nameRadius = 0.3 * hudCqw;
  static const double hourglassFontSize = 1.35 * hudCqw;
  static const double hourglassIconSize = 1.2 * hudCqw;
  static const double hourglassIconGap = 0.3 * hudCqw;
  static const double hourglassPadding = 0.7 * hudCqw;
  static const double hourglassHeight = 2 * hudCqw;
  static const double hourglassRadius = 0.5 * hudCqw;
  static const double hourglassBorder = 0.14 * hudCqw;

  static const double _aboveCrown = 0.4 * hudCqw;
  static const double _gap = 0.35 * hudCqw;

  @override
  final Rect bar;

  /// Les milieux du sablier et du nom, et le haut de la pile sans ses statuts.
  final double hourglassY;
  final double nameY;
  final double top;

  double get _statusY => top - _gap - statusPitch / 2;

  /// Un os n'agit pas : aucune pastille.
  @override
  List<Rect> pips(List<double> valueWidths, Set<int> countPips) => const [];

  @override
  List<Offset> iconCenters(int count) => _centered(count, _statusY);

  @override
  double? get statusValueRight => null;

  @override
  Rect get morePill => Rect.fromLTWH(
        iconCenters(shownStatusCount).last.dx + morePillOffset.dx,
        _statusY + morePillOffset.dy - morePillSize.height / 2,
        morePillSize.width,
        morePillSize.height,
      );

  @override
  Rect supportMark(int index) {
    const outer = supportMarkRadius + barMedallionInk;
    return Rect.fromCircle(
      center: Offset(
        bar.right + championCrownGap + index * (2 * outer + supportMarkGap),
        bar.center.dy,
      ),
      radius: outer,
    );
  }

  /// Au-dessus de la ligne des statuts, pour ne couvrir ni nom ni barre.
  @override
  Rect drawer(int hiddenCount) {
    final width = statusPitch * hiddenCount + drawerPadding;
    return Rect.fromLTWH(
      -width / 2,
      _statusY - statusPitch / 2 - drawerHeight,
      width,
      drawerHeight,
    );
  }

  @override
  List<Offset> drawerIconCenters(int hiddenCount) =>
      _centered(hiddenCount, drawer(hiddenCount).top + drawerIconBelowTop);

  static List<Offset> _centered(int count, double y) => [
        for (var i = 0; i < count; i++)
          Offset((i - (count - 1) / 2) * statusPitch, y),
      ];
}
