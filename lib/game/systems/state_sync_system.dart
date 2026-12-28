import 'dart:ui' show Size;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flame/components.dart';
import '../heros_draft_game.dart';
import 'arc_layout.dart';
import 'champion_reveal.dart';
import 'contract_rules.dart';
import 'intent_texts.dart';
import 'fault_rules.dart';
import 'parts_rules.dart';
import 'pit_rules.dart';
import 'sprite_metrics.dart';
import '../controllers/run_controller.dart';
import '../controllers/deck_controller.dart';
import '../../models/combat_state.dart';
import '../../models/enemy_instance.dart';
import '../../models/entity_stats.dart';
import '../../models/fallen_enemy.dart';
import '../../models/fire_wave_report.dart';
import '../components/entities/bone_card.dart';
import '../components/entities/boss_card.dart';
import '../components/entities/hero_card.dart';
import '../components/entities/enemy_card.dart';
import '../components/entities/part_card.dart';
import '../components/entities/parted_body.dart';
import '../components/card_component.dart';
import '../components/contract_card.dart';
import '../components/visual_effects/board_shout.dart';

class StateSyncSystem extends Component with HasGameReference<HerosDraftGame> {
  RunState? currentState;
  RunState? nextState;
  DeckState? nextDeckState;
  CombatState? currentCombatState;
  CombatState? nextCombatState;

  /// Le dernier deck montré, où la fosse cherche une carte qu'elle rend.
  DeckState? _deck;

  /// Le dernier compte rendu de vague du Feu montré : chaque vague en écrit un
  /// neuf, que l'état garde tel quel jusqu'à la suivante.
  FireWaveReport? _lastFireWaveReport;

  /// Les ennemis hors du plateau tels que le dernier cri de rage les a lus.
  List<DividedEnemy> _enraged = const [];

  /// La dernière fermeture de phase montrée sur le héros : elle ne teinte que
  /// les dégâts de son écriture.
  PhaseClosing? _lastPhaseClosing;

  @override
  void update(double dt) {
    super.update(dt);
    if (nextState != null && game.hasLayout) {
      _applyState(nextState!);
      nextState = null;
    }
    // Pendant une scène de la finale, la main attend (biomes, vague 6, W34).
    if (nextDeckState != null && game.hasLayout && !game.isStaged) {
      _applyDeckState(nextDeckState!);
      nextDeckState = null;
    }
    if (nextCombatState != null && game.hasLayout) {
      _applyCombatState(nextCombatState!);
      nextCombatState = null;
    }
  }

  void _applyState(RunState state) {
    currentState = state;
    final closing = (nextCombatState ?? currentCombatState)?.phaseClosing;
    final fresh = identical(closing, _lastPhaseClosing) ? null : closing;
    _lastPhaseClosing = closing;

    if (game.heroCard == null) {
      // Pas de repli : un héros introuvable est un bug de données, pas un cas
      // à masquer. `test/unit/referential_integrity_test.dart` garde l'intégrité
      // des données ; un `heroClassId` inconnu reste un bug de sauvegarde.
      final heroData = game.availableHeroes.firstWhere(
        (h) => h.id == state.heroClassId,
      );

      game.heroCard = HeroCard(
        state.heroStats,
        hero: heroData,
        metrics: game.metricsOf(heroData.combatSprite),
      );
      game.heroCard!.position = game.heroFeet;
      game.add(game.heroCard!);
    } else {
      game.heroCard!.updateStats(
        state.heroStats,
        poisonDamage: fresh?.poisoned ?? false,
        debt: fresh?.debt ?? 0,
      );
    }

    for (var card in game.handCards) {
      card.refreshVisuals();
    }
    game.gravePit.refreshCards();

    // La run morte ferme toute fiche, celle du héros comprise (§5.10).
    if (state.isDead) game.closeInspection();
    game.refreshMedallions();
  }

