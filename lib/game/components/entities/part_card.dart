import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/animation.dart' show Curve, Curves;

import '../../systems/hud_layout.dart';
import '../../systems/part_layout.dart';
import '../../systems/sprite_metrics.dart';
import '../visual_effects/debris_burst.dart';
import 'boss_crest.dart';
import 'enemy_card.dart';
import 'part_crest.dart';
import 'parted_body.dart';

/// Un membre d'un ennemi fait de parties (biomes, vague 4, F23, F24), une tête
/// sur son corps : il agit, se vise et souffre comme tout ennemi. Hors de l'arc,
/// il va où va [body], au même cadre ; ses élans et ses secousses emportent la
/// bête entière, et lui seul grandit, autour de son cou, sans que rien ne se
/// déchire. Perdu, il se détache, tombe et s'efface.
class PartCard extends EnemyCard with BoardCrestBearer {
  PartCard({
    required super.instance,
    required super.metrics,
    required super.onTapEnemy,
    required this.body,
  }) : super(markPath: null, markPixels: Size.zero);

  final PartedBody body;

  @override
  late final PartCrest boardCrest = PartCrest(
    isShown: () => ornaments.isVisible,
  );

  @override
  bool get isOnArc => false;

  @override
  PositionComponent get swayed => body;

  /// Sa boîte autour de ses pieds, ceux du corps, en pixels d'art.
  Rect get boxOnFeet => boxOnFeetOf(metrics);

  static Rect boxOnFeetOf(SpriteMetrics metrics) => metrics.box
      .translate(-metrics.feetX.toDouble(), -metrics.ground.toDouble());

  @override
  Vector2 get crown => absolutePositionOf(metrics.box.topCenter.toVector2());

  @override
  Vector2 get bodyCenter => absolutePositionOf(metrics.box.center.toVector2());

  /// Son cou, dans son canevas.
  Offset get _neck => neckOf(boxOnFeet, body: boxOnFeetOf(body.metrics))
      .translate(metrics.feetX.toDouble(), metrics.ground.toDouble());

  @override
  Vector2 get pileTop =>
      ornamentFrame.origin + Vector2(0, boardCrest.layout.top * ornamentFrame.scale);

  /// Sa fiche ouverte, il garde sa taille : agrandi, il quitterait son cou.
  @override
  double get inspectionScaleFactor => restScale / game.boardUnit.s;

