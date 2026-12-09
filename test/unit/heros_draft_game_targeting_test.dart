import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/gestures.dart';
import 'dart:ui' show FilterQuality, Rect;
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/card_component.dart';
import 'package:roguelike_card_game/game/components/entities/enemy_card.dart';
import 'package:roguelike_card_game/game/components/entities/hero_card.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/heros_draft_game.dart';
import 'package:roguelike_card_game/game/components/visual_effects/silhouette_fx.dart';
import 'package:roguelike_card_game/game/systems/card_animation_system.dart';
import 'package:roguelike_card_game/game/systems/inspection_fit.dart';
import 'package:roguelike_card_game/game/systems/layout_system.dart';
import 'package:roguelike_card_game/game/systems/sprite_metrics.dart';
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
import 'package:roguelike_card_game/models/status_effect.dart';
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
EnemyCard _enemy(
  HerosDraftGame game,
  String id, {
  int tier = 1,
  SpriteMetrics? metrics,
}) =>
    EnemyCard(
      instance: _instance(id),
      metrics: metrics ?? testMetrics(),
      markPath: testMarkPath(tier),
      markPixels: testMarkPixels(tier),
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
      onEnemiesDead: () {},
      onPhaseChanged: (_) {},
      onShowTooltip: (_, _, _, _) {},
      onHideTooltip: () {},
      onPlayCard: (_, _) => false,
      onResolveEnemyIntent: (_) {},
      onEnemyActions: () => const [],
      onStartEnemyTurn: () => false,
      onResolveFireWave: () => false,
      onResolveEnemyStatuses: () {},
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
      onStartEnemyTurn: () => false,
      onResolveFireWave: () => false,
      onResolveEnemyStatuses: () {},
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

  test('sans contexte, le rapport de pixels vaut 1', () {
    expect(game.devicePixelRatio, 1);
  });

  test('l ennemi au repos est a s fois k, un boss aussi', () {
    final boss = EnemyCard(
      instance: EnemyInstance(
        id: 'boss',
        data: _slime,
        stats: EntityStats(maxPv: 18, currentPv: 18, armure: 0, might: 4),
        isBoss: true,
      ),
      metrics: testMetrics(),
      markPath: testMarkPath(1),
      markPixels: testMarkPixels(1),
      onTapEnemy: (_, _) {},
    )..game = game;

    // En 1280 × 800 : t = 800 / 1080, à 26 % de 1, lissé.
    final s = game.boardUnit.s;
    expect(s, closeTo(0.740741, 1e-6));
    expect(game.boardUnit.crisp, isFalse);
    expect(game.boardK, 1);
    expect(e1.restScale, s * game.boardK);
    expect(boss.restScale, s * game.boardK);

    game.boardK = 0.87;
    e1.refreshRestScale();
    // 1e-6 : l'échelle passe par `Vector2`, en Float32.
    expect(e1.scale.x, closeTo(s * 0.87, 1e-6));
    expect(e1.ornaments.scale.x, closeTo(1 / 0.87, 1e-6));
  });

  test('l ennemi mesure le canevas de son sprite, ancre a ses pieds', () {
    final enemy = _enemy(game, 'e3', tier: 3);

    expect(enemy.size, Vector2(20, 30));
    expect(enemy.anchor, Anchor(10 / 20, 18 / 30));
  });

  test('un sprite de largeur impaire : les pieds sur la colonne W ~/ 2', () {
    final enemy = _enemy(
      game,
      'mage',
      metrics: testMetrics(
        width: 229,
        height: 346,
        opaque: const Rect.fromLTRB(4, 4, 224, 334),
      ),
    );

    expect(enemy.anchor.x, 114 / 229);
    enemy.place(Vector2(640, 600), depth: 0);
    expect(enemy.feet.x, closeTo(640, 1e-3));
    expect(enemy.feet.y, closeTo(600, 1e-3));
  });

  test('les ennemis prennent la priorite de leur profondeur', () {
    final e3 = _enemy(game, 'e3');
    game.enemyCards.addAll([e1, e2, e3]);
    game.layoutSystem = LayoutSystem()..game = game;

    game.repositionEnemies();

    expect([for (final e in game.enemyCards) e.priority], [-39, -40, -38]);
    final s = game.boardUnit.s;
    expect(e1.restPosition.y, closeTo(575.6 * s, 1));
    expect(e2.restPosition.y, closeTo(530 * s, 1));
    expect(e3.restPosition.y, closeTo(575.6 * s, 1));
    expect(game.boardK, 1);
  });

  test('le heros a ses pieds en 940 s', () {
    expect(game.heroFeet, Vector2(640, 696));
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

  test('le sprite du decor n est jamais lisse et reste au fond (B88)', () async {
    final image = await createTestImage(width: 2, height: 2);

    final decor = decorSpriteFor(image);

    expect(decor.paint.filterQuality, FilterQuality.none);
    expect(decor.priority, GameConstants.priorityBackground);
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

  test('toucher un second ennemi remplace la fiche', () {
    game.handlePlayerTargeting(e1, 1);
    game.handlePlayerTargeting(e2, 2);

    expect(game.inspected, e2);
    expect(e1.isInspected, isFalse);
    expect(e2.isInspected, isTrue);
    expect(inspections.map((i) => i!.enemyId), ['e1', 'e2']);
  });

  test('toucher l ennemi dont la fiche est ouverte la garde, sans second rappel', () {
    game.handlePlayerTargeting(e1, 1);
    game.handlePlayerTargeting(e1, 2);

    expect(game.inspected, e1);
    expect(inspections, hasLength(1));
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

  test('hors du tour du joueur, un ennemi mort ou mourant : aucune fiche', () {
    game.currentPhase = TurnPhase.enemy;
    game.handlePlayerTargeting(e1, 1);
    expect(game.inspected, isNull);

    game.currentPhase = TurnPhase.player;
    e1.isDead = true;
    game.handlePlayerTargeting(e1, 2);
    e2.isPendingDeath = true;
    game.handlePlayerTargeting(e2, 3);

    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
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

  test('focaliser une carte, armer une signature, toucher le decor, finir le tour ferment la fiche', () async {
    void open() => game.handlePlayerTargeting(e1, 1);

    open();
    game.setFocusedCard(CardComponent(CardInstance(data: _strike)));
    expect(game.inspected, isNull);
    game.setFocusedCard(null);

    open();
    game.awaitingEnemyTarget = true;
    expect(game.inspected, isNull);
    game.awaitingEnemyTarget = false;

    open();
    game.onTapDown(TapDownEvent(2, game, TapDownDetails()));
    expect(game.inspected, isNull);

    open();
    await game.executeTurn();
    expect(game.inspected, isNull);

    expect(e1.isInspected, isFalse);
    expect(inspections.where((i) => i == null), hasLength(4));
  });

  test('closeInspection sans fiche ouverte ne rappelle rien', () {
    game.closeInspection();

    expect(inspections, isEmpty);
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

  test('le pointeur retenu garde la fiche une fois, puis il est oublie', () {
    game.handlePlayerTargeting(e1, 7);

    game.closeInspectionUnlessOn(7);
    expect(game.inspected, e1);

    game.closeInspectionUnlessOn(7);
    expect(game.inspected, isNull);
  });

  test('un autre pointeur ferme la fiche', () {
    game.handlePlayerTargeting(e1, 7);

    game.closeInspectionUnlessOn(8);

    expect(game.inspected, isNull);
    expect(inspections.last, isNull);
  });

  test('garder la meme fiche retient aussi le pointeur', () {
    game.handlePlayerTargeting(e1, 7);
    game.closeInspectionUnlessOn(7);

    game.handlePlayerTargeting(e1, 9);
    game.closeInspectionUnlessOn(9);

    expect(game.inspected, e1);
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

  test('replacer les ennemis reemet le rectangle de la fiche ouverte', () {
    game.enemyCards.addAll([e1, e2]);
    game.handlePlayerTargeting(e1, 1);
    final before = inspections.single!.rect;

    e1.place(Vector2(300, 200), depth: 0);
    game.repositionEnemies();

    expect(inspections, hasLength(2));
    expect(inspections.last!.enemyId, 'e1');
    expect(inspections.last!.rect.center.dx, closeTo(300, 0.001));
    expect(inspections.last!.rect, isNot(before));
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

  test('la selection et la surbrillance ne touchent pas la fiche, qui ne touche pas la selection', () {
    game.handlePlayerTargeting(e1, 1);

    e1.setSelection(true);
    game.highlightEnemy(e1);
    game.highlightEnemy(null);
    e1.setHighlight(true);
    e1.setHighlight(false);
    expect(e1.isInspected, isTrue);

    e1.setSelection(true);
    game.closeInspection();
    expect(e1.isInspected, isFalse);
    expect(e1.isSelected, isTrue);
  });

  test('l ecran qui rend la main n est pas rappele', () {
    game.awaitingEnemyTarget = true;
    game.awaitingEnemyTarget = false;

    expect(cancellations, 0);
  });

  test('la selection et la surbrillance posees avant le chargement se voient '
      'au chargement', () async {
    // Sans monter le jeu (D1) : les images sont mises au cache, et `onLoad`
    // est appelé à la main sur des ennemis jamais montés.
    final image = await createTestImage(width: 2, height: 2);
    game.images.add(_slime.spritePath, image);
    game.images.add(_slime.shadowPath, image);
    game.images.add(testMarkPath(1), image);

    final highlighted = _enemy(game, 'h')..setHighlight(true);
    final selected = _enemy(game, 's')..setSelection(true);
    await highlighted.onLoad();
    await selected.onLoad();

    expect(highlighted.silhouette.outline, SilhouetteOutline.cyan);
    expect(selected.silhouette.outline, SilhouetteOutline.amber);
    expect(selected.silhouette.amberHalo, isTrue);
  });

  test('la fiche du heros s ouvre au tour du joueur, son pointeur retenu', () {
    game.handleHeroTap(1);

    expect(game.inspected, hero);
    expect(hero.isInspected, isTrue);
    expect(inspections.single!.isHero, isTrue);
    expect(inspections.single!.enemyId, isNull);

    game.closeInspectionUnlessOn(1);
    expect(game.inspected, hero);
  });

  test('pas de fiche du heros au tour ennemi ni la run morte', () {
    game.currentPhase = TurnPhase.enemy;
    game.handleHeroTap(1);
    expect(game.inspected, isNull);

    game.currentPhase = TurnPhase.player;
    game.stateSyncSystem!.currentState = RunState(
      currentLevel: 1,
      heroClassId: 'paladin',
      heroStats: EntityStats(maxPv: 80, currentPv: 0, armure: 0, might: 0),
    );
    game.handleHeroTap(2);

    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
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

  test('pas de fiche du heros avec une signature armee', () {
    game.awaitingEnemyTarget = true;

    game.handleHeroTap(1);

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

  test('l echelle de la fiche est s fois inspectionFactor, k ne compte pas deux fois', () {
    game.boardK = 0.87;
    e1.place(Vector2(640, 600), depth: 0);

    game.handlePlayerTargeting(e1, 1);

    final s = game.boardUnit.s;
    final factor = inspectionFactor(
      height: 12,
      feetY: 600 / s,
      k: 0.87,
      guard: game.boardGuard,
    );
    expect(e1.baseScale, closeTo(s * factor, 1e-9));
    expect(e1.baseScale, isNot(closeTo(s * 0.87 * factor, 1e-9)));
  });

  test('les ornements restent masques de l ouverture a la fin du retour', () async {
    final image = await createTestImage(width: 2, height: 2);
    game.images.add(_slime.spritePath, image);
    game.images.add(_slime.shadowPath, image);
    game.images.add(testMarkPath(1), image);
    await e1.onLoad();
    e1.place(Vector2(640, 600), depth: 0);
    expect(e1.ornaments.isVisible, isTrue);

    e1.isInspected = true;
    expect(e1.ornaments.isVisible, isFalse);

    e1.isInspected = false;
    e1.animateInspection(aboveVeil: true);
    expect(e1.ornaments.isVisible, isFalse);
    expect(e1.priority, GameConstants.priorityInspectedEntity);

    e1.update(0.1);
    e1.update(0.1);
    expect(e1.ornaments.isVisible, isFalse);

    e1.update(0);
    expect(e1.ornaments.isVisible, isTrue);
    expect(e1.priority, GameConstants.priorityEnemyDepthBase);
  });

  test('le rectangle du rappel est la silhouette agrandie, ancree aux pieds', () {
    e1.place(Vector2(640, 600), depth: 0);

    game.handlePlayerTargeting(e1, 1);

    final b = e1.baseScale;
    expect(
      inspections.last!.rect,
      Rect.fromLTRB(640 - 6 * b, 600 - 12 * b, 640 + 6 * b, 600),
    );
    expect(inspections.last!.armorVeil, 0);
  });

  test('l appui sur les pastilles retient le pointeur, la fiche s ouvre au '
      'relache sans appui long', () {
    game.handlePlayerTargeting(e2, 2);

    expect(game.pressIntentPips(7), isTrue);
    game.closeInspectionUnlessOn(7);
    expect(game.inspected, e2);

    game.releaseIntentPips(e1, 7, long: false);
    expect(game.inspected, e1);

    game.focusedCard = CardComponent(CardInstance(data: _strike));
    expect(game.pressIntentPips(8), isFalse);
  });

  test('l appui long sur les pastilles annonce l infobulle et n ouvre pas la fiche', () {
    expect(game.pressIntentPips(7), isTrue);
    game.longPressIntentPips(e1);

    expect(tooltips.last!.enemyId, 'e1');

    game.releaseIntentPips(e1, 7, long: true);

    expect(game.inspected, isNull);
    expect(inspections, isEmpty);
    expect(tooltips.last, isNull);
  });

  test('le tiroir de l ennemi survole suit sa couronne quand l arc le deplace',
      () async {
    final image = await createTestImage(width: 2, height: 2);
    final mounted = _game(tierMarks: testTierMarks())
      ..onGameResize(Vector2(1280, 800));
    mounted.images.add(_slime.spritePath, image);
    mounted.images.add(_slime.shadowPath, image);
    mounted.images.add(testMarkPath(1), image);
    // Monte le jeu sans ecran, par les membres internes de Flame.
    // ignore: invalid_use_of_internal_member
    await mounted.load();
    // ignore: invalid_use_of_internal_member
    mounted.mount();
    final enemy = EnemyCard(
      instance: EnemyInstance(
        id: 'e',
        data: _slime,
        stats: EntityStats(
          maxPv: 18,
          currentPv: 18,
          armure: 0,
          might: 4,
          statuses: [
            for (final id in ['poison', 'weakness', 'vulnerable', 'burn', 'freeze'])
              StatusEffect(
                id: id,
                name: id,
                type: StatusType.debuff,
                value: 1,
                duration: 2,
              ),
          ],
        ),
      ),
      metrics: testMetrics(),
      markPath: testMarkPath(1),
      markPixels: testMarkPixels(1),
      onTapEnemy: (_, _) {},
    );
    await mounted.add(enemy);
    mounted.update(0);
    await mounted.ready();

    enemy.place(Vector2(400, 500), depth: 0);
    enemy.setHovered(true);
    final before = mounted.statusDrawer.rectOf(enemy);
    expect(before, isNotNull);

    enemy.place(Vector2(700, 450), depth: 0);
    final after = mounted.statusDrawer.rectOf(enemy)!;
    expect(after.left - before!.left, closeTo(300, 1e-3));
    expect(after.top - before.top, closeTo(-50, 1e-3));
  });

  void giveSignatures() {
    game.stateSyncSystem!.currentState = game.currentRunState!.copyWith(
      signatures: [_signature('a'), _signature('b')],
    );
  }

  test('toucher un medaillon interactif le rapporte ; inactif ou en recharge, rien', () {
    giveSignatures();
    game.refreshMedallions();
    expect(game.medallions, hasLength(2));

    game.signaturesInteractive = false;
    game.tapSignature('a');
    expect(signatureTaps, isEmpty);

    game.signaturesInteractive = true;
    game.tapSignature('a');
    expect(signatureTaps, ['a']);

    game.stateSyncSystem!.currentCombatState =
        CombatState(signaturesReadyOn: const {'b': 3});
    game.tapSignature('b');
    expect(signatureTaps, ['a']);
  });

  test('les medaillons passent au-dessus du voile pendant la fiche, puis dessous', () {
    giveSignatures();
    game.refreshMedallions();
    expect([for (final m in game.medallions) m.priority], [9, 9]);

    game.handlePlayerTargeting(e1, 1);
    expect([for (final m in game.medallions) m.priority], [185, 185]);

    game.closeInspection();
    expect([for (final m in game.medallions) m.priority], [9, 9]);
  });

  test('le survol d un medaillon que la main couvre n ouvre pas son detail ; decouvert, il l ouvre', () {
    giveSignatures();
    game.cardAnimationSystem = CardAnimationSystem()..game = game;
    game.refreshMedallions();
    expect(game.medallions.first, isNot(isA<HoverCallbacks>()));
    final centre = game.medallions.first.absoluteCenter;
    // Cinq cartes, la main remontée : la deuxième, survolée, se lève et se
    // pose sur le médaillon.
    game.handCards.addAll([
      for (var i = 0; i < 5; i++)
        CardComponent(CardInstance(data: _strike))
          ..game = game
          ..isEnteringHand = false,
    ]);
    game.raiseHand();
    final second = game.handFrame().raised[1];
    game.hoverAt(Vector2(second.x, second.y));
    expect(game.hoveredCard, game.handCards[1]);

    game.hoverAt(centre);
    expect(game.hoveredCard, game.handCards[1]);
    expect(details, isEmpty);

    game.handCards.clear();
    game.hoverAt(centre);
    expect(details.last!.signatureId, game.medallions.first.signature.data.id);

    game.hoverAt(Vector2(5, 5));
    expect(details.last, isNull);

    game.hoverAt(centre);
    game.longPressIntentPips(e1);
    expect(tooltips.last, isNotNull);
    game.pointerLeft();
    expect(details.last, isNull);
    expect(tooltips.last, isNull);
  });

  test('une carte survolee couvre l ennemi dessous : aucune entite n est survolee', () async {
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
    mounted.handCards.addAll([
      for (var i = 0; i < 5; i++)
        CardComponent(CardInstance(data: _strike))
          ..game = mounted
          ..isEnteringHand = false,
    ]);
    mounted.raiseHand();
    final pose = mounted.handFrame().raised[1];
    final pointer = Vector2(pose.x, pose.y);
    // L'ennemi se pose de sorte que le centre de sa zone soit sous la carte.
    enemy.place(Vector2.zero(), depth: 0);
    final body = enemy.bodyCenter;
    enemy.place(Vector2(pointer.x - body.x, pointer.y - body.y), depth: 0);
    expect(enemy.zoneContains(pointer), isTrue);

    mounted.hoverAt(pointer);

    expect(mounted.hoveredCard, mounted.handCards[1]);
    expect(mounted.hoveredEntity, isNull);
  });

  test('la fiche ouverte couvre un medaillon : aucun detail n est ouvert dessous', () {
    giveSignatures();
    game.refreshMedallions();
    final centre = game.medallions.first.absoluteCenter;
    game.inspect(e1);
    // La fiche se pose de sorte que sa zone contienne le centre du médaillon.
    e1.place(Vector2.zero(), depth: 0);
    e1.place(centre - e1.bodyCenter, depth: 0);
    e1.place(e1.restPosition + centre - e1.bodyCenter, depth: 0);
    expect(e1.zoneContains(centre), isTrue);

    game.hoverAt(centre);

    expect(details, isEmpty);
  });

  test('sous une fiche ou au tour ennemi, la main reste au repos', () {
    expect(game.handRaised, isFalse);
    game.raiseHand();
    expect(game.handRaised, isTrue);

    game.inspect(e1);
    expect(game.handRaised, isFalse);
    game.closeInspection();
    expect(game.handRaised, isTrue);

    game.currentPhase = TurnPhase.enemy;
    expect(game.handRaised, isFalse);

    game.currentPhase = TurnPhase.player;
    expect(game.handRaised, isFalse);
  });

  test('le medaillon joue au relache d un appui bref ; un appui long ouvre le detail sans rien jouer', () {
    giveSignatures();
    game.signaturesInteractive = true;
    final medallion = game.medallions.first;
    final id = medallion.signature.data.id;

    medallion.onTapDown(TapDownEvent(1, game, TapDownDetails()));
    expect(signatureTaps, isEmpty);
    medallion.onTapUp(TapUpEvent(1, game, TapUpDetails(kind: PointerDeviceKind.touch)));
    expect(signatureTaps, [id]);

    medallion.onTapDown(TapDownEvent(2, game, TapDownDetails()));
    medallion.onLongTapDown(TapDownEvent(2, game, TapDownDetails()));
    expect(details.last!.signatureId, id);
    medallion.onTapUp(TapUpEvent(2, game, TapUpDetails(kind: PointerDeviceKind.touch)));
    expect(signatureTaps, [id]);
    expect(details.last, isNull);
  });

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
