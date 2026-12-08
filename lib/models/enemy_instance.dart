import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';
import 'entity_stats.dart';
import 'data/enemy_data.dart';
import 'charge_track.dart';
import 'data/charge_data.dart';
import 'enemy_intent.dart';
import 'enemy_trait.dart';

@immutable
class EnemyInstance {
  final String id;
  final EnemyData data;
  final EntityStats stats;
  final EnemyIntent? currentIntent;
  final int intentStep;

  /// L'indice de sa phase (bestiaire, vague 6, A4) : 0 pour la racine
  /// `intents`, `i` pour `data.phases[i - 1]`.
  final int phaseIndex;
  final bool isBoss;

  /// L'or que cet ennemi a volé au héros : il est perdu, il ne revient pas à
  /// la mort du voleur (B57).
  final int loot;

  /// L'id de l'instance qui l'a invoqué ; nul pour un ennemi libre (spec P-05
  /// vague 5, A17). Un invoqué, orphelin compris, ne rapporte rien.
  final String? summonerId;

  /// Ses invoqués vivants, lus par `summonerId` : un champ calculé, écrit par
  /// `PackRules.refresh` à chaque écriture de la liste des ennemis (A23).
  final int livingSummons;

  /// La Puissance de meute, un champ calculé que `PackRules.refresh` pose
  /// (spec P-05 vague 5, §5.5) : 0 sans trait `pack`.
  final int auraMight;

  /// Son rôle dans la meute, posé par `PackRules.refresh` ; nul sans trait
  /// `pack`, ou avant le premier recalcul — `PackRules.roleOf` lit alors le
  /// rôle par défaut.
  final PackRole? packRole;

  /// m : sa part du budget sur son prix de base (spec P-05 vague 7, A11) ;
  /// ses PV et sa Puissance de frappe sont ceux du fichier fois m. Un invoqué
  /// prend celui de son invocateur (A16) ; 1 hors d'une rencontre composée.
  final double coefficient;

  /// k : les crans de tier ouvert au-dessus du sien, au budget de son nœud
  /// (A19) ; ce qu'ajoute une valeur douce.
  final int openTierSteps;

  /// Sa part du budget du nœud (A11) ; 0 pour un invoqué, payé dans celle de
  /// son invocateur.
  final double share;

  /// Le champion d'une élite (A12) : la marque que la partie 2 affiche.
  final bool isChampion;

  /// L'XP et l'or qu'il rapporte à sa mort, sa part fois le taux (A23) ; 0
  /// pour un invoqué.
  final int xpReward;
  final int goldReward;

  /// Sa Puissance effective, meute comprise : ce que la fiche écrit.
  int get effectiveMight => stats.effectiveMight + auraMight;

  /// L'id de la charge qui lui ôte sa prochaine action : sa piste `skipAction`
  /// rompue et en attente ; `null` sans elle. Sans catalogue, la piste porte
  /// tout ce qu'il faut (spec P-53, A5).
  String? get skippingCharge {
    for (final MapEntry(key: id, value: track) in stats.charges.entries) {
      if (track.rupture.kind == RuptureKind.skipAction &&
          track.state == ChargeState.brokenPending) {
        return id;
      }
    }
    return null;
  }

  bool get skipsAction => skippingCharge != null;

  /// La liste d'intentions de sa phase, que le tirage lit (A9).
  List<EnemyIntent> get currentIntents => data.intentsAt(phaseIndex);

  /// Comment il choisit son intention dans sa phase (A9).
  IntentMode get currentIntentMode => data.intentModeAt(phaseIndex);

  /// La valeur jouée et affichée de [effect] (spec P-05 vague 3, §5.1) : sur
  /// un `damage`, l'échelle d'apparition et la Puissance de combat, meute
  /// comprise ; tout autre effet tel qu'écrit (A7). La riposte s'en servira
  /// hors des intentions. Chaque coup d'un coup multiple vaut l'échelle plus
  /// la Puissance gagnée, sans plancher ; un coup unique ne tombe pas sous la
  /// Puissance effective. L'aura tient dans les deux termes (A2).
  EnemyEffect effectiveEffect(EnemyEffect effect) {
    if (effect.effect.type != 'damage') return effect;
    final double spawnMultiplier = data.baseDamage > 0
        ? stats.might / data.baseDamage
        : 1.0;
    final int scaledValue = (effect.effect.value * spawnMultiplier).round();
    final int inBattleBonus = effectiveMight - stats.might;
    final int perHit = scaledValue + inBattleBonus;
    if (effect.effect.hits > 1) return effect.withValue(perHit);
    return effect.withValue(effectiveMight > perHit ? effectiveMight : perHit);
  }

  /// L'intention courante, chaque effet à sa valeur effective, son poids et
  /// sa condition gardés.
  EnemyIntent? get effectiveIntent {
    final intent = currentIntent;
    if (intent == null) return null;
    return EnemyIntent(
      [for (final effect in intent.effects) effectiveEffect(effect)],
      weight: intent.weight,
      when: intent.when,
      nameFr: intent.nameFr,
      nameEn: intent.nameEn,
    );
  }

