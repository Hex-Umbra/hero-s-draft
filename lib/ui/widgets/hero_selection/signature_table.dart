import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/effect_icon_table.dart';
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
                  cell(
                    _SignatureName(
                      signature: signature,
                      icons: registry.effectIcons,
                    ),
                  ),
                  cell(Center(child: _SignatureCost(signature: signature))),
                  cell(
                    Center(child: _SignatureCooldown(signature: signature)),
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

/// Les signatures de la classe en disposition étroite (§5, B154), le tableau
/// ne tenant pas : un bloc par signature, empilés, dans l'ordre de `skills` —
/// l'icône et le nom ; le coût et la recharge ; l'effet.
class SignatureBlocks extends ConsumerWidget {
  const SignatureBlocks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final registry = selection.registry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, signature)
            in selection.hero.getSignatures(registry).indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SignatureName(
                  signature: signature,
                  icons: registry.effectIcons,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _SignatureCost(signature: signature),
                    const SizedBox(width: 16),
                    _SignatureCooldown(signature: signature),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  signature.getDescription(locale),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// L'icône de la sorte du premier effet, à sa couleur, puis le nom sur une
/// ligne (B163).
class _SignatureName extends StatelessWidget {
  const _SignatureName({required this.signature, required this.icons});

  final SignatureData signature;
  final EffectIconTable icons;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final visuals = effectVisualsOf(icons, signatureKind(signature) ?? '');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(visuals.icon, size: 19, color: visuals.color),
        const SizedBox(width: 6),
        // `Flexible` : un nom plus long qu'un bloc étroit s'y coupe au lieu
        // de déborder ; dans le tableau, la colonne prend sa largeur entière.
        Flexible(
          child: Text(
            signature.getName(locale),
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

/// Le coût d'une signature : le diamant cyan et le nombre.
class _SignatureCost extends StatelessWidget {
  const _SignatureCost({required this.signature});

  final SignatureData signature;

  @override
  Widget build(BuildContext context) => _IconValue(
        icon: Icons.diamond_rounded,
        tint: _costCyan,
        value: '${signature.cost}',
        ink: Colors.white,
      );
}

/// La recharge d'une signature : l'horloge et les tours, en or.
class _SignatureCooldown extends StatelessWidget {
  const _SignatureCooldown({required this.signature});

  final SignatureData signature;

  @override
  Widget build(BuildContext context) => _IconValue(
        icon: Icons.schedule_rounded,
        tint: _cooldownGold,
        value: AppLocalizations.of(context)!.signatureTurnsLeft(
          signature.cooldown,
        ),
        ink: _cooldownGold,
      );
}

/// Une icône et sa valeur, sur une ligne.
class _IconValue extends StatelessWidget {
  const _IconValue({
    required this.icon,
    required this.tint,
    required this.value,
    required this.ink,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: tint),
        const SizedBox(width: 4),
        Text(
          value,
          softWrap: false,
          style: TextStyle(fontSize: 13.5, color: ink),
        ),
      ],
    );
  }
}
