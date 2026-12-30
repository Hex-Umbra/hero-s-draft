import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/run_controller.dart';
import '../../../game/controllers/run_location_providers.dart';
import '../../../game/systems/biome_rules.dart';
import '../../../game/systems/decor_composition.dart';
import '../../../game/systems/portal_forecast.dart';
import '../../../models/data/game_data_registry.dart';
import '../../../models/data/location_data.dart';
import '../../../models/data/portal_look.dart';
import '../../../services/game_data_service.dart';

/// Le choix que porte une ouverture : repartir, à gauche, ou entrer dans la
/// finale, à droite.
enum PortalSide { next, finale }

/// Une ouverture de fin de boucle : son aspect, et le décor de combat du lieu où
/// elle mène, qu'on voit au travers.
typedef PortalDoor = ({PortalLook look, ui.Image decor});

/// Le choix de fin de boucle et ce qu'il annonce (biomes, vague 6, W10, W11),
/// sans aucune image ; figé quand il naît : choisir réécrit la run avant la fin
/// du passage.
class PortalOffer {
  const PortalOffer._({
    required this.next,
    required this.finale,
    required this.places,
    required this.loopPoints,
    required this.forecast,
  });

  /// Le choix qu'attend [run].
  factory PortalOffer.of(GameDataRegistry registry, RunState run) {
    final rules = registry.encounterRules!;
    LocationAssets placeOf(String biome) => BiomeRules.locationOf(
          biome,
          loop: rules.loop,
          locations: registry.locations,
        )!;
    return PortalOffer._(
      next: placeOf(run.nextLoopOrder!.first),
      finale: placeOf(rules.finale!.location),
      places: rules.loop.order.length,
      loopPoints: rules.finale!.score.loop,
      forecast: PortalForecast.of(
        registry,
        act: run.act,
        finalBossClass: run.finalBossClass,
      )!,
    );
  }

  /// Le lieu qui ouvre la boucle suivante, et le nombre de ses lieux.
  final LocationAssets next;
  final int places;

  final LocationAssets finale;

  /// Ce que vaut au score une boucle de plus.
  final int loopPoints;
  final PortalForecast forecast;

  PortalLook lookOf(PortalSide side) =>
      (side == PortalSide.next ? next : finale).portal!;
}

/// Les images de l'écran du portail (biomes, vague 6, W10).
class PortalScene {
  const PortalScene({
    required this.backdrop,
    required this.sheet,
    required this.animation,
    required this.hero,
    required this.heroShadow,
    required this.next,
    required this.finale,
  });

  /// Le décor de l'arène du boss vaincu, et ce qui l'anime.
  final ui.Image backdrop;
  final ui.Image? sheet;
  final DecorAnimation? animation;

  final ui.Image hero;
  final ui.Image heroShadow;

  final PortalDoor next;
  final PortalDoor finale;
}

/// Passé ce délai, les images qui manquent n'arriveront plus.
const Duration _loadLimit = Duration(seconds: 10);

/// Les images du choix en attente. L'écran de combat les attend avant de se
/// retirer : le portail se peint dès sa première image (T10). En erreur si l'une
/// ne se lit pas ou n'arrive pas : le choix se fait alors sans elles.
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
  final run = ref.read(runProvider);
  final offer = PortalOffer.of(registry, run);

  Future<ui.Image> decorOf(LocationAssets place) async {
    final base = place.decorFor(DecorScreen.combat)!;
    final pieces = place.decorPiecesFor(run.biomeOrder);
    if (pieces.isEmpty) return hold(await _readImage(base));
    final parts = <Future<ui.Image>>[];
    try {
      return hold(await composeDecor(
        base: base,
        pieces: pieces,
        load: (path) {
          final part = _readImage(path);
          parts.add(part);
          return part;
        },
      ));
    } finally {
      // Une pièce illisible n'empêche pas de libérer les autres, même celles
      // qui se lisent encore.
      for (final part in parts) {
        part.then((image) => image.dispose(), onError: (_) {});
      }
    }
  }

  final here = ref.read(currentLocationProvider)!;
  final animated = here.animationFor(DecorScreen.combat);
  final hero = registry.heroes.firstWhere((h) => h.id == run.heroClassId);

  final (backdrop, sheet, heroImage, heroShadow, nextDecor, finaleDecor) = await (
    decorOf(here),
    animated == null
        ? Future<ui.Image?>.value()
        : _readImage(animated.sheetPath).then<ui.Image?>(hold),
    _readImage(hero.combatSprite).then(hold),
    _readImage(hero.combatShadow).then(hold),
    decorOf(offer.next),
    decorOf(offer.finale),
  ).wait.timeout(_loadLimit);

  return PortalScene(
    backdrop: backdrop,
    sheet: sheet,
    animation: animated?.animation,
    hero: heroImage,
    heroShadow: heroShadow,
    next: (look: offer.lookOf(PortalSide.next), decor: nextDecor),
    finale: (look: offer.lookOf(PortalSide.finale), decor: finaleDecor),
  );
});

Future<ui.Image> _readImage(String path) async {
  // Par les octets : `ImmutableBuffer.fromAsset` n'existe pas sur le web.
  final data = await rootBundle.load(path);
  final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}
