import 'dart:math';
import 'dart:ui';

/// L'ellipse de l'arc, en px réf (spec P-05 vague 3 bis, §5.3) : centre,
/// demi-axes, l'écart minimal entre deux silhouettes, la demi-bande la plus
/// large (190 à 1730 en 16:9).
const double arcCenterX = 960;
const double arcCenterY = 830;
const double arcRadiusX = 760;
const double arcRadiusY = 300;
const double arcGap = 24;
const double arcMaxHalfBand = 770;

/// Les passes de la réduction par la hauteur en côte à côte (spec §5.3,
/// étape 4) : la suite des k décroît et converge. La borne peut être
/// atteinte (0,4 à 1,2 % des cas en côte à côte, au balayage) : le haut
/// des pastilles reste alors au plus 0,01 px réf au-dessus de la garde
/// sous 450 de hauteur, 1,5 px réf à 600, rarement.
const int _arcMaxHeightPasses = 20;

/// Une entité à placer : ses étendues de part et d'autre des pieds et sa
/// hauteur, en pixels d'art ; la hauteur de sa pile d'ornements, en px réf ;
/// sa taille, ×1 sauf le champion grandi (spec P-05 vague 7, B17), qui
/// grandit sa créature et son emprise sur l'arc, jamais sa pile.
class ArcEntity {
  final double left;
  final double right;
  final double height;
  final double stack;
  final double scale;

  const ArcEntity({
    required this.left,
    required this.right,
    required this.height,
    required this.stack,
    this.scale = 1,
  });

  /// Les étendues et la hauteur à sa taille.
  double get shownLeft => left * scale;
  double get shownRight => right * scale;
  double get shownHeight => height * scale;
}

enum ArcMode { arc, sideBySide }

/// Les pieds de chaque entité en px réf, le facteur commun et le mode.
class ArcPlacement {
  final List<Offset> feet;
  final double k;
  final ArcMode mode;

  const ArcPlacement(this.feet, this.k, this.mode);
}

/// La demi-bande ouverte aux ennemis : 770, bornée à l'écran.
double arcBandHalfWidth(double screenWidth, double s) =>
    min(arcMaxHalfBand, screenWidth / (2 * s));

ArcPlacement placeOnArc(
  List<ArcEntity> entities, {
  required double bandHalfWidth,
  required double guard,
}) {
  final n = entities.length;
  if (n == 0) return const ArcPlacement([], 1, ArcMode.arc);
  final low = arcCenterX - bandHalfWidth;
  final high = arcCenterX + bandHalfWidth;

  // 1 et 2. Les places de l'arc, resserrées degré par degré tant qu'un bord
  // déborde. Quand deux voisines se touchent, l'arc garde ses bords et ses
  // écarts s'ajustent (B184, qui amende B104) : les deux places extrêmes
  // restent celles du pas en cours, chaque paire reçoit l'écart que ses
  // silhouettes demandent plus [arcGap], et la place restante se partage à
  // parts égales entre les paires ; les pieds restent sur l'ellipse. Le côte
  // à côte ne vient que si même l'arc ajusté ne tient plus.
  List<Offset>? feet;
  for (var step = n <= 5 ? 32.0 : 128 / (n - 1); step >= 12; step -= 1) {
    final angles = [
      for (var i = 0; i < n; i++) (i - (n - 1) / 2) * step * pi / 180,
    ];
    final xs = [for (final a in angles) arcCenterX + arcRadiusX * sin(a)];
    final needs = [
      for (var i = 0; i < n - 1; i++)
        entities[i].shownRight + entities[i + 1].shownLeft + arcGap,
    ];
    var places = xs;
    var touching = false;
    for (var i = 0; i < n - 1; i++) {
      if (xs[i + 1] - xs[i] < needs[i]) touching = true;
    }
    if (touching) {
      final slack = (xs.last - xs.first - needs.fold<double>(0, (a, b) => a + b)) /
          (n - 1);
      if (slack < 0) break;
      places = [xs.first];
      for (var i = 0; i < n - 1; i++) {
        places.add(places.last + needs[i] + slack);
      }
    }
    if (places.first - entities.first.shownLeft >= low &&
        places.last + entities.last.shownRight <= high) {
      feet = touching
          ? [for (final x in places) _footOnEllipse(x)]
          : [
              for (var i = 0; i < n; i++)
                Offset(xs[i], arcCenterY - arcRadiusY * cos(angles[i])),
            ];
      break;
    }
  }

  // 3. Côte à côte, réduits si le groupe ne tient pas dans la bande.
  final mode = feet == null ? ArcMode.sideBySide : ArcMode.arc;
  var k = 1.0;
  if (mode == ArcMode.sideBySide) {
    final widths = entities.fold<double>(
      0,
      (sum, e) => sum + e.shownLeft + e.shownRight,
    );
    final room = 2 * bandHalfWidth - arcGap * (n - 1);
    if (widths > room) k = room / widths;
  }
  var placed = feet ?? _sideBySide(entities, k);

  // 4. La hauteur : le haut des pastilles reste sous la garde du haut. Sur
  // l'arc, les places ne dépendent pas de k : une passe. Côte à côte, les
  // places recalculées montent vers le centre : on relit k_v sur elles
  // jusqu'à stabilité, en _arcMaxHeightPasses passes au plus.
  for (var pass = 0; pass < _arcMaxHeightPasses; pass++) {
    final heightK = _heightFactor(entities, placed, guard);
    if (heightK >= k - 1e-9) break;
    k = heightK;
    if (mode == ArcMode.arc) break;
    placed = _sideBySide(entities, k);
  }
  return ArcPlacement(List.unmodifiable(placed), k, mode);
}

