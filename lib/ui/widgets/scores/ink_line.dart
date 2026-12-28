import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import 'book_style.dart';

/// Une ligne d'encre du livre : un intitulé, sa [note] à la main, des points de
/// conduite, puis sa valeur. Trop longue pour la page, elle rétrécit entière.
class InkLine extends StatelessWidget {
  final String label;
  final String? note;
  final String value;

  /// La taille de l'intitulé, et celle de la valeur.
  final double size;
  final double valueSize;

  const InkLine({
    super.key,
    required this.label,
    this.note,
    required this.value,
    required this.size,
    required this.valueSize,
  });

  static const double _gap = 0.5 * bookUnit;

  /// La plus courte ligne de points.
  static const double _leastDots = 1.5 * bookUnit;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    final labelStyle = BookText.body(size);
    return FittedRow(
      children: [
        Text(label, style: labelStyle),
        if (note != null) ...[
          const SizedBox(width: _gap),
          Text(note, style: BookText.hand(1.8)),
        ],
        const SizedBox(width: _gap),
        Expanded(
          child: CustomPaint(
            painter: const _DotsPainter(),
            // Vide : il ne donne aux points que la hauteur de la ligne et sa
            // ligne de base.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: _leastDots),
              child: Text('', style: labelStyle),
            ),
          ),
        ),
        const SizedBox(width: _gap),
        Text(value, style: BookText.number(valueSize)),
      ],
    );
  }
}

/// Une rangée de textes sur la même ligne de base, large de toute la page ; trop
/// longue pour elle, elle rétrécit entière.
class FittedRow extends StatelessWidget {
  final List<Widget> children;

  const FittedRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: IntrinsicWidth(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: children,
              ),
            ),
          ),
        ),
      );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  static const double _dot = 0.13 * bookUnit;
  static const double _step = 0.32 * bookUnit;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = BookColors.dots;
    final y = size.height * 0.7;
    for (var x = 0.0; x <= max(0, size.width - _dot); x += _step) {
      canvas.drawCircle(Offset(x + _dot / 2, y), _dot / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) => false;
}
