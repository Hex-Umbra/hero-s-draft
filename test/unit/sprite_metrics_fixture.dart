import 'dart:typed_data';
import 'dart:ui';

import 'package:roguelike_card_game/game/systems/sprite_metrics.dart';

/// Les métriques d'un canevas transparent de [width] × [height] dont le
/// rectangle [opaque] est à alpha 255.
SpriteMetrics testMetrics({
  int width = 20,
  int height = 30,
  Rect opaque = const Rect.fromLTRB(4, 6, 16, 18),
}) {
  final bytes = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (opaque.contains(Offset(x + 0.5, y + 0.5))) {
        bytes[(y * width + x) * 4 + 3] = 255;
      }
    }
  }
  return SpriteMetrics.fromRgba(bytes, width, height);
}
