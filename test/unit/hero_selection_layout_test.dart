import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hero_selection_layout.dart';

// Le Paladin : 238 x 346.
const int _w = 238;
const int _h = 346;

void main() {
  test('heroSceneScale : la scene de 1920 x 1024, et les fenetres de spec §4.1',
      () {
    expect(heroSceneScale(const Size(1920, 1024)), 1);
    expect(heroSceneScale(const Size(1920, 953)), closeTo(0.9307, 1e-4));
    expect(heroSceneScale(const Size(1536, 737)), closeTo(0.7197, 1e-4));
    expect(heroSceneScale(const Size(1264, 625)), closeTo(0.6104, 1e-4));
    expect(heroSceneScale(const Size(3840, 2104)), 2);
  });

  test('showsThreeColumns : 0,6 trois colonnes, 0,59 etroite (B154)', () {
    expect(showsThreeColumns(0.6), isTrue);
    expect(showsThreeColumns(0.59), isFalse);
  });

  test('le portrait de la fenetre maximisee en 1080p a 100 % : x1 net', () {
    final s = widePortraitScale(heroSceneScale(const Size(1920, 953)), 1);
    expect(s.crisp, isTrue);
    expect(s.physical, 1);
  });

  test('a 125 %, le corps encadre la limite', () {
    final below = widePortraitScale(heroSceneScale(const Size(1536, 737)), 1.25);
    expect(below.crisp, isFalse);
    expect(below.physical, closeTo(0.8997, 1e-4));

    final above = widePortraitScale(heroSceneScale(const Size(1536, 738)), 1.25);
    expect(above.crisp, isTrue);
    expect(above.physical, 1);

    final edge = widePortraitScale(0.72, 1.25);
    expect(edge.crisp, isTrue);
    expect(edge.physical, 1);
  });

  test('la tolerance de 10 % : t = 0,9 net, 0,8997 lisse, 1,05 net', () {
    expect(portraitScaleAt(0.9).crisp, isTrue);
    expect(portraitScaleAt(0.9).physical, 1);
    expect(portraitScaleAt(0.8997).crisp, isFalse);
    expect(portraitScaleAt(1.05).crisp, isTrue);
    expect(portraitScaleAt(1.05).physical, 1);
  });

  test('les echelles et leurs tailles : 1,333 lisse, 2 net, 0,61 lisse', () {
    (int, int) size(PortraitScale s) =>
        ((_w * s.physical).round(), (_h * s.physical).round());

    final a = portraitScaleAt(1.333);
    expect(a.crisp, isFalse);
    expect(size(a), (317, 461));

    final b = portraitScaleAt(2);
    expect(b.crisp, isTrue);
    expect(size(b), (476, 692));

    final c = portraitScaleAt(0.61);
    expect(c.crisp, isFalse);
    expect(size(c), (145, 211));
  });

  test(
      'la disposition etroite : 156 au rapport 3 lisse, 160 net a x2, 240 au rapport 1 net',
      () {
    final a = narrowPortraitScale(zone: 156, spriteWidth: _w, dpr: 3);
    expect(a.crisp, isFalse);
    expect(a.physical, closeTo(156 / 238 * 3, 1e-9));

    final b = narrowPortraitScale(zone: 160, spriteWidth: _w, dpr: 3);
    expect(b.crisp, isTrue);
    expect(b.physical, 2);

    final c = narrowPortraitScale(zone: 240, spriteWidth: _w, dpr: 1);
    expect(c.crisp, isTrue);
    expect(c.physical, 1);
  });

  test('les pieds du portrait : (119, 334) pour 238 x 346', () {
    final feet = portraitFeet(_w, _h);
    expect(feet.x, 119);
    expect(feet.y, 334);
  });

  test(
      'la place du portrait : les pieds sur le centre de l ombre, le coin cale sur le pixel physique',
      () {
    const net = PortraitScale(physical: 1, crisp: true);
    final plain = portraitRect(
        spriteWidth: _w, spriteHeight: _h, scale: net, k: 1, dpr: 1);
    expect(plain, const Rect.fromLTWH(354, 289, 238, 346));

    final k = heroSceneScale(const Size(1920, 953));
    final rect = portraitRect(
        spriteWidth: _w, spriteHeight: _h, scale: net, k: k, dpr: 1);
    expect((rect.left * k - (rect.left * k).round()).abs(), lessThan(1e-6));
    expect((rect.top * k - (rect.top * k).round()).abs(), lessThan(1e-6));
    expect((rect.left + 119 * rect.width / 238 - 473).abs(), lessThan(1 / k));
  });
}
