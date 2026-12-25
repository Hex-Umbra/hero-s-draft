import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../../game/systems/hud_layout.dart';
import '../../../game/systems/intent_texts.dart';
import '../../../models/card_instance.dart';
import '../ui_card.dart';
import 'hud_text.dart';

/// La carte qu'un vol annoncé prendrait, au-dessus de la défausse (biomes,
/// vague 5, V29) : là seulement quand il y en a une. Elle ne prend aucun appui.
class AimedCard extends StatelessWidget {
  const AimedCard({super.key, required this.layout, required this.card});

  final HudLayout layout;
  final CardInstance card;

  /// Ses mesures, en px réf de HUD : celles de la page du combat.
  static const Size _card = Size(7 * hudCqw * 70 / 110, 7 * hudCqw);
  static const double _frame = 0.35 * hudCqw;
  static const double _glow = 1.2 * hudCqw;
  static const double _labelSize = 1.3 * hudCqw;

  /// L'écart avec le dos le plus haut de la défausse.
  static const double _aboveDiscard = 22;

  /// La hauteur à laquelle la carte se dessine, avant d'être réduite.
  static const double _faceHeight = 220;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final u = layout.u;
    final pile = layout.discardPileCenter;
    return Positioned(
      left: pile.dx,
      top: pile.dy - layout.pileSize.height / 2 - _aboveDiscard * u,
      child: IgnorePointer(
        child: FractionalTranslation(
          translation: const Offset(-0.5, -1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0A14),
                  border: Border.all(color: IntentPips.charmColor, width: _frame * u),
                  boxShadow: [BoxShadow(color: IntentPips.charmColor, blurRadius: _glow * u)],
                ),
                child: SizedBox(
                  width: _card.width * u,
                  height: _card.height * u,
                  child: FittedBox(
                    child: SizedBox(
                      height: _faceHeight,
                      width: _faceHeight * 70 / 110,
                      child: UiCard.fromInstance(
                        card: card,
                        locale: l10n.localeName,
                        l10n: l10n,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 0.25 * hudCqw * u),
              HudText(
                l10n.theftAimedLabel,
                size: _labelSize * u,
                color: IntentPips.charmColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
