import 'package:material_ui/material_ui.dart';

import '../../../game/systems/hud_layout.dart';
import '../../../models/card_instance.dart';

/// La carte qu'un vol annoncé prendrait, au-dessus de la défausse (biomes,
/// vague 5, V29) : là seulement quand il y en a une. Rien encore.
class AimedCard extends StatelessWidget {
  const AimedCard({super.key, required this.layout, required this.card});

  final HudLayout layout;
  final CardInstance card;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
