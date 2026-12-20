import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/pit_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/grave_pit.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'enemy_phase_helper.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La fosse et le déterrement (biomes, vague 2, C4 à C11) sur des porteurs de
/// test : une Pelletée de 5 qui enterre la carte marquée, dans une fosse de
/// deux, puis un Coup de pelle de 10, plus 3 par carte enterrée ; 20 de dégâts
/// dans un tour déterrent.
void main() {
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  /// Le dé des intentions, dont la marque tire : toujours la première carte.
  final die = ScriptedRandom([0]);

  setUp(() {
    container = ProviderContainer(
      overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(die),
      ],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
  });

  tearDown(() => container.dispose());

  Map<String, dynamic> blow(int value, {int? perBuried}) => {
        'type': 'damage',
        'value': value,
        'perBuried': ?perBuried,
        'target': 'hero',
      };
  Map<String, dynamic> shovelful() => {
        'effects': [
          blow(5),
          {'type': 'bury', 'value': 1, 'max': 2, 'target': 'hero'},
        ],
      };
  Map<String, dynamic> spade() => {
        'effects': [blow(10, perBuried: 3)],
      };

  /// Un porteur de test ; [boss] pour l'ouvrir par un nœud de boss.
  EnemyData digger({
    String id = 'porteur_test',
    bool boss = false,
    List<Map<String, dynamic>>? intents,
  }) =>
      EnemyData.fromJson({
        'id': id,
        'name_fr': 'Porteur',
        'name_en': 'Bearer',
        'boss': ?(boss ? 'foret' : null),
        'headPath': ?(boss ? 'porteur_test_head.png' : null),
        'maxHp': 300,
        'baseDamage': 5,
        'spritePath': '$id.png',
        'shadowPath': '${id}_shadow.png',
        'intents': intents ?? [shovelful(), spade()],
        'traits': [
          {'type': 'unearth', 'value': 20},
        ],
      });

  CardInstance card(
    String id, {
    List<CardEffect> effects = const [],
    CardType type = CardType.skill,
    CardTarget target = CardTarget.self,
    bool isExhaust = false,
  }) =>
      CardInstance(
        data: CardData(
          id: id,
          cost: 0,
          type: type,
          rarity: CardRarity.common,
          target: target,
          isExhaust: isExhaust,
          effects: effects,
        ),
      );
  CardInstance strike(int value, {int hits = 1}) => card(
        'frappe_$value',
        type: CardType.attack,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: value, hits: hits)],
      );

  void newRun(
    List<CardInstance> cards, {
    List<SignatureData> signatures = const [],
  }) {
    run.startNewRun(
      const HeroData(
        id: 'berserker',
        classCard: 'berserker.png',
        maxHp: 500,
        maxMana: 3,
      ),
      null,
      signatures,
    );
    deck.initializeStarterDeck(cards);
  }

  List<CardInstance> plainDeck([int size = 40]) =>
      [for (var i = 0; i < size; i++) card('c$i')];

  GravePit pit() => combat.currentState.pit;
  EnemyInstance bearer() => combat.currentState.enemies.first;
  List<CardInstance> hand() => deck.state.hand;
  List<CardInstance> discard() => deck.state.discardPile;
  List<String> ids(Iterable<CardInstance> cards) =>
      [for (final c in cards) c.uniqueId];
  CardInstance marked() =>
      hand().singleWhere((c) => c.uniqueId == pit().markedCardId);

  /// L'ouverture, dans l'ordre même de `game_screen.dart` : la main se pioche,
  /// puis l'ennemi arrive.
  void openOnScreen(EnemyData boss) {
    combat.startPlayerCombat();
    combat.initializeCombat(1, MapNodeType.boss, [boss], act: 1);
  }

  /// Un combat ouvert sur [enemies], à leurs valeurs écrites, la main piochée
  /// et la marque posée comme à l'ouverture d'un tour.
  void pose(List<EnemyData> enemies) {
    deck.startCombat(handSize: 0, maxHandSize: 10);
    combat.state = CombatState(
      enemies: [
        for (final (i, data) in enemies.indexed)
          combat.rollIntent(instance(data, id: 'E$i')),
      ],
    );
    combat.startPlayerTurn();
  }

  /// La fin du tour du joueur, dans l'ordre de l'écran, jusqu'à la dernière
  /// action ennemie.
  void endTurn() {
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
  }

  void nextTurn() {
    endTurn();
    combat.endEnemyTurn();
    combat.startPlayerTurn();
  }

  void hit(int amount, {String id = 'E0'}) {
    final enemy =
        combat.currentState.enemies.singleWhere((e) => e.id == id);
    combat.updateEnemyStats(id, enemy.stats.takeDamage(amount));
  }

  /// Joue [played], ajoutée à la main, sur le premier ennemi.
  void play(CardInstance played) {
    deck.state = deck.state.copyWith(hand: [...hand(), played]);
    combat.selectEnemy(bearer().id);
    combat.applyPlayerCardPlay(played);
  }

  /// Le porteur qui enterre à chaque tour, deux cartes en fosse ; les rend dans
  /// l'ordre où elles y sont entrées.
  List<String> buryTwo([List<EnemyData> others = const []]) {
    pose([digger(intents: [shovelful(), shovelful()]), ...others]);
    final first = pit().markedCardId!;
    nextTurn();
    final second = pit().markedCardId!;
    nextTurn();
    expect(ids(pit().buried), [first, second]);
    return [first, second];
  }

  group('La marque (C4)', () {
    // M44 : la marque suit la pioche. M41 : toute carte de la main peut l'être.
    test("🔒 elle se pose apres la pioche, main d'ouverture comprise, dans "
        "l'ordre de l'ecran de combat", () {
      newRun(plainDeck());
      openOnScreen(digger(boss: true));

      expect(hand(), isNotEmpty);
      expect(ids(hand()), contains(pit().markedCardId));

      nextTurn();
      expect(pit().markedCardId, isNull, reason: 'le Coup n enterre rien');
      nextTurn();
      expect(ids(hand()), contains(pit().markedCardId));
    });

    // M41 : les cartes Statut en sont.
    test('🔒 une carte Statut se marque comme une autre', () {
      newRun([card('plaie', type: CardType.status)]);
      openOnScreen(digger(boss: true));

      expect(marked().data.type, CardType.status);
    });

    test("une carte piochee ensuite n'est jamais marquee", () {
      newRun(plainDeck());
      pose([digger()]);
      final before = pit().markedCardId;

      deck.drawCards(3, maxHandSize: 10);
      expect(pit().markedCardId, before);

      // Même quand la marquée est sortie de la main.
      combat.applyPlayerCardPlay(marked());
      deck.drawCards(1, maxHandSize: 10);
      play(card('autre'));
      expect(pit().markedCardId, isNull);
    });

    test('main vide ou fosse pleine : il frappe, rien ne part', () {
      newRun([card('seule')]);
      pose([digger(intents: [shovelful(), shovelful()])]);
      nextTurn();
      expect(pit().buried, hasLength(1));

      // Le deck est vide : la main l'est aussi.
      expect(hand(), isEmpty);
      expect(pit().markedCardId, isNull);
      var pv = run.currentState.heroStats.currentPv;
      nextTurn();
      expect(pit().buried, hasLength(1));
      expect(pv - run.currentState.heroStats.currentPv, 5);

      // La fosse est pleine.
      newRun(plainDeck());
      final full = buryTwo();
      expect(hand(), isNotEmpty);
      expect(pit().markedCardId, isNull);
      pv = run.currentState.heroStats.currentPv;
      nextTurn();
      expect(ids(pit().buried), full);
      expect(pv - run.currentState.heroStats.currentPv, 5);
    });
  });

  group("L'enterrement (C5)", () {
    // M44 : gardée, elle part ; sortie de la main, elle est sauvée.
    test('🔒 gardee en main, elle est enterree', () {
      newRun(plainDeck());
      pose([digger()]);
      final id = pit().markedCardId!;

      endTurn();

      expect(ids(pit().buried), [id]);
      expect(pit().markedCardId, isNull);
      expect(ids(discard()), isNot(contains(id)));
    });

    for (final (name, isExhaust) in [('defaussee', false), ('epuisee', true)]) {
      test('🔒 sortie de la main avant la fin du tour, $name : sauvee', () {
        newRun([card('marquee', isExhaust: isExhaust)]);
        pose([digger()]);
        final saved = marked();

        combat.applyPlayerCardPlay(saved);
        expect(pit().markedCardId, isNull);
        expect(
          ids(isExhaust ? deck.state.exhaustPile : discard()),
          [saved.uniqueId],
        );

        endTurn();
        expect(pit().buried, isEmpty);
      });
    }

    // M44 : « jouée ou non ». Seul le menu de debug défausse ainsi aujourd'hui.
    test('🔒 sortie de la main sans etre jouee : sauvee', () {
      newRun([card('marquee')]);
      pose([digger()]);
      deck.discardHand();
      combat.releaseLostMark();

      endTurn();
      expect(pit().buried, isEmpty);
    });

    // M44 : la marque perdue ne revient pas avec la carte.
    test('🔒 jouee puis repiochee dans le tour, elle reste sauvee', () {
      newRun([card('marquee')]);
      pose([digger()]);
      final saved = marked();
      combat.applyPlayerCardPlay(saved);

      play(card('pioche', effects: const [CardEffect(type: 'draw', value: 1)]));
      expect(ids(hand()), [saved.uniqueId]);

      endTurn();
      expect(pit().buried, isEmpty);
    });

    test('repiochee pendant la phase ennemie, elle est tout de meme enterree',
        () {
      newRun([card('marquee')]);
      pose([digger()]);
      final id = pit().markedCardId!;
      run.endTurn();
      deck.discardHand();
      deck.drawCards(1, maxHandSize: 10);
      runEnemyPhase(combat);

      expect(ids(pit().buried), [id]);
      expect(hand(), isEmpty);
    });

    // M44 : « gelé au tour de la Pelletée, il n'enterre rien ».
    test("🔒 gele, il n'enterre rien", () {
      newRun(plainDeck());
      pose([digger()]);
      final id = pit().markedCardId!;
      combat.updateEnemyStats(
        'E0',
        ChargeRules.pose(
          bearer().stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(bearer()),
        ),
      );
      expect(bearer().skipsAction, isTrue);

      endTurn();
      expect(pit().buried, isEmpty);
      expect(ids(discard()), contains(id));

      // La marque ne passe pas au tour suivant.
      combat.endEnemyTurn();
      expect(pit().markedCardId, isNull);
    });
  });

  group('Le supplement par carte enterree (C9)', () {
    test("il suit la fosse a l'instant", () {
      newRun(plainDeck());
      final spadeBlow = digger().intents.last.lead;
      int value() => bearer().effectiveEffect(spadeBlow).effect.value;

      pose([digger()]);
      expect(value(), 10);
      nextTurn();
      expect(value(), 13);

      // Déterrée, la valeur baisse aussitôt.
      play(strike(20));
      expect(pit().buried, isEmpty);
      expect(value(), 10);
    });

    test('il se frappe comme il se montre', () {
      newRun(plainDeck());
      pose([digger()]);
      nextTurn();
      final pv = run.currentState.heroStats.currentPv;
      nextTurn();
      expect(pv - run.currentState.heroStats.currentPv, 13);
    });
  });

  group('Le compte du tour (C10)', () {
    test('il additionne PV et Armure, en un coup ou en dix', () {
      newRun(plainDeck());
      pose([digger()]);
      combat.updateEnemyStats('E0', bearer().stats.copyWith(armure: 4));
      expect(pit().effort, 0);

      hit(10);
      expect(bearer().stats.armure, 0);
      expect(pit().effort, 10);

      play(strike(1, hits: 10));
      expect(pit().effort, 20);
    });

    test("il ne compte jamais plus que ce qu'il avait, ni un soin", () {
      newRun(plainDeck());
      pose([digger()]);
      combat.updateEnemyStats('E0', bearer().stats.copyWith(currentPv: 8));
      final before = pit().effort;

      combat.updateEnemyStats('E0', bearer().stats.copyWith(currentPv: 12));
      expect(pit().effort, before);
      hit(50);
      expect(pit().effort, before + 12);
    });

    test('il ignore un autre que le porteur', () {
      newRun(plainDeck());
      pose([digger(), slimeTest]);
      hit(5, id: 'E1');
      expect(pit().effort, 0);
    });

    test('il ignore la phase ennemie et repart a zero au tour du joueur', () {
      newRun(plainDeck());
      pose([digger()]);
      combat.updateEnemyStats(
        'E0',
        bearer()
            .stats
            .copyWith(armure: 7)
            .addStatus(EffectResolver.createStatus('poison', 5, 3)!),
      );
      hit(2);
      expect(pit().effort, 2);
      final pv = bearer().stats.currentPv;

      endTurn();
      expect(bearer().stats.currentPv, lessThan(pv));
      expect(pit().effort, 2);

      combat.endEnemyTurn();
      expect(pit().effort, 0);
    });
  });

  group('Le deterrement (C11)', () {
    // M44 : la dernière enterrée, une fois par tour.
    test('🔒 la derniere enterree revient en main, une fois par tour', () {
      newRun(plainDeck());
      final [first, second] = buryTwo();

      play(strike(19));
      expect(ids(pit().buried), [first, second]);
      expect(pit().hasUnearthed, isFalse);

      play(strike(1));
      expect(ids(pit().buried), [first]);
      expect(pit().hasUnearthed, isTrue);
      expect(hand().last.uniqueId, second);

      play(strike(40));
      expect(ids(pit().buried), [first]);

      // Le tour suivant rouvre le déterrement.
      nextTurn();
      expect(pit().hasUnearthed, isFalse);
      play(strike(20));
      expect(ids(pit().buried), isNot(contains(first)));
    });

    // M44 : « si ta main est pleine, la carte déterrée va dans ta défausse ».
    test('🔒 main pleine, elle revient en defausse', () {
      newRun(plainDeck());
      final [first, second] = buryTwo();
      run.updateState(
        run.currentState.copyWith(maxHandSize: hand().length),
      );

      play(strike(20));

      expect(ids(pit().buried), [first]);
      expect(ids(hand()), isNot(contains(second)));
      expect(ids(discard()), contains(second));
    });

    test('une signature deterre comme une carte', () {
      const smite = SignatureData(
        id: 'coup_test',
        heroClass: 'berserker',
        nameEn: 'Test',
        nameFr: 'Test',
        cost: 0,
        cooldown: 1,
        type: CardType.attack,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: 20)],
      );
      newRun(plainDeck(), signatures: const [smite]);
      final [first, second] = buryTwo();

      expect(
        combat.playSignature(run.currentState.signatures.single,
            enemyId: 'E0'),
        isTrue,
      );
      expect(ids(pit().buried), [first]);
      expect(hand().last.uniqueId, second);
    });

    // M44 : déterrée à l'ouverture, elle n'est jamais marquée ce tour-là.
    test("🔒 a l'ouverture du tour, apres la marque, si le compte y est deja",
        () {
      newRun([card('seule')]);
      pose([digger(intents: [shovelful(), shovelful()])]);
      final id = pit().markedCardId!;
      endTurn();
      combat.endEnemyTurn();
      expect(ids(pit().buried), [id]);

      // Ce qu'une relique de début de tour ferait au porteur.
      hit(20);
      expect(ids(pit().buried), [id]);
      combat.startPlayerTurn();

      expect(pit().buried, isEmpty);
      expect(ids(hand()), [id]);
      expect(pit().markedCardId, isNull);
      endTurn();
      expect(pit().buried, isEmpty);
    });
  });

  // C8 : la phrase et la pastille ne promettent que ce qui partira.
  test("ce que l'annonce peut dire : la marquee partira, la fosse est pleine, "
      'aucune carte marquee', () {
    Burial said([String id = 'E0']) =>
        PitRules.burialOf(combat.currentState, id);

    newRun(plainDeck());
    pose([digger(), digger(id: 'second_test')]);
    expect(said(), Burial.marked);
    // Une seule fosse par combat : le second n'enterrera rien.
    expect(said('E1'), Burial.noMark);

    combat.applyPlayerCardPlay(marked());
    expect(said(), Burial.noMark);

    newRun(plainDeck());
    buryTwo();
    expect(said(), Burial.pitFull);

    // Déterrer libère une place, mais la marque ne se pose plus ce tour.
    play(strike(20));
    expect(said(), Burial.noMark);
  });

  group('Une seule fosse (C6)', () {
    // M49 : la fosse et la marque du premier porteur du plateau.
    test('🔒 deux porteurs : celle du premier', () {
      newRun(plainDeck());
      pose([digger(), digger(id: 'second_test')]);
      endTurn();

      expect(pit().buried, hasLength(1));
      final [first, second] = combat.currentState.enemies;
      final spadeBlow = digger().intents.last.lead;
      expect(first.effectiveEffect(spadeBlow).effect.value, 13);
      expect(second.effectiveEffect(spadeBlow).effect.value, 10);
    });

    // M49 : un mort ne garde pas une carte.
    test('🔒 porteur mort, combat qui continue : la fosse revient en defausse',
        () {
      newRun(plainDeck());
      final buried = buryTwo([slimeTest]);

      play(strike(999));

      expect(combat.currentState.isCombatEnded, isFalse);
      expect(ids(discard()), containsAll(buried));
      expect(pit().buried, isEmpty);
      expect(pit().effort, 0);
    });

    test('la marque part avec son porteur', () {
      newRun(plainDeck());
      pose([digger(), digger(id: 'second_test')]);
      expect(pit().markedCardId, isNotNull);

      play(strike(999));
      expect(pit().markedCardId, isNull);
      endTurn();
      expect(pit().buried, isEmpty);
    });
  });

  test('apres le combat, le deck est entier (C7)', () {
    final cards = plainDeck();
    newRun(cards);
    buryTwo();

    play(strike(999));
    expect(combat.currentState.isVictory, isTrue);
    expect(ids(deck.state.masterDeck), ids(cards));

    openOnScreen(digger(boss: true));
    expect(pit().buried, isEmpty);
    expect(
      ids([...deck.state.drawPile, ...hand(), ...discard()]),
      unorderedEquals(ids(cards)),
    );
  });
}
