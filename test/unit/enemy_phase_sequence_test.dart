import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/status_effect.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// La séquence du tour ennemi (spec P-05 vague 3, §5.3) : l'ordre, l'arrêt et
/// les indices que le contrôleur rend au rendu, l'état relu à chaque pas.
void main() {
  final freeze = shippedChargeCatalog()['freeze']!;

  final foeData = EnemyData(
    id: 'foe',
    maxHp: 20,
    baseDamage: 5,
    spritePath: '',
    intents: [attackIntent(5)],
  );

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(overrides: [shippedChargeOverride()]);
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(
      HeroData(id: 'paladin', classCard: 'paladin.png', maxHp: 100, maxMana: 3),
    );
  });
  tearDown(() => container.dispose());

  int heroPv() => run.currentState.heroStats.currentPv;

  EnemyInstance foe(String id, {EnemyIntent? intent, int pv = 20}) =>
      EnemyInstance(
        id: id,
        data: foeData,
        stats: EntityStats(maxPv: 20, currentPv: pv, armure: 0, might: 5),
      ).copyWith(currentIntent: intent);

  void fight(
    List<EnemyInstance> row, {
    List<EnemyInstance> reserve = const [],
  }) {
    combat.updateState(
      CombatState(
        enemies: row,
        pendingEnemies: reserve,
        turnPhase: TurnPhase.player,
      ),
    );
  }

  /// Les ids des actions, chacune résolue avant que la suivante soit demandée.
  List<String> playActions() => [
        for (final action in combat.enemyActions())
          () {
            combat.resolveEnemyIntent(action.enemyId);
            return action.enemyId;
          }(),
      ];

  test('l ordre est celui du plateau au premier pas', () {
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: attackIntent(5)),
      foe('C', intent: attackIntent(5)),
    ]);
    runEnemyPhaseStart(combat);

    expect(playActions(), ['A', 'B', 'C']);
    expect(heroPv(), 85);
  });

  test('chaque genre a son indice', () {
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: guardIntent(5)),
      foe('C', intent: mightIntent(2)),
    ]);
    runEnemyPhaseStart(combat);

    expect(
      [for (final action in combat.enemyActions()) action.cue],
      [
        EnemyActionCue.strike,
        EnemyActionCue.guard,
        EnemyActionCue.empower,
      ],
    );
  });

  test('l indice lit tous les effets de l intention', () {
    final armor = EnemyEffect(
      CardEffect(type: 'armor', value: 5),
      EnemyEffectTarget.self,
    );
    final damage = EnemyEffect(
      CardEffect(type: 'damage', value: 5),
      EnemyEffectTarget.hero,
    );
    final might = EnemyEffect(
      CardEffect(
        type: 'apply_status',
        value: 2,
        statusId: 'might',
        duration: 99,
      ),
      EnemyEffectTarget.self,
    );

    expect(
      EnemyActionCue.of(foe('A', intent: EnemyIntent([armor, damage]))),
      EnemyActionCue.strike,
    );
    expect(
      EnemyActionCue.of(foe('A', intent: EnemyIntent([might, armor]))),
      EnemyActionCue.guard,
    );
    expect(EnemyActionCue.of(foe('A')), isNull);
  });

  test('un ennemi gele rend frozen, et sa resolution depense le gel', () {
    fight([foe('A', intent: attackIntent(5))]);
    combat.updateEnemyStats(
      'A',
      ChargeRules.pose(
        combat.currentState.enemies.single.stats,
        freeze,
        3,
        ChargeBearer.enemy,
      ),
    );
    runEnemyPhaseStart(combat);

    final actions = combat.enemyActions().toList();
    expect(actions.map((a) => a.cue), [EnemyActionCue.frozen]);

    combat.resolveEnemyIntent('A');
    expect(combat.currentState.enemies.single.skipsAction, isFalse);
    expect(heroPv(), 100);
  });

  test('un ennemi sans intention ne rend rien', () {
    fight([foe('A')]);
    runEnemyPhaseStart(combat);

    expect(combat.enemyActions(), isEmpty);
  });

  test('le heros tue par le premier, plus rien', () {
    run.updateHeroStats((s) => s.copyWith(currentPv: 5));
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: attackIntent(5)),
    ]);
    runEnemyPhaseStart(combat);

    expect(playActions(), ['A']);
  });

  test('un ennemi entre apres le premier pas n agit pas', () {
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: attackIntent(5)),
      foe('C', intent: attackIntent(5)),
    ]);
    runEnemyPhaseStart(combat);

    final ids = <String>[];
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
      ids.add(action.enemyId);
      if (action.enemyId == 'A') {
        combat.updateState(
          combat.currentState.copyWith(
            enemies: [
              ...combat.currentState.enemies,
              foe('D', intent: attackIntent(5)),
            ],
          ),
        );
      }
    }

    expect(ids, ['A', 'B', 'C']);
  });

  test('un renfort tire par les statuts agit dans la meme phase', () {
    final poison = StatusEffect(
      id: 'poison',
      name: 'Poison',
      type: StatusType.debuff,
      value: 5,
      duration: 3,
    );
    final dying = foe('A', intent: attackIntent(5), pv: 1);
    fight(
      [dying, foe('B', intent: attackIntent(5))],
      reserve: [foe('R')],
    );
    combat.updateEnemyStats(
      'A',
      dying.stats.copyWith(statuses: [poison]),
    );
    runEnemyPhaseStart(combat);

    expect(playActions(), ['B', 'R']);
  });

  test('un combat fini pendant les statuts ne rend aucune action', () {
    final poison = StatusEffect(
      id: 'poison',
      name: 'Poison',
      type: StatusType.debuff,
      value: 5,
      duration: 3,
    );
    final dying = foe('A', intent: attackIntent(5), pv: 1);
    fight([dying]);
    combat.updateEnemyStats(
      'A',
      dying.stats.copyWith(statuses: [poison]),
    );
    runEnemyPhaseStart(combat);

    expect(combat.currentState.isCombatEnded, isTrue);
    expect(combat.enemyActions(), isEmpty);
  });

  test('un ennemi parti avant son tour ne joue pas', () {
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: attackIntent(5)),
      foe('C', intent: attackIntent(5)),
    ]);
    runEnemyPhaseStart(combat);

    final ids = <String>[];
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
      ids.add(action.enemyId);
      if (action.enemyId == 'A') {
        combat.updateEnemyStats(
          'B',
          combat.currentState.enemies
              .singleWhere((e) => e.id == 'B')
              .stats
              .copyWith(currentPv: 0),
        );
        combat.cleanDeadEnemies();
      }
    }

    expect(ids, ['A', 'C']);
  });

  test('runEnemyPhase joue la phase entiere', () {
    fight([
      foe('A', intent: attackIntent(5)),
      foe('B', intent: attackIntent(5)),
    ]);

    runEnemyPhase(combat);

    expect(heroPv(), 90);
  });
}
