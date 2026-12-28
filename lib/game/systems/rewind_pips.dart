import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import '../../models/rewind_state.dart';
import 'intent_texts.dart';

/// La pastille de l'acte annoncé du Recommencement (biomes, vague 6, W21), et
/// ses mots. Encore se perd avec l'attaque qu'il rejoue : grise et barrée si
/// l'ennemi ne joue pas. Déjà-vu, lui, tient malgré le gel (M162).
abstract final class RewindPips {
  static const Color color = Color(0xFFB59CFF);

  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) {
    final act = enemy.rewind.act;
    if (act == null) return const [];
    final lost = act == RewindAct.again && enemy.losesAction;
    return [
      IntentPip(
        icon: switch (act) {
          RewindAct.again => Icons.replay_rounded,
          RewindAct.dejaVu => Icons.history_rounded,
        },
        color: lost ? Colors.white38 : color,
        value: textsOf(act, l10n).title,
        struck: lost,
        waiting: false,
      ),
    ];
  }

  static ({String title, String hint}) textsOf(
    RewindAct act,
    AppLocalizations l10n,
  ) =>
      switch (act) {
        RewindAct.again => (
            title: l10n.rewindAgain,
            hint: l10n.rewindAgainHint,
          ),
        RewindAct.dejaVu => (
            title: l10n.rewindDejaVu,
            hint: l10n.rewindDejaVuHint,
          ),
      };
}
