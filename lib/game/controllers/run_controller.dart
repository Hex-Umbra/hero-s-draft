import 'dart:math' show Random, max, min;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/combat_state.dart';
import '../../models/entity_stats.dart';
import '../../models/data/game_data_registry.dart';
import '../../models/data/hero_data.dart';
import '../../models/data/hero_skills_link.dart';
import '../../models/data/relic_data.dart';
import '../../models/data/passive_data.dart';
import '../../models/data/signature_data.dart';
import '../../models/data/stat_rule.dart';
import '../../models/signature_instance.dart';
import '../../models/map_node.dart';
import '../../models/status_effect.dart';
import '../../models/missing_save_item.dart';
import '../../models/run_score.dart';
import '../../models/run_stats.dart';
import '../../services/game_data_service.dart';
import '../game_constants.dart';
import '../services/level_up_reward_service.dart';
import '../services/run_clock.dart';
import '../systems/mark_rules.dart';
import '../systems/passives/passive_strategy.dart';
import '../systems/score_rules.dart';
import '../systems/signature_evolution_rules.dart';
import '../systems/trait_system.dart';
import '../systems/stat_gains.dart';
import 'checkpoint_controller.dart';
import 'debug_run_controller.dart';
import 'final_boss_memory_controller.dart';
import 'inventory_controller.dart';
import 'run_journal_controller.dart';
import 'run/player_stats_manager.dart';
import 'run/map_progression_manager.dart';
import 'run/gold_manager.dart';
import 'combat/status_effect_processor.dart';

class RunState {
  final int currentLevel;
  final int act;

  /// L'ordre des biomes de la boucle en cours (biomes, vague 1, K1), et le
  /// biome de l'acte tel que cet ordre le nomme (L5), dont
  /// `BiomeRules.locationOf` donne le lieu. Écrits avec l'acte et sa carte, à
  /// leur ouverture ; vide et nul pour une run ouverte sans lieu.
  final List<String> biomeOrder;
  final String? biome;

  /// Le choix de fin de boucle en attente (biomes, vague 6, W8) : l'ordre de la
  /// boucle suivante, tiré quand le boss de la dernière place tombe, et dont le
  /// premier biome est le lieu annoncé. Nul hors de ce choix. Il se sauvegarde
  /// avec la récompense du boss et sert tel quel, jamais retiré.
  final List<String>? nextLoopOrder;

  /// Vrai dès que l'annonce de l'acte est partie (biomes, vague 2, C35) : elle
  /// ne passe qu'une fois par acte, partie rechargée comprise. Chaque
  /// ouverture d'acte le remet à faux.
  final bool actAnnounced;

  /// La classe du héros vainqueur devenu le boss de la finale de cette run
  /// (biomes, vague 7, M171), nulle pour le boss d'avant toute victoire. Fixée à
  /// la naissance de la run, et sauvegardée avec elle ;
  /// `GameDataRegistry.finalBossOf` en fait un ennemi.
  final String? finalBossClass;
  final EntityStats heroStats;
  final String heroClassId;
  final List<MapNode> mapNodes;
  final String? currentNodeId;
  final PassiveData? activePassive; // Passif dynamique du héros
  final int pendingDrafts; // Nombre de drafts de montée de niveau en attente

  /// Cartes piochées au début de chaque tour, et taille de la main d'ouverture.
  /// Règle de run propre au joueur : elle n'a pas sa place sur `EntityStats`,
  /// qui est partagé avec les ennemis.
  final int cardsPerTurn;

  /// La main maximale (spec P-43 E3, §4.3 ; D2, D25) : toute pioche s'arrête
  /// à elle. Une stat de run, propre au joueur comme [cardsPerTurn] :
  /// `GameConstants.startingMaxHandSize` au départ, par le défaut du
  /// constructeur — `startNewRun` construit une run neuve —, et le menu de
  /// debug l'écrit. Aucune relique ne la modifie encore (A11).
  final int maxHandSize;

  /// Les deux règles de trouvaille que portent les reliques (spec P-43 E3,
  /// §4.1, §4.2 ; D31, D57) : [extraCombatCards] cartes garanties de plus
  /// après un combat normal (la *Sacoche du glaneur*, +1 par exemplaire), et
  /// [eliteCardChanceBonus] points de pourcentage de plus au jet de la
  /// seconde carte d'élite (le *Registre des primes*, +25 par exemplaire).
  final int extraCombatCards;
  final int eliteCardChanceBonus;

  /// La règle de run de la *Meule* (spec P-43 E3, §4.2, §4.6 ; D42(a), A3) :
  /// les runes que le boss « XP » monte en plus de
  /// `GameConstants.bossXpRuneSharpens`, +1 par exemplaire.
  final int extraBossRuneSharpens;

  /// Le bonus de plafond de rune de la run (spec P-43 E3, §4.8 ; D42(c),
  /// A15, A17) : par id de rune, les niveaux que *Transcendance* ajoute à son
  /// `maxLevel`, sur toutes les cartes. Vide au départ ; écrit par
  /// `RunController.raiseRuneCap`.
  final Map<String, int> runeCapBonus;

