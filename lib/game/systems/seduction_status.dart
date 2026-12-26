import '../../l10n/app_localizations.dart';
import 'status_readout.dart';

/// La Séduction parmi les altérations du héros (biomes, vague 5, V14, V29), sur
/// le plateau et dans sa fiche ; elle n'est pas un statut de la run.
abstract final class SeductionStatus {
  /// L'entrée d'une Séduction de [chance] % ; nulle à 0.
  static StatusReadout? of(int chance, AppLocalizations l10n) => chance == 0
      ? null
      : StatusReadout(
          key: 'seduction',
          emoji: '💋',
          restValue: l10n.intentPercent(chance),
          tone: ReadoutTone.debuff,
          title: l10n.seductionStatusTitle(chance),
          hint: l10n.seductionStatusHint(chance),
        );
}
