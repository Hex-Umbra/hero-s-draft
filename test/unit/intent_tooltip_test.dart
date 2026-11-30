import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/ui/widgets/hud/intent_tooltip.dart';

void main() {
  test('l infobulle d intention se pose au-dessus si elle tient sous les icones du haut, sinon dessous', () {
    // Garde de 56 : le bas des icônes du haut.
    expect(
      intentTooltipFitsAbove(
        pips: const Rect.fromLTWH(900, 60, 120, 33),
        height: 80,
        topClearance: 56,
      ),
      isFalse,
    );
    expect(
      intentTooltipFitsAbove(
        pips: const Rect.fromLTWH(900, 200, 120, 33),
        height: 80,
        topClearance: 56,
      ),
      isTrue,
    );
  });
}
