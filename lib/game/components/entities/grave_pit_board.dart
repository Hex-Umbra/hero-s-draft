import 'dart:math';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../../models/card_instance.dart';
import '../../../models/combat_state.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/grave_pit.dart';
import '../../game_constants.dart';
import '../../heros_draft_game.dart';
import '../../systems/hud_layout.dart';
import '../../systems/pit_rules.dart';
import '../card_component.dart';
import '../visual_effects/board_shout.dart';
import '../visual_effects/debris_burst.dart';
import '../widgets/bury_mark.dart';
import '../widgets/ornament_paint.dart';

/// La fosse du Fossoyeur, à gauche du plateau (biomes, vague 2, C30, C46) : ses
/// trous, les cartes qui y dorment et la jauge du déterrement. Elle ne montre
/// que l'état que [show] lui donne, à l'instant où son porteur montre le sien ;
/// sans porteur, rien. Elle ne prend aucun appui.
class GravePitBoard extends PositionComponent
    with HasGameReference<HerosDraftGame> {
  GravePitBoard() : super(priority: GameConstants.priorityGravePit);

  /// Son coin haut gauche, en parts de l'écran. Sur un écran étroit, où elle
  /// passerait sur le boss et sur l'Armure du héros, elle se serre à
  /// gauche : sa largeur et son bord droit ont leur limite.
  static const double _leftShare = 0.215;
  static const double _topShare = 0.315;
  static const double _maxWidthShare = 0.45;
  static const double _maxRightShare = 0.47;

  /// Ses mesures, en px réf de HUD : celles de la page du combat.
  static const double _width = 18.5 * hudCqw;
  static const Size _hole = Size(5 * hudCqw, 7.57 * hudCqw);
  static const double _holeGap = 0.5 * hudCqw;
  static const double _holesTop = 1.775 * hudCqw;
  static const double _radius = 0.4 * hudCqw;
  static const Rect _gauge = Rect.fromLTWH(
    0,
    _holesTop + 7.57 * hudCqw + 0.6 * hudCqw,
    _width,
    1.5 * hudCqw,
  );

  /// La hauteur des deux cris, en part de l'écran.
  static const double _shoutTop = 0.47;

  GravePit _pit = GravePit();
  EnemyInstance? _bearer;
  Burial _burial = Burial.noMark;
  OutlinedLabel? _title;

  /// Nul tant que la jauge ne se montre pas : en phase ennemie, ou si rien ne
  /// se déterre.
  OutlinedLabel? _effort;

  final List<_PitCard> _cards = [];

  /// Le porteur dont la fosse se montre ; nul, rien n'est dessiné.
  String? get bearerId => _bearer?.id;

  /// Ce que dit l'annonce de l'ennemi [enemyId] s'il enterre (C8).
  Burial burialOf(String enemyId) =>
      enemyId == bearerId ? _burial : Burial.noMark;

  /// La marque que porte la carte [cardId] : grise si son porteur ne jouera
  /// pas ; nulle si elle n'est pas marquée.
  BuryMark? markOn(String cardId) => _pit.markedCardId != cardId
      ? null
      : _bearer!.losesAction
          ? BuryMark.dull
          : BuryMark.live;

  /// Vrai tant que la carte [cardId] est dans son trou : elle n'entre pas
  /// encore en main.
  bool holds(String cardId) =>
      _cards.any((card) => card.inHole && card.card.uniqueId == cardId);

  /// Montre la fosse de [state] : les cartes neuves y tombent, celles qui n'y
  /// sont plus s'envolent. Sans porteur, tout disparaît, sauf une carte déjà
  /// en train de sortir.
  void show(CombatState state) {
    final bearer = PitRules.bearerOf(state.enemies);
    final pit = bearer == null ? GravePit() : state.pit;
    _followCards(pit.buried, abandoned: bearer == null);

    // Pendant la phase ennemie, l'annonce reste celle du tour du joueur : la
    // carte vient de partir, la pelle ne grise pas pour autant.
    if (bearer == null) {
      _burial = Burial.noMark;
    } else if (state.turnPhase == TurnPhase.player || bearer.id != bearerId) {
      _burial = PitRules.burialOf(state, bearer.id);
    }
    _bearer = bearer;
    _pit = pit;
    if (bearer == null) return;

    _title = OutlinedLabel(
      _l10n.pitTitle,
      fontSize: 1.25 * hudCqw,
      color: Colors.white,
    );
    final threshold = bearer.unearthThreshold;
    _effort = threshold == null || state.turnPhase != TurnPhase.player
        ? null
        : OutlinedLabel(
            _l10n.pitEffort(pit.effort, threshold),
            fontSize: 1.05 * hudCqw,
            color: Colors.white,
          );
  }

  /// Relit les cartes enterrées : leurs valeurs suivent le héros, comme celles
  /// de la main.
  void refreshCards() {
    for (final card in _cards) {
      card.refreshVisuals();
    }
  }

  AppLocalizations get _l10n {
    final context = game.buildContext;
    return lookupAppLocalizations(
      context == null ? const Locale('fr') : Localizations.localeOf(context),
    );
  }

  void _followCards(List<CardInstance> buried, {required bool abandoned}) {
    final wanted = {for (final card in buried) card.uniqueId};
    for (final card in [..._cards.where((card) => card.isResting)]) {
      if (wanted.contains(card.card.uniqueId)) continue;
      if (abandoned) {
        _drop(card);
      } else {
        card.leave();
        _jolt(0.2);
      }
    }
    for (final (hole, card) in buried.indexed) {
      if (holds(card.uniqueId)) continue;
      final fallen = _PitCard(card, this, _holeRect(hole).center);
      _cards.add(fallen);
      add(fallen);
      _jolt(0.45);
    }
  }

  void _drop(_PitCard card) {
    _cards.remove(card);
    card.removeFromParent();
  }

  /// La carte touche le fond de son trou.
  void _land(_PitCard card) =>
      _burst(card, _l10n.pitShoutBuried, count: 16, force: 0.8, jolt: 0.5);

  /// La carte quitte son trou : la main la reprend là où elle est, ou, pleine,
  /// la laisse voler jusqu'à la défausse (C11).
  void _takeOff(_PitCard card) {
    _burst(card, _l10n.pitShoutUnearthed, count: 18, force: 1, jolt: 0.45);
    final center = positionOf(card.position);
    final entered = game.stateSyncSystem!.enterHandFromPit(
      card.card.uniqueId,
      position: center,
      scale: card.scale.x * scale.x,
    );
    if (entered) {
      _drop(card);
      return;
    }
    final pile = HudLayout.of(Size(game.size.x, game.size.y));
    card.flyTo(
      toLocal(Vector2(pile.discardPileCenter.dx, pile.discardPileCenter.dy)),
      pile.pileSize.width / scale.x / GameConstants.cardWidth,
    );
  }

  /// La terre vole, le plateau tremble, le cri claque.
  void _burst(
    _PitCard card,
    String shout, {
    required int count,
    required double force,
    required double jolt,
  }) {
    game
      ..add(
        DebrisBurst(
          position: positionOf(card.home + Vector2(0, 1.2 * hudCqw)),
          unit: scale.x,
          colors: DebrisBurst.earth,
          count: count,
          force: force,
        ),
      )
      ..add(BoardShout(shout, top: _shoutTop));
    _jolt(jolt);
  }

  void _jolt(double cqw) => game.shake.jolt(cqw * hudCqw * scale.x);

  Rect _holeRect(int index) {
    final count = _bearer?.data.pitSize ?? 0;
    final row = count * _hole.width + (count - 1) * _holeGap;
    return Offset(
          (_width - row) / 2 + index * (_hole.width + _holeGap),
          _holesTop,
        ) &
        _hole;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final unit = min(hudUnitFor(size.y), size.x * _maxWidthShare / _width);
    position = Vector2(
      min(size.x * _leftShare, size.x * _maxRightShare - _width * unit),
      size.y * _topShare,
    );
    scale = Vector2.all(unit);
  }

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void render(Canvas canvas) {
    final bearer = _bearer;
    if (bearer == null) return;
    _title!.paintCentered(
      canvas,
      Offset(_width / 2, _title!.size.height / 2),
    );
    for (var i = 0; i < bearer.data.pitSize!; i++) {
      _paintHole(canvas, _holeRect(i));
    }
    if (_effort case final effort?) {
      _paintGauge(canvas, effort, _pit.effort / bearer.unearthThreshold!);
    }
  }

  /// Un trou noir, son ombre qui descend des bords, son liseré de bois.
  static void _paintHole(Canvas canvas, Rect rect) {
    final hole = RRect.fromRectAndRadius(rect, const Radius.circular(_radius));
    canvas
      ..drawRRect(hole, Paint()..color = const Color(0xD9120C08))
      ..save()
      ..clipRRect(hole)
      ..drawRRect(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 * hudCqw
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5 * hudCqw),
      )
      ..restore()
      ..drawRRect(
        hole.inflate(0.06 * hudCqw),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.12 * hudCqw
          ..color = const Color(0xFF5B4128),
      );
  }

  /// La jauge : sa barre s'arrête au plein, son nombre non.
  static void _paintGauge(Canvas canvas, OutlinedLabel label, double share) {
    final frame = RRect.fromRectAndRadius(
      _gauge,
      const Radius.circular(_radius),
    );
    canvas
      ..drawRRect(frame, Paint()..color = const Color(0xCC101010))
      ..save()
      ..clipRRect(frame)
      ..drawRect(
        Rect.fromLTWH(
          _gauge.left,
          _gauge.top,
          _gauge.width * min(1, share),
          _gauge.height,
        ),
        Paint()..color = const Color(0xFFA8702C),
      )
      ..restore()
      ..drawRRect(
        frame.deflate(0.05 * hudCqw),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.1 * hudCqw
          ..color = const Color(0xFF666666),
      );
    label.paintCentered(canvas, _gauge.center);
  }
}

