import '../enemy_intent.dart';
import 'bilingual_pair.dart';
import 'enemy_call.dart';
import 'enemy_values.dart';
import 'sprite_facing.dart';

/// Ce qui choisit entre deux phases sœurs, au même seuil (bestiaire, vague 10,
/// A16) ; [key] est son écriture dans un fichier.
enum PhaseCondition {
  /// Un petit au moins de l'ennemi vit, à plus de 0 PV.
  hasMinion('has_minion'),

  /// Aucun petit de l'ennemi ne vit.
  noMinion('no_minion');

  final String key;

  const PhaseCondition(this.key);

  /// La condition écrite [key] ; nulle si aucune ne l'est.
  static PhaseCondition? ofKey(Object? key) =>
      values.where((condition) => condition.key == key).firstOrNull;
}

/// Une phase d'ennemi après la première (bestiaire, vague 6, A1 à A3, A12) :
/// sous [below] % de ses PV max, l'ennemi passe à [intents]. La première
/// phase est la racine `intents` de son fichier ; celles-ci s'écrivent sous
/// `phases`, dans l'ordre, et ne se lisent que par `EnemyData.fromJson`, qui
/// vérifie aussi la décroissance des seuils et le mode de chaque liste.
class EnemyPhaseData {
  /// Le seuil, en % des PV max de l'instance, de 1 à 99 : la phase tombe
  /// quand `PV × 100 < below × PV max` (A3).
  final int below;

  /// Ce qui la choisit contre sa sœur, la phase voisine au même seuil (vague
  /// 10, A16) ; nulle hors d'une paire.
  final PhaseCondition? when;

  /// Vrai si le passage garde le pas du cycle quitté au lieu de repartir du
  /// début (biomes, vague 2, C17) : « un tour sur deux » le reste. Les deux
  /// listes sont des cycles de même longueur, que `EnemyData.fromJson` vérifie.
  final bool keepStep;

  /// Vrai si le passage coupe l'intention annoncée (biomes, vague 3, M58) : la
  /// première de l'[opening] prend sa place aussitôt, au lieu de la suivre.
  /// Exige une [opening].
  final bool cutsIntent;

  /// Vrai si un coup s'arrête au seuil (biomes, vague 6, W16) : ce qu'il ôterait
  /// au-delà est perdu, si bien qu'il n'en franchit jamais deux.
  final bool stopsBlow;

  /// Les tours dont le passage étourdit l'ennemi (biomes, vague 6, W17) ; 0 sans
  /// la clé `stun`.
  final int stun;

  /// Les intentions jouées une seule fois, en tête de la phase, avant
  /// [intents] (vague 10, A17) ; vide sans la clé `opening`.
  final List<EnemyIntent> opening;

  /// Ses intentions, au format de la racine : leur mode se déduit de cette
  /// seule liste (A9).
  final List<EnemyIntent> intents;

  /// La part de ses valeurs qu'il y joue, en % (biomes, vague 5, V3) : 100 sans
  /// la clé, quelle que soit celle de la phase d'avant.
  final int share;

  /// Les ennemis que son passage fait entrer, dans l'ordre, chacun à ses
  /// valeurs propres (bestiaire, vague 10, A18) ; vide sans la clé `onEnter`.
  final List<EnemyValues> onEnter;

  /// Les ennemis tirés au sort que son passage fait entrer, après [onEnter]
  /// (biomes, vague 6, W18) ; nul sans la clé `call`.
  final EnemyCall? call;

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

  /// Où regarde son sprite (biomes, vague 3, M63) : de face sans la clé
  /// `facing`, qui ne s'écrit qu'à côté de [spritePath].
  final SpriteFacing facing;

