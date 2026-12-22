/// Où regarde un sprite tel qu'il est dessiné (biomes, vague 3, M63) : la clé
/// `facing` d'un ennemi, ou d'une phase qui a son sprite.
enum SpriteFacing {
  left,
  right,
  front;

  /// Le sens que [json] écrit ; de face sans la clé. Refuse tout autre mot.
  static SpriteFacing read(Map<String, dynamic> json) {
    if (!json.containsKey('facing')) return front;
    final raw = json['facing'];
    return values.where((facing) => facing.name == raw).firstOrNull ??
        (throw FormatException(
          '`facing` dit où regarde le sprite — admis : '
          '${values.map((facing) => '`${facing.name}`').join(', ')} — reçu '
          '`$raw`',
        ));
  }
}
