import 'package:material_ui/material_ui.dart';

import '../../../game/services/displayed_effect_value.dart';
import '../../../game/services/effect_line_texts.dart';
import '../../../game/services/effect_resolver.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/combat_state.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/effect_icon_table.dart';
import '../../../models/data/signature_evolution_data.dart';
import '../../../models/entity_stats.dart';
import '../../../models/signature_instance.dart';
import '../effect_style.dart';
import '../ui_card/ui_card_helpers.dart';

// Le médaillon du coût et son écart : la colonne de texte commence après eux.
const double _medallionSize = 20;
const double _medallionGap = 6;

/// Le détail d'une signature (spec P-05 vague 3 bis, §6.5), posé par
/// `GameScreen` à côté de son médaillon : la tuile déployée d'hier — le coût,
/// le nom, le type et le niveau, la liste des effets, les évolutions prises et
/// le compte de recharge. Aucun appui.
class SignatureDetail extends StatelessWidget {
  final SignatureInstance signature;
  final CombatState combatState;
  final EntityStats heroStats;
  final EffectIconTable effectIcons;
  final ChargeCatalog charges;
  final Color classColor;

  const SignatureDetail({
    super.key,
    required this.signature,
    required this.combatState,
    required this.heroStats,
    required this.effectIcons,
    required this.charges,
    required this.classColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < 600;
    final turnsLeft = combatState.signatureTurnsLeft(signature.data.id);
    final affordable = EffectResolver.canAfford(signature.asCard, heroStats);
    // Recharge ou mana insuffisant : le détail porte le même aspect grisé.
    final grayedOut = turnsLeft > 0 || !affordable;
    final taken = signature.taken;
    final typeSize = compact ? 9.0 : 10.0;

    return IgnorePointer(
      child: Container(
        width: compact ? 170 : 220,
        padding: const EdgeInsets.all(6),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: grayedOut ? const Color(0xFF2A2A2A) : neutralCardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: grayedOut ? Colors.grey : classColor,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CostMedallion(cost: signature.cost, unaffordable: !affordable),
                const SizedBox(width: _medallionGap),
                Expanded(
                  child: _header(context, l10n, grayedOut, compact, typeSize),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _EffectList(
              lines: DisplayedEffectValue.signatureLines(
                signature,
                hero: heroStats,
                combat: combatState,
              ),
              effectIcons: effectIcons,
              charges: charges,
              compact: compact,
              grayedOut: grayedOut,
            ),
            if (taken.isNotEmpty) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(
                  left: _medallionSize + _medallionGap,
                ),
                // Un niveau écrit à côté d'une puce peut porter la rangée
                // au-delà de la colonne de texte : elle se réduit d'un bloc.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      for (final (evolution, level) in taken)
                        _evolutionChip(
                          evolution,
                          level,
                          grayedOut,
                          compact,
                          typeSize,
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (turnsLeft > 0) ...[
              const SizedBox(height: 4),
              Center(child: _turnsLeft(l10n, turnsLeft, compact)),
            ],
          ],
        ),
      ),
    );
  }

  /// Une puce d'évolution : l'icône, puis, dès le niveau 2, le niveau écrit à
  /// sa droite, à la taille du badge et à la couleur de la puce.
  Widget _evolutionChip(
    SignatureEvolutionData evolution,
    int level,
    bool grayedOut,
    bool compact,
    double typeSize,
  ) {
    final color = grayedOut ? Colors.white38 : null;
    final icon = EvolutionIcon(
      evolution: evolution,
      size: compact ? 16 : 18,
      color: color,
    );
    if (level < 2) return icon;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 1,
      children: [
        icon,
        Text(
          '$level',
          style: TextStyle(
            color: color ?? EvolutionIcon.tintOf(evolution),
            fontSize: typeSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Le nom, puis le type et, à son bout, le badge de niveau (A36).
  Widget _header(
    BuildContext context,
    AppLocalizations l10n,
    bool grayedOut,
    bool compact,
    double typeSize,
  ) {
    final data = signature.data;
    final level = signature.level;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.getName(l10n.localeName),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: grayedOut ? Colors.white38 : Colors.white,
            fontSize: compact ? 11 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Row(
          children: [
            Flexible(
              child: Text(
                getCardTypeLabel(context, data.type),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: getCardTypeColor(data.type, isGrayedOut: grayedOut),
                  fontSize: typeSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (level > 0) ...[
              const SizedBox(width: 4),
              Text(
                l10n.levelLabel(level),
                maxLines: 1,
                style: TextStyle(
                  color: grayedOut ? Colors.white38 : Colors.amberAccent,
                  fontSize: typeSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _turnsLeft(AppLocalizations l10n, int turnsLeft, bool compact) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_bottom, size: compact ? 11 : 12, color: Colors.white),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              l10n.signatureTurnsLeft(turnsLeft),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 10 : 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
}

/// La liste des effets (A42) : une ligne par entrée de [lines], dans l'ordre
/// de résolution — l'icône, toujours à sa couleur, puis sa phrase ; l'icône
/// seule pour une sorte sans phrase.
class _EffectList extends StatelessWidget {
  final List<EffectLine> lines;
  final EffectIconTable effectIcons;
  final ChargeCatalog charges;
  final bool compact;
  final bool grayedOut;

  const _EffectList({
    required this.lines,
    required this.effectIcons,
    required this.charges,
    required this.compact,
    required this.grayedOut,
  });

  Widget _line(EffectLine line, AppLocalizations l10n) {
    final visuals = effectVisualsOf(effectIcons, line.kind);
    final phrase = EffectLineTexts.phrase(l10n, line, charges);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Icon(visuals.icon, size: 16, color: visuals.color),
        if (phrase != null)
          Expanded(
            child: Text(
              phrase,
              style: TextStyle(
                color: grayedOut ? Colors.white38 : Colors.white70,
                fontSize: compact ? 10 : 11,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [for (final line in lines) _line(line, l10n)],
    );
  }
}

class _CostMedallion extends StatelessWidget {
  final int cost;
  final bool unaffordable;

  const _CostMedallion({required this.cost, required this.unaffordable});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _medallionSize,
      height: _medallionSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: unaffordable ? Colors.redAccent : Colors.blueAccent,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Text(
        '$cost',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
