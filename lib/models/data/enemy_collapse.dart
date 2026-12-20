import 'bilingual_pair.dart';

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

  /// Le cri du moment où elle se brise, dans les deux langues.
  final String brokenFr;
  final String brokenEn;

  const CollapsePiece({
    required this.enemyId,
    this.brokenShare,
    this.armor,
    this.brokenAttack,
    required this.brokenFr,
    required this.brokenEn,
  });

  static const _costKeys = ['brokenShare', 'armor', 'brokenAttack'];
  static const _keys = ['enemyId', ..._costKeys, 'broken_fr', 'broken_en'];

  String brokenOf(String locale) => locale == 'fr' ? brokenFr : brokenEn;

  /// Refuse, en nommant la clé : une clé inconnue, un `enemyId` absent ou vide,
  /// une pièce sans aucun coût, une part hors de 1 à 100, une Armure sous 1,
  /// un cri `broken` absent.
  factory CollapsePiece.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une pièce — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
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
    final (brokenFr, brokenEn) = bilingualPair(json, 'broken');
    return CollapsePiece(
      enemyId: enemyId,
      brokenShare: json['brokenShare'] as int?,
      armor: json['armor'] as int?,
      brokenAttack: json['brokenAttack'] as int?,
      brokenFr: brokenFr,
      brokenEn: brokenEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'enemyId': enemyId,
        'brokenShare': ?brokenShare,
        'armor': ?armor,
        'brokenAttack': ?brokenAttack,
        'broken_fr': brokenFr,
        'broken_en': brokenEn,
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

  /// Le cri de son relèvement et celui de sa défaite, dans les deux langues.
  final String riseFr;
  final String riseEn;
  final String defeatFr;
  final String defeatEn;

  const EnemyCollapse({
    required this.afterTurns,
    required this.share,
    required this.pieces,
    required this.riseFr,
    required this.riseEn,
    required this.defeatFr,
    required this.defeatEn,
  });

  static const _keys = [
    'afterTurns',
    'share',
    'pieces',
    'rise_fr',
    'rise_en',
    'defeat_fr',
    'defeat_en',
  ];

  String riseOf(String locale) => locale == 'fr' ? riseFr : riseEn;
  String defeatOf(String locale) => locale == 'fr' ? defeatFr : defeatEn;

  /// Lit `{afterTurns, share, pieces: [{enemyId, …}], rise_fr, …}`. Refuse toute
  /// autre clé, un `afterTurns` sous 1, une `share` hors de 1 à 100, des
  /// `pieces` absentes ou vides, une pièce fautive, nommée `pieces[i]`, deux
  /// pièces de la même espèce, et un cri `rise` ou `defeat` absent. L'espèce
  /// elle-même se juge au registre (`resolveSummons`).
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
    final (riseFr, riseEn) = bilingualPair(json, 'rise');
    final (defeatFr, defeatEn) = bilingualPair(json, 'defeat');
    return EnemyCollapse(
      afterTurns: afterTurns,
      share: share,
      pieces: List.unmodifiable(pieces),
      riseFr: riseFr,
      riseEn: riseEn,
      defeatFr: defeatFr,
      defeatEn: defeatEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'afterTurns': afterTurns,
        'share': share,
        'pieces': [for (final piece in pieces) piece.toJson()],
        'rise_fr': riseFr,
        'rise_en': riseEn,
        'defeat_fr': defeatFr,
        'defeat_en': defeatEn,
      };
}
