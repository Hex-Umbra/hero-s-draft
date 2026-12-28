import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../game/systems/speech_clock.dart';
import '../../theme/app_colors.dart';

/// Les mots d'une phrase mis en place (biomes, vague 6, W35) : au plus grand
/// corps, jusqu'à [_size], qui tient dans la place donnée, en lignes de
/// longueurs voisines. Tout se mesure la phrase entière : une lettre qui
/// s'écrit n'en déplace aucune.
class SpeechText {
  SpeechText._(this.letters, this._whole, this._style);

  final List<String> letters;
  final TextPainter _whole;
  final TextStyle _style;

  static const double _size = 84;
  static const double _least = 12;

  /// Sous ce nombre de lettres, deux phrases courtes prennent chacune la sienne.
  static const int _shortSentence = 41;

  /// [line] telle qu'elle s'écrit, lettre pour lettre : la ponctuation haute ne
  /// quitte pas son mot, deux phrases courtes vont à la ligne.
  static String arranged(String line) {
    final tied = line.replaceAllMapped(
      RegExp(' ([?!])'),
      (match) => '\u00a0${match[1]}',
    );
    final sentences = tied.split(RegExp(r'(?<=[.…]) '));
    return sentences.length == 2 &&
            sentences.every((sentence) => sentence.length < _shortSentence)
        ? sentences.join('\n')
        : tied;
  }

  /// [text], déjà [arranged], dans [place] ; [unit] : un pixel de l'arène.
  factory SpeechText.of(
    String text, {
    required Size place,
    required double unit,
    required String? fontFamily,
  }) {
    var size = _size * unit;
    while (true) {
      final style = TextStyle(
        color: AppColors.nightInk,
        fontFamily: fontFamily,
        fontSize: size,
        height: 1.04,
      );
      final painter = _laidOut(text, style, place.width);
      final fits = painter.height <= place.height &&
          painter.minIntrinsicWidth <= place.width;
      if (fits || size <= _least) {
        _balance(painter, place.width);
        return SpeechText._(SpeechClock.lettersOf(text), painter, style);
      }
      painter.dispose();
      size = max(_least, size * 0.95);
    }
  }

  static TextPainter _laidOut(String text, TextStyle style, double width) =>
      TextPainter(
        text: TextSpan(text: text, style: style),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: width);

  /// Resserre les lignes sans en ajouter.
  static void _balance(TextPainter painter, double width) {
    final lines = painter.computeLineMetrics().length;
    var tight = painter.minIntrinsicWidth;
    var loose = width;
    while (loose - tight > 1) {
      final middle = (tight + loose) / 2;
      painter.layout(maxWidth: middle);
      if (painter.computeLineMetrics().length > lines) {
        tight = middle;
      } else {
        loose = middle;
      }
    }
    painter.layout(maxWidth: loose);
  }

  late final List<({TextPainter glyph, Offset at})> _glyphs = _place();

  /// Chaque lettre à sa place, l'origine au milieu du haut de la phrase.
  List<({TextPainter glyph, Offset at})> _place() {
    final glyphs = <({TextPainter glyph, Offset at})>[];
    var offset = 0;
    for (final letter in letters) {
      final boxes = _whole.getBoxesForSelection(
        TextSelection(
          baseOffset: offset,
          extentOffset: offset + letter.length,
        ),
      );
      offset += letter.length;
      final corner = boxes.isEmpty
          ? Offset.zero
          : Offset(boxes.first.left, boxes.first.top);
      glyphs.add((
        glyph: _laidOut(letter, _style, double.infinity),
        at: corner - Offset(_whole.width / 2, 0),
      ));
    }
    return glyphs;
  }

  /// Peint les [shown] premières lettres, [top] au milieu du haut. [flight] dit
  /// où en est chacune qui s'envole ; nul, elle est à sa place.
  void paint(
    Canvas canvas,
    Offset top, {
    required int shown,
    ({Offset by, double turn, double opacity}) Function(int letter)? flight,
  }) {
    for (final (i, (:glyph, :at)) in _glyphs.take(shown).indexed) {
      final motion = flight?.call(i);
      if (motion == null) {
        glyph.paint(canvas, top + at);
        continue;
      }
      if (motion.opacity <= 0) continue;
      final middle = glyph.size.center(Offset.zero);
      final center = top + at + motion.by + middle;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(motion.turn)
        ..saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, motion.opacity),
        );
      glyph.paint(canvas, -middle);
      canvas
        ..restore()
        ..restore();
    }
  }

  void dispose() {
    for (final (:glyph, at: _) in _glyphs) {
      glyph.dispose();
    }
    _whole.dispose();
  }
}
