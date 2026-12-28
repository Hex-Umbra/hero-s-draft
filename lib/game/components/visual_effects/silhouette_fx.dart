import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' show Colors;

import '../../../models/data/enemy_piece.dart';
import '../../heros_draft_game.dart';
import '../../systems/silhouette_layers.dart';
import '../../systems/sprite_metrics.dart';
import 'frost_shell.dart';
import 'piece_stack.dart';
import 'scene_stage.dart';

/// Le contour d'une silhouette : aucun, cible possible, cible choisie ou
/// fiche ouverte (B107).
enum SilhouetteOutline { none, cyan, amber }

/// Le voile de gel d'une silhouette (A17) : il monte du bas, tient tant que
/// l'entité le tient — ni le dégel ni une transition ne l'éteignent une fois
/// relâché —, puis fond ou se brise en éclats.
class FrostVeil {
  FrostVeil(this.opacity);

  final double opacity;
  double _age = 0;
  double _fadeAge = 0;
  bool _fadingOut = false;
  bool _shattered = false;

  /// Le fondu de sortie, puis le retrait du voile.
  void fadeOut() => _fadingOut = true;

  /// Les éclats autour de la silhouette, et le retrait du voile.
  void shatter() => _shattered = true;
}

/// La pièce d'une créature qui balance autour de [pivot], et le corps sans
/// elle (biomes, vague 2, C46) : les deux au cadre de la créature.
class SwingingPart {
  const SwingingPart({
    required this.part,
    required this.still,
    required this.pivot,
  });

  final Sprite part;
  final Sprite still;
  final Offset pivot;

  /// Le balancement de la maquette (`glas`), qui s'éteint de lui-même.
  static const double _degrees = 16;
  static const double _periodSeconds = 0.75;
  static const double _damping = 1.15;
  static const double seconds = 3.5;

  static double angleAt(double age) =>
      _degrees *
      degrees2Radians *
      sin(2 * pi * age / _periodSeconds) *
      exp(-_damping * age);
}

