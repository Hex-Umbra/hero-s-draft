import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/card_instance.dart';
import '../../models/combat_state.dart';
import '../../models/data/card_data.dart';
import '../../models/data/charge_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/data/enemy_dialogues.dart';
import '../../models/data/relic_data.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';
import '../../models/map_node.dart';
import '../../models/entity_stats.dart';
import '../../models/signature_instance.dart';
import '../../models/status_effect.dart';
import '../../services/game_data_service.dart';
import '../../services/save_service.dart' show RefReader;
import '../systems/biome_rules.dart';
import '../systems/charge_rules.dart';
import '../systems/encounter_system.dart';
import '../systems/pack_rules.dart';
import '../systems/phase_rules.dart';
import '../systems/score_rules.dart';
import '../systems/signature_evolution_rules.dart';
import 'effect_resolver.dart';
import '../controllers/combat_controller.dart';
import '../controllers/debug_run_controller.dart';
import '../controllers/deck_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/run_controller.dart';

/// Mutations d'etat reservees au menu de debug.
///
/// Calquee sur `SaveService` : une classe statique qui recoit un `RefReader` et
/// compose les controleurs, sans detenir d'etat. Elle n'appelle que des
/// methodes deja publiques — celles que le systeme de sauvegarde avait deja
/// rendues necessaires.
class DebugActions {
  const DebugActions._();

  /// Deux conditions, verifiees a chaque action.
  ///
  /// Le menu n'est deja affiche qu'en mode debug et dans une run debug ; cette
  /// garde tient la meme promesse au niveau de la logique. Une run normale
  /// n'est alors pas seulement *difficile* a modifier faute de bouton : elle
  /// est intouchable, y compris par un appel egare.
  static bool _allowed(RefReader read) =>
      kDebugMode && read(debugRunProvider).isDebugRun;

  /// Point de mutation unique de `RunState`. L'appelant decrit le changement
  /// avec `copyWith` ; la garde est traitee ici, une seule fois.
  static void updateRun(RefReader read, RunState Function(RunState) mutate) {
    if (!_allowed(read)) return;
    final controller = read(runProvider.notifier);
    controller.updateState(mutate(controller.currentState));
  }

  /// Raccourci pour les champs d'`EntityStats`, imbriques dans `RunState`.
  static void updateHeroStats(
    RefReader read,
    EntityStats Function(EntityStats) mutate,
  ) {
    updateRun(read, (s) => s.copyWith(heroStats: mutate(s.heroStats)));
  }

  /// L'or vit sur `InventoryState`, pas sur `RunState`.
  static void setGold(RefReader read, int gold) {
    if (!_allowed(read)) return;
    read(
      inventoryProvider.notifier,
    ).hydrate(read(inventoryProvider).copyWith(gold: gold));
  }

  /// Acte suivant **avec** regeneration de la carte et perte de la position.
  /// Devant le choix de fin de boucle, le heros repart, a l'ordre annonce.
  /// A ne proposer que hors combat.
  static void advanceToNextAct(RefReader read) {
    if (!_allowed(read)) return;
    final run = read(runProvider.notifier);
    if (run.currentState.awaitsLoopChoice) {
      run.continueLoop();
    } else {
      run.advanceToNextWorld();
    }
  }

  /// Ouvre l'acte [act], 1 au moins, comme [advanceToNextAct] ouvre le
  /// suivant : carte neuve, position perdue, acte quitté clos au journal. Une
  /// autre boucle que celle en cours tire son ordre (biomes, vague 1, L13). A
  /// ne proposer que hors combat.
  static void goToAct(RefReader read, int act) {
    if (!_allowed(read)) return;
    read(runProvider.notifier).goToAct(max(act, 1));
  }

