import 'package:flame/game.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../game/components/visual_effects/finale_view.dart';
import '../../game/heros_draft_game.dart';
import '../../game/controllers/champion_reveal_guard_controller.dart';
import '../../game/controllers/debug_run_controller.dart';
import '../../game/controllers/final_boss_memory_controller.dart';
import '../../game/controllers/flash_setting_controller.dart';
import '../../game/controllers/run_controller.dart';
import '../../game/controllers/run_location_providers.dart';
import '../../game/controllers/deck_controller.dart';
import '../../game/controllers/combat_controller.dart';
import '../../game/controllers/reward_controller.dart';
import '../../game/systems/crossing_rules.dart';
import '../../game/systems/finale_script.dart';
import '../../game/systems/hud_layout.dart';
import '../../game/systems/mana_reserve.dart';
import '../../game/systems/pit_rules.dart';
import '../../game/systems/player_agency.dart';
import '../../game/systems/score_rules.dart';
import '../../game/systems/theft_rules.dart';
import '../../game/systems/victory_hold.dart';
import '../../models/combat_state.dart';
import '../../models/data/enemy_data.dart';
import '../../models/data/enemy_dialogues.dart';
import '../../models/data/location_data.dart';
import '../../models/map_node.dart';
import '../../models/seduced_play.dart';
import '../../models/signature_instance.dart';
import '../../game/services/debug_actions.dart';
import '../../game/services/effect_resolver.dart';
import 'boss_card_draft_screen.dart';
import 'scores_screen.dart';
import '../../services/game_data_service.dart';
import '../../services/audio/audio_providers.dart';
import '../../services/audio/game_moment.dart';
import '../../services/audio/music_scene.dart';
import '../../models/data/relic_data.dart';
import '../../models/data/card_data.dart';
import '../widgets/class_identity.dart';
import '../widgets/effect_style.dart';
import '../widgets/debug/debug_drawer.dart';
import '../widgets/hud/dialogs/pause_dialog.dart';
import '../widgets/hud/death_overlay.dart';
import '../widgets/hud/combat_hud.dart';
import '../widgets/hud/combat_phase_banner.dart';
import '../widgets/hud/combat_tooltip_overlay.dart';
import '../widgets/hud/enemy_sheet_panel.dart';
import '../widgets/hud/hero_sheet_panel.dart';
import '../widgets/hud/intent_tooltip.dart';
import '../widgets/hud/signature_detail.dart';
import '../widgets/notification_overlay.dart';
import '../widgets/portal/portal_scene.dart';
import '../widgets/relic_carousel/relic_carousel_screen.dart';
import '../widgets/speech/speech_overlay.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late HerosDraftGame _game;
  final bool _showDraft = false;
  String? _phaseBannerText;
  bool _showPhaseBanner = false;

  String? _tooltipTitle;
  String? _tooltipDescription;
  CardType _tooltipCardType = CardType.skill;
  CardTooltipAnchor _tooltipAnchor = (onLeft: true, medallionEdge: 0);
  bool _showTooltip = false;

  Color _getTooltipBorderColor() {
    switch (_tooltipCardType) {
      case CardType.attack:
        return Colors.redAccent;
      case CardType.skill:
        return Colors.blueAccent;
      case CardType.power:
        return Colors.amber;
      case CardType.status:
        return Colors.blueGrey;
    }
  }
  bool _showManaWarning = false;
  bool _showRemainingManaWarning = false;
  bool _isVictoryHandled = false;

  /// La signature à cible unique qui attend un ennemi, s'il y en a une.
  SignatureInstance? _armedSignature;

  /// Le reflet de la fiche ouverte (A12) : il ne sert qu'à poser le cadre,
  /// aucune décision ne le lit.
  EntityInspection? _inspection;

  /// L'infobulle d'une intention à montrer, ou nulle (A10).
  IntentTooltipRequest? _intentTooltip;

  /// Le détail d'une signature à poser à côté de son médaillon, ou nul.
  SignatureDetailRequest? _signatureDetail;

  /// Le boss de la finale, une fois son combat ouvert.
  EnemyData? _finalBoss;

  /// Ce qu'il est en train de dire ; nul quand il se tait.
  SpeechOverlay? _speech;

  /// S'achève quand ses mots ont quitté l'écran.
  Future<void> _wordsGone = Future.value();

  /// Les deux scènes de son combat (biomes, vague 6, W34).
  late final FinaleScript _finale = FinaleScript(
    boardReady: () => _game.finale.bossReady(),
    speak: _speak,
    transform: () => _game.finale.transform(),
    handOver: () {
      setState(() => _game.isStaged = false);
      _game.finale.takeStance();
    },
    bossDown: () => _game.finale.boardCleared(),
    depart: () => Future.wait([_game.finale.depart(), _wordsGone]),
    openScores: () => Navigator.of(context)
        .pushReplacement(ScoresScreen.route(ref.read(runProvider))),
    isOnScreen: _isOnScreen,
  );

  bool _isOnScreen() =>
      mounted && (ModalRoute.of(context)?.isActive ?? true);

  /// L'attente de la récompense derrière la fin d'un ennemi à `collapse` (C47)
  /// ou à `parts` (biomes, vague 4), ou derrière un décor qui se ferme (vague 6).
  late final VictoryHold _victoryHold = VictoryHold(
    isCardInFlight: () => _game.isCardAnimating,
    isOnScreen: _isOnScreen,
    onOpen: _handleCombatVictory,
  );

  @override
  void dispose() {
    _victoryHold.cancel();
    super.dispose();
  }

  /// Le combat est gagné : la récompense s'ouvre aussitôt, sauf derrière un
  /// ennemi tombé en pièces, dont le cri se lit d'abord (C47), ou fait de
  /// parties, dont la dernière tombe d'abord, ou dans un lieu que sa chute
  /// referme (biomes, vague 6, A17). La run gagnée n'a pas de récompense (W27).
  void _onCombatWon() {
    final run = ref.read(runProvider);
    if (run.isWon) {
      _endWonRun();
      return;
    }
    // Tombé avec le dernier ennemi hors de la finale, le héros a perdu : ni
    // récompense, ni victoire annoncée (biomes, vague 6, W26).
    if (run.isDead) return;
    final hasLongEnd = ref
        .read(combatProvider)
        .defeatedEnemies
        .any((enemy) =>
            enemy.data.collapse != null || enemy.data.parts != null);
    final closesDecor = run.currentNodeType == MapNodeType.boss &&
        ref.read(runProvider.notifier).closesLoop &&
        (_game.location?.animationFor(DecorScreen.combat)?.animation.closing
                .isNotEmpty ??
            false);
    if (closesDecor) {
      _game.finale.boardCleared().then((_) {
        _game.closeDecor();
        _victoryHold.won();
      });
    } else if (hasLongEnd) {
      _victoryHold.won();
    } else {
      _handleCombatVictory();
    }
  }

  /// Le combat du boss de la finale s'ouvre, l'état composé : il se note avant
  /// toute scène (biomes, vague 6, W30). La scène d'ouverture part d'ici ; le
  /// menu de debug peut mener droit à celle de fin.
  void _openFinaleFight() {
    final combat = ref.read(combatProvider);
    if (!ScoreRules.endsRun(combat)) return;
    _finalBoss =
        combat.enemies.where((enemy) => enemy.isBoss).firstOrNull?.data;
    final situation = ref.read(finalBossMemoryProvider.notifier).enterFight();
    if (situation == DialogueSituation.defeated) {
      unawaited(_game.finale.bossReady().then((_) {
        if (_isOnScreen()) DebugActions.winCombat(ref.read);
      }));
      return;
    }
    setState(() => _game.isStaged = true);
    unawaited(_finale.open(situation));
  }

  /// La run est gagnée : ce qui s'est ouvert au-dessus du combat se ferme, le
  /// boss tombe, parle et s'en va ; puis le livre des scores prend la place du
  /// combat.
  void _endWonRun() {
    final combatRoute = ModalRoute.of(context);
    Navigator.of(context)
        .popUntil((route) => route == combatRoute || route.isFirst);
    if (_armedSignature != null) _disarmSignature();
    setState(() {
      _showTooltip = false;
      _game.isStaged = true;
    });
    unawaited(_finale.end());
  }

  /// Le boss de la finale dit ses phrases de [situation] ; le futur s'achève la
  /// vue revenue à sa place, ou, vaincu, au milieu de son dernier mot. Sans
  /// phrase, tout de suite.
  Future<void> _speak(DialogueSituation situation) {
    final lines = _finalBoss?.dialogues?.linesOf(situation) ?? const [];
    if (lines.isEmpty) return Future.value();
    final locale = Localizations.localeOf(context).languageCode;
    final heroClass = ref.read(runProvider).heroClassId;
    final isFarewell = situation == DialogueSituation.defeated;
    final shot = isFarewell ? SpeechShot.kneeling : SpeechShot.seated;
    final said = Completer<void>();
    final gone = Completer<void>();
    late final Future<void> withdrawn;
    _wordsGone = gone.future;
    _game.finale.approach(shot);
    setState(() {
      _speech = SpeechOverlay(
        lines: [
          for (final line in lines) line.textOf(locale, heroClass: heroClass),
        ],
        top: shot.wordsTop,
        isFarewell: isFarewell,
        onSaid: () {
          withdrawn = _game.finale.withdraw();
          said.complete();
        },
        onGone: () {
          setState(() => _speech = null);
          gone.complete();
        },
      );
    });
    return isFarewell
        ? said.future
        : gone.future.then((_) => withdrawn);
  }

  void _handleCombatVictory() {
    if (_isVictoryHandled) return;
    _isVictoryHandled = true;

    final runState = ref.read(runProvider);
    final gameData = ref.read(gameDataLoaderProvider).requireValue;
    final currentNode = runState.mapNodes.firstWhere(
      (n) => n.id == runState.currentNodeId,
      orElse: () => runState.mapNodes.first,
    );

    ref.read(rewardProvider.notifier).handleVictory(
      defeatedEnemies: ref.read(combatProvider).defeatedEnemies,
      currentNode: currentNode,
      allRelics: gameData.relics,
      allCards: gameData.cards,
      luck: runState.heroStats.luck,
      act: runState.act,
    );

    _presentNextReward();
  }

  void _presentNextReward() {
    if (!mounted) return;
    final rewardState = ref.read(rewardProvider);

    // 1. Present Relic if any and not processed yet
    if (rewardState.rolledRelic != null &&
        !rewardState.isRelicCollected &&
        !rewardState.isRelicSkipped) {
      _showRelicCarouselDialog(rewardState.rolledRelic!);
      return;
    }

    // 2. Present Cards if any and not processed yet
    if (rewardState.rolledCards.isNotEmpty && !rewardState.isCardsProcessed) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const BossCardDraftScreen(),
        ),
      ).then((_) {
        if (mounted) {
          _presentNextReward();
        }
      });
      return;
    }

    // 3. Process Gold and XP
    if (!rewardState.isGoldXpCollected) {
      final leveledUp = ref.read(rewardProvider.notifier).collectGoldAndXp();
      final locale = Localizations.localeOf(context).languageCode;
      
      context.showNotification(
        '⚔️ ${locale == 'fr' ? 'VICTOIRE ! +${rewardState.goldGained} Or et +${rewardState.xpGained} XP gagnés' : 'VICTORY! +${rewardState.goldGained} Gold and +${rewardState.xpGained} XP earned'}',
        type: NotificationType.success,
      );

      // Une notification par carte trouvée, qui la nomme (spec P-43 E3,
      // §4.1, A10) : elle entre au deck sans refus. Tirées par
      // `handleVictory`, elles se lisent sur la copie prise plus haut.
      final l10n = AppLocalizations.of(context)!;
      for (final card in rewardState.foundCards) {
        context.showNotification(
          l10n.rewardCardFound(card.data.getName(locale)),
          type: NotificationType.success,
        );
      }

      // Les runes du boss « XP » (spec P-43 E3, §4.6, A5) : montées par
      // `collectGoldAndXp`, après la copie prise plus haut — l'écran relit
      // l'état. `null` hors d'un boss « XP » ; vide, aucune rune ne pouvait
      // monter.
      final sharpened = ref.read(rewardProvider).sharpenedRunes;
      if (sharpened != null) {
        if (sharpened.isEmpty) {
          context.showNotification(l10n.restCampSharpenNone);
        }
        final deck = ref.read(deckProvider).masterDeck;
        final runes =
            ref.read(gameDataLoaderProvider).requireValue.forgeUpgrades;
        for (final rune in sharpened) {
          final card =
              deck.where((c) => c.uniqueId == rune.cardUniqueId).firstOrNull;
          context.showNotification(
            l10n.restCampSnackbarSharpen(
              runes
                      .where((r) => r.id == rune.runeId)
                      .firstOrNull
                      ?.getName(locale) ??
                  rune.runeId,
              rune.level,
              card?.data.getName(locale) ?? '',
            ),
            type: NotificationType.success,
          );
        }
      }

      if (leveledUp) {
        context.showNotification(
          '🎉 LEVEL UP !',
          type: NotificationType.success,
        );
      }
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          _completeAndExitCombat();
        }
      });
    }
  }

  void _showRelicCarouselDialog(RelicData rolledRelic) {
    final gameData = ref.read(gameDataLoaderProvider).requireValue;
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (dialogContext, _, _) {
        return RelicCarouselScreen(
          relicPool: gameData.relics,
          wonRelic: rolledRelic,
          // Un cran par relique qui defile. Le carrousel anime sur 4 s en
          // `easeOutCubic` : le ralentissement facon machine a sous vient de
          // sa courbe, aucune cadence n'est calculee ici.
          onTick: () =>
              ref.read(audioDirectorProvider).onMoment(GameMoment.carouselTick),
          onLand: () =>
              ref.read(audioDirectorProvider).onMoment(GameMoment.carouselLand),
          onCollect: () {
            ref.read(rewardProvider.notifier).collectRelic();

            final l10n = AppLocalizations.of(context)!;
            final locale = Localizations.localeOf(context).languageCode;
            String rarityStr = '';
            switch (rolledRelic.rarity) {
              case RelicRarity.common:
                rarityStr = l10n.rarityCommon.toUpperCase();
                break;
              case RelicRarity.uncommon:
                rarityStr = l10n.rarityUncommon.toUpperCase();
                break;
              case RelicRarity.rare:
                rarityStr = l10n.rarityRare.toUpperCase();
                break;
              case RelicRarity.epic:
                rarityStr = l10n.rarityEpic.toUpperCase();
                break;
              case RelicRarity.legendary:
                rarityStr = l10n.rarityLegendary.toUpperCase();
                break;
            }

            context.showNotification(
              '👑 ${locale == 'fr' ? 'RELIQUE OBTENUE' : 'RELIC OBTAINED'} : ${rolledRelic.emoji} ${rolledRelic.getName(locale)} ($rarityStr)',
              type: NotificationType.success,
            );

            Navigator.of(dialogContext).pop();
            _presentNextReward();
          },
        );
      },
      transitionBuilder: (ctx, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
    );
  }

  Future<void> _completeAndExitCombat() async {
    final runController = ref.read(runProvider.notifier);
    runController.nextLevel();
    runController.completeCurrentNode();

    // Le choix de fin de boucle prend le relais dans la même arène (biomes,
    // vague 6, W10) : l'écran attend que le portail, monté sous lui à la place
    // de la carte, ait toutes ses images.
    final opensPortal = ref.read(runProvider).awaitsLoopChoice;
    if (opensPortal) {
      ref.listenManual(portalSceneProvider, (_, _) {});
      try {
        await ref.read(portalSceneProvider.future);
      } catch (_) {
        // Sans ses images, le portail offre quand même le choix.
      }
      if (!mounted) return;
    }

    // La victoire peut survenir alors que d'autres routes sont empilées
    // au-dessus du combat : le menu de pause, le menu de debug. Un `pop()` nu
    // fermerait la plus haute d'entre elles au lieu de l'écran de combat — le
    // joueur resterait alors en combat, sur un nœud déjà marqué résolu et un
    // niveau déjà gagné.
    final navigator = Navigator.of(context);
    final combatRoute = ModalRoute.of(context);
    if (combatRoute != null) {
      navigator.popUntil((route) => route == combatRoute);
      // Retiré sans transition : rien ne se voit entre l'arène et le portail.
      if (opensPortal) {
        navigator.removeRoute(combatRoute);
        return;
      }
    }
    navigator.pop();
  }

  void _startPlayerNewTurn() {
    setState(() {
      _showManaWarning = false;
      _showRemainingManaWarning = false;
    });
    _game.currentPhase = TurnPhase.player;
    _game.heroCard?.suppressArmorChangeAnimation = true;
    ref.read(combatProvider.notifier).startPlayerTurn();
  }

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(combatProvider.notifier).startPlayerCombat();

      final runState = ref.read(runProvider);
      final gameData = ref.read(gameDataLoaderProvider).requireValue;
      ref
          .read(combatProvider.notifier)
          .initializeCombat(
            runState.currentLevel,
            runState.currentNodeType,
            gameData.enemies,
            act: runState.act,
            bossId: runState.currentNodeBossId,
            location: ref.read(currentLocationProvider)?.id,
          );
      _openFinaleFight();
    });

    _game = HerosDraftGame(
      audio: ref.read(audioDirectorProvider),
      imagesToPreload:
          ref.read(gameDataLoaderProvider).requireValue.imagesToPreload,
      chargeCatalog: ref.read(chargeCatalogProvider),
      tierMarks: ref.read(gameDataLoaderProvider).requireValue.tierMarks,
      creatureSprites:
          ref.read(gameDataLoaderProvider).requireValue.creatureSprites,
      location: ref.read(currentLocationProvider),
      visitedBiomes: ref.read(runProvider).biomeOrder,
      isCombatEnded: () => ref.read(combatProvider).isCombatEnded,
      flashSetting: () => ref.read(flashSettingProvider),
      onEnemiesDead: _onCombatWon,
      onPhaseChanged: (phase) {
        final l10n = AppLocalizations.of(context)!;
        _triggerPhaseBanner(
          phase == TurnPhase.player ? l10n.playerTurn : l10n.enemyTurn,
        );
      },
      // Différés, comme la fiche plus bas : le survol d'une carte change aussi
      // pendant un `build`.
      onShowTooltip: (title, description, cardType, anchor) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _tooltipTitle = title;
            _tooltipDescription = description;
            _tooltipCardType = cardType;
            _tooltipAnchor = anchor;
            _showTooltip = true;
          });
        });
      },
      onHideTooltip: () {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _showTooltip = false);
        });
      },
      onPlayCard: (card, target) {
        final runController = ref.read(runProvider.notifier);
        final combatController = ref.read(combatProvider.notifier);
        final previousMana = runController.currentState.heroStats.currentMana;

        if (!combatController.canPlay(card, target?.id)) return null;

        if (target != null) {
          combatController.selectEnemy(target.id);
        }

        final seduced = _seducedBy(
          () => combatController.applyPlayerCardPlay(card),
        );
        _playHeroGesture(card.data.type, card.data.effects, seduced);

        _refreshManaWarnings(previousMana);

        return (seduced: seduced);
      },
      onSignContract: (bearerId) {
        final previousMana = ref.read(runProvider).heroStats.currentMana;
        final healed =
            ref.read(combatProvider.notifier).signContract(bearerId);
        if (healed != null) _refreshManaWarnings(previousMana);
        return healed;
      },
      onResolveEnemyIntent: (enemyId) {
        ref
            .read(combatProvider.notifier)
            .resolveEnemyIntent(enemyId);
      },
      onEnemyActions: () => ref.read(combatProvider.notifier).enemyActions(),
      onStrikeNextMark: () =>
          ref.read(combatProvider.notifier).strikeNextMark(),
      onStartEnemyTurn: () =>
          ref.read(combatProvider.notifier).startEnemyTurn(),
      onResolveFireWave: () =>
          ref.read(combatProvider.notifier).resolveNextFireWave(),
      onResolveEnemyStatuses: () =>
          ref.read(combatProvider.notifier).resolveEnemyStatuses(),
      onCloseEnemyPhase: () =>
          ref.read(combatProvider.notifier).closeEnemyPhase(),
      onEndEnemyTurn: () {
        ref.read(combatProvider.notifier).endEnemyTurn();
        _startPlayerNewTurn();
      },
      onSelectEnemy: (enemyId) {
        final armed = _armedSignature;
        if (armed == null || enemyId == null) return;
        // Flame a déjà cessé d'attendre : seul l'écran désarme.
        setState(() => _armedSignature = null);
        _playSignature(armed, enemyId: enemyId);
      },
      onEnemyTargetCancelled: () => setState(() => _armedSignature = null),
      onUpdateEnemyStats: (enemyId, stats) {
        ref.read(combatProvider.notifier).updateEnemyStats(enemyId, stats);
      },
      onEnemiesSpawned: () {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {});
            }
          });
        }
      },
      // Toujours différé, réémission comprise : le rappel peut venir pendant
      // le `build` du `LayoutBuilder` de `GameWidget` (`onGameResize`, puis
      // `update(0)`), où `setState` est interdit.
      onInspectionChanged: (inspection) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _inspection = inspection);
        });
      },
      onIntentTooltip: (request) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _intentTooltip = request);
        });
      },
      encounterRules: ref.read(encounterRulesProvider),
      // La sélection du champion rend la main (B2). Son retrait, l'écran
      // quitté, tombe pendant le démontage de l'arbre, où aucun provider ne
      // s'écrit : la garde tombe après. L'écran démonté, elle peut rester
      // levée : c'est sans effet, seul cet écran la lit, et
      // `initializeCombat` la baisse à chaque ouverture.
      onChampionRevealEnd: () => Future.microtask(() {
        if (mounted) ref.read(championRevealGuardProvider.notifier).lower();
      }),
      onSignatureTap: _onSignatureTap,
      onSignatureDetail: (request) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _signatureDetail = request);
        });
      },
      effectVisuals: (kind) => effectVisualsOf(
        ref.read(gameDataLoaderProvider).requireValue.effectIcons,
        kind,
      ),
      classColor: ClassIdentity.colorOf(
        ref.read(gameDataLoaderProvider).requireValue.heroes.firstWhere(
              (h) => h.id == ref.read(runProvider).heroClassId,
            ),
      ),
      onAnimationStateChanged: () {
        if (!_game.isCardAnimating) _victoryHold.cardLanded();
        if (mounted) {
          setState(() {});
        }
      },
    );
    // Le miroir de la garde part de sa valeur, non de faux : le `ref.listen`
    // de `build` ne rapporte que ses changements.
    _game.revealGuarded = ref.read(championRevealGuardProvider);
  }

  /// Après un coup qui a payé du mana, carte ou signature : l'avertissement
  /// « mana restant » tombe, et « plus de mana » suit le mana qui reste.
  void _refreshManaWarnings(int previousMana) {
    final currentMana = ref.read(runProvider).heroStats.currentMana;

    setState(() {
      _showRemainingManaWarning = false;
    });

    if (currentMana > 0) {
      setState(() {
        _showManaWarning = false;
      });
    } else if (previousMana > 0 && currentMana == 0) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted &&
            ref.read(combatProvider).enemies.isNotEmpty &&
            ref.read(runProvider).heroStats.currentMana == 0) {
          setState(() {
            _showManaWarning = true;
          });
        }
      });
    }
  }

  /// Une signature à cible unique attend qu'on touche un ennemi. Défocaliser
  /// la carte n'annule rien côté Flame ; l'attente commence sans carte
  /// focalisée, qui garderait sinon la priorité sur le toucher.
  void _armSignature(SignatureInstance signature) {
    setState(() => _armedSignature = signature);
    _game.setFocusedCard(null);
    _game.awaitingEnemyTarget = true;
  }

  /// Le toucher d'un médaillon que Flame a jugé jouable (§6.5) : sans mana,
  /// le son ; armé, il se désarme ; à cible unique, il s'arme ; sinon il se
  /// joue, après avoir désarmé celui qui attendait.
  void _onSignatureTap(String signatureId) {
    final runState = ref.read(runProvider);
    final signature = runState.signatures
        .where((s) => s.data.id == signatureId)
        .firstOrNull;
    if (signature == null) return;
    if (!EffectResolver.canAfford(signature.asCard, runState.heroStats)) {
      ref.read(audioDirectorProvider).onMoment(GameMoment.insufficientMana);
      return;
    }
    if (_armedSignature?.data.id == signatureId) {
      _disarmSignature();
      return;
    }
    // La cible évoluée : une évolution peut viser tous les ennemis.
    if (signature.asCard.data.target == CardTarget.singleEnemy) {
      _armSignature(signature);
      return;
    }
    if (_armedSignature != null) _disarmSignature();
    _playSignature(signature);
  }

  void _disarmSignature() {
    setState(() => _armedSignature = null);
    _game.awaitingEnemyTarget = false;
  }

  /// Joue par [play] une carte ou une signature, et rend ce que la Séduction en a
  /// fait (biomes, vague 5, V15), reconnu à son identité : l'état garde celui du
  /// tirage d'avant ; nul si elle s'est jouée, ou si le moteur l'a refusée.
  SeducedPlay? _seducedBy(void Function() play) {
    final before = ref.read(combatProvider).seducedPlay;
    play();
    final after = ref.read(combatProvider).seducedPlay;
    return identical(after, before) ? null : after;
  }

  /// Le geste du héros pour une carte ou une signature qui vient de se jouer ;
  /// séduite, le sien propre.
  void _playHeroGesture(
    CardType type,
    List<CardEffect> effects,
    SeducedPlay? seduced,
  ) {
    final hero = _game.heroCard;
    if (hero == null) return;
    if (seduced != null) {
      hero.seducedAnimation(seduced);
    } else if (type == CardType.attack) {
      hero.dashAnimation();
    } else {
      final hasArmor = effects.any((e) => e.type == 'armor');
      hero.buffAnimation(hasArmor ? 'defend' : 'buff');
    }
  }

  /// Joue une signature (spec P-43 E4, §5.4). Un refus du moteur ne laisse
  /// aucune trace : la règle vit dans `playSignature`, l'écran ne la double
  /// pas.
  void _playSignature(SignatureInstance signature, {String? enemyId}) {
    final previousMana = ref.read(runProvider).heroStats.currentMana;
    var played = false;
    final seduced = _seducedBy(
      () => played = ref
          .read(combatProvider.notifier)
          .playSignature(signature, enemyId: enemyId),
    );
    if (!played) return;

    _playHeroGesture(signature.data.type, signature.data.effects, seduced);
    // Une carte reçoit ce son de son animation Flame, qu'une signature n'a
    // pas ; refusée, elle n'est pas jouée.
    if (!(seduced?.isRefused ?? false)) {
      ref
          .read(audioDirectorProvider)
          .onMoment(GameMoment.cardPlay, source: signature.data);
    }

    _refreshManaWarnings(previousMana);
  }

  /// Le sceau de fin de tour : le premier appui avec du mana restant montre
  /// l'avertissement, le second finit le tour (B126).
  void _onEndTurnTap(RunState runState) {
    // Le sceau suit la reconstruction ; le jeu, la garde dès qu'elle se lève
    // (B15).
    if (!_game.playerCanAct) return;
    final currentMana = runState.heroStats.currentMana;
    if (currentMana > 0 && !_showRemainingManaWarning) {
      setState(() {
        _showRemainingManaWarning = true;
        _showManaWarning = false;
      });
      return;
    }
    setState(() {
      _showManaWarning = false;
      _showRemainingManaWarning = false;
    });
    _disarmSignature();
    ref.read(combatProvider.notifier).endPlayerTurn();
    _game.executeTurn();
  }

  void _triggerPhaseBanner(String text) async {
    setState(() {
      _phaseBannerText = text;
      _showPhaseBanner = true;
    });
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() {
        _showPhaseBanner = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final runState = ref.watch(runProvider);

    // Meme garde que CombatController.initializeCombat (voir
    // combat_controller.dart) :
    // le nœud de carte fait foi, le modulo de niveau n'est qu'un repli pour
    // les rencontres sans nœud associé.
    final nodeType = runState.currentNodeType;
    final bool isBossEncounter = nodeType == MapNodeType.boss ||
        (nodeType == null &&
            runState.currentLevel > 0 &&
            runState.currentLevel % 10 == 0);
    ref
        .read(musicConductorProvider)
        .onScene(isBossEncounter ? MusicScene.boss : MusicScene.combat);

    final deckState = ref.watch(deckProvider);
    final combatState = ref.watch(combatProvider);
    final revealGuarded = ref.watch(championRevealGuardProvider);
    final gameData = ref.watch(gameDataLoaderProvider).requireValue;

    // La garde de la sélection (B2) passe au jeu dès qu'elle change, sans
    // attendre la reconstruction : aucune entrée de Flame ne la devance.
    ref.listen<bool>(championRevealGuardProvider, (_, raised) {
      _game.revealGuarded = raised;
    });

    ref.listen<CombatState>(combatProvider, (previous, next) {
      final wasEnded = previous?.isCombatEnded ?? false;
      if (next.isCombatEnded && next.isVictory && !wasEnded) {
        _onCombatWon();
      }
    });

    ref.listen<DeckState>(deckProvider, (previous, next) {
      if (previous != null && next.reshuffleCount > previous.reshuffleCount) {
        context.showNotification(
          '🔄 ${AppLocalizations.of(context)!.deckReshuffled}',
          type: NotificationType.info,
        );
      }
    });

    _game.availableEnemies = gameData.enemies;
    _game.availableHeroes = gameData.heroes;
    _game.syncState(runState);
    _game.syncDeck(deckState);
    _game.syncCombat(combatState);

    final currentNodeId = runState.currentNodeId;
    bool isCompleted = false;
    try {
      final currentNode = runState.mapNodes.firstWhere(
        (n) => n.id == currentNodeId,
      );
      isCompleted = currentNode.isCompleted;
    } catch (_) {}

    // Le joueur peut agir côté état et côté Flame — tour du joueur, combat en
    // cours, garde de la sélection baissée (B2, B15), héros vivant —, sans
    // animation de carte : ce qui permet de finir le tour, et de jouer une
    // signature.
    final bool isPlayerActionable = canPlayerAct(
          turnPhase: combatState.turnPhase,
          combatEnded: combatState.isCombatEnded,
          revealGuarded: revealGuarded || _game.isStaged,
          heroDead: runState.isDead,
        ) &&
        _game.playerCanAct &&
        !_game.isCardAnimating;

    _game.armedSignatureId = _armedSignature?.data.id;
    _game.signaturesInteractive = isPlayerActionable;

    // Le tour ennemi commence, pour l'écran, avec la bannière : l'état Flame le
    // dit avant l'état de combat. L'obole ne s'annonce plus dès le tour fini
    // (biomes, vague 5, V30).
    final isEnemyTurn = combatState.turnPhase == TurnPhase.enemy ||
        _game.currentPhase == TurnPhase.enemy;
    final fareDue = isEnemyTurn
        ? 0
        : CrossingRules.fareDue(combatState, runState.heroStats);

    // La réserve de Mana de Canalisation. Un combat fini ne reporte rien : le
    // suivant repart au Mana maximal.
    final reservePreview = combatState.isCombatEnded
        ? null
        : ManaReserve.shown(
            runState,
            enemyTurn: isEnemyTurn,
            fare: fareDue,
          );

    // Le glas peut tuer pendant que la carte vole encore : la mort ne se
    // montre qu'une fois le coup vu (biomes, vague 2). La victoire de la run
    // l'emporte sur elle (vague 6, M142).
    final bool isDeathShown =
        runState.isDead && !runState.isWon && !_game.isCardAnimating;

    return PopScope(
      canPop: isCompleted || isDeathShown,
      child: Scaffold(
        // Après Flame dans le même appui (le `GameWidget` est plus profond) :
        // tout appui du bouton principal que Flame n'a pas retenu sur la
        // fiche ouverte la ferme, HUD et cadre compris (A12).
        body: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (event.buttons == kPrimaryButton) {
              _game.closeInspectionUnlessOn(event.pointer);
            }
          },
          child: Stack(
            children: [
              // Le jeu prend tout l'écran. `GameWidget` ne signale pas la sortie
              // de la souris : sans elle, une carte resterait survolée.
              Positioned.fill(
                child: MouseRegion(
                  onExit: (_) => _game.pointerLeft(),
                  child: GameWidget(game: _game),
                ),
              ),

              // Le HUD se mesure sur l'écran, comme le canevas de Flame : hors
              // de la SafeArea, qui le décalerait du plateau (D15). Au-dessus
              // du plateau, sous la bannière, l'infobulle et l'écran de mort.
              // Une scène de la finale n'en montre rien (biomes, vague 6, W34).
              if (!isDeathShown && !_showDraft && !_game.isStaged)
                CombatHud(
                  act: runState.act,
                  level: runState.currentLevel,
                  muted: ref.watch(audioSettingsProvider).muted,
                  onPauseTap: _showPauseMenu,
                  onMuteTap: () {
                    ref.read(audioSettingsProvider.notifier).toggleMute();
                    ref.read(musicConductorProvider).refreshVolume();
                  },
                  currentMana: runState.heroStats.currentMana,
                  maxMana: runState.heroStats.maxMana,
                  reservePreview: reservePreview,
                  canEndTurn: isPlayerActionable,
                  onEndTurnTap: () => _onEndTurnTap(runState),
                  showManaWarning: _showManaWarning,
                  showRemainingManaWarning: _showRemainingManaWarning,
                  turnCount: combatState.turnCount,
                  drawCount: deckState.drawPile.length,
                  discardCount: deckState.discardPile.length,
                  aimedCard: TheftRules.aimed(combatState, deckState),
                  fareDue: fareDue,
                ),

              // Les overlays dans une SafeArea
              SafeArea(
                child: Stack(
                  children: [

                    if (!_showDraft && isDeathShown) const DeathOverlay(),

                    // Phase Banner Overlay (Centre). Une marque peut tuer sous
                    // elle (bestiaire, vague 9) : elle cède à l'écran de mort.
                    if (_showPhaseBanner && !isDeathShown && !_game.isStaged)
                      CombatPhaseBanner(text: _phaseBannerText ?? ''),

                    // Tiroir de debug, ancre au bord gauche et pose en dernier
                    // pour passer au-dessus des signatures et des panneaux.
                    // `kDebugMode` etant une constante de compilation, il
                    // disparait du build release avec tout ce qu'il atteint.
                    if (kDebugMode &&
                        !isDeathShown &&
                        !_showDraft &&
                        !_game.isStaged)
                      DebugDrawer(
                        inCombat: true,
                        debugRun: ref.watch(debugRunProvider).isDebugRun,
                      ),
                  ],
                ),
              ),

              // Hors de la SafeArea, comme l'ancre que Flame mesure sur
              // l'écran entier. Jamais visible à la mort du héros : une
              // infobulle encore ouverte ne couvre pas l'écran de mort.
              CombatTooltipOverlay(
                visible: _showTooltip && !isDeathShown,
                title: _tooltipTitle,
                description: _tooltipDescription,
                borderColor: _getTooltipBorderColor(),
                anchor: _tooltipAnchor,
              ),

              // Hors de la SafeArea, après elle : le cadre de la fiche ne
              // passe jamais sous le HUD (A13).
              if (_intentTooltip case final request?)
                if (combatState.enemies
                        .where((e) => e.id == request.enemyId)
                        .firstOrNull
                    case final enemy?)
                  Positioned.fill(
                    child: IntentTooltip(
                      enemy: enemy,
                      board: combatState.enemies,
                      burial: PitRules.burialOf(combatState, enemy.id),
                      pips: request.rect,
                      topClearance: boardTopClearance * _game.hudUnit,
                      charges: ref.watch(chargeCatalogProvider),
                      locale: Localizations.localeOf(context).languageCode,
                    ),
                  ),
              if (!isDeathShown && !_showDraft)
                if (_signatureDetail case final request?)
                  if (runState.signatures
                        .where((sig) => sig.data.id == request.signatureId)
                        .firstOrNull
                    case final signature?)
                  Positioned(
                    left: request.onLeft ? null : request.rect.right + 12,
                    right: request.onLeft
                        ? MediaQuery.sizeOf(context).width - request.rect.left + 12
                        : null,
                    top: request.rect.top.clamp(0.0, MediaQuery.sizeOf(context).height),
                    child: SignatureDetail(
                      signature: signature,
                      combatState: combatState,
                      heroStats: runState.heroStats,
                      effectIcons: gameData.effectIcons,
                      charges: ref.watch(chargeCatalogProvider),
                      classColor: _game.classColor,
                    ),
                  ),
              if (_inspection case final inspection?)
                inspection.isHero
                    ? HeroSheetPanel(card: inspection.rect, armorVeil: inspection.armorVeil)
                    : EnemySheetPanel(
                        enemyId: inspection.enemyId!,
                        card: inspection.rect,
                        armorVeil: inspection.armorVeil,
                      ),
              if (_speech case final speech?) Positioned.fill(child: speech),
            ],
          ),
        ),
      ),
    );
  }

  void _showPauseMenu() {
    _game.pauseEngine();
    PauseDialog.show(
      context,
      inCombat: true,
      onResume: () => Navigator.of(context).pop(),
      onExit: () {
        Navigator.of(context).pop();
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    ).then((_) {
      if (mounted) {
        _game.resumeEngine();
      }
    });
  }
}
