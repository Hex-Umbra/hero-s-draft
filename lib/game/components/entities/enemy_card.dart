import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/animation.dart' show Curve, Curves;
import 'package:meta/meta.dart';
import '../../../models/combat_state.dart';
import '../../../models/entity_stats.dart';
import '../../../models/data/enemy_data.dart';
import '../../../models/data/enemy_piece.dart';
import '../../../models/data/enemy_scenes.dart';
import '../../../models/data/sprite_facing.dart';
import '../../../models/enemy_action.dart';
import '../../../models/enemy_instance.dart';
import '../../../services/audio/game_moment.dart';
import '../../game_constants.dart';
import '../../systems/arc_layout.dart';
import '../../systems/armor_veil.dart';
import '../../systems/board_unit.dart';
import '../../systems/cancel_rules.dart';
import '../../systems/champion_reveal.dart';
import '../../systems/enemy_gaze.dart';
import '../../systems/hud_layout.dart';
import '../../systems/inspection_fit.dart';
import '../../systems/intent_texts.dart';
import '../../systems/mechanism_pips.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/phase_rules.dart';
import '../../systems/piece_rules.dart';
import '../../systems/sack_rules.dart';
import '../../systems/scene_rules.dart';
import '../../systems/sprite_metrics.dart';
import '../../systems/status_readout.dart';
import '../visual_effects/board_shout.dart';
import '../visual_effects/champion_aura.dart';
import '../visual_effects/debris_burst.dart';
import '../visual_effects/frost_shell.dart';
import '../visual_effects/piece_stack.dart';
import '../visual_effects/sack_throw.dart';
import '../visual_effects/scene_stage.dart';
import '../visual_effects/silhouette_fx.dart';
import '../effect_icon.dart';
import 'combat_entity.dart';
import 'enemy_crest.dart';
import 'mechanism_board.dart';
import 'toll_counter.dart';

/// Les statuts d'un ennemi, montrés et cachés sous « +N ».
typedef StatusSplit = ({List<StatusReadout> shown, List<StatusReadout> hidden});

/// Un ennemi sur le plateau, nu sur le sol (spec P-05 vague 3 bis, §6.1) : sa
/// créature, et au-dessus de sa tête sa pile — intention, marque du tier,
/// barre, statuts. Celle d'un boss est en haut de l'écran (`BossCard`).
class EnemyCard extends CombatEntity with TapCallbacks {
  EnemyCard({
    required this.instance,
    required super.metrics,
    required this.onTapEnemy,
    required this.markPath,
    required this.markPixels,
  })  : _armorPeak = instance.stats.armure,
        _shownPhase = instance.phaseIndex;

  EnemyInstance instance;

  /// La phase que l'écran montre : celle de [instance], sauf sur un ennemi
  /// mort au coup qui l'a fait passer, qui garde la sienne (A14, B195).
  int _shownPhase;

  /// La couleur du cri d'un passage, celle du Brise-armure (A17).
  static const Color _shoutColor = Color(0xFFFF6E40);

  /// Le vert mousse du texte d'une Armure brisée (bestiaire, vague 10, B315).
  static const Color _brokenColor = Color(0xFF81C784);

  /// La marque du tier et sa taille en pixels de cadre, lues à la naissance
  /// (D6) : l'arc lit la pile avant le chargement. Nulle pour un boss, qui
  /// n'a pas de tier.
  final String? markPath;
  final Size markPixels;

  /// Le toucher de l'ennemi, n'importe où dans sa zone, avec le pointeur de
  /// l'appui : `HerosDraftGame` le retient quand il ouvre ou garde une fiche.
  final void Function(EnemyCard enemy, int pointerId) onTapEnemy;

  late final EnemyStackLayout stackLayout =
      EnemyStackLayout.of(crown: Offset.zero, markPixels: markPixels);
  Crest? _crest;

  /// Le compte de sa cloche ; nul s'il n'en porte pas.
  TollCounter? _tollCounter;

  /// Ce que ses mécanismes montrent sur le plateau ; vide sans eux.
  List<MechanismBoard> _boards = const [];

  /// Ce que l'arc garde au-dessus de sa couronne, en px réf.
  double get arcStack =>
      EnemyStackLayout.stackFor(markPixels) + (data.bearsLaw ? lawRoom : 0);

  /// Vrai pour un ennemi qui naît en se relevant de sa chute.
  bool isRising = false;

  /// Vrai pour un boss, que l'arc garde au centre.
  bool get holdsCenter => false;

  /// Vrai si l'arc le place ; un os et une partie suivent leur porteur.
  bool get isOnArc => true;

  /// Les rangs de profondeur qu'il occupe à partir du sien.
  int get depthSlots => 1;

  /// Son emprise sur l'arc s'il regardait vers [gaze].
  ArcEntity arcEntity(SpriteFacing gaze) {
    final metrics = metricsLooking(gaze);
    return ArcEntity(
      left: metrics.left.toDouble(),
      right: metrics.right.toDouble(),
      height: metrics.height.toDouble(),
      stack: arcStack,
      scale: growth,
    );
  }

  @override
  bool get isPlayer => false;
  @override
  String get spritePath => _worn.spritePath;
  @override
  String get shadowPath => _worn.shadowPath;

  ({String spritePath, String shadowPath}) get _worn =>
      data.spriteAt(_shownPhase, heroClass: game.heroClass);

  /// Où regarde le sprite montré, tel qu'il est dessiné.
  SpriteFacing get drawnFacing => data.facingAt(_shownPhase);

  /// Où l'ennemi regarde (biomes, vague 3, M63) ; nul jusqu'à sa première place
  /// sur l'arc.
  SpriteFacing? get gaze => _gaze;
  SpriteFacing? _gaze;

