import 'package:flutter/widgets.dart' show AppLifecycleListener, AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Le temps passé dans la run depuis l'ouverture de la partie, neuve ou reprise,
/// application au premier plan (biomes, vague 6, M149).
class RunClock {
  final Stopwatch _watch = Stopwatch()..start();

  Duration get elapsed => _watch.elapsed;

  /// Une partie s'ouvre : le compte repart de zéro.
  void restart() => _watch.reset();

  /// L'application est au premier plan, ou n'y est plus.
  void setForeground(bool isForeground) =>
      isForeground ? _watch.start() : _watch.stop();
}

final runClockProvider = Provider<RunClock>((ref) => RunClock());

/// Arrête [runClockProvider] quand l'application quitte le premier plan. Doit
/// être lu une fois au démarrage de l'app pour s'activer (voir main.dart).
final runClockLifecycleProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onStateChange: (state) => ref
        .read(runClockProvider)
        .setForeground(state == AppLifecycleState.resumed),
  );
  ref.onDispose(listener.dispose);
});
