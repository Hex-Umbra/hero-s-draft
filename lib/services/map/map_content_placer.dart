import 'dart:math';
import '../../models/map_node.dart';

class MapContentPlacer {
  /// Pose un boss de [bossIds] sur chaque nœud de boss : les boss mélangés, un
  /// par nœud ; moins de boss que de nœuds, chacun passe une fois avant tout
  /// doublon. Sans boss, `bossId` reste nul.
  static void placeBosses({
    required List<MapNode> allNodes,
    required List<String> bossIds,
    required Random random,
  }) {
    final bossNodes =
        allNodes.where((node) => node.type == MapNodeType.boss).toList();
    if (bossIds.isEmpty) return;
    final drawn = <String>[];
    while (drawn.length < bossNodes.length) {
      drawn.addAll([...bossIds]..shuffle(random));
    }
    final chosen = drawn.take(bossNodes.length).toList()..shuffle(random);
    for (final (index, node) in bossNodes.indexed) {
      node.bossId = chosen[index];
    }
  }

  static void placeSpecialEvents({
    required List<MapNode> allNodes,
    required int act,
    required Random random,
  }) {
    if (act >= 5 && (act % 5 == 0 || random.nextDouble() < 0.10)) {
      final eligibleNodes = allNodes.where((node) {
        final y = node.floor;
        return y == 2 || y == 3 || y == 4 || y == 6 || y == 7;
      }).toList();

      if (eligibleNodes.isNotEmpty) {
        final chosenNode = eligibleNodes[random.nextInt(eligibleNodes.length)];
        chosenNode.originalType = chosenNode.type;
        chosenNode.type = MapNodeType.relicExchange;
      }
    }

    // Le Puits d'échange, garanti tous les trois actes (D22 ; spec P-43 E2,
    // §4.8), sur un combat ou un événement des étages 3 à 7. Le nœud garde
    // son type `forgeFusion` (A17).
    if (act % 3 == 0) {
      final eligibleNodes = allNodes.where((node) {
        final floor = node.floor;
        return floor >= 3 &&
            floor <= 7 &&
            (node.type == MapNodeType.combat || node.type == MapNodeType.event);
      }).toList();

      if (eligibleNodes.isNotEmpty) {
        final chosenNode = eligibleNodes[random.nextInt(eligibleNodes.length)];
        chosenNode.originalType = chosenNode.type;
        chosenNode.type = MapNodeType.forgeFusion;
      }
    }
  }
}