  /// Ses mesures s'il regardait vers [gaze].
  SpriteMetrics metricsLooking(SpriteFacing gaze) =>
      metricsWhen(mirrored: isMirrored(drawnFacing, gaze));

  /// Le tourne vers [gaze], d'un coup. `LayoutSystem.repositionEnemies` est le
  /// seul à l'appeler.
  void look(SpriteFacing gaze) {
    _gaze = gaze;
    turnSprite(mirrored: isMirrored(drawnFacing, gaze));
  }

  String get id => instance.id;
  EnemyData get data => instance.data;
  @override
  EntityStats get stats => instance.stats;

  /// [instance] à la phase montrée : ce que lisent l'encoche et l'icône.
  EnemyInstance get _shown => instance.phaseIndex == _shownPhase
      ? instance
      : instance.copyWith(phaseIndex: _shownPhase);

  /// Ses pièces de décor à l'écran, dans l'ordre du dessin (biomes, vague 3,
  /// E23).
  List<EnemyPiece> _shownPieces = const [];

  /// Son sac en vol, et vrai tant qu'il n'est plus dans ses mains : du départ
  /// jusqu'à ce que l'état montre l'or parti.
  SackFlight? _sackFlight;
  bool _sackAway = false;

  bool isSelected = false;
  bool isDead = false;
  bool isPendingDeath = false;
  EnemyInstance? _pendingVisualInstance;
  bool _pendingFireDamage = false;
  bool _holdingVisualStats = false;

  /// Vrai tant que l'état reçu attend l'impact — d'une carte, d'une boule de
  /// feu — pour se montrer : ceux que son passage fait entrer attendent avec
  /// lui (bestiaire, vague 10, A19).
  bool get awaitsImpact =>
      _holdingVisualStats || _pendingVisualInstance != null;

  /// Vrai : la prochaine mise à jour de l'état ne montre pas la variation de
  /// l'armure — la retombée du début de phase est muette (spec P-05 vague 5,
  /// A13, B183). `updateStats` le lit puis le remet à faux.
  bool suppressArmorChangeAnimation = false;
  bool _pendingSuppressArmorChange = false;

  /// Le plus haut montant d'armure atteint depuis qu'elle est tombee a 0 : le
  /// plein du voile de la barre de PV (`ArmorVeil`).
  int _armorPeak;

  StatusSplit _statuses = (shown: const [], hidden: const []);

  /// La marque du champion que la sélection promène (spec P-05 vague 7,
  /// B13) : nulle hors d'elle, où la marque suit l'état (`isChampion`).
  bool? _revealMark;
  double _markPulse = 0;

  /// Les valeurs d'escorte que le champion montre jusqu'à sa croissance
  /// (B14, B222) : nulles, les siennes.
  EscortView? _escort;

  /// La taille de la créature : ×1, sauf le champion, que la sélection
  /// grandit (B17) ; l'arc compte son emprise, la pile garde sa taille.
  double get growth => _growth;
  double _growth = 1;
  set growth(double value) {
    if (value == _growth) return;
    _growth = value;
    if (isLoaded) refreshRestScale();
  }

  /// La marque du champion (B5) — anneau, couronne, aura — portée par cet
  /// ennemi vivant : nulle s'il n'en porte pas, sinon l'impulsion de l'arrêt
  /// de la roulette, de 0 à 1. Elle part avec lui (B8).
  double? get championMarkPulse =>
      !isDead && (_revealMark ?? instance.isChampion) ? _markPulse : null;

  /// Pose ou retire la marque que la sélection promène, [pulse] à l'arrêt.
  void showRevealMark({required bool marked, double pulse = 0}) {
    _revealMark = marked;
    _markPulse = pulse;
    _refreshChampionMark();
  }

  /// Montre les valeurs de [escort], ou, nulles, les siennes : la croissance
  /// les remplace par son renfort (B14).
  void showEscort(EscortView? escort) {
    _escort = escort;
    _refreshHealthBar();
    refreshIntent();
  }

  /// La sélection finie : la marque suit l'état, les valeurs sont les siennes.
  void endReveal() {
    _revealMark = null;
    _markPulse = 0;
    _refreshChampionMark();
    showEscort(null);
  }

  void _refreshChampionMark() {
    if (_crest case final EnemyCrest crest) {
      crest.championPulse = championMarkPulse;
    }
  }

  /// Les marques des soutiens qui visent cet ennemi (A19), que
  /// `StateSyncSystem.refreshSupportMarks` lit sur le plateau.
  void showSupportMarks(List<SupportMark> marks) =>
      _crest?.setSupportMarks(marks);

  /// Le facteur de l'arc. Un ennemi à scènes y échappe : elles se jouent à
  /// l'échelle de l'arène, celle du héros que ses coups visent (biomes, vague 6,
  /// W32).
  double get _arcK => data.scenes == null ? game.boardK : 1;

  @override
  double get restScale => game.boardUnit.s * _arcK * _growth;

  @override
  double get pileHeight =>
      stackLayout.stack + (instance.forbiddenType == null ? 0 : lawRoom);

  @override
  List<Rect> get ornamentRects =>
      _crest?.zoneRects ?? [stackLayout.bar, stackLayout.mark];

  @override
  double get inspectionScaleFactor => inspectionFactor(
        height: metrics.height.toDouble(),
        feetY: restPosition.y / game.boardUnit.s,
        k: _arcK,
        guard: game.boardGuard,
      );

  @override
  Vector2 get restFeet => restPosition;

  @override
  double get armorVeil =>
      ArmorVeil.fraction(armor: stats.armure, peak: _armorPeak);

