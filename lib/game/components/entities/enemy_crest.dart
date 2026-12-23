import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';

/// Ce qu'un ennemi montre de son état — sa barre, ses pastilles d'intention,
/// ses statuts, les marques de ses soutiens — aux places de [layout], en px
/// réf. Ne décide rien et ne reçoit aucun appui (ADR-123, point 8).
abstract class Crest extends PositionComponent {
  Crest(this.bar, {required super.priority}) {
    add(bar);
  }

  CrestLayout get layout;
  final CombatHealthBar bar;

  List<_PipPainter> _pips = const [];
  List<Rect> _pipRects = const [];
  Color? _hoverColor;
  List<StatusIconPainter> _statuses = const [];
  MorePillPainter? _more;
  List<SupportMark> _shownMarks = const [];
  List<BarMedallionPainter> _supportMarks = const [];
  int get supportMarkCount => _supportMarks.length;

  /// La pastille sous la souris, qui prend le liseré de l'infobulle (§6.4).
  int? hoveredPip;

  /// Les pastilles d'une intention, ou celle d'attente ; [hoverColor] est le
  /// liseré de l'infobulle.
  void setIntent(List<IntentPip> pips, {required Color hoverColor}) {
    _pips = [for (final pip in pips) _PipPainter(pip)];
    placePips();
    _hoverColor = hoverColor;
    if (hoveredPip != null && hoveredPip! >= _pips.length) hoveredPip = null;
  }

  String? _lawText;
  OutlinedLabel? _law;

  /// La loi de l'ennemi, écrite dans sa pile (biomes, vague 4, F25) ; nulle, il
  /// n'interdit rien. La même loi ne recompose pas son texte.
  set law(String? text) {
    if (text == _lawText) return;
    _lawText = text;
    _law = text == null
        ? null
        : OutlinedLabel(text, fontSize: lawFontSize, color: OrnamentColors.law);
  }

  Rect? get lawBounds => switch (_law) {
        null => null,
        final law => layout.law(law.size.width),
      };

  /// Les largeurs des textes des pastilles, et celles qui n'ont pas d'icône.
  List<double> get pipWidths => [for (final pip in _pips) pip.valueWidth];
  Set<int> get countPips => {
        for (final (i, pip) in _pips.indexed)
          if (pip.pip.isCount) i,
      };

  /// Pose les pastilles à leurs places de [layout].
  void placePips() => _pipRects = layout.pips(pipWidths, countPips);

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

  /// Les statuts montrés et le nombre des cachés (§5.7).
  void setStatuses(List<StatusReadout> shown, int hiddenCount) {
    _statuses = [for (final entry in shown) StatusIconPainter(entry)];
    _more = hiddenCount > 0 ? MorePillPainter(hiddenCount) : null;
  }

  /// Les marques des soutiens qui visent l'ennemi, dans l'ordre du plateau
  /// (A19) : leurs icônes et leurs couleurs ; vide, aucune. Les mêmes marques
  /// ne recomposent pas leurs icônes à chaque état.
  void setSupportMarks(List<SupportMark> marks) {
    if (listEquals(marks, _shownMarks)) return;
    _shownMarks = marks;
    _supportMarks = [
      for (final mark in marks) BarMedallionPainter.support(mark),
    ];
  }

  /// Ce que la zone de l'ennemi en prend (A5) : la barre, les pastilles, les
  /// statuts montrés, le « +N », les marques des soutiens et la loi.
  List<Rect> get zoneRects => [
        layout.bar,
        ?pipsBounds,
        ?lawBounds,
        for (final center in layout.iconCenters(_statuses.length))
          Rect.fromCenter(center: center, width: statusPitch, height: statusPitch),
        if (_more != null) layout.morePill,
        for (var i = 0; i < _supportMarks.length; i++) layout.supportMark(i),
      ];

  /// L'opacité de tout ce qu'elle montre, et le fondu qui la mène.
  double opacity = 1;
  ({double from, double to, double delay, double seconds})? _fade;
  double _fadeAge = 0;

  /// Mène [opacity] à [to] en [seconds], après [delay].
  void fade({required double to, required double seconds, double delay = 0}) {
    _fade = (from: opacity, to: to, delay: delay, seconds: seconds);
    _fadeAge = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final fade = _fade;
    if (fade == null) return;
    _fadeAge += dt;
    final k = ((_fadeAge - fade.delay) / fade.seconds).clamp(0.0, 1.0);
    opacity = lerpDouble(fade.from, fade.to, k)!;
    if (k == 1) _fade = null;
  }

