import 'dart:math' as math;
import 'dart:ui';

import 'status_readout.dart';

// La mise en page des ornements d'une entité, en règles pures : des points en
// entrée, des rectangles en sortie, en px réf absolus (spec P-05 vague 3 bis,
// §5.6, §5.7, §6.2, §6.5). La partie 2 les porte à l'écran.

/// La barre d'un ennemi : sa taille et la hauteur de son haut au-dessus de la
/// couronne.
const Size enemyBarSize = Size(176, 26);
const double enemyBarTopAboveCrown = 86;

/// La ligne des statuts, au-dessus de la couronne, et le pas de ses icônes.
const double statusRowAboveCrown = 38;
const double statusPitch = 46;

/// Les pastilles d'intention : hauteur, écart, et distance au-dessus de la
/// marque du tier.
const double pipHeight = 33;
const double pipGap = 6;
const double pipsAboveMark = 4;

/// Une pastille d'intention, d'après la maquette à ×1,5
/// (`maquette_interfaces.py:76-86`) : sa largeur hors texte, son rayon, la
/// place de son icône et de sa valeur depuis son bord gauche, leurs tailles.
const double pipBaseWidth = 57;
const double pipRadius = 10;
const double pipIconX = 22.5;
const double pipValueX = 40.5;
const double pipFontSize = 22;
const double pipIconSize = 22;

/// La marge de chaque côté du texte de la pastille de compte « +N », qui n'a
/// pas d'icône (B267).
const double pipCountPadX = 10;

/// Les pastilles d'une intention, côte à côte à [pipGap], centrées sur
/// [centerX], leur bas en [bottom] : une par largeur de texte de
/// [valueWidths]. Les pastilles de [countPips], sans icône, ne prennent que
/// leur texte et sa marge ([pipCountPadX]).
List<Rect> pipRects({
  required List<double> valueWidths,
  required double bottom,
  double centerX = 0,
  Set<int> countPips = const {},
}) {
  final widths = [
    for (final (i, width) in valueWidths.indexed)
      countPips.contains(i) ? 2 * pipCountPadX + width : pipBaseWidth + width,
  ];
  if (widths.isEmpty) return const [];
  final total =
      widths.reduce((a, b) => a + b) + pipGap * (widths.length - 1);
  var left = centerX - total / 2;
  final rects = <Rect>[];
  for (final width in widths) {
    rects.add(Rect.fromLTWH(left, bottom - pipHeight, width, pipHeight));
    left += width + pipGap;
  }
  return rects;
}

/// La loi d'un ennemi (biomes, vague 4, F25), écrite dans sa pile : la hauteur
/// de son cadre, l'écart avec ce qui la précède, la marge de chaque côté de son
/// texte et la taille de celui-ci.
const double lawHeight = 30;
const double lawGap = 6;
const double lawPadX = 14;
const double lawFontSize = 20;

/// Ce que la loi ajoute à la hauteur d'une pile.
const double lawRoom = lawGap + lawHeight;

/// Le cadre d'une loi dont le texte est large de [textWidth], centré sur
/// [centerX], son haut en [top].
Rect lawRect(double textWidth, {required double top, double centerX = 0}) =>
    Rect.fromLTWH(
      centerX - textWidth / 2 - lawPadX,
      top,
      textWidth + 2 * lawPadX,
      lawHeight,
    );

/// Les px réf d'un pixel de la marque du tier.
const double markPixelScale = 2;

/// La pastille « +N » des statuts, et sa place par rapport à la troisième
/// icône : son bord gauche à [morePillOffset] `.dx` de son centre, son milieu
/// [morePillOffset] `.dy` sous la ligne.
const Size morePillSize = Size(38, 22);
const double morePillRadius = 11;
const Offset morePillOffset = Offset(26, 22);

/// Le panneau des statuts cachés : son haut sous la ligne, sa hauteur, et la
/// marge ajoutée à 46 px par icône.
const double drawerBelowRow = 36;
const double drawerHeight = 46;
const double drawerPadding = 16;

/// La hauteur du centre des icônes du panneau sous son haut.
const double drawerIconBelowTop = 22;

/// Le nombre de statuts montrés avant le « +N ».
const int shownStatusCount = 3;

