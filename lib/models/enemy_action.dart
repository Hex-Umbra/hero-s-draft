import 'enemy_instance.dart';

/// Ce que le rendu montre d'une action ennemie (spec P-05 vague 3, A12).
enum EnemyActionCue {
  strike,
  hurlSack,
  guard,
  empower,
  frozen,
  cancelled;

  /// `frozen` pour un ennemi gelé, avec ou sans intention ; `cancelled` si son
  /// coup ne part pas (bestiaire, vague 10, A28) ; sinon `strike` si
  /// l'intention courante porte un `damage`, un `break_armor` ou une marque
  /// (bestiaire, vague 9, A33), ou `hurlSack` si elle fait crever un sac qui a de
  /// l'or et ses images (biomes, vague 3, M72), `guard` si elle porte de l'Armure, `empower`
  /// sinon ; `null` sans intention ni gel : l'ennemi n'agit pas. Elle lit
  /// l'intention courante, non l'effective : les types ne dépendent pas de
  /// l'échelle.
  static EnemyActionCue? of(EnemyInstance enemy) {
    if (enemy.skipsAction) return frozen;
    final intent = enemy.currentIntent;
    if (intent == null) return null;
    if (enemy.isCancelled) return cancelled;
    final types = [for (final effect in intent.effects) effect.effect.type];
    if (types.contains('damage') ||
        types.contains('break_armor') ||
        intent.effects.any((effect) => effect.isMark)) {
      if (enemy.loot > 0 &&
          enemy.data.sack?.images != null &&
          intent.effects.any((effect) => effect.isSackBurst)) {
        return hurlSack;
      }
      return strike;
    }
    if (types.contains('armor')) return guard;
    return empower;
  }
}

/// Une action de la phase ennemie : qui agit, et ce que le rendu en montre.
class EnemyAction {
  final String enemyId;
  final EnemyActionCue cue;
  const EnemyAction(this.enemyId, this.cue);
}
