import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../game_constants.dart';
import '../../systems/hud_layout.dart';

/// Une gerbe d'éclats carrés qui montent puis retombent (biomes, vague 2, C46),
/// celle de la maquette (`docs/presentations/2026-12-20_gestes_des_boss`,
/// `eclats`) : [colors] dit la matière. Ses mesures sont en px réf de HUD, que
/// [scale] porte à l'écran.
class DebrisBurst extends PositionComponent {
  DebrisBurst({
    required super.position,
    required double unit,
    required List<Color> colors,
    required int count,
    double force = 1,
  }) : super(
          scale: Vector2.all(unit),
          priority: GameConstants.priorityFloatingText,
        ) {
    final random = Random();
    _shards = [
      for (var i = 0; i < count; i++)
        _Shard.launched(random, colors[random.nextInt(colors.length)], force),
    ];
  }

  /// La terre de la fosse.
  static const List<Color> earth = [
    Color(0xFF6B4A30),
    Color(0xFF8A6140),
    Color(0xFF4A3322),
    Color(0xFFA87B52),
  ];

  /// Le bronze doré d'une cloche, et la pierre du sol.
  static const List<Color> gold = [
    Color(0xFFFFD071),
    Color(0xFFE2C781),
    Color(0xFFB0914C),
  ];
  static const List<Color> stone = [
    Color(0xFF8FA78F),
    Color(0xFF6D8A80),
    Color(0xFF49636A),
    Color(0xFFB9C9A6),
  ];


  /// L'os d'un ennemi tombé en pièces.
  static const List<Color> bone = [
    Color(0xFFE8DEBB),
    Color(0xFFCDBF98),
    Color(0xFFAB9A78),
  ];

  late final List<_Shard> _shards;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_shards.every((shard) => _age >= shard.seconds)) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    for (final shard in _shards) {
      shard.paint(canvas, _age);
    }
  }
}

/// Un éclat : son côté, sa vitesse et sa durée, en px réf et en secondes.
class _Shard {
  _Shard.launched(Random random, Color color, double force)
      : _side = (0.28 + 0.5 * random.nextDouble()) * hudCqw,
        _startX = (random.nextDouble() - 0.5) * 5 * hudCqw,
        _velocity = Offset.fromDirection(
          -pi * (0.12 + 0.76 * random.nextDouble()),
          (11 + 21 * random.nextDouble()) * force * hudCqw,
        ),
        seconds = 0.45 + 0.35 * random.nextDouble(),
        _paint = Paint()..color = color;

  static const double _gravity = 45 * hudCqw;

  /// Où un éclat s'arrête de tomber, sous son départ.
  static const double _ground = 1.6 * hudCqw;

  final double _side;
  final double _startX;
  final Offset _velocity;
  final double seconds;
  final Paint _paint;

  void paint(Canvas canvas, double age) {
    if (age >= seconds) return;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(
          _startX + _velocity.dx * age,
          min(_ground, _velocity.dy * age + _gravity * age * age),
        ),
        width: _side,
        height: _side,
      ),
      _paint
        ..color = _paint.color.withValues(
          alpha: 1 - Curves.easeInCubic.transform(age / seconds),
        ),
    );
  }
}
