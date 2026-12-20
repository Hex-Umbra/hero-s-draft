import 'dart:ui';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' show Colors;

import '../../systems/bone_layout.dart';
import '../../systems/hourglass_glyph.dart';
import '../widgets/ornament_paint.dart';
import 'combat_health_bar.dart';
import 'enemy_crest.dart';

/// La pile d'un os (biomes, vague 2, C32, C33) : son nom, le sablier s'il le
/// porte, sa barre ; brisé, sa seule étiquette. Ni marque de tier, ni pastille.
class BoneCrest extends Crest {
  BoneCrest({required String name})
      : _name = _nameLabel(name),
        super(CombatHealthBar.bone(), priority: 1) {
    _compose();
  }

  static const Color _nameFill = Color(0xCC101010);
  static const Color _hourglassInk = Color(0xFFFFBF40);

  OutlinedLabel _name;
  OutlinedLabel? _turns;
  bool _broken = false;

  @override
  BoneLayout get layout => _layout;
  late BoneLayout _layout;

  static OutlinedLabel _nameLabel(String text) => OutlinedLabel(
        text,
        fontSize: BoneLayout.nameFontSize,
        color: Colors.white,
      );

  /// Les tours que le sablier montre ; nuls, l'os ne le porte pas.
  int? _turnsLeft;
  set turnsLeft(int? value) {
    if (value == _turnsLeft) return;
    _turnsLeft = value;
    _turns = value == null
        ? null
        : OutlinedLabel(
            '$value',
            fontSize: BoneLayout.hourglassFontSize,
            color: _hourglassInk,
          );
    _compose();
  }

  /// Ne garde que l'étiquette [label] d'un os brisé.
  void shatter(String label) {
    _broken = true;
    _name = _nameLabel(label);
    _turnsLeft = null;
    _turns = null;
    setStatuses(const [], 0);
    bar.removeFromParent();
    _compose();
  }

  void _compose() {
    _layout = BoneLayout(hourglass: _turns != null, broken: _broken);
    bar.position = Vector2(_layout.bar.left, _layout.bar.top);
  }

  Rect get _nameRect => Rect.fromCenter(
        center: Offset(0, _layout.nameY),
        width: _name.size.width + 2 * BoneLayout.namePadding,
        height: BoneLayout.nameHeight,
      );

  Rect? get _hourglassRect => switch (_turns) {
        null => null,
        final turns => Rect.fromCenter(
            center: Offset(0, _layout.hourglassY),
            width: 2 * BoneLayout.hourglassPadding +
                BoneLayout.hourglassIconSize +
                BoneLayout.hourglassIconGap +
                turns.size.width,
            height: BoneLayout.hourglassHeight,
          ),
      };

  /// Avec son nom et son sablier.
  @override
  List<Rect> get zoneRects =>
      [...super.zoneRects, _nameRect, ?_hourglassRect];

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final name = _nameRect;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        name,
        const Radius.circular(BoneLayout.nameRadius),
      ),
      Paint()..color = _nameFill,
    );
    _name.paintCentered(canvas, name.center);

    final rect = _hourglassRect;
    if (rect == null) return;
    final frame = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(BoneLayout.hourglassRadius),
    );
    canvas
      ..drawRRect(frame, Paint()..color = OrnamentColors.pipFill)
      ..drawRRect(
        frame.deflate(BoneLayout.hourglassBorder / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = BoneLayout.hourglassBorder
          ..color = _hourglassInk,
      );
    final iconX = rect.left +
        BoneLayout.hourglassPadding +
        BoneLayout.hourglassIconSize / 2;
    HourglassGlyph.paint(
      canvas,
      Offset(iconX, rect.center.dy),
      BoneLayout.hourglassIconSize,
      _hourglassInk,
    );
    _turns!.paintLeft(
      canvas,
      Offset(
        iconX + BoneLayout.hourglassIconSize / 2 + BoneLayout.hourglassIconGap,
        rect.center.dy,
      ),
    );
  }
}