  /// Les règles de stat de la classe (spec P-41, §7.1), pour la même raison
  /// que `cardsPerTurn` : un ennemi n'en a jamais.
  ///
  /// **Jamais sérialisées.** Une règle est du contenu : `fromJsonWithReport`
  /// la relit de la classe, comme il relit déjà le passif actif. Les figer
  /// dans une sauvegarde ferait survivre à une modification du `class.json`
  /// une run qui n'en tiendrait pas compte.
  final List<StatRule> statRules;

  /// Les signatures de la run (spec P-43 E4, §9 ; A8), dans l'ordre de
  /// `HeroData.skills`. Hors du deck : le `masterDeck` n'en porte jamais.
  ///
  /// **Leur donnée n'est jamais sérialisée**, comme [statRules] :
  /// `fromJsonWithReport` la relit de la classe. Seules leurs évolutions le
  /// sont, sous `signatureEvolutions` (spec P-42 T1 et P-44 lot 1, §8).
  final List<SignatureInstance> signatures;

  /// Le Mana que la fin du tour a mis en réserve (D30, *Canalisation*) : le
  /// tour suivant commence au Mana max plus cette réserve, qui se vide en
  /// étant lue. Vit le temps d'un combat — `RunController.startCombat` la
  /// vide — et **ne se sauvegarde jamais** : la sauvegarde n'a pas lieu en
  /// combat ; ni `toJson` ni `fromJsonWithReport` ne la lisent.
  final int manaReserve;

  /// Les compteurs de la run, figés à sa victoire (biomes, vague 6, W28).
  final RunStats stats;

  /// Le score de la run gagnée, écrit une fois, à la mort du boss de la finale
  /// (W24) ; nul avant. **Jamais sérialisé** : une run gagnée ne se sauvegarde
  /// pas (W25).
  final RunScore? score;

  /// Les signatures dont une évolution attend, dans l'ordre de [signatures] :
  /// elles se choisissent ensemble, sur un seul écran (D79).
  List<SignatureInstance> get pendingEvolutions => [
        for (final s in signatures)
          if (s.pendingFor(heroStats.level) > 0) s,
      ];

  /// Vrai tant qu'un draft de carte ou une évolution de signature attend : la
  /// condition du rideau de la carte et des gardes de nœud.
  bool get hasPendingChoice => pendingDrafts > 0 || pendingEvolutions.isNotEmpty;

  /// Vrai tant que le joueur n'a pas choisi de continuer ou d'entrer dans la
  /// finale : l'acte est fini, sa carte ne se joue plus.
  bool get awaitsLoopChoice => nextLoopOrder != null;

  bool get isBossLevel => currentLevel > 0 && currentLevel % 10 == 0;
  bool get isDead => heroStats.currentPv <= 0;

  /// Vrai dès que la run est gagnée. Elle l'emporte sur [isDead] : le héros tombé
  /// avec le boss final a gagné (M142).
  bool get isWon => score != null;

