import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/decor_fit.dart';

/// Le cadrage du décor de combat (spec P-05, vague 2, §5.2).
void main() {
  DecorFit fit(double width, double height, {double ratio = 1}) =>
      decorFitFor(screen: Size(width, height), devicePixelRatio: ratio);

  test('l echelle et le recadrage suivent l ecran et le rapport de pixels', () {
    // (cas, largeur, hauteur, rapport de pixels, echelle, gauche, haut) ;
    // null : le decalage n est pas lu pour ce cas.
    final cases = <(String, double, double, double, Object, double?, double?)>[
      ('3 en 1080p, sans decalage', 1920, 1080, 1, 3.0, 0, 0),
      ('4 en 1440p, sans decalage', 2560, 1440, 1, 4.0, 0, 0),
      ('6 en 4K, sans decalage', 3840, 2160, 1, 6.0, 0, 0),
      ('3 en 1920 x 1009, centre', 1920, 1009, 1, 3.0, 0, -36),
      ('2 en 1280 x 720', 1280, 720, 1, 2.0, null, null),
      (
        '1,975 dans la fenetre restauree, 1264 x 681',
        1264,
        681,
        1,
        closeTo(1.975, 1e-9),
        null,
        null,
      ),
      (
        '2,22 en 1280 x 800, centre, 71 pixels rognes de chaque cote (B88)',
        1280,
        800,
        1,
        closeTo(2.2222, 1e-4),
        -71,
        0,
      ),
      ('le rapport de pixels', 1536, 864, 1.25, closeTo(2.4, 1e-9), 0, 0),
    ];
    for (final (label, width, height, ratio, scale, left, top) in cases) {
      final result = fit(width, height, ratio: ratio);

      expect(result.scale, scale, reason: label);
      if (left != null) expect(result.left, left, reason: label);
      if (top != null) expect(result.top, top, reason: label);
    }

    expect(1080 + fit(1920, 1009).top * 2 - 1009, -1,
        reason: '3 en 1920 x 1009 : 36 en haut, 35 en bas');
  });
}