  @override
  bool get isGone => isDead;

  @override
  int get restPriority => GameConstants.priorityEnemyDepthBase + _depth;

  /// Les pastilles d'intention à l'écran ; leur bande sous la marque tant
  /// qu'elles ne sont pas dessinées.
  Rect get pipsScreenRect => ornamentToScreen(
        _crest?.pipsBounds ??
            Rect.fromLTRB(0, stackLayout.pipsTop, 0, stackLayout.pipsBottom),
      );

  /// La pastille sous [screen], ou nulle — ses ornements masqués, aucune.
  int? pipAtScreen(Offset screen) {
    final crest = _crest;
    if (crest == null || !ornaments.isVisible) return null;
    return crest.pipAt(ornamentFromScreen(screen));
  }

  /// La pastille survolée prend le liseré de l'infobulle (§6.4).
  set hoveredPip(int? index) => _crest?.hoveredPip = index;

  bool _pipPress = false;
  bool _longPress = false;

  /// Les pieds que l'arc donne à l'ennemi (§5.3).
  Vector2 restPosition = Vector2.zero();

  /// Les pieds vers lesquels l'ennemi va : chaque placement s'ajoute à la
  /// position par écart relatif, si bien qu'une secousse en vol, qui revient
  /// à 0, ne fausse jamais l'arrivée (ADR-121, point 6).
  Vector2 _headingTo = Vector2.zero();
  int _depth = 0;

  /// L'échelle de repos du dernier placement : un glissement qui ne la change
  /// pas laisse l'échelle au sursaut en cours, qu'une écriture fausserait.
  double? _placedScale;

  /// Les glissements en cours vers [restPosition].
  int _glides = 0;

  /// Pose les pieds et le rang de profondeur que l'arc donne à l'ennemi ;
  /// [glide] vrai, il y glisse, et à son échelle si elle change, au lieu d'y
  /// sauter — sauf à sa première place. `LayoutSystem.repositionEnemies` est
  /// le seul à l'appeler.
  void place(Vector2 feet, {required int depth, bool glide = false}) {
    final glides = glide && isLoaded;
    final delta = feet - _headingTo;
    restPosition = feet.clone();
    _headingTo = feet.clone();
    if (glides && !delta.isZero()) {
      _glides++;
      add(
        MoveEffect.by(
          delta,
          EffectController(
            duration: GameConstants.arcGlideSeconds,
            curve: Curves.easeOutCubic,
          ),
          onComplete: () {
            _glides--;
            // Les voisins ont bougé sous un pointeur peut-être immobile.
            game.refreshEntityHover();
          },
        ),
      );
    } else {
      position += delta;
    }
    _depth = depth;
    priority = layerPriority;
    if (!glides) {
      refreshRestScale();
    } else if (_placedScale != restScale) {
      ornaments.scale = Vector2.all(game.boardUnit.s / restScale);
      glideToBaseScale();
      refreshFiltering();
    }
    _placedScale = restScale;
    if (isHovered && isLoaded) _openDrawer();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Le tiroir ouvert suit l'ennemi qui glisse, sans se recomposer.
    if (_glides > 0 && isHovered) {
      final (:origin, :scale, layout: _) = drawerFrame;
      game.statusDrawer.follow(this, origin: origin, scale: scale);
    }
  }

  @override
  void refreshBorderVisuals() => _refreshBorderVisuals();

  @override
  Future<void> onLoad() async {
    mountSilhouette();
    _mountScenes();
    _crest = mountCrest();
    _refreshPieces();
    if (instance.cardsToToll != null) {
      game.add(_tollCounter = TollCounter(this));
    }
    _mountBoards();
    add(ChampionAura());
    _refreshChampionMark();
    refreshRestScale();
    refreshFiltering();
    _refreshHealthBar();
    refreshIntent();
    _refreshStatuses();
    _refreshBorderVisuals();
    game.stateSyncSystem?.refreshSupportMarks();
    if (isRising) _rise();
  }

  /// Ses scènes en images ; nulles s'il n'en a pas.
  SceneStage? _stage;

  void _mountScenes() {
    final scenes = data.scenes;
    if (scenes == null) return;
    final stage = _stage = SceneStage(scenes, owner: this);
    // La scène d'ouverture le trouve à l'image où il va être saisi (W34).
    if (game.isStaged && stage.has(SceneMoment.seize)) {
      stage.rest(SceneMoment.seize, isStill: true);
    } else {
      stage.rest(SceneRules.restOf(instance));
    }
    silhouette
      ..backdrop = (() => stage.backdrop)
      ..isRingable = (() => stage.isPosing);
    game
      ..sceneStage = stage
      ..add(stage);
  }

  /// Joue ce qui le mène, debout et à découvert, à la pose de son état.
  void takeStance() => _stage
    ?..react(
      SceneRules.between(
        instance.copyWith(isGuarded: false, stunTurns: 0),
        instance,
      ),
    )
    ..rest(SceneRules.restOf(instance));

  /// Joue ce que l'état [next] change à sa pose, et décode d'avance le coup
  /// qu'il annonce.
  void _refreshScenes(EnemyInstance before, EnemyInstance next) {
    final stage = _stage;
    if (stage == null) return;
    stage.react(SceneRules.between(before, next));
    final rest = SceneRules.restOf(next);
    if (rest != SceneRules.restOf(before)) stage.rest(rest);
    final announced = next.effectiveIntent?.scene;
    if (announced != null && !next.losesAction) {
      stage.prepare(SceneRules.strikeOf(next, announced).first);
    }
  }

