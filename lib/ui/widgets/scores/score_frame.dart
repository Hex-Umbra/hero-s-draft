import 'package:material_ui/material_ui.dart';

/// Pose [builder] où la maquette de l'écran des scores le met, sur son image de
/// 1920 × 1080 ajustée entière à la fenêtre (biomes, vague 7, M176, M177) : à
/// [left], puis à [top] ou [bottom]. Trop étroite pour lui et le héros côte à
/// côte, la fenêtre le montre en bas, sur [bandShare] de sa hauteur.
class ScoreFrame extends StatelessWidget {
  final double left;
  final double? top;
  final double? bottom;
  final double bandShare;
  final Widget Function(BuildContext context, bool isNarrow) builder;

  const ScoreFrame({
    super.key,
    required this.left,
    this.top,
    this.bottom,
    required this.bandShare,
    required this.builder,
  });

  static const Size _mockup = Size(1920, 1080);

  /// La largeur d'une fenêtre étroite, pour sa hauteur.
  static const double _narrowRatio = 1.2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final window = constraints.biggest;
          if (window.width < window.height * _narrowRatio) {
            return Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: window.width * 0.9,
                height: window.height * bandShare,
                child: FittedBox(child: builder(context, true)),
              ),
            );
          }
          return Center(
            child: FittedBox(
              child: SizedBox.fromSize(
                size: _mockup,
                child: Stack(
                  children: [
                    Positioned(
                      left: left,
                      top: top,
                      bottom: bottom,
                      child: builder(context, false),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}
