import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../../models/data/enemy_collapse.dart';
import '../../systems/bone_layout.dart';
import '../../systems/hud_layout.dart';
import '../../systems/ornament_layout.dart';
import '../visual_effects/debris_burst.dart';
import 'bone_crest.dart';
import 'enemy_card.dart';
import 'enemy_crest.dart';

/// Un os d'un ennemi tombé en pièces (biomes, vague 2, C19, C32) : hors de
/// l'arc, à sa place dans la rangée, sa pile sur lui. Il tombe à sa naissance ;
/// brisé, il reste en gris, hors des cibles, jusqu'à ce que son porteur se
/// relève. Les gestes sont ceux de la maquette
/// (`docs/presentations/2026-12-20_gestes_des_boss`), dessinés sur sa créature
/// seule : ni sa place, ni sa zone ne bougent.
class BoneCard extends EnemyCard {
  BoneCard({
    required super.instance,
    required super.metrics,
    required super.onTapEnemy,
    required this.piece,
    required this.rank,
    required this.count,
  }) : super(markPath: null, markPixels: Size.zero);

  final CollapsePiece piece;

  /// Son rang parmi les [count] os de son porteur, de gauche à droite.
  final int rank;
  final int count;

  /// Le porteur, tombé.
  String get ownerId => instance.summonerId!;

  late final BoneCrest _boneCrest =
      BoneCrest(name: data.getName(activeLocale));

  /// Les tours que son sablier montre ; nuls, il n'en porte pas.
  set turnsLeft(int? value) => _boneCrest.turnsLeft = value;

  // La chute : d'où chaque os part, selon son rang, et ce que pèse sa
  // réception. Les distances sont en centièmes de largeur ([hudCqw]).
  static const List<({Offset from, double degrees, double lean, double jolt})>
      _drops = [
    (from: Offset(6.5, -17), degrees: -35, lean: 7, jolt: 0.55),
    (from: Offset(0, -13), degrees: 14, lean: -3, jolt: 0.7),
    (from: Offset(-5.5, -11), degrees: 28, lean: 5, jolt: 0.9),
  ];
  static const double _dropDelay = 0.1;
  static const double _dropStagger = 0.07;
  static const double _dropSeconds = 0.36;
  static const double _reboundSeconds = 0.26;
  static const double _reboundHeight = 0.9;
  static const double _appearSeconds = 0.12;

  /// Le temps qu'il faut aux [count] os pour être tous au sol.
  static double landingSeconds(int count) =>
      _dropDelay + (count - 1) * _dropStagger + _dropSeconds;

  // Le relèvement de son porteur : il tremble, puis s'efface.
  static const double _trembleSeconds = 0.35;
  static const double _trembleReach = 0.16;
  static const double _vanishSeconds = 0.2;

  static const double _brokenOpacity = 0.28;
  static const double _brokenShadow = 0.35;

  ({Offset from, double degrees, double lean, double jolt}) get _drop =>
      _drops[rank % _drops.length];

  double _age = 0;
  bool _hasLanded = false;
  bool _isBroken = false;

  /// Le temps écoulé depuis que son porteur se relève ; nul avant.
  double? _crumbling;

  double get _shrink => boneShrink(
        count: count,
        screenWidth: game.size.x,
        u: game.hudUnit,
      );

  /// Un px réf de sa pile, à l'écran.
  double get _unit => game.hudUnit * _shrink;

  @override
  double get restScale => super.restScale * _shrink;

  /// Où ses pieds se posent : sa rangée centrée, le bas des os à
  /// [boneBottomShare] de la hauteur.
  Vector2 get rowFeet => Vector2(
        game.size.x / 2 + (rank - (count - 1) / 2) * bonePitch * _unit,
        game.size.y * boneBottomShare -
            (metrics.box.bottom - metrics.ground) * restScale,
      );

  @override
  Crest mountCrest() {
    _boneCrest
      ..scale = Vector2.all(_unit / game.boardUnit.s)
      ..opacity = 0
      ..fade(
        to: 1,
        delay: landingSeconds(count) + _appearSeconds,
        seconds: 0.2,
      );
    ornaments.add(_boneCrest);
    return _boneCrest;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Sa créature tourne sur son milieu ; posée, rien ne change.
    silhouette
      ..anchor = Anchor.center
      ..position = size / 2;
    _pose();
  }

