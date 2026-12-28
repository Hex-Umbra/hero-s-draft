import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/score_book_rules.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/run_score.dart';

import 'shipped_data.dart';

/// Les calculs du livre des scores (biomes, vague 6, W7, W37).
EncounterRulesData _rules({bool hasFinale = true}) =>
    EncounterRulesData.fromJson({
      ...shippedEncounterRulesJson(
        loop: {
          'order': ['bois', 'tombes', 'geole', 'braises', 'fosse'],
        },
        finale: hasFinale
            ? {
                'location': 'vide',
                'levelBonus': 2,
                'summitNodes': 1,
                'promotionCap': 5,
                'score': {
                  'finalBoss': 1000,
                  'loop': 1000,
                  'boss': 100,
                  'elite': 25,
                  'enemy': 5,
                },
              }
            : null,
      ),
    });

final _locations = LocationCatalog.fromAssetKeys([
  for (final id in ['bois', 'braises', 'fosse', 'geole', 'tombes', 'vide'])
    'assets/data/locations/$id/combat.png',
]);

final _score = RunScore(const [
  ScoreLine(source: ScoreSource.finalBoss, count: 1, points: 1001),
  ScoreLine(source: ScoreSource.loop, count: 3, points: 333),
  ScoreLine(source: ScoreSource.enemy, count: 7, points: 5),
]);

void main() {
  group('Les lieux du livre', () {
    List<String> visited(List<String> order, EncounterRulesData? rules) => [
          for (final location in ScoreBookRules.visitedLocations(
            order,
            rules: rules,
            locations: _locations,
          ))
            location.id,
        ];

    test('ceux de la dernière boucle, dans son ordre, puis la finale', () {
      expect(
        visited(['braises', 'bois', 'fosse', 'tombes', 'geole'], _rules()),
        ['braises', 'bois', 'fosse', 'tombes', 'geole', 'vide'],
      );
    });

    test('un jeu sans finale ne montre que la boucle, sans règles rien', () {
      expect(visited(['bois', 'fosse'], _rules(hasFinale: false)),
          ['bois', 'fosse']);
      expect(visited(['bois'], null), isEmpty);
    });
  });

  test('La durée se lit en heures et minutes entières, au-delà d\'un jour', () {
    ({int hours, int minutes}) read(Duration time) =>
        ScoreBookRules.hoursAndMinutes(time);

    expect(read(const Duration(minutes: 59, seconds: 59)),
        (hours: 0, minutes: 59));
    expect(read(const Duration(hours: 1, minutes: 4)), (hours: 1, minutes: 4));
    expect(read(const Duration(days: 1, hours: 2, minutes: 30)),
        (hours: 26, minutes: 30));
  });

  group('Le déroulé', () {
    test('commence livre fermé et score nul', () {
      const moment = ScoreBookMoment(0);

      expect(moment.coverOpening, 0);
      expect(moment.totalOf(_score), 0);
    });

    test('finit livre ouvert, au score exact', () {
      final moment =
          ScoreBookMoment(ScoreBookMoment.endOf(_score.lines.length));

      expect(moment.coverOpening, 1);
      expect(moment.totalOf(_score), _score.total);
    });

    test('à tout instant, le score est la somme des lignes, sans reculer', () {
      final end = ScoreBookMoment.endOf(_score.lines.length);
      var last = 0;
      for (var t = 0.0; t <= end; t += 0.05) {
        final moment = ScoreBookMoment(t);
        final shown = [
          for (var i = 0; i < _score.lines.length; i++)
            moment.pointsOf(_score, i),
        ];

        expect(moment.totalOf(_score), shown.fold(0, (a, b) => a + b));
        expect(moment.totalOf(_score), greaterThanOrEqualTo(last));
        last = moment.totalOf(_score);
      }
    });
  });
}
