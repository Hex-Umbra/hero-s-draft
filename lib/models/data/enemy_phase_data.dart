import '../enemy_intent.dart';
import 'enemy_values.dart';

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

  /// Les ennemis que son passage fait entrer, dans l'ordre, chacun à ses
  /// valeurs propres (bestiaire, vague 10, A18) ; vide sans la clé `onEnter`.
  final List<EnemyValues> onEnter;

  /// Son émoji, montré au passage et dans la ligne des statuts. Nul, avec ses
  /// trois textes, sur une phase muette (vague 10, A37).
  final String? icon;

  /// Son nom, avant le passage (« la rage »), son état, après (« En rage »),
  /// et son cri, le texte flottant du passage (« Rage ! ») : l'article et
  /// l'accord ne se déduisent pas (A2).
  final String? nameFr;
  final String? nameEn;
  final String? stateFr;
  final String? stateEn;
  final String? shoutFr;
  final String? shoutEn;

  /// Son sprite et son ombre, nuls ensemble : sans eux, ceux de la phase
  /// d'avant (A12).
  final String? spritePath;
  final String? shadowPath;

  const EnemyPhaseData({
    required this.below,
    required this.intents,
    this.onEnter = const [],
    this.icon,
    this.nameFr,
    this.nameEn,
    this.stateFr,
    this.stateEn,
    this.shoutFr,
    this.shoutEn,
    this.spritePath,
    this.shadowPath,
  });

  /// Vrai pour une phase sans icône, ni nom, ni état, ni cri (A37) : elle
  /// passe sans rien montrer. Ses trois textes ne se lisent pas.
  bool get isMute => icon == null;

  String nameOf(String locale) => (locale == 'fr' ? nameFr : nameEn)!;
  String stateOf(String locale) => (locale == 'fr' ? stateFr : stateEn)!;
  String shoutOf(String locale) => (locale == 'fr' ? shoutFr : shoutEn)!;

  /// Les clés qu'une phase porte ensemble, ou pas du tout (A37).
  static const List<String> _voiceKeys = [
    'icon',
    'name_fr',
    'name_en',
    'state_fr',
    'state_en',
    'shout_fr',
    'shout_en',
  ];

  static const List<String> _admittedKeys = [
    'below',
    ..._voiceKeys,
    'spritePath',
    'shadowPath',
    'onEnter',
    'intents',
  ];

  /// Refuse toute autre clé que [_admittedKeys], un `below` qui n'est pas un
  /// entier de 1 à 99, `intents` absente, vide ou aux intentions refusées
  /// (nommées par leur indice, compté depuis 0), `onEnter` vide ou à l'entrée
  /// fautive, un seul de `spritePath` et `shadowPath`, ou l'un d'eux vide, et,
  /// hors d'une phase muette, sans aucune des [_voiceKeys], `icon` absente ou
  /// vide, ou une paire de textes incomplète ou vide.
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
    final onEnter = _readEntrants(json);
    final mute = !_voiceKeys.any(json.containsKey);
    final icon = json['icon'];
    if (!mute && (icon is! String || icon.isEmpty)) {
      throw const FormatException('`icon` est exigée, un émoji non vide');
    }
    final (nameFr, nameEn) = mute ? (null, null) : _pair(json, 'name');
    final (stateFr, stateEn) = mute ? (null, null) : _pair(json, 'state');
    final (shoutFr, shoutEn) = mute ? (null, null) : _pair(json, 'shout');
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
      onEnter: onEnter,
      icon: icon as String?,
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

  /// Les entrants de [json] : aucun sans la clé `onEnter` ; sinon une liste non
  /// vide, dont chaque faute remonte nommée `onEnter[i]`, compté depuis 0.
  static List<EnemyValues> _readEntrants(Map<String, dynamic> json) {
    if (!json.containsKey('onEnter')) return const [];
    final raw = json['onEnter'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`onEnter` est une liste, non vide');
    }
    final entrants = <EnemyValues>[];
    for (final (i, entry) in raw.indexed) {
      if (entry is! Map<String, dynamic>) {
        throw FormatException('`onEnter[$i]` : un entrant est un objet');
      }
      try {
        entrants.add(EnemyValues.fromJson(entry));
      } on FormatException catch (e) {
        throw FormatException('`onEnter[$i]` : ${e.message}');
      }
    }
    return entrants;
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
        'icon': ?icon,
        'name_fr': ?nameFr,
        'name_en': ?nameEn,
        'state_fr': ?stateFr,
        'state_en': ?stateEn,
        'shout_fr': ?shoutFr,
        'shout_en': ?shoutEn,
        'spritePath': ?spritePath,
        'shadowPath': ?shadowPath,
        if (onEnter.isNotEmpty)
          'onEnter': [for (final values in onEnter) values.toJson()],
        'intents': [for (final intent in intents) intent.toJson()],
      };
}
