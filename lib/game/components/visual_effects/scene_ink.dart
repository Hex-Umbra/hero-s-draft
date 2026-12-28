import 'dart:ui';

import 'package:flame/rendering.dart';

import '../../../models/data/enemy_scenes.dart';

/// Passe ce qu'il décore en deux tons, celui de [ink] (biomes, vague 6, W32) ;
/// sans ton, il ne change rien. Les demi-transparences, une ombre au sol,
/// disparaissent.
class SceneInkDecorator extends Decorator {
  SceneInk? ink;

  static const Color _night = Color.fromARGB(255, 22, 24, 38);
  static const Color _dusk = Color.fromARGB(255, 58, 48, 96);

  @override
  void apply(void Function(Canvas) draw, Canvas canvas) {
    final ink = this.ink;
    if (ink == null) {
      draw(canvas);
      return;
    }
    final (:split, :tones) = _filters[ink]!;
    canvas
      ..saveLayer(null, Paint()..colorFilter = tones)
      ..saveLayer(null, Paint()..colorFilter = split);
    draw(canvas);
    canvas
      ..restore()
      ..restore();
  }

  static final Map<SceneInk, ({ColorFilter split, ColorFilter tones})>
      _filters = {
    SceneInk.impact: _filter(from: 78, light: _night, dark: _dusk),
    SceneInk.eye: _filter(from: 78, light: _night, dark: _dusk),
    SceneInk.flash:
        _filter(from: 79, light: const Color(0xFFFFFFFF), dark: _night),
  };

  /// Une matrice seule ne sature qu'à 0 et 255 : la première sépare le blanc du
  /// noir à la luminance [from], la seconde leur donne leurs tons.
  static ({ColorFilter split, ColorFilter tones}) _filter({
    required int from,
    required Color light,
    required Color dark,
  }) {
    final luma = [
      0.299 * 255, 0.587 * 255, 0.114 * 255, 0.0, -255 * (from - 0.5), //
    ];
    List<double> tone(double light, double dark) =>
        [light - dark, 0, 0, 0, dark * 255];
    return (
      split: ColorFilter.matrix([
        ...luma, ...luma, ...luma, //
        0, 0, 0, 255, -255 * 250, //
      ]),
      tones: ColorFilter.matrix([
        ...tone(light.r, dark.r),
        ...tone(light.g, dark.g),
        ...tone(light.b, dark.b),
        0, 0, 0, 1, 0, //
      ]),
    );
  }
}
