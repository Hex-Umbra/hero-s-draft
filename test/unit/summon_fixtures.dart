import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

import 'intent_fixtures.dart';

/// Les ennemis de test de la vague 5 : chacun porte un `spritePath` et un
/// `shadowPath`, que `EnemyData.fromJson` exige quand un test relit la donnée.

/// Une intention d'un seul effet `damage` vers le héros, [hits] coups de
/// [value] dégâts.
EnemyIntent multiHitIntent(int value, int hits) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value, hits: hits),
        EnemyEffectTarget.hero,
      ),
    ]);

/// Le Loup de test : 18 PV, 6 de base, 20 % de critique, une morsure à deux
/// coups de 3 puis un croc de 9.
final EnemyData wolfTest = EnemyData(
  id: 'wolf_test',
  nameFr: 'Loup',
  nameEn: 'Wolf',
  maxHp: 18,
  baseDamage: 6,
  spritePath: 'wolf_test.png',
  shadowPath: 'wolf_test_shadow.png',
  critChance: 20,
  intents: [multiHitIntent(3, 2), attackIntent(9)],
);

/// Un [data] tel que le combat le fait entrer : PV et Puissance de l'acte
/// [act], niveau d'ennemi 1, ni boss ni élite ; [id] remplace l'id tiré.
EnemyInstance instance(EnemyData data, {String? id, int act = 1}) =>
    CombatController.scaledEnemy(
      data,
      enemyLevel: 1,
      act: act,
      isBoss: false,
      isElite: false,
    ).copyWith(id: id);
