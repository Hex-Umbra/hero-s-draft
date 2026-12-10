import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../game/systems/hand_geometry.dart';
import '../../game/systems/hud_layout.dart';
import '../tutorial_engine.dart';
import 'tutorial_scene_painters.dart';

/// Étape 5 — la vue d'ensemble du combat : un schéma de la scène (spec P-05
/// vague 3 bis, §8, B123). L'arc des ennemis, le héros et ses médaillons, la
/// demi-main au bas, l'orbe à gauche, le sceau à droite, les piles et les
/// icônes du haut, aux places de [HudLayout] sur un écran de 1920 × 1080,
/// réduites au cadre de l'illustration.
class TutorialCombatOverviewWidget extends StatelessWidget {
  final TutorialEngine engine;
  const TutorialCombatOverviewWidget({super.key, required this.engine});

  /// L'écran de référence que le schéma réduit.
  static const Size reference = Size(1920, 1080);

  @override
  Widget build(BuildContext context) {
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final heroStats = engine.mockState.heroStats;

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final f = min(
            constraints.maxWidth / reference.width,
            constraints.maxHeight / reference.height,
          );
          final hud = HudLayout.of(reference);

          Widget label(String text, Offset at, {Color color = Colors.white}) {
            return Positioned(
              left: at.dx * f,
              top: at.dy * f,
              child: FractionalTranslation(
                translation: const Offset(-0.5, -0.5),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: color,
                    fontSize: max(9.0, 30 * f),
                    fontWeight: FontWeight.bold,
                    shadows: const [Shadow(color: Colors.black, blurRadius: 3)],
                  ),
                ),
              ),
            );
          }

          return SizedBox(
            width: reference.width * f,
            height: reference.height * f,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _OverviewScenePainter(
                      heroHpRatio: heroStats.maxPv == 0
                          ? 1
                          : heroStats.currentPv / heroStats.maxPv,
                    ),
                  ),
                ),
                label(
                  'Mana',
                  hud.orbCenter - Offset(0, hud.orbRadius + 34),
                  color: Colors.cyanAccent,
                ),
                label(
                  'Signatures',
                  const Offset(960, 880),
                ),
                label(
                  isFrench ? 'Fin de Tour' : 'End Turn',
                  hud.turnCounterCenter - const Offset(0, 46),
                ),
                label(
                  isFrench ? 'Tour 1' : 'Turn 1',
                  hud.turnCounterCenter,
                  color: Colors.grey.shade400,
                ),
                label(
                  isFrench ? 'Votre main, rangée' : 'Your hand, tucked away',
                  const Offset(960, 985),
                ),
                label(
                  isFrench ? 'Votre Héros' : 'Your Hero',
                  const Offset(1330, 700),
                  color: Colors.amber,
                ),
                label(
                  isFrench ? 'Pioche' : 'Draw',
                  hud.drawPileCenter - const Offset(0, 54),
                ),
                label(
                  isFrench ? 'Défausse' : 'Discard',
                  hud.discardPileCenter - const Offset(0, 54),
                ),
                label(
                  isFrench
                      ? 'Les ennemis en arc, chacun avec son intention, sa marque, sa barre et ses statuts'
                      : 'The enemies in an arc, each with its intent, mark, bar and statuses',
                  Offset(reference.width / 2, 56),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Le dessin du schéma, en px réf (1920 × 1080) : la toile est mise à
/// l'échelle une fois, avant tout trait.
class _OverviewScenePainter extends CustomPainter {
  final double heroHpRatio;

  const _OverviewScenePainter({required this.heroHpRatio});

  static const Size _ref = TutorialCombatOverviewWidget.reference;

  /// Les pieds des cinq ennemis : à l'abscisse de la place, sur l'ellipse
  /// haute de l'arc (centre et demi-axes de `arc_layout.dart`).
  static const List<double> _enemyOffsets = [-600, -300, 0, 300, 600];
  static const double _enemyWidth = 150;
  static const double _enemyHeight = 250;

  static Offset _feetOf(double dx) {
    const rx = 760.0;
    const ry = 300.0;
    final depth = sqrt(1 - (dx / rx) * (dx / rx));
    return Offset(960 + dx, 830 - ry * depth);
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _ref.width);
    const SceneBackdropPainter(horizon: 0.5).paint(canvas, _ref);
    final hud = HudLayout.of(_ref);

    for (final dx in _enemyOffsets) {
      _paintEnemy(canvas, _feetOf(dx));
    }
    _paintHero(canvas);
    _paintHand(canvas);
    _paintHud(canvas, hud);
  }

  /// Une silhouette d'ennemi et sa pile : la pastille d'intention, la marque
  /// du tier, la barre de PV.
  void _paintEnemy(Canvas canvas, Offset feet) {
    final box = Rect.fromLTWH(
      feet.dx - _enemyWidth / 2,
      feet.dy - _enemyHeight,
      _enemyWidth,
      _enemyHeight,
    );
    canvas.drawPath(creatureSilhouettePath(box), _fill(enemySilhouetteColor));

    final pip = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(feet.dx, box.top - 62),
        width: 90,
        height: 30,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(pip, _stroke(const Color(0xFFFF7675), 3));
    final mark = Offset(feet.dx, box.top - 38);
    canvas.drawPath(
      Path()
        ..addPolygon([
          mark + const Offset(0, -8),
          mark + const Offset(8, 0),
          mark + const Offset(0, 8),
          mark + const Offset(-8, 0),
        ], true),
      _fill(Colors.amber),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(feet.dx - 80, box.top - 24, 160, 16),
        const Radius.circular(4),
      ),
      _fill(const Color(0xFFD64541)),
    );
  }

  void _paintHero(Canvas canvas) {
    const feet = Offset(960, 950);
    const width = 170.0;
    const height = 330.0;
    final box = Rect.fromLTWH(feet.dx - width / 2, feet.dy - height, width, height);
    canvas.drawPath(heroSilhouettePath(box), _fill(heroSilhouetteColor));

    const barWidth = 240.0;
    final bar = Rect.fromLTWH(feet.dx - barWidth / 2, box.top - 30, barWidth, 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(4)),
      _fill(Colors.black54),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bar.left, bar.top, barWidth * heroHpRatio.clamp(0.0, 1.0), 18),
        const Radius.circular(4),
      ),
      _fill(const Color(0xFF4CAF50)),
    );

    for (final side in [-1.0, 1.0]) {
      final center = Offset(feet.dx + side * 175, 800);
      canvas.drawCircle(center, 38, _fill(const Color(0xFF0C1028)));
      canvas.drawCircle(center, 38, _stroke(const Color(0xFF2196F3), 5));
    }
  }

  /// La demi-main au bas : cinq cartes de la taille du repos, dont le bas
  /// sort de l'écran.
  void _paintHand(Canvas canvas) {
    const cardWidth = handCardWidth * restingHandScale;
    const cardHeight = handCardHeight * restingHandScale;
    for (var i = 0; i < 5; i++) {
      final slot = i - 2;
      canvas.save();
      canvas.translate(960 + slot * 76, 1062 + slot.abs() * 5);
      canvas.rotate(slot * 0.06);
      final card = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: cardWidth,
          height: cardHeight,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(card, _fill(const Color(0xFF6E3C46)));
      canvas.drawRRect(card, _stroke(const Color(0xFFB08A6A), 2));
      canvas.restore();
    }
  }

  void _paintHud(Canvas canvas, HudLayout hud) {
    canvas.drawCircle(hud.orbCenter, hud.orbRadius, _fill(const Color(0xFF0C1028)));
    canvas.drawCircle(hud.orbCenter, hud.orbRadius, _stroke(const Color(0xFF3D8BFF), 6));
    canvas.drawCircle(hud.sealCenter, hud.sealRadius, _fill(const Color(0xFF7A1F25)));
    canvas.drawCircle(hud.sealCenter, hud.sealRadius, _stroke(const Color(0xFFC25A60), 5));

    for (final center in [hud.drawPileCenter, hud.discardPileCenter]) {
      final pile = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: hud.pileSize.width,
          height: hud.pileSize.height,
        ),
        const Radius.circular(5),
      );
      canvas.drawRRect(pile, _fill(const Color(0xFF3A2C22)));
      canvas.drawRRect(pile, _stroke(const Color(0xFF96643A), 3));
    }

    for (final center in hud.topIconCenters) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 40, height: 40),
          const Radius.circular(8),
        ),
        _fill(const Color(0xFF5A6482)),
      );
    }

    canvas.drawLine(
      const Offset(1240, 712),
      const Offset(1048, 770),
      _stroke(Colors.white70, 2),
    );
  }

  @override
  bool shouldRepaint(_OverviewScenePainter oldDelegate) =>
      oldDelegate.heroHpRatio != heroHpRatio;
}
