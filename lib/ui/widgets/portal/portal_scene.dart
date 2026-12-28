import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/run_controller.dart';
import '../../../game/controllers/run_location_providers.dart';
import '../../../game/systems/biome_rules.dart';
import '../../../game/systems/decor_composition.dart';
import '../../../game/systems/portal_forecast.dart';
import '../../../models/data/location_data.dart';
import '../../../models/data/portal_look.dart';
import '../../../services/game_data_service.dart';

/// Une ouverture de fin de boucle : son aspect, et le décor de combat du lieu où
/// elle mène, qu'on voit au travers.
typedef PortalDoor = ({PortalLook look, ui.Image decor});

/// Tout ce que montre l'écran du portail (biomes, vague 6, W10), figé quand le
/// choix naît : choisir réécrit la run avant la fin du passage.
class PortalScene {
  const PortalScene({
    required this.backdrop,
    required this.sheet,
    required this.animation,
    required this.hero,
    required this.heroShadow,
    required this.next,
    required this.finale,
    required this.nextPlace,
    required this.places,
    required this.loopPoints,
    required this.forecast,
  });

  /// Le décor de l'arène du boss vaincu, et ce qui l'anime.
  final ui.Image backdrop;
  final ui.Image? sheet;
  final DecorAnimation? animation;

  final ui.Image hero;
  final ui.Image heroShadow;

  final PortalDoor next;
  final PortalDoor finale;

  /// Le lieu qui ouvre la boucle suivante, et le nombre de ses lieux.
  final LocationAssets nextPlace;
  final int places;

  /// Ce que vaut au score une boucle de plus.
  final int loopPoints;
  final PortalForecast forecast;
}

/// La scène du choix en attente. L'écran de combat l'attend avant de se retirer :
/// le portail se peint dès sa première image (T10).
final portalSceneProvider = FutureProvider.autoDispose<PortalScene>((ref) async {
  final held = <ui.Image>[];
  var closed = false;
  ref.onDispose(() {
    closed = true;
    for (final image in held) {
      image.dispose();
    }
  });
  ui.Image hold(ui.Image image) {
    if (closed) {
      image.dispose();
    } else {
      held.add(image);
    }
    return image;
  }

  final registry = ref.read(gameDataLoaderProvider).requireValue;
  final rules = registry.encounterRules!;
  final run = ref.read(runProvider);
  LocationAssets placeOf(String biome) => BiomeRules.locationOf(
        biome,
        loop: rules.loop,
        locations: registry.locations,
      )!;

  Future<ui.Image> decorOf(LocationAssets place) async {
    final base = place.decorFor(DecorScreen.combat)!;
    final pieces = place.decorPiecesFor(run.biomeOrder);
    if (pieces.isEmpty) return hold(await _readImage(base));
    final parts = <ui.Image>[];
    final composed = await composeDecor(
      base: base,
      pieces: pieces,
      load: (path) async {
        final part = await _readImage(path);
        parts.add(part);
        return part;
      },
    );
    for (final part in parts) {
      part.dispose();
    }
    return hold(composed);
  }

  final here = ref.read(currentLocationProvider)!;
  final next = placeOf(run.nextLoopOrder!.first);
  final finale = placeOf(rules.finale!.location);
  final animated = here.animationFor(DecorScreen.combat);
  final hero = registry.heroes.firstWhere((h) => h.id == run.heroClassId);
  final forecast = PortalForecast.of(registry, act: run.act)!;

  final (backdrop, sheet, heroImage, heroShadow, nextDecor, finaleDecor) = await (
    decorOf(here),
    animated == null
        ? Future<ui.Image?>.value()
        : _readImage(animated.sheetPath).then<ui.Image?>(hold),
    _readImage(hero.combatSprite).then(hold),
    _readImage(hero.combatShadow).then(hold),
    decorOf(next),
    decorOf(finale),
  ).wait;

  return PortalScene(
    backdrop: backdrop,
    sheet: sheet,
    animation: animated?.animation,
    hero: heroImage,
    heroShadow: heroShadow,
    next: (look: next.portal!, decor: nextDecor),
    finale: (look: finale.portal!, decor: finaleDecor),
    nextPlace: next,
    places: rules.loop.order.length,
    loopPoints: rules.finale!.score.loop,
    forecast: forecast,
  );
});

Future<ui.Image> _readImage(String path) async {
  final codec = await ui.instantiateImageCodecFromBuffer(
    await ui.ImmutableBuffer.fromAsset(path),
  );
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}
