import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import 'intent_texts.dart';

/// La pastille de la carte que la Trahison annoncée va jouer (biomes, vague 5,
/// V29), après celle de ce qu'elle fera ; grise et barrée si l'ennemi ne jouera
/// pas, et absente s'il ne tient aucune carte.
abstract final class TheftPips {
  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) {
    final stolen = enemy.stolen;
    if (stolen == null || !(enemy.currentIntent?.betrays ?? false)) {
      return const [];
    }
    return [
      IntentPip(
        icon: Icons.style_rounded,
        color: enemy.losesAction ? Colors.white38 : IntentPips.charmColor,
        value: l10n.intentPlaysCard(stolen.card.data.getName(l10n.localeName)),
        struck: enemy.losesAction,
        waiting: false,
      ),
    ];
  }
}
