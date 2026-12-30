import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart' show Cubic, Curves;

import '../../../models/data/enemy_scenes.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../entities/enemy_card.dart';

/// Le plan d'un dialogue : le plateau grandit de [scale] autour du haut de son
/// milieu, puis monte de [lift], en px réf.
enum SpeechShot {
  seated(scale: 2.1, lift: 80, wordsTop: 715),
  kneeling(scale: 1.9, lift: 135, wordsTop: 735);

  const SpeechShot({
    required this.scale,
    required this.lift,
    required this.wordsTop,
  });

  final double scale;
  final double lift;

  /// Le haut de ses mots à l'écran, sous lui.
  final double wordsTop;
}

/// Ce que le plateau montre des deux scènes du boss de la finale (biomes, vague
/// 6, W34, W35) : la vue qui s'approche de lui quand il parle, le lieu effacé
/// autour, ses scènes en images, et l'attente de ce qui se voit.
class FinaleView extends Component with HasGameReference<HerosDraftGame> {
  FinaleView() : super(priority: GameConstants.prioritySpeech);

  static const double _seconds = 0.9;
  static const Cubic _viewCurve = Cubic(0.3, 0, 0.2, 1);
  static const Offset _pivot = Offset(960, 330);

  /// Le blanc qui efface le lieu : ses traces pâles en haut, rien en bas, où
  /// les mots s'écrivent.
  static const Color _veil = Color(0xFFF6F5F1);
  static const double _veilTopOpacity = 0.93;
  static const double _veilFadeTop = 540;
  static const double _veilFadeBottom = 585;

  SpeechShot _shot = SpeechShot.seated;
  bool _isClose = false;

  /// L'avancée de la vue vers le boss, de 0 à 1.
  double _progress = 0;

  final List<(bool Function(), Completer<void>)> _awaited = [];

  bool get isActive => _progress > 0;

  /// S'achève à la première image où [isTrue] ; jamais, l'écran quitté.
  Future<void> _when(bool Function() isTrue) {
    final seen = Completer<void>();
    _awaited.add((isTrue, seen));
    return seen.future;
  }

  EnemyCard? get _boss =>
      game.sceneStage?.owner ??
      game.enemyCards.where((card) => card.instance.isBoss).firstOrNull;

  /// Vrai si les scènes du boss montrent ce qu'elles doivent, ou s'il n'en a
  /// pas à l'écran.
  bool get _isPosed {
    final stage = game.sceneStage;
    return stage == null || !stage.isMounted || stage.isSettled;
  }

  /// S'achève quand le boss est là, dans sa première pose.
  Future<void> bossReady() => _when(
        () =>
            (_boss?.isMounted ?? false) &&
            (game.sceneStage?.isMounted ?? true) &&
            _isPosed,
      );

  /// S'achève quand le dernier ennemi est tombé, une fois la carte qui l'a
  /// frappé posée.
  Future<void> boardCleared() => _when(
        () =>
            (game.currentCombatState?.isCombatEnded ?? false) &&
            !game.isCardAnimating &&
            game.enemyCards.isEmpty &&
            _isPosed,
      );

  void approach(SpeechShot shot) {
    _shot = shot;
    _isClose = true;
    if (game.reducesAnimations) _progress = 1;
  }

  /// S'achève quand la vue a reculé.
  Future<void> withdraw() {
    _isClose = false;
    if (game.reducesAnimations) _progress = 0;
    return _when(() => !isActive);
  }

  /// Le boss prend sa vraie forme. Sa dernière image tient jusqu'à [takeStance] :
  /// rien ne passe entre les deux.
  Future<void> transform() async {
    final stage = game.sceneStage;
    if (stage == null || !stage.isMounted) return;
    stage.rest(null);
    await stage.play(const [
      SceneMoment.seize,
      SceneMoment.transform,
      SceneMoment.divine,
    ]);
  }

  /// Le boss prend la pose de son état.
  void takeStance() => _boss?.takeStance();

  /// Ce qui reste du boss s'en va.
  Future<void> depart() async {
    final stage = game.sceneStage;
    if (stage == null || !stage.isMounted) return;
    await stage.playOut(const [SceneMoment.endDust]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final step = dt / _seconds;
    _progress = (_progress + (_isClose ? step : -step)).clamp(0.0, 1.0);
    final seen = [
      for (final wait in _awaited)
        if (wait.$1()) wait,
    ];
    for (final wait in seen) {
      _awaited.remove(wait);
      wait.$2.complete();
    }
  }

  /// Pose la vue sur tout ce que peint le plateau.
  void frame(Canvas canvas) {
    final s = game.boardUnit.s;
    final t = _viewCurve.transform(_progress);
    final pivot = Offset(game.size.x / 2, _pivot.dy * s);
    canvas
      ..translate(pivot.dx, pivot.dy - _shot.lift * s * t)
      ..scale(1 + (_shot.scale - 1) * t)
      ..translate(-pivot.dx, -pivot.dy);
  }

  @override
  void render(Canvas canvas) {
    if (!isActive) return;
    final s = game.boardUnit.s;
    final opacity = Curves.ease.transform(_progress);
    canvas.drawRect(
      Rect.fromLTRB(
        -game.size.x,
        -game.size.y,
        2 * game.size.x,
        2 * game.size.y,
      ),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, _veilFadeTop * s),
          Offset(0, _veilFadeBottom * s),
          [
            _veil.withValues(alpha: _veilTopOpacity * opacity),
            _veil.withValues(alpha: opacity),
          ],
        ),
    );
    if (_boss case final boss? when boss.isMounted) boss.renderTree(canvas);
  }
}
