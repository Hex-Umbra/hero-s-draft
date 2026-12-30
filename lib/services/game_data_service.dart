import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../game/systems/encounter_system.dart';
import '../game/systems/tier_rules.dart';
import '../models/data/charge_data.dart';
import '../models/data/effect_icon_table.dart';
import '../models/data/location_data.dart';
import '../models/data/tier_mark_data.dart';
import '../models/data/enemy_collapse.dart';
import '../models/data/enemy_data.dart';
import '../models/data/enemy_scenes.dart';
import '../models/data/enemy_values.dart';
import '../models/data/hero_data.dart';
import '../models/data/card_data.dart';
import '../models/data/event_data.dart';
import '../models/data/passive_data.dart';
import '../models/data/relic_data.dart';
import '../models/data/forge_upgrade_data.dart';
import '../models/data/level_up_reward_data.dart';
import '../models/data/game_data_registry.dart';
import '../models/data/signature_data.dart';
import '../models/data/sprite_facing.dart';
import '../models/data/audio_data.dart';
import '../models/enemy_intent.dart';
import '../models/enemy_trait.dart';
import '../models/data/xp_curve_data.dart';
import '../models/data/encounter_rules_data.dart';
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
/// **Unique declaration des douze sources du jeu.** Le provider de production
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

  final loadedEnemies = await loader.loadAll<EnemyData>([
    EntitySource('assets/data/enemies/*/enemy.json', EnemyData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);

  // Les scenes en images d un ennemi se lisent dans son sous-dossier (biomes,
  // vague 6, W32), avant les liens, qui gardent l ennemi lui-meme.
  final (:scenes, faults: borrowFaults) = resolveScenes({
    for (final entry in await loader.loadAll<EnemyScenes>([
      EntitySource('assets/data/enemies/*/scenes/scenes.json',
          EnemyScenes.fromJson,
          inject: (c) => {'id': c[0]}),
    ]))
      entry.id: entry,
  }, enemies: loadedEnemies);
  borrowFaults.forEach(loader.fault);
  sceneFaults(
    scenes: scenes,
    enemies: loadedEnemies,
    images: {
      for (final asset
          in await loader.assetsMatching('assets/data/enemies/*/scenes/*'))
        asset.key,
    },
  ).forEach(loader.fault);

  // Chaque invocation se relie a l ennemi qu elle nomme (spec P-05 vague 5,
  // A15), comme chaque entrant d une phase (bestiaire, vague 10, A18) ; les fautes croisees que `resolveSummons` nomme sont des fautes du
  // registre.
  final summons = resolveSummons([
    for (final enemy in loadedEnemies)
      switch (scenes[enemy.id]) {
        final own? => enemy.withScenes(own),
        null => enemy,
      },
  ]);
  summons.faults.forEach(loader.fault);
  final enemies = summons.enemies;

  final charges = ChargeCatalog.of(await loader.loadAll<ChargeData>([chargeSource]));

  // La courbe d XP (spec P-43 E3, §3.2 ; D24) : un document plat, a cote
  // d `audio.json` — mais, a sa difference, elle fait echouer le demarrage.
  // Les regles des rencontres (spec P-05 vague 7, A1) : elles se lisent avant
  // la courbe, dont la table se prolonge sur leur recompense (C14).
  final encounterRules = await loader.loadDocument(
    'assets/data/encounters.json',
    EncounterRulesData.fromJson,
  );
  final finale = encounterRules?.finale;
  tierLadderFaults(enemies: enemies, finale: finale).forEach(loader.fault);

  // Sans règles lisibles, la faute est déjà levée et le démarrage échouera :
  // la courbe se lit quand même, pour que ses propres fautes remontent avec
  // les autres, sur une recompense plate que personne ne lira.
  final xpCurve = await loader.loadDocument(
    'assets/data/xp_curve.json',
    (json) => XpCurveData.fromJson(
      json,
      rewardAt: encounterRules?.rewardAt ?? (_) => 1,
    ),
  );

  // Les icones d effet (spec §3.7, A39) : un document plat, qui fait lui
  // aussi echouer le demarrage s il manque ou s il est fautif.
  final effectIcons = await loader.loadDocument(
    'assets/data/effect_icons.json',
    EffectIconTable.fromJson,
  );

  // Les lieux : leurs noms dans `location.json`, leurs images dans le
  // manifeste, tout fichier compris : ce qui n est ni l un ni l autre est
  // refuse par le catalogue, pas ignore.
  final locationData = await loader.loadAll<LocationData>([
    EntitySource('assets/data/locations/*/location.json', LocationData.fromJson,
        inject: (c) => {'id': c[0]}),
  ]);
  final locations = LocationCatalog.fromAssetKeys(
    [
      for (final pattern in const [
        'assets/data/locations/*/*',
        'assets/data/locations/*/*/*',
      ])
        for (final asset in await loader.assetsMatching(pattern)) asset.key,
    ],
    data: locationData,
  );
  locations.faults.forEach(loader.fault);
  (await decorSheetFaults(bundle: bundle, locations: locations))
      .forEach(loader.fault);
  bossLocationFaults(enemies: enemies, locations: locations)
      .forEach(loader.fault);
  enemyLocationFaults(
    enemies: enemies,
    locations: locations,
  ).forEach(loader.fault);
  if (encounterRules != null) {
    biomeLoopFaults(
      loop: encounterRules.loop,
      finale: finale,
      locations: locations,
    ).forEach(loader.fault);
  }

  if (finale != null) {
    finaleFaults(finale: finale, enemies: enemies).forEach(loader.fault);
  }
  heirFaults(enemies: enemies, heroes: heroes, finale: finale)
      .forEach(loader.fault);

  heroClassLookFaults(enemies: enemies, heroes: heroes).forEach(loader.fault);
  dialogueClassFaults(enemies: enemies, heroes: heroes).forEach(loader.fault);

  // Les marques des tiers se lisent aussi dans le manifeste : un tier d'ennemi
  // sans marque est une faute.
  final tierMarks = TierMarkCatalog.fromAssetKeys([
    for (final asset in await loader.assetsMatching('assets/data/tier_marks/*'))
      asset.key,
  ]);
  tierMarks.faults.forEach(loader.fault);
  tierMarkFaults(enemies: enemies, marks: tierMarks).forEach(loader.fault);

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
    encounterRules: encounterRules,
    effectIcons: effectIcons!,
    charges: charges,
    tierMarks: tierMarks,
    locations: locations,
    audio: audio,
  );
}

