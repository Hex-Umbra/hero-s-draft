import 'dart:math';

import 'package:meta/meta.dart';

import '../../models/act_stage.dart';
import '../../models/data/encounter_rules_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/enemy_instance.dart';
import 'pack_rules.dart';
import 'tier_rules.dart';

/// Un ennemi tiré, à son échelle (vague 7, lot 2, C3, C13) : ce que le combat
/// pose sur son instance.
@immutable
class EncounterShare {
  const EncounterShare({
    required this.data,
    required this.coefficient,
    required this.attackRatio,
    required this.hpBonusRatio,
    required this.softSteps,
    required this.promotion,
    required this.isChampion,
    required this.xp,
    required this.gold,
    this.hpExponent = 1,
    this.attackExponent = 1,
  });

  final EnemyData data;

  /// m : la force M de son tier (biomes, M22) fois le multiplicateur du nœud,
  /// fois le poids du champion s'il l'est (C3) ; la force nue d'un boss (M29).
  final double coefficient;

  /// Le ratio d'attaque de son nœud (B226).
  final double attackRatio;

  /// L'exposant de m sur ses PV et son Armure (B307) : 1, sauf un boss.
  final double hpExponent;

  /// L'exposant de m sur sa frappe (B307) : 1, sauf un boss.
  final double attackExponent;

  /// m^[attackExponent] fois [attackRatio], fois la hausse de [promotion] : ce
  /// que prennent ses dégâts et sa Puissance de frappe.
  double get attackCoefficient => EnemyInstance.attackCoefficientOf(
        coefficient,
        attackRatio,
        attackExponent,
        promotion,
      );

  /// La part du bonus de PV qu'il prend de m (B228), celle des règles.
  final double hpBonusRatio;

  /// (1 + [hpBonusRatio] × (m − 1))^[hpExponent], fois la hausse de
  /// [promotion] : ce que prennent ses PV.
  double get hpCoefficient => EnemyInstance.hpCoefficientOf(
        coefficient,
        hpBonusRatio,
        hpExponent,
        promotion,
      );

  /// k : les crans ouverts au-dessus de son tier naturel, à l'acte même (K2,
  /// K3).
  final int softSteps;

  /// Les tiers qu'il a gravis, et leur hausse (biomes, M26). Elle n'entre pas
  /// dans le partage de la récompense.
  final EnemyPromotion promotion;

  /// Le champion d'une élite (A12).
  final bool isChampion;

  /// Ce qu'il rapporte à sa mort : la récompense du nœud au prorata de son m,
  /// fois le taux, arrondie (C13).
  final int xp;
  final int gold;
}

/// Une rencontre composée : la récompense du nœud, les places tirées, et les
/// ennemis dans l'ordre du tirage, chacun à son échelle (C18).
@immutable
class Encounter {
  const Encounter({
    required this.reward,
    required this.places,
    required this.enemies,
  });

  /// La récompense du nœud : R de l'acte fois le nœud de la récompense
  /// (C11, C12).
  final double reward;

  /// Les places tirées (C5) ; 1 au boss, seul ennemi de son nœud (A14).
  final int places;
  final List<EncounterShare> enemies;
}

/// Le moteur des rencontres (vague 7, lot 2, C3 à C5, C11 à C17 ; biomes,
/// vague 1) : la force d'un ennemi vient du niveau, de son tier, de l'acte et
/// du nœud ; le moteur tire un nombre de places, puis un tier et un ennemi par
/// place selon [TierRules], et pose sur chacun sa force, sa promotion, son k et
/// sa part de la récompense. Toutes ses valeurs viennent de
/// [EncounterRulesData].
class EncounterSystem {
  static final Random _rng = Random();

  /// Le multiplicateur de nœud du m (C3).
  static double nodeMultiplier(
    EncounterRulesData rules, {
    bool isElite = false,
  }) =>
      isElite ? rules.nodeMultipliers.elite : rules.nodeMultipliers.normal;

  /// Le ratio d'attaque du nœud (B226).
  static double attackRatio(
    EncounterRulesData rules, {
    bool isElite = false,
  }) =>
      isElite ? rules.attackRatios.elite : rules.attackRatios.normal;

  /// La force M d'un ennemi tiré au tier [tier] à l'acte [stage] (M22, M26) : le
  /// niveau, le tier et l'acte, à leurs poids, sur leur diviseur ; jamais
  /// arrondie. Avant le nœud et le champion.
  static double _strengthAt(EncounterRulesData rules, ActStage stage, int tier) {
    final weights = rules.strength;
    return (weights.levelWeight * stage.level +
            weights.tierWeight * tier +
            weights.actWeight * max(stage.act, 1)) /
        weights.divisor;
  }