  /// Joue son coup en images, à la place de l'élan (W33) : [hit] s'achève à
  /// l'instant où tombe celui de la règle, son son avec lui, et [end] quand il
  /// a repris sa pose. Rien ne garde trace d'un coup déjà joué : le rejouer
  /// rejoue la scène entière. Retiré en pleine scène, les deux s'achèvent, sans
  /// un son. Nul s'il n'a pas la scène, ou si le système
  /// réduit les animations : il s'élance alors comme un autre.
  ({Future<void> hit, Future<void> end})? strikeScene() {
    final stage = _stage;
    final scene = instance.effectiveIntent?.scene ?? SceneMoment.attack;
    if (stage == null || !stage.has(scene) || game.reducesAnimations) {
      return null;
    }
    final hit = Completer<void>();
    final end = stage.play(
      SceneRules.strikeOf(instance, scene),
      onHit: () {
        if (!stage.hasLeft) {
          game.audio.onMoment(GameMoment.enemyAttack, source: data);
        }
        hit.complete();
      },
    );
    return (hit: hit.future, end: end);
  }

  void _mountBoards() {
    _boards = MechanismBoard.of(this);
    game.addAll(_boards);
  }

  void _dropBoards() {
    final boards = _boards;
    _boards = const [];
    for (final board in boards) {
      board.leave();
    }
  }

  /// Crée ce que l'ennemi montre de son état et le pose à sa place : ici, sa
  /// pile, sur sa couronne. Nul s'il ne montre rien.
  Crest? mountCrest() {
    final crest = EnemyCrest(
      layout: stackLayout,
      mark: Sprite(game.images.fromCache(markPath!)),
      markPixels: markPixels,
    );
    ornaments.add(crest);
    return crest;
  }

  /// La marque se filtre à son échelle physique, `2·s·dpr` (§5.1).
  @override
  void refreshFiltering() {
    super.refreshFiltering();
    final unit = game.boardUnit;
    if (_crest case final EnemyCrest crest) {
      crest.setMarkFiltering(
        BoardUnit.crispAt(markPixelScale * unit.s * unit.devicePixelRatio)
            ? FilterQuality.none
            : FilterQuality.medium,
      );
    }
  }

  void _refreshHealthBar() {
    final currentPv = _escort?.currentPv ?? stats.currentPv;
    final maxPv = _escort?.maxPv ?? stats.maxPv;
    _crest?.bar.setValues(
      currentPv: currentPv,
      maxPv: maxPv,
      armor: stats.armure,
      veil: ArmorVeil.fraction(armor: stats.armure, peak: _armorPeak),
      text: '$currentPv/$maxPv',
      notches: PhaseRules.notchFractions(_shown),
    );
  }

  /// Montre les pièces de décor de la phase montrée, de l'abri et du sac ;
  /// celles que la phase ôte tombent.
  void _refreshPieces() {
    // Sans sa pile, l'ennemi n'est pas encore monté.
    if (_crest == null || data.pieces.isEmpty) return;
    final before = _shownPieces;
    _shownPieces = PieceRules.shown(_shown, sackAway: _sackAway);
    silhouette.pieces.show(
      data.pieces,
      shown: _shownPieces,
      falling: PieceRules.falling(before, _shownPieces, phase: _shownPhase),
      spriteOf: (path) => Sprite(game.images.fromCache(path)),
    );
    // Une cage change sous un pointeur peut-être immobile.
    if (isLoaded) game.refreshEntityHover();
  }

  /// Le rectangle visible de [piece], dans le repère de l'ennemi.
  Rect _visibleRectOf(EnemyPiece piece) {
    final image = game.metricsOf(piece.path);
    final drawn = metricsWhen(mirrored: false);
    final rect = image.box.shift(
      PieceStack.originOf(
        piece,
        width: image.canvasWidth,
        height: image.canvasHeight,
        feet: Offset(drawn.feetX.toDouble(), drawn.ground.toDouble()),
      ),
    );
    return isTurned
        ? Rect.fromLTRB(
            size.x - rect.right,
            rect.top,
            size.x - rect.left,
            rect.bottom,
          )
        : rect;
  }

  @override
  Iterable<Rect> get pieceRects => [
        for (final piece in _shownPieces)
          if (piece.layer == PieceLayer.front) _visibleRectOf(piece),
      ];

  /// Relit les pastilles de l'intention montrée, et sa loi.
  void refreshIntent() {
    final crest = _crest;
    if (crest == null) return;
    final escort = _escort;
    final intent =
        escort == null ? instance.effectiveIntent : escort.effectiveIntent;
    final pips = [
      ...IntentPips.of(
        intent,
        skipped: intent != null && instance.losesAction,
        stunned: instance.isStunned ? instance.data : null,
        l10n: l10n,
        burial: game.gravePit.burialOf(id),
      ),
      ...MechanismPips.of(instance, l10n),
    ];
    crest.setIntent(
      pips,
      hoverColor: IntentPips.frameColorOf(instance, pips),
    );
    crest.law = switch (instance.forbiddenType) {
      null => null,
      final type => IntentTexts.law(l10n, type),
    };
  }

  void _refreshStatuses() {
    final readout =
        StatusReadout.of(stats, game.chargeCatalog, l10n, activeLocale);
    _statuses = splitStatuses(
      (
        left: [
          ...readout.left,
          ...StatusReadout.ofLoot(
            instance.loot,
            l10n,
            returned: SackRules.bears(instance),
          ),
        ],
        right: readout.right,
      ),
      // L'abri en tête, jamais sous « +N » : il dit de ne pas frapper.
      traits: [
        ?StatusReadout.ofShelter(instance, l10n),
        ...StatusReadout.ofTraits(
          instance,
          game.chargeCatalog,
          l10n,
          activeLocale,
        ),
      ],
      phase: StatusReadout.ofPhase(_shown, activeLocale),
    );
    _crest?.setStatuses(_statuses.shown, _statuses.hidden.length);
    if (isHovered) _openDrawer();
  }

