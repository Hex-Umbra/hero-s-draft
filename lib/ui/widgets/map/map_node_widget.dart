import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../../models/data/enemy_data.dart';
import '../../../models/map_node.dart';

class MapNodeWidget extends StatefulWidget {
  final MapNode node;

  /// Le boss que nomme un nœud de boss : sa tête remplace l'icône (bestiaire,
  /// vague 10, A40). Nul, le nœud garde son icône.
  final EnemyData? boss;

  /// La classe du héros, qui choisit la tête du boss.
  final String heroClass;
  final bool isAvailable;
  final bool isCurrent;
  final VoidCallback onTap;
  final Function(String, String) onShowTooltip;
  final VoidCallback onHideTooltip;
  final VoidCallback onHoverEnter;
  final VoidCallback onHoverExit;

  const MapNodeWidget({
    super.key,
    required this.node,
    this.boss,
    required this.heroClass,
    required this.isAvailable,
    required this.isCurrent,
    required this.onTap,
    required this.onShowTooltip,
    required this.onHideTooltip,
    required this.onHoverEnter,
    required this.onHoverExit,
  });

  @override
  State<MapNodeWidget> createState() => _MapNodeWidgetState();
}

class _MapNodeWidgetState extends State<MapNodeWidget> {
  bool _isHovered = false;

  (String, String) _getTooltipData(AppLocalizations l10n) {
    switch (widget.node.type) {
      case MapNodeType.combat:
        return (l10n.tooltipCombatTitle, l10n.tooltipCombatDesc);
      case MapNodeType.elite:
        return (l10n.tooltipEliteTitle, l10n.tooltipEliteDesc);
      case MapNodeType.shop:
        return (l10n.tooltipShopTitle, l10n.tooltipShopDesc);
      case MapNodeType.rest:
        return (l10n.tooltipRestTitle, l10n.tooltipRestDesc);
      case MapNodeType.event:
        return (l10n.tooltipEventTitle, l10n.tooltipEventDesc);
      case MapNodeType.relicExchange:
        final isFr = Localizations.localeOf(context).languageCode == 'fr';
        return (
          isFr ? "Autel des Reliques" : "Relic Shrine",
          isFr
              ? "Échangez 3 de vos reliques contre une relique de rareté supérieure."
              : "Exchange 3 of your relics for a higher rarity relic."
        );
      case MapNodeType.forgeFusion:
        return (l10n.wellName, l10n.wellDesc);
      case MapNodeType.boss:
        final boss = widget.boss;
        final name = boss?.getName(Localizations.localeOf(context).languageCode);
        if (widget.node.bossRewardType == BossRewardType.cards) {
          return (
            name == null
                ? l10n.legendBossCards
                : l10n.tooltipBossNamed(name, l10n.bossRewardCards),
            l10n.tooltipBossDesc,
          );
        } else if (widget.node.bossRewardType == BossRewardType.doubleXp) {
          // Le triple, et la rune (spec P-43 E3, §4.6, A25).
          return (
            name == null
                ? l10n.legendBossXp
                : l10n.tooltipBossNamed(name, l10n.bossRewardXp),
            l10n.tooltipBossXpDesc,
          );
        } else if (widget.node.bossRewardType == BossRewardType.improvedRelic) {
          return (
            name == null
                ? l10n.legendBossRelic
                : l10n.tooltipBossNamed(name, l10n.bossRewardRelic),
            l10n.tooltipBossDesc,
          );
        }
        // Un boss nommé sans récompense est celui de la finale (biomes, vague 6,
        // W5).
        return name == null
            ? (l10n.tooltipBossTitle, l10n.tooltipBossDesc)
            : (name, l10n.tooltipFinalBossDesc);
    }
  }

