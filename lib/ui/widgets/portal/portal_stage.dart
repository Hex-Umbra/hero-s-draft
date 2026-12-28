import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../../../game/systems/decor_fit.dart';
import '../../../game/systems/flash_rules.dart';
import '../../../game/systems/portal_shape.dart';
import 'portal_scene.dart';

/// Une ouverture à l'instant : son image de 640 × 360, nulle avant sa naissance,
/// son opacité, et sa lumière, 1 au repos.
class PortalOpening {
  ui.Image? get image => _image;
  ui.Image? _image;
  ui.Image? _halo;
  double _haloSigma = 0;

  set image(ui.Image? image) {
    _image?.dispose();
    _halo?.dispose();
    _halo = null;
    _image = image;
  }

  /// La silhouette blanche de [image], floutée de [sigma] pixels de décor :
  /// refaite avec elle, pas à chaque peinture.
  ui.Image? haloOf(double sigma) {
    final image = _image;
    if (image == null || (_halo != null && _haloSigma == sigma)) return _halo;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImage(
      image,
      ui.Offset.zero,
      ui.Paint()
        ..colorFilter =
            const ui.ColorFilter.mode(ui.Color(0xFFFFFFFF), ui.BlendMode.srcIn)
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: ui.TileMode.decal,
        ),
    );
    final picture = recorder.endRecording();
    _halo?.dispose();
    _haloSigma = sigma;
    _halo = picture.toImageSync(image.width, image.height);
    picture.dispose();
    return _halo;
  }

  double opacity = 1;
  double light = 1;
  double glow = 0;

  (double, double, double) get _lighting => (opacity, light, glow);

  late List<PortalGlowRun> _ground;
}

/// Le temps du portail : la naissance des ouvertures, l'ondulation de leurs
/// bords, dessinée en direct, la lumière du survol et le passage. Il ne prévient
/// que si ce qu'il montre a changé.
class PortalStage extends ChangeNotifier {
  PortalStage({
    required this.scene,
    required bool alreadyOpen,
    required this.still,
    required this.flash,
  })  : _startMs = alreadyOpen || still ? portalReadyMs : 0,
        _noise = PortalNoise(Random().nextInt(1000000)) {
    for (final MapEntry(:key, :value) in openings.entries) {
      value._ground = portalGlow(_noise, stream: key == PortalSide.next ? 19 : 7);
    }
  }

  final PortalScene scene;

  /// Vrai : les animations réduites du système. Rien n'ondule, et l'on passe
  /// sans voir l'ouverture grandir.
  final bool still;

  /// Ce que le réglage des flashs garde de la naissance.
  final FlashPlay flash;

  /// Une partie reprise trouve les ouvertures déjà là (M153).
  final int _startMs;
  final PortalNoise _noise;

  final Map<PortalSide, PortalOpening> openings = {
    for (final side in PortalSide.values) side: PortalOpening(),
  };

  static const double _hoverMs = 200;
  static const int _passageMs = 1100;
  static const Cubic _passageCurve = Cubic(0.6, 0, 0.8, 0.4);

  /// L'ouverture que le joueur regarde ; nulle, aucune.
  PortalSide? lit;

  int _ms = 0;
  int _elapsedMs = 0;
  (int, double)? _drawn;
  int? _passageStartMs;

  PortalSide? get passing => _passing;
  PortalSide? _passing;

  /// L'avancée du passage, de 0 à 1.
  double get passage {
    final start = _passageStartMs;
    if (start == null) return 0;
    if (still) return 1;
    return _passageCurve.transform(min(1, (_elapsedMs - start) / _passageMs));
  }

  bool get isReady => _startMs + _elapsedMs >= portalReadyMs;
  bool get isPassed => _passageStartMs != null && passage >= 1;

  /// La pose de ce qui anime le décor ; nulle si rien ne l'anime. Sans
  /// fermeture, qui réduit les animations voit le décor fixe, comme en combat.
  /// Une fermeture s'est jouée là-bas, à la chute du boss (A17).
  int? get decorPose => switch (scene.animation) {
        null => null,
        final animation when animation.closing.isNotEmpty =>
          animation.closing.last.pose,
        final animation => still ? null : animation.poseAt(_ms.toDouble()),
      };

  Object _snapshot() => (
        _drawn,
        decorPose,
        passage,
        openings[PortalSide.next]!._lighting,
        openings[PortalSide.finale]!._lighting,
      );

  void pass(PortalSide side) {
    _passing = side;
    _passageStartMs = _elapsedMs;
  }

  PortalDoor doorOf(PortalSide side) =>
      side == PortalSide.next ? scene.next : scene.finale;

  void advance(Duration elapsed, PortalLayout layout) {
    final before = _snapshot();
    final now = elapsed.inMilliseconds;
    final step = (now - _elapsedMs) / _hoverMs;
    _elapsedMs = now;
    _ms = _startMs + now;

    for (final MapEntry(key: side, value: opening) in openings.entries) {
      final light = lit == null
          ? 1.0
          : lit == side
              ? 1.12
              : 0.62;
      opening
        ..light = _toward(opening.light, light, step * 0.4)
        ..glow = _toward(opening.glow, lit == side ? 1 : 0, step);
      if (flash.fade > Duration.zero) {
        opening.opacity =
            ((_ms - _birthMs(side)) / flash.fade.inMilliseconds).clamp(0, 1);
      }
    }

    final frame = (still ? 0 : _ms ~/ portalFrameMs, layout.offset);
    if (frame != _drawn) {
      _drawn = frame;
      for (final side in PortalSide.values) {
        _draw(side, layout, frame.$1);
      }
    }
    if (_snapshot() != before) notifyListeners();
  }