  /// Les statuts à montrer sous la barre et ceux que le tiroir garde.
  StatusSplit splitStatuses(
    ({List<StatusReadout> left, List<StatusReadout> right}) readout, {
    required List<StatusReadout> traits,
    required StatusReadout? phase,
  }) =>
      statusIcons(readout, traits: traits, phase: phase);

  /// Survolé, l'ennemi ouvre ses statuts cachés (A20).
  @override
  void setHovered(bool hovered) {
    super.setHovered(hovered);
    if (hovered) {
      _openDrawer();
    } else {
      game.statusDrawer.hideFor(this);
    }
  }

  void _openDrawer() {
    final hidden = _statuses.hidden;
    if (hidden.isEmpty || !ornaments.isVisible) {
      game.statusDrawer.hideFor(this);
      return;
    }
    final (:layout, :origin, :scale) = drawerFrame;
    game.statusDrawer.show(
      owner: this,
      origin: origin,
      scale: scale,
      panel: layout.drawer(hidden.length),
      iconCenters: layout.drawerIconCenters(hidden.length),
      entries: hidden,
      onTap: (pointerId) => onTapEnemy(this, pointerId),
    );
  }

  /// La mise en page du tiroir des statuts cachés et son repère à l'écran.
  ({CrestLayout layout, Vector2 origin, double scale}) get drawerFrame =>
      (layout: stackLayout, origin: crown, scale: game.boardUnit.s);

  String _brokenNameOf(String chargeId) =>
      game.chargeCatalog[chargeId]?.brokenName(activeLocale) ?? '';

  /// [fireDamage] suit l'etat retenu jusqu'a son application : un etat plus
  /// recent qui le remplace garde les degats du Feu qu'il contient.
  /// [suppressArmorChangeAnimation] suit le meme chemin : lu et remis a faux a
  /// l'entree, cumule tant que l'etat est retenu.
  void updateStats(EnemyInstance newInstance, {bool fireDamage = false}) {
    final suppress = suppressArmorChangeAnimation;
    suppressArmorChangeAnimation = false;
    if (game.isCardAnimating || _holdingVisualStats) {
      _pendingVisualInstance = newInstance;
      _pendingFireDamage = _pendingFireDamage || fireDamage;
      _pendingSuppressArmorChange = _pendingSuppressArmorChange || suppress;
    } else {
      _applyInstance(
        newInstance,
        fireDamage: fireDamage,
        suppressArmorChange: suppress,
      );
    }
  }

  /// Fait differer `updateStats`, comme pendant l'animation d'une carte,
  /// jusqu'a `resolvePendingVisualStats` : le voisin d'une explosion attend
  /// sa boule de feu (spec P-53, §5.2, F-a).
  void holdVisualStats() {
    _holdingVisualStats = true;
  }

  /// Applique ce qui attendait et cesse de retenir. Sans rien en attente, ne
  /// fait rien d'autre : appelable deux fois sans effet double.
  void resolvePendingVisualStats() {
    _holdingVisualStats = false;
    final pending = _pendingVisualInstance;
    if (pending != null) {
      final fireDamage = _pendingFireDamage;
      final suppressArmorChange = _pendingSuppressArmorChange;
      _pendingVisualInstance = null;
      _pendingFireDamage = false;
      _pendingSuppressArmorChange = false;
      _applyInstance(
        pending,
        fireDamage: fireDamage,
        suppressArmorChange: suppressArmorChange,
      );
    }
  }

  /// Montre qu'il perd ses derniers PV, à l'impact comme tout coup : l'état l'a
  /// déjà retiré du plateau (biomes, vague 2, C32).
  void showLastBlow({bool fireDamage = false}) {
    suppressArmorChangeAnimation = true;
    updateStats(
      instance.copyWith(
        stats: stats.copyWith(
          currentPv: 0,
          armure: 0,
          lastActionWasCrit: false,
        ),
      ),
      fireDamage: fireDamage,
    );
  }

  /// L'unique application d'un etat a l'ennemi, que `updateStats` la joue tout
  /// de suite ou que `resolvePendingVisualStats` la rejoue apres l'impact.
  /// Le passage de phase s'y montre, avec l'impact, par la différence entre
  /// la phase montrée et celle de l'état, vivant seulement (A14) : le sprite
  /// d'abord, pour que le coup se joue sur la créature neuve, puis le cri, et
  /// dessous ce que dit l'Armure qui casse ; l'icône et l'encoche suivent la
  /// phase montrée. Une éclosion change d'abord la créature ([_hatchInto]).
  void _applyInstance(
    EnemyInstance next, {
    bool fireDamage = false,
    bool suppressArmorChange = false,
  }) {
    if (next.data.id != data.id) _hatchInto(next);
    final before = instance;
    final phase = PhaseRules.shownPhase(shown: _shownPhase, applied: next);
    final passage = phase > _shownPhase;
    final worn = spritePath;
    _shownPhase = phase;
    final swapped = spritePath != worn;
    if (swapped) _wearPhaseSprite();
    final bumped = triggerHitReactions(
      stats,
      next.stats,
      poisonDamage: game.currentPhase == TurnPhase.enemy &&
          stats.statuses.any((s) => s.id == 'poison'),
      fireDamage: fireDamage,
      suppressArmorChange: suppressArmorChange,
    );
    // Le sursaut du coup mène l'ennemi à son échelle neuve ; sans lui, il y
    // glisse.
    if (swapped && !bumped) glideToBaseScale();
    if (passage) _shout();
    if (CancelRules.gaveWay(instance, next)) _sayBroken(next);
    if (next.bell.tolls > instance.bell.tolls) _toll(next);
    _tollCounter?.show(next);
    refreshChargeVisuals(stats, next.stats);
    _armorPeak = ArmorVeil.nextPeak(
      peak: _armorPeak,
      oldArmor: stats.armure,
      newArmor: next.stats.armure,
    );
    final stolen = next.loot - instance.loot;
    if (stolen != 0) _sackAway = false;
    if (stolen > 0) {
      _floatGold(l10n.floatGoldLost(stolen));
    } else if (stolen < 0) {
      _floatReturned(SackRules.returnedOnBurst(instance.loot));
    }
    instance = next;
    _refreshHealthBar();
    refreshIntent();
    _refreshStatuses();
    _refreshPieces();
    _refreshScenes(before, next);
    for (final board in _boards) {
      board.show(before, next);
    }
    // Les marques se lisent sur l'état d'un autre ennemi que celui qui les
    // porte : chaque état appliqué les relit toutes.
    game.stateSyncSystem?.refreshSupportMarks();
  }

