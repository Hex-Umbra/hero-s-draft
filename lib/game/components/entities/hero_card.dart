import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import '../../../models/entity_stats.dart';
import '../effect_icon.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/hero_data.dart';
import '../../../models/seduced_play.dart';
import '../../game_constants.dart';
import '../../systems/board_unit.dart';
import '../../systems/charge_rules.dart';
import '../../systems/inspection_fit.dart';
import '../../systems/mark_rules.dart';
import '../../systems/ornament_layout.dart';
import '../../systems/passives/passive_counters.dart';
import '../../systems/seduction_status.dart';
import '../../systems/status_readout.dart';
import '../visual_effects/debt_strike.dart';
import '../visual_effects/fire_wave_effects.dart';
import '../visual_effects/seduction_gesture.dart';
import '../visual_effects/silhouette_fx.dart';
import 'combat_entity.dart';
import 'hero_crest.dart';
import 'status_tabs.dart';

/// Le héros sur le plateau, nu sur le sol comme les ennemis (spec P-05 vague
/// 3 bis, B115, §6.2) : sa créature, sa barre et sa paire au-dessus de sa
/// tête, ses languettes contre ses flancs.
class HeroCard extends CombatEntity with TapCallbacks {
  HeroCard(this.stats, {required this.hero, required super.metrics});

  @override
  EntityStats stats;
  final HeroData hero;
  bool suppressArmorChangeAnimation = false;

  HeroCrest? _crest;
  final StatusTabs bonusTabs = StatusTabs(side: StatusSide.left);
  final StatusTabs alterationTabs = StatusTabs(side: StatusSide.right);

  /// Ses ornements, dans le repère du calque : la couronne en (0, 0), les
  /// pieds dessous, sa silhouette au repos.
  late final HeroOrnamentLayout ornamentLayout = HeroOrnamentLayout.of(
    feet: Offset(0, metrics.height.toDouble()),
    crown: Offset.zero,
    silhouette: Rect.fromLTRB(
      metrics.box.left - metrics.feetX,
      metrics.box.top - metrics.top,
      metrics.box.right - metrics.feetX,
      metrics.box.bottom - metrics.top,
    ),
  );

  @override
  bool get isPlayer => true;
  @override
  String get spritePath => hero.combatSprite;
  @override
  String get shadowPath => hero.combatShadow;

  @override
  double get restScale => game.boardUnit.s;

  @override
  double get inspectionScaleFactor => inspectionFactor(
        height: metrics.height.toDouble(),
        feetY: heroFeetRefY,
        k: 1,
        guard: game.boardGuard,
      );

  @override
  Vector2 get restFeet => game.heroFeet;

  @override
  double get armorVeil => stats.maxPv > 0
      ? (stats.armure / stats.maxPv).clamp(0.0, 1.0).toDouble()
      : 0.0;

  @override
  double get pileHeight => heroStackAboveCrown;

  /// Le haut de sa pile au repos : sa barre et ses languettes sont dessous.
  double get restPileTop =>
      restFeet.y - (metrics.height + pileHeight) * restScale;

  @override
  List<Rect> get ornamentRects => [
        ...?_crest?.zoneRects,
        ...bonusTabs.zoneRects,
        ...alterationTabs.zoneRects,
      ];

  @override
  void refreshBorderVisuals() => _refreshBorderVisuals();

  /// L'id du compteur du passif actif, que la languette nomme « Compteur ».
  String? get _counterId {
    final passive = game.currentRunState?.activePassive;
    return passive == null ? null : PassiveCounters.idOf(passive);
  }

  bool _isHighlighted = false;

  /// Cible possible d'une carte sur soi : le contour cyan (§5.8).
  void setHighlight(bool highlight) {
    if (_isHighlighted == highlight) return;
    _isHighlighted = highlight;
    if (isLoaded) _refreshBorderVisuals();
  }

  void _refreshBorderVisuals() {
    silhouette
      ..outline = isInspected
          ? SilhouetteOutline.amber
          : _isHighlighted
              ? SilhouetteOutline.cyan
              : SilhouetteOutline.none
      ..amberHalo = isInspected;
  }

