import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/journal/difficulty_targets.dart';
import '../../../services/content_editor/content_editor_providers.dart';

/// Les cibles de difficulté du journal de run, ou `null` hors debug, hors
/// arborescence source, sans fichier ou avec un fichier illisible : le jeu ne
/// s'arrête jamais pour un outil de développement.
final difficultyTargetsProvider = Provider<DifficultyTargets?>((ref) {
  if (!kDebugMode) return null;
  final fs = ref.watch(contentFileSystemProvider);
  final root = ref.watch(projectRootProvider);
  if (fs == null || root == null) return null;
  final path = '$root/tool/run_journal/difficulty_targets.json';
  if (!fs.fileExists(path)) return null;
  try {
    return DifficultyTargets.fromJson(
      jsonDecode(fs.readFile(path)) as Map<String, Object?>,
    );
  } catch (error) {
    debugPrint('[journal] cibles illisibles : $error');
    return null;
  }
});