  @override
  void place(Vector2 feet, {required int depth, bool glide = false}) {
    super.place(feet, depth: depth, glide: glide);
    _boneCrest.scale = Vector2.all(_unit / game.boardUnit.s);
  }

  @override
  bool get isOnArc => false;

  /// Il n'agit pas : sa pile n'a pas de pastille (C32).
  @override
  void refreshIntent() {}

  @override
  ({Vector2 origin, double scale}) get ornamentFrame =>
      (origin: crown, scale: _unit);

  @override
  ({CrestLayout layout, Vector2 origin, double scale}) get drawerFrame =>
      (layout: _boneCrest.layout, origin: crown, scale: _unit);

  @override
  Vector2 get pileTop => crown + Vector2(0, _boneCrest.layout.top * _unit);

  /// Brisé, il garde son étiquette.
  @override
  bool get isGone => false;

  /// Brisé, il ne prend plus aucun appui.
  @override
  bool containsLocalPoint(Vector2 point) =>
      !_isBroken && super.containsLocalPoint(point);

  /// Il se brise : gris et presque effacé, à sa place (C32).
  void shatter() {
    _isBroken = true;
    isDead = true;
    isPendingDeath = true;
    setSelection(false);
    setHighlight(false);
    game.statusDrawer.hideFor(this);
    releaseFrost()?.fadeOut();
    _boneCrest.shatter(l10n.pieceBroken);
    silhouette
      ..setChargeHalo(false)
      ..isGrey = true;
    _pose();
    game
      ..add(
        DebrisBurst(
          position: bodyCenter,
          unit: _unit,
          colors: const [...DebrisBurst.bone, Color(0xFF8A7A58)],
          count: 26,
          force: 1.15,
        ),
      )
      ..shake.jolt(0.8 * hudCqw * game.hudUnit);
  }

  /// Son porteur se relève : il tremble, s'efface, puis part.
  void crumble() {
    if (_crumbling != null) return;
    isDead = true;
    isPendingDeath = true;
    _crumbling = 0;
    game.statusDrawer.hideFor(this);
    _boneCrest.fade(to: 0, seconds: 0.15);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    final crumbling = _crumbling;
    if (crumbling != null) {
      _crumbling = crumbling + dt;
      if (_crumbling! >= _trembleSeconds + _vanishSeconds) {
        removeFromParent();
        return;
      }
    } else if (!_hasLanded && _fallen >= _dropSeconds) {
      _hasLanded = true;
      game
        ..add(
          DebrisBurst(
            position: feet,
            unit: _unit,
            colors: const [...DebrisBurst.stone, ...DebrisBurst.bone],
            count: 10,
            force: 0.75,
          ),
        )
        ..shake.jolt(_drop.jolt * hudCqw * game.hudUnit);
    }
    _pose();
  }

  /// Le temps écoulé depuis qu'il tombe.
  double get _fallen => _age - _dropDelay - rank * _dropStagger;

  /// Pose sa créature à cet instant de sa chute ou de son tremblement.
  void _pose() {
    var offset = Offset.zero;
    var degrees = 0.0;
    final drop = _drop;
    final t = _fallen / _dropSeconds;
    if (t < 1) {
      final k = max(0.0, t);
      offset = Offset(drop.from.dx * (1 - k), drop.from.dy * (1 - k * k));
      degrees = drop.degrees * (1 - k);
    } else {
      final q = min(1.0, (_fallen - _dropSeconds) / _reboundSeconds);
      final swing = sin(pi * q);
      offset = Offset(0, -_reboundHeight * swing * (1 - 0.3 * q));
      degrees = drop.lean * 0.6 * swing;
    }
    var opacity = (_fallen / _appearSeconds).clamp(0.0, 1.0);
    var shadow = Curves.easeInCubic.transform(t.clamp(0.0, 1.0));
    if (_isBroken) {
      opacity = _brokenOpacity;
      shadow = _brokenShadow / _brokenOpacity;
    }
    if (_crumbling case final age?) {
      final tremor =
          sin(age * 88 + rank * 2) * _trembleReach * min(1, age / 0.3);
      offset += Offset(tremor, -tremor.abs() * 0.8);
      opacity *=
          1 - ((age - _trembleSeconds) / _vanishSeconds).clamp(0.0, 1.0);
    }
    final reach = hudCqw * _unit / restScale;
    silhouette
      ..position = size / 2 + Vector2(offset.dx, offset.dy) * reach
      ..angle = degrees * degrees2Radians
      ..opacity = opacity
      ..shadowStrength = shadow;
  }
}
