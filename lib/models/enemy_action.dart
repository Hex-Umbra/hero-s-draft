import 'enemy_instance.dart';

/// Ce que le rendu montre d'une action ennemie (spec P-05 vague 3, A12).
enum EnemyActionCue {
  strike,
  hurlSack,
  guard,
  empower,
  stunned,
  frozen,
  cancelled,

  /// Un reflet sans geste à renvoyer (biomes, vague 5, V8).
  watch;

  /// Vrai si l'action ne montre rien, ni élan, ni son, ni secousse.
  bool get isSilent =>
      this == stunned || this == cancelled || this == watch;

  /// `stunned` pour un ennemi étourdi (biomes, vague 6, W17), puis `frozen` pour un ennemi gelé, avec ou sans intention ; `cancelled` si son
  /// coup ne part pas (bestiaire, vague 10, A28) ; sinon `strike` si
  /// l'intention courante porte un `damage`, un `break_armor` ou une marque
  /// (bestiaire, vague 9, A33), ou `hurlSack` si elle fait crever un sac qui a de
  /// l'or et ses images (biomes, vague 3, M72), `guard` si elle porte de l'Armure, `empower`
  /// sinon ; `null` sans rien de tout cela : l'ennemi n'agit pas. Elle lit
  /// l'intention courante, non l'effective : les types ne dépendent pas de
  /// l'échelle. Un reflet fait exception (biomes, vague 5, V8) : ses types sont
  /// ceux des gestes qu'il renvoie, et sans geste il ne fait que regarder,
  /// `watch`. Une Trahison aussi (V12) : ses types sont ceux de la carte volée.
  static EnemyActionCue? of(EnemyInstance enemy) {
    if (enemy.isStunned) return stunned;
    if (enemy.skipsAction) return frozen;
    final written = enemy.currentIntent;
    if (written == null) return null;
    if (enemy.isCancelled) return cancelled;
    final intent = written.isReflection || written.betrays
        ? enemy.effectiveIntent!
        : written;
    if (intent.lead.isReflect) return watch;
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
/// [isReplay] : il rejoue l'attaque qui vient de partir (biomes, vague 6, W21).
class EnemyAction {
  final String enemyId;
  final EnemyActionCue cue;
  final bool isReplay;
  const EnemyAction(this.enemyId, this.cue, {this.isReplay = false});
}
