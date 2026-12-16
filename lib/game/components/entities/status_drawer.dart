import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../game_constants.dart';
import '../../systems/status_readout.dart';
import '../widgets/ornament_paint.dart';

/// Les statuts cachés de l'ennemi survolé (spec P-05 vague 3 bis, A20,
/// §5.7) : un panneau au-dessus de toutes les entités, sous la main. Son
/// rectangle appartient à son ennemi avant toute autre zone (A27) : il lui
/// rend l'appui qu'il reçoit.
class StatusDrawer extends PositionComponent with TapCallbacks {
  StatusDrawer() : super(priority: GameConstants.priorityStatusDrawer);

  Object? _owner;
  void Function(int pointerId)? _onTap;
  Rect _panel = Rect.zero;
  List<(StatusIconPainter, Offset)> _icons = const [];

  /// Ouvre le panneau de [owner] : [origin] est le repère de ses ornements à
  /// l'écran, [scale] les pixels logiques d'un px réf ; [panel] et
  /// [iconCenters] sont en px réf depuis ce repère.
  void show({
    required Object owner,
    required Vector2 origin,
    required double scale,
    required Rect panel,
    required List<Offset> iconCenters,
    required List<StatusReadout> entries,
    required void Function(int pointerId) onTap,
  }) {
    _owner = owner;
    _onTap = onTap;
    _panel = panel;
    _icons = [
      for (var i = 0; i < entries.length; i++)
        (StatusIconPainter(entries[i]), iconCenters[i]),
    ];
    position = origin;
    this.scale = Vector2.all(scale);
  }

  /// Déplace le panneau de [owner] avec son repère, sans le recomposer.
  void follow(Object owner, {required Vector2 origin, required double scale}) {
    if (_owner != owner) return;
    position = origin;
    this.scale = Vector2.all(scale);
  }

  void hide() {
    _owner = null;
    _onTap = null;
    _icons = const [];
  }

  void hideFor(Object owner) {
    if (_owner == owner) hide();
  }

  /// Le rectangle du panneau ouvert de [owner], à l'écran ; nul sinon.
  Rect? rectOf(Object owner) => _owner == owner ? _screenRect : null;

  /// Le propriétaire du panneau ouvert sous [point], à l'écran ; nul sinon.
  Object? ownerAt(Offset point) =>
      _owner != null && _screenRect.contains(point) ? _owner : null;

  Rect get _screenRect => Rect.fromLTWH(
        position.x + _panel.left * scale.x,
        position.y + _panel.top * scale.y,
        _panel.width * scale.x,
        _panel.height * scale.y,
      );

  @override
  bool containsLocalPoint(Vector2 point) =>
      _owner != null && _panel.contains(point.toOffset());

  @override
  void onTapDown(TapDownEvent event) => _onTap?.call(event.pointerId);

  @override
  void render(Canvas canvas) {
    if (_owner == null) return;
    paintPanel(canvas, _panel);
    for (final (icon, center) in _icons) {
      icon.paint(canvas, center);
    }
  }
}
