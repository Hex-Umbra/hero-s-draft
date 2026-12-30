import 'dart:math' as math;

import '../../services/audio/audio_source.dart';
import '../enemy_intent.dart';
import '../enemy_trait.dart';
import 'contract_data.dart';
import 'enemy_call.dart';
import 'enemy_collapse.dart';
import 'enemy_dialogues.dart';
import 'enemy_hatching.dart';
import 'enemy_look.dart';
import 'enemy_parts.dart';
import 'enemy_phase_data.dart';
import 'enemy_piece.dart';
import 'enemy_scenes.dart';
import 'sprite_facing.dart';
import 'taken_hero.dart';

/// L'invocation résolue d'un invocateur (spec P-05 vague 5, A15) : l'ennemi
/// qu'il invoque, et le plus d'invoqués vivants.
class SummonLink {
  final EnemyData enemy;
  final int max;

  const SummonLink(this.enemy, this.max);
}

class EnemyData implements AudioSource {
  final String id;
  final String nameEn;
  final String nameFr;

  /// Son pluriel, lu par la seule règle de la fiche d'un invocateur (B180) :
  /// nuls ensemble, et le registre exige celui d'un invoqué `can_summon`.
  final String? namePluralEn;
  final String? namePluralFr;
  final int maxHp;
  final int baseDamage;

  /// Son sprite à la racine, vide avec [byHeroClass] : ce qui se montre se lit
  /// par [spriteAt].
  final String spritePath;

  /// L'ombre du sprite, un PNG de même taille que lui (spec P-05 vague 3 bis,
  /// A3) : elle se dessine sous la créature, n'entre ni dans son masque ni
  /// dans son contour. Obligatoire dans `enemy.json` ; la valeur par défaut ne
  /// sert qu'aux constructions écrites en code.
  final String shadowPath;

  /// Où regarde son sprite, la clé `facing` (biomes, vague 3, M63) ; de face
  /// sans elle, et jamais retourné.
  final SpriteFacing facing;

  /// La pièce de son sprite qui balance, une cloche, et le corps sans elle
  /// (biomes, vague 2, C46) : deux images au cadre du sprite, les clés
  /// `swingPath` et `stillPath` ; nulle, rien ne balance.
  final ({String swingPath, String stillPath})? swing;

  /// Son allure face à chaque classe de héros, par id de classe (biomes, vague
  /// 5, V22), le bloc `byHeroClass` ; vide, il n'en a qu'une. Elle se lit par
  /// [lookFor].
  final Map<String, EnemyLook> byHeroClass;

  /// L'image du tourbillon que chaque allure place : ses poses, carrées, sur une
  /// seule ligne. Nulle sans tourbillon.
  final String? vortexPath;

  /// Ses pièces de décor, le bloc `pieces`, dans l'ordre de leur dessin
  /// (biomes, vague 3, E23) ; vide sans elles.
  final List<EnemyPiece> pieces;
  final int tier;
  final int critChance;

  /// Le lieu dont il est le boss, nul pour un ennemi ordinaire : un boss
  /// n'ouvre qu'un nœud de boss, qui le nomme. Il n'a ni tier ni place.
  final String? boss;

  /// La tête d'un boss, l'image `head.png` de son dossier, que la carte montre
  /// sur son nœud (bestiaire, vague 10, A40) : exigée sur un boss, refusée
  /// sur tout autre.
  final String? headPath;

  /// La classe du héros vainqueur qu'il est devenu (biomes, vague 7, H1), la clé
  /// `heirOf` : nulle pour tout autre ennemi. Le registre juge la classe et le
  /// lieu (`heirFaults`).
  final String? heirOf;

  /// Ce héros au moment où les fils le prennent (biomes, vague 7, H17), le bloc
  /// `taken` de son fichier : exigé avec [heirOf], refusé sans.
  final TakenHero? taken;

  /// Les biomes où il vit, par l'id de leur lieu, distincts (biomes, vague 1,
  /// L10) : exigés au registre d'un ennemi ordinaire (`enemyLocationFaults`),
  /// vides pour un boss et pour un [summonedOnly], que rien ne tire.
  final List<String> locations;

  /// Vrai s'il n'entre qu'invoqué : jamais tiré à la composition.
  final bool summonedOnly;

  /// Vrai si son nom français est féminin, la clé `feminine_fr` : « une » devant
  /// lui dans une phrase, « un » sinon (bestiaire, vague 10).
  final bool feminineFr;

  /// Le genre que lisent les textes français qui s'accordent avec lui, leur
  /// `{gender, select, …}`.
  String get genderFr => feminineFr ? 'feminine' : 'other';

  /// La place qu'il prend sur le plateau : une entière, ou une demie (spec
  /// P-05 vague 4, A1). La composition et le plateau la comptent.
  final double place;

  /// Les places admises au chargement.
  static const List<double> places = [1.0, 0.5];

  /// Le cycle des intentions, dans l'ordre (A2). Le chargement en exige une
  /// au moins (A10), sauf de la pièce d'un [collapse] (biomes, vague 2, C2) et
  /// du porteur de [parts] (vague 4, F3), qui n'en écrivent pas : un ennemi sans
  /// intention ne fait rien.
  final List<EnemyIntent> intents;

  /// La part de ses valeurs qu'il joue dans sa première phase, en % (biomes,
  /// vague 5, V3) : 100 sans la clé `share`. Chaque phase écrit la sienne.
  final int share;

  /// Les tours qu'il passe étourdi en entrant (biomes, vague 6, W14) ; 0 sans la
  /// clé `stun`. Chaque phase écrit les siens.
  final int stun;

  /// Les ennemis tirés au sort qu'il fait entrer avec lui (biomes, vague 6, W18,
  /// W20) ; nul sans la clé `call`. Chaque phase écrit les siens.
  final EnemyCall? call;

  /// Ses phases après la première, dans l'ordre de leurs seuils décroissants
  /// (bestiaire, vague 6, A1) : la phase 0 est la racine [intents], la phase
  /// `i` est `phases[i - 1]`. Vide pour l'ennemi d'aujourd'hui. Deux phases
  /// sœurs partagent un seuil, celle qui veut un petit d'abord (vague 10, A16).
  final List<EnemyPhaseData> phases;

  /// Son éclosion (bestiaire, vague 10, A11) : la dernière entrée de `phases`
  /// de son fichier quand elle porte `afterTurns`, lue à part, hors de
  /// [phases], qui n'a que des seuils de PV ; nulle s'il n'éclôt pas.
  final EnemyHatching? hatching;

  /// Sa chute en pièces (biomes, vague 2, C1), le bloc `collapse` de son
  /// fichier ; nulle s'il meurt à sa première chute.
  final EnemyCollapse? collapse;

  /// Ses parties (biomes, vague 4, F3), le bloc `parts` de son fichier ; nulles
  /// s'il se bat lui-même.
  final EnemyParts? parts;

  /// Ce qu'il dit à l'ouverture et à la fin du combat (biomes, vague 6, W35), le
  /// bloc `dialogues` de son fichier ; nul, il se tait.
  final EnemyDialogues? dialogues;

  /// Ses traits : des effets permanents qu'il porte dès le début du combat, au
  /// plus un par genre (spec P-05 vague 4, §4.3).
  final List<EnemyTrait> traits;

  /// Son invocation, résolue au registre par `resolveSummons` (A15) : jamais
  /// lue d'un fichier ; nulle s'il n'invoque pas, ou avant la résolution. La
  /// composition, le prix et l'empreinte la lisent sans registre.
  final SummonLink? summon;

