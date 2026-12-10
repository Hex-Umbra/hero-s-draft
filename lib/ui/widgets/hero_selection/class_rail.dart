import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../class_identity.dart';
import 'class_medal.dart';

/// Le cadre d'un élément de classe : la classe choisie bordée à sa couleur,
/// sur un fond de sa couleur à 22 % ; les autres sur du noir à 40 % (§4.2).
BoxDecoration _classTileDecoration(Color color, {required bool chosen}) =>
    BoxDecoration(
      color: chosen
          ? color.withValues(alpha: 0.22)
          : Colors.black.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: chosen ? color : Colors.white.withValues(alpha: 0.12),
        width: 2,
      ),
    );

/// La liste des classes, à gauche de la scène (spec P-05 vague 4 bis, §4.2,
/// B147) : un élément par classe, dans l'ordre de `displayOrder`, qui défile
/// au-delà de sa hauteur (A3). Taper un élément choisit la classe.
class ClassRail extends ConsumerWidget {
  const ClassRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final locale = Localizations.localeOf(context).languageCode;
    return ListView.separated(
      // Aucune marge héritée de `MediaQuery` : la scène place la liste.
      padding: EdgeInsets.zero,
      itemCount: selection.classes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final hero = selection.classes[index];
        final color = ClassIdentity.colorOf(hero);
        final chosen = hero.id == selection.hero.id;
        return GestureDetector(
          onTap: () =>
              ref.read(heroSelectionProvider.notifier).chooseHero(hero),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: _classTileDecoration(color, chosen: chosen),
            child: Row(
              children: [
                ClassMedal(hero: hero, size: 60),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hero.getName(locale),
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                      Text(
                        hero.getDescription(locale),
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: Colors.white.withValues(alpha: 0.69),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// La liste des classes en disposition étroite (§5, B154) : un bandeau
/// horizontal qui défile, un médaillon de 48 et le nom par classe, la classe
/// choisie encadrée à sa couleur. Taper un élément choisit la classe.
class ClassStrip extends ConsumerWidget {
  const ClassStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final locale = Localizations.localeOf(context).languageCode;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, hero) in selection.classes.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            GestureDetector(
              onTap: () =>
                  ref.read(heroSelectionProvider.notifier).chooseHero(hero),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
                decoration: _classTileDecoration(
                  ClassIdentity.colorOf(hero),
                  chosen: hero.id == selection.hero.id,
                ),
                child: Row(
                  children: [
                    ClassMedal(hero: hero, size: 48),
                    const SizedBox(width: 10),
                    Text(
                      hero.getName(locale),
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: ClassIdentity.colorOf(hero),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
