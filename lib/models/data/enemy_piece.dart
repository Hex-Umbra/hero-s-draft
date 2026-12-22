/// Où se dessine une pièce de décor : sous l'ombre et les halos de la créature,
/// ou sur elle.
enum PieceLayer { behind, front }

/// Ce qu'une pièce attend de l'abri de son porteur (`EnemyInstance.isSheltered`).
enum PieceMoment { sheltered, exposed }

/// Une pièce de décor d'un ennemi (biomes, vague 3, E23, M72) — une cage, un
/// sac, un anneau de puits : une image posée sur l'axe de ses pieds, à la même
/// échelle de pixels, et ce qui la montre. L'ordre du bloc `pieces` de son
/// fichier est celui du dessin, du fond vers l'avant.
class EnemyPiece {
  final String path;
  final PieceLayer layer;

  /// Les phases où elle se montre, 0 pour la racine ; nulles, toutes.
  final List<int>? phases;

  /// Nul, elle se montre à l'abri comme à découvert.
  final PieceMoment? when;

  /// L'or volé qui la montre : [lootFrom] compris, [lootBelow] exclu, nuls sans
  /// borne.
  final int? lootFrom;
  final int? lootBelow;

  /// La hauteur de son sol, en pixels d'art depuis le bas de l'image : il se
  /// pose sur celui de la créature.
  final int ground;

  /// Le sol d'un sprite de combat, que l'image reprend sans la clé `ground`.
  static const int defaultGround = 12;

  const EnemyPiece({
    required this.path,
    required this.layer,
    this.phases,
    this.when,
    this.lootFrom,
    this.lootBelow,
    this.ground = defaultGround,
  });

  /// Vrai si elle suit l'or volé : une pièce du sac.
  bool get readsLoot => lootFrom != null || lootBelow != null;

  /// Vrai si elle se montre un jour dans la phase [phase].
  bool belongsTo(int phase) => phases?.contains(phase) ?? true;

  static const List<String> _admittedKeys = [
    'path',
    'layer',
    'phases',
    'when',
    'loot',
    'ground',
  ];

  /// Refuse toute autre clé, un `path` absent ou vide, un `layer` absent ou
  /// inconnu, des `phases` qui ne sont pas une liste non vide d'indices
  /// distincts, un `when` inconnu, un `loot` fautif (`_readLoot`), un `ground`
  /// qui n'est pas un entier positif ou nul. Ce qui se juge sur l'ennemi — ses
  /// phases, son abri, son sac — l'est par `EnemyData.fromJson`.
  factory EnemyPiece.fromJson(Map<String, dynamic> json) {
    _checkKeys(json, _admittedKeys, 'une pièce');
    final path = json['path'];
    if (path is! String || path.isEmpty) {
      throw const FormatException('`path` est exigé : son image');
    }
    final phases = json['phases'];
    if (json.containsKey('phases') &&
        (phases is! List ||
            phases.isEmpty ||
            phases.any((phase) => phase is! int || phase < 0) ||
            phases.toSet().length != phases.length)) {
      throw FormatException(
        "`phases` est une liste non vide d'indices de phases distincts, 0 pour "
        'la racine — reçu `$phases`',
      );
    }
    final ground = json['ground'] ?? defaultGround;
    if (ground is! int || ground < 0) {
      throw FormatException(
        '`ground` est une hauteur en pixels, au moins 0 — reçu `$ground`',
      );
    }
    final (:from, :below) = _readLoot(json);
    return EnemyPiece(
      path: path,
      layer: _named(PieceLayer.values, json, 'layer'),
      phases: (phases as List?)?.cast<int>(),
      when: json.containsKey('when')
          ? _named(PieceMoment.values, json, 'when')
          : null,
      lootFrom: from,
      lootBelow: below,
      ground: ground,
    );
  }

  /// L'intervalle d'or de [json], sans borne sans la clé `loot`. Refuse un
  /// intervalle qui n'est pas un objet, sans `from` ni `below`, à une borne qui
  /// n'est pas un entier positif ou nul, ou vide.
  static ({int? from, int? below}) _readLoot(Map<String, dynamic> json) {
    if (!json.containsKey('loot')) return (from: null, below: null);
    final raw = json['loot'];
    if (raw is! Map<String, dynamic> || raw.isEmpty) {
      throw FormatException(
        '`loot` porte `from`, `below` ou les deux — reçu `$raw`',
      );
    }
    _checkKeys(raw, const ['from', 'below'], '`loot`');
    if (raw.values.any((bound) => bound is! int || bound < 0)) {
      throw FormatException(
        "les bornes de `loot` sont des pièces d'or, au moins 0 — reçu `$raw`",
      );
    }
    final from = raw['from'] as int?;
    final below = raw['below'] as int?;
    if (below != null && below <= (from ?? 0)) {
      throw FormatException(
        '`loot` est un intervalle vide — reçu `$raw`, `from` compris, `below` '
        'exclu',
      );
    }
    return (from: from, below: below);
  }

  static void _checkKeys(
    Map<String, dynamic> json,
    List<String> admitted,
    String where,
  ) {
    for (final key in json.keys) {
      if (admitted.contains(key)) continue;
      throw FormatException(
        'clé `$key` refusée sur $where — admises : '
        '${admitted.map((k) => '`$k`').join(', ')}',
      );
    }
  }

  static T _named<T extends Enum>(
    List<T> values,
    Map<String, dynamic> json,
    String key,
  ) =>
      values.where((value) => value.name == json[key]).firstOrNull ??
      (throw FormatException(
        '`$key` — admis : ${values.map((v) => '`${v.name}`').join(', ')} — '
        'reçu `${json[key]}`',
      ));

  Map<String, dynamic> toJson() => {
        'path': path,
        'layer': layer.name,
        'phases': ?phases,
        'when': ?when?.name,
        if (readsLoot) 'loot': {'from': ?lootFrom, 'below': ?lootBelow},
        if (ground != defaultGround) 'ground': ground,
      };
}
