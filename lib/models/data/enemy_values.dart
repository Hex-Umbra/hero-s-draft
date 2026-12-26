import 'enemy_data.dart';

/// Un ennemi du jeu et ses valeurs propres (bestiaire, vague 10, A8, B308) :
/// ses PV et son coup à l'acte 1, que l'ennemi invoqué ou éclos prend au lieu
/// de ceux de son fichier. Charge, Poison, critique et traits restent ceux de
/// l'espèce. L'instance les porte (`EnemyInstance.ownAttack`, ses PV), jamais
/// la donnée, que le debug réécrit.
class EnemyValues {
  /// L'espèce, un ennemi de `assets/data/enemies/`.
  final String enemyId;

  /// Ses PV à l'acte 1.
  final int maxHp;

  /// La valeur de son coup à l'acte 1 : elle remplace `baseDamage` et la
  /// valeur de chaque `damage` de l'espèce.
  final int attack;

  const EnemyValues({
    required this.enemyId,
    required this.maxHp,
    required this.attack,
  })  : assert(maxHp >= 1),
        assert(attack >= 1);

  static const _keys = ['enemyId', 'maxHp', 'attack'];

  /// Lit `{enemyId, maxHp, attack}`. Refuse, en nommant la clé : une clé
  /// inconnue ou absente, un `enemyId` vide, une valeur qui n'est pas un
  /// entier d'au moins 1.
  factory EnemyValues.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'valeurs propres : cle "$key" refusee ; admises : ${_keys.join(', ')}',
        );
      }
    }
    final enemyId = json['enemyId'];
    if (enemyId is! String || enemyId.isEmpty) {
      throw FormatException(
        'valeurs propres : "enemyId" porte "$enemyId" ; un id d ennemi est '
        'exige',
      );
    }
    return EnemyValues(
      enemyId: enemyId,
      maxHp: _positiveInt(json['maxHp'], 'maxHp'),
      attack: _positiveInt(json['attack'], 'attack'),
    );
  }

  Map<String, dynamic> toJson() =>
      {'enemyId': enemyId, 'maxHp': maxHp, 'attack': attack};

  /// Ses PV à l'acte de [hpCoefficient] : la valeur de l'acte 1 fois la part
  /// [share] fois le coefficient, arrondie une seule fois, au moins 1.
  int hpAt(double share, double hpCoefficient) =>
      _once(maxHp, share, hpCoefficient);

  /// Son coup à l'acte de [attackCoefficient] : la valeur de l'acte 1 fois la
  /// part [share] fois le coefficient, arrondie une seule fois, au moins 1.
  int attackAt(double share, double attackCoefficient) =>
      _once(attack, share, attackCoefficient);

  static int _once(int value, double share, double coefficient) {
    final scaled = (value * share * coefficient).round();
    return scaled < 1 ? 1 : scaled;
  }

  /// Refuse [species] quand ces valeurs ne sont pas les siennes, ou quand ses
  /// coups, toutes phases comprises, n'ont pas tous la même valeur : un seul
  /// `attack` ne saurait les remplacer. Refuse aussi une espèce à `share`
  /// (biomes, vague 5, V3) : ces valeurs sont déjà arrondies.
  void checkSpecies(EnemyData species) {
    if (species.id != enemyId) {
      throw FormatException(
        'valeurs propres : celles de `$enemyId` ne vont pas a `${species.id}`',
      );
    }
    if ([species.share, ...species.phases.map((phase) => phase.share)]
        .any((share) => share != 100)) {
      throw FormatException(
        '`${species.id}` : `share` ne va pas avec des valeurs propres, deja '
        'arrondies',
      );
    }
    final hits = {
      for (final intent in species.allIntents)
        for (final effect in intent.effects)
          if (effect.effect.type == 'damage') effect.effect.value,
    };
    if (hits.length > 1) {
      throw FormatException(
        '`${species.id}` : des coups de valeurs differentes (${hits.join(', ')})'
        ' ; `attack` n en remplace qu une',
      );
    }
  }

  static int _positiveInt(Object? value, String name) {
    if (value is! int || value < 1) {
      throw FormatException(
        'valeurs propres : "$name" porte "$value" ; un entier d au moins 1 '
        'est exige',
      );
    }
    return value;
  }
}
