import 'dart:math';

// La géométrie de la main en éventail, en règles pures : des nombres en
// entrée, un résultat en sortie, aucun composant Flame. `LayoutSystem` y lit
// l'écart entre deux cartes, `HerosDraftGame` la carte survolée.

/// L'écart angulaire d'une main de cinq cartes ou moins : le plus large.
const double handMaxAngleStep = 0.08;

/// L'écart angulaire le plus serré de la règle d'origine, celui d'une main
/// de dix cartes.
const double handMinAngleStep = 0.04;

/// L'écart angulaire entre deux cartes voisines d'une main de [count] cartes,
/// posées sur un cercle de rayon [radius].
///
/// L'éventail s'étale sur [availableWidth], l'écran moins les réserves des
/// panneaux latéraux : les cartes extrêmes, larges de [cardWidth] à l'écran,
/// y tiennent bord à bord. L'écart reste borné : jamais plus serré que la
/// règle d'origine (`0,4 / count`), jamais plus large qu'une main de cinq
/// cartes.
double handAngleStep({
  required int count,
  required double availableWidth,
  required double cardWidth,
  required double radius,
}) {
  if (count < 2) return handMaxAngleStep;
  final legacy = (0.4 / count).clamp(handMinAngleStep, handMaxAngleStep);
  // La corde entre les centres extrêmes vaut 2 R sin(angle total / 2) : on
  // en tire l'angle qui place ces centres à cardWidth / 2 des bords.
  final span = (availableWidth - cardWidth).clamp(0.0, 2 * radius);
  final widthStep = 2 * asin(span / (2 * radius)) / (count - 1);
  return widthStep.clamp(legacy, handMaxAngleStep);
}

/// Une carte de la main pour l'arbitre du survol : son centre, son angle (en
/// radians, sens horaire à l'écran, l'axe y vers le bas), sa taille relative
/// à la taille de base d'une carte en main, et si elle peut être survolée.
class HandCardPose {
  final double x;
  final double y;
  final double angle;
  final double scale;
  final bool hoverable;

  const HandCardPose({
    required this.x,
    required this.y,
    required this.angle,
    this.scale = 1.0,
    this.hoverable = true,
  });
}

/// L'indice dans [cards] de la carte survolée par le pointeur
/// ([pointerX], [pointerY]), ou null.
///
/// [cards] suit l'ordre de dessin : une carte recouvre toutes celles qui la
/// précèdent. La carte retenue est la plus haute dont le rectangle — [width]
/// × [height] fois sa taille, tourné de son angle autour de son centre —
/// contient le pointeur. Les cartes sont lues au repos, jamais agrandies par
/// le survol : la bande visible de chaque carte lui appartient, même quand sa
/// voisine survolée, grossie, la recouvre.
///
/// Hystérésis : quand aucune carte ne contient le pointeur, la carte
/// [current] reste survolée tant qu'il reste dans [currentPose], la pose où se
/// dessine la carte courante survolée (agrandie, levée) — passer sur le bord
/// de la carte grossie ne la fait pas retomber. Elle ne s'étend pas sur les
/// voisines : dans une main serrée, la carte grossie recouvre toute la bande
/// visible de la suivante, qu'elle rendrait inatteignable. [currentPose] nulle :
/// pas d'hystérésis.
int? pickHoveredCard({
  required List<HandCardPose> cards,
  required double pointerX,
  required double pointerY,
  required double width,
  required double height,
  int? current,
  HandCardPose? currentPose,
}) {
  for (var i = cards.length - 1; i >= 0; i--) {
    final card = cards[i];
    if (card.hoverable &&
        _contains(card, pointerX, pointerY, width, height, card.scale)) {
      return i;
    }
  }
  if (current == null || current < 0 || current >= cards.length) return null;
  if (currentPose != null &&
      cards[current].hoverable &&
      _contains(
          currentPose, pointerX, pointerY, width, height, currentPose.scale)) {
    return current;
  }
  return null;
}

/// L'échelle de la main et du HUD pour une hauteur de jeu [logicalHeight] :
/// `h / 800`, bornée à 0,85 et 2,5.
double handScaleFor(double logicalHeight) =>
    (logicalHeight / 800).clamp(0.85, 2.5);

/// La largeur d'une carte en main, avant l'échelle de l'écran.
const double handCardWidth = 140;

/// La hauteur d'une carte en main, avant l'échelle de l'écran.
const double handCardHeight = 196;

/// Le facteur de taille d'une carte en main, avant le repos (§5.11).
const double handCardShare = 0.88;

/// L'échelle d'une carte en main pour une hauteur de jeu [logicalHeight] :
/// celle de la main, au facteur de la carte.
double handCardScaleFor(double logicalHeight) =>
    handScaleFor(logicalHeight) * handCardShare;

