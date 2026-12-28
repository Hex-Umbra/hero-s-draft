/// Des ennemis tirés au sort qu'un ennemi fait venir, la clé `call` d'une phase
/// ou de la racine (biomes, vague 6, W18) : `CallRules` les tire, le contrôleur
/// de combat les fait entrer.
class EnemyCall {
  /// Leur tier naturel, sous lequel ils se battent.
  final int tier;

  /// Combien il en vient, chacun d'un lieu différent.
  final int count;

  /// La part de leurs PV et de leurs coups, en %.
  final int share;

  const EnemyCall({required this.tier, required this.count, required this.share});

  static const List<String> _keys = ['tier', 'count', 'share'];

  /// L'appel de [json] ; nul sans la clé `call`. Refuse autre chose qu'un objet
  /// aux trois clés de [_keys], des entiers d'au moins 1.
  static EnemyCall? read(Map<String, dynamic> json) {
    if (!json.containsKey('call')) return null;
    final raw = json['call'];
    if (raw is! Map<String, dynamic> ||
        raw.keys.any((key) => !_keys.contains(key)) ||
        _keys.any((key) => raw[key] is! int || (raw[key] as int) < 1)) {
      throw FormatException(
        '`call` est un objet aux trois clés '
        '${_keys.map((key) => '`$key`').join(', ')}, des entiers au moins 1 — '
        'reçu `$raw`',
      );
    }
    return EnemyCall(
      tier: raw['tier'] as int,
      count: raw['count'] as int,
      share: raw['share'] as int,
    );
  }

  Map<String, dynamic> toJson() =>
      {'tier': tier, 'count': count, 'share': share};
}
