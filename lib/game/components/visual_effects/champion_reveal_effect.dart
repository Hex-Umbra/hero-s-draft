import 'dart:math';
import 'dart:ui' show VoidCallback;

import 'package:flame/effects.dart';

import '../../../models/data/encounter_rules_data.dart';
import '../../heros_draft_game.dart';
import '../../systems/champion_reveal.dart';
import '../../systems/layout_system.dart';
import '../entities/enemy_card.dart';

/// La sélection du champion à l'ouverture d'une élite (spec P-05 vague 7,
/// B3 à B5, B12, B13, B16, B17) : la marque visite les entrants, ralentit et
/// s'arrête sur le champion ; il échange sa place avec l'ennemi du milieu,
/// puis grandit et prend son renfort. Un `Effect` qui joue le déroulé du
/// module pur (`ChampionReveal.plan`), l'échange adouci ici, la croissance
/// par `scaleAt` : il ne bloque rien et n'écrit jamais l'état du combat — X
/// n'est tiré que pour l'affichage (B12).
///
/// Chacune de ses sorties rend la main par [onEnd], une fois : la fin du
/// déroulé, l'arrêt ([abort] : combat fini, champion parti) et le retrait du
/// composant, l'écran quitté.
class ChampionRevealEffect extends Effect {
  /// [entrants] : les ennemis du plateau dans l'ordre de l'état, le champion
  /// au milieu (B11).
  factory ChampionRevealEffect({
    required HerosDraftGame game,
    required List<EnemyCard> entrants,
    required EnemyCard champion,
    required EncounterRulesData rules,
    required Random random,
    required VoidCallback onEnd,
  }) {
    assert(entrants.indexOf(champion) == entrants.length ~/ 2);
    final startIndex = ChampionReveal.drawStartIndex(entrants.length, random);
    return ChampionRevealEffect._(
      game: game,
      plan: ChampionReveal.plan(
        rules.championReveal,
        entrants: entrants.length,
        startIndex: startIndex,
      ),
      order: ChampionReveal.startOrder(entrants, startIndex: startIndex),
      champion: champion,
      escort: ChampionReveal.escortView(champion.instance, rules),
      onEnd: onEnd,
    );
  }

  ChampionRevealEffect._({
    required HerosDraftGame game,
    required this.plan,
    required List<EnemyCard> order,
    required this.champion,
    required EscortView escort,
    required VoidCallback onEnd,
  })  : _game = game,
        _order = order,
        _escort = escort,
        _onEnd = onEnd,
        _swap = EnemySwap(order),
        super(LinearEffectController(plan.handAt));

  final HerosDraftGame _game;
  final ChampionRevealPlan plan;
  final EnemyCard champion;

  /// Les entrants dans l'ordre affiché au départ : la marque y saute.
  final List<EnemyCard> _order;
  final EscortView _escort;
  final VoidCallback _onEnd;
  final EnemySwap _swap;
  bool _reinforced = false;
  bool _ended = false;

  /// Pose le départ, avant la première image : aucune marque — le combat
  /// s'ouvre sans champion —, le champion à sa place X et à ses valeurs
  /// d'escorte. Les marques des soutiens se cachent jusqu'à l'arrêt de la
  /// couronne : le champion, souvent le plus fort, serait désigné avant
  /// (A21).
  void stage() {
    for (final card in _order) {
      card.showRevealMark(marked: false);
    }
    _game.stateSyncSystem?.hideSupportMarks(true);
    champion.showEscort(_escort);
    if (plan.hasSwap) _game.enemySwap = _swap;
  }

  @override
  void apply(double progress) {
    if (_ended) return;
    // Le champion mort ou parti, la sélection n'a plus d'objet (B8).
    if (champion.isDead || !_game.enemyCards.contains(champion)) {
      abort();
      return;
    }
    final t = progress * plan.handAt;
    final mark = plan.markAt(t);
    for (var i = 0; i < _order.length; i++) {
      final marked = i == mark;
      _order[i].showRevealMark(
        marked: marked,
        pulse: marked ? plan.stopPulseAt(t) : 0,
      );
    }
    if (t >= plan.stopAt) _game.stateSyncSystem?.hideSupportMarks(false);

    var moved = false;
    if (plan.hasSwap) {
      final swap = _ease(plan.swapProgress(t));
      if (swap != _swap.progress) {
        _swap.progress = swap;
        moved = true;
      }
    }
    final growth = plan.scaleAt(t);
    if (growth != champion.growth) {
      champion.growth = growth;
      moved = true;
    }
    // Le renfort arrive avec la croissance (B222).
    if (!_reinforced && t >= plan.growStart) {
      _reinforced = true;
      champion.showEscort(null);
    }
    if (moved) _game.repositionEnemies();
  }

  @override
  void onFinish() {
    super.onFinish();
    _end(settle: true);
  }

  /// Arrête la sélection sur son état final, et se retire.
  void abort() {
    _end(settle: true);
    removeFromParent();
  }

  /// Retiré sans avoir fini, le jeu quitté : la main est rendue, sans
  /// toucher un plateau qui part avec lui.
  @override
  void onRemove() {
    _end(settle: false);
    super.onRemove();
  }

  /// La sortie, une seule fois : [settle] pose l'état final du plateau — la
  /// marque suit l'état, le champion à sa taille, chacun à sa place dans
  /// l'ordre de l'état (B19) — ; puis la main revient au joueur.
  void _end({required bool settle}) {
    if (_ended) return;
    _ended = true;
    if (identical(_game.enemySwap, _swap)) _game.enemySwap = null;
    _game.stateSyncSystem?.hideSupportMarks(false);
    if (settle) {
      for (final card in _order) {
        card.endReveal();
      }
      if (!champion.isDead) champion.growth = plan.growScale;
      _game.repositionEnemies();
    }
    _onEnd();
  }

  /// L'adoucissement de la vidéo (`images_selection.py:36-38`), celui de
  /// `ChampionRevealPlan.scaleAt`.
  static double _ease(double x) => x * x * (3 - 2 * x);
}
