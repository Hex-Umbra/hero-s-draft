import '../../models/data/encounter_rules_data.dart';
import '../../models/data/location_data.dart';
import '../../models/run_score.dart';
import 'biome_rules.dart';

/// Les calculs du livre des scores (biomes, vague 6, W37).
abstract final class ScoreBookRules {
  /// Les lieux de la dernière boucle, [order], dans l'ordre où la run les a
  /// visités, puis celui de la finale (W7). Vide sans règles de rencontre.
  static List<LocationAssets> visitedLocations(
    List<String> order, {
    required EncounterRulesData? rules,
    required LocationCatalog locations,
  }) {
    if (rules == null) return const [];
    return [
      for (final biome in order)
        ?BiomeRules.locationOf(biome, loop: rules.loop, locations: locations),
      ?finaleLocation(rules: rules, locations: locations),
    ];
  }

  /// Le lieu de la finale ; nul si le jeu n'en a pas.
  static LocationAssets? finaleLocation({
    required EncounterRulesData? rules,
    required LocationCatalog locations,
  }) =>
      locations.locations
          .where((location) => location.id == rules?.finale?.location)
          .firstOrNull;

  /// Les heures et les minutes entières de [playTime].
  static ({int hours, int minutes}) hoursAndMinutes(Duration playTime) => (
        hours: playTime.inHours,
        minutes: playTime.inMinutes.remainder(Duration.minutesPerHour),
      );
}

/// Le déroulé du livre, [seconds] après l'arrivée sur l'écran : la couverture
/// tourne, puis chaque ligne du score s'écrit en montant jusqu'à son total, et
/// le score monte avec elles.
class ScoreBookMoment {
  final double seconds;

  const ScoreBookMoment(this.seconds);

  static const double _coverStart = 0.45;
  static const double _coverDuration = 1.1;
  static const double _linesStart = 1.75;
  static const double _lineStep = 0.55;
  static const double _lineDuration = 0.45;

  /// La fin du déroulé pour [lines] lignes : tout est écrit.
  static double endOf(int lines) =>
      _linesStart + (lines - 1) * _lineStep + _lineDuration;

  /// L'ouverture de la couverture, de 0, fermée, à 1, ouverte.
  double get coverOpening {
    final share = ((seconds - _coverStart) / _coverDuration).clamp(0.0, 1.0);
    return share * share * (3 - 2 * share);
  }

  /// La part écrite de la ligne de rang [index], de 0 à 1.
  double lineShare(int index) =>
      ((seconds - _linesStart - index * _lineStep) / _lineDuration)
          .clamp(0.0, 1.0);

  /// Les points que montre la ligne de rang [index] de [score].
  int pointsOf(RunScore score, int index) =>
      (score.lines[index].total * lineShare(index)).round();

  /// Le score que montre la page : la somme de ce que montrent ses lignes.
  int totalOf(RunScore score) => [
        for (var i = 0; i < score.lines.length; i++) pointsOf(score, i),
      ].fold(0, (sum, points) => sum + points);
}
