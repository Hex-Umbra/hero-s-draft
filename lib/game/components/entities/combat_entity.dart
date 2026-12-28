import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/extensions.dart';
import 'package:flame/particles.dart';
import 'package:flutter/animation.dart' show Curve;
import 'package:meta/meta.dart';
import 'package:material_ui/material_ui.dart' show Colors, Curves, Localizations;
import '../../heros_draft_game.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/enemy_trait.dart';
import '../../../models/entity_stats.dart';
import '../../../services/audio/game_moment.dart';
import '../../../models/charge_track.dart';
import '../../../models/data/charge_data.dart';
import '../floating_text.dart';
import '../../game_constants.dart';
import '../../systems/board_unit.dart';
import '../../systems/sprite_metrics.dart';
import '../visual_effects/fire_wave_effects.dart';
import '../visual_effects/frost_shell.dart';
import '../visual_effects/silhouette_fx.dart';

/// Le calque des ornements d'une entité (D7) : posé sur sa couronne, une unité
/// y vaut un px réf ; il suit les sursauts de l'entité.
class OrnamentLayer extends PositionComponent
    with HasVisibility, HasGameReference<HerosDraftGame> {
  OrnamentLayer({super.position}) : super(priority: 1);

  /// Jamais pendant une scène de la finale (biomes, vague 6, W34).
  @override
  bool get isVisible => super.isVisible && !(isMounted && game.isStaged);
}

