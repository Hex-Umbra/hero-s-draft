import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/missing_save_item.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/forge_upgrade_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';

void main() {
  group('Catalog getById helpers', () {
    setUp(() {
      GameDataRegistry(
        enemies: [],
        heroes: [],
        cards: [
          const CardData(
            id: 'strike_basic',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [],
          ),
        ],
        events: [],
        passives: [
          const PassiveData(
            id: 'regen_armor',
            trigger: RelicTrigger.endOfTurn,
            effectType: 'gain_armor',
            value: 2,
          ),
        ],
        relics: [
          const RelicData(
            id: 'kunai',
            trigger: RelicTrigger.onAttackPlayed,
            effectType: 'kunai_charge',
            value: 1,
            rarity: RelicRarity.rare,
            emoji: '🗡️',
          ),
        ],
        forgeUpgrades: [],
      );
    });

    test('getById trouve un id du catalogue et rend null pour un id inconnu',
        () {
      final cases = <(String, String, String? Function(String))>[
        ('CardData', 'strike_basic', (id) => CardData.getById(id)?.id),
        ('RelicData', 'kunai', (id) => RelicData.getById(id)?.id),
        ('PassiveData', 'regen_armor', (id) => PassiveData.getById(id)?.id),
      ];
      for (final (catalog, known, lookup) in cases) {
        expect(lookup(known), known, reason: '$catalog : id existant');
        expect(lookup('does_not_exist'), isNull,
            reason: '$catalog : id inconnu');
      }
    });
  });

  group('ForgeUpgradeData.filterValidRefs', () {
    setUp(() {
      GameDataRegistry(
        enemies: [],
        heroes: [],
        cards: [],
        events: [],
        passives: [],
        relics: [],
        forgeUpgrades: [
          const ForgeUpgradeData(
            id: 'enduring',
            nameEn: 'Enduring',
            nameFr: 'Increvable',
            descriptionEn: 'Never exhausts.',
            descriptionFr: "N'est jamais épuisée.",
            icon: 'shield_rounded',
            color: 'blueAccent',
          ),
        ],
      );
    });

    test('keeps refs whose id resolves and drops refs whose id does not', () {
      final (kept, missing) = ForgeUpgradeData.filterValidRefs([
        'enduring:1',
        'removed_upgrade:2',
      ]);

      expect(kept, ['enduring:1']);
      expect(missing, [
        const MissingSaveItem(
          id: 'removed_upgrade',
          nameFr: 'removed_upgrade',
          nameEn: 'removed_upgrade',
          category: 'forgeUpgrade',
        ),
      ]);
    });

    test('handles a null input list gracefully', () {
      final (kept, missing) = ForgeUpgradeData.filterValidRefs(null);
      expect(kept, isEmpty);
      expect(missing, isEmpty);
    });
  });
}
