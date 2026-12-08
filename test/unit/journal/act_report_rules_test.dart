import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/journal/act_report_rules.dart';
import 'package:roguelike_card_game/models/journal/act_report.dart';
import 'package:roguelike_card_game/models/journal/combat_record.dart';
import 'package:roguelike_card_game/models/journal/difficulty_targets.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/reward_rarity.dart';

CombatRecord _combat({
  MapNodeType nodeType = MapNodeType.combat,
  int turns = 3,
  int heroTurns = 2,
  int enemyTurns = 2,
  int enemyHpStart = 60,
  int heroHpStart = 80,
  int heroMaxHp = 100,
  int heroDealt = 40,
  int enemyRaw = 20,
  int absorbed = 0,
  int hpLost = 0,
  int hpPaid = 0,
  int peakRaw = 0,
  int healed = 0,
  bool enemyActed = true,
  bool victory = true,
  double playerPower = 100,
  double expectedPower = 100,
}) =>
    CombatRecord(
      nodeType: nodeType,
      turns: turns,
      heroTurns: heroTurns,
      enemyTurns: enemyTurns,
      enemyHpStart: enemyHpStart,
      heroHpStart: heroHpStart,
      heroMaxHp: heroMaxHp,
      heroDealt: heroDealt,
      enemyRaw: enemyRaw,
      absorbed: absorbed,
      hpLost: hpLost,
      hpPaid: hpPaid,
      peakRaw: peakRaw,
      healed: healed,
      enemyActed: enemyActed,
      victory: victory,
      playerPower: playerPower,
      expectedPower: expectedPower,
    );

DifficultyTargets _shipped() => DifficultyTargets.fromJson(
      jsonDecode(File('tool/run_journal/difficulty_targets.json')
          .readAsStringSync()) as Map<String, Object?>,
    );

ActReport _compute(
  List<CombatRecord> combats, {
  EconomyTally economy = const EconomyTally(),
  DifficultyTargets? targets,
  bool partial = false,
  int act = 1,
  String? heroClass,
}) =>
    ActReportRules.compute(
      act: act,
      partial: partial,
      combats: combats,
      economy: economy,
      targets: targets,
      heroClass: heroClass,
    );

CriterionCell _cell(ActReport r, Criterion c, String cell) =>
    r.criteria.firstWhere((e) => e.criterion == c).cells[cell]!;

