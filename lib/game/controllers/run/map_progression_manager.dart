import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/data/encounter_rules_data.dart';
import '../../../models/data/game_data_registry.dart';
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

  /// Marque le nœud actuel comme complété. Un boss ouvre l'acte suivant ; celui
  /// de la dernière place, le choix de fin de boucle s'il y a une finale (biomes,
  /// vague 6, W8). Tant que ce choix attend, le nœud est déjà résolu : rien ne
  /// se refait. Une run gagnée n'a plus ni nœud à finir ni acte à ouvrir (W27).
  void completeCurrentNode() {
    if (controller.currentState.currentNodeId == null) return;
    if (controller.currentState.awaitsLoopChoice) return;
    if (controller.currentState.isWon) return;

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
      if (closesLoop) {
        _openLoopChoice();
      } else {
        advanceToNextWorld();
      }
    }

    ref.read(checkpointProvider.notifier).bump();
  }

  /// Vrai si l'acte en cours est le dernier de sa boucle et qu'une finale
  /// l'attend.
  bool get closesLoop {
    final rules = ref.read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    if (rules == null || rules.finale == null) return false;
    final run = controller.currentState;
    return BiomeRules.stageOf(rules, run.act, location: run.biome).place ==
        rules.loop.order.length;
  }

  /// Clôt l'acte et écrit le choix de fin de boucle : l'ordre de la suivante, au
  /// tirage que l'acte suivant aurait eu. L'acte se clôt au journal ici, et non
  /// à l'ouverture : le jeu peut se fermer entre les deux.
  void _openLoopChoice() {
    if (ref.read(runJournalProvider.notifier).isActive) ref.read(runJournalProvider.notifier).actEnded();
    final run = controller.currentState;
    final rules = ref.read(gameDataLoaderProvider).requireValue.encounterRules!;
    final next = BiomeRules.openAct(
      run.act + 1,
      rules.loop,
      fromLoop: _currentLoop,
      order: run.biomeOrder,
      random: ref.read(biomeRandomProvider),
    );
    controller.updateState(run.copyWith(nextLoopOrder: next.order));
  }

  /// Le joueur repart : l'acte suivant, à l'ordre annoncé (biomes, vague 6, W9).
  void continueLoop() => _answerLoopChoice(
        (next, _) => (order: next, biome: next.first),
      );

  /// Le joueur entre dans la finale : l'acte suivant s'y joue, et l'ordre reste
  /// celui de la boucle accomplie (biomes, vague 6, W7, W9).
  void enterFinale() => _answerLoopChoice(
        (_, finale) => (
          order: controller.currentState.biomeOrder,
          biome: finale.location,
        ),
      );

  /// Ouvre l'acte suivant à ce que rend [opening], de l'ordre annoncé et de la
  /// finale, en une écriture qui efface le choix, puis sauve. Rien sans choix en
  /// attente : un second appui n'ouvre pas un second acte.
  void _answerLoopChoice(
    ({List<String> order, String biome}) Function(
      List<String> next,
      FinaleRules finale,
    ) opening,
  ) {
    final run = controller.currentState;
    final next = run.nextLoopOrder;
    final registry = ref.read(gameDataLoaderProvider).valueOrNull;
    final rules = registry?.encounterRules;
    final finale = rules?.finale;
    if (next == null || registry == null || rules == null || finale == null) {
      return;
    }

    final act = run.act + 1;
    final (:order, :biome) = opening(next, finale);
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref
          .read(runJournalProvider.notifier)
          .loopChosen(enters: biome == finale.location);
    }
    _writeAct(
      act,
      (order: order, biome: biome, map: _mapOf(act, biome, registry, rules)),
    );
    ref.read(checkpointProvider.notifier).bump();
  }

  void advanceToNextWorld() => goToAct(controller.currentState.act + 1);

  /// Clôt l'acte en cours et ouvre l'acte [act], quelle que soit sa boucle.
  /// Devant le choix de fin de boucle, l'acte est déjà clos.
  void goToAct(int act) {
    if (!controller.currentState.awaitsLoopChoice &&
        ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).actEnded();
    }
    _enterAct(act, controller.currentState.biomeOrder);
  }

  /// Rouvre l'acte en cours, sa boucle suivant désormais [order].
  void reopenAct(List<String> order) =>
      _enterAct(controller.currentState.act, order);

  void _enterAct(int act, List<String> order) => _writeAct(
        act,
        openAct(act, fromLoop: _currentLoop, order: order),
      );

  /// Écrit l'acte [act] et ce qu'il ouvre, en une fois.
  void _writeAct(
    int act,
    ({List<String> order, String? biome, List<MapNode> map}) opened,
  ) {
    controller.updateState(
      controller.currentState.copyWith(
        mapNodes: opened.map,
        act: act,
        biomeOrder: opened.order,
        biome: opened.biome,
        clearBiome: opened.biome == null,
        clearNextLoopOrder: true,
        actAnnounced: false,
        resetCurrentNode: true, // Reset la position pour le nouveau monde
      ),
    );
  }

  /// La boucle de l'acte en cours : celle accomplie dans la finale, d'où l'acte
  /// suivant ouvre une boucle neuve.
  int? get _currentLoop {
    final rules = ref.read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    final run = controller.currentState;
    return rules == null
        ? null
        : BiomeRules.stageOf(rules, run.act, location: run.biome).loop;
  }

  /// Ce qu'ouvre l'acte [act] d'une run qui quitte la boucle [fromLoop], nulle
  /// pour une run neuve, et dont la boucle en cours suit [order] : l'ordre de sa
  /// boucle, son biome, et sa carte, dont les boss sont ceux du lieu qui joue ce
  /// biome (biomes, vague 1, L8). À écrire en une fois.
  ///
  /// Les boss se demandent au registre, jamais à `currentBossIdsProvider`, qui
  /// décrit encore l'acte quitté. Sans registre chargé, sans lieu ou sans
  /// règles de rencontre, [order] est rendu tel quel, sans biome ni boss (L9).
  ({List<String> order, String? biome, List<MapNode> map}) openAct(
    int act, {
    int? fromLoop,
    List<String> order = const [],
  }) {
    final registry = ref.read(gameDataLoaderProvider).valueOrNull;
    final rules = registry?.encounterRules;
    if (registry == null || rules == null || registry.locations.locations.isEmpty) {
      return (
        order: order,
        biome: null,
        map: MapGeneratorService.generateMap(act: act),
      );
    }

    final opened = BiomeRules.openAct(
      act,
      rules.loop,
      fromLoop: fromLoop,
      order: order,
      random: ref.read(biomeRandomProvider),
    );
    return (
      order: opened.order,
      biome: opened.biome,
      map: _mapOf(act, opened.biome, registry, rules),
    );
  }

  /// La carte de l'acte [act] joué au biome [biome], aux boss de son lieu. Celle
  /// de la finale a son propre sommet (biomes, vague 6, W5).
  List<MapNode> _mapOf(
    int act,
    String biome,
    GameDataRegistry registry,
    EncounterRulesData rules,
  ) {
    final location = BiomeRules.locationOf(
      biome,
      loop: rules.loop,
      locations: registry.locations,
    );
    final finale = rules.finale;
    return MapGeneratorService.generateMap(
      act: act,
      bossIds: registry.bossIdsOf(
        location?.id,
        finalBossClass: controller.currentState.finalBossClass,
      ),
      finaleSummit: biome == finale?.location ? finale?.summitNodes : null,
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