  @override
  void onTapDown(TapDownEvent event) {
    game.handleHeroTap(event.pointerId);
  }

  @override
  Future<void> onLoad() async {
    mountSilhouette();
    final crest = HeroCrest(layout: ornamentLayout);
    _crest = crest;
    bonusTabs.place(ornamentLayout);
    alterationTabs.place(ornamentLayout);
    ornaments.addAll([crest, bonusTabs, alterationTabs]);
    refreshRestScale();
    refreshFiltering();
    _refreshOrnaments();
    _refreshBorderVisuals();
  }

  /// Relit ses languettes : la Séduction que montrent les ennemis a changé
  /// (biomes, vague 5, V29).
  void refreshSeduction() {
    if (isLoaded) _refreshOrnaments();
  }

  /// La barre, la paire, le compte à rebours et les languettes, relus sur
  /// [stats] ; la Séduction en tête, jamais sous « +N », sur les ennemis.
  void _refreshOrnaments() {
    _crest?.bar.setValues(
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: stats.armure,
      veil: armorVeil,
      text: l10n.heroHpBar(stats.currentPv, stats.maxPv),
    );
    _crest?.setStats(might: stats.effectiveMight, armor: stats.armure);
    final nextMark = MarkRules.byDeadline(stats).firstOrNull;
    _crest?.setCountdown(
      nextMark == null ? null : MarkRules.shownTurns(nextMark),
    );
    final readout = StatusReadout.of(
      stats,
      game.chargeCatalog,
      l10n,
      activeLocale,
      counterId: _counterId,
      isHero: true,
    );
    bonusTabs.setEntries(readout.left);
    alterationTabs.setEntries([
      ?SeductionStatus.of(game.shownSeduction, l10n),
      ...readout.right,
    ]);
  }

  /// Etat en attente pendant qu'une carte s'anime, sur le modele de
  /// `EnemyCard._pendingVisualInstance`.
  ///
  /// Le heros ne differait rien avant le 2026-08-29 : il appliquait ses
  /// reactions des la frame suivant le changement d'etat, donc environ 16 ms
  /// apres le son de la carte jouee. Une carte de soin ou d'armure produisait
  /// ainsi deux bruitages superposes. La resolution est desormais rendue a la
  /// frappe d'impact de l'animation, comme pour les ennemis.
  EntityStats? _pendingStats;
  bool _pendingSuppressArmorChange = false;
  bool _pendingPoisonDamage = false;
  int _pendingDebt = 0;

  /// L'état que la dette de ses Contrats laissera en touchant ; nul hors de sa
  /// chute.
  EntityStats? _owedStats;

  /// [poisonDamage] vrai : le Poison du heros vient de frapper (biomes, vague
  /// 3, M60) ; il suit l'etat retenu jusqu'a son application. [debt] : les PV
  /// que la dette de ses Contrats vient de lui prendre (vague 4, F21), qui se
  /// voient apres le reste.
  void updateStats(
    EntityStats newStats, {
    bool poisonDamage = false,
    int debt = 0,
  }) {
    if (identical(newStats, _owedStats)) return;
    // Le drapeau est consomme dans les deux branches : le laisser arme
    // jusqu'a la resolution le ferait s'appliquer a une mise a jour ulterieure
    // qui ne l'a pas demande.
    final suppress = suppressArmorChangeAnimation;
    suppressArmorChangeAnimation = false;

    if (game.isCardAnimating) {
      _pendingStats = newStats;
      _pendingSuppressArmorChange = suppress;
      _pendingPoisonDamage = _pendingPoisonDamage || poisonDamage;
      _pendingDebt += debt;
      return;
    }

    _showStats(newStats, suppress, poisonDamage: poisonDamage, debt: debt);
  }

  /// Applique ce qui attendait la frappe d'impact. Sans rien en attente, ne
  /// fait rien : appelable deux fois sans effet double.
  void resolvePendingVisualStats() {
    final pending = _pendingStats;
    if (pending == null) return;
    _pendingStats = null;
    final poisonDamage = _pendingPoisonDamage;
    _pendingPoisonDamage = false;
    final debt = _pendingDebt;
    _pendingDebt = 0;
    _showStats(
      pending,
      _pendingSuppressArmorChange,
      poisonDamage: poisonDamage,
      debt: debt,
    );
  }

