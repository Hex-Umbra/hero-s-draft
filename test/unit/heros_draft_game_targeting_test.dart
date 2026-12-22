import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/components/entities/hero_card.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/systems/state_sync_system.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/data/tier_mark_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/audio/audio_director.dart';
import 'package:roguelike_card_game/services/audio/audio_settings.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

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

const _paladin = HeroData(
  id: 'paladin',
  classCard: '',
  combatSprite: 'paladin_combat.png',
  combatShadow: 'paladin_combat_shadow.png',
  maxHp: 80,
  maxMana: 3,
);

const _guard = CardData(
  id: 'guard',
  cost: 1,
  type: CardType.skill,
  rarity: CardRarity.common,
  target: CardTarget.self,
  effects: [CardEffect(type: 'armor', value: 5)],
);

const _strike = CardData(
  id: 'strike',
  cost: 1,
  type: CardType.attack,
  rarity: CardRarity.common,
  target: CardTarget.singleEnemy,
  effects: [CardEffect(type: 'damage', value: 6)],
);

SignatureInstance _signature(String id) => SignatureInstance(SignatureData(
      id: id,
      heroClass: 'paladin',
      cost: 1,
      cooldown: 2,
      type: CardType.attack,
      effects: const [CardEffect(type: 'damage', value: 6)],
    ));

EnemyInstance _instance(String id) => EnemyInstance(
      id: id,
      data: _slime,
      stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
    );

/// Un ennemi jamais monté : `game` posé à la main, pour que `baseScale` le
/// lise ; aucun effet visuel ne joue sur un ennemi non chargé.
EnemyCard _enemy(HerosDraftGame game, String id) => EnemyCard(
      instance: _instance(id),
      metrics: testMetrics(),
      markPath: testMarkPath(1),
      markPixels: testMarkPixels(1),
      onTapEnemy: (_, _) {},
    )..game = game;

