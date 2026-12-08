import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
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

  test('le manifeste declare les 162 fichiers d entite, par categorie', () async {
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
      23,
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
      'araignee_venimeuse',
      'chevalier_dechu',
      'corbeau_charognard',
      'gargouille_animee',
      'gobelin',
      'golem_argile',
      'harpie',
      'kobold_eclaireur',
      'loup_ombres',
      'necromancien_novice',
      'ogre_bourrin',
      'orc',
      'rat',
      'rat_alpha',
      'slime',
      'slime_braise',
      'slime_givre',
      'slime_orage',
      'sorciere_marais',
      'squelette',
      'squelette_faucheuse',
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
    for (var tier = 1; tier <= 5; tier++) {
      expect(assets, contains('assets/data/tier_marks/tier_$tier.png'));
    }
    expect(assets, contains('assets/data/locations/forest/combat.png'));
  });

  test('les invocations du vrai registre : l alpha invoque le Rat livre, deux '
      'au plus, le Necromancien le Squelette livre, un au plus ; un id '
      'inconnu et un invoque qui invoque leves ensemble', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final alpha = registry.enemies.firstWhere((e) => e.id == 'rat_alpha');
    expect(alpha.summon!.enemy.id, 'rat');
    expect(alpha.summon!.max, 2);
    final necro =
        registry.enemies.firstWhere((e) => e.id == 'necromancien_novice');
    expect(necro.summon!.enemy.id, 'squelette');
    expect(necro.summon!.max, 1);

    EnemyData summoner(String id, String enemyId, int max) =>
        EnemyData.fromJson({
          'id': id,
          'name_fr': id,
          'name_en': id,
          'maxHp': 8,
          'baseDamage': 3,
          'spritePath': '$id.png',
          'shadowPath': '${id}_shadow.png',
          'intents': [
            {
              'effects': [
                {
                  'type': 'summon',
                  'value': 1,
                  'enemyId': enemyId,
                  'max': max,
                  'target': 'self',
                },
              ],
            },
          ],
        });
    final result = resolveSummons([
      for (final e in registry.enemies)
        if (e.id == 'rat') summoner('rat', 'slime', 1) else e,
      summoner('perdu', 'inconnu', 1),
    ]);

    expect(result.faults, hasLength(2));
    expect(result.faults, contains(contains('`inconnu`')));
    expect(
      result.faults,
      contains('`rat`, invoqué par `rat_alpha`, invoque à son tour'),
    );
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
    expect(registry.enemies, hasLength(23));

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

  // La table d XP de la vague 7, valeur par valeur (spec P-05 vague 7, A27).
  test('la courbe d XP livree est celle de A27, prolongee sur la recompense',
      () async {
    final registry = await loadGameDataRegistry(rootBundle);

    expect(registry.xpCurve, isNotNull);
    expect(registry.xpCurve!.xpPerLevelByAct, [
      115, 250, 500, 725, 1140, 1295, 1520, 1745, //
      1970, 2195, 2425, 2650, 2875, 3100, 3325,
    ]);
    expect(registry.xpCurve!.thresholdFor(16), 3551);
  });

  test('les regles des rencontres se chargent, un acte d ouverture par tier '
      'livre', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final rules = registry.encounterRules;

    expect(rules, isNotNull);
    expect(rules!.rewardAt(1), 28);
    expect(
      {for (final enemy in registry.enemies) enemy.tier},
      everyElement(isIn([for (var t = 1; t <= rules.tierOpeningActs.length + 1; t++) t])),
    );
  });

  // Les trois charges, valeur par valeur (spec P-53, D84 a D86, A18).
  test('le registre reel charge les trois charges aux valeurs de D84 a D86',
      () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final charges = registry.charges;

    expect(charges.ids, {'freeze', 'burn', 'shock'});

    final freeze = charges['freeze']!;
    expect(
      [
        freeze.threshold,
        freeze.bossThreshold,
        freeze.heroThreshold,
        freeze.thresholdGrowth,
        freeze.overcharge,
        freeze.decay,
      ],
      [3, 6, 5, 1, false, 1],
    );
    expect(freeze.rupture.kind, RuptureKind.skipAction);
    expect(freeze.heroRupture!.kind, RuptureKind.weakenDealt);
    expect(freeze.heroRupture!.percent, 50);

    final burn = charges['burn']!;
    expect(
      [burn.threshold, burn.thresholdGrowth, burn.overcharge, burn.decay],
      [3, 0, true, 0],
    );
    expect(burn.rupture.kind, RuptureKind.explode);
    expect(
      [
        burn.rupture.damagePerPoint,
        burn.rupture.explosionDamage,
        burn.rupture.chargePerNeighbour,
      ],
      [4, 12, 1],
    );
    expect(burn.belowThresholdPercent, 50);

    final shock = charges['shock']!;
    expect(
      [shock.threshold, shock.thresholdGrowth, shock.overcharge, shock.decay],
      [3, 0, true, 1],
    );
    expect(shock.rupture.kind, RuptureKind.amplifyHits);
    expect(shock.rupture.bonusPerPoint, 2);
    expect(shock.belowThresholdPercent, 50);
  });

  test('le registre reel charge les dix-huit sortes d effect_icons.json',
      () async {
    final registry = await loadGameDataRegistry(rootBundle);

    expect(registry.effectIcons.kinds, hasLength(18));
  });
}
