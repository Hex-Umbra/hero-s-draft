import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/journal/journal_providers.dart';
import 'package:roguelike_card_game/game/services/journal/journal_sinks.dart';
import 'package:roguelike_card_game/models/journal/journal_event.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';

/// Un disque en memoire : seuls les appels que le puits fichier utilise sont
/// surcharges.
class _RecordingFs extends IoContentFileSystem {
  _RecordingFs({this.failFirstAppend = false});

  final bool failFirstAppend;
  final Map<String, String> files = {};
  final Set<String> directories = {};
  int createDirectoryCalls = 0;
  int appendCalls = 0;

  @override
  bool directoryExists(String path) => directories.contains(path);

  @override
  void createDirectory(String path) {
    createDirectoryCalls++;
    directories.add(path);
  }

  @override
  Future<void> appendFile(String path, String contents) async {
    appendCalls++;
    if (failFirstAppend && appendCalls == 1) {
      throw const FileSystemException('disque verrouille');
    }
    files[path] = (files[path] ?? '') + contents;
  }
}

void main() {
  late List<String> printed;

  setUp(() {
    printed = [];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message!);
    addTearDown(() => debugPrint = original);
  });

  test('un evenement s ecrit en une ligne, socle d abord', () {
    final event = JournalEvent(
      seq: 3,
      at: DateTime(2026, 12, 5, 14, 3, 12),
      runId: 'r',
      act: 2,
      level: 4,
      nodeId: 'n_1',
      type: 'encounter',
      fields: const {'price': 40.0},
    );

    final line = event.toJsonLine();

    expect(line.contains('\n'), isFalse);
    final keys = (jsonDecode(line) as Map<String, Object?>).keys.toList();
    expect(keys, ['seq', 't', 'run', 'act', 'level', 'node', 'type', 'price']);
  });

  test('la console recoit la ligne exacte prefixee', () {
    ConsoleJournalSink().write('f.jsonl', '{"a":1}');

    expect(printed, ['[journal] {"a":1}']);
  });

  test('le fichier recoit les lignes dans l ordre, dossier cree une fois',
      () async {
    final fs = _RecordingFs();
    final sink = FileJournalSink(fs, '/d');

    sink.write('run.jsonl', 'l1');
    sink.write('run.jsonl', 'l2');
    sink.write('run.jsonl', 'l3');
    await sink.idle;

    expect(fs.files['/d/run.jsonl'], 'l1\nl2\nl3\n');
    expect(fs.createDirectoryCalls, 1);
  });

  test('une ecriture qui echoue ne leve pas et n arrete pas les suivantes',
      () async {
    final fs = _RecordingFs(failFirstAppend: true);
    final sink = FileJournalSink(fs, '/d');

    sink.write('run.jsonl', 'l1');
    sink.write('run.jsonl', 'l2');
    await sink.idle;

    expect(fs.files['/d/run.jsonl'], 'l2\n');
    expect(
      printed.where((m) => m.startsWith('[journal] ecriture impossible')),
      hasLength(1),
    );
  });

  test('le dossier : l option, puis la racine, puis rien', () {
    expect(
      journalDirectory(override: r'C:\tmp\j\', projectRoot: '/repo'),
      'C:/tmp/j',
    );
    expect(
      journalDirectory(override: '', projectRoot: '/repo'),
      '/repo/run_journal',
    );
    expect(journalDirectory(override: '', projectRoot: null), isNull);
  });

  test('le nom du fichier porte la date, l heure et le heros', () {
    expect(
      journalFileName(DateTime(2026, 12, 5, 9, 3, 7), 'paladin'),
      'run_2026-12-05_09-03-07_paladin.jsonl',
    );
  });

  test('appendFile ajoute sur le disque reel', () async {
    final dir = Directory.systemTemp.createTempSync('journal_append');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/a.jsonl'.replaceAll('\\', '/');

    await const IoContentFileSystem().appendFile(path, 'a\n');
    await const IoContentFileSystem().appendFile(path, 'b\n');

    expect(File(path).readAsStringSync(), 'a\nb\n');
  });

  test('le dossier : debug suit le depot, release le dossier de donnees', () {
    final debug = journalFolder(
      debug: true,
      override: '',
      projectRoot: 'C:/r',
      supportDirectory: 'C:/s',
    );
    expect(debug?.path, 'C:/r/run_journal');
    expect(debug?.prunable, isFalse);

    final release = journalFolder(
      debug: false,
      override: '',
      projectRoot: 'C:/r',
      supportDirectory: 'C:/s',
    );
    expect(release?.path, 'C:/s/run_journal');
    expect(release?.prunable, isTrue);

    expect(
      journalFolder(
        debug: false,
        override: '',
        projectRoot: 'C:/r',
        supportDirectory: null,
      ),
      isNull,
    );
    expect(
      journalFolder(
        debug: false,
        override: '',
        projectRoot: 'C:/r',
        supportDirectory: r'C:\s',
      )?.path,
      'C:/s/run_journal',
    );
    expect(
      journalFolder(
        debug: false,
        override: 'D:/x',
        projectRoot: 'C:/r',
        supportDirectory: 'C:/s',
      )?.path,
      'C:/s/run_journal',
    );
  });

  test('la porte : debug toujours, release selon l interrupteur et le dossier',
      () {
    for (final enabled in [false, true]) {
      for (final hasFolder in [false, true]) {
        expect(
          shouldRecordJournal(
            debug: false,
            enabled: enabled,
            hasFolder: hasFolder,
          ),
          enabled && hasFolder,
        );
      }
    }
    expect(
      shouldRecordJournal(debug: true, enabled: false, hasFolder: false),
      isTrue,
    );
  });

  test('la version vient de la premiere note de patch', () {
    expect(
      versionFromPatchNotes('[{"version":"0.6.8"},{"version":"0.6.7"}]'),
      '0.6.8',
    );
    for (final raw in ['[]', '{}', 'pas du json', '[{"titre":"x"}]']) {
      expect(versionFromPatchNotes(raw), isNull);
    }
  });

  test('JournalFolder : l egalite porte sur le chemin et la nature', () {
    const a = JournalFolder('x/run_journal', prunable: true);
    expect(a, const JournalFolder('x/run_journal', prunable: true));
    expect(a.hashCode, const JournalFolder('x/run_journal', prunable: true).hashCode);
    expect(a, isNot(const JournalFolder('x/run_journal', prunable: false)));
    expect(a, isNot(const JournalFolder('y/run_journal', prunable: true)));
  });
}