  const EnemyPhaseData({
    required this.below,
    this.when,
    this.keepStep = false,
    this.cutsIntent = false,
    this.stopsBlow = false,
    this.stun = 0,
    this.opening = const [],
    required this.intents,
    this.share = 100,
    this.onEnter = const [],
    this.call,
    this.icon,
    this.nameFr,
    this.nameEn,
    this.stateFr,
    this.stateEn,
    this.shoutFr,
    this.shoutEn,
    this.spritePath,
    this.shadowPath,
    this.facing = SpriteFacing.front,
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
    'when',
    'share',
    'keepStep',
    'cutsIntent',
    'stopsBlow',
    'stun',
    ..._voiceKeys,
    'spritePath',
    'shadowPath',
    'facing',
    'onEnter',
    'call',
    'opening',
    'intents',
  ];

  /// Refuse toute autre clé que [_admittedKeys], un `below` qui n'est pas un
  /// entier de 1 à 99, un `when` inconnu, un `share` fautif ([readShare]), un `keepStep` qui n'est pas un
  /// booléen, ou à côté d'une `opening`, un `cutsIntent` qui n'est pas un
  /// booléen, sans `opening`, ou devant une première intention qui porte
  /// `needs`, un `stopsBlow` qui n'est pas un booléen, ou à côté d'un `when`, un
  /// `stun` fautif ([readStun]), `intents` absente, vide ou aux intentions refusées (nommées par
  /// leur indice, compté depuis 0), `opening` vide, à l'intention fautive ou qui
  /// pourrait ne pas se jouer, ou absente à côté d'un `when: has_minion`,
  /// `onEnter` vide, à l'entrée fautive ou à côté d'un `when`, un `call` fautif
  /// ([EnemyCall.read]) ou à côté d'un `when`, un seul de
  /// `spritePath` et `shadowPath`, ou l'un d'eux vide, un `facing` inconnu ou
  /// sans eux, et, hors d'une phase muette, sans aucune des [_voiceKeys],
  /// `icon` absente ou vide, ou une paire de textes incomplète ou vide.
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
    final rawWhen = json['when'];
    final when = PhaseCondition.ofKey(rawWhen);
    if (rawWhen != null && when == null) {
      throw FormatException(
        'condition `$rawWhen` inconnue — admises : '
        '${PhaseCondition.values.map((c) => '`${c.key}`').join(', ')}',
      );
    }
    final share = readShare(json);
    final keepStep = json['keepStep'] ?? false;
    if (keepStep is! bool) {
      throw FormatException('`keepStep` est un booléen — reçu `$keepStep`');
    }
    final opening = _readOpening(json);
    if (keepStep && opening.isNotEmpty) {
      throw const FormatException(
        "`keepStep` ne va pas avec `opening` : une ouverture repart du début",
      );
    }
    final cutsIntent = json['cutsIntent'] ?? false;
    if (cutsIntent is! bool) {
      throw FormatException('`cutsIntent` est un booléen — reçu `$cutsIntent`');
    }
    if (cutsIntent && opening.isEmpty) {
      throw const FormatException(
        "`cutsIntent` exige `opening` : c'est elle qui remplace l'intention "
        'annoncée',
      );
    }
    if (cutsIntent && opening.first.needs != null) {
      throw const FormatException(
        "`needs` ne va pas sur la première intention d'une `opening` que "
        "`cutsIntent` annonce au milieu d'un tour : elle s'y perdrait aussitôt",
      );
    }
    final stopsBlow = json['stopsBlow'] ?? false;
    if (stopsBlow is! bool) {
      throw FormatException('`stopsBlow` est un booléen — reçu `$stopsBlow`');
    }
    if (stopsBlow && when != null) {
      throw const FormatException(
        '`stopsBlow` ne va pas avec `when` : une phase sœur se quitte sans '
        'franchir de seuil',
      );
    }
    if (when == PhaseCondition.hasMinion && opening.isEmpty) {
      throw const FormatException(
        "`when: has_minion` exige `opening` : c'est jusqu'à son annonce "
        'que la phase cède à sa sœur',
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
    final call = EnemyCall.read(json);
    if (when != null && (onEnter.isNotEmpty || call != null)) {
      throw FormatException(
        '`${call == null ? 'onEnter' : 'call'}` ne va pas avec `when` : une '
        'phase sœur se quitte sans franchir de seuil',
      );
    }
    final mute = !_voiceKeys.any(json.containsKey);
    final icon = json['icon'];
    if (!mute && (icon is! String || icon.isEmpty)) {
      throw const FormatException('`icon` est exigée, un émoji non vide');
    }
    final (nameFr, nameEn) =
        mute ? (null, null) : bilingualPair(json, 'name');
    final (stateFr, stateEn) =
        mute ? (null, null) : bilingualPair(json, 'state');
    final (shoutFr, shoutEn) =
        mute ? (null, null) : bilingualPair(json, 'shout');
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
    if (spritePath == null && json.containsKey('facing')) {
      throw const FormatException(
        '`facing` ne va que sur une phase qui a son `spritePath`',
      );
    }
    return EnemyPhaseData(
      below: below,
      when: when,
      keepStep: keepStep,
      cutsIntent: cutsIntent,
      stopsBlow: stopsBlow,
      stun: readStun(json),
      opening: opening,
      intents: intents,
      share: share,
      onEnter: onEnter,
      call: call,
      icon: icon as String?,
      nameFr: nameFr,
      nameEn: nameEn,
      stateFr: stateFr,
      stateEn: stateEn,
      shoutFr: shoutFr,
      shoutEn: shoutEn,
      spritePath: spritePath as String?,
      shadowPath: shadowPath as String?,
      facing: SpriteFacing.read(json),
    );
  }

  /// La part de [json], à la racine d'un ennemi ou sur une phase (biomes, vague
  /// 5, V3) : un pourcentage entier, 100 sans la clé `share`.
  static int readShare(Map<String, dynamic> json) {
    if (!json.containsKey('share')) return 100;
    final share = json['share'];
    if (share is! int || share < 1) {
      throw FormatException(
        '`share` est la part de ses valeurs, en %, un entier au moins 1 — '
        'reçu `$share`',
      );
    }
    return share;
  }

  /// Les tours d'étourdissement de [json], à la racine d'un ennemi, qui les joue
  /// en entrant, ou sur une phase (biomes, vague 6, W14) : un entier d'au moins
  /// 1, 0 sans la clé `stun`.
  static int readStun(Map<String, dynamic> json) {
    if (!json.containsKey('stun')) return 0;
    final stun = json['stun'];
    if (stun is! int || stun < 1) {
      throw FormatException(
        '`stun` est un nombre de tours, au moins 1 — reçu `$stun`',
      );
    }
    return stun;
  }

  /// L'ouverture de [json] : aucune sans la clé `opening` ; sinon une liste non
  /// vide, dont chaque faute remonte nommée `opening[i]`, compté depuis 0. Une
  /// ouverture se joue toujours : ni tirée, ni sous condition.
  static List<EnemyIntent> _readOpening(Map<String, dynamic> json) {
    if (!json.containsKey('opening')) return const [];
    final raw = json['opening'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`opening` est une liste, non vide');
    }
    final opening = <EnemyIntent>[];
    for (final (i, entry) in raw.indexed) {
      try {
        final intent = EnemyIntent.fromJson(entry as Map<String, dynamic>);
        if (intent.weight != null ||
            intent.when != null ||
            intent.skipUnless != null) {
          throw const FormatException(
            'une ouverture se joue toujours, sans `weight`, ni `when`, ni '
            '`skipUnless`',
          );
        }
        opening.add(intent);
      } on FormatException catch (e) {
        throw FormatException('`opening[$i]` : ${e.message}');
      }
    }
    return opening;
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

  Map<String, dynamic> toJson() => {
        'below': below,
        'when': ?when?.key,
        if (share != 100) 'share': share,
        if (keepStep) 'keepStep': true,
        if (cutsIntent) 'cutsIntent': true,
        if (stopsBlow) 'stopsBlow': true,
        if (stun > 0) 'stun': stun,
        'icon': ?icon,
        'name_fr': ?nameFr,
        'name_en': ?nameEn,
        'state_fr': ?stateFr,
        'state_en': ?stateEn,
        'shout_fr': ?shoutFr,
        'shout_en': ?shoutEn,
        'spritePath': ?spritePath,
        'shadowPath': ?shadowPath,
        if (facing != SpriteFacing.front) 'facing': facing.name,
        if (onEnter.isNotEmpty)
          'onEnter': [for (final values in onEnter) values.toJson()],
        'call': ?call?.toJson(),
        if (opening.isNotEmpty)
          'opening': [for (final intent in opening) intent.toJson()],
        'intents': [for (final intent in intents) intent.toJson()],
      };
}