/// Les places d'un combat de boss (bestiaire, vague 10, A31, B292, B299) :
/// [entities]`[boss]` au sommet de l'ellipse, sous sa barre, les autres de
/// part et d'autre, au pas de l'arc. Un voisin s'écarte du boss tant que leurs
/// silhouettes et [arcGap] l'exigent, et revient vers lui quand son bord
/// sortirait de la bande, ou que sa pile, à demi large de [stackHalfWidth],
/// viendrait à moins d'[arcGap] du bord de l'écran, large de deux
/// [screenHalfWidth] ; le groupe ne se réduit que si ses silhouettes ou ses
/// hauteurs ne tiennent pas.
ArcPlacement placeAroundBoss(
  List<ArcEntity> entities, {
  required int boss,
  required double bandHalfWidth,
  required double screenHalfWidth,
  required double stackHalfWidth,
  required double guard,
}) {
  final left = [for (var i = boss - 1; i >= 0; i--) i];
  final right = [for (var i = boss + 1; i < entities.length; i++) i];
  final ranks = max(left.length, right.length);
  final step = (ranks <= 2 ? 32.0 : 64 / ranks) * pi / 180;
  final stackEdge = screenHalfWidth - stackHalfWidth - arcGap;

  // Les étendues d'une entité vers le boss et vers le bord.
  double inner(int i) =>
      i < boss ? entities[i].shownRight : entities[i].shownLeft;
  double outer(int i) =>
      i < boss ? entities[i].shownLeft : entities[i].shownRight;

  // L'échelle où un côté tient dans la bande et à l'écran.
  var k = 1.0;
  for (final side in [left, right]) {
    if (side.isEmpty) continue;
    var width = side == left
        ? entities[boss].shownLeft
        : entities[boss].shownRight;
    for (final i in side) {
      width += inner(i) + outer(i);
    }
    final gaps = arcGap * side.length;
    k = min(k, (bandHalfWidth - gaps) / width);
    k = min(k, (stackEdge - gaps) / (width - outer(side.last)));
  }

  // Les distances au boss d'un côté, à l'échelle [k], du plus proche au plus
  // loin.
  List<double> distances(List<int> side, double bossEdge) {
    final places = <double>[];
    var edge = bossEdge;
    for (final (rank, i) in side.indexed) {
      places.add(max(
        arcRadiusX * sin(step * (rank + 1)),
        edge + arcGap + inner(i) * k,
      ));
      edge = places.last + outer(i) * k;
    }
    var limit = double.infinity;
    for (var rank = side.length - 1; rank >= 0; rank--) {
      final i = side[rank];
      places[rank] = [
        places[rank],
        limit - outer(i) * k,
        bandHalfWidth - outer(i) * k,
        stackEdge,
      ].reduce(min);
      limit = places[rank] - inner(i) * k - arcGap;
    }
    return places;
  }

  List<Offset> place() => [
        for (final d
            in distances(left, entities[boss].shownLeft * k).reversed)
          _footOnEllipse(arcCenterX - d),
        _footOnEllipse(arcCenterX),
        for (final d in distances(right, entities[boss].shownRight * k))
          _footOnEllipse(arcCenterX + d),
      ];

  // Réduit, un voisin se rapproche du boss et monte : la hauteur se relit sur
  // les places neuves, comme en côte à côte.
  var placed = place();
  for (var pass = 0; pass < _arcMaxHeightPasses; pass++) {
    final heightK = _heightFactor(entities, placed, guard);
    if (heightK >= k - 1e-9) break;
    k = heightK;
    placed = place();
  }
  return ArcPlacement(List.unmodifiable(placed), k, ArcMode.arc);
}