void main() {
  group('ActReportRules', () {
    test('tours pour mourir sur tours pour tuer d un combat', () {
      final ratio = ActReportRules.killDeathRatio(_combat(
        enemyHpStart: 60,
        heroDealt: 40,
        heroTurns: 2,
        heroHpStart: 80,
        enemyRaw: 20,
        enemyTurns: 2,
        enemyActed: true,
      ));

      expect(ratio, closeTo(8 / 3, 1e-9));
    });

    test('un combat sans action ennemie ou sans degats sort du critere 1', () {
      expect(
          ActReportRules.killDeathRatio(_combat(enemyActed: false)), isNull);
      expect(ActReportRules.killDeathRatio(_combat(enemyRaw: 0)), isNull);

      // ratio = ttd / ttk = (heroHpStart / (enemyRaw / enemyTurns))
      //         / (enemyHpStart / (heroDealt / heroTurns)).
      final report = _compute([
        _combat(
            enemyHpStart: 10,
            heroDealt: 10,
            heroTurns: 1,
            heroHpStart: 20,
            enemyRaw: 10,
            enemyTurns: 1), // ttk 1, ttd 2 -> 2.0
        _combat(enemyActed: false),
        _combat(
            enemyHpStart: 10,
            heroDealt: 10,
            heroTurns: 1,
            heroHpStart: 40,
            enemyRaw: 10,
            enemyTurns: 1), // ttk 1, ttd 4 -> 4.0
      ]);

      final cell = _cell(report, Criterion.killDeathRatio, 'all');
      expect(cell.value, closeTo(3.0, 1e-9));
      expect(cell.samples, 2);
    });

    test('duree moyenne par type de noeud, type absent sans verdict', () {
      final report = _compute(
        [
          _combat(turns: 1),
          _combat(turns: 3),
          _combat(nodeType: MapNodeType.boss, turns: 5),
        ],
        targets: _shipped(),
      );

      expect(_cell(report, Criterion.combatTurns, 'combat').value, 2.0);
      expect(_cell(report, Criterion.combatTurns, 'boss').value, 5.0);
      final elite = _cell(report, Criterion.combatTurns, 'elite');
      expect(elite.value, isNull);
      expect(elite.verdict, isNull);
    });

    test('part des combats gagnes avant toute action ennemie', () {
      final report = _compute([
        _combat(victory: true, enemyActed: false),
        _combat(),
        _combat(),
        _combat(victory: false, enemyActed: false),
      ]);

      expect(_cell(report, Criterion.neverActed, 'all').value, 0.25);
    });

    test('usure brute : les soins ne se deduisent pas', () {
      final report = _compute([
        _combat(hpLost: 20, healed: 5, heroMaxHp: 100),
      ]);

      expect(
        _cell(report, Criterion.wear, 'combat').value,
        closeTo(0.20, 1e-9),
      );
      // L usure nette d hier reste, en cellule sans cible.
      final net = _cell(report, Criterion.wear, 'net');
      expect(net.value, closeTo(0.15, 1e-9));
      expect(net.target, isNull);
      expect(net.verdict, isNull);
    });

    test('une carte qui coute des PV n use pas, elle se note a part', () {
      final report = _compute(
        [_combat(hpLost: 20, hpPaid: 20, heroMaxHp: 100)],
        targets: _shipped(),
      );

      expect(_cell(report, Criterion.wear, 'combat').value, 0);
      final paid = _cell(report, Criterion.wear, 'paid');
      expect(paid.value, closeTo(0.20, 1e-9));
      expect(paid.target, isNull);
      expect(paid.verdict, isNull);
    });

    test('le pic : le plus gros tour, avant l Armure, sur les PV max', () {
      final report = _compute([
        _combat(peakRaw: 30, heroMaxHp: 100),
        _combat(peakRaw: 10, heroMaxHp: 100),
        _combat(nodeType: MapNodeType.elite, peakRaw: 45, heroMaxHp: 150),
      ]);

      expect(_cell(report, Criterion.peak, 'combat').value, closeTo(0.2, 1e-9));
      expect(_cell(report, Criterion.peak, 'elite').value, closeTo(0.3, 1e-9));
      expect(_cell(report, Criterion.peak, 'boss').value, isNull);
    });

    test('le pic max : le plus gros pic d un combat, par type de noeud, sans '
        'cible ni verdict, a cote de la moyenne jugee', () {
      final report = _compute(
        [
          _combat(peakRaw: 30, heroMaxHp: 100),
          _combat(peakRaw: 10, heroMaxHp: 100),
          _combat(peakRaw: 90, heroMaxHp: 100),
          _combat(nodeType: MapNodeType.elite, peakRaw: 45, heroMaxHp: 150),
        ],
        targets: _shipped(),
      );

      // La moyenne des pics reste ce qui se juge ; le tour isole qui tue se
      // voit dans le plus gros.
      expect(_cell(report, Criterion.peak, 'combat').value,
          closeTo((0.3 + 0.1 + 0.9) / 3, 1e-9));
      final worst = _cell(report, Criterion.peak, 'max_combat');
      expect(worst.value, closeTo(0.9, 1e-9));
      expect(worst.samples, 3);
      expect(worst.target, isNull);
      expect(worst.verdict, isNull);
      expect(_cell(report, Criterion.peak, 'max_elite').value,
          closeTo(0.3, 1e-9));
      final none = _cell(report, Criterion.peak, 'max_boss');
      expect(none.value, isNull);
      expect(none.samples, 0);
    });

    test('tours d elite hors plage : alerte, jamais hors cible', () {
      final report = _compute(
        [
          _combat(turns: 12),
          _combat(nodeType: MapNodeType.elite, turns: 12),
          _combat(nodeType: MapNodeType.boss, turns: 1),
        ],
        targets: _shipped(),
        act: 3,
      );

      expect(_cell(report, Criterion.combatTurns, 'combat').verdict,
          Verdict.outOfTarget);
      expect(_cell(report, Criterion.combatTurns, 'elite').verdict,
          Verdict.alert);
      expect(_cell(report, Criterion.combatTurns, 'boss').verdict,
          Verdict.alert);
    });

    test('la classe du run choisit la cible, puis l acte, puis la base', () {
      final targets = DifficultyTargets.fromJson({
        'criteria': {
          'combat_turns': {
            'combat': {'min': 2, 'max': 4},
            'margin': 0.5,
          },
        },
        'acts': {},
        'classes': {
          'paladin': {
            'criteria': {
              'combat_turns': {
                'combat': {'min': 5, 'max': 6},
                'margin': 0.5,
              },
            },
          },
        },
      });
      final combats = [_combat(turns: 3)];

      final paladin = _compute(combats, targets: targets, heroClass: 'paladin');
      final other = _compute(combats, targets: targets, heroClass: 'mage');

      expect(_cell(paladin, Criterion.combatTurns, 'combat').verdict,
          Verdict.outOfTarget);
      expect(_cell(other, Criterion.combatTurns, 'combat').verdict,
          Verdict.inTarget);
    });

    test('part des degats bruts arretes par l Armure', () {
      final report = _compute([
        _combat(absorbed: 10, enemyRaw: 20),
        _combat(absorbed: 20, enemyRaw: 30),
      ]);

      expect(
        _cell(report, Criterion.armorAbsorbed, 'all').value,
        closeTo(0.6, 1e-9),
      );

      final none = _compute([_combat(absorbed: 0, enemyRaw: 0)]);
      expect(_cell(none, Criterion.armorAbsorbed, 'all').value, isNull);
    });

    test('puissance du dernier combat ; le prix face au budget sort, les '
        'parts font le budget (A33)', () {
      final report = _compute(
        [
          _combat(playerPower: 90, expectedPower: 100),
          _combat(playerPower: 174, expectedPower: 145),
        ],
        targets: _shipped(),
      );

      expect(
        _cell(report, Criterion.powerRatio, 'last').value,
        closeTo(1.2, 1e-9),
      );
      final cells = report.criteria
          .singleWhere((c) => c.criterion == Criterion.powerRatio)
          .cells;
      expect(cells.keys, ['last']);
    });

    test('la formule de la puissance vit aux regles du journal (A33)', () {
      // 100 PV, 3 de mana, 2 reliques, dix rangs de fusion : 175.
      expect(
        ActReportRules.playerPower(
          maxHp: 100,
          might: 0,
          maxMana: 3,
          relics: 2,
          fusionRanks: 10,
        ),
        175,
      );
      expect(ActReportRules.expectedPower(level: 3, act: 2), 195);
      expect(ActReportRules.expectedPower(level: 1, act: 1), 145);
    });

    test('l economie s affiche sans verdict', () {
      final report = _compute(
        [_combat()],
        economy: const EconomyTally(
          goldGained: 120,
          goldSpent: 75,
          cardsAdded: 3,
          cardsRemoved: 1,
          deckSize: 14,
          levelUpOffered: {RewardRarity.epic: 2},
        ),
        targets: _shipped(),
      );

      expect(_cell(report, Criterion.economy, 'goldGained').value, 120);
      expect(_cell(report, Criterion.economy, 'deckSize').value, 14);
      expect(_cell(report, Criterion.economy, 'offered_epic').value, 2);
      expect(_cell(report, Criterion.economy, 'offered_common').value, 0);
      final economy =
          report.criteria.firstWhere((e) => e.criterion == Criterion.economy);
      expect(economy.cells.values.every((c) => c.verdict == null), isTrue);
    });

    test('compute remplit les verdicts depuis les cibles, et rien sans cibles',
        () {
      final combats = [_combat(turns: 1), _combat(turns: 1)];

      // A l acte 3 : les actes 1 et 2 n ont plus de borne du trop facile.
      final judged =
          _compute(combats, targets: _shipped(), partial: true, act: 3);
      final blind = _compute(combats);

      expect(
        _cell(judged, Criterion.combatTurns, 'combat').verdict,
        Verdict.outOfTarget,
      );
      expect(judged.partial, isTrue);
      expect(judged.combats, 2);
      expect(
        blind.criteria
            .expand((c) => c.cells.values)
            .every((c) => c.verdict == null && c.target == null),
        isTrue,
      );
    });

    test('toJson porte les criteres, les cellules et l historique', () {
      final act1 = _compute([_combat()], act: 1, targets: _shipped());
      final act2 = _compute([_combat()], act: 2, targets: _shipped());

      final json = act2.toJson(previous: [act1]);

      final criteria = json['criteria']! as List;
      expect(criteria, hasLength(8));
      final first = criteria.first as Map<String, Object?>;
      expect(first['id'], 'kill_death_ratio');
      final cells = first['cells']! as Map<String, Object?>;
      final all = cells['all']! as Map<String, Object?>;
      expect(all['verdict'], isA<String>());
      final history = first['history']! as List;
      expect((history.first as Map<String, Object?>)['act'], 1);
      expect(json['act'], 2);
      expect(json['partial'], isFalse);
      expect(json['combats'], 1);
    });
  });
}
