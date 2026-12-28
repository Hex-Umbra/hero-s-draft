import 'package:meta/meta.dart';

import 'data/card_data.dart';
import 'data/enemy_innocence.dart';
import 'data/enemy_scenes.dart';
import 'data/fault_price.dart';
import 'data/target_selector.dart';

/// Une intention : ses effets, dans l'ordre où ils se résolvent (spec P-05
/// vague 3, §4.2). Le cycle d'un ennemi est sa liste `intents` (A2).
@immutable
class EnemyIntent {
  /// Le nombre d'effets qu'une intention porte au plus : un coup et son
  /// complément (spec P-05 vague 4, §4.2), ou un coup et deux altérations à
  /// durée distinctes (bestiaire, vague 8, A15).
  static const int maxEffects = 3;

  final List<EnemyEffect> effects;

  /// Son poids au tirage d'un ennemi pondéré (spec P-05 vague 5, A26) ; nul
  /// hors de ce mode.
  final int? weight;

  /// La condition qui la fait choisir chez un ennemi sous condition (A26,
  /// A27) ; nulle hors de ce mode, et sur sa dernière intention, le repli.
  final IntentCondition? when;

  /// La condition sans laquelle un cycle la saute à l'annonce, et passe à la
  /// suivante (bestiaire, vague 10, A22) : distincte de [when], qui fait
  /// choisir. Annoncée, elle se joue même si la condition tombe (B171), sauf
  /// [IntentCondition.hasOthers]. Nulle si elle ne se saute jamais.
  final IntentCondition? skipUnless;

  /// Ce qu'il doit rester à l'ennemi à la fin du tour du joueur pour que son
  /// coup parte (bestiaire, vague 10, A28) ; nul pour un coup qui part
  /// toujours. Annoncé, le coup reste annoncé : c'est lui qui se perd.
  final IntentNeed? needs;

  /// Ce qui flotte au moment où [needs] lui manque (B315), propre à
  /// l'ennemi ; nuls sans [needs], écrits avec lui.
  final String? brokenFr;
  final String? brokenEn;

  /// Son nom, lu par la seule ligne de règle de la fiche (spec P-05 vague 5,
  /// B180) ; nuls ensemble, ou écrits ensemble.
  final String? nameFr;
  final String? nameEn;

  /// Vrai si elle met son porteur à l'abri tant qu'elle est annoncée (biomes,
  /// vague 3, M56, M64) : rien ne le blesse, de l'annonce au tirage de la fin
  /// de la phase ennemie où elle se joue.
  final bool shelter;

  /// Le type de cartes et de signatures que son porteur interdit tant qu'elle
  /// est annoncée (biomes, vague 4, F10) : en jouer une compte une faute, sans
  /// rien empêcher. Nul si elle n'interdit rien.
  final CardType? forbids;

  /// Ce que son porteur prend si son coup à `perFault` tombe sans faute
  /// (biomes, vague 4, F14) ; nul sans la clé.
  final EnemyInnocence? innocent;

  /// Vrai si, annoncée, elle fait tendre à son porteur un Contrat de son trait
  /// `contracts` (biomes, vague 4, F17).
  final bool offers;

  /// La scène que joue son porteur, s'il en a (biomes, vague 6, W33) : celle de
  /// l'attaque sans la clé.
  final SceneMoment scene;

  /// Vrai pour l'intention effective d'un `reflect` : un effet par geste
  /// renvoyé, sans la borne de [maxEffects], ou le `reflect` lui-même sans
  /// geste (biomes, vague 5, V8). `EnemyInstance` la déploie ; jamais écrite.
  final bool isDeployed;

  const EnemyIntent(
    this.effects, {
    this.weight,
    this.when,
    this.skipUnless,
    this.needs,
    this.brokenFr,
    this.brokenEn,
    this.nameFr,
    this.nameEn,
    this.shelter = false,
    this.forbids,
    this.innocent,
    this.offers = false,
    this.scene = SceneMoment.attack,
    this.isDeployed = false,
  });

  /// Vrai pour un reflet, écrit ou déployé.
  bool get isReflection => isDeployed || lead.isReflect;

  /// Vrai pour un coup qui vole une carte (biomes, vague 5, V9).
  bool get stealsCard => effects.any((effect) => effect.isCardTheft);

  /// Vrai pour une Trahison, telle qu'écrite (biomes, vague 5, V9) : la valeur
  /// effective l'a déjà changée en ce que fait la carte volée.
  bool get betrays => lead.isBetrayal;

  /// Les effets que l'ennemi lance : la Puissance d'un reflet, déjà dans ses
  /// coups, ne s'y pose pas (biomes, vague 5, V8).
  List<EnemyEffect> get cast => isDeployed
      ? [
          for (final effect in effects)
            if (!effect.isLeadMight) effect,
        ]
      : effects;

  /// Les effets tels que le plateau les montre. Ceux d'un reflet se réunissent
  /// par geste (biomes, vague 5, V8) : ses coups, tous de même valeur, en un
  /// seul de plusieurs coups, puis son Armure ; sa Puissance ne se montre que
  /// seule, ses coups la comptant déjà et l'Armure n'en faisant rien.
  List<EnemyEffect> get shown {
    if (!isDeployed) return effects;
    List<EnemyEffect> of(String type) =>
        [for (final e in effects) if (e.effect.type == type) e];
    EnemyEffect summed(List<EnemyEffect> same) => same.first
        .withValue(same.fold(0, (sum, effect) => sum + effect.effect.value));
    final blows = of('damage');
    final armors = of('armor');
    if (blows.isEmpty && armors.isEmpty) return [summed(effects)];
    return [
      if (blows.isNotEmpty) blows.first.withHits(blows.length),
      if (armors.isNotEmpty) summed(armors),
    ];
  }

