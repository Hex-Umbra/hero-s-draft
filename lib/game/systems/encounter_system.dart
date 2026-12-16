import 'dart:math';

import 'package:meta/meta.dart';

import '../../models/data/encounter_rules_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/enemy_instance.dart';
import 'pack_rules.dart';

/// Un ennemi tiré, à son échelle (vague 7, lot 2, C3, C13) : ce que le combat
/// pose sur son instance.
@immutable
class EncounterShare {
  const EncounterShare({
    required this.data,
    required this.coefficient,
    required this.attackRatio,
    required this.hpBonusRatio,
    required this.openTierSteps,
    required this.isChampion,
    required this.xp,
    required this.gold,
    this.hpExponent = 1,
    this.attackExponent = 1,
  });

  final EnemyData data;

  /// m : le m de l'acte fois le multiplicateur du nœud, fois le poids du
  /// champion s'il l'est (C3).
  final double coefficient;

  /// Le ratio d'attaque de son nœud (B226).
  final double attackRatio;

  /// L'exposant de m sur ses PV et son Armure (B307) : 1, sauf un boss.
  final double hpExponent;

  /// L'exposant de m sur sa frappe (B307) : 1, sauf un boss.
  final double attackExponent;

  /// m^[attackExponent] fois [attackRatio] : ce que prennent ses dégâts et sa
  /// Puissance de frappe.
  double get attackCoefficient => EnemyInstance.attackCoefficientOf(
        coefficient,
        attackRatio,
        attackExponent,
      );

  /// La part du bonus de PV qu'il prend de m (B228), celle des règles.
  final double hpBonusRatio;

  /// (1 + [hpBonusRatio] × (m − 1))^[hpExponent] : ce que prennent ses PV.
  double get hpCoefficient =>
      EnemyInstance.hpCoefficientOf(coefficient, hpBonusRatio, hpExponent);

  /// k : les crans de tier ouvert au-dessus du sien, à l'acte de tier de son
  /// nœud (C9).
  final int openTierSteps;

  /// Le champion d'une élite (A12).
  final bool isChampion;

  /// Ce qu'il rapporte à sa mort : la récompense du nœud au prorata de son m,
  /// fois le taux, arrondie (C13).
  final int xp;
  final int gold;
}

/// Une rencontre composée : le m de l'acte, la récompense du nœud, les places
/// tirées, et les ennemis dans l'ordre du tirage, chacun à son échelle (C18).
@immutable
class Encounter {
  const Encounter({
    required this.coefficient,
    required this.reward,
    required this.places,
    required this.enemies,
  });

  /// Le m de l'acte, avant le multiplicateur du nœud (C1).
  final double coefficient;

  /// La récompense du nœud : R de l'acte fois le nœud de la récompense
  /// (C11, C12).
  final double reward;

  /// Les places tirées (C5) ; 1 au boss, qui tire un seul ennemi (A14).
  final int places;
  final List<EncounterShare> enemies;
}

/// Le moteur des rencontres (vague 7, lot 2, C1 à C17) : le m d'un ennemi
/// vient de l'acte et du nœud ; le moteur tire un nombre de places, un tier
/// et un ennemi par place à l'acte de tier du nœud, puis pose sur chacun son
/// m, son k et sa part de la récompense. Toutes ses valeurs viennent de
/// [EncounterRulesData].
class EncounterSystem {
  static final Random _rng = Random();

  /// Le multiplicateur de nœud du m (C3).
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

  /// Le m d'un nœud de l'acte [act] : le m de l'acte fois le multiplicateur
  /// du nœud (C3), avant le poids du champion.
  static double nodeCoefficient(
    EncounterRulesData rules,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) =>
      rules.coefficientAt(act) *
      nodeMultiplier(rules, isBoss: isBoss, isElite: isElite);

  /// La récompense d'un nœud de l'acte [act] : R de l'acte fois le
  /// multiplicateur de nœud de la récompense, distinct de celui du m (C11,
  /// C12).
  static double nodeReward(
    EncounterRulesData rules,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) {
    final nodes = rules.reward.nodeMultipliers;
    return rules.rewardAt(act) *
        (isBoss ? nodes.boss : (isElite ? nodes.elite : nodes.normal));
  }

