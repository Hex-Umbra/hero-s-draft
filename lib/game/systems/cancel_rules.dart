import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';

/// Les règles pures du coup annulé (bestiaire, vague 10, A28, A29) : un coup
/// dont l'intention porte `needs` ne part que si l'ennemi a encore, à la fin du
/// tour du joueur, ce qu'elle exige.
abstract final class CancelRules {
  /// [enemies] réglés : chacun annulé ou non selon ce qu'il a à cet instant.
  /// `CombatController` l'applique à chaque écriture du tour du joueur, et à
  /// aucune autre : l'ouverture de la phase ennemie met l'Armure à 0 sans rien
  /// annuler. Rend [enemies] même, sans copie, quand rien ne change.
  static List<EnemyInstance> settle(List<EnemyInstance> enemies) {
    List<EnemyInstance>? settled;
    for (final (i, enemy) in enemies.indexed) {
      final cancelled = _lacksNeed(enemy);
      if (cancelled == enemy.isCancelled) continue;
      settled ??= List.of(enemies);
      settled[i] = enemy.copyWith(isCancelled: cancelled);
    }
    return settled ?? enemies;
  }

  static bool _lacksNeed(EnemyInstance enemy) =>
      switch (enemy.currentIntent?.needs) {
        null => false,
        IntentNeed.armor => enemy.stats.armure <= 0,
      };

  /// Vrai si l'Armure de [after] vient de casser depuis [before], le même
  /// ennemi plus tôt : son coup s'annule, l'intention restée la même, et il
  /// vit (B315). Faux pour un coup annoncé sans Armure, qui naît annulé.
  static bool gaveWay(EnemyInstance before, EnemyInstance after) =>
      after.isCancelled &&
      !before.isCancelled &&
      before.stats.armure > 0 &&
      identical(before.currentIntent, after.currentIntent) &&
      after.stats.currentPv > 0;
}