  /// Son nom dans [locale] (`fr`, sinon l'anglais) ; nul sans nom.
  String? nameOf(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Son texte de rupture dans [locale] ; nul sans [needs].
  String? brokenOf(String locale) => locale == 'fr' ? brokenFr : brokenEn;

  static const List<String> _admittedKeys = [
    'effects',
    'weight',
    'when',
    'skipUnless',
    'needs',
    'broken_fr',
    'broken_en',
    'name_fr',
    'name_en',
    'shelter',
    'forbids',
    'innocent',
    'offers',
    'scene',
  ];

  /// Les types qu'une loi interdit : ni les Pouvoirs, ni les Statuts (M77).
  static const List<CardType> forbiddable = [CardType.attack, CardType.skill];

  /// Refuse l'ancien format — `type` ou `value` à la racine (A15) —, toute
  /// autre clé que [_admittedKeys], et `effects` absente, vide ou de plus de
  /// [maxEffects] effets (A5), puis un complément en tête, un effet suivant
  /// qui n'en est pas un, ou un complément qui ne suit pas un coup, un `fixed`
  /// en tête hors d'une Puissance vers soi ou vers tous les autres ; à trois effets, un deuxième ou un troisième qui n'est pas une altération à durée
  /// vers le héros, ou deux fois le même statut (vague 8, A15) ; enfin un
  /// `weight` qui n'est pas un entier d'au moins 1, une condition inconnue, et
  /// `can_summon` sur une intention qui n'invoque pas, `has_target` sur une
  /// intention sans effet vers un allié (vague 8, A8) ou sur un Festin,
  /// `has_others` sur une intention sans effet vers `allies` (biomes, vague 4),
  /// un `skipUnless` hors de [IntentCondition.skipping] (vague 10, A22), un
  /// `needs` inconnu,
  /// sans ses deux textes, ou hors d'une intention qui ouvre par un coup vers le
  /// héros (A28, B315), un seul des deux noms, ou un nom vide, un `shelter`
  /// autre que `true` (biomes, vague 3), un `forbids` hors de [forbiddable], et
  /// un `innocent` fautif ou sans coup à `perFault` (vague 4, F10, F14). Un
  /// `offers` ne s'écrit, lui aussi, que `true`, et un complément ne suit pas un
  /// coup à `perContract`, que les Contrats multiplient (vague 4, F17, F20).
  /// Une `scene` inconnue, enfin (vague 6, W33).
  factory EnemyIntent.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('type') || json.containsKey('value')) {
      throw const FormatException(
        "format d'avant `0.6.3` : écrire `effects`",
      );
    }
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur une intention — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final raw = json['effects'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`effects` est exigée, et non vide');
    }
    if (raw.length > maxEffects) {
      throw FormatException(
        '${raw.length} effets : une intention en porte $maxEffects au plus',
      );
    }
    final effects = [
      for (final effect in raw)
        EnemyEffect.fromJson(effect as Map<String, dynamic>),
    ];
    if (effects.first.line!.role == CastableRole.follow) {
      throw FormatException(
        '`${effects.first.effect.type}` est un complément : il suit un coup, '
        'jamais seul ni en tête',
      );
    }
    if (effects.first.fixed && !effects.first.isLeadMight) {
      throw const FormatException(EnemyEffect.fixedPlaces);
    }
    if (effects.length > 1) {
      final first = effects[0];
      for (final follow in effects.skip(1)) {
        if (follow.line!.role == CastableRole.lead &&
            !follow.line!.alsoFollows) {
          throw FormatException(
            "un second effet est un complément d'un coup — "
            "`${follow.effect.type}` n'en est pas un",
          );
        }
      }
      if (first.effect.type != 'damage' ||
          first.target != EnemyEffectTarget.hero) {
        throw FormatException(
          "un complément ne suit qu'un `damage` → `hero` — reçu après "
          '`${first.effect.type}`',
        );
      }
      if (first.effect.hits > 1) {
        throw const FormatException(
          'un complément ne suit pas un coup de plusieurs coups',
        );
      }
      if (first.perContract) {
        throw const FormatException(
          'un complément ne suit pas un coup à `perContract`, que les Contrats '
          'multiplient',
        );
      }
    }
    if (effects.length == 3) _checkTwoAfflictions(effects[1], effects[2]);
    final weight = json['weight'];
    if (weight != null && (weight is! int || weight < 1)) {
      throw const FormatException('`weight` est un entier, au moins 1');
    }
    final rawWhen = json['when'];
    final when = IntentCondition.ofKey(
      rawWhen,
      admitted: IntentCondition.choosing,
    );
    if (rawWhen != null && when == null) {
      throw FormatException(
        'condition `$rawWhen` inconnue — admises : '
        '${IntentCondition.quoted(IntentCondition.choosing)}',
      );
    }
    final rawSkip = json['skipUnless'];
    final skipUnless = IntentCondition.ofKey(
      rawSkip,
      admitted: IntentCondition.skipping,
    );
    if (rawSkip != null && skipUnless == null) {
      throw FormatException(
        '`skipUnless` ne lit que '
        '${IntentCondition.quoted(IntentCondition.skipping)} — reçu `$rawSkip`',
      );
    }
    if ((when ?? skipUnless) == IntentCondition.canSummon &&
        !effects.any((effect) => effect.effect.type == 'summon')) {
      throw const FormatException(
        '`can_summon` ne se lit que sur une intention qui invoque',
      );
    }
    if (skipUnless == IntentCondition.hasOthers &&
        !effects.any((effect) => effect.target == EnemyEffectTarget.allies)) {
      throw const FormatException(
        '`has_others` ne se lit que sur une intention qui aide tous les autres, '
        'vers `allies`',
      );
    }
    if (when == IntentCondition.hasTarget &&
        !effects.any((effect) =>
            effect.target == EnemyEffectTarget.ally && !effect.isDevour)) {
      throw const FormatException(
        '`has_target` ne se lit que sur une intention qui vise un allié à '
        'soutenir',
      );
    }
    final needs = _readNeed(json, effects.first);
    final nameFr = json['name_fr'];
    final nameEn = json['name_en'];
    if ((nameFr == null) != (nameEn == null) ||
        (nameFr != null &&
            (nameFr is! String ||
                nameFr.isEmpty ||
                nameEn is! String ||
                nameEn.isEmpty))) {
      throw const FormatException(
        '`name_fr` et `name_en` vont ensemble, non vides',
      );
    }
    final shelter = json.containsKey('shelter');
    if (shelter && json['shelter'] != true) {
      throw FormatException(
        "`shelter` ne s'écrit que `true` — reçu `${json['shelter']}`",
      );
    }
    final offers = json.containsKey('offers');
    if (offers && json['offers'] != true) {
      throw FormatException(
        "`offers` ne s'écrit que `true` — reçu `${json['offers']}`",
      );
    }
    final scene = json.containsKey('scene')
        ? SceneMoment.ofKey(json['scene'])
        : SceneMoment.attack;
    if (scene == null) {
      throw FormatException('`scene` inconnue — reçu `${json['scene']}`');
    }
    final rawForbids = json['forbids'];
    final forbids =
        forbiddable.where((type) => type.name == rawForbids).firstOrNull;
    if (json.containsKey('forbids') && forbids == null) {
      throw FormatException(
        '`forbids` est le type de cartes interdit : '
        '${forbiddable.map((type) => '`${type.name}`').join(' ou ')} — '
        'reçu `$rawForbids`',
      );
    }
    EnemyInnocence? innocent;
    if (json.containsKey('innocent')) {
      if (!effects.any((effect) => effect.perFault != null)) {
        throw const FormatException(
          '`innocent` exige un coup à `perFault` dans la même intention',
        );
      }
      try {
        innocent = EnemyInnocence.fromJson(json['innocent']);
      } on FormatException catch (e) {
        throw FormatException('`innocent` : ${e.message}');
      }
    }
    return EnemyIntent(
      effects,
      weight: weight as int?,
      when: when,
      skipUnless: skipUnless,
      needs: needs,
      brokenFr: json['broken_fr'] as String?,
      brokenEn: json['broken_en'] as String?,
      nameFr: nameFr as String?,
      nameEn: nameEn as String?,
      shelter: shelter,
      forbids: forbids,
      innocent: innocent,
      offers: offers,
      scene: scene,
    );
  }

  /// Le besoin de [json], dont [lead] est le premier effet ; nul sans la clé
  /// `needs` ni ses textes.
  static IntentNeed? _readNeed(Map<String, dynamic> json, EnemyEffect lead) {
    const keys = ['needs', 'broken_fr', 'broken_en'];
    if (!keys.any(json.containsKey)) return null;
    final raw = json['needs'];
    final needs = IntentNeed.ofKey(raw);
    if (raw != null && needs == null) {
      throw FormatException(
        'besoin `$raw` inconnu — admis : '
        '${IntentNeed.values.map((n) => '`${n.key}`').join(', ')}',
      );
    }
    if (keys.any((key) {
      final text = json[key];
      return text is! String || text.isEmpty;
    })) {
      throw const FormatException(
        '`needs`, `broken_fr` et `broken_en` vont ensemble, non vides',
      );
    }
    if (lead.effect.type != 'damage' || lead.target != EnemyEffectTarget.hero) {
      throw const FormatException(
        '`needs` ne se lit que sur une intention qui ouvre par un `damage` '
        '→ `hero`',
      );
    }
    return needs;
  }

  /// À trois effets (vague 8, A15) : le deuxième et le troisième sont des
  /// altérations à durée vers le héros — la ligne de [EnemyEffect.castable]
  /// qui exige une durée —, de statuts distincts.
  static void _checkTwoAfflictions(EnemyEffect second, EnemyEffect third) {
    for (final follow in [second, third]) {
      if (follow.line!.needsDuration != true) {
        final status = follow.effect.statusId;
        throw FormatException(
          'à trois effets, le deuxième et le troisième sont des altérations à '
          'durée vers le héros — `${follow.effect.type}`'
          "${status == null ? '' : ' (`$status`)'} n'en est pas une",
        );
      }
    }
    if (second.effect.statusId == third.effect.statusId) {
      throw FormatException(
        'à trois effets, deux altérations distinctes — '
        '`${second.effect.statusId}` deux fois',
      );
    }
  }

  Map<String, dynamic> toJson() => {
        'name_fr': ?nameFr,
        'name_en': ?nameEn,
        'weight': ?weight,
        'when': ?when?.key,
        'skipUnless': ?skipUnless?.key,
        'needs': ?needs?.key,
        'broken_fr': ?brokenFr,
        'broken_en': ?brokenEn,
        if (shelter) 'shelter': true,
        'forbids': ?forbids?.name,
        'innocent': ?innocent?.toJson(),
        if (offers) 'offers': true,
        if (scene != SceneMoment.attack) 'scene': scene.key,
        'effects': [for (final effect in effects) effect.toJson()],
      };

  /// L'effet qui nomme l'intention et dit sa phrase : le premier (§6.2).
  EnemyEffect get lead => effects.first;
}