/// La marque du champion sur sa pile (spec P-05 vague 7, B5, B18 ;
/// `maquettes_champion.py:50-56`) : la couronne, son côté, la distance de
/// son centre au bord gauche de la barre et son gonflement à l'arrêt de la
/// roulette ; la largeur des deux liserés de l'anneau d'or.
const double championCrownSize = 26;
const double championCrownGap = 22;
const double championCrownPulse = 0.4;
const double championRingWidth = 2;

/// Un médaillon posé à droite d'une barre, à mi-hauteur : la largeur de son
/// anneau et celle du cerne d'encre autour de lui.
const double barMedallionRing = 3;
const double barMedallionInk = 2;

/// La marque du soutien sur sa cible (spec P-05 vague 8, A19, B240 ;
/// `maquettes_lot8.py:99-113`) : le rayon du médaillon, la taille de son
/// icône, et l'écart entre deux médaillons qui se suivent vers la droite.
const double supportMarkRadius = 15;
const double supportMarkIconSize = 20;
const double supportMarkGap = 2;

/// Le compte à rebours de la marque du héros (bestiaire, vague 9, A30, B277 ;
/// `maquettes_tier5.py:163-170`) : le rayon du médaillon, la distance de son
/// centre au bord droit de la barre, la taille de son nombre.
const double countdownRadius = 18;
const double countdownGap = 24;
const double countdownFontSize = 20;

/// L'or de la marque — anneau et aura — et le liseré sombre de l'anneau
/// (`maquettes_champion.py:19-20`).
const Color championGold = Color(0xFFFFC440);
const Color championGoldDark = Color(0xFF7A4E10);

/// Les places des ornements d'un ennemi, en px réf du calque qui les porte :
/// sa pile, ou la barre d'un boss en haut de l'écran (`BossBarLayout`).
abstract interface class CrestLayout {
  Rect get bar;

  /// Les pastilles d'une intention, une par largeur de texte de
  /// [valueWidths] ; celles de [countPips] n'ont pas d'icône.
  List<Rect> pips(List<double> valueWidths, Set<int> countPips);

  /// Le cadre de la loi, pour un texte large de [textWidth].
  Rect law(double textWidth);

  /// Les centres de [count] icônes de statut.
  List<Offset> iconCenters(int count);

  /// Le bord droit que le texte d'un statut ne passe pas, nul si rien ne le
  /// borne.
  double? get statusValueRight;

  /// La pastille « +N » des statuts cachés.
  Rect get morePill;

  /// La marque [index] d'un soutien qui vise l'ennemi, cerne compris.
  Rect supportMark(int index);

  /// Le panneau des [hiddenCount] statuts cachés.
  Rect drawer(int hiddenCount);

  /// Les centres des icônes du panneau.
  List<Offset> drawerIconCenters(int hiddenCount);
}

/// La pile au-dessus d'un ennemi, de bas en haut : la ligne des statuts, la
/// barre, la marque du tier, les pastilles (§5.6).
class EnemyStackLayout implements CrestLayout {
  @override
  final Rect bar;
  final Rect mark;
  final double pipsBottom;
  final double pipsTop;
  final double statusRowY;
  final double _centerX;
  final double _crownY;

  const EnemyStackLayout._({
    required this.bar,
    required this.mark,
    required this.pipsBottom,
    required this.pipsTop,
    required this.statusRowY,
    required double centerX,
    required double crownY,
  })  : _centerX = centerX,
        _crownY = crownY;

  /// La pile d'un ennemi dont la couronne est [crown] ; [markPixels] est la
  /// taille en pixels de cadre de la marque de son tier.
  factory EnemyStackLayout.of({required Offset crown, required Size markPixels}) {
    final bar = Rect.fromLTWH(
      crown.dx - enemyBarSize.width / 2,
      crown.dy - enemyBarTopAboveCrown,
      enemyBarSize.width,
      enemyBarSize.height,
    );
    final markWidth = markPixels.width * markPixelScale;
    final markHeight = markPixels.height * markPixelScale;
    final mark = Rect.fromLTWH(
      crown.dx - markWidth / 2,
      bar.top - markHeight,
      markWidth,
      markHeight,
    );
    final pipsBottom = mark.top - pipsAboveMark;
    return EnemyStackLayout._(
      bar: bar,
      mark: mark,
      pipsBottom: pipsBottom,
      pipsTop: pipsBottom - pipHeight,
      statusRowY: crown.dy - statusRowAboveCrown,
      centerX: crown.dx,
      crownY: crown.dy,
    );
  }

