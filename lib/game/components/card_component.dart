import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import '../../models/card_instance.dart';
import '../../models/data/card_data.dart';
import '../../models/seduced_play.dart';
import '../heros_draft_game.dart';
import '../game_constants.dart';
import '../services/card_rule_texts.dart';
import '../services/displayed_effect_value.dart';
import '../services/effect_resolver.dart';
import '../services/proportional_status.dart';
import '../systems/hud_layout.dart';
import 'entities/enemy_card.dart';
import 'visual_effects/ribbon_trail.dart';
import 'widgets/card_text_renderer.dart';
import 'visual_effects/card_animator.dart';
import 'widgets/card_renderer.dart';
import 'widgets/card_interaction_handler.dart';
import 'widgets/forbidden_seal.dart';
import 'widgets/seduction_token.dart';

class CardComponent extends PositionComponent
    with
        DragCallbacks,
        TapCallbacks,
        HasGameReference<HerosDraftGame>
    implements OpacityProvider {
  final CardInstance card;

  double _opacity = 1.0;

  @override
  double get opacity => _opacity;

  late final CardTextRenderer textRenderer;
  late final CardAnimator animator;
  late final CardRenderer renderer;
  late final CardInteractionHandler interactionHandler;

  // État visuel actuel (exposé aux classes d'accompagnement)
  bool isFlashing = false;
  bool isCancelling = false;
  bool isHoveringCancelZone = false;
  bool isPlayed = false;
  bool isEnteringHand = false;

  /// Vrai si elle entre en main depuis le plateau, et non depuis la pioche :
  /// de la fosse (biomes, vague 2, C46), ou de l'ennemi qui la tend (vague 4,
  /// F27). Elle en part à la taille qu'elle y avait.
  final bool fromBoard;

  /// Le vol d'une carte qui quitte le plateau, vers la main ou la défausse : sa
  /// durée, la hauteur de son arc en px réf de HUD, son inclinaison en degrés.
  static const double pitFlightSeconds = 0.5;
  static const double pitFlightRise = 13 * hudCqw;
  static const double pitFlightTilt = -10;

  bool get isSelected => game.focusedCard == this;

  /// Vrai si son infobulle se lit au survol, sans attendre qu'on la prenne.
  bool get tellsOnHover => false;

  @override
  set opacity(double value) {
    if (_opacity == value) return;
    _opacity = value;
  }

  bool get canAfford {
    if (!isLoaded || !isMounted) return true;
    final heroStats = game.currentRunState?.heroStats;
    // Sans run, la règle d'avant : seule une carte gratuite passe.
    if (heroStats == null) return card.currentCost <= 0;
    return EffectResolver.canAfford(card, heroStats);
  }

  Color getTypeColor() {
    if (!canAfford && !isFlashing) return Colors.redAccent;
    if (isCancelling) return Colors.grey;

    switch (card.data.type) {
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

  Color getBackgroundColor() {
    if (isCancelling) return const Color(0xFF1A1A1A);
    switch (card.data.type) {
      case CardType.attack:
        return const Color(0xFF4A1D1D);
      case CardType.skill:
        return const Color(0xFF152A4A);
      case CardType.power:
        return const Color(0xFF453215);
      case CardType.status:
        return const Color(0xFF2D2D2D);
    }
  }

  IconData getTypeIconData() {
    switch (card.data.type) {
      case CardType.attack:
        return Icons.hardware_rounded;
      case CardType.skill:
        return Icons.shield_rounded;
      case CardType.power:
        return Icons.auto_fix_high_rounded;
      case CardType.status:
        return Icons.warning_rounded;
    }
  }

  String get activeLocale {
    final context = game.buildContext;
    if (context != null) {
      return Localizations.localeOf(context).languageCode;
    }
    return 'fr'; // Langue par défaut en secours
  }

  String getTranslation(
    String Function(AppLocalizations) select, {
    String fallback = '',
  }) {
    final context = game.buildContext;
    if (context != null) {
      final localizations = AppLocalizations.of(context);
      if (localizations != null) {
        return select(localizations);
      }
    }
    return fallback;
  }

  String getTypeLabel() {
    switch (card.data.type) {
      case CardType.attack:
        return getTranslation((l) => l.cardTypeAttack, fallback: 'Attaque');
      case CardType.skill:
        return getTranslation((l) => l.cardTypeSkill, fallback: 'Compétence');
      case CardType.power:
        return getTranslation((l) => l.cardTypePower, fallback: 'Pouvoir');
      case CardType.status:
        return getTranslation((l) => l.cardTypeStatus, fallback: 'Statut');
    }
  }

  /// La parenthèse d'un statut proportionnel. Sans contexte, la traduction
  /// est vide et aucune ligne n'est écrite : le texte n'a pas de copie ici.
  String _statusHintLine(String Function(AppLocalizations) hint) {
    final text = getTranslation(hint);
    return text.isEmpty ? '' : '  ($text)\n';
  }

  Color getRarityColor() {
    final r = card.data.rarity.name.toLowerCase();
    if (r.contains('legendary')) return Colors.orangeAccent;
    if (r.contains('epic')) return Colors.purpleAccent;
    if (r.contains('rare')) return Colors.blueAccent;
    if (r.contains('uncommon')) return Colors.greenAccent;
    return Colors.white70;
  }

  List<Color> getRarityShineColors() {
    final baseColor = getRarityColor();
    final hsv = HSVColor.fromColor(baseColor);
    if (hsv.saturation < 0.15 || hsv.value < 0.15) {
      return [
        baseColor,
        Colors.white,
        const Color(0xFFE0E0E0),
        const Color(0xFFBDBDBD),
        Colors.white,
        baseColor,
      ];
    }
    final hue = hsv.hue;
    if (hue >= 340 || hue < 20) {
      return [baseColor, Colors.orangeAccent, Colors.red, Colors.pinkAccent, baseColor];
    } else if (hue >= 20 && hue < 50) {
      return [baseColor, Colors.amber, Colors.yellow, Colors.deepOrange, baseColor];
    } else if (hue >= 50 && hue < 70) {
      return [baseColor, Colors.lightGreenAccent, Colors.yellowAccent, Colors.amberAccent, baseColor];
    } else if (hue >= 70 && hue < 165) {
      return [baseColor, Colors.limeAccent, Colors.tealAccent, Colors.green, baseColor];
    } else if (hue >= 165 && hue < 200) {
      return [baseColor, Colors.cyanAccent, Colors.blueAccent, Colors.tealAccent, baseColor];
    } else if (hue >= 200 && hue < 260) {
      return [baseColor, Colors.cyan, Colors.indigoAccent, Colors.blue, baseColor];
    } else {
      return [baseColor, Colors.pinkAccent, Colors.deepPurpleAccent, Colors.purple, baseColor];
    }
  }

  void refreshVisuals() {
    textRenderer.refreshVisuals(1.0, isFlashing, isCancelling);
  }

  String _determineDamageType() {
    final lowerTitle =
        '${card.data.getName(activeLocale).toLowerCase()} ${card.data.id.toLowerCase()}';

    for (var effect in card.data.effects) {
      if (effect.type == 'apply_status') {
        if (effect.statusId == 'burn') return 'fire';
        if (effect.statusId == 'freeze') return 'cold';
        if (effect.statusId == 'shock') return 'electric';
        if (effect.statusId == 'poison') return 'poison';
      }
    }

    if (lowerTitle.contains('feu') ||
        lowerTitle.contains('fire') ||
        lowerTitle.contains('brûlure') ||
        lowerTitle.contains('burn')) {
      return 'fire';
    }
    if (lowerTitle.contains('glace') ||
        lowerTitle.contains('ice') ||
        lowerTitle.contains('gel') ||
        lowerTitle.contains('freeze') ||
        lowerTitle.contains('froid') ||
        lowerTitle.contains('cold')) {
      return 'cold';
    }
    if (lowerTitle.contains('foudre') ||
        lowerTitle.contains('thunder') ||
        lowerTitle.contains('shock') ||
        lowerTitle.contains('lightning') ||
        lowerTitle.contains('tonnerre') ||
        lowerTitle.contains('élec')) {
      return 'electric';
    }
    if (lowerTitle.contains('poison') ||
        lowerTitle.contains('tox') ||
        lowerTitle.contains('venin') ||
        lowerTitle.contains('venom')) {
      return 'poison';
    }
    return 'physical';
  }

  Color getElementalColor() {
    final type = _determineDamageType();
    switch (type) {
      case 'fire':
        return Colors.orangeAccent;
      case 'cold':
        return Colors.cyanAccent;
      case 'poison':
        return const Color(0xFF10B981); // Emerald green
      case 'electric':
        return Colors.amberAccent;
      case 'physical':
      default:
        return card.data.type == CardType.attack
            ? const Color(0xFFEF4444)
            : Colors.white70;
    }
  }

  /// La valeur que la face montre pour l'effet propre [index] de la carte,
  /// lue sur le héros et le combat comme le moteur la jouerait maintenant
  /// (`DisplayedEffectValue`). Lue par le badge et l'infobulle.
  int heroDisplayedValueAt(int index) => DisplayedEffectValue.ofCardEffect(
        card,
        index,
        hero: game.currentRunState?.heroStats,
        combat: game.currentCombatState,
      );

  String buildDetailedDescription() {
    String desc = '';

    // Prepend card details header matching the menu tooltip style
    String details = '';

    // 1. Target Type
    final targetHeader = activeLocale == 'fr' ? '🎯 Cible : ' : '🎯 Target: ';
    String targetText = '';
    switch (card.data.target) {
      case CardTarget.singleEnemy:
        targetText = getTranslation((l) => l.targetSingleEnemy, fallback: 'Single enemy');
        break;
      case CardTarget.allEnemies:
        targetText = getTranslation((l) => l.targetAllEnemies, fallback: 'All enemies');
        break;
      case CardTarget.self:
        targetText = getTranslation((l) => l.targetSelf, fallback: 'Self');
        break;
      case CardTarget.none:
        targetText = getTranslation((l) => l.targetNone, fallback: 'None');
        break;
    }
    details += '$targetHeader$targetText\n';

    // 2. Rarity
    final rarityHeader = activeLocale == 'fr' ? '💎 Rareté : ' : '💎 Rarity: ';
    String rarityText = '';
    switch (card.data.rarity) {
      case CardRarity.common:
        rarityText = getTranslation((l) => l.rarityCommon, fallback: 'Common');
        break;
      case CardRarity.uncommon:
        rarityText = getTranslation((l) => l.rarityUncommon, fallback: 'Uncommon');
        break;
      case CardRarity.rare:
        rarityText = getTranslation((l) => l.rarityRare, fallback: 'Rare');
        break;
      case CardRarity.epic:
        rarityText = getTranslation((l) => l.rarityEpic, fallback: 'Epic');
        break;
      case CardRarity.legendary:
        rarityText = getTranslation((l) => l.rarityLegendary, fallback: 'Legendary');
        break;
    }
    details += '$rarityHeader$rarityText\n';

    // 3. Type
    final typeHeader = activeLocale == 'fr' ? '🏷️ Type : ' : '🏷️ Type: ';
    final typeText = getTypeLabel();
    details += '$typeHeader$typeText\n';

    // 4. Cost
    final costHeader = activeLocale == 'fr' ? '⚡ Coût : ' : '⚡ Cost: ';
    details += '$costHeader${card.currentCost} Mana\n';
    // Les coûts en PV et en Armure, sous la ligne de mana ; sans contexte, la
    // traduction est vide et la ligne ne s'écrit pas.
    details += getTranslation((l) => CardRuleTexts.extraCosts(l, card.data)
        .map((line) => '  $line\n')
        .join());

    desc += '$details\n';

    final elementalType = _determineDamageType();
    if (card.data.effects.isNotEmpty && elementalType != 'physical') {
      final typeStr = elementalType == 'fire'
          ? (activeLocale == 'fr' ? 'FEU 🔥' : 'FIRE 🔥')
          : elementalType == 'cold'
          ? (activeLocale == 'fr' ? 'FROID ❄️' : 'COLD ❄️')
          : elementalType == 'poison'
          ? (activeLocale == 'fr' ? 'POISON 🧪' : 'POISON 🧪')
          : (activeLocale == 'fr' ? 'FOUDRE ⚡' : 'LIGHTNING ⚡');
      desc += '[$typeStr]\n';
    }

    desc += '${card.data.getDescription(activeLocale)}\n\n';

    if (card.exhaustsOnPlay) {
      desc +=
          '${getTranslation((l) => l.exhaustWarning, fallback: '⚠️ USAGE UNIQUE (Épuisement)')}\n\n';
    }

    // Les valeurs que la carte joue — rareté et runes comprises — viennent de
    // l'applicateur, seul à les calculer (spec P-43 E1, §4.2).
    final effects = card.effective.effects;
    for (var i = 0; i < effects.length; i++) {
      final effect = effects[i];
      // La valeur du badge : croissance, Puissance des dégâts par coup et
      // Puissance de statut comprises.
      final scaledValue = heroDisplayedValueAt(i);
      if (effect.type == 'damage') {
        final line = getTranslation(
          (l) => CardRuleTexts.damage(
            l,
            amount: scaledValue,
            hits: effect.hits,
            allEnemies: card.data.target == CardTarget.allEnemies,
          ),
          fallback: 'Inflige $scaledValue dégâts.',
        );
        desc += '• $line\n';
      }
      if (effect.type == 'heal') {
        desc +=
            '• ${getTranslation((l) => l.cardDescHeal(scaledValue), fallback: 'Soigne $scaledValue PV.')}\n';
      }
      if (effect.type == 'armor') {
        desc +=
            '• ${getTranslation((l) => l.cardDescArmor(scaledValue), fallback: 'Donne $scaledValue Armure.')}\n';
      }
      if (effect.type == 'gain_mana') {
        desc +=
            '• ${getTranslation((l) => l.cardDescGainMana(scaledValue), fallback: 'Gagne $scaledValue Mana.')}\n';
      }
      if (effect.type == 'draw') {
        desc +=
            '• ${getTranslation((l) => l.cardDescDraw(scaledValue), fallback: 'Pioche $scaledValue cartes.')}\n';
      }
      if (effect.type == 'apply_status') {
        final duration = effect.duration ?? 1;
        final charge = game.chargeCatalog[effect.statusId ?? ''];
        if (charge != null) {
          desc +=
              '• ${getTranslation((l) => l.cardDescStatusCharge(scaledValue, charge.name(activeLocale)), fallback: '${charge.name(activeLocale)} $scaledValue')}\n';
          desc += '  (${charge.describe(activeLocale)})\n';
        }
        switch (effect.statusId) {
          case 'might':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusMight(scaledValue, duration), fallback: 'Gagne $scaledValue Puissance pendant $duration tours.')}\n';
            break;
          case 'armor_regen':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusArmorRegen(scaledValue, duration), fallback: 'Pendant $duration tours, gagne $scaledValue Armure au début du tour.')}\n';
            break;
          case 'poison':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusPoisonDuration(scaledValue, duration), fallback: 'Applique $scaledValue Poison pendant $duration tours.')}\n';
            desc += activeLocale == 'fr'
                ? '  (Subit des dégâts égaux au Poison au début de son tour, puis la durée diminue)\n'
                : '  (Takes damage equal to Poison at turn start, then duration decreases)\n';
            break;
          case 'weakness':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusWeaknessDuration(scaledValue, duration), fallback: 'Applique $scaledValue Faiblesse pendant $duration tours.')}\n';
            desc += _statusHintLine((l) => l.statusWeaknessHint(
                ProportionalStatus.weakness.percentPerPoint,
                ProportionalStatus.weakness.maxPercent));
            break;
          case 'vulnerable':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusVulnerableDuration(scaledValue, duration), fallback: 'Applique $scaledValue Vulnérable pendant $duration tours.')}\n';
            desc += _statusHintLine((l) => l.statusVulnerableHint(
                ProportionalStatus.vulnerable.percentPerPoint,
                ProportionalStatus.vulnerable.maxPercent));
            break;
          case 'might_regen':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusMightRegen(scaledValue, duration), fallback: 'Gagne $scaledValue Éveil de Puissance pendant $duration tours.')}\n';
            break;
          case 'mana_regen':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusManaRegen(scaledValue, duration), fallback: 'Pendant $duration tours, gagne $scaledValue Mana au début du tour.')}\n';
            break;
          case 'hp_regen':
            desc +=
                '• ${getTranslation((l) => l.cardDescStatusHpRegen(scaledValue, duration), fallback: 'Pendant $duration tours, récupère $scaledValue PV au début du tour.')}\n';
            break;
        }
      }
      // La croissance de l'effet, en parenthèse ; vide sans contexte, la ligne
      // ne s'écrit pas.
      final scale = effect.scaleWith;
      if (scale != null) {
        final text = getTranslation((l) => CardRuleTexts.scale(l, scale, game.chargeCatalog));
        if (text.isNotEmpty) desc += '  ($text)\n';
      }
    }

    // Une ligne par rune, au niveau total de ses exemplaires — celui que joue
    // le moteur —, lue dans la donnée (spec P-43 E1, §5.2), la Puissance de
    // statut comprise, comme les badges (`DisplayedEffectValue`).
    final runeLines = DisplayedEffectValue.runeLines(card, activeLocale,
        hero: game.currentRunState?.heroStats);
    if (runeLines.isNotEmpty) {
      // Le même dans les deux langues, en ligne : la couche Flame, hors de la
      // règle ARB de `lib/ui/` (spec P-43 E2, §5.7).
      desc += '\n\n=== RUNES ===';
      for (final line in runeLines) {
        desc += '\n• $line';
      }
    }

    return desc.trim();
  }

  Vector2 originalPosition = Vector2.zero();
  double originalAngle = 0;
  int basePriority = 10;

  bool isDragging = false;
  double targetTilt = 0;
  RibbonTrail? activeTrail;
  double foilTime = 0.0;

  // Paramètres visuels
  static const double cardWidth = GameConstants.cardWidth;
  static const double cardHeight = GameConstants.cardHeight;

  final Paint borderPaint = Paint()
    ..color = Colors.blueAccent
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  CardComponent(this.card, {this.fromBoard = false})
      : super(size: Vector2(cardWidth, cardHeight)) {
    anchor = Anchor.center;
    textRenderer = CardTextRenderer(this);
    animator = CardAnimator(this);
    renderer = CardRenderer(this);
    interactionHandler = CardInteractionHandler(this);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDragging) {
      angle += (targetTilt - angle) * 15 * dt;
      targetTilt += (0 - targetTilt) * 5 * dt;

      animator.spawnTrailParticles();
      activeTrail?.addPoint(position);
    }
    if (game.hoveredCard == this) {
      foilTime += dt * 3.0;
    }
  }

  @override
  Future<void> onLoad() async {
    if (!fromBoard) scale = Vector2.all(game.handCardScale);
    refreshVisuals();
  }

  @override
  void onRemove() {
    game.landCard(this);
    super.onRemove();
  }

  Vector2 _lastSize = Vector2.zero();

  @override
  void onGameResize(Vector2 size) {
    if (_lastSize == size) return;
    _lastSize = size.clone();
    super.onGameResize(size);

    if (!isDragging &&
        game.focusedCard != this &&
        !(fromBoard && isEnteringHand)) {
      scale = Vector2.all(game.handCardScale);
    }
  }

  @override
  void render(Canvas canvas) {
    renderer.render(canvas);
    game.gravePit
        .markOn(card.uniqueId)
        ?.paint(canvas, size.x, opacity: opacity);
    if (bearsSeal) ForbiddenSeal.paintOnCard(canvas, size.x, opacity);
    final seduction = isPlayed ? 0 : game.seductionOf(card);
    if (seduction > 0) {
      SeductionToken.paintOnCard(
        canvas,
        size.x,
        chance: seduction,
        locale: activeLocale,
        opacity: opacity,
      );
    }
  }

  /// Vrai si elle est en main et qu'une loi l'interdit (biomes, vague 4, F25).
  bool get bearsSeal => !isPlayed && game.showsForbidden(card.data.type);

  void superRender(Canvas canvas) {
    super.render(canvas);
  }

  @override
  void onTapDown(TapDownEvent event) => interactionHandler.onTapDown(event);

  /// Les effets de la dernière pose demandée, montés ou encore en attente
  /// d'ajout : un effet n'entre dans [children] qu'à la frame suivante.
  final List<Effect> _poseEffects = [];

  /// Le seul écrivain de la pose d'une carte en main : la place, l'angle et
  /// l'échelle en [duration] secondes. Remplace toute pose en cours, même
  /// demandée dans la même frame — deux `MoveEffect.to`, relatifs à leur
  /// départ, s'additionneraient (la main qui se range, puis la carte qui cesse
  /// d'être survolée, finissait sous l'écran à une échelle négative).
  void animateToPose(
    Vector2 target, {
    required double angle,
    required double scale,
    required double duration,
    required Curve curve,
    VoidCallback? onComplete,
  }) {
    cancelPose();
    _poseEffects.addAll([
      MoveEffect.to(target, EffectController(duration: duration, curve: curve)),
      RotateEffect.to(angle, EffectController(duration: duration, curve: curve)),
      ScaleEffect.to(
        Vector2.all(scale),
        EffectController(duration: duration, curve: curve),
        onComplete: onComplete,
      ),
    ]);
    addAll(_poseEffects);
  }

  /// Arrête la pose en cours, effets en attente d'ajout compris.
  void cancelPose() {
    for (final effect in _poseEffects) {
      if (effect.parent == this) effect.removeFromParent();
    }
    _poseEffects.clear();
    removeAll(children.where(
      (child) => child is MoveEffect || child is RotateEffect || child is ScaleEffect,
    ));
  }

  void clearEffects() {
    cancelPose();
    final effects = children.whereType<Effect>().toList();
    if (effects.isNotEmpty) {
      removeAll(effects);
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    interactionHandler.onDragStart(event);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    interactionHandler.onDragUpdate(event);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    interactionHandler.onDragEnd(event);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    interactionHandler.onDragCancel(event);
  }

  void shakeAnimation() {
    animator.shakeAnimation();
  }

  void playAnimation(
    EnemyCard? target, {
    SeducedPlay? seduced,
    required VoidCallback onImpact,
    required VoidCallback onComplete,
  }) {
    animator.playAnimation(
      target,
      seduced: seduced,
      onImpact: onImpact,
      onComplete: onComplete,
    );
  }

  void applyFlashVisual() {
    isFlashing = true;
    borderPaint.color = Colors.white;
    refreshVisuals();
  }
}
