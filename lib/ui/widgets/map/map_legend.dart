import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

class LegendItem extends StatelessWidget {
  final IconData? icon;
  final Color? color;
  final String? emoji;
  final String label;

  const LegendItem({
    super.key,
    this.icon,
    this.color,
    this.emoji,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null)
            SizedBox(
              width: 20,
              height: 20,
              child: Center(
                child: Text(
                  emoji!,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            )
          else if (icon != null)
            Icon(icon!, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class MapLegend extends StatelessWidget {
  /// Vrai quand la carte montre la tête de ses boss : la légende dit alors
  /// que la tête est l'adversaire et la pastille, la récompense (bestiaire,
  /// vague 10, A41).
  final bool heads;

  const MapLegend({super.key, this.heads = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3728).withAlpha(230), // Brun foncé
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD2B48C)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.legendTitle,
            style: const TextStyle(
              color: Color(0xFFE8D5B5), // Couleur parchemin
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const Divider(color: Colors.white24),
          LegendItem(
            icon: Icons.flash_on,
            color: Colors.white,
            label: l10n.legendCombat,
          ),
          LegendItem(
            icon: Icons.warning_amber_rounded,
            color: Colors.redAccent,
            label: l10n.legendElite,
          ),
          LegendItem(
            icon: Icons.shopping_cart_outlined,
            color: Colors.amber,
            label: l10n.legendShop,
          ),
          LegendItem(
            icon: Icons.nightlight_round,
            color: Colors.greenAccent,
            label: l10n.legendRest,
          ),
          LegendItem(
            icon: Icons.help_outline,
            color: Colors.blueAccent,
            label: l10n.legendEvent,
          ),
          LegendItem(
            emoji: '🔄',
            label: Localizations.localeOf(context).languageCode == 'fr'
                ? "Autel des Reliques"
                : "Relic Shrine",
          ),
          LegendItem(
            icon: Icons.layers_rounded,
            color: Colors.deepPurpleAccent,
            label: l10n.wellName,
          ),
          const Divider(color: Colors.white24, height: 12),
          if (heads) LegendItem(emoji: '💀', label: l10n.legendBossHead),
          LegendItem(
            icon: Icons.style,
            color: Colors.orangeAccent,
            label: heads ? l10n.legendRewardCards : l10n.legendBossCards,
          ),
          LegendItem(
            icon: Icons.auto_awesome,
            color: Colors.cyanAccent,
            label: heads
                ? l10n.legendRewardXp
                : (Localizations.localeOf(context).languageCode == 'fr'
                      ? "Boss (XP & Or x3)"
                      : "Boss (3x XP & Gold)"),
          ),
          LegendItem(
            icon: Icons.diamond,
            color: Colors.deepPurpleAccent,
            label: heads ? l10n.legendRewardRelic : l10n.legendBossRelic,
          ),
        ],
      ),
    );
  }
}