/// Le centre de la main remontée, remonté du bord bas : cette part de la
/// hauteur de l'écran.
const double raisedHandCenterLift = 0.1185;

/// La taille d'une carte de la main au repos, relative à une carte en main :
/// 0,5 en B109, portée à 0,8 aux tests de la vague 3 bis (30/11).
const double restingHandScale = 0.8;

/// La part de la hauteur de l'écran où commence la zone d'annulation d'un
/// glisser.
const double handCancelShare = 0.7915;

/// Les poses des [count] cartes de la main remontée : un cercle de rayon
/// `1,5 H`, centré en `(W/2, H + 1,5 H − 0,1185 H)`, les cartes à l'écart de
/// [handAngleStep] sur [fanHalfWidth] de part et d'autre du centre. [cardWidth]
/// est la largeur d'une carte en main.
List<HandCardPose> raisedHandPoses({
  required int count,
  required double screenWidth,
  required double screenHeight,
  required double cardWidth,
  required double fanHalfWidth,
}) {
  final radius = 1.5 * screenHeight;
  return _fanPoses(
    count: count,
    step: handAngleStep(
      count: count,
      availableWidth: 2 * fanHalfWidth,
      cardWidth: cardWidth,
      radius: radius,
    ),
    centerX: screenWidth / 2,
    centerY: screenHeight + radius - raisedHandCenterLift * screenHeight,
    radius: radius,
    scale: 1,
  );
}

/// Les poses de la main au repos : l'éventail remonté réduit à
/// [restingHandScale] (`r`) — les mêmes angles que [raisedHandPoses], sur un
/// cercle de rayon `1,5 H · r` centré en `(W/2, H + 1,5 H · r)` : la carte du
/// milieu est centrée sur le bord bas, et l'écart entre deux cartes suit leur
/// taille.
List<HandCardPose> restingHandPoses({
  required int count,
  required double screenWidth,
  required double screenHeight,
  required double cardWidth,
  required double fanHalfWidth,
}) {
  final radius = 1.5 * screenHeight * restingHandScale;
  return _fanPoses(
    count: count,
    step: handAngleStep(
      count: count,
      availableWidth: 2 * fanHalfWidth,
      cardWidth: cardWidth,
      radius: 1.5 * screenHeight,
    ),
    centerX: screenWidth / 2,
    centerY: screenHeight + radius,
    radius: radius,
    scale: restingHandScale,
  );
}

List<HandCardPose> _fanPoses({
  required int count,
  required double step,
  required double centerX,
  required double centerY,
  required double radius,
  required double scale,
}) {
  return [
    for (var i = 0; i < count; i++)
      HandCardPose(
        x: centerX + radius * sin((i - (count - 1) / 2) * step),
        y: centerY - radius * cos((i - (count - 1) / 2) * step),
        angle: (i - (count - 1) / 2) * step,
        scale: scale,
      ),
  ];
}

/// La pose d'une carte survolée : celle de [raised], [lift] plus haut, droite,
/// à [scale].
HandCardPose hoveredHandPose(
  HandCardPose raised, {
  required double lift,
  required double scale,
}) =>
    HandCardPose(x: raised.x, y: raised.y - lift, angle: 0, scale: scale);

/// Vrai si le pointeur est dans une des poses [resting] de la main au repos :
/// la main remonte.
bool handRaises({
  required List<HandCardPose> resting,
  required double width,
  required double height,
  required double pointerX,
  required double pointerY,
}) =>
    resting.any(
        (pose) => _contains(pose, pointerX, pointerY, width, height, pose.scale));

/// Vrai si le pointeur est dans une pose remontée ([raised]), dans la pose de
/// la carte survolée ([hovered]) ou dans une pose au repos ([resting]) : la
/// main reste remontée. [width] et [height] sont ceux d'une carte à l'échelle 1.
bool handRetains({
  required List<HandCardPose> raised,
  required List<HandCardPose> resting,
  HandCardPose? hovered,
  required double width,
  required double height,
  required double pointerX,
  required double pointerY,
}) =>
    [...raised, ?hovered, ...resting].any(
        (pose) => _contains(pose, pointerX, pointerY, width, height, pose.scale));

/// Le haut de la zone d'annulation d'un glisser, sur un écran de hauteur
/// [screenHeight].
double handCancelY(double screenHeight) => handCancelShare * screenHeight;

/// Vrai si le point est dans le rectangle de [card], agrandi de [scale] :
/// le point est ramené dans le repère de la carte par la rotation inverse.
bool _contains(
  HandCardPose card,
  double px,
  double py,
  double width,
  double height,
  double scale,
) {
  final dx = px - card.x;
  final dy = py - card.y;
  final c = cos(card.angle);
  final s = sin(card.angle);
  final localX = dx * c + dy * s;
  final localY = -dx * s + dy * c;
  return localX.abs() <= width * scale / 2 &&
      localY.abs() <= height * scale / 2;
}
