import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/portal_shape.dart';
import 'package:roguelike_card_game/models/data/portal_look.dart';

import 'test_portal.dart';

/// Les ouvertures de fin de boucle (biomes, vague 6, W12).
void main() {
  final look = PortalLook.fromJson(testPortal());

  test('le bruit reste entre ses bornes, le même pour une même graine', () {
    const noise = PortalNoise(941234);
    for (var i = -400; i < 400; i++) {
      final value = noise.at(i * 0.37, i * -1.9);
      expect(value, inInclusiveRange(-0.5, 0.5));
      expect(value, const PortalNoise(941234).at(i * 0.37, i * -1.9));
    }
    expect(noise.at(3.3, 7.7), isNot(const PortalNoise(12).at(3.3, 7.7)));
  });

  test('avant sa naissance, une ouverture n existe pas ; faite, elle le reste',
      () {
    expect(portalBirthAt(-1), isNull);
    expect(portalBirthAt(0)!.width, lessThan(0.1));
    expect(portalBirthAt(portalReadyMs), portalBorn);
    expect(portalBirthAt(3600000), portalBorn);
  });

  test('une ouverture est d un seul tenant, à toute heure et à toute largeur',
      () {
    for (final squeeze in [1.0, 0.4]) {
      for (var frame = 0; frame < 400; frame++) {
        final rows = portalRows(
          look,
          const PortalNoise(7),
          centerX: 205,
          t: frame * 0.06,
          stream: 0,
          birth: portalBirthAt(frame * portalFrameMs)!,
          squeeze: squeeze,
        );
        expect(rows, isNotEmpty);
        for (final (i, row) in rows.indexed) {
          expect(row.right, greaterThan(row.left));
          expect(row.y, rows.first.y + i);
        }
      }
    }
  });

  test('les taches de la lumière au sol ne se recouvrent pas', () {
    final byRow = <int, int>{};
    for (final run in portalGlow(const PortalNoise(7), stream: 19)) {
      expect(run.from, greaterThanOrEqualTo(byRow[run.row] ?? -120));
      expect(run.to, greaterThan(run.from));
      byRow[run.row] = run.to;
    }
    expect(byRow, isNotEmpty);
  });

  test('ouvertures et plaques tiennent dans l écran, sans se toucher', () {
    for (final screen in const [
      Size(1920, 1080),
      Size(2560, 1080),
      Size(844, 390),
      Size(800, 900),
      Size(390, 844),
      Size(320, 640),
    ]) {
      final layout = PortalLayout.of(screen, devicePixelRatio: 1);
      final left = layout.plaqueOffset - layout.plaqueWidth / 2;
      expect(left, greaterThan(0), reason: '$screen');
      expect(
        layout.plaqueOffset + layout.plaqueWidth / 2,
        lessThan(screen.width / 2),
        reason: '$screen',
      );
      final opening = 65 * layout.squeeze * layout.fit.scale;
      final axis = layout.offset * layout.fit.scale;
      expect(axis - opening, greaterThan(0), reason: '$screen');
      expect(
        axis + opening,
        lessThanOrEqualTo(screen.width / 2 + 1),
        reason: '$screen',
      );
    }
  });
}