  /// Une carte déterrée est dans la main de [deck] avant que l'écran ne montre
  /// le coup qui la rend : elle n'y entre qu'en quittant son trou
  /// ([enterHandFromPit]).
  void _applyDeckState(DeckState deck) {
    _deck = deck;
    final newHandIds = deck.hand.map((c) => c.uniqueId).toSet();
    final cardsToRemove = game.handCards
        .where((c) =>
            c is! ContractCard && !newHandIds.contains(c.card.uniqueId))
        .toList();

    for (var c in cardsToRemove) {
      c.removeFromParent();
      game.handCards.remove(c);
    }

    final currentHandIds = game.handCards.map((c) => c.card.uniqueId).toSet();
    final cardsToAdd = deck.hand
        .where((c) =>
            !currentHandIds.contains(c.uniqueId) &&
            !game.gravePit.holds(c.uniqueId))
        .toList();

    for (var c in cardsToAdd) {
      final cardComp = CardComponent(c);
      cardComp.isEnteringHand = true;
      cardComp.position = Vector2(40, game.size.y - 40);
      cardComp.scale = Vector2.zero();
      game
        ..takeInHand(cardComp)
        ..add(cardComp);
    }

    if (cardsToRemove.isNotEmpty || cardsToAdd.isNotEmpty) {
      game.layoutHand();
    }
  }

  /// La carte [cardId] quitte la fosse, en [position] et à l'échelle [scale] :
  /// elle entre en main de là (biomes, vague 2, C46) ; faux si la main ne l'a
  /// pas, pleine ou déjà défaussée.
  bool enterHandFromPit(
    String cardId, {
    required Vector2 position,
    required double scale,
  }) {
    final card =
        _deck?.hand.where((card) => card.uniqueId == cardId).firstOrNull;
    if (card == null) return false;
    final entering = CardComponent(card, fromBoard: true)
      ..isEnteringHand = true
      ..position = position
      ..scale = Vector2.all(scale);
    game
      ..takeInHand(entering)
      ..add(entering)
      ..layoutHand();
    entering.animator.riseFromBoard();
    return true;
  }

  /// Le rang du dernier Contrat que chaque porteur a tendu à l'écran.
  final Map<String, int> _lastOffers = {};

  /// Fait entrer en main chaque Contrat que [state] tend et que l'écran n'a pas
  /// encore montré (biomes, vague 4, F16, F27) : il part de son porteur.
  void _showOffers(CombatState state) {
    if (state.isCombatEnded || state.turnPhase != TurnPhase.player) return;
    for (final card in game.enemyCards) {
      final bearer =
          state.enemies.where((enemy) => enemy.id == card.id).firstOrNull;
      if (bearer == null || bearer.ledger.offer == null) continue;
      final rank = bearer.ledger.offered;
      if (rank <= (_lastOffers[bearer.id] ?? 0)) continue;
      _lastOffers[bearer.id] = rank;
      final contract = ContractCard(bearer)
        ..isEnteringHand = true
        ..position = card.bodyCenter
        ..scale = Vector2.zero();
      game
        ..contracts.add(contract)
        ..takeInHand(contract)
        ..add(contract)
        ..layoutHand();
      contract.animator.riseFromBoard();
    }
  }

  /// Vrai pendant la sélection du champion, jusqu'à l'arrêt de la couronne :
  /// aucune marque de soutien ne se montre (A21).
  bool _supportMarksHidden = false;

  /// Cache ou montre les marques des soutiens ; chaque changement les
  /// redessine.
  void hideSupportMarks(bool hidden) {
    if (hidden == _supportMarksHidden) return;
    _supportMarksHidden = hidden;
    refreshSupportMarks();
  }

  /// Pose sur chaque ennemi les marques des soutiens qui le visent (A19),
  /// lues sur l'état que chaque ennemi montre : une cible absente de ce
  /// rendu, ou morte, n'en porte pas. Chaque ennemi l'appelle quand il
  /// applique un état, se charge ou meurt.
  void refreshSupportMarks() {
    final shown = [
      for (final card in game.enemyCards)
        if (!card.isDead) card,
    ];
    final board = [for (final card in shown) card.instance];
    for (final card in shown) {
      card.showSupportMarks(
        _supportMarksHidden
            ? const []
            : IntentPips.supportMarks(card.instance, board),
      );
    }
  }

