import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import '../components/card_component.dart';
import '../components/entities/bone_card.dart';
import '../components/entities/enemy_card.dart';
import '../components/entities/part_card.dart';
import '../../models/data/sprite_facing.dart';
import '../heros_draft_game.dart';
import 'arc_layout.dart';
import 'enemy_gaze.dart';
import 'ornament_layout.dart';

/// L'échange de la sélection du champion (spec P-05 vague 7, B4, B12) : les
/// ennemis partent de leur place dans [from], l'ordre affiché au départ, vers
/// la leur dans l'ordre de l'état, que l'arc suit ; [progress], déjà adouci,
/// de 0 à 1. Seule la séquence de la sélection l'écrit.
class EnemySwap {
  EnemySwap(this.from);

  final List<EnemyCard> from;
  double progress = 0;

  /// Où chacun regarde au départ et à l'arrivée, que l'arc fige à la première
  /// image (biomes, vague 3, M71) : les deux dispositions ne bougent plus.
  ({Gazes from, Gazes to})? gazes;
}

/// Où regarde chaque ennemi d'une disposition.
typedef Gazes = Map<EnemyCard, SpriteFacing>;

class LayoutSystem extends Component with HasGameReference<HerosDraftGame> {
  void layoutHand() {
    final handCards = game.handCards;
    if (handCards.isEmpty) return;

    final frame = game.handFrame();

    for (int i = 0; i < handCards.length; i++) {
      final card = handCards[i];
      card.basePriority = 10 + i;

      card.originalPosition = Vector2(frame.raised[i].x, frame.raised[i].y);
      card.originalAngle = frame.raised[i].angle;

      if (card.isDragging) continue;

      final target = game.handTarget(card, frame);
      card.animateToPose(
        target.position,
        angle: target.angle,
        scale: target.scale,
        duration: !card.isEnteringHand
            ? 0.35
            : card.fromBoard
                ? CardComponent.pitFlightSeconds
                : 0.7,
        curve: card.isEnteringHand && card.fromBoard
            ? Curves.easeInOutCubic
            : Curves.easeOutCubic,
        onComplete: card.isEnteringHand ? () {
          card.isEnteringHand = false;
          // Arrivée en main, la carte devient survolable : le pointeur
          // immobile au-dessus d'elle doit la désigner sans bouger.
          game.refreshHover();
        } : null,
      );

      if (card != game.hoveredCard && card != game.focusedCard) {
        card.priority = card.basePriority;
      }
    }

    // Les places au repos viennent de changer sous un pointeur peut-être
    // immobile : l'arbitre du survol relit la main.
    game.refreshHover();
  }

  /// Pose les os d'un ennemi tombé, brisés compris, dans leur rangée (biomes,
  /// vague 2, C32) : hors de l'arc, à l'échelle qu'il donnait à leur porteur.
  void _placeBones({required bool resized}) {
    for (final bone in [
      ...game.enemyCards.whereType<BoneCard>(),
      ...game.brokenBones,
    ]) {
      bone.place(bone.rowFeet, depth: bone.rank, glide: !resized);
    }
  }

  /// Vrai dès qu'un boss a pris place : les ennemis glissent vers leurs places
  /// neuves jusqu'à la fin du combat, boss mort compris.
  bool _bossFight = false;

  /// L'échange en cours, s'il porte sur [enemyCards] ; nul hors de lui.
  EnemySwap? _runningSwap(List<EnemyCard> enemyCards) {
    final swap = game.enemySwap;
    return swap != null &&
            swap.progress < 1 &&
            swap.from.length == enemyCards.length &&
            enemyCards.every(swap.from.contains)
        ? swap
        : null;
  }

  /// Où regardent [cards], rangés dans cet ordre, chacun venant de [current].
  Gazes _gazesIn(
    List<EnemyCard> cards,
    SpriteFacing? Function(EnemyCard enemy) current,
  ) {
    final boss = cards.indexWhere((enemy) => enemy.holdsCenter);
    return Map.fromIterables(
      cards,
      boardGazes(
        [for (final enemy in cards) enemy.drawnFacing],
        current: [for (final enemy in cards) current(enemy)],
        boss: boss < 0 ? null : boss,
      ),
    );
  }

