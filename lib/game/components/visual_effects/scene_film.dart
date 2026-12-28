import 'dart:collection';
import 'dart:ui';

import '../../../models/data/enemy_scenes.dart';
import '../../systems/scene_reel.dart';

/// Ouvre l'image animée [path].
typedef SceneCodecOpener = Future<Codec> Function(String path);

/// Les images d'un morceau de scène, décodées une à une un peu avant leur
/// instant (biomes, vague 6, W32) : jamais plus de [_ahead] en mémoire, et
/// chacune est libérée dès que la suivante la remplace.
class _ClipFilm {
  _ClipFilm(this._clip, this._open, {required bool loops, required int from})
      : _loops = loops,
        _wanted = from {
    _fill();
  }

  static const int _ahead = 3;

  final SceneClip _clip;
  final SceneCodecOpener _open;
  final bool _loops;

  final Queue<({int index, Image image})> _frames = Queue();
  Codec? _codec;
  int _next = 0;
  int _wanted;
  bool _filling = false;
  bool _closed = false;
  bool isBroken = false;

  /// Vrai dès que l'image attendue est là.
  bool get isReady => _frames.any((frame) => frame.index >= _wanted);

  /// Avance à l'image de rang [index], compté sur tous les tours d'une boucle.
  void seek(int index) {
    _wanted = index;
    _trim();
    _fill();
  }

  /// L'image attendue ; la plus proche avant elle si le décodage est en retard,
  /// nulle s'il n'y en a pas.
  ({int index, Image image})? get shown {
    final first = _frames.firstOrNull;
    return first != null && first.index <= _wanted ? first : null;
  }

  bool isLate(({int index, Image image}) frame) => frame.index < _wanted;

  void _trim() {
    while (_frames.length > 1 && _frames.elementAt(1).index <= _wanted) {
      _frames.removeFirst().image.dispose();
    }
  }

  Future<void> _fill() async {
    if (_filling || _closed || isBroken) return;
    _filling = true;
    try {
      final codec = _codec ??= await _open(_clip.path);
      if (codec.frameCount != _clip.frameCount) {
        throw StateError(
          '${_clip.path} : ${codec.frameCount} images pour '
          '${_clip.frameCount} durees',
        );
      }
      while (!_closed &&
          _next < _wanted + _ahead &&
          (_loops || _next < _clip.frameCount)) {
        final frame = await codec.getNextFrame();
        _frames.add((index: _next++, image: frame.image));
        _trim();
      }
    } catch (_) {
      isBroken = true;
    } finally {
      _filling = false;
      if (_closed) _release();
    }
  }

  void close() {
    _closed = true;
    // Un décodage en cours finit avant que rien ne soit libéré.
    if (!_filling) _release();
  }

  void _release() {
    for (final frame in _frames) {
      frame.image.dispose();
    }
    _frames.clear();
    _codec?.dispose();
    _codec = null;
  }
}

/// Les images d'une lecture de scène : chaque morceau s'ouvre peu avant son
/// instant, et se ferme après lui ; ceux d'une boucle restent ouverts.
class SceneFilms {
  SceneFilms(this._scene, this._open);

  static const int _leadMs = 600;

  final SceneData _scene;
  final SceneCodecOpener _open;
  final Map<SceneClip, _ClipFilm> _films = {};
  bool _isCalm = false;

  bool get isBroken => _films.values.any((film) => film.isBroken);

  /// Ouvre ce qui se montre à l'instant [ms] du tour [lap] ou bientôt, et ferme
  /// ce qui est passé ; [calm] : les plages sans éclat aussi. Tout morceau ouvert
  /// avance avec l'instant, même caché sous une plage sans éclat : il en sort à
  /// la bonne image.
  void follow(int ms, {required bool calm, int lap = 0}) {
    _isCalm = calm;
    final clips = calm ? _scene.clips : _scene.layers.clips;
    for (final clip in clips) {
      if (_films.containsKey(clip)) continue;
      if (_scene.loops || (clip.startMs <= ms + _leadMs && clip.endMs > ms)) {
        _films[clip] = _ClipFilm(
          clip,
          _open,
          loops: _scene.loops,
          from: clip.frameAt(ms) ?? 0,
        );
      }
    }
    for (final MapEntry(key: clip, value: film) in _films.entries) {
      if (clip.frameAt(ms) case final frame?) {
        film.seek(lap * clip.frameCount + frame);
      }
    }
    if (_scene.loops) return;
    _films.removeWhere((clip, film) {
      if (clip.endMs > ms) return false;
      film.close();
      return true;
    });
  }

  /// Où en sont les images de l'instant [ms].
  SceneReadiness readinessAt(int ms) {
    if (isBroken) return SceneReadiness.broken;
    final ready = _films.entries.every(
      (entry) => entry.key.frameAt(ms) == null || entry.value.isReady,
    );
    return ready ? SceneReadiness.ready : SceneReadiness.waiting;
  }

  /// L'image de [clip] à l'instant [ms], celui que [follow] a suivi ; nulle hors
  /// du morceau, ou pas encore décodée. Un éclat que le réglage a caché ne
  /// revient pas, en retard, après sa plage.
  Image? imageOf(SceneClip clip, int ms) {
    final film = _films[clip];
    final shown = clip.frameAt(ms) == null ? null : film?.shown;
    if (shown == null) return null;
    final hidesGlow = _isCalm &&
        film!.isLate(shown) &&
        _scene.calmAt(ms) == null &&
        _scene.calmAt(clip.startOf(shown.index % clip.frameCount)) != null;
    return hidesGlow ? null : shown.image;
  }

  void close() {
    for (final film in _films.values) {
      film.close();
    }
    _films.clear();
  }
}
