import '../../../models/enemy_instance.dart';
import '../../systems/seduction_rules.dart';
import 'mechanism_board.dart';

/// La Séduction sur le plateau (biomes, vague 5, V29) : le héros relit ses
/// statuts dès que son porteur entre, change de palier à l'écran, ou part.
class SeductionBoard extends MechanismBoard {
  SeductionBoard(super.owner);

  @override
  void onLoad() => _refreshHero();

  @override
  void show(EnemyInstance before, EnemyInstance next) {
    if (SeductionRules.chanceOf([before]) != SeductionRules.chanceOf([next])) {
      _refreshHero();
    }
  }

  @override
  void leave() {
    _refreshHero();
    super.leave();
  }

  void _refreshHero() => owner.game.heroCard?.refreshSeduction();
}
