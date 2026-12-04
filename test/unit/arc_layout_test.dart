import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/arc_layout.dart';

/// Le placement des ennemis sur l'arc, en px réf (spec P-05 vague 3 bis, §5.3).
void main() {
  const slime = ArcEntity(left: 77, right: 77, height: 136, stack: 147);
  const gobelin = ArcEntity(left: 95, right: 95, height: 262, stack: 147);
  const squelette = ArcEntity(left: 79, right: 79, height: 270, stack: 147);
  const orc = ArcEntity(left: 136, right: 136, height: 290, stack: 155);
  const rat = ArcEntity(left: 39, right: 39, height: 60, stack: 147);

  ArcPlacement place(List<ArcEntity> entities,
          {double band = 770, double guard = 56}) =>
      placeOnArc(entities, bandHalfWidth: band, guard: guard);

  void expectFeet(ArcPlacement placement, List<double> xs, [List<double>? ys]) {
    expect(placement.feet, hasLength(xs.length));
    for (var i = 0; i < xs.length; i++) {
      expect(placement.feet[i].dx, closeTo(xs[i], 0.1), reason: 'x de $i');
      if (ys != null) {
        expect(placement.feet[i].dy, closeTo(ys[i], 0.1), reason: 'y de $i');
      }
    }
  }

  test('une entite au centre', () {
    final placement = place([slime]);

    expect(placement.feet.single, const Offset(960, 530));
    expect(placement.k, 1);
    expect(placement.mode, ArcMode.arc);
  });

  test('trois aux trois places du milieu', () {
    final placement = place([slime, slime, slime]);

    expect(placement.mode, ArcMode.arc);
    expectFeet(placement, [557.3, 960, 1362.7], [575.6, 530, 575.6]);
  });

  test('cinq Slimes a 32 degres', () {
    for (final entity in [slime, squelette]) {
      final placement = place(List.filled(5, entity));

      expect(placement.mode, ArcMode.arc);
      expect(placement.k, 1);
      expectFeet(
        placement,
        [276.9, 557.3, 960, 1362.7, 1643.1],
        [698.5, 575.6, 530, 575.6, 698.5],
      );
    }
  });

  test('six a 25,6 degres', () {
    final placement = place(List.filled(6, slime));

    expect(placement.mode, ArcMode.arc);
    expectFeet(
      placement,
      [276.9, 487.9, 791.6, 1128.4, 1432.1, 1643.1],
      [698.5, 594.9, 537.5, 537.5, 594.9, 698.5],
    );
  });

  test('un Gobelin au bord resserre l arc a 31 degres', () {
    final placement = place([gobelin, slime, slime, slime, slime]);

    expect(placement.mode, ArcMode.arc);
    expectFeet(placement, [289.0, 568.6, 960, 1351.4, 1631.0]);
  });

  test('un Orc au bord le resserre a 28 degres', () {
    final placement = place([orc, slime, slime, slime, slime]);

    expect(placement.mode, ArcMode.arc);
    expectFeet(placement, [329.9, 603.2, 960, 1316.8, 1590.1]);
  });

  test('jamais sous 12 degres', () {
    const height = 100.0;
    ArcEntity wide(double left, double right) =>
        ArcEntity(left: left, right: right, height: height, stack: 147);

    final inside = place([wide(688, 1), wide(1, 688)]);
    expect(inside.mode, ArcMode.arc);
    expectFeet(inside, [880.6, 1039.4]);

    final outside = place([wide(695, 1), wide(1, 695)]);
    expect(outside.mode, ArcMode.sideBySide);
    expectFeet(outside, [947, 973]);
  });

  test('deux Orcs voisins se touchent : tous cote a cote, pieds sur l ellipse',
      () {
    final placement = place(List.filled(5, orc));

    expect(placement.mode, ArcMode.sideBySide);
    expect(placement.k, 1);
    expectFeet(
      placement,
      [368, 664, 960, 1256, 1552],
      [641.9, 553.7, 530, 553.7, 641.9],
    );
  });

  test('la reduction : six Orcs a 0,870', () {
    final placement = place(List.filled(6, orc));

    expect(placement.mode, ArcMode.sideBySide);
    expect(placement.k, closeTo(1420 / 1632, 1e-9));
    expectFeet(
        placement, [308.3, 569.0, 829.7, 1090.3, 1351.0, 1611.7]);
  });

  test('la hauteur reduit le groupe entier', () {
    const tall = ArcEntity(left: 77, right: 77, height: 400, stack: 147);
    final alone = place([tall]);
    expect(alone.k, closeTo(0.8175, 1e-4));
    expect(alone.feet.single, const Offset(960, 530));

    const tallOrc = ArcEntity(left: 136, right: 136, height: 400, stack: 155);
    final five = place(List.filled(5, tallOrc));
    expect(five.mode, ArcMode.sideBySide);
    expect(five.k, closeTo(0.7975, 1e-4));
    expectFeet(five, [478.2, 719.1, 960, 1200.9, 1441.8]);
  });

  test('la bande bornee sur 1024 x 768', () {
    expect(arcBandHalfWidth(1024, 768 / 1080), closeTo(720, 1e-9));
    expect(arcBandHalfWidth(1920, 1), 770);

    final placement = place(List.filled(5, slime), band: 720);
    expect(placement.mode, ArcMode.arc);
    expectFeet(placement, [329.9, 603.2, 960, 1316.8, 1590.1]);
  });

  test('le Rat parmi quatre Orcs, place par sa largeur', () {
    final placement = place([orc, orc, rat, orc, orc]);

    expect(placement.mode, ArcMode.sideBySide);
    expectFeet(placement, [465, 761, 960, 1159, 1455]);
  });

  test('une meute rat, alpha, rat sur l arc', () {
    const alpha = ArcEntity(left: 60, right: 60, height: 120, stack: 147);
    final pack = place([rat, alpha, rat]);
    final three = place([slime, slime, slime]);

    expect(pack.mode, ArcMode.arc);
    expectFeet(pack, [for (final foot in three.feet) foot.dx],
        [for (final foot in three.feet) foot.dy]);
  });

  test('une silhouette vide compte d une largeur nulle, hors de la hauteur', () {
    final placement =
        place(const [ArcEntity(left: 0, right: 0, height: 0, stack: 147)]);

    expect(placement.feet.single, const Offset(960, 530));
    expect(placement.k, 1);
  });

  test('depthRanks : du plus haut au plus bas, les egalites dans l ordre de '
      'l arc', () {
    expect(depthRanks([575.6, 530, 575.6, 698.5, 698.5]), [1, 0, 2, 3, 4]);
    expect(depthRanks([]), isEmpty);
  });

  test('cote a cote, le haut des pastilles reste sous la garde, jusqu a '
      'stabilite', () {
    ArcEntity tall(double height) =>
        ArcEntity(left: 136, right: 136, height: height, stack: 155);
    const middle = ArcEntity(left: 77, right: 77, height: 290, stack: 147);

    void expectUnderGuard(List<ArcEntity> entities, ArcPlacement placement) {
      for (var i = 0; i < entities.length; i++) {
        final top = placement.feet[i].dy -
            placement.k * entities[i].height -
            entities[i].stack;
        expect(top, greaterThanOrEqualTo(56 - 1e-6), reason: 'entite $i');
      }
    }

    final first = [tall(450), tall(450), middle, tall(450), tall(450)];
    final placement = place(first);
    expect(placement.mode, ArcMode.sideBySide);
    expect(placement.k, closeTo(0.7276, 1e-3));
    expectFeet(placement, [559.1, 781.0, 960, 1139.0, 1360.9]);
    expectUnderGuard(first, placement);
    expect(placement.feet[1].dy - placement.k * 450 - 155, closeTo(56, 1e-6));
    expect(placement.feet[3].dy - placement.k * 450 - 155, closeTo(56, 1e-6));

    final second = [tall(780), tall(780), middle, tall(780), tall(780)];
    final deeper = place(second);
    expect(deeper.k, closeTo(0.4132, 1e-3));
    expectUnderGuard(second, deeper);
  });

  group('L ordre de l arc (P-05 vague 5)', () {
    test('arcOrder : un invoque insere au milieu de l etat l est aussi dans l arc',
        () {
      expect(
        arcOrder(['a', 's', 'b', 'r'], ['a', 's', 'r', 'b'], {}),
        ['a', 's', 'r', 'b'],
      );
    });

    test('arcOrder : une carte mourante garde son rang, les vivantes suivent l etat',
        () {
      expect(
        arcOrder(['a', 'x', 's', 'r'], ['a', 'r', 's'], {'x'}),
        ['a', 'x', 'r', 's'],
      );
    });

    test('arcOrder : un etat inchange rend la liste telle quelle', () {
      final cards = ['a', 'b', 'c'];
      expect(arcOrder(cards, ['a', 'b', 'c'], {}), cards);
    });
  });
}
