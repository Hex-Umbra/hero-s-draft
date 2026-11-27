import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/enemy_intent.dart';
import 'enemy_intents_panel.dart';

/// Une pastille d'intention : son icône, sa couleur et sa valeur (spec P-05,
/// §4.2).
class IntentPip {
  final IconData icon;
  final Color color;
  final String value;

  /// La valeur est barrée : l'ennemi ne fait rien ce tour.
  final bool struck;

  /// La pastille d'attente d'une intention pas encore connue.
  final bool waiting;

  const IntentPip({
    required this.icon,
    required this.color,
    required this.value,
    required this.struck,
    required this.waiting,
  });
}

/// Les pastilles d'une intention, que le panneau et la fiche dessinent sans
/// rien savoir de plus.
abstract final class IntentPips {
  /// Une pastille par effet, dans l'ordre des effets (B6) ; sans intention,
  /// la pastille d'attente. Le « +1 » n'est pas construit (B56).
  static List<IntentPip> of(
    EnemyIntent? intent, {
    required bool skipped,
    required AppLocalizations l10n,
  }) {
    if (intent == null) {
      return [
        IntentPip(
          icon: Icons.hourglass_empty,
          color: Colors.white30,
          value: l10n.waitingIntents,
          struck: false,
          waiting: true,
        ),
      ];
    }
    return [for (final effect in intent.effects) _pip(effect, skipped)];
  }

  static IntentPip _pip(EnemyEffect effect, bool skipped) {
    final (icon, color) = visuals(IntentKind.of(effect));
    return IntentPip(
      icon: icon,
      color: skipped ? Colors.white38 : color,
      value: EnemyIntentsPanel.compactValue(effect),
      struck: skipped,
      waiting: false,
    );
  }

  /// L'icône et la couleur d'un genre d'intention ; les quatre paliers
  /// d'attaque suivent `IntentKind.attackThresholds`. La légende du tutoriel
  /// les lit ici.
  static (IconData, Color) visuals(IntentKind kind) => switch (kind) {
        IntentKind.quickAttack => (Icons.bolt, const Color(0xFFF39C12)),
        IntentKind.attack => (Icons.flash_on, const Color(0xFFFF7675)),
        IntentKind.heavyAttack => (Icons.whatshot, const Color(0xFFE74C3C)),
        IntentKind.devastatingAttack => (Icons.gavel, const Color(0xFFC0392B)),
        IntentKind.defend => (Icons.shield, const Color(0xFF448AFF)),
        IntentKind.buff => (Icons.trending_up, const Color(0xFFE040FB)),
      };
}
