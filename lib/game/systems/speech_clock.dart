/// L'horloge des mots d'un boss (biomes, vague 6, W35) : chaque phrase s'écrit
/// lettre à lettre et attend un appui ; un appui avant la fin l'écrit entière.
/// [isCutShort] : il part au milieu de son dernier mot, sa dernière lettre pas
/// encore écrite. [isTyped] faux, chaque phrase paraît d'un coup.
class SpeechClock {
  SpeechClock(
    this.lines, {
    this.isCutShort = false,
    this.isTyped = true,
  }) : assert(lines.isNotEmpty) {
    _begin(0);
  }

  final List<String> lines;
  final bool isCutShort;
  final bool isTyped;

  static const double _leadMs = 350;
  static const double _letterMs = 42;
  static const double _stopMs = 300;
  static const double _ellipsisMs = 520;
  static const double _lastWordMs = 230;
  static const int _lastWordLetters = 4;

  late int _line;
  late List<String> _letters;
  late int _shown;
  late double _wait;
  bool _isOver = false;

  int get line => _line;

  /// Les lettres de la phrase déjà écrites, espaces compris.
  int get shown => _shown;

  bool get isWhole => _shown == _letters.length;

  /// Vrai quand tout est dit : l'ennemi agit.
  bool get isOver => _isOver;

  bool get _isLast => _line == lines.length - 1;

  void _begin(int line) {
    _line = line;
    _letters = lettersOf(lines[line]);
    _shown = isTyped ? 0 : _letters.length;
    _wait = _leadMs;
  }

  /// Les lettres de [line], une par signe affiché.
  static List<String> lettersOf(String line) =>
      [for (final rune in line.runes) String.fromCharCode(rune)];

  /// Ce que la phrase en cours met à s'écrire, d'un bout à l'autre.
  double get msToWrite {
    var ms = _leadMs;
    for (var i = 1; i < _letters.length; i++) {
      ms += _msAfter(i);
    }
    return ms;
  }

  /// Le temps qui suit la lettre [count], comptée depuis 1.
  double _msAfter(int count) => switch (_letters[count - 1]) {
        ' ' || '\u00a0' || '\n' => 0,
        '…' => _ellipsisMs,
        '.' || ',' || '?' || '!' => _stopMs,
        _ when isCutShort &&
              _isLast &&
              count > _letters.length - _lastWordLetters =>
          _lastWordMs,
        _ => _letterMs,
      };

  void advance(double ms) {
    var left = ms;
    while (!isWhole) {
      if (left < _wait) {
        _wait -= left;
        return;
      }
      left -= _wait;
      _shown++;
      _wait = _msAfter(_shown);
      if (isCutShort && _isLast && _shown >= _letters.length - 1) {
        _isOver = true;
      }
    }
  }

  void tap() {
    if (_isOver) return;
    if (!isWhole) {
      _shown = _letters.length;
      if (isCutShort && _isLast) _isOver = true;
    } else if (_isLast) {
      _isOver = true;
    } else {
      _begin(_line + 1);
    }
  }

  /// Va droit à la fin, la dernière phrase écrite.
  void skip() {
    if (_isOver) return;
    _begin(lines.length - 1);
    _shown = _letters.length;
    _isOver = true;
  }
}
