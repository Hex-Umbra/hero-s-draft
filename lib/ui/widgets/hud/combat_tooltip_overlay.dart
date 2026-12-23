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
      top: 0,
      bottom: 0,
      width: frame.maxWidth,
      child: IgnorePointer(
        child: CustomSingleChildLayout(
          delegate: _InScreen(top: frame.top, onLeft: anchor.onLeft),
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
      ),
    );
  }
}

/// Pose l'infobulle à [top], ou plus haut quand elle dépasserait de l'écran
/// ([cardTooltipTop]) ; à gauche du héros, contre son bord intérieur.
class _InScreen extends SingleChildLayoutDelegate {
  const _InScreen({required this.top, required this.onLeft});

  final double top;
  final bool onLeft;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
        onLeft ? size.width - childSize.width : 0,
        cardTooltipTop(
          top: top,
          height: childSize.height,
          screenHeight: size.height,
        ),
      );

  @override
  bool shouldRelayout(_InScreen old) => old.top != top || old.onLeft != onLeft;
}
