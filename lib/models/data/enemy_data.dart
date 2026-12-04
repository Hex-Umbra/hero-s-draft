import '../../services/audio/audio_source.dart';
import '../enemy_intent.dart';
import '../enemy_trait.dart';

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
  final String spritePath;

  /// L'ombre du sprite, un PNG de même taille que lui (spec P-05 vague 3 bis,
  /// A3) : elle se dessine sous la créature, n'entre ni dans son masque ni
  /// dans son contour. Obligatoire dans `enemy.json` ; la valeur par défaut ne
  /// sert qu'aux constructions écrites en code.
  final String shadowPath;
  final int tier;
  final int xp;
  final int critChance;
  final int gold;

  /// La place qu'il prend sur le plateau : une entière, ou une demie (spec
  /// P-05 vague 4, A1). La composition et le plateau la comptent.
  final double place;

  /// Les places admises au chargement.
  static const List<double> places = [1.0, 0.5];

  /// Le cycle des intentions, dans l'ordre (A2). Le chargement en exige une
  /// au moins (A10) ; `const []` ne sert qu'aux registres des tests, et un
  /// ennemi sans intention ne fait rien.
  final List<EnemyIntent> intents;

  /// Ses traits : des effets permanents qu'il porte dès le début du combat, au
  /// plus un par genre (spec P-05 vague 4, §4.3).
  final List<EnemyTrait> traits;

  /// Son invocation, résolue au registre par `resolveSummons` (A15) : jamais
  /// lue d'un fichier ; nulle s'il n'invoque pas, ou avant la résolution. La
  /// composition, le prix et l'empreinte la lisent sans registre.
  final SummonLink? summon;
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
    this.tier = 1,
    this.xp = 20,
    this.critChance = 0,
    this.gold = 10,
    this.place = 1.0,
    this.intents = const [],
    this.traits = const [],
    this.sfx,
  }) : summon = null;

  /// Le seul constructeur de copie : toute copie garde chaque champ de
  /// [source] qu'elle ne remplace pas, l'invocation résolue comprise.
  EnemyData._copy(
    EnemyData source, {
    List<EnemyTrait>? traits,
    SummonLink? summon,
  })  : id = source.id,
        nameEn = source.nameEn,
        nameFr = source.nameFr,
        namePluralEn = source.namePluralEn,
        namePluralFr = source.namePluralFr,
        maxHp = source.maxHp,
        baseDamage = source.baseDamage,
        spritePath = source.spritePath,
        shadowPath = source.shadowPath,
        tier = source.tier,
        xp = source.xp,
        critChance = source.critChance,
        gold = source.gold,
        place = source.place,
        intents = source.intents,
        traits = traits ?? source.traits,
        summon = summon ?? source.summon,
        sfx = source.sfx;

  /// Le même ennemi, d'autres traits.
  EnemyData withTraits(List<EnemyTrait> traits) =>
      EnemyData._copy(this, traits: traits);

  /// Le même ennemi, son invocation résolue.
  EnemyData withSummon(SummonLink summon) =>
      EnemyData._copy(this, summon: summon);

  /// L'invocation que ses intentions écrivent : l'unique couple `enemyId`,
  /// `max` de ses `summon` ; nulle s'il n'en lance aucun.
  ({String enemyId, int max})? get summonSpec {
    for (final intent in intents) {
      for (final effect in intent.effects) {
        if (effect.effect.type == 'summon') {
          return (enemyId: effect.enemyId!, max: effect.max!);
        }
      }
    }
    return null;
  }

  /// Comment il choisit son intention (spec P-05 vague 5, A26) : tirage si
  /// ses intentions portent `weight`, condition si elles portent `when`,
  /// cycle sinon. Le chargement refuse tout mélange.
  IntentMode get intentMode {
    if (intents.any((intent) => intent.weight != null)) {
      return IntentMode.weighted;
    }
    if (intents.any((intent) => intent.when != null)) {
      return IntentMode.conditional;
    }
    return IntentMode.cycle;
  }

  /// Vrai s'il porte un trait, ou si un effet d'une de ses intentions a une
  /// ligne `priced` : il paie alors le prix d'un effet, une fois (spec P-05
  /// vague 4, §4.5). La seule déclaration de la règle.
  bool get carriesEffect =>
      traits.isNotEmpty ||
      intents.any(
        (intent) => intent.effects.any((effect) => effect.line?.priced ?? false),
      );

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Son pluriel dans [locale] ; nul sans pluriel.
  String? pluralName(String locale) =>
      locale == 'fr' ? namePluralFr : namePluralEn;

  /// Refuse un ennemi sans intention (A10) ; une faute d'intention remonte
  /// nommée par l'ennemi et l'indice de l'intention, compté depuis 0 comme le
  /// chemin `intents[0]` de l'éditeur. Refuse aussi `summon` à la racine,
  /// résolu au registre (A15), un mélange des modes de choix d'intention
  /// (A26), deux `summon` qui ne nomment pas le même invoqué et le même
  /// `max`, et un seul des deux pluriels, ou un pluriel vide.
  factory EnemyData.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    if (json.containsKey('summon')) {
      throw FormatException(
        '`$id` : `summon` est résolu au registre, jamais écrit',
      );
    }
    final rawIntents = json['intents'];
    if (rawIntents is! List || rawIntents.isEmpty) {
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
    _checkIntentMode(id, intents);
    final summons = {
      for (final intent in intents)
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
    final shadowPath = json['shadowPath'];
    if (shadowPath is! String || shadowPath.isEmpty) {
      throw FormatException(
        '`$id` : `shadowPath` est exigé sur un ennemi : l\'ombre de son sprite',
      );
    }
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
      maxHp: json['maxHp'] as int,
      baseDamage: json['baseDamage'] as int,
      spritePath: json['spritePath'] as String,
      shadowPath: shadowPath,
      tier: json['tier'] as int? ?? 1,
      xp: json['xp'] as int? ?? 20,
      critChance: json['critChance'] as int? ?? 0,
      gold: json['gold'] as int? ?? 10,
      place: rawPlace.toDouble(),
      intents: intents,
      traits: traits,
      sfx: json['sfx'] as String?,
    );
  }

  /// Refuse un mélange des modes (spec P-05 vague 5, §4.5) : `weight` et
  /// `when` sur un même ennemi, `weight` sur une partie seulement des
  /// intentions, `when` sur la dernière, ou absente d'une autre.
  static void _checkIntentMode(String id, List<EnemyIntent> intents) {
    final weighted = intents.where((intent) => intent.weight != null).length;
    final conditional = intents.where((intent) => intent.when != null).length;
    if (weighted > 0 && conditional > 0) {
      throw FormatException(
        '`$id` : `weight` et `when` ne vont pas sur un même ennemi',
      );
    }
    if (weighted > 0 && weighted < intents.length) {
      throw FormatException(
        '`$id` : `weight` est sur toutes les intentions, ou sur aucune',
      );
    }
    if (conditional == 0) return;
    if (intents.last.when != null) {
      throw FormatException(
        "`$id` : la dernière intention n'a pas de `when` : elle est le repli",
      );
    }
    if (conditional < intents.length - 1) {
      throw FormatException(
        '`$id` : `when` est sur toutes les intentions sauf la dernière, ou '
        'sur aucune',
      );
    }
  }
}
