import 'package:meta/meta.dart';

import 'enemy_intent.dart';

/// Les genres de trait : un effet permanent que l'ennemi porte dès le début du
/// combat (spec P-05 vague 4, §4.3 ; la meute, vague 5, §4.4).
enum TraitKind { dodge, riposte, pack }

/// Le rôle d'un porteur de meute sur le plateau (spec P-05 vague 5, §5.5) :
/// l'invocateur, un invoqué dont l'invocateur vit, ou un invoqué orphelin.
enum PackRole { leader, member, orphan }

/// Un trait d'ennemi. Les constructeurs des traits à chance admettent 0 % (le
/// débogage le force) ; le chargement exige de 1 à 100.
@immutable
sealed class EnemyTrait {
  const EnemyTrait();

  TraitKind get kind;

  Map<String, dynamic> toJson();

  static const List<String> _admittedKeys = [
    'type',
    'chance',
    'effects',
    'value',
  ];

  /// Lit un trait. Refuse, dans l'ordre : une clé hors des clés admises, un
  /// type absent ou inconnu ; sur `pack`, `chance` ou `effects`, puis `value`
  /// absente ou sous 1 ; ailleurs `value`, une chance absente ou hors de 1 à
  /// 100, `effects` sur une esquive, puis sur une riposte `effects` absente,
  /// vide ou de plus d'un effet, et tout effet hors de [RiposteTrait.castable].
  factory EnemyTrait.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur un trait — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final type = json['type'];
    final kind = TraitKind.values.where((k) => k.name == type).firstOrNull;
    if (kind == null) {
      throw FormatException(
        'type de trait `$type` inconnu — admis : '
        '${TraitKind.values.map((k) => '`${k.name}`').join(', ')}',
      );
    }
    if (kind != TraitKind.pack && json.containsKey('value')) {
      throw const FormatException('`value` ne se lit que sur `pack`');
    }
    switch (kind) {
      case TraitKind.pack:
        if (json.containsKey('chance') || json.containsKey('effects')) {
          throw const FormatException('`pack` refuse `chance` et `effects`');
        }
        final value = json['value'];
        if (value is! int || value < 1) {
          throw const FormatException('`pack` exige `value`, au moins 1');
        }
        return PackTrait(value);
      case TraitKind.dodge:
        final chance = _chanceOf(json);
        if (json.containsKey('effects')) {
          throw const FormatException('`effects` refusée sur une esquive');
        }
        return DodgeTrait(chance);
      case TraitKind.riposte:
        final chance = _chanceOf(json);
        final raw = json['effects'];
        if (raw is! List || raw.isEmpty) {
          throw const FormatException(
            '`effects` est exigée sur une riposte, et non vide',
          );
        }
        if (raw.length > 1) {
          throw FormatException(
            '${raw.length} effets : une riposte en porte 1 en 0.6.4',
          );
        }
        final effect = EnemyEffect.fromJson(raw.first as Map<String, dynamic>);
        if (!RiposteTrait.castable.any((line) => line.admits(effect))) {
          throw FormatException(
            "`${effect.effect.type}` vers `${effect.target.name}` n'est pas "
            'un effet de riposte — admis : '
            '${RiposteTrait.castable.map((line) => line.label).join(', ')}',
          );
        }
        return RiposteTrait(chance, [effect]);
    }
  }

  /// La chance d'un trait à chance : un entier de 1 à 100.
  static int _chanceOf(Map<String, dynamic> json) {
    final chance = json['chance'];
    if (chance is! int || chance < 1 || chance > 100) {
      throw FormatException('chance `$chance` — admise : de 1 à 100');
    }
    return chance;
  }
}

/// Un trait qui se déclenche au hasard : sa chance, en pourcentage, que le
/// débogage peut forcer.
sealed class ChanceTrait extends EnemyTrait {
  const ChanceTrait();

  /// La chance, en pourcentage.
  int get chance;

  ChanceTrait withChance(int chance);
}

/// La meute : [value] de Puissance par lien (spec P-05 vague 5, §4.4) — sur
/// l'invocateur, par invoqué vivant ; sur l'invoqué, tant que son invocateur
/// vit. Sans chance.
final class PackTrait extends EnemyTrait {
  final int value;

  const PackTrait(this.value) : assert(value >= 1);

  @override
  TraitKind get kind => TraitKind.pack;

  @override
  Map<String, dynamic> toJson() => {'type': 'pack', 'value': value};
}

/// L'esquive : chaque coup du héros a [chance] % de manquer (spec P-05 vague
/// 4, B4).
final class DodgeTrait extends ChanceTrait {
  @override
  final int chance;

  const DodgeTrait(this.chance) : assert(chance >= 0 && chance <= 100);

  @override
  TraitKind get kind => TraitKind.dodge;

  @override
  DodgeTrait withChance(int chance) => DodgeTrait(chance);

  @override
  Map<String, dynamic> toJson() => {'type': 'dodge', 'chance': chance};
}

/// La riposte : le héros qui frappe le porteur subit [effects] avec [chance] %
/// de chances (spec P-05 vague 4, B71).
final class RiposteTrait extends ChanceTrait {
  @override
  final int chance;
  final List<EnemyEffect> effects;

  const RiposteTrait(this.chance, this.effects)
      : assert(chance >= 0 && chance <= 100);

  /// Les lignes de [EnemyEffect.castable] qu'une riposte admet : un statut
  /// posé sur le héros.
  static Iterable<CastableEffect> get castable => EnemyEffect.castable.where(
        (line) =>
            line.type == 'apply_status' && line.target == EnemyEffectTarget.hero,
      );

  @override
  TraitKind get kind => TraitKind.riposte;

  @override
  RiposteTrait withChance(int chance) => RiposteTrait(chance, effects);

  @override
  Map<String, dynamic> toJson() => {
        'type': 'riposte',
        'chance': chance,
        'effects': [for (final effect in effects) effect.toJson()],
      };
}
