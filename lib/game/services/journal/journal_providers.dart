import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/journal/difficulty_targets.dart';
import '../../../services/content_editor/content_editor_providers.dart';
import 'journal_sinks.dart';

/// Le dossier du fichier du journal : l'option `RUN_JOURNAL_DIR` si elle est
/// donnée (antislashs convertis, sans `/` final), sinon `run_journal` à la
/// racine du dépôt, sinon `null` (jeu lancé hors de l'arbre source, ou web).
String? journalDirectory({
  required String override,
  required String? projectRoot,
}) {
  if (override.isNotEmpty) {
    final slashed = override.replaceAll('\\', '/');
    return slashed.endsWith('/')
        ? slashed.substring(0, slashed.length - 1)
        : slashed;
  }
  if (projectRoot != null) return '$projectRoot/run_journal';
  return null;
}

/// `run_<aaaa-mm-jj_hh-mm-ss>_<heroClassId>.jsonl`.
String journalFileName(DateTime start, String heroClassId) {
  String two(int n) => n.toString().padLeft(2, '0');
  final date = '${start.year.toString().padLeft(4, '0')}-${two(start.month)}-'
      '${two(start.day)}';
  final time = '${two(start.hour)}-${two(start.minute)}-${two(start.second)}';
  return 'run_${date}_${time}_$heroClassId.jsonl';
}

/// Les sorties du journal : aucune hors debug ; sinon la console, et le fichier
/// quand un dossier et un système de fichiers existent.
final journalSinksProvider = Provider<List<JournalSink>>((ref) {
  if (!kDebugMode) return const [];
  final fs = ref.watch(contentFileSystemProvider);
  final directory = journalDirectory(
    override: const String.fromEnvironment('RUN_JOURNAL_DIR'),
    projectRoot: ref.watch(projectRootProvider),
  );
  return [
    ConsoleJournalSink(),
    if (directory != null && fs != null) FileJournalSink(fs, directory),
  ];
});

/// L'horloge du journal, substituable dans les tests.
final journalClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// La version du jeu (la valeur de `version:` dans `pubspec.yaml`, telle
/// quelle), ou `null` hors debug, hors arborescence source ou si le fichier
/// manque ou est illisible.
final journalVersionProvider = Provider<String?>((ref) {
  if (!kDebugMode) return null;
  final fs = ref.watch(contentFileSystemProvider);
  final root = ref.watch(projectRootProvider);
  if (fs == null || root == null) return null;
  final path = '$root/pubspec.yaml';
  try {
    if (!fs.fileExists(path)) return null;
    for (final line in const LineSplitter().convert(fs.readFile(path))) {
      if (line.startsWith('version:')) {
        final value = line.substring('version:'.length).trim();
        return value.isEmpty ? null : value;
      }
    }
  } catch (error) {
    debugPrint('[journal] pubspec illisible : $error');
  }
  return null;
});

/// Les cibles de difficulté du journal de run, ou `null` hors debug, hors
/// arborescence source, sans fichier ou avec un fichier illisible : le jeu ne
/// s'arrête jamais pour un outil de développement.
final difficultyTargetsProvider = Provider<DifficultyTargets?>((ref) {
  if (!kDebugMode) return null;
  final fs = ref.watch(contentFileSystemProvider);
  final root = ref.watch(projectRootProvider);
  if (fs == null || root == null) return null;
  final path = '$root/tool/run_journal/difficulty_targets.json';
  try {
    if (!fs.fileExists(path)) return null;
    return DifficultyTargets.fromJson(
      jsonDecode(fs.readFile(path)) as Map<String, Object?>,
    );
  } catch (error) {
    debugPrint('[journal] cibles illisibles : $error');
    return null;
  }
});
