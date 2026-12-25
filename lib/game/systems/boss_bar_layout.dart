import 'dart:math' as math;
import 'dart:ui';

import 'hud_layout.dart';
import 'ornament_layout.dart';

// La barre d'un boss en haut de l'écran, en règles pures (bestiaire, vague 10,
// A33, A34, B292, B309 ; `maquettes_boss.py:139-156`, option A) : en px réf de
// HUD, l'origine au milieu du bord haut de l'écran.

/// La barre à sa largeur entière, le haut de l'écran au-dessus d'elle, et la
/// largeur sous laquelle elle ne se raccourcit plus.
const Size bossBarSize = Size(600, 28);
const double bossBarTop = 28;
const double bossBarMinWidth = 320;

/// Le nom, au-dessus de la barre : le milieu de sa ligne et sa taille.
const double bossNameY = 14;
const double bossNameFontSize = 20;
const double bossNameStroke = 3;

/// Où finit la ligne du nom : le haut de l'écran qu'il prend, seul.
const double bossNameBottom = 32;

/// Les statuts, à gauche de la barre : leur ligne, l'écart du milieu du
/// dernier, celui que garde sa valeur, et le nombre montré avant le « +N »,
/// l'Armure comprise.
const double bossStatusY = 42;
const double bossStatusGap = 42;
const double bossStatusValueGap = 10;
const int bossStatusPlaces = 4;

/// Les pastilles, à droite de la barre : leur écart et leur bas.
const double bossPipsGap = 14;
const double bossPipsBottom = 58;

/// La pastille « +N », sous le bout gauche de la barre : son coin, depuis le
/// coin bas gauche de la barre.
const Offset bossMorePillOffset = Offset(-6, 4);

/// Ce que l'arc garde au-dessus de la tête d'un boss, sans pile (B292).
const double bossHeadClearance = 10;

/// L'écart entre la barre d'un boss et sa loi : la pointe d'un seuil de phase y
/// tient.
const double bossLawGap = 12;

/// Ce que l'arc garde au-dessus de la tête d'un boss qui porte une loi, en px
/// réf de plateau : la loi, sous la barre, ne couvre pas sa tête.
double bossLawStack({required double hudUnit, required double s}) =>
    (bossBarTop +
        bossBarSize.height +
        bossLawGap +
        lawHeight +
        lawGap -
        boardTopClearance) *
    hudUnit /
    s;

/// La mise en page de la barre d'un boss. Sur un écran étroit, la barre se
/// raccourcit de ce qui manque, des deux côtés pour rester centrée, jusqu'à
/// [bossBarMinWidth] ; au-delà, [scale] réduit le bloc entier. La place de
/// [bossStatusPlaces] statuts est toujours gardée, si bien que la barre ne
/// change pas de largeur quand un statut vient ou part.
class BossBarLayout implements CrestLayout {
  @override
  final Rect bar;

  /// La taille du bloc, 1 tant que la barre raccourcie tient.
  final double scale;

  final double _pipsWidth;

  const BossBarLayout._(this.bar, this.scale, this._pipsWidth);

  /// [leftRoom] et [rightRoom] : la place libre de part et d'autre du milieu
  /// de l'écran, entre le libellé de l'acte et les icônes ; [valueWidths] et
  /// [countPips] sont ceux de [pips].
  factory BossBarLayout.of({
    required double leftRoom,
    required double rightRoom,
    List<double> valueWidths = const [],
    Set<int> countPips = const {},
  }) {
    const left = bossStatusGap + statusPitch * (bossStatusPlaces - 0.5);
    final rects = pipRects(
      valueWidths: valueWidths,
      countPips: countPips,
      bottom: bossPipsBottom,
    );
    final pipsWidth = rects.isEmpty ? 0.0 : rects.last.right - rects.first.left;
    final right = bossPipsGap + pipsWidth;

    final half = math.min(leftRoom - left, rightRoom - right).clamp(
          bossBarMinWidth / 2,
          bossBarSize.width / 2,
        );
    final scale = [
      1.0,
      leftRoom / (half + left),
      rightRoom / (half + right),
    ].reduce(math.min);
    return BossBarLayout._(
      Rect.fromLTWH(-half, bossBarTop, 2 * half, bossBarSize.height),
      scale,
      pipsWidth,
    );
  }

  /// Les pastilles, de gauche à droite depuis le bout droit de la barre.
  @override
  List<Rect> pips(List<double> valueWidths, Set<int> countPips) => pipRects(
        valueWidths: valueWidths,
        countPips: countPips,
        bottom: bossPipsBottom,
        centerX: bar.right + bossPipsGap + _pipsWidth / 2,
      );

  /// Sous la barre, en son milieu.
  @override
  Rect law(double textWidth) => lawRect(textWidth, top: bar.bottom + bossLawGap);

  /// Les statuts, de droite à gauche depuis le bout gauche de la barre : le
  /// dernier est le plus près d'elle.
  @override
  List<Offset> iconCenters(int count) => [
        for (var i = 0; i < count; i++)
          Offset(
            bar.left - bossStatusGap - statusPitch * (count - 1 - i),
            bossStatusY,
          ),
      ];

  @override
  double? get statusValueRight => bar.left - bossStatusValueGap;

  @override
  Rect get morePill => (bar.bottomLeft + bossMorePillOffset) & morePillSize;

  /// Les marques des soutiens, à la suite des pastilles.
  @override
  Rect supportMark(int index) {
    const outer = supportMarkRadius + barMedallionInk;
    return Rect.fromCircle(
      center: Offset(
        bar.right +
            bossPipsGap +
            _pipsWidth +
            championCrownGap +
            index * (2 * outer + supportMarkGap),
        bar.center.dy,
      ),
      radius: outer,
    );
  }

  /// Le panneau, sous la barre, contre la pastille « +N » qu'il déroule.
  @override
  Rect drawer(int hiddenCount) => Rect.fromLTWH(
        morePill.left,
        morePill.bottom,
        statusPitch * hiddenCount + drawerPadding,
        drawerHeight,
      );

  @override
  List<Offset> drawerIconCenters(int hiddenCount) {
    final panel = drawer(hiddenCount);
    return [
      for (var i = 0; i < hiddenCount; i++)
        Offset(
          panel.center.dx + (i - (hiddenCount - 1) / 2) * statusPitch,
          panel.top + drawerIconBelowTop,
        ),
    ];
  }
}
