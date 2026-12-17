import 'dart:math';
import 'dart:ui';

/// L'encoche d'un seuil de phase sur une barre de PV (bestiaire, vague 6,
/// A15, B188) : deux traits courts sur les bords de la barre, qui laissent
/// lire le texte des PV au milieu, et une pointe sous elle. Dessinée comme
/// `notch` de la maquette (`docs/presentations/2026-12-05_vague_6_questions_p/
/// maquettes_tier3.py`) : crème cerné de nuit. Le plateau la peint dans
/// `CombatHealthBar`, la fiche dans `SheetHealthBar`.
abstract final class PhaseNotch {
  static const Color _ink = Color(0xFF0A080E);
  static const Color _cream = Color(0xFFFFECB3);

  /// Peint l'encoche de chaque fraction de [fractions] sur la barre [bar].
  /// [px] est la taille d'un pixel de la maquette dans le repère du canevas ;
  /// la longueur des traits suit la hauteur de la barre. À moins de
  /// [clearHalfWidth] du milieu, l'encoche tombe sur le texte des PV et ne
  /// garde que sa pointe (vague 10, B309).
  static void paint(
    Canvas canvas,
    Rect bar,
    List<double> fractions,
    double px, {
    double clearHalfWidth = 0,
  }) {
    if (fractions.isEmpty) return;
    final ink = Paint()..color = _ink;
    final cream = Paint()..color = _cream;
    final segment = max(4 * px, 0.22 * bar.height);
    for (final fraction in fractions) {
      final x = bar.left + bar.width * fraction;
      final bare = (x - bar.center.dx).abs() < clearHalfWidth;
      for (final (top, bottom) in [
        if (!bare) ...[
          (bar.top - px, bar.top + segment),
          (bar.bottom - segment, bar.bottom + px),
        ],
      ]) {
        canvas
          ..drawRect(Rect.fromLTRB(x - 2 * px, top, x + 2 * px, bottom), ink)
          ..drawRect(
            Rect.fromLTRB(x - px, top + px, x + px, bottom - px),
            cream,
          );
      }
      final tip = bar.bottom + 2 * px;
      canvas
        ..drawPath(_triangle(x, tip, 7 * px, 9 * px), ink)
        ..drawPath(_triangle(x, tip + 2 * px, 5 * px, 6 * px), cream);
    }
  }

  /// La pointe tournée vers le haut, son sommet en ([x], [top]).
  static Path _triangle(double x, double top, double halfWidth, double height) =>
      Path()
        ..moveTo(x, top)
        ..lineTo(x - halfWidth, top + height)
        ..lineTo(x + halfWidth, top + height)
        ..close();
}