  /// Les espèces que ses phases font entrer (bestiaire, vague 10, A18), celle
  /// qu'il devient en éclosant (A14), celles de ses pièces ([collapse]) et de
  /// ses membres ([parts]), par id, résolues au registre par `resolveSummons` :
  /// jamais lues d'un fichier ; vides sans rien de tout cela, ou avant la
  /// résolution.
  final Map<String, EnemyData> entrants;

  /// Ses scènes en images (biomes, vague 6, W32), que le registre lit dans son
  /// dossier `scenes/` : jamais dans son fichier ; nulles s'il garde son sprite
  /// et ses gestes.
  final EnemyScenes? scenes;
  @override
  final String? sfx; // Identifiant de son propre a l'ennemi (voir audio.json)

  @override
  String? get animation => null;

  const EnemyData({
    required this.id,
    this.nameEn = '',
    this.nameFr = '',
    this.namePluralEn,
    this.namePluralFr,
    required this.maxHp,
    required this.baseDamage,
    required this.spritePath,
    this.shadowPath = '',
    this.facing = SpriteFacing.front,
    this.swing,
    this.byHeroClass = const {},
    this.vortexPath,
    this.pieces = const [],
    this.tier = 1,
    this.critChance = 0,
    this.boss,
    this.headPath,
    this.heirOf,
    this.taken,
    this.locations = const [],
    this.summonedOnly = false,
    this.feminineFr = false,
    this.place = 1.0,
    this.intents = const [],
    this.share = 100,
    this.stun = 0,
    this.call,
    this.phases = const [],
    this.hatching,
    this.collapse,
    this.parts,
    this.dialogues,
    this.traits = const [],
    this.sfx,
  })  : summon = null,
        entrants = const {},
        scenes = null;

  /// Le seul constructeur de copie : toute copie garde chaque champ de
  /// [source] qu'elle ne remplace pas, l'invocation et les entrants résolus
  /// compris.
  EnemyData._copy(
    EnemyData source, {
    List<EnemyTrait>? traits,
    SummonLink? summon,
    Map<String, EnemyData>? entrants,
    EnemyScenes? scenes,
    int? maxHp,
  })  : id = source.id,
        nameEn = source.nameEn,
        nameFr = source.nameFr,
        namePluralEn = source.namePluralEn,
        namePluralFr = source.namePluralFr,
        maxHp = maxHp ?? source.maxHp,
        baseDamage = source.baseDamage,
        spritePath = source.spritePath,
        shadowPath = source.shadowPath,
        facing = source.facing,
        swing = source.swing,
        byHeroClass = source.byHeroClass,
        vortexPath = source.vortexPath,
        pieces = source.pieces,
        tier = source.tier,
        critChance = source.critChance,
        boss = source.boss,
        headPath = source.headPath,
        heirOf = source.heirOf,
        taken = source.taken,
        locations = source.locations,
        summonedOnly = source.summonedOnly,
        feminineFr = source.feminineFr,
        place = source.place,
        intents = source.intents,
        share = source.share,
        stun = source.stun,
        call = source.call,
        phases = source.phases,
        hatching = source.hatching,
        collapse = source.collapse,
        parts = source.parts,
        dialogues = source.dialogues,
        traits = traits ?? source.traits,
        summon = summon ?? source.summon,
        entrants = entrants ?? source.entrants,
        scenes = scenes ?? source.scenes,
        sfx = source.sfx;

  /// Le même ennemi, d'autres traits.
  EnemyData withTraits(List<EnemyTrait> traits) =>
      EnemyData._copy(this, traits: traits);

  /// Le même ennemi, son invocation résolue.
  EnemyData withSummon(SummonLink summon) =>
      EnemyData._copy(this, summon: summon);

  /// Le même ennemi, ses scènes lues.
  EnemyData withScenes(EnemyScenes scenes) =>
      EnemyData._copy(this, scenes: scenes);

  /// Le même ennemi, les entrants de ses phases résolus.
  EnemyData withEntrants(Map<String, EnemyData> entrants) =>
      EnemyData._copy(this, entrants: entrants);

  /// Le même porteur de [parts], ses [members] résolus : ses PV sont la somme
  /// des leurs (biomes, vague 4, F3).
  EnemyData withMembers(List<EnemyData> members) => EnemyData._copy(
        this,
        entrants: {
          ...entrants,
          for (final member in members) member.id: member,
        },
        maxHp: members.fold<int>(0, (sum, member) => sum + member.maxHp),
      );

  /// Les espèces de ses membres, dans l'ordre de [parts] ; vide sans parties,
  /// ou avant la résolution.
  List<EnemyData> get members =>
      [for (final id in parts?.members ?? const <String>[]) ?entrants[id]];

  /// Les intentions de toutes ses listes, la racine puis chaque phase, son
  /// ouverture d'abord (A10), et enfin la rive de sa traversée (biomes, vague 5,
  /// V18) : ce que lisent l'invocation, le prix et les parcours des lecteurs.
  Iterable<EnemyIntent> get allIntents =>
      [..._everyIntent(intents, phases), ?crossing?.landing];

  /// Vrai s'il porte une loi (biomes, vague 4, F10) : une de ses intentions
  /// interdit un type de cartes.
  bool get bearsLaw => allIntents.any((intent) => intent.forbids != null);

  static List<EnemyIntent> _everyIntent(
    List<EnemyIntent> intents,
    List<EnemyPhaseData> phases,
  ) =>
      [
        ...intents,
        for (final phase in phases) ...[...phase.opening, ...phase.intents],
      ];

  /// La liste de la phase [phase] : la racine à 0, `phases[phase - 1]` après.
  List<EnemyIntent> intentsAt(int phase) =>
      phase == 0 ? intents : phases[phase - 1].intents;

  /// L'ouverture de la phase [phase], jouée une fois avant [intentsAt] (vague
  /// 10, A17) ; la racine n'en a pas.
  List<EnemyIntent> openingAt(int phase) =>
      phase == 0 ? const [] : phases[phase - 1].opening;

  /// La part de ses valeurs qu'il joue dans la phase [phase], en % (biomes,
  /// vague 5, V3).
  int shareAt(int phase) => phase == 0 ? share : phases[phase - 1].share;

  /// Son allure face à un héros de la classe [heroClass] : le seul choix de
  /// [byHeroClass], que lisent le combat et la carte du monde. Lève sur une
  /// classe sans allure : le chargement les exige toutes.
  EnemyLook lookFor(String? heroClass) => byHeroClass.isEmpty
      ? EnemyLook(
          spritePath: spritePath,
          shadowPath: shadowPath,
          headPath: headPath,
        )
      : byHeroClass[heroClass] ??
          (throw StateError('`$id` : aucune allure pour la classe `$heroClass`'));

  /// Le sprite et l'ombre de la phase [phase] : ceux de la plus proche phase,
  /// elle comprise, qui en écrit, la racine au bout (A12), à l'allure que voit
  /// un héros de la classe [heroClass].
  ({String spritePath, String shadowPath}) spriteAt(
    int phase, {
    required String? heroClass,
  }) {
    for (var i = phase; i > 0; i--) {
      final written = phases[i - 1];
      if (written.spritePath != null) {
        return (spritePath: written.spritePath!, shadowPath: written.shadowPath!);
      }
    }
    final look = lookFor(heroClass);
    return (spritePath: look.spritePath, shadowPath: look.shadowPath);
  }

