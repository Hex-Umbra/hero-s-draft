/// L'allure d'un ennemi (biomes, vague 5, V22) : son corps, son ombre, sa tête
/// de carte, et la place de son tourbillon. Un ennemi en a une seule, ou une par
/// classe de héros, le bloc `byHeroClass` de son fichier.
class EnemyLook {
  final String spritePath;
  final String shadowPath;

  /// Sa tête sur la carte du monde ; nulle hors d'un boss.
  final String? headPath;

  /// Le centre de son tourbillon, en % de la largeur et de la hauteur du canevas
  /// entier de [spritePath], depuis son coin haut gauche, le corps à l'endroit ;
  /// nul sans tourbillon.
  final ({double x, double y})? vortex;

  const EnemyLook({
    required this.spritePath,
    required this.shadowPath,
    this.headPath,
    this.vortex,
  });

  static const List<String> _admittedKeys = [
    'spritePath',
    'shadowPath',
    'headPath',
    'vortex',
  ];

  /// Les allures de [raw], par classe : un objet non vide, dont chaque faute
  /// remonte nommée `byHeroClass.<classe>`. Les classes du jeu se jugent au
  /// registre (`heroClassLookFaults`).
  static Map<String, EnemyLook> readAll(Object? raw, {required bool isBoss}) {
    if (raw is! Map<String, dynamic> || raw.isEmpty) {
      throw FormatException(
        '`byHeroClass` porte une allure par classe de héros — reçu `$raw`',
      );
    }
    return Map.unmodifiable({
      for (final MapEntry(:key, :value) in raw.entries)
        key: _read(value, '`byHeroClass.$key`', isBoss: isBoss),
    });
  }

  /// Refuse toute autre clé, une image absente ou vide, une tête ailleurs que
  /// sur un boss, et un `vortex` qui n'est pas deux nombres de 0 à 100.
  static EnemyLook _read(Object? raw, String where, {required bool isBoss}) {
    if (raw is! Map<String, dynamic>) {
      throw FormatException('$where est un objet — reçu `$raw`');
    }
    for (final key in raw.keys) {
      if (_admittedKeys.contains(key)) continue;
      throw FormatException(
        '$where : clé `$key` refusée — admises : '
        '${_admittedKeys.map((k) => '`$k`').join(', ')}',
      );
    }
    String image(String key) => switch (raw[key]) {
          final String path when path.isNotEmpty => path,
          final other => throw FormatException(
              '$where : `$key` est exigé, une image — reçu `$other`',
            ),
        };
    if (!isBoss && raw.containsKey('headPath')) {
      throw FormatException('$where : `headPath` n\'a de sens que sur un boss');
    }
    return EnemyLook(
      spritePath: image('spritePath'),
      shadowPath: image('shadowPath'),
      headPath: isBoss ? image('headPath') : null,
      vortex: !raw.containsKey('vortex')
          ? null
          : switch (raw['vortex']) {
              [final num x, final num y]
                  when x >= 0 && x <= 100 && y >= 0 && y <= 100 =>
                (x: x.toDouble(), y: y.toDouble()),
              final other => throw FormatException(
                  '$where : `vortex` est la place du tourbillon, [x, y], en % du '
                  'canevas — reçu `$other`',
                ),
            },
    );
  }

  Map<String, dynamic> toJson() => {
        'spritePath': spritePath,
        'shadowPath': shadowPath,
        'headPath': ?headPath,
        if (vortex case (:final x, :final y)) 'vortex': [x, y],
      };
}
