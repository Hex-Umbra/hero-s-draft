import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/hero_skills_link.dart';
import '../../../models/data/signature_data.dart';
import '../class_identity.dart';
import '../effect_style.dart';

/// Le cyan du coût, l'or de la recharge (`retenue.html:229`).
const Color _costCyan = Color(0xFF18FFFF);
const Color _cooldownGold = Color(0xFFFFD54F);

/// Le tableau des signatures de la classe, sous ses passifs (spec P-05 vague
/// 4 bis, §9, B151) : une ligne par signature, dans l'ordre de `skills`. Rien
/// au survol : le tableau dit tout (A12).
class SignatureTable extends ConsumerWidget {
  const SignatureTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final color = ClassIdentity.colorOf(selection.hero);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final registry = selection.registry;

    Widget header(String text, {bool centered = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          child: Text(
            text.toUpperCase(),
            textAlign: centered ? TextAlign.center : TextAlign.start,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 12 * 0.08,
              color: color,
            ),
          ),
        );

    Widget cell(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
          child: child,
        );

    /// L'icône de la sorte du premier effet, à sa couleur, puis le nom sur une
    /// ligne (B163).
    Widget nameCell(SignatureData signature) {
      final visuals = effectVisualsOf(
        registry.effectIcons,
        signatureKind(signature) ?? '',
      );
      return cell(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(visuals.icon, size: 19, color: visuals.color),
            const SizedBox(width: 6),
            Text(
              signature.getName(locale),
              softWrap: false,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    /// Une icône et sa valeur, centrées dans leur colonne.
    Widget iconValue(IconData icon, Color tint, String value, Color ink) =>
        cell(
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: tint),
              const SizedBox(width: 4),
              Text(
                value,
                softWrap: false,
                style: TextStyle(fontSize: 13.5, color: ink),
              ),
            ],
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.35),
        child: Table(
          columnWidths: const {
            0: IntrinsicColumnWidth(),
            1: IntrinsicColumnWidth(),
            2: IntrinsicColumnWidth(),
            3: FlexColumnWidth(),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: color.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
              ),
              children: [
                header(l10n.heroSelectSignatureHeader),
                header(l10n.heroSelectCostHeader, centered: true),
                header(l10n.heroSelectCooldownHeader, centered: true),
                header(l10n.heroSelectEffectHeader),
              ],
            ),
            for (final signature
                in selection.hero.getSignatures(registry))
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.09),
                    ),
                  ),
                ),
                children: [
                  nameCell(signature),
                  iconValue(
                    Icons.diamond_rounded,
                    _costCyan,
                    '${signature.cost}',
                    Colors.white,
                  ),
                  iconValue(
                    Icons.schedule_rounded,
                    _cooldownGold,
                    l10n.signatureTurnsLeft(signature.cooldown),
                    _cooldownGold,
                  ),
                  cell(
                    Text(
                      signature.getDescription(locale),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
