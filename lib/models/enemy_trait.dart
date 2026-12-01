import 'package:meta/meta.dart';

import 'enemy_intent.dart';

/// Les genres de trait : un effet permanent que l'ennemi porte dès le début du
/// combat (spec P-05 vague 4, §4.3).
enum TraitKind { dodge, riposte }

/// Un trait d'ennemi : une chance, et pour la riposte son effet. Les
/// constructeurs admettent 0 % (le débogage le force) ; le chargement exige de
/// 1 à 100.
@immutable
sealed class EnemyTrait {
  const EnemyTrait();

  TraitKind get kind;

  /// La chance, en pourcentage.
  int get chance;

  EnemyTrait withChance(int chance);

  Map<String, dynamic> toJson();

  static const List<String> _admittedKeys = ['type', 'chance', 'effects'];

  /// Lit un trait. Refuse, dans l'ordre : une clé hors des clés admises, un
  /// type absent ou inconnu, une chance absente ou hors de 1 à 100, `effects`
  /// sur une esquive, puis sur une riposte `effects` absente, vide ou de plus
  /// d'un effet, et tout effet hors de [RiposteTrait.castable].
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
    final chance = json['chance'];
    if (chance is! int || chance < 1 || chance > 100) {
      throw FormatException('chance `$chance` — admise : de 1 à 100');
    }
    switch (kind) {
      case TraitKind.dodge:
        if (json.containsKey('effects')) {
          throw const FormatException('`effects` refusée sur une esquive');
        }
        return DodgeTrait(chance);
      case TraitKind.riposte:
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
}

/// L'esquive : chaque coup du héros a [chance] % de manquer (spec P-05 vague
/// 4, B4).
final class DodgeTrait extends EnemyTrait {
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
final class RiposteTrait extends EnemyTrait {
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