  /// Les cartes que l'arc place, dans son ordre : le corps d'un ennemi fait de
  /// parties y prend le rang de son premier membre encore là (biomes, vague 4,
  /// F23).
  List<EnemyCard> get _arcCards => {
        for (final card in game.enemyCards)
          if (card is PartCard)
            card.body
          else if (card.isOnArc)
            card,
      }.toList();

  /// Pose les ennemis sur l'arc (spec P-05 vague 3 bis, §5.3) : leurs pieds,
  /// le facteur commun `k`, le rang de profondeur de chacun (A6). Tant qu'un
  /// boss vit, il tient le centre et les autres se rangent autour de lui
  /// (bestiaire, vague 10, A31). Le sens de chacun se lit d'abord, à son rang
  /// (biomes, vague 3, M63) : les étendues, puis les places, en suivent.
  /// [resized] vrai, l'écran a changé : chacun saute à sa place. Le seul
  /// écrivain de la place et du sens d'un ennemi.
  void repositionEnemies({bool resized = false}) {
    _placeBones(resized: resized);
    final enemyCards = _arcCards;
    if (enemyCards.isEmpty) {
      // Le dernier ennemi de l'arc vient de partir : il ne reste pas survolé.
      game.refreshEntityHover();
      return;
    }

    final unit = game.boardUnit;
    ArcPlacement placeAll(List<EnemyCard> cards, Gazes gazes) {
      final entities = [
        for (final enemy in cards) enemy.arcEntity(gazes[enemy]!),
      ];
      final bandHalfWidth = arcBandHalfWidth(game.size.x, unit.s);
      final boss = cards.indexWhere((enemy) => enemy.holdsCenter);
      return boss < 0
          ? placeOnArc(
              entities,
              bandHalfWidth: bandHalfWidth,
              guard: game.boardGuard,
            )
          : placeAroundBoss(
              entities,
              boss: boss,
              bandHalfWidth: bandHalfWidth,
              screenHalfWidth: game.size.x / (2 * unit.s),
              stackHalfWidth: enemyBarSize.width / 2,
              guard: game.boardGuard,
            );
    }

    final swap = _runningSwap(enemyCards);
    if (swap != null && swap.gazes == null) {
      final from = _gazesIn(swap.from, (enemy) => enemy.gaze);
      swap.gazes =
          (from: from, to: _gazesIn(enemyCards, (enemy) => from[enemy]));
    }
    final gazes =
        swap?.gazes!.to ?? _gazesIn(enemyCards, (enemy) => enemy.gaze);
    final placement = placeAll(enemyCards, gazes);
    if (enemyCards.any((enemy) => enemy.holdsCenter)) _bossFight = true;
    var places = placement.feet;
    var k = placement.k;

    // Pendant l'échange, chacun glisse de sa place dans l'ordre du départ à
    // la sienne dans l'ordre de l'état, et se tourne au milieu du trajet.
    var shown = gazes;
    if (swap != null) {
      final from = placeAll(swap.from, swap.gazes!.from);
      final p = swap.progress;
      if (p < 0.5) shown = swap.gazes!.from;
      places = [
        for (var i = 0; i < enemyCards.length; i++)
          Offset.lerp(
            from.feet[swap.from.indexOf(enemyCards[i])],
            placement.feet[i],
            p,
          )!,
      ];
      k = from.k + (placement.k - from.k) * p;
    }

    game.boardK = k;
    final ranks = depthRanks([for (final feet in places) feet.dy]);
    final depths = depthSlots(
      ranks,
      [for (final enemy in enemyCards) enemy.depthSlots],
    );
    for (var i = 0; i < enemyCards.length; i++) {
      final feet = unit.toScreen(places[i], screenWidth: game.size.x);
      enemyCards[i]
        ..look(shown[enemyCards[i]]!)
        ..place(
          Vector2(feet.dx, feet.dy),
          depth: depths[i],
          glide: _bossFight && !resized,
        );
    }

    // Le plateau vient de changer sous un pointeur peut-être immobile :
    // l'arbitre du survol relit les entités.
    game.refreshEntityHover();
  }
}
