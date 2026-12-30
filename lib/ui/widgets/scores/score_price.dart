import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../../game/systems/decor_fit.dart';
import '../../../game/systems/score_price_moment.dart';
import '../../../models/data/taken_hero.dart';
import '../../theme/app_colors.dart';
import 'book_style.dart';
import 'score_frame.dart';

/// Le héros dans le décor de la finale, à chaque instant du prix (biomes, vague
/// 7, M176) : son ombre, son corps qui ternit, les fils, les éclats et la fissure
/// qui bat, sur la grille du décor.
class ScorePricePainter extends CustomPainter {
  final ValueListenable<ScorePriceMoment> moment;
  final ui.Image hero;

  /// Le héros pris et les attaches de ses fils ; nul sans héritier, ou tant que
  /// son image se lit.
  final (TakenHero, ui.Image)? taken;

  ScorePricePainter({
    required this.moment,
    required this.hero,
    required this.taken,
  }) : super(repaint: moment);

  static const Color _thread = Color(0xFF07080E);
  static const Color _threadRoot = Color(0xFF232738);
  static const Color _knotLight = Color(0xFF3A3F58);
  static const Color _black = Color(0xFF0E0F18);
  static const Color _stone = Color(0xFF8F97A6);

  static final List<List<Offset>> _bursts = [
    for (final (group, count) in const [(1, 34), (2, 30), (3, 26)])
      [
        for (var i = 0; i < count; i++)
          Offset.fromDirection(
            _scatter(i + group * 50) * 2 * pi,
            40 + _scatter(i + group * 90) * 110,
          ).scale(1, 0.7),
      ],
  ];

  /// Un hasard de 0 à 1, toujours le même pour [seed].
  static double _scatter(int seed) {
    final value = sin(seed * 127.1) * 43758.5453;
    return value - value.floorToDouble();
  }

  static Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = false;

