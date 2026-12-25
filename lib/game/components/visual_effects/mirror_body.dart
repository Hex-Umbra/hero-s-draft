import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../systems/sprite_metrics.dart';
import '../entities/enemy_card.dart';
import 'silhouette_fx.dart';

/// Ce qui se dessine sur le corps d'un miroir (biomes, vague 5, V28, M100), dans
/// le repère de son sprite, un pixel d'art par unité : ses secousses, son élan,
/// sa fiche et sa mort l'emportent, et son miroir le retourne. Les formes et les
/// rythmes sont ceux de la maquette (`docs/presentations/2026-12-24_boss_abysses`,
/// `particules.js`). Animations réduites, le dessin est fixe (V31).
abstract class _MirrorOverlay extends Component with ParentIsA<EnemyCard> {
  /// La durée d'un demi-tour du tourbillon, en secondes, palier après palier.
  static const List<double> _halfTurns = [2.4, 1.5, 0.8];

  /// Le pas des particules : seize images par seconde.
  static const double _step = 1 / 16;

  /// Le palier qui donne l'allure.
  set phase(int value) =>
      _halfTurn = _halfTurns[min(value, _halfTurns.length - 1)];
  double _halfTurn = _halfTurns.first;

  double _untilStep = 0;
  bool _isStill = false;

  /// Avance de [dt], à chaque image.
  void turn(double dt) {}

  /// Avance les particules de [dt], à chaque pas.
  void stir(double dt);

  /// Revient au dessin fixe des animations réduites.
  void settle();

  void paint(Canvas canvas);

  @override
  void update(double dt) {
    if (parent.game.reducesAnimations) {
      if (!_isStill) settle();
      _isStill = true;
      return;
    }
    _isStill = false;
    turn(dt);
    _untilStep -= dt;
    if (_untilStep > 0) return;
    // Une image longue rattrape son retard d'un seul pas, sans salve de grains.
    stir(min(0.2, _step - _untilStep));
    _untilStep = _step;
  }

  @override
  void render(Canvas canvas) {
    if (!parent.isTurned) {
      paint(canvas);
      return;
    }
    canvas
      ..save()
      ..translate(parent.size.x, 0)
      ..scale(-1, 1);
    paint(canvas);
    canvas.restore();
  }
}

/// Le liseré de poussière violette, autour du corps : un trait d'un à cinq
/// pixels, effrité au bord, qu'une vague légère parcourt de bas en haut ; elle
/// presse le pas avec le tourbillon.
class MirrorRim extends _MirrorOverlay {

  static const int _rings = 5;

  /// Les cernes au ton vif, contre le corps ; les autres au ton sombre.
  static const int _brightRings = 3;

  late final List<_RimGrain> _grains;
  late final _Pixels _bright;
  late final _Pixels _dark;
  double _age = 0;

  @override
  void onLoad() {
    _grains = _contourOf(parent.metricsWhen(mirrored: false).mask);
    final bright = _grains.where((grain) => grain.ring <= _brightRings).length;
    _bright = _Pixels(bright, side: 1, color: const Color(0xFFA15CFF));
    _dark =
        _Pixels(_grains.length - bright, side: 1, color: const Color(0xFF6231BD));
    _sprinkle();
  }

  /// Les pixels autour de [mask], cerne après cerne, en croix puis en carré : le
  /// bord reste rond.
  static List<_RimGrain> _contourOf(SpriteMask mask) {
    final width = mask.width + 2 * _rings;
    final height = mask.height + 2 * _rings;
    final taken = Uint8List(width * height);
    var edge = <int>[];
    for (var y = 0; y < mask.height; y++) {
      for (var x = 0; x < mask.width; x++) {
        if (!mask.at(x, y)) continue;
        final at = (y + _rings) * width + x + _rings;
        taken[at] = 1;
        edge.add(at);
      }
    }
    final cross = [-1, 1, -width, width];
    final square = [...cross, -width - 1, -width + 1, width - 1, width + 1];
    final random = Random(5);
    final grains = <_RimGrain>[];
    for (var ring = 1; ring <= _rings; ring++) {
      final next = <int>[];
      for (final at in edge) {
        for (final step in ring.isOdd ? cross : square) {
          final near = at + step;
          if (taken[near] != 0) continue;
          taken[near] = 1;
          next.add(near);
          grains.add(
            _RimGrain(
              x: (near % width - _rings).toDouble(),
              y: (near ~/ width - _rings).toDouble(),
              ring: ring,
              chance: random.nextDouble(),
            ),
          );
        }
      }
      edge = next;
    }
    return grains;
  }

