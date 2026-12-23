import 'dart:typed_data';
import 'dart:ui';

// Les métriques d'un sprite de combat, en règles pures : des octets RGBA en
// entrée, des mesures en pixels d'art en sortie, aucun composant Flame (spec
// P-05 vague 3 bis, §5.2).

/// La marge entre la ligne de sol et le bas du canevas (B94) : le sol est à
/// `hauteur − 12`, quelle que soit la dernière rangée opaque.
const int spriteGroundMargin = 12;

/// Le rayon de la dilatation du masque de toucher (A5) : un pixel s'attrape à
/// 4 pixels d'art de la créature.
const int hitMaskRadius = 4;

/// Un masque de pixels : un indicateur par pixel, vrai pour un pixel d'alpha
/// non nul.
class SpriteMask {
  final int width;
  final int height;
  final Uint8List _bits;

  SpriteMask._(this.width, this.height, this._bits);

  /// Le masque des pixels d'alpha non nul de [rgba], quatre octets par pixel.
  factory SpriteMask.fromRgba(Uint8List rgba, int width, int height) {
    assert(rgba.length == width * height * 4);
    final bits = Uint8List(width * height);
    for (var i = 0; i < bits.length; i++) {
      if (rgba[i * 4 + 3] != 0) bits[i] = 1;
    }
    return SpriteMask._(width, height, bits);
  }

  /// Vrai si le pixel ([x], [y]) est dans le masque ; faux hors du canevas.
  bool at(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) return false;
    return _bits[y * width + x] != 0;
  }

  /// Le masque retourné : le pixel `x` passe à `largeur − 1 − x`.
  SpriteMask get mirrored {
    final out = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        out[y * width + width - 1 - x] = _bits[y * width + x];
      }
    }
    return SpriteMask._(width, height, out);
  }

  /// La dilatation carrée : un pixel est pris si un pixel du masque est à
  /// [radius] au plus sur chaque axe (A5, A24). Séparable : les lignes, puis
  /// les colonnes.
  SpriteMask dilated(int radius) {
    final rows = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (_bits[y * width + x] == 0) continue;
        final from = x - radius < 0 ? 0 : x - radius;
        final to = x + radius >= width ? width - 1 : x + radius;
        for (var i = from; i <= to; i++) {
          rows[y * width + i] = 1;
        }
      }
    }
    final out = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rows[y * width + x] == 0) continue;
        final from = y - radius < 0 ? 0 : y - radius;
        final to = y + radius >= height ? height - 1 : y + radius;
        for (var j = from; j <= to; j++) {
          out[j * width + x] = 1;
        }
      }
    }
    return SpriteMask._(width, height, out);
  }
}

/// Les mesures d'un sprite, en pixels d'art (§5.2). L'ombre n'est jamais
/// mesurée.
class SpriteMetrics {
  final int canvasWidth;
  final int canvasHeight;

  /// Le rectangle des pixels d'alpha non nul.
  final Rect box;

  /// La ligne de sol : `hauteur − 12`.
  final int ground;

  /// L'axe des pieds : `largeur ~/ 2` ; retourné, `largeur − largeur ~/ 2`.
  final int feetX;

  /// Le pixel opaque le plus haut, arme comprise.
  final int top;

  /// L'étendue de la silhouette à gauche et à droite des pieds.
  final int left;
  final int right;

  /// De la ligne de sol au pixel le plus haut.
  final int height;

  final SpriteMask mask;

  /// Le masque dilaté de [hitMaskRadius], calculé une fois.
  final SpriteMask hitMask;

  /// Les couleurs de sa matière, dont ses éclats se font : celles de
  /// [_tintCount] pixels pris à pas égal dans ses pixels opaques, de haut en
  /// bas ; vide pour une image vide.
  final List<Color> tints;
  static const int _tintCount = 9;

  /// Les mesures du même sprite retourné en miroir (biomes, vague 3, M63),
  /// calculées une fois ; les siennes, retournées, sont celles-ci.
  SpriteMetrics get mirrored => _mirrored ??= _flipped();
  SpriteMetrics? _mirrored;

