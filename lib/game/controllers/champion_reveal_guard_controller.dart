import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../systems/champion_reveal.dart';
import 'combat_controller.dart';

/// La garde de la sélection du champion (spec P-05 vague 7, B2) : vraie
/// pendant le déroulé, où le joueur ne peut pas agir. Un drapeau à lui, hors
/// de l'état du combat ; `initializeCombat` le lève à l'ouverture d'une élite
/// à champion, la séquence Flame le baisse à chacune de ses sorties ; l'écran
/// et le jeu le lisent par `canPlayerAct`.
final championRevealGuardProvider =
    NotifierProvider<ChampionRevealGuard, bool>(ChampionRevealGuard.new);

class ChampionRevealGuard extends Notifier<bool> {
  @override
  bool build() => false;

  /// Lève la garde si l'ouverture du combat en cours appelle la sélection
  /// (`ChampionReveal.applies`) ; rend vrai si elle est levée. Ne lit l'état
  /// du combat que pour la règle : aucune intention n'est tirée ni changée
  /// (B171).
  bool raise() {
    if (ChampionReveal.applies(ref.read(combatProvider))) state = true;
    return state;
  }

  /// Baisse la garde : à chaque sortie du déroulé, et à l'ouverture de chaque
  /// combat, qu'une garde restée levée ne bloque pas le suivant. Baissée, rien
  /// ne change.
  void lower() => state = false;
}
