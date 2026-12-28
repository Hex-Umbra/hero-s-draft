import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/components/visual_effects/scene_film.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';

/// Les images d'une scène, dont celle de rang `n` est large de `n + 1` pixels :
/// une plage à éclats cachée ne ressort jamais en retard (biomes, vague 6, M160).
class _NumberedCodec implements Codec {
  _NumberedCodec(this.frameCount);

  @override
  final int frameCount;

  int _next = 0;

  /// Tant qu'il n'est pas achevé, plus rien ne se décode.
  Completer<void>? stalled;

  @override
  int get repetitionCount => 0;

  @override
  Future<FrameInfo> getNextFrame() async {
    await stalled?.future;
    return _Frame(_drawn(_next++ + 1));
  }

  @override
  void dispose() {}
}

class _Frame implements FrameInfo {
  _Frame(this.image);

  @override
  final Image image;

  @override
  Duration get duration => Duration.zero;
}

Image _drawn(int width) {
  final recorder = PictureRecorder();
  Canvas(recorder);
  return recorder.endRecording().toImageSync(width, 1);
}

Map<String, dynamic> _clip(String image, int start, int frames) => {
      'image': image,
      'start': start,
      'at': [0, 0],
      'size': [1, 1],
      'durations': List.filled(frames, 10),
    };

/// Vingt images de 10 ms ; celles de 50 à 150 ms portent un éclat.
final SceneData _scene = EnemyScenes.fromJson({
  'id': 'ombre',
  'attack': {
    'duration': 200,
    'back': [_clip('a.webp', 0, 20)],
    'calm': [
      {
        'start': 50,
        'end': 150,
        'back': [_clip('a_calm.webp', 50, 10)],
      },
    ],
  },
})[SceneMoment.attack]!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final glowing = _scene.layers.back.single;
  late Map<String, _NumberedCodec> codecs;
  late SceneFilms films;

  setUp(() {
    codecs = {};
    films = SceneFilms(_scene, (path) async {
      final frames = path.endsWith('a_calm.webp') ? 10 : 20;
      return codecs[path] = _NumberedCodec(frames);
    });
  });
  tearDown(() => films.close());

  int? shownAt(int ms) => switch (films.imageOf(glowing, ms)?.width) {
        final width? => width - 1,
        null => null,
      };

  /// Suit la scène jusqu'à [to], sans lire une seule image.
  Future<void> follow(int from, int to) async {
    for (var ms = from; ms <= to; ms += 10) {
      films.follow(ms, calm: true);
      await pumpEventQueue();
    }
  }

  test('une plage que personne n a lue rend l image de l instant', () async {
    await follow(0, 150);
    expect(shownAt(150), 15);
  });

  test('en retard a la sortie de la plage, aucun eclat ne se montre', () async {
    await follow(0, 60);
    final codec = codecs[glowing.path]!..stalled = Completer();
    await follow(70, 150);
    expect(shownAt(150), isNull);
    codec.stalled!.complete();
    codec.stalled = null;
    await pumpEventQueue();
    expect(shownAt(150), 15);
  });

  test('le retard se montre quand il ne porte pas d eclat', () async {
    await follow(0, 160);
    codecs[glowing.path]!.stalled = Completer();
    await follow(170, 190);
    expect(shownAt(190), inInclusiveRange(15, 19));
  });
}
