import 'dart:math';

import 'package:meta/meta.dart';

import '../../models/data/encounter_rules_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/enemy_instance.dart';
import 'pack_rules.dart';

/// Un ennemi tiré et sa part du budget (spec P-05 vague 7, A11) : ce que le
/// combat pose sur son instance.
@immutable
class EncounterShare {
  const EncounterShare({
    required this.data,
    required this.share,
    required this.coefficient,
    required this.attackRatio,
    required this.hpBonusRatio,
    required this.openTierSteps,
    required this.isChampion,
    required this.xp,
    required this.gold,
  });

  final EnemyData data;

  /// Sa part du budget du nœud.
  final double share;

  /// m : sa part sur son prix de base ; 1 pour un ennemi `boss_` (A14).
  final double coefficient;

  /// Le ratio d'attaque de son nœud (B226) ; 1 pour un ennemi `boss_`.
  final double attackRatio;

  /// m fois [attackRatio] : ce que prennent ses dégâts et sa Puissance de
  /// frappe.
  double get attackCoefficient => coefficient * attackRatio;

  /// La part du bonus de PV qu'il prend de sa part (B228), celle des règles.
  final double hpBonusRatio;

  /// 1 + [hpBonusRatio] × (m − 1) : ce que prennent ses PV.
  double get hpCoefficient =>
      EnemyInstance.hpCoefficientOf(coefficient, hpBonusRatio);

  /// k : les crans de tier ouvert au-dessus du sien (A19).
  final int openTierSteps;

  /// Le champion d'une élite (A12).
  final bool isChampion;

  /// Ce qu'il rapporte à sa mort : sa part fois le taux, arrondie (A23).
  final int xp;
  final int gold;
}

/// Une rencontre composée : le budget du nœud, les places tirées, et les
/// ennemis dans l'ordre du tirage, chacun avec sa part.
@immutable
class Encounter {
  const Encounter({
    required this.budget,
    required this.places,
    required this.enemies,
  });

  final double budget;

  /// Les places tirées (A5) ; 1 au boss, qui tire un seul ennemi (A14).
  final int places;
  final List<EncounterShare> enemies;
}

/// Le moteur des rencontres (spec P-05 vague 7, A2 à A16) : le budget ne lit
/// que l'acte et le nœud ; il tire un nombre de places, un tier et un ennemi
/// par place, puis partage le budget. Toutes ses valeurs viennent de
/// [EncounterRulesData].
class EncounterSystem {
  static final Random _rng = Random();

  /// Le multiplicateur de nœud du budget (A3).
  static double nodeMultiplier(
    EncounterRulesData rules, {
    bool isBoss = false,
    bool isElite = false,
  }) {
    final nodes = rules.nodeMultipliers;
    return isBoss ? nodes.boss : (isElite ? nodes.elite : nodes.normal);
  }

  /// Le ratio d'attaque du nœud (B226).
  static double attackRatio(
    EncounterRulesData rules, {
    bool isBoss = false,
    bool isElite = false,
  }) {
    final ratios = rules.attackRatios;
    return isBoss ? ratios.boss : (isElite ? ratios.elite : ratios.normal);
  }

  /// Le budget d'un nœud de l'acte [act] : le budget normal fois le
  /// multiplicateur du nœud (A2, A3).
  static double nodeBudget(
    EncounterRulesData rules,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) =>
      rules.budgetAt(act) *
      nodeMultiplier(rules, isBoss: isBoss, isElite: isElite);

  /// Les places qu'un combat de l'acte [act] peut tirer, élite comprise, sur
  /// le budget normal de l'acte (A5).
  static ({int min, int max}) placeRange(EncounterRulesData rules, int act) {
    final places = rules.places;
    final most = 1 + (rules.budgetAt(act) / places.budgetPerPlace).floor();
    return (min: (most / places.minDivisor).ceil(), max: most);
  }

  /// L'acte où le budget normal égale [budget], fractionnaire, sans arrondi
  /// (A7) : entre deux actes, la courbe se lit en droite.
  static double equivalentAct(EncounterRulesData rules, double budget) {
    if (budget <= rules.budgetAt(1)) return 1;
    var act = 1;
    while (rules.budgetAt(act + 1) <= budget) {
      act++;
    }
    final low = rules.budgetAt(act);
    return act + (budget - low) / (rules.budgetAt(act + 1) - low);
  }

