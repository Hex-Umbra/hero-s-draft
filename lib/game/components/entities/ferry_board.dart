import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../../l10n/app_localizations.dart';
import '../../../models/enemy_instance.dart';
import '../../systems/crossing_pips.dart';
import '../../systems/hud_layout.dart';
import '../../systems/intent_texts.dart';
import '../visual_effects/board_shout.dart';
import '../widgets/ornament_paint.dart';
import 'mechanism_board.dart';

/// La traversée à l'écran (biomes, vague 5, V30), celle de la maquette
/// (`docs/presentations/2026-12-24_boss_abysses`) : une piste à gauche de son
/// porteur, un cran par tour jusqu'à la rive rouge, la barque qui y glisse, et
/// dessous le compte des tours. L'accostage se voit avant que la barque ne
/// reparte. Qui réduit les animations la voit sauter d'un cran à l'autre (V31).
class FerryBoard extends MechanismBoard {
  FerryBoard(super.owner) : _shown = owner.instance {
    _moor(_shown);
    _from = _to;
  }

  /// Ses mesures, en px réf de HUD : celles de la page du combat. L'origine est
  /// au milieu de la piste, sur sa ligne.
  static const double _length = 21 * hudCqw;
  static const double _lineWidth = 0.4 * hudCqw;
  static const double _ring = 0.25 * hudCqw;
  static const double _stopRadius = 0.75 * hudCqw;
  static const double _shoreRadius = hudCqw;
  static const double _labelTop = 1.7 * hudCqw;
  static const double _labelSize = 1.25 * hudCqw;

  /// La ligne, en part de la hauteur de l'écran, et le bout de la piste, depuis
  /// le milieu de l'écran. Un porteur large la repousse vers la gauche ; elle se
  /// réduit s'il ne lui reste pas sa place.
  static const double _lineShare = 0.377;
  static const double _shoreFromMiddle = 9 * hudCqw;
  static const double _ownerGap = 0.8 * hudCqw;
  static const double _screenMargin = 2 * hudCqw;

  static const double _slideSeconds = 0.35;

  /// Le temps que la barque reste à la rive, le coup tombé.
  static const double _landedSeconds = 1.5;

  static const Color _line = Color(0xFF8F86AD);
  static const Color _stop = Color(0xFFCFC8E6);
  static const Color _stopFill = Color(0xFF1B1730);
  static const Color _shore = Color(0xFFFF8585);
  static const Color _shoreFill = Color(0xFF6D1F24);

  /// Le dernier état que montre le porteur.
  EnemyInstance _shown;

  OutlinedLabel? _label;

  /// La traversée dessinée : ses tours, les crans faits, et la barque entre deux
  /// parts de la piste.
  int _turns = 0;
  int _covered = 0;
  double _from = 0;
  double _to = 0;
  double _slide = 1;
  double _landedLeft = 0;

  AppLocalizations get _l10n => owner.l10n;

  double get _boatShare =>
      lerpDouble(_from, _to, Curves.ease.transform(_slide))!;

  @override
  void onLoad() {
    _write();
    // Sur le web, la police de l'épée ne se télécharge qu'au premier texte qui la
    // demande : composée ici, elle est là quand la rive s'annonce.
    OutlinedLabel(
      CrossingPips.blade,
      fontSize: _labelSize,
      color: CrossingPips.gold,
    );
  }

  @override
  void show(EnemyInstance before, EnemyInstance next) {
    _shown = next;
    if (next.boat.isHeld && !before.boat.isHeld) {
      _shout(_l10n.crossingFarePaidShout);
    }
    if (before.isLanding && next.boat.covered < before.boat.covered) {
      _land(before);
    }
    if (_landedLeft > 0) return;
    _moor(next);
    _write();
  }

  /// La rive de [before] vient de frapper : la barque la touche, l'écran tremble.
  void _land(EnemyInstance before) {
    _landedLeft = _landedSeconds;
    _sail(turns: before.crossingLength!, covered: before.crossingLength!);
    _label = null;
    final game = owner.game;
    if (!game.reducesAnimations) game.shake.jolt(hudCqw * game.hudUnit);
    _shout(
      _l10n.crossingLandedShout(
        IntentTexts.bareName(_l10n, before.data.crossing!.landing),
      ),
    );
  }