  @override
  void renderTree(Canvas canvas) {
    if (opacity == 0) return;
    if (opacity == 1) {
      super.renderTree(canvas);
      return;
    }
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    super.renderTree(canvas);
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _supportMarks.length; i++) {
      _supportMarks[i].paint(canvas, layout.supportMark(i));
    }
    for (var i = 0; i < _pips.length; i++) {
      _pips[i].paint(canvas, _pipRects[i], hover: hoveredPip == i ? _hoverColor : null);
    }
    final centers = layout.iconCenters(_statuses.length);
    for (var i = 0; i < _statuses.length; i++) {
      _statuses[i].paint(canvas, centers[i], valueRight: layout.statusValueRight);
    }
    _more?.paint(canvas, layout.morePill);
    if (lawBounds case final rect?) _paintLaw(canvas, rect);
  }

  void _paintLaw(Canvas canvas, Rect rect) {
    canvas
      ..drawRect(rect, Paint()..color = OrnamentColors.lawFill)
      ..drawRect(
        rect.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = OrnamentColors.lawFrame,
      );
    _law!.paintCentered(canvas, rect.center);
  }
}

/// La pile au-dessus d'un ennemi (spec P-05 vague 3 bis, §5.6, §6.2, §6.4) :
/// de bas en haut, la ligne des statuts, la barre, la marque du tier, les
/// pastilles d'intention. La couronne est en (0, 0).
class EnemyCrest extends Crest {
  EnemyCrest({
    required this.layout,
    required Sprite mark,
    required Size markPixels,
  }) : super(CombatHealthBar.enemy(), priority: 1) {
    bar.position = Vector2(layout.bar.left, layout.bar.top);
    add(
      _mark = SpriteComponent(
        sprite: mark,
        size: Vector2(markPixels.width, markPixels.height),
        position: Vector2(layout.mark.left, layout.mark.top),
        scale: Vector2.all(markPixelScale),
      ),
    );
  }

  @override
  final EnemyStackLayout layout;
  late final SpriteComponent _mark;

  /// La couronne du champion, l'émoji des icônes de phase (B18).
  static const String championCrownEmoji = '👑';

  /// La marque du champion (B5) : nulle, aucune ; sinon l'impulsion de
  /// l'arrêt de la roulette, de 0 à 1, qui gonfle la couronne.
  double? championPulse;
  Glyph? _crownGlyph;
  double _crownGlyphSize = 0;
  final Paint _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = championRingWidth;

  void setMarkFiltering(FilterQuality quality) =>
      _mark.paint.filterQuality = quality;

  /// Avec la marque du tier et la couronne.
  @override
  List<Rect> get zoneRects => [
        ...super.zoneRects,
        layout.mark,
        if (championPulse != null) layout.championCrown(),
      ];

  @override
  void render(Canvas canvas) {
    final pulse = championPulse;
    if (pulse != null) _paintChampionMark(canvas, pulse);
    super.render(canvas);
  }

  /// L'anneau d'or autour de la barre, dessiné sous elle, et la couronne à
  /// sa gauche (`maquettes_champion.py:50-56`).
  void _paintChampionMark(Canvas canvas, double pulse) {
    canvas.drawRect(layout.championRingDark, _ring..color = championGoldDark);
    canvas.drawRect(layout.championRingGold, _ring..color = championGold);
    final crown = layout.championCrown(pulse: pulse);
    // Au demi-pixel près : l'impulsion ne recompose l'émoji qu'à chaque
    // demi-pixel gagné ou perdu.
    final size = (crown.width * 2).round() / 2;
    if (_crownGlyph == null || _crownGlyphSize != size) {
      _crownGlyphSize = size;
      _crownGlyph = Glyph.emoji(championCrownEmoji, size);
    }
    _crownGlyph!.paintCentered(canvas, crown.center);
  }
}

/// Une pastille d'intention dessinée (D17).
class _PipPainter {
  _PipPainter(this.pip)
      : _icon = switch (pip) {
          IntentPip(:final glyph?) =>
            Glyph.drawn(glyph, pipIconSize, pip.color),
          IntentPip(:final icon?) => Glyph.icon(icon, pipIconSize, pip.color),
          _ => null,
        },
        _value = OutlinedLabel(
          pip.value,
          fontSize: pipFontSize,
          color: pip.color,
          fontWeight: pip.waiting ? FontWeight.normal : FontWeight.bold,
          fontStyle: pip.waiting ? FontStyle.italic : null,
          struck: pip.struck,
        );

  final IntentPip pip;
  final Glyph? _icon;
  final OutlinedLabel _value;

  double get valueWidth => _value.size.width;

  void paint(Canvas canvas, Rect rect, {Color? hover}) {
    final frame = RRect.fromRectAndRadius(rect, const Radius.circular(pipRadius));
    canvas.drawRRect(frame, Paint()..color = OrnamentColors.pipFill);
    canvas.drawRRect(
      frame.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hover == null ? 2 : 3
        ..color = hover ?? pip.color,
    );
    final icon = _icon;
    if (icon == null) {
      _value.paintLeft(canvas, Offset(rect.left + pipCountPadX, rect.center.dy));
      return;
    }
    icon.paintCentered(canvas, Offset(rect.left + pipIconX, rect.center.dy));
    _value.paintLeft(canvas, Offset(rect.left + pipValueX, rect.center.dy));
  }
}
