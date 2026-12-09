import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/services/audio/audio_providers.dart';
import 'package:roguelike_card_game/services/audio/silent_audio_backend.dart';

void main() {
  group('AudioBackend', () {
    test('le backend par defaut est silencieux', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final backend = container.read(audioBackendProvider);

      expect(backend, isA<SilentAudioBackend>());
    });

    test('le backend silencieux ne leve jamais, precharge avec succes et '
        'honore setVolume', () async {
      const backend = SilentAudioBackend();

      final cas = <(String, Future<void> Function(String))>[
        (
          'preload',
          (nom) => expectLater(backend.preload('sfx/absent.mp3'),
              completion(isTrue), reason: nom),
        ),
        (
          'playOnce',
          (nom) async => expect(() => backend.playOnce('sfx/absent.mp3'),
              returnsNormally, reason: nom),
        ),
        (
          'playLoop',
          (nom) => expectLater(backend.playLoop('music/absent.mp3'), completes,
              reason: nom),
        ),
        (
          'stopLoop',
          (nom) => expectLater(backend.stopLoop(), completes, reason: nom),
        ),
        (
          'setVolume',
          (nom) => expectLater(backend.setVolume(0.5), completes, reason: nom),
        ),
      ];
      for (final (nom, verifie) in cas) {
        await verifie(nom);
      }
    });
  });
}