/// Une condition qu'une intention écrit sous `when` (spec P-05 vague 5,
/// A27) ou sous `skipUnless` (bestiaire, vague 10, A22) ; [key] est son
/// écriture dans un fichier.
enum IntentCondition {
  /// L'intention invoque, et l'ennemi en a la place : moins de `max` invoqués
  /// vivants, moins de six ennemis sur le plateau.
  canSummon('can_summon'),

  /// L'intention vise un allié, et le sélecteur de cet effet, seuil compris,
  /// trouve une cible sur le plateau du tirage (bestiaire, vague 8, A8).
  hasTarget('has_target'),

  /// L'intention aide tous les autres, et il en vit un au moins (biomes, vague
  /// 4, F7). Annoncée puis privée d'eux avant les actions, elle est remplacée
  /// par la suivante du cycle.
  hasOthers('has_others');

  final String key;

  const IntentCondition(this.key);

  /// Celles que lit `when`, qui fait choisir.
  static const List<IntentCondition> choosing = [canSummon, hasTarget];

  /// Celles que lit `skipUnless`, qui fait sauter un pas du cycle.
  static const List<IntentCondition> skipping = [canSummon, hasOthers];

  /// La condition de [admitted] écrite [key] ; nulle si aucune ne l'est.
  static IntentCondition? ofKey(
    Object? key, {
    required List<IntentCondition> admitted,
  }) =>
      admitted.where((condition) => condition.key == key).firstOrNull;

  /// Les clés de [admitted], telles qu'un refus les cite.
  static String quoted(List<IntentCondition> admitted) =>
      admitted.map((condition) => '`${condition.key}`').join(', ');
}

/// Ce dont un coup a besoin pour partir (bestiaire, vague 10, A28) ; [key] est
/// son écriture dans un fichier, sous `needs`.
enum IntentNeed {
  /// Qu'il reste de l'Armure à l'ennemi à la fin du tour du joueur.
  armor('armor');

  final String key;

  const IntentNeed(this.key);

  /// Le besoin écrit [key] ; nul si aucun ne l'est.
  static IntentNeed? ofKey(Object? key) =>
      values.where((need) => need.key == key).firstOrNull;
}