  /// Où regarde le sprite de la phase [phase] (biomes, vague 3, M63) : le sens
  /// se lit où ce sprite s'écrit, de face sans la clé `facing`.
  SpriteFacing facingAt(int phase) {
    for (var i = phase; i > 0; i--) {
      if (phases[i - 1].spritePath != null) return phases[i - 1].facing;
    }
    return facing;
  }

  /// La pièce qui balance à la phase [phase] : celle du sprite de la racine,
  /// nulle sous celui qu'une phase écrit.
  ({String swingPath, String stillPath})? swingAt(int phase) =>
      (phases.take(phase).map((phase) => phase.spritePath).nonNulls.lastOrNull ??
                  spritePath) ==
              spritePath
          ? swing
          : null;

  /// Ses sprites et leurs ombres, la racine, ou l'allure de chaque classe, puis
  /// chaque phase qui en écrit (A12) : ce que le registre précharge et mesure, et
  /// ce que le contrôle des sprites parcourt.
  Iterable<({String spritePath, String shadowPath})> get allSprites => [
        if (byHeroClass.isEmpty)
          (spritePath: spritePath, shadowPath: shadowPath),
        for (final look in byHeroClass.values)
          (spritePath: look.spritePath, shadowPath: look.shadowPath),
        for (final phase in phases)
          if (phase.spritePath != null)
            (spritePath: phase.spritePath!, shadowPath: phase.shadowPath!),
      ];

  /// Vrai s'il est un soutien (bestiaire, vague 8, A3) : une de ses listes,
  /// phases comprises, porte un effet vers un allié, hors d'un Festin, qui n'en
  /// aide aucun (vague 10, A23). Un soutien n'est jamais l'allié d'un autre.
  bool get isSupport => allIntents.any(
        (intent) => intent.effects.any((effect) =>
            effect.target == EnemyEffectTarget.ally && !effect.isDevour),
      );

  /// Son sac ; nul sans trait `sack`.
  SackTrait? get sack => traits.whereType<SackTrait>().firstOrNull;

  /// Ses Contrats ; nuls sans trait `contracts`.
  ContractsTrait? get contracts =>
      traits.whereType<ContractsTrait>().firstOrNull;

  /// Son miroir ; nul sans trait `mirror`.
  MirrorTrait? get mirror => traits.whereType<MirrorTrait>().firstOrNull;

  /// Son vol ; nul sans trait `theft`.
  TheftTrait? get theft => traits.whereType<TheftTrait>().firstOrNull;

  /// Sa Séduction ; nulle sans trait `seduction`.
  SeductionTrait? get seduction =>
      traits.whereType<SeductionTrait>().firstOrNull;

  /// Son Recommencement ; nul sans trait `rewind`.
  RewindTrait? get rewind => traits.whereType<RewindTrait>().firstOrNull;

  /// Vrai s'il porte le trait `guarded`.
  bool get bearsGuard => traits.any((trait) => trait is GuardedTrait);

  /// Sa traversée ; nulle sans trait `crossing`.
  CrossingTrait? get crossing => traits.whereType<CrossingTrait>().firstOrNull;

  /// L'invocation que ses intentions écrivent, toutes listes comprises :
  /// l'unique couple `enemyId`, `max` de ses `summon` ; nulle s'il n'en lance
  /// aucun.
  ({String enemyId, int max})? get summonSpec {
    for (final intent in allIntents) {
      for (final effect in intent.effects) {
        if (effect.effect.type == 'summon') {
          return (enemyId: effect.enemyId!, max: effect.max!);
        }
      }
    }
    return null;
  }

  /// Les cartes que tient la fosse que ses intentions creusent, toutes listes
  /// comprises : l'unique `max` de ses `bury` ; nul s'il n'enterre rien.
  int? get pitSize => _pitSizes(allIntents).firstOrNull;

  static Set<int> _pitSizes(Iterable<EnemyIntent> intents) => {
        for (final intent in intents)
          for (final effect in intent.effects)
            if (effect.isBury) effect.max!,
      };

  /// Vrai s'il en fait venir d'autres, par une intention, par le passage d'une
  /// phase, par un `call` ou par ses parties : un tel ennemi n'est jamais
  /// invoqué lui-même.
  bool get callsEnemies =>
      summonSpec != null ||
      parts != null ||
      call != null ||
      phases.any((phase) => phase.onEnter.isNotEmpty || phase.call != null);

  /// Comment il choisit son intention dans la phase [phase] : le mode se
  /// déduit de cette seule liste (A9).
  IntentMode intentModeAt(int phase) => _modeOf(intentsAt(phase));

  /// Le mode d'une liste d'intentions (spec P-05 vague 5, A26) : tirage si
  /// elles portent `weight`, condition si elles portent `when`, cycle sinon.
  /// Le chargement refuse tout mélange dans une liste.
  static IntentMode _modeOf(List<EnemyIntent> intents) {
    if (intents.any((intent) => intent.weight != null)) {
      return IntentMode.weighted;
    }
    if (intents.any((intent) => intent.when != null)) {
      return IntentMode.conditional;
    }
    return IntentMode.cycle;
  }

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Son pluriel dans [locale] ; nul sans pluriel.
  String? pluralName(String locale) =>
      locale == 'fr' ? namePluralFr : namePluralEn;

