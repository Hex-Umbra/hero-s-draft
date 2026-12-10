import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/journal_recording_controller.dart';
import 'package:roguelike_card_game/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sans valeur enregistree, l enregistrement est active', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await SettingsService.loadJournalRecording(), isTrue);
  });

  test('une valeur illisible retombe sur active', () async {
    SharedPreferences.setMockInitialValues({'journal_recording_v1': 'oui'});
    expect(await SettingsService.loadJournalRecording(), isTrue);
  });

  test('coupe puis relu : reste coupe', () async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.saveJournalRecording(false);
    expect(await SettingsService.loadJournalRecording(), isFalse);
  });

  test('setEnabled met l etat a jour et le persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(journalRecordingProvider), isTrue);
    container.read(journalRecordingProvider.notifier).setEnabled(false);
    expect(container.read(journalRecordingProvider), isFalse);

    await pumpEventQueue();
    expect(await SettingsService.loadJournalRecording(), isFalse);
  });
}