  /// Perdu, il ne prend plus aucun appui.
  @override
  bool containsLocalPoint(Vector2 point) =>
      !isDead && super.containsLocalPoint(point);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Son ombre est au sol, sous toutes les parties : le corps la dessine.
    silhouette.shadowStrength = 0;
    _pose();
  }

  // Le sursaut : la part qu'il en prend, pour ne pas découvrir son cou.
  static const double _bumpShare = 0.4;
  ({double peak, double rise, double fall, Curve riseCurve, Curve fallCurve})?
      _bump;
  double _bumpAge = 0;

  @override
  void bump(
    double peak, {
    required double rise,
    required double fall,
    Curve riseCurve = Curves.linear,
    Curve fallCurve = Curves.linear,
  }) {
    _bump = (
      peak: 1 + (peak - 1) * _bumpShare,
      rise: rise,
      fall: fall,
      riseCurve: riseCurve,
      fallCurve: fallCurve,
    );
    _bumpAge = 0;
  }

  /// L'élan : la bête avance, et la tête qui frappe s'avance plus qu'elle.
  @override
  void dashAnimation({bool isDownward = true}) {
    super.dashAnimation(isDownward: isDownward);
    bump(
      1.35,
      rise: 0.1,
      riseCurve: Curves.easeOut,
      fall: 0.2,
      fallCurve: Curves.easeIn,
    );
  }

  // La perte : il saute, tourne et tombe au sol, puis s'efface. En pixels d'art
  // et en secondes.
  static const double _dropSeconds = 0.42;
  static const double _hop = 26;
  static const double _drift = 30;
  static const double _tumble = 1.2;
  static const double _reboundSeconds = 0.18;
  static const double _rebound = 9;
  static const double _fadeSeconds = 0.35;
  static const double _shadowSeconds = 0.3;

  /// Le temps écoulé depuis sa perte ; nul avant.
  double? _lost;
  bool _hasLanded = false;

  /// La force de son ombre, que le corps dessine : elle part avec lui.
  double get shadowOpacity => switch (_lost) {
        null => 1,
        final age => max(0, 1 - age / _shadowSeconds),
      };

  /// Le son d'une mort est celui de la bête, au dernier membre
  /// ([PartedBody.lose]).
  @override
  void die() => playDeath();

  @override
  void vanish() {
    _lost = 0;
    setSelection(false);
    setHighlight(false);
    releaseFrost()?.fadeOut();
    silhouette.setChargeHalo(false);
    _burst(absolutePositionOf(_neck.toVector2()), count: 26, force: 1.15);
    game.shake.jolt(hudCqw * game.hudUnit);
    body.lose(this);
  }

  void _burst(Vector2 position, {required int count, required double force}) =>
      game.add(
        DebrisBurst(
          position: position,
          unit: game.hudUnit,
          colors: metrics.tints,
          count: count,
          force: force,
        ),
      );

  @override
  void update(double dt) {
    super.update(dt);
    _bumpAge += dt;
    if (isHovered) {
      final (:origin, :scale, layout: _) = drawerFrame;
      game.statusDrawer.follow(this, origin: origin, scale: scale);
    }
    if (_lost case final age?) {
      _lost = age + dt;
      if (!_hasLanded && _lost! >= _dropSeconds) {
        _hasLanded = true;
        _burst(
          Vector2(absolutePositionOf(_fallingCenter).x, feet.y),
          count: 12,
          force: 0.7,
        );
        game.shake.jolt(0.55 * hudCqw * game.hudUnit);
      }
      if (_lost! >= _dropSeconds + _fadeSeconds) {
        removeFromParent();
        return;
      }
    }
    _pose();
  }

  /// Pose sa créature à cet instant : autour du cou tant qu'il tient, autour de
  /// son milieu quand il tombe.
  void _pose() {
    final lost = _lost;
    if (lost == null) {
      silhouette
        ..anchor = _anchorAt(_neck)
        ..position = _neck.toVector2()
        ..scale = Vector2.all(_bumpScale);
      return;
    }
    final k = min(1.0, lost / _dropSeconds);
    silhouette
      ..anchor = _anchorAt(metrics.box.center)
      ..position = _fallingCenter
      ..scale = Vector2.all(1)
      ..angle = _side * _tumble * k
      ..opacity = 1 -
          Curves.easeIn.transform(
            ((lost - _dropSeconds) / _fadeSeconds).clamp(0.0, 1.0),
          );
  }

  Anchor _anchorAt(Offset point) => Anchor(point.dx / size.x, point.dy / size.y);

  /// Le côté où il tombe : le sien.
  double get _side => boxOnFeet.center.dx < 0 ? -1 : 1;

  Vector2 get _fallingCenter {
    final age = _lost ?? 0;
    final box = metrics.box;
    final drop = max(
      0.0,
      metrics.ground - box.center.dy - min(box.width, box.height) / 2,
    );
    final k = min(1.0, age / _dropSeconds);
    final q = ((age - _dropSeconds) / _reboundSeconds).clamp(0.0, 1.0);
    return Vector2(
      box.center.dx + _side * _drift * k,
      box.center.dy +
          drop * k * k -
          _hop * sin(pi * k) -
          _rebound * sin(pi * q),
    );
  }

  double get _bumpScale {
    final bump = _bump;
    if (bump == null || _bumpAge >= bump.rise + bump.fall) return 1;
    return _bumpAge < bump.rise
        ? lerpDouble(
            1,
            bump.peak,
            bump.riseCurve.transform(_bumpAge / bump.rise),
          )!
        : lerpDouble(
            bump.peak,
            1,
            bump.fallCurve.transform((_bumpAge - bump.rise) / bump.fall),
          )!;
  }
}