  EnemyInstance({
    String? id,
    required this.data,
    required this.stats,
    this.currentIntent,
    this.intentStep = 0,
    this.phaseIndex = 0,
    this.isBoss = false,
    this.loot = 0,
    this.summonerId,
    this.livingSummons = 0,
    this.auraMight = 0,
    this.packRole,
    this.coefficient = 1,
    this.openTierSteps = 0,
    this.share = 0,
    this.isChampion = false,
    this.xpReward = 0,
    this.goldReward = 0,
  }) : id = id ?? const Uuid().v4();

  EnemyInstance copyWith({
    String? id,
    EnemyData? data,
    EntityStats? stats,
    EnemyIntent? currentIntent,
    int? intentStep,
    int? phaseIndex,
    bool? isBoss,
    int? loot,
    String? summonerId,
    int? livingSummons,
    int? auraMight,
    PackRole? packRole,
    double? coefficient,
    int? openTierSteps,
    double? share,
    bool? isChampion,
    int? xpReward,
    int? goldReward,
    bool clearIntent = false,
    bool clearPackRole = false,
  }) {
    return EnemyInstance(
      id: id ?? this.id,
      data: data ?? this.data,
      stats: stats ?? this.stats,
      currentIntent: clearIntent ? null : (currentIntent ?? this.currentIntent),
      intentStep: intentStep ?? this.intentStep,
      phaseIndex: phaseIndex ?? this.phaseIndex,
      isBoss: isBoss ?? this.isBoss,
      loot: loot ?? this.loot,
      summonerId: summonerId ?? this.summonerId,
      livingSummons: livingSummons ?? this.livingSummons,
      auraMight: auraMight ?? this.auraMight,
      packRole: clearPackRole ? null : (packRole ?? this.packRole),
      coefficient: coefficient ?? this.coefficient,
      openTierSteps: openTierSteps ?? this.openTierSteps,
      share: share ?? this.share,
      isChampion: isChampion ?? this.isChampion,
      xpReward: xpReward ?? this.xpReward,
      goldReward: goldReward ?? this.goldReward,
    );
  }

  /// Relit une instance ; l'invocation résolue d'un invocateur revient par
  /// `withSummon`, depuis la clé `summon` de l'instance (spec §8).
  factory EnemyInstance.fromJson(Map<String, dynamic> json) {
    final data = EnemyData.fromJson(json['data'] as Map<String, dynamic>);
    final summon = json['summon'] as Map<String, dynamic>?;
    return EnemyInstance(
      id: json['id'] as String,
      data: summon == null
          ? data
          : data.withSummon(SummonLink(
              EnemyData.fromJson(summon['data'] as Map<String, dynamic>),
              summon['max'] as int,
            )),
      stats: EntityStats.fromJson(json['stats'] as Map<String, dynamic>),
      currentIntent: json['currentIntent'] != null
          ? EnemyIntent.fromJson(json['currentIntent'] as Map<String, dynamic>)
          : null,
      intentStep: json['intentStep'] as int? ?? 0,
      phaseIndex: json['phaseIndex'] as int? ?? 0,
      isBoss: json['isBoss'] as bool? ?? false,
      loot: json['loot'] as int? ?? 0,
      summonerId: json['summonerId'] as String?,
      livingSummons: json['livingSummons'] as int? ?? 0,
      auraMight: json['auraMight'] as int? ?? 0,
      packRole: PackRole.values
          .where((role) => role.name == json['packRole'])
          .firstOrNull,
      coefficient: (json['coefficient'] as num?)?.toDouble() ?? 1,
      openTierSteps: json['openTierSteps'] as int? ?? 0,
      share: (json['share'] as num?)?.toDouble() ?? 0,
      isChampion: json['isChampion'] as bool? ?? false,
      xpReward: json['xpReward'] as int? ?? 0,
      goldReward: json['goldReward'] as int? ?? 0,
    );
  }

  /// La donnée telle que `EnemyData.fromJson` la relit : sans son invocation
  /// résolue, qu'un fichier n'écrit jamais.
  static Map<String, dynamic> _dataJson(EnemyData data) => {
    'id': data.id,
    'name_en': data.nameEn,
    'name_fr': data.nameFr,
    'name_plural_fr': ?data.namePluralFr,
    'name_plural_en': ?data.namePluralEn,
    'maxHp': data.maxHp,
    'baseDamage': data.baseDamage,
    'spritePath': data.spritePath,
    'shadowPath': data.shadowPath,
    'tier': data.tier,
    'critChance': data.critChance,
    'gold': data.gold,
    'place': data.place,
    'intents': data.intents.map((i) => i.toJson()).toList(),
    if (data.phases.isNotEmpty)
      'phases': data.phases.map((p) => p.toJson()).toList(),
    'traits': data.traits.map((t) => t.toJson()).toList(),
  };

  Map<String, dynamic> toJson() {
    final link = data.summon;
    return {
      'id': id,
      'data': _dataJson(data),
      if (link != null)
        'summon': {'data': _dataJson(link.enemy), 'max': link.max},
      'stats': stats.toJson(),
      'currentIntent': currentIntent?.toJson(),
      'intentStep': intentStep,
      'phaseIndex': phaseIndex,
      'isBoss': isBoss,
      'loot': loot,
      'summonerId': summonerId,
      'livingSummons': livingSummons,
      'auraMight': auraMight,
      'packRole': packRole?.name,
      'coefficient': coefficient,
      'openTierSteps': openTierSteps,
      'share': share,
      'isChampion': isChampion,
      'xpReward': xpReward,
      'goldReward': goldReward,
    };
  }
}