  MapNodeType? get currentNodeType {
    if (currentNodeId == null) return null;
    try {
      return mapNodes.firstWhere((n) => n.id == currentNodeId).type;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'RunState.currentNodeType: currentNodeId "$currentNodeId" not found in mapNodes ($e)',
        );
      }
      return null;
    }
  }

  /// Le boss que nomme le nœud courant ; nul hors d'un nœud de boss, ou sans
  /// boss tiré.
  String? get currentNodeBossId =>
      mapNodes.where((n) => n.id == currentNodeId).firstOrNull?.bossId;

  const RunState({
    required this.currentLevel,
    this.act = 1,
    this.biomeOrder = const [],
    this.biome,
    this.nextLoopOrder,
    this.actAnnounced = false,
    this.finalBossClass,
    required this.heroStats,
    required this.heroClassId,
    this.mapNodes = const [],
    this.currentNodeId,
    this.activePassive,
    this.pendingDrafts = 0,
    this.cardsPerTurn = 5,
    this.maxHandSize = GameConstants.startingMaxHandSize,
    this.extraCombatCards = 0,
    this.eliteCardChanceBonus = 0,
    this.extraBossRuneSharpens = 0,
    this.runeCapBonus = const {},
    this.statRules = const [],
    this.signatures = const [],
    this.manaReserve = 0,
    this.stats = const RunStats(),
    this.score,
  });

  RunState copyWith({
    int? currentLevel,
    int? act,
    List<String>? biomeOrder,
    String? biome,
    bool clearBiome = false,
    List<String>? nextLoopOrder,
    bool clearNextLoopOrder = false,
    bool? actAnnounced,
    String? finalBossClass,
    bool clearFinalBossClass = false,
    EntityStats? heroStats,
    String? heroClassId,
    List<MapNode>? mapNodes,
    String? currentNodeId,
    bool resetCurrentNode = false,
    PassiveData? activePassive,
    int? pendingDrafts,
    int? cardsPerTurn,
    int? maxHandSize,
    int? extraCombatCards,
    int? eliteCardChanceBonus,
    int? extraBossRuneSharpens,
    Map<String, int>? runeCapBonus,
    List<StatRule>? statRules,
    List<SignatureInstance>? signatures,
    int? manaReserve,
    RunStats? stats,
    RunScore? score,
  }) {
    return RunState(
      currentLevel: currentLevel ?? this.currentLevel,
      act: act ?? this.act,
      biomeOrder: biomeOrder ?? this.biomeOrder,
      biome: clearBiome ? null : (biome ?? this.biome),
      nextLoopOrder:
          clearNextLoopOrder ? null : (nextLoopOrder ?? this.nextLoopOrder),
      actAnnounced: actAnnounced ?? this.actAnnounced,
      finalBossClass:
          clearFinalBossClass ? null : (finalBossClass ?? this.finalBossClass),
      heroStats: heroStats ?? this.heroStats,
      heroClassId: heroClassId ?? this.heroClassId,
      mapNodes: mapNodes ?? this.mapNodes,
      currentNodeId: resetCurrentNode
          ? null
          : (currentNodeId ?? this.currentNodeId),
      activePassive: activePassive ?? this.activePassive,
      pendingDrafts: pendingDrafts ?? this.pendingDrafts,
      cardsPerTurn: cardsPerTurn ?? this.cardsPerTurn,
      maxHandSize: maxHandSize ?? this.maxHandSize,
      extraCombatCards: extraCombatCards ?? this.extraCombatCards,
      eliteCardChanceBonus: eliteCardChanceBonus ?? this.eliteCardChanceBonus,
      extraBossRuneSharpens:
          extraBossRuneSharpens ?? this.extraBossRuneSharpens,
      runeCapBonus: runeCapBonus ?? this.runeCapBonus,
      statRules: statRules ?? this.statRules,
      signatures: signatures ?? this.signatures,
      manaReserve: manaReserve ?? this.manaReserve,
      stats: stats ?? this.stats,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentLevel': currentLevel,
        'act': act,
        'biomeOrder': biomeOrder,
        'biome': biome,
        'nextLoopOrder': nextLoopOrder,
        'actAnnounced': actAnnounced,
        'finalBossClass': finalBossClass,
        'heroStats': heroStats.toJson(),
        'heroClassId': heroClassId,
        'mapNodes': mapNodes.map((n) => n.toJson()).toList(),
        'currentNodeId': currentNodeId,
        'activePassiveId': activePassive?.id,
        'activePassiveNameFr': activePassive?.nameFr,
        'activePassiveNameEn': activePassive?.nameEn,
        'pendingDrafts': pendingDrafts,
        'cardsPerTurn': cardsPerTurn,
        'maxHandSize': maxHandSize,
        'extraCombatCards': extraCombatCards,
        'eliteCardChanceBonus': eliteCardChanceBonus,
        'extraBossRuneSharpens': extraBossRuneSharpens,
        'runeCapBonus': runeCapBonus,
        'stats': stats.toJson(),
        // Une clé par signature qui porte au moins une évolution, sa liste
        // telle quelle, dans l'ordre de la première prise (spec §8).
        'signatureEvolutions': {
          for (final signature in signatures)
            if (signature.evolutions.isNotEmpty)
              signature.data.id: signature.evolutions,
        },
      };

  static (RunState, List<MissingSaveItem>) fromJsonWithReport(
    Map<String, dynamic> json,
  ) {
    final missing = <MissingSaveItem>[];

    final activePassiveId = json['activePassiveId'] as String?;
    PassiveData? activePassive;
    if (activePassiveId != null) {
      activePassive = PassiveData.getById(activePassiveId);
      if (activePassive == null) {
        missing.add(
          MissingSaveItem(
            id: activePassiveId,
            nameFr: json['activePassiveNameFr'] as String? ?? activePassiveId,
            nameEn: json['activePassiveNameEn'] as String? ?? activePassiveId,
            category: 'passive',
          ),
        );
      }
    }

    final run = RunState(
      currentLevel: json['currentLevel'] as int,
      act: json['act'] as int? ?? 1,
      biomeOrder: [
        for (final id in json['biomeOrder'] as List<dynamic>? ?? const [])
          id as String,
      ],
      biome: json['biome'] as String?,
      nextLoopOrder:
          (json['nextLoopOrder'] as List<dynamic>?)?.cast<String>().toList(),
      actAnnounced: json['actAnnounced'] as bool? ?? false,
      finalBossClass: json['finalBossClass'] as String?,
      heroStats: EntityStats.fromJson(json['heroStats'] as Map<String, dynamic>),
      heroClassId: json['heroClassId'] as String,
      mapNodes: (json['mapNodes'] as List<dynamic>? ?? const [])
          .map((n) => MapNode.fromJson(n as Map<String, dynamic>))
          .toList(),
      currentNodeId: json['currentNodeId'] as String?,
      activePassive: activePassive,
      pendingDrafts: json['pendingDrafts'] as int? ?? 0,
      cardsPerTurn: json['cardsPerTurn'] as int? ?? 5,
      maxHandSize:
          json['maxHandSize'] as int? ?? GameConstants.startingMaxHandSize,
      extraCombatCards: json['extraCombatCards'] as int? ?? 0,
      eliteCardChanceBonus: json['eliteCardChanceBonus'] as int? ?? 0,
      extraBossRuneSharpens: json['extraBossRuneSharpens'] as int? ?? 0,
      runeCapBonus: {
        for (final MapEntry(:key, :value)
            in (json['runeCapBonus'] as Map<String, dynamic>? ?? const {})
                .entries)
          key: value as int,
      },
      stats: RunStats.fromJson(
        json['stats'] as Map<String, dynamic>? ?? const {},
      ),
      // Relues de la classe, jamais de la sauvegarde. Registre absent ou
      // classe inconnue : aucune règle — `state_sync_system.dart` traite déjà
      // un `heroClassId` inconnu comme un bug de sauvegarde, pas comme un cas
      // à masquer.
      statRules:
          HeroData.getById(json['heroClassId'] as String)?.statRules ??
              const [],
      signatures: _signaturesOf(
        json['heroClassId'] as String,
        json['signatureEvolutions'],
        missing,
      ),
    );

    return (run, missing);
  }

  /// Les signatures de la classe [heroClassId], relues du registre chargé,
  /// chacune avec ses évolutions relues de [saved] — la valeur de
  /// `signatureEvolutions` (spec §8) ; ce que la relecture retire rejoint
  /// [missing]. Une clé d'une signature que la classe ne porte pas n'est
  /// jamais lue. Registre absent ou classe inconnue : aucune, comme
  /// `statRules`. Un id de `skills` absent du registre lève
  /// (`getSignatures`, fail-fast) : la sauvegarde est alors illisible, et
  /// `SaveService.load` l'efface.
  static List<SignatureInstance> _signaturesOf(
    String heroClassId,
    Object? saved,
    List<MissingSaveItem> missing,
  ) {
    final hero = HeroData.getById(heroClassId);
    if (hero == null) return const [];
    final byId =
        saved is Map<String, dynamic> ? saved : const <String, dynamic>{};
    final signatures = <SignatureInstance>[];
    for (final data in hero.getSignatures(GameDataRegistry.instance!)) {
      final (signature, lost) = SignatureInstance.restore(data, byId[data.id]);
      signatures.add(signature);
      missing.addAll(lost);
    }
    return signatures;
  }
}

