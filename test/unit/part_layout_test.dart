import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/arc_layout.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/boss_bar_layout.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/game/systems/part_layout.dart';

/// Les piles des membres d'un ennemi fait de parties (biomes, vague 4, F24).
void main() {
  const screens = [Size(1920, 1080), Size(1000, 460)];

  /// Tout ce qu'une pile montre : barre, pastilles, soutiens, [statuses]
  /// statuts et, passe trois, son « +N ».
  List<Rect> rectsOf(PartLayout layout, List<double> pips, int marks, int statuses) => [
        layout.bar,
        ...layout.pips(pips, const {}),
        for (var i = 0; i < marks; i++) layout.supportMark(i),
        for (final center in layout.iconCenters(min(statuses, shownStatusCount)))
          Rect.fromCenter(center: center, width: statusPitch, height: statusPitch),
        if (statuses > shownStatusCount) layout.morePill,
      ];

  Rect boundsOf({List<double> pips = const [14], int marks = 0, int statuses = 0}) =>
      rectsOf(
        PartLayout(valueWidths: pips, countPips: const {}, marks: marks),
        pips,
        marks,
        statuses,
      ).reduce((a, b) => a.expandToInclude(b));

  List<Rect> shown(
    ({List<Offset> origins, double unit}) placed,
    List<Rect> stacks,
  ) =>
      [
        for (final (i, stack) in stacks.indexed)
          Rect.fromLTRB(
            placed.origins[i].dx + stack.left * placed.unit,
            placed.origins[i].dy + stack.top * placed.unit,
            placed.origins[i].dx + stack.right * placed.unit,
            placed.origins[i].dy + stack.bottom * placed.unit,
          ),
      ];

  void expectApartOnScreen(List<Rect> rects, Size screen, String reason) {
    for (var i = 0; i < rects.length; i++) {
      expect(rects[i].left, greaterThanOrEqualTo(-1e-6), reason: reason);
      expect(rects[i].right, lessThanOrEqualTo(screen.width + 1e-6), reason: reason);
      expect(rects[i].top, greaterThanOrEqualTo(-1e-6), reason: reason);
      for (var j = i + 1; j < rects.length; j++) {
        expect(rects[i].overlaps(rects[j]), isFalse, reason: '$reason, $i et $j');
      }
    }
  }

  test('dans une pile, rien n en couvre une autre part', () {
    for (final marks in [0, 1, 2]) {
      for (final pips in [
        <double>[],
        [14.0],
        [14.0, 30.0],
      ]) {
        for (final statuses in [0, 1, 3, 5]) {
          final layout =
              PartLayout(valueWidths: pips, countPips: const {}, marks: marks);
          final icons = min(statuses, shownStatusCount);
          final rects = [
            layout.bar,
            ...layout.pips(pips, const {}),
            for (var i = 0; i < marks; i++) layout.supportMark(i),
            if (icons > 0)
              Rect.fromPoints(
                layout.iconCenters(icons).first - const Offset(23, 23),
                layout.iconCenters(icons).last + const Offset(23, 23),
              ),
          ];
          for (var i = 0; i < rects.length; i++) {
            for (var j = i + 1; j < rects.length; j++) {
              expect(rects[i].overlaps(rects[j]), isFalse,
                  reason: '$marks soutiens, $pips, $statuses statuts');
            }
          }
          if (statuses > shownStatusCount) {
            for (final rect in rects.take(rects.length - 1)) {
              expect(rect.overlaps(layout.morePill), isFalse);
            }
          }
        }
      }
    }
  });

  test('de bas en haut : la barre, l intention, les statuts, dans la hauteur '
      'gardee', () {
    final layout =
        PartLayout(valueWidths: const [14], countPips: const {}, marks: 1);
    final pip = layout.pips(const [14], const {}).single;
    expect(layout.bar.bottom, lessThan(0));
    expect(pip.bottom, lessThan(layout.bar.top));
    expect(layout.supportMark(0).left, greaterThan(pip.right));
    expect(layout.iconCenters(1).single.dy + statusPitch / 2, lessThan(pip.top));
    expect(
      boundsOf(statuses: 5, marks: 2).top,
      greaterThanOrEqualTo(-PartLayout.reservedHeight),
    );
  });

  test('deux, trois ou quatre membres, a toute charge : aucune pile n en '
      'couvre une autre ni ne sort de l ecran', () {
    final random = Random(7);
    for (final screen in screens) {
      final u = hudUnitFor(screen.height);
      for (var run = 0; run < 400; run++) {
        final count = 2 + random.nextInt(3);
        final crowns = [
          for (var i = 0; i < count; i++)
            Offset(
              screen.width * (0.3 + 0.4 * random.nextDouble()),
              screen.height * (0.2 + 0.2 * random.nextDouble()),
            ),
        ];
        final stacks = [
          for (var i = 0; i < count; i++)
            boundsOf(
              pips: [for (var k = 0; k <= random.nextInt(3); k++) 14.0 + 20 * k],
              marks: random.nextInt(3),
              statuses: random.nextInt(7),
            ),
        ];
        final placed = placePartStacks(
          crowns: crowns,
          stacks: stacks,
          u: u,
          screenWidth: screen.width,
          top: bossNameBottom * u,
        );
        expectApartOnScreen(shown(placed, stacks), screen, '$screen, tirage $run');
        // Chacune garde son rang : la pile de gauche est a la tete de gauche.
        for (var i = 0; i < count; i++) {
          for (var j = 0; j < count; j++) {
            if (crowns[i].dx < crowns[j].dx) {
              expect(placed.origins[i].dx, lessThan(placed.origins[j].dx));
            }
          }
        }
      }
    }
  });

  test('des piles qui ne se genent pas restent sur leur tete', () {
    final stacks = [boundsOf(statuses: 2), boundsOf(statuses: 2)];
    const crowns = [Offset(500, 300), Offset(900, 340)];
    final placed = placePartStacks(
      crowns: crowns,
      stacks: stacks,
      u: 1,
      screenWidth: 1920,
      top: 30,
    );
    expect(placed.origins, crowns);
    expect(placed.unit, 1);
  });

  test('deux piles trop proches se partagent l ecart, et ne changent pas de '
      'hauteur', () {
    final stacks = [boundsOf(), boundsOf()];
    final placed = placePartStacks(
      crowns: const [Offset(950, 300), Offset(970, 340)],
      stacks: stacks,
      u: 1,
      screenWidth: 1920,
      top: 30,
    );
    expect((placed.origins[0].dx + placed.origins[1].dx) / 2, closeTo(960, 1e-6));
    expect(
      placed.origins[1].dx - placed.origins[0].dx,
      closeTo(stacks[0].width + partStackGap, 1e-6),
    );
    expect([for (final origin in placed.origins) origin.dy], [300, 340]);
  });

  test('la hauteur que l arc garde suffit : la pile du plus haut membre reste '
      'sur sa tete, sous le nom', () {
    for (final screen in screens) {
      final s = BoardUnit.of(screen, 1).s;
      final u = hudUnitFor(screen.height);
      const beast = 460.0;
      final arc = placeAroundBoss(
        [
          ArcEntity(
            left: 250,
            right: 250,
            height: beast,
            stack: partsArcStack(hudUnit: u, s: s),
          ),
        ],
        boss: 0,
        bandHalfWidth: arcBandHalfWidth(screen.width, s),
        screenHalfWidth: screen.width / (2 * s),
        stackHalfWidth: enemyBarSize.width / 2,
        guard: boardTopGuard(hudUnit: u, s: s),
      );
      final crown = Offset(
        screen.width / 2,
        (arc.feet.single.dy - beast * arc.k) * s,
      );
      final full = boundsOf(statuses: 5, marks: 2);
      final placed = placePartStacks(
        crowns: [crown],
        stacks: [full],
        u: u,
        screenWidth: screen.width,
        top: bossNameBottom * u,
      );
      expect(placed.origins.single.dy, closeTo(crown.dy, 1e-6), reason: '$screen');
    }
  });

  test('le cou est au milieu de ce que la tete partage avec le corps, ou de la '
      'tete si elle ne le touche pas', () {
    const body = Rect.fromLTRB(40, 100, 200, 300);
    expect(
      neckOf(const Rect.fromLTRB(0, 60, 80, 140), body: body),
      const Offset(60, 120),
    );
    expect(
      neckOf(const Rect.fromLTRB(300, 0, 340, 20), body: body),
      const Offset(320, 10),
    );
  });
}