  void _applyCombatState(CombatState state) {
    game.syncPhase(state.turnPhase);
    final wasEnded = currentCombatState?.isCombatEnded ?? false;

    // Le combat fini pendant la sélection du champion l'arrête : la main
    // revient (B2).
    if (state.isCombatEnded) game.endChampionReveal();

    // 1. Gérer les disparitions (morts)
    final newEnemiesIds = state.enemies.map((e) => e.id).toSet();
    final cardsToRemove = game.enemyCards
        .where((c) => !newEnemiesIds.contains(c.id))
        .toList();

    bool immediateRemovals = false;
    final fallen = <EnemyCard>[];
    for (var card in cardsToRemove) {
      if (card is BoneCard && _hasRisen(card, state)) {
        // Son porteur se relève : il ne se brise pas, il s'efface.
        card.crumble();
        game.enemyCards.remove(card);
        immediateRemovals = true;
      } else if (_fallsOrBreaks(card, state)) {
        card.isPendingDeath = true;
        fallen.add(card);
      } else if (game.isCardAnimating) {
        card.isPendingDeath = true;
        card.holdVisualStats();
      } else {
        card.die();
        game.enemyCards.remove(card);
        immediateRemovals = true;
      }
    }
    // Une carte mourante cesse d'être survolée (A9), même sous un pointeur
    // immobile ; ses languettes ne restent pas déroulées.
    if (cardsToRemove.isNotEmpty) game.refreshEntityHover();

    // 2. Gérer les apparitions ou mises à jour. Une vague du Feu neuve : chaque
    //    voisin retient son état jusqu'à l'arrivée de sa boule de feu, et
    //    toute carte nommée par le compte rendu montre des dégâts du Feu.
    bool listChanged = immediateRemovals;

    final report = state.fireWaveReport;
    final freshReport = report != null && !identical(report, _lastFireWaveReport)
        ? report
        : null;
    final fireIds = <String>{};
    if (freshReport != null) {
      for (final resolution in freshReport.resolved) {
        fireIds.add(resolution.bearerId);
        for (final splash in resolution.splashes) {
          fireIds.add(splash.targetId);
          for (final card in game.enemyCards) {
            if (card.id == splash.targetId) card.holdVisualStats();
          }
        }
      }
    }

    // Un ennemi tombe, un os se brise, un membre est tranché : avant que les os
    // n'entrent, et à l'impact de la carte ou de la boule de feu qui le frappe.
    for (final card in fallen) {
      card.showLastBlow(fireDamage: fireIds.contains(card.id));
    }
    if (_showFalls(state)) listChanged = true;

    for (final enemyInstance in state.enemies) {
      game.enemyCards
          .where((c) => c.id == enemyInstance.id)
          .firstOrNull
          ?.updateStats(
            enemyInstance,
            fireDamage: fireIds.contains(enemyInstance.id),
          );
    }
    final born = _showNewcomers(state);
    if (born.isNotEmpty) listChanged = true;
    final champion = born.where((c) => c.instance.isChampion).firstOrNull;

    // 2 bis. L'arc suit l'ordre de l'état.
    if (_followStateOrder(state)) listChanged = true;

    // 2 ter. Le champion naît avec l'élite : la sélection part de là (B12,
    //        B16), avant que l'arc ne place les entrants.
    if (champion != null &&
        !state.isCombatEnded &&
        ChampionReveal.applies(state)) {
      game.beginChampionReveal(champion);
    }

    // 3. Repositionner si la liste a changé
    if (listChanged) {
      game.repositionEnemies();
      game.onEnemiesSpawned?.call();
    }

    // 4. Montrer la vague du Feu : les porteurs ont montré leurs dégâts, les
    //    voisins attendent leur boule de feu.
    if (freshReport != null) {
      game.combatVisualSystem?.playFireWave(freshReport);
    }
    _lastFireWaveReport = report;

    // 5. Synchroniser la sélection visuelle
    game.selectedEnemy = null;
    for (var card in game.enemyCards) {
      final isSelected = card.id == state.selectedEnemyId;
      card.setSelection(isSelected);
      if (isSelected) {
        game.selectedEnemy = card;
      }
    }

    _showCries(state);
    currentCombatState = state;
    _showHourglasses(state);
    showRages();
    showPit();
    _showOffers(state);
    game.closeInspectionIfStale(state);
    game.refreshMedallions();
    // Le combat fini, le joueur ne peut plus agir : la main se range.
    if (state.isCombatEnded && !wasEnded) game.layoutHand();
  }

  static bool _hasRisen(BoneCard bone, CombatState state) =>
      state.enemies.any((e) => e.id == bone.ownerId && e.hasRisen);

