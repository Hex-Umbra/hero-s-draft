import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import 'hud_text.dart';
import 'mana_indicator.dart';

/// L'orbe du mana (spec P-05 vague 3 bis, §7.2, `maquette_interfaces.py:258-264`) :
/// un disque de rayon 70·u, « 2/3 », les cristaux dessous, la légende de la
/// réserve au-dessus de l'orbe : dessous, le bas de l'écran la couperait (B121).
/// Aucun appui.
class ManaOrb extends StatelessWidget {
  const ManaOrb({
    super.key,
    required this.layout,
    required this.currentMana,
    required this.maxMana,
    this.reservePreview,
  });

  final HudLayout layout;
  final int currentMana;
  final int maxMana;
  final ManaReservePreview? reservePreview;

  @override
  Widget build(BuildContext context) {
    final u = layout.u;
    final c = layout.orbCenter;
    final r = layout.orbRadius;
    final preview = reservePreview;
    final legend = preview == null || preview.banked == 0
        ? null
        : preview.capped
            ? AppLocalizations.of(context)!.manaReserveNextTurnCapped(preview.banked)
            : AppLocalizations.of(context)!.manaReserveNextTurn(preview.banked);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              left: c.dx - r,
              top: c.dy - r,
              child: Container(
                width: 2 * r,
                height: 2 * r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xDC0C1428),
                  border: Border.all(color: const Color(0xFF64AAFF), width: 3 * u),
                ),
              ),
            ),
            HudCentered(
              center: c + Offset(0, -8 * u),
              child: HudText(
                '$currentMana/$maxMana',
                size: 34 * u,
                color: const Color(0xFFBEE1FF),
                stroke: 3,
              ),
            ),
            HudCentered(
              center: c + Offset(0, 30 * u),
              child: ManaIndicator(
                currentMana: currentMana,
                maxMana: maxMana,
                reserveArrows: preview?.banked ?? 0,
                crystalSize: 18 * u,
              ),
            ),
            if (legend != null)
              HudCentered(
                center: c - Offset(0, r + 14 * u),
                child: HudText(legend, size: 11 * u, color: Colors.cyanAccent),
              ),
          ],
        ),
      ),
    );
  }
}
