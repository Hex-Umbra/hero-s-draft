import '../../models/data/enemy_dialogues.dart';

/// Le déroulé des deux scènes du combat de la finale (biomes, vague 6, W34,
/// M127, M137), sans widget ni image : l'écran en donne les pas. Quitté, plus
/// aucun ne se joue.
class FinaleScript {
  FinaleScript({
    required this.boardReady,
    required this.speak,
    required this.transform,
    required this.handOver,
    required this.bossDown,
    required this.depart,
    required this.openScores,
    required this.isOnScreen,
  });

  /// S'achève quand le boss est à l'écran.
  final Future<void> Function() boardReady;

  /// S'achève quand le boss a tout dit, ou qu'on l'a passé ; vaincu, au milieu
  /// de son dernier mot.
  final Future<void> Function(DialogueSituation situation) speak;

  final Future<void> Function() transform;

  /// Rend la main au joueur.
  final void Function() handOver;

  /// S'achève quand le boss est tombé à l'écran.
  final Future<void> Function() bossDown;

  /// S'achève quand il n'en reste rien.
  final Future<void> Function() depart;

  final void Function() openScores;
  final bool Function() isOnScreen;

  bool _hasEnded = false;

  /// Avant le combat : passer le dialogue ne passe que lui.
  Future<void> open(DialogueSituation situation) async {
    await boardReady();
    if (!isOnScreen()) return;
    await speak(situation);
    if (!isOnScreen()) return;
    await transform();
    if (!isOnScreen()) return;
    handOver();
  }

  /// La run gagnée, une seule fois, quel que soit le nombre de victoires dites.
  Future<void> end() async {
    if (_hasEnded) return;
    _hasEnded = true;
    await bossDown();
    if (!isOnScreen()) return;
    await speak(DialogueSituation.defeated);
    if (!isOnScreen()) return;
    await depart();
    if (!isOnScreen()) return;
    openScores();
  }
}
