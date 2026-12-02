import '../../services/audio/audio_source.dart';
import '../enemy_intent.dart';
import '../enemy_trait.dart';

class EnemyData implements AudioSource {
  final String id;
  final String nameEn;
  final String nameFr;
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
  @override
  final String? sfx; // Identifiant de son propre a l'ennemi (voir audio.json)

  @override
  String? get animation => null;

  const EnemyData({
    required this.id,
    this.nameEn = '',
    this.nameFr = '',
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
  });

  /// Le même ennemi, d'autres traits.
  EnemyData withTraits(List<EnemyTrait> traits) => EnemyData(
        id: id,
        nameEn: nameEn,
        nameFr: nameFr,
        maxHp: maxHp,
        baseDamage: baseDamage,
        spritePath: spritePath,
        shadowPath: shadowPath,
        tier: tier,
        xp: xp,
        critChance: critChance,
        gold: gold,
        place: place,
        intents: intents,
        traits: traits,
        sfx: sfx,
      );

  /// Vrai s'il porte un trait, ou si un effet d'une de ses intentions a une
  /// ligne `priced` : il paie alors le prix d'un effet, une fois (spec P-05
  /// vague 4, §4.5). La seule déclaration de la règle.
  bool get carriesEffect =>
      traits.isNotEmpty ||
      intents.any(
        (intent) => intent.effects.any((effect) => effect.line?.priced ?? false),
      );

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;

  /// Refuse un ennemi sans intention (A10) ; une faute d'intention remonte
  /// nommée par l'ennemi et l'indice de l'intention, compté depuis 0 comme le
  /// chemin `intents[0]` de l'éditeur.
  factory EnemyData.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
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

    final nEn = json['name_en'] as String? ?? json['name'] as String? ?? '';
    final nFr = json['name_fr'] as String? ?? json['name'] as String? ?? '';

    return EnemyData(
      id: id,
      nameEn: nEn,
      nameFr: nFr,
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
}
