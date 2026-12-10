import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/hero_skills_link.dart';
import '../class_identity.dart';
import 'class_rail.dart';
import 'hero_deck_column.dart';
import 'hero_portrait.dart';
import 'hero_sheet.dart';
import 'passive_card.dart';
import 'signature_table.dart';

/// La sélection du héros sur fenêtre étroite (spec P-05 vague 4 bis, §5,
/// B154), sous `k < 0,6` : une seule colonne qui défile, aux tailles en px
/// logiques, sans facteur `k` — la liste en bandeau, la fiche, le deck. Le
/// compteur et le bouton d'entrée restent fixés en bas, hors du défilement.
class HeroSelectionNarrow extends ConsumerWidget {
  const HeroSelectionNarrow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final hero = selection.hero;
    final color = ClassIdentity.colorOf(hero);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final passive = selection.passive;
    final draft = selection.draft;
    final label = TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      color: color,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // La zone du portrait : 40 % de la largeur de l'écran (§5).
        final zone = 0.4 * constraints.maxWidth;
        final blocks = <Widget>[
          const ClassStrip(),
          // `IntrinsicHeight` donne au portrait la hauteur de la rangée : il
          // s'aligne en bas de sa zone, le texte à côté reste centré.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NarrowPortrait(hero: hero, zone: zone),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        hero.getName(locale),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: color,
                          shadows: const [
                            Shadow(offset: Offset(0, 2), blurRadius: 8),
                          ],
                        ),
                      ),
                      Text(
                        hero.getDescription(locale),
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.white.withValues(alpha: 0.69),
                        ),
                      ),
                      const SizedBox(height: 10),
                      MightBlock(hero: hero),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in heroStats(hero))
                SizedBox(
                  width: 96,
                  child: StatCard(stat: entry.stat, value: entry.value),
                ),
            ],
          ),
          // Une classe sans passif n'en montre ni carte ni titre (A5).
          if (selection.passives.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.heroSelectPassivesLabel, style: label),
                for (final p in selection.passives) ...[
                  const SizedBox(height: 8),
                  PassiveRow(key: ValueKey(p.id), passive: p),
                ],
              ],
            ),
          if (hero.getSignatures(selection.registry).isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.signatures, style: label),
                const SizedBox(height: 8),
                const SignatureBlocks(),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.heroSelectDeckTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              const DeckSlotsRow(spacing: 8),
            ],
          ),
          // Sans passif, ni lot ni section (A5).
          if (passive != null && draft.lot.isNotEmpty)
            DeckOfferSection(
              title: l10n.draftDeckLotSection(passive.getName(locale)),
              titleColor: color,
              cards: draft.lot,
              quota: draft.lotQuota,
              cardWidth: 94,
              runSpacing: 8,
            ),
          DeckOfferSection(
            title: l10n.draftDeckNeutralSection,
            titleColor: Colors.white,
            cards: draft.neutrals,
            quota: draft.neutralQuota,
            cardWidth: 94,
            runSpacing: 16,
          ),
        ];

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, block) in blocks.indexed) ...[
                      if (i > 0) const SizedBox(height: 16),
                      block,
                    ],
                  ],
                ),
              ),
            ),
            // Fixés au bas de l'écran, hors du défilement (§5, point 4).
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xCC10121A),
                border: Border(
                  top: BorderSide(
                    color: color.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  DeckCounter(picked: selection.chosen.length, color: color),
                  const SizedBox(width: 12),
                  const Expanded(child: EnterUmbraButton(height: 48)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