/// La créature d'une entité de combat et ce qui se dessine sur sa silhouette
/// (spec P-05 vague 3 bis, A17, A24 à A28). Il ne décide rien : l'entité
/// allume ses canaux, qui se cumulent dans l'ordre de B127, l'ombre entre eux
/// et la créature. Les teintes des coups jouent sur [paint], que la créature
/// porte ; les canaux et l'ombre suivent son opacité. L'ombre n'est jamais
/// teintée ni dilatée.
class SilhouetteFx extends SpriteComponent
    with HasGameReference<HerosDraftGame> {
  SilhouetteFx({
    required Sprite creature,
    required Sprite shadow,
    required SpriteMetrics metrics,
    bool mirrored = false,
  })  : _shadow = shadow,
        _box = metrics.box,
        _feet = _feetOf(metrics),
        _mirrored = mirrored,
        super(
          sprite: creature,
          size: Vector2(
            metrics.canvasWidth.toDouble(),
            metrics.canvasHeight.toDouble(),
          ),
        );

  /// La couleur et la pulsation du halo de la Foudre chargée (A28), que le
  /// « +N » d'un coup reprend.
  static const Color chargeColor = Color(0xFFFFEA00);
  static const double chargeBirthSeconds = 0.2;
  static const double chargePulseSeconds = 0.6;
  static const double chargeTroughOpacity = 0.35;
  static const double chargeFadeSeconds = 0.2;

  /// L'éclat d'un coup sur l'armure (D20).
  static const double flashSeconds = 0.26;

  static const double _outlineRef = 2;
  static const double _haloDilateRef = 4;
  static const double _haloBlurRef = 5;
  static const double _haloAlpha = 150 / 255;

  Sprite _shadow;

  /// La boîte de la créature telle qu'elle se montre, retournée ou non.
  Rect _box;
  bool _mirrored;

  /// Ses pièces de décor, que [render] peint sous tous ses calques ou sur eux
  /// (biomes, vague 3, E24) : son opacité, son échelle et son miroir les
  /// emportent ; ni contour, ni halo, ni teinte, ni voile ne les voient.
  final PieceStack pieces = PieceStack();

  /// Les pieds de la créature telle qu'elle est dessinée, où ses pièces se
  /// posent avant tout miroir.
  Offset _feet;

  static Offset _feetOf(SpriteMetrics metrics) => Offset(
        (metrics.canvasWidth ~/ 2).toDouble(),
        metrics.ground.toDouble(),
      );

  final Paint _shadowPaint = Paint();

  /// Ce que [backdrop] a rendu pour l'image en cours.
  List<ScenePicture>? _pictures;

  /// Revêt une autre créature et son ombre, mesurées par [metrics] (A13) :
  /// contour, halos, éclat et voile se dessinent dès l'image suivante sur la
  /// silhouette neuve ; les canaux allumés et les teintes en cours restent.
  void wear({
    required Sprite creature,
    required Sprite shadow,
    required SpriteMetrics metrics,
  }) {
    sprite = creature;
    _swinging = null;
    _shadow = shadow;
    _box = metrics.box;
    _feet = _feetOf(metrics);
    size = Vector2(
      metrics.canvasWidth.toDouble(),
      metrics.canvasHeight.toDouble(),
    );
  }

  /// Retourne la créature en miroir, ou la remet à l'endroit (biomes, vague 3,
  /// M63) : tout ce que [render] dessine se retourne d'un bloc dans son canevas,
  /// et tombe sur [metrics], ses mesures dans ce sens.
  void turn(SpriteMetrics metrics, {required bool mirrored}) {
    _box = metrics.box;
    _mirrored = mirrored;
  }

  SilhouetteOutline outline = SilhouetteOutline.none;
  bool amberHalo = false;

  /// Les images de scène peintes à la place de la créature et de son ombre,
  /// qu'elles contiennent (biomes, vague 6, W32) ; nul, son sprite. Contour,
  /// halos, teintes et voile les suivent.
  List<ScenePicture>? Function()? backdrop;

  /// Faux le temps d'une image où rien ne se cerne : ni contour ni halo, qui
  /// prendraient aussi les éclats d'une scène.
  bool Function()? isRingable;

  /// Vrai : tout se dessine en gris, teintes des coups comprises ; la force de
  /// l'ombre, rapportée à l'opacité de la créature (biomes, vague 2, C32).
  bool isGrey = false;
  double shadowStrength = 1;

  static const ColorFilter _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  double? _chargeAge;
  double? _chargeFade;
  double _flash = 0;
  FrostVeil? _frost;

  SwingingPart? _swinging;
  double _swingAge = 0;

  /// Fait balancer [part], depuis le début si elle balance déjà.
  void swing(SwingingPart part) {
    _swinging = part;
    _swingAge = 0;
  }

  bool get chargeHalo => _chargeAge != null;

  /// Allume le halo jaune, qui naît puis pulse ; l'éteindre le fond.
  void setChargeHalo(bool on) {
    if (on) {
      if (_chargeAge == null || _chargeFade != null) {
        _chargeAge = 0;
        _chargeFade = null;
      }
    } else if (_chargeAge != null && _chargeFade == null) {
      _chargeFade = 0;
    }
  }

  /// Le contour cyan bref d'un coup sur l'armure.
  void flash() => _flash = flashSeconds;

  /// Pose un voile de gel neuf, que l'entité tient.
  FrostVeil raiseFrost(double opacity) => _frost = FrostVeil(opacity);

  @override
  void update(double dt) {
    super.update(dt);
    final age = _chargeAge;
    if (age != null) {
      _chargeAge = age + dt;
      final fade = _chargeFade;
      if (fade != null) {
        _chargeFade = fade + dt;
        if (_chargeFade! >= chargeFadeSeconds) {
          _chargeAge = null;
          _chargeFade = null;
        }
      }
    }
    pieces.update(dt);
    if (_flash > 0) _flash = max(0, _flash - dt);
    _swingAge += dt;
    if (_swingAge >= SwingingPart.seconds) _swinging = null;
    final frost = _frost;
    if (frost != null) {
      frost._age += dt;
      if (frost._shattered) {
        add(FrostShards(area: _box));
        _frost = null;
      } else if (frost._fadingOut) {
        frost._fadeAge += dt;
        if (frost._fadeAge >= FrostShell.fadeSeconds) _frost = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final creature = sprite;
    if (creature == null) return;
    canvas.save();
    if (_mirrored) {
      canvas
        ..translate(size.x, 0)
        ..scale(-1, 1);
    }
    if (isGrey) canvas.saveLayer(null, Paint()..colorFilter = _grey);
    final opacity = paint.color.a;
    _pictures = backdrop?.call();
    final s = game.boardUnit.s;
    final scale = absoluteScale.x;
    double radius(double ref) =>
        silhouetteRadius(refPixels: ref, boardUnit: s, entityScale: scale);
    final rings = isRingable?.call() ?? true;
    final layers = silhouetteLayers(
      chargeHalo: rings && chargeHalo,
      amberHalo: rings && amberHalo,
      outline: rings && outline != SilhouetteOutline.none,
      flash: rings && _flash > 0,
      frost: _frost != null,
    );
    _paintPieces(canvas, PieceLayer.behind);
    for (final layer in layers) {
      switch (layer) {
        case SilhouetteLayer.chargeHalo:
          _halo(canvas, creature, chargeColor, _haloAlpha * _chargeOpacity * opacity, radius);
        case SilhouetteLayer.amberHalo:
          _halo(canvas, creature, Colors.amber, _haloAlpha * opacity, radius);
        case SilhouetteLayer.outline:
          _ring(
            canvas,
            creature,
            outline == SilhouetteOutline.amber ? Colors.amber : Colors.cyanAccent,
            opacity,
            radius(_outlineRef),
          );
        case SilhouetteLayer.flash:
          _ring(canvas, creature, Colors.cyanAccent, opacity, radius(_outlineRef));
        case SilhouetteLayer.shadow:
          if (_pictures != null) continue;
          _shadowPaint
            ..color = Color.fromRGBO(
              255,
              255,
              255,
              min(1, opacity * shadowStrength),
            )
            ..filterQuality = paint.filterQuality;
          _shadow.render(canvas, size: size, overridePaint: _shadowPaint);
        case SilhouetteLayer.creature:
          if (_swinging == null && _pictures == null) {
            super.render(canvas);
          } else {
            _paintCreature(canvas, creature, paint);
          }
        case SilhouetteLayer.frost:
          _frostVeil(canvas, creature, _frost!, opacity);
      }
    }
    _paintPieces(canvas, PieceLayer.front);
    if (isGrey) canvas.restore();
    canvas.restore();
  }

  void _paintPieces(Canvas canvas, PieceLayer layer) => pieces.paint(
        canvas,
        layer,
        feet: _feet,
        opacity: paint.color.a,
        filterQuality: paint.filterQuality,
      );

  /// La créature peinte avec [paint], sa pièce à l'angle de son balancement :
  /// le corps et la pièce se composent d'abord, pour que teinte, contour et
  /// voile ne voient qu'une silhouette. [reach] : ce dont le filtre de [paint]
  /// la déborde.
  void _paintCreature(
    Canvas canvas,
    Sprite creature,
    Paint paint, {
    double reach = 0,
  }) {
    if (_pictures case final pictures?) {
      _paintPictures(canvas, pictures, paint, reach);
      return;
    }
    final swinging = _swinging;
    if (swinging == null) {
      creature.render(canvas, size: size, overridePaint: paint);
      return;
    }
    final plain = Paint()..filterQuality = paint.filterQuality;
    final pivot = swinging.pivot;
    canvas.saveLayer(null, paint);
    swinging.still.render(canvas, size: size, overridePaint: plain);
    canvas
      ..translate(pivot.dx, pivot.dy)
      ..rotate(SwingingPart.angleAt(_swingAge))
      ..translate(-pivot.dx, -pivot.dy);
    swinging.part.render(canvas, size: size, overridePaint: plain);
    canvas.restore();
  }

  /// Les images de la scène, qui se composent avant [paint] ; une seule, ou
  /// sans rien à y faire, elles se peignent sans calque.
  void _paintPictures(
    Canvas canvas,
    List<ScenePicture> pictures,
    Paint paint,
    double reach,
  ) {
    if (pictures.isEmpty) return;
    canvas
      ..save()
      ..translate(_feet.dx, _feet.dy);
    final isPlain = paint.color.a == 1 &&
        paint.colorFilter == null &&
        paint.imageFilter == null;
    if (pictures.length == 1) {
      paintScenePicture(canvas, pictures.single, Paint.from(paint));
    } else {
      if (!isPlain) {
        final area = [for (final picture in pictures) picture.rect]
            .reduce((all, rect) => all.expandToInclude(rect));
        canvas.saveLayer(area.inflate(reach), paint);
      }
      for (final picture in pictures) {
        paintScenePicture(
          canvas,
          picture,
          Paint()..filterQuality = paint.filterQuality,
        );
      }
      if (!isPlain) canvas.restore();
    }
    canvas.restore();
  }

  /// La silhouette teinte, dilatée d'un carré : sous la créature, il n'en
  /// reste que l'anneau (A24).
  void _ring(Canvas canvas, Sprite creature, Color color, double opacity, double r) {
    _paintCreature(
      canvas,
      creature,
      Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: color.a * opacity),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.dilate(radiusX: r, radiusY: r)
        ..filterQuality = paint.filterQuality,
      reach: r,
    );
  }

  /// La silhouette teinte, dilatée puis floutée (A24 : 4 et 5 px réf).
  void _halo(
    Canvas canvas,
    Sprite creature,
    Color color,
    double alpha,
    double Function(double) radius,
  ) {
    final blur = radius(_haloBlurRef);
    final dilate = radius(_haloDilateRef);
    _paintCreature(
      canvas,
      creature,
      Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: alpha.clamp(0.0, 1.0)),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.compose(
          // Sans ce mode, un calque borné à ses images y couperait le halo.
          outer: ImageFilter.blur(
            sigmaX: blur,
            sigmaY: blur,
            tileMode: TileMode.decal,
          ),
          inner: ImageFilter.dilate(radiusX: dilate, radiusY: dilate),
        ),
      reach: dilate + 3 * blur,
    );
  }

  /// La silhouette bleu glace par-dessus la créature, découpée par un
  /// rectangle qui monte du bas de sa boîte.
  void _frostVeil(Canvas canvas, Sprite creature, FrostVeil frost, double opacity) {
    final t = (frost._age / FrostShell.riseSeconds).clamp(0.0, 1.0);
    final rise = 1 - (1 - t) * (1 - t);
    final fade =
        frost._fadingOut ? 1 - frost._fadeAge / FrostShell.fadeSeconds : 1.0;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, _box.bottom - _box.height * rise, size.x, size.y),
    );
    _paintCreature(
      canvas,
      creature,
      Paint()
        ..colorFilter = ColorFilter.mode(
          FrostShell.veilColor
              .withValues(alpha: (frost.opacity * fade * opacity).clamp(0.0, 1.0)),
          BlendMode.srcIn,
        ),
    );
    canvas.restore();
  }

  /// L'opacité du halo jaune : naissance, pouls, creux, fondu (A28).
  double get _chargeOpacity {
    final age = _chargeAge ?? 0;
    final alive = age < chargeBirthSeconds
        ? age / chargeBirthSeconds
        : chargeTroughOpacity +
            (1 - chargeTroughOpacity) *
                (0.5 +
                    0.5 *
                        cos(2 * pi * (age - chargeBirthSeconds) / chargePulseSeconds));
    final fade = _chargeFade;
    final value = fade == null ? alive : alive * (1 - fade / chargeFadeSeconds);
    return value.clamp(0.0, 1.0);
  }
}
