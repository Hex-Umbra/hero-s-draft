import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/phase_rules.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'phase_fixtures.dart';
import 'summon_fixtures.dart';

/// Le passage de phase, en règles pures (bestiaire, vague 6, A3, A4, A7,
/// A15, A16) : la phase atteinte, le réglage d'une liste d'ennemis, les
/// fractions de l'encoche.
void main() {
  /// [data] à [pv] PV sur [maxPv], dans la phase [phaseIndex], son intention
  /// annoncée la première de sa racine, au pas 1 de son cycle.
  EnemyInstance at(
    EnemyData data,
    int pv, {
    int maxPv = 60,
    int phaseIndex = 0,
  }) =>
      EnemyInstance(
        id: 'O',
        data: data,
        stats: EntityStats(maxPv: maxPv, currentPv: pv, armure: 0, might: 10),
        currentIntent: data.intents.first,
        intentStep: 1,
        phaseIndex: phaseIndex,
      );

  test('a 50 % pile rien ne passe, un PV de moins la phase passe', () {
    expect(PhaseRules.reached(at(ogreTest, 30), const []), 0);
    expect(PhaseRules.reached(at(ogreTest, 29), const []), 1);
    // 50 % de 61 PV, c'est 30,5 : 31 ne passe pas, 30 passe.
    expect(PhaseRules.reached(at(ogreTest, 31, maxPv: 61), const []), 0);
    expect(PhaseRules.reached(at(ogreTest, 30, maxPv: 61), const []), 1);

    final held = at(ogreTest, 30);
    expect(PhaseRules.settle([held]).single, same(held));

    final hit = at(ogreTest, 29);
    final passed = PhaseRules.settle([hit]).single;
    expect(passed.phaseIndex, 1);
    expect(passed.intentStep, 0);
    expect(passed.currentIntent, same(ogreTest.intents.first));
    expect(passed.stats, same(hit.stats));
    expect(passed.id, hit.id);
  });

  test('deux seuils d un coup menent a la plus profonde', () {
    expect(PhaseRules.reached(at(ogreDeuxSeuils, 15), const []), 1);
    expect(PhaseRules.reached(at(ogreDeuxSeuils, 14), const []), 2);

    final passed = PhaseRules.settle([at(ogreDeuxSeuils, 14)]).single;
    expect(passed.phaseIndex, 2);
    expect(passed.intentStep, 0);
    expect(passed.currentIntent, same(ogreDeuxSeuils.intents.first));
  });

  test('un coup mortel ne fait pas passer', () {
    final dead = at(ogreTest, 0);
    expect(PhaseRules.reached(dead, const []), 0);
    expect(PhaseRules.settle([dead]).single, same(dead));

    final deadInRage = at(ogreDeuxSeuils, 0, phaseIndex: 1);
    expect(PhaseRules.reached(deadInRage, const []), 1);
    expect(PhaseRules.settle([deadInRage]).single, same(deadInRage));
  });

  test('rien ne recule, et le reglage rend la liste telle quelle quand rien '
      'ne passe', () {
    final healed = at(ogreDeuxSeuils, 60, phaseIndex: 1);
    expect(PhaseRules.reached(healed, const []), 1);

    final slime = instance(slimeTest, id: 's');
    final row = [healed, at(ogreTest, 45), slime];
    expect(PhaseRules.settle(row), same(row));

    final hitRow = [slime, at(ogreTest, 20)];
    final settled = PhaseRules.settle(hitRow);
    expect(settled[0], same(slime));
    expect(settled[1].phaseIndex, 1);
    expect(hitRow[1].phaseIndex, 0, reason: 'la liste reçue reste intacte');
  });

  test('l encoche : 0,5 avant, aucune apres ; deux seuils, deux fractions '
      'puis une', () {
    expect(PhaseRules.notchFractions(at(ogreTest, 60)), [0.5]);
    expect(PhaseRules.notchFractions(at(ogreTest, 20, phaseIndex: 1)), isEmpty);

    expect(PhaseRules.notchFractions(at(ogreDeuxSeuils, 60)), [0.5, 0.25]);
    expect(
      PhaseRules.notchFractions(at(ogreDeuxSeuils, 20, phaseIndex: 1)),
      [0.25],
    );
    expect(
      PhaseRules.notchFractions(at(ogreDeuxSeuils, 10, phaseIndex: 2)),
      isEmpty,
    );

    expect(PhaseRules.notchFractions(instance(slimeTest, id: 's')), isEmpty);
  });

  test('deux phases soeurs : le seuil ne compte qu une fois, et celle quittee '
      'n est plus devant', () {
    EnemyInstance mother(int phaseIndex) => at(
          mereTest,
          phaseIndex == 0 ? 200 : 90,
          maxPv: 200,
          phaseIndex: phaseIndex,
        );
    expect(PhaseRules.ahead(mother(0)), [1]);
    expect(PhaseRules.notchFractions(mother(0)), [0.5]);
    for (final phase in [1, 2]) {
      expect(PhaseRules.ahead(mother(phase)), isEmpty);
      expect(PhaseRules.notchFractions(mother(phase)), isEmpty);
    }
    expect(PhaseRules.ahead(at(ogreDeuxSeuils, 60)), [1, 2]);
  });

  test('un passage ne se montre que sur un etat vivant : indice avance a 0 PV, '
      'rien ; a 1 PV, le passage', () {
    // Une carte a deux coups : le premier fait passer, le second tue ;
    // l'etat garde l'indice avance (A7), l'ecran garde la phase d'avant.
    expect(
      PhaseRules.shownPhase(shown: 0, applied: at(ogreTest, 0, phaseIndex: 1)),
      0,
    );
    expect(
      PhaseRules.shownPhase(shown: 0, applied: at(ogreTest, 1, phaseIndex: 1)),
      1,
    );
    // Deux seuils d'un coup : un seul passage, vers la plus profonde.
    expect(
      PhaseRules.shownPhase(
        shown: 0,
        applied: at(ogreDeuxSeuils, 10, phaseIndex: 2),
      ),
      2,
    );
    expect(
      PhaseRules.shownPhase(
        shown: 1,
        applied: at(ogreDeuxSeuils, 0, phaseIndex: 2),
      ),
      1,
    );
    // Sans passage, la phase montree reste celle de l'etat.
    expect(
      PhaseRules.shownPhase(shown: 1, applied: at(ogreTest, 20, phaseIndex: 1)),
      1,
    );
  });

  test('sans petit, le coup qui remplace le Festin est celui qui ouvre la '
      'phase soeur, a sa valeur du moment', () {
    final hungry = at(mereTest, 90, maxPv: 200, phaseIndex: 1);
    expect(PhaseRules.blowWithoutPrey(hungry)!.nameFr, 'Morsure furieuse');
    expect(PhaseRules.blowWithoutPrey(hungry)!.lead.effect.value, 24);
    expect(
      PhaseRules.blowWithoutPrey(hungry.copyWith(auraMight: 3))!
          .lead
          .effect
          .value,
      27,
    );

    for (final phase in [0, 2]) {
      expect(
        PhaseRules.blowWithoutPrey(
          at(mereTest, 90, maxPv: 200, phaseIndex: phase),
        ),
        isNull,
        reason: '$phase',
      );
    }
    expect(PhaseRules.blowWithoutPrey(at(ogreTest, 20, phaseIndex: 1)), isNull);
  });
}
