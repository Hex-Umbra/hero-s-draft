import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/components/contract_card.dart';
import 'package:roguelike_card_game/game/components/entities/hero_card.dart';
import 'package:roguelike_card_game/game/components/visual_effects/seduction_gesture.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/seduced_play.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'contracts_fixtures.dart';
import 'summon_fixtures.dart';
import 'tier_mark_fixture.dart';

const _strike = CardData(
  id: 'strike',
  cost: 1,
  type: CardType.attack,
  rarity: CardRarity.common,
  target: CardTarget.allEnemies,
  effects: [CardEffect(type: 'damage', value: 5)],
);

const _brute = EnemyData(
  id: 'brute',
  nameEn: 'Brute',
  tier: 1,
  maxHp: 18,
  baseDamage: 4,
  spritePath: 'brute.png',
  shadowPath: 'brute_shadow.png',
);

const _hero = HeroData(
  id: 'hero',
  nameEn: 'Hero',
  classCard: 'hero.png',
  combatSprite: 'hero.png',
  combatShadow: 'hero_shadow.png',
  maxHp: 80,
  maxMana: 3,
);

/// Le jeu d'un joueur qui réduit les animations si [still] est vrai, réglage
/// qu'un jeu sans écran ne lit pas.
class _FlightGame extends HerosDraftGame {
  _FlightGame({
    required super.audio,
    required super.imagesToPreload,
    required super.creatureSprites,
    required super.chargeCatalog,
    required super.tierMarks,
    required super.isCombatEnded,
    required super.onEnemiesDead,
    required super.onPhaseChanged,
    required super.onShowTooltip,
    required super.onHideTooltip,
    required super.onPlayCard,
    required super.onSignContract,
    required super.onResolveEnemyIntent,
    required super.onEnemyActions,
    required super.onStrikeNextMark,
    required super.onStartEnemyTurn,
    required super.onResolveFireWave,
    required super.onResolveEnemyStatuses,
    required super.onCloseEnemyPhase,
    required super.onEndEnemyTurn,
    required super.onSelectEnemy,
    required super.onUpdateEnemyStats,
    required super.onInspectionChanged,
    required super.onAnimationStateChanged,
  });

  bool still = false;

  @override
  bool get reducesAnimations => still;
}

Future<Image> _opaqueImage() {
  final recorder = PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 20, 30),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  return recorder.endRecording().toImage(20, 30);
}

