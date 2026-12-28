import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../game/systems/board_unit.dart';
import '../../../game/systems/reduced_motion.dart';
import '../../../game/systems/speech_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';
import 'ink_band.dart';
import 'speech_text.dart';

/// Les paroles d'un boss, en « cinéma à l'encre » (biomes, vague 6, M129) : deux
/// bandes d'encre se ferment, ses mots s'écrivent sous lui. Un appui finit la
/// phrase, le suivant passe à la prochaine ; « Passer » saute le dialogue. Le
/// plateau dessous approche la vue et efface le lieu.
///
/// [isFarewell] : il part au milieu de son dernier mot, ses lettres avec lui.
class SpeechOverlay extends StatefulWidget {
  const SpeechOverlay({
    super.key,
    required this.lines,
    required this.top,
    required this.isFarewell,
    required this.onSaid,
    required this.onGone,
  });

  final List<String> lines;

  /// Le haut des mots, en pixels de l'arène de 1080 de haut.
  final double top;
  final bool isFarewell;

  /// Tout est dit, ou passé : les bandes s'ouvrent.
  final VoidCallback onSaid;

  /// Il n'y a plus rien à montrer.
  final VoidCallback onGone;

  @override
  State<SpeechOverlay> createState() => _SpeechOverlayState();
}