/// Comment un ennemi choisit son intention, déduit de ses intentions (spec
/// P-05 vague 5, A26) : son cycle, un tirage pondéré par `weight`, ou la
/// première dont la condition `when` tient.
enum IntentMode { cycle, weighted, conditional }

/// Qui un effet d'ennemi vise : le héros, le lanceur lui-même, ou un allié,
/// que le sélecteur `select` de l'effet désigne (bestiaire, vague 8, A1) ;
/// parmi ses propres petits pour un Festin (vague 10, A23) ; ou tous les autres
/// ennemis vivants du plateau, sans sélecteur (biomes, vague 4, F6).
enum EnemyEffectTarget {
  hero,
  self,
  ally,
  allies;

  /// Vrai vers d'autres ennemis que le lanceur, un seul ou tous.
  bool get isOthers => this == ally || this == allies;

  /// Les cibles, telles qu'un refus les cite.
  static const String quoted = '`hero`, `self`, `ally` ou `allies`';
}

/// Le rôle d'une ligne dans une intention : un effet de tête, ou le complément
/// qui suit un coup.
enum CastableRole { lead, follow }

/// Une ligne de la table des effets qu'un ennemi sait lancer.
@immutable
class CastableEffect {
  final String type;
  final EnemyEffectTarget target;
  final Set<String>? statusIds;
  final CastableRole role;

  /// `true` : la durée est exigée ; `false` : elle est refusée (une charge se
  /// pose par sa règle) ; nul : elle n'est pas contrôlée.
  final bool? needsDuration;

  /// Vrai pour un effet de tête qui suit aussi un coup : l'Armure sur soi, que
  /// le coup gagne en frappant (bestiaire, vague 10, A30).
  final bool alsoFollows;

  const CastableEffect(
    this.type,
    this.target, {
    this.statusIds,
    required this.role,
    this.needsDuration,
    this.alsoFollows = false,
  });

  bool admits(EnemyEffect effect) =>
      effect.effect.type == type &&
      effect.target == target &&
      (statusIds == null || statusIds!.contains(effect.effect.statusId));

  String get label => statusIds == null
      ? '`$type` → `${target.name}`'
      : '`$type` (${statusIds!.map((id) => '`$id`').join(', ')}) → '
          '`${target.name}`';
}

/// Un effet de carte, plus la cible qu'il vise. Un `damage` peut porter `hits`
/// coups, et, vers le héros, `pierce`, `perBuried`, `perCoin`, `perFault` et
/// `perContract` ; un `summon`
/// nomme l'ennemi qu'il invoque et le plus d'invoqués vivants (spec P-05 vague
/// 5, A14) ; un `bury`, les places de la fosse (biomes, vague 2, C1) ; un effet
/// vers un allié porte son sélecteur (bestiaire, vague 8, A1) ; un complément,
/// l'effet d'une riposte ou une Puissance vers soi ou vers tous les autres peut
/// être [fixed] (biomes, vague 3, E1, M62 ; vague 4, F6) ; les autres clés d'un effet de carte ne se lisent pas ici.
@immutable
class EnemyEffect {
  final CardEffect effect;
  final EnemyEffectTarget target;

  /// L'id de l'ennemi qu'un `summon` invoque ; nul sur tout autre effet.
  final String? enemyId;

  /// Le plus d'invoqués vivants d'un `summon`, ou les cartes que tient la fosse
  /// d'un `bury` ; nul sur tout autre effet.
  final int? max;

  /// La part de l'Armure du héros, de 1 à 100 %, que chaque coup d'un
  /// `damage` vers le héros ignore sans la consommer (spec P-05 vague 6,
  /// A27) ; nulle sur un coup ordinaire et sur tout autre effet.
  final int? pierce;

  /// Ce qu'un `damage` vers le héros gagne par carte dans la fosse (biomes,
  /// vague 2, C9), à la famille de son champ : arrondi d'abord, multiplié
  /// ensuite. Nul sur un coup ordinaire et sur tout autre effet.
  final int? perBuried;

  /// Ce qu'un `damage` vers le héros gagne par pièce du sac de son lanceur, en
  /// centièmes de dégât : 50 pour une demie, 100 pour un entier (biomes, vague
  /// 3, M57). Hors de toute échelle. Nul sur un coup ordinaire et sur tout autre
  /// effet.
  final int? perCoin;

  /// Ce qu'un `damage` vers le héros gagne par faute que compte son lanceur
  /// (biomes, vague 4, F12), à la famille de son champ : arrondi d'abord,
  /// multiplié ensuite. Une valeur effective n'en garde que le prix de la phase
  /// du lanceur. Nul sur un coup ordinaire et sur tout autre effet.
  final FaultPrice? perFault;

  /// Vrai si un `damage` vers le héros frappe une fois de plus par coup que ses
  /// Contrats ont donné à son lanceur (biomes, vague 4, F20).
  final bool perContract;

  /// Vrai si rien de cet effet ne suit la difficulté : il vaut ce que son
  /// fichier écrit, à tout acte (biomes, vague 3, M59, M67).
  final bool fixed;

  /// Où [fixed] s'écrit : ce que dit son refus.
  static const String fixedPlaces =
      "`fixed` ne se lit que sur le complément d'un coup, sur l'effet d'une "
      'riposte, ou sur une Puissance vers `self` ou `allies`';

  /// Le sélecteur d'un effet vers `ally` (vague 8, A1), exigé sur lui seul ;
  /// nul sur tout autre effet.
  final TargetSelector? select;

  const EnemyEffect(
    this.effect,
    this.target, {
    this.enemyId,
    this.max,
    this.pierce,
    this.perBuried,
    this.perCoin,
    this.perFault,
    this.perContract = false,
    this.fixed = false,
    this.select,
  });

  /// Les altérations à durée qu'un ennemi sait poser.
  static const Set<String> timedAfflictions = {
    'poison',
    'weakness',
    'vulnerable',
  };

