import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_values.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// L'éclosion (bestiaire, vague 10, A11 à A15) sur l'œuf de test : après deux
/// de ses tours, il devient l'éclose, à 100, 80 ou 60 % selon la phase qu'il
/// quitte.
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
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(berserker);
  });

  tearDown(() => container.dispose());

  EnemyInstance enter(EnemyData data, String id, {String? summonerId}) =>
      combat.rollIntent(instance(data, id: id, summonerId: summonerId));

  void pose(List<EnemyInstance> enemies) =>
      combat.state = CombatState(enemies: enemies);

  List<EnemyInstance> board() => combat.currentState.enemies;
  List<String> species() => [for (final e in board()) e.data.id];
  EnemyInstance byId(String id) => board().singleWhere((e) => e.id == id);

  void setPv(String id, int pv) =>
      combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: pv));

  /// Une phase ennemie entière, puis l'annonce du tour d'après ; rend les ids
  /// de ceux qui y ont agi.
  List<String> playTurn() {
    final acted = <String>[];
    runEnemyPhaseStart(combat);
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
      acted.add(action.enemyId);
    }
    combat.endEnemyTurn();
    return acted;
  }

  /// Le nombre que montre l'intention annoncée de l'œuf [id].
  int countdown(String id) {
    final effect = byId(id).effectiveIntent!.lead;
    expect(effect.isCountdown, isTrue);
    return effect.effect.value;
  }

  void freeze(String id) => combat.updateEnemyStats(
        id,
        ChargeRules.pose(
          byId(id).stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(byId(id)),
        ),
      );

  group('Quand il eclot (A12, A13)', () {
    test('pondu en phase ennemie : a la fin de la deuxieme suivante, et l eclose '
        'agit a la phase d apres', () {
      final mother = EnemyData(
        id: 'mere_test',
        maxHp: 100,
        baseDamage: 1,
        spritePath: '',
        intents: [
          summonIntent(enemyId: oeufTest.id),
          guardIntent(1),
          guardIntent(1),
          guardIntent(1),
        ],
      ).withSummon(SummonLink(oeufTest, 2));
      pose([enter(mother, 'M')]);

      expect(playTurn(), ['M']);
      expect(species(), ['mere_test', 'oeuf_test']);
      final egg = board().last.id;
      expect(countdown(egg), 2);

      expect(playTurn(), ['M', egg]);
      expect(countdown(egg), 1);

      final pv = run.currentState.heroStats.currentPv;
      expect(playTurn(), ['M', egg]);
      // Eclose, a la meme place, elle annonce et n a pas agi.
      expect(species(), ['mere_test', 'eclose_test']);
      expect(byId(egg).currentIntent, same(ecloseTest.intents.first));
      expect(byId(egg).summonerId, 'M');
      expect(byId('M').livingSummons, 1);
      expect(run.currentState.heroStats.currentPv, pv);

      expect(playTurn(), ['M', egg]);
      expect(
        pv - run.currentState.heroStats.currentPv,
        greaterThanOrEqualTo(eclosion.attack),
      );
      expect(byId(egg).currentIntent, same(ecloseTest.intents.last));
    });

    test('un Gel, un tour de plus', () {
      pose([enter(oeufTest, 'E')]);
      freeze('E');
      expect(byId('E').skipsAction, isTrue);

      playTurn();
      expect(countdown('E'), 2);
      playTurn();
      expect(countdown('E'), 1);
      playTurn();
      expect(species(), ['eclose_test']);
    });

    test('le compte change a son action, l eclosion attend la fin de la phase',
        () {
      pose([enter(oeufTest, 'E'), enter(ogreTest, 'O')]);
      playTurn();
      runEnemyPhaseStart(combat);
      final actions = combat.enemyActions().iterator..moveNext();
      combat.resolveEnemyIntent(actions.current.enemyId);
      expect(countdown('E'), 0);
      actions.moveNext();
      combat.resolveEnemyIntent(actions.current.enemyId);
      expect(actions.moveNext(), isFalse);
      expect(species(), ['oeuf_test', 'ogre_test']);
      combat.endEnemyTurn();
      expect(species(), ['eclose_test', 'ogre_test']);
    });

    test('un soutien designe l eclose sur le plateau d apres l eclosion', () {
      final giver = EnemyData.fromJson({
        'id': 'renfort_test',
        'maxHp': 20,
        'baseDamage': 1,
        'spritePath': 'r.png',
        'shadowPath': 'r_shadow.png',
        'intents': [
          {
            'effects': [
              {
                'type': 'apply_status',
                'statusId': 'might',
                'value': 1,
                'duration': 99,
                'target': 'ally',
                'select': {'rule': 'strongest'},
              },
            ],
          },
        ],
      });
      // L oeuf ne frappe pas : le Rat est le plus fort jusqu a l eclosion.
      pose([enter(giver, 'R'), enter(ratTest, 'T'), enter(oeufTest, 'E')]);
      playTurn();
      expect(byId('R').intentTargetId, 'T');
      playTurn();
      expect(byId('E').data.id, 'eclose_test');
      expect(byId('R').intentTargetId, 'E');
    });
  });

  group('La part (A14)', () {
    /// L'éclose d'un œuf mené à [pv] PV, puis soigné à [healed] s'il est écrit.
    EnemyInstance hatchedAt(int pv, {int? healed}) {
      pose([enter(oeufTest, 'E')]);
      setPv('E', pv);
      if (healed != null) setPv('E', healed);
      playTurn();
      playTurn();
      return byId('E');
    }

    test('suit la phase quittee, qui ne recule pas', () {
      for (final (pv, healed, share) in [
        (100, null, 1.0),
        (67, null, 1.0),
        (66, null, 0.8),
        (66, 100, 0.8),
        (33, null, 0.6),
        (33, 90, 0.6),
      ]) {
        final born = hatchedAt(pv, healed: healed);
        final reason = '$pv puis $healed';
        expect(born.data.id, 'eclose_test', reason: reason);
        expect(born.stats.maxPv, eclosion.hpAt(share, 1), reason: reason);
        expect(born.stats.currentPv, born.stats.maxPv, reason: reason);
        expect(
          born.effectiveIntent!.lead.effect.value,
          eclosion.attackAt(share, 1),
          reason: reason,
        );
      }
    });

    test('l eclose annoncee est celle qui sort, a chaque part, d un oeuf promu '
        'aussi', () {
      for (final (pv, promotion) in [
        for (final pv in [100, 66, 33]) ...[
          (pv, EnemyPromotion.none),
          (pv, const EnemyPromotion(tiers: 2, hp: 1.7, attack: 2.1)),
        ],
      ]) {
        final egg = CombatController.scaledEnemy(
          oeufTest,
          families: shippedEncounterRules().families,
          coefficient: 1.8,
          hpExponent: 1.2,
          attackExponent: 0.5,
          promotion: promotion,
        ).copyWith(id: 'E');
        pose([combat.rollIntent(egg)]);
        setPv('E', (byId('E').stats.maxPv * pv / 100).floor());
        final announced = byId('E').hatchling!;
        playTurn();
        playTurn();
        final born = byId('E');
        expect(born.data.id, announced.species.id, reason: '$pv');
        expect(born.stats.maxPv, announced.maxPv, reason: '$pv');
        expect(
          born.effectiveIntent!.lead.effect.value,
          announced.attack,
          reason: '$pv',
        );
        expect(born.hatchling, isNull, reason: '$pv');
      }
    });

    test('a l echelle de l oeuf', () {
      final egg = CombatController.scaledEnemy(
        oeufTest,
        families: shippedEncounterRules().families,
        coefficient: 1.8,
        hpExponent: 2,
        attackExponent: 0.5,
        openTierSteps: 3,
      ).copyWith(id: 'E');
      pose([combat.rollIntent(egg)]);
      playTurn();
      playTurn();
      final born = byId('E');
      expect(born.stats.maxPv, eclosion.hpAt(1, egg.hpCoefficient));
      expect(born.stats.might, eclosion.attackAt(1, egg.attackCoefficient));
      expect(born.openTierSteps, 3);
      expect(born.coefficient, 1.8);
    });

    // 🔒 M35 : un eclos a recu la force de son oeuf, et monte d'autant de tiers
    // que lui.
    test('🔒 la promotion de l oeuf, aux valeurs propres (M35)', () {
      const promotion = EnemyPromotion(tiers: 2, hp: 1.7, attack: 2.1);
      final egg = CombatController.scaledEnemy(
        oeufTest,
        families: shippedEncounterRules().families,
        coefficient: 1.8,
        promotion: promotion,
      ).copyWith(id: 'E');
      pose([combat.rollIntent(egg)]);
      playTurn();
      playTurn();
      final born = byId('E');
      expect(born.data.id, 'eclose_test');
      expect(born.promotion, same(promotion));
      expect(born.stats.maxPv, (eclosion.maxHp * 1.8 * 1.7).round());
      expect(
        born.effectiveIntent!.lead.effect.value,
        (eclosion.attack * 1.8 * 2.1).round(),
      );
    });
  });

  group('Ce qui reste, ce qui change (A14, B318)', () {
    test('id, invocateur, statuts et charges restent ; espece, traits, '
        'critique, phase, pas et Puissance de base sont neufs', () {
      pose([enter(ogreTest, 'M'), enter(oeufTest, 'E', summonerId: 'M')]);
      setPv('E', 30);
      final weakness = EffectResolver.createStatus('weakness', 1, 9)!;
      final might = EffectResolver.createStatus('might', 4, 99)!;
      combat.updateEnemyStats(
        'E',
        ChargeRules.pose(
          byId('E').stats.addStatus(weakness).addStatus(might),
          shippedChargeCatalog()['shock']!,
          2,
          ChargeRules.bearerOf(byId('E')),
        ),
      );
      playTurn();
      playTurn();

      final born = byId('E');
      expect(born.data.id, 'eclose_test');
      expect(born.summonerId, 'M');
      expect(born.phaseIndex, 0);
      expect(born.stats.critChance, ecloseTest.critChance);
      expect(born.data.traits, ecloseTest.traits);
      expect(born.currentIntent, same(ecloseTest.intents.first));
      expect(
        {for (final status in born.stats.statuses) status.id},
        containsAll(['weakness', 'might']),
      );
      expect(born.stats.charges.keys, contains('shock'));
      final attack = eclosion.attackAt(0.6, 1);
      expect(born.stats.might, attack);
      expect(born.effectiveIntent!.lead.effect.value, attack + 4);
    });

    test('la meute recue de l invocateur reste', () {
      final alpha = EnemyData(
        id: 'alpha_oeuf',
        maxHp: 100,
        baseDamage: 1,
        spritePath: '',
        intents: [summonIntent(enemyId: oeufTest.id), guardIntent(1)],
        traits: const [PackTrait(1)],
      ).withSummon(SummonLink(oeufTest, 1));
      pose([enter(alpha, 'M')]);
      playTurn();
      playTurn();
      playTurn();
      final born = board().last;
      expect(born.data.id, 'eclose_test');
      expect(born.data.traits.whereType<PackTrait>(), hasLength(1));
      expect(born.auraMight, 1);
    });
  });

  group('Sans invocateur, sans vie, sans combat (A13)', () {
    test('l orphelin eclot', () {
      pose([enter(ogreTest, 'M'), enter(oeufTest, 'E', summonerId: 'M')]);
      playTurn();
      setPv('M', 0);
      combat.cleanDeadEnemies();
      playTurn();
      expect(species(), ['eclose_test']);
      expect(byId('E').summonerId, 'M');
    });

    test('tue avant la fin de sa derniere phase, rien n eclot', () {
      pose([enter(ogreTest, 'O'), enter(oeufTest, 'E')]);
      // La marque le frappe a la fin de la phase meme ou il eclorait.
      combat.updateEnemyStats(
        'E',
        byId('E').stats.addStatus(EffectResolver.createStatus('mark', 200, 2)!),
      );
      playTurn();
      playTurn();
      expect(species(), ['ogre_test']);
    });

    test('heros mort pendant la phase, rien n eclot', () {
      pose([enter(oeufTest, 'E')]);
      playTurn();
      runEnemyPhaseStart(combat);
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
      }
      run.updateHeroStats((s) => s.copyWith(currentPv: 0));
      combat.endEnemyTurn();
      expect(species(), ['oeuf_test']);
    });
  });

  group('Au registre', () {
    EnemyData eggOf(String id, String becomes) => EnemyData.fromJson({
          ...oeufJson(becomes: becomes),
          'id': id,
        });

    test('l oeuf se relie a son espece, invoque comme libre', () {
      final egg = EnemyData.fromJson(oeufJson());
      expect(egg.entrants, isEmpty);
      final mother = EnemyData(
        id: 'mere_test',
        maxHp: 100,
        baseDamage: 1,
        spritePath: '',
        intents: [summonIntent(enemyId: egg.id)],
        phases: [
          phaseTest(
            below: 50,
            intents: [massue(5)],
            onEnter: [EnemyValues(enemyId: egg.id, maxHp: 5, attack: 1)],
          ),
        ],
      );
      final result = resolveSummons([mother, egg, ecloseTest]);
      expect(result.faults, isEmpty);
      final linked = result.enemies.first;
      for (final copy in [
        result.enemies[1],
        linked.summon!.enemy,
        linked.entrants[egg.id]!,
        result.enemies[1].withTraits(const [DodgeTrait(20)]),
        result.enemies[1].withSummon(SummonLink(ratTest, 1)),
      ]) {
        expect(copy.entrants['eclose_test'], same(ecloseTest));
        expect(copy.hatching, same(egg.hatching));
      }
    });

    test('une espece inconnue, qui invoque, aux coups differents, ou qui eclot '
        'a son tour : refusee, nommee', () {
      final faults = resolveSummons([
        eggOf('a', 'fantome'),
        eggOf('b', summonerSansLien.id),
        eggOf('c', ogreTest.id),
        eggOf('d', 'oeuf_test'),
        EnemyData.fromJson(oeufJson()),
        ecloseTest,
        summonerSansLien,
        ogreTest,
        ratTest,
      ]).faults;
      expect(faults, hasLength(4));
      expect(faults[0], allOf(contains('`a`'), contains('`fantome`')));
      expect(faults[1], allOf(contains('`b`'), contains('`meneur_test`')));
      expect(faults[2], allOf(contains('`c`'), contains('`ogre_test`')));
      expect(faults[3], allOf(contains('`d`'), contains('`oeuf_test`')));
    });
  });
}
