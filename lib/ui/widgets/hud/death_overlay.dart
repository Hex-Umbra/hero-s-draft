import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../screens/hero_selection_screen.dart';

/// Écran de fin de run affiché à la mort du héros (GameScreen).
///
/// Il n'efface pas la sauvegarde : `autosaveOrchestratorProvider` l'a déjà
/// fait à l'instant de la mort, avant même que cet écran ne s'affiche.
class DeathOverlay extends StatelessWidget {
  const DeathOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: Container(
        color: Colors.red.withAlpha(230),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.youAreDead,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                    child: Text(l10n.mainMenu),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const HeroSelectionScreen(),
                      ),
                    ),
                    child: Text(l10n.changeClass),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