class RunController extends Notifier<RunState> {
  RunState get currentState => state;

  late final PlayerStatsManager _playerStatsManager;
  late final MapProgressionManager _mapProgressionManager;
  late final GoldManager _goldManager;

  @override
  RunState build() {
    _playerStatsManager = PlayerStatsManager(this, ref);
    _mapProgressionManager = MapProgressionManager(this, ref);
    _goldManager = GoldManager(ref);

    return RunState(
      currentLevel: 1,
      act: 1,
      heroClassId: 'paladin',
      activePassive: null,
      heroStats: EntityStats(
        maxPv: 100,
        currentPv: 100,
        maxMana: 3,
        currentMana: 3,
        armure: 0,
        might: 0, // Puissance de base à 0
        luck: 0,
      ),
      pendingDrafts: 0,
    );
  }

  /// Remplace les stats du héros par ce que [update] en fait.
  void updateHeroStats(EntityStats Function(EntityStats) update) {
    state = state.copyWith(heroStats: update(state.heroStats));
  }

  // Permet aux managers internes de mettre à jour l'état
  void updateState(RunState newState) {
    state = newState;
  }

  /// Remplace intégralement l'état par une sauvegarde chargée
  void hydrate(RunState savedState) {
    ref.read(runClockProvider).restart();
    state = savedState;
  }

  /// La run, son temps de jeu tenu à jour : ce qui se sauvegarde.
  RunState get timedState => state.isWon
      ? state
      : state.copyWith(
          stats: state.stats.copyWith(
            playTime:
                state.stats.playTime + ref.read(runClockProvider).elapsed,
          ),
        );

  /// Compte le combat gagné [won], et gagne la run si c'était celui du boss de la
  /// finale (biomes, vague 6, W24) : statistiques figées et score, en une
  /// écriture. Une run gagnée ne se réécrit pas. `CombatController.winCombat` en
  /// est le seul appelant.
  void combatWon(CombatState won) {
    if (state.isWon) return;
    if (!ScoreRules.endsRun(won)) {
      state =
          state.copyWith(stats: ScoreRules.afterCombat(state.stats, won));
      return;
    }
    final stats = ScoreRules.afterCombat(timedState.stats, won);
    state = state.copyWith(
      stats: stats,
      score: ScoreRules.scoreOf(
        stats,
        loops: won.scale.stage.loop,
        values: ref.read(encounterRulesProvider).finale!.score,
      ),
    );
  }

  /// Compte [amount] d'or gagné ; plus rien une fois la run gagnée.
  void countGold(int amount) {
    if (state.isWon) return;
    state = state.copyWith(
      stats: state.stats.copyWith(goldGained: state.stats.goldGained + amount),
    );
  }

