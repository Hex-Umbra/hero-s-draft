import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hand_frame.dart';
import 'package:roguelike_card_game/game/systems/hand_geometry.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';

/// La géométrie de la main en éventail : l'écart entre deux cartes selon la
/// taille de l'écran, et l'arbitre qui désigne la carte survolée.
void main() {
  group('handAngleStep', () {
    // Les entrées que `HerosDraftGame.handFrame` calcule pour un écran donné.
    double stepFor(double width, double height, int count) {
      return handAngleStep(
        count: count,
        availableWidth: 2 * handHalfWidth * hudUnitFor(height),
        cardWidth: handCardWidth * handCardScaleFor(height),
        radius: height * 1.5,
      );
    }

    // L'écart horizontal moyen entre deux centres voisins, sur le cercle.
    double meanSpacing(double height, int count, double step) {
      final radius = height * 1.5;
      return 2 * radius * sin(step * (count - 1) / 2) / (count - 1);
    }

    test("1280x720, 10 cartes : l'éventail tient dans la part de l'écran", () {
      final step = stepFor(1280, 720, 10);
      expect(step, closeTo(0.045004, 1e-6));
      expect(meanSpacing(720, 10, step), closeTo(48.27, 0.1));
    });

    test("1920x1080, 10 cartes : la même part de l'écran", () {
      expect(stepFor(1920, 1080, 10), closeTo(0.045004, 1e-6));
    });

    test("une fenêtre étroite : l'échelle de la main plafonnée à 0,85", () {
      expect(stepFor(800, 600, 10), closeTo(0.051106, 1e-6));
      expect(stepFor(400, 600, 10), closeTo(0.051106, 1e-6));
    });

    test("7 cartes : la largeur libre, au-dessus de la règle d'origine", () {
      expect(stepFor(1280, 720, 7), closeTo(0.067506, 1e-6));
      expect(stepFor(1024, 768, 7), closeTo(0.067506, 1e-6));
      expect(stepFor(1280, 720, 7), greaterThan(0.4 / 7));
    });

    test("cinq cartes ou moins : l'écart maximal", () {
      for (final count in [1, 2, 3, 4, 5]) {
        expect(stepFor(1280, 720, count), handMaxAngleStep);
      }
    });
  });

  group('HandFrame', () {
    test('tout point que l arbitre designe, la meme lecture le retient', () {
      for (final count in [1, 5, 10]) {
        for (final hoveredIndex in [null, for (var i = 0; i < count; i++) i]) {
          final frame = HandFrame.of(
            count: count,
            screenWidth: 1920,
            screenHeight: 1080,
            fanHalfWidth: handHalfWidth * hudUnitFor(1080),
            hoverLift: 60,
            hoverScale: 1.2,
            focusLift: 60,
            focusScale: 1.25,
            hoveredIndex: hoveredIndex,
          );
          for (var x = 0.0; x <= 1920; x += 4) {
            for (var y = 600.0; y <= 1080; y += 4) {
              final picked = frame.pick(x, y, raisedHand: true);
              if (picked != null || frame.raises(x, y)) {
                expect(
                  frame.retains(x, y),
                  isTrue,
                  reason: 'count $count, survolée $hoveredIndex, ($x, $y)',
                );
              }
              expect(
                picked,
                pickHoveredCard(
                  cards: frame.raised,
                  pointerX: x,
                  pointerY: y,
                  width: frame.cardWidth,
                  height: frame.cardHeight,
                  current: hoveredIndex,
                  currentPose: frame.hovered,
                ),
              );
            }
          }
        }
      }

      // Une carte focalisée est dessinée par-dessus la main : sur elle, elle
      // est désignée, même au-dessus de toute pose remontée, et retenue.
      final frame = HandFrame.of(
        count: 5,
        screenWidth: 1920,
        screenHeight: 1080,
        fanHalfWidth: handHalfWidth * hudUnitFor(1080),
        hoverLift: 60,
        hoverScale: 1.2,
        focusLift: 60,
        focusScale: 1.25,
        hoveredIndex: 1,
        focusedIndex: 2,
      );
      final top = frame.focused!;
      expect(frame.pick(top.x, top.y, raisedHand: true), 2);
      final highest = top.y - frame.cardHeight * top.scale / 2 + 4;
      final raisedTop = frame.raised
          .map((p) => p.y - frame.cardHeight / 2)
          .reduce(min);
      expect(highest, lessThan(raisedTop));
      expect(frame.pick(top.x, highest, raisedHand: true), 2);
      expect(frame.retains(top.x, highest), isTrue);
    });
  });

  group('pickHoveredCard', () {
    // Trois cartes de 100 x 140 alignées, à 40 l'une de l'autre : moins
    // d'une demi-largeur, la bande visible de la carte du milieu, [90, 130],
    // tient entière dans le rectangle de sa voisine de gauche, [50, 150].
    const row = [
      HandCardPose(x: 100, y: 0, angle: 0),
      HandCardPose(x: 140, y: 0, angle: 0),
      HandCardPose(x: 180, y: 0, angle: 0),
    ];

    // La pose de la carte courante, agrandie à 1,2 comme le fait le jeu.
    int? pick(
      List<HandCardPose> cards,
      double x,
      double y, {
      int? current,
    }) {
      final inList = current != null && current >= 0 && current < cards.length;
      final pose = inList ? cards[current] : null;
      return pickHoveredCard(
        cards: cards,
        pointerX: x,
        pointerY: y,
        width: 100,
        height: 140,
        current: current,
        currentPose: pose == null
            ? null
            : HandCardPose(
                x: pose.x,
                y: pose.y,
                angle: pose.angle,
                scale: max(pose.scale, 1.2),
              ),
      );
    }

    test("la bande visible d'une carte du milieu lui appartient", () {
      expect(pick(row, 110, 0), 1);
      expect(pick(row, 125, 0), 1);
      expect(pick(row, 70, 0), 0);
      expect(pick(row, 200, 0), 2);
    });

    test("la carte la plus haute l'emporte, quelle que soit la survolée", () {
      expect(pick(row, 110, 0, current: 0), 1);
      expect(pick(row, 140, 0, current: 1), 2);
      expect(pick(row, 70, 0, current: 2), 0);
    });

    test('hystérésis : le bord de la carte grossie la garde survolée', () {
      // Au-dessus des cartes au repos (demi-hauteur 70), dans le rectangle
      // agrandi de la carte du milieu (demi-hauteur 84).
      expect(pick(row, 140, -78, current: 1), 1);
      expect(pick(row, 140, -78), isNull);
      // Hors du rectangle agrandi : plus rien.
      expect(pick(row, 140, -90, current: 1), isNull);
      // À droite de la dernière carte, dans sa demi-largeur agrandie (60).
      expect(pick(row, 235, 0, current: 2), 2);
      expect(pick(row, 235, 0), isNull);
    });

    test('une carte qui ne peut pas être survolée laisse voir la suivante',
        () {
      const entering = [
        HandCardPose(x: 100, y: 0, angle: 0),
        HandCardPose(x: 140, y: 0, angle: 0, hoverable: false),
        HandCardPose(x: 180, y: 0, angle: 0),
      ];
      expect(pick(entering, 110, 0), 0);
      expect(pick(entering, 125, 0), 0);
      expect(pick(entering, 190, 0), 2);
      // Ni survolée ni gardée par l'hystérésis.
      expect(pick(entering, 140, -78, current: 1), isNull);
    });

    test('aucune carte sous le pointeur, ou une main vide', () {
      expect(pick(row, 500, 0), isNull);
      expect(pick(const [], 100, 0), isNull);
      expect(pick(const [], 100, 0, current: 0), isNull);
    });

    test('le rectangle tourne avec la carte, dans le sens horaire', () {
      // Penchée vers la droite : son coin haut droit descend à (68,5 ; -52,1).
      const tilted = [HandCardPose(x: 0, y: 0, angle: 0.3)];
      expect(pick(tilted, 64, -50), 0);
      expect(pick(tilted, -64, -50), isNull);
    });

    test('une carte grossie se lit à sa taille', () {
      const focused = [HandCardPose(x: 0, y: 0, angle: 0, scale: 1.25)];
      expect(pick(focused, 60, 0), 0);
      expect(pick(focused, 64, 0), isNull);
    });
  });

  group('les poses de la main', () {
    // 1920 x 1080 : handScale 1,35, carte de 166,32 x 232,848 en main.
    const w = 1920.0;
    const h = 1080.0;
    const cardWidth = 140 * 1.35 * 0.88;
    const cardHeight = cardWidth * 1.4;
    const halfWidth = 409.0;
    const lift = 60.0;
    const hoverScale = 1.2;

    List<HandCardPose> raised(int count) => raisedHandPoses(
          count: count,
          screenWidth: w,
          screenHeight: h,
          cardWidth: cardWidth,
          fanHalfWidth: halfWidth,
        );
    List<HandCardPose> resting(int count) => restingHandPoses(
          count: count,
          screenWidth: w,
          screenHeight: h,
          cardWidth: cardWidth,
          fanHalfWidth: halfWidth,
        );
    HandCardPose hovered(HandCardPose pose) =>
        hoveredHandPose(pose, lift: lift, scale: hoverScale);
    int? pickRaised(
      List<HandCardPose> cards,
      double x,
      double y, {
      int? current,
      HandCardPose? currentPose,
    }) =>
        pickHoveredCard(
          cards: cards,
          pointerX: x,
          pointerY: y,
          width: cardWidth,
          height: cardHeight,
          current: current,
          currentPose: currentPose,
        );
    bool raises(List<HandCardPose> poses, double x, double y) => handRaises(
          resting: poses,
          width: cardWidth,
          height: cardHeight,
          pointerX: x,
          pointerY: y,
        );
    bool retains(
      int count,
      double x,
      double y, {
      HandCardPose? hoveredPose,
    }) =>
        handRetains(
          raised: raised(count),
          resting: resting(count),
          hovered: hoveredPose,
          width: cardWidth,
          height: cardHeight,
          pointerX: x,
          pointerY: y,
        );

    test('handScaleFor : h / 800 borné à 0,85 et 2,5', () {
      expect(handScaleFor(1080), closeTo(1.35, 1e-12));
      expect(handScaleFor(600), 0.85);
      expect(handScaleFor(2400), 2.5);
    });

    test('la main remontée : la carte du milieu à 0,8815 H, rayon 1,5 H', () {
      final poses = raised(5);
      expect(poses[2].x, closeTo(960, 1e-2));
      expect(poses[2].y, closeTo(952.02, 1e-2));
      expect(poses[0].x, closeTo(701.90, 1e-2));
      expect(poses[0].y, closeTo(972.71, 1e-2));
      expect(poses[0].angle, closeTo(-0.16, 1e-12));
      expect(poses[1].angle, closeTo(-0.08, 1e-12));
      expect(poses.every((pose) => pose.scale == 1), isTrue);
    });

    test('la main au repos : le même éventail réduit à 0,8 sur le bord bas',
        () {
      // Rayon 1,5 H × 0,8 = 1296, centre en y = 1080 + 1296.
      final poses = resting(5);
      expect(poses[2].x, closeTo(960, 1e-2));
      expect(poses[2].y, closeTo(1080, 1e-2));
      expect(poses[0].x, closeTo(753.52, 1e-2));
      expect(poses[0].y, closeTo(1096.55, 1e-2));
      for (var i = 0; i < 5; i++) {
        expect(poses[i].angle, closeTo(raised(5)[i].angle, 1e-12));
      }
      expect(poses.every((pose) => pose.scale == restingHandScale), isTrue);
      expect(restingHandScale, 0.8);
      // La carte au repos dépasse du bord bas de la moitié de sa hauteur.
      expect(cardHeight * restingHandScale / 2, closeTo(93.1, 1e-1));
    });

    test("l'écart au repos suit la taille : l'éventail remonté à l'échelle", () {
      final up = raised(5);
      final rest = resting(5);
      for (var i = 0; i < 5; i++) {
        expect(rest[i].x - 960,
            closeTo((up[i].x - 960) * restingHandScale, 1e-9));
      }
    });

    test('la pose survolée : x1,2, 60 u plus haut, droite', () {
      final pose = hovered(raised(5)[2]);
      expect(pose.x, closeTo(960, 1e-2));
      expect(pose.y, closeTo(892.02, 1e-2));
      expect(pose.angle, 0);
      expect(pose.scale, hoverScale);
      expect(pose.y - cardHeight * hoverScale / 2, closeTo(752.31, 1e-2));
      expect(pose.y + cardHeight * hoverScale / 2, closeTo(1031.73, 1e-2));
      expect(pose.x - cardWidth * hoverScale / 2, closeTo(860.21, 1e-2));
      expect(pose.x + cardWidth * hoverScale / 2, closeTo(1059.79, 1e-2));
    });

    test("l'arbitre lit les poses au repos, puis les poses remontées", () {
      expect(pickRaised(resting(1), 960, 1075), 0);
      expect(pickRaised(raised(1), 960, 1075), isNull);
      expect(pickRaised(resting(1), 960, 900), isNull);
      expect(pickRaised(raised(1), 960, 900), 0);
    });

    test('le haut visible de la carte survolée garde le survol et la main',
        () {
      final pose = hovered(raised(1)[0]);
      for (final y in [760.0, 834.0]) {
        expect(
            pickRaised(raised(1), 960, y, current: 0, currentPose: pose), 0);
        expect(retains(1, 960, y, hoveredPose: pose), isTrue);
        expect(pickRaised(raised(1), 960, y, current: 0), isNull);
      }
    });

    test(
        'tout point désigné ou qui remonte la main la retient, '
        'une, cinq et dix cartes', () {
      final faulty = <String>[];
      for (final count in [1, 5, 10]) {
        final poses = raised(count);
        final rest = resting(count);
        for (final hover in <int?>[null, for (var i = 0; i < count; i++) i]) {
          final pose = hover == null ? null : hovered(poses[hover]);
          for (var x = 0.0; x <= 1920; x += 4) {
            for (var y = 600.0; y <= 1080; y += 4) {
              final picked = pickRaised(poses, x, y,
                      current: hover, currentPose: pose) !=
                  null;
              if ((picked || raises(rest, x, y)) &&
                  !retains(count, x, y, hoveredPose: pose)) {
                faulty.add('$count cartes, survolée $hover : ($x, $y)');
              }
            }
          }
        }
      }
      expect(faulty, isEmpty);
    });

    test(
        'cinq cartes, la quatrième survolée : (1218, 1065) désigne '
        'la cinquième et retient', () {
      final poses = raised(5);
      expect(poses[4].x, closeTo(1218.1, 1e-1));
      expect(poses[4].y, closeTo(972.7, 1e-1));
      expect(poses[4].angle, closeTo(0.16, 1e-12));
      expect(
          pickRaised(poses, 1218, 1065,
              current: 3, currentPose: hovered(poses[3])),
          4);
      expect(retains(5, 1218, 1065, hoveredPose: hovered(poses[3])), isTrue);
    });

    test('une carte : (890, 1075) ne remonte ni ne retient, survolée ou non',
        () {
      // À gauche de la carte au repos (demi-largeur 66,5 : son bord en 893,5).
      final pose = hovered(raised(1)[0]);
      expect(raises(resting(1), 890, 1075), isFalse);
      expect(raises(resting(1), 900, 1075), isTrue);
      expect(retains(1, 890, 1075), isFalse);
      expect(retains(1, 890, 1075, hoveredPose: pose), isFalse);
      expect(pickRaised(raised(1), 890, 1075), isNull);
      expect(
          pickRaised(raised(1), 890, 1075, current: 0, currentPose: pose),
          isNull);
      // Contre-épreuves : la pose remontée, puis la carte survolée.
      expect(retains(1, 890, 1050), isTrue);
      expect(retains(1, 870, 1000, hoveredPose: pose), isTrue);
      expect(retains(1, 870, 1000), isFalse);
    });

    test("dix cartes : l'éventail borné par handHalfWidth", () {
      final poses = raised(10);
      expect(poses[1].angle - poses[0].angle, closeTo(0.045, 1e-4));
      expect(poses[1].angle - poses[0].angle, greaterThan(handMinAngleStep));
      expect(poses.first.x - cardWidth / 2, closeTo(960 - halfWidth, 1e-6));
      expect(poses.last.x + cardWidth / 2, closeTo(960 + halfWidth, 1e-6));
    });

    test("la zone d'annulation à 0,7915 H", () {
      expect(handCancelY(1080), closeTo(854.82, 1e-2));
    });
  });
}
