import 'dart:math';
import 'dart:ui';

import '../../models/contract_ledger.dart';

// La géométrie des Contrats suspendus près de leur porteur (biomes, vague 4,
// F29, M82), en règles pures. Une feuille se mesure en pixels de son image, un
// par px réf de HUD, comme la maquette.

/// L'image d'une feuille ; l'axe de sa feuille de devant, du bord gauche ; sa
/// part opaque.
const Size contractSheetSize = Size(116, 164);
const double contractSheetAxis = 53;
const Rect contractSheetBox = Rect.fromLTRB(2, 10, 104, 150);

/// Les feuilles de derrière d'une sorte qui revient, de la plus proche à la plus
/// lointaine : leur décalage, qui n'atteint pas la sorte voisine.
const List<Offset> contractSheetsBehind = [Offset(7, -5), Offset(9, -9)];

/// Le haut de l'écran au-dessus des images, le pas d'une feuille à la suivante,
/// et ce dont une sur deux descend.
const double _top = 128;
const double _pitch = 112;
const double _stagger = 14;

/// Ce que la première feuille garde avec l'axe du porteur, et ce que garde le
/// total écrit dessous, en px réf de plateau.
const double _sheetGap = 147;
const double _totalGap = 90;

/// La ligne du total.
const double _totalY = 316;

const double _screenMargin = 8;

/// Le rouleau de la carte d'un Contrat, depuis le milieu de la carte, en unités
/// de carte.
const Rect contractCardRoll = Rect.fromLTRB(-76, -98, 76, -72);

/// Les Contrats signés, posés de part et d'autre de leur porteur : ceux du héros
/// à gauche, les siens à droite.
class ContractSheetsLayout {
  /// L'axe du porteur, à l'écran.
  final double bearerX;

  /// Un px réf d'une feuille, à l'écran.
  final double unit;

  final double _s;

  const ContractSheetsLayout._(this.bearerX, this.unit, this._s);

  /// Autour d'un porteur en [bearerX] qui tend [kinds] sortes de Contrats, à
  /// l'unité [s] du plateau ; les feuilles sont à l'unité [hudUnit], réduites
  /// si toutes ne tenaient pas sur un écran large de [screenWidth].
  factory ContractSheetsLayout.of({
    required double bearerX,
    required double s,
    required double hudUnit,
    required double screenWidth,
    required int kinds,
  }) {
    final room = min(bearerX, screenWidth - bearerX) -
        _sheetGap * s -
        _screenMargin * hudUnit;
    final reach = contractSheetBox.width +
        contractSheetsBehind.last.dx +
        _pitch * (kinds - 1);
    return ContractSheetsLayout._(bearerX, min(hudUnit, room / reach), s);
  }

  static double _side(ContractParty party) => switch (party) {
        ContractParty.hero => -1,
        ContractParty.bearer => 1,
      };

  /// L'axe de la feuille de devant de la sorte [rank], la première au plus près
  /// du porteur, au haut de son image.
  Offset axis(ContractParty party, int rank) => Offset(
        bearerX +
            _side(party) *
                (_sheetGap * _s +
                    (contractSheetBox.width / 2 + _pitch * rank) * unit),
        (_top + (rank.isOdd ? _stagger : 0)) * unit,
      );

  /// Ce que couvre la sorte [rank], feuilles de derrière comprises.
  Rect sheet(ContractParty party, int rank) {
    final origin = axis(party, rank) - Offset(contractSheetAxis * unit, 0);
    final behind = contractSheetsBehind.last;
    return Rect.fromLTRB(
      origin.dx + contractSheetBox.left * unit,
      origin.dy + (contractSheetBox.top + behind.dy) * unit,
      origin.dx + (contractSheetBox.right + behind.dx) * unit,
      origin.dy + contractSheetBox.bottom * unit,
    );
  }

  /// Le milieu du total de [groups] sortes, long de [width] px réf : sous leur
  /// milieu, sans toucher le porteur.
  Offset total(ContractParty party, int groups, double width) {
    final middle = (axis(party, 0).dx + axis(party, groups - 1).dx) / 2;
    final nearest = bearerX + _side(party) * (_totalGap * _s + width / 2 * unit);
    return Offset(
      switch (party) {
        ContractParty.hero => min(middle, nearest),
        ContractParty.bearer => max(middle, nearest),
      },
      _totalY * unit,
    );
  }

  /// Où le parchemin d'une carte devient la feuille de la sorte [rank] : son
  /// milieu, et sa taille, celle du rouleau de la feuille.
  ({Offset center, double scale}) landing(ContractParty party, int rank) {
    final scale = contractSheetBox.width * unit / contractCardRoll.width;
    return (
      center: axis(party, rank) +
          Offset(
            0,
            contractSheetBox.top * unit - contractCardRoll.top * scale,
          ),
      scale: scale,
    );
  }
}

/// Le nom d'un Contrat sur sa carte : ce qui précède son dernier mot, en petit,
/// puis ce mot, en grand.
(String, String) contractTitle(String name) {
  final cut = name.lastIndexOf(' ');
  return cut < 0
      ? ('', name)
      : (name.substring(0, cut), name.substring(cut + 1));
}
