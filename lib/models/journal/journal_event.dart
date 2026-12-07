import 'dart:convert';

import 'package:meta/meta.dart';

/// Un événement du journal de run : le socle commun, puis les champs propres à
/// son [type]. Une ligne du fichier est un événement.
@immutable
class JournalEvent {
  const JournalEvent({
    required this.seq,
    required this.at,
    required this.runId,
    required this.act,
    required this.level,
    required this.nodeId,
    required this.type,
    this.fields = const {},
  });

  final int seq;
  final DateTime at;
  final String runId;
  final int act;
  final int level;
  final String? nodeId;
  final String type;
  final Map<String, Object?> fields;

  /// Le socle d'abord, dans l'ordre du format, puis les champs du type.
  Map<String, Object?> toJson() => {
        'seq': seq,
        't': at.toIso8601String(),
        'run': runId,
        'act': act,
        'level': level,
        'node': nodeId,
        'type': type,
        ...fields,
      };

  /// L'événement sur une seule ligne, sans saut de ligne final.
  String toJsonLine() => jsonEncode(toJson());
}