  /// L'or qui change de main, au haut de la pile du héros.
  void _floatGold(String text) {
    final hero = game.heroCard;
    hero?.spawnFloatingText(text, const Color(0xFFFFD54F), hero.pileTop);
  }

  /// L'or que son sac rend au héros (biomes, vague 3, M65) ; rien à 0.
  void _floatReturned(int gold) {
    if (gold > 0) _floatGold(l10n.floatGoldReturned(gold));
  }

  /// L'éclosion (bestiaire, vague 10, A36) : l'espèce de [next] à sa première
  /// phase, ses PV pris tels quels, pour que le reste de l'état se montre sans
  /// « + PV » ni cri. L'ennemi glisse à son échelle neuve.
  void _hatchInto(EnemyInstance next) {
    final worn = spritePath;
    _shownPhase = 0;
    _shownPieces = const [];
    if (_crest != null) silhouette.pieces.clear();
    instance = instance.copyWith(
      data: next.data,
      phaseIndex: 0,
      stats: stats.copyWith(
        maxPv: next.stats.maxPv,
        currentPv: next.stats.currentPv,
      ),
    );
    // Ses mécanismes sont ceux de l'espèce neuve.
    if (_crest != null) {
      _dropBoards();
      _mountBoards();
    }
    if (spritePath == worn) return;
    _wearPhaseSprite();
    glideToBaseScale();
  }

  /// La créature de la phase montrée prend la place de l'autre, sur les mêmes
  /// pieds, et l'arc se replace, son sens relu (A13, B104, B184, M63) : ses
  /// métriques changent la couronne, donc la barre, l'encoche, les statuts, le
  /// masque et le contour ; la fiche ouverte suit par le rectangle que l'arc
  /// réémet.
  /// L'arc pose l'échelle neuve d'un coup : l'ennemi garde celle qui se
  /// voyait, pour aller à la neuve sans saut.
  void _wearPhaseSprite() {
    final shown = scale.clone();
    wearSprite(game.metricsOf(spritePath));
    game.repositionEnemies();
    scale = shown;
  }

  /// Le cri du passage, l'icône de la phase devant (A17), sur la créature,
  /// entre sa couronne et son centre : au-dessus des dégâts du coup. Une phase
  /// muette n'en pousse pas (vague 10, A37).
  void _shout() {
    final phase = data.phases[_shownPhase - 1];
    if (phase.isMute) return;
    spawnFloatingText(
      '${phase.icon} ${phase.shoutOf(activeLocale)}',
      _shoutColor,
      (crown + bodyCenter) / 2,
    );
  }

  /// Le glas de [next] (biomes, vague 2, C31, C46) : la cloche balance, l'ennemi
  /// s'élance, l'écran tremble, et le cri dit les PV vraiment perdus, ou le
  /// glas seul si l'Armure a tout pris. Gelé, il ne s'élance pas : la cloche
  /// sonne sans lui.
  void _toll(EnemyInstance next) {
    if (data.swingAt(_shownPhase) case final swing?) {
      silhouette.swing(
        SwingingPart(
          part: Sprite(game.images.fromCache(swing.swingPath)),
          still: Sprite(game.images.fromCache(swing.stillPath)),
          pivot: game.metricsOf(swing.swingPath).hangPoint,
        ),
      );
    }
    if (!next.losesAction) dashAnimation();
    game.audio.onMoment(GameMoment.enemyAttack, source: data);
    game.shake.jolt(hudCqw * game.hudUnit);
    if (game.heroCard case final hero?) {
      game.add(
        DebrisBurst(
          position: (hero.crown + hero.bodyCenter) / 2,
          unit: game.hudUnit,
          colors: DebrisBurst.stone,
          count: 16,
          force: 1.1,
        ),
      );
    }
    final lost = next.bell.lastHpLost;
    game.add(
      BoardShout(
        lost > 0 ? l10n.tollShoutHp(lost) : l10n.tollShout,
        top: BoardShout.bossTop,
        hold: 1.6,
      ),
    );
  }

  /// Ce que dit l'intention de [next], son Armure brisée (vague 10, B315) : un
  /// cran sous le cri d'une phase, qu'un même coup peut pousser.
  void _sayBroken(EnemyInstance next) {
    spawnFloatingText(
      next.currentIntent!.brokenOf(activeLocale)!,
      _brokenColor,
      (crown + bodyCenter) / 2 +
          Vector2(0, GameConstants.floatingTextFontSizeStandard * 1.5),
    );
  }

