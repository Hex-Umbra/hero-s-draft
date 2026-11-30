import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/systems/board_unit.dart';
import 'package:roguelike_card_game/game/systems/hand_geometry.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';

/// L'échelle du plateau et sa netteté (spec P-05 vague 3 bis, §5.1, B105, A23).
void main() {
  BoardUnit unit(double width, double height, [double dpr = 1]) =>
      BoardUnit.of(Size(width, height), dpr);

  test('1920 x 1080 : x1, net', () {
    final board = unit(1920, 1080);
    expect(board.s, 1);
    expect(board.crisp, isTrue);
  });

  test('1920 x 1009, la fenetre maximisee : x1, net, et u vaut 0,934', () {
    final board = unit(1920, 1009);
    expect(board.s, 1);
    expect(board.crisp, isTrue);
    expect(hudUnitFor(1009), closeTo(0.93426, 1e-5));
  });

  test('1920 x 985 : 0,912, lisse, car x1 ne tient pas', () {
    final board = unit(1920, 985);
    expect(board.s, closeTo(0.91204, 1e-5));
    expect(board.crisp, isFalse);
  });

  test('la limite : 998 tient x1, 997 non', () {
    final fits = unit(1920, 998);
    expect(fits.s, 1);
    expect(fits.crisp, isTrue);

    final past = unit(1920, 997);
    expect(past.s, closeTo(0.92315, 1e-5));
    expect(past.crisp, isFalse);
  });

  test('les ecrans lisses de la table', () {
    final cases = [
      (unit(2560, 1440), 1.3333),
      (unit(1440, 813, 2), 0.75278),
      (unit(1440, 900, 2), 0.83333),
      (unit(1264, 681), 0.63056),
    ];
    for (final (board, expected) in cases) {
      expect(board.s, closeTo(expected, 1e-4));
      expect(board.crisp, isFalse);
    }
  });

  test('la 4K a dpr 2 : physique 2, net, s = 1', () {
    final exact = unit(1920, 1080, 2);
    expect(exact.s, 1);
    expect(exact.crisp, isTrue);

    final near = unit(1920, 1025, 2);
    expect(near.s, 1);
    expect(near.crisp, isTrue);
  });

  test('de 1996 a 2000 de haut a dpr 1 : x2, net', () {
    for (final height in [2000.0, 1996.0]) {
      final board = unit(3556, height);
      expect(board.s, 2);
      expect(board.crisp, isTrue);
    }
    final smooth = unit(3556, 1995);
    expect(smooth.s, closeTo(1.84722, 1e-5));
    expect(smooth.crisp, isFalse);
  });

  test('le seuil de 10 % est compris', () {
    final edge = unit(1920, 1188);
    expect(edge.s, 1);
    expect(edge.crisp, isTrue);

    final past = unit(1920, 1189);
    expect(past.s, closeTo(1.10093, 1e-5));
    expect(past.crisp, isFalse);
  });

  test('crispAt : net si l echelle physique est entiere a 1e-9', () {
    expect(BoardUnit.crispAt(1), isTrue);
    expect(BoardUnit.crispAt(2), isTrue);
    expect(BoardUnit.crispAt(1 + 1e-10), isTrue);
    expect(BoardUnit.crispAt(1.71), isFalse);
    expect(BoardUnit.crispAt(0.912), isFalse);
    expect(BoardUnit.crispAt(0.5), isFalse);
  });

  test('toScreen : depuis le haut, cale sur le pixel physique', () {
    final full = unit(1920, 1080);
    expect(full.toScreen(const Offset(960, 530), screenWidth: 1920),
        const Offset(960, 530));

    final small = unit(1264, 681);
    expect(small.toScreen(const Offset(960, 530), screenWidth: 1264),
        const Offset(632, 334));

    final retina = unit(1440, 813, 2);
    expect(retina.toScreen(const Offset(1000, 530), screenWidth: 1440),
        const Offset(750, 399));
  });

  test('la marge de l ombre du heros : le quart d une carte de la main', () {
    for (final h in [681.0, 985.0, 997.0, 998.0, 1009.0, 1080.0]) {
      expect(BoardUnit.heroShadowClearance(h),
          GameConstants.cardHeight * handCardScaleFor(h) / 4);
    }
    expect(CardComponent.cardHeight, handCardHeight);
    expect(BoardUnit.heroShadowClearance(1080), closeTo(58.212, 1e-9));
  });

  test('la main au repos agrandie ne lisse pas le plateau : elle passe devant '
      'les pieds du heros', () {
    expect(restingHandScale, greaterThan(0.5));
    expect(unit(1920, 1009).crisp, isTrue);
    // Le haut de la carte du milieu au repos, au-dessus de l'ombre du héros.
    final restingTop =
        1009 - handCardHeight * handCardScaleFor(1009) * restingHandScale / 2;
    expect(restingTop, lessThan(heroFeetRefY + heroShadowBelowFeet));
  });
}
