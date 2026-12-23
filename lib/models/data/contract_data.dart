import 'package:meta/meta.dart';

import 'bilingual_pair.dart';

/// Ce qu'un Contrat donne à qui le signe (biomes, vague 4, F15) : `might`, de la
/// Puissance pour tout le combat ; `mana`, du mana, aussitôt puis à chaque
/// tour ; `hits`, des coups de plus à ceux qui portent `perContract` ; `heal`,
/// un soin, en % des PV max de qui signe.
enum ContractGainKind {
  might,
  mana,
  hits,
  heal;

  /// Ceux que le héros peut gagner.
  static const List<ContractGainKind> ofHero = [might, mana, heal];

  /// Ceux que le porteur peut gagner.
  static const List<ContractGainKind> ofBearer = [might, hits, heal];
}

/// Le gain d'un Contrat, hors de toute échelle.
@immutable
class ContractGain {
  final ContractGainKind kind;
  final int value;

  const ContractGain(this.kind, this.value);

  /// Lit `{type, value}`. Refuse toute autre clé, un type hors de [admitted],
  /// une valeur sous 1 et un soin de plus de 100 %.
  factory ContractGain.fromJson(
    Object? json, {
    required List<ContractGainKind> admitted,
  }) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un gain est un objet, `type` et `value`');
    }
    for (final key in json.keys) {
      if (key != 'type' && key != 'value') {
        throw FormatException(
          'clé `$key` refusée sur un gain — admises : `type`, `value`',
        );
      }
    }
    final type = json['type'];
    final kind = admitted.where((kind) => kind.name == type).firstOrNull;
    if (kind == null) {
      throw FormatException(
        '`type` de gain `$type` — admis : '
        '${admitted.map((kind) => '`${kind.name}`').join(', ')}',
      );
    }
    final value = json['value'];
    if (value is! int || value < 1) {
      throw FormatException('`value` est un entier, au moins 1 — reçu `$value`');
    }
    if (kind == ContractGainKind.heal && value > 100) {
      throw FormatException(
        '`value` est la part des PV max rendue, de 1 à 100 — reçu `$value`',
      );
    }
    return ContractGain(kind, value);
  }

  Map<String, dynamic> toJson() => {'type': kind.name, 'value': value};
}

/// Un Contrat du trait `contracts` (biomes, vague 4, F15) : ce qu'y gagne le
/// héros s'il le signe, ce qu'y gagne le porteur s'il le signe à sa place, et ses
/// trois images sans texte (F28).
@immutable
class ContractData {
  final String id;
  final String nameFr;
  final String nameEn;
  final ContractGain hero;
  final ContractGain bearer;

  /// Le parchemin que le joueur signe.
  final String cardPath;

  /// La feuille suspendue d'un Contrat signé par le héros, puis par le porteur.
  final String heroSheetPath;
  final String bearerSheetPath;

  const ContractData({
    required this.id,
    required this.nameFr,
    required this.nameEn,
    required this.hero,
    required this.bearer,
    required this.cardPath,
    required this.heroSheetPath,
    required this.bearerSheetPath,
  });

  static const _keys = [
    'id',
    'name_fr',
    'name_en',
    'hero',
    'bearer',
    ..._imageKeys,
  ];

  static const _imageKeys = ['cardPath', 'heroSheetPath', 'bearerSheetPath'];

  String nameOf(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Ses trois images : ce que le registre précharge.
  List<String> get images => [cardPath, heroSheetPath, bearerSheetPath];

  /// Refuse toute autre clé que [_keys], un `id` ou une image absents ou vides,
  /// un nom qui manque et un gain fautif.
  factory ContractData.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un Contrat est un objet');
    }
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur un Contrat — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    for (final key in const ['id', ..._imageKeys]) {
      final text = json[key];
      if (text is! String || text.isEmpty) {
        throw FormatException('`$key` est exigé, un texte non vide');
      }
    }
    final (nameFr, nameEn) = bilingualPair(json, 'name');
    ContractGain gain(String key, List<ContractGainKind> admitted) {
      try {
        return ContractGain.fromJson(json[key], admitted: admitted);
      } on FormatException catch (e) {
        throw FormatException('`$key` : ${e.message}');
      }
    }

    return ContractData(
      id: json['id'] as String,
      nameFr: nameFr,
      nameEn: nameEn,
      hero: gain('hero', ContractGainKind.ofHero),
      bearer: gain('bearer', ContractGainKind.ofBearer),
      cardPath: json['cardPath'] as String,
      heroSheetPath: json['heroSheetPath'] as String,
      bearerSheetPath: json['bearerSheetPath'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_fr': nameFr,
        'name_en': nameEn,
        'hero': hero.toJson(),
        'bearer': bearer.toJson(),
        'cardPath': cardPath,
        'heroSheetPath': heroSheetPath,
        'bearerSheetPath': bearerSheetPath,
      };
}
