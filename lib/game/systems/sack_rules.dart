import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';

/// Les règles pures du sac (biomes, vague 3, M57, M65) : ce que l'or volé, le
/// `loot` du porteur, rend au héros. Le contrôleur le rend, le plateau l'écrit.
abstract final class SackRules {
  /// Vrai si [enemy] porte un sac : son butin revient au héros.
  static bool bears(EnemyInstance enemy) =>
      enemy.data.traits.any((trait) => trait is SackTrait);

  /// L'or que rend un sac de [coins] pièces qui crève : la moitié, la pièce
  /// impaire au héros ; le reste est perdu.
  static int returnedOnBurst(int coins) => (coins + 1) ~/ 2;

  /// L'or que rend [enemy] en mourant : tout son sac ; 0 sans lui, son butin
  /// meurt avec lui (B57).
  static int returnedOnDeath(EnemyInstance enemy) =>
      bears(enemy) ? enemy.loot : 0;
}
