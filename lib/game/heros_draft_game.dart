import 'dart:async';
import 'dart:math' show Random;
import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/widgets.dart' show IconData, View;
import 'components/card_component.dart';
import 'components/contract_card.dart';
import 'components/decor_animation_sprite.dart';
import 'components/signature_medallion.dart';
import 'components/entities/combat_entity.dart';
import 'components/entities/hero_card.dart';
import 'components/entities/bone_card.dart';
import 'components/entities/contract_board.dart';
import 'components/entities/enemy_card.dart';
import 'components/entities/fault_scale_board.dart';
import 'components/entities/grave_pit_board.dart';
import 'components/entities/parted_body.dart';
import 'components/visual_effects/champion_reveal_effect.dart';
import 'components/visual_effects/finale_view.dart';
import 'components/visual_effects/inspection_veil.dart';
import 'components/visual_effects/scene_stage.dart';
import 'components/visual_effects/screen_shake.dart';
import 'components/visual_effects/targeting_line.dart';
import '../models/card_instance.dart';
import '../models/data/contract_data.dart';
import '../models/data/enemy_data.dart';
import '../models/data/hero_data.dart';
import '../models/data/card_data.dart';
import '../models/data/charge_data.dart';
import '../models/data/encounter_rules_data.dart';
import '../models/data/location_data.dart';
import '../models/data/tier_mark_data.dart';
import '../models/enemy_instance.dart';
import '../models/entity_stats.dart';
import '../models/flash_setting.dart';
import '../models/seduced_play.dart';
import '../models/signature_instance.dart';
import 'services/displayed_effect_value.dart';
import 'services/effect_resolver.dart';
import 'game_constants.dart';

import 'controllers/run_controller.dart';
import 'controllers/deck_controller.dart';
import '../models/enemy_action.dart';
import '../models/combat_state.dart';
import '../services/audio/audio_director.dart';
import '../services/audio/game_moment.dart';

import 'systems/state_sync_system.dart';
import 'systems/card_animation_system.dart';
import 'systems/combat_visual_system.dart';
import 'systems/layout_system.dart';
import 'systems/hand_frame.dart';
import 'systems/hand_geometry.dart';
import 'systems/entity_hover.dart';
import 'systems/decor_composition.dart';
import 'systems/decor_fit.dart';
import 'components/entities/status_drawer.dart';
import 'systems/board_unit.dart';
import 'systems/hud_layout.dart';
import 'systems/intent_texts.dart';
import 'systems/ornament_layout.dart';
import 'systems/player_agency.dart';
import 'systems/reduced_motion.dart';
import 'systems/seduction_rules.dart';
import 'systems/signature_state.dart';
import 'systems/sprite_metrics.dart';

/// La fiche ouverte, telle que `GameScreen` la reflète (spec P-05 vague 3
/// bis, A13) : l'ennemi par son id, ou le héros ; la silhouette agrandie à
/// l'arrivée, sur le canevas ; la part du voile d'armure, que Flame tient. Le
/// rectangle ne sert qu'à poser le panneau ; aucune décision de Flame ne le
/// relit.
class EntityInspection {
  final String? enemyId;
  final Rect rect;
  final double armorVeil;

  const EntityInspection({
    required this.enemyId,
    required this.rect,
    required this.armorVeil,
  });

  bool get isHero => enemyId == null;
}

/// L'infobulle d'une intention que Flutter dessine (A10) : l'ennemi, et le
/// rectangle de ses pastilles à l'écran.
class IntentTooltipRequest {
  final String enemyId;
  final Rect rect;

  const IntentTooltipRequest({required this.enemyId, required this.rect});
}

/// Le détail d'une signature que Flutter pose (§6.5) : la signature, le
/// disque de son médaillon à l'écran, et le côté où le détail s'ouvre.
class SignatureDetailRequest {
  final String signatureId;
  final Rect rect;
  final bool onLeft;

  const SignatureDetailRequest({
    required this.signatureId,
    required this.rect,
    required this.onLeft,
  });
}

/// Une carte que l'état vient de jouer, avant tout geste (biomes, vague 5, V29) :
/// ce que la Séduction en a fait, nul si elle s'est jouée.
typedef CardPlay = ({SeducedPlay? seduced});

/// Le sprite du décor de combat. B88 : jamais lissé, quel que soit le facteur
/// d'échelle ; le filtrage est posé ici, non laissé au défaut de Flame.
SpriteComponent decorSpriteFor(Image image) =>
    SpriteComponent(sprite: Sprite(image))
      ..priority = GameConstants.priorityBackground
      ..paint.filterQuality = FilterQuality.none;

class HerosDraftGame extends FlameGame with TapCallbacks, PointerMoveCallbacks {
  List<EnemyData> availableEnemies = [];
  List<HeroData> availableHeroes = [];
  HeroCard? heroCard;
  List<EnemyCard> enemyCards = [];

  /// Les os brisés d'un ennemi tombé : hors de [enemyCards], donc de toute
  /// cible, ils restent en vue jusqu'à ce qu'il se relève (biomes, vague 2,
  /// C32).
  final List<BoneCard> brokenBones = [];

  /// Le corps de chaque ennemi fait de parties, par id de cet ennemi (biomes,
  /// vague 4, F23) : hors de [enemyCards], donc de toute cible, il y reste
  /// tant qu'un de ses membres tient.
  final Map<String, PartedBody> partedBodies = {};
  List<CardComponent> handCards = [];

  /// Les parchemins des Contrats à l'écran (biomes, vague 4, F27), en main, en
  /// vol ou tenus par leur porteur, jusqu'à ce qu'ils se suspendent ou
  /// s'éteignent.
  final List<ContractCard> contracts = [];
  CardComponent? hoveredCard;
  CardComponent? focusedCard;

  /// L'entité sous la souris, ennemi ou héros : un ennemi survolé ouvre ses
  /// statuts cachés. Nulle au doigt, qui ne survole jamais.
  CombatEntity? hoveredEntity;

  StateSyncSystem? stateSyncSystem;
  CardAnimationSystem? cardAnimationSystem;
  CombatVisualSystem? combatVisualSystem;
  LayoutSystem? layoutSystem;

  TargetingLine get targetingLine => combatVisualSystem!.targetingLine;

  /// Le dernier point connu de la souris, nul tant qu'elle n'a pas bougé
  /// au-dessus du jeu (un écran tactile ne survole jamais) et après un
  /// glisser, qui l'emporte ailleurs.
  Vector2? _lastPointerPos;

  /// L'échelle du héros et de la main pour une hauteur de jeu.
  static double scaleFactorFor(double height) => handScaleFor(height);

  double get scaleFactor => scaleFactorFor(size.y);

  /// L'échelle d'une carte en main, avant le survol et le repos.
  double get handCardScale => handCardScaleFor(size.y);

  /// L'unite du plateau `s` et son rapport de pixels (spec P-05 vague 3 bis,
  /// A24), relus a chaque [onGameResize].
  BoardUnit get boardUnit => _boardUnit;
  late BoardUnit _boardUnit;

  /// Le facteur commun de l'arc (A7), que seul `LayoutSystem.repositionEnemies`
  /// écrit.
  double boardK = 1;

  /// L'unité du HUD, `u` (A15).
  double get hudUnit => hudUnitFor(size.y);

  /// La garde du haut du plateau, `g`, en px réf de plateau (A15).
  double get boardGuard => boardTopGuard(hudUnit: hudUnit, s: boardUnit.s);

  /// Les pieds du héros, en (W/2, 940·s), depuis le haut de l'écran (B109,
  /// B124).
  Vector2 get heroFeet {
    final feet = boardUnit.toScreen(
      const Offset(960, heroFeetRefY),
      screenWidth: size.x,
    );
    return Vector2(feet.dx, feet.dy);
  }

  RunState? get currentRunState => stateSyncSystem?.currentState;

  /// La classe du héros, qui choisit l'allure d'un ennemi (`EnemyData.lookFor`) ;
  /// nulle avant le premier état de la run.
  String? get heroClass => currentRunState?.heroClassId;

  CombatState? get currentCombatState => stateSyncSystem?.currentCombatState;

  TurnPhase _currentPhase = TurnPhase.player;
  TurnPhase get currentPhase => _currentPhase;

