import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Une bande d'encre au bord haut de sa place, son bord déchiré en bas, en
/// pixels de [pixel] (biomes, vague 6, M129).
class InkBandPainter extends CustomPainter {
  const InkBandPainter({required this.pixel, required this.seed});

  final double pixel;
  final int seed;

  /// L'épaisseur de la bande, traits compris.
  static const int rows = 40;

  static const int _least = 27;
  static const int _most = 35;
  static const Color _ink = Color(0xFF0B0C13);
  static const Color _worn = Color(0xFF2D3244);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed);
    final columns = (size.width / pixel).ceil();
    final ink = Paint()
      ..color = _ink
      ..isAntiAlias = false;
    final worn = Paint()
      ..color = _worn
      ..isAntiAlias = false;
    void run(int left, int top, int width, int height, Paint paint) =>
        canvas.drawRect(
          Rect.fromLTWH(
            left * pixel,
            top * pixel,
            width * pixel,
            height * pixel,
          ),
          paint,
        );

    run(0, 0, columns, _least, ink);
    var depth = (_least + _most) ~/ 2;
    for (var x = 0; x < columns;) {
      final width = 1 + random.nextInt(6);
      run(x, _least, width, depth - _least, ink);
      x += width;
      depth = (depth + random.nextInt(3) - 1).clamp(_least, _most);
    }
    // Les coups de pinceau : des traits d'encre qui dépassent, d'autres où le
    // papier l'a mal bue.
    for (var x = 0; x < columns; x += 24) {
      run(
        x + random.nextInt(24),
        _least + 3 + random.nextInt(rows - _least - 3),
        16 + random.nextInt(60),
        1,
        ink,
      );
      if (random.nextBool()) {
        run(
          x + random.nextInt(24),
          _least - 5 + random.nextInt(6),
          4 + random.nextInt(20),
          1,
          worn,
        );
      }
    }
  }

  @override
  bool shouldRepaint(InkBandPainter old) =>
      old.pixel != pixel || old.seed != seed;
}