/// Une entité de combat au sol (spec P-05 vague 3 bis, §6.1) : sa taille est
/// celle du canevas de son sprite, son ancre ses pieds (A4), son échelle `s·k`
/// ou `s` (§5.5). [silhouette] est la créature ; [ornaments] porte ce qui se
/// pose au-dessus de sa tête.
abstract class CombatEntity extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  CombatEntity({required SpriteMetrics metrics})
      : _drawnMetrics = metrics,
        ornaments = OrnamentLayer(
          position: Vector2(metrics.feetX.toDouble(), metrics.top.toDouble()),
        ),
        super(
          size: Vector2(
            metrics.canvasWidth.toDouble(),
            metrics.canvasHeight.toDouble(),
          ),
          anchor: Anchor(
            metrics.feetX / metrics.canvasWidth,
            metrics.ground / metrics.canvasHeight,
          ),
        );

  /// Delai entre les « +N » de deux coups d'une meme vague de coups.
  static const int chargeHitStaggerMs = 100;
  static const double chargeHitSpreadX = 28;

  /// Le décalage du « Riposte ! » vers le héros, et sa couleur (le vert des
  /// traits).
  static const double traitTextSideX = 70;
  static const Color _traitColor = Color(0xFF69F0AE);

  /// D'où montent les deux nombres d'une marque que l'Armure n'arrête qu'en
  /// partie, depuis le milieu du corps : l'Armure à gauche, les PV plus haut
  /// à droite, pour qu'ils ne se couvrent pas (`maquettes_tier5.py:203`).
  static const Offset _markArmorText = Offset(-70, 30);
  static const Offset _markHpText = Offset(40, -10);

  /// Les mesures de la créature montrée, retournées avec elle : tout ce qui se
  /// cale sur elle — couronne, pile, boîte, masque, contour — les relit à
  /// chaque usage, si bien qu'une créature remplacée (`wearSprite`) les déplace toutes.
  SpriteMetrics get metrics => metricsWhen(mirrored: _mirrored);

  /// Celles de la même créature, à l'endroit ou en miroir.
  SpriteMetrics metricsWhen({required bool mirrored}) =>
      mirrored ? _drawnMetrics.mirrored : _drawnMetrics;
  SpriteMetrics _drawnMetrics;
  bool _mirrored = false;

  /// Vrai si la créature se montre en miroir.
  bool get isTurned => _mirrored;

  final OrnamentLayer ornaments;
  SilhouetteFx get silhouette => _silhouette!;

  /// Nulle jusqu'à [mountSilhouette], qui précède `isLoaded`.
  SilhouetteFx? _silhouette;

  String get spritePath;
  String get shadowPath;
  bool get isPlayer;
  EntityStats get stats;

  /// L'échelle de repos : `s·k` pour un ennemi, `s` pour le héros (§5.5).
  double get restScale;

  /// La hauteur de la pile au-dessus de la couronne, en px réf.
  double get pileHeight;

  /// Les rectangles de la pile, en px réf, la couronne en (0, 0) : la part
  /// des ornements dans la zone (A5).
  List<Rect> get ornamentRects;

  void refreshBorderVisuals();

  /// La créature, que les teintes des coups visent.
  SpriteComponent get sprite => silhouette;

  /// Pose la créature et le calque des ornements : la première chose que fait
  /// le `onLoad` d'une entité.
  void mountSilhouette() {
    _silhouette = SilhouetteFx(
      creature: Sprite(game.images.fromCache(spritePath)),
      shadow: Sprite(game.images.fromCache(shadowPath)),
      metrics: metrics,
      mirrored: _mirrored,
    );
    addAll([silhouette, ornaments]);
  }

  /// Remplace sur place la créature, son ombre et leurs [metrics] (bestiaire,
  /// vague 6, A13) — [spritePath] et [shadowPath] nomment déjà les neuves.
  /// La taille et l'ancre suivent le canevas neuf, la position reste : les
  /// pieds ne bougent pas ; le calque des ornements remonte à la couronne
  /// neuve. Le composant demeure, et avec lui survol, fiche et animations.
  /// Seul le héros ne s'en sert pas.
  void wearSprite(SpriteMetrics metrics) {
    _drawnMetrics = metrics;
    _fitCanvas();
    // Non montée, elle le sera avec la créature neuve.
    _silhouette?.wear(
      creature: Sprite(game.images.fromCache(spritePath)),
      shadow: Sprite(game.images.fromCache(shadowPath)),
      metrics: this.metrics,
    );
  }

  /// Retourne la créature en miroir, ou la remet à l'endroit (biomes, vague 3,
  /// M63), sur les mêmes pieds : ses mesures la suivent, ses ornements ne se
  /// retournent pas.
  void turnSprite({required bool mirrored}) {
    if (mirrored == _mirrored) return;
    _mirrored = mirrored;
    _fitCanvas();
    _silhouette?.turn(metrics, mirrored: mirrored);
  }

  /// La taille, l'ancre et la couronne, celles des [metrics].
  void _fitCanvas() {
    size = Vector2(
      metrics.canvasWidth.toDouble(),
      metrics.canvasHeight.toDouble(),
    );
    anchor = Anchor(
      metrics.feetX / metrics.canvasWidth,
      metrics.ground / metrics.canvasHeight,
    );
    ornaments.position =
        Vector2(metrics.feetX.toDouble(), metrics.top.toDouble());
  }

  String get activeLocale {
    final context = game.buildContext;
    if (context != null) {
      return Localizations.localeOf(context).languageCode;
    }
    return 'fr'; // Langue par défaut en secours
  }

  /// Les textes de la langue active : la couche Flame n'a pas de contexte de
  /// widget où les lire.
  AppLocalizations get l10n => lookupAppLocalizations(Locale(activeLocale));

  /// Le point d'ancrage, au sol (A4).
  Vector2 get feet => absolutePositionOf(
        Vector2(metrics.feetX.toDouble(), metrics.ground.toDouble()),
      );

  /// Au-dessus des pieds, à la hauteur du pixel opaque le plus haut : où
  /// s'empilent la barre et les textes.
  Vector2 get crown => absolutePositionOf(
        Vector2(metrics.feetX.toDouble(), metrics.top.toDouble()),
      );

  /// Entre la couronne et les pieds : où frappent les cartes et partent les
  /// particules.
  Vector2 get bodyCenter => (feet + crown) / 2;

  /// La boîte de la créature, à l'écran.
  Rect get silhouetteRect => _rectToScreen(metrics.box);

  /// Le haut de la pile, d'où partent les textes flottants.
  Vector2 get pileTop =>
      crown - Vector2(0, pileHeight * game.boardUnit.s);

  Iterable<Rect> get _shownOrnamentRects =>
      ornaments.isVisible ? ornamentRects : const <Rect>[];

  /// Le repère de [ornamentRects] à l'écran : la couronne, et les pixels
  /// logiques d'un px réf.
  ({Vector2 origin, double scale}) get ornamentFrame =>
      (origin: crown, scale: absoluteScale.x * ornaments.scale.x);

  /// [rect], en px réf de [ornamentFrame], à l'écran.
  Rect ornamentToScreen(Rect rect) {
    final (:origin, scale: k) = ornamentFrame;
    return Rect.fromLTRB(
      origin.x + rect.left * k,
      origin.y + rect.top * k,
      origin.x + rect.right * k,
      origin.y + rect.bottom * k,
    );
  }

  /// [screen] dans [ornamentFrame], en px réf.
  Offset ornamentFromScreen(Offset screen) {
    final (:origin, scale: k) = ornamentFrame;
    return (screen - origin.toOffset()) / k;
  }

  /// Ce qui se touche de l'entité devant sa créature, dans son repère : ses
  /// pièces de décor (biomes, vague 3, E24).
  Iterable<Rect> get pieceRects => const [];

  /// [rect], dans le repère de l'entité, à l'écran.
  Rect _rectToScreen(Rect rect) => Rect.fromPoints(
        absolutePositionOf(rect.topLeft.toVector2()).toOffset(),
        absolutePositionOf(rect.bottomRight.toVector2()).toOffset(),
      );

  /// La zone de l'entité à l'écran (A5) : son masque élargi, à l'échelle
  /// affichée, les rectangles de sa pile et ceux de ses pièces.
  EntityZone get zone => EntityZone(
        mask: metrics.hitMask,
        origin: absolutePositionOf(Vector2.zero()).toOffset(),
        scale: absoluteScale.x,
        rects: [
          for (final r in _shownOrnamentRects) ornamentToScreen(r),
          for (final r in pieceRects) _rectToScreen(r),
        ],
      );

  bool zoneContains(Vector2 point) => zone.contains(point.toOffset());

  /// L'appui suit la même zone : le masque élargi, les pièces, puis la pile
  /// (A5).
  @override
  bool containsLocalPoint(Vector2 point) {
    if (metrics.hitMask.at(point.x.floor(), point.y.floor())) return true;
    if (pieceRects.any((rect) => rect.contains(point.toOffset()))) return true;
    final local = ornamentFromScreen(absolutePositionOf(point).toOffset());
    return _shownOrnamentRects.any((rect) => rect.contains(local));
  }

  bool _hovered = false;

  /// L'entité est sous la souris.
  bool get isHovered => _hovered;

  /// Le survol ne change plus la priorité (A6) : l'ennemi y ouvre ses statuts
  /// cachés.
  void setHovered(bool hovered) => _hovered = hovered;

  bool _isInspected = false;

  /// La fiche de cette entité est ouverte. Seul `HerosDraftGame` l'écrit ;
  /// l'ouvrir masque ses ornements, qui passent dans le panneau (B106).
  bool get isInspected => _isInspected;
  set isInspected(bool value) {
    _isInspected = value;
    if (value) {
      ornaments.isVisible = false;
      _returning = null;
      game.statusDrawer.hideFor(this);
    }
    if (isLoaded) refreshBorderVisuals();
  }

  /// L'agrandissement de la fiche, rapporté au sprite ×1 (§5.10).
  double get inspectionScaleFactor;

  /// Les pieds au repos, d'où l'entité ouverte grandit.
  Vector2 get restFeet;

  /// La part de la barre que couvre l'armure, que le rappel porte au panneau.
  double get armorVeil;

  /// L'entité est morte : ses ornements ne reviennent pas.
  bool get isGone => false;

  /// Sa priorité hors de la fiche.
  int get restPriority => 0;

  /// L'échelle de repos, ou `s·inspectionFactor` fiche ouverte : jamais le
  /// repos × le facteur, qui compterait `k` deux fois (§5.5).
  double get baseScale =>
      _isInspected ? game.boardUnit.s * inspectionScaleFactor : restScale;

  /// L'échelle à laquelle les effets ramènent l'entité.
  double get entityBaseScale => baseScale;

  ScaleEffect? _inspectionScale;
  double? _inspectionScaleTarget;

  /// Le temps écoulé du retour, nul hors de lui ; [_returnAboveVeil] : au-dessus
  /// du voile qui s'efface pendant ce retour.
  double? _returning;
  bool _returnAboveVeil = false;

  /// Vrai tant que sa fiche l'agrandit, retour compris.
  bool get isEnlarged => _isInspected || _returning != null;

  /// Sa priorité parmi les entités : le héros, le plus proche, à 0 (A6) ; la
  /// fiche ouverte, au-dessus du voile.
  int get layerPriority =>
      _isInspected || (_returning != null && _returnAboveVeil)
          ? GameConstants.priorityInspectedEntity
          : restPriority;

  /// Pose l'échelle de base, sauf si l'agrandissement ou un sursaut y va déjà :
  /// une reconstruction de `GameScreen` à taille inchangée ne les coupe pas.
  void snapScale() {
    final target = baseScale;
    final running = _inspectionScale;
    if (running != null &&
        !running.isRemoving &&
        !running.isRemoved &&
        _inspectionScaleTarget == target) {
      return;
    }
    final bump = _bump;
    if (bump != null &&
        !bump.isRemoving &&
        !bump.isRemoved &&
        _bumpBase == target) {
      return;
    }
    bump?.removeFromParent();
    running?.removeFromParent();
    _inspectionScale = null;
    scale = Vector2.all(target);
  }

  static bool _carriesScale(Component c) =>
      c is ScaleEffect ||
      (c is SequenceEffect && c.children.any((e) => e is ScaleEffect));

  /// Joue l'agrandissement ou le retour, sur place, ancré aux pieds (A4) ;
  /// au retour, [aboveVeil] garde l'entité au-dessus du voile jusqu'au bout.
  void animateInspection({bool aboveVeil = false}) {
    if (!_isInspected) {
      _returning = 0;
      _returnAboveVeil = aboveVeil;
    }
    priority = layerPriority;
    glideToBaseScale();
    refreshBorderVisuals();
  }

  /// L'échelle va, de celle d'à présent, à celle de base, au pas de
  /// l'agrandissement ; [snapScale] la laisse aller tant que la base ne
  /// change pas. Une créature remplacée y glisse aussi, sans saut, fiche
  /// ouverte comprise.
  void glideToBaseScale() {
    _inspectionScale?.removeFromParent();
    removeAll(children.where(_carriesScale).toList());
    _inspectionScaleTarget = baseScale;
    add(
      _inspectionScale = ScaleEffect.to(
        Vector2.all(baseScale),
        EffectController(duration: GameConstants.inspectionSeconds),
      ),
    );
  }

  /// Les ornements reviennent, l'entité à sa taille de repos.
  void revealOrnaments() {
    _returning = null;
    if (!isGone) ornaments.isVisible = true;
    priority = layerPriority;
    if (isLoaded) refreshFiltering();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Lu avant les effets de l'entité, que Flame met à jour après elle : la
    // fin se constate à l'image qui suit celle où le retour s'est achevé.
    final returning = _returning;
    if (returning == null) return;
    if (returning >= GameConstants.inspectionSeconds) {
      revealOrnaments();
    } else {
      _returning = returning + dt;
    }
  }

  /// La silhouette ouverte à l'arrivée, ancrée aux pieds : ce que
  /// `SheetPlacement` lit pour poser le panneau.
  Rect inspectionRect() {
    final box = metrics.box;
    final s = baseScale;
    final f = restFeet;
    return Rect.fromLTRB(
      f.x + (box.left - metrics.feetX) * s,
      f.y + (box.top - metrics.ground) * s,
      f.x + (box.right - metrics.feetX) * s,
      f.y + (box.bottom - metrics.ground) * s,
    );
  }

  /// Relit l'échelle de repos — `s` ou `k` ont changé — et la compensation
  /// des ornements (D7), puis le filtrage.
  void refreshRestScale() {
    ornaments.scale = Vector2.all(game.boardUnit.s / restScale);
    snapScale();
    if (isLoaded) refreshFiltering();
  }

  /// Net si et seulement si l'échelle physique affichée est entière (§5.1).
  void refreshFiltering() {
    final crisp = BoardUnit.crispAt(
      entityBaseScale * game.boardUnit.devicePixelRatio,
    );
    silhouette.paint.filterQuality =
        crisp ? FilterQuality.none : FilterQuality.medium;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    refreshRestScale();
  }

  /// Ce que ses élans et ses secousses déplacent : elle, ou la bête entière
  /// d'une partie (biomes, vague 4, F23).
  PositionComponent get swayed => this;

  SequenceEffect? _bump;
  double? _bumpBase;

  /// Un sursaut d'échelle : jusqu'à [peak] fois sa taille de repos en [rise]
  /// secondes, puis retour en [fall]. Il remplace celui qui joue, même ajouté à
  /// la même image : deux à la fois laisseraient l'entité à une autre taille.
  @protected
  void bump(
    double peak, {
    required double rise,
    required double fall,
    Curve riseCurve = Curves.linear,
    Curve fallCurve = Curves.linear,
  }) {
    _bump?.removeFromParent();
    removeAll(children.where(_carriesScale).toList());
    final base = entityBaseScale;
    _bumpBase = base;
    add(
      _bump = SequenceEffect([
        ScaleEffect.to(
          Vector2.all(base * peak),
          EffectController(duration: rise, curve: riseCurve),
        ),
        ScaleEffect.to(
          Vector2.all(base),
          EffectController(duration: fall, curve: fallCurve),
        ),
      ]),
    );
  }

  /// L'éclat cyan d'un coup encaissé sur l'armure (§5.8, D20).
  void flashArmorHit() => silhouette.flash();

  /// Le choc sur l'armure ; [bumps] faux, l'éclat seul : des PV tombent du même
  /// coup, et deux sursauts à la fois laisseraient l'entité à une autre taille.
  void shieldHitAnimation({bool bumps = true}) {
    flashArmorHit();
    if (!bumps) return;
    bump(
      1.08,
      rise: 0.06,
      riseCurve: Curves.easeOut,
      fall: 0.2,
      fallCurve: Curves.easeIn,
    );
  }

  void shakeAndFlashAnimation({bool isPoison = false, bool isCritical = false}) {
    // 1. Sleek Scale Bump (Elastic Out)
    bump(
      isCritical ? 1.45 : (isPoison ? 1.12 : 1.22),
      rise: 0.08,
      riseCurve: Curves.easeOut,
      fall: 0.35,
      fallCurve: Curves.elasticOut,
    );

    // 2. High-frequency Shake
    final rand = Random();
    final shakeIntensity = isCritical ? 28.0 : (isPoison ? 8.0 : 18.0);
    final shakeCount = isCritical ? 8 : 5;
    for (int i = 0; i < shakeCount; i++) {
      swayed.add(
        MoveEffect.by(
          Vector2(
            (rand.nextDouble() - 0.5) * shakeIntensity,
            (rand.nextDouble() - 0.5) * shakeIntensity,
          ),
          EffectController(duration: 0.025, alternate: true),
        ),
      );
    }

    // 3. Decoupled Color Tint on sprite
    final flashColor = isCritical
        ? const Color(0xFFF59E0B)
        : (isPoison ? const Color(0xFF10B981) : Colors.redAccent);
    _replaceSpriteTint(
      SequenceEffect([
        ColorEffect(
          flashColor,
          EffectController(duration: 0.1),
          opacityTo: isCritical ? 0.85 : 0.75,
        ),
        ColorEffect(
          flashColor,
          EffectController(duration: isCritical ? 0.35 : 0.25, curve: Curves.easeIn),
          opacityTo: 0.0,
        ),
      ]),
    );
  }

  /// La teinte qui joue sur le sprite : deux `ColorEffect` concurrents se
  /// disputeraient son filtre, la suivante remplace donc celle-ci.
  Effect? _spriteTint;

  void _replaceSpriteTint(Effect tint) {
    _spriteTint?.removeFromParent();
    _spriteTint = tint;
    sprite.add(tint);
  }

  /// Le rougeoiement d'une carte que le Feu touche sans eclair, ou que sa
  /// boule de feu embrase (spec P-53, §5.2, F-a) : une teinte orange sur le
  /// sprite, qui remplace la teinte en cours.
  void emberFlash() {
    _replaceSpriteTint(
      SequenceEffect([
        ColorEffect(
          FireBurst.core,
          EffectController(duration: _emberSeconds / 2),
          opacityTo: 0.7,
        ),
        ColorEffect(
          FireBurst.core,
          EffectController(duration: _emberSeconds / 2, curve: Curves.easeIn),
          opacityFrom: 0.7,
          opacityTo: 0.0,
        ),
      ]),
    );
  }

  static const double _emberSeconds = 0.2;

  void dashAnimation({bool isDownward = false}) {
    final double direction = isDownward ? 1.0 : -1.0;
    swayed.add(
      SequenceEffect([
        MoveEffect.by(
          Vector2(0, 50 * direction),
          EffectController(duration: 0.1, curve: Curves.easeOut),
        ),
        MoveEffect.by(
          Vector2(0, -50 * direction),
          EffectController(duration: 0.15, curve: Curves.bounceOut),
        ),
      ]),
    );
  }

  /// Le serrement de la carte pendant la montee de la gangue : echelle de
  /// base × 1 → 0,97 → 1, creux a mi-course.
  void _squeezeAnimation() => bump(
        0.97,
        rise: FrostShell.riseSeconds / 2,
        fall: FrostShell.riseSeconds / 2,
      );

  @override
  void onRemove() {
    _frostVignette?.removeFromParent();
    _frostVignette = null;
    super.onRemove();
  }

  void spawnDamageParticles({required Color color, required int count}) {
    final rand = Random();
    final centerPos = bodyCenter;

    game.add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: count,
          lifespan: 0.6,
          generator: (i) {
            final angle = rand.nextDouble() * 2 * pi;
            final targetOffset =
                Vector2(cos(angle), sin(angle)) * (40 + rand.nextDouble() * 60);

            return MovingParticle(
              curve: Curves.easeOutCubic,
              from: centerPos,
              to: centerPos + targetOffset,
              child: ScaledParticle(
                child: CircleParticle(
                  radius: 1.5 + rand.nextDouble() * 2.0,
                  paint: Paint()
                    ..color = color.withValues(alpha: 0.95)
                    ..style = PaintingStyle.fill,
                ),
              ),
            );
          },
        ),
      )..priority = GameConstants.priorityFloatingText,
    );
  }

  void spawnFloatingText(
    String text,
    Color color,
    Vector2 globalPos, {
    bool isCritical = false,
    bool isPoison = false,
    bool isShield = false,
    bool isMark = false,
    bool isDebt = false,
  }) {
    final ft = FloatingText(
      text: text,
      color: color,
      position: globalPos,
      isUpward: isPlayer,
      isCritical: isCritical,
      isPoison: isPoison,
      isShield: isShield,
      isMark: isMark,
      isDebt: isDebt,
    );
    ft.priority = GameConstants.priorityFloatingText;
    game.add(ft);
  }

  /// Le « +N » de chaque coup que le nouvel etat a de plus que l'ancien, un
  /// texte par coup, decales dans le temps et de cote, au haut de la pile.
  void _spawnChargeHitBonuses(EntityStats oldStats, EntityStats newStats) {
    final fresh = newStats.chargeHits.skip(oldStats.chargeHits.length).toList();
    for (var k = 0; k < fresh.length; k++) {
      final text = '+${fresh[k].bonus}';
      final offsetX = (k - (fresh.length - 1) / 2) * chargeHitSpreadX;
      Future.delayed(Duration(milliseconds: k * chargeHitStaggerMs), () {
        if (!isMounted) return;
        spawnFloatingText(
          text,
          SilhouetteFx.chargeColor,
          pileTop + Vector2(offsetX, 0),
        );
      });
    }
  }

  /// Un texte par trait déclenché que le nouvel état a de plus que l'ancien,
  /// décalés comme les bonus de Foudre : « Esquive ! » au haut de la pile,
  /// « Riposte ! » à côté du porteur, du côté du héros.
  void _spawnTraitTexts(EntityStats oldStats, EntityStats newStats) {
    final fresh = newStats.traitLog.skip(oldStats.traitLog.length).toList();
    for (var k = 0; k < fresh.length; k++) {
      final kind = fresh[k];
      Future.delayed(Duration(milliseconds: k * chargeHitStaggerMs), () {
        if (!isMounted) return;
        switch (kind) {
          case TraitKind.dodge:
            spawnFloatingText(l10n.floatDodge, _traitColor, pileTop);
          case TraitKind.riposte:
            final hero = game.heroCard;
            final towardHero =
                hero != null && hero.bodyCenter.x < bodyCenter.x ? -1 : 1;
            spawnFloatingText(
              l10n.floatRiposte,
              _traitColor,
              bodyCenter + Vector2(towardHero * traitTextSideX, 0),
            );
          case TraitKind.pack:
          case TraitKind.unearth:
          case TraitKind.toll:
          case TraitKind.sack:
          case TraitKind.contracts:
          case TraitKind.mirror:
          case TraitKind.theft:
          case TraitKind.seduction:
          case TraitKind.crossing:
          case TraitKind.guarded:
          case TraitKind.rewind:
            // Ceux-là n'écrivent jamais dans le journal des traits.
            break;
        }
      });
    }
  }

  /// « À l'abri » au haut de la pile, une fois par coup arrêté que le nouvel
  /// état a de plus que l'ancien (biomes, vague 3, M64).
  void _spawnShelterTexts(EntityStats oldStats, EntityStats newStats) {
    final fresh = newStats.shelteredHits - oldStats.shelteredHits;
    for (var k = 0; k < fresh; k++) {
      Future.delayed(Duration(milliseconds: k * chargeHitStaggerMs), () {
        if (!isMounted) return;
        spawnFloatingText(l10n.sheltered, _traitColor, pileTop);
      });
    }
  }

  FrostVeil? _frostVeil;
  FrostVignette? _frostVignette;

  /// Pose et retire les etats qui durent, a la transition de leur piste de
  /// charge : le halo jaune d'une piste `amplifyHits` active, le voile de gel
  /// d'une piste `skipAction` en attente ou `weakenDealt` active, et le givre
  /// aux coins de l'ecran pour cette derniere.
  void refreshChargeVisuals(EntityStats oldStats, EntityStats newStats) {
    final wasHaloed = _hasActiveAmplify(oldStats);
    final isHaloed = _hasActiveAmplify(newStats);
    if (isHaloed != wasHaloed) silhouette.setChargeHalo(isHaloed);

    final oldFrost = _frostKind(oldStats);
    final newFrost = _frostKind(newStats);
    if (newFrost != null && oldFrost == null) {
      _frostVeil = silhouette.raiseFrost(
        newFrost == RuptureKind.skipAction
            ? FrostShell.enemyOpacity
            : FrostShell.heroOpacity,
      );
      if (newFrost == RuptureKind.skipAction) {
        _squeezeAnimation();
      } else {
        _frostVignette = FrostVignette(
          size: game.size.clone(),
          priority: GameConstants.priorityFrostVignette,
        );
        game.add(_frostVignette!);
      }
    } else if (newFrost == null && oldFrost != null) {
      _frostVeil?.fadeOut();
      _frostVeil = null;
      _frostVignette?.fadeOut();
      _frostVignette = null;
    }
  }

  /// Cesse de tenir le voile et le rend (nul s'il n'y en a pas) : il reste
  /// posé, mais aucune transition ne le retrouve plus (R7).
  FrostVeil? releaseFrost() {
    final veil = _frostVeil;
    _frostVeil = null;
    return veil;
  }

  /// La sorte de rupture dont la gangue est appelee par un etat : `skipAction`
  /// en attente ou `weakenDealt` active, nulle sinon.
  static RuptureKind? _frostKind(EntityStats stats) {
    for (final track in stats.charges.values) {
      if (track.rupture.kind == RuptureKind.skipAction &&
          track.state == ChargeState.brokenPending) {
        return RuptureKind.skipAction;
      }
      if (track.rupture.kind == RuptureKind.weakenDealt &&
          track.state == ChargeState.brokenActive) {
        return RuptureKind.weakenDealt;
      }
    }
    return null;
  }

  static bool _hasActiveAmplify(EntityStats stats) => stats.charges.values.any(
        (t) =>
            t.rupture.kind == RuptureKind.amplifyHits &&
            t.state == ChargeState.brokenActive,
      );

  /// [poisonDamage] vrai : les degats viennent du Poison, et en prennent la
  /// teinte et le texte, sauf mêlés à ceux du Feu ([fireDamage]) ou d'une
  /// marque ; [markDamage] vrai, d'une marque : son texte porte le crâne
  /// (bestiaire, vague 9, A31). Rend vrai si un sursaut d'échelle part — armure
  /// perdue ou PV perdus — : il mène l'entité à son échelle de base.
  bool triggerHitReactions(
    EntityStats oldStats,
    EntityStats newStats, {
    required bool poisonDamage,
    bool suppressArmorChange = false,
    bool fireDamage = false,
    bool markDamage = false,
    bool debtDamage = false,
  }) {
    final isPoisonDamage = poisonDamage && !fireDamage && !markDamage;
    final splitsMark = markDamage &&
        !suppressArmorChange &&
        newStats.armure < oldStats.armure &&
        newStats.currentPv < oldStats.currentPv;
    var bumped = false;

    if (!suppressArmorChange) {
      if (newStats.armure < oldStats.armure) {
        final lostArmor = oldStats.armure - newStats.armure;
        spawnFloatingText(
          '-$lostArmor',
          const Color(0xFF3B82F6), // Technical premium blue
          splitsMark ? bodyCenter + _markArmorText.toVector2() : bodyCenter,
          isShield: true,
        );
        game.audio.onMoment(GameMoment.armorHit);
        shieldHitAnimation(bumps: newStats.currentPv >= oldStats.currentPv);
        bumped = true;
      } else if (newStats.armure > oldStats.armure) {
        final gainedArmor = newStats.armure - oldStats.armure;
        spawnFloatingText(
          '+$gainedArmor',
          Colors.lightBlueAccent,
          pileTop,
        );
        // Gagner de l'armure et en encaisser un coup sont deux evenements
        // opposes : ils partageaient `armorHit` avant le 2026-08-29, si bien
        // qu'une carte defensive jouait le son du coup recu.
        game.audio.onMoment(GameMoment.armorGain);
      }
    }

    _spawnChargeHitBonuses(oldStats, newStats);
    _spawnTraitTexts(oldStats, newStats);
    _spawnShelterTexts(oldStats, newStats);

    if (newStats.currentPv < oldStats.currentPv) {
      final lostHp = oldStats.currentPv - newStats.currentPv;
      final isCritical = newStats.lastActionWasCrit;
      game.audio.onMoment(isCritical ? GameMoment.impactCrit : GameMoment.impact);
      final damageColor = debtDamage
          ? FloatingText.debtColor
          : isPoisonDamage
          ? const Color(0xFF10B981) // Poison neon green
          : (isCritical
              ? const Color(0xFFF59E0B)
              : const Color(0xFFF87171)); // Red spectrum

      spawnFloatingText(
        '-$lostHp',
        damageColor,
        splitsMark ? bodyCenter + _markHpText.toVector2() : bodyCenter,
        isCritical: isCritical,
        isPoison: isPoisonDamage,
        isMark: markDamage,
        isDebt: debtDamage,
      );

      // Visual animations feedback
      shakeAndFlashAnimation(isPoison: isPoisonDamage, isCritical: isCritical);
      bumped = true;

      // Spawn particles
      spawnDamageParticles(
        color: damageColor,
        count: isCritical ? 35 : (isPoisonDamage ? 12 : 15),
      );
    } else if (newStats.currentPv > oldStats.currentPv) {
      // Toute hausse de PV est traitee comme un soin. Cela ne produit pas de
      // faux positif aujourd'hui pour deux raisons qui ne sont PAS des garde-fous
      // audio : la premiere synchro d'une entite passe par son constructeur et
      // non par `updateStats`, et `GameScreen` est depile avant que les gains de
      // niveau et les recompenses n'appliquent leurs modificateurs de PV max.
      // Un contenu qui accorderait des PV max EN COMBAT (relique, competence)
      // casserait cet equilibre et ferait sonner un soin sans soin — c'est le
      // meme defaut que `suppressArmorChange` corrige deja pour l'armure.
      game.audio.onMoment(GameMoment.heal);
    }
    return bumped;
  }
}
