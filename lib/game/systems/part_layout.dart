import 'dart:math';
import 'dart:ui';

import 'boss_bar_layout.dart';
import 'hud_layout.dart';
import 'ornament_layout.dart';
import 'slim_stack_layout.dart';

// Les piles des membres d'un ennemi fait de parties (biomes, vague 4, F24), en
// règles pures.

/// L'écart entre deux piles voisines, en px réf de HUD, et la part de la
/// largeur de l'écran que leur rangée peut prendre.
const double _partStackGap = 0.5 * hudCqw;
const double _rowShare = 0.98;

/// La pile au-dessus d'un membre, de bas en haut : sa barre, son intention
/// suivie des marques des soutiens qui le visent, ses statuts. Tout y tient
/// dans une colonne : rien à côté de la barre, où est la pile du voisin.
class PartLayout extends SlimStackLayout {
  /// [marks] soutiens le visent ; [valueWidths] et [countPips] sont ceux de
  /// [pips].
  PartLayout({
    List<double> valueWidths = const [],
    Set<int> countPips = const {},
    int marks = 0,
  })  : _pipsWidth = _widthOf(valueWidths, countPips),
        _marksWidth =
            marks == 0 ? 0 : marks * _markPitch - supportMarkGap;

  final double _pipsWidth;
  final double _marksWidth;

  static const double _markRadius = supportMarkRadius + barMedallionInk;
  static const double _markPitch = 2 * _markRadius + supportMarkGap;

  static double _widthOf(List<double> valueWidths, Set<int> countPips) {
    final rects =
        pipRects(valueWidths: valueWidths, countPips: countPips, bottom: 0);
    return rects.isEmpty ? 0 : rects.last.right - rects.first.left;
  }

  /// La hauteur de la pile entière, de la couronne au haut de ses statuts.
  static final double reservedHeight =
      SlimStackLayout.rowGap + statusPitch - _top;

  /// La ligne des pastilles, sur la barre.
  static final double _pipsBottom = -SlimStackLayout.aboveCrown -
      SlimStackLayout.barSize.height -
      SlimStackLayout.rowGap;
  static final double _top = _pipsBottom - pipHeight;

  @override
  double get top => _top;

  double get _markGap => _pipsWidth > 0 && _marksWidth > 0 ? pipGap : 0;

  /// Le bord gauche des pastilles et de leurs marques, centrées ensemble.
  double get _rowLeft => -(_pipsWidth + _markGap + _marksWidth) / 2;

  @override
  List<Rect> pips(List<double> valueWidths, Set<int> countPips) => pipRects(
        valueWidths: valueWidths,
        countPips: countPips,
        bottom: _pipsBottom,
        centerX: _rowLeft + _pipsWidth / 2,
      );

  @override
  Rect supportMark(int index) => Rect.fromCircle(
        center: Offset(
          _rowLeft + _pipsWidth + _markGap + _markRadius + index * _markPitch,
          _pipsBottom - pipHeight / 2,
        ),
        radius: _markRadius,
      );

  /// Remontée, pour ne pas toucher la ligne des pastilles.
  @override
  Rect get morePill => super.morePill.translate(0, -SlimStackLayout.rowGap);

  /// Sous la pile : au-dessus, il sortirait de l'écran.
  @override
  double get drawerTop => 0;
}

/// Ce que l'arc garde au-dessus du plus haut membre, en px réf de plateau : la
/// pile entière, avec sa loi si un membre en porte une ([law]), sous le nom,
/// seul en haut de l'écran.
double partsArcStack({
  required double hudUnit,
  required double s,
  bool law = false,
}) =>
    (PartLayout.reservedHeight +
        (law ? lawRoom : 0) +
        bossNameBottom -
        boardTopClearance) *
    hudUnit /
    s;

/// Où se posent les piles de membres dont les têtes finissent en [crowns], à
/// l'écran : chaque pile, que [stacks] mesure autour de sa couronne en px réf de
/// HUD, a sa colonne. Elle reste sur sa tête ; trop proches, deux piles
/// s'écartent d'autant l'une que l'autre, au plus près de leurs têtes. Aucune ne
/// sort d'un écran large de [screenWidth], ni ne passe [top] ; sur un écran trop
/// étroit, toutes se réduisent. Rend leurs couronnes et `unit`, un px réf à
/// l'écran.
({List<Offset> origins, double unit}) placePartStacks({
  required List<Offset> crowns,
  required List<Rect> stacks,
  required double u,
  required double screenWidth,
  required double top,
}) {
  if (crowns.isEmpty) return (origins: const [], unit: u);
  final row = stacks.fold<double>(0, (sum, stack) => sum + stack.width) +
      _partStackGap * (stacks.length - 1);
  final unit = u * min(1, screenWidth * _rowShare / (row * u));

  final order = [for (var i = 0; i < crowns.length; i++) i]
    ..sort((a, b) {
      final byX = crowns[a].dx.compareTo(crowns[b].dx);
      return byX != 0 ? byX : a.compareTo(b);
    });

  // La place de chaque pile si toutes se touchent, la première en 0.
  final packed = <double>[0];
  for (var k = 1; k < order.length; k++) {
    packed.add(packed.last +
        (stacks[order[k - 1]].right + _partStackGap - stacks[order[k]].left) *
            unit);
  }

  // Les écarts à cette rangée serrée ne décroissent pas de gauche à droite : un
  // groupe qui se gêne prend la moyenne de ce que ses têtes demandent.
  final groups = <({double sum, int count})>[];
  for (final (k, i) in order.indexed) {
    var group = (sum: crowns[i].dx - packed[k], count: 1);
    while (groups.isNotEmpty &&
        groups.last.sum / groups.last.count > group.sum / group.count) {
      final last = groups.removeLast();
      group = (sum: last.sum + group.sum, count: last.count + group.count);
    }
    groups.add(group);
  }

  final low = -stacks[order.first].left * unit;
  final high =
      screenWidth - stacks[order.last].right * unit - packed.last;
  final origins = List<Offset>.filled(crowns.length, Offset.zero);
  var k = 0;
  for (final (:sum, :count) in groups) {
    final shift = max(low, min(high, sum / count));
    for (var member = 0; member < count; member++, k++) {
      final i = order[k];
      origins[i] = Offset(
        shift + packed[k],
        max(crowns[i].dy, top - stacks[i].top * unit),
      );
    }
  }
  return (origins: origins, unit: unit);
}

/// Où un membre tient au corps : le milieu de ce que leurs boîtes [part] et
/// [body] ont en commun, ou celui du membre si elles ne se touchent pas.
Offset neckOf(Rect part, {required Rect body}) =>
    part.overlaps(body) ? part.intersect(body).center : part.center;
