import 'dart:math';
import 'dart:ui';

// La géométrie de la balance des fautes (biomes, vague 4, F26, M81), en règles
// pures : ses mesures sont en px réf de plateau, celles de la maquette (M81).

/// Le pivot au-dessus de la couronne du héros, le demi-fléau, la longueur des
/// chaînes, le demi-plateau et l'épaisseur du fléau.
const double faultScaleAboveCrown = 76;
const double faultScaleArm = 246;
const double faultScaleChain = 128;
const double faultScalePan = 54;
const double faultBeamThickness = 13;

/// Le compte, à côté du plateau de droite : son écart, en px réf de plateau, sa
/// taille et la largeur qui lui est gardée, en px réf de HUD.
const double faultCountGap = 14;
const double faultCountFontSize = 22;
const double _faultCountRoom = 112;

/// Ce que la balance garde avec le bord de l'écran, en px réf de HUD.
const double _screenMargin = 8;

/// L'inclinaison de la balance, en degrés, par nombre de fautes ; la dernière
/// vaut pour toutes les suivantes.
const List<double> _tilts = [0, 6, 13];

/// L'angle du fléau pour [faults] fautes, en radians : positif, le plateau de
/// droite descend.
double faultScaleAngle(int faults) =>
    _tilts[min(faults, _tilts.length - 1)] * pi / 180;

/// La balance posée autour du héros, à l'écran.
class FaultScaleLayout {
  final Offset pivot;

  /// Un px réf de la balance, à l'écran.
  final double unit;

  /// L'angle du fléau, en radians.
  final double angle;

  const FaultScaleLayout._(this.pivot, this.unit, this.angle);

  /// La balance du héros dont la couronne est [crown], à l'unité [s] du
  /// plateau ; elle se réduit sur un écran large de [screenWidth] où elle ne
  /// tiendrait pas avec son compte, écrit à l'unité [hudUnit].
  factory FaultScaleLayout.of({
    required Offset crown,
    required double s,
    required double hudUnit,
    required double screenWidth,
    required double angle,
  }) {
    final room = min(crown.dx, screenWidth - crown.dx) -
        (_faultCountRoom + _screenMargin) * hudUnit;
    const reach = faultScaleArm + faultScalePan + faultCountGap;
    return FaultScaleLayout._(
      crown - Offset(0, faultScaleAboveCrown * s),
      min(s, room / reach),
      angle,
    );
  }

  /// Les bouts du fléau, d'où pendent les chaînes.
  Offset get leftEnd => pivot - Offset.fromDirection(angle, _arm);
  Offset get rightEnd => pivot + Offset.fromDirection(angle, _arm);

  /// Le milieu de chaque plateau, à plomb de son bout.
  Offset get leftPan => leftEnd + _drop;
  Offset get rightPan => rightEnd + _drop;

  /// Où commence le compte des fautes, à mi-hauteur de son texte.
  Offset get countLeft =>
      rightPan + Offset((faultScalePan + faultCountGap) * unit, 0);

  double get _arm => faultScaleArm * unit;
  Offset get _drop => Offset(0, faultScaleChain * unit);
}
