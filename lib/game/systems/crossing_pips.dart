import '../../l10n/app_localizations.dart';
import '../../models/enemy_instance.dart';
import 'intent_texts.dart';

/// La pastille de l'autre issue d'une rive annoncée (biomes, vague 5, V30) :
/// l'obole, et le coup de rame qui resterait. Rien encore.
abstract final class CrossingPips {
  static List<IntentPip> of(EnemyInstance enemy, AppLocalizations l10n) =>
      const [];
}