  /// La tête du boss sur son nœud (A40, B314) : 84 px, 102 au survol, en
  /// pleine opacité dès le début de l'acte ; l'anneau seul dit l'accès. La
  /// pastille de la récompense est à son coin bas droit ; un nœud qui n'en
  /// annonce pas n'en a pas.
  Widget _head(EnemyData boss, IconData icon, Color color) {
    final lifted = _isHovered && widget.isAvailable;
    final ring = widget.isCurrent
        ? Colors.yellow
        : (lifted
              ? Colors.white
              : (widget.isAvailable ? color : color.withAlpha(128)));
    final size = lifted ? 102.0 : 84.0;
    final badge = lifted ? 41.0 : 34.0;
    return SizedBox(
      width: 102,
      height: 102,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              shape: BoxShape.circle,
              border: Border.all(
                color: ring,
                width: widget.isCurrent || _isHovered ? 4 : 3,
              ),
              boxShadow: widget.isCurrent || lifted
                  ? [
                      BoxShadow(
                        color: (widget.isCurrent ? Colors.yellow : color)
                            .withAlpha(128),
                        blurRadius: lifted ? 20 : 15,
                        spreadRadius: lifted ? 4 : 2,
                      ),
                    ]
                  : [],
            ),
            child: ClipOval(
              child: Image.asset(
                boss.lookFor(widget.heroClass).headPath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          if (widget.node.bossRewardType != null)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              left: 51 + size * 0.405 - badge / 2,
              top: 51 + size * 0.381 - badge / 2,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.isAvailable ? color : color.withAlpha(128),
                    width: 2,
                  ),
                ),
                child: Icon(
                  icon,
                  color: widget.isAvailable ? color : color.withAlpha(128),
                  size: lifted ? 23 : 19,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    IconData icon;
    Color color;

    switch (widget.node.type) {
      case MapNodeType.combat:
        icon = Icons.flash_on;
        color = Colors.white70;
        break;
      case MapNodeType.elite:
        icon = Icons.warning_amber_rounded;
        color = Colors.redAccent;
        break;
      case MapNodeType.shop:
        icon = Icons.shopping_cart_outlined;
        color = Colors.amber;
        break;
      case MapNodeType.rest:
        icon = Icons.nightlight_round;
        color = Colors.greenAccent;
        break;
      case MapNodeType.event:
        icon = Icons.help_outline;
        color = Colors.blueAccent;
        break;
      case MapNodeType.relicExchange:
        icon = Icons.refresh;
        color = Colors.tealAccent;
        break;
      case MapNodeType.forgeFusion:
        icon = Icons.layers_rounded;
        color = Colors.deepPurpleAccent;
        break;
      case MapNodeType.boss:
        if (widget.node.bossRewardType == BossRewardType.cards) {
          icon = Icons.style;
          color = Colors.orangeAccent;
        } else if (widget.node.bossRewardType == BossRewardType.doubleXp) {
          icon = Icons.auto_awesome;
          color = Colors.cyanAccent;
        } else if (widget.node.bossRewardType == BossRewardType.improvedRelic) {
          icon = Icons.diamond;
          color = Colors.deepPurpleAccent;
        } else {
          icon = Icons.dangerous;
          color = Colors.purpleAccent;
        }
        break;
    }

    final tooltipData = _getTooltipData(l10n);
    final boss = widget.boss;
    // La tête déborde le disque de 70 : le nœud reste centré sur sa place.
    final half = boss == null ? 35.0 : 51.0;

    return Positioned(
      left: widget.node.position.x - half,
      top: widget.node.position.y - half + 80.0,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
          widget.onHoverEnter();
          if (boss != null) {
            widget.onShowTooltip(tooltipData.$1, tooltipData.$2);
          }
        },
        onExit: (_) {
          setState(() => _isHovered = false);
          widget.onHoverExit();
          if (boss != null) widget.onHideTooltip();
        },
        cursor: widget.isAvailable
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: widget.isAvailable ? widget.onTap : null,
          onLongPressStart: (_) =>
              widget.onShowTooltip(tooltipData.$1, tooltipData.$2),
          onLongPressEnd: (_) => widget.onHideTooltip(),
          child: Column(
            children: [
              if (boss != null)
                Opacity(
                  opacity: widget.node.isCompleted ? 0.4 : 1.0,
                  child: _head(boss, icon, color),
                )
              else
                Opacity(
                opacity: widget.node.isCompleted
                    ? 0.4
                    : (widget.isAvailable ? 1.0 : 0.2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _isHovered && widget.isAvailable ? 85 : 70,
                  height: _isHovered && widget.isAvailable ? 85 : 70,
                  decoration: BoxDecoration(
                    color: widget.isCurrent
                        ? const Color(0xFF2A2A40)
                        : const Color(0xFF1A1A2E),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.isCurrent
                          ? Colors.yellow
                          : (_isHovered && widget.isAvailable
                                ? Colors.white
                                : (widget.isAvailable
                                      ? color
                                      : color.withAlpha(128))),
                      width: widget.isCurrent || _isHovered ? 4 : 2,
                    ),
                    boxShadow:
                        (widget.isCurrent || (_isHovered && widget.isAvailable))
                        ? [
                            BoxShadow(
                              color: (widget.isCurrent ? Colors.yellow : color)
                                  .withAlpha(128),
                              blurRadius: _isHovered ? 20 : 15,
                              spreadRadius: _isHovered ? 4 : 2,
                            ),
                          ]
                        : [],
                  ),
                  child: widget.node.type == MapNodeType.relicExchange
                      ? Center(
                          child: Text(
                            '🔄',
                            style: TextStyle(
                              fontSize: _isHovered && widget.isAvailable ? 38 : 32,
                            ),
                          ),
                        )
                      : Icon(
                          icon,
                          color: widget.isAvailable || widget.isCurrent
                              ? color
                              : color.withAlpha(128),
                          size: _isHovered && widget.isAvailable ? 42 : 35,
                        ),
                ),
              ),
              if (widget.node.isCompleted)
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
