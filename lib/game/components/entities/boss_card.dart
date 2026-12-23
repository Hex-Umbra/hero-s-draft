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

/// La place que le HUD laisse en haut de l'écran autour du nom de [boss], en px
/// réf.
({double left, double right}) bossTopRoom(EnemyCard boss) {
  final game = boss.game;
  final run = game.currentRunState;
  final label =
      run == null ? '' : boss.l10n.actLevel(run.act, run.currentLevel);
  final context = game.buildContext;
  final textScaler = context == null
      ? TextScaler.noScaling
      : MediaQuery.textScalerOf(context);
  return hudTopCenterRoom(
    Size(game.size.x, game.size.y),
    labelWidth: OutlinedLabel(
      label,
      fontSize: textScaler.scale(hudActLevelFontSize),
      color: OrnamentColors.amber,
    ).size.width,
  );
}

/// Un boss sur le plateau (bestiaire, vague 10, A31 à A35) : au centre de
/// l'arc, sans pile sur sa tête ni marque de tier ; sa barre, en haut de
/// l'écran, est dans sa zone comme la pile d'un autre ennemi.
class BossCard extends EnemyCard with BoardCrestBearer {
  BossCard({
    required super.instance,
    required super.metrics,
    required super.onTapEnemy,
  }) : super(markPath: null, markPixels: Size.zero);

  @override
  late final BossCrest boardCrest = BossCrest(
    isShown: () => ornaments.isVisible,
  );

  @override
  double get arcStack => data.bearsLaw
      ? bossLawStack(hudUnit: game.hudUnit, s: game.boardUnit.s)
      : bossHeadClearance;

  @override
  bool get holdsCenter => true;

  /// La barre se relit avec ses pastilles, l'écran et la langue : sur un écran
  /// étroit, sa largeur en dépend.
  void _layOutBar() {
    boardCrest
      ..bossName = data.getName(activeLocale)
      ..layOut(
        screenWidth: game.size.x,
        u: game.hudUnit,
        room: bossTopRoom(this),
      );
  }

  @override
  void refreshIntent() {
    super.refreshIntent();
    if (isCrestMounted) _layOutBar();
  }

  @override
  void place(Vector2 feet, {required int depth, bool glide = false}) {
    super.place(feet, depth: depth, glide: glide);
    if (isCrestMounted) _layOutBar();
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

  /// Sur sa couronne, mais sous sa barre et sa loi, que ses textes ne couvrent
  /// pas.
  @override
  Vector2 get pileTop => Vector2(
        crown.x,
        math.max(
          crown.y,
          ornamentToScreen(boardCrest.lawBounds ?? boardCrest.layout.morePill)
              .bottom,
        ),
      );
}
