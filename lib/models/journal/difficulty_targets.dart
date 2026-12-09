import 'package:meta/meta.dart';

/// Les critères de difficulté que le journal de run sait juger.
enum Criterion {
  killDeathRatio('kill_death_ratio'),
  combatTurns('combat_turns'),
  neverActed('never_acted'),
  wear('wear'),
  peak('peak'),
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
  outOfTarget('out'),

  /// Hors plage sur une cellule marquée `alert` : orange, jamais « hors
  /// cible » (spec P-05 vague 7, A30).
  alert('alert');

  const Verdict(this.key);

  final String key;
}

/// Une plage cible. Une borne absente ne borne pas de ce côté ; [alert] fait
/// d'un écart un verdict « alerte » plutôt que « à la limite » ou « hors
/// cible ».
@immutable
class TargetRange {
  const TargetRange({this.min, this.max, this.alert = false});

  final double? min;
  final double? max;
  final bool alert;

  Map<String, Object?> toJson() => {
        if (min != null) 'min': min,
        if (max != null) 'max': max,
        if (alert) 'alert': true,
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

/// Un étage de cibles : les critères de base et, par acte, ce qui les
/// remplace.
@immutable
class _Level {
  const _Level(this.criteria, this.acts);

  final Map<Criterion, _CriterionTargets> criteria;
  final Map<int, Map<Criterion, _CriterionTargets>> acts;

  /// L'entrée de [c] à l'acte [act] : la surcharge d'acte, qui remplace
  /// l'entrée entière, sinon la base ; `null` si l'étage n'en dit rien.
  _CriterionTargets? entryFor(Criterion c, int act) {
    final override = acts[act];
    if (override != null && override.containsKey(c)) return override[c];
    return criteria[c];
  }

  bool holds(Criterion c, int act) =>
      (acts[act]?.containsKey(c) ?? false) || criteria.containsKey(c);
}

/// Les cibles de difficulté lues dans `tool/run_journal/difficulty_targets.json`.
///
/// `acts` remplace l'entrée **entière** d'un critère pour un acte donné : une
/// cellule absente de la surcharge n'a donc plus de cible à cet acte.
/// `classes` pose, pour une classe de héros, les mêmes deux blocs ; une cible
/// se cherche dans la classe et l'acte, puis la classe, puis l'acte, puis la
/// base (spec P-05 vague 7, A31).
@immutable
class DifficultyTargets {
  const DifficultyTargets._(this._base, this._classes);

  factory DifficultyTargets.fromJson(Map<String, Object?> json) {
    final classes = <String, _Level>{};
    final rawClasses = json['classes'];
    if (rawClasses is Map) {
      for (final entry in rawClasses.entries) {
        final where = 'classes.${entry.key}';
        final value = entry.value;
        if (value is! Map) throw FormatException('$where : un objet est attendu');
        classes['${entry.key}'] = _parseLevel(
          value.cast<String, Object?>(),
          where,
          required: false,
        );
      }
    }
    return DifficultyTargets._(_parseLevel(json, '', required: true), classes);
  }

  final _Level _base;
  final Map<String, _Level> _classes;

  static _Level _parseLevel(
    Map<String, Object?> json,
    String where, {
    required bool required,
  }) {
    final prefix = where.isEmpty ? '' : '$where.';
    final admitted = [
      'criteria',
      'acts',
      if (required) 'classes',
    ];
    for (final key in json.keys) {
      if (!admitted.contains(key)) {
        throw FormatException(
          '$prefix$key : clé inconnue ; admises : ${admitted.join(', ')}',
        );
      }
    }
    final rawCriteria = json['criteria'];
    final criteria = rawCriteria == null && !required
        ? <Criterion, _CriterionTargets>{}
        : _parseCriteria(rawCriteria, '${prefix}criteria');
    final acts = <int, Map<Criterion, _CriterionTargets>>{};
    final rawActs = json['acts'];
    if (rawActs is Map) {
      for (final entry in rawActs.entries) {
        final act = int.tryParse('${entry.key}');
        if (act == null) {
          throw FormatException('acte illisible : ${entry.key}');
        }
        acts[act] = _parseCriteria(entry.value, '${prefix}acts.${entry.key}');
      }
    }
    return _Level(criteria, acts);
  }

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
        alert: cell['alert'] == true,
      );
    }
    return _CriterionTargets(cells, margin.toDouble());
  }

  /// L'entrée de [c] pour [act] et [heroClass], dans l'ordre de A31 : la
  /// classe et l'acte, la classe, l'acte, la base.
  _CriterionTargets? _entryFor(Criterion c, int act, String? heroClass) {
    final own = heroClass == null ? null : _classes[heroClass];
    if (own != null && own.holds(c, act)) return own.entryFor(c, act);
    return _base.entryFor(c, act);
  }

  /// La plage de la cellule [cell] pour l'acte [act] (et la classe
  /// [heroClass], si elle en pose), ou `null` si aucune cible n'est posée
  /// (l'économie n'en a jamais).
  TargetRange? rangeFor(
    Criterion c,
    String cell, {
    required int act,
    String? heroClass,
  }) =>
      _entryFor(c, act, heroClass)?.cells[cell];

  /// Le verdict de [value], ou `null` si la valeur ou la plage manque.
  Verdict? verdict(
    Criterion c,
    String cell,
    double? value, {
    required int act,
    String? heroClass,
  }) {
    final entry = _entryFor(c, act, heroClass);
    final range = entry?.cells[cell];
    if (entry == null || range == null || value == null) return null;
    final min = range.min;
    final max = range.max;
    final below = min != null && value < min ? min - value : 0.0;
    final above = max != null && value > max ? value - max : 0.0;
    final excess = below > above ? below : above;
    if (excess == 0) return Verdict.inTarget;
    if (range.alert) return Verdict.alert;
    return excess <= entry.margin + 1e-9 ? Verdict.edge : Verdict.outOfTarget;
  }
}
