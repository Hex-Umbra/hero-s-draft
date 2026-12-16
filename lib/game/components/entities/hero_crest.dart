import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/ornament_layout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';

/// Ce qui se pose au-dessus de la tête du héros (spec P-05 vague 3 bis, §5.6,
/// A12) : sa barre, verte, au-dessus la Puissance puis l'armure, et à droite
/// de la barre le compte à rebours d'une marque. En px réf, la couronne en
/// (0, 0) ; aucun appui propre.
class HeroCrest extends PositionComponent {
  HeroCrest({required this.layout}) : super(priority: 1) {
    bar.position = Vector2(layout.bar.left, layout.bar.top);
    add(bar);
  }

  final HeroOrnamentLayout layout;
  final CombatHealthBar bar = CombatHealthBar.hero();
  List<(Glyph, OutlinedLabel, double)> _pair = const [];
  int? _countdownTurns;
  BarMedallionPainter? _countdown;

  /// La paire, d'après `maquette_interfaces.py:172-181` : émoji 19 à 11 du
  /// bord, valeur 17 à 24, chaque entrée large de 26 + texte + 12.
  void setStats({required int might, required int armor}) {
    _pair = [
      for (final (emoji, value, color) in [
        ('⚡', might, OrnamentColors.amber),
        ('🛡', armor, OrnamentColors.cyan),
      ])
        () {
          final label = OutlinedLabel('$value', fontSize: 17, color: color);
          return (Glyph.emoji(emoji, 19), label, 26 + label.size.width + 12);
        }(),
    ];
  }

  /// Les tours restants de la marque la plus proche (bestiaire, vague 9,
  /// A30) ; nul, pas de médaillon. Le même nombre ne recompose pas son texte.
  void setCountdown(int? turns) {
    if (turns == _countdownTurns) return;
    _countdownTurns = turns;
    _countdown = turns == null ? null : BarMedallionPainter.countdown(turns);
  }

  Rect get _pairRect {
    final width = _pair.fold<double>(0, (sum, item) => sum + item.$3);
    return Rect.fromLTWH(
      layout.statPairOrigin.dx,
      layout.statPairOrigin.dy - 12,
      width,
      24,
    );
  }

  List<Rect> get zoneRects => [
        layout.bar,
        if (_pair.isNotEmpty) _pairRect,
        if (_countdown != null) layout.countdown,
      ];

  @override
  void render(Canvas canvas) {
    var x = layout.statPairOrigin.dx;
    final y = layout.statPairOrigin.dy;
    for (final (glyph, label, width) in _pair) {
      glyph.paintCentered(canvas, Offset(x + 11, y + 1));
      label.paintLeft(canvas, Offset(x + 24, y));
      x += width;
    }
    _countdown?.paint(canvas, layout.countdown);
  }
}
