import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/bone_layout.dart';
import 'package:roguelike_card_game/game/systems/boss_bar_layout.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/game/systems/part_layout.dart';

/// La place de la loi dans la pile de son porteur (biomes, vague 4, F25).
void main() {
  const lawWidth = 230.0;
  const pips = [24.0, 24.0];

  List<Rect> othersOf(CrestLayout layout) => [
        layout.bar,
        ...layout.pips(pips, const {}),
        for (final center in layout.iconCenters(shownStatusCount))
          Rect.fromCenter(center: center, width: statusPitch, height: statusPitch),
        layout.morePill,
        layout.supportMark(0),
      ];

  test('dans toute pile, la loi ne couvre rien d autre', () {
    for (final (name, layout) in <(String, CrestLayout)>[
      (
        'ennemi',
        EnemyStackLayout.of(crown: Offset.zero, markPixels: const Size(40, 12)),
      ),
      ('membre', PartLayout(valueWidths: pips, marks: 1)),
      ('os', BoneLayout(hourglass: true, broken: false)),
      for (final room in [900.0, 460.0])
        (
          'boss, $room',
          BossBarLayout.of(leftRoom: room, rightRoom: room, valueWidths: pips),
        ),
    ]) {
      final law = layout.law(lawWidth);
      expect(law.width, greaterThan(lawWidth), reason: name);
      expect(law.center.dx, moreOrLessEquals(layout.bar.center.dx), reason: name);
      for (final (i, other) in othersOf(layout).indexed) {
        expect(law.overlaps(other), isFalse, reason: '$name, $i');
      }
    }
  });

  test('l arc garde la place de la loi au-dessus de la tete d un boss', () {
    for (final screen in const [Size(1920, 1080), Size(1000, 460)]) {
      final s = BoardUnit.of(screen, 1).s;
      final u = hudUnitFor(screen.height);
      final law =
          BossBarLayout.of(leftRoom: 900, rightRoom: 900).law(lawWidth);
      final headTop =
          (boardTopGuard(hudUnit: u, s: s) + bossLawStack(hudUnit: u, s: s)) * s;
      expect(headTop, greaterThan(law.bottom * u), reason: '$screen');
    }
  });
}
