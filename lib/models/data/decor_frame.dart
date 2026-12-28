import '../../game/systems/decor_fit.dart' show decorHeight, decorWidth;

/// Les deux entiers de [raw], chacun au moins égal à celui de [least] ; nul
/// sinon.
(int, int)? intPair(Object? raw, {(int, int) least = (0, 0)}) => switch (raw) {
      [final int a, final int b] when a >= least.$1 && b >= least.$2 => (a, b),
      _ => null,
    };

/// Où une image se pose dans un décor de lieu, en pixels de décor : `at`, son
/// coin haut gauche, et `size`, sa taille.
class DecorFrame {
  final int left;
  final int top;
  final int width;
  final int height;

  const DecorFrame._(this.left, this.top, this.width, this.height);

  static const Set<String> keys = {'at', 'size'};

  /// Lit `at` et `size` de [json], sans regarder ses autres clés. Refuse l'une
  /// absente ou fautive, et un cadre qui sort du décor.
  factory DecorFrame.fromJson(Map<String, dynamic> json) {
    final (left, top) = intPair(json['at']) ??
        (throw FormatException(
          '`at` est le coin du cadre dans le décor, [x, y] — reçu '
          '`${json['at']}`',
        ));
    final (width, height) = intPair(json['size'], least: (1, 1)) ??
        (throw FormatException(
          '`size` est la taille du cadre, [largeur, hauteur] — reçu '
          '`${json['size']}`',
        ));
    if (left + width > decorWidth || top + height > decorHeight) {
      throw FormatException(
        'le cadre ($left, $top, $width × $height) sort hors du décor, '
        '${decorWidth.toInt()} × ${decorHeight.toInt()}',
      );
    }
    return DecorFrame._(left, top, width, height);
  }
}
