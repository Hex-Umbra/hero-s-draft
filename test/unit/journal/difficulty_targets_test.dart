import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/journal/difficulty_targets.dart';

DifficultyTargets _targets(Map<String, Object?> json) =>
    DifficultyTargets.fromJson(json);

void main() {
  group('DifficultyTargets', () {
    test('les cibles livrees se lisent et couvrent les six criteres', () {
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
      };
      for (final entry in cellByCriterion.entries) {
        expect(
          targets.rangeFor(entry.key, entry.value, act: 1),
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

    test('une cle inconnue leve en la nommant', () {
      expect(
        () => _targets({
          'criteria': {
            'speed': {
              'all': {'min': 1},
              'margin': 0.1,
            },
          },
        }),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('speed')),
        ),
      );
    });
  });
}
