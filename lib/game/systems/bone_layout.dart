import 'dart:ui';

import 'hud_layout.dart';
import 'ornament_layout.dart';
import 'slim_stack_layout.dart';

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
class BoneLayout extends SlimStackLayout {
  factory BoneLayout({required bool hourglass, required bool broken}) {
    const gap = SlimStackLayout.rowGap;
    var bottom = -SlimStackLayout.aboveCrown;
    if (!broken) bottom -= SlimStackLayout.barSize.height + gap;
    final hourglassY = bottom - hourglassHeight / 2;
    if (hourglass) bottom -= hourglassHeight + gap;
    return BoneLayout._(
      hourglassY: hourglassY,
      nameY: bottom - nameHeight / 2,
      top: bottom - nameHeight,
    );
  }

  const BoneLayout._({
    required this.hourglassY,
    required this.nameY,
    required this.top,
  });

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

  /// Les milieux du sablier et du nom, et le haut de la pile sans ses statuts.
  final double hourglassY;
  final double nameY;

  @override
  final double top;

  /// Un os n'agit pas : aucune pastille.
  @override
  List<Rect> pips(List<double> valueWidths, Set<int> countPips) => const [];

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
}