  /// Vrai si [card], que [state] n'a plus, est un ennemi tombé en pièces, un os
  /// brisé ou un membre tranché : au dernier, son porteur n'attend plus hors du
  /// plateau, il est vaincu.
  static bool _fallsOrBreaks(EnemyCard card, CombatState state) {
    if (card is! BoneCard && card is! PartCard) {
      return state.fallen.any((fallen) => fallen.enemy.id == card.id);
    }
    final owner = state.dividedOf(card.id);
    return owner == null
        ? _defeatedOwnerOf(card, state) != null
        : owner.brokenIds.contains(card.id);
  }

  static EnemyInstance? _defeatedOwnerOf(EnemyCard part, CombatState state) =>
      state.defeatedEnemies
          .where((e) => e.id == part.instance.summonerId)
          .firstOrNull;

  /// Montre les chutes, les os brisés et les membres tranchés de [state] dont
  /// le dernier coup s'est vu (biomes, vague 2, C32, C46 ; vague 4, F23) : le
  /// geste, puis le cri, celui de la défaite au dernier os (C47) ; celui de la
  /// rage est à [showRages]. Vrai si une carte a quitté le plateau.
  bool _showFalls(CombatState state) {
    final shown = {for (final enemy in state.enemies) enemy.id};
    final leaving = [
      for (final card in game.enemyCards)
        if (!shown.contains(card.id) &&
            !card.awaitsImpact &&
            _fallsOrBreaks(card, state))
          card,
    ];
    final cries = <String>{};
    for (final card in leaving) {
      game.enemyCards.remove(card);
      if (card is PartCard) {
        card.die();
        continue;
      }
      if (card is! BoneCard) {
        card.fall();
        continue;
      }
      card.shatter();
      game.brokenBones.add(card);
      final locale = card.activeLocale;
      cries.add(
        _defeatedOwnerOf(card, state)?.data.collapse?.defeatOf(locale) ??
            card.piece.brokenOf(locale),
      );
    }
    _shout(cries);
    return leaving.isNotEmpty;
  }

  /// Le sablier de chaque ennemi tombé (C33), sur son os du milieu, sinon sur
  /// le premier encore debout.
  void _showHourglasses(CombatState state) {
    for (final fallen in state.fallen) {
      final bones = [
        for (final bone in game.enemyCards.whereType<BoneCard>())
          if (bone.ownerId == fallen.enemy.id) bone,
      ];
      final bearer =
          bones.where((bone) => bone.rank == bone.count ~/ 2).firstOrNull ??
              bones.firstOrNull;
      for (final bone in bones) {
        bone.turnsLeft =
            bone == bearer ? fallen.turnsLeftOn(state.turnCount) : null;
      }
    }
  }

  /// Montre la fosse de l'état avec son porteur (biomes, vague 2, C30) : tant
  /// qu'il retient le sien, celui qui la montre ou celui qui la prend, elle
  /// attend le même impact. À appeler dès qu'un ennemi vient de montrer un état
  /// retenu.
  void showPit() {
    final state = currentCombatState;
    if (state == null) return;
    final pit = game.gravePit;
    final bearers = {pit.bearerId, PitRules.bearerOf(state.enemies)?.id};
    final cards = [
      for (final card in game.enemyCards)
        if (bearers.contains(card.id)) card,
    ];
    if (cards.any((card) => card.awaitsImpact)) return;
    final said = [for (final card in cards) pit.burialOf(card.id)];
    pit.show(state);
    for (final (i, card) in cards.indexed) {
      if (pit.burialOf(card.id) != said[i]) card.refreshIntent();
    }
  }

  /// Fait naître la carte de chaque ennemi de [state] qui n'en a pas encore et
  /// rend les nées ; l'entrant d'un passage de phase attend que l'ennemi qui
  /// l'a fait entrer ait montré le sien ([showEntrants]). Pendant une scène de la
  /// finale, le boss paraît seul (vague 6, W34).
  List<EnemyCard> _showNewcomers(CombatState state) {
    final cards = {for (final card in game.enemyCards) card.id: card};
    final born = <EnemyCard>[];
    for (final enemy in state.enemies) {
      if (cards.containsKey(enemy.id)) continue;
      if (game.isStaged && !enemy.isBoss) continue;
      if (cards[enemy.summonerId]?.awaitsImpact ?? false) continue;
      final card = (_boneFor(enemy, state) ??
          _partFor(enemy, state) ??
          _cardFor(enemy))
        ..isRising = enemy.hasRisen;
      if (enemy.hasRisen) _clearBrokenBones(enemy.id);
      game.enemyCards.add(card);
      game.add(card);
      born.add(card);
    }
    return born..addAll(_showBonesBrokenUnseen(state));
  }

