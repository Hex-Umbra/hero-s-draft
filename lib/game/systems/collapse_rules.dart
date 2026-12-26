import 'dart:math' show max, min;

import '../../models/enemy_instance.dart';
import '../../models/fallen_enemy.dart';
import 'stat_gains.dart';

/// Les règles pures de la chute en pièces (biomes, vague 2, C18 à C22) : qui
/// tombe, ce qu'il perd en tombant, et ce que chaque pièce brisée lui coûte
/// quand il se relève. `CombatController` fait entrer les pièces et compte les
/// brisées ; `TurnPhaseManager` le relève.
abstract final class CollapseRules {
  /// Vrai si [enemy], à 0 PV, tombe en pièces au lieu de mourir : il porte un
  /// `collapse`, et ne s'est jamais relevé.
  static bool falls(EnemyInstance enemy) =>
      enemy.data.collapse != null && !enemy.hasRisen;

  /// [enemy] tombé : ses statuts, ses charges, son Armure et son intention
  /// perdus (C18), ses Contrats éteints (vague 4, F22), les gestes de son miroir
  /// oubliés (vague 5, V7).
  static EnemyInstance stripped(EnemyInstance enemy) => enemy.copyWith(
        stats: enemy.stats.clearCombatEffects().copyWith(armure: 0),
        ledger: enemy.ledger.voided(),
        watched: const [],
        clearStolen: true,
        clearIntent: true,
      );

  /// [board], chaque ennemi de [rising] relevé à la place de ses pièces encore
  /// debout, qui partent (C22).
  static List<EnemyInstance> withRisen(
    List<EnemyInstance> board,
    Iterable<FallenEnemy> rising,
  ) {
    final placed = <String>{};
    return [
      for (final enemy in board)
        if (rising.where((f) => f.holds(enemy.id)).firstOrNull
            case final fallen?) ...[
          if (placed.add(fallen.enemy.id)) _risen(fallen),
        ] else
          enemy,
    ];
  }

  /// Celui de [fallen] qui se relève (C22) : le même, à la part de ses PV max
  /// que ses pièces brisées lui laissent, ses coups et sa Puissance de frappe
  /// réduits de même, et prêt à annoncer la première intention du cycle de sa
  /// phase. De deux pièces qui coûtent la même chose, la plus petite part
  /// l'emporte ; les Armures de ses pièces entières s'ajoutent.
  static EnemyInstance _risen(FallenEnemy fallen) {
    final enemy = fallen.enemy;
    final broken = fallen.brokenPieces;
    final hpShare = _leastShare(
      enemy.data.collapse!.share,
      broken.map((piece) => piece.brokenShare),
    );
    final attackShare =
        _leastShare(100, broken.map((piece) => piece.brokenAttack));
    return enemy.copyWith(
      stats: enemy.stats.copyWith(
        currentPv: max(1, (enemy.stats.maxPv * hpShare / 100).round()),
        might: EnemyInstance.shareOfBlow(enemy.stats.might, attackShare),
      ),
      brokenPieces: [for (final piece in broken) piece.enemyId],
      attackShare: attackShare,
      standingArmor: [
        for (final MapEntry(key: id, value: piece) in fallen.pieces.entries)
          if (!fallen.brokenIds.contains(id))
            piece.armorAt(enemy.hpCoefficient),
      ].fold<int>(0, (sum, armor) => sum + armor),
      intentStep: enemy.data.openingAt(enemy.phaseIndex).length,
    );
  }

  static int _leastShare(int whole, Iterable<int?> costs) =>
      costs.nonNulls.fold(whole, min);

  /// [enemy] recouvert de l'Armure de ses pièces entières, la phase ennemie
  /// finie (C22) ; lui-même s'il n'en a pas.
  static EnemyInstance covered(EnemyInstance enemy) => enemy.standingArmor == 0
      ? enemy
      : enemy.copyWith(
          stats: StatGains.apply(
            enemy.stats,
            StatGain(GainResource.armor, enemy.standingArmor, GainSource.status),
            const [],
          ),
        );
}