  @override
  List<Rect> pips(List<double> valueWidths, Set<int> countPips) => pipRects(
        valueWidths: valueWidths,
        countPips: countPips,
        bottom: pipsBottom,
        centerX: _centerX,
      );

  /// Au sommet de la pile, sur les pastilles.
  @override
  Rect law(double textWidth) =>
      lawRect(textWidth, top: pipsTop - lawRoom, centerX: _centerX);

  /// La hauteur de la pile, de la couronne au haut des pastilles : ce que lit
  /// l'arc.
  double get stack => _crownY - pipsTop;

  /// La hauteur de la pile pour une marque de [markPixels], sans couronne :
  /// l'arc la lit avant que l'ennemi ne soit posé.
  static double stackFor(Size markPixels) =>
      EnemyStackLayout.of(crown: Offset.zero, markPixels: markPixels).stack;

  /// La couronne du champion : à gauche de la barre, à sa hauteur, hors de
  /// la pile qu'elle ne décale pas ; [pulse], de 0 à 1, la gonfle sur place.
  Rect championCrown({double pulse = 0}) {
    final side = championCrownSize * (1 + championCrownPulse * pulse);
    return Rect.fromCenter(
      center: Offset(bar.left - championCrownGap, bar.center.dy),
      width: side,
      height: side,
    );
  }

  /// La marque [index] d'un soutien qui vise l'ennemi, cerne compris : le
  /// symétrique de la couronne, à droite de la barre, à sa hauteur, la
  /// première à [championCrownGap] de son bord droit, les suivantes vers la
  /// droite (A19).
  @override
  Rect supportMark(int index) {
    const outer = supportMarkRadius + barMedallionInk;
    return Rect.fromCircle(
      center: Offset(
        bar.right + championCrownGap + index * (2 * outer + supportMarkGap),
        bar.center.dy,
      ),
      radius: outer,
    );
  }

  /// L'anneau d'or de la barre : le liseré d'or contre elle, le sombre
  /// autour, chacun le tracé de [championRingWidth] centré sur ce rectangle.
  Rect get championRingGold => bar.inflate(championRingWidth / 2);
  Rect get championRingDark => bar.inflate(championRingWidth * 1.5);

  /// Les centres de [count] icônes de statut, au pas de [statusPitch], centrés.
  @override
  List<Offset> iconCenters(int count) => _centered(count, statusRowY);

  @override
  double? get statusValueRight => null;

  /// La pastille « +N » : à droite de la troisième icône, plus bas que la ligne.
  @override
  Rect get morePill {
    final third = iconCenters(shownStatusCount).last;
    return Rect.fromLTWH(
      third.dx + morePillOffset.dx,
      statusRowY + morePillOffset.dy - morePillSize.height / 2,
      morePillSize.width,
      morePillSize.height,
    );
  }

  /// Le panneau des [hiddenCount] statuts cachés, centré sur les pieds (D6).
  @override
  Rect drawer(int hiddenCount) {
    final width = statusPitch * hiddenCount + drawerPadding;
    return Rect.fromLTWH(
      _centerX - width / 2,
      statusRowY + drawerBelowRow,
      width,
      drawerHeight,
    );
  }

  /// Les centres des icônes du panneau, au pas de [statusPitch], centrés,
  /// [drawerIconBelowTop] sous son haut.
  @override
  List<Offset> drawerIconCenters(int hiddenCount) =>
      _centered(hiddenCount, drawer(hiddenCount).top + drawerIconBelowTop);

  List<Offset> _centered(int count, double y) => [
        for (var i = 0; i < count; i++)
          Offset(_centerX + (i - (count - 1) / 2) * statusPitch, y),
      ];
}

/// Les statuts à montrer : les [traits] en tête, tous montrés et jamais sous
/// « +N » (B103, B136), puis l'icône de [phase], de même (B196) ; puis les
/// altérations (`right`) et les bonus (`left`), pour les places qu'ils
/// laissent sur [places] ; le reste est caché. [armor], que seul un boss
/// porte, prend la dernière place et n'est jamais cachée (bestiaire, vague 10,
/// A33). Les entrées passent telles quelles (§5.7).
({List<StatusReadout> shown, List<StatusReadout> hidden}) statusIcons(
  ({List<StatusReadout> left, List<StatusReadout> right}) readout, {
  List<StatusReadout> traits = const [],
  StatusReadout? phase,
  StatusReadout? armor,
  int places = shownStatusCount,
}) {
  final always = [...traits, ?phase];
  final all = [...readout.right, ...readout.left];
  final room = math.max(
    0,
    places - always.length - (armor == null ? 0 : 1),
  );
  return (
    shown: [...always, ...all.take(room), ?armor],
    hidden: all.skip(room).toList(),
  );
}

