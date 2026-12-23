import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/fault_scale.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';

/// La géométrie de la balance des fautes (biomes, vague 4, F26, M81).
void main() {
  /// Le héros de tout écran : ses pieds sur la ligne du plateau, haut de 330
  /// pixels d'art.
  const heroHeight = 330.0;

  Offset crownOn(Size screen, double s) => BoardUnit.of(screen, 1).toScreen(
        const Offset(960, heroFeetRefY),
        screenWidth: screen.width,
      ) -
      Offset(0, heroHeight * s);

  FaultScaleLayout scaleOn(Size screen, int faults) {
    final s = BoardUnit.of(screen, 1).s;
    return FaultScaleLayout.of(
      crown: crownOn(screen, s),
      s: s,
      hudUnit: hudUnitFor(screen.height),
      screenWidth: screen.width,
      angle: faultScaleAngle(faults),
    );
  }

  const screens = [Size(1920, 1080), Size(1000, 460)];

  test('droite sans faute, penchee a une, au plus bas des deux', () {
    expect(faultScaleAngle(0), 0);
    expect(faultScaleAngle(1), greaterThan(0));
    expect(faultScaleAngle(2), greaterThan(faultScaleAngle(1)));
    for (final faults in [3, 7, 40]) {
      expect(faultScaleAngle(faults), faultScaleAngle(2), reason: '$faults');
    }
  });

  test('sans faute, les deux plateaux pendent a la meme hauteur, a egale '
      'distance du heros', () {
    for (final screen in screens) {
      final scale = scaleOn(screen, 0);
      expect(scale.leftPan.dy, moreOrLessEquals(scale.rightPan.dy));
      expect(
        screen.width / 2 - scale.leftPan.dx,
        moreOrLessEquals(scale.rightPan.dx - screen.width / 2),
      );
    }
  });

  test('chaque faute descend le plateau de droite d autant qu elle leve '
      'l autre ; les deux pendent a plomb du fleau', () {
    for (final screen in screens) {
      final level = scaleOn(screen, 0);
      for (final faults in [1, 2]) {
        final scale = scaleOn(screen, faults);
        final before = scaleOn(screen, faults - 1);
        expect(scale.rightPan.dy, greaterThan(before.rightPan.dy));
        expect(
          scale.rightPan.dy - level.rightPan.dy,
          moreOrLessEquals(level.leftPan.dy - scale.leftPan.dy),
        );
        expect(scale.rightPan.dx, moreOrLessEquals(scale.rightEnd.dx));
        expect(scale.leftPan.dx, moreOrLessEquals(scale.leftEnd.dx));
      }
    }
  });

  test('la balance suit le heros, et rien d elle ne sort de l ecran, compte '
      'compris, meme sur un ecran etroit', () {
    for (final screen in [...screens, const Size(500, 460)]) {
      for (final faults in [0, 1, 2]) {
        final scale = scaleOn(screen, faults);
        final u = hudUnitFor(screen.height);
        expect(scale.pivot.dx, moreOrLessEquals(screen.width / 2));
        final reach = [
          for (final pan in [scale.leftPan, scale.rightPan])
            Rect.fromCircle(center: pan, radius: faultScalePan * scale.unit),
          Rect.fromLTWH(
            scale.countLeft.dx,
            scale.countLeft.dy,
            faultCountRoom * u,
            1,
          ),
        ];
        for (final rect in reach) {
          expect(rect.left, greaterThanOrEqualTo(0), reason: '$screen');
          expect(rect.right, lessThanOrEqualTo(screen.width), reason: '$screen');
          expect(rect.top, greaterThan(0), reason: '$screen');
          expect(rect.bottom, lessThan(screen.height), reason: '$screen');
        }
      }
    }
  });

  test('ni le fleau ni les plateaux ne touchent la barre du heros', () {
    for (final screen in screens) {
      final s = BoardUnit.of(screen, 1).s;
      final crown = crownOn(screen, s);
      final bar = Rect.fromLTWH(
        crown.dx - heroBarSize.width / 2 * s,
        crown.dy - heroBarTopAboveCrown * s,
        heroBarSize.width * s,
        heroBarSize.height * s,
      );
      for (final faults in [0, 1, 2]) {
        final scale = scaleOn(screen, faults);
        final overBar = scale.pivot.dy +
            tan(faultScaleAngle(faults)) * bar.width / 2 +
            faultBeamThickness * scale.unit / 2;
        expect(overBar, lessThan(bar.top), reason: '$screen, $faults');
        expect(
          scale.rightPan.dx - faultScalePan * scale.unit,
          greaterThan(bar.right),
        );
        expect(
          scale.leftPan.dx + faultScalePan * scale.unit,
          lessThan(bar.left),
        );
      }
    }
  });
}
