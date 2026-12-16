import 'package:roguelike_card_game/models/data/enemy_data.dart';

import 'intent_fixtures.dart';

/// Le boss de test : sans phase, une seule attaque, pour ouvrir un nœud de
/// boss, qui ne tire que des boss.
final EnemyData bossTest = EnemyData(
  id: 'boss_test',
  maxHp: 60,
  baseDamage: 6,
  spritePath: 'boss_test.png',
  boss: 'foret',
  headPath: 'boss_test_head.png',
  intents: [attackIntent(6)],
);
