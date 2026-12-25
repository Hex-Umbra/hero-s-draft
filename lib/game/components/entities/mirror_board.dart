import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../models/data/gesture_table.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../systems/hud_layout.dart';
import '../../systems/intent_texts.dart';
import '../visual_effects/mirror_body.dart';
import '../widgets/ornament_paint.dart';
import 'mechanism_board.dart';

/// Le miroir à l'écran (biomes, vague 5, V28) : sur son corps, le tourbillon,
/// ses grains et le liseré ; à sa gauche, la boîte de ce qu'il retient, une
/// place par carte de sa mémoire, remplie du geste à venir, à la valeur du
/// palier du moment.
class MirrorBoard extends MechanismBoard {
  MirrorBoard(super.owner) : _shown = owner.instance;

  EnemyInstance _shown;

  MirrorRim? _rim;
  MirrorVortex? _vortex;

  /// Son coin haut gauche, en parts de l'écran. Sur un écran étroit ou devant un
  /// corps large, la boîte recule jusqu'à laisser [_bodyGap] au liseré.
  static const double _leftShare = 0.19;
  static const double _topShare = 0.16;
  static const double _bodyGap = 0.9 * hudCqw;
  static const double _screenMargin = 0.6 * hudCqw;

  /// Ses mesures, en px réf de HUD : celles de la page du combat.
  static const double _border = 0.14 * hudCqw;
  static const double _padding = 0.74 * hudCqw;
  static const Size _slot = Size(4.6 * hudCqw, 7 * hudCqw);
  static const double _slotGap = 0.5 * hudCqw;
  static const double _titleSize = 1.25 * hudCqw;
  static const double _titleAxis = _padding + 0.8 * hudCqw;
  static const double _slotsTop = _padding + 1.95 * hudCqw;
  static const double _valueAxis = _slotsTop + 7 * hudCqw + 1.05 * hudCqw;
  static const double _height = _valueAxis + 0.85 * hudCqw + _padding;

  static const Color _ink = Color(0xFFFFFFFF);
  static final Paint _fill = Paint()..color = const Color(0xD90D0A14);
  static final Paint _frame = _stroke(const Color(0xFFB9B4CC));
  static final Paint _empty = _stroke(const Color(0xFF77708F));