/// Le geste en cours d'une carte de la fosse.
enum _PitMove { falling, resting, leaving, flying }

/// Une carte de la fosse (C46) : elle tombe dans son trou, y dort, en sort, et
/// vole jusqu'à la défausse si la main ne l'a pas prise. Les durées et les
/// courbes sont celles de la maquette
/// (`docs/presentations/2026-12-20_gestes_des_boss`, `enterre` et `deterre`).
class _PitCard extends CardComponent {
  _PitCard(super.card, this._board, Offset home)
      : home = Vector2(home.dx, home.dy);

  final GravePitBoard _board;

  /// Le centre de son trou.
  final Vector2 home;

  static const double _restScale = 5 * hudCqw / GameConstants.cardWidth;
  static const double _shade = 0.28;

  static const double _fallDelay = 0.1;
  static const double _fallSeconds = 0.32;
  static const double _settleSeconds = 0.3;

  static const double _leaveDelay = 0.25;
  static const double _leaveSeconds = 0.16;

  _PitMove _move = _PitMove.falling;
  double _age = 0;

  bool _landed = false;

  /// L'ombre du trou sur la carte, et ce qui reste de sa marque.
  double _dim = 0;
  double _markOpacity = 1;

  Vector2 _pile = Vector2.zero();
  double _pileScale = 1;

