import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../game/controllers/run_journal_controller.dart';
import '../../../../models/journal/act_report.dart';
import '../../../../models/journal/difficulty_targets.dart';
import '../../../../models/reward_rarity.dart';

/// L'onglet Journal : le point du dernier acte, le combat en cours et le pied
/// du fichier. Il ne lit que `runJournalProvider`.
class DebugJournalTab extends ConsumerWidget {
  const DebugJournalTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journal = ref.watch(runJournalProvider);
    final combat = journal.combat;

    return ListView(
      children: [
        if (journal.heroClass != null)
          Text(
            'Classe : ${journal.heroClass}',
            style: const TextStyle(fontSize: 11),
          ),
        if (journal.reports.isNotEmpty) _ActReportBlock(journal.reports),
        if (combat != null) _CombatBlock(combat),
        const Divider(),
        Text(
          journal.fileName ?? 'journal inactif',
          style: const TextStyle(fontSize: 11),
        ),
        Text(
          '${journal.eventCount} événements',
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }
}

/// Une ligne du tableau : la cellule d'un critère, lue dans chaque rapport.
class _Row {
  const _Row(this.label, this.criterion, this.cell, this.format);

  final String label;
  final Criterion criterion;
  final String cell;
  final String Function(double) format;
}

String _ratio(double v) => v.toStringAsFixed(2);
String _turns(double v) => v.toStringAsFixed(1);
String _share(double v) => '${(v * 100).round()} %';

const _rarityNames = {
  RewardRarity.common: 'commune',
  RewardRarity.uncommon: 'peu commune',
  RewardRarity.rare: 'rare',
  RewardRarity.epic: 'épique',
  RewardRarity.legendary: 'légendaire',
  RewardRarity.mythic: 'mythique',
};

const _rows = <_Row>[
  _Row('Tours mourir / tuer', Criterion.killDeathRatio, 'all', _ratio),
  _Row('Durée normal', Criterion.combatTurns, 'combat', _turns),
  _Row('Durée élite', Criterion.combatTurns, 'elite', _turns),
  _Row('Durée boss', Criterion.combatTurns, 'boss', _turns),
  _Row('Ennemis inactifs', Criterion.neverActed, 'all', _share),
  _Row('Usure brute normal', Criterion.wear, 'combat', _share),
  _Row('Usure brute élite', Criterion.wear, 'elite', _share),
  _Row('Usure brute boss', Criterion.wear, 'boss', _share),
  _Row('Usure nette', Criterion.wear, 'net', _share),
  _Row('PV payés (cartes)', Criterion.wear, 'paid', _share),
  _Row('Pic normal', Criterion.peak, 'combat', _share),
  _Row('Pic élite', Criterion.peak, 'elite', _share),
  _Row('Pic boss', Criterion.peak, 'boss', _share),
  _Row('Pic max normal', Criterion.peak, 'max_combat', _share),
  _Row('Pic max élite', Criterion.peak, 'max_elite', _share),
  _Row('Pic max boss', Criterion.peak, 'max_boss', _share),
  _Row('Absorbé par l\'Armure', Criterion.armorAbsorbed, 'all', _share),
  _Row('Puissance / cible', Criterion.powerRatio, 'last', _ratio),
];

CriterionCell? _cellOf(ActReport report, Criterion criterion, String cell) {
  for (final c in report.criteria) {
    if (c.criterion == criterion) return c.cells[cell];
  }
  return null;
}

/// `2–4`, `5–15 %`, `< 10 %` ; `—` sans cible.
String _targetLabel(TargetRange? range, String Function(double) format) {
  final min = range?.min;
  final max = range?.max;
  if (min != null && max != null) {
    final low = format(min);
    final high = format(max);
    return low.endsWith(' %')
        ? '${low.substring(0, low.length - 2)}–$high'
        : '$low–$high';
  }
  if (max != null) return '< ${format(max)}';
  if (min != null) return '> ${format(min)}';
  return '—';
}

Color? _dot(Verdict? verdict) => switch (verdict) {
      Verdict.inTarget => Colors.green,
      Verdict.edge => Colors.orange,
      Verdict.outOfTarget => Colors.red,
      Verdict.alert => Colors.orange,
      null => null,
    };

class _ActReportBlock extends StatelessWidget {
  const _ActReportBlock(this.reports);

  final List<ActReport> reports;

  @override
  Widget build(BuildContext context) {
    final last = reports.last;
    final economy = last.criteria
        .where((c) => c.criterion == Criterion.economy)
        .firstOrNull;

    String eco(String key) =>
        economy?.cells[key]?.value?.round().toString() ?? '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acte ${last.act}${last.partial ? ' — partiel' : ''}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        for (final row in _rows) _line(row, last),
        Text(
          'Économie  or +${eco('goldGained')} / −${eco('goldSpent')}'
          ' · cartes +${eco('cardsAdded')} / −${eco('cardsRemoved')}'
          ' · deck ${eco('deckSize')}',
          style: const TextStyle(fontSize: 11),
        ),
        Text(
          'Proposées  ${[
            for (final rarity in RewardRarity.values)
              '${_rarityNames[rarity]} ${eco('offered_${rarity.name}')}',
          ].join(' · ')}',
          style: const TextStyle(fontSize: 11),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _line(_Row row, ActReport last) {
    final verdict = _cellOf(last, row.criterion, row.cell)?.verdict;
    final color = _dot(verdict);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: color == null
                ? null
                : Icon(
                    verdict == Verdict.alert
                        ? Icons.warning_amber
                        : Icons.circle,
                    size: 10,
                    color: color,
                  ),
          ),
          Expanded(
            child: Text(row.label, style: const TextStyle(fontSize: 11)),
          ),
          for (final report in reports)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                _valueText(report, row),
                style: const TextStyle(fontSize: 11),
              ),
            ),
          SizedBox(
            width: 64,
            child: Text(
              _targetLabel(
                _cellOf(last, row.criterion, row.cell)?.target,
                row.format,
              ),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  String _valueText(ActReport report, _Row row) {
    final value = _cellOf(report, row.criterion, row.cell)?.value;
    return value == null ? '—' : row.format(value);
  }
}

class _CombatBlock extends StatelessWidget {
  const _CombatBlock(this.combat);

  final LiveCombatView combat;

  @override
  Widget build(BuildContext context) {
    final act = combat.act;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Combat en cours',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          '${combat.nodeType} · tour ${combat.turn}',
          style: const TextStyle(fontSize: 11),
        ),
        if (act != null)
          Text(
            'niveau ${act.level} · boucle ${act.loop}, '
            '${act.loopPlace == null ? 'finale' : 'place ${act.loopPlace}'}',
            style: const TextStyle(fontSize: 11),
          ),
        for (final actor in combat.actors)
          Text(
            '${actor.label}  ${actor.hp}/${actor.maxHp}'
            '  🛡${actor.armor}  ${actor.detail}',
            style: const TextStyle(fontSize: 11),
          ),
        const SizedBox(height: 4),
        for (final line in combat.recent)
          Text(
            line,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
      ],
    );
  }
}