  /// Un changement de phase range la main : elle ne remonte qu'au tour du
  /// joueur, sous le pointeur ou le doigt (B119).
  set currentPhase(TurnPhase phase) {
    if (phase == _currentPhase) return;
    _currentPhase = phase;
    _handRaised = false;
    layoutHand();
    // La souris immobile sous la main : elle remonte sans attendre un mouvement.
    if (phase == TurnPhase.player && _lastPointerPos != null) refreshHover();
  }

  /// Vrai du « Fin du tour » à la fin de la phase ennemie : le combat, qui ne
  /// change de tour qu'après la bannière, dit encore le tour du joueur.
  bool _turnEnded = false;

  /// La phase que dit l'état du combat ; celle d'un tour déjà fini ne rend pas
  /// la main au joueur.
  void syncPhase(TurnPhase phase) {
    if (_turnEnded && phase == TurnPhase.player) return;
    currentPhase = phase;
  }

  bool _revealGuarded = false;

  /// La garde de la sélection du champion (B2), que `GameScreen` reflète à
  /// chaque changement : la couche Flame ne lit jamais un provider. Levée ou
  /// baissée, elle range la main, comme un changement de phase ; levée, elle
  /// ferme la fiche et retire le survol, qui montreraient les vraies valeurs
  /// du champion (B15) ; baissée, la souris immobile retrouve son survol.
  bool get revealGuarded => _revealGuarded;
  set revealGuarded(bool value) {
    if (value == _revealGuarded) return;
    _revealGuarded = value;
    _handRaised = false;
    _refreshAgency(guarded: value);
  }

  void _refreshAgency({required bool guarded}) {
    if (guarded) {
      closeInspection();
      setHoveredCard(null);
    }
    layoutHand();
    refreshMedallions();
    refreshEntityHover();
    if (playerCanAct && _lastPointerPos != null) refreshHover();
  }

  bool _isStaged = false;

  /// Une scène de la finale se joue (biomes, vague 6, W34), que `GameScreen`
  /// ouvre et ferme : le joueur est sans prise, et le plateau ne montre que le
  /// boss et le héros, sans main, ni compteurs, ni invoqués.
  bool get isStaged => _isStaged;
  set isStaged(bool value) {
    if (value == _isStaged) return;
    _isStaged = value;
    _handRaised = false;
    if (value && focusedCard != null) setFocusedCard(null);
    _refreshAgency(guarded: value);
    if (!value) stateSyncSystem?.showEntrants();
  }

  /// La vue de ces scènes.
  late final FinaleView finale = FinaleView();

  /// Le point unique « le joueur peut agir » (B2, B15), lu sur la phase de
  /// Flame : tour du joueur, combat en cours, garde baissée, héros vivant.
  bool get playerCanAct => canPlayerAct(
        turnPhase: currentPhase,
        combatEnded: currentCombatState?.isCombatEnded ?? false,
        revealGuarded: _revealGuarded || _isStaged,
        heroDead: currentRunState?.isDead ?? false,
      );

  bool _handRaised = false;

  /// Vrai si la main est remontée : demandée, quand le joueur peut agir, sans
  /// fiche ouverte (B119, B15).
  bool get handRaised => _handRaised && playerCanAct && inspected == null;

  /// Remonte la main, au survol d'une carte au repos ou au premier toucher ;
  /// sans effet quand le joueur ne peut pas agir (B15).
  void raiseHand() {
    if (_handRaised || !playerCanAct) return;
    _handRaised = true;
    layoutHand();
  }

  /// Range la main ; sans effet tant qu'une carte est focalisée ou glissée,
  /// que la main retient.
  void lowerHand() {
    if (!_handRaised || focusedCard != null) return;
    if (handCards.any((card) => card.isDragging)) return;
    _handRaised = false;
    layoutHand();
  }

  /// La main telle que l'arbitre du survol, la zone qui retient la main et
  /// `LayoutSystem` la lisent (D19) : les poses de l'écran et de la carte
  /// survolée ou focalisée.
  HandFrame handFrame() => HandFrame.of(
        count: handCards.length,
        screenWidth: size.x,
        screenHeight: size.y,
        fanHalfWidth: handHalfWidth * hudUnit,
        hoverLift: GameConstants.cardHoverLift * hudUnit,
        hoverScale: GameConstants.cardHoverScale,
        focusLift: GameConstants.cardFocusLift,
        focusScale: GameConstants.cardFocusScale,
        hoveredIndex: _indexOrNull(handCards, hoveredCard),
        focusedIndex: _indexOrNull(handCards, focusedCard),
        hoverable: [for (final card in handCards) _isHoverable(card)],
      );

  /// Où une carte de la main se pose pour [frame] : focalisée, sa pose
  /// remontée levée et agrandie ; survolée, sa pose survolée ; sinon la pose
  /// remontée de la main, ou la pose au repos main rangée. Lue par
  /// `LayoutSystem` et par l'animation du survol.
  ({Vector2 position, double angle, double scale}) handTarget(
    CardComponent card,
    HandFrame frame,
  ) {
    final index = handCards.indexOf(card);
    final pose = card == focusedCard
        ? frame.focused!
        : handRaised
            ? (card == hoveredCard ? frame.hovered! : frame.raised[index])
            : frame.resting[index];
    return (
      // Pendant une scène, sous le bord de l'écran.
      position: Vector2(
        pose.x,
        isStaged ? size.y + 2 * GameConstants.cardHeight * handCardScale : pose.y,
      ),
      angle: pose.angle,
      scale: handCardScale * pose.scale,
    );
  }

  EnemyCard? selectedEnemy;
  EnemyCard? highlightedEnemy;

  /// Les cartes jouées et les Contrats signés dont le geste n'est pas fini :
  /// chacun n'en sort que pour lui-même, à sa fin ou en quittant l'écran
  /// ([landCard]).
  final Set<CardComponent> _cardsInFlight = {};

  /// Vrai tant qu'une carte ou une signature est en vol : ce que l'état a de
  /// neuf attend son impact pour se montrer.
  bool get isCardAnimating => _cardsInFlight.isNotEmpty;

  /// Injecte depuis `GameScreen` : la couche Flame ne lit jamais un provider.
  final AudioDirector audio;

  /// Les images à charger avant le premier rendu. Fournie par le registre
  /// (`GameDataRegistry.imagesToPreload`) : la couche de rendu ne lit jamais
  /// de JSON elle-même.
  final List<String> imagesToPreload;

  /// Le catalogue des charges élémentaires, injecté comme [audio] : les
  /// languettes des cartes de combat y lisent quels statuts sont des charges
  /// et le nom de leur état rompu (spec P-53, A2).
  final ChargeCatalog chargeCatalog;

  /// Les marques des tiers, injectées comme [chargeCatalog] : un ennemi y
  /// prend celle de son tier. Vide, aucun ennemi ne naît (`StateSyncSystem` le
  /// refuse, A31).
  final TierMarkCatalog tierMarks;

  /// Les sprites dont les métriques se lisent au chargement (A2) : les
  /// créatures, jamais leurs ombres.
  final List<String> creatureSprites;

  final Map<String, SpriteMetrics> _metrics = {};

  /// Les métriques du sprite [path], lues sur son alpha au chargement. Sans
  /// repli : un sprite hors de [creatureSprites] est un bug de données.
  SpriteMetrics metricsOf(String path) =>
      _metrics[path] ??
      (throw StateError(
        'Aucune metrique pour $path : le sprite n est pas dans creatureSprites',
      ));

  /// Le panneau des statuts cachés de l'ennemi survolé (A20).
  late final StatusDrawer statusDrawer = StatusDrawer();

  /// La fosse du combat (biomes, vague 2, C30), vide sans ennemi qui enterre.
  late final GravePitBoard gravePit = GravePitBoard();

  /// Les Contrats signés, suspendus près de leur porteur (biomes, vague 4,
  /// F29), vide sans lui.
  late final ContractBoard contractBoard = ContractBoard();

  /// Les secousses du plateau.
  late final ScreenShake shake = ScreenShake();

  /// Le lieu dont le décor habille le combat, injecté comme [audio] ; nul,
  /// le fond reste la couleur du jeu.
  final LocationAssets? location;

  /// Les biomes de la boucle, dans l'ordre où la run les a visités : ce que
  /// montre un décor par calques.
  final List<String> visitedBiomes;

