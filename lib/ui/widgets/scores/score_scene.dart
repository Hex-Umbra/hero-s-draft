import 'package:material_ui/material_ui.dart';

import '../../../game/systems/decor_fit.dart';
import '../../../models/data/hero_data.dart';
import '../../../models/data/location_data.dart';
import '../hero_selection/hero_portrait.dart';
import 'book_style.dart';
import 'decor_picture.dart';

/// Ce qui se voit derrière le livre des scores (biomes, vague 6, W37) : le lieu
/// de la finale, ses statues dans l'ordre de la run, et le héros debout.
class ScoreScene extends StatelessWidget {
  final LocationAssets? location;
  final List<String> order;
  final HeroData hero;

  const ScoreScene({
    super.key,
    required this.location,
    required this.order,
    required this.hero,
  });

  /// La place du héros dans le décor, en pixels de décor.
  static const double _heroCenter = 490 / 3;
  static const double _heroFeet = 970 / 3;
  static const double _heroHeight = 692 / 3;
  static const double _shadowTop = 927 / 3;
  static const double _shadowHeight = 34 / 3;
  static const double _shadowShare = 0.92;

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final location = this.location;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = decorFitFor(
          screen: constraints.biggest,
          devicePixelRatio: pixelRatio,
        );
        return ClipRect(
          child: ColoredBox(
            color: BookColors.voidLight,
            child: Stack(
              children: [
                Positioned(
                  left: fit.left,
                  top: fit.top,
                  width: decorWidth * fit.scale,
                  height: decorHeight * fit.scale,
                  child: FittedBox(
                    child: SizedBox(
                      width: decorWidth,
                      height: decorHeight,
                      child: Stack(
                        children: [
                          if (location != null)
                            DecorPicture(
                              location: location,
                              order: order,
                              filterQuality: FilterQuality.none,
                            ),
                          Positioned.fill(child: _hero()),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _hero() => SpriteImage(
        asset: hero.menuSprite,
        builder: (context, image) {
          final width = _heroHeight * image.width / image.height;
          return Stack(
            children: [
              Positioned(
                left: _heroCenter - width * _shadowShare / 2,
                top: _shadowTop,
                width: width * _shadowShare,
                height: _shadowHeight,
                child: const DecoratedBox(
                  decoration: ShapeDecoration(
                    color: BookColors.groundShadow,
                    shape: OvalBorder(),
                  ),
                ),
              ),
              Positioned(
                left: _heroCenter - width / 2,
                top: _heroFeet - _heroHeight,
                width: width,
                height: _heroHeight,
                child: RawImage(
                  image: image,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ],
          );
        },
      );
}