/// Les scènes de chaque ennemi, tout moment absent pris chez celui que nomme leur
/// `from` (biomes, vague 7, H3). Emprunter à un inconnu, à un ennemi sans scènes
/// ou à un emprunteur est une faute ; l'emprunteur fautif garde les siennes.
({Map<String, EnemyScenes> scenes, List<String> faults}) resolveScenes(
  Map<String, EnemyScenes> written, {
  required List<EnemyData> enemies,
}) {
  final faults = <String>[];
  EnemyScenes resolve(EnemyScenes own) {
    final from = own.from;
    if (from == null) return own;
    final lender = written[from];
    final why = !enemies.any((enemy) => enemy.id == from)
        ? 'un ennemi inconnu'
        : lender == null
            ? 'qui n\'a pas de scènes'
            : lender.from != null
                ? 'qui emprunte lui-même'
                : null;
    if (why == null) return own.borrowing(lender!);
    faults.add('${EnemyScenes.folderOf(own.id)} : `from` nomme `$from`, $why');
    return own;
  }

  return (
    scenes: {
      for (final MapEntry(key: id, value: own) in written.entries)
        id: resolve(own),
    },
    faults: faults,
  );
}

/// Les fautes des scènes en images (biomes, vague 6, W32), celles que leur `from`
/// emprunte comprises ([resolveScenes]) : une image absente de [images], des
/// scènes sans ennemi, un porteur à `facing`, que le plateau retournerait quand
/// ses scènes ne se retournent pas, et une intention qui nomme une scène que son
/// porteur n'a pas.
List<String> sceneFaults({
  required Map<String, EnemyScenes> scenes,
  required List<EnemyData> enemies,
  required Set<String> images,
}) {
  final byId = {for (final enemy in enemies) enemy.id: enemy};
  return [
    for (final path in {for (final own in scenes.values) ...own.imagePaths})
      if (!images.contains(path)) '$path : image de scène absente',
    for (final id in scenes.keys)
      if (byId[id] case final enemy?) ...[
        if (enemy.facing != SpriteFacing.front)
          'assets/data/enemies/$id/enemy.json : `facing` ne va pas avec des '
              'scènes',
      ] else
        '${EnemyScenes.folderOf(id)} : des scènes sans ennemi',
    for (final enemy in enemies)
      for (final moment in {
        for (final intent in enemy.allIntents)
          if (intent.scene != SceneMoment.attack) intent.scene,
      })
        if (scenes[enemy.id]?[moment] == null)
          'assets/data/enemies/${enemy.id}/enemy.json : une intention joue la '
              'scène `${moment.key}`, absente de son dossier `scenes/`',
  ];
}

