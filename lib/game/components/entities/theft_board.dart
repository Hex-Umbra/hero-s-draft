import 'dart:math';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/enemy_instance.dart';
import '../../game_constants.dart';
import '../../systems/hud_layout.dart';
import '../../systems/intent_texts.dart';
import '../../systems/theft_pips.dart';
import '../card_component.dart';
import '../widgets/ornament_paint.dart';
import 'mechanism_board.dart';

/// Le vol à l'écran (biomes, vague 5, V29) : la carte volée à côté de son
/// voleur, avec ce qu'elle fera dès que la Trahison est annoncée. Elle y vole
/// depuis la défausse, et y revient quand il la rend.
class TheftBoard extends MechanismBoard {
  TheftBoard(super.owner);

  /// Ses mesures, en px réf de HUD : celles de la page du combat.
  static const double _pad = 0.6 * hudCqw;
  static const double _cardWidth = 4.6 * hudCqw;
  static const double _cardHeight =
      _cardWidth * GameConstants.cardHeight / GameConstants.cardWidth;
  static const double _titleHeight = 1.6 * hudCqw;
  static const double _captionHeight = 1.8 * hudCqw;
  static const double _cardGap = 0.35 * hudCqw;
  static const double _border = 0.14 * hudCqw;
  static const double _fontSize = 1.3 * hudCqw;
  static const Rect _box = Rect.fromLTWH(
    0,
    0,
    _cardWidth + 2 * _pad + 0.5 * hudCqw,
    _pad + _titleHeight + _cardHeight + 2 * _cardGap + _captionHeight + _pad / 2,
  );
  static final Vector2 _home = Vector2(
    _box.width / 2,
    _pad + _titleHeight + _cardGap + _cardHeight / 2,
  );

  /// L'écart avec le corps du voleur et le bord de l'écran, et le plus haut
  /// qu'elle monte : sous la barre et les pastilles d'un boss.
  static const double _gap = hudCqw;
  static const double _minTop = 4 * hudCqw;

  _StolenCard? _held;
  OutlinedLabel? _title;
  IntentPip? _deed;
  Glyph? _deedIcon;
  OutlinedLabel? _deedValue;

  /// Vrai dès que son voleur est parti : il ne reste que le vol du retour.
  bool _abandoned = false;

  @override
  void onLoad() {
    _place();
    _hold(owner.instance, flies: false);
  }

  @override
  void show(EnemyInstance before, EnemyInstance next) {
    if (isLoaded) _hold(next, flies: !game.reducesAnimations);
  }

  @override
  void leave() {
    _abandoned = true;
    if (_held == null || game.reducesAnimations) {
      super.leave();
    } else {
      _giveBack();
    }
  }

  /// Montre ce que tient [thief] ; [flies] faux, la carte est là ou n'y est
  /// plus, sans vol.
  void _hold(EnemyInstance thief, {required bool flies}) {
    final stolen = thief.stolen?.card;
    if (stolen?.uniqueId != _held?.card.uniqueId) {
      if (flies) {
        _giveBack();
      } else {
        _held?.removeFromParent();
        _held = null;
      }
      if (stolen != null) {
        add(_held = _StolenCard(stolen, _home, flies: flies));
      }
    }
    if (_held case final held? when held.isLoaded) held.refreshVisuals();
    _write(thief);
  }

  void _giveBack() {
    _held?.flyBack();
    _held = null;
  }

  /// La carte rendue a touché la défausse.
  void _landed(_StolenCard card) {
    card.removeFromParent();
    if (_abandoned) removeFromParent();
  }

