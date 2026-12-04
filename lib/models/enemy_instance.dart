import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';
import 'entity_stats.dart';
import 'data/enemy_data.dart';
import 'charge_track.dart';
import 'data/charge_data.dart';
import 'enemy_intent.dart';

@immutable
class EnemyInstance {
  final String id;
  final EnemyData data;
  final EntityStats stats;
  final EnemyIntent? currentIntent;
  final int intentStep;
  final bool isBoss;

  /// L'or que cet ennemi a volé au héros : il est perdu, il ne revient pas à
  /// la mort du voleur (B57).
  final int loot;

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

  /// La valeur jouée et affichée de [effect] (spec P-05 vague 3, §5.1) : sur
  /// un `damage`, l'échelle d'apparition et la Puissance de combat ; tout
  /// autre effet tel qu'écrit (A7). La riposte s'en servira hors des
  /// intentions. Chaque coup d'un coup multiple vaut l'échelle plus la
  /// Puissance gagnée, sans plancher ; un coup unique ne tombe pas sous la
  /// Puissance effective.
  EnemyEffect effectiveEffect(EnemyEffect effect) {
    if (effect.effect.type != 'damage') return effect;
    final double spawnMultiplier = data.baseDamage > 0
        ? stats.might / data.baseDamage
        : 1.0;
    final int scaledValue = (effect.effect.value * spawnMultiplier).round();
    final int inBattleBonus = stats.effectiveMight - stats.might;
    final int perHit = scaledValue + inBattleBonus;
    if (effect.effect.hits > 1) return effect.withValue(perHit);
    return effect.withValue(
      stats.effectiveMight > perHit ? stats.effectiveMight : perHit,
    );
  }

  /// L'intention courante, chaque effet à sa valeur effective.
  EnemyIntent? get effectiveIntent {
    final intent = currentIntent;
    if (intent == null) return null;
    return EnemyIntent([
      for (final effect in intent.effects) effectiveEffect(effect),
    ]);
  }

  EnemyInstance({
    String? id,
    required this.data,
    required this.stats,
    this.currentIntent,
    this.intentStep = 0,
    this.isBoss = false,
    this.loot = 0,
  }) : id = id ?? const Uuid().v4();

  EnemyInstance copyWith({
    String? id,
    EnemyData? data,
    EntityStats? stats,
    EnemyIntent? currentIntent,
    int? intentStep,
    bool? isBoss,
    int? loot,
    bool clearIntent = false,
  }) {
    return EnemyInstance(
      id: id ?? this.id,
      data: data ?? this.data,
      stats: stats ?? this.stats,
      currentIntent: clearIntent ? null : (currentIntent ?? this.currentIntent),
      intentStep: intentStep ?? this.intentStep,
      isBoss: isBoss ?? this.isBoss,
      loot: loot ?? this.loot,
    );
  }

  factory EnemyInstance.fromJson(Map<String, dynamic> json) {
    return EnemyInstance(
      id: json['id'] as String,
      data: EnemyData.fromJson(json['data'] as Map<String, dynamic>),
      stats: EntityStats.fromJson(json['stats'] as Map<String, dynamic>),
      currentIntent: json['currentIntent'] != null
          ? EnemyIntent.fromJson(json['currentIntent'] as Map<String, dynamic>)
          : null,
      intentStep: json['intentStep'] as int? ?? 0,
      isBoss: json['isBoss'] as bool? ?? false,
      loot: json['loot'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'data': {
      'id': data.id,
      'name_en': data.nameEn,
      'name_fr': data.nameFr,
      'maxHp': data.maxHp,
      'baseDamage': data.baseDamage,
      'spritePath': data.spritePath,
      'shadowPath': data.shadowPath,
      'tier': data.tier,
      'critChance': data.critChance,
      'gold': data.gold,
      'place': data.place,
      'intents': data.intents.map((i) => i.toJson()).toList(),
      'traits': data.traits.map((t) => t.toJson()).toList(),
    },
    'stats': stats.toJson(),
    'currentIntent': currentIntent?.toJson(),
    'intentStep': intentStep,
    'isBoss': isBoss,
    'loot': loot,
  };
}