  /// La table des effets qu'un ennemi sait lancer : l'unique déclaration, lue
  /// par le chargement, l'éditeur de contenu et les tests. Une ligne de plus
  /// demande aussi : pour une ligne `lead`, son genre dans [IntentKind.of] et
  /// ses lecteurs, et [IntentFollow.of] si elle suit aussi un coup
  /// ([CastableEffect.alsoFollows]) ; pour une ligne `follow`,
  /// [IntentFollow.of], ses visuels dans `IntentPips.followVisuals` et une
  /// stratégie dans l'interpréteur ennemi. Un coup perçant n'y a pas de
  /// ligne : il reste un `damage` (A27), de son genre propre.
  static const List<CastableEffect> castable = [
    CastableEffect('damage', EnemyEffectTarget.hero, role: CastableRole.lead),
    CastableEffect(
      'armor',
      EnemyEffectTarget.self,
      role: CastableRole.lead,
      alsoFollows: true,
    ),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.self,
      statusIds: {'might'},
      role: CastableRole.lead,
    ),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.hero,
      statusIds: timedAfflictions,
      role: CastableRole.follow,
      needsDuration: true,
    ),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.hero,
      statusIds: {'freeze', 'burn', 'shock'},
      role: CastableRole.follow,
      needsDuration: false,
    ),
    CastableEffect(
      'lifesteal',
      EnemyEffectTarget.self,
      role: CastableRole.follow,
    ),
    CastableEffect(
      'steal_gold',
      EnemyEffectTarget.hero,
      role: CastableRole.follow,
    ),
    // L'enterrement (biomes, vague 2, C1) : la carte marquée de la main du
    // héros part à la fosse.
    CastableEffect('bury', EnemyEffectTarget.hero, role: CastableRole.follow),
    CastableEffect(
      'break_armor',
      EnemyEffectTarget.hero,
      role: CastableRole.lead,
    ),
    CastableEffect(
      'summon',
      EnemyEffectTarget.self,
      role: CastableRole.lead,
    ),
    // Le soutien (vague 8, A4) : seul dans son intention, une cible par
    // intention ; pas d'Armure à un allié.
    CastableEffect('heal', EnemyEffectTarget.ally, role: CastableRole.lead),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.ally,
      statusIds: {'might'},
      role: CastableRole.lead,
    ),
    // L'aide à tous les autres (biomes, vague 4, F6) : seule dans son
    // intention ; elle ne fait pas de son lanceur un soutien.
    CastableEffect('armor', EnemyEffectTarget.allies, role: CastableRole.lead),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.allies,
      statusIds: {'might'},
      role: CastableRole.lead,
    ),
    // Le soin de soi (vague 9, A1) : seul dans son intention, sans sélecteur ;
    // il ne fait pas de son lanceur un soutien.
    CastableEffect('heal', EnemyEffectTarget.self, role: CastableRole.lead),
    // L'élan (vague 9, A4) : seul dans son intention, sans montant écrit.
    CastableEffect('wind_up', EnemyEffectTarget.self, role: CastableRole.lead),
    // La marque (vague 9, A10) : seule dans son intention ; sa durée, les
    // tours du héros au bout desquels elle frappe.
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.hero,
      statusIds: {'mark'},
      role: CastableRole.lead,
      needsDuration: true,
    ),
    // Le compte à rebours (vague 10, A15) : seul dans son intention, sans
    // montant écrit.
    CastableEffect(
      'countdown',
      EnemyEffectTarget.self,
      role: CastableRole.lead,
    ),
    // Le Festin (vague 10, A23) : seul dans son intention, sans montant écrit ;
    // il ne fait pas de son lanceur un soutien.
    CastableEffect('devour', EnemyEffectTarget.ally, role: CastableRole.lead),
    // Le sac qui crève (biomes, vague 3, M57) : le complément du coup qui le
    // lance, sans montant écrit.
    CastableEffect(
      'burst_sack',
      EnemyEffectTarget.self,
      role: CastableRole.follow,
    ),
    // Le reflet (biomes, vague 5, V6) : seul dans son intention, sans montant
    // écrit.
    CastableEffect('reflect', EnemyEffectTarget.hero, role: CastableRole.lead),
    // Le vol d'une carte (biomes, vague 5, V9) : le complément d'un coup, sans
    // montant écrit.
    CastableEffect(
      'steal_card',
      EnemyEffectTarget.hero,
      role: CastableRole.follow,
    ),
    // La Trahison (biomes, vague 5, V9) : seule dans son intention ; son montant
    // est celui du coup qu'elle donne sans carte volée.
    CastableEffect('betray', EnemyEffectTarget.hero, role: CastableRole.lead),
  ];

  /// Les effets sans montant écrit, chacun avec d'où vient ce montant.
  static const Map<String, String> _unvalued = {
    'wind_up': 'celui du coup qui le suit',
    'countdown': 'celui des tours qui restent',
    'devour': 'celui des PV de sa proie',
    'burst_sack': 'celui du sac entier',
    'reflect': 'celui des gestes retenus',
    'steal_card': 'celui d\'une seule carte',
  };

  /// Vrai pour un élan (bestiaire, vague 9, A4) : le tour où l'ennemi ne
  /// frappe pas et montre déjà le coup qui suit. Lu d'un fichier, il vaut 0 ;
  /// `EnemyInstance.effectiveIntentOf` lui donne le montant du coup.
  bool get isWindUp => effect.type == 'wind_up';

  /// Vrai pour un compte à rebours (bestiaire, vague 10, A15) : il montre les
  /// tours qui restent avant l'éclosion. Lu d'un fichier, il vaut 0 ;
  /// `EnemyInstance.effectiveEffect` lui donne ce nombre.
  bool get isCountdown => effect.type == 'countdown';

  /// Vrai pour un Festin (bestiaire, vague 10, A23) : le lanceur dévore un de
  /// ses petits. Lu d'un fichier, il vaut 0 ; `EnemyInstance.effectiveEffect`
  /// lui donne les PV de la proie visée.
  bool get isDevour => effect.type == 'devour';

  /// Vrai pour un reflet (biomes, vague 5, V6) : l'ennemi renvoie au héros les
  /// gestes de ses dernières cartes. Il vaut 0 ;
  /// `EnemyInstance.effectiveIntent` le déploie en ces gestes.
  bool get isReflect => effect.type == 'reflect';

  /// Vrai pour le vol d'une carte (biomes, vague 5, V9). Il vaut toujours 1.
  bool get isCardTheft => effect.type == 'steal_card';

  /// Vrai pour une Trahison (biomes, vague 5, V9) : l'ennemi joue contre le
  /// héros la carte qu'il lui a volée. `EnemyInstance.effectiveEffect` la change
  /// en ce que fait cette carte.
  bool get isBetrayal => effect.type == 'betray';

  /// Vrai pour une marque (bestiaire, vague 9, A10) : un statut à échéance posé
  /// sur le héros, qui frappe au bout de `duration` de ses tours.
  bool get isMark =>
      effect.type == 'apply_status' && effect.statusId == 'mark';

  /// Vrai pour une Puissance que le lanceur se donne, ou donne à tous les
  /// autres : les seuls effets de tête qui peuvent être [fixed].
  bool get isLeadMight =>
      effect.type == 'apply_status' &&
      effect.statusId == 'might' &&
      (target == EnemyEffectTarget.self || target == EnemyEffectTarget.allies);

  /// Vrai pour un enterrement (biomes, vague 2, C1) : la carte marquée part à
  /// la fosse, qui en tient [max].
  bool get isBury => effect.type == 'bury';

  /// Vrai pour un sac qui crève (biomes, vague 3, M57). Il vaut toujours 1 : un
  /// sac, tout entier.
  bool get isSackBurst => effect.type == 'burst_sack';

  /// Ce que [coins] pièces ajoutent à chaque coup, à la demie vers le haut
  /// (biomes, vague 3, M57) ; 0 sans [perCoin].
  int coinBonus(int coins) => (coins * (perCoin ?? 0) + 50) ~/ 100;

  /// La ligne de [castable] qui admet cet effet ; nulle hors de la table.
  CastableEffect? get line =>
      castable.where((line) => line.admits(this)).firstOrNull;

  static const List<String> _admittedKeys = [
    'type',
    'value',
    'statusId',
    'duration',
    'hits',
    'target',
    'enemyId',
    'max',
    'pierce',
    'perBuried',
    'perCoin',
    'perFault',
    'perContract',
    'fixed',
    'select',
  ];

  /// Lit un effet d'ennemi. Refuse, dans l'ordre : une clé hors des clés
  /// admises, `target` absente ou inconnue, toute clé d'un élan, d'un compte à
  /// rebours, d'un sac qui crève, d'un reflet, d'un vol de carte ou d'un Festin
  /// autre que `type`, `target` et, pour ce dernier, `select` (vague 9, A4 ;
  /// vague 10, A15, A23), `ally` sans `select`, `select`
  /// hors d'un effet vers `ally` ou fautif (`TargetSelector.fromJson`), un
  /// Festin réglé sur autre chose que `strongest` (vague 10, A23),
  /// `statusId` ou `duration` sur un effet qui n'est pas `apply_status`,
  /// `enemyId` hors d'un `summon`, `max` hors d'un `summon` ou d'un `bury`, l'un
  /// d'eux sans ce qu'il exige, `pierce`, `perBuried`, `perCoin`, `perFault` ou
  /// `perContract` hors d'un `damage` vers le héros, `pierce` hors de 1 à 100,
  /// `perBuried` ou `perCoin` sous 1, un `perFault` fautif
  /// ([FaultPrice.fromJson]), `perContract` ou `fixed` autre que `true`, puis
  /// tout effet absent de [castable].
  factory EnemyEffect.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          "clé `$key` refusée sur un effet d'ennemi — admises : "
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final rawTarget = json['target'];
    if (rawTarget == null) {
      throw const FormatException(
        "`target` est exigée sur un effet d'ennemi : "
        '${EnemyEffectTarget.quoted}',
      );
    }
    final target = EnemyEffectTarget.values
        .where((t) => t.name == rawTarget)
        .firstOrNull;
    if (target == null) {
      throw FormatException(
        'cible `$rawTarget` inconnue : ${EnemyEffectTarget.quoted}',
      );
    }
    final type = json['type'];
    final shown = _unvalued[type];
    if (shown != null) {
      final admitted = ['type', 'target', if (type == 'devour') 'select'];
      for (final key in json.keys) {
        if (admitted.contains(key)) continue;
        throw FormatException(
          'clé `$key` refusée sur `$type` — admises : '
          '${admitted.map((k) => '`$k`').join(', ')} ; son montant est $shown',
        );
      }
    }
    final isAlly = target == EnemyEffectTarget.ally;
    if (isAlly && !json.containsKey('select')) {
      throw const FormatException(
        '`ally` exige `select` : le sélecteur qui désigne l\'allié',
      );
    }
    if (!isAlly && json.containsKey('select')) {
      throw const FormatException(
        '`select` ne se lit que sur un effet vers `ally`',
      );
    }
    final select = isAlly ? TargetSelector.fromJson(json['select']) : null;
    if (type == 'devour' &&
        select != null &&
        select.rule != TargetRule.strongest) {
      throw FormatException(
        '`devour` ne se règle que sur `strongest` — reçu `${select.rule.key}`',
      );
    }
    if (json['type'] != 'apply_status') {
      for (final key in const ['statusId', 'duration']) {
        if (json.containsKey(key)) {
          throw FormatException(
            "clé `$key` refusée sur un effet `${json['type']}` d'ennemi — "
            'elle ne se lit que sur `apply_status`',
          );
        }
      }
    }
    final isSummon = type == 'summon';
    final isBury = type == 'bury';
    if (!isSummon &&
        (json.containsKey('enemyId') || (!isBury && json.containsKey('max')))) {
      throw const FormatException(
        '`enemyId` et `max` ne se lisent que sur `summon`, `max` aussi sur '
        '`bury`',
      );
    }
    final enemyId = json['enemyId'];
    final max = json['max'];
    if (isSummon && (enemyId is! String || max is! int)) {
      throw const FormatException('`summon` exige `enemyId` et `max`');
    }
    if (isBury && (max is! int || max < 1)) {
      throw FormatException(
        '`bury` exige `max`, les cartes que tient la fosse, au moins 1 — '
        'reçu `$max`',
      );
    }
    final pierce = json['pierce'];
    if (json.containsKey('pierce')) {
      if (json['type'] != 'damage' || target != EnemyEffectTarget.hero) {
        throw const FormatException(
          '`pierce` ne se lit que sur un `damage` vers `hero`',
        );
      }
      if (pierce is! int || pierce < 1 || pierce > 100) {
        throw FormatException(
          "`pierce` est la part de l'Armure ignorée, de 1 à 100 — reçu $pierce",
        );
      }
    }
    final perBuried = json['perBuried'];
    if (json.containsKey('perBuried')) {
      if (type != 'damage' || target != EnemyEffectTarget.hero) {
        throw const FormatException(
          '`perBuried` ne se lit que sur un `damage` vers `hero`',
        );
      }
      if (perBuried is! int || perBuried < 1) {
        throw FormatException(
          '`perBuried` est ce que le coup gagne par carte enterrée, au moins 1 '
          '— reçu `$perBuried`',
        );
      }
    }
    final perCoin = json['perCoin'];
    if (json.containsKey('perCoin')) {
      if (type != 'damage' || target != EnemyEffectTarget.hero) {
        throw const FormatException(
          '`perCoin` ne se lit que sur un `damage` vers `hero`',
        );
      }
      if (perCoin is! int || perCoin < 1) {
        throw FormatException(
          '`perCoin` est ce que le coup gagne par pièce volée, en centièmes, au '
          'moins 1 — reçu `$perCoin`',
        );
      }
    }
    FaultPrice? perFault;
    if (json.containsKey('perFault')) {
      if (type != 'damage' || target != EnemyEffectTarget.hero) {
        throw const FormatException(
          '`perFault` ne se lit que sur un `damage` vers `hero`',
        );
      }
      perFault = FaultPrice.fromJson(json['perFault']);
    }
    final perContract = json.containsKey('perContract');
    if (perContract) {
      if (type != 'damage' || target != EnemyEffectTarget.hero) {
        throw const FormatException(
          '`perContract` ne se lit que sur un `damage` vers `hero`',
        );
      }
      if (json['perContract'] != true) {
        throw FormatException(
          "`perContract` ne s'écrit que `true` — reçu "
          '`${json['perContract']}`',
        );
      }
    }
    final fixed = json.containsKey('fixed');
    if (fixed && json['fixed'] != true) {
      throw FormatException(
        "`fixed` ne s'écrit que `true` — reçu `${json['fixed']}`",
      );
    }
    final effect = EnemyEffect(
      shown != null
          ? CardEffect(
              type: type as String,
              value: const ['burst_sack', 'steal_card'].contains(type) ? 1 : 0,
            )
          : CardEffect.fromJson(json),
      target,
      enemyId: enemyId as String?,
      max: max as int?,
      pierce: pierce as int?,
      perBuried: perBuried as int?,
      perCoin: perCoin as int?,
      perFault: perFault,
      perContract: perContract,
      fixed: fixed,
      select: select,
    );
    final line = effect.line;
    if (line == null) {
      final status = effect.effect.statusId;
      throw FormatException(
        '`${effect.effect.type}`${status == null ? '' : ' (`$status`)'} '
        "vers `${target.name}` n'est pas un effet d'ennemi — admis : "
        '${castable.map((line) => line.label).join(', ')}',
      );
    }
    _checkLine(effect, line);
    return effect;
  }

  /// Les refus que [line] ajoute à son admission : la durée d'un statut posé
  /// sur le héros, la borne de la valeur d'un vol de vie ou d'or, de l'Armure
  /// brisée, du délai d'une marque, du nombre d'invoqués et d'invocations, la
  /// seule carte qu'enterre un coup.
  static void _checkLine(EnemyEffect effect, CastableEffect line) {
    final duration = effect.effect.duration;
    final prefix = '`apply_status` (`${effect.effect.statusId}`) vers `hero`';
    if (line.needsDuration == true && duration == null) {
      throw FormatException('$prefix exige `duration`');
    }
    if (line.needsDuration == false && duration != null) {
      throw FormatException(
        '$prefix refuse `duration` : une charge se pose par sa règle',
      );
    }
    final value = effect.effect.value;
    if (line.type == 'lifesteal' && (value < 1 || value > 100)) {
      throw FormatException(
        '`lifesteal` : `value` est un pourcentage, de 1 à 100 — reçu $value',
      );
    }
    if (line.type == 'steal_gold' && value < 1) {
      throw FormatException(
        "`steal_gold` : `value` est un nombre d'or, au moins 1 — reçu $value",
      );
    }
    if (effect.isBury && value != 1) {
      throw FormatException(
        '`bury` : `value` est 1, une seule carte est marquée — reçu $value',
      );
    }
    final status = effect.effect.statusId;
    final label = status == null ? '`${line.type}`' : '`${line.type}` (`$status`)';
    if (const ['damage', 'armor', 'apply_status', 'heal', 'betray']
            .contains(line.type) &&
        value < 1) {
      throw FormatException(
        '$label : `value` est lue par les familles, au moins 1 — reçu $value',
      );
    }
    if ((status == 'weakness' || status == 'vulnerable') &&
        duration != null &&
        duration < 1) {
      throw FormatException(
        '$label : `duration` est lue par les familles, au moins 1 — '
        'reçu $duration',
      );
    }
    if (effect.isMark && duration! < 1) {
      throw FormatException(
        '$label : `duration` compte les tours du porteur, au moins 1 — '
        'reçu $duration',
      );
    }
    if (line.type == 'break_armor' && value < 1) {
      throw FormatException(
        "`break_armor` : `value` est l'Armure retirée, au moins 1 — reçu $value",
      );
    }
    if (line.type == 'summon') {
      final max = effect.max!;
      if (max < 1) {
        throw FormatException(
          "`summon` : `max` est le nombre d'invoqués vivants, au moins 1 — "
          'reçu $max',
        );
      }
      if (value < 1 || value > max) {
        throw FormatException(
          '`summon` : `value` invocations par lancer, de 1 à `max` ($max) — '
          'reçu $value',
        );
      }
    }
  }

  Map<String, dynamic> toJson() => {
        if (_unvalued.containsKey(effect.type))
          'type': effect.type
        else
          ...effect.toJson(),
        'enemyId': ?enemyId,
        'max': ?max,
        'pierce': ?pierce,
        'perBuried': ?perBuried,
        'perCoin': ?perCoin,
        'perFault': ?perFault?.toJson(),
        if (perContract) 'perContract': true,
        if (fixed) 'fixed': true,
        'target': target.name,
        'select': ?select?.toJson(),
      };

  /// Cet élan, à la valeur et aux coups de [blow], le coup qui le suit
  /// (vague 9, A5), et à ce que chaque pièce, chaque faute et chaque Contrat y
  /// pèsent.
  EnemyEffect announcing(EnemyEffect blow) => EnemyEffect(
        CardEffect(
          type: effect.type,
          value: blow.effect.value,
          hits: blow.effect.hits,
        ),
        target,
        perCoin: blow.perCoin,
        perFault: blow.perFault,
        perContract: blow.perContract,
      );

  /// Cet effet, les champs donnés remplacés, tout le reste gardé.
  EnemyEffect _with({
    CardEffect? effect,
    int? pierce,
    int? perBuried,
    FaultPrice? perFault,
  }) =>
      EnemyEffect(
        effect ?? this.effect,
        target,
        enemyId: enemyId,
        max: max,
        pierce: pierce ?? this.pierce,
        perBuried: perBuried ?? this.perBuried,
        perCoin: perCoin,
        perFault: perFault ?? this.perFault,
        perContract: perContract,
        fixed: fixed,
        select: select,
      );

  EnemyEffect withValue(int value) =>
      _with(effect: effect.copyWithValue(value));

  /// Cet effet, frappant [hits] fois.
  EnemyEffect withHits(int hits) => withScaledFields(
        (field, value) => field == 'hits' ? hits : value,
      );

  /// Cet effet, le prix d'une faute réduit à celui de la phase [phase] (biomes,
  /// vague 4, F12) ; le même sans [perFault].
  EnemyEffect atPhase(int phase) {
    final perFault = this.perFault;
    return perFault == null
        ? this
        : _with(perFault: FaultPrice.flat(perFault.at(phase)));
  }

  /// Cet effet, chacun de ses champs chiffrés — `value`, `duration`, `hits`,
  /// `pierce`, `perBuried`, `perFault`, sous le nom que la table des familles
  /// leur donne (spec P-05 vague 7, A17) — passé par [scale] ; un champ absent le
  /// reste, tout le reste est gardé, [perCoin] compris, qu'aucune famille ne lit.
  EnemyEffect withScaledFields(int Function(String field, int value) scale) {
    final duration = effect.duration;
    final pierce = this.pierce;
    final perBuried = this.perBuried;
    return _with(
      effect: CardEffect(
        type: effect.type,
        value: scale('value', effect.value),
        statusId: effect.statusId,
        duration: duration == null ? null : scale('duration', duration),
        hits: scale('hits', effect.hits),
        mightRatio: effect.mightRatio,
        scaleWith: effect.scaleWith,
      ),
      pierce: pierce == null ? null : scale('pierce', pierce),
      perBuried: perBuried == null ? null : scale('perBuried', perBuried),
      perFault: perFault?.scaled((price) => scale('perFault', price)),
    );
  }
}

