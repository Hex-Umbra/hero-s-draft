import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../game/systems/decor_fit.dart';
import '../../../game/systems/score_price_moment.dart';
import '../../../models/data/hero_data.dart';
import '../../../models/data/location_data.dart';
import '../../../models/data/taken_hero.dart';
import '../hero_selection/hero_portrait.dart';
import 'book_style.dart';
import 'decor_picture.dart';
import 'score_price.dart';

/// Ce qui se voit derrière le livre des scores et la suite (biomes, vague 6,
/// W37 ; vague 7, M176) : le lieu de la finale, ses statues dans l'ordre de la
/// run, et le héros, debout, puis pris par les fils. Une fenêtre qui ne montre
/// qu'une part du décor suit le héros.
class ScoreScene extends StatelessWidget {
  final LocationAssets? location;
  final List<String> order;
  final HeroData hero;

  /// Le héros pris ; nul si sa classe n'a pas d'héritier.
  final TakenHero? taken;
  final ValueListenable<ScorePriceMoment> moment;

  const ScoreScene({
    super.key,
    required this.location,
    required this.order,
    required this.hero,
    required this.taken,
    required this.moment,
  });

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = constraints.biggest;
        final scale =
            decorFitFor(screen: window, devicePixelRatio: pixelRatio).scale;
        return ClipRect(
          child: ColoredBox(
            color: BookColors.voidLight,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: decorWidth * scale,
                  height: decorHeight * scale,
                  child: ValueListenableBuilder(
                    valueListenable: moment,
                    builder: (context, now, world) => Transform.translate(
                      offset: _cornerAt(now, window, scale, pixelRatio),
                      child: world,
                    ),
                    child: _world(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Le coin haut gauche du décor dans la fenêtre, sur un pixel physique.
  static Offset _cornerAt(
    ScorePriceMoment now,
    Size window,
    double scale,
    double pixelRatio,
  ) {
    final corner = window.center(Offset.zero) -
        (now.viewCenter(window / scale) - now.shake) * scale;
    double snapped(double value) =>
        (value * pixelRatio).roundToDouble() / pixelRatio;
    return Offset(snapped(corner.dx), snapped(corner.dy));
  }

  Widget _world() {
    final location = this.location;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (location != null)
          RepaintBoundary(
            child: FittedBox(
              child: DecorPicture(
                location: location,
                order: order,
                filterQuality: FilterQuality.none,
              ),
            ),
          ),
        SpriteImage(
          asset: hero.menuSprite,
          builder: (context, image) => switch (taken) {
            null => _hero(image, null),
            final taken => SpriteImage(
                asset: taken.path,
                waiting: _hero(image, null),
                builder: (context, pale) => _hero(image, (taken, pale)),
              ),
          },
        ),
      ],
    );
  }

  Widget _hero(ui.Image image, (TakenHero, ui.Image)? taken) =>
      RepaintBoundary(
        child: CustomPaint(
          painter: ScorePricePainter(moment: moment, hero: image, taken: taken),
        ),
      );
}
