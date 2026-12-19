import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/journal/difficulty_targets.dart';

DifficultyTargets _targets(Map<String, Object?> json) =>
    DifficultyTargets.fromJson(json);

void main() {
  group('DifficultyTargets', () {
    test('les cibles livrees se lisent et couvrent les sept criteres', () {
      final targets = DifficultyTargets.fromJson(
        jsonDecode(File('tool/run_journal/difficulty_targets.json')
            .readAsStringSync()) as Map<String, Object?>,
      );

      const cellByCriterion = {
        Criterion.killDeathRatio: 'all',
        Criterion.combatTurns: 'combat',
        Criterion.neverActed: 'all',
        Criterion.wear: 'combat',
        Criterion.armorAbsorbed: 'all',
        Criterion.powerRatio: 'last',
        Criterion.peak: 'combat',
      };
      for (final entry in cellByCriterion.entries) {
        expect(
          targets.rangeFor(entry.key, entry.value, act: 3),
          isNotNull,
          reason: entry.key.key,
        );
      }
    });

    test('une plage min max rend dans la cible, a la limite, hors cible', () {
      final targets = _targets({
        'criteria': {
          'kill_death_ratio': {
            'all': {'min': 2, 'max': 4},
            'margin': 0.5,
          },
        },
        'acts': {},
      });

      Verdict? verdict(double v) =>
          targets.verdict(Criterion.killDeathRatio, 'all', v, act: 1);
      expect(verdict(3.0), Verdict.inTarget);
      expect(verdict(4.4), Verdict.edge);
      expect(verdict(1.4), Verdict.outOfTarget);
      expect(verdict(2.0), Verdict.inTarget);
    });

    test('une borne seule ne borne que d un cote', () {
      final targets = _targets({
        'criteria': {
          'never_acted': {
            'all': {'max': 0.10},
            'margin': 0.05,
          },
        },
        'acts': {},
      });

      Verdict? verdict(double v) =>
          targets.verdict(Criterion.neverActed, 'all', v, act: 1);
      expect(verdict(0.0), Verdict.inTarget);
      expect(verdict(0.12), Verdict.edge);
      expect(verdict(0.2), Verdict.outOfTarget);
    });

    test('une surcharge d acte remplace le critere entier', () {
      final targets = _targets({
        'criteria': {
          'combat_turns': {
            'combat': {'min': 2, 'max': 4},
            'elite': {'min': 3, 'max': 6},
            'margin': 0.5,
          },
        },
        'acts': {
          '2': {
            'combat_turns': {
              'combat': {'min': 1, 'max': 2},
              'margin': 0,
            },
          },
        },
      });

      expect(targets.verdict(Criterion.combatTurns, 'combat', 3, act: 1),
          Verdict.inTarget);
      expect(targets.verdict(Criterion.combatTurns, 'combat', 3, act: 2),
          Verdict.outOfTarget);
      expect(targets.rangeFor(Criterion.combatTurns, 'elite', act: 2), isNull);
    });

    test('sans valeur, sans cellule ou pour l economie, pas de verdict', () {
      final targets = _targets({
        'criteria': {
          'combat_turns': {
            'combat': {'min': 2, 'max': 4},
            'margin': 0.5,
          },
          'wear': {
            'combat': {'min': 0.05, 'max': 0.15},
            'margin': 0.03,
          },
        },
        'acts': {},
      });

      expect(targets.verdict(Criterion.wear, 'combat', null, act: 1), isNull);
      expect(
          targets.verdict(Criterion.combatTurns, 'relicExchange', 3, act: 1),
          isNull);
      expect(targets.verdict(Criterion.economy, 'goldGained', 100, act: 1),
          isNull);
    });

    test('une cle inconnue leve en la nommant, dans les criteres, le bloc d une '
        'classe ou a la racine, et la faute de frappe ne passe pas pour une '
        'cible absente', () {
      Map<String, Object?> entry() => {
            'all': {'max': 1},
            'margin': 0,
          };
      final cases = [
        (
          name: 'cle de critere',
          json: <String, Object?>{
            'criteria': {
              'speed': {
                'all': {'min': 1},
                'margin': 0.1,
              },
            },
          },
          named: ['speed'],
        ),
        (
          name: 'bloc de classe',
          json: <String, Object?>{
            'criteria': {'never_acted': entry()},
            'classes': {
              'paladin': {
                'criteria': {'never_acted': entry()},
                'act': {'2': {'never_acted': entry()}},
              },
            },
          },
          named: ['classes.paladin', 'act'],
        ),
        (
          name: 'faute de frappe a la racine',
          json: <String, Object?>{
            'criteria': {'never_acted': entry()},
            'crtieria': <String, Object?>{},
          },
          named: ['crtieria'],
        ),
      ];
      for (final c in cases) {
        expect(
          () => _targets(c.json),
          throwsA(isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf([for (final name in c.named) contains(name)]),
          )),
          reason: c.name,
        );
      }
    });

    test('une cellule alert donne alerte hors plage, jamais hors cible', () {
      final targets = _targets({
        'criteria': {
          'combat_turns': {
            'combat': {'min': 2, 'max': 4},
            'elite': {'min': 3, 'max': 6, 'alert': true},
            'margin': 0.5,
          },
        },
        'acts': {},
      });

      Verdict? verdict(String cell, double v) =>
          targets.verdict(Criterion.combatTurns, cell, v, act: 1);
      expect(verdict('elite', 4), Verdict.inTarget);
      expect(verdict('elite', 6.2), Verdict.alert);
      expect(verdict('elite', 20), Verdict.alert);
      expect(verdict('elite', 1), Verdict.alert);
      expect(verdict('combat', 20), Verdict.outOfTarget);
      expect(targets.rangeFor(Criterion.combatTurns, 'elite', act: 1)?.alert,
          isTrue);
    });

    test('la classe et l acte, puis la classe, puis l acte, puis la base', () {
      Map<String, Object?> entry(num max) => {
            'all': {'max': max},
            'margin': 0,
          };
      final targets = _targets({
        'criteria': {'never_acted': entry(1)},
        'acts': {
          '2': {'never_acted': entry(2)},
        },
        'classes': {
          'paladin': {
            'criteria': {'never_acted': entry(3)},
            'acts': {
              '2': {'never_acted': entry(4)},
            },
          },
        },
      });

      double? max(int act, String? heroClass) => targets
          .rangeFor(Criterion.neverActed, 'all',
              act: act, heroClass: heroClass)
          ?.max;
      expect(max(2, 'paladin'), 4);
      expect(max(1, 'paladin'), 3);
      expect(max(2, 'mage'), 2);
      expect(max(1, 'mage'), 1);
      expect(max(2, null), 2);
      expect(
        targets.verdict(Criterion.neverActed, 'all', 3.5,
            act: 1, heroClass: 'paladin'),
        Verdict.outOfTarget,
      );
    });

    test('a l acte 1, seule la borne du trop dur juge ; armor_absorbed '
        'et power_ratio gardent leur cible', () {
      final targets = DifficultyTargets.fromJson(
        jsonDecode(File('tool/run_journal/difficulty_targets.json')
            .readAsStringSync()) as Map<String, Object?>,
      );

      TargetRange? range(Criterion c, String cell) =>
          targets.rangeFor(c, cell, act: 1);
      for (final cell in ['combat', 'elite', 'boss']) {
        expect(range(Criterion.combatTurns, cell)!.min, isNull);
        expect(range(Criterion.combatTurns, cell)!.max, isNotNull);
        expect(range(Criterion.wear, cell)!.min, isNull);
        expect(range(Criterion.wear, cell)!.max, isNotNull);
        expect(range(Criterion.peak, cell)!.min, isNull);
        expect(range(Criterion.peak, cell)!.max, isNotNull);
      }
      expect(range(Criterion.killDeathRatio, 'all')!.min, isNotNull);
      expect(range(Criterion.killDeathRatio, 'all')!.max, isNull);
      expect(range(Criterion.neverActed, 'all'), isNull);
      expect(range(Criterion.armorAbsorbed, 'all'),
          targets.rangeFor(Criterion.armorAbsorbed, 'all', act: 3));
      expect(range(Criterion.powerRatio, 'last')!.min, 0.9);
      expect(range(Criterion.powerRatio, 'last')!.max, 1.2);
      // Un combat trop facile ne juge plus ; un trop dur, toujours.
      expect(
        targets.verdict(Criterion.combatTurns, 'combat', 1, act: 1),
        Verdict.inTarget,
      );
      expect(
        targets.verdict(Criterion.combatTurns, 'combat', 9, act: 1),
        Verdict.outOfTarget,
      );
      expect(
        targets.verdict(Criterion.neverActed, 'all', 0.9, act: 1),
        isNull,
      );
      expect(
        targets.verdict(Criterion.combatTurns, 'combat', 1, act: 3),
        Verdict.outOfTarget,
      );
    });

    // Garde M30 (decision du proprietaire) : seul l acte 1 reste assoupli.
    test('l acte 2 se juge aux cibles de base, comme tout acte sans surcharge',
        () {
      final json = jsonDecode(
        File('tool/run_journal/difficulty_targets.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final targets = DifficultyTargets.fromJson(json);

      expect((json['acts'] as Map).keys, ['1']);
      for (final criterion in Criterion.values) {
        for (final cell in ['all', 'combat', 'elite', 'boss', 'last']) {
          expect(
            targets.rangeFor(criterion, cell, act: 2),
            targets.rangeFor(criterion, cell, act: 3),
            reason: '$criterion $cell',
          );
        }
      }
      // Un combat trop facile s y juge, ce que l acte 1 ne fait pas.
      expect(
        targets.verdict(Criterion.combatTurns, 'combat', 1, act: 2),
        Verdict.outOfTarget,
      );
    });
  });
}