  /// Refuse `boss` qui n'est pas un lieu, `tier`, `place` et `summonedOnly: true`
  /// sur un boss, un boss
  /// sans `headPath`, `headPath` sur un ennemi ordinaire, des `locations`
  /// fautives ou sur un ennemi que rien ne tire (`_readLocations`),
  /// `summonedOnly` ou `feminine_fr` qui n'est pas un booléen, `xp` et `gold`,
  /// que la table de récompense remplace (C13), un ennemi sans intention (A10) ;
  /// une faute d'intention remonte nommée par l'ennemi et l'indice de
  /// l'intention, compté depuis 0 comme le chemin `intents[0]` de l'éditeur.
  /// Refuse aussi `summon` et `scenes` à la racine, que le registre pose (A15 ;
  /// biomes, vague 6, W32), un mélange des modes de choix d'intention (A26), des
  /// phases fautives (`_readPhases`), un élan sans coup derrière lui
  /// (`_checkWindUps`), un compte à rebours sans phase `afterTurns` (bestiaire,
  /// vague 10, A15), deux `summon` qui ne nomment pas le même invoqué et le même
  /// `max`, toutes listes comprises (A10) — les entrants d'une phase n'y comptent
  /// pas —, et un seul des deux pluriels, ou un pluriel vide.
  /// Refuse encore un `heirOf` vide, et un `taken` fautif, sans `heirOf` ou absent
  /// à côté de lui (`_readTaken`), des allures par classe fautives (`_readLooks`,
  /// `_checkLooks`).
  /// Refuse enfin un `share`, un `stun` ou un `call` fautif, un `facing`
  /// inconnu, une fosse, un sac, un prix des fautes ou des Contrats fautifs
  /// (`_checkPit`, `_checkSack`, `_checkFaults`, `_checkContracts`), un miroir,
  /// un vol ou une traversée incomplets (`_checkMirror`, `_checkTheft`,
  /// `_checkCrossing`), des `pieces` fautives (`_readPieces`), un `toll` dont
  /// `every`, une traversée dont `turns`, une riposte ou une Séduction dont
  /// `perPhase`, ou un coup dont `perFault`, écrit en liste, n'a pas une valeur
  /// par phase, racine comprise, et un `collapse` ou des `dialogues` fautifs. Un
  /// `summonedOnly` peut ne pas écrire `intents` : le registre juge s'il est la
  /// pièce d'un `collapse` (biomes, vague 2, C2). Un porteur de `parts` n'écrit rien de [_ofMembers] (vague 4, F3) ; tout autre
  /// ennemi écrit `maxHp` et `baseDamage`.
  factory EnemyData.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    for (final field in const ['xp', 'gold']) {
      if (json.containsKey(field)) {
        throw FormatException(
          '`$id` : `$field` vient de la table de récompense de la '
          'rencontre, jamais écrit',
        );
      }
    }
    if (json.containsKey('summon')) {
      throw FormatException(
        '`$id` : `summon` est résolu au registre, jamais écrit',
      );
    }
    if (json.containsKey('scenes')) {
      throw FormatException(
        '`$id` : `scenes` se lit dans son dossier `scenes/`, jamais écrit',
      );
    }
    final boss = json['boss'];
    if (json.containsKey('boss') && (boss is! String || boss.isEmpty)) {
      throw FormatException(
        '`$id` : `boss` est le lieu du boss, un texte non vide',
      );
    }
    if (boss != null) {
      for (final field in const ['tier', 'place']) {
        if (json.containsKey(field)) {
          throw FormatException(
            '`$id` : `$field` n\'a pas de sens sur un boss, que le nœud de '
            'son lieu nomme',
          );
        }
      }
    }
    if (boss != null && json['summonedOnly'] == true) {
      throw FormatException(
        '`$id` : `summonedOnly` n\'a pas de sens sur un boss, que le nœud de '
        'son lieu nomme',
      );
    }
    final byHeroClass = _readLooks(id, json, isBoss: boss != null);
    final head = json['headPath'];
    if (boss != null && byHeroClass.isEmpty
        ? head is! String || head.isEmpty
        : json.containsKey('headPath')) {
      throw FormatException(
        boss != null
            ? '`$id` : `headPath` est exigé sur un boss : sa tête, l\'image '
                '`head.png` de son dossier'
            : '`$id` : `headPath` n\'a de sens que sur un boss',
      );
    }
    final heirOf = json['heirOf'];
    if (json.containsKey('heirOf') && (heirOf is! String || heirOf.isEmpty)) {
      throw FormatException(
        '`$id` : `heirOf` est une classe de héros, un texte non vide',
      );
    }
    final taken = _readTaken(id, json);
    for (final field in const ['summonedOnly', 'feminine_fr']) {
      if (json.containsKey(field) && json[field] is! bool) {
        throw FormatException('`$id` : `$field` est un booléen');
      }
    }
    final locations = _readLocations(id, json, isBoss: boss != null);
    final parts = _readParts(id, json);
    final isSilent = parts != null ||
        json['summonedOnly'] == true && !json.containsKey('intents');
    final rawIntents = isSilent ? const [] : json['intents'];
    if (rawIntents is! List || (rawIntents.isEmpty && !isSilent)) {
      throw FormatException(
        '`$id` : `intents` est exigée, et non vide — un ennemi sans '
        'intention ne fait rien',
      );
    }
    final intents = <EnemyIntent>[];
    for (var i = 0; i < rawIntents.length; i++) {
      try {
        intents.add(
          EnemyIntent.fromJson(rawIntents[i] as Map<String, dynamic>),
        );
      } on FormatException catch (e) {
        throw FormatException('`$id`, intention $i : ${e.message}');
      }
    }
    if (!isSilent) _checkIntentMode('`$id`', intents);
    final (:phases, :hatching) =
        _readPhases(id, json, intents, isBoss: boss != null);
    _checkWindUps(id, intents, phases);
    final listed = _everyIntent(intents, phases);
    if (hatching == null &&
        listed.any((intent) => intent.lead.isCountdown)) {
      throw FormatException(
        '`$id` : un `countdown` exige une phase `afterTurns`, dont il montre '
        'les tours restants',
      );
    }
    final summons = {
      for (final intent in listed)
        for (final effect in intent.effects)
          if (effect.effect.type == 'summon') (effect.enemyId, effect.max),
    };
    if (summons.length > 1) {
      throw FormatException(
        '`$id` : deux `summon` qui ne nomment pas le même `enemyId` et le '
        'même `max`',
      );
    }
    final rawTraits = json['traits'] ?? const [];
    if (rawTraits is! List) {
      throw FormatException('`$id` : `traits` est une liste');
    }
    final traits = <EnemyTrait>[];
    for (var i = 0; i < rawTraits.length; i++) {
      try {
        final trait = EnemyTrait.fromJson(rawTraits[i] as Map<String, dynamic>);
        if (traits.any((other) => other.kind == trait.kind)) {
          throw FormatException(
            'deux traits `${trait.kind.name}` — un seul par genre',
          );
        }
        traits.add(trait);
      } on FormatException catch (e) {
        throw FormatException('`$id`, trait $i : ${e.message}');
      }
    }
    final crossing = traits.whereType<CrossingTrait>().firstOrNull;
    if (crossing != null) _checkCrossing(id, intents, phases);
    final allIntents = [...listed, ?crossing?.landing];
    _checkPit(id, allIntents, traits);
    _checkSack(id, allIntents, traits);
    _checkFaults(id, allIntents, traits);
    _checkContracts(id, allIntents, traits);
    _checkMirror(id, allIntents, traits);
    _checkTheft(
      id,
      intents,
      phases,
      traits,
      landing: crossing?.landing,
      hatches: hatching != null,
    );
    for (final (key, given) in [
      for (final toll in traits.whereType<TollTrait>())
        ('every', toll.every.length),
      for (final riposte in traits.whereType<RiposteTrait>())
        if (riposte.perPhase case final doses?) ('perPhase', doses.length),
      for (final mirror in traits.whereType<MirrorTrait>())
        ('memory', mirror.memory.length),
      for (final seduction in traits.whereType<SeductionTrait>())
        ('perPhase', seduction.perPhase.length),
      if (crossing != null) ('turns', crossing.turns.length),
      for (final intent in allIntents)
        for (final effect in intent.effects)
          if (effect.perFault case final price? when price.isPerPhase)
            ('perFault', price.count),
    ]) {
      final expected = phases.length + 1;
      if (given != expected) {
        throw FormatException(
          '`$id` : `$key` porte $given valeur${given > 1 ? 's' : ''} pour '
          '$expected phase${expected > 1 ? 's' : ''}, la racine comprise',
        );
      }
    }
    EnemyCollapse? collapse;
    if (json.containsKey('collapse')) {
      try {
        collapse = EnemyCollapse.fromJson(json['collapse']);
      } on FormatException catch (e) {
        throw FormatException('`$id`, `collapse` : ${e.message}');
      }
    }
    final shadowPath = byHeroClass.isEmpty ? json['shadowPath'] : '';
    if (byHeroClass.isEmpty && (shadowPath is! String || shadowPath.isEmpty)) {
      throw FormatException(
        '`$id` : `shadowPath` est exigé sur un ennemi : l\'ombre de son sprite',
      );
    }
    final SpriteFacing facing;
    final int share;
    final int stun;
    final EnemyCall? call;
    try {
      stun = EnemyPhaseData.readStun(json);
      call = EnemyCall.read(json);
      share = EnemyPhaseData.readShare(json);
      facing = SpriteFacing.read(json);
    } on FormatException catch (e) {
      throw FormatException('`$id` : ${e.message}');
    }
    final swingPath = json['swingPath'];
    final stillPath = json['stillPath'];
    final swing = swingPath is String &&
            swingPath.isNotEmpty &&
            stillPath is String &&
            stillPath.isNotEmpty
        ? (swingPath: swingPath, stillPath: stillPath)
        : null;
    if (swing == null && (swingPath != null || stillPath != null)) {
      throw FormatException(
        '`$id` : `swingPath` et `stillPath` vont ensemble, non vides',
      );
    }
    if (byHeroClass.isNotEmpty) _checkLooks(id, swing: swing, phases: phases);
    final pieces = _readPieces(id, json, phases, allIntents, traits);
    final rawPlace = json['place'] ?? 1;
    if (rawPlace is! num || !places.contains(rawPlace.toDouble())) {
      throw FormatException(
        '`$id` : place `$rawPlace` — admises : `1` ou `0.5`',
      );
    }

