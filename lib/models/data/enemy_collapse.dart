/// Une pièce d'un ennemi tombé (biomes, vague 2, C1, C19) : l'espèce qui la
/// joue, et ce que la briser coûte à l'ennemi relevé. Une pièce en écrit au
/// moins un : [brokenShare], [armor] ou [brokenAttack].
class CollapsePiece {
  /// L'espèce de la pièce, un ennemi `summonedOnly` sans intention.
  final String enemyId;

  /// La part de ses PV max, en %, où l'ennemi se relève si la pièce est brisée,
  /// au lieu de [EnemyCollapse.share].
  final int? brokenShare;

  /// L'Armure, à l'acte 1, dont la pièce encore entière couvre l'ennemi relevé ;
  /// brisée, il n'en a plus.
  final int? armor;

  /// La part de ses coups, en %, que garde l'ennemi relevé si la pièce est
  /// brisée.
  final int? brokenAttack;

  const CollapsePiece({
    required this.enemyId,
    this.brokenShare,
    this.armor,
    this.brokenAttack,
  });

  static const _costKeys = ['brokenShare', 'armor', 'brokenAttack'];

  /// Refuse, en nommant la clé : une clé inconnue, un `enemyId` absent ou vide,
  /// une pièce sans aucun coût, une part hors de 1 à 100, une Armure sous 1.
  factory CollapsePiece.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (key != 'enemyId' && !_costKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une pièce — admises : `enemyId`, '
          '${_costKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final enemyId = json['enemyId'];
    if (enemyId is! String || enemyId.isEmpty) {
      throw FormatException(
        "`enemyId` est exigé, l'espèce de la pièce — reçu `$enemyId`",
      );
    }
    if (!_costKeys.any(json.containsKey)) {
      throw FormatException(
        'ce que la briser coûte est exigé : '
        '${_costKeys.map((k) => '`$k`').join(', ')}, un au moins',
      );
    }
    for (final key in _costKeys) {
      if (!json.containsKey(key)) continue;
      final value = json[key];
      final isShare = key != 'armor';
      if (value is! int || value < 1 || (isShare && value > 100)) {
        throw FormatException(
          '`$key` est ${isShare ? 'une part, de 1 à 100' : 'un entier, au '
              'moins 1'} — reçu `$value`',
        );
      }
    }
    return CollapsePiece(
      enemyId: enemyId,
      brokenShare: json['brokenShare'] as int?,
      armor: json['armor'] as int?,
      brokenAttack: json['brokenAttack'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'enemyId': enemyId,
        'brokenShare': ?brokenShare,
        'armor': ?armor,
        'brokenAttack': ?brokenAttack,
      };

  /// [armor] à l'acte de [hpCoefficient], la courbe de PV de l'ennemi tombé
  /// (C3) : arrondie, au moins 1 ; 0 pour une pièce sans Armure.
  int armorAt(double hpCoefficient) {
    final armor = this.armor;
    if (armor == null) return 0;
    final scaled = (armor * hpCoefficient).round();
    return scaled < 1 ? 1 : scaled;
  }
}

/// La chute d'un ennemi en pièces (biomes, vague 2, C1, C18 à C22), le bloc
/// `collapse` de son fichier : à 0 PV la première fois, il laisse la place à
/// [pieces] et se relève au bout de [afterTurns] tours si elles ne sont pas
/// toutes brisées. Les PV d'une pièce sont ceux de son espèce.
class EnemyCollapse {
  /// Les tours entiers du héros entre la chute et le relèvement, celui de la
  /// chute non compté (M46) ; au moins 1.
  final int afterTurns;

  /// La part de ses PV max, en %, où il se relève.
  final int share;

  /// Ses pièces, dans l'ordre du plateau, d'espèces distinctes.
  final List<CollapsePiece> pieces;

  const EnemyCollapse({
    required this.afterTurns,
    required this.share,
    required this.pieces,
  });

  static const _keys = ['afterTurns', 'share', 'pieces'];

  /// Lit `{afterTurns, share, pieces: [{enemyId, …}]}`. Refuse toute autre clé,
  /// un `afterTurns` sous 1, une `share` hors de 1 à 100, des `pieces` absentes
  /// ou vides, une pièce fautive, nommée `pieces[i]`, et deux pièces de la même
  /// espèce. L'espèce elle-même se juge au registre (`resolveSummons`).
  factory EnemyCollapse.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un objet est exigé');
    }
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur `collapse` — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final afterTurns = json['afterTurns'];
    if (afterTurns is! int || afterTurns < 1) {
      throw FormatException(
        '`afterTurns` est un entier, au moins 1 — reçu `$afterTurns`',
      );
    }
    final share = json['share'];
    if (share is! int || share < 1 || share > 100) {
      throw FormatException(
        '`share` est une part des PV max, de 1 à 100 — reçu `$share`',
      );
    }
    final raw = json['pieces'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`pieces` est une liste, non vide');
    }
    final pieces = <CollapsePiece>[];
    for (final (i, entry) in raw.indexed) {
      if (entry is! Map<String, dynamic>) {
        throw FormatException('`pieces[$i]` : une pièce est un objet');
      }
      try {
        final piece = CollapsePiece.fromJson(entry);
        if (pieces.any((other) => other.enemyId == piece.enemyId)) {
          throw FormatException('deux pièces `${piece.enemyId}`');
        }
        pieces.add(piece);
      } on FormatException catch (e) {
        throw FormatException('`pieces[$i]` : ${e.message}');
      }
    }
    return EnemyCollapse(
      afterTurns: afterTurns,
      share: share,
      pieces: List.unmodifiable(pieces),
    );
  }

  Map<String, dynamic> toJson() => {
        'afterTurns': afterTurns,
        'share': share,
        'pieces': [for (final piece in pieces) piece.toJson()],
      };
}
