import 'package:meta/meta.dart';

/// Les critères de difficulté que le journal de run sait juger.
enum Criterion {
  killDeathRatio('kill_death_ratio'),
  combatTurns('combat_turns'),
  neverActed('never_acted'),
  wear('wear'),
  armorAbsorbed('armor_absorbed'),
  powerRatio('power_ratio'),
  economy('economy');

  const Criterion(this.key);

  final String key;
}

/// Le jugement d'une valeur mesurée face à sa cible.
enum Verdict {
  inTarget('in'),
  edge('edge'),
  outOfTarget('out');

  const Verdict(this.key);

  final String key;
}

/// Une plage cible. Une borne absente ne borne pas de ce côté.
@immutable
class TargetRange {
  const TargetRange({this.min, this.max});

  final double? min;
  final double? max;

  Map<String, Object?> toJson() => {
        if (min != null) 'min': min,
        if (max != null) 'max': max,
      };
}

/// Les cellules d'un critère (`all`, un nom de `MapNodeType` ou `last`) et la
/// marge qui sépare « à la limite » de « hors cible ».
@immutable
class _CriterionTargets {
  const _CriterionTargets(this.cells, this.margin);

  final Map<String, TargetRange> cells;
  final double margin;
}

/// Les cibles de difficulté lues dans `tool/run_journal/difficulty_targets.json`.
///
/// `acts` remplace l'entrée **entière** d'un critère pour un acte donné : une
/// cellule absente de la surcharge n'a donc plus de cible à cet acte.
@immutable
class DifficultyTargets {
  const DifficultyTargets._(this._criteria, this._acts);

  factory DifficultyTargets.fromJson(Map<String, Object?> json) {
    final criteria = _parseCriteria(json['criteria'], 'criteria');
    final acts = <int, Map<Criterion, _CriterionTargets>>{};
    final rawActs = json['acts'];
    if (rawActs is Map) {
      for (final entry in rawActs.entries) {
        final act = int.tryParse('${entry.key}');
        if (act == null) {
          throw FormatException('acte illisible : ${entry.key}');
        }
        acts[act] = _parseCriteria(entry.value, 'acts.${entry.key}');
      }
    }
    return DifficultyTargets._(criteria, acts);
  }

  final Map<Criterion, _CriterionTargets> _criteria;
  final Map<int, Map<Criterion, _CriterionTargets>> _acts;

  static Map<Criterion, _CriterionTargets> _parseCriteria(
    Object? raw,
    String where,
  ) {
    if (raw is! Map) {
      throw FormatException('$where : un objet est attendu');
    }
    final result = <Criterion, _CriterionTargets>{};
    for (final entry in raw.entries) {
      final key = '${entry.key}';
      final criterion = Criterion.values
          .where((c) => c != Criterion.economy && c.key == key)
          .firstOrNull;
      if (criterion == null) {
        throw FormatException('critere inconnu : $key');
      }
      result[criterion] = _parseEntry(key, entry.value);
    }
    return result;
  }

  static _CriterionTargets _parseEntry(String key, Object? raw) {
    if (raw is! Map) {
      throw FormatException('$key : un objet est attendu');
    }
    final margin = raw['margin'];
    if (margin is! num) {
      throw FormatException('$key : margin absente');
    }
    final cells = <String, TargetRange>{};
    for (final entry in raw.entries) {
      if (entry.key == 'margin') continue;
      final cell = entry.value;
      if (cell is! Map || (cell['min'] == null && cell['max'] == null)) {
        throw FormatException('$key.${entry.key} : ni min ni max');
      }
      cells['${entry.key}'] = TargetRange(
        min: (cell['min'] as num?)?.toDouble(),
        max: (cell['max'] as num?)?.toDouble(),
      );
    }
    return _CriterionTargets(cells, margin.toDouble());
  }

  _CriterionTargets? _entryFor(Criterion c, int act) =>
      (_acts[act] ?? const {}).containsKey(c) ? _acts[act]![c] : _criteria[c];

  /// La plage de la cellule [cell] pour l'acte [act], ou `null` si aucune
  /// cible n'est posée (l'économie n'en a jamais).
  TargetRange? rangeFor(Criterion c, String cell, {required int act}) =>
      _entryFor(c, act)?.cells[cell];

  /// Le verdict de [value], ou `null` si la valeur ou la plage manque.
  Verdict? verdict(
    Criterion c,
    String cell,
    double? value, {
    required int act,
  }) {
    final entry = _entryFor(c, act);
    final range = entry?.cells[cell];
    if (entry == null || range == null || value == null) return null;
    final min = range.min;
    final max = range.max;
    final below = min != null && value < min ? min - value : 0.0;
    final above = max != null && value > max ? value - max : 0.0;
    final excess = below > above ? below : above;
    if (excess == 0) return Verdict.inTarget;
    return excess <= entry.margin + 1e-9 ?Verdict.edge : Verdict.outOfTarget;
  }
}
