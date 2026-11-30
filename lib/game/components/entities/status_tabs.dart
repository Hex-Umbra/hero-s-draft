import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';

/// Les languettes d'un flanc du héros, au repos seulement (spec P-05 vague 3
/// bis, §6.2, B118) : les bonus contre le flanc gauche, les altérations contre
/// le droit, 36 × 46 px réf, l'émoji en haut, la valeur dessous ; au-delà de
/// trois, « +N ». En px réf, dans le calque du héros ; aucun appui propre.
class StatusTabs extends PositionComponent {
  StatusTabs({required this.side}) : super(priority: 1);

  final StatusSide side;
  HeroOrnamentLayout? _layout;
  List<_Tab> _tabs = const [];
  MorePillPainter? _more;

  void place(HeroOrnamentLayout layout) => _layout = layout;

  void setEntries(List<StatusReadout> entries) {
    _tabs = [for (final entry in entries.take(shownStatusCount)) _Tab(entry)];
    final hidden = entries.length - _tabs.length;
    _more = hidden > 0 ? MorePillPainter(hidden) : null;
  }

  /// La part des languettes dans la zone du héros (A5).
  List<Rect> get zoneRects {
    final layout = _layout;
    if (layout == null) return const [];
    return [
      for (var i = 0; i < _tabs.length; i++) layout.tabSlot(side, i),
      if (_more != null) layout.morePill(side),
    ];
  }

  @override
  void render(Canvas canvas) {
    final layout = _layout;
    if (layout == null) return;
    for (var i = 0; i < _tabs.length; i++) {
      _tabs[i].paint(canvas, layout.tabSlot(side, i));
    }
    _more?.paint(canvas, layout.morePill(side));
  }
}

/// Une languette, d'après `maquette_interfaces.py:195-205`.
class _Tab {
  _Tab(StatusReadout entry)
      : _emoji = Glyph.emoji(entry.emoji, 22),
        _value = OutlinedLabel(
          entry.restValue,
          fontSize: 14,
          color: StatusReadout.toneColor(entry.tone),
        );

  final Glyph _emoji;
  final OutlinedLabel _value;

  void paint(Canvas canvas, Rect slot) {
    paintPanel(canvas, slot, radius: 6, alpha: 235);
    _emoji.paintCentered(canvas, slot.topLeft + const Offset(18, 15));
    _value.paintCentered(canvas, slot.topLeft + const Offset(18, 35));
  }
}
