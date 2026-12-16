import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';

/// Les intentions d'un effet que les tests construisent (spec P-05 vague 3,
/// §10) : une attaque vers le héros, de l'Armure sur soi, la Puissance sur soi
/// pour tout le combat — les trois têtes de `EnemyEffect.castable`.
EnemyIntent attackIntent(int value) => EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value),
        EnemyEffectTarget.hero,
      ),
    ]);

/// Un coup perçant (spec P-05 vague 6, A27) : [pierce] % de l'Armure du
/// héros ignorée, à chacun de ses [hits] coups.
EnemyIntent pierceIntent(int value, {int hits = 1, int pierce = 100}) =>
    EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'damage', value: value, hits: hits),
        EnemyEffectTarget.hero,
        pierce: pierce,
      ),
    ]);

/// Un élan (bestiaire, vague 9, A4) : sans montant, celui du coup qui le suit
/// se lit sur l'instance.
EnemyIntent windUpIntent() => const EnemyIntent([
      EnemyEffect(
        CardEffect(type: 'wind_up', value: 0),
        EnemyEffectTarget.self,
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
