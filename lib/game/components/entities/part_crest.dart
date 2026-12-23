import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/part_layout.dart';
import '../../systems/intent_texts.dart';
import 'boss_crest.dart';
import 'combat_health_bar.dart';

/// La pile d'un membre (biomes, vague 4, F24) : sa barre, son intention et les
/// marques des soutiens, ses statuts. Le corps la pose (`PartedBody`).
class PartCrest extends BoardCrest {
  PartCrest({required super.isShown}) : super(CombatHealthBar.slim()) {
    bar.position = Vector2(_layout.bar.left, _layout.bar.top);
  }

  @override
  PartLayout get layout => _layout;
  PartLayout _layout = PartLayout();

  /// Vrai dès que le corps lui a donné une place : de là, elle glisse.
  bool isPlaced = false;

  /// Tout ce qu'elle montre, autour de sa couronne.
  Rect get bounds => zoneRects.reduce((a, b) => a.expandToInclude(b));

  @override
  void setIntent(List<IntentPip> pips, {required Color hoverColor}) {
    super.setIntent(pips, hoverColor: hoverColor);
    _compose();
  }

  @override
  void setSupportMarks(List<SupportMark> marks) {
    super.setSupportMarks(marks);
    _compose();
  }

  void _compose() {
    _layout = PartLayout(
      valueWidths: pipWidths,
      countPips: countPips,
      marks: supportMarkCount,
    );
    placePips();
  }
}
