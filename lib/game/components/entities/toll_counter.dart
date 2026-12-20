import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../models/enemy_instance.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/hud_layout.dart';
import '../visual_effects/debris_burst.dart';
import '../widgets/ornament_paint.dart';
import 'enemy_card.dart';

/// Le compte d'une cloche, posé sur elle (biomes, vague 2, C31) : les cartes
/// jouées sur celles qu'il faut, un point par carte, en rouge à la dernière
/// avant le glas ; après lui, « se tait ». Il ne montre que l'état que [show]
/// lui donne, celui que son porteur vient de montrer, et ne prend aucun appui.
class TollCounter extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  TollCounter(this._owner)
      : _shown = _owner.instance,
        super(priority: GameConstants.priorityTollCounter);

  final EnemyCard _owner;
  EnemyInstance _shown;

  /// Ses mesures, en pixels d'art : celles de la page du combat, où un
  /// centième de la largeur en vaut [hudCqw]. Le haut du compte et son axe se
  /// comptent depuis les pieds du porteur, pour suivre la cloche sur tout écran.
  static final Vector2 _fromFeet = Vector2(165, -234);
  static const double _fontSize = 3.1 * hudCqw;
  static const double _lineHeight = 1.1 * _fontSize;
  static const double _dot = 0.75 * hudCqw;
  static const double _dotPitch = _dot + 0.28 * hudCqw;
  static const double _dotRing = 0.1 * hudCqw;
  static const double _dotsAxis = _lineHeight + 0.3 * hudCqw + _dot / 2;

  /// Le milieu de la cloche, d'où partent ses éclats.
  static final Vector2 _bellHeart = Vector2(0, 144);

  static const Color _ink = Color(0xFFFFF3C9);
  static const Color _gold = Color(0xFFFFD071);
  static const Color _alarm = Color(0xFFFF8A6B);
  static const Color _dotFill = Color(0xFF1A1408);

  static const double _popSeconds = 0.12;
  static const double _popScale = 1.14;

  /// Le temps que le compte plein reste après le glas, avant « se tait ».
  static const double _tollSeconds = 1.5;

  late OutlinedLabel _label;
  int _lit = 0;
  int _dots = 0;
  bool _alarmed = false;

  double _popLeft = 0;
  double _tollLeft = 0;

  @override
  void onLoad() => _write();

  /// Montre la cloche de [next]. Au glas, dont l'état compte déjà zéro, le
  /// compte plein se voit d'abord.
  void show(EnemyInstance next) {
    final before = _shown;
    _shown = next;
    if (next.bell.tolls > before.bell.tolls) {
      final threshold = before.cardsToToll!;
      _writeCount(max(threshold, before.bell.count + 1), threshold);
      _popLeft = _popSeconds;
      _tollLeft = _tollSeconds;
      game.add(
        DebrisBurst(
          position: positionOf(_bellHeart),
          unit: game.hudUnit,
          colors: DebrisBurst.gold,
          count: 14,
        ),
      );
      return;
    }
    if (_tollLeft > 0) return;
    if (next.bell.count > before.bell.count) _popLeft = _popSeconds;
    _write();
  }

  void _write() {
    if (_shown.bell.isSilent) {
      _writeFace(_owner.l10n.tollSilent, lit: 0, dots: 0, alarmed: false);
    } else {
      _writeCount(_shown.bell.count, _shown.cardsToToll!);
    }
  }

  void _writeCount(int count, int threshold) => _writeFace(
        '$count/$threshold',
        lit: count,
        dots: threshold,
        alarmed: count + 1 >= threshold,
      );

  void _writeFace(
    String text, {
    required int lit,
    required int dots,
    required bool alarmed,
  }) {
    _label = OutlinedLabel(
      text,
      fontSize: _fontSize,
      color: alarmed ? _alarm : _ink,
      stroke: 3,
    );
    _lit = lit;
    _dots = dots;
    _alarmed = alarmed;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _popLeft = max(0, _popLeft - dt);
    if (_tollLeft > 0) {
      _tollLeft -= dt;
      if (_tollLeft <= 0) _write();
    }
    final unit = _owner.restScale;
    position = _owner.restPosition + _fromFeet * unit;
    // Sur un écran étroit, où la cloche touche le bord, le compte reste entier.
    final halfWidth = max(_label.size.width, _dots * _dotPitch) / 2;
    position.x = min(position.x, game.size.x - halfWidth * unit);
    scale = Vector2.all(unit * (_popLeft > 0 ? _popScale : 1));
  }

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void render(Canvas canvas) {
    _label.paintCentered(canvas, const Offset(0, _lineHeight / 2));
    final color = _alarmed ? _alarm : _gold;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _dotRing
      ..color = color;
    for (var i = 0; i < _dots; i++) {
      final center = Offset((i - (_dots - 1) / 2) * _dotPitch, _dotsAxis);
      canvas
        ..drawCircle(
          center,
          _dot / 2,
          Paint()..color = i < _lit ? color : _dotFill,
        )
        ..drawCircle(center, (_dot - _dotRing) / 2, ring);
    }
  }
}
