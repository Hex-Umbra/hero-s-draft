import 'dart:collection';

import '../../models/data/enemy_scenes.dart';

/// Où en sont les premières images d'une scène.
enum SceneReadiness { waiting, ready, broken }

/// Une lecture de [scene], depuis [fromMs] ; [isStill], tenue sur son premier
/// instant. [onHit] est le coup de la règle, [onEnd] la fin de la lecture : ils
/// se disent une fois chacun, que la scène aille au bout ou qu'une autre la
/// coupe.
class SceneRun {
  SceneRun(
    this.moment,
    this.scene, {
    this.fromMs = 0,
    this.isStill = false,
    void Function()? onHit,
    void Function()? onEnd,
  })  : _onHit = onHit,
        _onEnd = onEnd,
        _clock = fromMs.toDouble();

  final SceneMoment moment;
  final SceneData scene;
  final int fromMs;
  final bool isStill;

  void Function()? _onHit;
  void Function()? _onEnd;
  double _clock;
  bool _closed = false;

  /// Vrai pour une pose tenue ou bouclée, qui cède la place dès qu'une autre
  /// scène est prête.
  bool get isRest => isStill || scene.loops;

  /// L'instant montré : la dernière image tient jusqu'à la scène suivante.
  int get ms => scene.loops
      ? _clock.floor() % scene.durationMs
      : _clock.floor().clamp(0, scene.durationMs - 1);

  /// Les tours déjà faits d'une boucle.
  int get lap => scene.loops ? _clock.floor() ~/ scene.durationMs : 0;

  /// Dit le coup s'il ne l'a pas été, puis la fin.
  void close() {
    if (_closed) return;
    _closed = true;
    _hit();
    final onEnd = _onEnd;
    _onEnd = null;
    onEnd?.call();
  }

  void _hit() {
    final onHit = _onHit;
    _onHit = null;
    onHit?.call();
  }

  /// Avance de [byMs] ; rend ce qui en reste une fois la fin passée, nul avant.
  double? _advance(double byMs) {
    if (isStill) return null;
    if (_closed) return byMs;
    _clock += byMs;
    if (scene.loops) return null;
    if (scene.hitMs case final hit? when _clock >= hit) _hit();
    if (_clock < scene.durationMs) return null;
    final left = _clock - scene.durationMs;
    close();
    return left;
  }
}

/// La suite des scènes d'un ennemi (biomes, vague 6, W32) : celles qui se
/// jouent une fois, l'une après l'autre, puis la pose qu'il reprend. L'horloge
/// est en millisecondes ; une scène n'entre que ses images prêtes, et la
/// précédente reste à l'écran jusque-là.
class SceneReel {
  SceneReel({required this.readinessOf});

  final SceneReadiness Function(SceneRun run) readinessOf;

  SceneRun? _current;
  final Queue<SceneRun> _queue = Queue();
  SceneRun? _rest;

  SceneRun? get current => _current;

  /// Celle qui suivra ; nulle quand la pose de repos est à l'écran, ou sans
  /// pose.
  SceneRun? get next =>
      _queue.firstOrNull ?? (identical(_rest, _current) ? null : _rest);

  /// Vrai tant qu'une scène se joue ou attend de se jouer.
  bool get isActing => _queue.isNotEmpty || _isActing(_current);

  static bool _isActing(SceneRun? run) =>
      run != null && !run.isRest && !run._closed;

  /// La pose reprise après la dernière scène ; nulle, la dernière image de
  /// celle-ci reste.
  set rest(SceneRun? run) => _rest = run;

  /// Ajoute [runs] à la suite.
  void queue(List<SceneRun> runs) => _queue.addAll(runs);

  /// Coupe ce qui se joue et ce qui attendait, et joue [runs].
  void play(List<SceneRun> runs) {
    final cut = [if (_isActing(_current)) _current!, ..._queue];
    _queue
      ..clear()
      ..addAll(runs);
    for (final run in cut) {
      run.close();
    }
  }

  /// Retire la scène à l'écran, dont une image ne se lit pas.
  void dropCurrent() {
    final run = _current;
    _current = null;
    if (identical(run, _rest)) _rest = null;
    run?.close();
  }

  void advance(double byMs) {
    var left = byMs;
    while (true) {
      final now = _current;
      if (now != null && !now.isRest) {
        final over = now._advance(left);
        if (over == null) return;
        left = over;
      }
      final next = this.next;
      final readiness =
          next == null ? SceneReadiness.waiting : readinessOf(next);
      switch (readiness) {
        case SceneReadiness.waiting:
          if (now != null && now.isRest) now._advance(left);
          return;
        case SceneReadiness.broken:
          _drop(next!);
        case SceneReadiness.ready:
          if (_queue.isNotEmpty) _queue.removeFirst();
          _current = next;
          // La pose quittée se reprendra depuis son début.
          if (identical(now, _rest) && now != null) {
            _rest = SceneRun(now.moment, now.scene, isStill: now.isStill);
          }
      }
    }
  }

  /// Une scène illisible se saute ; une pose illisible laisse le sprite fixe.
  void _drop(SceneRun run) {
    if (_queue.isNotEmpty) {
      _queue.removeFirst();
    } else {
      _rest = null;
      _current = null;
    }
    run.close();
  }
}
