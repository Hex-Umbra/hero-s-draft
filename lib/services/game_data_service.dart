import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../game/game_constants.dart';
import '../models/data/charge_data.dart';
import '../models/data/effect_icon_table.dart';
import '../models/data/location_data.dart';
import '../models/data/tier_frame_data.dart';
import '../models/data/tier_mark_data.dart';
import '../models/data/enemy_data.dart';
import '../models/data/hero_data.dart';
import '../models/data/card_data.dart';
import '../models/data/event_data.dart';
import '../models/data/passive_data.dart';
import '../models/data/relic_data.dart';
import '../models/data/forge_upgrade_data.dart';
import '../models/data/level_up_reward_data.dart';
import '../models/data/game_data_registry.dart';
import '../models/data/signature_data.dart';
import '../models/data/audio_data.dart';
import '../models/data/xp_curve_data.dart';
import 'game_data_loader.dart';

/// Charge `audio.json`. Contrairement au chargement des entites, cette
/// fonction ne leve jamais : l'audio est le seul sous-systeme auquel il est
/// interdit de faire echouer le demarrage du jeu. Fichier absent ou malforme =
/// catalogue desactive, jeu silencieux, trace en debug pour rester
/// diagnosticable.
///
/// Publique (pas de prefixe `_`) et annotee `@visibleForTesting` uniquement
/// pour que les tests puissent l'appeler directement avec un path/contenu
/// controle : elle ne fait pas partie de l'API publique du service.
@visibleForTesting
Future<AudioData> loadAudioData(String path) async {
  try {
    // `cache: false` : `loadGameDataRegistry` (donc `buildTutorialTestRegistry`)
    // rappelle cette fonction avec le meme `path` a chaque construction de
    // registre. Le cache de `AssetBundle.loadString` retournerait alors le
    // `Future` deja regle de l'appel precedent ; sous `flutter test`, ce
    // `Future` vient de la zone d'un `testWidgets` deja termine et ne se
    // resout jamais si on l'attend depuis un nouveau test. Voir le meme
    // correctif sur `GameDataLoader._read` (`game_data_loader.dart`).
    final String content = await rootBundle.loadString(path, cache: false);
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      debugPrint(
        '[audio] "$path" ne decode pas vers un objet JSON : catalogue desactive',
      );
      return const AudioData.disabled();
    }
    return AudioData.fromJson(decoded);
  } catch (e) {
    debugPrint('[audio] echec de chargement de "$path" : $e, catalogue desactive');
    return const AudioData.disabled();
  }
}

/// Les deux sources des cartes (spec P-42 T1 / P-44 lot 1, A2) : la neutre
/// `cards/<id>.json` et celle d un lot `cards/<passif>/<id>.json`. Le nombre de
/// segments les separe ; la deduplication des ids, elle, est commune.
///
/// La source neutre injecte `passive: null` : sans cela, `_applyInjection`
/// (`game_data_loader.dart`) ne verrait aucun conflit et une neutre pourrait
/// declarer un passif. Injecte, meme a `null`, le champ est refuse dans le
/// fichier, comme il l est dans celui d une carte de lot.
final List<EntitySource<CardData>> cardSources = [
  EntitySource(
    'assets/data/cards/*.json',
    CardData.fromJson,
    inject: (c) => {'id': c[0], 'passive': null},
  ),
  EntitySource(
    'assets/data/cards/*/*.json',
    CardData.fromJson,
    inject: (c) => {'id': c[1], 'passive': c[0]},
  ),
];

/// La source des charges elementaires (spec P-53, §3.3) : a plat, comme les
/// reliques, le repertoire n injecte que l id. Constante publique pour que le
/// test d injection lise la declaration meme du chargeur.
final EntitySource<ChargeData> chargeSource = EntitySource(
  'assets/data/charges/*.json',
  ChargeData.fromJson,
  inject: (c) => {'id': c[0]},
);

