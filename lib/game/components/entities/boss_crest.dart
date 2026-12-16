import 'dart:ui';

import 'package:flame/components.dart';

import '../../game_constants.dart';
import '../../systems/boss_bar_layout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';
import 'enemy_crest.dart';

/// La barre d'un boss, en haut de l'écran (bestiaire, vague 10, A33, B292,
/// B309) : son nom, sa barre de PV, ses statuts à gauche, ses pastilles à
/// droite. Posée sur le jeu, hors de son boss, elle ne suit aucun de ses
/// sursauts ; [isShown] la cache avec ses ornements.
class BossCrest extends Crest {
  BossCrest({required this.isShown})
      : super(
          CombatHealthBar.boss(),
          priority: GameConstants.priorityBossBar,
        );

  final bool Function() isShown;

  @override
  BossBarLayout get layout => _layout;
  BossBarLayout _layout = BossBarLayout.of(
    leftRoom: double.infinity,
    rightRoom: double.infinity,
  );

  String? _shownName;
  OutlinedLabel? _nameLabel;

  set bossName(String value) {
    if (value == _shownName) return;
    _shownName = value;
    _nameLabel = OutlinedLabel(
      value,
      fontSize: bossNameFontSize,
      color: _nameColor,
      stroke: bossNameStroke,
    );
  }

  static const Color _nameColor = Color(0xFFFFECB3);

  /// Se pose au milieu du bord haut d'un écran large de [screenWidth], à
  /// l'unité [u] du HUD, dans la place [room] que le HUD laisse.
  void layOut({
    required double screenWidth,
    required double u,
    required ({double left, double right}) room,
  }) {
    _layout = BossBarLayout.of(
      leftRoom: room.left,
      rightRoom: room.right,
      valueWidths: pipWidths,
      countPips: countPips,
    );
    position = Vector2(screenWidth / 2, 0);
    scale = Vector2.all(u * _layout.scale);
    bar
      ..position = Vector2(_layout.bar.left, _layout.bar.top)
      ..length = _layout.bar.width;
    placePips();
  }

  @override
  void renderTree(Canvas canvas) {
    if (isShown()) super.renderTree(canvas);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _nameLabel?.paintCentered(canvas, const Offset(0, bossNameY));
  }
}
