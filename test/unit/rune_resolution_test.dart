import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'shipped_data.dart';
import 'scripted_random.dart';

/// Les runes livrées, jouées sur les vraies cartes par
/// `EffectResolver.resolveCard` (spec P-43 E1, §4.4, §4.8).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;
  late String enemyId;

  // `setUpAll` : `GameDataRegistry` ecrit un singleton statique, un seul
  // registre par fichier.
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  void startAs(String heroId) =>
      run.startNewRun(registry.heroes.singleWhere((h) => h.id == heroId));

  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
    // Le Paladin : ni Puissance ni critique au depart, les chiffres sont nets.
    startAs('paladin');
    final enemy = EnemyInstance(
      data: registry.enemies.first,
      stats: EntityStats(maxPv: 100, currentPv: 100, armure: 0, might: 0),
    );
    enemyId = enemy.id;
    combat.state = CombatState(
      enemies: [enemy],
      selectedEnemyId: enemyId,
      turnPhase: TurnPhase.player,
    );
  });

  tearDown(() => container.dispose());

  CardInstance card(
    String id, {
    CardRarity? rarity,
    List<String> runes = const [],
  }) =>
      CardInstance(
        data: registry.cards.singleWhere((c) => c.id == id),
        rarity: rarity,
        forgeUpgrades: runes,
      );

  EntityStats hero() => run.currentState.heroStats;
  EntityStats enemy() => combat.currentState.enemies.single.stats;
  List<StatusEffect> enemyStatuses(String id) =>
      enemy().statuses.where((s) => s.id == id).toList();

  void play(CardInstance card, {Random? random}) {
    // Assez de mana pour jouer plusieurs cartes dans un meme cas.
    run.updateState(run.currentState
        .copyWith(heroStats: hero().copyWith(currentMana: 9)));
    final played = EffectResolver.resolveCard(
      card,
      run,
      deck,
      combat,
      enemyId,
      container.read(effectRegistryProvider),
      random: random,
    );
    expect(played, isTrue);
  }

  test('Tranchant et Endurci : 15 % de la base par niveau, au moins +1', () {
    int dealt() => 100 - enemy().currentPv;
    int armor() => hero().armure;
    final cases = [
      (
        label: 'Tranchant 1 sur une Frappe commune : +1',
        card: card('strike_basic', runes: const ['sharp:1']),
        measure: dealt,
        expected: 6 + 1,
      ),
      (
        label: 'Tranchant 2 sur une Frappe legendaire : +4',
        card: card('strike_basic',
            rarity: CardRarity.legendary, runes: const ['sharp:2']),
        measure: dealt,
        expected: 12 + 4,
      ),
      (
        label: 'Endurci 1 sur une Defense : +1',
        card: card('defend_basic', runes: const ['hardened:1']),
        measure: armor,
        expected: 5 + 1,
      ),
      (
        label: 'Endurci 1 sur un Mur de Fer : +2',
        card: card('iron_wall', runes: const ['hardened:1']),
        measure: armor,
        expected: 10 + 2,
      ),
    ];
    for (final c in cases) {
      final before = c.measure();
      play(c.card);
      expect(c.measure() - before, c.expected, reason: c.label);
    }
  });

  group('les effets ajoutes passent par le registre de strategies', () {
    test('Veloce pioche une carte', () {
      final waiting = card('defend_basic');
      deck.state = deck.state.copyWith(drawPile: [waiting]);

      play(card('strike_basic', runes: const ['quick:1']));

      expect(deck.state.hand.map((c) => c.uniqueId), [waiting.uniqueId]);
    });

    test('Econome rend un mana', () {
      play(card('strike_basic', runes: const ['eco:1']));
      expect(hero().currentMana, 9 - 1 + 1);
    });
  });

  // Les trois runes neuves, sur les vraies cartes (spec P-43 E2, §4.1, §4.2).
  group('Allege, Precis et Spectral', () {
    test('Allege : la Frappe ne coute plus de mana', () {
      play(card('strike_basic', runes: const ['cheap:1']));
      expect(hero().currentMana, 9);
    });

    test('Precis : le critique de la carte s ajoute a celui du heros', () {
      // 50 % du heros et 50 % de Precis 10 : le coup est critique, x1,5. Vingt
      // coups, pour qu'un fil coupe ne passe pas sur la chance (50 % du heros
      // seul : une chance sur un million de les voir tous critiques).
      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(critChance: 50)));
      for (var i = 0; i < 20; i++) {
        combat.state = combat.currentState.copyWith(enemies: [
          combat.currentState.enemies.single
              .copyWith(stats: enemy().copyWith(currentPv: 100)),
        ]);
        play(card('strike_basic', runes: const ['precise:10']));
        expect(enemy().currentPv, 100 - 9, reason: 'coup ${i + 1}');
      }
    });

    test('Spectral 1 sur une Frappe commune : +40 % de la base, +2', () {
      play(card('strike_basic', runes: const ['spectral:1']));
      expect(enemy().currentPv, 100 - (6 + 2));
    });
  });

  group('les statuts des runes : addStatus, sans source (spec E0, A4)', () {
    test('Coup de Tonnerre et Surcharge, trois fois : 5, 10 puis 14 degats', () {
      // La Foudre s'ajoute au coup : sous le seuil +1 par point, chargee (des
      // la deuxieme pose de la rune, a 3 points) +2 par point (D86).
      final hp = <int>[];
      for (var i = 0; i < 3; i++) {
        play(card('thunder_clap', runes: const ['shocking:1']));
        hp.add(enemy().currentPv);
      }
      expect(hp, [100 - 5, 100 - 5 - 10, 100 - 5 - 10 - 14]);
      expect(enemyStatuses('shock').map((s) => (s.value, s.sourceId)),
          [(6, null)]);
    });

    test('Brulant 2, joue deux fois : une brulure de 4, duree 1', () {
      for (var i = 0; i < 2; i++) {
        play(card('strike_basic', runes: const ['burning:2']));
      }
      expect(
        enemyStatuses('burn').map((s) => (s.value, s.duration, s.sourceId)),
        [(4, 1, null)],
      );
    });

    test('Congelant, joue deux fois : une seule entree de gel, de 2', () {
      for (var i = 0; i < 2; i++) {
        play(card('strike_basic', runes: const ['freezing:1']));
      }
      expect(enemyStatuses('freeze').map((s) => s.value), [2]);
    });

    test('Trait de Glace pose 2 Gel : 2/3, non gele', () {
      play(card('ice_bolt'));
      expect(enemyStatuses('freeze').map((s) => s.value), [2]);
      final line = ChargeRules.linesFor(enemy()).single;
      expect(
        (line.points, line.threshold, line.state),
        (2, 3, ChargeState.none),
      );
    });

    test('Congelant 1 pose 1 Gel : 1/3', () {
      play(card('strike_basic', runes: const ['freezing:1']));
      expect(enemyStatuses('freeze').map((s) => s.value), [1]);
      final line = ChargeRules.linesFor(enemy()).single;
      expect(
        (line.points, line.threshold, line.state),
        (1, 3, ChargeState.none),
      );
    });

    test('Boule de Feu et Brulant 1 : une brulure de 3, duree 1', () {
      // La rune pose avant la carte, dont la brulure rejoint la sienne.
      play(card('fireball', runes: const ['burning:1']));
      expect(enemyStatuses('burn').map((s) => (s.value, s.duration)), [(3, 1)]);
    });
  });

  // Perforant : une part de l'Armure ne protège pas et n'est pas consommée
  // (spec §4.6, A16).
  group('Perforant', () {
    void armEnemy(int armor) {
      combat.updateEnemyStats(enemyId, enemy().copyWith(armure: armor));
    }

    (int, int) afterPlaying(CardInstance played) {
      play(played);
      return (enemy().currentPv, enemy().armure);
    }

    test('Perforant 1 contre 10 Armure : 3 ignores', () {
      armEnemy(10);
      expect(afterPlaying(card('heavy_strike', runes: const ['piercing:1'])),
          (95, 3));
      armEnemy(10);
      combat.updateEnemyStats(enemyId, enemy().copyWith(currentPv: 100));
      expect(afterPlaying(card('heavy_strike')), (98, 0));
    });

    test('Perforant : au moins L, jamais plus que l Armure presente', () {
      armEnemy(1);
      expect(afterPlaying(card('strike_basic', runes: const ['piercing:1'])),
          (94, 1));
      combat.updateEnemyStats(enemyId, enemy().copyWith(currentPv: 100));
      armEnemy(0);
      expect(afterPlaying(card('strike_basic', runes: const ['piercing:1'])),
          (94, 0));
    });

    test('Perforant 4 : toute l Armure ignoree, et gardee', () {
      armEnemy(10);
      expect(afterPlaying(card('strike_basic', runes: const ['piercing:4'])),
          (94, 10));
    });
  });

  // Vampirique : le soin de la rune, une fois par carte, sans critique (A18).
  group('Vampirique', () {
    CardInstance custom(int damage, List<String> runes) => CardInstance(
          data: CardData(
            id: 'test_hit',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [CardEffect(type: 'damage', value: damage)],
          ),
          forgeUpgrades: runes,
        );

    setUp(() {
      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(currentPv: 50)));
    });

    test('Vampirique 1 : 20 % des degats infliges, demie vers le haut', () {
      play(card('heavy_strike', runes: const ['lifesteal:1']));
      expect(hero().currentPv, 52);
    });

    test('Vampirique : au moins L, jamais plus que les degats infliges', () {
      play(custom(1, const ['lifesteal:1']));
      expect(hero().currentPv, 51);

      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(currentPv: 50)));
      play(custom(2, const ['lifesteal:3']));
      expect(hero().currentPv, 52);
    });

    test('Vampirique et le Vol de vie de Soif de Sang soignent tous deux, une '
        'fois par carte', () {
      run.applyLifestealBuff(value: 2, duration: 3);
      play(card('strike_basic', runes: const ['lifesteal:1']));
      expect(hero().currentPv, 50 + 2 + 1);
    });
  });

  // Ricochant : chaque autre ennemi vivant prend une part du coup, par coup,
  // sur le pipeline de sa propre cible (spec §3.6, §4.6, A17).
  group('Ricochant', () {
    late List<String> ids;

    EntityStats stats(int pv) =>
        EntityStats(maxPv: 100, currentPv: pv, armure: 0, might: 0);

    void faceEnemies([List<int> pvs = const [100, 100, 100]]) {
      final enemies = [
        for (final pv in pvs)
          EnemyInstance(data: registry.enemies.first, stats: stats(pv)),
      ];
      ids = [for (final e in enemies) e.id];
      combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: ids.first,
        turnPhase: TurnPhase.player,
      );
    }

    EntityStats statsOf(int index) => combat.currentState.enemies
        .singleWhere((e) => e.id == ids[index])
        .stats;

    List<int> pvs() => [for (var i = 0; i < ids.length; i++) statsOf(i).currentPv];

    void edit(int index, EntityStats Function(EntityStats) change) =>
        combat.updateEnemyStats(ids[index], change(statsOf(index)));

    void playOnFirst(CardInstance played) {
      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(currentMana: 9)));
      expect(
        EffectResolver.resolveCard(
          played,
          run,
          deck,
          combat,
          ids.first,
          container.read(effectRegistryProvider),
        ),
        isTrue,
      );
    }

    CardInstance custom(int damage, List<String> runes) => CardInstance(
          data: CardData(
            id: 'test_hit',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: [CardEffect(type: 'damage', value: damage)],
          ),
          forgeUpgrades: runes,
        );

    setUp(faceEnemies);

    test('Ricochant 1 : chaque autre ennemi vivant prend 25 % du coup, demie '
        'vers le haut, au moins 1', () {
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      expect(pvs(), [94, 98, 98]);

      faceEnemies();
      playOnFirst(custom(1, const ['splash:1']));
      expect(pvs(), [99, 99, 99]);

      faceEnemies(const [100, 100, 0]);
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      expect(pvs(), [94, 98, 0]);
    });

    test('l eclaboussure passe le pipeline de sa cible : son Electrocution et '
        'sa Vulnerabilite', () {
      edit(
        1,
        (s) => s.copyWith(statuses: const [
          StatusEffect(
              id: 'shock',
              name: 'shock',
              type: StatusType.debuff,
              value: 2,
              duration: 2),
          StatusEffect(
              id: 'vulnerable',
              name: 'vulnerable',
              type: StatusType.debuff,
              value: 2,
              duration: 2),
        ]),
      );
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      // (2 + 2) x 1,5 = 6 ; le troisieme ennemi n'a rien de tout cela.
      expect(pvs(), [94, 94, 98]);
    });

    test('le heros gele inflige -50 % a l eclaboussure de Ricochant aussi',
        () {
      run.updateState(run.currentState.copyWith(
        heroStats: hero().copyWith(charges: {
          'freeze': ChargeTrack.start(
            container.read(chargeCatalogProvider)['freeze']!,
            ChargeBearer.hero,
          ).copyWith(state: ChargeState.brokenActive),
        }),
      ));
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      // 6 -> 3 sur la cible ; l'eclaboussure, 2 calcules avant le pipeline,
      // passe le pipeline avec le heros pour attaquant : 1.
      expect(pvs(), [97, 99, 99]);
    });

    test('l eclaboussure est absorbee par l Armure de sa cible, Perforant '
        'compris', () {
      edit(1, (s) => s.copyWith(armure: 5));
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      expect((statsOf(1).currentPv, statsOf(1).armure), (100, 3));

      faceEnemies();
      edit(1, (s) => s.copyWith(armure: 5));
      playOnFirst(
          card('strike_basic', runes: const ['splash:1', 'piercing:4']));
      expect((statsOf(1).currentPv, statsOf(1).armure), (98, 5));
    });

    test('les eclaboussures comptent dans le vol de vie, statut et rune', () {
      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(currentPv: 50)));
      run.applyLifestealBuff(value: 99, duration: 3);
      playOnFirst(
          card('strike_basic', runes: const ['splash:1', 'lifesteal:1']));
      // 6 + 2 + 2 = 10 degats : le statut soigne 10, la rune 20 % = 2.
      expect(pvs(), [94, 98, 98]);
      expect(hero().currentPv, 50 + 10 + 2);
    });

    test('un critique se tire pour chaque cible', () {
      // Le heros n'a aucun critique : seul le bonus de Precis (20 niveaux de
      // 5 points, soit 100 %) peut en donner, et il doit atteindre chaque
      // cible touchee.
      expect(hero().effectiveCritChance, 0);
      playOnFirst(
          card('strike_basic', runes: const ['precise:20', 'splash:1']));
      // La base de l'eclaboussure, 2, est prise avant le pipeline : 2 x 1,5.
      expect(pvs(), [100 - 9, 100 - 3, 100 - 3]);

      // Sans la rune, aucune des trois cibles ne critique.
      faceEnemies();
      playOnFirst(card('strike_basic', runes: const ['splash:1']));
      expect(pvs(), [94, 98, 98]);
    });
  });

  // L'echo : une seconde resolution des effets, pas un second jeu (spec §4.7,
  // A15, P-3 (a)).
  group('Resonant', () {
    test('jet reussi : les effets se resolvent une seconde fois, sans rien '
        'payer', () {
      play(card('strike_basic', runes: const ['echo:1']),
          random: ScriptedRandom([0]));

      expect(enemy().currentPv, 100 - 12);
      expect(hero().currentMana, 9 - 1);
    });

    test('jet manque : une seule resolution', () {
      play(card('strike_basic', runes: const ['echo:1']),
          random: ScriptedRandom([99]));

      expect(enemy().currentPv, 100 - 6);
    });

    test('un seul jet : jamais de troisieme resolution', () {
      // 7 niveaux de 15 % : 105 %, le jet reussit toujours.
      play(card('strike_basic', runes: const ['echo:7']),
          random: ScriptedRandom([0, 0]));

      expect(enemy().currentPv, 100 - 12);
    });

    test('la cible meurt a la premiere resolution : les degats se perdent, '
        'les effets sur soi se rejouent', () {
      final enemies = [
        for (final pv in [6, 100])
          EnemyInstance(
            data: registry.enemies.first,
            stats: EntityStats(maxPv: 100, currentPv: pv, armure: 0, might: 0),
          ),
      ];
      combat.state = CombatState(
        enemies: enemies,
        selectedEnemyId: enemies.first.id,
        turnPhase: TurnPhase.player,
      );
      run.updateState(run.currentState
          .copyWith(heroStats: hero().copyWith(currentMana: 9)));
      final attack = CardInstance(
        data: const CardData(
          id: 'test_hit',
          cost: 1,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: CardTarget.singleEnemy,
          effects: [
            CardEffect(type: 'damage', value: 6),
            CardEffect(type: 'armor', value: 3),
          ],
        ),
        forgeUpgrades: const ['echo:7'],
      );

      expect(
        EffectResolver.resolveCard(attack, run, deck, combat,
            enemies.first.id, container.read(effectRegistryProvider),
            random: ScriptedRandom([0])),
        isTrue,
      );

      final left = combat.currentState.enemies;
      expect(left[0].stats.currentPv, 0);
      expect(left[1].stats.currentPv, 100);
      expect(hero().armure, 6);
    });

    test('l echo ne declenche aucun evenement carte jouee', () {
      final flux = registry.passives.singleWhere((p) => p.id == 'mana_flux');
      run.startNewRun(registry.heroes.singleWhere((h) => h.id == 'mage'), flux);
      final skills = [
        for (var i = 0; i < 2; i++)
          CardInstance(
            data: CardData(
              id: 'test_skill_$i',
              cost: 0,
              type: CardType.skill,
              rarity: CardRarity.common,
              target: CardTarget.self,
              effects: const [CardEffect(type: 'armor', value: 1)],
            ),
            forgeUpgrades: const ['echo:7'],
          ),
      ];
      deck.state = deck.state.copyWith(hand: skills, discardPile: const []);
      combat.state = CombatState(
        enemies: combat.currentState.enemies,
        turnPhase: TurnPhase.player,
      );
      final mana = hero().currentMana;

      for (final skill in skills) {
        combat.applyPlayerCardPlay(skill);
      }

      // Quatre Competences comptees (seuil 3) auraient monte le mana de 1.
      expect(hero().currentMana, mana);
      expect(combat.currentState.cardsPlayedThisTurn, 2);
      expect(deck.state.discardPile, hasLength(2));
    });
  });

  test('G1 : un Coup Empoisonne legendaire inflige 7 degats et pose 5 Poison',
      () {
    play(card('poison_stab', rarity: CardRarity.legendary));
    expect(enemy().currentPv, 100 - 7);
    expect(
      enemyStatuses('poison').map((s) => (s.value, s.duration)),
      [(5, 2)],
    );
  });

  test('le Berserker convertit en une fois l armure de la carte et celle de '
      'la rune', () {
    // Defense (5) et Endurci 1 (+1) : un seul gain de 6, converti a 0,5.
    startAs('berserker');

    play(card('defend_basic', runes: const ['hardened:1']));

    expect(hero().armure, 0);
    expect(
      hero().statuses.where((s) => s.id == 'might').map((s) => s.value),
      [3],
    );
  });
}
