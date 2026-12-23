import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/extensions.dart';

import '../../../models/data/sprite_facing.dart';
import '../../systems/arc_layout.dart';
import '../../systems/boss_bar_layout.dart';
import '../../systems/enemy_gaze.dart';
import '../../systems/hud_layout.dart';
import '../../systems/part_layout.dart';
import '../visual_effects/debris_burst.dart';
import 'boss_card.dart';
import 'boss_crest.dart';
import 'enemy_card.dart';
import 'enemy_crest.dart';
import 'part_card.dart';

/// Le corps d'un ennemi fait de parties (biomes, vague 4, F23, F24) : l'arc le
/// place pour la bête entière, et ses membres se posent sur ses pieds, à son
/// échelle. Il n'est pas un ennemi du plateau : rien ne le vise, il ne montre
/// que son nom, en haut de l'écran. Il pose aussi leurs piles et dessine leurs
/// ombres, et s'efface avec le dernier.
class PartedBody extends EnemyCard {
  PartedBody({required super.instance, required super.metrics})
      : super(
          onTapEnemy: _ignoreTap,
          markPath: null,
          markPixels: Size.zero,
        );

  static void _ignoreTap(EnemyCard _, int _) {}

  /// Ses membres, perdus compris, dans l'ordre de son fichier : l'emprise de la
  /// bête, donc sa taille, ne change pas quand elle en perd un.
  final List<PartCard> _members = [];

  /// Ceux qui tiennent encore.
  final List<PartCard> _parts = [];

  final BossName _name = BossName();

  /// Reçoit [part] sur ses épaules.
  PartCard adopt(PartCard part) {
    _members.add(part);
    _parts.add(part);
    return part;
  }

  @override
  bool get holdsCenter => data.boss != null;

  @override
  int get depthSlots => 1 + data.members.length;

  @override
  double get arcStack =>
      partsArcStack(
        hudUnit: game.hudUnit,
        s: game.boardUnit.s,
        law: data.members.any((member) => member.bearsLaw),
      );

  @override
  ArcEntity arcEntity(SpriteFacing gaze) {
    final mirrored = isMirrored(drawnFacing, gaze);
    final beast = [
      for (final card in [this, ..._members])
        PartCard.boxOnFeetOf(card.metricsWhen(mirrored: mirrored)),
    ].reduce((a, b) => a.expandToInclude(b));
    return ArcEntity(
      left: -beast.left,
      right: beast.right,
      height: -beast.top,
      stack: arcStack,
      scale: growth,
    );
  }

  @override
  Crest? mountCrest() {
    game.add(_name);
    return null;
  }

  @override
  List<Rect> get ornamentRects => const [];

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void look(SpriteFacing gaze) {
    super.look(gaze);
    for (final part in _members) {
      part.turnSprite(mirrored: isTurned);
    }
  }

  /// Le premier membre est devant les autres, tous sont devant lui.
  @override
  void place(Vector2 feet, {required int depth, bool glide = false}) {
    super.place(feet, depth: depth, glide: glide);
    for (final (i, part) in _parts.indexed) {
      part.place(feet, depth: depth + _parts.length - i);
    }
    _carry();
    _placeName();
  }

  void _placeName() {
    _name.text = data.getName(activeLocale);
    final (:left, :right) = bossTopRoom(this);
    final width = _name.labelWidth;
    final fit = width == 0 ? 1.0 : 2 * min(left, right) / width;
    _name
      ..position = Vector2(game.size.x / 2, 0)
      ..scale = Vector2.all(game.hudUnit * min(1, fit));
  }

  /// Ses effets d'abord, puis ses membres où il est : aucune image ne les
  /// montre séparés.
  @override
  void updateTree(double dt) {
    super.updateTree(dt);
    _carry();
    _placeStacks(dt);
  }

  void _carry() {
    for (final part in _parts) {
      part
        ..position.setFrom(position)
        ..scale.setFrom(scale);
    }
  }

  /// La vitesse à laquelle une pile rejoint sa place neuve, par seconde.
  static const double _stackSpeed = 14;

