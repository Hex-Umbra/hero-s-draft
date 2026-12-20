import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/map_node.dart';
import '../../../services/game_data_service.dart';
import '../../../services/map_generator_service.dart';
import '../../systems/biome_rules.dart';
import '../run_controller.dart';
import '../run_journal_controller.dart';
import '../checkpoint_controller.dart';

class MapProgressionManager {
  final RunController controller;
  final Ref ref;

  MapProgressionManager(this.controller, this.ref);

  /// Sélectionne un nœud sur la carte et déplace le joueur
  void travelToNode(String nodeId) {
    controller.updateState(
      controller.currentState.copyWith(currentNodeId: nodeId),
    );
  }

  /// Marque le nœud actuel comme complété
  void completeCurrentNode() {
    if (controller.currentState.currentNodeId == null) return;

    MapNode? completedNode;
    final updatedNodes = controller.currentState.mapNodes.map((node) {
      if (node.id == controller.currentState.currentNodeId) {
        node.isCompleted = true;
        completedNode = node;
      }
      return node;
    }).toList();

    // Reset de l'armure et nettoyage des statuts à la fin du combat pour préserver les passifs
    controller.updateState(
      controller.currentState.copyWith(
        mapNodes: updatedNodes,
        heroStats: controller.currentState.heroStats.clearCombatEffects().copyWith(armure: 0),
      ),
    );

    if (ref.read(runJournalProvider.notifier).isActive) {
      if (completedNode != null) ref.read(runJournalProvider.notifier).nodeCompleted(completedNode!);
    }

    if (completedNode != null && completedNode!.type == MapNodeType.boss) {
      advanceToNextWorld();
    }

    ref.read(checkpointProvider.notifier).bump();
  }

  void advanceToNextWorld() => goToAct(controller.currentState.act + 1);

  /// Clôt l'acte en cours et ouvre l'acte [act], quelle que soit sa boucle.
  void goToAct(int act) {
    if (ref.read(runJournalProvider.notifier).isActive) ref.read(runJournalProvider.notifier).actEnded();
    _enterAct(act, controller.currentState.biomeOrder);
  }

  /// Rouvre l'acte en cours, sa boucle suivant désormais [order].
  void reopenAct(List<String> order) =>
      _enterAct(controller.currentState.act, order);

  void _enterAct(int act, List<String> order) {
    final opened = openAct(
      act,
      from: controller.currentState.act,
      order: order,
    );
    controller.updateState(
      controller.currentState.copyWith(
        mapNodes: opened.map,
        act: act,
        biomeOrder: opened.order,
        biome: opened.biome,
        clearBiome: opened.biome == null,
        actAnnounced: false,
        resetCurrentNode: true, // Reset la position pour le nouveau monde
      ),
    );
  }

  /// Ce qu'ouvre l'acte [act] d'une run qui quitte l'acte [from], nul pour une
  /// run neuve, et dont la boucle en cours suit [order] : l'ordre de sa boucle,
  /// son biome, et sa carte, dont les boss sont ceux du lieu qui joue ce biome
  /// (biomes, vague 1, L8). À écrire en une fois.
  ///
  /// Les boss se demandent au registre, jamais à `currentBossIdsProvider`, qui
  /// décrit encore l'acte quitté. Sans registre chargé, sans lieu ou sans
  /// règles de rencontre, [order] est rendu tel quel, sans biome ni boss (L9).
  ({List<String> order, String? biome, List<MapNode> map}) openAct(
    int act, {
    int? from,
    List<String> order = const [],
  }) {
    final registry = ref.read(gameDataLoaderProvider).valueOrNull;
    final loop = registry?.encounterRules?.loop;
    if (registry == null || loop == null || registry.locations.locations.isEmpty) {
      return (
        order: order,
        biome: null,
        map: MapGeneratorService.generateMap(act: act),
      );
    }

    final opened = BiomeRules.openAct(
      act,
      loop,
      from: from,
      order: order,
      random: ref.read(biomeRandomProvider),
    );
    final location = BiomeRules.locationOf(
      opened.biome,
      loop: loop,
      locations: registry.locations,
    );
    return (
      order: opened.order,
      biome: opened.biome,
      map: MapGeneratorService.generateMap(
        act: act,
        bossIds: registry.bossIdsOf(location?.id),
      ),
    );
  }

  /// Avance d'un niveau (après avoir drafté)
  void nextLevel() {
    final currentStats = controller.currentState.heroStats;
    controller.updateState(
      controller.currentState.copyWith(
        currentLevel: controller.currentState.currentLevel + 1,
        heroStats: currentStats.copyWith(currentMana: currentStats.maxMana),
      ),
    );
  }
}