/// Le genre d'une intention, d'où se lisent son icône et son libellé.
enum IntentKind {
  quickAttack,
  attack,
  heavyAttack,
  devastatingAttack,

  /// Un coup qui ignore l'armure, à tout total : sa pastille a son icône
  /// propre et la couleur du palier de son total (spec P-05 vague 6, A29).
  piercingAttack,
  defend,
  buff,
  breakArmor,
  summon,

  /// Un soin rendu à un allié (vague 8, A17) ou à soi (vague 9, A25) : le cœur
  /// rose.
  heal,

  /// L'élan (vague 9, A27) : le sablier ambre, au montant du coup qui suit.
  windUp,

  /// La marque posée sur le héros (vague 9, A26) : son montant nu, en rouge.
  mark,

  /// Le compte à rebours d'une éclosion (vague 10, A38) : le sablier ambre, aux
  /// tours qui restent.
  countdown,

  /// Le Festin (vague 10, A38) : le cœur rose, aux PV de la proie.
  devour,

  /// Le reflet (biomes, vague 5, V8) : l'œil gris tant qu'il n'a rien à
  /// renvoyer ; déployé, ses gestes ont les pastilles des leurs.
  reflect;

  /// Les seuils de dégâts qui séparent les quatre paliers d'attaque : écrits
  /// ici et nulle part ailleurs.
  static const List<int> attackThresholds = [6, 12, 20];

