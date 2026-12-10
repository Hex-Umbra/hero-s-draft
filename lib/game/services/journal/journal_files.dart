import 'package:flutter/foundation.dart';

import '../../../services/content_editor/content_file_system.dart';
import 'journal_providers.dart';

/// Le nombre de journaux gardés dans le dossier de release.
const journalKeepCount = 100;

/// Le nom d'un fichier de run : `run_*.jsonl`.
bool isJournalRunFile(String name) =>
    name.startsWith('run_') && name.endsWith('.jsonl');

/// Les fichiers de run de [names], du plus récent au plus ancien : le nom porte
/// `aaaa-mm-jj_hh-mm-ss`, l'ordre lexicographique est l'ordre du temps.
List<String> journalRunFiles(List<String> names) =>
    names.where(isJournalRunFile).toList()..sort((a, b) => b.compareTo(a));

/// Les fichiers de run au-delà des [keep] plus récents.
List<String> journalFilesToPrune(List<String> names, {required int keep}) =>
    journalRunFiles(names).skip(keep).toList();

/// Élague le dossier de release : garde [keep] fichiers de run, un de moins que
/// [journalKeepCount] par défaut (la run qui s'ouvre fait la centième). Sans
/// effet sur un dossier non élagable ; une erreur d'effacement est tracée et
/// n'arrête pas les suivants.
void pruneJournalFolder(
  ContentFileSystem fs,
  JournalFolder folder, {
  int keep = journalKeepCount - 1,
}) {
  if (!folder.prunable) return;
  for (final name in journalFilesToPrune(
    fs.listDirectory(folder.path),
    keep: keep,
  )) {
    try {
      fs.deleteFile('${folder.path}/$name');
    } catch (error) {
      debugPrint('[journal] effacement impossible : $name : $error');
    }
  }
}
