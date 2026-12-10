import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../game/controllers/combat_controller.dart';
import '../../../game/controllers/run_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/game_data_service.dart';
import 'enemy_sheet_view.dart';
import 'hero_sheet_view.dart';
import 'sheet_health_bar.dart';

/// Le panneau de la fiche du héros (spec P-05 vague 3 bis, §7.5, B113), posé à
/// côté de sa silhouette agrandie : sa classe et son niveau, sa barre, son
/// armure et sa Puissance, ses altérations puis ses bonus, ses signatures.
/// Une section vide ne s'affiche pas (B34).
class HeroSheetPanel extends ConsumerWidget {
  const HeroSheetPanel({super.key, required this.card, required this.armorVeil});

  /// La silhouette agrandie du héros, sur le canevas du jeu.
  final Rect card;
  final double armorVeil;

  static const double _width = 380;
  static const double _lineGap = 5;
  static const Color _hintColor = Color(0xFFC9C9D6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    final hero = ref
        .watch(gameDataLoaderProvider)
        .requireValue
        .heroes
        .where((h) => h.id == run.heroClassId)
        .firstOrNull;
    if (hero == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final view = HeroSheetView.of(
      hero: hero,
      run: run,
      combat: ref.watch(combatProvider),
      charges: ref.watch(chargeCatalogProvider),
      l10n: l10n,
      locale: Localizations.localeOf(context).languageCode,
    );
    final topLeft = SheetPlacement.topLeftFor(
      card: card,
      screen: MediaQuery.sizeOf(context),
      width: _width,
    );

    return Positioned(
      left: topLeft.dx,
      top: topLeft.dy,
      child: AbsorbPointer(
        child: SizedBox(
          width: _width,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C).withAlpha(245),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amberAccent.withAlpha(100), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(150),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        view.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFD740),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      view.level,
                      style: const TextStyle(color: Color(0xFF7C7C8A), fontSize: 12),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 12),
                SheetHealthBar(
                  currentPv: view.currentPv,
                  maxPv: view.maxPv,
                  armorVeil: armorVeil,
                  hero: true,
                  text: l10n.heroHpBar(view.currentPv, view.maxPv),
                ),
                const SizedBox(height: _lineGap),
                Wrap(
                  spacing: 18,
                  runSpacing: _lineGap,
                  children: [
                    Text(view.armor, style: _figure(const Color(0xFF00E5FF))),
                    Text('⚡ ${view.might}', style: _figure(const Color(0xFFFF5252))),
                  ],
                ),
                if (view.alterations.isNotEmpty)
                  ..._entries(l10n.sheetSectionAlterations, view.alterations,
                      const Color(0xFFFF8A80)),
                if (view.bonuses.isNotEmpty)
                  ..._entries(l10n.sheetSectionBonuses, view.bonuses,
                      const Color(0xFF69F0AE)),
                if (view.signatures.isNotEmpty) ...[
                  const SizedBox(height: _lineGap),
                  _sectionTitle(l10n.signatures.toUpperCase()),
                  for (final signature in view.signatures) ...[
                    const SizedBox(height: _lineGap),
                    Row(
                      children: [
                        Expanded(
                          child: Text(signature.text, style: _figure(Colors.white)),
                        ),
                        Text(
                          signature.state,
                          style: _figure(signature.ready
                              ? const Color(0xFF69F0AE)
                              : const Color(0xFFFFBF40)),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _entries(String title, List<SheetEntry> entries, Color color) => [
        const SizedBox(height: _lineGap),
        _sectionTitle(title),
        for (final entry in entries) ...[
          const SizedBox(height: _lineGap),
          Text(entry.text, style: _figure(color)),
          if (entry.hint case final hint?)
            Text(hint, style: const TextStyle(color: _hintColor, fontSize: 12)),
        ],
      ];

  static Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          color: Color(0xFF8E8E9C),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      );

  static TextStyle _figure(Color color) =>
      TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold);
}