  static const List<IntentKind> _attackTiers = [
    quickAttack,
    attack,
    heavyAttack,
    devastatingAttack,
  ];

  /// Le palier d'attaque de [damage] dégâts, d'après [attackThresholds].
  static IntentKind ofDamage(int damage) =>
      _attackTiers[attackThresholds.where((t) => t <= damage).length];

  /// Le genre d'un effet d'ennemi, une Trahison étant le coup que son fichier
  /// écrit ; lève une [ArgumentError] si aucun genre
  /// ne lui est donné : toute ligne de [EnemyEffect.castable] en exige un.
  static IntentKind of(EnemyEffect effect) {
    switch (effect.effect.type) {
      case 'damage' when effect.pierce != null:
        return piercingAttack;
      case 'damage' || 'betray':
        return ofDamage(effect.effect.value * effect.effect.hits);
      case 'armor':
        return defend;
      case 'break_armor':
        return breakArmor;
      case 'summon':
        return summon;
      case 'heal':
        return heal;
      case 'wind_up':
        return windUp;
      case 'countdown':
        return countdown;
      case 'devour':
        return devour;
      case 'reflect':
        return reflect;
      case 'apply_status' when effect.effect.statusId == 'might':
        return buff;
      case 'apply_status' when effect.isMark:
        return mark;
    }
    throw ArgumentError.value(
      effect.effect.type,
      'effect',
      "aucun genre d'intention pour cet effet",
    );
  }
}

