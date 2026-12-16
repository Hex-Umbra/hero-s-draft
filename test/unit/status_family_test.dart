import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat/status_effect_processor.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/stat_rule.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Le vieillissement des statuts en deux familles (spec P-05 vague 5, A11,
/// B167) : un périodique vieillit au début du tour de son porteur, un durable
/// à la fin du tour de son porteur — le héros à la fin du sien, les ennemis à
/// la fin de leur phase.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const paladin = HeroData(
    id: 'paladin',
    classCard: 'paladin.png',
    maxHp: 100,
    maxMana: 3,
  );

  const berserker = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 80,
    maxMana: 3,
  );

  final orc = EnemyData(
    id: 'orc',
    nameEn: 'Orc',
    nameFr: 'Orque',
    maxHp: 100,
    baseDamage: 8,
    spritePath: 'orc.png',
    tier: 1,
    intents: [attackIntent(8)],
  );

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
  });

  tearDown(() => container.dispose());

  StatusEffect status(String id, int value, int duration) =>
      EffectResolver.createStatus(id, value, duration)!;

  EntityStats hero() => run.currentState.heroStats;

  EnemyInstance foe(
    String id, {
    int pv = 100,
    List<StatusEffect> statuses = const [],
  }) =>
      EnemyInstance(
        id: id,
        data: orc,
        stats: EntityStats(
          maxPv: 100,
          currentPv: pv,
          armure: 0,
          might: orc.baseDamage,
          critChance: 0,
          statuses: statuses,
        ),
        currentIntent: attackIntent(8),
      );

  void fight(List<EnemyInstance> enemies) {
    combat.state = CombatState(
      enemies: enemies,
      selectedEnemyId: enemies.first.id,
      turnPhase: TurnPhase.player,
    );
  }

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);

  /// Redonne à chaque ennemi une attaque de 8, comme « Sommation ».
  void armAttacks() {
    combat.state = combat.currentState.copyWith(
      enemies: [
        for (final enemy in combat.currentState.enemies)
          enemy.copyWith(currentIntent: attackIntent(8)),
      ],
    );
  }

  /// La durée de l'entrée [id] de [stats], ou `null` si elle n'y est pas.
  int? durationOf(EntityStats stats, String id) {
    final found = stats.statuses.where((s) => s.id == id);
    return found.isEmpty ? null : found.single.duration;
  }

  int temporaryMight() {
    var total = 0;
    for (final s in hero().statuses) {
      if (s.id == 'might') total += s.value;
    }
    return total;
  }

  group('Le vieillissement en deux familles (P-05 vague 5, B167)', () {
    test('StatusFamily.of : les cinq periodiques, tout le reste durable', () {
      for (final id in [
        'poison',
        'might_regen',
        'armor_regen',
        'mana_regen',
        'hp_regen',
      ]) {
        expect(StatusFamily.of(id), StatusFamily.periodic, reason: id);
      }
      for (final id in [
        'might',
        'weakness',
        'vulnerable',
        'lifesteal',
        'burn',
      ]) {
        expect(StatusFamily.of(id), StatusFamily.lasting, reason: id);
      }
      expect(StatusFamily.of('mark'), StatusFamily.deadline);
    });

    test('une marque ne vieillit avec aucune des deux familles, et une marque '
        'a 0 y survit', () {
      final stats = EntityStats(
        maxPv: 50,
        currentPv: 50,
        armure: 0,
        might: 0,
        statuses: [
          status('mark', 20, 2),
          status('mark', 30, 0),
          status('poison', 3, 1),
          status('weakness', 1, 1),
        ],
      );
      // (famille demandee, l autre entree qui reste).
      for (final (family, other) in [
        (StatusFamily.periodic, 'weakness'),
        (StatusFamily.lasting, 'poison'),
      ]) {
        final ticked = stats.tickStatuses(const {}, family: family);
        expect(
          ticked.statuses.map((s) => (s.id, s.duration)),
          [('mark', 2), ('mark', 0), (other, 1)],
          reason: family.name,
        );
      }
    });

    test('tickStatuses ne vieillit que la famille demandee, les charges jamais',
        () {
      final burn = shippedChargeCatalog()['burn']!;
      final stats = ChargeRules.pose(
        EntityStats(maxPv: 50, currentPv: 50, armure: 0, might: 0)
            .addStatus(status('poison', 3, 2))
            .addStatus(status('weakness', 1, 2)),
        burn,
        4,
        ChargeBearer.enemy,
      );
      final track = stats.charges['burn'];
      final burnEntry = stats.statuses.singleWhere((s) => s.id == 'burn');

      final periodic = stats.tickStatuses(
        {'burn'},
        family: StatusFamily.periodic,
      );
      expect(durationOf(periodic, 'poison'), 1);
      expect(durationOf(periodic, 'weakness'), 2);

      final lasting = stats.tickStatuses(
        {'burn'},
        family: StatusFamily.lasting,
      );
      expect(durationOf(lasting, 'poison'), 2);
      expect(durationOf(lasting, 'weakness'), 1);

      for (final ticked in [periodic, lasting]) {
        expect(ticked.charges['burn'], track);
        final entry = ticked.statuses.singleWhere((s) => s.id == 'burn');
        expect(
          (entry.value, entry.duration),
          (burnEntry.value, burnEntry.duration),
        );
      }
    });

    test(
        'la fin du tour du heros vieillit ses durables, la fin de la phase '
        'ennemie ceux des ennemis', () {
      run.startNewRun(paladin);
      run.addStatus(status('weakness', 1, 2));
      fight([
        foe('A', statuses: [status('weakness', 1, 2)]),
      ]);

      combat.startEnemyTurn();
      expect(durationOf(hero(), 'weakness'), 1);
      expect(durationOf(byId('A').stats, 'weakness'), 2);

      combat.resolveEnemyStatuses();
      expect(durationOf(byId('A').stats, 'weakness'), 2);

      combat.endEnemyTurn();
      expect(durationOf(hero(), 'weakness'), 1);
      expect(durationOf(byId('A').stats, 'weakness'), 1);
    });

    test(
        'Faiblesse 1 (1 tour) posee en phase ennemie : sert au tour suivant '
        'du heros, puis expire', () {
      run.startNewRun(paladin);
      fight([foe('A')]);

      combat.startEnemyTurn();
      run.addStatus(status('weakness', 1, 1));
      combat.endEnemyTurn();

      run.startTurn();
      expect(durationOf(hero(), 'weakness'), isNotNull);

      combat.startEnemyTurn();
      expect(durationOf(hero(), 'weakness'), isNull);
    });

    test('Edit : Faiblesse 2 (2 tours) sur un ennemi affaiblit deux de ses '
        'actions', () {
      run.startNewRun(paladin);
      fight([
        foe('A', statuses: [status('weakness', 2, 2)]),
      ]);

      final lost = <int>[];
      for (var i = 0; i < 3; i++) {
        armAttacks();
        final before = hero().currentPv;
        runEnemyPhaseStart(combat);
        combat.resolveEnemyIntent('A');
        combat.endEnemyTurn();
        run.startTurn();
        lost.add(before - hero().currentPv);
      }

      expect(lost[0], lost[1]);
      expect(lost[0], lessThan(lost[2]));
      expect(lost[2], 8);
    });

    test('Frenesie gagnee en phase ennemie sert au tour du heros', () {
      run.startNewRun(
        berserker,
        PassiveData(
          id: 'frenzy',
          trigger: RelicTrigger.onEnemyKilled,
          effectType: 'frenzy',
          value: 2,
          duration: 1,
          draw: 1,
        ),
      );
      fight([
        foe('A'),
        foe('B', pv: 1, statuses: [status('poison', 5, 2)]),
      ]);

      runEnemyPhaseStart(combat);
      expect(temporaryMight(), 2);

      combat.endEnemyTurn();
      run.startTurn();
      expect(temporaryMight(), 2);

      combat.startEnemyTurn();
      expect(temporaryMight(), 0);
    });

    test('Ferveur sert deux tours du heros', () {
      run.startNewRun(
        paladin,
        PassiveData(
          id: 'fervor',
          trigger: RelicTrigger.onDamageTaken,
          effectType: 'fervor',
          value: 1,
          duration: 2,
        ),
      );
      fight([foe('A')]);

      combat.startEnemyTurn();
      run.updateHeroStats((s) => s.copyWith(armure: 10));
      run.takeDamage(2);
      expect(temporaryMight(), 1);

      combat.endEnemyTurn();
      run.startTurn();
      expect(temporaryMight(), 1);

      combat.startEnemyTurn();
      combat.endEnemyTurn();
      run.startTurn();
      expect(temporaryMight(), 1);

      combat.startEnemyTurn();
      expect(temporaryMight(), 0);
    });

    // Caractérisation : verte avant et après (avant, la Puissance naissait
    // à 3 tours et le tic du même appel la vieillissait à 2).
    test('might_regen du heros : nait a 2 tours, sert deux tours comme avant',
        () {
      run.startNewRun(paladin);
      fight([foe('A')]);
      run.addStatus(status('might_regen', 1, 1));

      run.startTurn();
      final born = hero().statuses.singleWhere((s) => s.id == 'might');
      expect(
        (born.value, born.duration, born.sourceId),
        (1, 2, StatusSource.status('might_regen')),
      );

      runEnemyPhaseStart(combat);
      combat.endEnemyTurn();
      run.startTurn();
      expect(durationOf(hero(), 'might'), isNotNull);

      runEnemyPhaseStart(combat);
      combat.endEnemyTurn();
      run.startTurn();
      expect(durationOf(hero(), 'might'), isNull);
    });

    // Caractérisation : verte avant et après.
    test('la Puissance d armor_regen nait apres le tic et garde sa duree', () {
      const armorToMight = StatRule(
        stat: RuleStat.armor,
        mode: RuleMode.convert,
        to: RuleTarget.statusMight,
        duration: 1,
      );
      final stats = EntityStats(
        maxPv: 80,
        currentPv: 80,
        maxMana: 3,
        currentMana: 3,
        armure: 0,
        might: 0,
      ).addStatus(status('armor_regen', 3, 2));

      final converted = StatusEffectProcessor.processPlayerStatuses(
        stats,
        const [armorToMight],
        const ChargeCatalog.empty(),
      );

      expect(durationOf(converted, 'might'), armorToMight.duration);
    });

    // Caractérisation (spec §5.3 : « comme aujourd'hui »).
    test(
        'Vulnerable 1 (2 tours) pose en phase : les ennemis suivants, puis la '
        'phase d apres', () {
      run.startNewRun(paladin);
      fight([foe('A'), foe('B')]);

      List<int> phase({void Function()? afterFirst}) {
        armAttacks();
        runEnemyPhaseStart(combat);
        final lost = <int>[];
        for (final id in ['A', 'B']) {
          final before = hero().currentPv;
          combat.resolveEnemyIntent(id);
          lost.add(before - hero().currentPv);
          if (id == 'A') afterFirst?.call();
        }
        combat.endEnemyTurn();
        run.startTurn();
        return lost;
      }

      final first = phase(
        afterFirst: () => run.addStatus(status('vulnerable', 1, 2)),
      );
      final amplified = first[1];
      expect(first[0], 8);
      expect(amplified, greaterThan(8));

      expect(phase(), [amplified, amplified]);
      expect(phase(), [8, 8]);
    });
  });
}