  static Paint _stroke(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = _border
    ..color = color;

  static const double _popSeconds = 0.12;
  static const double _popScale = 1.14;
  double _popLeft = 0;

  late OutlinedLabel _title;
  List<_HeldGesture> _held = const [];
  int _places = 0;
  double _width = 0;
  String? _locale;

  @override
  void onLoad() {
    final path = owner.data.vortexPath;
    final center = owner.data.lookFor(game.heroClass).vortex;
    if (path != null && center != null) {
      owner.addAll([
        _rim = MirrorRim(),
        _vortex = MirrorVortex(game.images.fromCache(path), center: center),
      ]);
    }
    _write();
  }

  /// La dernière place saute quand une carte neuve la prend.
  @override
  void show(EnemyInstance before, EnemyInstance next) {
    _shown = next;
    if (!isLoaded) return;
    if (identical(before, next) && owner.activeLocale == _locale) return;
    if (next.watched.length > before.watched.length &&
        !game.reducesAnimations) {
      _popLeft = _popSeconds;
    }
    _write();
  }

  void _write() {
    _rim?.phase = _shown.phaseIndex;
    _vortex?.phase = _shown.phaseIndex;
    _locale = owner.activeLocale;
    _title = OutlinedLabel(
      owner.l10n.mirrorHeldTitle,
      fontSize: _titleSize,
      color: _ink,
    );
    _held = [
      for (final gesture in _shown.heldGestures)
        _HeldGesture(gesture, _shown.reflectedValue(gesture)!),
    ];
    _places = _shown.data.mirror!.memoryAt(_shown.phaseIndex);
    _width = 2 * _padding +
        max(
          _title.size.width,
          _places * _slot.width + (_places - 1) * _slotGap,
        );
  }

  /// Mort, son corps garde ce qu'il porte jusqu'au bout de son geste ; éclos en
  /// une autre espèce, il le perd.
  @override
  void leave() {
    if (!owner.isDead) {
      _rim?.removeFromParent();
      _vortex?.removeFromParent();
    }
    super.leave();
  }

  /// Près du corps au repos : ni secousse ni fiche ne déplacent la boîte.
  @override
  void update(double dt) {
    super.update(dt);
    _popLeft = max(0, _popLeft - dt);
    final unit = game.hudUnit;
    final body =
        owner.restPosition.x - owner.metrics.left * owner.restScale;
    scale.setAll(unit);
    position.setValues(
      max(
        _screenMargin * unit,
        min(game.size.x * _leftShare, body - (_bodyGap + _width) * unit),
      ),
      game.size.y * _topShare,
    );
  }

  @override
  void render(Canvas canvas) {
    final box = Rect.fromLTWH(0, 0, _width, _height);
    canvas
      ..drawRect(box, _fill)
      ..drawRect(box.deflate(_border / 2), _frame);
    _title.paintCentered(canvas, Offset(_width / 2, _titleAxis));
    final row = _places * _slot.width + (_places - 1) * _slotGap;
    for (var i = 0; i < _places; i++) {
      final slot = Offset(
            (_width - row) / 2 + i * (_slot.width + _slotGap),
            _slotsTop,
          ) &
          _slot;
      if (i >= _held.length) {
        _paintEmpty(canvas, slot.deflate(_border / 2));
        continue;
      }
      final pops = _popLeft > 0 && i == _held.length - 1;
      _held[i].paint(canvas, slot, scale: pops ? _popScale : 1);
    }
  }

  /// Une place vide, en tirets.
  static void _paintEmpty(Canvas canvas, Rect slot) {
    _dash(canvas, slot.topLeft, slot.topRight);
    _dash(canvas, slot.topRight, slot.bottomRight);
    _dash(canvas, slot.bottomRight, slot.bottomLeft);
    _dash(canvas, slot.bottomLeft, slot.topLeft);
  }

  /// Des tirets de [from] à [to], pleins aux deux bouts.
  static void _dash(Canvas canvas, Offset from, Offset to) {
    final side = to - from;
    final count = (side.distance / (0.9 * hudCqw)).round();
    final step = side / (count - 0.5);
    for (var i = 0; i < count; i++) {
      final start = from + step * i.toDouble();
      canvas.drawLine(start, start + step / 2, _empty);
    }
  }
}

/// Un geste retenu : son icône et sa couleur, celles de la pastille qu'il
/// deviendra, sur une carte, et sa valeur dessous.
class _HeldGesture {
  factory _HeldGesture(CardGesture gesture, int value) {
    final (icon, color) = IntentPips.visuals(switch (gesture) {
      CardGesture.damage => IntentKind.ofDamage(value),
      CardGesture.armor => IntentKind.defend,
      CardGesture.might => IntentKind.buff,
    });
    return _HeldGesture._(
      icon: Glyph.icon(icon, 3.4 * hudCqw, color),
      value: OutlinedLabel(
        gesture == CardGesture.damage ? '$value' : '+$value',
        fontSize: 1.6 * hudCqw,
        color: color,
      ),
      fill: Paint()
        ..color = Color.alphaBlend(
          color.withValues(alpha: 0.2),
          OrnamentColors.panel,
        ),
      frame: MirrorBoard._stroke(color),
    );
  }

  _HeldGesture._({
    required Glyph icon,
    required OutlinedLabel value,
    required Paint fill,
    required Paint frame,
  })  : _icon = icon,
        _value = value,
        _fill = fill,
        _frame = frame;

  final Glyph _icon;
  final OutlinedLabel _value;
  final Paint _fill;
  final Paint _frame;

  void paint(Canvas canvas, Rect slot, {required double scale}) {
    canvas
      ..save()
      ..translate(slot.center.dx, slot.center.dy)
      ..scale(scale);
    final card = Rect.fromCenter(
      center: Offset.zero,
      width: slot.width,
      height: slot.height,
    );
    canvas
      ..drawRect(card, _fill)
      ..drawRect(card.deflate(MirrorBoard._border / 2), _frame);
    _icon.paintCentered(canvas, Offset.zero);
    canvas.restore();
    _value.paintCentered(canvas, Offset(slot.center.dx, MirrorBoard._valueAxis));
  }
}