  /// Son titre et ce que la carte fera : la première pastille de la Trahison.
  void _write(EnemyInstance thief) {
    final l10n = owner.l10n;
    _title = OutlinedLabel(
      l10n.theftStolenLabel,
      fontSize: _fontSize,
      color: Colors.white,
    );
    final betrays = thief.currentIntent?.betrays ?? false;
    final deed = !betrays
        ? null
        : IntentPips.of(
            thief.effectiveIntent,
            skipped: thief.losesAction,
            l10n: l10n,
          ).first;
    _deed = deed;
    if (deed == null) return;
    _deedIcon = switch (deed.glyph) {
      final glyph? => Glyph.drawn(glyph, _fontSize, deed.color),
      null => Glyph.icon(deed.icon!, _fontSize, deed.color),
    };
    _deedValue = OutlinedLabel(
      deed.value,
      fontSize: _fontSize,
      color: deed.color,
      struck: deed.struck,
    );
  }

  /// À droite du corps de son voleur au repos, sans sortir de l'écran.
  void _place() {
    final unit = game.hudUnit;
    final metrics = owner.metrics;
    final k = owner.restScale;
    final feet = owner.restPosition;
    scale = Vector2.all(unit);
    position = Vector2(
      min(
        feet.x + (metrics.box.right - metrics.feetX) * k + _gap * unit,
        game.size.x - (_box.width + _gap) * unit,
      ),
      max(feet.y + (metrics.box.top - metrics.ground) * k, _minTop * unit),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_abandoned) _place();
  }

  @override
  void render(Canvas canvas) {
    if (_held == null) return;
    canvas
      ..drawRect(_box, Paint()..color = const Color(0xD90D0A14))
      ..drawRect(
        _box.deflate(_border / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _border
          ..color = TheftPips.color,
      );
    _title!.paintCentered(
      canvas,
      Offset(_box.width / 2, _pad + _titleHeight / 2),
    );
    if (_deed == null) return;
    final value = _deedValue!;
    const gap = 0.3 * hudCqw;
    final y = _home.y + _cardHeight / 2 + _cardGap + _captionHeight / 2;
    final left = (_box.width - _fontSize - gap - value.size.width) / 2;
    _deedIcon!.paintCentered(canvas, Offset(left + _fontSize / 2, y));
    value.paintLeft(canvas, Offset(left + _fontSize + gap, y));
  }
}

/// La carte volée, dans le repère du [TheftBoard] : elle vient de la défausse,
/// se tient en [_home], puis y retourne.
class _StolenCard extends CardComponent {
  _StolenCard(super.card, this._home, {required bool flies})
      : _way = flies ? 0 : 1,
        super(fromBoard: true) {
    isPlayed = true;
  }

  static const double _heldScale =
      TheftBoard._cardWidth / GameConstants.cardWidth;

  /// La part du chemin, près de la pile, où elle paraît et s'efface.
  static const double _fadeShare = 0.24;

  /// Le sommet de son arc, assez bas pour passer sous les pastilles d'un boss.
  static const double _rise = CardComponent.pitFlightRise * 0.2;

  final Vector2 _home;

  /// Le chemin fait, de la défausse (0) à sa place (1).
  double _way;
  bool _returns = false;

  void flyBack() => _returns = true;

  /// Ni le mana, ni une loi, ni un appui n'ont prise sur elle.
  @override
  bool get canAfford => true;
  @override
  bool get bearsSeal => false;
  @override
  bool containsLocalPoint(Vector2 point) => false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _pose();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final step = dt / CardComponent.pitFlightSeconds;
    _way = (_returns ? _way - step : _way + step).clamp(0.0, 1.0);
    _pose();
    if (_returns && _way == 0) (parent as TheftBoard)._landed(this);
  }

  void _pose() {
    final board = parent as TheftBoard;
    final hud = HudLayout.of(Size(game.size.x, game.size.y));
    final pile = board.toLocal(
      Vector2(hud.discardPileCenter.dx, hud.discardPileCenter.dy),
    );
    final pileScale =
        hud.pileSize.width / board.scale.x / GameConstants.cardWidth;
    final way = Curves.easeInOutCubic.transform(_way);
    final arc = sin(pi * _way);
    position = pile + (_home - pile) * way - Vector2(0, _rise * arc);
    scale = Vector2.all(pileScale + (_heldScale - pileScale) * way);
    angle = CardComponent.pitFlightTilt * arc * degrees2Radians;
    opacity = min(1, _way / _fadeShare);
  }
}
