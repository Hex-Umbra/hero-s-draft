import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/level_up_reward_service.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/level_up_reward_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/reward_rarity.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Chaque récompense de niveau monte la stat que sa donnée désigne
/// (spec P-41, §8.1).
///
/// L'ancienne version composait sept accumulateurs dans `DraftScreen` : une
/// stat ajoutée sans être appliquée n'aurait fait rougir personne. Le `switch`
/// exhaustif sur `RewardStat` ne compile plus dans ce cas, et ce fichier
/// vérifie la correspondance stat par stat.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, LevelUpRewardData> byId;

  setUpAll(() async {
    byId = {
      for (final r in (await loadGameDataRegistry(rootBundle)).levelUpRewards)
        r.id: r,
    };
  });

  DraftChoice choice(String id, RewardRarity rarity) {
    final data = byId[id]!;
    return DraftChoice(data: data, rarity: rarity, amount: data.amountFor(rarity));
  }

  const paladin = HeroData(
    id: 'paladin',
    nameFr: 'Le Paladin',
    nameEn: 'Paladin',
    classCard: 'paladin.png',
    maxHp: 100,
    maxMana: 3,
  );

  ProviderContainer freshRun() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(runProvider.notifier).startNewRun(paladin);
    return container;
  }

  test('chaque récompense de stat monte sa stat de son montant, la Férocité en '
      'points de pourcentage divisés par 100', () {
    final cases = <({
      String id,
      RewardRarity rarity,
      double scale,
      Map<String, num Function(EntityStats)> stats,
    })>[
      (
        id: 'vitality',
        rarity: RewardRarity.epic,
        scale: 1,
        stats: {
          'PV max': (s) => s.maxPv,
          'PV courants': (s) => s.currentPv,
        },
      ),
      (
        id: 'sharpening',
        rarity: RewardRarity.rare,
        scale: 1,
        stats: {'Puissance': (s) => s.might},
      ),
      (
        id: 'affinity',
        rarity: RewardRarity.legendary,
        scale: 1,
        stats: {'Maîtrise': (s) => s.mastery},
      ),
      (
        id: 'wisdom',
        rarity: RewardRarity.mythic,
        scale: 1,
        stats: {'mana max': (s) => s.maxMana},
      ),
      (
        id: 'precision',
        rarity: RewardRarity.epic,
        scale: 1,
        stats: {'chance de critique': (s) => s.critChance},
      ),
      (
        id: 'ferocity',
        rarity: RewardRarity.rare,
        scale: 0.01,
        stats: {'multiplicateur de critique': (s) => s.critMultiplier},
      ),
      (
        id: 'lucky_clover',
        rarity: RewardRarity.mythic,
        scale: 1,
        stats: {'Chance': (s) => s.luck},
      ),
    ];
    for (final c in cases) {
      final container = freshRun();
      final picked = choice(c.id, c.rarity);
      final avant = container.read(runProvider).heroStats;

      container.read(runProvider.notifier).applyLevelUpReward(picked);

      final apres = container.read(runProvider).heroStats;
      expect(picked.amount, greaterThan(0), reason: c.id);
      for (final MapEntry(key: name, value: read) in c.stats.entries) {
        expect(
          read(apres),
          closeTo(read(avant) + picked.amount * c.scale, 0.0001),
          reason: '${c.id} : $name',
        );
      }
    }
  });

  test('le Miroir ne touche aucune stat', () {
    final container = freshRun();
    final avant = container.read(runProvider).heroStats;

    container
        .read(runProvider.notifier)
        .applyLevelUpReward(choice('mirror', RewardRarity.mythic));

    final apres = container.read(runProvider).heroStats;
    expect(apres.maxPv, avant.maxPv);
    expect(apres.might, avant.might);
    expect(apres.mastery, avant.mastery);
    expect(apres.maxMana, avant.maxMana);
    expect(apres.luck, avant.luck);
    expect(apres.critChance, avant.critChance);
    expect(apres.critMultiplier, avant.critMultiplier);
  });
}