  /// Pixels physiques par pixel logique, lu sur la vue qui porte le jeu ; 1
  /// quand il n'est pas attaché (tests sur cartes non montées).
  double get devicePixelRatio =>
      buildContext == null ? 1 : View.maybeOf(buildContext!)?.devicePixelRatio ?? 1;

  /// Vrai si le joueur a demandé à son système de réduire les animations, lu à
  /// l'instant sur la vue qui porte le jeu ; faux quand il n'est pas attaché. La
  /// seule lecture du réglage en combat : ce qui bouge pour le décor s'arrête,
  /// l'information reste (biomes, vague 5, V31).
  bool get reducesAnimations {
    final context = buildContext;
    return context != null && reducesAnimationsIn(context);
  }

  /// Le décor du combat ; nul sans lieu.
  SpriteComponent? get decor => _decor;
  SpriteComponent? _decor;

  /// Ferme le décor, le boss du lieu tombé (biomes, vague 6, A17).
  void closeDecor() =>
      _decor?.children.whereType<DecorAnimationSprite>().firstOrNull?.close();

  /// Les scènes en images du combat (biomes, vague 6, W31), celles du seul
  /// ennemi qui en a, tombé compris ; nulles sans lui.
  SceneStage? sceneStage;

  /// Le réglage des flashs, lu à l'instant.
  final FlashSetting Function() flashSetting;

  /// Vrai si le combat est fini, lu dans l'état du moment : un plateau sans
  /// ennemi ne le dit pas, un ennemi tombé en pièces pouvant revenir (biomes,
  /// vague 2, C23).
  final bool Function() isCombatEnded;

  final void Function() onEnemiesDead;
  final void Function(TurnPhase) onPhaseChanged;
  final void Function(
    String title,
    String description,
    CardType cardType,
    CardTooltipAnchor anchor,
  ) onShowTooltip;
  final void Function() onHideTooltip;

  /// Joue une carte sur un ennemi ; nul si la règle la refuse.
  final CardPlay? Function(CardInstance, EnemyCard?) onPlayCard;

  /// Le héros signe le Contrat que tend l'ennemi [bearerId] (biomes, vague 4,
  /// F18) ; faux si la règle le refuse.
  final int? Function(String bearerId)? onSignContract;
  final VoidCallback? onEnemiesSpawned;

  final void Function(String enemyId) onResolveEnemyIntent;

  /// Les actions de la phase ennemie, une à une : le contrôleur en tient
  /// l'ordre et l'arrêt, le rendu les anime et les résout par
  /// [onResolveEnemyIntent] avant de demander la suivante.
  final Iterable<EnemyAction> Function() onEnemyActions;

  /// Frappe la prochaine marque due du héros ; faux quand il n'y en a plus.
  final bool Function() onStrikeNextMark;

  /// Ouvre la phase ennemie ; vrai si une première vague du Feu s'est jouée.
  final bool Function() onStartEnemyTurn;

  /// La vague suivante de la chaîne du Feu ; faux quand la chaîne est finie.
  final bool Function() onResolveFireWave;

  /// Les autres statuts des ennemis, après la chaîne du Feu.
  final void Function() onResolveEnemyStatuses;

  /// Ferme la phase ennemie ; vrai si le Feu ou le Poison du héros, ou la dette
  /// de ses Contrats, l'a blessé.
  final bool Function() onCloseEnemyPhase;
  final void Function() onEndEnemyTurn;
  final void Function(String? enemyId) onSelectEnemy;
  final void Function(String enemyId, EntityStats stats) onUpdateEnemyStats;
  final VoidCallback? onAnimationStateChanged;

  /// Appele quand le jeu lui-meme abandonne l attente d une cible (carte
  /// focalisee, toucher du decor) — jamais quand l ecran la leve.
  final VoidCallback? onEnemyTargetCancelled;

  /// Chaque ouverture, remplacement, fermeture de la fiche, et chaque
  /// rectangle neuf d'une fiche ouverte dont l'entité se replace.
  final void Function(EntityInspection? inspection) onInspectionChanged;

  /// L'infobulle d'une intention à montrer, ou nulle pour la retirer.
  final void Function(IntentTooltipRequest? request)? onIntentTooltip;

  /// Les règles des rencontres, injectées comme [chargeCatalog] : la
  /// sélection du champion y lit son déroulé et le poids du champion (spec
  /// P-05 vague 7, B14, B16). Nulles, aucune sélection ne se joue.
  final EncounterRulesData? encounterRules;

  /// La sélection du champion rend la main (B2) : à chacune de ses sorties,
  /// une fois. L'écran y baisse la garde.
  final VoidCallback? onChampionRevealEnd;

  /// L'échange en cours de la sélection, que l'arc lit ; nul hors de lui.
  EnemySwap? enemySwap;

  ChampionRevealEffect? _championReveal;
  final Random _revealRandom = Random();

  /// Ouvre la sélection du champion [champion], né à l'instant avec les
  /// autres entrants de [enemyCards] (B12, B13, B16) : son départ est posé
  /// avant la première image et avant que l'arc ne place quiconque. Sans
  /// règles, la main revient aussitôt : jamais une garde levée sans
  /// sélection.
  void beginChampionReveal(EnemyCard champion) {
    // Une sélection encore en cours cède la place sans rendre la main : la
    // neuve la rendra.
    final previous = _championReveal;
    _championReveal = null;
    previous?.abort();
    final rules = encounterRules;
    if (rules == null) {
      onChampionRevealEnd?.call();
      return;
    }
    late final ChampionRevealEffect reveal;
    reveal = ChampionRevealEffect(
      game: this,
      entrants: [...enemyCards],
      champion: champion,
      rules: rules,
      random: _revealRandom,
      onEnd: () {
        if (!identical(_championReveal, reveal)) return;
        _championReveal = null;
        onChampionRevealEnd?.call();
      },
    );
    _championReveal = reveal;
    reveal.stage();
    add(reveal);
  }

  /// Arrête la sélection en cours sur son état final : le combat a fini
  /// pendant elle. Sans sélection, rien.
  void endChampionReveal() => _championReveal?.abort();

  /// L'entité dont la fiche est ouverte, ennemi ou héros : un état
  /// d'affichage, que seul ce jeu écrit et que `GameScreen` reflète.
  CombatEntity? get inspected => _inspected;
  CombatEntity? _inspected;

  /// L'ennemi dont l'infobulle est montrée, pour ne la rappeler qu'au
  /// changement.
  String? _tooltipEnemy;

  /// Le pointeur de l'appui qui vient d'ouvrir ou de garder la fiche, ou
  /// d'appuyer sur des pastilles, que [closeInspectionUnlessOn] lit puis
  /// oublie, dans le même appui.
  int? _inspectionPointer;

  InspectionVeil? _inspectionVeil;

  /// Le dernier rectangle rappelé : un replacement qui ne le change pas ne le
  /// rappelle pas (chaque reconstruction de l'écran replace les ennemis, D16).
  Rect? _emittedRect;

  bool _awaitingEnemyTarget = false;

  /// Le toucher d'un médaillon jouable, que `GameScreen` arme, joue ou
  /// désarme (A29).
  final void Function(String signatureId)? onSignatureTap;

  /// Le détail d'une signature à montrer, ou nul pour le retirer.
  final void Function(SignatureDetailRequest? request)? onSignatureDetail;

  /// L'icône et la couleur d'une sorte d'effet, closes par `GameScreen` sur sa
  /// table (D13) : la couche Flame ne lit rien de `lib/ui/`.
  final ({IconData icon, Color color}) Function(String effectKind)? effectVisuals;

  /// La couleur de la classe, bordure des médaillons.
  final Color classColor;

  final List<SignatureMedallion> _medallions = [];

  /// Les médaillons posés, dans l'ordre des signatures de la run.
  List<SignatureMedallion> get medallions => List.unmodifiable(_medallions);

  String? _armedSignatureId;

  /// La signature armée, posée par `GameScreen` à chaque reconstruction.
  String? get armedSignatureId => _armedSignatureId;
  set armedSignatureId(String? value) {
    _armedSignatureId = value;
    refreshMedallions();
  }

  bool _signaturesInteractive = false;

  /// Les signatures se jouent : tour du joueur, aucune animation, combat en
  /// cours. Posé par `GameScreen` à chaque reconstruction.
  bool get signaturesInteractive => _signaturesInteractive;
  set signaturesInteractive(bool value) {
    _signaturesInteractive = value;
    refreshMedallions();
  }

