import '../../../models/journal/act_report.dart';
import '../../../models/journal/combat_record.dart';
import '../../../models/journal/difficulty_targets.dart';
import '../../../models/map_node.dart';
import '../../../models/reward_rarity.dart';

/// Les critères du point d'acte, en fonctions pures.
abstract final class ActReportRules {
  static const _nodeCells = [
    MapNodeType.combat,
    MapNodeType.elite,
    MapNodeType.boss,
  ];

  /// La puissance du héros, que le critère `power_ratio` compare à
  /// [expectedPower] (spec P-05 vague 7, A33) : le moteur des rencontres ne
  /// la lit plus, le journal seul la mesure.
  static double playerPower({
    required int maxHp,
    required int might,
    required int maxMana,
    required int relics,
    required int fusionRanks,
  }) =>
      maxHp + might * 10.0 + maxMana * 15.0 + relics * 5.0 + fusionRanks * 2.0;

  /// La puissance qu'on attend d'un héros du niveau [level] à l'acte [act].
  static double expectedPower({required int level, required int act}) =>
      145.0 + (level - 1) * 15.0 + (act - 1) * 20.0;

  /// Tours pour mourir sur tours pour tuer, ou `null` si le combat ne dit
  /// rien : aucune action ennemie, ou aucun dégât de part ou d'autre.
  static double? killDeathRatio(CombatRecord c) {
    if (!c.enemyActed ||
        c.heroDealt == 0 ||
        c.enemyRaw == 0 ||
        c.heroTurns == 0 ||
        c.enemyTurns == 0) {
      return null;
    }
    final ttk = c.enemyHpStart / (c.heroDealt / c.heroTurns);
    final ttd = c.heroHpStart / (c.enemyRaw / c.enemyTurns);
    return ttd / ttk;
  }

