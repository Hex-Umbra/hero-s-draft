import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';
import 'package:roguelike_card_game/game/systems/inspection_fit.dart';

/// L'agrandissement d'une entité dont la fiche est ouverte (spec P-05 vague 3
/// bis, §5.10), en px réf.
void main() {
  double factor(double height, double feetY,
          {double k = 1, double guard = 56}) =>
      inspectionFactor(height: height, feetY: feetY, k: k, guard: guard);

  test('x2 quand il tient', () {
    expect(factor(136, 530), 2);
    expect(factor(136, 698.5), 2);
    expect(factor(262, 698.5), 2);
    expect(factor(270, 698.5), 2);
    expect(factor(290, 698.5), 2);
    expect(factor(330, 940), 2);
  });

  test('le plafond au centre', () {
    expect(factor(262, 530), closeTo(1.779, 1e-3));
    expect(factor(270, 530), closeTo(1.726, 1e-3));
    expect(factor(290, 530), closeTo(1.607, 1e-3));
  });

  test('le plafond aux places a 32 degres', () {
    expect(factor(262, 575.6), closeTo(1.953, 1e-3));
    expect(factor(270, 575.6), closeTo(1.895, 1e-3));
    expect(factor(290, 575.6), closeTo(1.764, 1e-3));
  });

  test('sous la reduction de l arc, le double de la taille affichee', () {
    expect(factor(136, 530, k: 0.87), closeTo(1.74, 1e-9));
  });

  test('la garde g = 56 u / s : en 1920 x 1009, l Orc au centre a 1,62', () {
    final guard = boardTopGuard(hudUnit: hudUnitFor(1009), boardUnit: 1);

    expect(factor(290, 530, guard: guard), closeTo(1.6196, 1e-4));
  });
}
