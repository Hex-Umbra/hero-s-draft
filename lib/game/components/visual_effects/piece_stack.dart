import 'dart:ui';

import 'package:flame/components.dart';

import '../../../models/data/enemy_piece.dart';

/// Les pièces de décor d'une créature (biomes, vague 3, E23, E24, M72), que
/// `SilhouetteFx` peint dans son canevas, sous elle et sur elle. L'entité dit
/// lesquelles se montrent ; celles qui tombent s'effacent d'elles-mêmes.
class PieceStack {
  static const double _fallSeconds = 0.4;

  /// La chute d'une pièce avant qu'elle ne disparaisse, en pixels d'art.
  static const double _fallHeight = 46;

  List<_StackedPiece> _pieces = const [];

  /// Montre [shown] et fait tomber [falling], dans l'ordre de [all] ; ce qui
  /// tombait déjà finit de tomber, le reste disparaît.
  void show(
    List<EnemyPiece> all, {
    required List<EnemyPiece> shown,
    required List<EnemyPiece> falling,
    required Sprite Function(String path) spriteOf,
  }) {
    final leaving = {
      for (final stacked in _pieces)
        if (stacked.fallAge != null) stacked.piece: stacked,
    };
    _pieces = [
      for (final piece in all)
        if (shown.contains(piece))
          _StackedPiece(piece, spriteOf(piece.path))
        else if (falling.contains(piece))
          _StackedPiece(piece, spriteOf(piece.path))..fallAge = 0
        else
          ?leaving[piece],
    ];
  }

  void clear() => _pieces = const [];

  /// Le coin haut gauche de l'image de [piece], de [width] par [height], pour
  /// une créature aux pieds en [feet] : centrée sur eux, sol contre sol.
  static Offset originOf(
    EnemyPiece piece, {
    required int width,
    required int height,
    required Offset feet,
  }) =>
      feet - Offset((width ~/ 2).toDouble(), (height - piece.ground).toDouble());

  void update(double dt) {
    if (_pieces.every((stacked) => stacked.fallAge == null)) return;
    for (final stacked in _pieces) {
      final age = stacked.fallAge;
      if (age != null) stacked.fallAge = age + dt;
    }
    _pieces = [
      for (final stacked in _pieces)
        if ((stacked.fallAge ?? 0) < _fallSeconds) stacked,
    ];
  }

  /// Peint les pièces de [layer], à l'opacité et au filtre de la créature.
  void paint(
    Canvas canvas,
    PieceLayer layer, {
    required Offset feet,
    required double opacity,
    required FilterQuality filterQuality,
  }) {
    for (final _StackedPiece(:piece, :sprite, :fallAge) in _pieces) {
      if (piece.layer != layer) continue;
      final fall = (fallAge ?? 0) / _fallSeconds;
      final size = sprite.srcSize;
      final origin = originOf(
        piece,
        width: size.x.toInt(),
        height: size.y.toInt(),
        feet: feet,
      );
      sprite.render(
        canvas,
        position: Vector2(origin.dx, origin.dy + _fallHeight * fall * fall),
        size: size,
        overridePaint: Paint()
          ..color = Color.fromRGBO(255, 255, 255, opacity * (1 - fall))
          ..filterQuality = filterQuality,
      );
    }
  }
}

/// Une pièce à l'écran ; [fallAge], le temps écoulé de sa chute, nul tant
/// qu'elle se montre.
class _StackedPiece {
  _StackedPiece(this.piece, this.sprite);

  final EnemyPiece piece;
  final Sprite sprite;
  double? fallAge;
}
