import 'package:meta/meta.dart';

import 'difficulty_targets.dart';

/// Une valeur mesurée, son effectif, sa cible et le verdict qui en découle.
@immutable
class CriterionCell {
  const CriterionCell({
    required this.value,
    required this.samples,
    required this.target,
    required this.verdict,
  });

  final double? value;
  final int samples;
  final TargetRange? target;
  final Verdict? verdict;

  Map<String, Object?> toJson() => {
        'value': value,
        'samples': samples,
        'target': target?.toJson(),
        'verdict': verdict?.key,
      };
}

/// Les cellules d'un critère. L'ordre d'insertion est l'ordre d'affichage.
@immutable
class CriterionReport {
  const CriterionReport({required this.criterion, required this.cells});

  final Criterion criterion;
  final Map<String, CriterionCell> cells;
}

/// Le point d'un acte : les sept critères mesurés sur ses combats.
@immutable
class ActReport {
  const ActReport({
    required this.act,
    required this.partial,
    required this.combats,
    required this.criteria,
  });

  final int act;

  /// Vrai quand l'acte n'a pas été joué en entier (run reprise ou abandonnée).
  final bool partial;
  final int combats;
  final List<CriterionReport> criteria;

  /// Le rapport sérialisé ; `history` reprend, critère par critère, les
  /// valeurs des actes [previous] dans l'ordre reçu.
  Map<String, Object?> toJson({List<ActReport> previous = const []}) => {
        'act': act,
        'partial': partial,
        'combats': combats,
        'criteria': [
          for (final report in criteria)
            {
              'id': report.criterion.key,
              'cells': {
                for (final entry in report.cells.entries)
                  entry.key: entry.value.toJson(),
              },
              'history': [
                for (final past in previous)
                  {
                    'act': past.act,
                    'cells': {
                      for (final entry in past.criteria
                          .where((c) => c.criterion == report.criterion)
                          .expand((c) => c.cells.entries))
                        entry.key: entry.value.value,
                    },
                  },
              ],
            },
        ],
      };
}