  /// Les places qu'un combat de l'acte [act] peut tirer, élite comprise
  /// (C5).
  static ({int min, int max}) placeRange(EncounterRulesData rules, int act) =>
      (min: rules.minPlacesAt(act), max: rules.maxPlacesAt(act));

  /// L'acte de tier d'un nœud de l'acte [act] : son acte plus le décalage de
  /// son nœud (C6). Le fondu, l'âge et k d'un tier s'y lisent tous trois.
  static int tierAct(
    EncounterRulesData rules,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) {
    final offsets = rules.nodeActOffsets;
    return act +
        (isBoss ? offsets.boss : (isElite ? offsets.elite : offsets.normal));
  }

  /// Le poids de tirage du tier [tier] à un nœud de l'acte [act] : le fondu
  /// et le vieillissement, à l'acte de tier du nœud (C7, C8).
  static double tierWeight(
    EncounterRulesData rules,
    int tier,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) =>
      rules.tierWeightAt(
        tier,
        tierAct(rules, act, isBoss: isBoss, isElite: isElite),
      );

  /// k d'un ennemi du tier [tier] à un nœud de l'acte [act] : les crans de
  /// tier ouvert à l'acte de tier du nœud (C9).
  static int openTierSteps(
    EncounterRulesData rules,
    int tier,
    int act, {
    bool isBoss = false,
    bool isElite = false,
  }) =>
      rules.openStepsAt(
        tier,
        tierAct(rules, act, isBoss: isBoss, isElite: isElite),
      );

  /// Les tirés [drawn] d'un nœud de l'acte [act], à leur échelle, dans leur
  /// ordre : à chacun le m du nœud, fois le poids du champion pour le
  /// [champion] (un indice dans [drawn]), son k et le ratio d'attaque du
  /// nœud (C3, C9). Un boss nommé prend le m de l'acte, sans multiplicateur de
  /// nœud ni ratio d'attaque ni bonus de PV, ses exposants et k à l'acte
  /// même, sans le décalage du nœud (A6, A7). La récompense du nœud se
  /// partage au prorata des m, tous les tirés comptés, plateau et réserve ;
  /// chacun s'arrondit seul (C13).
  static List<EncounterShare> scale(
    EncounterRulesData rules,
    List<EnemyData> drawn, {
    required int act,
    bool isBoss = false,
    bool isElite = false,
    int? champion,
  }) {
    final m = nodeCoefficient(rules, act, isBoss: isBoss, isElite: isElite);
    final ratio = attackRatio(rules, isBoss: isBoss, isElite: isElite);
    final coefficients = [
      for (var i = 0; i < drawn.length; i++)
        drawn[i].boss != null
            ? rules.coefficientAt(act)
            : m * (i == champion ? rules.championWeight : 1),
    ];
    final total = coefficients.fold<double>(0, (sum, c) => sum + c);
    final reward = nodeReward(rules, act, isBoss: isBoss, isElite: isElite);
    final xp = reward * rules.reward.xpRate;
    final gold = reward * rules.reward.goldRate;
    return [
      for (var i = 0; i < drawn.length; i++)
        if (drawn[i].boss != null)
          EncounterShare(
            data: drawn[i],
            coefficient: coefficients[i],
            attackRatio: 1,
            hpBonusRatio: 1,
            hpExponent: rules.boss.hpExponent,
            attackExponent: rules.boss.attackExponent,
            openTierSteps: rules.openStepsAt(drawn[i].tier, act),
            isChampion: false,
            xp: (xp * coefficients[i] / total).round(),
            gold: (gold * coefficients[i] / total).round(),
          )
        else
          EncounterShare(
            data: drawn[i],
            coefficient: coefficients[i],
            attackRatio: ratio,
            hpBonusRatio: rules.hpBonusRatio,
            openTierSteps: openTierSteps(
              rules,
              drawn[i].tier,
              act,
              isBoss: isBoss,
              isElite: isElite,
            ),
            isChampion: i == champion,
            xp: (xp * coefficients[i] / total).round(),
            gold: (gold * coefficients[i] / total).round(),
          ),
    ];
  }

