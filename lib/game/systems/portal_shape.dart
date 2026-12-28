import 'dart:math';
import 'dart:ui';

import '../../models/data/portal_look.dart';
import 'decor_fit.dart';

// Les ouvertures de fin de boucle, en règles pures (biomes, vague 6, W12) :
// leurs places, leur naissance et leurs bords, en pixels de décor. Les valeurs
// sont celles de la maquette validée (M132).

/// Le bruit des ondulations : une valeur par point d'une grille, adoucie entre
/// eux. La graine change à chaque ouverture de l'écran, le temps n'y revient
/// jamais en arrière : l'ondulation ne se répète pas.
class PortalNoise {
  const PortalNoise(this.seed);

  final int seed;

  static const int _mask = 0xFFFFFFFF;

  /// Le produit sur 32 bits, exact aussi sur le web, où un entier est un double.
  static int _mul(int a, int b) =>
      ((a & 0xFFFF) * b + ((((a >> 16) * b) & 0xFFFF) * 0x10000)) & _mask;

  double _corner(int x, int y) {
    var h = (_mul(x & _mask, 374761393) + _mul(y & _mask, 668265263) + seed) &
        _mask;
    h = _mul(h ^ (h >> 13), 1274126177);
    return ((h ^ (h >> 16)) & _mask) / 0x100000000;
  }

  /// La valeur en ([x], [y]), de -0,5 à 0,5.
  double at(double x, double y) {
    final i = x.floor(), j = y.floor();
    var u = x - i, v = y - j;
    u = u * u * (3 - 2 * u);
    v = v * v * (3 - 2 * v);
    final top = _corner(i, j), bottom = _corner(i, j + 1);
    return (top + (_corner(i + 1, j) - top) * u) * (1 - v) +
        (bottom + (_corner(i + 1, j + 1) - bottom) * u) * v -
        0.5;
  }

  /// L'écart d'un bord à la hauteur [y], à la seconde [t] ; [stream] sépare les
  /// bords entre eux.
  double wave(double y, double t, double stream) =>
      1.5 * at(y / 30 - t * 0.45, t * 0.5 + stream) +
      0.7 * at(y / 13 + t * 0.6, t * 0.9 + stream + 50);
}

/// Où en est la naissance d'une ouverture : sa largeur et sa hauteur, 1 une fois
/// faite, et l'élan de ses éclats vers le dehors.
typedef PortalBirth = ({double width, double height, double burst});

/// Une image du portail toutes les 60 ms.
const int portalFrameMs = 60;

/// Quand naît l'ouverture du lieu suivant, puis celle de la finale, 1 s après.
const int portalNextBirthMs = 300;
const int portalFinaleBirthMs = 1300;

const PortalBirth portalBorn = (width: 1, height: 1, burst: 0);

/// La fente qui monte, tremble, puis le décor qui éclate, image par image.
const List<PortalBirth> _birth = [
  (width: 0.02, height: 0.25, burst: 0),
  (width: 0.02, height: 0.55, burst: 0),
  (width: 0.02, height: 0.8, burst: 0),
  (width: 0.02, height: 1, burst: 0),
  (width: 0.02, height: 1, burst: 0),
  (width: 0.02, height: 1, burst: 0),
  (width: 0.05, height: 1, burst: 0),
  (width: 0.03, height: 1, burst: 0),
  (width: 0.55, height: 1, burst: 1),
  (width: 1.12, height: 1, burst: 0.6),
  (width: 1.06, height: 1, burst: 0.3),
  (width: 0.96, height: 1, burst: 0.1),
  (width: 1.01, height: 1, burst: 0),
];

/// Quand les deux ouvertures sont faites.
final int portalReadyMs = portalFinaleBirthMs + _birth.length * portalFrameMs;

/// L'état d'une ouverture, [sinceMs] après le début de sa naissance ; nul avant.
PortalBirth? portalBirthAt(int sinceMs) {
  if (sinceMs < 0) return null;
  final step = sinceMs ~/ portalFrameMs;
  return step < _birth.length ? _birth[step] : portalBorn;
}

/// Le haut et le pied d'une ouverture, sa demi-largeur et l'amplitude de ses
/// bords.
const double portalTop = 26;
const double portalFoot = 192;
const double _halfWidth = 50;
const double _amplitude = 8;

/// Une rangée d'une ouverture : ses bords gauche et droit, à la hauteur [y].
typedef PortalRow = ({int y, double left, double right});

