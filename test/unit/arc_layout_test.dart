import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/arc_layout.dart';

/// Le placement des ennemis sur l'arc, en px réf (spec P-05 vague 3 bis, §5.3).
void main() {
  const slime = ArcEntity(left: 77, right: 77, height: 136, stack: 147);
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

  /// Le partage égal : pour chaque paire, l'écart au-delà du besoin de ses
  /// silhouettes est le même, et positif.
  void expectEqualShare(List<ArcEntity> entities, ArcPlacement placement) {
    final extras = [
      for (var i = 0; i < entities.length - 1; i++)
        placement.feet[i + 1].dx -
            placement.feet[i].dx -
            (entities[i].right * entities[i].scale +
                entities[i + 1].left * entities[i + 1].scale +
                24),
    ];
    for (final extra in extras) {
      expect(extra, closeTo(extras.first, 1e-9));
      expect(extra, greaterThan(0));
    }
  }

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

  test('deux Orcs voisins se touchent : l arc garde ses bords, ses ecarts '
      's ajustent', () {
    final placement = place(List.filled(5, orc));

    expect(placement.mode, ArcMode.arc);
    expect(placement.k, 1);
    expectFeet(
      placement,
      [329.9, 645.0, 960, 1275.0, 1590.1],
      [662.2, 557.0, 530, 557.0, 662.2],
    );
    expectEqualShare(List.filled(5, orc), placement);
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
    expect(five.mode, ArcMode.arc);
    expect(five.k, closeTo(0.7975, 1e-4));
    expectFeet(five, [329.9, 645.0, 960, 1275.0, 1590.1]);
  });

  test('la bande bornee sur 1024 x 768', () {
    expect(arcBandHalfWidth(1024, 768 / 1080), closeTo(720, 1e-9));
    expect(arcBandHalfWidth(1920, 1), 770);

    final placement = place(List.filled(5, slime), band: 720);
    expect(placement.mode, ArcMode.arc);
    expectFeet(placement, [329.9, 603.2, 960, 1316.8, 1590.1]);
  });

  test('une silhouette vide compte d une largeur nulle, hors de la hauteur', () {
    final placement =
        place(const [ArcEntity(left: 0, right: 0, height: 0, stack: 147)]);

    expect(placement.feet.single, const Offset(960, 530));
    expect(placement.k, 1);
  });

  test('cote a cote, le haut des pastilles reste sous la garde, jusqu a '
      'stabilite', () {
    ArcEntity w(double height) =>
        ArcEntity(left: 150, right: 150, height: height, stack: 155);

    void expectUnderGuard(List<ArcEntity> entities, ArcPlacement placement) {
      for (var i = 0; i < entities.length; i++) {
        final top = placement.feet[i].dy -
            placement.k * entities[i].height -
            entities[i].stack;
        expect(top, greaterThanOrEqualTo(56 - 1e-6), reason: 'entite $i');
      }
    }

    final first = [rat, w(450), w(450), w(450), w(450), rat];
    final placement = place(first);
    expect(placement.mode, ArcMode.sideBySide);
    expect(placement.k, closeTo(0.71719, 1e-3));
    expectFeet(placement, [441.7, 601.3, 840.4, 1079.6, 1318.7, 1478.3]);
    expectUnderGuard(first, placement);
    expect(placement.feet[2].dy - placement.k * 450 - 155, closeTo(56, 1e-6));
    expect(placement.feet[3].dy - placement.k * 450 - 155, closeTo(56, 1e-6));

    final second = [rat, w(780), w(780), w(780), w(780), rat];
    final deeper = place(second);
    expect(deeper.k, closeTo(0.41078, 1e-3));
    expectUnderGuard(second, deeper);
  });

  test('le cote a cote ne vient que si meme l arc ajuste ne tient plus', () {
    const big = ArcEntity(left: 150, right: 150, height: 200, stack: 155);
    final placement = place([rat, big, big, big, big, rat]);

    expect(placement.mode, ArcMode.sideBySide);
    expect(placement.k, 1);
    expectFeet(
      placement,
      [261.0, 474.0, 798.0, 1122.0, 1446.0, 1659.0],
      [712.2, 599.4, 536.9, 536.9, 599.4, 712.2],
    );
  });

  test('l arc ajuste tient a un pixel pres, puis cede au cote a cote', () {
    ArcEntity e(double w) =>
        ArcEntity(left: w, right: w, height: 200, stack: 155);

    final fits = place([rat, e(145.5), e(145.5), e(145.5), e(145.5), rat]);
    expect(fits.mode, ArcMode.arc);
    expect(fits.k, 1);
    expectFeet(fits, [276.9, 486.2, 802.1, 1117.9, 1433.8, 1643.1]);

    final gives = place([rat, e(146.5), e(146.5), e(146.5), e(146.5), rat]);
    expect(gives.mode, ArcMode.sideBySide);
    expect(gives.k, 1);
    expectFeet(gives, [275.0, 484.5, 801.5, 1118.5, 1435.5, 1645.0]);
  });

  group('Le champion grandi (P-05 vague 7, B10, B17)', () {
    test('la pile d un ennemi grandi se cale sur sa couronne grandie, a la '
        'taille des autres', () {
      const grownTall = ArcEntity(
        left: 77,
        right: 77,
        height: 400,
        stack: 147,
        scale: 1.15,
      );
      final alone = place([grownTall]);
      // Sa couronne monte de sa hauteur grandie ; sa pile garde ses 147 px
      // réf, sous la garde du haut.
      expect(alone.k, closeTo((530 - 56 - 147) / (400 * 1.15), 1e-9));
      expect(alone.feet.single.dy - alone.k * 400 * 1.15 - 147,
          closeTo(56, 1e-9));

      // Parmi d'autres : c'est lui qui borne le groupe, sa pile à la taille
      // des leurs.
      final group = place([slime, grownTall, slime]);
      expect(group.k, closeTo((530 - 56 - 147) / (400 * 1.15), 1e-9));
    });
  });

  group('L ordre de l arc (P-05 vague 5)', () {
    test('arcOrder : les vivantes suivent l etat, les mourantes gardent leur '
        'rang', () {
      final cas = <(String, List<String>, List<String>, Set<String>,
          List<String>)>[
        (
          'un invoque insere au milieu de l etat l est aussi dans l arc',
          ['a', 's', 'b', 'r'],
          ['a', 's', 'r', 'b'],
          {},
          ['a', 's', 'r', 'b'],
        ),
        (
          'une carte mourante garde son rang, les vivantes suivent l etat',
          ['a', 'x', 's', 'r'],
          ['a', 'r', 's'],
          {'x'},
          ['a', 'x', 'r', 's'],
        ),
        (
          'un etat inchange rend la liste telle quelle',
          ['a', 'b', 'c'],
          ['a', 'b', 'c'],
          {},
          ['a', 'b', 'c'],
        ),
      ];
      for (final (nom, cards, state, dying, attendu) in cas) {
        expect(arcOrder(cards, state, dying), attendu, reason: nom);
      }
    });
  });

  test('un corps et ses membres prennent des profondeurs qui se suivent, sans '
      'toucher celles des voisins', () {
    expect(depthSlots([1, 0, 2], [1, 1, 1]), [1, 0, 2]);
    expect(depthSlots([1, 0, 2], [4, 1, 1]), [1, 0, 5]);
    expect(depthSlots([0, 2, 1], [1, 1, 4]), [0, 5, 1]);
  });
}
