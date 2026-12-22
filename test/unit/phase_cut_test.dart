import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/grave_pit.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La phase qui coupe l'intention annoncée (biomes, vague 3, M58, M66) : son
/// ouverture s'annonce une fois, et une seule, quel que soit ce qui franchit le
/// seuil. Le porteur de test a 100 PV : 4 puis 5 en cycle ; sous 50 %, une
/// ouverture de 20, puis 7 et 8 en cycle.
void main() {
  const hero = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );

  late ProviderContainer container;
  late CombatController combat;
  late RunController run;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    combat = container.read(combatProvider.notifier);
    run = container.read(runProvider.notifier)..startNewRun(hero);
  });
  tearDown(() => container.dispose());

  EnemyPhaseData phase({
    int below = 50,
    bool cuts = true,
    required List<EnemyIntent> opening,
    required List<EnemyIntent> intents,
  }) =>
      EnemyPhaseData(
        below: below,
        cutsIntent: cuts,
        opening: opening,
        intents: intents,
      );

  EnemyData bearer({
    List<EnemyIntent>? intents,
    List<EnemyPhaseData>? phases,
  }) =>
      EnemyData(
        id: 'coupeur_test',
        maxHp: 100,
        baseDamage: 1,
        spritePath: 'coupeur_test.png',
        intents: intents ?? [attackIntent(4), attackIntent(5)],
        phases: phases ??
            [
              phase(
                opening: [attackIntent(20)],
                intents: [attackIntent(7), attackIntent(8)],
              ),
            ],
      );

  /// Entre [data] à [pv] PV, sa première intention tirée, puis [others].
  void pose(
    EnemyData data, {
    int pv = 60,
    EntityStats Function(EnemyInstance enemy)? stats,
    List<EnemyInstance> others = const [],
  }) {
    var enemy = instance(data, id: 'O');
    enemy = enemy.copyWith(stats: enemy.stats.copyWith(currentPv: pv));
    if (stats != null) enemy = enemy.copyWith(stats: stats(enemy));
    final board = [enemy, ...others];
    combat.state = CombatState(
      enemies: [
        for (final e in board)
          e.currentIntent == null ? combat.rollIntent(e, board: board) : e,
      ],
      selectedEnemyId: 'O',
    );
  }

  EnemyInstance foe() =>
      combat.currentState.enemies.singleWhere((e) => e.id == 'O');
  int heroPv() => run.currentState.heroStats.currentPv;

  /// Le montant du coup annoncé.
  int shown() => foe().currentIntent!.lead.effect.value;

  void hurt(int pv) => combat.updateEnemyStats(
        'O',
        foe().stats.copyWith(currentPv: pv),
      );

  /// Joue une attaque de [value] sur le porteur, par le vrai chemin.
  void strike(int value, {int hits = 1}) {
    final card = CardInstance(
      data: CardData(
        id: 'coup_test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: value, hits: hits)],
      ),
    );
    final deck = container.read(deckProvider.notifier);
    deck.initializeStarterDeck([card]);
    deck.startCombat(
      handSize: 0,
      maxHandSize: GameConstants.startingMaxHandSize,
    );
    deck.state = deck.state.copyWith(hand: [card]);
    combat.applyPlayerCardPlay(card);
  }

  /// La phase ennemie et sa fin ; rend les PV que le héros y perd.
  int enemyTurn() {
    final before = heroPv();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    return before - heroPv();
  }

  /// Ce que le héros perd aux [turns] tours suivants.
  List<int> losses(int turns) =>
      [for (var turn = 0; turn < turns; turn++) enemyTurn()];

  EntityStats charged(EnemyInstance enemy, String charge, int points) =>
      ChargeRules.pose(
        enemy.stats,
        shippedChargeCatalog()[charge]!,
        points,
        ChargeRules.bearerOf(enemy),
      );

  group('🔒 M58, l ouverture prend la place de l annonce', () {
    test('un coup de carte coupe dans l instant ; l ouverture se joue, puis le '
        'cycle depuis son debut', () {
      pose(bearer());
      expect(shown(), 4);

      strike(20);

      expect(foe().phaseIndex, 1);
      expect(foe().currentIntent, same(foe().data.openingAt(1).single));
      expect(foe().intentStep, 1);
      expect(losses(4), [20, 7, 8, 7]);
    });

    test('une ouverture de deux intentions : la seconde est l annonce suivante',
        () {
      pose(bearer(phases: [
        phase(
          opening: [attackIntent(20), attackIntent(21)],
          intents: [attackIntent(7)],
        ),
      ]));

      strike(20);

      expect(losses(4), [20, 21, 7, 7]);
    });

    test('un coup mortel ne coupe pas', () {
      pose(bearer());

      strike(80);

      final dead = combat.currentState.defeatedEnemies.single;
      expect(dead.phaseIndex, 0);
      expect(dead.currentIntent, same(dead.data.intents.first));
    });
  });

  group('🔒 M66, le Feu et le Poison du debut de la phase ennemie coupent', () {
    test('le Feu : l ouverture se joue dans cette phase, une fois', () {
      pose(bearer(), pv: 52, stats: (e) => charged(e, 'burn', 3));

      combat.startEnemyTurn();

      expect(foe().stats.currentPv, 40);
      expect(shown(), 20);
      while (combat.resolveNextFireWave()) {}
      combat.resolveEnemyStatuses();
      final before = heroPv();
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(before - heroPv(), 20);
      combat.endEnemyTurn();
      expect(losses(2), [7, 8]);
    });

    test('le Poison de meme', () {
      pose(
        bearer(),
        pv: 52,
        stats: (e) =>
            e.stats.addStatus(EffectResolver.createStatus('poison', 5, 1)!),
      );

      expect(losses(3), [20, 7, 8]);
      expect(foe().stats.currentPv, 47);
    });
  });

  group('🔒 M66, les ennemis ont commence a agir : rien n est coupe', () {
    test('avant l action du porteur : l annoncee se joue, l ouverture suit', () {
      final other = instance(
        bearer(intents: [guardIntent(1)], phases: const []),
        id: 'A',
      );
      pose(bearer(), others: [other]);
      runEnemyPhaseStart(combat);
      final before = heroPv();
      for (final action in combat.enemyActions()) {
        if (action.enemyId == 'O') hurt(40);
        expect(foe().currentIntent, same(foe().data.intents.first));
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(before - heroPv(), 4);

      combat.endEnemyTurn();

      expect(shown(), 20);
      expect(foe().intentStep, 1);
      expect(losses(3), [20, 7, 8]);
    });

    test('apres son action : l ouverture est l annonce suivante', () {
      pose(bearer());
      runEnemyPhase(combat);

      hurt(40);

      expect(shown(), 4);
      combat.endEnemyTurn();
      expect(losses(3), [20, 7, 8]);
    });

    // La marque d'un ennemi frappe à la fermeture de la phase ; la phase peut
    // n'avoir vu aucune action demandée.
    for (final acted in [true, false]) {
      test('une marque a la fermeture, actions jouees : $acted', () {
        pose(
          bearer(),
          stats: (e) =>
              e.stats.addStatus(EffectResolver.createStatus('mark', 20, 1)!),
        );
        acted ? runEnemyPhase(combat) : runEnemyPhaseStart(combat);

        combat.closeEnemyPhase();

        expect(foe().stats.currentPv, 40);
        expect(foe().phaseIndex, 1);
        expect(shown(), 4);
        combat.endEnemyTurn();
        expect(shown(), 20);
        expect(foe().intentStep, 1);
        expect(losses(3), [20, 7, 8]);
      });
    }

    test('le tour suivant du joueur coupe de nouveau', () {
      pose(bearer());
      enemyTurn();
      expect(shown(), 5);

      strike(20);

      expect(losses(2), [20, 7]);
    });
  });

  group('🔒 M58, plusieurs seuils d un coup : la derniere phase decide', () {
    EnemyData twoSteps({required bool first, required bool last}) => bearer(
          phases: [
            phase(
              cuts: first,
              opening: [attackIntent(20)],
              intents: [attackIntent(7)],
            ),
            phase(
              below: 25,
              cuts: last,
              opening: [attackIntent(30)],
              intents: [attackIntent(9)],
            ),
          ],
        );

    test('elle coupe : son ouverture seule s annonce', () {
      pose(twoSteps(first: false, last: true));
      strike(50);
      expect(foe().phaseIndex, 2);
      expect(losses(3), [30, 9, 9]);
    });

    test('elle ne coupe pas : l annoncee se joue, son ouverture suit', () {
      pose(twoSteps(first: true, last: false));
      strike(50);
      expect(foe().phaseIndex, 2);
      expect(losses(3), [4, 30, 9]);
    });

    test('deux seuils en deux coups : la seconde coupe l ouverture de la '
        'premiere', () {
      pose(twoSteps(first: true, last: true));
      strike(20);
      expect(shown(), 20);
      strike(20);
      expect(losses(3), [30, 9, 9]);
    });
  });

  test('🔒 M66, gele, il perd l ouverture comme toute action', () {
    pose(bearer(), stats: (e) => charged(e, 'freeze', 3));
    expect(foe().skipsAction, isTrue);

    strike(20);

    expect(shown(), 20);
    expect(losses(3), [0, 7, 8]);
  });

  group('🔒 M66, l intention coupee est perdue, quelle qu elle soit', () {
    test('un elan', () {
      pose(bearer(intents: [windUpIntent(), attackIntent(19)]));
      strike(20);
      expect(losses(3), [20, 7, 8]);
    });

    test('une marque', () {
      const mark = EnemyIntent([
        EnemyEffect(
          CardEffect(
            type: 'apply_status',
            value: 40,
            statusId: 'mark',
            duration: 2,
          ),
          EnemyEffectTarget.hero,
        ),
      ]);
      pose(bearer(intents: [mark, attackIntent(5)]));
      strike(20);
      expect(losses(3), [20, 7, 8]);
      expect(run.currentState.heroStats.statuses, isEmpty);
    });

    test('un coup deja annule : l ouverture part', () {
      final needy = EnemyIntent(
        attackIntent(28).effects,
        needs: IntentNeed.armor,
        brokenFr: 'Cassé !',
        brokenEn: 'Broken!',
      );
      pose(bearer(intents: [needy, attackIntent(5)]));
      expect(foe().isCancelled, isTrue);

      strike(20);

      expect(foe().isCancelled, isFalse);
      expect(losses(2), [20, 7]);
    });

    test('annule, puis coupe par le Feu, la phase ennemie ouverte', () {
      final needy = EnemyIntent(
        attackIntent(28).effects,
        needs: IntentNeed.armor,
        brokenFr: 'Cassé !',
        brokenEn: 'Broken!',
      );
      pose(
        bearer(intents: [needy, attackIntent(5)]),
        pv: 52,
        stats: (e) => charged(e, 'burn', 3),
      );
      expect(foe().isCancelled, isTrue);

      expect(losses(2), [20, 7]);
    });

    test('un enterrement : la carte marquee est liberee', () {
      const bury = EnemyIntent([
        EnemyEffect(
          CardEffect(type: 'damage', value: 5),
          EnemyEffectTarget.hero,
        ),
        EnemyEffect(
          CardEffect(type: 'bury', value: 1),
          EnemyEffectTarget.hero,
          max: 2,
        ),
      ]);
      pose(bearer(intents: [bury, attackIntent(5)]));
      combat.updateState(
        combat.currentState.copyWith(pit: GravePit(markedCardId: 'carte')),
      );
      expect(combat.currentState.pit.markedCardId, 'carte');

      hurt(40);

      expect(combat.currentState.pit.markedCardId, isNull);
    });
  });

  test('l ouverture qui vise un allie a sa cible des la coupe, et la sienne '
      'seule', () {
    final json = mereJson();
    final [hungry, angry] =
        (json['phases'] as List).cast<Map<String, dynamic>>();
    final mother = EnemyData.fromJson({
      ...json,
      'phases': [
        {...hungry, 'cutsIntent': true},
        {...angry, 'cutsIntent': true},
      ],
    });
    EnemyInstance egg() => instance(oeufTest, id: 'oeuf', summonerId: 'O');

    pose(mother, pv: 200, others: [egg()]);
    hurt(90);

    expect(foe().currentIntent!.lead.isDevour, isTrue);
    expect(foe().intentTargetId, 'oeuf');
    expect(foe().preyPv, 100);
    expect(foe().intentStep, 1);

    // La colère coupe une annonce qui visait un petit : plus aucune cible.
    pose(mother, pv: 200);
    combat.updateEnemy(foe().copyWith(intentTargetId: 'disparu'));
    hurt(90);

    expect(shown(), 24);
    expect(foe().intentTargetId, isNull);
  });
}
