import 'dart:async';

/// L'attente de la récompense quand un ennemi qui tombe en pièces est vaincu
/// (biomes, vague 2, C47) : la carte en vol finit, puis [delay] laisse lire son
/// cri. Un verrou sans widget : [onOpen] part une fois, quel que soit le nombre
/// de victoires dites ; jamais après [cancel], ni si l'écran s'en va.
class VictoryHold {
  VictoryHold({
    required this.isCardInFlight,
    required this.isOnScreen,
    required this.onOpen,
    this.delay = const Duration(milliseconds: 1200),
  });

  final bool Function() isCardInFlight;

  /// Faux dès que l'écran du combat est quitté, même s'il s'efface encore.
  final bool Function() isOnScreen;

  final void Function() onOpen;
  final Duration delay;

  bool _won = false;
  bool _cancelled = false;
  Timer? _timer;

  /// Le combat est gagné. La carte ne se cherche qu'après l'appel en cours : le
  /// jeu ne se sait en vol qu'une fois la carte résolue, victoire comprise.
  void won() {
    if (_won) return;
    _won = true;
    scheduleMicrotask(() {
      if (!isCardInFlight()) _startDelay();
    });
  }

  /// L'animation d'une carte est finie ; sans victoire, rien.
  void cardLanded() {
    if (_won) _startDelay();
  }

  /// L'écran est démonté : plus rien ne s'ouvrira.
  void cancel() {
    _cancelled = true;
    _timer?.cancel();
  }

  void _startDelay() {
    if (_cancelled) return;
    _timer ??= Timer(delay, () {
      if (isOnScreen()) onOpen();
    });
  }
}