/// Le genre du complément d'un coup, d'où se lisent sa phrase et sa pastille.
enum IntentFollow {
  afflict,
  drain,
  steal,
  cover,

  /// L'enterrement de la carte marquée (biomes, vague 2, C8) : sa phrase suit
  /// celle du coup, sa pastille est la pelle.
  bury,

  /// Le sac qui crève (biomes, vague 3, M57) : sa phrase suit celle du coup.
  burst,

  /// Le vol d'une carte (biomes, vague 5, V9) : sa phrase suit celle du coup.
  stealCard;

  /// Le genre d'un complément ; lève une [ArgumentError] pour tout autre
  /// effet : toute ligne `follow` de [EnemyEffect.castable], et toute ligne
  /// [CastableEffect.alsoFollows], en exige un.
  static IntentFollow of(EnemyEffect effect) {
    switch (effect.effect.type) {
      case 'apply_status'
          when effect.target == EnemyEffectTarget.hero && !effect.isMark:
        return afflict;
      case 'lifesteal':
        return drain;
      case 'steal_gold':
        return steal;
      case 'bury':
        return bury;
      case 'burst_sack':
        return burst;
      case 'steal_card':
        return stealCard;
      case 'armor' when effect.target == EnemyEffectTarget.self:
        return cover;
    }
    throw ArgumentError.value(
      effect.effect.type,
      'effect',
      "aucun genre de complément pour cet effet",
    );
  }
}