  static final Paint _sprite = Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final now = moment.value;
    final image = Size(hero.width.toDouble(), hero.height.toDouble());
    canvas
      ..save()
      ..scale(size.width / decorWidth);
    canvas.drawOval(
      now.shadowOf(image),
      Paint()
        ..color = BookColors.groundShadow.withValues(
          alpha: BookColors.groundShadow.a * now.shadowOpacity,
        ),
    );
    _paintBody(canvas, now, image);
    if (taken case (final taken, _)) _paintThreads(canvas, now, taken, image);
    _paintBursts(canvas, now, image);
    _paintCrack(canvas, now);
    canvas.restore();
  }

  /// Terni jusqu'à une rangée du sprite, libre dessous.
  void _paintBody(Canvas canvas, ScorePriceMoment now, Size image) {
    final body = now.bodyOf(image);
    final rows = taken == null
        ? 0.0
        : (now.takenShare * image.height).roundToDouble();
    final seam = body.height * rows / image.height;
    canvas
      ..save()
      ..translate(body.left, body.top)
      ..rotate(now.tilt);
    if (rows < image.height) {
      canvas.drawImageRect(
        hero,
        Rect.fromLTRB(0, rows, image.width, image.height),
        Rect.fromLTRB(0, seam, body.width, body.height),
        _sprite,
      );
    }
    if (taken case (_, final pale) when rows > 0) {
      canvas.drawImageRect(
        pale,
        Rect.fromLTRB(0, 0, image.width, rows),
        Rect.fromLTRB(0, 0, body.width, seam),
        _sprite,
      );
    }
    canvas.restore();
  }

  void _paintThreads(
    Canvas canvas,
    ScorePriceMoment now,
    TakenHero taken,
    Size image,
  ) {
    if (now.threadReach(0) <= 0) return;
    // Par épaisseur, puis par couleur : le fil et son départ, plus clair.
    final points = [
      for (var i = 0; i < 2; i++) (thread: <double>[], root: <double>[]),
    ];
    final knots = <Offset>[];
    for (final (i, anchor) in now.anchorsOf(taken, image).indexed) {
      final reach = now.threadReach(i);
      if (reach <= 0) continue;
      final rank = i - TakenHero.threadCount ~/ 2;
      final from = ScorePriceMoment.crack + Offset(rank * 2.2, i * 6);
      final span = anchor - from;
      final bend = Offset(rank * 2.4, now.slack * (i.isOdd ? 1 : -0.6));
      final side = i % 3 == 0 ? 2 : 1;
      final (:thread, :root) = points[side - 1];
      final steps = max(1, (span.distance * 1.3).ceil());
      var last = Offset.infinite;
      for (var step = 0; step <= steps * reach; step++) {
        final share = step / steps;
        final at = from + span * share + bend * sin(share * pi);
        final pixel = Offset(at.dx.roundToDouble(), at.dy.roundToDouble());
        if (pixel == last) continue;
        last = pixel;
        (share < 0.06 ? root : thread)
          ..add(pixel.dx + side / 2)
          ..add(pixel.dy + side / 2);
      }
      if (reach >= 1) knots.add(anchor);
    }
    for (final (i, (:thread, :root)) in points.indexed) {
      _paintPoints(canvas, thread, i + 1, _thread);
      _paintPoints(canvas, root, i + 1, _threadRoot);
    }
    for (final knot in knots) {
      _paintSquare(canvas, knot - const Offset(2, 1), 4, _fill(_thread));
      _paintSquare(canvas, knot - const Offset(1, 0), 1, _fill(_knotLight));
    }
  }

  void _paintBursts(Canvas canvas, ScorePriceMoment now, Size image) {
    if (now.still) return;
    for (final (i, at) in ScorePriceMoment.burstTimes.indexed) {
      final since = now.seconds - at;
      if (since <= 0 || since >= ScorePriceMoment.burstDuration) continue;
      final body = now.bodyOf(image);
      final from = switch (i) {
        0 => Offset(body.center.dx, body.bottom - body.height * 0.55),
        1 => const Offset(490 / 3, 968 / 3),
        _ => const Offset(438, 150),
      };
      final paint = _fill(i == 1 ? _stone : _black);
      for (final (j, speed) in _bursts[i].indexed) {
        _paintSquare(
          canvas,
          from + speed * since + Offset(0, 150 * since * since),
          since < 0.4 && j % 3 == 0 ? 3 : j % 2 + 1,
          paint,
        );
      }
    }
  }

  void _paintCrack(Canvas canvas, ScorePriceMoment now) {
    final pulse = now.crackPulse;
    if (pulse <= 0) return;
    final path = Path();
    for (var row = 0; row < 76; row++) {
      final width =
          (pulse * (5 + 3 * sin(row / 7 + now.seconds * 18))).roundToDouble();
      if (width <= 0) continue;
      final y = row.toDouble();
      final left = (420 + sin(row / 9) * 3 + row * 0.12).roundToDouble();
      final right = (458 - row * 0.12).roundToDouble();
      path
        ..addRect(Rect.fromLTRB(left + 1 - width, y, left + 1, y + 1))
        ..addRect(Rect.fromLTRB(right, y, right + width, y + 1));
    }
    canvas.drawPath(path, _fill(_black));
  }

  static void _paintPoints(
    Canvas canvas,
    List<double> points,
    int side,
    Color color,
  ) {
    if (points.isEmpty) return;
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(points),
      _fill(color)
        ..strokeWidth = side.toDouble()
        ..strokeCap = StrokeCap.square,
    );
  }

  static void _paintSquare(Canvas canvas, Offset at, int side, Paint paint) =>
      canvas.drawRect(
        Rect.fromLTWH(
          at.dx.roundToDouble(),
          at.dy.roundToDouble(),
          side.toDouble(),
          side.toDouble(),
        ),
        paint,
      );

  @override
  bool shouldRepaint(ScorePricePainter oldDelegate) =>
      oldDelegate.moment != moment ||
      oldDelegate.hero != hero ||
      oldDelegate.taken != taken;
}

/// La phrase du prix, à droite du héros, ou sous ses pieds dans une fenêtre
/// étroite.
class ScorePriceCaption extends StatelessWidget {
  final ValueListenable<ScorePriceMoment> moment;

  const ScorePriceCaption({super.key, required this.moment});

  static const double _width = 1060;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ValueListenableBuilder(
          valueListenable: moment,
          builder: (context, now, frame) =>
              Opacity(opacity: now.captionOpacity, child: frame),
          child: ScoreFrame(
            left: 830,
            bottom: 110,
            bandShare: 0.1,
            builder: (context, isNarrow) => SizedBox(
              width: _width,
              child: Text(
                AppLocalizations.of(context)!.scoresPrice,
                textAlign: isNarrow ? TextAlign.center : TextAlign.start,
                style: BookText.heading(3.6, color: AppColors.nightInk)
                    .copyWith(height: 1.1),
              ),
            ),
          ),
        ),
      );
}
