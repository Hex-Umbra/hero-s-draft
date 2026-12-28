import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

/// Les secousses brèves du plateau entier (biomes, vague 2, C46), celles de la
/// maquette (`docs/presentations/2026-12-20_gestes_des_boss`, `secousse`) :
/// elles s'ajoutent et s'éteignent d'elles-mêmes. Un décalage du dessin seul :
/// rien ne bouge pour un appui ni pour un survol.
class ScreenShake extends Component {
  static const double _seconds = 0.3;

  final List<({double force, double start})> _jolts = [];
  double _time = 0;

  /// Une secousse de [force] pixels logiques au plus fort.
  void jolt(double force) => _jolts.add((force: force, start: _time));

  /// Le décalage qu'une scène en images écrit elle-même (biomes, vague 6, W32),
  /// en pixels logiques.
  Offset scripted = Offset.zero;

  /// Le décalage du dessin à cet instant.
  Offset get offset {
    var total = scripted;
    for (final (:force, :start) in _jolts) {
      final age = _time - start;
      final reach = force * pow(max(0, 1 - age / _seconds), 1.5);
      total += Offset(sin(age * 95), cos(age * 78) * 0.8) * reach;
    }
    return total;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    _jolts.removeWhere((jolt) => _time - jolt.start >= _seconds);
  }
}