/// Les fautes des planches qui animent un décor de lieu (biomes, vague 5,
/// V21) : une planche qui ne se découpe pas en poses, ou à qui manque une pose
/// de sa boucle. Seule la taille se lit, dans l'en-tête du PNG : l'image
/// n'est pas décodée.
Future<List<String>> decorSheetFaults({
  required AssetBundle bundle,
  required LocationCatalog locations,
}) async {
  final faults = <String>[];
  for (final location in locations.locations) {
    for (final (:sheetPath, :animation) in location.animations) {
      final size = _pngSize(await bundle.load(sheetPath));
      final fault = size == null
          ? "ce n'est pas un PNG"
          : animation.sheetFault(size.$1, size.$2);
      if (fault != null) faults.add('$sheetPath : $fault');
    }
  }
  return faults;
}

/// La largeur et la hauteur que dit l'en-tête d'un PNG ; nul si [bytes] n'en
/// est pas un.
(int, int)? _pngSize(ByteData bytes) {
  if (bytes.lengthInBytes < 24 ||
      bytes.getUint32(0) != 0x89504E47 ||
      bytes.getUint32(4) != 0x0D0A1A0A) {
    return null;
  }
  return (bytes.getUint32(16), bytes.getUint32(20));
}

/// Les fautes de l'échelle des tiers (biomes, vague 1, K4), lue sur les ennemis
/// qui se tirent : du tier 1 au plus haut, un tier sans ennemi, ou dont aucun ne
/// tient en une place, empreinte comprise. Le tirage qui voudrait ce tier ne
/// trouverait personne. Les créatures de [finale], qui n'en sortent pas, n'y
/// comptent pas : elles masqueraient un trou de la boucle (vague 6, W4).
List<String> tierLadderFaults({
  required List<EnemyData> enemies,
  FinaleRules? finale,
}) {
  final drawable = [
    for (final enemy in enemies)
      if (EncounterSystem.isDrawable(enemy) &&
          !TierRules.belongsToFinale(enemy, finale))
        enemy,
  ];
  final top = drawable.fold(0, (top, enemy) => max(top, enemy.tier));
  final faults = <String>[];
  for (var tier = 1; tier <= top; tier++) {
    final held = drawable.where((enemy) => enemy.tier == tier);
    if (held.isEmpty) {
      faults.add(
        'assets/data/enemies/ : aucun ennemi du tier $tier, les tiers se '
        'suivent sans trou jusqu au tier $top',
      );
    } else if (held.every((e) => EncounterSystem.footprint(e).places > 1)) {
      faults.add(
        'assets/data/enemies/ : aucun ennemi du tier $tier ne tient en une '
        'place, il en faut un au moins',
      );
    }
  }
  return faults;
}

/// Les fautes des marques de tier (spec P-05, mise en scène, §4.2) : un tier
/// d'ennemi sans marque dans [marks]. Un boss n'a pas de tier : il y échappe.
List<String> tierMarkFaults({
  required List<EnemyData> enemies,
  required TierMarkCatalog marks,
}) {
  return [
    for (final enemy in enemies)
      if (enemy.boss == null && marks.markFor(enemy.tier) == null)
        'assets/data/enemies/${enemy.id}/enemy.json : tier ${enemy.tier} '
            'sans marque dans assets/data/tier_marks/',
  ];
}

/// Les fautes des lieux de boss : un boss dont le lieu n'est pas dans
/// [locations], un lieu dont aucun ennemi n'est le boss.
List<String> bossLocationFaults({
  required List<EnemyData> enemies,
  required LocationCatalog locations,
}) {
  final known = {for (final location in locations.locations) location.id};
  return [
    for (final enemy in enemies)
      if (enemy.boss != null && !known.contains(enemy.boss))
        'assets/data/enemies/${enemy.id}/enemy.json : boss de `${enemy.boss}`, '
            'un lieu absent de assets/data/locations/',
    for (final id in known)
      if (!enemies.any((enemy) => enemy.boss == id))
        'assets/data/locations/$id : aucun boss, il en faut un au moins',
  ];
}

