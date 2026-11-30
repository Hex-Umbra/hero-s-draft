import 'hand_geometry.dart';

// Un seul état pour la main (D19) : les poses remontées, les poses au repos et
// la pose de la carte survolée, construites une fois par lecture depuis le
// compte, l'écran et la carte survolée. L'arbitre du survol et la zone qui
// retient la main lisent le même `HandFrame` : tout ce que l'arbitre peut
// désigner, la zone le retient.

/// La main d'un écran, lue une fois : ses poses et les trois questions qu'on
/// lui pose (quelle carte, la main remonte-t-elle, la main reste-t-elle
/// remontée). Les tailles sont celles d'une carte à l'échelle 1 de la main.
class HandFrame {
  /// Les poses de la main remontée, dans l'ordre de la main.
  final List<HandCardPose> raised;

  /// Les poses de la main au repos, dans l'ordre de la main.
  final List<HandCardPose> resting;

  /// L'indice de la carte survolée, nul sans carte survolée.
  final int? hoveredIndex;

  /// La pose de la carte survolée, nulle sans carte survolée.
  final HandCardPose? hovered;

  /// La largeur d'une carte en main, à l'échelle de l'écran.
  final double cardWidth;

  /// La hauteur d'une carte en main, à l'échelle de l'écran.
  final double cardHeight;

  const HandFrame._({
    required this.raised,
    required this.resting,
    required this.hoveredIndex,
    required this.hovered,
    required this.cardWidth,
    required this.cardHeight,
  });

  /// La main de [count] cartes sur un écran de [screenWidth] × [screenHeight].
  /// [hoveredIndex] est la carte survolée, levée de [hoverLift] et agrandie de
  /// [hoverScale] ; [hoverable] dit quelles cartes l'arbitre peut désigner
  /// (toutes par défaut).
  factory HandFrame.of({
    required int count,
    required double screenWidth,
    required double screenHeight,
    required double fanHalfWidth,
    required double hoverLift,
    required double hoverScale,
    int? hoveredIndex,
    List<bool>? hoverable,
  }) {
    final scale = handCardScaleFor(screenHeight);
    final cardWidth = handCardWidth * scale;
    List<HandCardPose> withHoverable(List<HandCardPose> poses) => [
          for (var i = 0; i < poses.length; i++)
            HandCardPose(
              x: poses[i].x,
              y: poses[i].y,
              angle: poses[i].angle,
              scale: poses[i].scale,
              hoverable: hoverable?[i] ?? true,
            ),
        ];
    final raised = withHoverable(raisedHandPoses(
      count: count,
      screenWidth: screenWidth,
      screenHeight: screenHeight,
      cardWidth: cardWidth,
      fanHalfWidth: fanHalfWidth,
    ));
    final resting = withHoverable(restingHandPoses(
      count: count,
      screenWidth: screenWidth,
      screenHeight: screenHeight,
      cardWidth: cardWidth,
      fanHalfWidth: fanHalfWidth,
    ));
    return HandFrame._(
      raised: raised,
      resting: resting,
      hoveredIndex: hoveredIndex,
      hovered: hoveredIndex == null
          ? null
          : hoveredHandPose(
              raised[hoveredIndex],
              lift: hoverLift,
              scale: hoverScale,
            ),
      cardWidth: cardWidth,
      cardHeight: handCardHeight * scale,
    );
  }

  /// L'indice de la carte sous le pointeur : lue au repos main rangée, remontée
  /// main remontée, avec l'hystérésis de la carte survolée.
  int? pick(double x, double y, {required bool raisedHand}) => pickHoveredCard(
        cards: raisedHand ? raised : resting,
        pointerX: x,
        pointerY: y,
        width: cardWidth,
        height: cardHeight,
        current: raisedHand ? hoveredIndex : null,
        currentPose: raisedHand ? hovered : null,
      );

  /// Vrai si le pointeur est sur une carte de la main au repos : elle remonte.
  bool raises(double x, double y) => handRaises(
        resting: resting,
        width: cardWidth,
        height: cardHeight,
        pointerX: x,
        pointerY: y,
      );

  /// Vrai si le pointeur est dans une zone qui garde la main remontée.
  bool retains(double x, double y) => handRetains(
        raised: raised,
        resting: resting,
        hovered: hovered,
        width: cardWidth,
        height: cardHeight,
        pointerX: x,
        pointerY: y,
      );
}
