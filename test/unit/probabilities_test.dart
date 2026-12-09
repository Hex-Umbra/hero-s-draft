import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/level_up_reward_service.dart';
import 'package:roguelike_card_game/models/reward_rarity.dart';

/// Samples [LevelUpRewardService.rollRarity] (the real production code,
/// not a copy of its formula) [sampleCount] times and returns the observed
/// percentage of rolls landing on each rarity.
Map<RewardRarity, double> _sampleDraftProbabilities(
  int luck,
  bool isLevelReward, {
  int sampleCount = 20000,
}) {
  final counts = <RewardRarity, int>{for (final r in RewardRarity.values) r: 0};
  for (var i = 0; i < sampleCount; i++) {
    final rarity = LevelUpRewardService.rollRarity(
      luck,
      isLevelReward: isLevelReward,
    );
    counts[rarity] = counts[rarity]! + 1;
  }
  return counts.map((k, v) => MapEntry(k, v / sampleCount * 100));
}

void main() {
  test(
      'LevelUpRewardService.rollRarity suit les poids attendus selon la '
      'Chance et la recompense de niveau', () {
    final cases = [
      (
        luck: 0,
        isLevelReward: false,
        mythic: (0.0, 0.0),
        legendary: (2.0, 2.0),
        epic: (6.0, 2.0),
        rare: (16.0, 2.5),
        uncommon: (24.0, 2.5),
        common: (52.0, 2.5),
      ),
      (
        luck: 5,
        isLevelReward: false,
        mythic: (0.0, 0.0),
        legendary: (4.5, 2.0),
        epic: (13.5, 2.0),
        rare: (31.0, 2.5),
        uncommon: (44.0, 2.5),
        common: (7.0, 2.0),
      ),
      (
        luck: 0,
        isLevelReward: true,
        mythic: (0.5, 0.5),
        legendary: (2.0, 2.0),
        epic: (6.0, 2.0),
        rare: (16.0, 2.5),
        uncommon: (24.0, 2.5),
        common: (51.5, 2.5),
      ),
    ];
    for (final c in cases) {
      final label = 'luck = ${c.luck}, isLevelReward = ${c.isLevelReward}';
      final probs = _sampleDraftProbabilities(c.luck, c.isLevelReward);
      final expected = {
        RewardRarity.mythic: c.mythic,
        RewardRarity.legendary: c.legendary,
        RewardRarity.epic: c.epic,
        RewardRarity.rare: c.rare,
        RewardRarity.uncommon: c.uncommon,
        RewardRarity.common: c.common,
      };
      for (final MapEntry(key: rarity, value: (weight, tolerance))
          in expected.entries) {
        expect(probs[rarity], closeTo(weight, tolerance),
            reason: '$label, ${rarity.name}');
      }

      final sum = probs.values.reduce((a, b) => a + b);
      expect(sum, closeTo(100.0, 0.01), reason: label);
    }
  });

  // Les chances qu'affiche la fiche des probabilités, lues sur le tirage
  // lui-même — les poids que visent les deux premiers cas d'échantillonnage
  // ci-dessus (spec P-43 E3, §3.8, C4.7).
  group('LevelUpRewardService.slotRarityChances', () {
    double sumOf(Map<RewardRarity, double> chances) =>
        chances.values.reduce((a, b) => a + b);

    test('a Chance 0 et 5, la cascade se lit de la legendaire a la commune',
        () {
      final cases = {
        0: {
          RewardRarity.legendary: 2.0,
          RewardRarity.epic: 6.0,
          RewardRarity.rare: 16.0,
          RewardRarity.uncommon: 24.0,
          RewardRarity.common: 52.0,
        },
        5: {
          RewardRarity.legendary: 4.5,
          RewardRarity.epic: 13.5,
          RewardRarity.rare: 31.0,
          RewardRarity.uncommon: 44.0,
          RewardRarity.common: 7.0,
        },
      };
      for (final MapEntry(key: luck, value: expected) in cases.entries) {
        final chances = LevelUpRewardService.slotRarityChances(luck);

        expect(chances, expected, reason: 'Chance $luck');
        expect(sumOf(chances), 100.0, reason: 'Chance $luck');
      }
    });

    test('a Chance 20, la cascade tronque : 12 / 36 / 52 / 0 / 0', () {
      final chances = LevelUpRewardService.slotRarityChances(20);

      expect(chances, {
        RewardRarity.legendary: 12.0,
        RewardRarity.epic: 36.0,
        RewardRarity.rare: 52.0,
        RewardRarity.uncommon: 0.0,
        RewardRarity.common: 0.0,
      });
      expect(chances.keys, isNot(contains(RewardRarity.mythic)));
      expect(sumOf(chances), 100.0);
    });
  });
}