  /// Armee par l ecran : le prochain ennemi vivant touche lui est rapporte
  /// par [onSelectEnemy]. La lever eteint l ennemi illumine sans rappeler
  /// [onEnemyTargetCancelled].
  bool get awaitingEnemyTarget => _awaitingEnemyTarget;
  set awaitingEnemyTarget(bool value) {
    _awaitingEnemyTarget = value;
    if (value) {
      closeInspection();
    } else {
      highlightEnemy(null);
    }
  }

  HerosDraftGame({
    required this.audio,
    required this.imagesToPreload,
    required this.chargeCatalog,
    required this.isCombatEnded,
    required this.onEnemiesDead,
    required this.onPhaseChanged,
    required this.onShowTooltip,
    required this.onHideTooltip,
    required this.onPlayCard,
    this.onSignContract,
    required this.onResolveEnemyIntent,
    required this.onEnemyActions,
    required this.onStrikeNextMark,
    required this.onStartEnemyTurn,
    required this.onResolveFireWave,
    required this.onResolveEnemyStatuses,
    required this.onCloseEnemyPhase,
    required this.onEndEnemyTurn,
    required this.onSelectEnemy,
    required this.onUpdateEnemyStats,
    required this.onInspectionChanged,
    this.tierMarks = const TierMarkCatalog.empty(),
    this.creatureSprites = const [],
    this.location,
    this.visitedBiomes = const [],
    this.onEnemiesSpawned,
    this.onAnimationStateChanged,
    this.onEnemyTargetCancelled,
    this.onIntentTooltip,
    this.encounterRules,
    this.onChampionRevealEnd,
    this.onSignatureTap,
    this.onSignatureDetail,
    this.effectVisuals,
    this.classColor = const Color(0xFFFFFFFF),
    this.flashSetting = _everyFlash,
  }) {
    // Cache propre au jeu, jamais le singleton `Flame.images` : le muter en
    // place changerait le prefixe pour tout le processus, et la mutation
    // survivrait d un test widget a l autre dans le meme isolate.
    //
    // Prefixe vide parce que le prefixe ne fait PAS partie des cles du cache
    // (`flame/lib/src/cache/images.dart:29-32`) : avec un prefixe par
    // dossier, l `icon.png` du mage ecraserait celui du paladin. Avec des
    // chemins complets, le chemin est la cle.
    images = Images(prefix: '');
  }

  static FlashSetting _everyFlash() => FlashSetting.normal;

  void setHoveredCard(CardComponent? card) {
    if (card != null && card != hoveredCard) {
      audio.onMoment(GameMoment.cardHover);
    }
    cardAnimationSystem?.setHoveredCard(card);
  }

  void setFocusedCard(CardComponent? card) {
    // Saisir une carte au glisser passe aussi par ici : le glisser commence
    // par le onTapDown de la carte, qui la focalise.
    if (card != null) {
      _cancelEnemyTarget();
      // La carte touchée se lève sous la souris : relire le survol jouerait
      // son son de survol avec celui de la prise en main.
      _closeInspection(rereadHover: false);
    }
    cardAnimationSystem?.setFocusedCard(card);
  }

  void _cancelEnemyTarget() {
    if (!_awaitingEnemyTarget) return;
    awaitingEnemyTarget = false;
    onEnemyTargetCancelled?.call();
  }

  @override
  void onPointerMove(PointerMoveEvent event) => hoverAt(event.localPosition);

  /// Le survol de la souris en [pointer] (D22, D25).
  void hoverAt(Vector2 pointer) {
    _lastPointerPos = pointer;
    combatVisualSystem?.updatePointer(pointer);
    if (_awaitingEnemyTarget) {
      highlightEnemy(enemyAt(pointer));
    }
    refreshHover();
    if (hoveredCard != null) {
      // Une carte levée couvre ce qu'elle couvre : aucun ennemi dessous.
      _setHoveredEntity(null);
      _refreshPipHover(null);
    } else {
      refreshEntityHover();
    }
  }

  /// Oublie le dernier point de la souris : un glisser l'a emportée ailleurs,
  /// et le survol attend son prochain mouvement.
  void forgetPointer() {
    _lastPointerPos = null;
  }

  /// La souris a quitté le jeu (bord de la fenêtre) : plus aucune carte,
  /// aucun médaillon ni aucune pastille n'est sous elle.
  void pointerLeft() {
    forgetPointer();
    setHoveredCard(null);
    _setHoveredMedallion(null);
    _setHoveredEntity(null);
    _refreshPipHover(null);
  }

  /// Le seul arbitre du survol des cartes de combat (voir
  /// [pickHoveredEntity]) : les ennemis vivants, puis le héros. Appelé à
  /// chaque mouvement de la souris, et quand le plateau change sous un
  /// pointeur immobile.
  void refreshEntityHover() {
    // Sous la garde, le survol montrerait les vraies valeurs du champion
    // (B15) : aucune entité n'est désignée.
    if (inspected != null || _revealGuarded || _isStaged) {
      _setHoveredEntity(null);
      _refreshPipHover(null);
      return;
    }
    final hero = heroCard;
    final entities = [
      for (final entity in _inDrawOrder(children.whereType<CombatEntity>()))
        if (entity == hero
            ? entity.isLoaded
            : entity is EnemyCard &&
                enemyCards.contains(entity) &&
                _isAlive(entity) &&
                entity.isLoaded)
          entity,
    ];
    final hovered = hoveredEntity;
    final current = hovered == null ? -1 : entities.indexOf(hovered);
    final pointer = _lastPointerPos;
    if (pointer == null) {
      // Sans point connu, rien ne se désigne ; mais une entité morte ou
      // mourante cesse d'être survolée (A9).
      if (current < 0) _setHoveredEntity(null);
      return;
    }
    final index = pickHoveredEntity(
      zones: [for (final entity in entities) entity.zone],
      current: current < 0 ? null : current,
      currentDrawer: hovered == null ? null : statusDrawer.rectOf(hovered),
      pointer: pointer.toOffset(),
    );
    _setHoveredEntity(index == null ? null : entities[index]);
    _refreshPipHover(pointer.toOffset());
  }

  void _setHoveredEntity(CombatEntity? entity) {
    if (entity == hoveredEntity) return;
    hoveredEntity?.setHovered(false);
    hoveredEntity = entity;
    entity?.setHovered(true);
  }

  /// Le seul arbitre du survol de la main : désigne la carte sous le dernier
  /// point connu de la souris (voir [pickHoveredCard]). Appelé à chaque
  /// mouvement, et quand la main change sous un pointeur immobile.
  void refreshHover() {
    // Fiche ouverte, le plateau est estompé : aucune carte ne se lève.
    final pointer = _lastPointerPos;
    if (inspected != null) {
      setHoveredCard(null);
      // L'entité ouverte, dessinée au-dessus des médaillons, couvre ce qu'elle
      // couvre : aucun médaillon n'y est désigné.
      _setHoveredMedallion(
        pointer == null || inspected!.zoneContains(pointer)
            ? null
            : medallionAt(pointer),
      );
      return;
    }
    if (pointer == null) return;

    // Le déclencheur de la main (B119) : la souris sur une carte au repos la
    // remonte ; sortie de toute zone qu'elle retient, elle la range. La main
    // se relit ensuite : remonter ou ranger la déplace.
    if (playerCanAct && !handRaised) {
      if (handFrame().raises(pointer.x, pointer.y)) raiseHand();
    } else if (handRaised && !handFrame().retains(pointer.x, pointer.y)) {
      lowerHand();
    }

    final frame = handFrame();
    final index = frame.pick(pointer.x, pointer.y, raisedHand: handRaised);
    // Une main rangée ne lève aucune carte, mais ses cartes couvrent encore
    // ce qu'elles couvrent.
    setHoveredCard(handRaised && index != null ? handCards[index] : null);
    // Un médaillon ne se désigne que sous aucune carte de la main (D25).
    _setHoveredMedallion(index == null ? medallionAt(pointer) : null);
  }

  SignatureMedallion? _hoveredMedallion;

  void _setHoveredMedallion(SignatureMedallion? medallion) {
    if (medallion == _hoveredMedallion) return;
    _hoveredMedallion = medallion;
    onSignatureDetail?.call(medallion?.detailRequest);
  }

