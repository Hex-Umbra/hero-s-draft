import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/components/contract_card.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/systems/state_sync_system.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

import 'contracts_fixtures.dart';
import 'summon_fixtures.dart';

const _guard = CardData(
  id: 'guard',
  cost: 1,
  type: CardType.skill,
  rarity: CardRarity.common,
  target: CardTarget.self,
  effects: [CardEffect(type: 'armor', value: 5)],
);

/// Le Contrat en main (biomes, vague 4, F27, M88) : la dernière carte, que seul
/// le tour du joueur signe.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HerosDraftGame game;
  late List<String> signed;
  late List<CardInstance> played;
  late bool accepted;

  setUp(() {
    signed = [];
    played = [];
    accepted = true;
    game = HerosDraftGame(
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
      onPlayCard: (card, _) {
        played.add(card);
        return (seduced: null);
      },
      onSignContract: (bearerId) {
        signed.add(bearerId);
        return accepted ? 0 : null;
      },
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
    game.stateSyncSystem = StateSyncSystem()
      ..currentState = RunState(
        currentLevel: 1,
        heroClassId: 'paladin',
        heroStats: EntityStats(
          maxPv: 80,
          currentPv: 60,
          maxMana: 3,
          currentMana: 0,
          armure: 0,
          might: 0,
        ),
      );
    game.onGameResize(Vector2(1280, 800));
  });

  ContractCard contract() {
    final data = EnemyData.fromJson(peddlerJson());
    final bearer = instance(data, id: 'E0');
    return ContractCard(
      bearer.copyWith(ledger: bearer.ledger.offering(data.contracts!.list)),
    )..game = game;
  }

  CardComponent card() =>
      CardComponent(CardInstance(data: _guard))..game = game;

  test('une carte piochee entre avant le Contrat, qui reste au bout', () {
    final first = card();
    final offer = contract();
    final drawn = card();
    game
      ..takeInHand(first)
      ..takeInHand(offer)
      ..takeInHand(drawn);
    expect(game.handCards, [first, drawn, offer]);
  });

  test('jouer le Contrat le signe une fois, sans jouer de carte ; il quitte la '
      'main', () {
    final offer = contract();
    game.takeInHand(offer);
    expect(game.tryPlayCard(offer, null), isTrue);
    expect(game.tryPlayCard(offer, null), isFalse);
    expect(signed, ['E0']);
    expect(played, isEmpty);
    expect(game.handCards, isEmpty);
  });

  test('la regle le refuse : il reste en main', () {
    accepted = false;
    final offer = contract();
    game.takeInHand(offer);
    expect(game.tryPlayCard(offer, null), isFalse);
    expect(game.handCards, [offer]);
    expect(offer.isPlayed, isFalse);
  });

  testWidgets('le tour fini, plus rien ne se signe ni ne se joue, meme si l etat '
      'du combat dit encore le tour du joueur', (tester) async {
    final offer = contract();
    game.takeInHand(offer);
    game.executeTurn();
    expect(game.handCards, isEmpty);
    expect(game.playerCanAct, isFalse);

    game.syncPhase(TurnPhase.player);
    expect(game.playerCanAct, isFalse);
    expect(game.tryPlayCard(offer, null), isFalse);
    expect(game.tryPlayCard(card(), null), isFalse);
    expect(signed, isEmpty);
    expect(played, isEmpty);

    // La phase ennemie jouée, l'état rend la main.
    game.syncPhase(TurnPhase.enemy);
    await tester.pump(const Duration(seconds: 5));
    game.syncPhase(TurnPhase.player);
    expect(game.playerCanAct, isTrue);
  });
}
