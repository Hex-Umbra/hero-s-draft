import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/journal/journal_files.dart';
import 'package:roguelike_card_game/game/services/journal/journal_providers.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';

void main() {
  test('seuls les run_*.jsonl comptent, du plus recent au plus ancien', () {
    expect(
      journalRunFiles([
        'console_2026-12-06_14-08-15_paladin_web.log',
        'enregistrements.md',
        'run_2026-12-06_14-08-15_paladin.jsonl',
        'run_2026-12-07_09-00-00_mage.jsonl',
        'run_x.jsonl.tmp',
      ]),
      [
        'run_2026-12-07_09-00-00_mage.jsonl',
        'run_2026-12-06_14-08-15_paladin.jsonl',
      ],
    );
  });

  test('au-dela de keep, les plus anciens sont a effacer', () {
    final names = [
      for (var n = 1; n <= 5; n++) 'run_2026-12-0${n}_10-00-00_mage.jsonl',
    ];
    expect(journalFilesToPrune(names, keep: 3), [
      'run_2026-12-02_10-00-00_mage.jsonl',
      'run_2026-12-01_10-00-00_mage.jsonl',
    ]);
    expect(journalFilesToPrune(names, keep: 10), isEmpty);
  });

  test('un dossier non elague n est jamais touche', () {
    final dir = Directory.systemTemp.createTempSync('journal_prune_');
    addTearDown(() => dir.deleteSync(recursive: true));
    for (var n = 1; n <= 3; n++) {
      File('${dir.path}/run_2026-12-0${n}_10-00-00_mage.jsonl')
          .writeAsStringSync('{}');
    }
    final path = dir.path.replaceAll('\\', '/');
    pruneJournalFolder(
      IoContentFileSystem(),
      JournalFolder(path, prunable: false),
      keep: 1,
    );
    expect(dir.listSync(), hasLength(3));
  });

  test('le dossier de release garde les journalKeepCount - 1 plus recents', () {
    final dir = Directory.systemTemp.createTempSync('journal_prune_');
    addTearDown(() => dir.deleteSync(recursive: true));
    for (var n = 0; n < 101; n++) {
      File('${dir.path}/run_2026-12-10_10-00-${n.toString().padLeft(3, '0')}_mage.jsonl')
          .writeAsStringSync('{}');
    }
    File('${dir.path}/notes.txt').writeAsStringSync('x');
    final path = dir.path.replaceAll('\\', '/');
    pruneJournalFolder(IoContentFileSystem(), JournalFolder(path, prunable: true));
    final names = dir.listSync().map((e) => e.uri.pathSegments.last).toList();
    final runs = names.where((n) => n.startsWith('run_')).toList()..sort();
    expect(runs, hasLength(journalKeepCount - 1));
    expect(names, contains('notes.txt'));
    expect(runs.first, contains('-002_'));
  });
}
