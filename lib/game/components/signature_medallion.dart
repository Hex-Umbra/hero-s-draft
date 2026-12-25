import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/widgets.dart' show IconData, Localizations;

import '../../l10n/app_localizations.dart';
import '../../models/card_instance.dart';
import '../../models/signature_instance.dart';
import '../game_constants.dart';
import '../heros_draft_game.dart';
import '../systems/ornament_layout.dart';
import '../systems/signature_state.dart';
import 'widgets/forbidden_seal.dart';
import 'widgets/ornament_paint.dart';
import 'widgets/seduction_token.dart';

/// Le médaillon d'une signature, autour du héros (spec P-05 vague 3 bis, §6.5,
/// B120) : un disque de rayon [medallionRadius] en px réf, l'icône de son
/// premier effet, son coût, son nom dessous. Il ne décide rien : le toucher
/// passe par `HerosDraftGame.tapSignature`, le détail par
/// `HerosDraftGame.onSignatureDetail`.
class SignatureMedallion extends PositionComponent
    with TapCallbacks, HasGameReference<HerosDraftGame> {
  SignatureMedallion(this.signature, {required this.index})
      : super(
          size: Vector2.all(2 * medallionRadius),
          anchor: Anchor.center,
          priority: GameConstants.priorityMedallion,
        );

  final SignatureInstance signature;
  final int index;

  /// Sa vue de carte, où se lit si elle blesse.
  late final CardInstance _asCard = signature.asCard;

  static const Color _grey = Color(0xFF5A5A64);
  static const Color _veil = Color(0x78000000);
  static const double _pulseSeconds = 0.7;
  static const double _sealRadius = 16;

  SignatureTileState _state = SignatureTileState.inactive;
  Glyph? _icon;
  OutlinedLabel? _cost;
  OutlinedLabel? _name;
  OutlinedLabel? _turns;
  OutlinedLabel? _chooseTarget;
  double _pulse = 0;
  bool _longPress = false;

  void refresh({
    required SignatureTileState state,
    required int turnsLeft,
    required IconData icon,
  }) {
    _state = state;
    final l10n = lookupAppLocalizations(Locale(_locale));
    final grayed = state == SignatureTileState.recharging ||
        state == SignatureTileState.unaffordable;
    _icon = Glyph.icon(icon, 30, grayed ? _grey : const Color(0xFFFFFFFF));
    _cost = OutlinedLabel(
      '${signature.cost}',
      fontSize: 14,
      color: const Color(0xFFFFFFFF),
    );
    _name = OutlinedLabel(
      signature.data.getName(_locale),
      fontSize: 14,
      color: const Color(0xFFFFFFFF),
    );
    _turns = turnsLeft > 0
        ? OutlinedLabel('$turnsLeft', fontSize: 28, color: const Color(0xFFFFFFFF))
        : null;
    _chooseTarget = state == SignatureTileState.armed
        ? OutlinedLabel(
            l10n.signatureChooseTarget,
            fontSize: 12,
            color: const Color(0xFFFFFFFF),
          )
        : null;
  }

  String get _locale {
    final context = game.buildContext;
    return context == null ? 'fr' : Localizations.localeOf(context).languageCode;
  }

  /// Le refus d'une signature sans mana : trois secousses.
  void shake() {
    add(
      MoveEffect.by(
        Vector2(5, 0),
        EffectController(duration: 0.04, alternate: true, repeatCount: 3),
      ),
    );
  }

  /// Le disque, à l'écran.
  Rect get screenRect {
    final topLeft = absolutePositionOf(Vector2.zero());
    final bottomRight = absolutePositionOf(size);
    return Rect.fromPoints(topLeft.toOffset(), bottomRight.toOffset());
  }

  @override
  bool containsLocalPoint(Vector2 point) =>
      (point - size / 2).length <= medallionRadius;

  @override
  void update(double dt) {
    super.update(dt);
    _pulse = (_pulse + dt) % (2 * _pulseSeconds);
  }

  @override
  void render(Canvas canvas) {
    final inactive = _state == SignatureTileState.inactive;
    if (inactive) {
      canvas.saveLayer(null, Paint()..color = const Color(0x73000000));
    }
    final center = Offset(size.x / 2, size.y / 2);
    canvas.drawCircle(
      center,
      medallionRadius,
      Paint()..color = OrnamentColors.panel.withAlpha(240),
    );
    _icon?.paintCentered(canvas, center);
    if (_state == SignatureTileState.recharging) {
      canvas.drawCircle(center, medallionRadius, Paint()..color = _veil);
      _turns?.paintCentered(canvas, center);
    }
    canvas.drawCircle(
      center,
      medallionRadius - 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _borderColor,
    );
    final costCenter = center + const Offset(-28, -28);
    canvas.drawCircle(
      costCenter,
      13,
      Paint()
        ..color = _state == SignatureTileState.unaffordable
            ? const Color(0xFFFF5252)
            : const Color(0xFF448AFF),
    );
    _cost?.paintCentered(canvas, costCenter);
    if (game.showsForbidden(signature.data.type)) {
      ForbiddenSeal.paint(canvas, center + const Offset(28, -28), _sealRadius);
    }
    final seduction = game.seductionOf(_asCard);
    if (seduction > 0) {
      SeductionToken.paintOnMedallion(
        canvas,
        center,
        chance: seduction,
        locale: _locale,
      );
    }
    final nameCenter = Offset(center.dx, size.y + 14 + 8);
    _name?.paintCentered(canvas, nameCenter);
    _chooseTarget?.paintCentered(canvas, nameCenter + const Offset(0, 18));
    if (inactive) canvas.restore();
  }

  Color get _borderColor {
    switch (_state) {
      case SignatureTileState.recharging:
      case SignatureTileState.unaffordable:
        return _grey;
      case SignatureTileState.armed:
        final t = _pulse <= _pulseSeconds
            ? _pulse / _pulseSeconds
            : 2 - _pulse / _pulseSeconds;
        return Color.lerp(game.classColor, const Color(0xFFFFFFFF), t)!;
      case SignatureTileState.inactive:
      case SignatureTileState.available:
        return game.classColor;
    }
  }

  @override
  void onTapDown(TapDownEvent event) => _longPress = false;

  @override
  void onLongTapDown(TapDownEvent event) {
    _longPress = true;
    _showDetail();
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!_longPress) game.tapSignature(signature.data.id);
    _endLongPress();
  }

  @override
  void onTapCancel(TapCancelEvent event) => _endLongPress();

  void _endLongPress() {
    if (!_longPress) return;
    _longPress = false;
    game.releaseSignatureDetail();
  }

  /// Le détail, à côté du médaillon, vers l'extérieur.
  SignatureDetailRequest get detailRequest => SignatureDetailRequest(
        signatureId: signature.data.id,
        rect: screenRect,
        onLeft: index.isEven,
      );

  void _showDetail() => game.onSignatureDetail?.call(detailRequest);
}
