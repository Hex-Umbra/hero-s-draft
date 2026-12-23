import 'dart:ui';

import 'package:flame/components.dart';

import '../../game_constants.dart';
import '../../systems/boss_bar_layout.dart';
import '../../systems/ornament_layout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';
import 'enemy_card.dart';
import 'enemy_crest.dart';

/// Le nom d'un boss, au milieu du bord haut de l'écran (A33) : au-dessus de sa
/// barre, ou seul pour un boss fait de parties (biomes, vague 4, F24).
class BossName extends PositionComponent {
  BossName() : super(priority: GameConstants.priorityBossBar);

  static const Color _color = Color(0xFFFFECB3);

  String? _shown;
  OutlinedLabel? _label;

  /// Sa largeur, en px réf.
  double get labelWidth => _label?.size.width ?? 0;

  set text(String value) {
    if (value == _shown) return;
    _shown = value;
    _label = OutlinedLabel(
      value,
      fontSize: bossNameFontSize,
      color: _color,
      stroke: bossNameStroke,
    );
  }

  @override
  void render(Canvas canvas) =>
      _label?.paintCentered(canvas, const Offset(0, bossNameY));
}

/// Une pile posée sur le jeu, hors de son ennemi : elle ne suit aucun de ses
/// sursauts ; [isShown] la cache avec ses ornements.
abstract class BoardCrest extends Crest {
  BoardCrest(super.bar, {required this.isShown})
      : super(priority: GameConstants.priorityBossBar);

  final bool Function() isShown;

  @override
  void renderTree(Canvas canvas) {
    if (isShown()) super.renderTree(canvas);
  }
}

/// Un ennemi dont la pile est une [BoardCrest], que sa zone, ses textes et son
/// tiroir suivent où elle se pose.
mixin BoardCrestBearer on EnemyCard {
  BoardCrest get boardCrest;

  /// Vrai dès que la pile est posée.
  bool get isCrestMounted => _crestMounted;
  bool _crestMounted = false;

  @override
  Crest mountCrest() {
    game.add(boardCrest);
    _crestMounted = true;
    return boardCrest;
  }

  @override
  List<Rect> get ornamentRects =>
      _crestMounted ? boardCrest.zoneRects : const [];

  @override
  ({Vector2 origin, double scale}) get ornamentFrame =>
      (origin: boardCrest.position, scale: boardCrest.scale.x);

  @override
  ({CrestLayout layout, Vector2 origin, double scale}) get drawerFrame => (
        layout: boardCrest.layout,
        origin: boardCrest.position,
        scale: boardCrest.scale.x,
      );

  @override
  void onRemove() {
    boardCrest.removeFromParent();
    super.onRemove();
  }
}

/// La barre d'un boss, en haut de l'écran (bestiaire, vague 10, A33, B292,
/// B309) : son nom, sa barre de PV, ses statuts à gauche, ses pastilles à
/// droite.
class BossCrest extends BoardCrest {
  BossCrest({required super.isShown}) : super(CombatHealthBar.boss()) {
    add(_name);
  }

  @override
  BossBarLayout get layout => _layout;
  BossBarLayout _layout = BossBarLayout.of(
    leftRoom: double.infinity,
    rightRoom: double.infinity,
  );

  final BossName _name = BossName();
  set bossName(String value) => _name.text = value;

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
}
