import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

// Une carte de la main n'a qu'une pose à la fois : deux demandes dans la même
// frame (la main qui se range, puis la carte qui cesse d'être survolée) ne
// s'additionnent jamais. Un effet ajouté n'entre dans `children` qu'à la frame
// suivante : le retirer par `children` ne voyait pas celui de la même frame.

const _strike = CardData(
  id: 'strike',
  cost: 1,
  type: CardType.attack,
  rarity: CardRarity.common,
  target: CardTarget.singleEnemy,
  effects: [CardEffect(type: 'damage', value: 6)],
);

HerosDraftGame _game() => HerosDraftGame(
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
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HerosDraftGame game;

  /// Fait tourner le jeu [seconds] secondes, à 60 images par seconde.
  Future<void> run(double seconds) async {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      game.update(1 / 60);
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// Chaque carte de la main est posée là où la main la veut.
  void expectSettled() {
    final frame = game.handFrame();
    for (final card in game.handCards) {
      final target = game.handTarget(card, frame);
      expect(card.position.x, closeTo(target.position.x, 0.5));
      expect(card.position.y, closeTo(target.position.y, 0.5));
      expect(card.angle, closeTo(target.angle, 1e-3));
      expect(card.scale.x, closeTo(target.scale, 1e-3));
    }
  }

  setUp(() async {
    game = _game()..onGameResize(Vector2(1280, 800));
    // ignore: invalid_use_of_internal_member
    await game.load();
    // ignore: invalid_use_of_internal_member
    game.mount();
    game.update(0);
    await game.ready();
    for (var i = 0; i < 5; i++) {
      final card = CardComponent(CardInstance(data: _strike));
      game.handCards.add(card);
      game.add(card);
    }
    game.layoutHand();
    await run(0.5);
  });

  test('la souris quitte la carte survolée : elle rejoint la main rangée', () async {
    game.raiseHand();
    final raised = game.handFrame().raised[2];
    game.hoverAt(Vector2(raised.x, raised.y));
    await run(0.5);
    expect(game.hoveredCard, game.handCards[2]);
    expectSettled();

    game.hoverAt(Vector2(640, 100));
    await run(1);

    expect(game.handRaised, isFalse);
    expect(game.hoveredCard, isNull);
    expectSettled();
  });

  test('la souris sur la main au repos : la carte remonte et se lève à sa pose', () async {
    expect(game.handRaised, isFalse);
    final resting = game.handFrame().resting[2];
    game.hoverAt(Vector2(resting.x, resting.y - 5));
    // La main remontée, la souris est sur la carte remontée.
    final raised = game.handFrame().raised[2];
    game.hoverAt(Vector2(raised.x, raised.y));
    await run(1);

    expect(game.handRaised, isTrue);
    expect(game.hoveredCard, game.handCards[2]);
    expectSettled();
  });
}
