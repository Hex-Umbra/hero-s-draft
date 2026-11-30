import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/entity_hover.dart';
import 'package:roguelike_card_game/game/systems/sprite_metrics.dart';

/// Un masque plein de [rect], posé à l'écran à l'échelle 1.
EntityZone _zone(Rect rect, {List<Rect> rects = const []}) {
  final width = rect.width.toInt();
  final height = rect.height.toInt();
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    rgba[i * 4 + 3] = 255;
  }
  return EntityZone(
    mask: SpriteMask.fromRgba(rgba, width, height),
    origin: rect.topLeft,
    scale: 1,
    rects: rects,
  );
}

/// L'arbitre du survol : une seule entité à la fois (spec P-05 vague 3 bis,
/// A27).
void main() {
  const first = Rect.fromLTWH(0, 0, 100, 140);
  const second = Rect.fromLTWH(200, 0, 100, 140);

  test('le pointeur dans une zone la designe', () {
    final picked = pickHoveredEntity(
      zones: [_zone(first), _zone(second)],
      current: null,
      pointer: const Offset(250, 70),
    );

    expect(picked, 1);
  });

  test('ailleurs : aucune', () {
    final picked = pickHoveredEntity(
      zones: [_zone(first), _zone(second)],
      current: 0,
      pointer: const Offset(150, 300),
    );

    expect(picked, isNull);
  });

  test('deux zones qui se recouvrent : la dessinee par-dessus, meme courante',
      () {
    const overlapping = Rect.fromLTWH(50, 0, 100, 140);
    const pointer = Offset(75, 70);
    final zones = [_zone(first), _zone(overlapping)];

    expect(pickHoveredEntity(zones: zones, current: 1, pointer: pointer), 1);
    expect(pickHoveredEntity(zones: zones, current: 0, pointer: pointer), 1);
    expect(pickHoveredEntity(zones: zones, current: null, pointer: pointer), 1);
  });

  test('le tiroir ouvert de la courante l emporte sur la zone dessinee '
      'par-dessus', () {
    const overlapping = Rect.fromLTWH(50, 0, 100, 140);
    const drawer = Rect.fromLTWH(40, 60, 80, 40);
    final zones = [_zone(first), _zone(overlapping)];

    expect(
      pickHoveredEntity(
        zones: zones,
        current: 0,
        currentDrawer: drawer,
        pointer: const Offset(75, 70),
      ),
      0,
    );
    expect(
      pickHoveredEntity(
        zones: zones,
        current: 0,
        currentDrawer: drawer,
        pointer: const Offset(75, 120),
      ),
      1,
    );
  });

  test('l appui, le survol et le lacher choisissent la meme entite : la '
      'derniere dessinee qui contient le point', () {
    const shared = Offset(75, 70);
    final left = _zone(first);
    final right = _zone(const Rect.fromLTWH(50, 0, 100, 140));
    final drawn = inDrawOrder([left, right], (_) => 0);

    expect(topmostWhere(drawn, (zone) => zone.contains(shared)), same(right));
    expect(
      pickHoveredEntity(zones: drawn, current: null, pointer: shared),
      drawn.indexOf(right),
    );
  });

  group('inDrawOrder', () {
    test('a priorite egale, l ordre des enfants : le dernier par-dessus', () {
      expect(inDrawOrder(['a', 'b', 'c'], (_) => 0), ['a', 'b', 'c']);
    });

    test('une priorite plus haute passe par-dessus, le tri reste stable', () {
      final priorities = {'a': 0, 'b': 5, 'c': 0, 'd': 0};

      expect(
        inDrawOrder(['a', 'b', 'c', 'd'], (item) => priorities[item]!),
        ['a', 'c', 'd', 'b'],
      );
    });

    test('la carte survolee dessinee par-dessus l emporte sur sa voisine '
        'posee apres elle', () {
      final priorities = {'left': 5, 'right': 0};
      final drawn = inDrawOrder(['left', 'right'], (item) => priorities[item]!);

      expect(topmostWhere(drawn, (_) => true), 'left');
    });

    test('aucun ne contient le point : aucun', () {
      expect(topmostWhere(['a', 'b'], (_) => false), isNull);
    });
  });

  test('la barre et la pile appartiennent a l ennemi', () {
    final zone = _zone(first, rects: [const Rect.fromLTWH(0, -20, 100, 14)]);

    expect(
      pickHoveredEntity(
          zones: [zone], current: null, pointer: const Offset(50, -10)),
      0,
    );
    expect(
      pickHoveredEntity(
          zones: [zone], current: null, pointer: const Offset(50, -30)),
      isNull,
    );
  });
}