  /// Un cri au-dessus de la place du bandeau du tour : il ne couvre ni lui ni les
  /// PV du héros.
  void _shout(String text) => owner.game.add(
        BoardShout(
          text,
          top: BoardShout.bossTop,
          hold: 1.6,
          clearsBanner: true,
        ),
      );

  void _moor(EnemyInstance enemy) =>
      _sail(turns: enemy.crossingLength!, covered: enemy.boat.covered);

  /// La barque part d'où elle est vers son cran.
  void _sail({required int turns, required int covered}) {
    if (turns == _turns && covered == _covered) return;
    _from = _boatShare;
    _to = covered / turns;
    _slide = 0;
    _turns = turns;
    _covered = covered;
  }

  /// Le compte des tours ; gelé ou payé, son porteur ne la fera pas avancer.
  void _write() => _label = OutlinedLabel(
        _shown.boat.isHeld || _shown.losesAction
            ? _l10n.crossingHeld
            : _l10n.crossingShoreIn(_shown.turnsToShore!),
        fontSize: _labelSize,
        color: const Color(0xFFFFFFFF),
      );

  @override
  void update(double dt) {
    super.update(dt);
    _slide = game.reducesAnimations ? 1 : min(1, _slide + dt / _slideSeconds);
    if (_landedLeft > 0) {
      _landedLeft -= dt;
      if (_landedLeft <= 0) {
        _moor(_shown);
        _write();
      }
    }
    _place();
  }

  void _place() {
    final unit = game.hudUnit;
    final body =
        owner.restPosition.x - owner.metrics.left * owner.restScale;
    final right = min(
      game.size.x / 2 - _shoreFromMiddle * unit,
      body - (_ownerGap + _shoreRadius) * unit,
    );
    final room = right - _screenMargin * unit;
    final fit = min(unit, room / _length);
    position = Vector2(right - _length * fit / 2, game.size.y * _lineShare);
    scale = Vector2.all(fit);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: _length, height: _lineWidth),
      Paint()..color = _line,
    );
    for (var i = 0; i < _turns; i++) {
      _paintStop(
        canvas,
        i / _turns,
        radius: _stopRadius,
        ring: _stop,
        fill: i <= _covered ? _stop : _stopFill,
      );
    }
    _paintStop(canvas, 1, radius: _shoreRadius, ring: _shore, fill: _shoreFill);
    _paintBoat(canvas, Offset(_xOf(_boatShare), 0));
    if (_label case final label?) {
      label.paintCentered(canvas, Offset(0, _labelTop + label.size.height / 2));
    }
  }

  static double _xOf(double share) => (share - 0.5) * _length;

  static void _paintStop(
    Canvas canvas,
    double share, {
    required double radius,
    required Color ring,
    required Color fill,
  }) {
    final center = Offset(_xOf(share), 0);
    canvas
      ..drawCircle(center, radius, Paint()..color = ring)
      ..drawCircle(center, radius - _ring, Paint()..color = fill);
  }

  /// La barque de la maquette, dans son cadre de 80 sur 50, et son bas au-dessus
  /// de la ligne.
  static const double _boatScale = 4 * hudCqw / 80;
  static const double _boatBottom = -0.8 * hudCqw;

  static final Path _hull = Path()
    ..moveTo(6, 28)
    ..relativeQuadraticBezierTo(34, 18, 68, 0)
    ..relativeLineTo(-8, 16)
    ..lineTo(16, 44)
    ..close();
  static final Path _rower = Path()
    ..moveTo(36, 30)
    ..relativeQuadraticBezierTo(-2, -22, 6, -24)
    ..relativeQuadraticBezierTo(8, 2, 6, 24)
    ..close();

  static void _paintBoat(Canvas canvas, Offset stop) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = OrnamentColors.ink;
    canvas
      ..save()
      ..translate(stop.dx - 40 * _boatScale, stop.dy + _boatBottom - 50 * _boatScale)
      ..scale(_boatScale)
      ..drawPath(_hull, outline)
      ..drawPath(_rower, outline)
      ..drawPath(_hull, Paint()..color = const Color(0xFFE8E2F5))
      ..drawPath(_rower, Paint()..color = const Color(0xFFB9B1CF))
      ..drawLine(
        const Offset(52, 8),
        const Offset(52, 38),
        Paint()
          ..strokeWidth = 3
          ..color = const Color(0xFFFFD76A),
      )
      ..restore();
  }
}
