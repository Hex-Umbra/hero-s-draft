import 'dart:ui';

import '../../systems/spade_glyph.dart';

/// La marque du Fossoyeur sur une carte (biomes, vague 2, C30, C46) : orange,
/// la carte partira ; grise, son porteur ne jouera pas, elle restera.
enum BuryMark {
  live(Color(0xFFF0B45C), Color(0xFF201407)),
  dull(Color(0xFF9C9CA3), Color(0xFF1B1B1F));

  const BuryMark(this._disc, this._spade);

  final Color _disc;
  final Color _spade;

  // En parts de la largeur de la carte, comme la page les mesure : le disque,
  // sa pelle, la hauteur de son centre et son halo.
  static const double _diameter = 2.5 / 8.4;
  static const double _spadeSide = 1.7 / 8.4;
  static const double _centerY = -0.25 / 8.4;
  static const double _glow = 0.6 / 8.4;

  /// Peint la marque au milieu du bord haut d'une carte large de [cardWidth].
  void paint(Canvas canvas, double cardWidth, {double opacity = 1}) {
    if (opacity <= 0) return;
    final center = Offset(cardWidth / 2, _centerY * cardWidth);
    final radius = _diameter * cardWidth / 2;
    final disc = _disc.withValues(alpha: opacity);
    if (this == live) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = disc
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, _glow * cardWidth),
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = disc);
    SpadeGlyph.paint(
      canvas,
      center,
      _spadeSide * cardWidth,
      _spade.withValues(alpha: opacity),
    );
  }
}