/// k_v : le plus petit, sur les entités de hauteur non nulle, de
/// (y − garde − pile) / hauteur à sa taille ; 1 au plus. La pile garde la
/// sienne (B17).
double _heightFactor(List<ArcEntity> entities, List<Offset> feet, double guard) {
  var heightK = 1.0;
  for (var i = 0; i < entities.length; i++) {
    final entity = entities[i];
    if (entity.shownHeight <= 0) continue;
    heightK = min(
      heightK,
      (feet[i].dy - guard - entity.stack) / entity.shownHeight,
    );
  }
  return heightK;
}

/// Le pied d'abscisse [x], sur l'ellipse de l'arc.
Offset _footOnEllipse(double x) {
  final t = ((x - arcCenterX) / arcRadiusX).clamp(-1.0, 1.0);
  return Offset(x, arcCenterY - arcRadiusY * sqrt(1 - t * t));
}

/// Les silhouettes à l'échelle [k], rangées à [arcGap] l'une de l'autre, le
/// groupe centré, chaque pied sur l'ellipse.
List<Offset> _sideBySide(List<ArcEntity> entities, double k) {
  final total = entities.fold<double>(
        0,
        (sum, e) => sum + (e.shownLeft + e.shownRight) * k,
      ) +
      arcGap * (entities.length - 1);
  var cursor = arcCenterX - total / 2;
  final feet = <Offset>[];
  for (final entity in entities) {
    feet.add(_footOnEllipse(cursor + entity.shownLeft * k));
    cursor += (entity.shownLeft + entity.shownRight) * k + arcGap;
  }
  return feet;
}

/// Le rang de chaque entité, 0 aux pieds les plus hauts (le plus petit `y`) ;
/// les égalités dans l'ordre de la liste (A6).
List<int> depthRanks(List<double> feetY) {
  final order = [for (var i = 0; i < feetY.length; i++) i]
    ..sort((a, b) {
      final byY = feetY[a].compareTo(feetY[b]);
      return byY != 0 ? byY : a.compareTo(b);
    });
  final ranks = List<int>.filled(feetY.length, 0);
  for (var rank = 0; rank < order.length; rank++) {
    ranks[order[rank]] = rank;
  }
  return ranks;
}

/// La profondeur où commence chaque entité de rang [ranks], dont chacune prend
/// le nombre de profondeurs de [slots] : un corps et ses membres se suivent
/// (biomes, vague 4, F23).
List<int> depthSlots(List<int> ranks, List<int> slots) => [
      for (final rank in ranks)
        [
          for (var i = 0; i < ranks.length; i++)
            if (ranks[i] < rank) slots[i],
        ].fold(0, (sum, slot) => sum + slot),
    ];

/// L'ordre des cartes d'ennemis sur l'arc (spec P-05 vague 5, §5.4,
/// invariant 6) : une carte mourante garde son rang le temps de sa mort ; les
/// autres rangs se remplissent dans l'ordre de l'état. [cardIds] contient
/// chaque id de [stateIds], plus les mourantes.
List<String> arcOrder(
  List<String> cardIds,
  List<String> stateIds,
  Set<String> pendingDeathIds,
) {
  final living = stateIds.iterator;
  return [
    for (final id in cardIds)
      if (pendingDeathIds.contains(id)) id else (living..moveNext()).current,
  ];
}