  /// Fiche ouverte ou ennemi choisi : le contour ambre et son halo ; cible
  /// possible : le contour cyan ; au repos, rien (B107, §5.8).
  void _refreshBorderVisuals() {
    final amber = isInspected || isSelected;
    silhouette
      ..outline = amber
          ? SilhouetteOutline.amber
          : _isHighlighted
              ? SilhouetteOutline.cyan
              : SilhouetteOutline.none
      ..amberHalo = amber;
  }

  void setSelection(bool selected) {
    isSelected = selected;
    if (!isLoaded) return;
    _refreshBorderVisuals();
  }

  bool _isHighlighted = false;

  void setHighlight(bool highlight) {
    if (_isHighlighted == highlight) return;
    _isHighlighted = highlight;
    if (!isLoaded) return;
    _refreshBorderVisuals();
  }

  @override
  void dashAnimation({bool isDownward = true}) {
    super.dashAnimation(isDownward: isDownward);
  }

  /// Lance son sac sur le héros, à la place de l'élan (biomes, vague 3, M72) :
  /// il part d'où ses mains le tenaient, qui restent vides. [landSack] le
  /// reçoit.
  void hurlSack() {
    final hero = game.heroCard;
    final images = data.sack?.images;
    if (hero == null || images == null) {
      dashAnimation();
      return;
    }
    final held =
        _shownPieces.where((piece) => piece.readsLoot).lastOrNull;
    final from = held == null
        ? bodyCenter
        : absolutePositionOf(_visibleRectOf(held).center.toVector2());
    _sackAway = true;
    _refreshPieces();
    game.add(
      _sackFlight = SackFlight(
        sack: Sprite(game.images.fromCache(images.thrownPath)),
        from: from,
        to: hero.bodyCenter,
        fromScale: absoluteScale.x,
        toScale: hero.restScale,
        filterQuality: sprite.paint.filterQuality,
      ),
    );
  }

  /// Le sac touche le héros, à l'instant de ses dégâts : l'écran tremble, des
  /// pièces jaillissent, et le sac crevé reste au sol, devant le lanceur, du
  /// côté d'où il venait. Rien sans sac en vol.
  void landSack() {
    final flight = _sackFlight;
    final hero = game.heroCard;
    final images = data.sack?.images;
    if (flight == null || hero == null || images == null) return;
    _dropFlight();
    game.shake.jolt(1.2 * hudCqw * game.hudUnit);
    final burst = Sprite(game.images.fromCache(images.burstPath));
    final pixelScale = (absoluteScale.x + hero.restScale) / 2;
    final body = hero.silhouetteRect;
    final reach = burst.srcSize.x * pixelScale / 2;
    game.addAll([
      DebrisBurst(
        position: hero.bodyCenter,
        unit: game.hudUnit,
        colors: DebrisBurst.gold,
        count: 18,
        force: 1.1,
      ),
      BurstSack(
        sack: burst,
        position: Vector2(
          flight.from.x < hero.feet.x ? body.left - reach : body.right + reach,
          (feet.y + hero.feet.y) / 2,
        ),
        pixelScale: pixelScale,
        filterQuality: sprite.paint.filterQuality,
      ),
    ]);
  }

  void _dropFlight() {
    _sackFlight?.removeFromParent();
    _sackFlight = null;
  }

  void buffAnimation(EnemyActionCue cue) {
    final effectIcon = EffectIcon(
      iconType: cue == EnemyActionCue.guard ? 'defend' : 'buff',
      position: pileTop,
    );
    effectIcon.priority = GameConstants.priorityFloatingText;
    game.add(effectIcon);
  }

  /// L'action perdue d'un ennemi gele (spec P-53, §5.2, G-a) : trois secousses
  /// a la place de l'elan, puis le voile se brise et l'etat rompu flotte
  /// au-dessus de la pile. Le voile n'est plus tenu des le debut, pour que
  /// l'etat consomme, qui arrive vers la fin des secousses, n'en trouve aucun
  /// a faire fondre.
  void frozenTurnAnimation() {
    final veil = releaseFrost();
    final skipping = instance.skippingCharge;
    final name = skipping == null ? '' : _brokenNameOf(skipping);
    swayed.add(
      MoveEffect.by(
        Vector2(10, 0),
        EffectController(
          duration: GameConstants.combatDelayFrozenShakeMs / 1000 / 6,
          alternate: true,
          repeatCount: 3,
        ),
        onComplete: () {
          veil?.shatter();
          if (name.isEmpty || !isMounted) return;
          spawnFloatingText(name, FrostShell.veilColor, pileTop);
        },
      ),
    );
  }

  static const double _fallSeconds = 0.4;

  /// Il tombe en pièces (biomes, vague 2, C32, C46), sans le son ni l'effet
  /// d'une mort : il s'efface sur place dans une gerbe d'os, sa barre avec lui.
  void fall() {
    leave();
    _crest?.fade(to: 0, delay: 0.05, seconds: 0.25);
    if (isLoaded) {
      silhouette.add(
        OpacityEffect.to(0, EffectController(duration: _fallSeconds)),
      );
    }
    game.add(
      DebrisBurst(
        position: bodyCenter,
        unit: game.hudUnit,
        colors: DebrisBurst.bone,
        count: 14,
        force: 0.9,
      ),
    );
    add(RemoveEffect(delay: _fallSeconds));
  }

  static const double _riseDelay = 0.47;
  static const double _riseSeconds = 0.4;

