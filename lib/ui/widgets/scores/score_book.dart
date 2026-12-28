import 'dart:math' show min, pi;

import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import 'book_style.dart';

/// Le livre des scores (biomes, vague 6, W37) : deux pages côte à côte, ou l'une
/// sur l'autre dans une fenêtre en hauteur, au choix qui les montre le plus
/// grandes. Il tient toujours entier dans la fenêtre. [opening] va de 0, le
/// livre fermé au milieu de l'écran, à 1, la couverture tournée sur la tranche.
class ScoreBook extends StatelessWidget {
  final double opening;
  final Widget cover;

  /// La page au dos de la couverture, puis celle qu'elle couvrait.
  final Widget firstPage;
  final Widget secondPage;

  const ScoreBook({
    super.key,
    required this.opening,
    required this.cover,
    required this.firstPage,
    required this.secondPage,
  });

  /// Ce qui reste libre autour du livre.
  static const double _margin = 2 * bookUnit;

  /// La distance de l'œil au livre, qui donne sa perspective à la couverture.
  static const double _eye = 240 * bookUnit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = constraints.biggest;
        double scaleOf(Size canvas) => min(
              window.width / canvas.width,
              window.height / canvas.height,
            );
        final wide = _canvasOf(Axis.horizontal);
        final tall = _canvasOf(Axis.vertical);
        final axis =
            scaleOf(wide) >= scaleOf(tall) ? Axis.horizontal : Axis.vertical;
        return FittedBox(
          child: SizedBox.fromSize(
            size: axis == Axis.horizontal ? wide : tall,
            child: Padding(
              padding: const EdgeInsets.all(_margin),
              child: _book(axis),
            ),
          ),
        );
      },
    );
  }

  static Size _canvasOf(Axis axis) => Size(
        bookPageSize.width * (axis == Axis.horizontal ? 2 : 1) + 2 * _margin,
        bookPageSize.height * (axis == Axis.vertical ? 2 : 1) + 2 * _margin,
      );

  Widget _book(Axis axis) {
    final isWide = axis == Axis.horizontal;
    final closed = 1 - opening;
    final showsCover = opening < 0.5;
    final spine = isWide ? Alignment.centerLeft : Alignment.topCenter;
    final facing = isWide ? Alignment.centerRight : Alignment.bottomCenter;
    Matrix4 turn(double angle) =>
        isWide ? Matrix4.rotationY(angle) : Matrix4.rotationX(-angle);
    return Transform.translate(
      offset: isWide
          ? Offset(-bookPageSize.width / 2 * closed, 0)
          : Offset(0, -bookPageSize.height / 2 * closed),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Align(
              alignment: facing,
              child: _Sheet(spine: spine, castsShadow: true, child: secondPage),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: facing,
              child: Transform(
                alignment: spine,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 1 / _eye)
                  ..multiply(turn(pi * opening)),
                child: showsCover
                    ? SizedBox.fromSize(size: bookPageSize, child: cover)
                    : Transform(
                        alignment: Alignment.center,
                        transform: turn(pi),
                        child: _Sheet(
                          spine: facing,
                          castsShadow: false,
                          child: firstPage,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Une page de papier : l'ombre du pli du côté de la tranche [spine], le bord
/// des pages de dessous et la reliure de l'autre.
class _Sheet extends StatelessWidget {
  final Alignment spine;
  final bool castsShadow;
  final Widget child;

  const _Sheet({
    required this.spine,
    required this.castsShadow,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final right = spine.x > 0 ? -1.0 : 1.0;
    final down = spine.y > 0 ? -1.0 : 1.0;
    BoxShadow edge(double offset, Color color) => BoxShadow(
          color: color,
          offset: Offset(right * offset, down * offset) * bookUnit,
        );
    return Container(
      width: bookPageSize.width,
      height: bookPageSize.height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [BookColors.paperLight, BookColors.paperDark],
        ),
        boxShadow: [
          if (castsShadow)
            BoxShadow(
              color: BookColors.castShadow,
              offset: const Offset(1.2, 1.4) * bookUnit,
              blurRadius: 2.4 * bookUnit,
            ),
          edge(0.75, BookColors.binding),
          edge(0.5, BookColors.lowerPage),
          edge(0.25, BookColors.underPage),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        gradient: LinearGradient(
          begin: spine,
          end: -spine,
          colors: [
            BookColors.spineShade,
            BookColors.spineShade.withValues(alpha: 0),
          ],
          stops: const [0, 0.07],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(3.1, 2.4, 3.1, 2) * bookUnit,
      child: child,
    );
  }
}

/// La couverture de cuir : le nom du jeu, puis [heroName].
class ScoreBookCover extends StatelessWidget {
  final String heroName;

  const ScoreBookCover({super.key, required this.heroName});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.2, -0.3),
          radius: 0.95,
          colors: [
            BookColors.leatherLight,
            BookColors.leather,
            BookColors.leatherDark,
          ],
          stops: [0, 0.7, 1],
        ),
      ),
      child: _border(
        1.1,
        BookColors.leatherDark,
        _border(
          0.2,
          BookColors.gold,
          _border(
            0.4,
            BookColors.leatherDark,
            _border(0.15, BookColors.gold, _title(context)),
          ),
        ),
      ),
    );
  }

  static Widget _border(double width, Color color, Widget child) => Container(
        decoration: BoxDecoration(
          border: Border.all(color: color, width: width * bookUnit),
        ),
        child: child,
      );

  Widget _title(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 2 * bookUnit),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.4),
              Colors.black.withValues(alpha: 0),
            ],
            stops: const [0, 0.07],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppLocalizations.of(context)!.appTitle,
                style: BookText.display(5.2, color: BookColors.goldText)
                    .copyWith(
                  shadows: const [
                    Shadow(
                      color: Color(0xFF1A0805),
                      offset: Offset(0, 0.3 * bookUnit),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 16 * bookUnit,
              height: 0.3 * bookUnit,
              margin: const EdgeInsets.symmetric(vertical: bookUnit),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    BookColors.gold.withValues(alpha: 0),
                    BookColors.gold,
                    BookColors.gold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                heroName,
                style: BookText.heading(2.1, color: BookColors.goldText),
              ),
            ),
          ],
        ),
      );
}