  /// Joue l'acte en cours au biome [biome], qui échange sa place avec celui de
  /// l'acte dans l'ordre de la boucle, et régénère la carte (biomes, vague 1,
  /// L13). Rien pour un biome hors de cet ordre, ni dans la finale, ou l'ordre
  /// est celui de la boucle accomplie. A ne proposer que hors combat.
  static void chooseBiome(RefReader read, String biome) {
    if (!_allowed(read)) return;
    final run = read(runProvider);
    final order = run.biomeOrder;
    final rules = read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    if (rules == null || !order.contains(biome)) return;
    final place = BiomeRules.stageOf(rules, run.act, location: run.biome).place;
    if (place == null) return;
    final replaced = order[place - 1];
    read(runProvider.notifier).reopenAct([
      for (final id in order)
        if (id == biome) replaced else if (id == replaced) biome else id,
    ]);
  }

  /// Choisit le boss [bossId] pour les nœuds de boss de la carte : il s'écrit
  /// sur chacun, et la position se pose au repos d'avant, fait, d'où un boss
  /// se tente aussitôt (A43). Rien sur une carte sans nœud de boss.
  static void chooseBoss(RefReader read, String bossId) {
    updateRun(read, (run) {
      final bosses = {
        for (final node in run.mapNodes)
          if (node.type == MapNodeType.boss) node.id,
      };
      final leading = run.mapNodes
          .where((node) => node.connections.any(bosses.contains))
          .toList();
      final before =
          leading.where((node) => node.type == MapNodeType.rest).firstOrNull ??
              leading.firstOrNull;
      if (before == null) return run;
      for (final node in run.mapNodes) {
        if (bosses.contains(node.id)) node.bossId = bossId;
      }
      before.isCompleted = true;
      return run.copyWith(currentNodeId: before.id);
    });
  }

  /// Mene la run au choix de fin de boucle, par le vrai chemin : le dernier acte
  /// de la boucle accomplie ou en cours, son boss resolu (biomes, vague 6,
  /// M154). Rien sans finale au jeu, ni devant un choix deja ouvert. A ne
  /// proposer que hors combat.
  static void openLoopChoice(RefReader read) {
    if (!_allowed(read)) return;
    final rules = read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    if (rules == null || rules.finale == null) return;
    final run = read(runProvider.notifier);
    if (run.currentState.awaitsLoopChoice) return;
    final places = rules.loop.order.length;
    final stage = BiomeRules.stageOf(
      rules,
      run.currentState.act,
      location: run.currentState.biome,
    );
    if (stage.place != places) run.goToAct(stage.loop * places);
    run
      ..travelToNode(_bossNode(run.currentState).id)
      ..completeCurrentNode();
  }

  /// Entre dans la finale par le choix de fin de boucle ([openLoopChoice]).
  static void enterFinale(RefReader read) {
    if (!_allowed(read)) return;
    openLoopChoice(read);
    read(runProvider.notifier).enterFinale();
  }

  /// Pose la run devant le boss de la finale, au repos d'avant lui, en y entrant
  /// d'abord s'il le faut.
  static void faceFinalBoss(RefReader read) {
    if (!_allowed(read)) return;
    final finale =
        read(gameDataLoaderProvider).valueOrNull?.encounterRules?.finale;
    if (finale == null) return;
    if (read(runProvider).biome != finale.location) enterFinale(read);
    if (_bossNode(read(runProvider)).bossId case final id?) {
      chooseBoss(read, id);
    }
  }

  /// Donne à la run le boss final d'un héros vainqueur de la classe [heroClass],
  /// ou celui d'avant toute victoire si elle est nulle (biomes, vague 7, M179).
  /// Déjà dans la finale, il s'écrit aussi sur sa carte, par [chooseBoss]. Rien
  /// ne va à la mémoire. A ne proposer que hors combat.
  static void chooseFinalBoss(RefReader read, String? heroClass) {
    updateRun(
      read,
      (run) => run.copyWith(
        finalBossClass: heroClass,
        clearFinalBossClass: heroClass == null,
      ),
    );
    final registry = read(gameDataLoaderProvider).valueOrNull;
    final finale = registry?.encounterRules?.finale;
    if (finale == null || read(runProvider).biome != finale.location) return;
    if (registry?.finalBossOf(heroClass)?.id case final id?) {
      chooseBoss(read, id);
    }
  }

