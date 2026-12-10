import 'package:material_ui/material_ui.dart';

import '../../../models/data/hero_data.dart';
import '../class_identity.dart';

/// Le fond du médaillon, sous la couleur de la classe (`retenue.html:215`).
const Color _medalDepth = Color(0xFF0D0F18);

/// Le médaillon d'une classe : un cadrage de son sprite de face sur un fond
/// radial à sa couleur (spec P-05 vague 4 bis, §4.2, A17).
///
/// Le sprite y est à 220 % de la largeur du disque, centré, calé à 4 % du haut
/// — `Alignment(0, -0.92)`, soit `−1 + 2 × 0,04`, la règle de
/// `background-position: 50% 4%` (D10). Il est lissé : sous l'échelle 1, un
/// échantillonnage sans lissage supprimerait des pixels du sprite (A17, B85).
class ClassMedal extends StatelessWidget {
  final HeroData hero;

  /// Le diamètre du disque, bordure comprise.
  final double size;

  const ClassMedal({super.key, required this.hero, required this.size});

  @override
  Widget build(BuildContext context) {
    final color = ClassIdentity.colorOf(hero);
    final spriteWidth = 2.2 * size;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          // `circle at 50% 40%`, jusqu'au coin le plus loin.
          center: const Alignment(0, -0.2),
          radius: 0.78,
          colors: [
            Color.lerp(const Color(0xFF1A1D2A), color, 0.35)!,
            _medalDepth,
          ],
        ),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 12),
        ],
      ),
      child: ClipOval(
        child: OverflowBox(
          alignment: const Alignment(0, -0.92),
          minWidth: spriteWidth,
          maxWidth: spriteWidth,
          maxHeight: double.infinity,
          child: Image.asset(
            hero.menuSprite,
            width: spriteWidth,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
