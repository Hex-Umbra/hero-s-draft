import 'package:meta/meta.dart';

/// La règle d'un sélecteur de cible (bestiaire, vague 8, A2) ; [key] est son
/// écriture dans un fichier. `random` n'est pas construit.
enum TargetRule {
  /// La plus grande part de PV perdue, au seuil `minLost` s'il est écrit.
  mostWounded('most_wounded'),

  /// Le plus gros coup effectif de la liste courante (valeur × coups).
  strongest('strongest');

  final String key;

  const TargetRule(this.key);

  /// La règle écrite [key] ; nulle si aucune ne l'est.
  static TargetRule? ofKey(Object? key) =>
      values.where((rule) => rule.key == key).firstOrNull;
}

/// La forme d'un sélecteur, la clé `select` d'un effet vers un allié
/// (bestiaire, vague 8, A1, A2) : un modèle neutre, qui classe des candidats
/// — les alliés d'un soutien aujourd'hui. Le classement se lit ailleurs ; ce
/// modèle ne porte que la règle et son seuil.
@immutable
class TargetSelector {
  final TargetRule rule;

  /// Le seuil de [TargetRule.mostWounded], de 1 à 99, en % des PV max perdus
  /// au moins ; nul sans seuil, et toujours sur une autre règle.
  final int? minLost;

  const TargetSelector(this.rule, {this.minLost});

  static const List<String> _admittedKeys = ['rule', 'minLost'];

  /// Refuse, dans l'ordre : un `select` qui n'est pas un objet, une clé hors
  /// de `rule` et `minLost`, `rule` absente ou inconnue, `minLost` qui n'est
  /// pas un entier de 1 à 99, ou écrit sur une autre règle que
  /// `most_wounded`.
  factory TargetSelector.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException(
        '`select` est un objet : `{"rule": …, "minLost": n}`',
      );
    }
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur `select` — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final admitted = TargetRule.values.map((r) => '`${r.key}`').join(', ');
    final rawRule = json['rule'];
    if (rawRule == null) {
      throw FormatException('`select` exige `rule` — admises : $admitted');
    }
    final rule = TargetRule.ofKey(rawRule);
    if (rule == null) {
      throw FormatException('règle `$rawRule` inconnue — admises : $admitted');
    }
    if (!json.containsKey('minLost')) return TargetSelector(rule);
    final minLost = json['minLost'];
    if (minLost is! int || minLost < 1 || minLost > 99) {
      throw FormatException(
        '`minLost` est un entier de 1 à 99, en % des PV max perdus — reçu '
        '`$minLost`',
      );
    }
    if (rule != TargetRule.mostWounded) {
      throw const FormatException(
        '`minLost` ne se lit que sur `most_wounded`',
      );
    }
    return TargetSelector(rule, minLost: minLost);
  }

  Map<String, dynamic> toJson() => {
        'rule': rule.key,
        'minLost': ?minLost,
      };
}
