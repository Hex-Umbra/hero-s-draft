import 'package:flutter/material.dart';

/// La barre d'une fiche (spec P-05 vague 3 bis, §7.5, B106) : celle du
/// plateau, en Flutter — rouge pour un ennemi, verte pour le héros —, ses PV
/// dedans, son voile d'armure de la part que le rappel porte.
class SheetHealthBar extends StatelessWidget {
  const SheetHealthBar({
    super.key,
    required this.currentPv,
    required this.maxPv,
    required this.armorVeil,
    required this.hero,
    required this.text,
  });

  final int currentPv;
  final int maxPv;
  final double armorVeil;
  final bool hero;
  final String text;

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 20,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xC8000000)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: part,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: hero ? _heroFill : _enemyFill),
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
      ),
    );
  }
}
