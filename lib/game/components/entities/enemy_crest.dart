import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
// Le getter `pipRects` de la crête masque la fonction de même nom.
import '../../systems/ornament_layout.dart' as ornament show pipRects;
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';

/// La pile au-dessus d'un ennemi (spec P-05 vague 3 bis, §5.6, §6.2, §6.4) :
/// de bas en haut, la ligne des statuts, la barre, la marque du tier, les
/// pastilles d'intention. En px réf, la couronne en (0, 0) ; elle ne décide
/// rien et ne reçoit aucun appui (ADR-123, point 8).
class EnemyCrest extends PositionComponent {
  EnemyCrest({
    required this.layout,
    required Sprite mark,
    required Size markPixels,
  }) : super(priority: 1) {
    bar.position = Vector2(layout.bar.left, layout.bar.top);
    _mark = SpriteComponent(
      sprite: mark,
      size: Vector2(markPixels.width, markPixels.height),
      position: Vector2(layout.mark.left, layout.mark.top),
      scale: Vector2.all(markPixelScale),
    );
    addAll([bar, _mark]);
  }

  final EnemyStackLayout layout;
  final CombatHealthBar bar = CombatHealthBar.enemy();
  late final SpriteComponent _mark;

  List<_PipPainter> _pips = const [];
  List<Rect> _pipRects = const [];
  Color? _hoverColor;
  List<StatusIconPainter> _statuses = const [];
  MorePillPainter? _more;

  /// La pastille sous la souris, qui prend le liseré de l'infobulle (§6.4).
  int? hoveredPip;

  /// Les pastilles d'une intention, ou celle d'attente ; [hoverColor] est le
  /// liseré de l'infobulle.
  void setIntent(List<IntentPip> pips, {required Color hoverColor}) {
    _pips = [for (final pip in pips) _PipPainter(pip)];
    _pipRects = ornament.pipRects(
      valueWidths: [for (final pip in _pips) pip.valueWidth],
      bottom: layout.pipsBottom,
    );
    _hoverColor = hoverColor;
    if (hoveredPip != null && hoveredPip! >= _pips.length) hoveredPip = null;
  }

  List<Rect> get pipRects => _pipRects;

  Rect? get pipsBounds => _pipRects.isEmpty
      ? null
      : _pipRects.reduce((a, b) => a.expandToInclude(b));

  /// La pastille sous [local], en px réf de la crête, ou nulle.
  int? pipAt(Offset local) {
    for (var i = 0; i < _pipRects.length; i++) {
      if (_pipRects[i].contains(local)) return i;
    }
    return null;
  }

  /// Les trois statuts montrés et le nombre des cachés (§5.7).
  void setStatuses(List<StatusReadout> shown, int hiddenCount) {
    _statuses = [for (final entry in shown) StatusIconPainter(entry)];
    _more = hiddenCount > 0 ? MorePillPainter(hiddenCount) : null;
  }

  void setMarkFiltering(FilterQuality quality) =>
      _mark.paint.filterQuality = quality;

  /// Ce que la zone de l'ennemi prend de sa pile (A5) : la barre, la marque,
  /// les pastilles, les statuts montrés et le « +N ».
  List<Rect> get zoneRects => [
        layout.bar,
        layout.mark,
        ?pipsBounds,
        for (final center in layout.iconCenters(_statuses.length))
          Rect.fromCenter(center: center, width: statusPitch, height: statusPitch),
        if (_more != null) layout.morePill,
      ];

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _pips.length; i++) {
      _pips[i].paint(canvas, _pipRects[i], hover: hoveredPip == i ? _hoverColor : null);
    }
    final centers = layout.iconCenters(_statuses.length);
    for (var i = 0; i < _statuses.length; i++) {
      _statuses[i].paint(canvas, centers[i]);
    }
    _more?.paint(canvas, layout.morePill);
  }
}

/// Une pastille d'intention dessinée (D17).
class _PipPainter {
  _PipPainter(this.pip)
      : _icon = pip.pierce
            ? Glyph.pierce(pipIconSize, pip.color)
            : Glyph.icon(pip.icon, pipIconSize, pip.color),
        _value = OutlinedLabel(
          pip.value,
          fontSize: pipFontSize,
          color: pip.color,
          fontWeight: pip.waiting ? FontWeight.normal : FontWeight.bold,
          fontStyle: pip.waiting ? FontStyle.italic : null,
          struck: pip.struck,
        );

  final IntentPip pip;
  final Glyph _icon;
  final OutlinedLabel _value;

  double get valueWidth => _value.size.width;

  void paint(Canvas canvas, Rect rect, {Color? hover}) {
    final frame = RRect.fromRectAndRadius(rect, const Radius.circular(pipRadius));
    canvas.drawRRect(frame, Paint()..color = const Color(0xEB0C0A10));
    canvas.drawRRect(
      frame.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hover == null ? 2 : 3
        ..color = hover ?? pip.color,
    );
    _icon.paintCentered(canvas, Offset(rect.left + pipIconX, rect.center.dy));
    _value.paintLeft(canvas, Offset(rect.left + pipValueX, rect.center.dy));
  }
}