  /// Le doigt relâche un appui long : le détail ne reste que si la souris
  /// désigne encore un médaillon.
  void releaseSignatureDetail() =>
      onSignatureDetail?.call(_hoveredMedallion?.detailRequest);

  /// Le médaillon dessiné par-dessus ceux qui contiennent [point].
  SignatureMedallion? medallionAt(Vector2 point) =>
      inDrawOrder(_medallions, (medallion) => medallion.priority)
          .where((medallion) => medallion.containsPoint(point))
          .lastOrNull;

  bool _isHoverable(CardComponent card) =>
      !card.isEnteringHand && !card.isPlayed && !card.isDragging;

  int? _indexOrNull(List<CardComponent> cards, CardComponent? card) {
    if (card == null) return null;
    final index = cards.indexOf(card);
    return index < 0 ? null : index;
  }

  /// Les cartes de combat [entities], enfants du jeu, dans l'ordre où elles
  /// sont dessinées : la dernière par-dessus les autres.
  List<T> _inDrawOrder<T extends CombatEntity>(Iterable<T> entities) =>
      inDrawOrder(entities, (entity) => entity.priority);

  /// Les ennemis du plateau dans l'ordre où ils sont dessinés : là où deux
  /// zones se chevauchent, le dernier qui contient le point est celui que le
  /// joueur voit, et que l'appui de Flame choisit.
  List<EnemyCard> get enemiesInDrawOrder => _inDrawOrder(
        children.whereType<EnemyCard>().where(enemyCards.contains),
      );

  /// L'ennemi vivant sous [point], pour l'appui et le lâcher : le tiroir
  /// ouvert appartient à son ennemi avant toute autre zone, sinon le dessiné
  /// par-dessus — celui que l'appui de Flame choisit (A27).
  EnemyCard? enemyAt(Vector2 point) {
    final owner = statusDrawer.ownerAt(point.toOffset());
    if (owner is EnemyCard && enemyCards.contains(owner) && _isAlive(owner)) {
      return owner;
    }
    return topmostWhere(
      enemiesInDrawOrder,
      (enemy) => _isAlive(enemy) && enemy.zoneContains(point),
    );
  }

  /// Vrai si la loi d'un ennemi, telle qu'il la montre, interdit [type]
  /// (biomes, vague 4, F25).
  bool showsForbidden(CardType type) => enemyCards
      .any((enemy) => !enemy.isDead && enemy.instance.forbiddenType == type);

  Iterable<EnemyInstance> get _shownEnemies =>
      enemyCards.where((enemy) => !enemy.isDead).map((enemy) => enemy.instance);

  /// La Séduction du héros, en %, telle que les ennemis la montrent (biomes,
  /// vague 5, V29) ; 0 sans porteur.
  int get shownSeduction => SeductionRules.chanceOf(_shownEnemies);

  /// La chance montrée, en %, que [card], carte ou vue d'une signature, soit
  /// séduite : ce que porte son jeton.
  int seductionOf(CardInstance card) => shownSeduction == 0
      ? 0
      : SeductionRules.chanceFor(card, _shownEnemies);

  bool _isAlive(EnemyCard enemy) => !enemy.isDead && !enemy.isPendingDeath;

  /// Ne recoit que les touchers du decor : un ennemi, le heros ou une carte
  /// arretent la propagation de l evenement.
  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    _cancelEnemyTarget();
    setFocusedCard(null);
    lowerHand();
    closeInspection();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Les images et les métriques d'abord (A2) : `StateSyncSystem`, qui fait
    // naître les entités, n'est ajouté qu'après.
    await images.loadAll(imagesToPreload);
    await _readSpriteMetrics();

    // Les états poussés avant la fin du chargement sont remis au système, qui
    // les applique toujours dans le même ordre : course, deck, combat.
    final system = StateSyncSystem()
      ..nextState = _pendingState
      ..nextDeckState = _pendingDeckState
      ..nextCombatState = _pendingCombatState;
    _pendingState = null;
    _pendingDeckState = null;
    _pendingCombatState = null;
    stateSyncSystem = system;
    final animSys = CardAnimationSystem();
    cardAnimationSystem = animSys;
    final visualSys = CombatVisualSystem();
    combatVisualSystem = visualSys;
    final laySys = LayoutSystem();
    layoutSystem = laySys;

    await add(system);
    await add(animSys);
    await add(visualSys);
    await add(laySys);

