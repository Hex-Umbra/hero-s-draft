import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_scenes.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';
import 'package:roguelike_card_game/services/content_editor/entity_draft.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Le SEUL test qui prouve que l application voit reellement les fichiers.
///
/// Un repertoire present mais NON declare au pubspec ne produit aucun
/// message : son contenu se charge en developpement et disparait en build
/// (`flutter_tools/lib/src/asset.dart` — la declaration n est pas recursive,
/// et rien ne signale l omission). Comparer `tool/sync_assets.dart` au
/// pubspec ne prouve rien : les deux parcourent le disque.
///
/// `flutter test` construit le bundle d assets par defaut
/// (`flutter_tools/lib/src/commands/test.dart:412, 486-489`), ce que
/// `test/unit/audio/audio_ui_and_reel_moments_test.dart:22` exerce deja en
/// lisant `assets/data/audio.json` par `rootBundle`. Hypothese gardee : la CI
/// lance `flutter test` nu — `--no-test-assets` ferait echouer ce fichier.
///
/// (Ne pas citer `load_audio_data_test.dart` comme precedent : celui-la
/// SIMULE le canal `flutter/assets` et n atteint jamais le vrai bundle.)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le manifeste declare les 231 fichiers d entite, par categorie', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final json = manifest
        .listAssets()
        .where((a) => a.startsWith('assets/data/') && a.endsWith('.json'))
        .toList();

    int countUnder(String prefix, int depth) => json
        .where((a) => a.startsWith(prefix) && a.split('/').length == depth)
        .length;

    expect(countUnder('assets/data/cards/', 4), 9, reason: 'cartes neutres');
    expect(countUnder('assets/data/cards/', 5), 49, reason: 'cartes de lot');
    expect(countUnder('assets/data/relics/', 4), 28, reason: 'reliques');
    expect(countUnder('assets/data/events/', 4), 7, reason: 'evenements');
    expect(countUnder('assets/data/forge_upgrades/', 4), 16, reason: 'forge');
    expect(countUnder('assets/data/passives/', 4), 9, reason: 'passifs');
    expect(countUnder('assets/data/level_up_rewards/', 4), 9,
        reason: 'recompenses de niveau');
    expect(countUnder('assets/data/charges/', 4), 3, reason: 'charges');

    expect(
      json
          .where(
            (a) =>
                a.startsWith('assets/data/classes/') &&
                a.endsWith('/class.json'),
          )
          .length,
      3,
    );
    expect(
      json
          .where(
            (a) =>
                a.startsWith('assets/data/enemies/') &&
                a.endsWith('/enemy.json'),
          )
          .length,
      86,
    );
    expect(
      json
          .where(
            (a) =>
                a.startsWith('assets/data/locations/') &&
                a.endsWith('/location.json'),
          )
          .length,
      6,
    );
    // Les six signatures, rangees sous `classes/<classe>/skills/` (spec
    // P-43 E4, §3.2). Canari delibere, comme le compte de registry.cards
    // plus bas dans ce fichier : un futur dossier de contenu propre a une
    // classe, s il tombe a la meme profondeur, fera rougir ce compte. Mettre
    // le 6 a jour avec le nouveau total est la bonne reaction, pas retirer
    // l assertion.
    expect(countUnder('assets/data/classes/', 6), 6, reason: 'signatures');

    // Les cinq documents de configuration restent a plat.
    expect(json, contains('assets/data/audio.json'));
    expect(json, contains('assets/data/patch_notes.json'));
    expect(json, contains('assets/data/xp_curve.json'));
    expect(json, contains('assets/data/encounters.json'));
    expect(json, contains('assets/data/effect_icons.json'));
  });

  test('les images d entites sont declarees, pas seulement presentes', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();

    for (final id in ['paladin', 'berserker', 'mage']) {
      expect(assets, contains('assets/data/classes/$id/$id.png'));
      expect(assets, contains('assets/data/classes/$id/combat.png'));
      expect(assets, contains('assets/data/classes/$id/combat_shadow.png'));
    }
    for (final id in [
      'ame_errante',
      'ange_dechu',
      'araignee_venimeuse',
      'archer',
      'berserker_oublie',
      'bete_cage',
      'bourreau',
      'cavalier_mort',
      'cerbere',
      'cerbere_hurleuse',
      'cerbere_mordeuse',
      'cerbere_veilleuse',
      'chaman_orc',
      'chevalier_dechu',
      'chevalier_spectral',
      'chien_enfers',
      'coffre_mimique',
      'docteur_peste',
      'elementaire_feu',
      'elementaire_foudre',
      'elementaire_givre',
      'etoile_tombee',
      'cornu',
      'corbeau_charognard',
      'couvee',
      'cultiste',
      'crane_mordeur',
      'damne',
      'diablotin',
      'fossoyeur',
      'gargouille_animee',
      'demon_enchaine',
      'fondeur',
      'forcat',
      'gardien_gouffre',
      'geolier',
      'gobelin',
      'golem_argile',
      'golem_moine',
      'harpie',
      'heaume_vide',
      'hobgobelin_pillard',
      'juge_damnes',
      'kobold_eclaireur',
      'liche_mineure',
      'loup_ombres',
      'mage_oubliee',
      'main_rampante',
      'marchand_ames',
      'meduse_luisante',
      'mere_araignees',
      'murene_etoiles',
      'necromancien_novice',
      'noye',
      'oeil_errant',
      'ogre_bourrin',
      'orc',
      'paladin_oublie',
      'passeur',
      'pleureuse',
      'premier_heros',
      'rat',
      'rat_alpha',
      'roi_cotes',
      'roi_crane',
      'roi_epee',
      'roi_exhume',
      'roi_slimes',
      'ronce',
      'roue_yeux',
      'seigneur_cornu',
      'slime',
      'slime_braise',
      'slime_givre',
      'slime_orage',
      'sonneur_glas',
      'sorciere_marais',
      'squelette',
      'squelette_faucheuse',
      'stele_eveillee',
      'tentacule',
      'tentatrice',
      'tourmenteur',
      'voleur_cryptes',
      'zombie_enrage',
    ]) {
      expect(assets, contains('assets/data/enemies/$id/sprite.png'));
      expect(assets, contains('assets/data/enemies/$id/sprite_shadow.png'));
    }
    // Le sprite eveille de la Gargouille et son ombre (B10, B11).
    expect(
      assets,
      contains('assets/data/enemies/gargouille_animee/sprite_eveil.png'),
    );
    expect(
      assets,
      contains('assets/data/enemies/gargouille_animee/sprite_eveil_shadow.png'),
    );
    // Le Cultiste demasque et son ombre (biomes, vague 5, M93).
    for (final image in ['sprite_revele', 'sprite_revele_shadow']) {
      expect(assets, contains('assets/data/enemies/cultiste/$image.png'));
    }
    // Les images de phase du Demon : debout et dechaine (tier 5).
    for (final phase in ['sprite_debout', 'sprite_dechaine']) {
      expect(assets, contains('assets/data/enemies/demon_enchaine/$phase.png'));
      expect(
        assets,
        contains('assets/data/enemies/demon_enchaine/${phase}_shadow.png'),
      );
    }
    // Les images de phase de la Couvee, a quatre puis trois oeufs (C6).
    for (final phase in ['sprite_4', 'sprite_3']) {
      expect(assets, contains('assets/data/enemies/couvee/$phase.png'));
      expect(assets, contains('assets/data/enemies/couvee/${phase}_shadow.png'));
    }
    // La Bete en quatre corps, le Gardien et ses trois crans (biomes, vague 3).
    for (final sprite in [
      'bete_cage/sprite_debut',
      'bete_cage/sprite_moitie',
      'bete_cage/sprite_enorme',
      'gardien_gouffre/sprite_cran_1',
      'gardien_gouffre/sprite_cran_2',
      'gardien_gouffre/sprite_cran_3',
    ]) {
      expect(assets, contains('assets/data/enemies/$sprite.png'));
      expect(assets, contains('assets/data/enemies/${sprite}_shadow.png'));
    }
    // Le Reflet : un corps, une ombre et une tete par classe, et son
    // tourbillon (biomes, vague 5, V22).
    for (final heroClass in ['paladin', 'mage', 'berserker']) {
      for (final image in [
        'sprite_$heroClass',
        'sprite_${heroClass}_shadow',
        'head_$heroClass',
      ]) {
        expect(assets, contains('assets/data/enemies/reflet/$image.png'));
      }
    }
    expect(assets, contains('assets/data/enemies/reflet/vortex.png'));
    // Les tetes des boss, que la carte montre (A40).
    for (final id in [
      'berserker_oublie',
      'bete_cage',
      'cerbere',
      'fossoyeur',
      'gardien_gouffre',
      'hobgobelin_pillard',
      'juge_damnes',
      'mage_oubliee',
      'marchand_ames',
      'mere_araignees',
      'paladin_oublie',
      'passeur',
      'premier_heros',
      'roi_exhume',
      'roi_slimes',
      'seigneur_cornu',
      'sonneur_glas',
      'tentatrice',
    ]) {
      expect(assets, contains('assets/data/enemies/$id/head.png'));
    }
    // La cloche du Sonneur, et son corps sans elle (biomes, vague 2, C46).
    for (final part in ['sprite_swing', 'sprite_still']) {
      expect(assets, contains('assets/data/enemies/sonneur_glas/$part.png'));
    }
    // Les Contrats du Marchand d ames, la carte et ses deux feuilles (biomes,
    // vague 4, F28).
    for (final contract in ['force', 'mana', 'sang']) {
      for (final image in [
        'contrat_$contract',
        'feuille_${contract}_heros',
        'feuille_${contract}_porteur',
      ]) {
        expect(assets, contains('assets/data/enemies/marchand_ames/$image.png'));
      }
    }
    for (var tier = 1; tier <= 5; tier++) {
      expect(assets, contains('assets/data/tier_marks/tier_$tier.png'));
    }
    for (final id in [
      'forest',
      'graveyard',
      'dungeon',
      'hell',
      'abyss',
      'void',
    ]) {
      expect(assets, contains('assets/data/locations/$id/combat.png'));
    }
    // La planche de l oeil des Abysses (biomes, vague 5, M102).
    expect(assets, contains('assets/data/locations/abyss/combat_anim.png'));
    // Les calques du Vide et les scenes du boss final (biomes, vague 6, W6,
    // W32) : le registre refuse une piece ou une scene absente du manifeste.
    for (final folder in [
      'locations/void/pieces/',
      for (final id in [
        'berserker_oublie',
        'mage_oubliee',
        'paladin_oublie',
        'premier_heros',
      ])
        'enemies/$id/scenes/',
    ]) {
      expect(
        assets.where((a) => a.startsWith('assets/data/$folder')),
        hasLength(Directory('assets/data/$folder').listSync().length),
        reason: folder,
      );
    }
  });

  test('le registre se charge entierement depuis le vrai bundle', () async {
    final registry = await loadGameDataRegistry(rootBundle);

    // Canari delibere, comme countUnder('assets/data/classes/', 6) plus
    // haut dans ce fichier : ce total augmentera avec les cartes de P-42.
    // Le mettre a jour est la bonne reaction, pas retirer l assertion.
    expect(registry.cards, hasLength(58)); // 9 neutres + 49 de lot ; les signatures n en sont plus
    expect(registry.relics, hasLength(28));
    expect(registry.events, hasLength(7));
    expect(registry.forgeUpgrades, hasLength(16));
    expect(
      registry.forgeUpgrades.where((u) => u.maxLevel == 1).map((u) => u.id),
      ['cheap', 'eco', 'enduring', 'quick', 'transfusion'],
    );
    expect(registry.passives, hasLength(9));
    expect(registry.heroes, hasLength(3));
    expect(registry.enemies, hasLength(86));

    // Les valeurs du proprietaire (spec P-43 E4, §1.2) et D28 :
    // `magic_missile` est une competence.
    expect(registry.signatures, hasLength(6));
    expect(
      {
        for (final s in registry.signatures)
          s.id: (s.heroClass, s.cost, s.cooldown, s.type),
      },
      {
        'smite': ('paladin', 1, 2, CardType.attack),
        'holy_shield': ('paladin', 1, 2, CardType.skill),
        'reckless_strike': ('berserker', 2, 2, CardType.attack),
        'rage_form': ('berserker', 1, 2, CardType.skill),
        'magic_missile': ('mage', 1, 2, CardType.skill),
        'mana_surge': ('mage', 0, 2, CardType.skill),
      },
    );

    // Le tri par id est la seule regle qui donne le meme resultat depuis le
    // bundle et depuis le disque : `listAssets()` n offre aucune garantie
    // d ordre.
    final ids = registry.relics.map((r) => r.id).toList();
    expect(ids, orderedEquals(List<String>.of(ids)..sort()));
  });

  test('chaque boss livre nomme un lieu qui existe, chaque lieu livre a un '
      'boss', () async {
    final registry = await loadGameDataRegistry(rootBundle);

    expect(registry.locations.locations, isNotEmpty);
    expect(
      {for (final enemy in registry.enemies) ?enemy.boss},
      {for (final location in registry.locations.locations) location.id},
    );
  });

  // Biomes, vague 7, H3 : un heritier ne dessine que ce qui montre son heros.
  test('chaque heritier livre a sa saisie et sa transformation, et emprunte le '
      'reste', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final byId = {for (final enemy in registry.enemies) enemy.id: enemy};
    final heirs = registry.enemies.where((enemy) => enemy.heirOf != null);

    expect(heirs, isNotEmpty);
    for (final heir in heirs) {
      final scenes = heir.scenes!;
      final lender = byId[scenes.from]!.scenes!;
      for (final moment in SceneMoment.values) {
        final own =
            moment == SceneMoment.seize || moment == SceneMoment.transform;
        expect(
          {for (final clip in scenes[moment]!.clips) clip.path},
          own
              ? everyElement(startsWith('${EnemyScenes.folderOf(heir.id)}/'))
              : {for (final clip in lender[moment]!.clips) clip.path},
          reason: '${heir.id}, ${moment.key}',
        );
      }
    }
  });

  // 🔒 A10 : chaque ennemi tirable vit dans un biome au moins, un lieu fait.
  test('chaque ennemi tirable livre a un biome, ni boss ni invoque n en a',
      () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final made = {for (final location in registry.locations.locations) location.id};

    for (final enemy in registry.enemies) {
      if (enemy.boss != null || enemy.summonedOnly) {
        expect(enemy.locations, isEmpty, reason: enemy.id);
      } else {
        expect(enemy.locations, isNotEmpty, reason: enemy.id);
        expect(made, containsAll(enemy.locations), reason: enemy.id);
      }
    }
  });

  test('l ennemi ne du gabarit de l editeur passe le controle du registre',
      () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
    final born = EnemyData.fromJson(
      EntityDraft(
        descriptor: descriptor,
        id: 'troll',
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: descriptor.template,
      ).compose(),
    );

    expect(
      enemyLocationFaults(
        enemies: [born],
        locations: registry.locations,
      ),
      isEmpty,
    );
  });

  // K4 : l echelle des tiers, lue sur le contenu livre.
  test('les regles des rencontres se chargent, et les tiers livres se suivent '
      'depuis le premier', () async {
    final registry = await loadGameDataRegistry(rootBundle);

    expect(registry.encounterRules, isNotNull);
    final tiers = {
      for (final enemy in registry.enemies)
        if (EncounterSystem.isDrawable(enemy)) enemy.tier,
    };
    expect(tiers, {for (var tier = 1; tier <= tiers.length; tier++) tier});
  });
}
