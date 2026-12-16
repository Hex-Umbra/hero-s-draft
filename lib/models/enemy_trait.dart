import 'package:meta/meta.dart';

import 'enemy_intent.dart';

/// Les genres de trait : un effet permanent que l'ennemi porte dès le début du
/// combat (spec P-05 vague 4, §4.3 ; la meute, vague 5, §4.4).
enum TraitKind { dodge, riposte, pack }

/// Le rang d'un ennemi dans son combat, d'où se lit la chance de ses traits :
/// le champion d'une élite, un ennemi d'un nœud d'élite (ou de boss, jusqu'aux
/// ennemis de boss de 0.7.0), ou tout autre ennemi.
enum EnemyRank { normal, elite, champion }

/// La chance d'un trait, en pourcentage, par rang : écrite en JSON par un
/// entier, la même à tout rang, ou par une table qui nomme les trois rangs,
/// `{"normal": 10, "elite": 20, "champion": 33}`.
@immutable
final class TraitChance {
  final int normal;
  final int elite;
  final int champion;

  const TraitChance({
    required this.normal,
    required this.elite,
    required this.champion,
  })  : assert(normal >= 0 && normal <= 100),
        assert(elite >= 0 && elite <= 100),
        assert(champion >= 0 && champion <= 100);

  /// La même chance à tout rang.
  const TraitChance.flat(int chance)
      : this(normal: chance, elite: chance, champion: chance);

  /// La chance au rang [rank].
  int at(EnemyRank rank) => switch (rank) {
        EnemyRank.normal => normal,
        EnemyRank.elite => elite,
        EnemyRank.champion => champion,
      };

  /// Lit une chance : un entier de 1 à 100, ou une table qui porte les trois
  /// rangs, chacun de 1 à 100, et aucune autre clé.
  factory TraitChance.fromJson(Object? raw) {
    if (raw is Map) {
      for (final key in raw.keys) {
        if (!EnemyRank.values.any((rank) => rank.name == key)) {
          throw FormatException(
            'rang `$key` refusé dans une chance — admis : '
            '${EnemyRank.values.map((r) => '`${r.name}`').join(', ')}',
          );
        }
      }
      int rate(EnemyRank rank) {
        final chance = raw[rank.name];
        if (chance is! int || chance < 1 || chance > 100) {
          throw FormatException(
            'chance `$chance` au rang `${rank.name}` — admise : de 1 à 100',
          );
        }
        return chance;
      }

      return TraitChance(
        normal: rate(EnemyRank.normal),
        elite: rate(EnemyRank.elite),
        champion: rate(EnemyRank.champion),
      );
    }
    if (raw is! int || raw < 1 || raw > 100) {
      throw FormatException('chance `$raw` — admise : de 1 à 100');
    }
    return TraitChance.flat(raw);
  }

  /// Un entier si la chance est la même à tout rang, sinon la table.
  Object toJson() => normal == elite && elite == champion
      ? normal
      : {
          for (final rank in EnemyRank.values) rank.name: at(rank),
        };

  @override
  bool operator ==(Object other) =>
      other is TraitChance &&
      other.normal == normal &&
      other.elite == elite &&
      other.champion == champion;

  @override
  int get hashCode => Object.hash(normal, elite, champion);

  @override
  String toString() => 'TraitChance(${toJson()})';
}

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
  /// 100 ([TraitChance.fromJson]), `effects` sur une esquive, puis sur une
  /// riposte `effects` absente, vide ou de plus d'un effet, et tout effet hors
  /// de [RiposteTrait.castable].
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
        final chance = TraitChance.fromJson(json['chance']);
        if (json.containsKey('effects')) {
          throw const FormatException('`effects` refusée sur une esquive');
        }
        return DodgeTrait.ranked(chance);
      case TraitKind.riposte:
        final chance = TraitChance.fromJson(json['chance']);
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
          final status = effect.effect.statusId;
          throw FormatException(
            "`${effect.effect.type}`${status == null ? '' : ' (`$status`)'} "
            "vers `${effect.target.name}` n'est pas un effet de riposte — "
            'admis : '
            '${RiposteTrait.castable.map((line) => line.label).join(', ')}',
          );
        }
        return RiposteTrait.ranked(chance, [effect]);
    }
  }
}

/// Un trait qui se déclenche au hasard : sa chance par rang, en pourcentage,
/// que le débogage peut forcer.
sealed class ChanceTrait extends EnemyTrait {
  /// [chance] % à tout rang.
  const ChanceTrait.flat(int chance)
      : _flat = chance,
        _ranked = null,
        assert(chance >= 0 && chance <= 100);

  const ChanceTrait.ranked(TraitChance chances)
      : _flat = 0,
        _ranked = chances;

  final int _flat;
  final TraitChance? _ranked;

  /// La chance, par rang.
  TraitChance get chances => _ranked ?? TraitChance.flat(_flat);

  /// La chance, en pourcentage, au rang [rank].
  int chanceAt(EnemyRank rank) => chances.at(rank);

  /// Le même trait, à [chance] % à tout rang.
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
  /// [chance] % à tout rang.
  const DodgeTrait(super.chance) : super.flat();

  const DodgeTrait.ranked(super.chances) : super.ranked();

  @override
  TraitKind get kind => TraitKind.dodge;

  @override
  DodgeTrait withChance(int chance) => DodgeTrait(chance);

  @override
  Map<String, dynamic> toJson() =>
      {'type': 'dodge', 'chance': chances.toJson()};
}

/// La riposte : le héros qui frappe le porteur subit [effects] avec la chance
/// du rang du porteur (spec P-05 vague 4, B71).
final class RiposteTrait extends ChanceTrait {
  final List<EnemyEffect> effects;

  /// [chance] % à tout rang.
  const RiposteTrait(super.chance, this.effects) : super.flat();

  const RiposteTrait.ranked(super.chances, this.effects) : super.ranked();

  /// Les lignes de [EnemyEffect.castable] qu'une riposte admet : un statut
  /// posé sur le héros, de ceux qui suivent un coup — la marque, seule dans
  /// son intention, n'en est pas (bestiaire, vague 9, A37).
  static Iterable<CastableEffect> get castable => EnemyEffect.castable.where(
        (line) =>
            line.type == 'apply_status' &&
            line.target == EnemyEffectTarget.hero &&
            line.role == CastableRole.follow,
      );

  @override
  TraitKind get kind => TraitKind.riposte;

  @override
  RiposteTrait withChance(int chance) => RiposteTrait(chance, effects);

  @override
  Map<String, dynamic> toJson() => {
        'type': 'riposte',
        'chance': chances.toJson(),
        'effects': [for (final effect in effects) effect.toJson()],
      };
}
