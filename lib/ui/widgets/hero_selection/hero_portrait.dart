import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../game/systems/hero_selection_layout.dart';
import '../../../models/data/hero_data.dart';

/// Une image d'asset résolue en `ui.Image`, pour qui doit connaître ses
/// dimensions avant de la placer : [waiting], rien par défaut, tant qu'elle n'est
/// pas là.
class SpriteImage extends StatefulWidget {
  final String asset;
  final Widget Function(BuildContext context, ui.Image image) builder;
  final Widget waiting;

  const SpriteImage({
    super.key,
    required this.asset,
    required this.builder,
    this.waiting = const SizedBox.shrink(),
  });

  @override
  State<SpriteImage> createState() => _SpriteImageState();
}

class _SpriteImageState extends State<SpriteImage> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final ImageStreamListener _listener = ImageStreamListener(_onImage);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(SpriteImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolve();
  }

  /// Écoute le flux de [SpriteImage.asset] ; un autre asset efface l'image
  /// d'avant, qui n'est plus celle qu'on attend.
  void _resolve() {
    final stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _info?.dispose();
    _info = null;
    _stream = stream..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool synchronousCall) {
    setState(() {
      _info?.dispose();
      _info = info;
    });
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return info == null
        ? widget.waiting
        : widget.builder(context, info.image);
  }
}

/// Le portrait du héros dans la scène (spec P-05 vague 4 bis, §4.2, B158) :
/// son sprite de face ([HeroData.menuSprite]), ses pieds sur le centre de l'ombre de la fiche, à
/// l'échelle de B105 — net à un entier de pixels physiques, lissé sinon. La
/// scène le pose en ses propres coordonnées (D6) : [k] est son facteur, [dpr]
/// le rapport de pixels de l'écran.
class ScenePortrait extends StatelessWidget {
  final HeroData hero;
  final double k;
  final double dpr;

  const ScenePortrait({
    super.key,
    required this.hero,
    required this.k,
    required this.dpr,
  });

  @override
  Widget build(BuildContext context) {
    return SpriteImage(
      asset: hero.menuSprite,
      builder: (context, image) {
        final scale = widePortraitScale(k, dpr);
        return Stack(
          children: [
            Positioned.fromRect(
              rect: portraitRect(
                spriteWidth: image.width,
                spriteHeight: image.height,
                scale: scale,
                k: k,
                dpr: dpr,
              ),
              child: RawImage(
                image: image,
                fit: BoxFit.fill,
                filterQuality: scale.crisp
                    ? FilterQuality.none
                    : FilterQuality.medium,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Le portrait du héros en disposition étroite (§5, B154), sans `k` : son
/// sprite de face dans une [zone] de large, aligné en bas au centre, à
/// l'échelle de `narrowPortraitScale` — net à un entier de pixels physiques
/// s'il tient dans la zone, lissé sinon.
class NarrowPortrait extends StatelessWidget {
  final HeroData hero;
  final double zone;

  const NarrowPortrait({super.key, required this.hero, required this.zone});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return SizedBox(
      width: zone,
      child: SpriteImage(
        asset: hero.menuSprite,
        builder: (context, image) {
          final scale = narrowPortraitScale(
            zone: zone,
            spriteWidth: image.width,
            dpr: dpr,
          );
          return Align(
            alignment: Alignment.bottomCenter,
            child: RawImage(
              image: image,
              width: image.width * scale.physical / dpr,
              height: image.height * scale.physical / dpr,
              fit: BoxFit.fill,
              filterQuality: scale.crisp
                  ? FilterQuality.none
                  : FilterQuality.medium,
            ),
          );
        },
      ),
    );
  }
}
