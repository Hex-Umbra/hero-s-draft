import 'package:material_ui/material_ui.dart';

import '../../../game/systems/crossing_pips.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../l10n/app_localizations.dart';
import 'hud_text.dart';

/// L'obole à l'orbe de mana (biomes, vague 5, V30) : là seulement quand finir le
/// tour à cet instant la paierait. Au-dessus de l'orbe, la légende de la réserve
/// étant dessous. Aucun appui.
class FareNotice extends StatelessWidget {
  const FareNotice({super.key, required this.layout, required this.fare});

  final HudLayout layout;

  /// Le mana qui sera pris.
  final int fare;

  @override
  Widget build(BuildContext context) {
    final u = layout.u;
    return HudCentered(
      center: layout.orbCenter - Offset(0, layout.orbRadius + 18 * u),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < fare; i++)
            Icon(Icons.diamond, color: CrossingPips.gold, size: 18 * u),
          SizedBox(width: 4 * u),
          HudText(
            AppLocalizations.of(context)!.crossingFareReady,
            size: 18 * u,
            color: CrossingPips.gold,
          ),
        ],
      ),
    );
  }
}
