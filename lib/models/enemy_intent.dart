import 'package:meta/meta.dart';

import 'data/card_data.dart';

/// Une intention : ses effets, dans l'ordre où ils se résolvent (spec P-05
/// vague 3, §4.2). Le cycle d'un ennemi est sa liste `intents` (A2).
@immutable
class EnemyIntent {
  /// Le nombre d'effets qu'une intention porte au plus en `0.6.3` (A5) ; la
  /// vague 4 le porte à deux, avec la phrase d'une intention à deux effets.
  static const int maxEffects = 1;

  final List<EnemyEffect> effects;

  const EnemyIntent(this.effects);

  /// Refuse l'ancien format — `type` ou `value` à la racine (A15) —, toute
  /// autre clé que `effects`, et `effects` absente, vide ou de plus de
  /// [maxEffects] effets (A5).
  factory EnemyIntent.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('type') || json.containsKey('value')) {
      throw const FormatException(
        "format d'avant `0.6.3` : écrire `effects`",
      );
    }
    for (final key in json.keys) {
      if (key != 'effects') {
        throw FormatException(
          'clé `$key` refusée sur une intention — admise : `effects`',
        );
      }
    }
    final raw = json['effects'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`effects` est exigée, et non vide');
    }
    if (raw.length > maxEffects) {
      throw FormatException(
        '${raw.length} effets : une intention en porte $maxEffects en `0.6.3`',
      );
    }
    return EnemyIntent([
      for (final effect in raw)
        EnemyEffect.fromJson(effect as Map<String, dynamic>),
    ]);
  }

  Map<String, dynamic> toJson() => {
        'effects': [for (final effect in effects) effect.toJson()],
      };

  /// L'effet qui nomme l'intention et dit sa phrase : le premier (§6.2).
  EnemyEffect get lead => effects.first;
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

  /// La table des effets qu'un ennemi sait lancer : l'unique déclaration, lue
  /// par le chargement, l'éditeur de contenu et les tests. Une ligne de plus
  /// demande aussi son genre dans [IntentKind.of] et ses lecteurs.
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

  /// Lit un effet d'ennemi. Refuse, dans l'ordre : une clé hors des clés
  /// admises, `target` absente ou inconnue, `statusId` ou `duration` sur un
  /// effet qui n'est pas `apply_status`, puis tout effet absent de [castable].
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

  /// Le genre d'un effet d'ennemi ; lève une [ArgumentError] si aucun genre
  /// ne lui est donné : toute ligne de [EnemyEffect.castable] en exige un.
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