    final decorPath = location?.decorFor(DecorScreen.combat);
    if (decorPath != null) {
      final decor = decorSpriteFor(await _decorImage(decorPath));
      _decor = decor;
      if (location?.animationFor(DecorScreen.combat)
          case (:final sheetPath, :final animation)) {
        decor.add(DecorAnimationSprite(
          animation: animation,
          sheet: await images.load(sheetPath),
        ));
      }
      await add(decor);
      _placeDecor();
    }
    add(_inspectionVeil = InspectionVeil(size: size.clone()));
    addAll([statusDrawer, gravePit, FaultScaleBoard(), contractBoard, shake, finale]);
  }

  /// L'image du décor [path] : la sienne, ou la composition de ses calques, que
  /// le cache du jeu garde à la place de leurs pièces.
  Future<Image> _decorImage(String path) async {
    final pieces = location?.decorPiecesFor(visitedBiomes) ?? const [];
    if (pieces.isEmpty) return images.load(path);
    final composed =
        await composeDecor(base: path, pieces: pieces, load: images.load);
    images.add('$path+layers', composed);
    for (final loaded in [path, for (final piece in pieces) piece.path]) {
      images.clear(loaded);
    }
    return composed;
  }

  @override
  void renderTree(Canvas canvas) {
    if (!finale.isActive) {
      _renderShaken(canvas);
      return;
    }
    canvas.save();
    finale.frame(canvas);
    _renderShaken(canvas);
    canvas.restore();
  }

  /// Une secousse décale tout le plateau ; le décor, peint une fois de plus
  /// dessous à sa place, remplit les bords qu'elle découvre.
  void _renderShaken(Canvas canvas) {
    final offset = shake.offset;
    if (offset == Offset.zero) {
      super.renderTree(canvas);
      return;
    }
    _decor?.renderTree(canvas);
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    super.renderTree(canvas);
    canvas.restore();
  }

  /// Lit l'alpha de chaque créature, une fois (A2).
  Future<void> _readSpriteMetrics() async {
    for (final path in creatureSprites) {
      final image = images.fromCache(path);
      final bytes = await image.toByteData(format: ImageByteFormat.rawRgba);
      _metrics[path] = SpriteMetrics.fromRgba(
        bytes!.buffer.asUint8List(),
        image.width,
        image.height,
      );
    }
  }

  @override
  void onGameResize(Vector2 size) {
    _boardUnit = BoardUnit.of(Size(size.x, size.y), devicePixelRatio);
    super.onGameResize(size);
    heroCard?.position = heroFeet;
    _reemitInspection();
    if (enemyCards.isNotEmpty || brokenBones.isNotEmpty) {
      repositionEnemies(resized: true);
    }
    layoutHand();
    refreshMedallions();
    _inspectionVeil?.size = size;

    _placeDecor();
  }

  /// Le décor couvre le jeu, centré, à l'échelle de [decorFitFor].
  void _placeDecor() {
    final decor = _decor;
    if (decor == null) return;
    final fit = decorFitFor(
      screen: Size(size.x, size.y),
      devicePixelRatio: devicePixelRatio,
    );
    decor.position = Vector2(fit.left, fit.top);
    decor.size = Vector2(decorWidth * fit.scale, decorHeight * fit.scale);
  }

  void highlightEnemy(EnemyCard? enemy) {
    if (highlightedEnemy != enemy) {
      highlightedEnemy?.setSelection(false);
      highlightedEnemy = enemy;
      highlightedEnemy?.setSelection(true);
    }
  }

  /// Le seul chemin d'une carte jouée, au lâcher comme au toucher : refusé
  /// quand le joueur ne peut pas agir (B15).
  bool tryPlayCard(dynamic cardComp, EnemyCard? target) {
    if (!playerCanAct) return false;
    if (cardComp is ContractCard) return _signContract(cardComp);
    if (cardComp is CardComponent) {
      final play = onPlayCard(cardComp.card, target);
      if (play == null) return false;
      handCards.remove(cardComp);
      layoutHand();

      _launchCard(cardComp);

      cardComp.playAnimation(
        target,
        seduced: play.seduced,
        // Les degats sont deja appliques dans l'etat : c'est leur *rendu*
        // — nombres flottants et bruitages — qui attend ici la frappe de
        // l'animation, pour ne plus se superposer au son de la carte ni le
        // suivre d'une seconde.
        onImpact: resolvePendingHits,
        onComplete: () {
          cardComp.removeFromParent();
          landCard(cardComp);
        },
      );

      return true;
    }
    return false;
  }

  /// Le geste de [card] commence.
  void _launchCard(CardComponent card) {
    _cardsInFlight.add(card);
    onAnimationStateChanged?.call();
  }

  /// Le geste de [card] est fini, ou elle a quitté l'écran avant sa fin. Sans
  /// effet si elle n'était pas en vol, ou plus.
  void landCard(CardComponent card) {
    if (!_cardsInFlight.remove(card)) return;
    onAnimationStateChanged?.call();
    resolvePendingDeaths();
  }

  /// Signer n'est pas jouer une carte (biomes, vague 4, F18) : rien de ce qui
  /// écoute les cartes ne l'entend. Le gain attend que la signature soit écrite.
  bool _signContract(ContractCard contract) {
    if (contract.isPlayed) return false;
    final healed = onSignContract?.call(contract.bearerId);
    if (healed == null) return false;
    dropFromHand(contract);
    _launchCard(contract);
    contract.sign(
      onSigned: () {
        _showContractGain(contract.contract.hero, healed: healed);
        landCard(contract);
      },
    );
    return true;
  }

  /// Montre sur le héros ce qu'il vient de gagner : son chiffre, un soin en PV
  /// vraiment rendus ([healed]). Les ennemis gardent ce qui attend l'impact
  /// d'une carte encore en vol.
  void _showContractGain(ContractGain gain, {required int healed}) {
    final hero = heroCard;
    if (hero == null) return;
    hero.resolvePendingVisualStats();
    final isHeal = gain.kind == ContractGainKind.heal;
    final color = switch (gain.kind) {
      ContractGainKind.heal => const Color(0xFF10B981),
      ContractGainKind.mana => const Color(0xFF38BDF8),
      ContractGainKind.might || ContractGainKind.hits => const Color(0xFFFFBF40),
    };
    hero
      ..buffAnimation('buff')
      ..spawnFloatingText(
        isHeal
            ? hero.l10n.contractHpGain(healed)
            : IntentTexts.contractGain(hero.l10n, gain),
        color,
        hero.pileTop,
      )
      ..spawnDamageParticles(color: color, count: 24);
  }

  /// Ajoute [card] à la main ; un Contrat y reste au bout (biomes, vague 4,
  /// F27).
  void takeInHand(CardComponent card) {
    final end = card is ContractCard
        ? -1
        : handCards.indexWhere((other) => other is ContractCard);
    handCards.insert(end < 0 ? handCards.length : end, card);
  }

  /// Retire [contract] de la main, sans plus le survoler ni le tenir.
  void dropFromHand(ContractCard contract) {
    if (!handCards.remove(contract)) return;
    if (focusedCard == contract) setFocusedCard(null);
    if (hoveredCard == contract) setHoveredCard(null);
    layoutHand();
  }

  /// Rend visibles et audibles les coups mis en attente pendant l'animation,
  /// heros compris, puis les ennemis tombes ou brises, ceux qui entrent et la
  /// fosse.
  /// Idempotent : les entites sans etat en attente ne font rien, ce qui permet
  /// a [resolvePendingDeaths] de le rappeler en filet.
  void resolvePendingHits() {
    heroCard?.resolvePendingVisualStats();
    for (var card in enemyCards) {
      card.resolvePendingVisualStats();
    }
    stateSyncSystem
      ?..showEntrants()
      ..showPit();
  }

  /// Fait mourir les ennemis dont le dernier coup s'est vu ; tant qu'une autre
  /// carte vole, ceux qu'elle frappe attendent le sien.
  void resolvePendingDeaths() {
    if (!isCardAnimating) resolvePendingHits();

    final deadCards = enemyCards
        .where((card) => card.isPendingDeath && !card.awaitsImpact)
        .toList();
    if (deadCards.isEmpty) return;

    for (var card in deadCards) {
      card.die();
      enemyCards.remove(card);
    }
    repositionEnemies();
    onEnemiesSpawned?.call();
    stateSyncSystem?.showRages();
  }

  @override
  Color backgroundColor() => const Color(0xFF1E1E2C);

  /// Les derniers états poussés avant que [onLoad] ne crée [stateSyncSystem]
  /// (A2 : images et métriques d'abord) : le plus récent de chaque sorte, remis
  /// au système à sa création.
  RunState? _pendingState;
  DeckState? _pendingDeckState;
  CombatState? _pendingCombatState;

  void syncState(RunState state) {
    final system = stateSyncSystem;
    if (system == null) {
      _pendingState = state;
    } else {
      system.nextState = state;
    }
  }

  void syncDeck(DeckState deckState) {
    final system = stateSyncSystem;
    if (system == null) {
      _pendingDeckState = deckState;
    } else {
      system.nextDeckState = deckState;
    }
  }

  void syncCombat(CombatState combatState) {
    final system = stateSyncSystem;
    if (system == null) {
      _pendingCombatState = combatState;
    } else {
      system.nextCombatState = combatState;
    }
  }

  void layoutHand() {
    layoutSystem?.layoutHand();
  }

  /// Replace les ennemis ; une fiche ouverte réémet son rectangle s'il a
  /// changé, pour que le panneau suive l'entité (A12, D16).
  void repositionEnemies({bool resized = false}) {
    layoutSystem?.repositionEnemies(resized: resized);
    _reemitInspection();
  }

  void _reemitInspection() {
    final entity = inspected;
    if (entity == null) return;
    if (entity is EnemyCard &&
        (!enemyCards.contains(entity) || !_isAlive(entity))) {
      return;
    }
    if (entity.inspectionRect() != _emittedRect) _emitInspection(entity);
  }

  void handlePlayerTargeting(EnemyCard target, int pointerId) {
    _handlePlayerTargeting(target, pointerId);
  }

  /// L'ordre d'A10 : une carte focalisée garde le toucher ; une signature en
  /// attente reçoit l'ennemi vivant ; sinon l'ennemi vivant ouvre sa fiche,
  /// la garde ou remplace celle d'un autre, et le pointeur est retenu.
  void _handlePlayerTargeting(EnemyCard target, int pointerId) {
    if (currentRunState == null || currentRunState!.isDead || !playerCanAct) {
      return;
    }
    lowerHand();

    if (focusedCard != null) {
      if (focusedCard!.card.data.target == CardTarget.singleEnemy ||
          focusedCard!.card.data.target == CardTarget.allEnemies) {
        final cardToPlay = focusedCard!;
        if (!cardToPlay.canAfford) {
          audio.onMoment(GameMoment.insufficientMana);
          cardToPlay.shakeAnimation();
          return;
        }
        setFocusedCard(null);
        lowerHand();
        bool played = tryPlayCard(cardToPlay, target);
        if (played) {
          return;
        }
      }
      return;
    }

    // Un ennemi mort ou mourant laisse l attente en place et n ouvre rien :
    // l ecran ne verifie pas l ennemi qu on lui rapporte.
    if (!_isAlive(target)) return;

    if (_awaitingEnemyTarget) {
      awaitingEnemyTarget = false;
      onSelectEnemy(target.id);
      return;
    }

    inspect(target);
    _inspectionPointer = pointerId;
  }

  /// Le toucher du héros (§5.10, B113) : une carte focalisée le garde — sur
  /// soi, elle se joue ; toute autre ne fait rien — ; une signature armée
  /// aussi ; sinon, au tour du joueur et la run vivante, sa fiche s'ouvre et
  /// le pointeur est retenu.
  void handleHeroTap(int pointerId) {
    final hero = heroCard;
    if (hero == null) return;
    lowerHand();
    final focused = focusedCard;
    if (focused != null) {
      if (focused.card.data.target == CardTarget.self) {
        if (!focused.canAfford) {
          audio.onMoment(GameMoment.insufficientMana);
          focused.shakeAnimation();
          return;
        }
        setFocusedCard(null);
        lowerHand();
        tryPlayCard(focused, null);
      }
      return;
    }
    if (_awaitingEnemyTarget ||
        currentRunState == null ||
        currentRunState!.isDead ||
        !playerCanAct) {
      return;
    }
    inspect(hero);
    _inspectionPointer = pointerId;
  }

  /// L'appui sur les pastilles d'un ennemi (§5.9) : retenu — et le pointeur
  /// avec lui, que le `Listener` de `GameScreen` ne ferme pas la fiche au même
  /// appui — si aucune carte n'est focalisée ni aucune signature armée.
  bool pressIntentPips(int pointerId) {
    if (focusedCard != null || _awaitingEnemyTarget) return false;
    _inspectionPointer = pointerId;
    return true;
  }

  /// L'appui long sur les pastilles annonce l'infobulle ; jamais sous la
  /// garde, où elle montrerait les vraies valeurs du champion (B15).
  void longPressIntentPips(EnemyCard enemy) {
    if (!_revealGuarded && !_isStaged) _showIntentTooltip(enemy);
  }

  /// Le relâché des pastilles : après un appui long, l'infobulle se retire ;
  /// sinon, un toucher sur l'ennemi.
  void releaseIntentPips(EnemyCard enemy, int pointerId, {required bool long}) {
    if (long) {
      hideIntentTooltip();
    } else {
      _handlePlayerTargeting(enemy, pointerId);
    }
  }

  void _showIntentTooltip(EnemyCard enemy) {
    _tooltipEnemy = enemy.id;
    onIntentTooltip?.call(
      IntentTooltipRequest(enemyId: enemy.id, rect: enemy.pipsScreenRect),
    );
  }

  void hideIntentTooltip() {
    if (_tooltipEnemy == null) return;
    _tooltipEnemy = null;
    onIntentTooltip?.call(null);
  }

  /// La pastille sous la souris : son liseré, et l'infobulle de son ennemi.
  void _refreshPipHover(Offset? pointer) {
    final hovered = hoveredEntity;
    for (final enemy in enemyCards) {
      enemy.hoveredPip = null;
    }
    if (pointer == null || hovered is! EnemyCard) {
      hideIntentTooltip();
      return;
    }
    final pip = hovered.pipAtScreen(pointer);
    hovered.hoveredPip = pip;
    if (pip == null) {
      hideIntentTooltip();
    } else if (_tooltipEnemy != hovered.id) {
      _showIntentTooltip(hovered);
    }
  }

  /// Ouvre la fiche de [entity], ou remplace celle d'une autre ; sans effet si
  /// elle est déjà ouverte. L'état change d'abord ; l'agrandissement ne joue
  /// que sur une entité chargée (spec P-05 vague 1, A11). L'infobulle d'une
  /// intention se retire (§7.4).
  void inspect(CombatEntity entity) {
    if (inspected == entity) return;
    final previous = inspected;
    if (previous != null) _releaseInspected(previous, aboveVeil: false);

    _inspected = entity;
    _setHoveredEntity(null);
    setHoveredCard(null);
    hideIntentTooltip();
    entity.isInspected = true;
    if (entity.isLoaded) entity.animateInspection();
    _inspectionVeil?.show();
    _setMedallionPriority();
    layoutHand();
    _emitInspection(entity);
  }

  /// Ferme la fiche ouverte ; sans effet si aucune ne l'est.
  void closeInspection() => _closeInspection(rereadHover: true);

  /// [rereadHover] faux pour la seule fermeture par `setFocusedCard` : le
  /// survol reprend au prochain mouvement de la souris.
  void _closeInspection({required bool rereadHover}) {
    final entity = inspected;
    if (entity == null) return;
    _inspectionPointer = null;
    _emittedRect = null;
    _inspected = null;
    // Le voile s'efface en même temps que l'entité revient : elle reste
    // au-dessus jusqu'au bout de son retour.
    _releaseInspected(entity, aboveVeil: true);
    _inspectionVeil?.hide();
    _setMedallionPriority();
    layoutHand();
    onInspectionChanged(null);
    if (rereadHover) {
      refreshHover();
      refreshEntityHover();
    }
  }

  /// Le `Listener` de `GameScreen`, à chaque appui du bouton principal, après
  /// Flame dans le même appui : la fiche reste si et seulement si [pointer]
  /// est celui que Flame vient de retenir en l'ouvrant, en la gardant ou en
  /// appuyant sur des pastilles.
  void closeInspectionUnlessOn(int pointer) {
    final kept = _inspectionPointer == pointer;
    _inspectionPointer = null;
    if (!kept) closeInspection();
  }

  /// Après chaque état de combat appliqué : le combat fini ou la phase du
  /// joueur quittée ferment la fiche (B35) ; celle d'un ennemi ferme aussi à
  /// son départ — non celle du héros, qu'aucun état ne nomme.
  void closeInspectionIfStale(CombatState state) {
    final entity = inspected;
    if (entity == null) return;
    final stale = state.isCombatEnded ||
        state.turnPhase != TurnPhase.player ||
        (entity is EnemyCard && !state.enemies.any((e) => e.id == entity.id));
    if (stale) closeInspection();
  }

  /// Rend sa taille et sa bordure à une entité qui n'est plus ouverte ;
  /// [aboveVeil] la garde au-dessus du voile pendant son retour. Une entité
  /// morte garde ses effets de mort (D8) ; une entité non chargée retrouve
  /// ses ornements tout de suite.
  void _releaseInspected(CombatEntity entity, {required bool aboveVeil}) {
    entity.isInspected = false;
    if (entity.isGone) return;
    if (entity.isLoaded) {
      entity.animateInspection(aboveVeil: aboveVeil);
    } else {
      entity.revealOrnaments();
    }
  }

  void _emitInspection(CombatEntity entity) {
    final rect = entity.inspectionRect();
    _emittedRect = rect;
    onInspectionChanged(EntityInspection(
      enemyId: entity is EnemyCard ? entity.id : null,
      rect: rect,
      armorVeil: entity.armorVeil,
    ));
  }

  /// La mise en page du héros au repos, en px réf : pieds en (960, 940), sa
  /// boîte posée sur eux ; nulle sans héros.
  HeroOrnamentLayout? _heroLayoutRef() {
    final hero = heroCard;
    if (hero == null) return null;
    final m = hero.metrics;
    const feet = Offset(960, heroFeetRefY);
    return HeroOrnamentLayout.of(
      feet: feet,
      crown: Offset(feet.dx, feet.dy - m.height),
      silhouette: Rect.fromLTRB(
        feet.dx + m.box.left - m.feetX,
        feet.dy + m.box.top - m.ground,
        feet.dx + m.box.right - m.feetX,
        feet.dy + m.box.bottom - m.ground,
      ),
    );
  }

  /// L'infobulle de [card] se pose du côté opposé à elle, à gauche pour la
  /// carte du milieu, au-delà du médaillon de ce côté (B125).
  CardTooltipAnchor cardTooltipAnchor(CardComponent card) {
    final onLeft = card.originalPosition.x >= size.x / 2 - 1e-6;
    final layout = _heroLayoutRef();
    if (layout == null) return (onLeft: onLeft, medallionEdge: size.x / 2);
    final s = boardUnit.s;
    final center = boardUnit.toScreen(
      layout.medallionCenter(onLeft ? 0 : 1),
      screenWidth: size.x,
    );
    return (
      onLeft: onLeft,
      medallionEdge: onLeft
          ? center.dx - medallionRadius * s
          : center.dx + medallionRadius * s,
    );
  }

  ({SignatureTileState state, int turnsLeft}) _medallionState(
    SignatureInstance signature,
  ) {
    final combat = currentCombatState ?? CombatState();
    final hero = currentRunState?.heroStats;
    final turnsLeft = combat.signatureTurnsLeft(signature.data.id);
    return (
      // L'écran pose l'interactivité à sa reconstruction ; le point unique
      // la ferme dès que la garde se lève, sans attendre (B15).
      state: signatureTileStateOf(
        interactive: _signaturesInteractive && playerCanAct,
        turnsLeft: turnsLeft,
        affordable:
            hero != null && EffectResolver.canAfford(signature.asCard, hero),
        armed: _armedSignatureId == signature.data.id,
      ),
      turnsLeft: turnsLeft,
    );
  }

  /// Relit les médaillons : un par signature de la run, posé sur la
  /// silhouette du héros au repos, jamais sur l'entité agrandie (§6.5).
  void refreshMedallions() {
    final run = currentRunState;
    final layout = _heroLayoutRef();
    final signatures =
        run == null || layout == null || _isStaged ? const <SignatureInstance>[] : run.signatures;
    final same = _medallions.length == signatures.length &&
        [
          for (var i = 0; i < signatures.length; i++)
            identical(_medallions[i].signature, signatures[i]),
        ].every((kept) => kept);
    if (!same) {
      _setHoveredMedallion(null);
      for (final medallion in _medallions) {
        medallion.removeFromParent();
      }
      _medallions
        ..clear()
        ..addAll([
          for (var i = 0; i < signatures.length; i++)
            SignatureMedallion(signatures[i], index: i)..game = this,
        ]);
      addAll(_medallions);
    }
    if (layout == null) return;
    final s = boardUnit.s;
    final combat = currentCombatState ?? CombatState();
    for (final medallion in _medallions) {
      final center = boardUnit.toScreen(
        layout.medallionCenter(medallion.index),
        screenWidth: size.x,
      );
      medallion
        ..position = Vector2(center.dx, center.dy)
        ..scale = Vector2.all(s);
      final (:state, :turnsLeft) = _medallionState(medallion.signature);
      final lines = DisplayedEffectValue.signatureLines(
        medallion.signature,
        hero: run!.heroStats,
        combat: combat,
      );
      medallion.refresh(
        state: state,
        turnsLeft: turnsLeft,
        icon: lines.isEmpty || effectVisuals == null
            ? const IconData(0x2753)
            : effectVisuals!(lines.first.kind).icon,
      );
    }
    _setMedallionPriority();
    if (_lastPointerPos != null) refreshHover();
  }

  void _setMedallionPriority() {
    for (final medallion in _medallions) {
      medallion.priority = inspected == null
          ? GameConstants.priorityMedallion
          : GameConstants.priorityMedallionUnveiled;
    }
  }

  /// Le toucher d'un médaillon, qui relit l'état : inactif ou en recharge,
  /// rien ; sans mana, la secousse et le rappel (l'écran joue le son) ;
  /// sinon le rappel.
  void tapSignature(String signatureId) {
    final medallion =
        _medallions.where((m) => m.signature.data.id == signatureId).firstOrNull;
    if (medallion == null) return;
    switch (_medallionState(medallion.signature).state) {
      case SignatureTileState.inactive:
      case SignatureTileState.recharging:
        break;
      case SignatureTileState.unaffordable:
        medallion.shake();
        onSignatureTap?.call(signatureId);
      case SignatureTileState.armed:
      case SignatureTileState.available:
        onSignatureTap?.call(signatureId);
    }
    // Le rappel peut défocaliser la carte (l'armement d'une signature à cible
    // unique) ; la main se range ensuite dans tous les cas.
    lowerHand();
  }

  Future<void> executeTurn() async {
    if (currentPhase != TurnPhase.player ||
        currentRunState == null ||
        currentRunState!.isDead) {
      return;
    }
    closeInspection();
    audio.onMoment(GameMoment.turnEnd);

    _turnEnded = true;
    currentPhase = TurnPhase.enemy;

    if (isCombatEnded()) {
      onEnemiesDead();
      _turnEnded = false;
      currentPhase = TurnPhase.player;
      return;
    }

    // Un Contrat non signé repart vers son porteur (biomes, vague 4, F27).
    for (final contract in handCards.whereType<ContractCard>().toList()) {
      dropFromHand(contract);
      contract.leave();
    }

    await _playEnemyPhase();
  }

  bool _hasLeft = false;

  /// Une pause de la phase ennemie ; sans fin si l'écran du combat est quitté
  /// entre-temps : rien ne répond plus à la suite.
  Future<void> _pause(int ms) =>
      _whileHere(Future<void>.delayed(Duration(milliseconds: ms)));

  /// Attend [event], sans fin si l'écran du combat est quitté entre-temps.
  Future<void> _whileHere(Future<void> event) async {
    await event;
    if (_hasLeft) await Completer<void>().future;
  }

  Future<void> _playEnemyPhase() async {
    onPhaseChanged(TurnPhase.enemy);
    await _pause(GameConstants.combatDelayEnemyTurnStartMs);

    // La retombée de l'armure ennemie est muette (spec P-05 vague 5, A13,
    // B183) : la première mise à jour de la phase la porte (D3).
    for (final card in enemyCards) {
      if (card.stats.armure > 0) card.suppressArmorChangeAnimation = true;
    }

    // La chaîne du Feu, une vague à la fois : chacune laisse son compte rendu
    // dans l'état, que `StateSyncSystem` montre avant la suivante (spec
    // P-53, §4.10). Après chaque vague, le filet relâche un voisin que sa
    // boule de feu n'a pas atteint : aucun état retenu ne lui survit.
    var wave = onStartEnemyTurn();
    while (wave) {
      await _pause(GameConstants.combatDelayFireWaveMs);
      resolvePendingHits();
      wave = onResolveFireWave();
    }
    onResolveEnemyStatuses();

    await _pause(GameConstants.combatDelayAfterTicksMs);

    // Les marques du héros, après le Feu et le Poison des ennemis (biomes,
    // vague 2, M51), une à la fois : `StateSyncSystem` ne montre que le
    // dernier état d'une image, la pause donne à chaque coup le sien
    // (bestiaire, vague 9, A14).
    while (onStrikeNextMark()) {
      await _pause(GameConstants.combatDelayAfterTicksMs);
    }

    for (final action in onEnemyActions()) {
      final enemy =
          enemyCards.where((card) => card.id == action.enemyId).firstOrNull;

      // Un os n'agit pas : gelé, son Gel se dépense sans rien montrer.
      if (enemy is BoneCard) {
        onResolveEnemyIntent(action.enemyId);
        continue;
      }

      // Un ennemi à scènes frappe en images (biomes, vague 6, W33).
      final scene =
          action.cue == EnemyActionCue.strike ? enemy?.strikeScene() : null;
      if (scene != null) {
        await _whileHere(scene.hit);
      } else if (action.cue == EnemyActionCue.frozen) {
        // Un ennemi gelé ne fonce pas : son action est perdue, et le contrôleur
        // consomme le gel même sans intention (spec P-53, A13).
        enemy?.frozenTurnAnimation();
        await _pause(GameConstants.combatDelayFrozenShakeMs);
      } else if (!action.cue.isSilent) {
        // Un coup annulé ne montre rien : ni élan, ni son (bestiaire, vague 10,
        // A38) ; un reflet sans geste non plus (biomes, vague 5, V8), ni un ennemi
        // étourdi (vague 6, W17).
        var delay = GameConstants.combatDelayEnemyDashMs;
        switch (action.cue) {
          case EnemyActionCue.strike when enemy != null:
            audio.onMoment(GameMoment.enemyAttack, source: enemy.data);
            enemy.dashAnimation();
          case EnemyActionCue.hurlSack when enemy != null:
            // Le sac vole à la place de l'élan ; ses dégâts tombent quand il
            // touche (biomes, vague 3, M72).
            audio.onMoment(GameMoment.enemyAttack, source: enemy.data);
            enemy.hurlSack();
            delay = GameConstants.combatDelaySackFlightMs;
          default:
            enemy?.buffAnimation(action.cue);
        }
        await _pause(delay);
        enemy?.landSack();
      }

      onResolveEnemyIntent(action.enemyId);

      await _pause(GameConstants.combatDelayAfterIntentResolveMs);
      if (scene != null) await _whileHere(scene.end);
    }

    await _pause(GameConstants.combatDelayEnemyTurnEndMs);

    // Le Feu et le Poison du héros se voient sur l'Armure qui lui reste, avant
    // qu'elle ne retombe (biomes, vague 3, M60).
    if (onCloseEnemyPhase()) {
      await _pause(GameConstants.combatDelayAfterTicksMs);
    }

    _turnEnded = false;
    onEndEnemyTurn();
  }

  void resetEnemies() {
    stateSyncSystem?.currentState = null;
    stateSyncSystem?.currentCombatState = null;
  }

  @override
  void onRemove() {
    _hasLeft = true;
    stateSyncSystem?.currentState = null;
    stateSyncSystem?.currentCombatState = null;
    super.onRemove();
  }
}