  /// Démarre une nouvelle partie avec la classe choisie. Le dernier héros
  /// vainqueur y tient la finale (biomes, vague 7, M171) : la mémoire est lue
  /// avant que l'accueil ne paraisse (`gameReadyProvider`).
  void startNewRun(
    HeroData chosenClass, [
    PassiveData? activePassive,
    List<SignatureData> signatures = const [],
  ]) {
    final opened = _mapProgressionManager.openAct(1);
    ref.read(runClockProvider).restart();
    state = RunState(
      currentLevel: 1,
      act: 1,
      biomeOrder: opened.order,
      biome: opened.biome,
      finalBossClass: ref.read(finalBossMemoryProvider).lastVictor,
      heroClassId: chosenClass.id,
      activePassive: activePassive,
      heroStats: EntityStats(
        maxPv: chosenClass.maxHp,
        currentPv: chosenClass.maxHp,
        maxMana: chosenClass.maxMana,
        currentMana: chosenClass.maxMana,
        armure: 0,
        mastery: chosenClass.mastery,
        might: 0, // Puissance de base à 0
        mightTargets: chosenClass.mightTargets,
        critChance: chosenClass.critChance,
        luck: chosenClass.luck,
      ),
      mapNodes: opened.map,
      currentNodeId: null,
      pendingDrafts: 0,
      statRules: chosenClass.statRules,
      signatures: [for (final data in signatures) SignatureInstance(data)],
    );

    // Réinitialise l'inventaire avec 50 d'or de départ
    ref
        .read(inventoryProvider.notifier)
        .reset(
          initialGold: 50,
          initialRelics: const [],
          initialBonusShopCards: 0,
        );

    // La run naît ici, à l'entrée dans l'Umbra, un écran après le bouton qui
    // a déclaré son mode : c'est le moment où l'intention posée à l'accueil devient effective.
    // `kDebugMode` étant une constante de compilation, cette ligne disparaît
    // du build release, où toute run est donc normale.
    if (kDebugMode) {
      ref.read(debugRunProvider.notifier).applyRequestedMode();
    }
    // Après le mode : une run de debug n'y écrit rien.
    ref.read(finalBossMemoryProvider.notifier).newRun();
  }

  /// Sélectionne un nœud sur la carte et déplace le joueur
  void travelToNode(String nodeId) {
    _mapProgressionManager.travelToNode(nodeId);
  }

  /// Marque le nœud actuel comme complété
  void completeCurrentNode() {
    _mapProgressionManager.completeCurrentNode();
  }

  void advanceToNextWorld() {
    _mapProgressionManager.advanceToNextWorld();
  }

  /// Clôt l'acte en cours et ouvre l'acte [act], quelle que soit sa boucle.
  void goToAct(int act) => _mapProgressionManager.goToAct(act);

  /// Rouvre l'acte en cours, sa boucle suivant désormais [order].
  void reopenAct(List<String> order) => _mapProgressionManager.reopenAct(order);

  /// Le joueur repart (biomes, vague 6, W9) : l'acte suivant s'ouvre, à l'ordre
  /// de boucle annoncé, et la partie se sauve. Rien sans choix en attente.
  void continueLoop() => _mapProgressionManager.continueLoop();

  /// Le joueur entre dans la finale (biomes, vague 6, W9) : l'acte suivant s'y
  /// ouvre, l'ordre de la boucle accomplie gardé, et la partie se sauve. Rien
  /// sans choix en attente.
  void enterFinale() => _mapProgressionManager.enterFinale();

  /// Vrai si le boss de l'acte en cours, vaincu, ouvre le choix de fin de boucle.
  bool get closesLoop => _mapProgressionManager.closesLoop;

  /// L'annonce de l'acte part : elle ne se rejouera plus, et la partie se
  /// sauve aussitôt, pour que fermer le jeu pendant le fondu n'y change rien
  /// (biomes, vague 2, C35).
  void announceAct() {
    state = state.copyWith(actAnnounced: true);
    ref.read(checkpointProvider.notifier).bump();
  }

  /// Avance d'un niveau (après avoir drafté)
  void nextLevel() {
    _mapProgressionManager.nextLevel();
  }

  /// Applique un modificateur à la carte héro (ex: récompense de draft)
  void applyHeroStatModifier({
    int maxPvAcc = 0,
    int mightAcc = 0,
    int masteryAcc = 0,
    int maxManaAcc = 0,
    int luckAcc = 0,
    int critChanceAcc = 0,
    double critDamageAcc = 0.0,
  }) {
    _playerStatsManager.applyHeroStatModifier(
      maxPvAcc: maxPvAcc,
      mightAcc: mightAcc,
      masteryAcc: masteryAcc,
      maxManaAcc: maxManaAcc,
      luckAcc: luckAcc,
      critChanceAcc: critChanceAcc,
      critDamageAcc: critDamageAcc,
    );
  }

  /// Applique une récompense de niveau tirée (spec P-41, §8.1), prise parmi
  /// [offered] : le journal de run note l'offre entière.
  void applyLevelUpReward(
    DraftChoice choice, {
    List<DraftChoice> offered = const [],
  }) {
    _playerStatsManager.applyLevelUpReward(choice, offered: offered);
  }

