import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/silhouette_layers.dart';

List<SilhouetteLayer> _layers({
  bool chargeHalo = false,
  bool amberHalo = false,
  bool outline = false,
  bool flash = false,
  bool frost = false,
}) =>
    silhouetteLayers(
      chargeHalo: chargeHalo,
      amberHalo: amberHalo,
      outline: outline,
      flash: flash,
      frost: frost,
    );

void main() {
  test('les sept couches dans l ordre de B127', () {
    expect(
      _layers(
        chargeHalo: true,
        amberHalo: true,
        outline: true,
        flash: true,
        frost: true,
      ),
      [
        SilhouetteLayer.chargeHalo,
        SilhouetteLayer.amberHalo,
        SilhouetteLayer.outline,
        SilhouetteLayer.flash,
        SilhouetteLayer.shadow,
        SilhouetteLayer.creature,
        SilhouetteLayer.frost,
      ],
    );
  });

  test('sans canal, l ombre puis la creature ; chaque canal a sa place', () {
    expect(_layers(), [SilhouetteLayer.shadow, SilhouetteLayer.creature]);
    expect(_layers(frost: true), [
      SilhouetteLayer.shadow,
      SilhouetteLayer.creature,
      SilhouetteLayer.frost,
    ]);
    expect(_layers(outline: true, chargeHalo: true), [
      SilhouetteLayer.chargeHalo,
      SilhouetteLayer.outline,
      SilhouetteLayer.shadow,
      SilhouetteLayer.creature,
    ]);
  });

  test('le rayon garde ses px ref a toute echelle (A24)', () {
    double radius(double boardUnit, double entityScale) => silhouetteRadius(
          refPixels: 2,
          boardUnit: boardUnit,
          entityScale: entityScale,
        );
    expect(radius(1, 1), 2);
    expect(radius(1, 0.87), closeTo(2.29885, 1e-5));
    expect(radius(1, 1.607), closeTo(1.24456, 1e-5));
    expect(radius(0.631, 1.262), closeTo(1, 1e-9));
    expect(radius(1, 0), 0);
  });
}
