import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/hand_frame.dart';
import 'package:roguelike_card_game/game/systems/hand_geometry.dart';
import 'package:roguelike_card_game/game/systems/hud_layout.dart';

/// La géométrie de la main en éventail : l'arbitre qui désigne la carte
/// survolée, et la lecture qui retient la main remontée.
void main() {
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
  });
}
