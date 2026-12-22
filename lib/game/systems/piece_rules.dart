import '../../models/data/enemy_piece.dart';
import '../../models/enemy_instance.dart';

/// Les règles pures des pièces de décor d'un ennemi (biomes, vague 3, E23,
/// M72) : lesquelles se montrent, et lesquelles tombent.
abstract final class PieceRules {
  /// Les pièces que montre [enemy], dans l'ordre du dessin : celles de sa
  /// phase, de son abri et de son or. [sackAway] vrai, son sac n'est plus dans
  /// ses mains : aucune de celles qui suivent l'or.
  static List<EnemyPiece> shown(EnemyInstance enemy, {bool sackAway = false}) =>
      [
        for (final piece in enemy.data.pieces)
          if (piece.belongsTo(enemy.phaseIndex) &&
              switch (piece.when) {
                null => true,
                PieceMoment.sheltered => enemy.isSheltered,
                PieceMoment.exposed => !enemy.isSheltered,
              } &&
              !(sackAway && piece.readsLoot) &&
              enemy.loot >= (piece.lootFrom ?? 0) &&
              (piece.lootBelow == null || enemy.loot < piece.lootBelow!))
            piece,
      ];

  /// Celles de [before] qui tombent quand [after] les remplace dans la phase
  /// [phase] : la phase les ôte, et leur image ne reste pas. Les autres
  /// s'échangent net.
  static List<EnemyPiece> falling(
    List<EnemyPiece> before,
    List<EnemyPiece> after, {
    required int phase,
  }) =>
      [
        for (final piece in before)
          if (!piece.belongsTo(phase) &&
              !after.any((other) => other.path == piece.path))
            piece,
      ];
}
