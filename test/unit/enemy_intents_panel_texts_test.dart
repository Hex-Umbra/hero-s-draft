import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/ui/widgets/hud/combat_side_panels.dart';

/// Le calcul du panneau des intentions ennemies : sa hauteur bornée.
void main() {
  group('intentsPanelMaxHeight', () {
    test('le haut du panneau s\'arrête sous le compteur de tour', () {
      expect(CombatSidePanels.intentsPanelMaxHeight(600), 149);
      expect(CombatSidePanels.intentsPanelMaxHeight(768), 233);
      expect(CombatSidePanels.intentsPanelMaxHeight(1080), 389);
    });

    test('le haut ne dépasse pas le bas du compteur, plus la marge', () {
      for (final h in [600.0, 768.0, 1080.0]) {
        final top = h -
            CombatSidePanels.intentsPanelBottom -
            CombatSidePanels.intentsPanelMaxHeight(h);
        expect(
          top,
          h / 2 +
              CombatSidePanels.turnCounterBottomFromMiddle +
              CombatSidePanels.intentsPanelMargin,
        );
      }
    });

    test('un écran trop bas garde la hauteur minimale', () {
      expect(
        CombatSidePanels.intentsPanelMaxHeight(400),
        CombatSidePanels.intentsPanelMinHeight,
      );
    });
  });
}
