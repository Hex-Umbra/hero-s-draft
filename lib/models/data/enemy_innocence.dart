import 'package:meta/meta.dart';

import '../enemy_intent.dart';
import 'bilingual_pair.dart';

/// Ce que prend l'ennemi dont le coup à `perFault` tombe sans aucune faute
/// (biomes, vague 4, F14), le bloc `innocent` de son intention : une altération
/// à durée, telle qu'écrite à tout acte, et son cri.
///
/// [duration] vieillit une première fois à la fin de la phase ennemie où elle
/// naît : 3 couvre deux tours entiers du héros.
@immutable
class EnemyInnocence {
  final String statusId;
  final int value;
  final int duration;
  final String shoutFr;
  final String shoutEn;

  const EnemyInnocence({
    required this.statusId,
    required this.value,
    required this.duration,
    required this.shoutFr,
    required this.shoutEn,
  });

  static const _keys = [
    'statusId',
    'value',
    'duration',
    'shout_fr',
    'shout_en',
  ];

  String shoutOf(String locale) => locale == 'fr' ? shoutFr : shoutEn;

  /// Refuse toute autre clé que [_keys], un statut hors de
  /// [EnemyEffect.timedAfflictions], une valeur ou une durée sous 1, et un cri
  /// absent ou vide.
  factory EnemyInnocence.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('un objet est exigé');
    }
    for (final key in json.keys) {
      if (!_keys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée — admises : '
          '${_keys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final statusId = json['statusId'];
    if (!EnemyEffect.timedAfflictions.contains(statusId)) {
      throw FormatException(
        '`statusId` est une altération à durée : '
        '${EnemyEffect.timedAfflictions.map((id) => '`$id`').join(', ')} — '
        'reçu `$statusId`',
      );
    }
    for (final key in const ['value', 'duration']) {
      final number = json[key];
      if (number is! int || number < 1) {
        throw FormatException(
          '`$key` est un entier, au moins 1 — reçu `$number`',
        );
      }
    }
    final (shoutFr, shoutEn) = bilingualPair(json, 'shout');
    return EnemyInnocence(
      statusId: statusId as String,
      value: json['value'] as int,
      duration: json['duration'] as int,
      shoutFr: shoutFr,
      shoutEn: shoutEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'statusId': statusId,
        'value': value,
        'duration': duration,
        'shout_fr': shoutFr,
        'shout_en': shoutEn,
      };
}