  bool get inHole => _move != _PitMove.flying;

  /// Vrai tant qu'elle n'a pas commencé à sortir.
  bool get isResting =>
      _move == _PitMove.falling || _move == _PitMove.resting;

  void leave() => _start(_PitMove.leaving);

  /// Part pour [target], où elle se réduit à [scale], dans le repère de la
  /// fosse.
  void flyTo(Vector2 target, double scale) {
    _pile = target;
    _pileScale = scale;
    _start(_PitMove.flying);
  }

  void _start(_PitMove move) {
    _move = move;
    _age = 0;
  }

  /// Ni le mana ni une loi ne disent rien d'une carte enterrée.
  @override
  bool get canAfford => true;
  @override
  bool get bearsSeal => false;

  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    switch (_move) {
      case _PitMove.falling:
        _fall();
      case _PitMove.resting:
        _pose(home, _restScale);
      case _PitMove.leaving:
        _stir();
      case _PitMove.flying:
        _fly();
    }
  }

  void _pose(Vector2 at, double size, {double tilt = 0}) {
    position = at;
    scale = Vector2.all(size);
    angle = tilt * degrees2Radians;
  }

  static double _share(double age, double seconds) =>
      (age / seconds).clamp(0.0, 1.0);

  void _fall() {
    final age = _age - _fallDelay;
    final fall = Curves.easeInCubic.transform(_share(age, _fallSeconds));
    final settled = age - _fallSeconds;
    final bounce = sin(pi * _share(settled, 0.22)) * 0.25;
    opacity = _share(age, 0.06);
    _pose(
      home + Vector2(0, (11 * (fall - 1) + bounce) * hudCqw),
      _restScale * (1.35 - 0.35 * fall),
      tilt: -14 * (1 - fall),
    );
    if (settled < 0) return;
    if (!_landed) {
      _landed = true;
      _board._land(this);
    }
    _dim = _shade * _share(settled, _settleSeconds);
    _markOpacity = 1 - _share(settled, 0.12);
    if (settled >= _settleSeconds) _start(_PitMove.resting);
  }

  void _stir() {
    final stir = _share(_age - _leaveDelay, _leaveSeconds);
    final shiver = stir > 0 && stir < 1 ? sin(stir * 25) * 0.12 : 0.0;
    _pose(
      home + Vector2(shiver, sin(pi * stir) * 0.35) * hudCqw,
      _restScale,
    );
    _dim = _shade * (1 - stir);
    if (stir == 1) _board._takeOff(this);
  }

  void _fly() {
    final share = _share(_age, CardComponent.pitFlightSeconds);
    final way = Curves.easeInOutCubic.transform(share);
    final arc = sin(pi * share);
    _pose(
      home +
          (_pile - home) * way -
          Vector2(0, CardComponent.pitFlightRise * arc * (1 - 0.35 * share)),
      _restScale + (_pileScale - _restScale) * way,
      tilt: 25 * way + CardComponent.pitFlightTilt * arc,
    );
    opacity = 1 - _share(_age - CardComponent.pitFlightSeconds + 0.12, 0.12);
    if (share == 1) _board._drop(this);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_dim > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(size.toRect(), const Radius.circular(12)),
        Paint()..color = Color.fromRGBO(0, 0, 0, _dim),
      );
    }
    if (isResting) {
      BuryMark.live.paint(canvas, size.x, opacity: _markOpacity * opacity);
    }
  }
}
