import 'package:material_ui/material_ui.dart';

import '../../../game/systems/hud_layout.dart';

/// L'obole à l'orbe de mana (biomes, vague 5, V30) : là seulement quand finir le
/// tour à cet instant la paierait. Rien encore.
class FareNotice extends StatelessWidget {
  const FareNotice({super.key, required this.layout, required this.fare});

  final HudLayout layout;

  /// Le mana qui sera pris.
  final int fare;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