  /// Il se voit dans le halo ambre de l'ennemi choisi, qu'un boss seul garde
  /// tout le combat ; il passe sous le mince contour d'une cible possible.
  @override
  void update(double dt) {
    super.update(dt);
    priority = parent.silhouette.outline == SilhouetteOutline.cyan ? -1 : 0;
  }

  @override
  void stir(double dt) {
    _age += dt * sqrt(_MirrorOverlay._halfTurns.first / _halfTurn);
    _sprinkle();
  }

  @override
  void settle() {
    _age = 0;
    _sprinkle();
  }

  void _sprinkle() {
    _bright.clear();
    _dark.clear();
    for (final grain in _grains) {
      if (!grain.showsAt(_age)) continue;
      (grain.ring <= _brightRings ? _bright : _dark).add(grain.x, grain.y);
    }
  }

  @override
  void paint(Canvas canvas) {
    final opacity = parent.sprite.paint.color.a;
    _dark.paint(canvas, opacity);
    _bright.paint(canvas, opacity);
  }
}

/// Un pixel du liseré : sa place, son cerne de 1 à 5, et son hasard.
class _RimGrain {
  _RimGrain({
    required this.x,
    required this.y,
    required this.ring,
    required double chance,
  })  : _threshold = ring - 0.8 + 1.5 * chance,
        _phase = 40 * chance;

  final double x;
  final double y;
  final int ring;
  final double _threshold;
  final double _phase;

  bool showsAt(double age) =>
      _threshold + 0.5 * sin(age * 2.3 + _phase) <=
      2.6 + 1.5 * sin(y * 0.045 + age * 1.7);
}

/// Le tourbillon noir et les grains qui s'en échappent, sur le corps : tous deux
/// de plus en plus vifs à chaque palier.
class MirrorVortex extends _MirrorOverlay {
  /// [sheet] est une ligne de poses carrées, un demi-tour en tout ; [center] est
  /// en % du sprite.
  MirrorVortex(this._sheet, {required ({double x, double y}) center})
      : _center = center;

  final Image _sheet;
  final ({double x, double y}) _center;

  static const Color _black = Color(0xFF040408);

  /// Plus que n'en vit le palier le plus vif.
  static const int _maxGrains = 64;

  late final List<Rect> _poses;
  late final Rect _place;
  double _turned = 0;

  final Paint _paint = Paint()..isAntiAlias = false;

  final Random _random = Random();
  final List<_VortexGrain> _grains = [
    for (var i = 0; i < _maxGrains; i++) _VortexGrain(),
  ];
  double _due = 0;

  /// Les grains par côté : un, deux et trois pixels.
  final List<_Pixels> _pixels = [
    for (var side = 1; side <= 3; side++)
      _Pixels(_maxGrains, side: side, color: _black),
  ];

  @override
  void onLoad() {
    final side = _sheet.height.toDouble();
    _poses = [
      for (var i = 0; i < _sheet.width ~/ _sheet.height; i++)
        Rect.fromLTWH(i * side, 0, side, side),
    ];
    // Au pixel d'art, vers le haut et la gauche : arrondi au plus près, il
    // déborderait du torse.
    _place = Offset(
          (_center.x / 100 * parent.size.x - side / 2).floorToDouble(),
          (_center.y / 100 * parent.size.y - side / 2).floorToDouble(),
        ) &
        Size.square(side);
  }

