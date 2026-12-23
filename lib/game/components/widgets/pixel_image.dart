import 'dart:ui';

/// Une image de pixel art qui se dessine nette à toute échelle et sous tout
/// angle : agrandie d'abord d'un facteur entier, sans lissage, puis réduite ou
/// tournée avec.
class PixelImage {
  PixelImage(Image source, {required int factor})
      : _image = _enlarge(source, factor);

  final Image _image;

  static Image _enlarge(Image source, int factor) {
    final width = source.width * factor;
    final height = source.height * factor;
    final recorder = PictureRecorder();
    Canvas(recorder).drawImageRect(
      source,
      Offset.zero & Size(source.width.toDouble(), source.height.toDouble()),
      Offset.zero & Size(width.toDouble(), height.toDouble()),
      Paint()..filterQuality = FilterQuality.none,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    return image;
  }

  void paint(Canvas canvas, Rect rect) => canvas.drawImageRect(
        _image,
        Offset.zero & Size(_image.width.toDouble(), _image.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.medium,
      );

  void dispose() => _image.dispose();
}
