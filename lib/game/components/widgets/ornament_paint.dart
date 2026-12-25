import 'package:material_ui/material_ui.dart';

import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/status_readout.dart';

/// Les couleurs des ornements, celles des maquettes
/// (`maquette_interfaces.py:24-25`).
abstract final class OrnamentColors {
  static const Color gold = Color(0xFF766734);
  static const Color panel = Color(0xFF14141E);
  static const Color amber = Color(0xFFFFBF40);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color ink = Color(0xFF0A080E);

  /// Le fond sombre des pastilles d'intention et des médaillons des barres.
  static const Color pipFill = Color(0xEB0C0A10);

  /// La loi d'un ennemi (biomes, vague 4, F25) : son texte, son fond, son cadre.
  static const Color law = Color(0xFFFFCF7A);
  static const Color lawFill = Color(0xEE2A0F10);
  static const Color lawFrame = Color(0xFFD9A441);

  /// Le compte à rebours de la marque à son dernier tour : son rouge et son
  /// fond (`maquettes_tier5.py:42`, `:170`).
  static const Color lastTurn = Color(0xFFFF5252);
  static const Color lastTurnFill = Color(0xF53C080C);
}

/// Un médaillon à droite d'une barre : un disque cerné d'encre, son anneau,
/// et au centre une icône ou un nombre, à la couleur de l'anneau.
class BarMedallionPainter {
  BarMedallionPainter._({
    required Color color,
    required Color fill,
    required void Function(Canvas canvas, Offset center) paintCenter,
  })  : _color = color,
        _fill = fill,
        _paintCenter = paintCenter;

  /// La marque d'un soutien sur sa cible (A19, B240), à l'icône et à la
  /// couleur de la pastille du soutien (`maquettes_lot8.py:99-113`).
  BarMedallionPainter.support(SupportMark mark)
      : this._(
          color: mark.color,
          fill: OrnamentColors.pipFill,
          paintCenter: Glyph.icon(mark.icon, supportMarkIconSize, mark.color)
              .paintCentered,
        );

  /// Le compte à rebours de la marque (bestiaire, vague 9, A30, B277) : les
  /// tours restants, en ambre, puis en rouge au dernier.
  factory BarMedallionPainter.countdown(int turns) {
    final last = turns <= 1;
    final color = last ? OrnamentColors.lastTurn : OrnamentColors.amber;
    return BarMedallionPainter._(
      color: color,
      fill: last ? OrnamentColors.lastTurnFill : OrnamentColors.pipFill,
      paintCenter: OutlinedLabel(
        '$turns',
        fontSize: countdownFontSize,
        color: color,
      ).paintCentered,
    );
  }

  final Color _color;
  final Color _fill;
  final void Function(Canvas canvas, Offset center) _paintCenter;

  /// [rect] est celui de la mise en page, cerne compris.
  void paint(Canvas canvas, Rect rect) {
    final center = rect.center;
    final radius = rect.width / 2 - barMedallionInk;
    canvas.drawCircle(
      center,
      radius + barMedallionInk,
      Paint()..color = OrnamentColors.ink,
    );
    canvas.drawCircle(center, radius, Paint()..color = _fill);
    canvas.drawCircle(
      center,
      radius - barMedallionRing / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = barMedallionRing
        ..color = _color,
    );
    _paintCenter(canvas, center);
  }
}

/// Un texte cerné de sombre, comme les maquettes l'écrivent (`outlined`) ; de sa
/// propre couleur, le cerne l'épaissit.
class OutlinedLabel {
  OutlinedLabel(
    String text, {
    required double fontSize,
    required Color color,
    double stroke = 2,
    Color strokeColor = OrnamentColors.ink,
    FontWeight fontWeight = FontWeight.bold,
    FontStyle? fontStyle,
    bool struck = false,
  })  : _stroke = _layout(
          text,
          TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 * stroke
              ..color = strokeColor,
          ),
        ),
        _fill = _layout(
          text,
          TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            color: color,
            decoration: struck ? TextDecoration.lineThrough : null,
            decorationColor: color,
          ),
        );

  final TextPainter _stroke;
  final TextPainter _fill;

  Size get size => _fill.size;

  void paintCentered(Canvas canvas, Offset center) =>
      _paint(canvas, center - Offset(size.width / 2, size.height / 2));

  /// Le texte commence en [leftCenter], centré verticalement.
  void paintLeft(Canvas canvas, Offset leftCenter) =>
      _paint(canvas, leftCenter - Offset(0, size.height / 2));

  void _paint(Canvas canvas, Offset topLeft) {
    _stroke.paint(canvas, topLeft);
    _fill.paint(canvas, topLeft);
  }

  static TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
}

