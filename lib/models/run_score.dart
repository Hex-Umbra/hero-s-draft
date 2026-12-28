import 'package:meta/meta.dart';

/// Ce qui rapporte des points (biomes, vague 6, M123), dans l'ordre des lignes
/// du score. [loop] : une boucle accomplie après la première.
enum ScoreSource { finalBoss, loop, boss, elite, enemy }

/// Une ligne du score : [count] fois [points].
@immutable
class ScoreLine {
  final ScoreSource source;
  final int count;
  final int points;

  const ScoreLine({
    required this.source,
    required this.count,
    required this.points,
  });

  int get total => count * points;
}

/// Le score d'une run gagnée, une ligne par [ScoreSource], même à zéro.
@immutable
class RunScore {
  final List<ScoreLine> lines;

  RunScore(List<ScoreLine> lines) : lines = List.unmodifiable(lines);

  int get total => lines.fold(0, (sum, line) => sum + line.total);

  Map<String, dynamic> toJson() => {
        'total': total,
        'lines': [
          for (final line in lines)
            {
              'source': line.source.name,
              'count': line.count,
              'points': line.points,
            },
        ],
      };
}