/// Les fautes des allures par classe (biomes, vague 5, V22) : à un ennemi qui
/// en porte, une classe du jeu qui manque, ou une classe inconnue.
List<String> heroClassLookFaults({
  required List<EnemyData> enemies,
  required List<HeroData> heroes,
}) {
  final known = {for (final hero in heroes) hero.id};
  return [
    for (final enemy in enemies)
      if (enemy.byHeroClass.isNotEmpty) ...[
        for (final id in known)
          if (!enemy.byHeroClass.containsKey(id))
            'assets/data/enemies/${enemy.id}/enemy.json : la classe `$id` manque '
                'dans `byHeroClass`',
        for (final id in enemy.byHeroClass.keys)
          if (!known.contains(id))
            'assets/data/enemies/${enemy.id}/enemy.json : `$id`, dans '
                '`byHeroClass`, est une classe inconnue',
      ],
  ];
}

/// Les fautes des dialogues (biomes, vague 6, W35) : une phrase écrite pour une
/// classe inconnue.
List<String> dialogueClassFaults({
  required List<EnemyData> enemies,
  required List<HeroData> heroes,
}) {
  final known = {for (final hero in heroes) hero.id};
  return [
    for (final enemy in enemies)
      for (final id in enemy.dialogues?.heroClasses ?? const <String>{})
        if (!known.contains(id))
          'assets/data/enemies/${enemy.id}/enemy.json : `$id`, dans '
              '`dialogues`, est une classe inconnue',
  ];
}

/// Les fautes des biomes des ennemis (biomes, vague 1, L10) : un ennemi
/// ordinaire sans biome, un biome dont le lieu n'est pas dans [locations]. Un
/// boss et un ennemi invoqué seulement ne se tirent pas : ils y échappent.
List<String> enemyLocationFaults({
  required List<EnemyData> enemies,
  required LocationCatalog locations,
}) {
  final known = {for (final location in locations.locations) location.id};
  return [
    for (final enemy in enemies)
      if (enemy.boss == null && !enemy.summonedOnly) ...[
        if (enemy.locations.isEmpty)
          'assets/data/enemies/${enemy.id}/enemy.json : `locations` est '
              'exigée, les biomes où il vit',
        for (final id in enemy.locations)
          if (!known.contains(id))
            'assets/data/enemies/${enemy.id}/enemy.json : vit dans `$id`, un '
                'lieu absent de assets/data/locations/',
      ],
  ];
}

/// Les fautes entre la boucle des biomes et les dossiers des lieux (biomes,
/// vague 1, L4 ; vague 5, M108 ; vague 6, W1, W6) : un biome de l'ordre, ou le
/// lieu de [finale], sans dossier ; un lieu que ni l'un ni l'autre ne nomme, et
/// qui ne se jouerait jamais ; un décor par calques qui ne figure pas les biomes
/// de l'ordre, tous et eux seuls.
List<String> biomeLoopFaults({
  required BiomeLoop loop,
  FinaleRules? finale,
  required LocationCatalog locations,
}) {
  const file = 'assets/data/encounters.json';
  const folder = 'assets/data/locations';
  final known = {for (final location in locations.locations) location.id};
  return [
    for (final id in loop.order)
      if (!known.contains(id))
        '$file : `$id`, biome de "loop.order" sans dossier dans $folder/',
    if (finale != null && !known.contains(finale.location))
      '$file : `${finale.location}`, "finale.location" sans dossier dans '
          '$folder/',
    for (final id in known)
      if (!loop.order.contains(id) && id != finale?.location)
        '$folder/$id : lieu absent de "loop.order" et de "finale.location" '
            'dans $file',
    for (final location in locations.locations)
      if (location.layeredBiomes case final biomes?
          when !setEquals(biomes, loop.order.toSet()))
        '$folder/${location.id}/location.json : `layers` figure '
            '${biomes.join(', ')} ; attendus, les biomes de "loop.order" : '
            '${loop.order.join(', ')}',
  ];
}

