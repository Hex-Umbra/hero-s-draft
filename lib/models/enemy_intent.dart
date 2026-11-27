import 'package:meta/meta.dart';

import 'data/card_data.dart';

enum IntentType { attack, defend, buff }

class EnemyIntent {
  final IntentType type;
  final int value;

  EnemyIntent({required this.type, required this.value});

  factory EnemyIntent.fromJson(Map<String, dynamic> json) {
    return EnemyIntent(
      type: IntentType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => IntentType.attack,
      ),
      value: json['value'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.toString().split('.').last,
    'value': value,
  };
}

/// Qui un effet d'ennemi vise : le héros, ou le lanceur lui-même.
enum EnemyEffectTarget { hero, self }

/// Une ligne de la table des effets qu'un ennemi sait lancer.
@immutable
class CastableEffect {
  final String type;
  final EnemyEffectTarget target;
  final Set<String>? statusIds;

  const CastableEffect(this.type, this.target, {this.statusIds});

  bool admits(EnemyEffect effect) =>
      effect.effect.type == type &&
      effect.target == target &&
      (statusIds == null || statusIds!.contains(effect.effect.statusId));

  String get label => statusIds == null
      ? '`$type` → `${target.name}`'
      : '`$type` (${statusIds!.map((id) => '`$id`').join(', ')}) → '
          '`${target.name}`';
}

/// Un effet de carte, plus la cible qu'il vise.
@immutable
class EnemyEffect {
  final CardEffect effect;
  final EnemyEffectTarget target;

  const EnemyEffect(this.effect, this.target);

  static const List<CastableEffect> castable = [
    CastableEffect('damage', EnemyEffectTarget.hero),
    CastableEffect('armor', EnemyEffectTarget.self),
    CastableEffect(
      'apply_status',
      EnemyEffectTarget.self,
      statusIds: {'might'},
    ),
  ];

  static const List<String> _admittedKeys = [
    'type',
    'value',
    'statusId',
    'duration',
    'target',
  ];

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
        "`target` est exigée sur un effet d'ennemi : `hero` ou `self`",
      );
    }
    final target = EnemyEffectTarget.values
        .where((t) => t.name == rawTarget)
        .firstOrNull;
    if (target == null) {
      throw FormatException(
        'cible `$rawTarget` inconnue : `hero` ou `self`',
      );
    }
    final effect = EnemyEffect(CardEffect.fromJson(json), target);
    if (!castable.any((line) => line.admits(effect))) {
      final status = effect.effect.statusId;
      throw FormatException(
        '`${effect.effect.type}`${status == null ? '' : ' (`$status`)'} '
        "vers `${target.name}` n'est pas un effet d'ennemi — admis : "
        '${castable.map((line) => line.label).join(', ')}',
      );
    }
    return effect;
  }

  Map<String, dynamic> toJson() => {
        ...effect.toJson(),
        'target': target.name,
      };

  EnemyEffect withValue(int value) =>
      EnemyEffect(effect.copyWithValue(value), target);
}

/// Le genre d'une intention, d'où se lisent son icône et son libellé.
enum IntentKind {
  quickAttack,
  attack,
  heavyAttack,
  devastatingAttack,
  defend,
  buff;

  static const List<int> attackThresholds = [6, 12, 20];

  static IntentKind ofDamage(int damage) =>
      values[attackThresholds.where((t) => t <= damage).length];

  static IntentKind of(EnemyEffect effect) {
    switch (effect.effect.type) {
      case 'damage':
        return ofDamage(effect.effect.value);
      case 'armor':
        return defend;
      case 'apply_status' when effect.effect.statusId == 'might':
        return buff;
    }
    throw ArgumentError.value(
      effect.effect.type,
      'effect',
      "aucun genre d'intention pour cet effet",
    );
  }
}
