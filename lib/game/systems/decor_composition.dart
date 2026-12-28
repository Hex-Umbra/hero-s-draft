import 'dart:ui';

import '../../models/data/decor_layers.dart';
import 'decor_fit.dart';

/// Un décor par calques composé en une seule image (biomes, vague 6, W6) : le
/// fond [base], puis [pieces] dans leur ordre. [load] lit une image par son
/// chemin et garde la main sur elle. L'image rendue est à l'appelant, qui la
/// libère.
Future<Image> composeDecor({
  required String base,
  required List<DecorPiece> pieces,
  required Future<Image> Function(String path) load,
}) async {
  final [background, ...layers] = await Future.wait([
    load(base),
    for (final piece in pieces) load(piece.path),
  ]);
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;
  canvas.drawImage(background, Offset.zero, paint);
  for (final (i, image) in layers.indexed) {
    final frame = pieces[i].frame;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(
        frame.left.toDouble(),
        frame.top.toDouble(),
        frame.width.toDouble(),
        frame.height.toDouble(),
      ),
      paint,
    );
  }
  final picture = recorder.endRecording();
  final image =
      await picture.toImage(decorWidth.toInt(), decorHeight.toInt());
  picture.dispose();
  return image;
}
