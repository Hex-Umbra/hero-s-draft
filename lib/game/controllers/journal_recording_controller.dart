import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/settings_service.dart';

/// Interrupteur d'enregistrement du journal de run en release.
///
/// Actif par defaut : le journal est la source des retours des testeurs.
class JournalRecordingNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  /// Relit la valeur persistee. Appele une seule fois, au demarrage.
  Future<void> hydrate() async {
    state = await SettingsService.loadJournalRecording();
  }

  /// L'etat change tout de suite ; la sauvegarde suit sans etre attendue
  /// (le service avale ses erreurs).
  void setEnabled(bool enabled) {
    state = enabled;
    SettingsService.saveJournalRecording(enabled);
  }
}

final journalRecordingProvider =
    NotifierProvider<JournalRecordingNotifier, bool>(JournalRecordingNotifier.new);

/// Charge l'interrupteur persiste une seule fois, au demarrage.
final journalRecordingHydrationProvider = FutureProvider<void>(
  (ref) => ref.read(journalRecordingProvider.notifier).hydrate(),
);
