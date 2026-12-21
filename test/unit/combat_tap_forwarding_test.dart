import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/entities/combat_health_bar.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/components/entities/hero_crest.dart';
import 'package:roguelike_card_game/game/components/entities/status_tabs.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/systems/ornament_layout.dart';
import 'package:roguelike_card_game/game/systems/sprite_metrics.dart';
import 'package:roguelike_card_game/game/systems/status_readout.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'sprite_metrics_fixture.dart';
import 'tier_mark_fixture.dart';

/// La zone de l'entité est son test d'appui (spec P-05 vague 3 bis, A5) : ni
/// la barre, ni les crêtes, ni les languettes ne prennent d'appui ; le masque
/// élargi et la pile le prennent.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  EnemyCard enemy({SpriteMetrics? metrics}) => EnemyCard(
        instance: EnemyInstance(
          id: 'e',
          data: const EnemyData(
            id: 'slime',
            maxHp: 18,
            baseDamage: 4,
            spritePath: 'slime.png',
          ),
          stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
        ),
        metrics: metrics ?? testMetrics(),
        markPath: testMarkPath(1),
        markPixels: testMarkPixels(1),
        onTapEnemy: (_, _) {},
      );

  test('ni la barre ni les cretes ni les languettes ne prennent d appui', () {
    expect(CombatHealthBar.enemy(), isNot(isA<TapCallbacks>()));
    expect(CombatHealthBar.hero(), isNot(isA<TapCallbacks>()));
    expect(
      HeroCrest(
        layout: HeroOrnamentLayout.of(
          feet: const Offset(0, 12),
          crown: Offset.zero,
          silhouette: const Rect.fromLTRB(-6, 0, 6, 12),
        ),
      ),
      isNot(isA<TapCallbacks>()),
    );
    expect(StatusTabs(side: StatusSide.right), isNot(isA<TapCallbacks>()));
  });

  test('la zone par le masque : l anneau de 4 pixels d art recoit l appui, '
      'au-dela non', () {
    final e = enemy();
    expect(e.containsLocalPoint(Vector2(0.5, 10)), isTrue);
    expect(e.containsLocalPoint(Vector2(-0.5, 10)), isFalse);
    expect(e.containsLocalPoint(Vector2(19.5, 10)), isTrue);
    expect(e.containsLocalPoint(Vector2(20.5, 10)), isFalse);
  });

  test('la barre et la pile recoivent l appui par la zone', () {
    final e = enemy();
    // Le point (0, -70) du calque, posé sur la couronne (10, 6).
    expect(e.containsLocalPoint(Vector2(10, -64)), isTrue);
    expect(e.containsLocalPoint(Vector2(10, -200)), isFalse);
  });

  test('une silhouette vide ne prend que sa pile', () {
    final e = enemy(metrics: testMetrics(opaque: Rect.zero));
    expect(e.containsLocalPoint(Vector2(5, 5)), isFalse);
    final bar = e.stackLayout.bar;
    final ornaments = e.ornaments.position;
    expect(
      e.containsLocalPoint(
        Vector2(ornaments.x + bar.center.dx, ornaments.y + bar.center.dy),
      ),
      isTrue,
    );
  });

  test('sous la reduction et dans la fiche, l anneau suit l echelle', () {
    final game = HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: const [],
      chargeCatalog: const ChargeCatalog.empty(),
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
    final e = enemy()..game = game;
    e.place(Vector2(640, 400), depth: 0);

    void ringFollows() {
      expect(e.zone.contains(e.absolutePositionOf(Vector2(0.5, 10)).toOffset()),
          isTrue);
      expect(
          e.zone.contains(e.absolutePositionOf(Vector2(-0.5, 10)).toOffset()),
          isFalse);
    }

    game.boardK = 0.87;
    e.refreshRestScale();
    ringFollows();

    e.isInspected = true;
    e.snapScale();
    ringFollows();
  });
}