  /// Montre [newStats] ; la dette, s'il y en a une, tombe de son total, et ses
  /// PV ne partent qu'a son arrivee. Un etat neuf la fait toucher aussitot.
  void _showStats(
    EntityStats newStats,
    bool suppressArmorChange, {
    required bool poisonDamage,
    required int debt,
  }) {
    _landDebt();
    final from = debt > 0 ? game.contractBoard.debtOrigin : null;
    if (from == null) {
      _applyStats(newStats, suppressArmorChange, poisonDamage: poisonDamage);
      return;
    }
    _applyStats(
      newStats.copyWith(currentPv: newStats.currentPv + debt),
      suppressArmorChange,
      poisonDamage: poisonDamage,
    );
    _owedStats = newStats;
    game.add(DebtStrike(debt: debt, from: from, hero: this, onLand: _landDebt));
  }

  void _landDebt() {
    final owed = _owedStats;
    if (owed == null) return;
    _owedStats = null;
    _applyStats(owed, false, poisonDamage: false, debtDamage: true);
  }

  /// Le Feu du heros resolu dans la transition (spec P-53, §5.2, F-a), lu sur
  /// chaque piste `explode` presente avant et apres : une rupture comptee en
  /// plus appelle l'eclair seul, sans boule de feu ; sinon, des points tombes
  /// a 0 appellent le rougeoiement. Le retrait de debug, qui vide les pistes,
  /// n'appelle rien.
  static ({bool burst, bool ember}) _ownFire(
    EntityStats oldStats,
    EntityStats newStats,
  ) {
    var burst = false;
    var ember = false;
    for (final MapEntry(key: id, value: track) in newStats.charges.entries) {
      if (track.rupture.kind != RuptureKind.explode) continue;
      final before = oldStats.charges[id];
      if (before == null) continue;
      if (track.ruptures > before.ruptures) {
        burst = true;
      } else if (ChargeRules.points(oldStats, id) > 0 &&
          ChargeRules.points(newStats, id) == 0) {
        ember = true;
      }
    }
    return (burst: burst, ember: ember);
  }

  /// Une marque a frappé dans la transition (bestiaire, vague 9, A31) : elle
  /// part dans l'écriture de son coup. La fin du combat en retire aussi, sans
  /// coup : aucune perte de PV, donc aucun crane.
  static bool _markStruck(EntityStats oldStats, EntityStats newStats) =>
      newStats.statuses.where(MarkRules.isMark).length <
      oldStats.statuses.where(MarkRules.isMark).length;

  void _applyStats(
    EntityStats newStats,
    bool suppressArmorChange, {
    required bool poisonDamage,
    bool debtDamage = false,
  }) {
    final ownFire = _ownFire(stats, newStats);
    triggerHitReactions(
      stats,
      newStats,
      suppressArmorChange: suppressArmorChange,
      fireDamage: ownFire.burst || ownFire.ember,
      markDamage: _markStruck(stats, newStats),
      poisonDamage: poisonDamage,
      debtDamage: debtDamage,
    );
    // Apres les reactions : le rougeoiement remplace la teinte des degats.
    if (ownFire.burst) {
      game.add(
        FireBurst(
          position: bodyCenter,
          radius: 1.5 * silhouetteRect.width,
        ),
      );
    }
    if (ownFire.ember) emberFlash();
    refreshChargeVisuals(stats, newStats);
    stats = newStats;
    _refreshOrnaments();
  }

  /// Son geste pour une carte ou une signature séduite, à la place de l'élan et
  /// du renfort (biomes, vague 5, V29).
  void seducedAnimation(SeducedPlay seduced) =>
      SeductionGesture.ofHero(this, seduced);

  void buffAnimation(String iconType) {
    final effectIcon = EffectIcon(iconType: iconType, position: pileTop);
    effectIcon.priority = GameConstants.priorityFloatingText;
    game.add(effectIcon);
  }
}