/// Les rangées, de haut en bas, de l'ouverture d'aspect [look] centrée en
/// [centerX], à la seconde [t]. [squeeze] la resserre autour de son centre,
/// 1 pour sa largeur entière.
List<PortalRow> portalRows(
  PortalLook look,
  PortalNoise noise, {
  required double centerX,
  required double t,
  required double stream,
  PortalBirth birth = portalBorn,
  double squeeze = 1,
}) {
  final (:width, :height, burst: _) = birth;
  const middle = portalTop + (portalFoot - portalTop) * 0.55;
  final top = portalTop - _amplitude * 1.2 * noise.at(t * 0.7, stream + 7);
  final foot = portalFoot + _amplitude * 0.8 * noise.at(t * 0.6, stream + 9);
  final spread = min(1.0, width);
  final rows = <PortalRow>[];
  for (var y = portalTop.toInt() - 6; y <= portalFoot + 6; y++) {
    final q = (middle + (y - middle) / max(0.01, height) - top) / (foot - top);
    if (q < 0 || q > 1) continue;
    double notch(List<double> edge) {
      final at = y / PortalLook.edgeStep;
      final i = at.floor();
      return 13 *
          (edge[i] + (edge[i + 1] - edge[i]) * (at - i)) *
          min(1, min(q * 5, (1 - q) * 7));
    }

    final reach = _halfWidth *
        min(1, pow(q / 0.34, 0.62)) *
        min(1, sqrt((1 - q) / 0.16));
    final sway = _amplitude * min(1, min(q * 6, (1 - q) * 8)) * spread;
    final crack = notch(look.crack) * (1 - spread);
    final left = crack +
        (notch(look.leftEdge) - reach + sway * noise.wave(y + 0.0, t, stream)) *
            width -
        0.6;
    final right = crack +
        (notch(look.rightEdge) +
                reach +
                sway * noise.wave(y + 0.0, t, stream + 300)) *
            width +
        0.6;
    rows.add((
      y: y,
      left: centerX + left * squeeze,
      right: centerX + right * squeeze,
    ));
  }
  return rows;
}

/// La lumière au sol : 62 rangées de décor sous le pied d'une ouverture.
const int portalGlowRows = 62;

/// Une tache de lumière au sol, sur la rangée [row], de [from] à [to] exclu,
/// depuis l'axe de l'ouverture, et sa force.
typedef PortalGlowRun = ({int row, int from, int to, double strength});

/// Les taches de la lumière au sol, en trois forces ; elles s'écartent et
/// s'éteignent en s'éloignant du pied.
List<PortalGlowRun> portalGlow(PortalNoise noise, {required double stream}) {
  double cloud(double x, double y) {
    var sum = 0.0, weight = 1.0, total = 0.0;
    for (var i = 0; i < 3; i++) {
      final zoom = 1 << i;
      sum += weight *
          (noise.at(x * zoom + 17 * i, y * zoom + stream + 5 * i) + 0.5);
      total += weight;
      weight /= 2;
    }
    return sum / total;
  }

  final runs = <PortalGlowRun>[];
  for (var y = 1; y < portalGlowRows; y++) {
    final q = y / portalGlowRows;
    final reach = 40 + 62 * q + 16 * noise.at(y / 2.2, stream + 40);
    final fade = pow(1 - q, 1.4);
    double strengthAt(int x) {
      if (x.abs() >= reach) return 0;
      final f = fade * (0.35 + 0.9 * cloud((x + 120) / 26, y / 2.4));
      return f > 0.62
          ? 0.59
          : f > 0.4
              ? 0.37
              : f > 0.2
                  ? 0.19
                  : 0;
    }

    var from = -120;
    var strength = strengthAt(from);
    for (var x = -119; x <= 120; x++) {
      final next = x == 120 ? -1.0 : strengthAt(x);
      if (next == strength) continue;
      if (strength > 0) {
        runs.add((row: y, from: from, to: x, strength: strength));
      }
      from = x;
      strength = next;
    }
  }
  return runs;
}

/// La place des deux ouvertures et de leurs plaques, pour un écran.
class PortalLayout {
  const PortalLayout._({
    required this.fit,
    required this.offset,
    required this.squeeze,
    required this.unit,
    required this.plaqueWidth,
    required this.plaqueOffset,
    required this.plaqueTop,
  });

  /// Le décor, posé comme celui du combat.
  final DecorFit fit;

  /// L'écart des ouvertures au milieu du décor, et ce qui les resserre, pour
  /// qu'elles tiennent dans une fenêtre plus haute que large.
  final double offset;
  final double squeeze;

  /// Un pixel de la maquette en 1920 × 1080, pour les plaques : jamais si petit
  /// que leurs lettres ne se lisent plus.
  final double unit;

  /// La largeur d'une plaque, l'écart de son axe au milieu de l'écran, et son
  /// haut tant qu'elle tient dessous.
  final double plaqueWidth;
  final double plaqueOffset;
  final double plaqueTop;

  static const double _offset = 115;
  static const double _roomForBoth = 360;
  static const double _leastUnit = 0.62;
  static const double _gap = 8;

  factory PortalLayout.of(Size screen, {required double devicePixelRatio}) {
    final fit = decorFitFor(screen: screen, devicePixelRatio: devicePixelRatio);
    final room = min(1.0, screen.width / fit.scale / _roomForBoth);
    final unit = max(_leastUnit, screen.height / 1080);
    final half = screen.width / 2;
    final width = min(460 * unit, half - 1.5 * _gap);
    return PortalLayout._(
      fit: fit,
      offset: _offset * room,
      squeeze: room,
      unit: unit,
      plaqueWidth: width,
      plaqueOffset: (_offset * room * fit.scale)
          .clamp((width + _gap) / 2, half - _gap - width / 2),
      plaqueTop: fit.top + 760 / 3 * fit.scale,
    );
  }

  /// L'axe de l'ouverture de gauche, ou de droite, dans le décor.
  double centerX({required bool right}) =>
      (decorWidth / 2 + (right ? offset : -offset)).roundToDouble();

  /// D'où l'ouverture grandit, à l'écran, quand le joueur y entre.
  Offset passageFrom({required bool right}) => Offset(
        fit.left + centerX(right: right) * fit.scale,
        fit.top + decorHeight * 0.3 * fit.scale,
      );
}
