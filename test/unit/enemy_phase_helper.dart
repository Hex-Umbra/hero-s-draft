import 'package:roguelike_card_game/game/controllers/combat_controller.dart';

/// Le début de phase ennemie complet, tel que l'application l'enchaîne (spec
/// P-53, A12) : la fermeture du tour du joueur et la première vague du Feu,
/// les vagues suivantes jusqu'à la dernière, les autres statuts des ennemis
/// et le nettoyage des morts, puis les marques dues du héros, une à une
/// (bestiaire, vague 9, A14) : les dégâts du joueur passent avant les siens
/// (biomes, vague 2, M51).
void runEnemyPhaseStart(CombatController combat) {
  combat.startEnemyTurn();
  while (combat.resolveNextFireWave()) {}
  combat.resolveEnemyStatuses();
  while (combat.strikeNextMark()) {}
}

/// La phase ennemie entière, dans l'ordre même que le jeu : son début, puis
/// chaque action de la séquence, résolue avant que la suivante soit demandée.
void runEnemyPhase(CombatController combat) {
  runEnemyPhaseStart(combat);
  for (final action in combat.enemyActions()) {
    combat.resolveEnemyIntent(action.enemyId);
  }
}