  /// Les os brisés avant que leur porteur n'ait montré sa chute, rendus : une
  /// seconde carte les a frappés pendant que celle de la chute volait encore.
  /// Ils tombent avec les autres, hors des cibles, et se brisent dès que tous
  /// sont au sol.
  List<BoneCard> _showBonesBrokenUnseen(CombatState state) {
    final shown = {
      for (final card in game.enemyCards) card.id,
      for (final bone in game.brokenBones) bone.id,
    };
    final born = <BoneCard>[];
    for (final fallen in state.fallen) {
      if (shown.contains(fallen.enemy.id)) continue;
      for (final id in fallen.brokenIds) {
        if (shown.contains(id)) continue;
        final species =
            fallen.enemy.data.entrants[fallen.pieces[id]!.enemyId]!;
        born.add(
          _boneOf(
            EnemyInstance(
              id: id,
              data: species,
              stats: EntityStats(
                maxPv: species.maxHp,
                currentPv: 0,
                armure: 0,
                might: 0,
              ),
              summonerId: fallen.enemy.id,
            ),
            fallen,
          )..isPendingDeath = true,
        );
      }
    }
    if (born.isEmpty) return born;
    game
      ..brokenBones.addAll(born)
      ..addAll(born)
      ..add(
        TimerComponent(
          period: BoneCard.landingSeconds(born.first.count),
          removeOnFinish: true,
          onTick: () => _breakUnseen(born),
        ),
      );
    return born;
  }

  /// Brise [bones], tombés à l'instant : ceux que leur porteur, déjà relevé, a
  /// repris sont partis ; s'il est vaincu, son cri a remplacé les leurs.
  void _breakUnseen(List<BoneCard> bones) {
    final cries = <String>{};
    for (final bone in bones) {
      if (!game.brokenBones.contains(bone)) continue;
      bone.shatter();
      if (currentCombatState?.fallenOf(bone.id) != null) {
        cries.add(bone.piece.brokenOf(bone.activeLocale));
      }
    }
    _shout(cries);
  }

  /// Crie la rage des membres qui restent (biomes, vague 4, F8), et la Puissance
  /// qu'ils y gagnent, une fois les perdus partis du plateau : tant que la carte
  /// d'un seul attend l'impact, le cri l'attend aussi, et les pertes s'y
  /// ajoutent.
  void showRages() {
    final divided = currentCombatState?.divided ?? const <DividedEnemy>[];
    final rages = PartsRules.rages(_enraged, divided);
    if (rages.any((rage) => game.enemyCards
        .any((card) => rage.bearer.brokenIds.contains(card.id)))) {
      return;
    }
    _enraged = divided;
    final hero = game.heroCard;
    if (hero == null) return;
    // Une tête peut tomber à l'ouverture du tour ennemi, sous le bandeau.
    _shout(
      {
        for (final (:bearer, :might) in rages)
          PartsRules.shoutOf(
            bearer.enemy.data.parts!,
            might,
            hero.l10n,
            hero.activeLocale,
          ),
      },
      clearsBanner: true,
    );
  }

  /// Crie ce que [state] a de plus que le dernier état montré : les innocences
  /// prononcées (biomes, vague 4, F14) et les Contrats que leur porteur a signés
  /// à la place du héros (F19).
  void _showCries(CombatState state) {
    final hero = game.heroCard;
    if (hero == null) return;
    final before = currentCombatState?.enemies ?? const <EnemyInstance>[];
    final locale = hero.activeLocale;
    _shout({
      ...FaultRules.cries(before, state.enemies, locale),
      ...ContractRules.cries(before, state.enemies, locale),
    });
  }

  void _shout(Set<String> cries, {bool clearsBanner = false}) {
    if (cries.isEmpty) return;
    game.add(
      BoardShout(
        cries.join(' '),
        top: BoardShout.bossTop,
        clearsBanner: clearsBanner,
      ),
    );
  }

  void _clearBrokenBones(String ownerId) {
    for (final bone in game.brokenBones) {
      if (bone.ownerId == ownerId) bone.crumble();
    }
    game.brokenBones.removeWhere((bone) => bone.ownerId == ownerId);
  }

  /// La carte de [enemy] s'il est un os d'un ennemi tombé (C32), sinon nulle.
  BoneCard? _boneFor(EnemyInstance enemy, CombatState state) {
    final fallen = state.fallenOf(enemy.id);
    return fallen == null ? null : _boneOf(enemy, fallen);
  }

