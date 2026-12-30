/// Le héros vainqueur au moment où les fils le prennent (biomes, vague 7, H17) :
/// ce que l'écran des scores montre du prix de la victoire, le bloc `taken` de
/// l'`enemy.json` du boss qu'il devient.
class TakenHero {
  /// Son image, de la taille du portrait de sa classe.
  final String path;

  /// Où s'attache chacun de ses [threadCount] fils, en fractions de la largeur et
  /// de la hauteur de [path], depuis son coin haut gauche.
  final List<({double x, double y})> threads;

  const TakenHero({required this.path, required this.threads});

  static const int threadCount = 7;

  /// Refuse toute autre clé, une image absente, et des fils qui ne sont pas
  /// [threadCount] points `[x, y]`, de 0 à 1.
  factory TakenHero.fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw FormatException('un objet est attendu — reçu `$raw`');
    }
    for (final key in raw.keys) {
      if (key != 'path' && key != 'threads') {
        throw FormatException(
          'clé `$key` refusée — admises : `path`, `threads`',
        );
      }
    }
    final path = raw['path'];
    if (path is! String || path.isEmpty) {
      throw FormatException('`path` est exigé, une image — reçu `$path`');
    }
    final threads = raw['threads'];
    if (threads is! List || threads.length != threadCount) {
      throw FormatException(
        '`threads` porte $threadCount points — reçu `$threads`',
      );
    }
    return TakenHero(
      path: path,
      threads: List.unmodifiable([
        for (final point in threads)
          switch (point) {
            [final num x, final num y] when x >= 0 && x <= 1 && y >= 0 && y <= 1 =>
              (x: x.toDouble(), y: y.toDouble()),
            _ => throw FormatException(
                'un point de `threads` est [x, y], de 0 à 1 — reçu `$point`',
              ),
          },
      ]),
    );
  }
}