/// Compte les polices arrivées depuis le premier dessin.
class _FontArrivals {
  _FontArrivals() {
    PaintingBinding.instance.systemFonts.addListener(() => arrivals++);
  }

  int arrivals = 0;
}

/// Un émoji, une icône Material ou une icône propre au jeu, dessiné centré.
class Glyph {
  Glyph.emoji(String emoji, double size)
      : this._text(OutlinedLabel._layout(emoji, TextStyle(fontSize: size)));

  Glyph.icon(IconData icon, double size, Color color)
      : this._text(
          OutlinedLabel._layout(
            String.fromCharCode(icon.codePoint),
            TextStyle(
              fontSize: size,
              color: color,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
            ),
          ),
        );

  /// Une icône propre au jeu, un chemin de côté [size] (A29).
  Glyph.drawn(GlyphPaint paint, double size, Color color)
      : _paint = ((canvas, center) => paint(canvas, center, size, color));

  Glyph._text(TextPainter painter) : _paint = _painting(painter);

  /// Sur le web, la police d'un émoji arrive parfois après sa mise en page, qui
  /// garderait son dessin de secours : elle est refaite à chaque police arrivée.
  static void Function(Canvas, Offset) _painting(TextPainter painter) {
    var laidOutFor = _fonts.arrivals;
    return (canvas, center) {
      if (laidOutFor != _fonts.arrivals) {
        laidOutFor = _fonts.arrivals;
        painter
          ..markNeedsLayout()
          ..layout();
      }
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
    };
  }

  static final _FontArrivals _fonts = _FontArrivals();

  final void Function(Canvas canvas, Offset center) _paint;

  void paintCentered(Canvas canvas, Offset center) => _paint(canvas, center);
}

/// Une icône de statut : son émoji, sa valeur cernée en bas à droite, à la
/// couleur de sa lecture (`maquette_statuts.py:40-43`).
class StatusIconPainter {
  StatusIconPainter(StatusReadout entry)
      : _emoji = Glyph.emoji(entry.emoji, 22),
        _value = OutlinedLabel(
          entry.restValue,
          fontSize: 16,
          color: StatusReadout.toneColor(entry.tone),
        );

  final Glyph _emoji;
  final OutlinedLabel _value;

  /// [valueRight] borne le bord droit du texte : celui d'une icône près de la
  /// barre d'un boss s'en tient à l'écart ; l'icône ne bouge pas.
  void paint(Canvas canvas, Offset center, {double? valueRight}) {
    _emoji.paintCentered(canvas, center);
    var valueCenter = center + const Offset(13, 13);
    if (valueRight != null) {
      final overflow = valueCenter.dx + _value.size.width / 2 - valueRight;
      if (overflow > 0) valueCenter -= Offset(overflow, 0);
    }
    _value.paintCentered(canvas, valueCenter);
  }
}

/// La pastille « +N » des statuts (`maquette_statuts.py:46-48`).
class MorePillPainter {
  MorePillPainter(int count)
      : _label = OutlinedLabel(
          '+$count',
          fontSize: 14,
          color: OrnamentColors.amber,
        );

  final OutlinedLabel _label;

  void paint(Canvas canvas, Rect rect) {
    paintPanel(canvas, rect, radius: morePillRadius, alpha: 240);
    _label.paintCentered(canvas, rect.center);
  }
}

/// Un panneau des ornements : fond sombre arrondi, liseré d'or de 2.
void paintPanel(
  Canvas canvas,
  Rect rect, {
  double radius = 10,
  int alpha = 225,
}) {
  final frame = RRect.fromRectAndRadius(rect, Radius.circular(radius));
  canvas.drawRRect(frame, Paint()..color = OrnamentColors.panel.withAlpha(alpha));
  canvas.drawRRect(
    frame.deflate(1),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = OrnamentColors.gold,
  );
}
