import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'contracts_fixtures.dart';
import 'sprite_metrics_fixture.dart';
import 'summon_fixtures.dart';
import 'tier_mark_fixture.dart';

/// Le sursaut d'un coup (biomes, vague 4, F21) : la dette frappe pendant que le
/// Poison ou l'attaque secoue encore le héros.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('un coup ou un ecran repose pendant le sursaut rend l entite a sa taille',
      () async {
    final game = HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: const [],
      chargeCatalog: const ChargeCatalog.empty(),
      tierMarks: testTierMarks(),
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
    final data = EnemyData.fromJson(peddlerJson());
    final image = await createTestImage(width: 2, height: 2);
    game.images
      ..add(data.spritePath, image)
      ..add(data.shadowPath, image)
      ..add(testMarkPath(1), image);
    // Monte le jeu sans écran, par les membres internes de Flame.
    // ignore: invalid_use_of_internal_member
    await game.load();
    // ignore: invalid_use_of_internal_member
    game.mount();
    final entity = EnemyCard(
      instance: instance(data, id: 'E0'),
      metrics: testMetrics(),
      markPath: testMarkPath(1),
      markPixels: testMarkPixels(1),
      onTapEnemy: (_, _) {},
    );
    await game.add(entity);
    game.update(0);
    await game.ready();

    void run(double seconds) {
      for (var t = 0.0; t < seconds; t += 1 / 60) {
        game.update(1 / 60);
      }
    }

    for (final gap in [0.0, 0.04, 0.15, 0.32]) {
      entity.shakeAndFlashAnimation();
      run(gap);
      entity.shakeAndFlashAnimation();
      run(1);
      expect(entity.scale.x, closeTo(entity.baseScale, 1e-6),
          reason: '$gap s entre les deux coups');
    }

    for (final size in [Vector2(1280, 800), Vector2(1920, 1080)]) {
      entity.shakeAndFlashAnimation();
      run(0.1);
      game.onGameResize(size);
      run(1);
      expect(entity.scale.x, closeTo(entity.baseScale, 1e-6),
          reason: 'ecran repose a $size pendant le sursaut');
    }
  });
}