  /// Applique un modificateur aux règles de run propres au joueur
  void applyRunRuleModifier({int cardsPerTurnAcc = 0}) {
    _playerStatsManager.applyRunRuleModifier(cardsPerTurnAcc: cardsPerTurnAcc);
  }

  /// Ajoute de l'Expérience au joueur, au palier de l'acte courant ; voir
  /// `PlayerStatsManager.gainXp`.
  /// Retourne [true] si au moins un niveau a été gagné.
  bool gainXp(int amount) {
    return _playerStatsManager.gainXp(amount);
  }

  void decrementPendingDrafts() {
    _playerStatsManager.decrementPendingDrafts();
  }

  void resetPendingDrafts() {
    _playerStatsManager.resetPendingDrafts();
  }

  /// Applique un soin en jeu
  void heal(int amount, {bool isCrit = false}) {
    _playerStatsManager.heal(amount, isCrit: isCrit);
  }

  /// Accorde au héros un gain d'armure, de mana ou de puissance, par le point
  /// de passage unique `StatGains` (spec P-41, §4.1).
  void grant(StatGain gain) {
    _playerStatsManager.grant(gain);
  }

  /// Subit des dégâts ; [armorPiercePercent] % de l'Armure ne protège pas et
  /// n'est pas consommée (un coup perçant, spec P-05 vague 6, A27). Hors d'un
  /// combat, [inCombat] est faux : la perte n'est pas un dégât subi (biomes,
  /// vague 6, M149).
  void takeDamage(
    int amount, {
    bool isCrit = false,
    int armorPiercePercent = 0,
    bool inCombat = true,
  }) {
    final armorBefore = state.heroStats.armure;
    // Le journal reçoit le coup avant son écriture, comme les dégâts des
    // statuts dans `startTurn` : un coup mortel compte ainsi dans le combat
    // que la mort referme.
    if (ref.read(runJournalProvider.notifier).isActive) {
      final after = state.heroStats.takeDamage(amount, isCrit: isCrit, armorPiercePercent: armorPiercePercent);
      ref.read(runJournalProvider.notifier).heroHit(raw: amount, absorbed: max(0, armorBefore - after.armure), hpLost: state.heroStats.currentPv - after.currentPv);
    }
    _playerStatsManager.takeDamage(
      amount,
      isCrit: isCrit,
      armorPiercePercent: armorPiercePercent,
      inCombat: inCombat,
    );

    // Ce que l'armure a réellement absorbé — la seule part qui protège, celle
    // que le coup consomme : de quoi nourrir *Ferveur*, chez qui encaisser
    // devient une ressource offensive (spec §6.3). Le Feu et le Poison n'arrivent
    // pas ici, mais dans [strikeOwnStatuses] : absorbés, ils ne déclenchent pas
    // le passif (M60).
    final absorbed = armorBefore - state.heroStats.armure;
    if (absorbed > 0) {
      TraitSystem.dispatch(
        this,
        PassiveEvent(RelicTrigger.onDamageTaken, absorbedDamage: absorbed),
      );
    }
  }