  @override
  void turn(double dt) => _turned = (_turned + dt / _halfTurn) % 1;

  @override
  void stir(double dt) {
    for (final pixels in _pixels) {
      pixels.clear();
    }
    _due += dt * 22 / pow(_halfTurn, 0.6);
    final center = _place.center;
    for (final grain in _grains) {
      if (!grain.isAlive && _due >= 1) {
        _due--;
        grain.rise(_random);
      }
      if (!grain.isAlive) continue;
      grain.drift(dt, spin: 1.5 / _halfTurn);
      if (!grain.isAlive) continue;
      final side = grain.side;
      _pixels[side - 1].add(
        (center.dx + grain.dx - side / 2).roundToDouble(),
        (center.dy + grain.dy - side / 2).roundToDouble(),
      );
    }
  }

  @override
  void settle() {
    _turned = 0;
    _due = 0;
    for (final grain in _grains) {
      grain.fade();
    }
    for (final pixels in _pixels) {
      pixels.clear();
    }
  }

  @override
  void paint(Canvas canvas) {
    final body = parent.sprite.paint;
    if (_paint.color.a != body.color.a) {
      _paint.color = _paint.color.withValues(alpha: body.color.a);
    }
    _paint.filterQuality = body.filterQuality;
    canvas.drawImageRect(
      _sheet,
      _poses[(_turned * _poses.length).floor()],
      _place,
      _paint,
    );
    for (final pixels in _pixels) {
      pixels.paint(canvas, body.color.a);
    }
  }
}

/// Un grain : il naît au bord du tourbillon, s'en éloigne en tournant, puis
/// s'amincit. Mort, il attend de renaître.
class _VortexGrain {
  double _angle = 0;
  double _radius = 0;
  double _speed = 0;
  double _age = 0;
  double _life = 0;
  bool _isLarge = false;

  bool get isAlive => _age < _life;

  void rise(Random random) {
    _angle = 2 * pi * random.nextDouble();
    _radius = 14 + 12 * random.nextDouble();
    _speed = 9 + 15 * random.nextDouble();
    _age = 0;
    _life = 1.1 + 1.1 * random.nextDouble();
    _isLarge = random.nextDouble() < 0.45;
  }

  void drift(double dt, {required double spin}) {
    _age += dt;
    _radius += _speed * dt;
    _angle += spin * dt;
  }

  void fade() => _life = 0;

  double get dx => _radius * cos(_angle);
  double get dy => _radius * sin(_angle) - 5 * _age;

  int get side => _isLarge && _age < _life * 0.45
      ? 3
      : _age < _life * 0.75
          ? 2
          : 1;
}

/// Des carrés d'une couleur et d'un côté, sur la grille du sprite, peints d'un
/// seul trait depuis un tampon fait une fois.
class _Pixels {
  _Pixels(int capacity, {required int side, required Color color})
      : _points = Float32List(2 * capacity),
        _half = side / 2,
        _paint = Paint()
          ..color = color
          ..strokeWidth = side.toDouble()
          ..strokeCap = StrokeCap.square
          ..isAntiAlias = false;

  final Float32List _points;
  final double _half;
  final Paint _paint;
  int _length = 0;

  /// La part remplie de [_points], relue au seul changement.
  Float32List? _shown;

  void clear() {
    _length = 0;
    _shown = null;
  }

  /// Le carré dont ([left], [top]) est le coin.
  void add(double left, double top) {
    _points[_length++] = left + _half;
    _points[_length++] = top + _half;
  }

  void paint(Canvas canvas, double opacity) {
    if (_length == 0) return;
    if (_paint.color.a != opacity) {
      _paint.color = _paint.color.withValues(alpha: opacity);
    }
    canvas.drawRawPoints(
      PointMode.points,
      _shown ??= Float32List.sublistView(_points, 0, _length),
      _paint,
    );
  }
}
