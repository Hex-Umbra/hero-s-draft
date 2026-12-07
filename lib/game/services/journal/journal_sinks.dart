import 'package:flutter/foundation.dart';

import '../../../services/content_editor/content_file_system.dart';

/// Une sortie du journal : reçoit chaque événement déjà sérialisé en une ligne.
abstract interface class JournalSink {
  void write(String fileName, String line);
}

/// Imprime la ligne exacte dans la console, préfixée de `[journal]`.
class ConsoleJournalSink implements JournalSink {
  @override
  void write(String fileName, String line) => debugPrint('[journal] $line');
}

/// Ajoute chaque ligne à `<directory>/<fileName>`.
///
/// Les ajouts sont enchaînés dans un seul `Future` : l'ordre est gardé sans
/// jamais bloquer la boucle de jeu. Une erreur d'écriture est avalée et
/// signalée une seule fois (un disque verrouillé ne doit pas inonder la
/// console) ; les écritures suivantes sont tout de même tentées.
class FileJournalSink implements JournalSink {
  FileJournalSink(this._fs, this._directory);

  final ContentFileSystem _fs;
  final String _directory;

  Future<void> _tail = Future<void>.value();
  bool _directoryReady = false;
  bool _failureReported = false;

  /// Se résout quand toutes les écritures déjà demandées sont terminées.
  Future<void> get idle => _tail;

  @override
  void write(String fileName, String line) {
    _tail = _tail.then((_) async {
      try {
        if (!_directoryReady) {
          if (!_fs.directoryExists(_directory)) _fs.createDirectory(_directory);
          _directoryReady = true;
        }
        await _fs.appendFile('$_directory/$fileName', '$line\n');
      } catch (error) {
        if (!_failureReported) {
          _failureReported = true;
          debugPrint('[journal] ecriture impossible : $error');
        }
      }
    });
  }
}
