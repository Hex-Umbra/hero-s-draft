import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';

/// Le livre des scores (biomes, vague 6, W37) se dessine en unités d'un écran de
/// 1920 × 1080, puis s'ajuste entier à la fenêtre : [bookUnit] en est le
/// centième de largeur, la mesure de sa maquette.
const double bookUnit = 19.2;

/// Une page du livre, la même à gauche et à droite.
const Size bookPageSize = Size(46 * bookUnit, 51.2 * bookUnit);

/// Le cuir, le papier, l'encre et l'or du livre.
abstract final class BookColors {
  static const Color ink = Color(0xFF2D1F14);
  static const Color handInk = Color(0xFF4A3424);
  static const Color redInk = Color(0xFF6E1A10);
  static const Color action = Color(0xFF8A2A1E);
  static const Color dots = Color(0xFF7A6448);
  static const Color rule = Color(0x59503214);

  static const Color paperLight = Color(0xFFF2E8CF);
  static const Color paperDark = Color(0xFFE2D1AB);
  static const Color tornPaper = Color(0xFFDCC9A0);
  static const Color underPage = Color(0xFFD6C39B);
  static const Color lowerPage = Color(0xFFC7B288);
  static const Color binding = Color(0xFF3A2216);
  static const Color spineShade = Color(0x473C2814);

  static const Color leatherLight = Color(0xFF6B2A1C);
  static const Color leather = Color(0xFF3E1610);
  static const Color leatherDark = Color(0xFF2A0E0A);
  static const Color gold = Color(0xFFB98D45);
  static const Color goldText = Color(0xFFE9C983);

  static const Color photoEdge = Color(0xFF3A2A1C);
  static const Color photoMat = Color(0xFFE9DCBC);

  static const Color voidLight = AppColors.voidWhite;
  static final Color castShadow = AppColors.nightInk.withValues(alpha: 0.45);
  static final Color groundShadow = AppColors.nightInk.withValues(alpha: 0.4);
}

/// Les écritures du livre, en centièmes de largeur d'écran.
abstract final class BookText {
  static TextStyle body(double size) =>
      _style(size, BookColors.ink, AppFonts.book, height: 1.2);

  static TextStyle heading(double size, {Color color = BookColors.redInk}) =>
      _style(size, color, AppFonts.bookCaps);

  static TextStyle hand(double size, {Color color = BookColors.handInk}) =>
      _style(
        size,
        color,
        AppFonts.hand,
        weight: FontWeight.w700,
        height: 1.1,
      );

  static TextStyle number(double size) =>
      _style(
        size,
        BookColors.redInk,
        AppFonts.figures,
        weight: FontWeight.w600,
      );

  static TextStyle display(double size, {Color color = BookColors.redInk}) =>
      _style(size, color, AppFonts.gothic, weight: FontWeight.w800);

  static TextStyle _style(
    double size,
    Color color,
    String? family, {
    FontWeight weight = FontWeight.w400,
    double height = 1,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size * bookUnit,
        height: height,
        color: color,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
