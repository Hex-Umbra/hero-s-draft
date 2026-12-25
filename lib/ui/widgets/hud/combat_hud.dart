import 'package:material_ui/material_ui.dart';
import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/mana_reserve.dart';
import '../../../models/card_instance.dart';
import 'aimed_card.dart';
import 'combat_top_bar.dart';
import 'draw_piles.dart';
import 'end_turn_seal.dart';
import 'fare_notice.dart';
import 'mana_orb.dart';

/// L'interface de combat sans panneau (spec P-05 vague 3 bis, §7, B108) : la
/// barre du haut compacte, l'orbe, le sceau et le compteur, les avertissements,
/// les piles, chacun à sa place de la maquette × `u`. Rien d'autre ne prend
/// l'appui que les trois icônes du haut et le disque du sceau (§7.2).
class CombatHud extends StatelessWidget {
  const CombatHud({
    super.key,
    required this.act,
    required this.level,
    required this.muted,
    required this.onPauseTap,
    required this.onMuteTap,
    required this.currentMana,
    required this.maxMana,
    this.reservePreview,
    required this.canEndTurn,
    required this.onEndTurnTap,
    required this.showManaWarning,
    required this.showRemainingManaWarning,
    required this.turnCount,
    required this.drawCount,
    required this.discardCount,
    required this.aimedCard,
    required this.fareDue,
  });

  final int act;
  final int level;
  final bool muted;
  final VoidCallback onPauseTap;
  final VoidCallback onMuteTap;
  final int currentMana;
  final int maxMana;
  final ManaReservePreview? reservePreview;
  final bool canEndTurn;
  final VoidCallback onEndTurnTap;
  final bool showManaWarning;
  final bool showRemainingManaWarning;
  final int turnCount;
  final int drawCount;
  final int discardCount;

  /// La carte que vise un vol annoncé ; nulle sans elle.
  final CardInstance? aimedCard;

  /// Le mana que l'obole prendrait si le tour finissait ; 0 sans elle.
  final int fareDue;

  @override
  Widget build(BuildContext context) {
    final layout = HudLayout.of(MediaQuery.sizeOf(context));
    return Positioned.fill(
      child: Stack(
        children: [
          DrawPiles(layout: layout, drawCount: drawCount, discardCount: discardCount),
          if (aimedCard case final card?) AimedCard(layout: layout, card: card),
          ManaOrb(
            layout: layout,
            currentMana: currentMana,
            maxMana: maxMana,
            reservePreview: reservePreview,
          ),
          if (fareDue > 0) FareNotice(layout: layout, fare: fareDue),
          EndTurnSeal(
            layout: layout,
            canEndTurn: canEndTurn,
            onEndTurnTap: onEndTurnTap,
            showManaWarning: showManaWarning,
            showRemainingManaWarning: showRemainingManaWarning,
            turnCount: turnCount,
            reservePreview: reservePreview,
          ),
          CombatTopBar(
            layout: layout,
            act: act,
            currentLevel: level,
            onPauseTap: onPauseTap,
            muted: muted,
            onMuteTap: onMuteTap,
          ),
        ],
      ),
    );
  }
}
