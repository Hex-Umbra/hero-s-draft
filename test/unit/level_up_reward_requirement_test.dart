import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/level_up_reward_service.dart';
import 'package:roguelike_card_game/models/data/level_up_reward_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// *Affinité* n'est pas tirée quand le passif actif ne déclare pas de Maîtrise
/// (spec P-41, §8.2).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<LevelUpRewardData> rewards;

  setUpAll(() async {
    rewards = (await loadGameDataRegistry(rootBundle)).levelUpRewards;
  });

  PassiveData passif({PassiveMastery? mastery}) => PassiveData(
        id: 'ward',
        nameEn: 'Ward',
        nameFr: 'Garde',
        trigger: RelicTrigger.endOfTurn,
        effectType: 'gain_armor',
        value: 2,
        mastery: mastery,
      );

  const bloc = PassiveMastery(
    field: 'value',
    perPoint: 1,
    descriptionEn: '+{amount} Block at end of turn',
    descriptionFr: '+{amount} Armure en fin de tour',
  );

  Set<String> tirees({PassiveData? activePassive}) {
    final vues = <String>{};
    for (var i = 0; i < 2000; i++) {
      for (final choix in LevelUpRewardService.generateChoices(
        rewards: rewards,
        luck: 0,
        activePassive: activePassive,
      )) {
        if (choix.data.pool == RewardPool.draft) vues.add(choix.data.id);
      }
    }
    return vues;
  }

  test('isAvailableWith lit l exigence sans passer par le tirage : '
      'Transcendance suit le fait de la rune, Affinite la Maitrise du passif, '
      'une recompense sans exigence est toujours disponible', () {
    final cases = [
      (name: 'Transcendance sans rune', id: 'transcendence', passive: null, rune: false, available: false),
      (name: 'Transcendance avec rune', id: 'transcendence', passive: null, rune: true, available: true),
      (name: 'Affinite, passif a Maitrise', id: 'affinity', passive: passif(mastery: bloc), rune: false, available: true),
      (name: 'Affinite, passif sans Maitrise, rune', id: 'affinity', passive: passif(), rune: true, available: false),
      (name: 'Affinite, passif sans Maitrise', id: 'affinity', passive: passif(), rune: false, available: false),
      (name: 'Affinite sans passif', id: 'affinity', passive: null, rune: false, available: false),
      (name: 'Vitalite sans passif', id: 'vitality', passive: null, rune: false, available: true),
    ];
    for (final c in cases) {
      final reward = rewards.firstWhere((r) => r.id == c.id);
      expect(
        reward.isAvailableWith(c.passive, hasRaisableRune: c.rune),
        c.available,
        reason: c.name,
      );
    }
  });

  test('generateChoices sous forceLegendary sort Transcendance avec une rune '
      'a relever, jamais sans', () {
    List<String> mythicsOf({required bool hasRaisableRune}) => [
          for (final choice in LevelUpRewardService.generateChoices(
            rewards: rewards,
            luck: 0,
            forceLegendary: true,
            hasRaisableRune: hasRaisableRune,
          ).skip(3))
            choice.data.id,
        ];

    expect(mythicsOf(hasRaisableRune: true),
        ['wisdom', 'lucky_clover', 'mirror', 'transcendence']);
    expect(mythicsOf(hasRaisableRune: false),
        ['wisdom', 'lucky_clover', 'mirror']);
  });

  test('un passif sans Maitrise retire l Affinite de la table', () {
    final vues = tirees(activePassive: passif());
    expect(vues, isNot(contains('affinity')));
    // Les quatre autres restent : la table rétrécit, elle ne se vide pas.
    expect(
      vues,
      {'vitality', 'sharpening', 'precision', 'ferocity'},
    );
  });

  test('sans passif actif du tout, l Affinite n est pas tiree non plus', () {
    // Une récompense de Maîtrise sans passif est tout aussi inerte : c'est le
    // même cas (décision 2 du plan).
    expect(tirees(), isNot(contains('affinity')));
  });
}
