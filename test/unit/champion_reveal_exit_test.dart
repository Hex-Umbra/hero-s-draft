import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/components/visual_effects/champion_reveal_effect.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/systems/champion_reveal.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'shipped_data.dart';
import 'sprite_metrics_fixture.dart';
import 'tier_mark_fixture.dart';

const _slime = EnemyData(
  id: 'slime',
  nameEn: 'Slime',
  maxHp: 18,
  baseDamage: 4,
  spritePath: 'slime.png',
  shadowPath: 'slime_shadow.png',
);

/// Les sorties de la selection du champion (spec P-05 vague 7, B2, B8) : un
/// jeu monte sans ecran, ses ennemis charges, et un compteur sur
/// `onChampionRevealEnd`. Chaque sortie rend la main une fois, et une
/// selection remplacee ne la rend pas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final EncounterRulesData rules = shippedEncounterRules();

  // Le deroule le plus long des departs possibles a trois entrants : un pas
  // au-dela le finit quel que soit le tirage.
  final longest = [
    for (var start = 0; start < 3; start++)
      ChampionReveal.plan(rules.championReveal, entrants: 3, startIndex: start)
          .handAt,
  ].reduce(max);
  final pastEnd = longest + 1;
  // Un pas que tout deroule depasse : la selection est en cours.
  const midway = 0.05;

  late HerosDraftGame game;
  late int calls;
  late EnemyCard champion;

  EnemyCard enemy(String id, {bool isChampion = false}) => EnemyCard(
        instance: EnemyInstance(
          id: id,
          data: _slime,
          stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
          isChampion: isChampion,
        ),
        metrics: testMetrics(),
        markPath: testMarkPath(1),
        markPixels: testMarkPixels(1),
        onTapEnemy: (_, _) {},
      );

  Iterable<ChampionRevealEffect> reveals() =>
      game.children.whereType<ChampionRevealEffect>();

  setUp(() async {
    calls = 0;
    game = HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: const [],
      chargeCatalog: const ChargeCatalog.empty(),
      tierMarks: testTierMarks(),
      encounterRules: rules,
      onChampionRevealEnd: () => calls++,
      isCombatEnded: () => false,
      onEnemiesDead: () {},
      onPhaseChanged: (_) {},
      onShowTooltip: (_, _, _, _) {},
      onHideTooltip: () {},
      onPlayCard: (_, _) => false,
      onResolveEnemyIntent: (_) {},
      onEnemyActions: () => const [],
      onStrikeNextMark: () => false,
      onStartEnemyTurn: () => false,
      onResolveFireWave: () => false,
      onResolveEnemyStatuses: () {},
      onCloseEnemyPhase: () => false,
      onEndEnemyTurn: () {},
      onSelectEnemy: (_) {},
      onUpdateEnemyStats: (_, _) {},
      onInspectionChanged: (_) {},
    )..onGameResize(Vector2(1280, 800));
    final image = await createTestImage(width: 2, height: 2);
    game.images.add(_slime.spritePath, image);
    game.images.add(_slime.shadowPath, image);
    game.images.add(testMarkPath(1), image);
    // Monte le jeu sans ecran, par les membres internes de Flame.
    // ignore: invalid_use_of_internal_member
    await game.load();
    // ignore: invalid_use_of_internal_member
    game.mount();
    champion = enemy('champion', isChampion: true);
    final cards = [enemy('a'), champion, enemy('b')];
    for (final card in cards) {
      await game.add(card);
    }
    game.enemyCards = cards;
    game.update(0);
    await game.ready();
  });

  test('le deroule fini rend la main une fois', () {
    game.beginChampionReveal(champion);
    game.update(midway);
    expect(reveals(), hasLength(1));
    expect(calls, 0);

    game.update(pastEnd);
    game.update(0);

    expect(calls, 1);
    expect(reveals(), isEmpty);
  });

  test('arretee en cours, elle rend la main une fois, et rien a son terme', () {
    game.beginChampionReveal(champion);
    game.update(midway);

    game.endChampionReveal();
    expect(calls, 1);

    game.update(pastEnd);
    game.update(0);
    expect(calls, 1);
    expect(reveals(), isEmpty);
  });

  test('le champion mort en cours : la main rendue une fois, sa marque eteinte',
      () {
    game.beginChampionReveal(champion);
    game.update(midway);

    champion.playDeath();
    game.update(midway);

    expect(calls, 1);
    expect(champion.championMarkPulse, isNull);

    game.update(pastEnd);
    expect(calls, 1);
  });

  test('l effet retire en cours rend la main une fois', () {
    game.beginChampionReveal(champion);
    game.update(midway);

    reveals().single.removeFromParent();
    game.update(0);

    expect(calls, 1);
    expect(reveals(), isEmpty);

    game.update(pastEnd);
    expect(calls, 1);
  });

  test('une seconde selection pendant la premiere : la premiere se tait, la '
      'seconde rend la main a son terme', () {
    game.beginChampionReveal(champion);
    game.update(midway);
    final first = reveals().single;

    game.beginChampionReveal(champion);
    game.update(0);
    expect(calls, 0);
    expect(reveals(), hasLength(1));
    expect(reveals().single, isNot(same(first)));

    game.update(midway);
    expect(calls, 0);

    game.update(pastEnd);
    game.update(0);
    expect(calls, 1);
    expect(reveals(), isEmpty);
  });
}