/// Les fautes de la finale face aux ennemis (biomes, vague 6, W1, W3) : un lieu
/// dont les boss sans `heirOf` ne sont pas exactement un (vague 7, H2 ;
/// [bossLocationFaults] refuse celui qui n'a aucun boss), ou aucune créature à
/// elle qui tienne en une place, sans quoi ses combats seraient vides.
List<String> finaleFaults({
  required FinaleRules finale,
  required List<EnemyData> enemies,
}) {
  final folder = 'assets/data/locations/${finale.location}';
  final bosses = [
    for (final enemy in enemies)
      if (enemy.boss == finale.location) enemy,
  ];
  final first = [
    for (final boss in bosses)
      if (boss.heirOf == null) boss.id,
  ];
  return [
    if (first.length > 1)
      '$folder : la finale a un seul boss sans `heirOf`, trouvés : '
          '${first.join(', ')}',
    if (first.isEmpty && bosses.isNotEmpty)
      '$folder : la finale a un boss sans `heirOf`, celui d\'avant toute '
          'victoire ; aucun trouvé',
    if (!enemies.any((enemy) =>
        EncounterSystem.isDrawable(enemy) &&
        enemy.locations.contains(finale.location) &&
        EncounterSystem.footprint(enemy).places <= 1))
      '$folder : aucun ennemi de la finale ne tient en une place, il en faut un '
          'au moins',
  ];
}

/// Les fautes des héros vainqueurs devenus boss (biomes, vague 7, H2) : un
/// `heirOf` ailleurs que sur un boss du lieu de [finale], d'une classe inconnue,
/// ou deux pour une même classe ; et une classe sans le sien, dès que le jeu a
/// une finale.
List<String> heirFaults({
  required List<EnemyData> enemies,
  required List<HeroData> heroes,
  required FinaleRules? finale,
}) {
  final known = {for (final hero in heroes) hero.id};
  final seen = <String, String>{};
  final faults = <String>[];
  for (final EnemyData(:id, :boss, :heirOf) in enemies) {
    if (heirOf == null) continue;
    final file = 'assets/data/enemies/$id/enemy.json';
    if (boss == null || boss != finale?.location) {
      faults.add('$file : `heirOf` n\'a de sens que sur un boss de la finale');
    }
    if (!known.contains(heirOf)) {
      faults.add('$file : `$heirOf`, dans `heirOf`, est une classe inconnue');
    }
    final first = seen.putIfAbsent(heirOf, () => id);
    if (first != id) {
      faults.add('$file : la classe `$heirOf` a déjà son boss, `$first`');
    }
  }
  if (finale != null) {
    for (final id in known.difference(seen.keys.toSet())) {
      faults.add(
        'assets/data/locations/${finale.location} : la classe `$id` n\'a pas son '
        'boss, celui dont `heirOf` la nomme',
      );
    }
  }
  return faults;
}