  /// Le poids de tirage du tier [tier] à [budget] (A7, A8) : le fondu à son
  /// ouverture, puis la perte des tiers anciens, au plancher. 0 pour un tier
  /// au-delà du dernier seuil.
  static double tierWeight(EncounterRulesData rules, int tier, double budget) {
    final opening = rules.tierOpeningActs;
    if (tier < 1 || tier > opening.length + 1) return 0;
    final curve = rules.weightCurve;
    var openAct = 1;
    var blend = 1.0;
    if (tier > 1) {
      openAct = opening[tier - 2];
      final threshold = rules.budgetAt(openAct);
      blend = ((budget / threshold - curve.blendFrom) / curve.blendSpan)
          .clamp(0.0, 1.0);
    }
    final age = equivalentAct(rules, budget) - openAct;
    final decayed =
        pow(curve.decay, max(0.0, age - curve.decayAfterActs)).toDouble();
    return blend * max(curve.floor, decayed);
  }

  /// k (A19) : le tier 1 plus les seuils que [budget] atteint, moins [tier],
  /// au moins 0, fois le pas.
  static int openTierSteps(EncounterRulesData rules, int tier, double budget) {
    final open = 1 +
        rules.tierThresholdBudgets.where((threshold) => budget >= threshold)
            .length;
    return max(0, open - tier) * rules.openTierStep;
  }

  /// Le prix de base d'un ennemi, sur son fichier (A10, B205), aux poids de
  /// [EncounterRulesData.price] : ses PV divisés, plus son plus gros coup
  /// pondéré, critique compris, plus le prix d'un effet s'il en porte un
  /// (une fois, B58), le tout fois sa place ; un invocateur paie en plus
  /// `max` fois le prix de base de son invoqué.
  static double basePrice(EncounterRulesData rules, EnemyData data) {
    final price = rules.price;
    final own = data.maxHp / price.hpDivisor +
        price.hitWeight * _biggestHit(data) * (1 + data.critChance / 100) +
        (data.carriesEffect ? price.effectPrice : 0);
    final link = data.summon;
    return own * data.place +
        (link == null ? 0 : link.max * basePrice(rules, link.enemy));
  }

  /// La plus grosse valeur d'un seul coup, sur toutes ses listes, phases
  /// comprises (A10) ; 0 sans coup.
  static int _biggestHit(EnemyData data) {
    var biggest = 0;
    for (final intent in data.allIntents) {
      for (final effect in intent.effects) {
        if (effect.effect.type == 'damage') {
          biggest = max(biggest, effect.effect.value);
        }
      }
    }
    return biggest;
  }

  /// Le partage de [budget] entre les tirés [drawn] (A11) : la part de
  /// chacun suit son prix de base, le poids de son tier et, pour le
  /// [champion] (un indice dans [drawn]), le poids du champion ; la somme des
  /// parts vaut [budget]. Le coefficient d'attaque de chacun est son m fois
  /// [attackRatio], celui du nœud (B226).
  static List<EncounterShare> share(
    EncounterRulesData rules,
    double budget,
    List<EnemyData> drawn, {
    int? champion,
    double attackRatio = 1,
  }) {
    double weightOf(int index) {
      final data = drawn[index];
      final tierWeight = rules.tierShareWeights[data.tier];
      if (tierWeight == null) {
        throw StateError(
          '`${data.id}` : tier ${data.tier} sans poids dans les regles des '
          'rencontres',
        );
      }
      return basePrice(rules, data) *
          tierWeight *
          (index == champion ? rules.championWeight : 1);
    }

    final weights = [for (var i = 0; i < drawn.length; i++) weightOf(i)];
    final total = weights.fold<double>(0, (sum, w) => sum + w);
    return [
      for (var i = 0; i < drawn.length; i++)
        _shareOf(rules, drawn[i], budget * weights[i] / total, budget,
            isChampion: i == champion, attackRatio: attackRatio),
    ];
  }

