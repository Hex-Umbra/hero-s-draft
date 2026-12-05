import '../enemy_intent.dart';

/// Une phase d'ennemi après la première (bestiaire, vague 6, A1 à A3, A12) :
/// sous [below] % de ses PV max, l'ennemi passe à [intents]. La première
/// phase est la racine `intents` de son fichier ; celles-ci s'écrivent sous
/// `phases`, dans l'ordre, et ne se lisent que par `EnemyData.fromJson`, qui
/// vérifie aussi la décroissance des seuils et le mode de chaque liste.
class EnemyPhaseData {
  /// Le seuil, en % des PV max de l'instance, de 1 à 99 : la phase tombe
  /// quand `PV × 100 < below × PV max` (A3).
  final int below;

  /// Ses intentions, au format de la racine : leur mode se déduit de cette
  /// seule liste (A9).
  final List<EnemyIntent> intents;

  /// Son émoji, montré au passage et dans la ligne des statuts.
  final String icon;

  /// Son nom, avant le passage (« la rage »), son état, après (« En rage »),
  /// et son cri, le texte flottant du passage (« Rage ! ») : l'article et
  /// l'accord ne se déduisent pas (A2).
  final String nameFr;
  final String nameEn;
  final String stateFr;
  final String stateEn;
  final String shoutFr;
  final String shoutEn;

  /// Son sprite et son ombre, nuls ensemble : sans eux, ceux de la phase
  /// d'avant (A12).
  final String? spritePath;
  final String? shadowPath;

  const EnemyPhaseData({
    required this.below,
    required this.intents,
    required this.icon,
    required this.nameFr,
    required this.nameEn,
    required this.stateFr,
    required this.stateEn,
    required this.shoutFr,
    required this.shoutEn,
    this.spritePath,
    this.shadowPath,
  });

  String nameOf(String locale) => locale == 'fr' ? nameFr : nameEn;
  String stateOf(String locale) => locale == 'fr' ? stateFr : stateEn;
  String shoutOf(String locale) => locale == 'fr' ? shoutFr : shoutEn;

  static const List<String> _admittedKeys = [
    'below',
    'icon',
    'name_fr',
    'name_en',
    'state_fr',
    'state_en',
    'shout_fr',
    'shout_en',
    'spritePath',
    'shadowPath',
    'intents',
  ];

  /// Refuse toute autre clé que [_admittedKeys], un `below` qui n'est pas un
  /// entier de 1 à 99, `intents` absente, vide ou aux intentions refusées
  /// (nommées par leur indice, compté depuis 0), `icon` absente ou vide, une
  /// paire de textes incomplète ou vide, et un seul de `spritePath` et
  /// `shadowPath`, ou l'un d'eux vide.
  factory EnemyPhaseData.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une phase — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final below = json['below'];
    if (below is! int || below < 1 || below > 99) {
      throw FormatException(
        '`below` est un entier de 1 à 99, en % des PV max — reçu `$below`',
      );
    }
    final rawIntents = json['intents'];
    if (rawIntents is! List || rawIntents.isEmpty) {
      throw const FormatException('`intents` est exigée, et non vide');
    }
    final intents = <EnemyIntent>[];
    for (var i = 0; i < rawIntents.length; i++) {
      try {
        intents.add(
          EnemyIntent.fromJson(rawIntents[i] as Map<String, dynamic>),
        );
      } on FormatException catch (e) {
        throw FormatException('intention $i : ${e.message}');
      }
    }
    final icon = json['icon'];
    if (icon is! String || icon.isEmpty) {
      throw const FormatException('`icon` est exigée, un émoji non vide');
    }
    final (nameFr, nameEn) = _pair(json, 'name');
    final (stateFr, stateEn) = _pair(json, 'state');
    final (shoutFr, shoutEn) = _pair(json, 'shout');
    final spritePath = json['spritePath'];
    final shadowPath = json['shadowPath'];
    if ((spritePath == null) != (shadowPath == null) ||
        (spritePath != null &&
            (spritePath is! String ||
                spritePath.isEmpty ||
                shadowPath is! String ||
                shadowPath.isEmpty))) {
      throw const FormatException(
        '`spritePath` et `shadowPath` vont ensemble, non vides',
      );
    }
    return EnemyPhaseData(
      below: below,
      intents: intents,
      icon: icon,
      nameFr: nameFr,
      nameEn: nameEn,
      stateFr: stateFr,
      stateEn: stateEn,
      shoutFr: shoutFr,
      shoutEn: shoutEn,
      spritePath: spritePath as String?,
      shadowPath: shadowPath as String?,
    );
  }

  /// La paire `<prefix>_fr`, `<prefix>_en` : exigée, deux textes non vides.
  static (String, String) _pair(Map<String, dynamic> json, String prefix) {
    final fr = json['${prefix}_fr'];
    final en = json['${prefix}_en'];
    if (fr is! String || fr.isEmpty || en is! String || en.isEmpty) {
      throw FormatException(
        '`${prefix}_fr` et `${prefix}_en` sont exigés ensemble, non vides',
      );
    }
    return (fr, en);
  }

  Map<String, dynamic> toJson() => {
        'below': below,
        'icon': icon,
        'name_fr': nameFr,
        'name_en': nameEn,
        'state_fr': stateFr,
        'state_en': stateEn,
        'shout_fr': shoutFr,
        'shout_en': shoutEn,
        'spritePath': ?spritePath,
        'shadowPath': ?shadowPath,
        'intents': [for (final intent in intents) intent.toJson()],
      };
}