/// Construit le registre complet : les entites et la courbe d XP depuis
/// [bundle], l audio depuis `rootBundle`.
///
/// **Unique declaration des onze sources du jeu.** Le provider de production
/// et le registre des tests du tutoriel passent tous deux par ici : une
/// seconde declaration serait une seconde verite, et c est exactement ce que
/// ce chantier supprime.
///
/// L audio fait exception au seam : `loadAudioData` lit `rootBundle` en dur
/// (`game_data_service.dart:35`) et ses propres tests simulent le canal
/// `flutter/assets` plutot que d injecter un bundle. Sans consequence
/// aujourd hui — seul `rootBundle` est passe ici — mais l ecrire evite de
/// promettre un seam complet qui n existe pas.
///
/// Le motif de chemin porte la selection ET l injection : `*` vaut un
/// segment, et les segments captures alimentent `inject`.
Future<GameDataRegistry> loadGameDataRegistry(AssetBundle bundle) async {
  final loader = GameDataLoader(bundle);

  // La tolerance de migration a expire : le repertoire est desormais la
  // seule source d appartenance. `redundantFields` retombe sur son defaut
  // `const {'id'}` — `id` reste redeclarable a titre permanent (le porter
  // rend le fichier lisible hors contexte) ; `heroClass` et `category` sont
  // refuses par `CardData.fromJson`.
  final cards = await loader.loadAll<CardData>(cardSources);

  // Les signatures de classe (spec P-43 E4, §3.2) : hors du deck, elles ne
  // sont pas des cartes. Le dossier de la classe injecte `heroClass`.
  final signatures = await loader.loadAll<SignatureData>([
    EntitySource(
      'assets/data/classes/*/skills/*.json',
      SignatureData.fromJson,
      inject: (c) => {'id': c[1], 'heroClass': c[0]},
    ),
  ]);

  final relics = await loader.loadAll<RelicData>([
    EntitySource('assets/data/relics/*.json', RelicData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  final events = await loader.loadAll<EventData>([
    EntitySource('assets/data/events/*.json', EventData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  final forgeUpgrades = await loader.loadAll<ForgeUpgradeData>([
    EntitySource('assets/data/forge_upgrades/*.json', ForgeUpgradeData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  // Les recompenses de niveau (spec P-41, §8.1, decision D3). A plat, comme
  // les reliques : une recompense n appartient a aucune classe. Le repertoire
  // n injecte donc que l id.
  final levelUpRewards = await loader.loadAll<LevelUpRewardData>([
    EntitySource('assets/data/level_up_rewards/*.json', LevelUpRewardData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  // Les passifs restent a plat, sans injection d appartenance (decision D4) :
  // `PassiveData` n a pas de champ `heroClass`, donc une injection y serait
  // silencieusement jetee par `fromJson` — un no-op qu aucun test ne pourrait
  // detecter. Et P-41 refait entierement ce modele.
  final passives = await loader.loadAll<PassiveData>([
    EntitySource('assets/data/passives/*.json', PassiveData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  final heroes = await loader.loadAll<HeroData>([
    EntitySource('assets/data/classes/*/class.json', HeroData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  final enemies = await loader.loadAll<EnemyData>([
    EntitySource('assets/data/enemies/*/enemy.json', EnemyData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  final charges = ChargeCatalog.of(await loader.loadAll<ChargeData>([chargeSource]));

  // La courbe d XP (spec P-43 E3, §3.2 ; D24) : un document plat, a cote
  // d `audio.json` — mais, a sa difference, elle fait echouer le demarrage.
  final xpCurve = await loader.loadDocument(
    'assets/data/xp_curve.json',
    XpCurveData.fromJson,
  );

  // Les icones d effet (spec §3.7, A39) : un document plat, qui fait lui
  // aussi echouer le demarrage s il manque ou s il est fautif.
  final effectIcons = await loader.loadDocument(
    'assets/data/effect_icons.json',
    EffectIconTable.fromJson,
  );

  // La table des cadres (spec P-05, vague 2, §4.1) : un document plat qui fait
  // echouer le demarrage, comme la courbe d XP. Les ennemis sont deja
  // charges : un tier sans cadre est une faute, nommee avec l ennemi.
  final tierFrames = await loader.loadDocument(
    'assets/data/tier_frames.json',
    TierFrameTable.fromJson,
  );

  // Les lieux se lisent dans le manifeste, tout fichier compris : ce qui n est
  // pas un PNG est refuse par le catalogue, pas ignore.
  final locations = LocationCatalog.fromAssetKeys([
    for (final asset in await loader.assetsMatching('assets/data/locations/*/*'))
      asset.key,
  ]);
  locations.faults.forEach(loader.fault);

  // Les marques des tiers se lisent aussi dans le manifeste : un tier d'ennemi
  // sans marque est une faute, comme un tier sans cadre.
  final tierMarks = TierMarkCatalog.fromAssetKeys([
    for (final asset in await loader.assetsMatching('assets/data/tier_marks/*'))
      asset.key,
  ]);
  tierMarks.faults.forEach(loader.fault);
  tierMarkFaults(enemies: enemies, marks: tierMarks).forEach(loader.fault);

  if (tierFrames != null) {
    tierFrameFaults(
      enemies: enemies,
      frames: tierFrames,
      assetKeys: {
        for (final asset in await loader.assetsMatching('assets/data/frames/*'))
          asset.key,
      },
    ).forEach(loader.fault);
  }

  // Une fois seulement, a la fin : les fautes de toutes les categories sont
  // remontees ensemble. Corriger une faute par cycle de rebuild, fichier par
  // fichier, serait invivable.
  loader.throwIfFailed();

  // L audio est le seul sous-systeme auquel il est interdit de faire echouer
  // le demarrage : `loadAudioData` ne leve jamais et reste hors du chargeur.
  final audio = await loadAudioData('assets/data/audio.json');

  return GameDataRegistry(
    enemies: enemies,
    heroes: heroes,
    cards: cards,
    signatures: signatures,
    events: events,
    passives: passives,
    relics: relics,
    forgeUpgrades: forgeUpgrades,
    levelUpRewards: levelUpRewards,
    xpCurve: xpCurve,
    effectIcons: effectIcons!,
    charges: charges,
    tierFrames: tierFrames!,
    tierMarks: tierMarks,
    locations: locations,
    audio: audio,
  );
}

/// Les fautes des marques de tier (spec P-05, mise en scène, §4.2) : un tier
/// d'ennemi sans marque dans [marks].
List<String> tierMarkFaults({
  required List<EnemyData> enemies,
  required TierMarkCatalog marks,
}) {
  return [
    for (final enemy in enemies)
      if (marks.markFor(enemy.tier) == null)
        'assets/data/enemies/${enemy.id}/enemy.json : tier ${enemy.tier} '
            'sans marque dans assets/data/tier_marks/',
  ];
}

/// Les fautes de la table des cadres au regard des ennemis et du manifeste
/// (spec P-05, vague 2, §4.1, A7) : un tier d ennemi sans cadre, une image de
/// cadre absente de [assetKeys], un canevas plus petit que le gabarit, une
/// fenetre qui sort du canevas ou qui n y est pas centree — la carte
/// s ancre au centre de son canevas, qui doit etre celui de sa fenetre.
List<String> tierFrameFaults({
  required List<EnemyData> enemies,
  required TierFrameTable frames,
  required Set<String> assetKeys,
}) {
  final faults = <String>[];
  for (final enemy in enemies) {
    if (frames.of(enemy.tier) == null) {
      faults.add(
        'assets/data/enemies/${enemy.id}/enemy.json : tier ${enemy.tier} '
        'sans cadre dans assets/data/tier_frames.json',
      );
    }
  }
  for (final frame in frames.frames) {
    final where = 'assets/data/tier_frames.json : tier ${frame.tier}';
    if (!assetKeys.contains(frame.imagePath)) {
      faults.add('$where : ${frame.imagePath} absente du manifeste');
    }
    if (frame.width < GameConstants.enemyTemplateWidth ||
        frame.height < GameConstants.enemyTemplateHeight) {
      faults.add(
        '$where : canevas ${frame.width}x${frame.height} plus petit que le '
        'gabarit ${GameConstants.enemyTemplateWidth.toInt()}x'
        '${GameConstants.enemyTemplateHeight.toInt()}',
      );
    }
    final centeredX = (frame.width - GameConstants.enemyWindowWidth) / 2;
    final centeredY = (frame.height - GameConstants.enemyWindowHeight) / 2;
    if (frame.windowX < 0 ||
        frame.windowY < 0 ||
        frame.windowX + GameConstants.enemyWindowWidth > frame.width ||
        frame.windowY + GameConstants.enemyWindowHeight > frame.height) {
      faults.add(
        '$where : la fenetre en (${frame.windowX}, ${frame.windowY}) sort du '
        'canevas ${frame.width}x${frame.height}',
      );
    } else if (frame.windowX != centeredX || frame.windowY != centeredY) {
      faults.add(
        '$where : la fenetre en (${frame.windowX}, ${frame.windowY}) n est '
        'pas centree, elle devrait etre en '
        '(${centeredX.toInt()}, ${centeredY.toInt()})',
      );
    }
  }
  return faults;
}

/// Charge et met en cache toutes les donnees du jeu au demarrage.
///
/// Reste l unique entree publique du chargement : `SplashScreen` le resout
/// avant que le moindre ecran de jeu ne soit atteint.
final gameDataLoaderProvider = FutureProvider<GameDataRegistry>(
  (ref) => loadGameDataRegistry(rootBundle),
);

/// La courbe d XP du registre charge (spec P-43 E3, §3.2, A9) : un provider,
/// et non `GameDataRegistry.instance`, pour qu un test la surcharge
/// (`overrideWithValue`) sans dependre d un registre statique reste d un
/// autre test.
///
/// Un registre construit a la main peut ne pas la porter (A27) : la lire
/// alors est une faute de montage, signalee comme telle.
final xpCurveProvider = Provider<XpCurveData>((ref) {
  final curve = ref.watch(gameDataLoaderProvider).requireValue.xpCurve;
  if (curve == null) {
    throw StateError(
      'xpCurveProvider : le registre charge ne porte pas de courbe d XP '
      '(assets/data/xp_curve.json). Un registre de test qui lit le palier '
      'doit en recevoir une, ou le test doit surcharger xpCurveProvider.',
    );
  }
  return curve;
});

/// Le catalogue des charges elementaires (spec P-53, A2) : un provider, et non
/// `GameDataRegistry.instance`, pour qu un test le surcharge.
///
/// `valueOrNull`, jamais `requireValue` : un `ProviderContainer` sans registre
/// charge — tous les tests de combat — lit ce provider et doit recevoir le
/// catalogue vide sans lever.
final chargeCatalogProvider = Provider<ChargeCatalog>(
  (ref) =>
      ref.watch(gameDataLoaderProvider).valueOrNull?.charges ??
      const ChargeCatalog.empty(),
);

/// Le lieu courant, ou `null` tant que le registre n'est pas chargé : les
/// écrans gardent alors leur fond d'origine (spec P-05, vague 2, B76).
final currentLocationProvider = Provider<LocationAssets?>(
  (ref) => ref.watch(gameDataLoaderProvider).valueOrNull?.locations.current,
);
