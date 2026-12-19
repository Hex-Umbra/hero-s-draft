import 'dart:math';

import '../../models/combat_state.dart';
import '../../models/data/encounter_rules_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';

/// Un saut de la marque (spec P-05 vague 7, B13) : elle se pose sur l'entrant
/// [mark] de [start] à [end], en secondes depuis l'ouverture du combat.
class RevealHop {
  final double start;
  final double end;
  final int mark;

  const RevealHop({required this.start, required this.end, required this.mark});
}

/// Le déroulé de l'ouverture d'un combat d'élite (B16), en secondes depuis
/// l'ouverture : la roulette de la marque, l'échange de place, la croissance,
/// puis la main. Un calcul pur : l'écran le joue, il n'écrit jamais l'état du
/// combat.
class ChampionRevealPlan {
  /// Les entrants du plateau, et l'indice X où la marque s'arrête, dans
  /// l'ordre affiché au départ (B12).
  final int entrants;
  final int startIndex;

  /// Vrai si la marque saute d'un entrant à l'autre ; faux seul (B7).
  final bool hasRoulette;

  /// Vrai si le champion change de place ; faux déjà au milieu, ou seul.
  final bool hasSwap;

  /// Les sauts de la roulette, vides sans roulette.
  final List<RevealHop> hops;

  /// L'instant où la marque se pose sur le champion.
  final double stopAt;

  /// L'échange : de [swapStart] à [swapEnd] ; sans échange, un instant.
  final double swapStart;
  final double swapEnd;

  /// La croissance : de [growStart] à [growEnd], jusqu'à [growScale].
  final double growStart;
  final double growEnd;
  final double growScale;

  /// L'instant où le joueur reprend la main.
  final double handAt;

  final double _stopHold;

  const ChampionRevealPlan._({
    required this.entrants,
    required this.startIndex,
    required this.hasRoulette,
    required this.hasSwap,
    required this.hops,
    required this.stopAt,
    required this.swapStart,
    required this.swapEnd,
    required this.growStart,
    required this.growEnd,
    required this.growScale,
    required this.handAt,
    required double stopHold,
  }) : _stopHold = stopHold;

  /// L'entrant que porte la marque à l'instant [t] : nul avant qu'elle ne
  /// paraisse, l'entrant du saut en cours pendant la roulette, X dès l'arrêt.
  int? markAt(double t) {
    if (t < (hasRoulette ? hops.first.start : stopAt)) return null;
    if (t >= stopAt) return startIndex;
    for (final hop in hops) {
      if (t < hop.end) return hop.mark;
    }
    return startIndex;
  }

  /// L'impulsion de l'arrêt, de 1 à l'arrêt jusqu'à 0, [stopHold] plus tard.
  double stopPulseAt(double t) {
    if (t < stopAt || _stopHold <= 0) return 0;
    return max(0.0, 1 - (t - stopAt) / _stopHold);
  }

  /// L'avancement linéaire de l'échange, de 0 à 1 ; 1 dès l'instant où il
  /// part sans échange.
  double swapProgress(double t) => _progress(t, swapStart, swapEnd);

  /// L'avancement linéaire de la croissance, de 0 à 1.
  double growProgress(double t) => _progress(t, growStart, growEnd);

  /// La taille du champion à l'instant [t], de 1 à [growScale], adoucie
  /// comme la vidéo (`images_selection.py:36-38`) : x²(3 − 2x) sur
  /// l'avancement de la croissance.
  double scaleAt(double t) {
    final x = growProgress(t);
    return 1 + (growScale - 1) * x * x * (3 - 2 * x);
  }

  static double _progress(double t, double from, double to) {
    if (t < from) return 0;
    if (t >= to) return 1;
    return (t - from) / (to - from);
  }
}

/// Les valeurs qu'un ennemi d'escorte du même tier aurait (B14) : ce que
/// l'écran montre du champion jusqu'à sa croissance, à m / poids du
/// champion. Une vue : l'instance du champion n'est jamais écrite.
class EscortView {
  final EnemyInstance _escort;

  const EscortView._(this._escort);

  /// Les PV d'un ennemi d'escorte, pleins à l'ouverture.
  int get maxPv => _escort.stats.maxPv;
  int get currentPv => _escort.stats.currentPv;

  /// L'intention courante du champion, à ces valeurs — sa Puissance de
  /// frappe et ses familles comprises : ses pastilles.
  EnemyIntent? get effectiveIntent => _escort.effectiveIntent;
}