    final pluralFr = json['name_plural_fr'];
    final pluralEn = json['name_plural_en'];
    if ((pluralFr == null) != (pluralEn == null) ||
        (pluralFr != null &&
            (pluralFr is! String ||
                pluralFr.isEmpty ||
                pluralEn is! String ||
                pluralEn.isEmpty))) {
      throw FormatException(
        '`$id` : `name_plural_fr` et `name_plural_en` vont ensemble, non '
        'vides',
      );
    }

    final nEn = json['name_en'] as String? ?? json['name'] as String? ?? '';
    final nFr = json['name_fr'] as String? ?? json['name'] as String? ?? '';

    return EnemyData(
      id: id,
      nameEn: nEn,
      nameFr: nFr,
      namePluralEn: pluralEn as String?,
      namePluralFr: pluralFr as String?,
      maxHp: parts == null ? _readStat(id, json, 'maxHp') : 0,
      baseDamage: parts == null ? _readStat(id, json, 'baseDamage') : 0,
      spritePath: byHeroClass.isEmpty ? json['spritePath'] as String : '',
      shadowPath: shadowPath as String,
      facing: facing,
      swing: swing,
      byHeroClass: byHeroClass,
      vortexPath: json['vortexPath'] as String?,
      pieces: pieces,
      tier: json['tier'] as int? ?? 1,
      critChance: json['critChance'] as int? ?? 0,
      boss: boss as String?,
      headPath: head as String?,
      heirOf: heirOf as String?,
      taken: taken,
      locations: locations,
      summonedOnly: json['summonedOnly'] as bool? ?? false,
      feminineFr: json['feminine_fr'] as bool? ?? false,
      place: rawPlace.toDouble(),
      intents: intents,
      share: share,
      stun: stun,
      call: call,
      phases: phases,
      hatching: hatching,
      collapse: collapse,
      parts: parts,
      dialogues: _readDialogues(id, json),
      traits: traits,
      sfx: json['sfx'] as String?,
    );
  }

  /// Les dialogues de [json] : aucun sans la clé `dialogues`. Refuse un bloc
  /// fautif.
  static EnemyDialogues? _readDialogues(String id, Map<String, dynamic> json) {
    if (!json.containsKey('dialogues')) return null;
    try {
      return EnemyDialogues.fromJson(json['dialogues']);
    } on FormatException catch (e) {
      throw FormatException('`$id`, `dialogues` : ${e.message}');
    }
  }

  /// Le héros pris de [json] : aucun sans la clé `heirOf`. Refuse un bloc fautif,
  /// et l'une des deux clés sans l'autre.
  static TakenHero? _readTaken(String id, Map<String, dynamic> json) {
    if (json.containsKey('heirOf') != json.containsKey('taken')) {
      throw FormatException('`$id` : `heirOf` et `taken` vont ensemble');
    }
    if (!json.containsKey('taken')) return null;
    try {
      return TakenHero.fromJson(json['taken']);
    } on FormatException catch (e) {
      throw FormatException('`$id`, `taken` : ${e.message}');
    }
  }

  /// Les allures par classe de [json] (biomes, vague 5, V22) : aucune sans la clé
  /// `byHeroClass`. Refuse un bloc fautif, une image de la racine à côté de lui,
  /// que rien ne montrerait, et `vortexPath` sans une place dans chaque allure,
  /// ou l'inverse.
  static Map<String, EnemyLook> _readLooks(
    String id,
    Map<String, dynamic> json, {
    required bool isBoss,
  }) {
    var looks = const <String, EnemyLook>{};
    if (json.containsKey('byHeroClass')) {
      for (final key in const ['spritePath', 'shadowPath', 'headPath']) {
        if (json.containsKey(key)) {
          throw FormatException(
            '`$id` : `$key` ne s\'écrit pas à côté de `byHeroClass` : chaque '
            'classe a le sien',
          );
        }
      }
      try {
        looks = EnemyLook.readAll(json['byHeroClass'], isBoss: isBoss);
      } on FormatException catch (e) {
        throw FormatException('`$id` : ${e.message}');
      }
    }
    final vortex = json['vortexPath'];
    if (json.containsKey('vortexPath') &&
        (vortex is! String || vortex.isEmpty || looks.isEmpty)) {
      throw FormatException(
        '`$id` : `vortexPath` est l\'image du tourbillon, un texte non vide, à '
        'côté de `byHeroClass`',
      );
    }
    if (looks.values.any((look) => (look.vortex == null) != (vortex == null))) {
      throw FormatException(
        '`$id` : `vortexPath` et un `vortex` dans chaque classe de '
        '`byHeroClass` vont ensemble',
      );
    }
    return looks;
  }

  /// Refuse, à côté de `byHeroClass`, ce qui ne va qu'avec un seul corps : une
  /// pièce qui balance, découpée dans lui, et le sprite d'une phase, qui
  /// prendrait la place de celui de la classe.
  static void _checkLooks(
    String id, {
    required ({String swingPath, String stillPath})? swing,
    required List<EnemyPhaseData> phases,
  }) {
    if (swing != null) {
      throw FormatException(
        '`$id` : `swingPath` ne va pas à côté de `byHeroClass`',
      );
    }
    final worn = phases.indexWhere((phase) => phase.spritePath != null);
    if (worn >= 0) {
      throw FormatException(
        '`$id`, `phases[$worn]` : `spritePath` ne va pas à côté de '
        '`byHeroClass`',
      );
    }
  }

  /// Ce qu'un porteur de `parts` n'écrit pas : ses membres l'ont à sa place.
  static const _ofMembers = [
    'intents',
    'maxHp',
    'baseDamage',
    'share',
    'stun',
    'call',
    'phases',
    'traits',
    'collapse',
  ];

  /// Les parties de [json] (biomes, vague 4, F3) : aucune sans la clé `parts`.
  /// Refuse un bloc fautif, et toute clé de [_ofMembers] à côté de lui.
  static EnemyParts? _readParts(String id, Map<String, dynamic> json) {
    if (!json.containsKey('parts')) return null;
    for (final key in _ofMembers) {
      if (json.containsKey(key)) {
        throw FormatException(
          "`$id` : `$key` ne s'écrit pas à côté de `parts` : ce sont ses "
          "membres qui l'ont",
        );
      }
    }
    try {
      return EnemyParts.fromJson(json['parts']);
    } on FormatException catch (e) {
      throw FormatException('`$id`, `parts` : ${e.message}');
    }
  }

  /// La valeur de [key], `maxHp` ou `baseDamage`, que tout ennemi sans `parts`
  /// écrit.
  static int _readStat(String id, Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException(
        '`$id` : `$key` est exigé, un entier — reçu `$value`',
      );
    }
    return value;
  }

  /// Refuse une fosse fautive (biomes, vague 2, C2) : deux `bury` qui ne nomment
  /// pas le même `max`, et, sans aucun `bury` dans [intents], le trait `unearth`
  /// ou un `perBuried`, qui liraient une fosse que rien ne creuse.
  static void _checkPit(
    String id,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    final sizes = _pitSizes(intents);
    if (sizes.length > 1) {
      throw FormatException(
        '`$id` : deux `bury` qui ne nomment pas le même `max`',
      );
    }
    if (sizes.isNotEmpty) return;
    final blows = _everyEffect(intents, traits);
    final orphan = traits.any((trait) => trait is UnearthTrait)
        ? 'unearth'
        : blows.any((effect) => effect.perBuried != null)
            ? 'perBuried'
            : null;
    if (orphan != null) {
      throw FormatException(
        '`$id` : `$orphan` exige un `bury` dans les intentions',
      );
    }
  }

  /// Refuse un sac fautif (biomes, vague 3, E2) : sans le trait `sack`, un
  /// `perCoin` ou un `burst_sack`, qui liraient un sac que nul ne porte ; avec
  /// lui, aucun `steal_gold` dans [intents] pour le remplir.
  static void _checkSack(
    String id,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    final effects = _everyEffect(intents, traits);
    if (traits.any((trait) => trait is SackTrait)) {
      if (effects.any((effect) => effect.effect.type == 'steal_gold')) return;
      throw FormatException(
        '`$id` : `sack` exige un `steal_gold` dans les intentions',
      );
    }
    final orphan = effects.any((effect) => effect.perCoin != null)
        ? 'perCoin'
        : effects.any((effect) => effect.isSackBurst)
            ? 'burst_sack'
            : null;
    if (orphan != null) {
      throw FormatException('`$id` : `$orphan` exige le trait `sack`');
    }
  }

  /// Refuse un `perFault` (biomes, vague 4, F12) sans aucun `forbids` dans
  /// [intents], qui pèserait des fautes que rien ne compte, ou sur un glas de
  /// [traits], que nulle intention ne joue ni ne remet à zéro.
  static void _checkFaults(
    String id,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    if (_everyEffect(const [], traits)
        .any((effect) => effect.perFault != null)) {
      throw FormatException(
        "`$id` : `perFault` ne va que sur le coup d'une intention, jamais sur "
        'un `toll`',
      );
    }
    if (intents.any((intent) => intent.forbids != null)) return;
    if (intents.any(
      (intent) => intent.effects.any((effect) => effect.perFault != null),
    )) {
      throw FormatException(
        '`$id` : `perFault` exige un `forbids` dans les intentions',
      );
    }
  }

  /// Refuse des Contrats fautifs (biomes, vague 4, F15) : un `perContract` sur
  /// un glas, dont le coup reste unique ; sans le trait `contracts`, un `offers`
  /// ou un `perContract` ; avec lui, aucun `offers` pour les tendre, un gain
  /// `hits` sans coup à `perContract` pour le recevoir, ou l'inverse.
  static void _checkContracts(
    String id,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    if (_everyEffect(const [], traits).any((effect) => effect.perContract)) {
      throw FormatException(
        "`$id` : `perContract` ne va que sur le coup d'une intention, jamais "
        'sur un `toll`',
      );
    }
    final offers = intents.any((intent) => intent.offers);
    final multiplies = intents.any(
      (intent) => intent.effects.any((effect) => effect.perContract),
    );
    final trait = traits.whereType<ContractsTrait>().firstOrNull;
    if (trait == null) {
      if (!offers && !multiplies) return;
      throw FormatException(
        '`$id` : `${offers ? 'offers' : 'perContract'}` exige le trait '
        '`contracts`',
      );
    }
    if (!offers) {
      throw FormatException(
        '`$id` : `contracts` exige une intention qui porte `offers`',
      );
    }
    final givesHits = trait.list
        .any((contract) => contract.bearer.kind == ContractGainKind.hits);
    if (givesHits == multiplies) return;
    throw FormatException(
      givesHits
          ? '`$id` : un Contrat à `hits` exige un coup à `perContract`'
          : '`$id` : `perContract` exige un Contrat à `hits`',
    );
  }

  /// Refuse un miroir fautif (biomes, vague 5, V6) : un `reflect` sans le trait
  /// `mirror`, qui n'aurait rien à renvoyer ; avec lui, toute intention qui n'en
  /// est pas un, ou aucune.
  static void _checkMirror(
    String id,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    if (!traits.any((trait) => trait is MirrorTrait)) {
      if (!intents.any((intent) => intent.isReflection)) return;
      throw FormatException('`$id` : `reflect` exige le trait `mirror`');
    }
    if (intents.isNotEmpty && intents.every((intent) => intent.isReflection)) {
      return;
    }
    throw FormatException(
      '`$id` : le porteur de `mirror` a pour seule intention `reflect` → `hero`',
    );
  }

  /// Refuse l'un sans les autres du trait `theft`, du coup qui vole et de la
  /// Trahison qui joue la carte volée puis la rend (biomes, vague 5, V9) ; une
  /// Trahison à l'abri, que la carte rendue emporterait avec l'intention ; et un
  /// voleur qui pourrait garder sa carte : une éclosion ([hatches]), dont l'espèce
  /// neuve ne trahit pas, ou, depuis la première phase qui vole, une phase sans
  /// Trahison dans son cycle. [landing], la rive d'une traversée, est de toutes
  /// les phases.
  static void _checkTheft(
    String id,
    List<EnemyIntent> intents,
    List<EnemyPhaseData> phases,
    List<EnemyTrait> traits, {
    required EnemyIntent? landing,
    required bool hatches,
  }) {
    final listed = [..._everyIntent(intents, phases), ?landing];
    final given = {
      '`theft`': traits.any((trait) => trait is TheftTrait),
      '`steal_card`': listed.any((intent) => intent.stealsCard),
      '`betray`': listed.any((intent) => intent.betrays),
    };
    if (!given.containsValue(true)) return;
    if (!given.containsValue(false)) {
      if (hatches) {
        throw FormatException(
          '`$id` : `theft` ne va pas avec une phase `afterTurns` : éclos, le '
          'voleur ne rendrait jamais sa carte',
        );
      }
      if (listed.any((intent) => intent.betrays && intent.shelter)) {
        throw FormatException(
          '`$id` : `shelter` ne va pas sur un `betray` : la carte rendue emporte '
          "l'intention, et l'abri avec elle",
        );
      }
      var steals = false;
      for (final (i, (opening, cycle)) in [
        (const <EnemyIntent>[], intents),
        for (final phase in phases) (phase.opening, phase.intents),
      ].indexed) {
        steals = steals ||
            [...opening, ...cycle, ?landing].any((intent) => intent.stealsCard);
        if (steals && ![...cycle, ?landing].any((intent) => intent.betrays)) {
          throw FormatException(
            '`$id` : ${i == 0 ? 'la racine' : '`phases[${i - 1}]`'} exige un '
            '`betray` dans ses `intents` : une carte volée y resterait au voleur',
          );
        }
      }
      return;
    }
    final missing = [
      for (final MapEntry(:key, :value) in given.entries)
        if (!value) key,
    ];
    throw FormatException(
      '`$id` : le trait `theft`, un `steal_card` et un `betray` vont ensemble '
      '— il manque ${missing.join(' et ')}',
    );
  }

  /// Refuse une traversée (biomes, vague 5, V18) à qui a plus, ou moins, que sa
  /// rame : une seule intention dans chaque phase, et aucune ouverture, dont le
  /// passage pourrait couper la rive annoncée.
  static void _checkCrossing(
    String id,
    List<EnemyIntent> intents,
    List<EnemyPhaseData> phases,
  ) {
    if (intents.length == 1 &&
        phases.every(
          (phase) => phase.intents.length == 1 && phase.opening.isEmpty,
        )) {
      return;
    }
    throw FormatException(
      '`$id` : le porteur de `crossing` a dans chaque phase une seule intention, '
      'sa rame, et aucune `opening`',
    );
  }

  /// Les pièces de décor de [json] (biomes, vague 3, E23) : aucune sans la clé
  /// `pieces` ; sinon une liste non vide d'objets, dont chaque faute remonte
  /// nommée `pieces[i]`, compté depuis 0. Refuse aussi une phase que l'ennemi
  /// n'a pas, un `when` sans intention à l'abri, un `loot` sans trait `sack`.
  static List<EnemyPiece> _readPieces(
    String id,
    Map<String, dynamic> json,
    List<EnemyPhaseData> phases,
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) {
    if (!json.containsKey('pieces')) return const [];
    final raw = json['pieces'];
    if (raw is! List || raw.isEmpty) {
      throw FormatException('`$id` : `pieces` est une liste, non vide');
    }
    final pieces = <EnemyPiece>[];
    for (final (i, entry) in raw.indexed) {
      try {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException('une pièce est un objet');
        }
        final piece = EnemyPiece.fromJson(entry);
        for (final phase in piece.phases ?? const <int>[]) {
          if (phase <= phases.length) continue;
          throw FormatException(
            '`phases` nomme la phase $phase — la dernière est '
            '${phases.length}, 0 pour la racine',
          );
        }
        if (piece.when != null && !intents.any((intent) => intent.shelter)) {
          throw const FormatException(
            '`when` exige une intention qui porte `shelter`',
          );
        }
        if (piece.readsLoot && !traits.any((trait) => trait is SackTrait)) {
          throw const FormatException('`loot` exige le trait `sack`');
        }
        pieces.add(piece);
      } on FormatException catch (e) {
        throw FormatException('`$id`, `pieces[$i]` : ${e.message}');
      }
    }
    return pieces;
  }

  /// Les effets de [intents], puis le coup d'un glas de [traits].
  static List<EnemyEffect> _everyEffect(
    List<EnemyIntent> intents,
    List<EnemyTrait> traits,
  ) =>
      [
        for (final intent in intents) ...intent.effects,
        for (final toll in traits.whereType<TollTrait>()) ...toll.effects,
      ];

  /// Les biomes de [json] (biomes, vague 1, L10) : aucun sans la clé
  /// `locations`, que le registre exige d'un ennemi ordinaire ; sinon une liste
  /// non vide d'ids distincts, refusée sur un boss et sur un `summonedOnly`.
  static List<String> _readLocations(
    String id,
    Map<String, dynamic> json, {
    required bool isBoss,
  }) {
    if (!json.containsKey('locations')) return const [];
    if (isBoss || json['summonedOnly'] == true) {
      throw FormatException(
        '`$id` : `locations` n\'a pas de sens sur un boss ni sur un '
        '`summonedOnly`, que le tirage ignore',
      );
    }
    final raw = json['locations'];
    if (raw is! List ||
        raw.isEmpty ||
        raw.any((location) => location is! String || location.isEmpty) ||
        raw.toSet().length != raw.length) {
      throw FormatException(
        '`$id` : `locations` est une liste non vide d\'ids de lieux, distincts',
      );
    }
    return List.unmodifiable(raw.cast<String>());
  }

  /// Les phases de [json] (bestiaire, vague 6, A1 à A3, A9) : aucune sans la
  /// clé `phases` ; sinon une liste non vide d'objets, dont chaque faute
  /// remonte nommée par l'ennemi et le chemin `phases[i]` de l'éditeur, compté
  /// depuis 0. Refuse aussi des seuils qui ne décroissent pas strictement, hors
  /// de deux phases sœurs, `has_minion` puis `no_minion`, au même seuil (vague
  /// 10, A16), une sœur seule, un mélange des modes dans la liste d'une phase,
  /// et, sur un boss, une phase muette (A37), sauf si elle l'étourdit : c'est
  /// alors l'étourdissement qui dit le passage (biomes, vague 6, W17). La
  /// dernière peut porter `afterTurns` au lieu de `below` (A11) : c'est l'éclosion, rendue à part,
  /// une part écrite par phase à quitter ; muette, elle est refusée sur un boss.
  /// [root], la liste de la racine, se compare à celle d'une phase `keepStep`
  /// (`_checkKeptStep`).
  static ({List<EnemyPhaseData> phases, EnemyHatching? hatching}) _readPhases(
    String id,
    Map<String, dynamic> json,
    List<EnemyIntent> root, {
    required bool isBoss,
  }) {
    if (!json.containsKey('phases')) {
      return (phases: const [], hatching: null);
    }
    final raw = json['phases'];
    if (raw is! List || raw.isEmpty) {
      throw FormatException('`$id` : `phases` est une liste, non vide');
    }
    final phases = <EnemyPhaseData>[];
    EnemyHatching? hatching;
    for (var i = 0; i < raw.length; i++) {
      final where = '`$id`, `phases[$i]`';
      final entry = raw[i];
      if (entry is! Map<String, dynamic>) {
        throw FormatException('$where : une phase est un objet');
      }
      if (entry.containsKey('below') == entry.containsKey('afterTurns')) {
        throw FormatException(
          '$where : exactement un de `below` ou `afterTurns` est exigé',
        );
      }
      final EnemyPhaseData phase;
      try {
        if (entry.containsKey('afterTurns')) {
          if (i < raw.length - 1) {
            throw const FormatException(
              'une phase `afterTurns` est la dernière, et la seule',
            );
          }
          if (isBoss) {
            throw const FormatException(
              'une phase `afterTurns` ne va pas sur un boss : elle est muette',
            );
          }
          hatching = EnemyHatching.fromJson(entry);
          if (hatching.shares.length != phases.length + 1) {
            throw FormatException(
              '${hatching.shares.length} `shares` pour ${phases.length + 1} '
              'phases à quitter, la racine comprise',
            );
          }
          continue;
        }
        phase = EnemyPhaseData.fromJson(entry);
      } on FormatException catch (e) {
        throw FormatException('$where : ${e.message}');
      }
      final previous = phases.lastOrNull;
      final isSister = previous?.when == PhaseCondition.hasMinion;
      if (isSister != (phase.when == PhaseCondition.noMinion) ||
          (isSister && phase.below != previous!.below)) {
        throw FormatException('$where : $_sisters');
      }
      if (!isSister && previous != null && phase.below >= previous.below) {
        throw FormatException(
          '$where : `below` ${phase.below} ne descend pas sous '
          '${previous.below}, le seuil de la phase d\'avant — les seuils '
          'décroissent strictement',
        );
      }
      if (isBoss && phase.isMute && phase.stun == 0) {
        throw FormatException(
          '$where : `icon`, son nom, son état et son cri sont exigés sur un '
          'boss',
        );
      }
      _checkIntentMode(where, phase.intents);
      if (phase.keepStep) {
        _checkKeptStep(where, previous?.intents ?? root, phase.intents);
      }
      phases.add(phase);
    }
    if (phases.lastOrNull?.when == PhaseCondition.hasMinion) {
      throw FormatException(
        '`$id`, `phases[${phases.length - 1}]` : $_sisters',
      );
    }
    return (phases: phases, hatching: hatching);
  }

  /// Refuse un pas gardé (biomes, vague 2, C2) de la liste [left] à [entered]
  /// hors de deux cycles, ou de longueurs différentes : le pas n'y désignerait
  /// pas la même place.
  static void _checkKeptStep(
    String where,
    List<EnemyIntent> left,
    List<EnemyIntent> entered,
  ) {
    if ([left, entered].any((list) => _modeOf(list) != IntentMode.cycle)) {
      throw FormatException(
        "$where : `keepStep` ne va que d'un cycle à un autre, sans `weight` ni "
        '`when`',
      );
    }
    if (left.length != entered.length) {
      throw FormatException(
        '$where : `keepStep` exige une liste aussi longue que celle quittée — '
        '${entered.length} intention${entered.length > 1 ? 's' : ''} pour '
        '${left.length}',
      );
    }
  }

  static const String _sisters =
      'deux phases sœurs vont ensemble : `has_minion`, puis `no_minion` au '
      'même `below`';

  /// Refuse un élan dont le coup ne se connaît pas d'avance (bestiaire, vague
  /// 9, A6) : hors d'un cycle, en dernière position de sa liste, ou devant une
  /// intention qui n'ouvre pas par un coup ; puis, après une liste qui porte
  /// un élan, toute phase ultérieure qui n'est pas un cycle ouvrant par un
  /// coup — l'élan annoncé y montre la première intention de la liste neuve. La
  /// liste d'une phase commence par son ouverture (vague 10, A17). Une phase
  /// `keepStep` (biomes, vague 2, C17) garde le pas : l'élan annoncé y montre
  /// l'intention de la même place.
  static void _checkWindUps(
    String id,
    List<EnemyIntent> intents,
    List<EnemyPhaseData> phases,
  ) {
    // Les pas où un élan annoncé dans une liste précédente trouve son coup.
    var awaited = <int>{};
    for (final (index, (opening, cycle, keepStep)) in [
      (const <EnemyIntent>[], intents, false),
      for (final phase in phases)
        (phase.opening, phase.intents, phase.keepStep),
    ].indexed) {
      final where = index == 0 ? '`$id`' : '`$id`, `phases[${index - 1}]`';
      final list = [...opening, ...cycle];
      String nameAt(int i) => i < opening.length
          ? '`opening[$i]`'
          : 'intention ${i - opening.length}';
      final isCycle = _modeOf(cycle) == IntentMode.cycle;
      if (!keepStep && awaited.isNotEmpty) awaited = {0};
      for (final step in awaited) {
        if (isCycle && _opensWithBlow(list[step])) continue;
        throw FormatException(
          keepStep
              ? "$where : après l'élan (`wind_up`) d'une liste précédente, au "
                  "pas gardé, l'${nameAt(step)} doit ouvrir par un `damage` → "
                  '`hero`'
              : "$where : après l'élan (`wind_up`) d'une liste précédente, un "
                  'cycle qui ouvre par un `damage` → `hero` est exigé',
        );
      }
      for (final (i, intent) in list.indexed) {
        if (!intent.lead.isWindUp) continue;
        awaited.add(math.max(0, i + 1 - opening.length));
        final named =
            index == 0 ? '$where, ${nameAt(i)}' : '$where : ${nameAt(i)}';
        if (!isCycle) {
          throw FormatException(
            '$named : un élan (`wind_up`) ne va que dans un cycle, sans '
            '`weight` ni `when`',
          );
        }
        if (i == list.length - 1) {
          throw FormatException(
            '$named : un élan (`wind_up`) ne ferme pas sa liste : le coup '
            "qu'il montre le suit",
          );
        }
        if (!_opensWithBlow(list[i + 1])) {
          throw FormatException(
            '$named : un élan (`wind_up`) montre le coup qui le suit — '
            "l'${nameAt(i + 1)} n'ouvre pas par un `damage` → `hero`",
          );
        }
      }
    }
  }

  /// Vrai si le premier effet de [intent] est un coup vers le héros.
  static bool _opensWithBlow(EnemyIntent intent) =>
      intent.lead.effect.type == 'damage' &&
      intent.lead.target == EnemyEffectTarget.hero;

  /// Refuse un mélange des modes dans une liste d'intentions (spec P-05
  /// vague 5, §4.5 ; par liste, A9) : `weight` et `when` ensemble, `weight`
  /// sur une partie seulement des intentions, deux conditions différentes
  /// (bestiaire, vague 8, A8), `when` sur la dernière, ou absente d'une
  /// autre ; `skipUnless` hors d'un cycle, ou sur toutes ses intentions (vague
  /// 10, A22) ; enfin une liste toute à l'abri (biomes, vague 3) : rien ne
  /// blesserait plus son porteur. [where] nomme l'ennemi, et la phase s'il y a
  /// lieu.
  static void _checkIntentMode(String where, List<EnemyIntent> intents) {
    if (intents.every((intent) => intent.shelter)) {
      throw FormatException(
        '$where : une intention sans `shelter` au moins est exigée, hors de '
        "l'ouverture : rien ne blesserait jamais son porteur",
      );
    }
    final weighted = intents.where((intent) => intent.weight != null).length;
    final conditional = intents.where((intent) => intent.when != null).length;
    final skippable = intents.where((intent) => intent.skipUnless != null).length;
    if (skippable > 0 && weighted + conditional > 0) {
      throw FormatException(
        '$where : `skipUnless` ne va que dans un cycle, sans `weight` ni '
        '`when`',
      );
    }
    if (skippable == intents.length) {
      throw FormatException(
        '$where : une intention sans `skipUnless` au moins est exigée : le '
        "cycle n'aurait rien à annoncer",
      );
    }
    if (weighted > 0 && conditional > 0) {
      throw FormatException(
        '$where : `weight` et `when` ne vont pas sur un même ennemi, dans une '
        "même liste d'intentions",
      );
    }
    final conditions = {
      for (final intent in intents)
        if (intent.when != null) intent.when!,
    };
    if (conditions.length > 1) {
      final named = IntentCondition.values
          .where(conditions.contains)
          .map((condition) => '`${condition.key}`')
          .join(' et ');
      throw FormatException(
        "$where : $named ne vont pas dans une même liste d'intentions",
      );
    }
    if (weighted > 0 && weighted < intents.length) {
      throw FormatException(
        '$where : `weight` est sur toutes les intentions, ou sur aucune',
      );
    }
    if (conditional == 0) return;
    if (intents.last.when != null) {
      throw FormatException(
        "$where : la dernière intention n'a pas de `when` : elle est le repli",
      );
    }
    if (conditional < intents.length - 1) {
      throw FormatException(
        '$where : `when` est sur toutes les intentions sauf la dernière, ou '
        'sur aucune',
      );
    }
  }
}
