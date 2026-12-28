import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../game/systems/hud_layout.dart';
import '../../screens/deck_screen.dart';
import 'hud_text.dart';

/// La barre du haut compacte (spec P-05 vague 3 bis, §7.2) : l'acte et le
/// niveau en haut à gauche, et, de droite à gauche, la pause, le deck, le son,
/// icônes de 26·u sans fond ; chaque `IconButton` garde sa cible de 48.
class CombatTopBar extends StatelessWidget {
  final HudLayout layout;
  final int act;
  final int currentLevel;
  final VoidCallback onPauseTap;
  final bool muted;
  final VoidCallback onMuteTap;

  const CombatTopBar({
    super.key,
    required this.layout,
    required this.act,
    required this.currentLevel,
    required this.onPauseTap,
    required this.muted,
    required this.onMuteTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final u = layout.u;
    final icons = [
      (Icons.pause_circle_outline, Colors.white, null, onPauseTap),
      (
        Icons.style,
        Colors.amber,
        l10n.myDeck,
        () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const DeckScreen(allowMerge: false),
              ),
            ),
      ),
      (muted ? Icons.volume_off : Icons.volume_up, Colors.white, l10n.muteAll, onMuteTap),
    ];
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: layout.actLevelAnchor.dx,
            top: layout.actLevelAnchor.dy,
            child: IgnorePointer(
              child: FractionalTranslation(
                translation: const Offset(0, -0.5),
                child: HudText(
                  l10n.actLevel(act, currentLevel),
                  size: hudActLevelFontSize * u,
                  color: const Color(0xFFFFBF40),
                  align: TextAlign.left,
                ),
              ),
            ),
          ),
          for (var k = 0; k < icons.length; k++)
            Positioned(
              left: layout.topIconCenters[k].dx - hudTopIconHalfTarget,
              top: layout.topIconCenters[k].dy - hudTopIconHalfTarget,
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 2 * hudTopIconHalfTarget,
                  height: 2 * hudTopIconHalfTarget,
                ),
                icon: Icon(
                  icons[k].$1,
                  color: icons[k].$2,
                  size: 26 * u,
                  shadows: hudIconEdge,
                ),
                tooltip: icons[k].$3,
                onPressed: icons[k].$4,
              ),
            ),
        ],
      ),
    );
  }
}
