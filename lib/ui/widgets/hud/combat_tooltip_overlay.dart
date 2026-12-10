import 'package:material_ui/material_ui.dart';
import '../../../game/systems/hud_layout.dart';

/// L'infobulle de description d'une carte en combat (spec P-05 vague 3 bis,
/// §7.4, B125) : à côté du héros, du côté opposé à la carte focalisée,
/// au-delà du médaillon de ce côté. Jamais d'appui : visible, elle prendrait
/// le toucher du héros qu'une carte sur soi attend.
class CombatTooltipOverlay extends StatelessWidget {
  final bool visible;
  final String? title;
  final String? description;
  final Color borderColor;
  final CardTooltipAnchor anchor;

  const CombatTooltipOverlay({
    super.key,
    required this.visible,
    required this.title,
    required this.description,
    required this.borderColor,
    required this.anchor,
  });

  @override
  Widget build(BuildContext context) {
    final frame = cardTooltipFrame(
      screen: MediaQuery.sizeOf(context),
      onLeft: anchor.onLeft,
      medallionEdge: anchor.medallionEdge,
    );
    return Positioned(
      left: frame.left,
      right: frame.right,
      top: frame.top,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: visible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: Container(
            constraints: BoxConstraints(maxWidth: frame.maxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C).withAlpha(245),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(185),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (title ?? '').toUpperCase(),
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
