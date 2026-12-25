import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import 'intent_texts.dart';

/// La pastille de la carte que la Trahison annoncée va jouer (biomes, vague 5,
/// V29), après celle de ce qu'elle fera. Rien encore.
abstract final class TheftPips {
  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) =>
      const [];
}
