import 'dart:math';
import 'dart:ui';

import '../../models/data/taken_hero.dart';
import 'decor_fit.dart';

double clampedShare(double share) => share.clamp(0.0, 1.0);

/// [share] adoucie à ses deux bouts.
double smoothShare(double share) {
  final x = clampedShare(share);
  return x * x * (3 - 2 * x);
}

/// Le prix de la victoire, [seconds] après la chute du livre (biomes, vague 7,
/// M176) : la fissure bat, les fils frappent, le héros ternit, il est arraché et
/// pend. Les places et les tailles sont en pixels de décor.
class ScorePriceMoment {
  final double seconds;

  /// Vrai : les animations réduites du système. Il pend sans se balancer.
  final bool still;

  const ScorePriceMoment(this.seconds, {this.still = false});

  static const double end = 5.2;

  static const double _strike = 1;
  static const double _strikeStep = 0.035;
  static const double _strikeDuration = 0.13;
  static const double _takenFrom = 1.5;
  static const double _tornFrom = 3.5;

  /// La mesure de la maquette, large de 1920.
  static const double _px = decorWidth / 1920;

  static const double _heroHeight = 346 * _px;

  /// Les largeurs des portraits, à peu près : de quoi cadrer sans leurs images.
  static const Size _framed = Size(238, 346);
  static const double _frameMargin = 40;

  /// Le bout des fils dans la fissure, celui du milieu.
  static const Offset crack = Offset(438, 34);

  /// Ce que fait chaque choc : la secousse et ses éclats, un rien après lui pour
  /// les fils.
  static const List<({double at, double strength})> _shakes = [
    (at: _strike + 0.12, strength: 13 * _px),
    (at: 3.52, strength: 10 * _px),
    (at: 3.93, strength: 15 * _px),
  ];
  static const double _shakeDuration = 0.32;
  static const List<double> burstTimes = [_strike + 0.14, 3.52, 3.93];
  static const double burstDuration = 0.8;

  /// L'arrachement, de 0, au sol, à 1, pendu sous la fissure.
  double get _pull =>
      pow(clampedShare((seconds - _tornFrom) / 0.42), 2.4).toDouble();

  double get _tension =>
      smoothShare((seconds - _takenFrom) / 1.2) * (1 - _pull);

  bool get isHanging => _pull >= 1;

  double get _sway =>
      isHanging && !still ? sin(seconds * 1.5) * 7 * _px : 0;

  /// L'inclinaison du corps, autour de son coin haut gauche.
  double get tilt => _sway / _px * 0.25 * pi / 180;

  /// La part du héros déjà ternie, depuis le haut.
  double get takenShare => smoothShare((seconds - _takenFrom) / 1.3);

  /// L'opacité de la phrase du prix.
  double get captionOpacity =>
      clampedShare((seconds - 2) / 0.4) *
      (1 - clampedShare((seconds - 4.8) / 0.3));

  Rect bodyOf(Size image) => _bodyAt(image, _sway);

  Rect _bodyAt(Size image, double sway) {
    final height = _heroHeight * (2 - _pull);
    final width = height * image.width / image.height;
    final dip = seconds > 3.2 && seconds < _tornFrom
        ? smoothShare((seconds - 3.2) / 0.3) * 16
        : 0;
    final center = (490 + (1314 - 490) * _pull) * _px + sway;
    final feet =
        (970 + (668 - 970) * _pull - _tension * 26 + dip) * _px;
    return Rect.fromLTRB(
      center - width / 2,
      feet - height,
      center + width / 2,
      feet,
    );
  }

  Rect shadowOf(Size image) => Rect.fromCenter(
        center: Offset(
          bodyOf(image).center.dx,
          (944 + (690 - 944) * _pull) * _px,
        ),
        width: bodyOf(image).width * (0.92 - 0.3 * _pull),
        height: 17 * (2 - _pull) * _px,
      );

  double get shadowOpacity => isHanging ? 0.45 : 1;

  /// La secousse du décor.
  Offset get shake {
    if (still) return Offset.zero;
    var offset = Offset.zero;
    for (final (:at, :strength) in _shakes) {
      final since = seconds - at;
      if (since <= 0 || since >= _shakeDuration) continue;
      offset += Offset(sin(since * 95), cos(since * 80) * 0.7) *
          (strength * (1 - since / _shakeDuration));
    }
    return offset;
  }

  /// La part tendue du fil de rang [index], de 0 à 1.
  double threadReach(int index) => clampedShare(
      (seconds - _strike - index * _strikeStep) / _strikeDuration);

  /// Le mou des fils : ils pendent, puis se tendent.
  double get slack {
    final drawn = max(
      max(_tension, _pull),
      clampedShare((seconds - 1.4) / 0.3) * 0.6,
    );
    return (1 - drawn) * 26 + (isHanging ? 2 : 0);
  }

  /// Les attaches de [taken] sur le corps, incliné avec lui.
  List<Offset> anchorsOf(TakenHero taken, Size image) {
    final body = bodyOf(image);
    final (turnX, turnY) = (cos(tilt), sin(tilt));
    return [
      for (final (:x, :y) in taken.threads)
        body.topLeft +
            Offset(
              x * body.width * turnX - y * body.height * turnY,
              x * body.width * turnY + y * body.height * turnX,
            ),
    ];
  }

  /// L'ouverture de la fissure avant de frapper, de 0 à 1.
  double get crackPulse => seconds <= 0.45 || seconds >= _strike
      ? 0
      : smoothShare((seconds - 0.45) / 0.4) *
          (1 - smoothShare((seconds - 0.93) / 0.07));

  /// Le point du décor au milieu d'une fenêtre qui en montre [visible] : le
  /// milieu du décor s'il y tient, sinon ce qu'il faut pour garder le corps.
  Offset viewCenter(Size visible) {
    final body = _bodyAt(_framed, 0).inflate(_frameMargin);
    return Offset(
      _centerOn(body.left, body.right, visible.width, decorWidth),
      _centerOn(body.top, body.bottom, visible.height, decorHeight),
    );
  }

  static double _centerOn(double from, double to, double view, double full) {
    if (view >= full) return full / 2;
    final (least, most) = (to - view / 2, from + view / 2);
    final center =
        least > most ? (from + to) / 2 : (full / 2).clamp(least, most);
    return center.clamp(view / 2, full - view / 2);
  }

  @override
  bool operator ==(Object other) =>
      other is ScorePriceMoment &&
      other.seconds == seconds &&
      other.still == still;

  @override
  int get hashCode => Object.hash(seconds, still);
}
