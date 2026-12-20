import 'package:material_ui/material_ui.dart';

import '../../../game/systems/intent_texts.dart';

/// Une pastille d'intention dessinée, celle du panneau et de la fiche d'un
/// ennemi.
class IntentPipChip extends StatelessWidget {
  final IntentPip pip;

  /// Le liseré de la pastille survolée ; `null` hors du survol.
  final Color? hoverColor;

  const IntentPipChip(this.pip, {super.key, this.hoverColor});

  /// La marge de chaque côté de la pastille, que la fiche retire de l'écart
  /// qui la suit.
  static const double marginX = 6;

  /// La taille des icônes de la pastille.
  static const double _iconSize = 14;

  @override
  Widget build(BuildContext context) {
    final hover = hoverColor;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: marginX, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: pip.color.withAlpha(pip.waiting ? 10 : 20),
        borderRadius: BorderRadius.circular(6),
        border: hover != null
            ? Border.all(color: hover, width: 1.5)
            : Border.all(color: pip.color.withAlpha(60), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pip.glyph case final glyph?)
            CustomPaint(
              size: const Size.square(_iconSize),
              painter: _GlyphPainter(glyph, pip.color),
            )
          else if (pip.icon case final icon?)
            Icon(icon, color: pip.color, size: _iconSize)
          else
            // Sans icône, la pastille de compte garde la hauteur des autres
            // (B267).
            const SizedBox(height: _iconSize),
          if (!pip.isCount) const SizedBox(width: 4),
          Text(
            pip.value,
            style: TextStyle(
              color: pip.color,
              fontSize: 12,
              fontWeight: pip.waiting ? null : FontWeight.bold,
              fontStyle: pip.waiting ? FontStyle.italic : null,
              decoration: pip.struck ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Une icône propre au jeu dans la pastille, à la taille de ses icônes (A29).
class _GlyphPainter extends CustomPainter {
  final GlyphPaint glyph;
  final Color color;

  const _GlyphPainter(this.glyph, this.color);

  @override
  void paint(Canvas canvas, Size size) => glyph(
        canvas,
        size.center(Offset.zero),
        size.shortestSide,
        color,
      );

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
