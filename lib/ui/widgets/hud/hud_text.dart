import 'package:material_ui/material_ui.dart';

/// Le sombre qui cerne ce que le combat écrit sur son décor.
const Color hudEdgeColor = Color(0xFF0A080E);

/// Le cerne d'une icône posée sur le décor, sans quoi une blanche se perd dans
/// le Vide.
const List<Shadow> hudIconEdge = [
  Shadow(color: hudEdgeColor, blurRadius: 2),
  Shadow(color: hudEdgeColor, blurRadius: 4),
];

/// Un texte cerné de sombre, comme les maquettes l'écrivent : le trait, puis
/// le remplissage par-dessus.
class HudText extends StatelessWidget {
  const HudText(
    this.text, {
    super.key,
    required this.size,
    required this.color,
    this.stroke = 2,
    this.weight = FontWeight.bold,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final Color color;
  final double stroke;
  final FontWeight weight;
  final TextAlign align;

  /// Le gris des légendes (`maquette_interfaces.py:24`, `MUTED`).
  static const Color muted = Color(0xFFA9A3B4);

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Text(
            text,
            textAlign: align,
            style: TextStyle(
              fontSize: size,
              fontWeight: weight,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2 * stroke
                ..color = hudEdgeColor,
            ),
          ),
          Text(
            text,
            textAlign: align,
            style: TextStyle(fontSize: size, fontWeight: weight, color: color),
          ),
        ],
      );
}

/// Pose [child] centré sur [center], sans prendre l'appui.
class HudCentered extends StatelessWidget {
  const HudCentered({super.key, required this.center, required this.child});

  final Offset center;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
        left: center.dx,
        top: center.dy,
        child: IgnorePointer(
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5),
            child: child,
          ),
        ),
      );
}
