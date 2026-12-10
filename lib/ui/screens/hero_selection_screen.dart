import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../game/controllers/hero_selection_controller.dart';
import '../../game/systems/hero_selection_layout.dart';
import '../../services/audio/audio_providers.dart';
import '../../services/audio/music_scene.dart';
import '../widgets/hero_selection/hero_selection_narrow.dart';
import '../widgets/hero_selection/hero_selection_scene.dart';
import '../widgets/page_header.dart';
import '../widgets/screen_scaffold.dart';
import 'card_dictionary_screen.dart';

/// La sélection du héros (B147) : la classe, son passif et le deck de départ
/// sur un seul écran. La run ne naît qu'à « Entrer dans l'Umbra ».
class HeroSelectionScreen extends ConsumerWidget {
  const HeroSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(musicConductorProvider).onScene(MusicScene.menu);
    // Observé, et non lu : le fournisseur `autoDispose` vit tant que l'écran
    // l'observe ; lu dans un geste sans observateur, il renaîtrait vide (A4).
    ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;

    return ScreenScaffold(
      backgroundType: ScreenBackgroundType.dark,
      appBar: PageHeader(
        title: l10n.heroSelectTitle,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: l10n.cardDictionary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CardDictionaryScreen(),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final body = constraints.biggest;
          final k = heroSceneScale(body);
          // Trois colonnes tant que `k ≥ 0,6` ; en dessous, une seule qui
          // défile (B154).
          return showsThreeColumns(k)
              ? HeroSelectionScene(body: body, k: k)
              : const HeroSelectionNarrow();
        },
      ),
    );
  }
}
