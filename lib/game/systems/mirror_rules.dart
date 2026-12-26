import '../../models/data/gesture_table.dart';
import '../../models/effective_card.dart';
import '../../models/enemy_instance.dart';

/// La règle pure du miroir (biomes, vague 5, V7) : ce que son porteur note de
/// chaque carte et signature jouée. `EnemyInstance` en retient les derniers
/// gestes et les fige à l'annonce.
abstract final class MirrorRules {
  /// [enemies], le geste de [played] noté par chaque porteur d'un `mirror`.
  /// Rend [enemies] même quand il n'y en a aucun.
  static List<EnemyInstance> watching(
    List<EnemyInstance> enemies,
    EffectiveCard played,
  ) {
    bool watches(EnemyInstance enemy) => enemy.data.mirror != null;
    if (!enemies.any(watches)) return enemies;
    final gesture = CardGesture.of(played);
    return [
      for (final enemy in enemies)
        watches(enemy)
            ? enemy.copyWith(watched: [...enemy.watched, gesture])
            : enemy,
    ];
  }
}