HerosDraftGame _game({
  List<String> imagesToPreload = const [],
  TierMarkCatalog? tierMarks,
}) =>
    HerosDraftGame(
      audio: AudioDirector(
        backend: const SilentAudioBackend(),
        data: const AudioData.disabled(),
        settings: () => const AudioSettings(),
      ),
      imagesToPreload: imagesToPreload,
      chargeCatalog: const ChargeCatalog.empty(),
      tierMarks: tierMarks ?? const TierMarkCatalog.empty(),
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
  late List<String?> selectedIds;
  late List<CardInstance> playedCards;
  late List<EntityInspection?> inspections;
  late List<IntentTooltipRequest?> tooltips;
  late List<String> signatureTaps;
  late List<SignatureDetailRequest?> details;
  late int cancellations;
  late EnemyCard e1;
  late EnemyCard e2;
  late HeroCard hero;

  setUp(() {
    selectedIds = [];
    playedCards = [];
    inspections = [];
    tooltips = [];
    signatureTaps = [];
    details = [];
    cancellations = 0;
    game = HerosDraftGame(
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
      onPlayCard: (card, _) {
        playedCards.add(card);
        return false;
      },
      onResolveEnemyIntent: (_) {},
      onEnemyActions: () => const [],
      onStrikeNextMark: () => false,
      onStartEnemyTurn: () => false,
      onResolveFireWave: () => false,
      onResolveEnemyStatuses: () {},
      onCloseEnemyPhase: () => false,
      onEndEnemyTurn: () {},
      onSelectEnemy: selectedIds.add,
      onUpdateEnemyStats: (_, _) {},
      onInspectionChanged: inspections.add,
      onEnemyTargetCancelled: () => cancellations++,
      onIntentTooltip: tooltips.add,
      onSignatureTap: signatureTaps.add,
      onSignatureDetail: details.add,
    );
    game.stateSyncSystem = StateSyncSystem()
      ..currentState = RunState(
        currentLevel: 1,
        heroClassId: 'paladin',
        heroStats: EntityStats(
          maxPv: 80,
          currentPv: 60,
          maxMana: 3,
          currentMana: 3,
          armure: 0,
          might: 0,
        ),
      );
    // Un canevas de 1280 x 800 : `scaleFactor` vaut 1, le palier 1,6296,
    // lisse (B85), et le rectangle de la fiche se calcule sans que le jeu
    // soit charge.
    game.onGameResize(Vector2(1280, 800));
    e1 = _enemy(game, 'e1');
    e2 = _enemy(game, 'e2');
    hero = HeroCard(
      game.currentRunState!.heroStats,
      hero: _paladin,
      metrics: testMetrics(),
    )..game = game;
    game.heroCard = hero;
  });

  test('un tier sans marque leve (A31)', () {
    final bare = _game()..onGameResize(Vector2(1280, 800));
    final system = StateSyncSystem()..game = bare;
    system.nextCombatState = CombatState(enemies: [_instance('e')]);

    expect(
      () => system.update(0),
      throwsA(isA<StateError>().having(
        (e) => e.message,
        'message',
        allOf(contains('e'), contains('tier 1')),
      )),
    );
  });

  test('metricsOf leve pour un sprite hors de creatureSprites', () {
    expect(() => game.metricsOf('absent.png'), throwsStateError);
  });

  test('un prechargement qui echoue ne cree aucun systeme', () async {
    final failing = _game(imagesToPreload: const ['absent.png']);

    // Le cache de Flame garde un `then` sans gestionnaire d'erreur
    // (`flame/lib/src/cache/images.dart`, `_ImageAsset.future`) : l'échec
    // remonte une seconde fois, hors de `onLoad`, et la zone le retient.
    final leaked = <Object>[];
    await runZonedGuarded(
      () => expectLater(failing.onLoad(), throwsA(anything)),
      (error, _) => leaked.add(error),
    );
    expect(failing.stateSyncSystem, isNull);
  });

  test('les etats pousses avant la fin du chargement sont remis au systeme', () async {
    final loading = _game()..onGameResize(Vector2(1280, 800));
    final run = RunState(
      currentLevel: 1,
      heroClassId: 'paladin',
      heroStats: EntityStats(maxPv: 80, currentPv: 80, armure: 0, might: 0),
    );
    const deck = DeckState();
    final early = CombatState(enemies: [_instance('early')]);
    final combat = CombatState(enemies: [_instance('e')]);

    loading
      ..syncState(run)
      ..syncDeck(deck)
      ..syncCombat(early)
      ..syncCombat(combat);
    await loading.onLoad();

    final system = loading.stateSyncSystem!;
    expect(system.nextState, same(run));
    expect(system.nextDeckState, same(deck));
    expect(system.nextCombatState, same(combat));
  });

  test('une cible attendue : toucher un ennemi vivant le rapporte et cesse d attendre', () {
    game.awaitingEnemyTarget = true;

    game.handlePlayerTargeting(e1, 1);

    expect(selectedIds, ['e1']);
    expect(game.awaitingEnemyTarget, isFalse);
    expect(cancellations, 0);
    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
  });

  test('sans cible attendue, toucher un ennemi ne rapporte rien et ouvre sa fiche', () {
    game.handlePlayerTargeting(e1, 1);

    expect(selectedIds, isEmpty);
    expect(game.inspected, e1);
    expect(e1.isInspected, isTrue);
    expect(inspections.single!.enemyId, 'e1');
  });

  test('une carte focalisee garde la priorite sur la cible attendue', () {
    final card = CardComponent(CardInstance(data: _strike));
    game.focusedCard = card;
    game.awaitingEnemyTarget = true;

    game.handlePlayerTargeting(e1, 1);

    expect(playedCards, [card.card]);
    expect(selectedIds, isEmpty);
  });

  test('une carte focalisee joue sa carte et n ouvre aucune fiche', () {
    final card = CardComponent(CardInstance(data: _strike));
    game.focusedCard = card;

    game.handlePlayerTargeting(e1, 1);

    expect(playedCards, [card.card]);
    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
  });

  test('un ennemi mort ou mourant n est jamais rapporte', () {
    game.awaitingEnemyTarget = true;

    e1.isDead = true;
    game.handlePlayerTargeting(e1, 1);
    expect(selectedIds, isEmpty);
    expect(game.awaitingEnemyTarget, isTrue);

    final dying = _enemy(game, 'e3')..isPendingDeath = true;
    game.handlePlayerTargeting(dying, 2);
    expect(selectedIds, isEmpty);
    expect(game.awaitingEnemyTarget, isTrue);
  });

  test('hors du tour du joueur, aucune cible n est rapportee', () {
    game.currentPhase = TurnPhase.enemy;
    game.awaitingEnemyTarget = true;

    game.handlePlayerTargeting(e1, 1);

    expect(selectedIds, isEmpty);
  });

  test('focaliser une carte ou toucher le decor annule l attente et le dit a l ecran', () {
    game.awaitingEnemyTarget = true;
    game.setFocusedCard(CardComponent(CardInstance(data: _strike)));
    expect(game.awaitingEnemyTarget, isFalse);
    expect(cancellations, 1);

    game.awaitingEnemyTarget = true;
    game.onTapDown(TapDownEvent(1, game, TapDownDetails()));
    expect(game.awaitingEnemyTarget, isFalse);
    expect(cancellations, 2);
  });

  test('l etat de combat ferme la fiche : ennemi parti, phase ennemie, combat fini', () {
    final states = [
      CombatState(enemies: [_instance('e2')]),
      CombatState(enemies: [_instance('e1')], turnPhase: TurnPhase.enemy),
      CombatState(enemies: [_instance('e1')], isCombatEnded: true),
    ];
    for (final state in states) {
      game.handlePlayerTargeting(e1, 1);
      game.closeInspectionIfStale(state);
      expect(game.inspected, isNull);
      expect(inspections.last, isNull);
    }
  });

  test('l etat de combat garde la fiche d un ennemi vivant au tour du joueur', () {
    game.handlePlayerTargeting(e1, 1);

    game.closeInspectionIfStale(CombatState(enemies: [_instance('e1')]));

    expect(game.inspected, e1);
    expect(inspections, hasLength(1));
  });

  test('ni la carte focalisee ni la signature ne retiennent le pointeur', () {
    game.focusedCard = CardComponent(CardInstance(data: _strike));
    game.handlePlayerTargeting(e1, 5);
    game.focusedCard = null;
    game.inspect(e2);
    game.closeInspectionUnlessOn(5);
    expect(game.inspected, isNull);

    game.awaitingEnemyTarget = true;
    game.handlePlayerTargeting(e1, 6);
    game.inspect(e2);
    game.closeInspectionUnlessOn(6);
    expect(game.inspected, isNull);
  });

  test('replacer les ennemis sans fiche, ou fiche d un ennemi parti, ne rappelle rien', () {
    game.enemyCards.addAll([e1, e2]);
    game.repositionEnemies();
    expect(inspections, isEmpty);

    game.handlePlayerTargeting(e1, 1);
    game.enemyCards.remove(e1);
    game.repositionEnemies();
    expect(inspections, hasLength(1));
  });

  test('une reconstruction a taille inchangee ne reemet rien, un vrai redimensionnement reemet', () {
    game.enemyCards.add(e1);
    game.handlePlayerTargeting(e1, 1);

    game.onGameResize(Vector2(1280, 800));
    expect(inspections, hasLength(1));

    game.onGameResize(Vector2(1440, 900));
    expect(inspections, hasLength(2));
    expect(inspections.last!.enemyId, 'e1');
  });

  test('l ecran qui rend la main n est pas rappele', () {
    game.awaitingEnemyTarget = true;
    game.awaitingEnemyTarget = false;

    expect(cancellations, 0);
  });

  test('une carte focalisee garde le toucher du heros : sur soi elle se joue, '
      'toute autre ne fait rien', () {
    final self = CardComponent(CardInstance(data: _guard));
    game.focusedCard = self;
    game.handleHeroTap(1);
    expect(playedCards, [self.card]);
    expect(game.inspected, isNull);

    playedCards.clear();
    game.focusedCard = CardComponent(CardInstance(data: _strike));
    game.handleHeroTap(2);
    expect(playedCards, isEmpty);
    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
  });

  test('la fiche du heros reste ouverte apres un etat applique, et ferme sur '
      'la fin du combat, la phase ennemie, la run morte', () async {
    final image = await createTestImage(width: 2, height: 2);
    game.images.add(_paladin.combatSprite, image);
    game.images.add(_paladin.combatShadow, image);
    await hero.onLoad();

    game.handleHeroTap(1);
    game.closeInspectionIfStale(CombatState());
    expect(game.inspected, hero);

    game.closeInspectionIfStale(CombatState(isCombatEnded: true));
    expect(game.inspected, isNull);

    game.handleHeroTap(2);
    game.closeInspectionIfStale(CombatState(turnPhase: TurnPhase.enemy));
    expect(game.inspected, isNull);

    game.handleHeroTap(3);
    expect(game.inspected, hero);
    final system = StateSyncSystem()..game = game;
    system.nextState = RunState(
      currentLevel: 1,
      heroClassId: 'paladin',
      heroStats: EntityStats(maxPv: 80, currentPv: 0, armure: 0, might: 0),
    );
    system.update(0);

    expect(game.inspected, isNull);
    expect(inspections.last, isNull);
  });

  void giveSignatures() {
    game.stateSyncSystem!.currentState = game.currentRunState!.copyWith(
      signatures: [_signature('a'), _signature('b')],
    );
  }

  group('Sous la garde de la selection (B2, B15)', () {
    test('le jeu lit le point unique : tour du joueur, combat en cours, garde '
        'baissee', () {
      expect(game.playerCanAct, isTrue);

      game.revealGuarded = true;
      expect(game.playerCanAct, isFalse);

      game.revealGuarded = false;
      game.stateSyncSystem!.currentCombatState =
          CombatState(isCombatEnded: true);
      expect(game.playerCanAct, isFalse);

      game.stateSyncSystem!.currentCombatState = CombatState();
      game.currentPhase = TurnPhase.enemy;
      expect(game.playerCanAct, isFalse);
    });

    test('la main ne remonte pas, et redescend quand la garde se leve', () {
      game.revealGuarded = true;
      game.raiseHand();
      expect(game.handRaised, isFalse);

      game.revealGuarded = false;
      game.raiseHand();
      expect(game.handRaised, isTrue);
      game.revealGuarded = true;
      expect(game.handRaised, isFalse);
      // Baissee, elle ne remonte qu'a la demande.
      game.revealGuarded = false;
      expect(game.handRaised, isFalse);
    });

    test('la visee : ni cible rapportee, ni carte jouee, ni fiche ouverte', () {
      game.revealGuarded = true;

      game.awaitingEnemyTarget = true;
      game.handlePlayerTargeting(e1, 1);
      expect(selectedIds, isEmpty);

      game.awaitingEnemyTarget = false;
      game.focusedCard = CardComponent(CardInstance(data: _strike));
      game.handlePlayerTargeting(e1, 2);
      expect(playedCards, isEmpty);

      game.focusedCard = null;
      game.handlePlayerTargeting(e1, 3);
      expect(game.inspected, isNull);
      expect(inspections, isEmpty);
    });

    test('une carte lachee ou touchee ne se joue pas', () {
      game.revealGuarded = true;
      final card = CardComponent(CardInstance(data: _strike));

      expect(game.tryPlayCard(card, e1), isFalse);

      final self = CardComponent(CardInstance(data: _guard));
      game.focusedCard = self;
      game.handleHeroTap(1);
      expect(playedCards, isEmpty);
    });

    test('un medaillon touche ne rapporte rien, meme interactif pour l ecran',
        () {
      giveSignatures();
      game.signaturesInteractive = true;
      game.revealGuarded = true;

      game.tapSignature(game.medallions.first.signature.data.id);

      expect(signatureTaps, isEmpty);
    });

    test('la fiche du heros ne s ouvre pas', () {
      game.revealGuarded = true;

      game.handleHeroTap(1);

      expect(game.inspected, isNull);
      expect(inspections, isEmpty);
    });

    test('l appui long sur les pastilles n annonce aucune infobulle', () {
      game.revealGuarded = true;

      game.longPressIntentPips(e1);

      expect(tooltips, isEmpty);
    });

    test('le survol ne designe aucun ennemi ; garde baissee, il le designe',
        () async {
      final image = await createTestImage(width: 2, height: 2);
      final mounted = _game(tierMarks: testTierMarks())
        ..onGameResize(Vector2(1280, 800));
      mounted.images.add(_slime.spritePath, image);
      mounted.images.add(_slime.shadowPath, image);
      mounted.images.add(testMarkPath(1), image);
      // ignore: invalid_use_of_internal_member
      await mounted.load();
      // ignore: invalid_use_of_internal_member
      mounted.mount();
      final enemy = EnemyCard(
        instance: _instance('e'),
        metrics: testMetrics(),
        markPath: testMarkPath(1),
        markPixels: testMarkPixels(1),
        onTapEnemy: (_, _) {},
      );
      await mounted.add(enemy);
      mounted.enemyCards.add(enemy);
      mounted.update(0);
      await mounted.ready();
      enemy.place(Vector2(640, 400), depth: 0);
      final pointer = enemy.bodyCenter;
      expect(enemy.zoneContains(pointer), isTrue);

      mounted.revealGuarded = true;
      mounted.hoverAt(pointer);
      expect(mounted.hoveredEntity, isNull);

      mounted.revealGuarded = false;
      mounted.hoverAt(pointer);
      expect(mounted.hoveredEntity, enemy);
    });
  });
}
