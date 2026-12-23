import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/fault_rules.dart';
import '../../systems/fault_scale.dart';
import '../widgets/ornament_paint.dart';

/// La balance qui pèse le héros (biomes, vague 4, F26, M81) : une apparition
/// violette autour de lui, là tant qu'un ennemi vivant porte une loi. Elle ne
/// montre que les fautes que les ennemis montrent, à l'impact de la carte qui
/// les commet, glisse d'une inclinaison à l'autre et s'efface avec le dernier
/// porteur. Derrière le héros et ses ornements ; elle ne prend aucun appui.
class FaultScaleBoard extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  FaultScaleBoard() : super(priority: GameConstants.priorityFaultScale);

  static const double _slideSeconds = 0.6;
  static const double _fadeSeconds = 0.4;

  /// L'opacité de la lumière, celle de son halo et l'étendue de celui-ci.
  static const double _bodyOpacity = 0.68;
  static const double _haloOpacity = 0.6;
  static const double _haloSigma = 7;

  static const Color _halo = Color(0xFFAA50F5);
  static const Color _ink = Color(0xFF532D8C);

  /// Du plus sombre au plus clair.
  static const List<Color> _light = [
    Color(0xFF6D499D),
    Color(0xFF8E6EB5),
    Color(0xFFB398CF),
    Color(0xFFDDC6ED),
    Color(0xFFF6E2FF),
  ];
  static const Color _countColor = Color(0xFFD6A0FF);

  int _count = 0;
  OutlinedLabel? _label;
  double _opacity = 0;
  double _from = 0;
  double _to = 0;
  double _slide = 1;

  double get _angle =>
      lerpDouble(_from, _to, Curves.easeInOutCubic.transform(_slide))!;

  /// Montre [count] fautes : la balance part d'où elle est.
  void _weigh(int count) {
    if (count == _count) return;
    _count = count;
    _label = count == 0
        ? null
        : OutlinedLabel(
            game.heroCard!.l10n.faultCount(count),
            fontSize: faultCountFontSize,
            color: _countColor,
            stroke: 3,
          );
    _from = _angle;
    _to = faultScaleAngle(count);
    _slide = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final count = game.heroCard == null
        ? null
        : FaultRules.shownCount([
            for (final card in game.enemyCards)
              if (!card.isDead) card.instance,
          ]);
    if (count != null) _weigh(count);
    _slide = min(1, _slide + dt / _slideSeconds);
    final fade = dt / _fadeSeconds;
    _opacity = (_opacity + (count == null ? -fade : fade)).clamp(0, 1);
  }

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void render(Canvas canvas) {
    final hero = game.heroCard;
    if (hero == null || _opacity == 0) return;
    final feet = hero.restFeet;
    final layout = FaultScaleLayout.of(
      crown: Offset(feet.x, feet.y - hero.metrics.height * hero.restScale),
      s: game.boardUnit.s,
      hudUnit: game.hudUnit,
      screenWidth: game.size.x,
      angle: _angle,
    );
    canvas
      ..save()
      ..translate(layout.pivot.dx, layout.pivot.dy)
      ..scale(layout.unit);
    // Autour du pivot, en px réf.
    Offset local(Offset point) => (point - layout.pivot) / layout.unit;
    final ends = [local(layout.leftEnd), local(layout.rightEnd)];
    final pans = [local(layout.leftPan), local(layout.rightPan)];
    _paintHalo(canvas, ends, pans);
    canvas.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, _bodyOpacity * _opacity),
    );
    for (var side = 0; side < 2; side++) {
      _paintPan(canvas, ends[side], pans[side]);
    }
    _paintBeam(canvas, layout.angle, ends);
    canvas
      ..restore()
      ..restore();

    final label = _label;
    if (label == null) return;
    canvas
      ..save()
      ..translate(layout.countLeft.dx, layout.countLeft.dy)
      ..scale(game.hudUnit);
    if (_opacity < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, _opacity),
      );
    }
    label.paintLeft(canvas, Offset.zero);
    if (_opacity < 1) canvas.restore();
    canvas.restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  static Rect _oval(Offset center, double radiusX, double radiusY) =>
      Rect.fromCenter(center: center, width: 2 * radiusX, height: 2 * radiusY);

  /// Les trois points d'un plateau où tiennent ses chaînes.
  static List<Offset> _hooks(Offset pan) => [
        pan - const Offset(0.9 * faultScalePan, 0),
        pan + const Offset(0, 0.12 * faultScalePan),
        pan + const Offset(0.9 * faultScalePan, 0),
      ];

  /// La cuve d'un plateau, sous son bord, à [width] et [depth] de sa taille.
  static Path _bowl(Offset pan, {double width = 1, double depth = 1}) => Path()
    ..addArc(
      _oval(pan, faultScalePan * width, 0.55 * faultScalePan * depth),
      0,
      pi,
    )
    ..close();

  /// Le fléau, plus fin à ses bouts, le long de l'axe des x.
  static final Path _beam = () {
    const steps = 48;
    double half(double x) =>
        faultBeamThickness / 2 * cos(x / faultScaleArm * 1.35);
    final xs = [
      for (var i = 0; i <= steps; i++)
        faultScaleArm * (2 * i / steps - 1),
    ];
    return Path()
      ..addPolygon(
        [
          for (final x in xs) Offset(x, -half(x)),
          for (final x in xs.reversed) Offset(x, half(x)),
        ],
        true,
      );
  }();

  void _paintHalo(
    Canvas canvas,
    List<Offset> ends,
    List<Offset> pans,
  ) {
    const blur = MaskFilter.blur(BlurStyle.normal, _haloSigma);
    final color = _halo.withValues(alpha: _haloOpacity * _opacity);
    final lines = Path()
      ..moveTo(ends[0].dx, ends[0].dy)
      ..lineTo(ends[1].dx, ends[1].dy);
    for (var side = 0; side < 2; side++) {
      for (final hook in _hooks(pans[side])) {
        lines
          ..moveTo(ends[side].dx, ends[side].dy)
          ..lineTo(hook.dx, hook.dy);
      }
    }
    canvas
      ..drawPath(lines, _stroke(color, 9)..maskFilter = blur)
      ..drawPath(
        Path()
          ..addPath(_bowl(pans[0]), Offset.zero)
          ..addPath(_bowl(pans[1]), Offset.zero),
        Paint()
          ..color = color
          ..maskFilter = blur,
      );
  }

  /// Un plateau et ses trois chaînes, dont les maillons alternent.
  static void _paintPan(Canvas canvas, Offset end, Offset pan) {
    const rim = 0.23 * faultScalePan;
    canvas
      ..drawPath(_bowl(pan), _stroke(_ink, 4))
      ..drawOval(_oval(pan, faultScalePan + 2, rim + 2), Paint()..color = _ink)
      ..drawPath(_bowl(pan), Paint()..color = _light[1])
      ..drawPath(
        _bowl(pan - const Offset(5, 0), width: 0.82, depth: 0.72),
        Paint()..color = _light[2],
      )
      ..drawOval(_oval(pan, faultScalePan, rim), Paint()..color = _light[3])
      ..drawOval(
        _oval(
          pan + const Offset(0, 1),
          0.88 * faultScalePan,
          0.15 * faultScalePan,
        ),
        Paint()..color = _light[0],
      );
    const links = 18;
    for (final hook in _hooks(pan)) {
      canvas.drawLine(end, hook, _stroke(_ink, 5));
      for (var i = 0; i < links; i++) {
        canvas.drawLine(
          Offset.lerp(end, hook, i / links)!,
          Offset.lerp(end, hook, (i + 1) / links)!,
          _stroke(_light[i.isOdd ? 3 : 1], 2.4)..strokeCap = StrokeCap.butt,
        );
      }
    }
  }

  static void _paintBeam(Canvas canvas, double angle, List<Offset> ends) {
    canvas
      ..save()
      ..rotate(angle)
      ..drawPath(_beam, _stroke(_ink, 5))
      ..drawPath(_beam, Paint()..color = _light[2])
      ..drawLine(
        const Offset(-0.9 * faultScaleArm, -1),
        const Offset(0.9 * faultScaleArm, -1),
        _stroke(_light[4], 2),
      )
      ..restore();
    for (final end in ends) {
      _paintDisc(canvas, end, const [(8, _ink), (6, Color(0xFFB398CF))]);
    }
    _paintDisc(canvas, Offset.zero, const [
      (17, _ink),
      (14.5, Color(0xFFB398CF)),
      (10.5, _ink),
      (8.5, Color(0xFF9E80C1)),
      (3, Color(0xFFF6E2FF)),
    ]);
  }

  static void _paintDisc(
    Canvas canvas,
    Offset center,
    List<(double, Color)> rings,
  ) {
    for (final (radius, color) in rings) {
      canvas.drawCircle(center, radius, Paint()..color = color);
    }
  }
}