  static MapNode _bossNode(RunState run) =>
      run.mapNodes.firstWhere((node) => node.type == MapNodeType.boss);

  /// Le dialogue que dira le boss final, ou nul pour celui du passe du joueur.
  static void chooseDialogue(RefReader read, DialogueSituation? dialogue) {
    if (!_allowed(read)) return;
    read(debugRunProvider.notifier).chooseDialogue(dialogue);
  }

  /// La run telle que le livre des scores la montrerait, gagnee a l'instant par
  /// un heros de la classe [heroClass], celle de la run sans elle (vague 7,
  /// M179) ; elle-meme n'est ni gagnee ni changee. Nulle sans finale au jeu.
  static RunState? scoredRun(RefReader read, {String? heroClass}) {
    if (!_allowed(read)) return null;
    final rules = read(gameDataLoaderProvider).valueOrNull?.encounterRules;
    final finale = rules?.finale;
    if (rules == null || finale == null) return null;
    final run = read(runProvider.notifier).timedState;
    return run.copyWith(
      heroClassId: heroClass,
      score: ScoreRules.scoreOf(
        run.stats,
        loops: BiomeRules.stageOf(rules, run.act, location: run.biome).loop,
        values: finale.score,
      ),
    );
  }

  /// Fait gagner exactement un niveau, par le **vrai** chemin.
  ///
  /// Ecrire `level` a la main ne fait qu'ecraser une statistique : l'XP
  /// accumulee n'est pas consommee et le draft de recompense ne s'ouvre pas.
  /// `gainXp` fait les deux, dont l'incrementation de `pendingDrafts` —
  /// c'est elle qui fait apparaitre l'overlay de montee de niveau sur la
  /// carte. Le palier est celui de l'acte courant, lu sur la courbe (spec
  /// P-43 E3, §4.4).
  static void gainLevel(RefReader read) {
    if (!_allowed(read)) return;
    final run = read(runProvider);
    final threshold = read(xpCurveProvider).thresholdFor(run.act);
    final missing = threshold - run.heroStats.xp;
    read(runProvider.notifier).gainXp(missing > 0 ? missing : 1);
  }

  /// Pose l'evolution [evolutionId] sur la signature [signatureId], par les
  /// regles du jeu : elle doit etre dans le pool de la signature et dans ce
  /// que son prochain palier admet. Refuse sans rien ecrire (retourne `false`, que seuls les tests lisent).
  ///
  /// Seule l'attente n'est pas lue (spec §8) : ni `pendingFor`, ni le niveau
  /// du heros, ni la sauvegarde.
  static bool takeSignatureEvolution(
    RefReader read,
    String signatureId,
    String evolutionId,
  ) {
    if (!_allowed(read)) return false;
    final signature = read(
      runProvider,
    ).signatures.where((s) => s.data.id == signatureId).firstOrNull;
    if (signature == null) return false;
    final taken = SignatureEvolutionRules.take(signature, evolutionId);
    if (taken == null) return false;
    _replaceSignature(read, signature, taken);
    return true;
  }

  /// Rend la signature [signatureId] sans aucune evolution.
  static void clearSignatureEvolutions(RefReader read, String signatureId) {
    final signature = read(
      runProvider,
    ).signatures.where((s) => s.data.id == signatureId).firstOrNull;
    if (signature == null) return;
    _replaceSignature(read, signature, SignatureInstance(signature.data));
  }

  static void _replaceSignature(
    RefReader read,
    SignatureInstance from,
    SignatureInstance to,
  ) {
    updateRun(
      read,
      (s) => s.copyWith(
        signatures: [for (final x in s.signatures) x == from ? to : x],
      ),
    );
  }

  static void addCard(RefReader read, CardData card) {
    if (!_allowed(read)) return;
    read(deckProvider.notifier).addCardToMasterDeck(CardInstance(data: card));
  }