  /// Les métriques de la créature que [enemy] montre en naissant : celle de sa
  /// phase (A12), à l'allure que voit la classe du héros.
  SpriteMetrics _metricsOf(EnemyInstance enemy) => game.metricsOf(
        enemy.data
            .spriteAt(enemy.phaseIndex, heroClass: game.heroClass)
            .spritePath,
      );

  BoneCard _boneOf(EnemyInstance bone, FallenEnemy fallen) => BoneCard(
        instance: bone,
        metrics: _metricsOf(bone),
        onTapEnemy: game.handlePlayerTargeting,
        piece: fallen.pieces[bone.id]!,
        rank: fallen.pieces.keys.toList().indexOf(bone.id),
        count: fallen.pieces.length,
      );

  /// La carte de [enemy] s'il est un membre d'un ennemi fait de parties
  /// (biomes, vague 4, F23), sinon nulle ; le premier fait naître leur corps.
  PartCard? _partFor(EnemyInstance enemy, CombatState state) {
    final bearer = state.dividedOf(enemy.id);
    if (bearer is! PartedEnemy) return null;
    final body = game.partedBodies.putIfAbsent(bearer.enemy.id, () {
      final body = PartedBody(
        instance: bearer.enemy,
        metrics: _metricsOf(bearer.enemy),
      );
      game.add(body);
      return body;
    });
    return body.adopt(
      PartCard(
        instance: enemy,
        metrics: _metricsOf(enemy),
        onTapEnemy: game.handlePlayerTargeting,
        body: body,
      ),
    );
  }

  /// La carte de [enemy] : un boss n'a pas de tier ; tout autre porte la marque
  /// de son tier, monté de ceux qu'il a gravis (biomes, M33, M35), et une marque
  /// absente est un bug de données.
  EnemyCard _cardFor(EnemyInstance enemy) {
    if (enemy.data.boss != null) {
      return BossCard(
        instance: enemy,
        metrics: _metricsOf(enemy),
        onTapEnemy: game.handlePlayerTargeting,
      );
    }
    final tier = enemy.data.tier;
    final climbed = enemy.promotion.tiers;
    final markPath = game.tierMarks.shownFor(tier, climbed: climbed);
    if (markPath == null) {
      throw StateError(
        "L'ennemi ${enemy.id} est du tier $tier, monte de $climbed, "
        "dont aucune marque n'est declaree",
      );
    }
    final mark = game.images.fromCache(markPath);
    return EnemyCard(
      instance: enemy,
      metrics: _metricsOf(enemy),
      markPath: markPath,
      markPixels: Size(mark.width.toDouble(), mark.height.toDouble()),
      onTapEnemy: game.handlePlayerTargeting,
    );
  }

  /// Range les cartes dans l'ordre de [state] : un invoqué apparaît à sa place
  /// (B18, B182), les voisins glissent (B174) ; vrai si l'ordre a changé. Un
  /// entrant qui attend l'impact n'a pas encore de rang.
  bool _followStateOrder(CombatState state) {
    final current = [for (final c in game.enemyCards) c.id];
    final wanted = arcOrder(
      current,
      [
        for (final e in state.enemies)
          if (current.contains(e.id)) e.id,
      ],
      {
        for (final c in game.enemyCards)
          if (c.isPendingDeath) c.id,
      },
    );
    if (listEquals(wanted, current)) return false;
    final rank = {for (var i = 0; i < wanted.length; i++) wanted[i]: i};
    game.enemyCards.sort((a, b) => rank[a.id]!.compareTo(rank[b.id]!));
    return true;
  }

  /// Montre les chutes et les entrants qui attendaient l'impact (bestiaire,
  /// vague 10, A19 ; biomes, vague 2, C32) : à appeler dès qu'un ennemi
  /// vient de montrer son état retenu, pour que l'entrée se voie avec le cri de
  /// la phase. Sans rien en attente, ne fait rien.
  void showEntrants() {
    final state = currentCombatState;
    if (state == null) return;
    final fell = _showFalls(state);
    if (fell) showRages();
    if (_showNewcomers(state).isEmpty && !fell) return;
    _followStateOrder(state);
    game.repositionEnemies();
    _showHourglasses(state);
    _showOffers(state);
    game.onEnemiesSpawned?.call();
  }
}
