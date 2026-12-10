import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/data/signature_data.dart';
import 'ui_card/ui_card_helpers.dart';

/// La signature d'une classe au dictionnaire des cartes : une tuile
/// rectangulaire qui lit la donnée, jamais une `SignatureInstance` (hors
/// combat, il n'y a pas de run) — le nom, le libellé du type, le coût et la
/// recharge, l'effet.
class SignatureTile extends StatelessWidget {
  final SignatureData signature;
  final Color classColor;

  const SignatureTile({
    super.key,
    required this.signature,
    required this.classColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;
    const bodySize = 14.0;

    return Container(
      decoration: BoxDecoration(
        color: neutralCardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: classColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              signature.getName(locale),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              getCardTypeLabel(context, signature.type),
              style: TextStyle(
                color: getCardTypeColor(signature.type),
                fontSize: bodySize,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.signatureCostAndCooldown(signature.cost, signature.cooldown),
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: bodySize,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              signature.getDescription(locale),
              style: const TextStyle(color: Colors.white70, fontSize: bodySize),
            ),
          ],
        ),
      ),
    );
  }
}
