import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

/// Les intentions d'un effet que les tests construisent (spec P-05 vague 3,
/// §10) : une attaque vers le héros, de l'Armure sur soi, la Puissance sur soi
/// pour tout le combat — les trois lignes de `EnemyEffect.castable`.
EnemyIntent attackIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value),
        EnemyEffectTarget.hero,
      ),
    ]);

EnemyIntent guardIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'armor', value: value),
        EnemyEffectTarget.self,
      ),
    ]);

EnemyIntent mightIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(
          type: 'apply_status',
          value: value,
          statusId: 'might',
          duration: 99,
        ),
        EnemyEffectTarget.self,
      ),
    ]);