  static void removeCard(RefReader read, String uniqueId) {
    if (!_allowed(read)) return;
    read(deckProvider.notifier).removeCardById(uniqueId);
  }

  static void drawCards(RefReader read, int amount) {
    if (!_allowed(read)) return;
    read(
      deckProvider.notifier,
    ).drawCards(amount, maxHandSize: read(runProvider).maxHandSize);
  }

  static void discardHand(RefReader read) {
    if (!_allowed(read)) return;
    read(deckProvider.notifier).discardHand();
    read(combatProvider.notifier).releaseLostMark();
  }

  /// `addRelic` declenche deja l'effet des reliques `startOfRun` : le
  /// comportement obtenu est celui du vrai jeu.
  ///
  /// Attention, dissymetrie heritee du jeu et non de ce menu :
  /// `removeRelic` ne defait pas cet effet.
  static void addRelic(RefReader read, RelicData relic) {
    if (!_allowed(read)) return;
    read(inventoryProvider.notifier).addRelic(relic);
  }

  static void removeRelic(RefReader read, String relicId) {
    if (!_allowed(read)) return;
    read(inventoryProvider.notifier).removeRelics([relicId]);
  }

  /// Fixe les PV d'un ennemi, puis resout les morts par le **vrai** chemin :
  /// `cleanDeadEnemies` distribue l'XP, declenche les reliques et fait
  /// apparaitre la vague suivante s'il en reste une.
  ///
  /// A ne pas confondre avec [winCombat], qui court-circuite tout.
  static void setEnemyHp(RefReader read, String enemyId, int currentPv) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    final index = combat.currentState.enemies.indexWhere(
      (e) => e.id == enemyId,
    );
    if (index == -1) return;
    final enemy = combat.currentState.enemies[index];
    combat.updateEnemyStats(
      enemyId,
      enemy.stats.copyWith(currentPv: currentPv),
    );
    combat.cleanDeadEnemies();
  }

  /// Les PV les plus hauts qui font passer [enemy] à sa prochaine phase : le
  /// plus grand entier sous le seuil, `PV × 100 < below × PV max` (A3, A30).
  /// `null` quand aucune phase ne l'attend, ou quand aucun PV ne tient sous
  /// le seuil (`below × PV max ≤ 100` : le plus haut entier vaudrait 0, une
  /// mort) — le bouton du menu n'apparaît alors pas.
  static int? thresholdHp(EnemyInstance enemy) {
    final next = PhaseRules.ahead(enemy).firstOrNull;
    if (next == null) return null;
    final hp = PhaseRules.highestUnder(
      enemy.data.phases[next - 1].below,
      enemy.stats.maxPv,
    );
    return hp >= 1 ? hp : null;
  }

  /// Fait passer l'ennemi [enemyId] à sa prochaine phase : ses PV au plus haut
  /// entier sous le seuil ([thresholdHp]), par [setEnemyHp] — donc par le
  /// réglage des phases du contrôleur de combat (A5), l'intention annoncée
  /// gardée (B189), ou coupée si la phase le veut (M58). Ne fait rien
  /// sans phase devant lui.
  static void passThreshold(RefReader read, String enemyId) {
    if (!_allowed(read)) return;
    final enemy = read(
      combatProvider,
    ).enemies.where((e) => e.id == enemyId).firstOrNull;
    if (enemy == null) return;
    final hp = thresholdHp(enemy);
    if (hp == null) return;
    setEnemyHp(read, enemyId, hp);
  }

  /// Fait éclore l'œuf [enemyId] sans attendre son compte, par la règle de
  /// l'éclosion (A14) : l'espèce neuve, à pleins PV, une intention tirée. Rien
  /// pour un ennemi qui n'éclôt pas, qui est absent ou mort.
  static void hatch(RefReader read, String enemyId) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    final state = combat.currentState;
    final enemy = state.enemies.where((e) => e.id == enemyId).firstOrNull;
    final hatching = enemy?.data.hatching;
    if (enemy == null || hatching == null) return;
    final born = CombatController.hatched(
      enemy.copyWith(turnsPlayed: hatching.afterTurns),
    );
    if (born.data == enemy.data) return;
    final board = [for (final e in state.enemies) e.id == enemyId ? born : e];
    combat.updateState(
      state.copyWith(
        enemies: [
          for (final e in board)
            e.id == enemyId ? combat.rollIntent(e, board: board) : e,
        ],
      ),
    );
  }

  /// Les ennemis que le menu propose d'ajouter : tout le bestiaire, la Couvée
  /// comprise, sauf les boss, par tier puis par nom.
  static List<EnemyData> spawnable(Iterable<EnemyData> catalogue) => [
        for (final data in catalogue)
          if (data.boss == null) data,
      ]..sort(
          (a, b) => a.tier != b.tier
              ? a.tier.compareTo(b.tier)
              : a.nameFr.compareTo(b.nameFr),
        );

  /// Tue tout le plateau par le vrai chemin ; un ennemi qui tombe en pieces les
  /// perd aussitot, et meurt avec elles (biomes, vague 2, C23).
  static void killAllEnemies(RefReader read) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    void kill(bool Function(EnemyInstance enemy) isTarget) {
      // Copie explicite : `updateEnemyStats` remplace la liste a chaque appel.
      for (final enemy in combat.currentState.enemies.where(isTarget).toList()) {
        combat.updateEnemyStats(enemy.id, enemy.stats.copyWith(currentPv: 0));
      }
      combat.cleanDeadEnemies();
    }

    kill((_) => true);
    kill((enemy) => combat.currentState.fallenOf(enemy.id) != null);
  }

  /// Termine le combat sans passer par la mort des ennemis : va directement a
  /// l'ecran de recompense.
  static void winCombat(RefReader read) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    combat.winCombat(
      combat.currentState.copyWith(
        enemies: const [],
        pendingEnemies: const [],
        divided: const [],
      ),
    );
  }

  static void loseCombat(RefReader read) {
    if (!_allowed(read)) return;
    updateHeroStats(read, (s) => s.copyWith(currentPv: 0));
  }

  /// Le plus d'ennemis que le plateau porte : six (spec P-05 vague 4, A5). Un
  /// combat les compte aussi en places, cinq au plus ; le menu de debug ne
  /// compte que les ennemis, et dépasse exprès les places pour essayer l'arc
  /// plein.
  static const int maxEnemiesOnBoard = EncounterSystem.boardEnemies;

  /// Fait entrer un ennemi de [data] sur le plateau, intention tiree, a
  /// l'echelle d'un ennemi seul au noeud courant : la force de son tier
  /// effectif (biomes, L24), sans champion, et toute la recompense du noeud
  /// (C17). Un porteur de `parts` entre par ses membres (vague 4, F4). Rien hors
  /// d'un combat en cours, ni au-dela de [maxEnemiesOnBoard].
  static void spawnEnemy(RefReader read, EnemyData data) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    final state = combat.currentState;
    if (state.isCombatEnded) return;
    final node = state.scale;
    final rules = read(encounterRulesProvider);
    final alone = EncounterSystem.alone(
      rules,
      data,
      stage: node.stage,
      isBoss: node.isBoss,
      isElite: node.isElite,
    );
    final enemy = CombatController.scaledShare(
      alone,
      families: rules.families,
      isElite: node.isElite,
    );
    final (enemies: entrants, :bearers) = CombatController.opened([enemy]);
    // Il tire sur le plateau où il arrive, lui compris (A27).
    final arrival = [...state.enemies, ...entrants];
    if (arrival.length > maxEnemiesOnBoard) return;
    combat.updateState(
      state.copyWith(
        enemies: PackRules.refresh([
          ...state.enemies,
          for (final entrant in entrants)
            combat.rollIntent(entrant, board: arrival),
        ]),
        divided: [...state.divided, ...bearers],
      ),
    );
  }

  /// Force la chance des traits à chance de l'ennemi [enemyId] : [chance] non
  /// nulle la pose sur chacun (0 % garde le trait, qui ne se déclenche plus),
  /// sans toucher `pack` ; nulle rend la donnée du registre chargé, de même
  /// id, plus le `pack` qu'un invoqué a reçu de son invocateur (A24). Puis la
  /// meute se recompte. Rien pour un ennemi absent. Avec [chance] non nulle,
  /// rien non plus pour un ennemi sans trait à chance ; avec [chance] nulle,
  /// l'ennemi présent est remis à sa donnée du registre (rien sans registre
  /// chargé ni donnée de même id), trait à chance ou non.
  static void setTraitChance(RefReader read, String enemyId, int? chance) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    final state = combat.currentState;
    final enemy = state.enemies.where((e) => e.id == enemyId).firstOrNull;
    if (enemy == null) return;
    final EnemyData? data;
    if (chance != null) {
      if (enemy.data.traits.whereType<ChanceTrait>().isEmpty) return;
      data = enemy.data.withTraits([
        for (final trait in enemy.data.traits)
          trait is ChanceTrait ? trait.withChance(chance) : trait,
      ]);
    } else {
      final received =
          enemy.summonerId == null ? null : PackRules.packOf(enemy.data);
      final registered = read(gameDataLoaderProvider).valueOrNull?.enemies
          .where((e) => e.id == enemy.data.id)
          .firstOrNull;
      data = registered == null || received == null
          ? registered
          : registered.withTraits([...registered.traits, received]);
    }
    if (data == null) return;
    combat.updateState(
      state.copyWith(
        enemies: PackRules.refresh([
          for (final e in state.enemies)
            e.id == enemyId ? e.copyWith(data: data) : e,
        ]),
      ),
    );
  }

  /// Pose un point de la charge [chargeId] par `ChargeRules.pose` : plafond,
  /// refus sur un porteur rompu, rupture au seuil. Sans bonus de Puissance.
  /// [enemyId] nul : le heros ; un id absent du catalogue, ou un ennemi
  /// absent du combat : rien.
  static void poseCharge(RefReader read, String chargeId, {String? enemyId}) {
    if (!_allowed(read)) return;
    final charge = read(chargeCatalogProvider)[chargeId];
    if (charge == null) return;
    if (enemyId == null) {
      read(runProvider.notifier).updateHeroStats(
        (s) => ChargeRules.pose(s, charge, 1, ChargeBearer.hero),
      );
      return;
    }
    final combat = read(combatProvider.notifier);
    final enemy = combat.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (enemy == null) return;
    combat.updateEnemyStats(
      enemyId,
      ChargeRules.pose(enemy.stats, charge, 1, ChargeRules.bearerOf(enemy)),
    );
  }

  /// Les bonus que le menu pose, dans l'ordre de ses boutons : ceux que
  /// `EffectResolver.createStatus` sait creer avec le type `buff`.
  static const List<String> buffIds = [
    'might',
    'might_regen',
    'armor_regen',
    'hp_regen',
    'mana_regen',
  ];

  /// Le bonus [statusId] tel que le menu le pose : valeur 1, trois tours,
  /// cree par `EffectResolver.createStatus` ; nul hors de [buffIds].
  static StatusEffect? buffOf(String statusId) {
    if (!buffIds.contains(statusId)) return null;
    final status = EffectResolver.createStatus(statusId, 1, 3);
    return status?.type == StatusType.buff ? status : null;
  }

  /// Ajoute un point du bonus [statusId], qui s'additionne a celui deja pose.
  /// [enemyId] nul : le heros ; un bonus hors de [buffIds], ou un ennemi
  /// absent du combat : rien.
  static void poseBuff(RefReader read, String statusId, {String? enemyId}) {
    if (!_allowed(read)) return;
    final buff = buffOf(statusId);
    if (buff == null) return;
    if (enemyId == null) {
      read(runProvider.notifier).updateHeroStats((s) => s.addStatus(buff));
      return;
    }
    final combat = read(combatProvider.notifier);
    final enemy = combat.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (enemy == null) return;
    combat.updateEnemyStats(enemyId, enemy.stats.addStatus(buff));
  }

  /// Le montant de la marque que le menu pose.
  static const int markValue = 20;

  /// Les tours du porteur au bout desquels elle frappe.
  static const int markTurns = 2;

  /// Pose une marque de [markValue] a [markTurns] tours, par
  /// `EffectResolver.createStatus` : une entree par appel, deux marques ne
  /// fusionnent jamais. [enemyId] nul : le heros ; un ennemi absent du combat :
  /// rien.
  static void poseMark(RefReader read, {String? enemyId}) {
    if (!_allowed(read)) return;
    final mark = EffectResolver.createStatus('mark', markValue, markTurns);
    if (mark == null) return;
    if (enemyId == null) {
      read(runProvider.notifier).updateHeroStats((s) => s.addStatus(mark));
      return;
    }
    final combat = read(combatProvider.notifier);
    final enemy = combat.currentState.enemies
        .where((e) => e.id == enemyId)
        .firstOrNull;
    if (enemy == null) return;
    combat.updateEnemyStats(enemyId, enemy.stats.addStatus(mark));
  }

  /// Retire tous les bonus du heros et de chaque ennemi, quelle que soit leur
  /// source ; les alterations et les charges restent.
  static void clearBuffs(RefReader read) {
    if (!_allowed(read)) return;
    EntityStats cleared(EntityStats s) => s.copyWith(
      statuses: [
        for (final status in s.statuses)
          if (status.type != StatusType.buff) status,
      ],
    );
    read(runProvider.notifier).updateHeroStats(cleared);
    final combat = read(combatProvider.notifier);
    for (final enemy in List.of(combat.currentState.enemies)) {
      combat.updateEnemyStats(enemy.id, cleared(enemy.stats));
    }
  }

  /// Vide les charges du heros et de chaque ennemi : les entrees des ids du
  /// catalogue et les pistes. Les autres statuts, Poison compris, restent.
  static void clearCharges(RefReader read) {
    if (!_allowed(read)) return;
    final ids = read(chargeCatalogProvider).ids;
    EntityStats cleared(EntityStats s) => s.copyWith(
      statuses: [
        for (final status in s.statuses)
          if (!ids.contains(status.id)) status,
      ],
      charges: const {},
    );
    read(runProvider.notifier).updateHeroStats(cleared);
    final combat = read(combatProvider.notifier);
    for (final enemy in List.of(combat.currentState.enemies)) {
      combat.updateEnemyStats(enemy.id, cleared(enemy.stats));
    }
  }

  /// Raccourci de debug : ne force que la phase joueur. Elle ne joue ni la
  /// chaine du Feu ni les fermetures de phase des charges — une charge
  /// rompue le reste (decision du plan P-53). Il saute aussi le
  /// vieillissement de fin de tour du heros (B167) et la retombee de
  /// l'armure ennemie (B168), qui vivent dans `startEnemyTurn`. Il ne frappe
  /// pas les marques dues (A14) : appele pendant la pause entre deux marques,
  /// il ferme la phase et les suivantes attendent la fin du tour d'apres. La
  /// phase quittee, ses acteurs s'oublient ; sa fermeture reste ecrite, jusqu'au
  /// tirage que la scene joue encore : clique pendant l'attente qui la suit, il
  /// ferait sinon frapper deux fois le Feu et le Poison du heros.
  static void skipEnemyPhase(RefReader read) {
    if (!_allowed(read)) return;
    final combat = read(combatProvider.notifier);
    combat.updateState(
      combat.currentState.copyWith(
        turnPhase: TurnPhase.player,
        clearPhaseActorIds: true,
      ),
    );
  }
}
