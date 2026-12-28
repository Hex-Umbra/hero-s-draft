import 'dart:math';

import '../../models/act_stage.dart';
import '../../models/data/encounter_rules_data.dart';
import '../../models/data/enemy_data.dart';
import 'biome_rules.dart';
import 'encounter_system.dart';

/// Les règles pures du tirage (biomes, vague 1, L16 à L20, L30) : les tiers que
/// veut un nœud, qui répond à un tier, et l'ennemi d'une place. Le tier voulu d'un ennemi moins son tier naturel : les tiers
/// qu'il gravit, promu.
abstract final class TierRules {
  /// La ligne de la table des tiers que lit l'acte [act] : celle de sa boucle,
  /// la dernière au-delà (M27). La finale compte comme un acte (A6) : son numéro
  /// la met à la ligne d'après celle de la boucle accomplie.
  static Map<int, double> _lineAt(EncounterRulesData rules, int act) {
    final loop = BiomeRules.positionAt(act, rules.loop).loop;
    return rules.tierTable[min(loop, rules.tierTable.length) - 1];
  }

  /// La part de chaque tier voulu à un nœud de l'acte [stage], de somme 1 : la
  /// part sous le tier 1 revient au tier 1 (M11), puis l'élite monte le tout de
  /// son décalage (M14, M28).
  static Map<int, double> tierSharesAt(
    EncounterRulesData rules,
    ActStage stage, {
    bool isElite = false,
  }) {
    final raise = isElite ? rules.eliteTierOffset : 0;
    final shares = <int, double>{};
    for (final MapEntry(key: offset, value: share)
        in _lineAt(rules, stage.act).entries) {
      final tier = max(1, stage.level + offset) + raise;
      shares[tier] = (shares[tier] ?? 0) + share;
    }
    return shares;
  }

  /// Le plancher de l'acte [stage] (M25) : le tier le plus bas que son combat
  /// veut. L'élite a le même (M32).
  static int floorAt(EncounterRulesData rules, ActStage stage) =>
      tierSharesAt(rules, stage).keys.reduce(min);

  /// Le tier sous lequel se tire un ennemi du tier [tier] (M15) : le sien, ou
  /// le plancher [floor] s'il est dessous.
  static int effectiveTier(int tier, {required int floor}) => max(tier, floor);

  /// Ceux de [drawable] qui répondent au tier voulu [tier] (L18) : ceux de ce
  /// tier effectif ; au-dessus de l'échelle et du plancher, ceux du tier
  /// naturel le plus haut (M17, M34). [drawable] est tout ce que le jeu tire,
  /// jamais un lieu seul ni les seuls qui tiennent : l'échelle s'y lit.
  static List<EnemyData> answering(
    int tier,
    Iterable<EnemyData> drawable, {
    required int floor,
  }) {
    final top = drawable.fold(0, (top, enemy) => max(top, enemy.tier));
    final beyond = tier > max(top, floor);
    return [
      for (final enemy in drawable)
        if (beyond
            ? enemy.tier == top
            : effectiveTier(enemy.tier, floor: floor) == tier)
          enemy,
    ];
  }

  /// La part des ennemis de l'acte [act] tirée dans tous les biomes (M18) :
  /// celle de départ, plus la hausse de chaque boucle accomplie, 1 au plus.
  static double everywhereShareAt(EncounterRulesData rules, int act) {
    final loop = BiomeRules.positionAt(act, rules.loop).loop;
    final EverywhereShare(:start, :perLoop) = rules.everywhere;
    return min(1.0, start + (loop - 1) * perLoop);
  }

  /// Vrai si [enemy] ne vit que dans le lieu de [finale] : il n'en sort jamais
  /// (biomes, vague 6, W3).
  static bool belongsToFinale(EnemyData enemy, FinaleRules? finale) =>
      finale != null &&
      enemy.locations.isNotEmpty &&
      enemy.locations.every((id) => id == finale.location);

  /// L'ennemi d'une place à un nœud de l'acte [stage], joué à [location], et le
  /// tier voulu sous lequel il est tiré ; nul si rien ne tient dans
  /// [placesLeft].
  ///
  /// L'ordre de M19 : le tier voulu, parmi ceux qu'un ennemi tient quelque part
  /// dans la place (L19) ; la provenance, le lieu ou tous les biomes (M18), le
  /// lieu cédant à tous quand personne n'y répond (M19, M36) ; puis l'ennemi,
  /// uniforme. Chaque place tirée prend trois tirages de [random], un par choix,
  /// même certain ; une place qui reste vide, aucun.
  ///
  /// Tous les biomes sont ceux de l'ordre (L20). Un ennemi sans biome vit
  /// partout, et tous vivent au lieu quand [location] est nul (L30). Les boss et
  /// les invoqués de [pool] ne comptent pas.
  ///
  /// Dans la finale, les siens seuls se tirent (A11), et tous répondent à chaque
  /// tier voulu, sous le leur compris (M121) ; ailleurs, aucun des siens (biomes,
  /// vague 6, W3).
  static ({EnemyData enemy, int tier})? drawOne(
    EncounterRulesData rules,
    Iterable<EnemyData> pool, {
    required ActStage stage,
    bool isElite = false,
    required String? location,
    required double placesLeft,
    required Random random,
  }) {
    bool isLocal(EnemyData enemy) =>
        location == null ||
        enemy.locations.isEmpty ||
        enemy.locations.contains(location);
    final drawable = [
      for (final enemy in pool)
        if (EncounterSystem.isDrawable(enemy) &&
            (stage.isFinale
                ? enemy.locations.contains(location)
                : !belongsToFinale(enemy, rules.finale) &&
                    (isLocal(enemy) ||
                        enemy.locations.any(rules.loop.order.contains))))
          enemy,
    ];
    final floor = floorAt(rules, stage);
    final shares = tierSharesAt(rules, stage, isElite: isElite);
    final fitting = {
      for (final tier in shares.keys)
        tier: [
          for (final enemy in stage.isFinale
              ? drawable
              : answering(tier, drawable, floor: floor))
            if (EncounterSystem.footprint(enemy).places <= placesLeft) enemy,
        ],
    }..removeWhere((_, enemies) => enemies.isEmpty);
    if (fitting.isEmpty) return null;

    final tier = _tierOf(
      {for (final tier in fitting.keys) tier: shares[tier]!},
      random,
    );
    final everywhere = random.nextDouble() < everywhereShareAt(rules, stage.act);
    final locals = fitting[tier]!.where(isLocal).toList();
    final candidates =
        everywhere || locals.isEmpty ? fitting[tier]! : locals;
    return (enemy: candidates[random.nextInt(candidates.length)], tier: tier);
  }

  /// Un tier de [shares], selon sa part de leur somme.
  static int _tierOf(Map<int, double> shares, Random random) {
    final total = shares.values.fold<double>(0, (sum, share) => sum + share);
    var roll = random.nextDouble() * total;
    for (final MapEntry(key: tier, value: share) in shares.entries) {
      roll -= share;
      if (roll < 0) return tier;
    }
    return shares.keys.last;
  }
}