  /// Le point de l'acte [act], mesuré sur [combats] dans l'ordre où ils ont
  /// fini. Sans [targets], aucune cellule n'a de cible ni de verdict ;
  /// [heroClass] cherche d'abord les cibles propres à la classe (A31).
  static ActReport compute({
    required int act,
    required bool partial,
    required List<CombatRecord> combats,
    required EconomyTally economy,
    required DifficultyTargets? targets,
    String? heroClass,
  }) {
    // Une valeur non finie (division par zéro) n'est pas mesurable : elle
    // devient `null`, comme un critère sans échantillon.
    CriterionCell cell(
      Criterion criterion,
      String name,
      double? raw, {
      int samples = 0,
    }) {
      final value = raw != null && raw.isFinite ? raw : null;
      return CriterionCell(
        value: value,
        samples: samples,
        target: targets?.rangeFor(
          criterion,
          name,
          act: act,
          heroClass: heroClass,
        ),
        verdict: targets?.verdict(
          criterion,
          name,
          value,
          act: act,
          heroClass: heroClass,
        ),
      );
    }

    final ratios = [
      for (final c in combats) ?killDeathRatio(c),
    ];

    final last = combats.isEmpty ? null : combats.last;
    final rawTotal = combats.fold<int>(0, (sum, c) => sum + c.enemyRaw);
    final absorbedTotal = combats.fold<int>(0, (sum, c) => sum + c.absorbed);

    CriterionReport byNode(
      Criterion criterion,
      double Function(CombatRecord) measure,
    ) =>
        CriterionReport(
          criterion: criterion,
          cells: {
            for (final type in _nodeCells)
              type.name: cell(
                criterion,
                type.name,
                _mean([
                  for (final c in combats)
                    if (c.nodeType == type) measure(c),
                ]),
                samples: combats.where((c) => c.nodeType == type).length,
              ),
          },
        );

    // L'usure brute par type de nœud : les PV payés pour une carte n'usent pas
    // et les soins ne se déduisent pas (A29). L'usure nette d'avant et les PV
    // payés suivent en cellules sans cible, sur tous les combats.
    final grossWear = byNode(
      Criterion.wear,
      (c) => (c.hpLost - c.hpPaid) / c.heroMaxHp,
    );
    final wear = CriterionReport(
      criterion: Criterion.wear,
      cells: {
        ...grossWear.cells,
        'net': cell(
          Criterion.wear,
          'net',
          _mean([
            for (final c in combats) (c.hpLost - c.healed) / c.heroMaxHp,
          ]),
          samples: combats.length,
        ),
        'paid': cell(
          Criterion.wear,
          'paid',
          _mean([for (final c in combats) c.hpPaid / c.heroMaxHp]),
          samples: combats.length,
        ),
      },
    );

    // Le pic d'un acte se juge sur la moyenne des pics de ses combats ; le
    // plus gros pic d'un combat se lit à côté, sans cible, pour que le tour
    // isolé qui tue se voie (B212).
    double peakOf(CombatRecord c) => c.peakRaw / c.heroMaxHp;
    final meanPeak = byNode(Criterion.peak, peakOf);
    final peak = CriterionReport(
      criterion: Criterion.peak,
      cells: {
        ...meanPeak.cells,
        for (final type in _nodeCells)
          'max_${type.name}': cell(
            Criterion.peak,
            'max_${type.name}',
            _max([
              for (final c in combats)
                if (c.nodeType == type) peakOf(c),
            ]),
            samples: combats.where((c) => c.nodeType == type).length,
          ),
      },
    );

    return ActReport(
      act: act,
      partial: partial,
      combats: combats.length,
      criteria: [
        CriterionReport(
          criterion: Criterion.killDeathRatio,
          cells: {
            'all': cell(
              Criterion.killDeathRatio,
              'all',
              _mean(ratios),
              samples: ratios.length,
            ),
          },
        ),
        byNode(Criterion.combatTurns, (c) => c.turns.toDouble()),
        CriterionReport(
          criterion: Criterion.neverActed,
          cells: {
            'all': cell(
              Criterion.neverActed,
              'all',
              combats.isEmpty
                  ? null
                  : combats.where((c) => c.victory && !c.enemyActed).length /
                      combats.length,
              samples: combats.length,
            ),
          },
        ),
        wear,
        peak,
        CriterionReport(
          criterion: Criterion.armorAbsorbed,
          cells: {
            'all': cell(
              Criterion.armorAbsorbed,
              'all',
              rawTotal == 0 ? null : absorbedTotal / rawTotal,
              samples: combats.length,
            ),
          },
        ),
        CriterionReport(
          criterion: Criterion.powerRatio,
          cells: {
            'last': cell(
              Criterion.powerRatio,
              'last',
              last == null ? null : last.playerPower / last.expectedPower,
              samples: last == null ? 0 : 1,
            ),
          },
        ),
        CriterionReport(
          criterion: Criterion.economy,
          cells: {
            'goldGained': cell(
                Criterion.economy, 'goldGained', economy.goldGained.toDouble()),
            'goldSpent': cell(
                Criterion.economy, 'goldSpent', economy.goldSpent.toDouble()),
            'cardsAdded': cell(
                Criterion.economy, 'cardsAdded', economy.cardsAdded.toDouble()),
            'cardsRemoved': cell(Criterion.economy, 'cardsRemoved',
                economy.cardsRemoved.toDouble()),
            'deckSize': cell(
                Criterion.economy, 'deckSize', economy.deckSize.toDouble()),
            for (final rarity in RewardRarity.values)
              'offered_${rarity.name}': cell(
                Criterion.economy,
                'offered_${rarity.name}',
                (economy.levelUpOffered[rarity] ?? 0).toDouble(),
              ),
          },
        ),
      ],
    );
  }

  static double? _max(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b);

  static double? _mean(List<double> values) => values.isEmpty
      ? null
      : values.fold<double>(0, (sum, v) => sum + v) / values.length;
}