  /// [data] seul à un nœud de l'acte [act] : le m du nœud, sans champion, et
  /// toute la récompense du nœud (C17). Celui de l'ennemi du debug et du
  /// Gobelin du tutoriel.
  static EncounterShare alone(
    EncounterRulesData rules,
    EnemyData data, {
    required int act,
    bool isBoss = false,
    bool isElite = false,
  }) =>
      scale(rules, [data], act: act, isBoss: isBoss, isElite: isElite).single;

  /// Vrai si [data] se tire au hasard : ni un boss, que le nœud de boss nomme,
  /// ni un ennemi qui n'entre qu'invoqué. La seule règle de la composition,
  /// du repli du boss comme du combat et de l'élite.
  static bool isDrawable(EnemyData data) =>
      data.boss == null && !data.summonedOnly;

  /// Compose la rencontre d'un nœud de l'acte [act] parmi [pool] (C3 à C9,
  /// C13) : au boss, le boss [bossId] du nœud, seul, avec toute la récompense
  /// du nœud ; sans lui, ou s'il n'est pas un boss du [pool], un seul ennemi
  /// tiré d'une place au moins (le repli) ; ailleurs, un
  /// nombre de places, puis un tier et un ennemi par place, tirés à l'acte de
  /// tier du nœud, et à l'élite un champion parmi ceux qui entrent sur le
  /// plateau, assis à l'indice ⌊n/2⌋ des n entrants (B11).
  static Encounter compose({
    required EncounterRulesData rules,
    required List<EnemyData> pool,
    required int act,
    bool isBoss = false,
    bool isElite = false,
    String? bossId,
    Random? random,
  }) {
    final rng = random ?? _rng;
    final named = isBoss
        ? pool.where((e) => e.id == bossId && e.boss != null).firstOrNull
        : null;
    final drawable = pool.where(isDrawable).toList();
    double weightOf(int tier) =>
        tierWeight(rules, tier, act, isBoss: isBoss, isElite: isElite);
    final coefficient = rules.coefficientAt(act);
    final reward = nodeReward(rules, act, isBoss: isBoss, isElite: isElite);

    if (isBoss) {
      final boss = named ??
          _drawOne(
            drawable.where((enemy) => enemy.place >= rules.bossMinPlace),
            weightOf,
            rng,
          );
      return Encounter(
        coefficient: coefficient,
        reward: reward,
        places: 1,
        enemies: boss == null
            ? const []
            : scale(rules, [boss], act: act, isBoss: true),
      );
    }

    final range = placeRange(rules, act);
    final places = range.min + rng.nextInt(range.max - range.min + 1);
    final drawn = <EnemyData>[];
    var left = places.toDouble();
    while (left > 0) {
      final enemy = _drawOne(
        drawable.where((candidate) => footprint(candidate).places <= left),
        weightOf,
        rng,
      );
      if (enemy == null) break;
      drawn.add(enemy);
      left -= footprint(enemy).places;
    }

    final entrants = isElite ? _entrantsOf(drawn) : 0;
    final champion = entrants > 0 ? rng.nextInt(entrants) : null;
    final scaled = scale(
      rules,
      drawn,
      act: act,
      isElite: isElite,
      champion: champion,
    );
    if (champion != null) {
      // B11 : le champion prend la place du milieu des entrants, celle de
      // l'ennemi qui l'occupait devient la sienne ; les voisins d'une
      // explosion se lisent dans l'ordre de l'état.
      final middle = entrants ~/ 2;
      final seated = scaled[champion];
      scaled[champion] = scaled[middle];
      scaled[middle] = seated;
    }
    return Encounter(
      coefficient: coefficient,
      reward: reward,
      places: places,
      enemies: scaled,
    );
  }

  /// Un ennemi de [fitting] : un tier selon [weightOf], parmi ceux qui ont un
  /// candidat, puis un candidat de ce tier, uniforme (A6) ; nul si aucun tier
  /// ne pèse.
  static EnemyData? _drawOne(
    Iterable<EnemyData> fitting,
    double Function(int tier) weightOf,
    Random rng,
  ) {
    final byTier = <int, List<EnemyData>>{};
    for (final enemy in fitting) {
      byTier.putIfAbsent(enemy.tier, () => []).add(enemy);
    }
    final weights = {
      for (final tier in byTier.keys) tier: weightOf(tier),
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
