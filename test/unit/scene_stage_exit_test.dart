import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'shipped_data.dart';
import 'sprite_metrics_fixture.dart';
import 'tier_mark_fixture.dart';

final EnemyData _shade = const EnemyData(
  id: 'ombre',
  nameEn: 'Shade',
  maxHp: 18,
  baseDamage: 4,
  spritePath: 'ombre.png',
  shadowPath: 'ombre_shadow.png',
).withScenes(EnemyScenes.fromJson({
  'id': 'ombre',
  'attack': {
    'duration': 1000,
    'hit': 600,
    'back': [
      {
        'image': 'a.webp',
        'start': 0,
        'at': [0, 0],
        'size': [1, 1],
        'durations': [1000],
      },
    ],
  },
}));

/// Un ennemi retire en plein coup (biomes, vague 6, W32) : ce que la phase
/// ennemie attend de sa scene s acheve.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('retire en pleine scene, son coup et sa fin s achevent', () async {
    final game = HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: const [],
      chargeCatalog: const ChargeCatalog.empty(),
      tierMarks: testTierMarks(),
      encounterRules: shippedEncounterRules(),
      onChampionRevealEnd: () {},
      isCombatEnded: () => false,
      onEnemiesDead: () {},
      onPhaseChanged: (_) {},
      onShowTooltip: (_, _, _, _) {},
      onHideTooltip: () {},
      onPlayCard: (_, _) => null,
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
    for (final path in [_shade.spritePath, _shade.shadowPath, testMarkPath(1)]) {
      game.images.add(path, image);
    }
    // Monte le jeu sans ecran, par les membres internes de Flame.
    // ignore: invalid_use_of_internal_member
    await game.load();
    // ignore: invalid_use_of_internal_member
    game.mount();
    final card = EnemyCard(
      instance: EnemyInstance(
        id: 'a',
        data: _shade,
        stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
      ),
      metrics: testMetrics(),
      markPath: testMarkPath(1),
      markPixels: testMarkPixels(1),
      onTapEnemy: (_, _) {},
    );
    await game.add(card);
    game.enemyCards = [card];
    game.update(0);
    await game.ready();

    final said = <String>[];
    final strike = card.strikeScene()!;
    strike.hit.then((_) => said.add('coup'));
    strike.end.then((_) => said.add('fin'));
    await Future<void>.value();
    expect(said, isEmpty);

    card.removeFromParent();
    game.update(0);
    await pumpEventQueue();
    expect(said, ['coup', 'fin']);
  });
}
