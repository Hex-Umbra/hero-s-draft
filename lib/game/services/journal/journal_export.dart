import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/content_editor/content_editor_providers.dart';
import '../../../services/content_editor/content_file_system.dart';
import 'journal_files.dart';
import 'journal_providers.dart';

/// `herosdraft_journaux_<aaaa-mm-jj>.zip`.
String journalExportFileName(DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'herosdraft_journaux_${now.year.toString().padLeft(4, '0')}-'
      '${two(now.month)}-${two(now.day)}.zip';
}

/// Un zip d'une entrée par clé de [files], la clé servant de nom d'entrée : le
/// nom est déjà nu, aucun chemin (celui de `%APPDATA%` porte le nom
/// d'utilisateur Windows) ne doit y entrer.
Uint8List zipJournalFiles(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, bytes) => archive.addFile(ArchiveFile(name, bytes.length, bytes)));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// La boîte d'enregistrement du zip. Seam injectable : les tests la remplacent,
/// pour qu'aucune fenêtre ne s'ouvre.
abstract interface class JournalSaveDialog {
  /// Le chemin du fichier écrit, ou `null` si l'usager annule.
  Future<String?> save({required String fileName, required Uint8List bytes});
}

/// L'implémentation réelle, sur `file_picker`. Aucun dossier initial imposé :
/// Windows propose le sien.
class FilePickerJournalSaveDialog implements JournalSaveDialog {
  const FilePickerJournalSaveDialog();

  @override
  Future<String?> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/zip',
      windowsOptions: const WindowsOptions(lockParentWindow: true),
    );
    return uri?.scheme == 'file' ? uri!.toFilePath() : null;
  }
}

enum JournalExportOutcome { exported, cancelled, empty, failed }

/// L'export des journaux de run en un zip : ne rend jamais d'exception.
class JournalExporter {
  JournalExporter({
    required this.fs,
    required this.folder,
    required this.dialog,
    required this.clock,
    this.revealInExplorer = false,
  });

  final ContentFileSystem fs;
  final String folder;
  final JournalSaveDialog dialog;
  final DateTime Function() clock;

  /// Montre le zip dans l'Explorateur Windows une fois écrit.
  final bool revealInExplorer;

  List<String> get _names => journalRunFiles(fs.listDirectory(folder));

  /// Le nombre de journaux ; 0 si le dossier est illisible (jamais une
  /// exception : la section des Réglages l'appelle à chaque build).
  int get fileCount {
    try {
      return _names.length;
    } catch (error) {
      debugPrint('[journal] dossier illisible : $error');
      return 0;
    }
  }

  /// Le zip est déjà écrit : un échec de l'Explorateur est tracé, pas rendu.
  /// Deux arguments (`/select,` puis le chemin) : le chemin à espaces est alors
  /// entouré de guillemets seul, la forme que l'Explorateur comprend.
  Future<void> _reveal(String path) async {
    try {
      // L'Explorateur rend 1 même quand il réussit : le code est ignoré.
      await fs.run('explorer.exe', [
        '/select,',
        path.replaceAll('/', '\\'),
      ], workingDirectory: folder);
    } catch (error) {
      debugPrint('[journal] Explorateur indisponible : $error');
    }
  }

  Future<JournalExportOutcome> export() async {
    try {
      final names = _names;
      if (names.isEmpty) return JournalExportOutcome.empty;
      final bytes = zipJournalFiles({
        for (final name in names) name: fs.readBytes('$folder/$name'),
      });
      final path = await dialog.save(
        fileName: journalExportFileName(clock()),
        bytes: bytes,
      );
      if (path == null) return JournalExportOutcome.cancelled;
      if (revealInExplorer) await _reveal(path);
      return JournalExportOutcome.exported;
    } catch (error) {
      debugPrint('[journal] export impossible : $error');
      return JournalExportOutcome.failed;
    }
  }
}

final journalSaveDialogProvider = Provider<JournalSaveDialog>(
  (ref) => const FilePickerJournalSaveDialog(),
);

/// L'exporteur, ou `null` sans système de fichiers ou sans dossier de journal.
final journalExporterProvider = Provider.autoDispose<JournalExporter?>((ref) {
  final fs = ref.watch(contentFileSystemProvider);
  final folder = ref.watch(journalFolderProvider);
  if (fs == null || folder == null) return null;
  return JournalExporter(
    fs: fs,
    folder: folder.path,
    dialog: ref.watch(journalSaveDialogProvider),
    clock: ref.watch(journalClockProvider),
    revealInExplorer: !kIsWeb && defaultTargetPlatform == TargetPlatform.windows,
  );
});