  /// À moins de cet écart de sa place, en px, une pile y est.
  static const double _stackReach = 0.5;

  /// La taille de l'écran où les piles sont posées : une autre, et elles sautent
  /// à leurs places au lieu d'y glisser.
  final Vector2 _stacksScreen = Vector2.zero();

  /// Vrai tant qu'une pile glisse.
  bool _stacksGlide = false;

  /// Pose les piles de ses membres, où ils sont au repos : une secousse ne les
  /// emporte pas. Arrêtées, le survol se relit : elles ont bougé sous un
  /// pointeur peut-être immobile.
  void _placeStacks(double dt) {
    final shown = [
      for (final part in _parts)
        if (part.isCrestMounted) part,
    ];
    final placed = placePartStacks(
      crowns: [
        for (final part in shown)
          restPosition.toOffset() + part.boxOnFeet.topCenter * restScale,
      ],
      stacks: [for (final part in shown) part.boardCrest.bounds],
      u: game.hudUnit,
      screenWidth: game.size.x,
      top: bossNameBottom * game.hudUnit,
    );
    final jump = _stacksScreen != game.size;
    _stacksScreen.setFrom(game.size);
    final wereGliding = _stacksGlide;
    _stacksGlide = false;
    for (final (i, part) in shown.indexed) {
      final crest = part.boardCrest;
      final target = placed.origins[i].toVector2();
      final left = target - crest.position;
      if (jump || !crest.isPlaced || left.length < _stackReach) {
        crest.position = target;
      } else {
        crest.position += left * (1 - exp(-_stackSpeed * dt));
        _stacksGlide = true;
      }
      crest
        ..scale = Vector2.all(placed.unit)
        ..isPlaced = true;
    }
    if (wereGliding && !_stacksGlide) game.refreshEntityHover();
  }

  final Paint _shadowPaint = Paint();

  /// Les ombres de ses membres, au sol, sous la sienne et toutes les créatures.
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.save();
    if (isTurned) {
      canvas
        ..translate(size.x, 0)
        ..scale(-1, 1);
    }
    final drawn = metricsWhen(mirrored: false);
    for (final part in _members) {
      final opacity = part.shadowOpacity * silhouette.paint.color.a;
      if (opacity == 0) continue;
      final on = part.metricsWhen(mirrored: false);
      Sprite(game.images.fromCache(part.shadowPath)).render(
        canvas,
        position: Vector2(
          (drawn.feetX - on.feetX).toDouble(),
          (drawn.ground - on.ground).toDouble(),
        ),
        overridePaint: _shadowPaint
          ..color = Color.fromRGBO(255, 255, 255, opacity)
          ..filterQuality = silhouette.paint.filterQuality,
      );
    }
    canvas.restore();
  }

  /// Le temps qu'il met à s'effacer, après son dernier membre.
  static const double _fadeDelay = 0.2;
  static const double _fadeSeconds = 0.5;

  /// Perd [part], qui tombe de lui-même ; au dernier, la bête meurt.
  void lose(PartCard part) {
    _parts.remove(part);
    if (_parts.isEmpty) die();
  }

  /// Il quitte l'arc aussitôt, son nom avec lui, et s'efface pendant que son
  /// dernier membre tombe.
  @override
  void vanish() {
    game.partedBodies.remove(id);
    _name.removeFromParent();
    game
      ..add(
        DebrisBurst(
          position: bodyCenter,
          unit: game.hudUnit,
          colors: metrics.tints,
          count: 40,
          force: 1.35,
        ),
      )
      ..shake.jolt(1.3 * hudCqw * game.hudUnit);
    silhouette.add(
      OpacityEffect.to(
        0,
        EffectController(startDelay: _fadeDelay, duration: _fadeSeconds),
      ),
    );
    add(RemoveEffect(delay: _fadeDelay + _fadeSeconds));
  }

  @override
  void onRemove() {
    _name.removeFromParent();
    super.onRemove();
  }
}
