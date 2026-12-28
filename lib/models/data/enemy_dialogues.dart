import 'bilingual_pair.dart';

/// Ce qui fait parler un ennemi (biomes, vague 6, M128, M138) : à l'ouverture du
/// combat, selon le passé du joueur, puis vaincu. Le nom est la clé de donnée.
enum DialogueSituation { firstFight, abandoned, firstReturn, secret, defeated }

/// Une phrase, dans les deux langues, et ses variantes par classe de héros, pour
/// l'accord (« tombée »).
class DialogueLine {
  final String fr;
  final String en;
  final Map<String, ({String fr, String en})> byHeroClass;

  const DialogueLine({
    required this.fr,
    required this.en,
    this.byHeroClass = const {},
  });

  static const _keys = ['text_fr', 'text_en', 'byHeroClass'];

  String textOf(String locale, {required String heroClass}) {
    final (:fr, :en) = byHeroClass[heroClass] ?? (fr: this.fr, en: this.en);
    return locale == 'fr' ? fr : en;
  }

  /// Refuse une clé inconnue, une langue absente ou vide, variantes comprises,
  /// et un `byHeroClass` vide. Les classes se jugent au registre
  /// (`dialogueClassFaults`).
  factory DialogueLine.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('une phrase est un objet');
    }
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une phrase — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final (fr, en) = bilingualPair(json, 'text');
    final variants = <String, ({String fr, String en})>{};
    if (json.containsKey('byHeroClass')) {
      final raw = json['byHeroClass'];
      if (raw is! Map<String, dynamic> || raw.isEmpty) {
        throw const FormatException(
          '`byHeroClass` est un objet non vide, une classe par clé',
        );
      }
      for (final MapEntry(:key, :value) in raw.entries) {
        if (value is! Map<String, dynamic>) {
          throw FormatException('`byHeroClass.$key` est un objet');
        }
        final (fr, en) = bilingualPair(value, 'text');
        variants[key] = (fr: fr, en: en);
      }
    }
    return DialogueLine(fr: fr, en: en, byHeroClass: Map.unmodifiable(variants));
  }

  Map<String, dynamic> toJson() => {
        'text_fr': fr,
        'text_en': en,
        if (byHeroClass.isNotEmpty)
          'byHeroClass': {
            for (final MapEntry(:key, :value) in byHeroClass.entries)
              key: {'text_fr': value.fr, 'text_en': value.en},
          },
      };
}

/// Les dialogues d'un ennemi, le bloc `dialogues` de son fichier (biomes, vague
/// 6, W35) : ses phrases pour chaque [DialogueSituation], dans l'ordre où elles
/// se disent.
class EnemyDialogues {
  final Map<DialogueSituation, List<DialogueLine>> _lines;

  const EnemyDialogues._(this._lines);

  List<DialogueLine> linesOf(DialogueSituation situation) => _lines[situation]!;

  /// Les classes que nomment ses variantes.
  Set<String> get heroClasses => {
        for (final lines in _lines.values)
          for (final line in lines) ...line.byHeroClass.keys,
      };

  /// Refuse une situation inconnue, absente ou sans phrase, et une phrase
  /// fautive, nommée `<situation>[i]`.
  factory EnemyDialogues.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un objet est exigé');
    }
    final known = {for (final s in DialogueSituation.values) s.name};
    for (final key in json.keys) {
      if (!known.contains(key)) {
        throw FormatException(
          'situation `$key` inconnue — admises : '
          '${known.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    return EnemyDialogues._({
      for (final situation in DialogueSituation.values)
        situation: _readLines(situation.name, json[situation.name]),
    });
  }

  static List<DialogueLine> _readLines(String situation, Object? raw) {
    if (raw is! List || raw.isEmpty) {
      throw FormatException('`$situation` est une liste de phrases, non vide');
    }
    return List.unmodifiable([
      for (final (i, line) in raw.indexed) _readLine('$situation[$i]', line),
    ]);
  }

  static DialogueLine _readLine(String place, Object? raw) {
    try {
      return DialogueLine.fromJson(raw);
    } on FormatException catch (e) {
      throw FormatException('`$place` : ${e.message}');
    }
  }

  Map<String, dynamic> toJson() => {
        for (final MapEntry(:key, :value) in _lines.entries)
          key.name: [for (final line in value) line.toJson()],
      };
}
