import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/services/effects/effect_strategy.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'scripted_random.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La phase qui fait entrer un ennemi à son passage (bestiaire, vague 10, A18 à
/// A21, B300, B316), sur le Roi de test : sous 75 % de ses 100 PV, un Slime ;
/// sous 50 %, un Rat.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const berserker = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(Random(0)),
      ],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(berserker);
  });

  tearDown(() => container.dispose());

  EnemyInstance enter(EnemyData data, String id) =>
      combat.rollIntent(instance(data, id: id));

  EnemyInstance king() => enter(roiTest, 'K');

  void pose(List<EnemyInstance> enemies, {String? selected}) {
    combat.state = CombatState(
      enemies: enemies,
      selectedEnemyId: selected ?? enemies.first.id,
    );
  }

  List<EnemyInstance> board() => combat.currentState.enemies;
  List<String> species() => [for (final e in board()) e.data.id];
  EnemyInstance byId(String id) => board().singleWhere((e) => e.id == id);
  EnemyInstance only(String species) =>
      board().singleWhere((e) => e.data.id == species);

  void setPv(String id, int pv) =>
      combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: pv));

  EnemyInstance burning(EnemyInstance enemy, int points) => enemy.copyWith(
        stats: ChargeRules.pose(
          enemy.stats,
          shippedChargeCatalog()['burn']!,
          points,
          ChargeRules.bearerOf(enemy),
        ),
      );

  CardInstance card({
    CardTarget target = CardTarget.singleEnemy,
    required List<CardEffect> effects,
    List<String> runes = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'coup_test',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: target,
          effects: effects,
        ),
        forgeUpgrades: runes,
      );

  CardEffect hit(int value, {int hits = 1}) =>
      CardEffect(type: 'damage', value: value, hits: hits);

  void play(CardInstance card) {
    container.read(deckProvider.notifier).state =
        container.read(deckProvider).copyWith(hand: [card]);
    combat.applyPlayerCardPlay(card);
  }

  /// [entrant] tel qu'il vient d'entrer : pleins PV, ni statut, ni charge, ni
  /// trace d'un coup.
  void expectUntouched(EnemyInstance entrant) {
    expect(entrant.stats.currentPv, entrant.stats.maxPv);
    expect(entrant.stats.statuses, isEmpty);
    expect(entrant.stats.charges, isEmpty);
    expect(entrant.stats.traitLog, isEmpty);
    expect(entrant.stats.chargeHits, isEmpty);
  }

  group('L entree au passage (A18, A19)', () {
    test('une encoche, un entrant, a droite, au nom du Roi', () {
      pose([king(), enter(ogreTest, 'O')]);
      final announced = byId('K').currentIntent;

      setPv('K', 74);

      expect(species(), ['roi_test', 'slime_test', 'ogre_test']);
      final slime = only('slime_test');
      expect(slime.summonerId, 'K');
      expect(slime.stats.maxPv, slimeDetache.maxHp);
      expect(slime.stats.might, slimeDetache.attack);
      expect(slime.currentIntent, same(slimeTest.intents.single));
      expect(
        slime.effectiveIntent!.lead.effect.value,
        slimeDetache.attack,
      );
      expect(slime.xpReward, 0);
      expect(slime.goldReward, 0);
      // La meute et le passage se lisent dans la meme ecriture ; le coup
      // annonce se joue quand meme (A21).
      expect(byId('K').livingSummons, 1);
      expect(byId('K').phaseIndex, 1);
      expect(byId('K').currentIntent, same(announced));
    });

    test('l echelle du boss, le rang ordinaire', () {
      final boss = CombatController.scaledEnemy(
        roiTest,
        families: shippedEncounterRules().families,
        coefficient: 2,
        attackRatio: 1.5,
        hpExponent: 2,
        attackExponent: 0.5,
        openTierSteps: 3,
        isBoss: true,
      ).copyWith(id: 'K');
      pose([boss]);

      setPv('K', boss.stats.maxPv * 74 ~/ 100);

      final slime = only('slime_test');
      expect(slime.stats.maxPv, slimeDetache.hpAt(1, boss.hpCoefficient));
      expect(
        slime.stats.might,
        slimeDetache.attackAt(1, boss.attackCoefficient),
      );
      expect(slime.openTierSteps, 3);
      expect(slime.isBoss, isFalse);
      expect(slime.rank, EnemyRank.normal);
    });

    // 🔒 M35 : un entrant a recu la force de celui qui l'appelle, et monte
    // d'autant de tiers que lui.
    test('🔒 la promotion de celui qui l appelle, aux valeurs propres (M35)',
        () {
      const promotion = EnemyPromotion(tiers: 2, hp: 1.7, attack: 2.1);
      final caller = CombatController.scaledEnemy(
        roiTest,
        families: shippedEncounterRules().families,
        coefficient: 2,
        promotion: promotion,
      ).copyWith(id: 'K');
      pose([caller]);

      setPv('K', caller.stats.maxPv * 74 ~/ 100);

      final slime = only('slime_test');
      expect(slime.promotion, same(promotion));
      expect(slime.stats.maxPv, (slimeDetache.maxHp * 2 * 1.7).round());
      expect(
        slime.effectiveIntent!.lead.effect.value,
        (slimeDetache.attack * 2 * 2.1).round(),
      );
    });

    test('deux encoches d un coup : deux entrants, dans l ordre', () {
      pose([king()]);

      setPv('K', 40);

      // Le premier a droite, le second a gauche (B182).
      expect(species(), ['rat_test', 'roi_test', 'slime_test']);
      expect(byId('K').phaseIndex, 2);
      expect(byId('K').livingSummons, 2);
    });

    test('deux encoches en deux ecritures : le meme plateau', () {
      pose([king()]);
      setPv('K', 60);
      setPv('K', 40);
      expect(species(), ['rat_test', 'roi_test', 'slime_test']);
    });

    test('un soutien sans cible designe l entrant dans la meme ecriture', () {
      final healer = EnemyData(
        id: 'soigneur_test',
        maxHp: 20,
        baseDamage: 1,
        spritePath: '',
        intents: [
          EnemyIntent.fromJson({
            'effects': [
              {
                'type': 'heal',
                'value': 5,
                'target': 'ally',
                'select': {'rule': 'most_wounded'},
              },
            ],
          }),
        ],
        phases: [
          phaseTest(
            below: 75,
            intents: [massue(5)],
            onEnter: const [slimeDetache],
          ),
        ],
      ).withEntrants({slimeTest.id: slimeTest});
      pose([enter(healer, 'H')]);
      expect(byId('H').intentTargetId, isNull);

      setPv('H', 10);

      expect(byId('H').intentTargetId, only('slime_test').id);
    });

    test('coup mortel, aucun', () {
      pose([king()]);
      play(card(effects: [hit(200)]));
      expect(board(), isEmpty);
      expect(combat.currentState.isVictory, isTrue);
    });

    test('franchir puis tuer : l entrant reste, la victoire attend', () {
      pose([king()]);

      play(card(effects: [hit(60, hits: 2)]));

      expect(species().toSet(), {'slime_test', 'rat_test'});
      expect(combat.currentState.isCombatEnded, isFalse);
      for (final entrant in board()) {
        expectUntouched(entrant);
      }

      for (final entrant in List.of(board())) {
        setPv(entrant.id, 0);
      }
      combat.cleanDeadEnemies();
      expect(combat.currentState.isVictory, isTrue);
      // L entrant ne rapporte rien : seul le Roi est vaincu.
      expect([for (final e in combat.currentState.defeatedEnemies) e.id], ['K']);
    });

    test('l ecriture rejouee n en ajoute pas', () {
      pose([king()]);
      setPv('K', 70);
      final entered = only('slime_test').id;

      combat.updateState(combat.currentState);
      setPv('K', 70);
      setPv('K', 100);
      setPv('K', 70);

      expect(species(), ['roi_test', 'slime_test']);
      expect(only('slime_test').id, entered);
    });

    test('six ennemis, aucun ; cinq, un seul', () {
      pose([king(), for (var i = 0; i < 5; i++) enter(ogreTest, 'O$i')]);
      setPv('K', 40);
      expect(board(), hasLength(6));
      expect(byId('K').phaseIndex, 2);

      pose([king(), for (var i = 0; i < 4; i++) enter(ogreTest, 'O$i')]);
      setPv('K', 40);
      expect(board(), hasLength(6));
      expect(only('slime_test').summonerId, 'K');
    });

    test('heros mort, rien', () {
      pose([king()]);
      run.updateHeroStats((s) => s.copyWith(currentPv: 0));
      setPv('K', 70);
      expect(species(), ['roi_test']);
    });

    test('combat fini, rien', () {
      combat.state = CombatState(enemies: [king()], isCombatEnded: true);
      setPv('K', 70);
      expect(species(), ['roi_test']);
    });

    test('l intention de l entrant se tire au de du combat', () {
      EnemyIntent drawn(int seed) {
        final other = ProviderContainer(
          overrides: [
            shippedChargeOverride(),
            intentRandomProvider.overrideWithValue(ScriptedRandom([seed])),
          ],
        );
        addTearDown(other.dispose);
        other.read(runProvider.notifier).startNewRun(berserker);
        final dice = other.read(combatProvider.notifier);
        final wolf = EnemyData(
          id: 'loup_pondere',
          maxHp: 10,
          baseDamage: 3,
          spritePath: '',
          intents: [
            EnemyIntent(attackIntent(3).effects, weight: 1),
            EnemyIntent(guardIntent(2).effects, weight: 1),
          ],
        );
        final boss = EnemyData(
          id: 'roi_loup',
          maxHp: 100,
          baseDamage: 5,
          spritePath: '',
          intents: [massue(5)],
          phases: [
            phaseTest(
              below: 75,
              intents: [massue(5)],
              onEnter: [valuesOf('loup_pondere')],
            ),
          ],
        ).withEntrants({wolf.id: wolf});
        dice.state = CombatState(
          enemies: [dice.rollIntent(instance(boss, id: 'K'))],
        );
        final stats = dice.currentState.enemies.single.stats;
        dice.updateEnemyStats('K', stats.copyWith(currentPv: 50));
        return dice.currentState.enemies.last.currentIntent!;
      }

      expect(drawn(0).lead.effect.type, 'damage');
      expect(drawn(1).lead.effect.type, 'armor');
    });
  });

  group('Quand il agit (A20)', () {
    /// Résout la phase ennemie ; rend les ids des acteurs.
    List<String> actors() {
      final ids = <String>[];
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
        ids.add(action.enemyId);
      }
      return ids;
    }

    test('entre au tour du joueur, il agit', () {
      pose([king()]);
      play(card(effects: [hit(60)]));
      final rat = only('rat_test');
      final slime = only('slime_test');

      runEnemyPhaseStart(combat);

      expect(actors(), [rat.id, 'K', slime.id]);
      combat.endEnemyTurn();
      expect(only('rat_test').currentIntent, same(ratTest.intents[1]));
    });

    test('entre par le Feu, il n agit pas, garde son annonce, puis agit', () {
      final hurt = king();
      pose([
        burning(hurt.copyWith(stats: hurt.stats.copyWith(currentPv: 51)), 3),
      ]);
      // A 51 PV, le premier seuil est deja derriere lui ; le Feu tombe le
      // second.
      expect(species(), ['roi_test', 'slime_test']);

      combat.startEnemyTurn();
      expect(byId('K').phaseIndex, 2);
      final rat = only('rat_test');
      expect(rat.currentIntent, same(ratTest.intents[0]));
      while (combat.resolveNextFireWave()) {}
      combat.resolveEnemyStatuses();

      final acted = actors();
      expect(acted, contains('K'));
      expect(acted, isNot(contains(rat.id)));
      combat.endEnemyTurn();
      expect(byId(rat.id).currentIntent, same(ratTest.intents[0]));

      runEnemyPhaseStart(combat);
      expect(actors(), contains(rat.id));
    });

    test('entre par le Poison, il n agit pas', () {
      final hurt = king();
      pose([
        hurt.copyWith(
          stats: hurt.stats
              .copyWith(currentPv: 75)
              .addStatus(EffectResolver.createStatus('poison', 5, 3)!),
        ),
      ]);
      runEnemyPhaseStart(combat);
      expect(species(), ['roi_test', 'slime_test']);
      expect(actors(), ['K']);
    });

    test('entre par une marque apres les actions, il garde son annonce', () {
      pose([king()]);
      combat.updateEnemyStats(
        'K',
        byId('K').stats.addStatus(EffectResolver.createStatus('mark', 60, 1)!),
      );
      runEnemyPhaseStart(combat);
      expect(actors(), ['K']);
      combat.endEnemyTurn();
      expect(only('rat_test').currentIntent, same(ratTest.intents[0]));
    });
  });

  group('Ne pendant une carte, il n en recoit rien (B316)', () {
    final poison = CardEffect(
      type: 'apply_status',
      statusId: 'poison',
      value: 2,
      duration: 3,
    );
    final burn = CardEffect(type: 'apply_status', statusId: 'burn', value: 2);

    test('d un coup de zone : ni coup suivant, ni statut, ni charge', () {
      pose([enter(ogreTest, 'O'), king(), enter(ogreTest, 'P')]);

      play(card(
        target: CardTarget.allEnemies,
        effects: [hit(20, hits: 2), poison, burn],
      ));

      expectUntouched(only('slime_test'));
      for (final id in ['O', 'K', 'P']) {
        expect(byId(id).stats.statuses, isNotEmpty, reason: id);
        expect(
          byId(id).stats.currentPv,
          byId(id).stats.maxPv - 40,
          reason: id,
        );
      }
    });

    test('d une eclaboussure : ni la suivante', () {
      final hurt = king();
      pose(
        [
          enter(ogreTest, 'O'),
          hurt.copyWith(stats: hurt.stats.copyWith(currentPv: 75)),
        ],
        selected: 'O',
      );

      play(card(effects: [hit(25, hits: 2)], runes: const ['splash:3']));

      // La premiere eclaboussure le fait franchir, la seconde le blesse encore.
      expect(byId('K').phaseIndex, greaterThan(0));
      expectUntouched(only('slime_test'));
    });

    test('d une carte a echo : rien de la seconde resolution', () {
      pose([king()]);
      expect(
        EffectResolver.resolveCard(
          card(
            target: CardTarget.allEnemies,
            effects: [hit(30), poison, burn],
            runes: const ['echo:7'],
          ),
          run,
          container.read(deckProvider.notifier),
          combat,
          'K',
          container.read(effectRegistryProvider),
          random: ScriptedRandom([0]),
        ),
        isTrue,
      );

      expect(byId('K').stats.currentPv, 40);
      expect(species(), ['rat_test', 'roi_test', 'slime_test']);
      expectUntouched(only('slime_test'));
      expectUntouched(only('rat_test'));
    });

    test('la carte suivante l atteint', () {
      pose([king()]);
      final zone = card(target: CardTarget.allEnemies, effects: [hit(5)]);
      play(card(effects: [hit(30)]));
      play(zone);
      final slime = only('slime_test');
      expect(slime.stats.currentPv, slime.stats.maxPv - 5);
    });

    test('la vague de Feu suivante le compte comme voisin', () {
      pose([king()]);
      play(card(effects: [hit(30)]));
      combat.updateEnemy(burning(byId('K'), 3));

      combat.startEnemyTurn();

      final slime = only('slime_test');
      expect(slime.stats.currentPv, lessThan(slime.stats.maxPv));
    });
  });

  group('Au registre', () {
    test('resolveSummons relie les entrants de chaque phase', () {
      final result = resolveSummons([roiSansLien, slimeTest, ratTest]);
      expect(result.faults, isEmpty);
      final resolved = result.enemies.first;
      expect(resolved.entrants.keys.toSet(), {'slime_test', 'rat_test'});

      // Toute copie les garde, et sans lien rien n entre.
      for (final copy in [
        resolved.withTraits(const [DodgeTrait(20)]),
        resolved.withSummon(SummonLink(ratTest, 1)),
      ]) {
        expect(copy.entrants, resolved.entrants);
        expect(copy.phases.first.onEnter, resolved.phases.first.onEnter);
      }
      expect(roiSansLien.entrants, isEmpty);
    });

    test('un entrant inconnu, ou qui invoque, ou aux coups differents : '
        'refuse, nomme', () {
      EnemyData boss(String id, String entrant) => EnemyData(
            id: id,
            maxHp: 100,
            baseDamage: 5,
            spritePath: '',
            intents: [massue(5)],
            phases: [
              phaseTest(
                below: 75,
                intents: [massue(5)],
                onEnter: [valuesOf(entrant)],
              ),
            ],
          );
      final faults = resolveSummons([
        boss('a', 'fantome'),
        boss('b', summonerSansLien.id),
        boss('c', roiSansLien.id),
        boss('d', ogreTest.id),
        summonerSansLien,
        roiSansLien,
        ogreTest,
        ratTest,
        slimeTest,
      ]).faults;

      expect(faults, hasLength(4));
      expect(faults[0], allOf(contains('`a`'), contains('`fantome`')));
      expect(faults[1], allOf(contains('`b`'), contains('`meneur_test`')));
      expect(faults[2], allOf(contains('`c`'), contains('`roi_test`')));
      expect(faults[3], allOf(contains('`d`'), contains('`ogre_test`')));
    });

    test('un invoque d intention dont une phase fait entrer : refuse', () {
      final caller = EnemyData(
        id: 'appelant',
        maxHp: 10,
        baseDamage: 1,
        spritePath: '',
        intents: [summonIntent(enemyId: 'roi_test')],
      );
      expect(
        resolveSummons([caller, roiSansLien, slimeTest, ratTest]).faults,
        [contains('invoque à son tour')],
      );
    });

    test('sans table de familles, les valeurs de l acte 1', () {
      pose([
        CombatController.scaledEnemy(
          roiTest,
          families: const EffectFamilyTable([]),
        ).copyWith(id: 'K'),
      ]);
      setPv('K', 74);
      expect(only('slime_test').stats.maxPv, slimeDetache.maxHp);
    });
  });
}
