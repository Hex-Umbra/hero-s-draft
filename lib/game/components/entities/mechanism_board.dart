import 'package:flame/components.dart';

import '../../../models/enemy_instance.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import 'enemy_card.dart';
import 'ferry_board.dart';
import 'mirror_board.dart';
import 'seduction_board.dart';
import 'theft_board.dart';

/// Ce qu'un mécanisme montre de son porteur sur le plateau (biomes, vague 5,
/// V28 à V30) : né avec la carte de [owner], posé sur le jeu, il ne lit que
/// l'état qu'elle montre. Il ne prend aucun appui.
abstract class MechanismBoard extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  MechanismBoard(this.owner)
      : super(priority: GameConstants.priorityMechanismBoard);

  final EnemyCard owner;

  /// Le bord gauche du corps de [owner] au repos, à l'écran : ni secousse ni
  /// fiche ne le déplacent.
  double get bodyLeft =>
      owner.restPosition.x - owner.metrics.left * owner.restScale;

  /// Ceux de [owner], un par trait qu'il porte ; vide pour tout autre ennemi.
  static List<MechanismBoard> of(EnemyCard owner) => [
        if (owner.data.mirror != null) MirrorBoard(owner),
        if (owner.data.theft != null) TheftBoard(owner),
        if (owner.data.seduction != null) SeductionBoard(owner),
        if (owner.data.crossing != null) FerryBoard(owner),
      ];

  /// [owner] vient de montrer [next] à la place de [before], à l'impact de la
  /// carte qui l'a changé ; les deux sont le même état quand l'écran se
  /// reconstruit sans rien de neuf. Peut venir avant `onLoad`.
  void show(EnemyInstance before, EnemyInstance next) {}

  /// [owner] quitte le plateau, ou éclôt en une autre espèce : appelé une seule
  /// fois. Qui a un geste d'adieu se retire lui-même à sa fin.
  void leave() => removeFromParent();

  @override
  bool containsLocalPoint(Vector2 point) => false;
}
