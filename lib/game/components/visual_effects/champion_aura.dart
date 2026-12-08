import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/ornament_layout.dart';
import '../entities/enemy_card.dart';

/// L'aura dorée du champion, au sol sous ses pieds (spec P-05 vague 7, B5,
/// B18 ; la maquette c, `maquettes_champion.py:36-46`) : trois ellipses
/// d'or fondues et un liseré, dessinées sous la créature. Elle vit dans le
/// repère de l'ennemi, si bien qu'elle grandit avec lui (B17) ; elle ne
/// décide rien et lit sur lui si elle se montre ; elle se retire avec ses
/// ornements.
class ChampionAura extends Component with ParentIsA<EnemyCard> {
  ChampionAura() : super(priority: -1);

  /// La demi-largeur de l'aura, sur celle de la créature ; sa hauteur, sur
  /// sa largeur.
  static const double _widthShare = 0.95;
  static const double _flatness = 0.26;

  /// Les trois nappes : leur taille sur l'aura, leur opacité sur 255.
  static const List<(double, int)> _layers = [(1.25, 40), (1.0, 70), (0.75, 90)];

  /// Ce que l'arrêt de la roulette ajoute à leur opacité, à plein.
  static const double _pulseBoost = 0.5;

  /// L'opacité du liseré, son tracé et le flou de l'ensemble, en px réf.
  static const int _rimAlpha = 220;
  static const double _rimWidth = 3;
  static const double _blur = 2;

  /// Les pinceaux, refaits au seul changement de ce qu'ils lisent : le flou
  /// et le tracé suivent le px réf, les nappes l'impulsion.
  final List<Paint> _fills = [for (final _ in _layers) Paint()];
  final Paint _rim = Paint()
    ..style = PaintingStyle.stroke
    ..color = championGold.withAlpha(_rimAlpha);
  double? _paintedPxRef;
  double? _paintedPulse;

  void _refreshPaints({required double pxRef, required double pulse}) {
    if (pxRef != _paintedPxRef) {
      _paintedPxRef = pxRef;
      final blur = MaskFilter.blur(BlurStyle.normal, _blur * pxRef);
      for (final fill in _fills) {
        fill.maskFilter = blur;
      }
      _rim
        ..maskFilter = blur
        ..strokeWidth = _rimWidth * pxRef;
    }
    if (pulse != _paintedPulse) {
      _paintedPulse = pulse;
      final boost = 1 + _pulseBoost * pulse;
      for (var i = 0; i < _layers.length; i++) {
        _fills[i].color =
            championGold.withAlpha(min(255, (_layers[i].$2 * boost).round()));
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final card = parent;
    final pulse = card.championMarkPulse;
    // Fiche ouverte, l'aura se retire avec les ornements.
    if (pulse == null || !card.ornaments.isVisible) return;
    final metrics = card.metrics;
    // Une unité locale vaut un pixel d'art ; un px réf en vaut l'échelle du
    // calque des ornements.
    _refreshPaints(pxRef: card.ornaments.scale.x, pulse: pulse);
    final center =
        Offset(metrics.feetX.toDouble(), metrics.ground.toDouble());
    final half = (metrics.left + metrics.right) / 2 * _widthShare;
    for (var i = 0; i < _layers.length; i++) {
      final size = _layers[i].$1;
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: 2 * half * size,
          height: 2 * half * size * _flatness,
        ),
        _fills[i],
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: 2 * half,
        height: 2 * half * _flatness,
      ),
      _rim,
    );
  }
}