  /// La part de [data] seul au budget d'un nœud de l'acte [act] : tout le
  /// budget, au m de son prix de base. Celle de l'ennemi du debug (A16).
  static EncounterShare alone(
    EncounterRulesData rules,
    EnemyData data, {
    required int act,
    bool isBoss = false,
    bool isElite = false,
  }) =>
      share(
        rules,
        nodeBudget(rules, act, isBoss: isBoss, isElite: isElite),
        [data],
        attackRatio: attackRatio(rules, isBoss: isBoss, isElite: isElite),
      ).single;

  static EncounterShare _shareOf(
    EncounterRulesData rules,
    EnemyData data,
    double share,
    double budget, {
    required bool isChampion,
    required double attackRatio,
  }) {
    final custom = isCustomBoss(data);
    return EncounterShare(
      data: data,
      share: share,
      coefficient: custom ? 1 : share / basePrice(rules, data),
      attackRatio: custom ? 1 : attackRatio,
      hpBonusRatio: rules.hpBonusRatio,
      openTierSteps: custom ? 0 : openTierSteps(rules, data.tier, budget),
      isChampion: isChampion,
      xp: (share * rules.revenue.xpPerBudget).round(),
      gold: (share * rules.revenue.goldPerBudget).round(),
    );
  }

  /// Un ennemi `boss_`, écrit à la main : il garde m = 1, k = 0 et ses
  /// stats écrites, effets compris (A14).
  static bool isCustomBoss(EnemyData data) => data.id.startsWith('boss_');

  /// Compose la rencontre d'un nœud de l'acte [act] parmi [pool] (A5 à A16) :
  /// au boss, un seul ennemi d'une place au moins, tout le budget ;
  /// ailleurs, un nombre de places, un tier et un ennemi par place, et à
  /// l'élite un champion parmi ceux qui entrent sur le plateau, assis à
  /// l'indice ⌊n/2⌋ des n entrants (B11).
  static Encounter compose({
    required EncounterRulesData rules,
    required List<EnemyData> pool,
    required int act,
    bool isBoss = false,
    bool isElite = false,
    Random? random,
  }) {
    final rng = random ?? _rng;
    final budget = nodeBudget(rules, act, isBoss: isBoss, isElite: isElite);
    final ratio = attackRatio(rules, isBoss: isBoss, isElite: isElite);

    if (isBoss) {
      final boss = _drawOne(
        rules,
        pool.where((enemy) => enemy.place >= rules.bossMinPlace),
        budget,
        rng,
      );
      return Encounter(
        budget: budget,
        places: 1,
        enemies: boss == null
            ? const []
            : share(rules, budget, [boss], attackRatio: ratio),
      );
    }

    final range = placeRange(rules, act);
    final places = range.min + rng.nextInt(range.max - range.min + 1);
    final drawn = <EnemyData>[];
    var left = places.toDouble();
    while (left > 0) {
      final enemy = _drawOne(
        rules,
        pool.where((candidate) => footprint(candidate).places <= left),
        budget,
        rng,
      );
      if (enemy == null) break;
      drawn.add(enemy);
      left -= footprint(enemy).places;
    }

    final entrants = isElite ? _entrantsOf(drawn) : 0;
    final champion = entrants > 0 ? rng.nextInt(entrants) : null;
    final shares = share(
      rules,
      budget,
      drawn,
      champion: champion,
      attackRatio: ratio,
    );
    if (champion != null) {
      // B11 : le champion prend la place du milieu des entrants, celle de
      // l'ennemi qui l'occupait devient la sienne ; les voisins d'une
      // explosion se lisent dans l'ordre de l'état.
      final middle = entrants ~/ 2;
      final seated = shares[champion];
      shares[champion] = shares[middle];
      shares[middle] = seated;
    }
    return Encounter(budget: budget, places: places, enemies: shares);
  }