  /// Il se relève (C46) : ses pièces s'effacent d'abord, puis il grandit depuis
  /// ses pieds ; l'écran tremble et son cri part quand il est debout. Sa
  /// créature seule grandit : l'Armure qu'il reprend fait sursauter l'ennemi,
  /// et couperait un effet posé sur lui.
  void _rise() {
    silhouette
      ..anchor = anchor
      ..position = Vector2(metrics.feetX.toDouble(), metrics.ground.toDouble())
      ..scale = Vector2.zero()
      ..add(
        ScaleEffect.to(
          Vector2.all(1),
          EffectController(
            startDelay: _riseDelay,
            duration: _riseSeconds,
            curve: const _RiseCurve(),
          ),
        ),
      );
    _crest
      ?..opacity = 0
      ..fade(to: 1, delay: _riseDelay + _riseSeconds - 0.1, seconds: 0.2);
    add(
      TimerComponent(
        period: _riseDelay + _riseSeconds,
        removeOnFinish: true,
        onTick: _standUp,
      ),
    );
  }

  void _standUp() {
    game.audio.onMoment(GameMoment.impact);
    game.shake.jolt(hudCqw * game.hudUnit);
    game.addAll([
      DebrisBurst(
        position: restFeet,
        unit: game.hudUnit,
        colors: const [...DebrisBurst.stone, ...DebrisBurst.bone],
        count: 22,
        force: 1.1,
      ),
      BoardShout(data.collapse!.riseOf(activeLocale), top: BoardShout.bossTop),
    ]);
  }

  /// Il quitte le plateau : ni marque, ni cloche, ni mécanisme, ni sac en vol,
  /// ni tiroir ne lui survivent.
  @protected
  void leave() {
    isDead = true;
    isPendingDeath = true;
    _refreshChampionMark();
    game.stateSyncSystem?.refreshSupportMarks();
    _tollCounter?.removeFromParent();
    _dropBoards();
    _dropFlight();
    game.statusDrawer.hideFor(this);
  }

  /// Il meurt : le son de sa mort, puis son geste.
  void die() {
    game.audio.onMoment(GameMoment.enemyDeath, source: data);
    playDeath();
  }

  /// La mort (D8) : la pile disparaît, puis l'ennemi s'en va ([vanish]). Celle
  /// d'un ennemi qui tombe en pièces est sa dernière chute : elle porte le cri
  /// de sa défaite (biomes, vague 2, C47). L'or de son sac revient au héros
  /// (vague 3, M65).
  void playDeath() {
    leave();
    _floatReturned(SackRules.returnedOnDeath(instance));
    ornaments.isVisible = false;
    if (data.collapse case final collapse?) {
      game.add(
        BoardShout(collapse.defeatOf(activeLocale), top: BoardShout.bossTop),
      );
    }
    vanish();
  }

  /// Ses pieds sur l'arène une fois tombé et resté là ; nul avant.
  Offset? _fallenAt;

  /// Tombé, l'arc ne le place plus : il suit la fenêtre de lui-même.
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_fallenAt case final at?) {
      place(
        game.boardUnit.toScreen(at, screenWidth: size.x).toVector2(),
        depth: _depth,
      );
    }
  }

  /// La créature, son ombre et ses canaux s'estompent, l'ennemi s'écrase vers
  /// ses pieds, puis part. Celui qui a une scène pour tomber reste à genoux
  /// (biomes, vague 6, W33) : la fin du combat dit quand il part.
  @protected
  void vanish() {
    if (_stage case final stage? when stage.has(SceneMoment.endLoop)) {
      // Il reste à l'écran : rien de ce qui le désignait ne doit y rester.
      setSelection(false);
      setHighlight(false);
      silhouette.setChargeHalo(false);
      stage
        ..play([SceneMoment.endFall], kneeling: instance.isStunned)
        ..rest(SceneMoment.endLoop);
      _fallenAt = game.boardUnit.toReference(
        restPosition.toOffset(),
        screenWidth: game.size.x,
      );
      return;
    }
    if (isLoaded) {
      silhouette.add(OpacityEffect.to(0.0, EffectController(duration: 0.4)));
    }
    add(
      ScaleEffect.to(
        Vector2.zero(),
        EffectController(duration: 0.4),
        onComplete: removeFromParent,
      ),
    );
  }

  @override
  void onRemove() {
    _tollCounter?.removeFromParent();
    // Sans adieu : ici, l'écran peut être en train de se démonter.
    for (final board in _boards) {
      board.removeFromParent();
    }
    _dropFlight();
    _stage?.removeFromParent();
    super.onRemove();
  }

  /// Sur les pastilles, l'appui ouvre la fiche au relâché, sauf appui long,
  /// qui montre l'infobulle (§5.9) ; une carte focalisée ou une signature
  /// armée y agit à l'appui, comme sur le reste de la zone.
  @override
  void onTapDown(TapDownEvent event) {
    final onPips =
        pipAtScreen(absolutePositionOf(event.localPosition).toOffset()) != null;
    if (onPips && game.pressIntentPips(event.pointerId)) {
      _pipPress = true;
      _longPress = false;
      return;
    }
    _pipPress = false;
    onTapEnemy(this, event.pointerId);
  }

  @override
  void onLongTapDown(TapDownEvent event) {
    if (!_pipPress) return;
    _longPress = true;
    game.longPressIntentPips(this);
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!_pipPress) return;
    _pipPress = false;
    game.releaseIntentPips(this, event.pointerId, long: _longPress);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    if (!_pipPress) return;
    _pipPress = false;
    if (_longPress) game.hideIntentTooltip();
  }
}

/// La poussée d'un ennemi qui se relève, celle de la maquette : un élan, puis un
/// arrêt doux.
class _RiseCurve extends Curve {
  const _RiseCurve();

  @override
  double transformInternal(double t) =>
      0.35 * Curves.easeInCubic.transform(t) +
      0.65 * Curves.easeOutCubic.transform(t);
}
