import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import 'intent_texts.dart';

/// La pastille de l'autre issue d'une rive annoncée (biomes, vague 5, V30) :
/// l'obole, et le coup de rame qui resterait. Rien hors d'elle, ni quand le
/// porteur n'agira pas : l'obole ne se prend pas.
abstract final class CrossingPips {
  /// L'or de l'obole, que porte aussi l'orbe de mana.
  static const Color gold = Color(0xFFFFD76A);

  /// L'épée du coup de rame, devant sa valeur.
  static const String blade = '⚔';

  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) {
    final oar = enemy.effectiveOar;
    if (oar == null || enemy.losesAction) return const [];
    return [
      IntentPip(
        icon: Icons.diamond,
        color: gold,
        value: l10n.crossingFarePip(
          enemy.data.crossing!.fare,
          '$blade ${IntentTexts.compactValue(oar.lead, l10n)}',
        ),
        struck: false,
        waiting: false,
      ),
    ];
  }
}
