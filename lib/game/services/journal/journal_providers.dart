import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../controllers/journal_recording_controller.dart';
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

/// Le dossier du journal et sa nature : [prunable] vaut `true` pour le dossier
/// de release, que le jeu élague lui-même, `false` pour celui du dépôt.
@immutable
class JournalFolder {
  const JournalFolder(this.path, {required this.prunable});

  final String path;
  final bool prunable;

  @override
  bool operator ==(Object other) =>
      other is JournalFolder && other.path == path && other.prunable == prunable;

  @override
  int get hashCode => Object.hash(path, prunable);
}

/// Le dossier du journal selon la build. En debug : [journalDirectory], jamais
/// élagué. En release : `run_journal` dans le dossier de données de
/// l'application ([supportDirectory], antislashs convertis), élagué ; `null`
/// sans dossier de données. `RUN_JOURNAL_DIR` n'agit qu'en debug.
JournalFolder? journalFolder({
  required bool debug,
  required String override,
  required String? projectRoot,
  required String? supportDirectory,
}) {
  if (debug) {
    final path = journalDirectory(override: override, projectRoot: projectRoot);
    return path == null ? null : JournalFolder(path, prunable: false);
  }
  if (supportDirectory == null) return null;
  final slashed = supportDirectory.replaceAll('\\', '/');
  final base = slashed.endsWith('/')
      ? slashed.substring(0, slashed.length - 1)
      : slashed;
  return JournalFolder('$base/run_journal', prunable: true);
}

/// La porte du journal : toujours ouverte en debug ; en release, ouverte quand
/// l'interrupteur est actif et qu'un dossier est disponible.
bool shouldRecordJournal({
  required bool debug,
  required bool enabled,
  required bool hasFolder,
}) => debug || (enabled && hasFolder);

/// Le champ `version` de la première note de patch, ou `null` si le tableau est
/// vide, illisible ou mal formé.
String? versionFromPatchNotes(String raw) {
  try {
    final notes = jsonDecode(raw);
    if (notes is! List || notes.isEmpty) return null;
    final first = notes.first;
    if (first is! Map) return null;
    final version = first['version'];
    return version is String && version.isNotEmpty ? version : null;
  } catch (_) {
    return null;
  }
}

/// Le dossier de données de l'application, ou `null` sur le web, sans système
/// de fichiers ou si la plateforme refuse : le jeu ne s'arrête jamais pour le
/// journal.
final journalSupportDirectoryProvider = FutureProvider<String?>((ref) async {
  if (kIsWeb || ref.watch(contentFileSystemProvider) == null) return null;
  try {
    return (await getApplicationSupportDirectory()).path;
  } catch (error) {
    debugPrint('[journal] dossier de donnees introuvable : $error');
    return null;
  }
});

/// Le dossier du journal de cette build, ou `null` s'il n'y en a pas.
final journalFolderProvider = Provider<JournalFolder?>((ref) {
  return journalFolder(
    debug: kDebugMode,
    override: const String.fromEnvironment('RUN_JOURNAL_DIR'),
    projectRoot: ref.watch(projectRootProvider),
    supportDirectory: ref.watch(journalSupportDirectoryProvider).valueOrNull,
  );
});

/// L'unique décision d'enregistrer : build, dossier et interrupteur.
final journalRecordingGateProvider = Provider<bool>((ref) {
  return shouldRecordJournal(
    debug: kDebugMode,
    enabled: ref.watch(journalRecordingProvider),
    hasFolder:
        ref.watch(journalFolderProvider) != null &&
        ref.watch(contentFileSystemProvider) != null,
  );
});

/// Les sorties du journal : en debug la console, plus le fichier quand un
/// dossier et un système de fichiers existent ; en release le fichier seul, ou
/// rien.
final journalSinksProvider = Provider<List<JournalSink>>((ref) {
  final fs = ref.watch(contentFileSystemProvider);
  final folder = ref.watch(journalFolderProvider);
  final file = folder != null && fs != null
      ? FileJournalSink(fs, folder.path)
      : null;
  return [if (kDebugMode) ConsoleJournalSink(), ?file];
});

/// L'horloge du journal, substituable dans les tests.
final journalClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// La version du jeu, lue dans la première note de patch embarquée ; `null`
/// si elle est illisible.
final journalVersionLoaderProvider = FutureProvider<String?>((ref) async {
  try {
    return versionFromPatchNotes(
      await rootBundle.loadString('assets/data/patch_notes.json'),
    );
  } catch (error) {
    debugPrint('[journal] notes de patch illisibles : $error');
    return null;
  }
});

/// La version du jeu une fois chargée, `null` d'ici là.
final journalVersionProvider = Provider<String?>(
  (ref) => ref.watch(journalVersionLoaderProvider).valueOrNull,
);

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