  static double _toward(double from, double to, double step) =>
      from < to ? min(to, from + step) : max(to, from - step);

  static int _birthMs(PortalSide side) =>
      side == PortalSide.next ? portalNextBirthMs : portalFinaleBirthMs;

  void _draw(PortalSide side, PortalLayout layout, int frame) {
    final opening = openings[side]!;
    final since = _ms - _birthMs(side);
    final birth =
        flash.fade > Duration.zero && since >= 0 ? portalBorn : portalBirthAt(since);
    if (birth == null) return;

    final recorder = ui.PictureRecorder();
    _paintOpening(
      ui.Canvas(recorder),
      side,
      opening,
      layout,
      birth,
      frame * portalFrameMs / 1000,
    );
    final picture = recorder.endRecording();
    opening.image =
        picture.toImageSync(decorWidth.toInt(), decorHeight.toInt());
    picture.dispose();
  }

  /// La lumière au sol, les éclats, le bord éclairé, puis le décor d'en face
  /// dans le trou, sa tranche gauche à l'ombre. Une fente encore trop étroite
  /// n'est que lumière.
  void _paintOpening(
    ui.Canvas canvas,
    PortalSide side,
    PortalOpening opening,
    PortalLayout layout,
    PortalBirth birth,
    double t,
  ) {
    final (:look, :decor) = doorOf(side);
    final stream = side == PortalSide.next ? 0.0 : 900.0;
    final centerX = layout.centerX(right: side == PortalSide.finale);
    final squeeze = layout.squeeze;
    final light = ui.Color(look.light);
    final spread = min(1.0, birth.width);
    ui.Paint fill(ui.Color color) => ui.Paint()
      ..color = color
      ..isAntiAlias = false;

    if (birth.width >= 0.5) {
      final glow = spread * (0.92 + 0.16 * _noise.at(t * 1.1, stream + 3));
      final patches = <double, ui.Path>{};
      for (final (:row, :from, :to, :strength) in opening._ground) {
        final drift = 14 * _noise.at(row / 9 - t * 0.8, t * 0.5 + stream);
        patches.putIfAbsent(strength, ui.Path.new).addRect(ui.Rect.fromLTRB(
              (centerX + (from + drift) * squeeze).roundToDouble(),
              portalFoot + row,
              (centerX + (to + drift) * squeeze).roundToDouble(),
              portalFoot + row + 1,
            ));
      }
      for (final MapEntry(key: strength, value: path) in patches.entries) {
        canvas.drawPath(path, fill(light.withValues(alpha: strength * glow)));
      }

      for (final shard in look.shards) {
        final distance =
            shard.distance * spread * (1 - 0.55 * birth.burst);
        final x = (centerX +
                (cos(shard.angle) * 52 * distance +
                        shard.sway *
                            1.2 *
                            _noise.at(t * 0.4 + shard.phase * 99, stream + 11)) *
                    squeeze)
            .roundToDouble();
        final y = (109 +
                sin(shard.angle) * 82 * distance +
                shard.sway *
                    2.4 *
                    _noise.at(t * 0.45 + shard.phase * 77, stream + 23))
            .roundToDouble();
        final paint = fill(ui.Color(shard.color));
        for (var j = 0; j < shard.size && y + j < portalFoot; j++) {
          canvas.drawRect(
            ui.Rect.fromLTWH(x, y + j, (shard.size - j).toDouble(), 1),
            paint,
          );
        }
      }
    }

    final rows = portalRows(
      look,
      _noise,
      centerX: centerX,
      t: t,
      stream: stream,
      birth: birth,
      squeeze: squeeze,
    );
    final rim = ui.Path();
    final hole = ui.Path();
    final edge = ui.Path();
    for (final (i, (:y, :left, :right)) in rows.indexed) {
      final top = y.toDouble();
      final middle = (left + right) / 2;
      final above = i > 0 ? rows[i - 1] : null;
      final below = i + 1 < rows.length ? rows[i + 1] : null;
      // Le bord suit la rangée voisine la plus large, sans quoi une cassure le
      // laisserait ouvert.
      final outerLeft = min(
        left,
        max(left - 9, min(above?.left ?? middle, below?.left ?? middle)),
      );
      final outerRight = max(
        right,
        min(right + 9, max(above?.right ?? middle, below?.right ?? middle)),
      );
      rim.addRect(ui.Rect.fromLTRB(
        outerLeft.roundToDouble() - 2,
        top,
        outerRight.roundToDouble() + 3,
        top + 1,
      ));
      final from = left.roundToDouble();
      hole.addRect(
        ui.Rect.fromLTRB(from, top, right.roundToDouble() + 1, top + 1),
      );
      edge.addRect(ui.Rect.fromLTWH(from, top, 2, 1));
    }
    canvas.drawPath(rim, fill(light));
    if (birth.width <= 0.12) {
      const white = ui.Color(0xFFFFFFFF);
      canvas.drawPath(
        hole,
        fill(ui.Color.lerp(light, white, flash.strength)!),
      );
      return;
    }
    canvas
      ..save()
      ..clipPath(hole, doAntiAlias: false)
      ..drawImage(
        decor,
        ui.Offset.zero,
        ui.Paint()..filterQuality = ui.FilterQuality.none,
      )
      ..restore();
    if (birth.width > 0.3) canvas.drawPath(edge, fill(ui.Color(look.shade)));
  }

  @override
  void dispose() {
    for (final opening in openings.values) {
      opening.image = null;
    }
    super.dispose();
  }
}
