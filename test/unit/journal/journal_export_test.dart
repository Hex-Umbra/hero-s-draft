import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/journal/journal_export.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';

class _FakeDialog implements JournalSaveDialog {
  _FakeDialog(this.result);

  final String? result;
  int calls = 0;
  String? fileName;
  Uint8List? bytes;

  @override
  Future<String?> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    calls++;
    this.fileName = fileName;
    this.bytes = bytes;
    return result;
  }
}

class _UnreadableFileSystem extends IoContentFileSystem {
  const _UnreadableFileSystem();

  @override
  Uint8List readBytes(String path) => throw const FileSystemException('refus');
}

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('journal_export_'));
  tearDown(() => dir.deleteSync(recursive: true));

  JournalExporter exporter(
    _FakeDialog dialog, {
    String? folder,
    IoContentFileSystem fs = const IoContentFileSystem(),
  }) => JournalExporter(
    fs: fs,
    folder: folder ?? dir.path.replaceAll('\\', '/'),
    dialog: dialog,
    clock: () => DateTime(2026, 12, 10, 18, 5),
  );

  test('le nom du zip porte la date', () {
    expect(
      journalExportFileName(DateTime(2026, 12, 10, 18, 5)),
      'herosdraft_journaux_2026-12-10.zip',
    );
  });

  test('le zip ne contient que les journaux, sous leur nom nu', () async {
    const runs = {
      'run_2026-12-06_14-08-15_paladin.jsonl': [1, 2, 3, 250],
      'run_2026-12-07_09-00-00_mage.jsonl': [4, 5, 6, 0, 255],
    };
    runs.forEach((name, bytes) => File('${dir.path}/$name').writeAsBytesSync(bytes));
    File('${dir.path}/console_2026-12-06.log').writeAsStringSync('x');
    File('${dir.path}/enregistrements.md').writeAsStringSync('x');
    final dialog = _FakeDialog('C:/out/z.zip');

    expect(await exporter(dialog).export(), JournalExportOutcome.exported);

    expect(dialog.fileName, 'herosdraft_journaux_2026-12-10.zip');
    final archive = ZipDecoder().decodeBytes(dialog.bytes!);
    expect(archive.map((f) => f.name).toSet(), runs.keys.toSet());
    for (final file in archive) {
      expect(file.name, isNot(contains('/')));
      expect(file.name, isNot(contains('\\')));
      expect(file.content, runs[file.name]);
    }
  });

  test('sans journal : empty, la boite ne s ouvre pas', () async {
    File('${dir.path}/enregistrements.md').writeAsStringSync('x');
    final dialog = _FakeDialog('C:/out/z.zip');
    final export = exporter(dialog);

    expect(export.fileCount, 0);
    expect(await export.export(), JournalExportOutcome.empty);
    expect(dialog.calls, 0);
  });

  test('boite annulee : cancelled', () async {
    File('${dir.path}/run_2026-12-06_14-08-15_paladin.jsonl')
        .writeAsStringSync('{}');

    expect(await exporter(_FakeDialog(null)).export(), JournalExportOutcome.cancelled);
  });

  test('une erreur de lecture : failed, jamais une exception', () async {
    File('${dir.path}/run_2026-12-06_14-08-15_paladin.jsonl')
        .writeAsStringSync('{}');
    final dialog = _FakeDialog('C:/out/z.zip');

    expect(
      await exporter(dialog, fs: const _UnreadableFileSystem()).export(),
      JournalExportOutcome.failed,
    );
    expect(dialog.calls, 0);
  });

  test('dossier absent : empty', () async {
    final dialog = _FakeDialog('C:/out/z.zip');

    expect(
      await exporter(dialog, folder: '${dir.path.replaceAll('\\', '/')}/absent').export(),
      JournalExportOutcome.empty,
    );
  });
}
