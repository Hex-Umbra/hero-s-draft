import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../systems/intent_texts.dart';
import '../../systems/ornament_layout.dart';
import 'ornament_paint.dart';

/// Le jeton de la Séduction (biomes, vague 5, V29) : la chance, en %, qu'une
/// carte ou une signature qui blesse soit séduite. Demandé seulement quand elle
/// n'est pas nulle.
abstract final class SeductionToken {
  // En parts de la largeur d'une carte, comme la page du combat les mesure : une
  // carte y fait 8,4 centièmes de l'écran.
  static const double _share = 1 / 8.4;
  static const Size _size = Size(0.68, 1.95 * _share);
  static const double _top = -1.5 * _share;
  static const double _border = 0.14 * _share;
  static const double _fontSize = 1.25 * _share;

  static const Color _fill = Color(0xFF5D1740);

  /// La carte à laquelle le jeton d'un médaillon est taillé.
  static const double _medallionCard = 105;

  static _TokenLabel? _label;

  /// Sur le bord haut d'une carte large de [cardWidth], dans son repère.
  static void paintOnCard(
    Canvas canvas,
    double cardWidth, {
    required int chance,
    required String locale,
    required double opacity,
  }) {
    if (opacity <= 0) return;
    final rect = Rect.fromLTWH(
      (1 - _size.width) / 2 * cardWidth,
      _top * cardWidth,
      _size.width * cardWidth,
      _size.height * cardWidth,
    );
    if (opacity < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    _paint(canvas, rect, cardWidth, chance, locale);
    if (opacity < 1) canvas.restore();
  }

  /// Au bas du médaillon d'une signature, de milieu [center] et de rayon
  /// [medallionRadius], loin de son coût et au-dessus de son nom.
  static void paintOnMedallion(
    Canvas canvas,
    Offset center, {
    required int chance,
    required String locale,
  }) =>
      _paint(
        canvas,
        Rect.fromCenter(
          center: center + const Offset(0, medallionRadius),
          width: _size.width * _medallionCard,
          height: _size.height * _medallionCard,
        ),
        _medallionCard,
        chance,
        locale,
      );

  static void _paint(
    Canvas canvas,
    Rect rect,
    double unit,
    int chance,
    String locale,
  ) {
    canvas
      ..drawRect(rect, Paint()..color = _fill)
      ..drawRect(
        rect.deflate(_border * unit / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _border * unit
          ..color = IntentPips.charmColor,
      )
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
      ..scale(_fontSize * unit / _TokenLabel.fontSize);
    var label = _label;
    if (label == null || label.chance != chance || label.locale != locale) {
      _label = label = _TokenLabel(chance, locale);
    }
    label.paint(canvas);
    canvas.restore();
  }
}

/// « ♥ 10 % », à l'écriture de sa langue, centré, à la taille [fontSize].
class _TokenLabel {
  _TokenLabel(this.chance, this.locale)
      : _text = OutlinedLabel(
          lookupAppLocalizations(Locale(locale)).intentPercent(chance),
          fontSize: fontSize,
          color: const Color(0xFFFFFFFF),
        );

  static const double fontSize = 20;
  static const double _heartSize = 20;
  static const double _gap = 4;

  final int chance;
  final String locale;
  final OutlinedLabel _text;
  final Glyph _heart = Glyph.icon(
    Icons.favorite_rounded,
    _heartSize,
    const Color(0xFFFFFFFF),
  );

  void paint(Canvas canvas) {
    final left = -(_heartSize + _gap + _text.size.width) / 2;
    _heart.paintCentered(canvas, Offset(left + _heartSize / 2, 0));
    _text.paintLeft(canvas, Offset(left + _heartSize + _gap, 0));
  }
}
