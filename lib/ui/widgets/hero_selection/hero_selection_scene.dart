import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection_layout.dart';
import 'class_rail.dart';
import 'hero_deck_column.dart';
import 'hero_portrait.dart';
import 'hero_sheet.dart';

/// La scène de la sélection du héros (A1) : 1920 × 1024 sous l'en-tête, mise
/// à l'échelle d'un seul facteur [k] par un `FittedBox`, centrée dans [body],
/// son coin calé sur le pixel physique pour qu'un portrait net le reste (B158).
class HeroSelectionScene extends ConsumerWidget {
  const HeroSelectionScene({super.key, required this.body, required this.k});

  final Size body;
  final double k;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final hero = ref.watch(heroSelectionProvider).hero;
    final width = heroSceneWidth * k;
    final height = heroSceneHeight * k;
    return Stack(
      children: [
        Positioned(
          left: snapToPhysical((body.width - width) / 2, dpr),
          top: snapToPhysical((body.height - height) / 2, dpr),
          width: width,
          height: height,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: heroSceneWidth,
              height: heroSceneHeight,
              child: Stack(
                children: [
                  const Positioned(
                    left: 24,
                    top: 20,
                    width: 250,
                    height: 988,
                    child: ClassRail(),
                  ),
                  const Positioned(
                    left: 298,
                    top: 20,
                    width: 910,
                    height: 988,
                    child: HeroSheet(),
                  ),
                  // Le portrait se place en coordonnées de scène, au-dessus de
                  // la fiche : c'est là que son coin se cale sur le pixel
                  // physique. Il ne prend aucun geste.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ScenePortrait(hero: hero, k: k, dpr: dpr),
                    ),
                  ),
                  const Positioned(
                    left: 1232,
                    top: 20,
                    width: 664,
                    height: 988,
                    child: HeroDeckColumn(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