/// Relie chaque invocateur de [enemies] a l ennemi qu il invoque (spec P-05
/// vague 5, A15) : rendu `withSummon`, l invoque et son `max`. Les fautes, un
/// `enemyId` inconnu, un invoque qui invoque a son tour, l invoque d une
/// intention `can_summon` sans pluriel (B180), de quelque liste qu elle soit
/// (A10), un porteur de `pack` qui n invoque pas et un invoque qui porte
/// `pack`, sont levees toutes ensemble ; l invocateur fautif reste sans lien.
/// Relie aussi les entrants de ses phases (bestiaire, vague 10, A18) et
/// l espece en laquelle il eclot (A14) : rendu `withEntrants` ; une espece
/// inconnue, qui en fait venir d autres, ou dont les coups n ont pas tous la
/// meme valeur, est une faute, et ne se relie pas ; de meme celle d une
/// eclosion qui eclot a son tour. Les oeufs se relient d abord : un oeuf invoque
/// ou entrant arrive relie. Relie enfin les pieces d un `collapse` (biomes, vague
/// 2, C2) de la meme facon : leur espece, `summonedOnly`, n ecrit pas
/// d `intents`, ne frappe pas, n eclot pas et ne tombe pas a son tour. Une espece
/// sans `intents` que nul `collapse` ne nomme est une faute. Relie de meme les
/// membres d un porteur de `parts` (biomes, vague 4, F3), et lui donne leurs PV.
({List<EnemyData> enemies, List<String> faults}) resolveSummons(
  List<EnemyData> enemies,
) {
  final faults = <String>[];
  final writtenById = {for (final enemy in enemies) enemy.id: enemy};
  final hatchable = [
    for (final enemy in enemies) _withHatchling(enemy, writtenById, faults),
  ];
  final byId = {for (final enemy in hatchable) enemy.id: enemy};
  final summonedIds = {
    for (final enemy in enemies)
      if (enemy.summonSpec != null) enemy.summonSpec!.enemyId,
  };
  final pieceIds = {
    for (final enemy in enemies) ...?enemy.collapse?.pieces.map((p) => p.enemyId),
  };
  final resolved = <EnemyData>[];
  for (final written in hatchable) {
    if (written.summonedOnly &&
        written.intents.isEmpty &&
        !pieceIds.contains(written.id)) {
      faults.add(
        "`${written.id}` n'écrit pas d'`intents`, et n'est la pièce d'aucun "
        '`collapse`',
      );
    }
    final enemy = _withMembers(
      _withPieces(_withEntrants(written, byId, faults), byId, faults),
      byId,
      faults,
    );
    final spec = enemy.summonSpec;
    final summoned = spec == null ? null : byId[spec.enemyId];
    if (spec == null) {
      if (!summonedIds.contains(enemy.id) &&
          enemy.traits.any((t) => t is PackTrait)) {
        faults.add('`${enemy.id}` porte `pack` sans invoquer');
      }
      resolved.add(enemy);
    } else if (summoned == null) {
      faults.add(
        '`${enemy.id}` invoque `${spec.enemyId}`, inconnu au registre',
      );
      resolved.add(enemy);
    } else if (summoned.callsEnemies) {
      faults.add(
        '`${spec.enemyId}`, invoqué par `${enemy.id}`, invoque à son tour',
      );
      resolved.add(enemy);
    } else if (summoned.traits.any((t) => t is PackTrait)) {
      faults.add('`${spec.enemyId}`, invoqué par `${enemy.id}`, porte `pack`');
      resolved.add(enemy);
    } else {
      if (summoned.namePluralFr == null &&
          enemy.allIntents.any(
            (i) => (i.when ?? i.skipUnless) == IntentCondition.canSummon,
          )) {
        faults.add(
          '`${spec.enemyId}`, invoqué par `${enemy.id}` sous `can_summon`, '
          'exige `name_plural_fr` et `name_plural_en`',
        );
      }
      resolved.add(enemy.withSummon(SummonLink(summoned, spec.max)));
    }
  }
  return (enemies: resolved, faults: faults);
}

/// [enemy], les especes que ses phases font entrer lues dans [byId] ; chaque
/// entree fautive s ajoute a [faults].
EnemyData _withEntrants(
  EnemyData enemy,
  Map<String, EnemyData> byId,
  List<String> faults,
) {
  final entrants = <String, EnemyData>{};
  for (final (i, phase) in enemy.phases.indexed) {
    for (final values in phase.onEnter) {
      final where = '`${enemy.id}`, `phases[$i]` : `onEnter`';
      final species = _speciesOf(values, byId, where, faults);
      if (species != null) entrants[species.id] = species;
    }
  }
  return entrants.isEmpty
      ? enemy
      : enemy.withEntrants({...enemy.entrants, ...entrants});
}

/// [enemy], les especes de ses pieces lues dans [byId] ; chaque piece fautive
/// s ajoute a [faults]. Sans intention, une espece n invoque pas non plus.
EnemyData _withPieces(
  EnemyData enemy,
  Map<String, EnemyData> byId,
  List<String> faults,
) {
  final collapse = enemy.collapse;
  if (collapse == null) return enemy;
  final species = <String, EnemyData>{};
  for (final CollapsePiece(:enemyId) in collapse.pieces) {
    final piece = byId[enemyId];
    final why = switch (piece) {
      null => 'inconnu au registre',
      EnemyData(summonedOnly: false) => "qui n'est pas `summonedOnly`",
      EnemyData(:final allIntents) when allIntents.isNotEmpty =>
        'qui écrit des `intents`',
      EnemyData(:final baseDamage, :final traits)
          when baseDamage > 0 || traits.any((t) => t is TollTrait) =>
        'qui frappe',
      EnemyData(hatching: != null) => 'qui éclôt',
      EnemyData(collapse: != null) => 'qui tombe à son tour',
      EnemyData(parts: != null) => 'qui porte des `parts`',
      _ => null,
    };
    if (why == null) {
      species[enemyId] = piece!;
    } else {
      faults.add('`${enemy.id}` : `collapse` nomme `$enemyId`, $why');
    }
  }
  return species.isEmpty
      ? enemy
      : enemy.withEntrants({...enemy.entrants, ...species});
}

