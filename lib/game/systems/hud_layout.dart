import 'dart:math';
import 'dart:ui';

import 'hand_geometry.dart';

// La mise en page du HUD de combat, en règles pures : des nombres en entrée,
// des positions en sortie, aucun composant Flame. Les mesures sont en pixels
// de référence (1080p), à multiplier par l'unité `u` de l'écran.

/// L'unité du HUD `u` pour une hauteur de jeu : 1 en 1080, qui suit l'échelle
/// de la main sans jamais s'arrondir (A15).
double hudUnitFor(double logicalHeight) =>
    handScaleFor(logicalHeight) / handScaleFor(1080);

/// Le dégagement entre le haut de l'écran et le haut du plateau, en px réf
/// de HUD (B93, A15).
const double boardTopClearance = 56;

/// La garde `g` du haut du plateau, en px réf de plateau : le dégagement du
/// HUD ([hudUnit]) ramené à l'unité du plateau ([s]).
double boardTopGuard({required double hudUnit, required double s}) =>
    boardTopClearance * hudUnit / s;

/// Un centième de la largeur d'un écran 16:9, la mesure (`cqw`) des pages et des
/// maquettes de boss (biomes, vague 2, C30), en px réf de HUD.
const double hudCqw = 19.2;

/// Le décalage horizontal de l'orbe de mana et du sceau, du centre de l'écran.
const double hudOrbOffsetX = 495;
const double hudOrbRadius = 70;
const double hudSealRadius = 60;

/// La ligne de base de l'orbe et du sceau, au-dessus du bord bas.
const double hudBaselineAboveBottom = 80;
const double hudTurnCounterAboveBottom = 165;

/// Le retrait des piles, du bord latéral et du bord bas.
const double hudPileInset = 70;
const Size hudPileSize = Size(39, 54);

const double hudTopIconY = 28;
const double hudTopIconRight = 48;
const double hudTopIconPitch = 56;
const Offset hudActLevelAnchor = Offset(20, 22);
const double hudActLevelFontSize = 20;

/// La demi-cible d'une icône du haut, en pixels logiques, et l'écart qu'un
/// élément posé entre le libellé de l'acte et ces icônes garde avec eux.
const double hudTopIconHalfTarget = 24;
const double hudTopCenterGap = 8;

/// La demi-largeur de l'éventail de la main : l'orbe, son rayon et 16 de marge.
const double handHalfWidth = hudOrbOffsetX - hudOrbRadius - 16;

/// Les positions des éléments du HUD pour un écran, en pixels de l'écran.
class HudLayout {
  final double u;
  final Offset orbCenter;
  final double orbRadius;
  final Offset sealCenter;
  final double sealRadius;
  final Offset turnCounterCenter;
  final Offset drawPileCenter;
  final Offset discardPileCenter;
  final Size pileSize;

  /// Les icônes du haut, de droite à gauche : pause, deck, son.
  final List<Offset> topIconCenters;
  final Offset actLevelAnchor;

  const HudLayout._({
    required this.u,
    required this.orbCenter,
    required this.orbRadius,
    required this.sealCenter,
    required this.sealRadius,
    required this.turnCounterCenter,
    required this.drawPileCenter,
    required this.discardPileCenter,
    required this.pileSize,
    required this.topIconCenters,
    required this.actLevelAnchor,
  });

  factory HudLayout.of(Size screen) {
    final u = hudUnitFor(screen.height);
    final w = screen.width;
    final h = screen.height;
    return HudLayout._(
      u: u,
      orbCenter: Offset(w / 2 - hudOrbOffsetX * u, h - hudBaselineAboveBottom * u),
      orbRadius: hudOrbRadius * u,
      sealCenter:
          Offset(w / 2 + hudOrbOffsetX * u, h - hudBaselineAboveBottom * u),
      sealRadius: hudSealRadius * u,
      turnCounterCenter:
          Offset(w / 2 + hudOrbOffsetX * u, h - hudTurnCounterAboveBottom * u),
      drawPileCenter: Offset(hudPileInset * u, h - hudPileInset * u),
      discardPileCenter: Offset(w - hudPileInset * u, h - hudPileInset * u),
      pileSize: Size(hudPileSize.width * u, hudPileSize.height * u),
      topIconCenters: [
        for (var k = 0; k < 3; k++)
          Offset(w - hudTopIconRight * u - hudTopIconPitch * u * k,
              hudTopIconY * u),
      ],
      actLevelAnchor: hudActLevelAnchor * u,
    );
  }
}

/// La place libre en haut de l'écran de part et d'autre de son milieu, en px
/// réf de HUD, entre le libellé de l'acte, long de [labelWidth], et les icônes
/// (bestiaire, vague 10, A34).
({double left, double right}) hudTopCenterRoom(
  Size screen, {
  required double labelWidth,
}) {
  final layout = HudLayout.of(screen);
  final middle = screen.width / 2;
  final icons = layout.topIconCenters.last.dx - hudTopIconHalfTarget;
  return (
    left: (middle - layout.actLevelAnchor.dx) / layout.u -
        labelWidth -
        hudTopCenterGap,
    right: (icons - middle) / layout.u - hudTopCenterGap,
  );
}

/// Où se pose l'infobulle d'une carte (B125) : du côté opposé à la carte, et
/// le bord extérieur du médaillon de ce côté, à l'écran.
typedef CardTooltipAnchor = ({bool onLeft, double medallionEdge});

/// La place de l'infobulle d'une carte (B125) : à côté du héros, du côté
/// [onLeft], son bord intérieur à 16·u au-delà du médaillon de ce côté
/// ([medallionEdge], à l'écran), son haut à `H − 360·u`, 300·u de large au
/// plus.
({double? left, double? right, double top, double maxWidth}) cardTooltipFrame({
  required Size screen,
  required bool onLeft,
  required double medallionEdge,
}) {
  final u = hudUnitFor(screen.height);
  return (
    left: onLeft ? null : medallionEdge + 16 * u,
    right: onLeft ? screen.width - (medallionEdge - 16 * u) : null,
    top: screen.height - 360 * u,
    maxWidth: 300 * u,
  );
}

/// La hauteur du bandeau d'un changement de tour, au milieu de l'écran, en px.
const double phaseBannerHeight = 90;

/// Ce qu'une infobulle laisse au bord de l'écran, en px.
const double _tooltipScreenMargin = 8;

/// Le haut d'une infobulle de carte haute de [height] : [top], remonté de ce
/// qu'il faut pour que son bas tienne dans l'écran.
double cardTooltipTop({
  required double top,
  required double height,
  required double screenHeight,
}) =>
    max(_tooltipScreenMargin,
        min(top, screenHeight - height - _tooltipScreenMargin));