/// La barre du héros, sa taille et son haut au-dessus de la couronne.
const Size heroBarSize = Size(220, 24);
const double heroBarTopAboveCrown = 40;

/// L'origine de la paire Puissance / armure, depuis les pieds et la
/// couronne : son `dx` est le bord gauche de la Puissance, son `dy` le milieu
/// vertical des deux nombres.
const Offset heroStatPairOffset = Offset(-62, -62);

/// Le haut de la pile du héros au-dessus de sa couronne, d'où partent ses
/// textes flottants : la paire, centrée à 62 et haute de 24 (D18).
const double heroStackAboveCrown = 74;

/// Les languettes du héros : leur taille, leur retrait à gauche et leur écart à
/// droite de la silhouette, leur départ sous la couronne et leur pas.
const Size heroTabSize = Size(36, 46);
const double heroTabLeftInset = 44;
const double heroTabRightGap = 8;
const double heroTabsBelowCrown = 70;
const double heroTabPitch = 52;

/// Les médaillons : leur rayon, leur écart à la silhouette, leur hauteur
/// au-dessus des pieds et le pas de leur pile.
const double medallionRadius = 40;
const double medallionSideGap = 110;
const double medallionAboveFeet = 120;
const double medallionStackPitch = 100;

/// Les ornements du héros, autour de sa silhouette au repos (§5.6, §6.2, §6.5).
class HeroOrnamentLayout {
  final Rect bar;

  /// Le bord gauche de la Puissance, le milieu vertical des deux nombres.
  final Offset statPairOrigin;
  final Offset _feet;
  final Offset _crown;
  final Rect _silhouette;

  const HeroOrnamentLayout._({
    required this.bar,
    required this.statPairOrigin,
    required Offset feet,
    required Offset crown,
    required Rect silhouette,
  })  : _feet = feet,
        _crown = crown,
        _silhouette = silhouette;

  factory HeroOrnamentLayout.of({
    required Offset feet,
    required Offset crown,
    required Rect silhouette,
  }) {
    return HeroOrnamentLayout._(
      bar: Rect.fromLTWH(
        feet.dx - heroBarSize.width / 2,
        crown.dy - heroBarTopAboveCrown,
        heroBarSize.width,
        heroBarSize.height,
      ),
      statPairOrigin: Offset(
        feet.dx + heroStatPairOffset.dx,
        crown.dy + heroStatPairOffset.dy,
      ),
      feet: feet,
      crown: crown,
      silhouette: silhouette,
    );
  }

  /// Le compte à rebours de la marque la plus proche, cerne compris : à
  /// droite de la barre, à sa hauteur (A30).
  Rect get countdown => Rect.fromCircle(
        center: Offset(bar.right + countdownGap, bar.center.dy),
        radius: countdownRadius + barMedallionInk,
      );

  /// La languette [index] d'un côté, contre le flanc de la silhouette.
  Rect tabSlot(StatusSide side, int index) {
    final x = side == StatusSide.left
        ? _silhouette.left - heroTabLeftInset
        : _silhouette.right + heroTabRightGap;
    return Rect.fromLTWH(
      x,
      _crown.dy + heroTabsBelowCrown + heroTabPitch * index,
      heroTabSize.width,
      heroTabSize.height,
    );
  }

  /// La pastille « +N » : celle des ennemis, centrée sur la colonne des
  /// languettes, à la quatrième place (D5).
  Rect morePill(StatusSide side) {
    final column = tabSlot(side, 0).center.dx;
    return Rect.fromLTWH(
      column - morePillSize.width / 2,
      tabSlot(side, shownStatusCount).top,
      morePillSize.width,
      morePillSize.height,
    );
  }

  /// Le médaillon [index] : à gauche s'il est pair, à droite sinon, puis en
  /// remontant de [medallionStackPitch] toutes les deux places.
  Offset medallionCenter(int index) {
    final x = index.isEven
        ? _silhouette.left - medallionSideGap
        : _silhouette.right + medallionSideGap;
    return Offset(
      x,
      _feet.dy - medallionAboveFeet - medallionStackPitch * (index ~/ 2),
    );
  }
}
