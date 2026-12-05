import 'package:flutter/material.dart';

import '../../../game/systems/phase_notch.dart';

/// La barre d'une fiche (spec P-05 vague 3 bis, §7.5, B106) : celle du
/// plateau, en Flutter — rouge pour un ennemi, verte pour le héros —, ses PV
/// dedans, son voile d'armure de la part que le rappel porte, et l'encoche
/// de chaque seuil devant un ennemi à phases (B188, B194).
class SheetHealthBar extends StatelessWidget {
  const SheetHealthBar({
    super.key,
    required this.currentPv,
    required this.maxPv,
    required this.armorVeil,
    required this.hero,
    required this.text,
    this.notches = const [],
  });

  final int currentPv;
  final int maxPv;
  final double armorVeil;
  final bool hero;
  final String text;

  /// Les fractions des seuils devant l'ennemi (`EnemySheetView.notches`).
  final List<double> notches;

  static const List<Color> _enemyFill = [
    Color(0xFF8B0000),
    Color(0xFFE74C3C),
    Color(0xFFFF7675),
  ];
  static const List<Color> _heroFill = [
    Color(0xFF1E824C),
    Color(0xFF27AE60),
    Color(0xFF58D68D),
  ];

  @override
  Widget build(BuildContext context) {
    final part = maxPv > 0 ? (currentPv / maxPv).clamp(0.0, 1.0) : 0.0;
    return SizedBox(
      height: 20,
      child: Stack(
        fit: StackFit.expand,
        // La pointe de l'encoche dépasse sous la barre.
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0xC8000000)),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: part,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient:
                          LinearGradient(colors: hero ? _heroFill : _enemyFill),
                    ),
                  ),
                ),
                if (armorVeil > 0)
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: armorVeil.clamp(0.0, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.blueAccent.withValues(alpha: 0.45),
                          Colors.lightBlueAccent.withValues(alpha: 0.65),
                        ]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Sur la barre, sous le texte des PV, comme au plateau.
          if (notches.isNotEmpty) CustomPaint(painter: _NotchPainter(notches)),
          Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(color: Colors.black, blurRadius: 2, offset: Offset(1, 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Les encoches sur la barre de la fiche, à la taille de la maquette (deux
/// pixels de maquette par point, `maquettes_tier3.py`, `sheet_notch`).
class _NotchPainter extends CustomPainter {
  final List<double> fractions;

  const _NotchPainter(this.fractions);

  @override
  void paint(Canvas canvas, Size size) =>
      PhaseNotch.paint(canvas, Offset.zero & size, fractions, 0.5);

  @override
  bool shouldRepaint(_NotchPainter oldDelegate) =>
      !_sameFractions(oldDelegate.fractions, fractions);

  static bool _sameFractions(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
