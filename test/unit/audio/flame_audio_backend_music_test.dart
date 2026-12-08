import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/services/audio/flame_audio_backend.dart';

import '../fake_bundle.dart';

/// Le prechargement d'une piste lit le manifeste des assets avant tout
/// chargement : sur le web, `AudioCache.load` ne leve pas sur un 404, et une
/// piste declaree mais absente passait pour presente — d'ou une erreur a
/// chaque entree de scene dans la console (playtest du 08/12).
void main() {
  group('FlameAudioBackend — prechargement de la musique', () {
    late List<String> fetched;
    late bool fetchFails;

    FlameAudioBackend backend(Map<String, String> assets) => FlameAudioBackend(
          bundle: FakeBundle(assets),
          fetchMusic: (file) async {
            fetched.add(file);
            if (fetchFails) throw StateError('lecture impossible');
          },
        );

    setUp(() {
      fetched = [];
      fetchFails = false;
    });

    test('une piste absente du manifeste est absente, sans rien charger',
        () async {
      final audio = backend({'assets/audio/sfx/ui_tap.wav': ''});

      await expectLater(audio.preloadMusic('music/map.mp3'), completion(isFalse));
      expect(fetched, isEmpty);
    });

    test('une piste du manifeste se charge et se dit presente', () async {
      final audio = backend({'assets/audio/music/map.mp3': ''});

      await expectLater(audio.preloadMusic('music/map.mp3'), completion(isTrue));
      expect(fetched, ['music/map.mp3']);
    });

    test('une piste du manifeste illisible se dit absente, sans lever',
        () async {
      fetchFails = true;
      final audio = backend({'assets/audio/music/map.mp3': ''});

      await expectLater(audio.preloadMusic('music/map.mp3'), completion(isFalse));
    });
  });
}
