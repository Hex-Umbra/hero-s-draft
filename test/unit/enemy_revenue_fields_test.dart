import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/services/game_data_loader.dart';

import 'fake_bundle.dart';

/// Le revenu d un ennemi vient de la table de recompense (spec P-05 vague 7,
/// A24 ; lot 2, C13) : son fichier n ecrit ni `xp` ni `gold`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String enemyFile(String extra) => '''
{
  "name_en": "Rat", "name_fr": "Rat",
  "maxHp": 8, "baseDamage": 3,
  "spritePath": "assets/data/enemies/rat/sprite.png",
  "shadowPath": "assets/data/enemies/rat/sprite_shadow.png",
  $extra
  "intents": [
    { "effects": [ { "type": "damage", "value": 3, "target": "hero" } ] }
  ]
}''';

  const path = 'assets/data/enemies/rat/enemy.json';

  Future<(GameDataLoader, List<EnemyData>)> load(String json) async {
    final loader = GameDataLoader(FakeBundle({path: json}));
    final enemies = await loader.loadAll<EnemyData>([
      EntitySource('assets/data/enemies/*/enemy.json', EnemyData.fromJson,
          inject: (c) => {'id': c[0]}),
    ]);
    return (loader, enemies);
  }

  test('un ennemi sans xp ni gold se charge', () async {
    final (loader, enemies) = await load(enemyFile(''));

    loader.throwIfFailed();
    expect(enemies.single.id, 'rat');
  });

  for (final field in ['xp', 'gold']) {
    test('un ennemi qui ecrit $field est refuse, nomme', () async {
      final (loader, enemies) = await load(enemyFile('"$field": 10,'));

      expect(enemies, isEmpty);
      expect(
        loader.throwIfFailed,
        throwsA(isA<Exception>().having(
          (e) => '$e',
          'message',
          allOf(contains(path), contains('`$field`')),
        )),
      );
    });
  }
}
