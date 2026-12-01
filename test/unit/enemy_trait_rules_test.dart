import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/damage_pipeline.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/enemy_trait_rules.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'intent_fixtures.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';

void main() {
  final riposte = RiposteTrait(50, [
    EnemyEffect(
      CardEffect(type: 'apply_status', value: 1, statusId: 'freeze'),
      EnemyEffectTarget.hero,
    ),
  ]);

  EnemyInstance carrier(List<EnemyTrait> traits) => EnemyInstance(
        data: EnemyData(
          id: 'kobold_eclaireur',
          maxHp: 12,
          baseDamage: 3,
          spritePath: '',
          intents: [attackIntent(3)],
          traits: traits,
        ),
        stats: EntityStats(maxPv: 12, currentPv: 12, armure: 0, might: 3),
      );

  group('Les regles des traits', () {
    test('dodgeChance : 0 sans esquive, sa chance sinon ; riposteOf', () {
      final bare = carrier(const []);
      expect(EnemyTraitRules.dodgeChance(bare), 0);
      expect(EnemyTraitRules.riposteOf(bare), isNull);

      expect(
        EnemyTraitRules.dodgeChance(carrier(const [DodgeTrait(20)])),
        20,
      );
      expect(EnemyTraitRules.riposteOf(carrier([riposte])), same(riposte));
      expect(EnemyTraitRules.dodgeChance(carrier([riposte])), 0);
    });

    test('dodges : rien sous 1 % sans tirer, le jet compare sa chance', () {
      expect(
        DamagePipeline.dodges(0, random: ScriptedRandom(const [])),
        isFalse,
      );
      expect(DamagePipeline.dodges(100), isTrue);
      expect(DamagePipeline.dodges(20, random: ScriptedRandom([19])), isTrue);
      expect(DamagePipeline.dodges(20, random: ScriptedRandom([20])), isFalse);
    });

    test('un porteur gele garde ses traits (B144)', () {
      final frozen = carrier([const DodgeTrait(20), riposte]);
      final stats = ChargeRules.pose(
        frozen.stats,
        shippedChargeCatalog()['freeze']!,
        3,
        ChargeBearer.enemy,
      );
      final held = frozen.copyWith(stats: stats);
      expect(held.skipsAction, isTrue);
      expect(EnemyTraitRules.dodgeChance(held), 20);
      expect(EnemyTraitRules.riposteOf(held), isNotNull);
    });
  });
}
