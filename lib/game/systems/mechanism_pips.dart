import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import 'crossing_pips.dart';
import 'intent_texts.dart';
import 'rewind_pips.dart';
import 'theft_pips.dart';

/// Les pastilles qu'un mécanisme ajoute après celles de l'intention annoncée
/// (biomes, vague 5, V29, V30 ; vague 6, W21), sur le plateau et dans la fiche, qu'il soit sur
/// le point d'agir, gelé, ou sans intention encore.
abstract final class MechanismPips {
  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) => [
        if (enemy.data.theft != null) ...TheftPips.of(enemy, l10n),
        if (enemy.data.crossing != null) ...CrossingPips.of(enemy, l10n),
        if (enemy.data.rewind != null) ...RewindPips.of(enemy, l10n),
      ];
}
