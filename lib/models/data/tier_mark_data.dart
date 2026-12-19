import 'dart:math';

/// Les marques de tier : l'écusson et les gemmes de chaque tier, exportés de
/// `art_src/cadres/tier_<n>.aseprite` vers `assets/data/tier_marks/tier_<n>.png`
/// (spec P-05, mise en scène, §4.2), lus dans le manifeste d'assets sans aucun
/// JSON. Les fautes de lecture sont conservées dans [faults], que
/// `loadGameDataRegistry` remonte avec celles des entités ; un catalogue vide
/// (registre fait à la main) n'en a aucune : seul un ennemi demande une marque.
class TierMarkCatalog {
  final List<String> faults;
  final Map<int, String> _marks;

  const TierMarkCatalog.empty()
      : faults = const [],
        _marks = const {};

  const TierMarkCatalog._(this._marks, this.faults);

  static const String _root = 'assets/data/tier_marks';
  static final RegExp _namePattern = RegExp(r'^tier_([1-9][0-9]*)\.png$');

  factory TierMarkCatalog.fromAssetKeys(Iterable<String> keys) {
    final faults = <String>[];
    final marks = <int, String>{};
    for (final key in keys) {
      if (!key.startsWith('$_root/')) continue;
      final file = key.substring(_root.length + 1);
      if (!file.endsWith('.png')) {
        faults.add('$key : une marque de tier est un .png en minuscules');
        continue;
      }
      final match = _namePattern.firstMatch(file);
      if (match == null) {
        faults.add('$key : nom de fichier inconnu, attendu tier_<n>.png');
        continue;
      }
      marks[int.parse(match[1]!)] = key;
    }
    return TierMarkCatalog._(Map.unmodifiable(marks), List.unmodifiable(faults));
  }

  /// Le chemin complet de la marque du [tier], ou `null` quand il n'en porte
  /// pas (A31).
  String? markFor(int tier) => _marks[tier];

  /// Le chemin de la marque que montre un ennemi du tier naturel [tier] monté de
  /// [climbed] tiers (biomes, M33, M35) : celle de leur somme, la plus haute du
  /// catalogue au-delà ; `null` si elle manque.
  String? shownFor(int tier, {required int climbed}) =>
      markFor(min(tier + climbed, _marks.keys.fold(0, max)));

  /// Les chemins des marques, que le préchargement lit.
  Iterable<String> get paths => _marks.values;
}
