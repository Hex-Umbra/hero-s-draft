import 'package:material_ui/material_ui.dart';

import '../../../game/systems/intent_texts.dart';
import '../../../game/systems/pit_rules.dart';
import '../../../game/systems/rewind_pips.dart';
import '../../../game/systems/status_readout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/enemy_instance.dart';

/// Vrai si l'infobulle, haute de [height], tient au-dessus des pastilles
/// [pips] sans passer sur les icônes du haut, dont le bas est [topClearance]
/// (§7.4).
bool intentTooltipFitsAbove({
  required Rect pips,
  required double height,
  required double topClearance,
  double gap = 8,
}) =>
    pips.top - gap - height >= topClearance;

/// L'infobulle d'une intention (spec P-05 vague 3 bis, A10, §7.4) : le
/// libellé dans la couleur de la première pastille, barré pour un ennemi
/// gelé ou un coup annulé, qui le grise (bestiaire, vague 10, B315), puis sa
/// phrase ; d'un ennemi étourdi, ce seul état (biomes, vague 6, M148) ;
/// l'acte du Recommencement à la suite, son nom et sa phrase (W21). 280 de large
/// au plus, au-dessus des pastilles s'il y a la place, sinon dessous. Aucun
/// appui.
class IntentTooltip extends StatelessWidget {
  const IntentTooltip({
    super.key,
    required this.enemy,
    required this.board,
    required this.burial,
    required this.pips,
    required this.topClearance,
    required this.charges,
    required this.locale,
  });

  final EnemyInstance enemy;

  /// Le plateau du rendu, où le nom de la cible d'un soutien se lit.
  final List<EnemyInstance> board;

  /// Ce que dit l'annonce d'un enterrement (biomes, vague 2, C8).
  final Burial burial;
  final Rect pips;
  final double topClearance;
  final ChargeCatalog charges;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final intent = enemy.effectiveIntent;
    final stunned = enemy.isStunned;
    final skippingCharge = stunned ? null : enemy.skippingCharge;
    final skippedState = skippingCharge == null
        ? null
        : charges[skippingCharge]?.brokenName(locale);
    final skipped = intent != null && skippedState != null;
    final cancelled = enemy.isCancelled && !skipped && !stunned;
    final pipList = IntentPips.of(
      intent,
      skipped: false,
      l10n: l10n,
      stunned: stunned ? enemy.data : null,
    );
    final borderColor = IntentPips.frameColorOf(enemy, pipList);
    return IgnorePointer(
      child: CustomSingleChildLayout(
        delegate: _IntentTooltipLayout(pips: pips, topClearance: topClearance),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2C).withAlpha(245),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(185),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
              children: [
                TextSpan(
                  text: stunned
                      ? '${l10n.stunned(enemy.data.genderFr)}\n'
                      : '${IntentTexts.label(l10n, intent)}\n',
                  style: TextStyle(
                    color: intent == null && !stunned
                        ? Colors.white70
                        : cancelled
                            ? IntentPips.countColor
                            : pipList.first.color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: skipped || cancelled
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                TextSpan(
                  text: stunned
                      ? l10n.stunnedHint
                      : IntentTexts.explanation(
                            l10n,
                            intent: intent,
                            enemyName: enemy.data.getName(locale),
                            skippedState: skippedState,
                            cancelled: cancelled,
                            statusName: (id) =>
                                statusOrChargeName(id, charges, l10n, locale),
                            summon: IntentTexts.summonOf(enemy, locale),
                            hatchling: IntentTexts.hatchlingOf(enemy, locale),
                            targetName:
                                IntentTexts.targetNameOf(enemy, board, l10n),
                            noPreyBlow: IntentTexts.noPreyBlowOf(enemy, l10n),
                            burial: burial,
                            coins: enemy.loot,
                            faults: enemy.faults,
                            faultCost: IntentTexts.faultCostOf(enemy, l10n),
                          ),
                  style: skipped
                      ? const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontWeight: FontWeight.bold,
                        )
                      : null,
                ),
                if (enemy.rewind.act case final act?) ...[
                  TextSpan(
                    text: '\n${RewindPips.textsOf(act, l10n).title}\n',
                    style: const TextStyle(
                      color: RewindPips.color,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: RewindPips.textsOf(act, l10n).hint),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntentTooltipLayout extends SingleChildLayoutDelegate {
  const _IntentTooltipLayout({required this.pips, required this.topClearance});

  final Rect pips;
  final double topClearance;

  static const double _gap = 8;
  static const double _margin = 16;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = (pips.center.dx - childSize.width / 2)
        .clamp(_margin, size.width - _margin - childSize.width)
        .toDouble();
    final above = intentTooltipFitsAbove(
      pips: pips,
      height: childSize.height,
      topClearance: topClearance,
      gap: _gap,
    );
    return Offset(
      x,
      above ? pips.top - _gap - childSize.height : pips.bottom + _gap,
    );
  }

  @override
  bool shouldRelayout(_IntentTooltipLayout old) =>
      old.pips != pips || old.topClearance != topClearance;
}
