import 'package:material_ui/material_ui.dart';

import '../../game/controllers/run_controller.dart';
import '../../l10n/app_localizations.dart';

/// Le livre des scores d'une run gagnée (biomes, vague 6, W37). [run] est la
/// run telle que la victoire l'a figée, son score écrit. Le fermer ramène à
/// l'accueil (M143).
class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key, required this.run});

  final RunState run;

  static Route<void> route(RunState run) => MaterialPageRoute<void>(
        builder: (_) => ScoresScreen(run: run),
      );

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: Text(AppLocalizations.of(context)!.scoresClose),
            ),
          ),
        ),
      );
}
