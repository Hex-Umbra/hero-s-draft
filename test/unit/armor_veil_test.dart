import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/armor_veil.dart';

/// Le voile d'armure d'une barre de PV ennemie : une règle pure sur le plus
/// haut montant d'armure atteint (spec P-05, §4.1).
void main() {
  test('de l armure regagnee avant 0 remplit le voile (B16)', () {
    final peak = ArmorVeil.nextPeak(peak: 6, oldArmor: 2, newArmor: 7);

    expect(peak, 7);
    expect(ArmorVeil.fraction(armor: 7, peak: peak), 1.0);
  });

  test('un plein nul ne couvre rien, et le plein ne passe jamais sous l armure',
      () {
    expect(ArmorVeil.fraction(armor: 3, peak: 0), 0);
    expect(ArmorVeil.nextPeak(peak: 2, oldArmor: 3, newArmor: 3), 3);
  });
}