  /// La prochaine marque due du héros sort et le frappe, en une seule
  /// écriture ; faux s'il n'y en a pas (bestiaire, vague 9, A14, A15). Hors
  /// de [takeDamage], comme ses autres statuts : ni *Ferveur*, ni relique. Le
  /// journal reçoit le coup avant l'écriture, qui peut clore le combat (A24).
  bool strikeNextMark() {
    final before = state.heroStats;
    final mark = MarkRules.nextDue(before);
    if (mark == null) return false;
    final after = MarkRules.strike(before, mark);
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).heroHit(
            raw: mark.value,
            absorbed: before.armure - after.armure,
            hpLost: before.currentPv - after.currentPv,
          );
    }
    state = state.copyWith(
      heroStats: after,
      stats: state.stats.withDamageTaken(before.currentPv - after.currentPv),
    );
    return true;
  }

  /// Le Feu puis le Poison du héros le frappent, en une seule écriture, à la
  /// fin du tour ennemi (biomes, vague 3, M60) : son Armure, puis ses PV. Hors
  /// de [takeDamage], comme la marque : ni *Ferveur*, ni relique. Le journal
  /// reçoit le coup avant l'écriture, qui peut clore le combat. Rend vrai si le
  /// héros y a perdu de l'Armure ou des PV.
  bool strikeOwnStatuses() {
    final before = state.heroStats;
    final charges = ref.read(chargeCatalogProvider);
    final after = StatusEffectProcessor.strikePlayer(before, charges);
    if (identical(after, before)) return false;
    final absorbed = before.armure - after.armure;
    final hpLost = before.currentPv - after.currentPv;
    final hurt = absorbed > 0 || hpLost > 0;
    if (hurt && ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).heroHit(
            raw: StatusEffectProcessor.playerStatusDamage(before, charges),
            absorbed: absorbed,
            hpLost: hpLost,
            ownStatus: true,
          );
    }
    state = state.copyWith(
      heroStats: after,
      stats: state.stats.withDamageTaken(hpLost),
    );
    return hurt;
  }

  /// La dette de ses Contrats, [debt], prise sur les PV du héros à la fin du
  /// tour ennemi, après son Feu et son Poison (biomes, vague 4, F21) : son Armure
  /// n'y fait rien. Hors de [takeDamage], comme eux : ni *Ferveur*, ni relique.
  /// Le journal la reçoit comme eux, hors du pic, avant l'écriture, qui peut
  /// clore le combat. Rend vrai s'il y a perdu des PV ; sans dette, ou si le Feu
  /// ou le Poison vient de le tuer, rien ne s'écrit.
  bool strikeDebt(int debt) {
    final stats = state.heroStats;
    final hpLost = min(stats.currentPv, debt);
    if (hpLost <= 0) return false;
    if (ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).heroHit(
            raw: debt,
            absorbed: 0,
            hpLost: hpLost,
            ownStatus: true,
          );
    }
    state = state.copyWith(
      heroStats: stats.copyWith(currentPv: stats.currentPv - hpLost),
      stats: state.stats.withDamageTaken(hpLost),
    );
    return true;
  }

  /// Applique un effet de statut
  void addStatus(StatusEffect effect) {
    _playerStatsManager.addStatus(effect);
  }

  /// Écrit la réserve de Mana que lira le prochain `startTurn` (D30) : la
  /// stratégie de *Canalisation* en est le seul appelant.
  void setManaReserve(int amount) {
    state = state.copyWith(manaReserve: amount);
  }

  /// Retire tout statut portant [id]
  void removeStatus(String id) {
    _playerStatsManager.removeStatus(id);
  }

  /// Retire tout statut dont la source ([StatusSource]) est dans [sourceIds]
  void removeStatusesFrom(Set<String> sourceIds) {
    _playerStatsManager.removeStatusesFrom(sourceIds);
  }

  /// Déclenche les effets des reliques pour un trigger donné
  void applyRelics(RelicTrigger trigger) {
    _playerStatsManager.applyRelics(trigger);
  }

  /// Déclenche les reliques et le passif d'élimination d'ennemi. Appelé une
  /// fois par ennemi abattu (`CombatController.cleanDeadEnemies`), ce qui fait
  /// de *Frénésie* une boule de neige (spec §6.3).
  void onEnemyKilled() {
    _playerStatsManager.onEnemyKilled();
    TraitSystem.dispatch(this, const PassiveEvent(RelicTrigger.onEnemyKilled));
  }

  void applyRelicEffect(RelicData relic) {
    _playerStatsManager.applyRelicEffect(relic);
  }

  void removeRelicEffect(RelicData relic) {
    _playerStatsManager.removeRelicEffect(relic);
  }

  void exchangeRelics(List<RelicData> sacrificed, RelicData gained) {
    _playerStatsManager.exchangeRelics(sacrificed, gained);
  }

  /// Cède une relique de l'inventaire (spec P-43 E3, §4.9 ; D23) : sa règle
  /// de run défaite, puis la relique retirée — la symétrie de l'Autel.
  void loseRelic(RelicData relic) {
    removeRelicEffect(relic);
    ref.read(inventoryProvider.notifier).removeRelics([relic.id]);
  }

  /// Relève de 1 le plafond du type de rune [runeId], sur toutes les cartes,
  /// pour toute la run — *Transcendance* (spec P-43 E3, §4.8 ; D42(c), A15).
  void raiseRuneCap(String runeId) {
    state = state.copyWith(runeCapBonus: {
      ...state.runeCapBonus,
      runeId: (state.runeCapBonus[runeId] ?? 0) + 1,
    });
  }

  /// Prend l'évolution [evolutionId] de la signature [signatureId] (spec
  /// P-42 T1 et P-44 lot 1, §4.10 ; A26). Refuse, sans rien écrire, une
  /// signature hors de la run, aucune évolution en attente, une évolution hors
  /// du pool ou non admissible ; sinon la sauvegarde suit le choix.
  bool chooseSignatureEvolution(String signatureId, String evolutionId) {
    final signature =
        state.signatures.where((s) => s.data.id == signatureId).firstOrNull;
    if (signature == null || signature.pendingFor(state.heroStats.level) == 0) {
      return false;
    }
    final taken = SignatureEvolutionRules.take(signature, evolutionId);
    if (taken == null) return false;
    state = state.copyWith(signatures: [
      for (final s in state.signatures) s == signature ? taken : s,
    ]);
    ref.read(checkpointProvider.notifier).bump();
    return true;
  }

  void startCombat() {
    // 1. Nettoyage des buffs/debuffs du combat précédent,
    // et restauration du mana au max (l'armure est remise à 0 en fin de combat dans completeCurrentNode)
    state = state.copyWith(
      heroStats: state.heroStats.clearCombatEffects().copyWith(
        currentMana: state.heroStats.maxMana,
      ),
      // Une réserve laissée par le combat précédent ne le suit pas (D30).
      manaReserve: 0,
    );
    // 2. Déclenchement des reliques
    applyRelics(RelicTrigger.startOfCombat);
    // 3. Déclenchement des passifs de début de combat/tour pour le tour 1 (ex: Berserker)
    TraitSystem.dispatch(this, const PassiveEvent(RelicTrigger.startOfTurn));
  }

  void startTurn() {
    // L'armure que le tour précédent a laissée, son Feu et son Poison absorbés
    // (M60, M68), avant sa remise à zéro : c'est la seule valeur que
    // *Bénédiction* peut convertir, et elle n'existe plus une ligne plus bas
    // (spec §1.1, §6.3).
    //
    // Capturée ici plutôt que le dispatch déplacé avant la remise à zéro :
    // là, tout passif `startOfTurn` qui donne de l'armure la verrait effacée
    // en silence — et cela vaudrait pour le prochain écrit comme pour
    // `berserker_armor` hier.
    final survivingArmor = state.heroStats.armure;

    // 1. Le Mana repart de son maximum, plus la réserve que la fin du tour
    //    précédent a mise de côté (D30, *Canalisation* ; 0 sous tout autre
    //    passif) : du mana déjà gagné et gardé, pas un gain — il ne passe pas
    //    par `StatGains`. La réserve se vide en étant lue ; l'armure repart
    //    de 0. Les reliques et les statuts s'ajoutent ensuite, par-dessus.
    state = state.copyWith(
      heroStats: state.heroStats.copyWith(
        armure: 0,
        currentMana: state.heroStats.maxMana + state.manaReserve,
      ),
      manaReserve: 0,
    );

    // 2. Déclencher les reliques de début de tour (qui peuvent maintenant rajouter du mana par-dessus)
    applyRelics(RelicTrigger.startOfTurn);

    // 3. Appliquer les effets de début de tour (les régénérations) et
    //    décrémenter leurs statuts via le StatusEffectProcessor ; le Feu et le
    //    Poison ont frappé à la fin du tour ennemi ([strikeOwnStatuses]).
    final updatedStats = StatusEffectProcessor.processPlayerStatuses(
      state.heroStats,
      state.statRules,
      ref.read(chargeCatalogProvider),
    );
    state = state.copyWith(heroStats: updatedStats);


    // 4. Déclencher les traits passifs
    TraitSystem.dispatch(
      this,
      PassiveEvent(RelicTrigger.startOfTurn, survivingArmor: survivingArmor),
    );
  }

  /// Fin du tour du joueur : le passif, puis les reliques de fin de tour, dans
  /// l'ordre que suivait `game_screen.dart` (spec P-49, §5.4). Un pas de
  /// `TurnPhaseManager.endPlayerTurn`, entre l'obole et la défausse, qui ne
  /// relèvent pas de ce controller.
  void endTurn() {
    TraitSystem.dispatch(this, const PassiveEvent(RelicTrigger.endOfTurn));
    applyRelics(RelicTrigger.endOfTurn);
  }

  /// Gardé pour la compatibilité avec l'ancien code s'il est appelé ailleurs
  void tickCooldown() {
    startTurn();
  }

  /// Débite le coût d'une carte ; voir `PlayerStatsManager.consumeResource`.
  bool consumeResource({int mana = 0, int hp = 0, int armor = 0}) {
    final paid =
        _playerStatsManager.consumeResource(mana: mana, hp: hp, armor: armor);
    if (paid && hp > 0 && ref.read(runJournalProvider.notifier).isActive) {
      ref.read(runJournalProvider.notifier).hpPaid(hp);
    }
    return paid;
  }

  /// Le remboursement de *Transfusion* ; voir `PlayerStatsManager.refundHp`.
  void refundHp(int amount) => _playerStatsManager.refundHp(amount);

  /// Arme le Vol de vie pour une valeur et une durée données
  void applyLifestealBuff({required int value, required int duration}) {
    _playerStatsManager.applyLifestealBuff(value: value, duration: duration);
  }

  /// Affûte une rune d'une carte du deck, contre de l'or (spec P-43 E2,
  /// §4.7), sous le plafond effectif de la run (spec P-43 E3, A17) ; voir
  /// `GoldManager.sharpenRune`.
  bool sharpenRune(String cardId, String runeId) =>
      _goldManager.sharpenRune(cardId, runeId, capBonus: state.runeCapBonus);

  /// Échange au Puits une rune d'une carte du deck contre une autre, contre
  /// de l'or (spec P-43 E2, §4.8), sous le plafond effectif de la run (spec
  /// P-43 E3, A17) ; voir `GoldManager.exchangeRune`.
  bool exchangeRune(String cardId, String givenId, String receivedId) =>
      _goldManager.exchangeRune(
        cardId,
        givenId,
        receivedId,
        capBonus: state.runeCapBonus,
      );
}

/// Le dé qui tire l'ordre d'une boucle de biomes (biomes, vague 1, L6) : les
/// tests le remplacent par une graine.
final biomeRandomProvider = Provider<Random>((ref) => Random());

final runProvider = NotifierProvider<RunController, RunState>(RunController.new);
