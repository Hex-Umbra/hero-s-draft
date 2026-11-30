import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';

/// La mise en page du HUD de combat : l'unité `u`, la garde du haut du
/// plateau, les positions des éléments.
void main() {
  test("u vaut h / 1080 de 680 à 2000, plafonné au-delà", () {
    for (final h in [680.0, 1009.0, 1080.0, 1440.0, 2000.0]) {
      expect(hudUnitFor(h), closeTo(h / 1080, 1e-9));
    }
    expect(hudUnitFor(2100), closeTo(2.5 / 1.35, 1e-9));
  });

  test("l'orbe et le sceau sont symétriques par rapport au centre", () {
    final layout = HudLayout.of(const Size(1920, 1080));
    expect(layout.orbCenter, const Offset(465, 1000));
    expect(layout.orbRadius, 70);
    expect(layout.sealCenter, const Offset(1455, 1000));
    expect(layout.sealRadius, 60);

    final small = HudLayout.of(const Size(1264, 681));
    expect(small.orbCenter.dx + small.sealCenter.dx, closeTo(1264, 1e-9));
    expect(small.orbCenter.dy, small.sealCenter.dy);
  });

  test("handHalfWidth vaut 409 : l'orbe, son rayon et 16 de marge", () {
    expect(handHalfWidth, hudOrbOffsetX - hudOrbRadius - 16);
    expect(handHalfWidth, 409);
  });

  test('la garde du haut g = 56 u / s', () {
    expect(boardTopGuard(hudUnit: 1, s: 1), 56);
    expect(
      boardTopGuard(hudUnit: hudUnitFor(1009), s: 1),
      closeTo(52.32, 1e-2),
    );
  });

  test("les piles, le compteur, les icônes et l'acte, en 1080p puis x u", () {
    final layout = HudLayout.of(const Size(1920, 1080));
    expect(layout.turnCounterCenter, const Offset(1455, 915));
    expect(layout.drawPileCenter, const Offset(70, 1010));
    expect(layout.discardPileCenter, const Offset(1850, 1010));
    expect(layout.pileSize, const Size(39, 54));
    expect(layout.topIconCenters, const [
      Offset(1872, 28),
      Offset(1816, 28),
      Offset(1760, 28),
    ]);
    expect(layout.actLevelAnchor, const Offset(20, 22));

    const w = 1264.0;
    const h = 681.0;
    final u = hudUnitFor(h);
    final small = HudLayout.of(const Size(w, h));
    expect(small.u, u);
    void near(Offset actual, Offset expected) {
      expect(actual.dx, closeTo(expected.dx, 1e-9));
      expect(actual.dy, closeTo(expected.dy, 1e-9));
    }

    near(small.turnCounterCenter, Offset(w / 2 + 495 * u, h - 165 * u));
    near(small.drawPileCenter, Offset(70 * u, h - 70 * u));
    near(small.discardPileCenter, Offset(w - 70 * u, h - 70 * u));
    expect(small.pileSize.width, closeTo(39 * u, 1e-9));
    expect(small.pileSize.height, closeTo(54 * u, 1e-9));
    for (var k = 0; k < 3; k++) {
      near(small.topIconCenters[k], Offset(w - 48 * u - 56 * u * k, 28 * u));
    }
    near(small.actLevelAnchor, Offset(20 * u, 22 * u));
  });

  test("l infobulle d une carte se pose a cote du heros, du cote oppose", () {
    final left = cardTooltipFrame(
      screen: const Size(1920, 1080),
      onLeft: true,
      medallionEdge: 695,
    );
    expect(left.right, 1241);
    expect(left.top, 720);
    expect(left.maxWidth, 300);
    expect(left.left, isNull);

    final right = cardTooltipFrame(
      screen: const Size(1920, 1080),
      onLeft: false,
      medallionEdge: 1225,
    );
    expect(right.left, 1241);
    expect(right.right, isNull);
  });
}