  /// La force d'un boss à l'acte [stage] (M29) : le niveau et l'acte, sans tier.
  static double _bossStrengthAt(EncounterRulesData rules, ActStage stage) {
    final curve = rules.boss;
    return (curve.levelWeight * stage.level +
            curve.actWeight * max(stage.act, 1)) /
        curve.divisor;
  }

  /// La promotion d'un ennemi du tier [from] tiré au tier [to] (M26) : la
  /// hausse de chaque tier gravi, jusqu'au tier [cap] s'il y en a un (M145). Un
  /// ennemi tiré sous son tier, ce que seule la finale fait, garde ses valeurs :
  /// une promotion n'affaiblit pas.
  static EnemyPromotion _promotionOf(
    EncounterRulesData rules,
    int from,
    int to, {
    required int? cap,
  }) {
    final tiers = min(to, cap ?? to) - from;
    if (tiers <= 0) return EnemyPromotion.none;
    return EnemyPromotion(
      tiers: tiers,
      hp: pow(rules.promotion.hp, tiers).toDouble(),
      attack: pow(rules.promotion.attack, tiers).toDouble(),
    );
  }

  /// k d'un ennemi du tier naturel [tier] à l'acte [act] (K2, K3) : les crans
  /// atteints à l'acte même, moins ceux que son tier a déjà, au moins 0, fois le
  /// pas. Le tier 1 n'en a aucun.
  static int _softStepsAt(EncounterRulesData rules, int tier, int act) {
    final reached = rules.softSteps.acts.where((step) => step <= act).length;
    return max(0, reached - (tier - 1)) * rules.softSteps.step;
  }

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

  /// Les tirés [drawn] d'un nœud de l'acte [stage], à leur échelle, dans leur
  /// ordre : à chacun la force du tier sous lequel il est tiré, fois le nœud,
  /// fois le poids du champion pour le [champion] (un indice dans [drawn]), la
  /// hausse des tiers qu'il gravit, son k et le ratio d'attaque du nœud (M22,
  /// M26, A8). Un boss prend sa propre force, sans nœud, ratio d'attaque, bonus
  /// de PV ni promotion, et ses exposants (M29) : son tier ne compte pas ;
  /// [isBoss], le nœud de boss, ne pèse que sur la récompense. La récompense du
  /// nœud se partage au prorata des m, hausse à part (L26), tous les tirés
  /// comptés, plateau et réserve ; chacun s'arrondit seul (C13).
  static List<EncounterShare> scale(
    EncounterRulesData rules,
    List<({EnemyData enemy, int tier})> drawn, {
    required ActStage stage,
    bool isBoss = false,
    bool isElite = false,
    int? champion,
  }) {
    final act = stage.act;
    final node = nodeMultiplier(rules, isElite: isElite);
    final ratio = attackRatio(rules, isElite: isElite);
    final coefficients = [
      for (final (i, (:enemy, :tier)) in drawn.indexed)
        enemy.boss != null
            ? _bossStrengthAt(rules, stage)
            : _strengthAt(rules, stage, tier) *
                node *
                (i == champion ? rules.championWeight : 1),
    ];
    final total = coefficients.fold<double>(0, (sum, c) => sum + c);
    final reward = nodeReward(rules, act, isBoss: isBoss, isElite: isElite);
    final xp = reward * rules.reward.xpRate;
    final gold = reward * rules.reward.goldRate;
    return [
      for (final (i, (:enemy, :tier)) in drawn.indexed)
        if (enemy.boss != null)
          EncounterShare(
            data: enemy,
            coefficient: coefficients[i],
            attackRatio: 1,
            hpBonusRatio: 1,
            hpExponent: rules.boss.hpExponent,
            attackExponent: rules.boss.attackExponent,
            softSteps: _softStepsAt(rules, enemy.tier, act),
            promotion: EnemyPromotion.none,
            isChampion: false,
            xp: (xp * coefficients[i] / total).round(),
            gold: (gold * coefficients[i] / total).round(),
          )
        else
          EncounterShare(
            data: enemy,
            coefficient: coefficients[i],
            attackRatio: ratio,
            hpBonusRatio: rules.hpBonusRatio,
            softSteps: _softStepsAt(rules, enemy.tier, act),
            promotion: _promotionOf(
              rules,
              enemy.tier,
              tier,
              cap: stage.promotionCap,
            ),
            isChampion: i == champion,
            xp: (xp * coefficients[i] / total).round(),
            gold: (gold * coefficients[i] / total).round(),
          ),
    ];
  }

