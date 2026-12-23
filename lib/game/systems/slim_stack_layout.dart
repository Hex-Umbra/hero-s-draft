import 'dart:ui';

import 'hud_layout.dart';
import 'ornament_layout.dart';

/// Ce que partagent les piles à barre fine, celle d'un os (`BoneLayout`) et
/// celle d'un membre (`PartLayout`) : la barre, en bas, la ligne des statuts, en
/// haut. En px réf de HUD, la couronne en (0, 0).
abstract class SlimStackLayout implements CrestLayout {
  const SlimStackLayout();

  /// La barre, en mesures de la page (biomes, vague 2, C32).
  static const Size barSize = Size(8.6 * hudCqw, 1.35 * hudCqw);

  /// L'écart entre la couronne et la barre, et celui de deux lignes.
  static const double aboveCrown = 0.4 * hudCqw;
  static const double rowGap = 0.35 * hudCqw;

  /// Le haut de la pile sans ses statuts.
  double get top;

  double get _statusY => top - rowGap - statusPitch / 2;

  @override
  Rect get bar => Rect.fromLTWH(
        -barSize.width / 2,
        -aboveCrown - barSize.height,
        barSize.width,
        barSize.height,
      );

  @override
  List<Offset> iconCenters(int count) => centered(count, _statusY);

  /// Au sommet de la pile, sur la ligne des statuts.
  @override
  Rect law(double textWidth) =>
      lawRect(textWidth, top: _statusY - statusPitch / 2 - lawRoom);

  @override
  double? get statusValueRight => null;

  @override
  Rect get morePill => Rect.fromLTWH(
        iconCenters(shownStatusCount).last.dx + morePillOffset.dx,
        _statusY + morePillOffset.dy - morePillSize.height / 2,
        morePillSize.width,
        morePillSize.height,
      );

  /// Le panneau des statuts cachés, centré, son haut en [drawerTop].
  @override
  Rect drawer(int hiddenCount) {
    final width = statusPitch * hiddenCount + drawerPadding;
    return Rect.fromLTWH(-width / 2, drawerTop, width, drawerHeight);
  }

  /// Au-dessus de la ligne des statuts, pour ne rien couvrir de la pile.
  double get drawerTop => _statusY - statusPitch / 2 - drawerHeight;

  @override
  List<Offset> drawerIconCenters(int hiddenCount) =>
      centered(hiddenCount, drawer(hiddenCount).top + drawerIconBelowTop);

  /// Les centres de [count] icônes au pas des statuts, centrées, à la hauteur
  /// [y].
  static List<Offset> centered(int count, double y) => [
        for (var i = 0; i < count; i++)
          Offset((i - (count - 1) / 2) * statusPitch, y),
      ];
}
