import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/health_trail.dart';

/// La baisse animée de la barre du héros (spec P-05 vague 3 bis, A12).
void main() {
  test('un coup : le remplissage tombe, la traine le rejoint en 1,2 s', () {
    final trail = HealthTrail(70)..setTarget(52);

    expect(trail.fill, 52);
    expect(trail.trail, 70);

    trail.advance(0.6);
    expect(trail.trail, closeTo(56.5, 1e-9));

    trail.advance(0.6);
    expect(trail.trail, closeTo(52, 1e-9));
  });

  test('un soin : la traine saute, le remplissage monte en 0,5 s', () {
    final trail = HealthTrail(40)..setTarget(50);

    expect(trail.trail, 50);
    expect(trail.fill, 40);

    trail.advance(0.25);
    expect(trail.fill, closeTo(47.5, 1e-9));

    trail.advance(0.25);
    expect(trail.fill, closeTo(50, 1e-9));
  });
}