  /// [data] seul à un nœud de l'acte [stage], à son tier effectif (L18, L24) : la
  /// force du nœud, sans champion, et toute la récompense du nœud (C17). Celui
  /// de l'ennemi du debug et du Gobelin du tutoriel.
  static EncounterShare alone(
    EncounterRulesData rules,
    EnemyData data, {
    required ActStage stage,
    bool isBoss = false,
    bool isElite = false,
  }) {
    final tier = TierRules.effectiveTier(
      data.tier,
      floor: TierRules.floorAt(rules, stage),
    );
    return scale(
      rules,
      [(enemy: data, tier: tier)],
      stage: stage,
      isBoss: isBoss,
      isElite: isElite,
    ).single;
  }

  /// Vrai si [data] se tire au combat et à l'élite : ni un boss, que son nœud
  /// nomme, ni un ennemi qui n'entre qu'invoqué.
  static bool isDrawable(EnemyData data) =>
      data.boss == null && !data.summonedOnly;

  /// Compose la rencontre d'un nœud de l'acte [stage] parmi [pool] (C3 à C5,
  /// C13) : au boss, le boss [bossId] du nœud, seul, avec toute la récompense
  /// du nœud — un boss tiré parmi ceux de [location] s'il n'en est pas un (A5),
  /// jamais un héros vainqueur, que seule la run nomme (biomes, vague 7, H8) ;
  /// sans [location], tous les boss du [pool] y sont, et le chargement refuse
  /// un lieu sans boss ; ailleurs, un nombre de places, puis un tier et un
  /// ennemi par place ([TierRules.drawOne], M19), et à l'élite un champion parmi
  /// ceux qui entrent sur le plateau, assis à l'indice ⌊n/2⌋ des n entrants
  /// (B11). Un porteur de `parts`, que ses membres remplacent, ne l'est jamais
  /// (biomes, vague 4, F4) : sans autre entrant, l'élite n'en a pas.
  static Encounter compose({
    required EncounterRulesData rules,
    required List<EnemyData> pool,
    required ActStage stage,
    bool isBoss = false,
    bool isElite = false,
    String? bossId,
    String? location,
    Random? random,
  }) {
    final rng = random ?? _rng;
    final reward =
        nodeReward(rules, stage.act, isBoss: isBoss, isElite: isElite);

    if (isBoss) {
      final bosses = [
        for (final enemy in pool)
          if (enemy.boss != null &&
              (location == null || enemy.boss == location))
            enemy,
      ];
      final drawable = [
        for (final boss in bosses)
          if (boss.heirOf == null) boss,
      ];
      final boss = bosses.where((enemy) => enemy.id == bossId).firstOrNull ??
          drawable[rng.nextInt(drawable.length)];
      return Encounter(
        reward: reward,
        places: 1,
        enemies: scale(
          rules,
          [(enemy: boss, tier: boss.tier)],
          stage: stage,
          isBoss: true,
        ),
      );
    }

    final range = placeRange(rules, stage.act);
    final places = range.min + rng.nextInt(range.max - range.min + 1);
    final drawn = <({EnemyData enemy, int tier})>[];
    var left = places.toDouble();
    while (left > 0) {
      final next = TierRules.drawOne(
        rules,
        pool,
        stage: stage,
        isElite: isElite,
        location: location,
        placesLeft: left,
        random: rng,
      );
      if (next == null) break;
      drawn.add(next);
      left -= footprint(next.enemy).places;
    }

    final entrants =
        isElite ? _entrantsOf([for (final next in drawn) next.enemy]) : 0;
    final eligible = [
      for (var i = 0; i < entrants; i++)
        if (drawn[i].enemy.parts == null) i,
    ];
    final champion =
        eligible.isEmpty ? null : eligible[rng.nextInt(eligible.length)];
    final scaled = scale(
      rules,
      drawn,
      stage: stage,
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
      reward: reward,
      places: places,
      enemies: scaled,
    );
  }

  /// Le plateau : cinq places, six ennemis au plus (B21, B30 ; spec P-05
  /// vague 4, A5).
  static const int boardPlaces = 5;
  static const int boardEnemies = 6;

  /// L'empreinte d'un ennemi à la composition (spec §5.4, A18) : sa place,
  /// plus celle des invoqués qu'il appellera, et autant d'ennemis ; celle de ses
  /// membres pour un porteur de `parts`, qui leur laisse la sienne (biomes,
  /// vague 4, F4).
  static ({double places, int enemies}) footprint(EnemyData data) {
    if (data.parts != null) {
      return (
        places: data.members.fold(0, (sum, member) => sum + member.place),
        enemies: data.members.length,
      );
    }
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
