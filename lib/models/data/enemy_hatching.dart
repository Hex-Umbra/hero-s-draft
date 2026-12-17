import 'enemy_values.dart';

/// L'éclosion d'un ennemi (bestiaire, vague 10, A11, A14) : la dernière entrée
/// de ses `phases`, qui tombe au bout d'un nombre de tours et non sous un seuil
/// de PV, et le change en un autre ennemi. Elle n'a ni intentions, ni sprite,
/// ni textes : ce sont ceux de l'espèce neuve.
class EnemyHatching {
  /// Les tours que l'ennemi joue avant d'éclore, au moins 1.
  final int afterTurns;

  /// L'espèce qu'il devient, et ses valeurs à l'acte 1.
  final EnemyValues values;

  /// La part de ces valeurs, en %, par phase quittée : la racine d'abord, puis
  /// chaque phase sous un seuil. `EnemyData.fromJson` en vérifie le compte.
  final List<int> shares;

  const EnemyHatching({
    required this.afterTurns,
    required this.values,
    required this.shares,
  });

  static const List<String> _admittedKeys = ['afterTurns', 'becomes'];

  /// Lit `{afterTurns, becomes: {enemyId, maxHp, attack, shares}}`. Refuse
  /// toute autre clé, un `afterTurns` qui n'est pas un entier d'au moins 1, un
  /// `becomes` absent ou fautif, et des `shares` qui ne sont pas une liste non
  /// vide d'entiers de 1 à 100.
  factory EnemyHatching.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une phase `afterTurns` — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final afterTurns = json['afterTurns'];
    if (afterTurns is! int || afterTurns < 1) {
      throw FormatException(
        '`afterTurns` est un entier, au moins 1 — reçu `$afterTurns`',
      );
    }
    final becomes = json['becomes'];
    if (becomes is! Map<String, dynamic>) {
      throw const FormatException(
        '`becomes` est exigé sur une phase `afterTurns`, un objet',
      );
    }
    final shares = becomes['shares'];
    if (shares is! List ||
        shares.isEmpty ||
        shares.any((share) => share is! int || share < 1 || share > 100)) {
      throw const FormatException(
        '`becomes` : `shares` est une liste non vide de parts, des entiers de '
        '1 à 100',
      );
    }
    final EnemyValues values;
    try {
      values = EnemyValues.fromJson({...becomes}..remove('shares'));
    } on FormatException catch (e) {
      throw FormatException('`becomes` : ${e.message}');
    }
    return EnemyHatching(
      afterTurns: afterTurns,
      values: values,
      shares: shares.cast<int>(),
    );
  }
}