  /// Un ennemi de [fitting] : un tier selon les poids de la courbe à
  /// [budget], parmi ceux qui ont un candidat, puis un candidat de ce tier,
  /// uniforme (A6) ; nul si aucun tier ne pèse.
  static EnemyData? _drawOne(
    EncounterRulesData rules,
    Iterable<EnemyData> fitting,
    double budget,
    Random rng,
  ) {
    final byTier = <int, List<EnemyData>>{};
    for (final enemy in fitting) {
      byTier.putIfAbsent(enemy.tier, () => []).add(enemy);
    }
    final weights = {
      for (final tier in byTier.keys) tier: tierWeight(rules, tier, budget),
    }..removeWhere((_, weight) => weight <= 0);
    if (weights.isEmpty) return null;

    final total = weights.values.fold<double>(0, (sum, w) => sum + w);
    var roll = rng.nextDouble() * total;
    var tier = weights.keys.last;
    for (final MapEntry(key: candidate, value: weight) in weights.entries) {
      roll -= weight;
      if (roll < 0) {
        tier = candidate;
        break;
      }
    }
    final enemies = byTier[tier]!;
    return enemies[rng.nextInt(enemies.length)];
  }

  /// Le plateau : cinq places, six ennemis au plus (B21, B30 ; spec P-05
  /// vague 4, A5).
  static const int boardPlaces = 5;
  static const int boardEnemies = 6;

  /// L'empreinte d'un ennemi à la composition (spec §5.4, A18) : sa place,
  /// plus celle des invoqués qu'il appellera, et autant d'ennemis.
  static ({double places, int enemies}) footprint(EnemyData data) {
    final link = data.summon;
    return link == null
        ? (places: data.place, enemies: 1)
        : (
            places: data.place + link.max * link.enemy.place,
            enemies: 1 + link.max,
          );
  }

  /// La charge d'un ennemi sur [board] : un invoqué dont l'invocateur est sur
  /// le plateau ne compte rien, sa place est déjà réservée.
  static ({double places, int enemies}) _charge(
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
  ) {
    final summonerId = enemy.summonerId;
    if (summonerId != null && board.any((e) => e.id == summonerId)) {
      return (places: 0, enemies: 0);
    }
    return footprint(enemy.data);
  }

  /// Vrai si [incoming] entre sur [board] : places au plus [boardPlaces],
  /// ennemis au plus [boardEnemies], empreintes comprises (A5, A18), et pas
  /// de second chef de meute tant qu'un premier vit (spec §5.4, `tient`).
  static bool fitsOnBoard(
    Iterable<EnemyInstance> board,
    EnemyInstance incoming,
  ) {
    final all = [...board, incoming];
    return _fits(
      [for (final enemy in board) (data: enemy.data, charge: _charge(enemy, all))],
      (data: incoming.data, charge: _charge(incoming, all)),
    );
  }

  /// La règle du plateau, sur les données et leurs charges : la seule, que
  /// lisent le plateau et le choix du champion.
  static bool _fits(
    List<({EnemyData data, ({double places, int enemies}) charge})> board,
    ({EnemyData data, ({double places, int enemies}) charge}) incoming,
  ) {
    if (PackRules.isPackLeader(incoming.data) &&
        board.any((enemy) => PackRules.isPackLeader(enemy.data))) {
      return false;
    }
    var places = incoming.charge.places;
    var count = incoming.charge.enemies;
    for (final enemy in board) {
      places += enemy.charge.places;
      count += enemy.charge.enemies;
    }
    return places <= boardPlaces && count <= boardEnemies;
  }

  /// Combien de têtes de [queue] entrent sur [board], dans l'ordre : la file
  /// avance tant que sa tête tient, et aucun ne passe devant (B19, A5). Lue
  /// par l'ouverture du combat et par la réserve.
  static int boardEntrants(
    Iterable<EnemyInstance> board,
    List<EnemyInstance> queue,
  ) {
    final filled = [...board];
    var entered = 0;
    while (entered < queue.length && fitsOnBoard(filled, queue[entered])) {
      filled.add(queue[entered]);
      entered++;
    }
    return entered;
  }

  /// Les entrants d'une composition [queue] sur le plateau vide : la règle de
  /// [boardEntrants], lue sur les données, avant toute instance (A12).
  static int _entrantsOf(List<EnemyData> queue) {
    final filled = <({EnemyData data, ({double places, int enemies}) charge})>[];
    var entered = 0;
    while (entered < queue.length) {
      final next = (data: queue[entered], charge: footprint(queue[entered]));
      if (!_fits(filled, next)) break;
      filled.add(next);
      entered++;
    }
    return entered;
  }
}