/// Le calcul de la place et du déroulé du champion d'une élite (spec P-05
/// vague 7, B11 à B14, B16) : sans Flame ni Riverpod, lu par l'écran.
class ChampionReveal {
  /// Vrai si l'ouverture de [combat] appelle la sélection (B2, B9) : une
  /// élite qui a un champion sur le plateau ; jamais un combat normal ni un
  /// boss, qui est seul.
  static bool applies(CombatState combat) =>
      combat.scale.isElite &&
      !combat.scale.isBoss &&
      combat.enemies.any((enemy) => enemy.isChampion);

  /// Le déroulé pour [entrants] ennemis sur le plateau, la marque s'arrêtant
  /// sur [startIndex] dans l'ordre affiché au départ (B12, B13, B16). Seul
  /// (B7), il n'y a ni roulette ni échange ; déjà au milieu, pas d'échange.
  static ChampionRevealPlan plan(
    ChampionRevealRules rules, {
    required int entrants,
    required int startIndex,
  }) {
    assert(entrants >= 1 && startIndex >= 0 && startIndex < entrants);
    final hasRoulette = entrants > 1;
    final hasSwap = startIndex != entrants ~/ 2;

    final hops = <RevealHop>[];
    var clock = rules.startDelay;
    if (hasRoulette) {
      final count = rules.hops.length;
      for (var i = 0; i < count; i++) {
        // Le dernier saut tombe sur X ; les précédents le précèdent, de
        // gauche à droite, en boucle.
        final mark = (startIndex - (count - 1 - i)) % entrants;
        hops.add(RevealHop(
          start: clock,
          end: clock + rules.hops[i],
          mark: mark,
        ));
        clock += rules.hops[i];
      }
    }

    final stopAt = clock;
    final swapStart = stopAt + rules.stopHold;
    final swapEnd = swapStart + (hasSwap ? rules.swapDuration : 0);
    final growEnd = swapEnd + rules.growDuration;
    return ChampionRevealPlan._(
      entrants: entrants,
      startIndex: startIndex,
      hasRoulette: hasRoulette,
      hasSwap: hasSwap,
      hops: List.unmodifiable(hops),
      stopAt: stopAt,
      swapStart: swapStart,
      swapEnd: swapEnd,
      growStart: swapEnd,
      growEnd: growEnd,
      growScale: rules.growScale,
      handAt: growEnd + rules.handDelay,
      stopHold: rules.stopHold,
    );
  }

  /// La place X où la marque s'arrête, uniforme sur les [entrants] (B12) : la
  /// loi du tirage du moteur (B217), l'état ne garde aucun indice.
  static int drawStartIndex(int entrants, Random random) =>
      random.nextInt(entrants);

  /// L'ordre affiché au départ (B12) : l'ordre de l'état [entrants], où le
  /// champion est au milieu, avec le champion à [startIndex] et l'ennemi de
  /// X au milieu. Le même échange, rejoué sur cet ordre, redonne l'état.
  static List<T> startOrder<T>(List<T> entrants, {required int startIndex}) {
    final order = [...entrants];
    final middle = entrants.length ~/ 2;
    final held = order[middle];
    order[middle] = order[startIndex];
    order[startIndex] = held;
    return order;
  }

  /// La vue d'escorte de [champion] (B14) : ses valeurs à m / poids du
  /// champion, au poids de [rules] — ses ratios d'attaque (B226) et de PV
  /// bonus (B228) et sa promotion gardés. Ne lit que l'instance, ne l'écrit
  /// pas.
  static EscortView escortView(
    EnemyInstance champion,
    EncounterRulesData rules,
  ) {
    final coefficient = champion.coefficient / rules.championWeight;
    final attack = EnemyInstance.attackCoefficientOf(
      coefficient,
      champion.attackRatio,
      champion.attackExponent,
      champion.promotion,
    );
    final vitality = EnemyInstance.hpCoefficientOf(
      coefficient,
      champion.hpBonusRatio,
      champion.hpExponent,
      champion.promotion,
    );
    final maxPv = max(1, (champion.data.maxHp * vitality).round());
    return EscortView._(
      champion.copyWith(
        coefficient: coefficient,
        stats: champion.stats.copyWith(
          maxPv: maxPv,
          currentPv: maxPv,
          might: EnemyInstance.mightOf(champion.data.baseDamage, attack),
        ),
      ),
    );
  }
}