/// [enemy], les especes de ses membres lues dans [byId], et la somme de leurs PV
/// pour siens ; chaque membre fautif s ajoute a [faults], et des membres que le
/// plateau ne tient pas ensemble : leur porteur n entrerait jamais.
EnemyData _withMembers(
  EnemyData enemy,
  Map<String, EnemyData> byId,
  List<String> faults,
) {
  final parts = enemy.parts;
  if (parts == null) return enemy;
  final members = <EnemyData>[];
  for (final id in parts.members) {
    final member = byId[id];
    final why = switch (member) {
      null => 'inconnu au registre',
      EnemyData(parts: != null) => 'qui porte lui-même `parts`',
      EnemyData(summonedOnly: false) => "qui n'est pas `summonedOnly`",
      EnemyData(:final intents) when intents.isEmpty =>
        "qui n'écrit pas d'`intents`",
      EnemyData(callsEnemies: true) => "qui en fait venir d'autres",
      EnemyData(collapse: != null) => 'qui tombe en pièces',
      _ => null,
    };
    if (why == null) {
      members.add(member!);
    } else {
      faults.add('`${enemy.id}` : `parts` nomme `$id`, $why');
    }
  }
  final linked = enemy.withMembers(members);
  final (:places, enemies: count) = EncounterSystem.footprint(linked);
  if (places > EncounterSystem.boardPlaces ||
      count > EncounterSystem.boardEnemies) {
    faults.add(
      '`${enemy.id}` : les membres de `parts` ne tiennent pas ensemble sur le '
      'plateau, ${EncounterSystem.boardPlaces} places et '
      '${EncounterSystem.boardEnemies} ennemis au plus',
    );
  }
  return linked;
}

/// [enemy], l espece en laquelle il eclot lue dans [byId] ; fautive, elle
/// s ajoute a [faults].
EnemyData _withHatchling(
  EnemyData enemy,
  Map<String, EnemyData> byId,
  List<String> faults,
) {
  final hatching = enemy.hatching;
  if (hatching == null) return enemy;
  final where = '`${enemy.id}`, `phases[${enemy.phases.length}]` : `becomes`';
  final species = _speciesOf(hatching.values, byId, where, faults);
  if (species == null) return enemy;
  if (species.hatching != null) {
    faults.add('$where nomme `${species.id}`, qui éclôt à son tour');
    return enemy;
  }
  return enemy.withEntrants({species.id: species});
}

/// L espece de [values] dans [byId] ; nulle, sa faute nommee par [where]
/// ajoutee a [faults], si elle est inconnue, en fait venir d autres, ou a des
/// coups de valeurs differentes.
EnemyData? _speciesOf(
  EnemyValues values,
  Map<String, EnemyData> byId,
  String where,
  List<String> faults,
) {
  final species = byId[values.enemyId];
  if (species == null) {
    faults.add('$where nomme `${values.enemyId}`, inconnu au registre');
    return null;
  }
  if (species.callsEnemies) {
    faults.add('$where nomme `${values.enemyId}`, qui invoque à son tour');
    return null;
  }
  try {
    values.checkSpecies(species);
  } on FormatException catch (e) {
    faults.add('$where : ${e.message}');
    return null;
  }
  return species;
}

/// Charge et met en cache toutes les donnees du jeu au demarrage.
///
/// Reste l unique entree publique du chargement : `SplashScreen` le resout, par
/// `gameReadyProvider`, avant que le moindre ecran de jeu ne soit atteint.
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

/// Les regles des rencontres du registre charge (spec P-05 vague 7, A1) : un
/// provider, comme [xpCurveProvider], pour qu un test les surcharge.
///
/// Un registre construit a la main peut ne pas les porter : les lire alors est
/// une faute de montage, signalee comme telle.
final encounterRulesProvider = Provider<EncounterRulesData>((ref) {
  final rules = ref.watch(gameDataLoaderProvider).requireValue.encounterRules;
  if (rules == null) {
    throw StateError(
      'encounterRulesProvider : le registre charge ne porte pas de regles de '
      'rencontre (assets/data/encounters.json). Un registre de test qui les '
      'lit doit en recevoir, ou le test doit surcharger encounterRulesProvider.',
    );
  }
  return rules;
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
