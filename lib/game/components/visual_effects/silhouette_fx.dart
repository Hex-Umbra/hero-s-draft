import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart' show Colors;

import '../../heros_draft_game.dart';
import '../../systems/silhouette_layers.dart';
import '../../systems/sprite_metrics.dart';
import 'frost_shell.dart';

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
  })  : _shadow = shadow,
        _box = metrics.box,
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
  Rect _box;
  final Paint _shadowPaint = Paint();

  /// Revêt une autre créature et son ombre, mesurées par [metrics] (A13) :
  /// contour, halos, éclat et voile se dessinent dès l'image suivante sur la
  /// silhouette neuve ; les canaux allumés et les teintes en cours restent.
  void wear({
    required Sprite creature,
    required Sprite shadow,
    required SpriteMetrics metrics,
  }) {
    sprite = creature;
    _shadow = shadow;
    _box = metrics.box;
    size = Vector2(
      metrics.canvasWidth.toDouble(),
      metrics.canvasHeight.toDouble(),
    );
  }

  SilhouetteOutline outline = SilhouetteOutline.none;
  bool amberHalo = false;

  double? _chargeAge;
  double? _chargeFade;
  double _flash = 0;
  FrostVeil? _frost;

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
    if (_flash > 0) _flash = max(0, _flash - dt);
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
    final opacity = paint.color.a;
    final s = game.boardUnit.s;
    final scale = absoluteScale.x;
    double radius(double ref) =>
        silhouetteRadius(refPixels: ref, boardUnit: s, entityScale: scale);
    final layers = silhouetteLayers(
      chargeHalo: chargeHalo,
      amberHalo: amberHalo,
      outline: outline != SilhouetteOutline.none,
      flash: _flash > 0,
      frost: _frost != null,
    );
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
          _shadowPaint
            ..color = Color.fromRGBO(255, 255, 255, opacity)
            ..filterQuality = paint.filterQuality;
          _shadow.render(canvas, size: size, overridePaint: _shadowPaint);
        case SilhouetteLayer.creature:
          super.render(canvas);
        case SilhouetteLayer.frost:
          _frostVeil(canvas, creature, _frost!, opacity);
      }
    }
  }

  /// La silhouette teinte, dilatée d'un carré : sous la créature, il n'en
  /// reste que l'anneau (A24).
  void _ring(Canvas canvas, Sprite creature, Color color, double opacity, double r) {
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: color.a * opacity),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.dilate(radiusX: r, radiusY: r)
        ..filterQuality = paint.filterQuality,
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
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: alpha.clamp(0.0, 1.0)),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.compose(
          outer: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          inner: ImageFilter.dilate(radiusX: dilate, radiusY: dilate),
        ),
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
    creature.render(
      canvas,
      size: size,
      overridePaint: Paint()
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