class _SpeechOverlayState extends State<SpeechOverlay>
    with SingleTickerProviderStateMixin {
  static const double _bandHeight = 160;
  static const double _bandMs = 800;
  static const double _farewellBandMs = 1200;
  static const double _farewellBandDelayMs = 800;
  static const double _textFadeMs = 200;
  static const double _flightDelayMs = 250;
  static const double _flightSpreadMs = 1100;
  static const double _flightMs = 1500;
  static const double _stillFadeMs = 800;

  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _ms = ValueNotifier(0);
  Duration _last = Duration.zero;

  late final List<String> _lines = [
    for (final line in widget.lines) SpeechText.arranged(line),
  ];
  SpeechClock? _clock;
  bool _isStill = false;

  /// L'instant où tout a été dit ; nul avant.
  double? _saidAt;
  bool _isGone = false;

  SpeechText? _text;
  (int, Size, double)? _textKey;

  /// Le plateau garde le focus et toutes ses touches : `autofocus` ne le lui
  /// reprendrait pas.
  final FocusNode _focus = FocusNode(debugLabel: 'dialogue');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clock != null) return;
    _isStill = reducesAnimationsIn(context);
    _clock = SpeechClock(
      _lines,
      isCutShort: widget.isFarewell,
      isTyped: !_isStill,
    );
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    _ms.dispose();
    _text?.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1000;
    _last = elapsed;
    _clock!.advance(dt);
    _ms.value += dt;
    _checkSaid();
    if (_saidAt case final said?
        when !_isGone && _ms.value - said >= _leavingMs) {
      _isGone = true;
      _ticker.stop();
      widget.onGone();
    }
  }

  double get _leavingMs => switch ((widget.isFarewell, _isStill)) {
        (true, false) => _flightDelayMs + _flightSpreadMs + _flightMs,
        (true, true) => _stillFadeMs,
        (false, false) => _bandMs,
        (false, true) => 0,
      };

  void _checkSaid() {
    if (_saidAt != null || !_clock!.isOver) return;
    setState(() => _saidAt = _ms.value);
    widget.onSaid();
  }

  void _tap() {
    if (_saidAt != null) return;
    setState(_clock!.tap);
    _checkSaid();
  }

  void _skip() {
    if (_saidAt != null) return;
    setState(_clock!.skip);
    _checkSaid();
  }

  /// « Passer », sous le focus, garde ses touches.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final isNext = event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.enter;
    if (!isNext) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _tap();
    return KeyEventResult.handled;
  }

  SpeechText _textFor(Size place, double unit) {
    final key = (_clock!.line, place, unit);
    if (_textKey != key) {
      _text?.dispose();
      _textKey = key;
      _text = SpeechText.of(
        _lines[_clock!.line],
        place: place,
        unit: unit,
        fontFamily: AppFonts.bookCaps ??
            DefaultTextStyle.of(context).style.fontFamily,
      );
    }
    return _text!;
  }

  /// La part de chaque bande hors de l'écran, de 0 à 1.
  double get _bandsOut {
    final said = _saidAt;
    if (_isStill) return said == null ? 0 : 1;
    if (said == null) {
      return 1 - Curves.ease.transform(min(1, _ms.value / _bandMs));
    }
    final age = _ms.value - said;
    final out = widget.isFarewell
        ? (age - _farewellBandDelayMs) / _farewellBandMs
        : age / _bandMs;
    return Curves.ease.transform(out.clamp(0.0, 1.0));
  }

  /// Où en est la lettre [i] sur [count], une fois le boss parti : en haut à
  /// droite, comme sa poussière. Sans adieu ou sans animation, elle s'efface.
  ({Offset by, double turn, double opacity}) _flightOf(
    int i,
    int count,
    double unit,
  ) {
    final age = _ms.value - _saidAt!;
    if (!widget.isFarewell || _isStill) {
      final fade = _isStill ? _stillFadeMs : _textFadeMs;
      return (by: Offset.zero, turn: 0, opacity: max(0, 1 - age / fade));
    }
    final own = age - _flightDelayMs - i / count * _flightSpreadMs;
    final t = const Cubic(0.5, 0, 0.8, 0.6)
        .transform((own / _flightMs).clamp(0.0, 1.0));
    return (
      by: Offset(300.0 + i * 97 % 260, -(180.0 + i * 61 % 200)) * unit * t,
      turn: (i * 47 % 90 - 20) * pi / 180 * t,
      opacity: 1 - ((own - 300) / 1200).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final unit =
        BoardUnit.of(size, MediaQuery.devicePixelRatioOf(context)).s;
    final band = _bandHeight * unit;
    final top = widget.top * unit;
    final place = Size(
      min(1540 * unit, size.width - 32),
      max(0, size.height - band - top - 8 * unit),
    );
    final text = _textFor(place, unit);

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Semantics(
          label: widget.lines[_clock!.line],
          child: Stack(
            children: [
              for (final isTop in const [true, false])
                Positioned(
                  left: 0,
                  right: 0,
                  top: isTop ? 0 : null,
                  bottom: isTop ? null : 0,
                  height: band,
                  child: ValueListenableBuilder(
                    valueListenable: _ms,
                    builder: (context, _, child) => Transform.translate(
                      offset: Offset(0, (isTop ? -1 : 1) * band * _bandsOut),
                      child: child,
                    ),
                    child: RepaintBoundary(
                      child: RotatedBox(
                        quarterTurns: isTop ? 0 : 2,
                        child: CustomPaint(
                          painter: InkBandPainter(
                            pixel: band / InkBandPainter.rows,
                            seed: isTop ? 7 : 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _WordsPainter(
                    repaint: _ms,
                    paintWords: (canvas) => text.paint(
                      canvas,
                      Offset(size.width / 2, top),
                      shown: _clock!.shown,
                      flight: _saidAt == null
                          ? null
                          : (i) => _flightOf(i, text.letters.length, unit),
                    ),
                  ),
                ),
              ),
              if (_saidAt == null)
                Positioned(
                  right: 0,
                  top: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(right: 36 * unit, top: 30 * unit),
                      child: TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.nightInk.withValues(alpha: 0.8),
                          foregroundColor: AppColors.voidWhite,
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.symmetric(
                            horizontal: 26 * unit,
                            vertical: 16 * unit,
                          ),
                          shape: const RoundedRectangleBorder(),
                        ),
                        child: Text(
                          l10n.dialogueSkip,
                          style: TextStyle(
                            fontFamily: AppFonts.bookCaps,
                            fontSize: max(16, 34 * unit),
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordsPainter extends CustomPainter {
  const _WordsPainter({required super.repaint, required this.paintWords});

  final void Function(Canvas canvas) paintWords;

  @override
  void paint(Canvas canvas, Size size) => paintWords(canvas);

  @override
  bool shouldRepaint(_WordsPainter old) => true;
}
