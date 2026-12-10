import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import 'hud_text.dart';

/// La pioche et la défausse, aux coins bas (spec P-05 vague 3 bis, §7.2,
/// `maquette_interfaces.py:271-280`) : quatre dos de 39 × 54·u décalés, le
/// compte dessus, le libellé dessous. Aucun appui.
class DrawPiles extends StatelessWidget {
  const DrawPiles({
    super.key,
    required this.layout,
    required this.drawCount,
    required this.discardCount,
  });

  final HudLayout layout;
  final int drawCount;
  final int discardCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            ..._pile(layout.drawPileCenter, drawCount, l10n.drawPileLabel,
                flip: false),
            ..._pile(layout.discardPileCenter, discardCount,
                l10n.discardPileLabel,
                flip: true),
          ],
        ),
      ),
    );
  }

  List<Widget> _pile(Offset c, int count, String label, {required bool flip}) {
    final u = layout.u;
    final w = layout.pileSize.width;
    final h = layout.pileSize.height;
    return [
      for (var k = 3; k >= 0; k--)
        Positioned(
          left: c.dx - w / 2 + (flip ? -k : k) * 3 * u,
          top: c.dy - h / 2 - k * 3 * u,
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: flip ? const Color(0xFF282434) : const Color(0xFF3C281E),
              borderRadius: BorderRadius.circular(6 * u),
              border: Border.all(color: const Color(0xFFC9B070), width: 2 * u),
            ),
          ),
        ),
      HudCentered(
        center: c + Offset(0, -6 * u),
        child: HudText('$count', size: 19 * u, color: Colors.white, stroke: 3),
      ),
      HudCentered(
        center: c + Offset(0, h / 2 + 14 * u),
        child: HudText(label, size: 13 * u, color: HudText.muted),
      ),
    ];
  }
}
