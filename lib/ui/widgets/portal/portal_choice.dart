import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../game/systems/portal_shape.dart';
import '../../../game/systems/reduced_motion.dart';

/// Ce que dit la plaque d'une ouverture (biomes, vague 6, M146).
typedef PortalTexts = ({
  String title,
  String subtitle,
  String gains,
  String risks,
});

/// Une ouverture à choisir et sa plaque, dépliée quand elle est [isShown]
/// (biomes, vague 6, W13, A17) : à la souris, le survol la montre et un clic
/// entre ; au doigt, un premier appui la montre, un second entre ; au clavier,
/// elle se montre au focus, et Entrée n'entre que si elle est montrée.
class PortalChoice extends StatelessWidget {
  const PortalChoice({
    super.key,
    required this.layout,
    required this.isRight,
    required this.color,
    required this.texts,
    required this.gainsLabel,
    required this.risksLabel,
    required this.isShown,
    required this.onShow,
    required this.onHide,
    required this.onEnter,
  });

  final PortalLayout layout;
  final bool isRight;
  final Color color;
  final PortalTexts texts;
  final String gainsLabel;
  final String risksLabel;
  final bool isShown;
  final VoidCallback onShow;
  final VoidCallback onHide;
  final VoidCallback onEnter;

  void _tapped(TapUpDetails details) {
    final aims = details.kind == PointerDeviceKind.mouse ||
        details.kind == PointerDeviceKind.trackpad;
    aims ? onEnter() : _pressed();
  }

  /// Le premier appui montre la plaque, le second entre.
  void _pressed() => isShown ? onEnter() : onShow();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          final middle = screen.width / 2;
          final sign = isRight ? 1 : -1;
          final axis = middle + sign * layout.plaqueOffset;
          // Ce qui se touche va de l'ouverture à la plaque, sans jamais passer
          // le milieu de l'écran, où se tient le héros.
          final half = max(
            layout.plaqueWidth / 2,
            (layout.offset + 65 * layout.squeeze) * layout.fit.scale -
                layout.plaqueOffset,
          );
          return Stack(
            children: [
              Positioned(
                left: axis - half,
                width: 2 * half,
                top: 0,
                bottom: 0,
                child: MouseRegion(
                  hitTestBehavior: HitTestBehavior.deferToChild,
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => onShow(),
                  onExit: (_) => onHide(),
                  child: FocusableActionDetector(
                    onShowFocusHighlight: (focused) =>
                        focused ? onShow() : onHide(),
                    // Sur le web, Entrée envoie sa propre intention.
                    actions: {
                      ActivateIntent: CallbackAction<ActivateIntent>(
                        onInvoke: (_) => _pressed(),
                      ),
                      ButtonActivateIntent:
                          CallbackAction<ButtonActivateIntent>(
                        onInvoke: (_) => _pressed(),
                      ),
                    },
                    // Un lecteur d'écran dit tout, risques compris, avant
                    // l'appui.
                    child: Semantics(
                      container: true,
                      button: true,
                      label: [
                        texts.title,
                        texts.subtitle,
                        texts.gains,
                        texts.risks,
                      ].join('. '),
                      onTap: onEnter,
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTapUp: _tapped,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: max(
                                0,
                                layout.fit.top + portalTop * layout.fit.scale,
                              ),
                              height: max(0, _reach),
                              child: const ColoredBox(
                                color: Color(0x00000000),
                              ),
                            ),
                            Positioned.fill(
                              child: CustomSingleChildLayout(
                                delegate: _PlaquePlace(
                                  width: layout.plaqueWidth,
                                  top: layout.plaqueTop,
                                ),
                                child: _Plaque(
                                  unit: layout.unit,
                                  stacked: layout.plaqueWidth <
                                      380 * layout.unit,
                                  color: color,
                                  texts: texts,
                                  gainsLabel: gainsLabel,
                                  risksLabel: risksLabel,
                                  isOpen: isShown,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );

  /// Du haut de l'ouverture au haut de la plaque.
  double get _reach =>
      layout.plaqueTop - max(0, layout.fit.top + portalTop * layout.fit.scale);
}

/// La plaque sous son ouverture ; trop haute pour l'écran, elle remonte.
class _PlaquePlace extends SingleChildLayoutDelegate {
  const _PlaquePlace({required this.width, required this.top});

  final double width;
  final double top;

  static const double _margin = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: max(0, constraints.maxHeight - 2 * _margin),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
        (size.width - childSize.width) / 2,
        max(_margin, min(top, size.height - childSize.height - _margin)),
      );

  @override
  bool shouldRelayout(_PlaquePlace old) =>
      old.width != width || old.top != top;
}

class _Plaque extends StatelessWidget {
  const _Plaque({
    required this.unit,
    required this.stacked,
    required this.color,
    required this.texts,
    required this.gainsLabel,
    required this.risksLabel,
    required this.isOpen,
  });

  final double unit;

  /// Vrai : trop étroite pour deux colonnes, l'étiquette passe au-dessus.
  final bool stacked;
  final Color color;
  final PortalTexts texts;
  final String gainsLabel;
  final String risksLabel;
  final bool isOpen;

  static const Color _gains = Color(0xFF8FE3A4);
  static const Color _risks = Color(0xFFFF9A8C);

  Widget _line(String label, Color labelColor, String text) {
    final head = Text(
      label,
      style: TextStyle(color: labelColor, fontWeight: FontWeight.w700),
    );
    return Padding(
      padding: EdgeInsets.only(top: 10 * unit),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [head, Text(text)],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 92 * unit, child: head),
                SizedBox(width: 12 * unit),
                Expanded(child: Text(text)),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quick = reducesAnimationsIn(context);
    final detail = !isOpen
        ? const SizedBox(width: double.infinity)
        : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 12 * unit),
                const ColoredBox(
                  color: Color(0x40FFFFFF),
                  child: SizedBox(height: 1),
                ),
                _line(gainsLabel, _gains, texts.gains),
                _line(risksLabel, _risks, texts.risks),
              ],
            ),
          );
    return AnimatedContainer(
      duration: quick ? Duration.zero : const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(horizontal: 18 * unit, vertical: 14 * unit),
      decoration: BoxDecoration(
        color: isOpen ? const Color(0xEE232340) : const Color(0xEE1A1A2E),
        border: Border.all(color: color, width: 2 * unit),
        borderRadius: BorderRadius.circular(12 * unit),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: Colors.white, fontSize: 21 * unit, height: 1.3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              texts.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32 * unit,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4 * unit),
            Text(
              texts.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xC4FFFFFF),
                fontSize: 20 * unit,
                height: 1.25,
              ),
            ),
            Flexible(
              child: quick
                  ? detail
                  : AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: detail,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
