import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/sprite_metrics.dart';

/// Les octets RGBA d'un canevas [width] × [height] dont seuls les pixels de
/// [opaque] sont d'alpha non nul.
Uint8List _rgba(int width, int height, Iterable<(int, int)> opaque) {
  final bytes = Uint8List(width * height * 4);
  for (final (x, y) in opaque) {
    bytes[(y * width + x) * 4 + 3] = 255;
  }
  return bytes;
}

Iterable<(int, int)> _block(int x0, int x1, int y0, int y1) =>
    [for (var y = y0; y <= y1; y++) for (var x = x0; x <= x1; x++) (x, y)];

SpriteMask _maskOf(int width, int height, Iterable<(int, int)> opaque) =>
    SpriteMask.fromRgba(_rgba(width, height, opaque), width, height);

void main() {
  test('la boite, les pieds, le haut, les etendues et la hauteur', () {
    final metrics = SpriteMetrics.fromRgba(
        _rgba(20, 30, _block(4, 15, 6, 17)), 20, 30);

    expect(metrics.box, const Rect.fromLTRB(4, 6, 16, 18));
    expect(metrics.ground, 18);
    expect(metrics.feetX, 10);
    expect(metrics.top, 6);
    expect(metrics.left, 6);
    expect(metrics.right, 6);
    expect(metrics.height, 12);
  });

  test('le sol reste H - 12 meme quand une arme descend plus bas', () {
    final metrics = SpriteMetrics.fromRgba(
        _rgba(20, 30, [..._block(4, 15, 6, 17), (10, 25)]), 20, 30);

    expect(metrics.ground, 18);
    expect(metrics.box.bottom, 26);
    expect(metrics.height, 12);
  });

  test('une image vide : boite vide, hauteur nulle, rien ne se touche', () {
    final metrics = SpriteMetrics.fromRgba(_rgba(10, 10, const []), 10, 10);

    expect(metrics.box.isEmpty, isTrue);
    expect(metrics.height, 0);
    expect(metrics.left, 0);
    expect(metrics.right, 0);
    for (var y = 0; y < 10; y++) {
      for (var x = 0; x < 10; x++) {
        expect(metrics.mask.at(x, y), isFalse);
        expect(metrics.hitMask.at(x, y), isFalse);
      }
    }
  });

  test('les teintes sont celles de la matiere, prises sur toute sa hauteur, '
      'opaques ; une image vide n en a pas', () {
    final bytes = Uint8List(20 * 20 * 4);
    for (final (x, y) in _block(5, 14, 2, 17)) {
      final color = y < 10 ? const [200, 10, 20, 255] : const [30, 40, 220, 255];
      bytes.setAll((y * 20 + x) * 4, color);
    }
    final metrics = SpriteMetrics.fromRgba(bytes, 20, 20);

    expect(metrics.tints.toSet(), {
      const Color(0xFFC80A14),
      const Color(0xFF1E28DC),
    });
    expect(metrics.mirrored.tints, metrics.tints);
    expect(
      SpriteMetrics.fromRgba(_rgba(10, 10, const []), 10, 10).tints,
      isEmpty,
    );
  });

  test('une hampe d un pixel se touche a 4 pixels et pas a 5', () {
    final metrics = SpriteMetrics.fromRgba(
        _rgba(30, 30, _block(10, 10, 2, 20)), 30, 30);

    expect(metrics.hitMask.at(14, 10), isTrue);
    expect(metrics.hitMask.at(15, 10), isFalse);
    expect(metrics.mask.at(11, 10), isFalse);
  });

  test('le vide entre deux ailes reste hors du masque', () {
    final metrics = SpriteMetrics.fromRgba(
        _rgba(20, 15, [..._block(0, 4, 5, 9), ..._block(15, 19, 5, 9)]), 20, 15);

    expect(metrics.mask.at(10, 7), isFalse);
    expect(metrics.hitMask.at(10, 7), isFalse);
    expect(metrics.hitMask.at(8, 7), isTrue);
  });

  test('la dilatation carree n a pas de trou : hampe, diagonale, pointe', () {
    const size = 30;
    final shapes = <String, List<(int, int)>>{
      'hampe': [for (var y = 5; y <= 15; y++) (10, y)],
      'diagonale': [for (var i = 5; i <= 15; i++) (i, i)],
      'pointe': [
        for (var row = 0; row <= 8; row++)
          for (var x = 10 - row; x <= 10 + row; x++) (x, 3 + row),
      ],
    };
    for (final entry in shapes.entries) {
      final mask = _maskOf(size, size, entry.value);
      final dilated = mask.dilated(2);
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          var expected = false;
          for (var dy = -2; dy <= 2; dy++) {
            for (var dx = -2; dx <= 2; dx++) {
              if (mask.at(x + dx, y + dy)) expected = true;
            }
          }
          expect(dilated.at(x, y), expected, reason: '${entry.key} ($x, $y)');
        }
      }
    }

    final shaft = _maskOf(size, size, shapes['hampe']!).dilated(2);
    var count = 0;
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (shaft.at(x, y)) count++;
      }
    }
    expect(count, 75);
  });

  group('🔒 M63, les mesures retournees', () {
    // Une creature penchee a gauche, une pointe d un pixel en haut.
    SpriteMetrics leaning(int width) => SpriteMetrics.fromRgba(
        _rgba(width, 30, [..._block(2, 12, 6, 17), (3, 4)]), width, 30);

    for (final (width, feetX) in [(20, 10), (21, 11)]) {
      test('largeur $width : chaque pixel va a sa place, au pixel pres', () {
        final drawn = leaning(width);
        final mirrored = drawn.mirrored;

        expect(mirrored.feetX, feetX);
        expect(mirrored.left, drawn.right);
        expect(mirrored.right, drawn.left);
        expect(mirrored.box, Rect.fromLTRB(width - 13, 4, width - 2, 18));
        expect(mirrored.box.left, mirrored.feetX - mirrored.left);
        expect(mirrored.box.right, mirrored.feetX + mirrored.right);
        expect(mirrored.hangPoint, Offset(width - 3.5, 4));
        expect(
          (mirrored.top, mirrored.ground, mirrored.height),
          (drawn.top, drawn.ground, drawn.height),
        );
        expect(
          (mirrored.canvasWidth, mirrored.canvasHeight),
          (width, 30),
        );
        for (var y = 0; y < 30; y++) {
          for (var x = 0; x < width; x++) {
            final other = width - 1 - x;
            expect(mirrored.mask.at(x, y), drawn.mask.at(other, y));
            expect(mirrored.hitMask.at(x, y), drawn.hitMask.at(other, y));
          }
        }
      });
    }

    test('elles se calculent une fois, et se retournent en celles d avant', () {
      final drawn = leaning(21);
      expect(drawn.mirrored, same(drawn.mirrored));
      expect(drawn.mirrored.mirrored, same(drawn));
    });

    test('une image vide se retourne sans mesure', () {
      final mirrored =
          SpriteMetrics.fromRgba(_rgba(10, 10, const []), 10, 10).mirrored;
      expect(mirrored.box.isEmpty, isTrue);
      expect((mirrored.left, mirrored.right, mirrored.height), (0, 0, 0));
    });
  });

  test('EntityZone lit le masque pose et ses rectangles', () {
    final mask = _maskOf(10, 10, const [(3, 4)]);
    final zone = EntityZone(
        mask: mask, origin: const Offset(100, 50), scale: 2);

    expect(zone.contains(const Offset(107, 59)), isTrue);
    expect(zone.contains(const Offset(105, 59)), isFalse);
    expect(zone.contains(const Offset(109, 59)), isFalse);

    final withRect = EntityZone(
      mask: mask,
      origin: const Offset(100, 50),
      scale: 2,
      rects: [const Rect.fromLTWH(0, 0, 10, 10)],
    );
    expect(withRect.contains(const Offset(5, 5)), isTrue);
  });

  test('EntityZone a echelle nulle ne contient que ses rectangles', () {
    final full = _maskOf(4, 4, _block(0, 3, 0, 3));
    final zone = EntityZone(mask: full, origin: Offset.zero, scale: 0);
    expect(zone.contains(Offset.zero), isFalse);

    final withRect = EntityZone(
      mask: full,
      origin: Offset.zero,
      scale: 0,
      rects: [const Rect.fromLTWH(0, 0, 4, 4)],
    );
    expect(withRect.contains(const Offset(1, 1)), isTrue);
  });
}