/// Ce que l'état retient tant qu'une carte ou une signature est en vol (biomes,
/// vague 4) : chacune finit pour elle seule, et la dernière rend la main.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peddler = EnemyData.fromJson({...peddlerJson(), 'tier': 1});

  late _FlightGame game;
  SeducedPlay? seduced;
  var flightChanges = 0;

  EnemyInstance brute() => instance(_brute, id: 'A');

  /// Le Colporteur [id], son premier Contrat tendu.
  EnemyInstance offering({String id = 'B', String? summonerId}) {
    final bearer = instance(peddler, id: id, summonerId: summonerId);
    return bearer.copyWith(
      ledger: bearer.ledger.offering(peddler.contracts!.list),
    );
  }

  void show(List<EnemyInstance> enemies) {
    game.syncCombat(CombatState(enemies: enemies));
    game.update(0);
  }

  void run(double seconds) {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      game.update(1 / 60);
    }
  }

  Iterable<ContractCard> offers() => game.handCards.whereType<ContractCard>();

  Future<CardComponent> playStrike() async {
    final card = CardComponent(CardInstance(data: _strike));
    game
      ..takeInHand(card)
      ..add(card);
    game.update(0);
    await game.ready();
    expect(game.tryPlayCard(card, null), isTrue);
    return card;
  }

  setUp(() async {
    seduced = null;
    flightChanges = 0;
    game = _FlightGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: const [],
      creatureSprites: [_brute.spritePath, peddler.spritePath],
      chargeCatalog: const ChargeCatalog.empty(),
      tierMarks: testTierMarks(),
      isCombatEnded: () => false,
      onEnemiesDead: () {},
      onPhaseChanged: (_) {},
      onShowTooltip: (_, _, _, _) {},
      onHideTooltip: () {},
      onPlayCard: (_, _) => (seduced: seduced),
      onSignContract: (_) => 0,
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
      onAnimationStateChanged: () => flightChanges++,
    )..onGameResize(Vector2(1280, 800));
    final image = await _opaqueImage();
    for (final path in [
      _brute.spritePath,
      _brute.shadowPath,
      peddler.spritePath,
      peddler.shadowPath,
      testMarkPath(1),
      for (final contract in peddler.contracts!.list) contract.cardPath,
    ]) {
      game.images.add(path, image);
    }
    // Monte le jeu sans écran, par les membres internes de Flame.
    // ignore: invalid_use_of_internal_member
    await game.load();
    // ignore: invalid_use_of_internal_member
    game.mount();
    game.update(0);
    await game.ready();
  });

  test('une carte jouee pendant qu une signature s ecrit garde l attente '
      'jusqu a sa propre fin', () async {
    show([brute(), offering()]);
    await game.ready();
    final contract = offers().single;
    expect(game.tryPlayCard(contract, null), isTrue);
    run(0.6);
    final strike = await playStrike();
    run(0.2);
    expect(contract.isPlayed, isTrue);
    expect(strike.isRemoved, isFalse);
    expect(game.isCardAnimating, isTrue);
    run(2);
    expect(game.isCardAnimating, isFalse);
  });

  test('un ennemi tue par une carte en vol attend son coup, meme si une '
      'signature finit avant', () async {
    show([brute(), offering()]);
    await game.ready();
    expect(game.tryPlayCard(offers().single, null), isTrue);
    run(0.6);
    await playStrike();
    show([offering()]);
    final victim = game.enemyCards.singleWhere((card) => card.id == 'A');
    run(0.2);
    expect(victim.isDead, isFalse);
    run(2);
    expect(victim.isDead, isTrue);
  });

  for (final (outcome, play) in [
    ('refusee', SeducedPlay.refused(CardInstance(data: _strike))),
    ('retournee', SeducedPlay.turned(CardInstance(data: _strike), 4)),
  ]) {
    test('une carte $outcome rend la main une fois, et quitte l ecran',
        () async {
      show([brute()]);
      await game.ready();
      seduced = play;
      final strike = await playStrike();
      run(3);
      expect(game.isCardAnimating, isFalse);
      expect(flightChanges, 2);
      expect(strike.isRemoved, isTrue);
      expect(game.handCards, isEmpty);
    });

    for (final (state, hasHero, still) in [
      ('devant le heros', true, false),
      ('sans heros', false, false),
      ('animations reduites', true, true),
    ]) {
      test('le geste d une carte $outcome, $state : son impact, puis sa fin, '
          'une fois chacun', () async {
        if (hasHero) {
          game.heroCard = HeroCard(
            EntityStats(
              maxPv: 80,
              currentPv: 80,
              maxMana: 3,
              currentMana: 3,
              armure: 0,
              might: 0,
            ),
            hero: _hero,
            metrics: game.metricsOf(_brute.spritePath),
          )..game = game;
        }
        game.still = still;
        final card = CardComponent(CardInstance(data: _strike));
        game.add(card);
        game.update(0);
        await game.ready();
        final calls = <String>[];
        SeductionGesture.ofCard(
          card,
          play,
          onImpact: () => calls.add('impact'),
          onComplete: () => calls.add('fin'),
        );
        run(3);
        expect(calls, ['impact', 'fin']);
      });
    }
  }

  test('une carte retiree avant la fin de son geste ne retient plus rien',
      () async {
    show([brute(), offering()]);
    await game.ready();
    final contract = offers().single;
    final strike = await playStrike();
    expect(game.tryPlayCard(contract, null), isTrue);
    contract.removeFromParent();
    game.update(0);
    expect(game.isCardAnimating, isTrue);
    strike.removeFromParent();
    game.update(0);
    expect(game.isCardAnimating, isFalse);
  });

  test('un porteur entre avec l impact d une carte : son Contrat entre avec lui',
      () async {
    show([brute()]);
    await game.ready();
    await playStrike();
    show([
      brute().copyWith(stats: brute().stats.copyWith(currentPv: 5)),
      offering(summonerId: 'A'),
    ]);
    expect(game.enemyCards.map((card) => card.id), ['A']);
    expect(offers(), isEmpty);
    game.resolvePendingHits();
    expect(game.enemyCards.map((card) => card.id), ['A', 'B']);
    expect(offers().single.bearerId, 'B');
  });
}
