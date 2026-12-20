import '../../models/combat_state.dart';

/// Le point unique « le joueur peut agir » (spec P-05 vague 7, B2, B15) : au
/// tour du joueur, le combat en cours, la garde de la sélection du champion
/// baissée, le héros vivant : un glas peut le tuer pendant son tour (biomes,
/// vague 2, C14). L'écran le lit sur l'état du combat, le jeu sur sa propre
/// phase ; tous deux passent par ici.
bool canPlayerAct({
  required TurnPhase turnPhase,
  required bool combatEnded,
  required bool revealGuarded,
  required bool heroDead,
}) =>
    turnPhase == TurnPhase.player &&
    !combatEnded &&
    !revealGuarded &&
    !heroDead;
