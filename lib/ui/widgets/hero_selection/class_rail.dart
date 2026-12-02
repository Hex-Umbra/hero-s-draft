import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../class_identity.dart';
import 'class_medal.dart';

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
            decoration: BoxDecoration(
              color: chosen
                  ? color.withValues(alpha: 0.22)
                  : Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: chosen ? color : Colors.white.withValues(alpha: 0.12),
                width: 2,
              ),
            ),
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
