import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' show MediaQuery, TextScaler;

import '../../systems/boss_bar_layout.dart';
import '../../systems/hud_layout.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';
import 'boss_crest.dart';
import 'enemy_card.dart';
import 'enemy_crest.dart';

/// Un boss sur le plateau (bestiaire, vague 10, A31 à A35) : au centre de
/// l'arc, sans pile sur sa tête ni marque de tier ; sa barre, en haut de
/// l'écran, est dans sa zone comme la pile d'un autre ennemi.
class BossCard extends EnemyCard {
  BossCard({
    required super.instance,
    required super.metrics,
    required super.onTapEnemy,
  }) : super(markPath: null, markPixels: Size.zero);

  late final BossCrest _bossCrest = BossCrest(
    isShown: () => ornaments.isVisible,
  );
  bool _barMounted = false;

  @override
  double get arcStack => bossHeadClearance;

  @override
  bool get holdsCenter => true;

  @override
  Crest mountCrest() {
    game.add(_bossCrest);
    _barMounted = true;
    return _bossCrest;
  }

  /// La barre se relit avec ses pastilles, l'écran et la langue : sur un écran
  /// étroit, sa largeur en dépend.
  void _layOutBar() {
    final run = game.currentRunState;
    final label = run == null ? '' : l10n.actLevel(run.act, run.currentLevel);
    final context = game.buildContext;
    final textScaler = context == null
        ? TextScaler.noScaling
        : MediaQuery.textScalerOf(context);
    _bossCrest
      ..bossName = data.getName(activeLocale)
      ..layOut(
        screenWidth: game.size.x,
        u: game.hudUnit,
        room: hudTopCenterRoom(
          Size(game.size.x, game.size.y),
          labelWidth: OutlinedLabel(
            label,
            fontSize: textScaler.scale(hudActLevelFontSize),
            color: OrnamentColors.amber,
          ).size.width,
        ),
      );
  }

  @override
  void refreshIntent() {
    super.refreshIntent();
    if (_barMounted) _layOutBar();
  }

  @override
  void place(Vector2 feet, {required int depth, bool glide = false}) {
    super.place(feet, depth: depth, glide: glide);
    if (_barMounted) _layOutBar();
  }

  /// Quatre statuts, l'Armure comprise (A33).
  @override
  StatusSplit splitStatuses(
    ({List<StatusReadout> left, List<StatusReadout> right}) readout, {
    required List<StatusReadout> traits,
    required StatusReadout? phase,
  }) =>
      statusIcons(
        readout,
        traits: traits,
        phase: phase,
        armor: StatusReadout.ofArmor(stats.armure, l10n),
        places: bossStatusPlaces,
      );

  @override
  List<Rect> get ornamentRects =>
      _barMounted ? _bossCrest.zoneRects : const [];

  @override
  ({Vector2 origin, double scale}) get ornamentFrame =>
      (origin: _bossCrest.position, scale: _bossCrest.scale.x);

  @override
  ({CrestLayout layout, Vector2 origin, double scale}) get drawerFrame => (
        layout: _bossCrest.layout,
        origin: ornamentFrame.origin,
        scale: ornamentFrame.scale,
      );

  /// Sur sa couronne, mais sous sa barre, que ses textes ne couvrent pas.
  @override
  Vector2 get pileTop => Vector2(
        crown.x,
        math.max(
          crown.y,
          ornamentToScreen(_bossCrest.layout.morePill).bottom,
        ),
      );

  @override
  void onRemove() {
    _bossCrest.removeFromParent();
    super.onRemove();
  }
}
