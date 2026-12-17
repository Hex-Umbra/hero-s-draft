import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/cancel_rules.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Le coup annulé (bestiaire, vague 10, A28 à A30) sur le Seigneur de test :
/// trois Griffes, une Écorce de 24 d'Armure, une Ramure de 28 qui ne part pas
/// s'il ne lui reste plus d'Armure à la fin du tour du joueur ; sous 50 %, un
/// coup de 10 qui le couvre de 24, puis la Ramure.
void main() {
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(
      const HeroData(
        id: 'berserker',
        classCard: 'berserker.png',
        maxHp: 500,
        maxMana: 3,
      ),
    );
  });

  tearDown(() => container.dispose());

  EnemyInstance lord() => combat.currentState.enemies.single;
  EntityStats hero() => run.currentState.heroStats;
  String announced() => lord().currentIntent!.nameFr!;

  void pose(EnemyInstance enemy) =>
      combat.state = CombatState(enemies: [combat.rollIntent(enemy)]);

  void hit(int amount, {int pierce = 0}) => combat.updateEnemyStats(
        'S',
        lord().stats.takeDamage(amount, armorPiercePercent: pierce),
      );

  void setPv(int pv) =>
      combat.updateEnemyStats('S', lord().stats.copyWith(currentPv: pv));

  void freeze() => combat.updateEnemyStats(
        'S',
        ChargeRules.pose(
          lord().stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(lord()),
        ),
      );

  void addStatus(String id, int value, int duration) => combat.updateEnemyStats(
        'S',
        lord().stats.addStatus(EffectResolver.createStatus(id, value, duration)!),
      );

  /// Une phase ennemie entière, puis l'annonce du tour d'après ; rend ce que
  /// le rendu en montre et les PV que le héros y a perdus.
  (EnemyActionCue, int) playTurn() {
    final pv = hero().currentPv;
    final cues = <EnemyActionCue>[];
    runEnemyPhaseStart(combat);
    for (final action in combat.enemyActions()) {
      cues.add(action.cue);
      combat.resolveEnemyIntent(action.enemyId);
    }
    combat.endEnemyTurn();
    return (cues.single, pv - hero().currentPv);
  }

  /// Le Seigneur, sa Ramure annoncée derrière les 24 d'Armure de son Écorce.
  void poseAntlers() {
    pose(instance(seigneurTest, id: 'S'));
    playTurn();
    playTurn();
    expect(announced(), 'Ramure');
    expect(lord().stats.armure, 24);
    expect(lord().isCancelled, isFalse);
  }

  const strikes = (EnemyActionCue.strike, 28);
  const lost = (EnemyActionCue.cancelled, 0);

  group('La fin du tour du joueur (A28)', () {
    test('1. Armure entamee : le coup part', () {
      poseAntlers();
      hit(10);
      expect(lord().isCancelled, isFalse);
      expect(playTurn(), strikes);
      expect(announced(), 'Griffes');
    });

    test('2. Armure a 0 : il ne part pas, et le pas avance', () {
      poseAntlers();
      hit(24);
      expect(lord().isCancelled, isTrue);
      expect(announced(), 'Ramure');
      expect(playTurn(), lost);
      expect(announced(), 'Griffes');
      expect(lord().isCancelled, isFalse);
    });

    test('3. l Armure revenue dans le tour rend le coup', () {
      poseAntlers();
      hit(24);
      combat.updateEnemyStats('S', lord().stats.copyWith(armure: 5));
      expect(lord().isCancelled, isFalse);
      expect(playTurn(), strikes);
    });

    test('4. un heros marque : le pas de sa marque ouvre la phase, et n annule '
        'rien de plus', () {
      for (final broken in [false, true]) {
        poseAntlers();
        if (broken) hit(24);
        run.addStatus(EffectResolver.createStatus('mark', 7, 1)!);
        expect(combat.strikeNextMark(), isTrue);
        expect(lord().stats.armure, 0);
        expect(lord().isCancelled, broken);
        expect(playTurn(), broken ? lost : strikes, reason: '$broken');
      }
    });

    test('5. le Feu et le Poison de la phase n annulent rien', () {
      poseAntlers();
      addStatus('poison', 5, 3);
      combat.updateEnemyStats(
        'S',
        ChargeRules.pose(
          lord().stats,
          shippedChargeCatalog()['burn']!,
          3,
          ChargeRules.bearerOf(lord()),
        ),
      );
      final pv = lord().stats.currentPv;
      expect(playTurn(), strikes);
      expect(lord().stats.currentPv, lessThan(pv));
    });

    test('6. une perforation totale laisse l Armure : il part (A29)', () {
      poseAntlers();
      hit(40, pierce: 100);
      expect(lord().stats.currentPv, 60);
      expect(lord().stats.armure, 24);
      expect(playTurn(), strikes);
    });
  });

  group('Le Gel (B310)', () {
    test('7. gele au tour de l Ecorce : la Ramure nait annulee', () {
      pose(instance(seigneurTest, id: 'S'));
      playTurn();
      expect(announced(), 'Écorce');
      freeze();
      expect(playTurn(), (EnemyActionCue.frozen, 0));
      expect(announced(), 'Ramure');
      expect(lord().isCancelled, isTrue);
      expect(playTurn(), lost);
      expect(announced(), 'Griffes');
    });

    test('8. gele au tour du coup, Armure entiere ou brisee : perdu une seule '
        'fois', () {
      for (final broken in [false, true]) {
        poseAntlers();
        if (broken) hit(24);
        freeze();
        expect(playTurn(), (EnemyActionCue.frozen, 0), reason: '$broken');
        expect(announced(), 'Griffes');
        expect(playTurn(), (EnemyActionCue.strike, 12), reason: '$broken');
      }
    });
  });

  group('Le seuil', () {
    test('9. Armure brisee et seuil franchi du meme coup : annule, puis la '
        'liste neuve', () {
      poseAntlers();
      hit(24 + 60);
      expect(lord().phaseIndex, 1);
      expect(announced(), 'Ramure');
      expect(lord().isCancelled, isTrue);
      expect(playTurn(), lost);
      expect(announced(), 'Écorce');
      expect(playTurn(), (EnemyActionCue.strike, 10));
      expect(lord().stats.armure, 24);
    });

    test('10. seuil franchi par le Feu de la phase : il part', () {
      poseAntlers();
      setPv(52);
      combat.updateEnemyStats(
        'S',
        ChargeRules.pose(
          lord().stats,
          shippedChargeCatalog()['burn']!,
          3,
          ChargeRules.bearerOf(lord()),
        ),
      );
      expect(lord().phaseIndex, 0);
      expect(playTurn(), strikes);
      expect(lord().phaseIndex, 1);
      expect(announced(), 'Écorce');
    });
  });

  test('11. un coup et son Armure : le coup d abord, chacun a sa famille '
      '(A30)', () {
    const families = EffectFamilyTable([
      EffectFamilyLine('damage', null, {'value': EffectFamily.attack}),
      EffectFamilyLine('armor', null, {'value': EffectFamily.hp}),
    ]);
    final scaled = CombatController.scaledEnemy(
      seigneurTest,
      families: families,
      coefficient: 2,
      hpExponent: 2,
    ).copyWith(id: 'S', phaseIndex: 1);
    pose(scaled);
    final (blow, cover) = (
      lord().effectiveIntent!.effects[0].effect.value,
      lord().effectiveIntent!.effects[1].effect.value,
    );
    expect((blow, cover), (20, 96));
    expect(playTurn(), (EnemyActionCue.strike, 20));
    expect(lord().stats.armure, 96);
  });

  test('12. l intention a ses valeurs effectives garde son besoin et son texte',
      () {
    poseAntlers();
    final intent = lord().effectiveIntent!;
    expect(intent.needs, lord().currentIntent!.needs);
    expect(intent.brokenOf('fr'), "L'écorce cède !");
    expect(intent.brokenOf('en'), 'The bark gives way!');
  });

  test('13. l ecorce cede une fois : quand son Armure tombe, vivant, sur la '
      'meme intention (B315)', () {
    poseAntlers();
    final whole = lord();
    final broken = whole.copyWith(
      stats: whole.stats.copyWith(armure: 0),
      isCancelled: true,
    );
    // (cas, avant, apres, elle cede).
    final cases = <(String, EnemyInstance, EnemyInstance, bool)>[
      ('brisee', whole, broken, true),
      ('intacte', whole, whole, false),
      ('deja brisee', broken, broken, false),
      (
        'nee annulee, apres un Gel',
        whole.copyWith(
          currentIntent: guardIntent(5),
          stats: whole.stats.copyWith(armure: 0),
        ),
        broken,
        false,
      ),
      (
        'mort du meme coup',
        whole,
        broken.copyWith(stats: broken.stats.copyWith(currentPv: 0)),
        false,
      ),
      (
        'l Armure tombee a l ouverture de la phase ennemie',
        whole,
        broken.copyWith(isCancelled: false),
        false,
      ),
    ];
    for (final (label, before, after, gives) in cases) {
      expect(CancelRules.gaveWay(before, after), gives, reason: label);
    }
  });
}