  SpriteMetrics _flipped() => SpriteMetrics._(
        canvasWidth: canvasWidth,
        canvasHeight: canvasHeight,
        box: box.isEmpty
            ? box
            : Rect.fromLTRB(
                canvasWidth - box.right,
                box.top,
                canvasWidth - box.left,
                box.bottom,
              ),
        ground: ground,
        feetX: canvasWidth - feetX,
        top: top,
        left: right,
        right: left,
        height: height,
        mask: mask.mirrored,
        hitMask: hitMask.mirrored,
        tints: tints,
      ).._mirrored = this;

  /// Le milieu de sa plus haute rangée : d'où pend une pièce qui balance.
  Offset get hangPoint {
    final taken = [
      for (var x = 0; x < canvasWidth; x++)
        if (mask.at(x, top)) x,
    ];
    return taken.isEmpty
        ? Offset.zero
        : Offset((taken.first + taken.last + 1) / 2, top.toDouble());
  }

  SpriteMetrics._({
    required this.canvasWidth,
    required this.canvasHeight,
    required this.box,
    required this.ground,
    required this.feetX,
    required this.top,
    required this.left,
    required this.right,
    required this.height,
    required this.mask,
    required this.hitMask,
    required this.tints,
  });

  factory SpriteMetrics.fromRgba(Uint8List bytes, int width, int height) {
    assert(bytes.length == width * height * 4);
    final mask = SpriteMask.fromRgba(bytes, width, height);
    final ground = height - spriteGroundMargin;
    final feetX = width ~/ 2;
    var xMin = width;
    var xMax = -1;
    var yMin = height;
    var yMax = -1;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!mask.at(x, y)) continue;
        if (x < xMin) xMin = x;
        if (x > xMax) xMax = x;
        if (y < yMin) yMin = y;
        if (y > yMax) yMax = y;
      }
    }
    final empty = xMax < 0;
    final box = empty
        ? Rect.zero
        : Rect.fromLTRB(
            xMin.toDouble(),
            yMin.toDouble(),
            (xMax + 1).toDouble(),
            (yMax + 1).toDouble(),
          );
    final top = empty ? ground : yMin;
    return SpriteMetrics._(
      canvasWidth: width,
      canvasHeight: height,
      box: box,
      ground: ground,
      feetX: feetX,
      top: top,
      left: empty ? 0 : feetX - xMin,
      right: empty ? 0 : xMax + 1 - feetX,
      height: empty ? 0 : ground - top,
      mask: mask,
      hitMask: mask.dilated(hitMaskRadius),
      tints: _tintsOf(bytes),
    );
  }

  static List<Color> _tintsOf(Uint8List rgba) {
    var count = 0;
    for (var i = 3; i < rgba.length; i += 4) {
      if (rgba[i] == 255) count++;
    }
    final tints = <Color>[];
    var seen = 0;
    for (var i = 0; i < rgba.length && tints.length < _tintCount; i += 4) {
      if (rgba[i + 3] != 255) continue;
      while (tints.length < _tintCount &&
          seen == (2 * tints.length + 1) * count ~/ (2 * _tintCount)) {
        tints.add(Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2]));
      }
      seen++;
    }
    return List.unmodifiable(tints);
  }
}

/// La zone qu'une entité occupe à l'écran : son masque posé sur l'écran, plus
/// des rectangles (ses pastilles, son tiroir) (§5.2).
class EntityZone {
  final SpriteMask mask;

  /// Le coin haut gauche du canevas du masque, à l'écran.
  final Offset origin;

  /// La taille d'un pixel d'art à l'écran.
  final double scale;
  final List<Rect> rects;

  const EntityZone({
    required this.mask,
    required this.origin,
    required this.scale,
    this.rects = const [],
  });

  /// Vrai dans un des rectangles, ou si le pixel du masque sous [point] est
  /// pris.
  bool contains(Offset point) {
    if (rects.any((rect) => rect.contains(point))) return true;
    if (scale <= 0) return false;
    final x = ((point.dx - origin.dx) / scale).floor();
    final y = ((point.dy - origin.dy) / scale).floor();
    return mask.at(x, y);
  }
}
