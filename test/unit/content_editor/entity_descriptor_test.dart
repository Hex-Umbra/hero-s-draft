import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/forge_upgrade_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/signature_evolution_data.dart';
import 'package:roguelike_card_game/models/data/stat_rule.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';

void main() {
  test('la table couvre toutes les valeurs de EntityCategory', () {
    // Ce que cette assertion prouve, exactement : la table est complete au
    // regard de l'enumeration. Les deux symboles vivent dans le **meme**
    // fichier, a cent lignes l'un de l'autre ; elle ne dit donc rien de
    // `loadGameDataRegistry`, dont c'est le test suivant qui s'occupe.
    expect(kEntityDescriptors.keys.toSet(), EntityCategory.values.toSet());
    expect(EntityCategory.values, hasLength(11));
  });

  test('aucune source de chargement n a ete ajoutee sans descripteur', () {
    // Le fil de detente que la §9 de la spec promettait, et qui n'existait
    // pas : rien, dans le code, ne relie les descripteurs aux sources du
    // chargeur. Faute d'API commune, on compte les declarations dans le
    // texte du fichier. Instrument grossier, mais honnete.
    //
    // **Si ce test rougit apres l'ajout d'une `EntitySource` :** ajouter la
    // categorie a `EntityCategory`, son descripteur a `kEntityDescriptors`,
    // puis relever le compte ci-dessous. Treize sources pour onze categories :
    // celle des lieux n'a pas de descripteur, l'editeur ne cree pas un lieu,
    // dont le decor et les boss ne tiennent pas dans un fichier (biomes, L1) ;
    // celle des scenes d'un ennemi non plus, que l'outil de dessin ecrit avec
    // leurs images (biomes, vague 6, W32) ;
    // la carte en a deux (`cardSources`, spec P-42 T1 / P-44 lot 1, A2), la
    // neutre et celle d'un lot, et chacune a son descripteur, `card` et
    // `lotCard`. La signature de classe a sa propre source et son
    // propre descripteur (spec P-43 E4, §8). Les recompenses de niveau ont
    // recu le leur au lot D (spec §9.2) ; les charges elementaires, le leur
    // (spec P-53, §3.3).
    final declared = 'EntitySource('
        .allMatches(File('lib/services/game_data_service.dart').readAsStringSync());
    expect(declared, hasLength(EntityCategory.values.length + 2));
  });

  test('chaque descripteur est indexe sous sa propre categorie', () {
    kEntityDescriptors.forEach((key, descriptor) {
      expect(descriptor.category, key);
    });
  });

  test('le descripteur de classe borne statRules au vocabulaire du moteur', () {
    final classe = kEntityDescriptors[EntityCategory.heroClass]!;

    // Les trois cles imbriquees, et leurs valeurs lues sur `StatRule` : un
    // vocabulaire recopie ici divergerait du parseur au premier ajout.
    expect(classe.enumKeys['statRules[].stat'], StatRule.statNames);
    expect(classe.enumKeys['statRules[].mode'], StatRule.modeNames);
    expect(classe.enumKeys['statRules[].to'], StatRule.targetNames);

    // Le gabarit porte la cle, vide : une regle toute faite ferait naitre
    // toute classe creee en convertisseuse d'armure.
    expect(classe.decodeTemplate()['statRules'], isEmpty);
  });

  group('pathOf', () {
    test('chaque categorie range son fichier dans le repertoire qui la porte',
        () {
      final cas = <(String, EntityCategory, String, String?, String)>[
        (
          'une carte neutre va dans cards/',
          EntityCategory.card,
          'coup_bas',
          null,
          'assets/data/cards/coup_bas.json',
        ),
        (
          'une signature va dans skills de sa classe',
          EntityCategory.signature,
          'smite',
          'paladin',
          'assets/data/classes/paladin/skills/smite.json',
        ),
        (
          'une carte de lot va dans cards/<passif>/',
          EntityCategory.lotCard,
          'kindle',
          'mana_flux',
          'assets/data/cards/mana_flux/kindle.json',
        ),
        (
          'une relique va dans relics/',
          EntityCategory.relic,
          'talisman',
          null,
          'assets/data/relics/talisman.json',
        ),
        (
          'une classe est un dossier portant class.json',
          EntityCategory.heroClass,
          'barde',
          null,
          'assets/data/classes/barde/class.json',
        ),
        (
          'un ennemi est un dossier portant enemy.json',
          EntityCategory.enemy,
          'troll',
          null,
          'assets/data/enemies/troll/enemy.json',
        ),
        (
          'une recompense de niveau va dans level_up_rewards/',
          EntityCategory.levelUpReward,
          'affinity',
          null,
          'assets/data/level_up_rewards/affinity.json',
        ),
      ];
      for (final (nom, category, id, owner, attendu) in cas) {
        expect(
          kEntityDescriptors[category]!.pathOf(id, owner: owner),
          attendu,
          reason: nom,
        );
      }
    });
  });

  test('les cles enumerees viennent des enumerations reelles', () {
    // Le point de la decision E3 : si `CardRarity` gagne une valeur, le
    // descripteur la connait sans qu'on l'ait recopiee.
    expect(
      kEntityDescriptors[EntityCategory.card]!.enumKeys['rarity'],
      CardRarity.values.map((e) => e.name).toList(),
    );
  });

  test('la carte interdit les champs que le repertoire impose', () {
    expect(
      kEntityDescriptors[EntityCategory.card]!.forbiddenKeys,
      {'heroClass', 'category', 'passive'},
    );
  });

  test('la signature exige cost, cooldown et type, et refuse heroClass, '
      'rarity, isExhaust et category', () {
    final signature = kEntityDescriptors[EntityCategory.signature]!;
    expect(signature.requiredKeys, {'cost', 'cooldown', 'type', 'evolutions'});
    expect(
      signature.forbiddenKeys,
      {'heroClass', 'rarity', 'isExhaust', 'category'},
    );
  });

  test('la signature connait ses evolutions : tier, target et deltas[].type '
      'lus sur le modele', () {
    final enums = kEntityDescriptors[EntityCategory.signature]!.enumKeys;
    expect(
      enums['evolutions[].tier'],
      EvolutionTier.values.map((e) => e.name).toList(),
    );
    expect(enums['evolutions[].target'], SignatureEvolutionData.targetNames);
    expect(
      enums['evolutions[].deltas[].type'],
      SignatureEvolutionData.deltaTypeNames,
    );
  });

  test('evolutions[].icon et evolutions[].color sont des cles de vocabulaire, '
      'comme celles d une rune', () {
    expect(
      kEntityDescriptors[EntityCategory.signature]!.vocabularyKeys,
      containsAll(['evolutions[].icon', 'evolutions[].color']),
    );
  });

  test('le type d une signature exclut status', () {
    expect(
      kEntityDescriptors[EntityCategory.signature]!.enumKeys['type'],
      ['attack', 'skill', 'power'],
    );
  });

  test('les gabarits sont du JSON valide et ne portent aucun champ interdit',
      () {
    for (final descriptor in kEntityDescriptors.values) {
      final decoded = descriptor.decodeTemplate();
      for (final forbidden in descriptor.forbiddenKeys) {
        expect(
          decoded.containsKey(forbidden),
          isFalse,
          reason: '${descriptor.label} : gabarit portant "$forbidden"',
        );
      }
    }
  });

  test('la signature a pour proprietaire une classe, la carte de lot un '
      'passif, aucune autre', () {
    final owned = {
      for (final d in kEntityDescriptors.values)
        if (d.ownerKind != null) d.category: d.ownerKind,
    };
    expect(owned, {
      EntityCategory.signature: EntityOwnerKind.heroClass,
      EntityCategory.lotCard: EntityOwnerKind.passive,
    });
  });

  test('carte et carte de lot lisent scaleWith.source sur ScaleSource, et '
      'refusent passive', () {
    for (final category in [EntityCategory.card, EntityCategory.lotCard]) {
      final descriptor = kEntityDescriptors[category]!;
      expect(
        descriptor.enumKeys['effects[].scaleWith.source'],
        ScaleSource.values.map((e) => e.name).toList(),
        reason: descriptor.label,
      );
      expect(descriptor.forbiddenKeys, contains('passive'),
          reason: descriptor.label);
      expect(descriptor.requiredKeys, {'type'}, reason: descriptor.label);
      expect(descriptor.alternativeKeys, {'cost': 'costs'},
          reason: descriptor.label);
    }
  });

  test('seules la classe et l ennemi portent des emplacements image', () {
    final withImage = kEntityDescriptors.values
        .where((d) => d.imageKeys.isNotEmpty)
        .map((d) => d.category)
        .toSet();
    expect(withImage, {EntityCategory.heroClass, EntityCategory.enemy});
    for (final category in withImage) {
      expect(kEntityDescriptors[category]!.folderFile, isNotNull);
    }
  });

  test('la classe : classCard, combatSprite et combatShadow obligatoires, '
      'portraitSprite et iconPath optionnels', () {
    final hero = kEntityDescriptors[EntityCategory.heroClass]!;
    expect(hero.imagePathOf('gambler', 'classCard'),
        'assets/data/classes/gambler/gambler.png');
    expect(hero.imagePathOf('gambler', 'combatSprite'),
        'assets/data/classes/gambler/combat.png');
    expect(hero.imagePathOf('gambler', 'combatShadow'),
        'assets/data/classes/gambler/combat_shadow.png');
    expect(hero.isComputedImage('combatSprite'), isTrue);
    expect(hero.isComputedImage('combatShadow'), isTrue);
    expect(hero.imagePathOf('gambler', 'iconPath'),
        'assets/data/classes/gambler/icon.png');
    expect(hero.isComputedImage('classCard'), isTrue);
    expect(hero.isComputedImage('iconPath'), isFalse);
    expect(hero.imagePathOf('gambler', 'portraitSprite'),
        'assets/data/classes/gambler/portrait.png');
    expect(hero.isComputedImage('portraitSprite'), isFalse);
  });

  test('le sprite d un ennemi garde un nom constant', () {
    final enemy = kEntityDescriptors[EntityCategory.enemy]!;
    expect(enemy.imagePathOf('gobelin', 'spritePath'),
        'assets/data/enemies/gobelin/sprite.png');
    expect(enemy.imagePathOf('gobelin', 'shadowPath'),
        'assets/data/enemies/gobelin/sprite_shadow.png');
    expect(enemy.isComputedImage('shadowPath'), isTrue);
    expect(enemy.imagePathOf('gobelin', 'sfx'), isNull,
        reason: 'un son n est pas une image');
  });

  test('la tete d un boss est un emplacement image optionnel, head.png', () {
    final enemy = kEntityDescriptors[EntityCategory.enemy]!;
    expect(enemy.imagePathOf('mere', 'headPath'),
        'assets/data/enemies/mere/head.png');
    expect(enemy.isComputedImage('headPath'), isFalse,
        reason: 'exigee sur un boss seulement : l ecrivain ne la calcule pas');
    expect(enemy.assetKeys['headPath']?.isRequired, isFalse);
  });

  test('l allure par classe remplace les images de la racine', () {
    final enemy = kEntityDescriptors[EntityCategory.enemy]!;
    for (final key in const ['spritePath', 'shadowPath']) {
      expect(enemy.isComputedImage(key, const {'byHeroClass': {}}), isFalse,
          reason: key);
    }
    expect(enemy.assetKeys['headPath']?.replacedBy, 'byHeroClass');
    expect(enemy.imagePathOf('miroir', 'vortexPath'),
        'assets/data/enemies/miroir/vortex.png');
    expect(enemy.isComputedImage('vortexPath'), isFalse);
  });

  // `mastery` est lu par `startNewRun` : c'est la Maitrise de depart de la
  // classe. Absent du gabarit, il etait invisible dans l editeur et
  // valait 0 pour les trois classes sans que personne l ait decide.
  test('le gabarit de classe expose toutes les stats que le modele lit', () {
    final template =
        kEntityDescriptors[EntityCategory.heroClass]!.decodeTemplate();
    for (final key in const [
      'maxHp',
      'maxMana',
      'luck',
      'mastery',
      'critChance',
      'mightTargets',
      'displayOrder',
      'themeColor',
    ]) {
      expect(template.containsKey(key), isTrue, reason: 'clé absente : $key');
    }
  });

  // **Gabarit superset-du-modele, pour les neuf categories.**
  //
  // En creation, le formulaire est infere du gabarit : un champ par cle du
  // gabarit, plus les `assetKeys` et les `referenceKeys` qu'il ne porte pas
  // (spec §4.2). Une cle que le modele lit sans figurer a aucune de ces
  // places n'a pas de champ : seule la vue JSON brute l'atteint, a condition
  // de la connaitre — c'est ainsi que `sfx`, `isExhaust`, `spritePath`,
  // `requiresExhaust` et `eligibleCardTypes` avaient disparu de la creation.
  //
  // **Ce que cette table ne fait pas.** Elle est tenue a la main : elle
  // rougit si un gabarit **perd** une cle ou en gagne une qui n'est pas
  // declaree ici, mais elle ne voit pas un `fromJson` qui se met a lire une
  // cle nouvelle. La spec §7.2 voulait lire le source du modele au motif
  // regulier `json['...']` ; ce mecanisme-la se tait des qu'un modele change
  // de forme, ce qui est un silence pire qu'une table honnete. Le prix a
  // payer est donc explicite : **en ajoutant une cle a un `fromJson` de
  // `lib/models/data/`, ajoutez-la ici et au gabarit.**
  //
  // Ne figurent pas au gabarit, et c'est la §5.3 de la spec :
  // - `id`, saisi dans le triangle d'identite ;
  // - `sfx`, ressource son de la carte, de la signature, de la relique et de
  //   l'ennemi : le formulaire le rend en liste de sons (`assetKeys`), jamais
  //   en texte ;
  // - `spritePath` d'une carte : lu par `CardData`, reserve aux illustrations
  //   a venir, sans lecteur a l'ecran. Exclusion nommee, test ci-dessous ;
  // - `classCard`, `combatSprite`, `combatShadow` / `spritePath` d'une classe
  //   et d'un ennemi, calcules par
  //   `EntityWriter` a partir de l'identifiant ;
  // - `iconPath`, derive de l'identifiant par `ClassRecipe` ;
  // - `skills`, alimente signature par signature par `_registerSignature` ;
  // - `heroClass`, `category` et `passive`, imposes par le repertoire ;
  // - `classes` d'un passif, qui est une `referenceListKeys` : absente, elle
  //   ouvre le passif a toutes les classes (spec P-49, §3.2). L'assertion
  //   qui suit la table le verifie ;
  // - `excludesRunes` d'une rune, `referenceListKeys` elle aussi : absente,
  //   elle vaut « aucune » (spec P-43 E1, §6) ;
  // - `requires`, `fallbackDescription` et `shortDescription` d'une
  //   recompense de niveau : `requires` et les deux paires de prose sont des
  //   cles optionnelles du modele, ecartees du gabarit a dessein pour qu'une
  //   creation ne parte pas avec une exigence ou une prose que personne n'a
  //   demandee ; atteintes par la vue JSON brute.
  test('chaque gabarit porte exactement les cles attendues', () {
    const expected = <EntityCategory, Set<String>>{
      EntityCategory.card: {
        'cost',
        'type',
        'rarity',
        'target',
        'animation',
        'isExhaust',
        'effects',
      },
      // Le gabarit de la carte de lot est celui de la carte neutre.
      EntityCategory.lotCard: {
        'cost',
        'type',
        'rarity',
        'target',
        'animation',
        'isExhaust',
        'effects',
      },
      EntityCategory.signature: {
        'cost',
        'cooldown',
        'type',
        'target',
        'animation',
        'effects',
        'evolutions',
      },
      EntityCategory.relic: {
        'trigger',
        'effectType',
        'value',
        'rarity',
        'emoji',
      },
      EntityCategory.passive: {
        'classes',
        'feeds',
        'trigger',
        'effectType',
        'value',
        'duration',
        'threshold',
        'draw',
        'displayOrder',
        'icon',
        'mastery',
      },
      // Un evenement n'a qu'une cle de mecanique : le texte de ses choix est
      // imbrique dans `choices`, et le gabarit en montre un exemplaire complet.
      EntityCategory.event: {'choices'},
      EntityCategory.forgeUpgrade: {
        'icon',
        'color',
        'minFusionRank',
        'eligibleCardTypes',
        'eligibleTargets',
        'eligibleEffects',
        'excludesEffects',
        'requiresExhaust',
        'requiresMinCost',
        'maxLevel',
        'binary',
        'deltas',
        'weight',
        'emoji',
      },
      EntityCategory.levelUpReward: {
        'effect',
        'stat',
        'pool',
        'displayOrder',
        'values',
      },
      EntityCategory.charge: {
        'threshold',
        'thresholdGrowth',
        'overcharge',
        'decay',
        'breaksOn',
        'belowThresholdPercent',
        'rupture',
      },
      EntityCategory.heroClass: {
        'maxHp',
        'maxMana',
        'luck',
        'mastery',
        'critChance',
        'mightTargets',
        'statRules',
        'displayOrder',
        'themeColor',
      },
      EntityCategory.enemy: {
        'maxHp',
        'baseDamage',
        'tier',
        'locations',
        'critChance',
        'intents',
      },
    };

    expect(
      expected.keys.toSet(),
      EntityCategory.values.toSet(),
      reason: 'la table doit couvrir les onze categories',
    );

    expected.forEach((category, keys) {
      expect(
        kEntityDescriptors[category]!.decodeTemplate().keys.toSet(),
        keys,
        reason: '${kEntityDescriptors[category]!.label} : gabarit divergent',
      );
    });
  });

  test('les intentions d un ennemi s offrent au gabarit sans etre exigees : '
      'un os n en ecrit pas', () {
    final enemy = kEntityDescriptors[EntityCategory.enemy]!;
    expect(enemy.requiredKeys, isNot(contains('intents')));
    expect(enemy.decodeTemplate().keys, contains('intents'));
  });

  test('classes, feeds et icon sont exiges, et au gabarit', () {
    final descriptor = kEntityDescriptors[EntityCategory.passive]!;
    expect(descriptor.requiredKeys, containsAll(['classes', 'feeds', 'icon']));
    expect(descriptor.decodeTemplate().keys,
        containsAll(['classes', 'feeds', 'icon']));
    expect(descriptor.referenceListKeys, {'classes': EntityCategory.heroClass});
  });

  test('le gabarit du passif porte l icone et les unites de sa Maitrise', () {
    final template =
        kEntityDescriptors[EntityCategory.passive]!.decodeTemplate();
    expect(template['icon'], 'autorenew_rounded');
    final mastery = template['mastery'] as Map<String, dynamic>;
    expect(mastery['unit_fr'], 'Armure');
    expect(mastery['unit_en'], 'Block');
    expect(
      () => PassiveData.fromJson({
        ...template,
        'id': 'garde',
        'name_fr': 'x',
        'name_en': 'x',
        'description_fr': 'x',
        'description_en': 'x',
      }),
      returnsNormally,
    );
  });

  test('mastery.field propose les parametres que le modele accepte', () {
    final descriptor = kEntityDescriptors[EntityCategory.passive]!;
    expect(descriptor.enumKeys['mastery.field'], PassiveMastery.fields);
  });

  test('sfx est une ressource son des quatre categories qui le lisent', () {
    for (final category in const [
      EntityCategory.card,
      EntityCategory.signature,
      EntityCategory.relic,
      EntityCategory.enemy,
    ]) {
      final descriptor = kEntityDescriptors[category]!;
      expect(descriptor.assetKeys['sfx']?.kind, AssetKind.sound,
          reason: descriptor.label);
      expect(descriptor.decodeTemplate().containsKey('sfx'), isFalse,
          reason: descriptor.label);
    }
  });

  // Exclusion nommee (spec §3.4) : le modele lit la cle, le gabarit ne
  // l'ecrit pas. Si `CardData` cesse de la lire, retirer ce test ; si un ecran
  // affiche un jour l'illustration, la cle revient au gabarit avec son champ.
  test('spritePath de carte : lu par le modele, absent du gabarit', () {
    final card = kEntityDescriptors[EntityCategory.card]!;
    expect(card.decodeTemplate().containsKey('spritePath'), isFalse);
    expect(card.assetKeys.containsKey('spritePath'), isFalse);

    final read = CardData.fromJson({
      'id': 'x',
      'cost': 1,
      'type': 'attack',
      'spritePath': 'assets/illustration.png',
    });
    expect(read.spritePath, 'assets/illustration.png');
  });

  test('les vocabulaires fermes cote moteur sont declares', () {
    expect(kEntityDescriptors[EntityCategory.card]!.vocabularyKeys,
        {'animation', 'effects[].type', 'effects[].statusId'});
    expect(kEntityDescriptors[EntityCategory.signature]!.vocabularyKeys, {
      ...kEntityDescriptors[EntityCategory.card]!.vocabularyKeys,
      'evolutions[].icon',
      'evolutions[].color',
    });
    expect(kEntityDescriptors[EntityCategory.lotCard]!.vocabularyKeys,
        kEntityDescriptors[EntityCategory.card]!.vocabularyKeys);
    expect(kEntityDescriptors[EntityCategory.relic]!.vocabularyKeys,
        {'effectType'});
    expect(kEntityDescriptors[EntityCategory.passive]!.vocabularyKeys,
        {'effectType', 'icon'});
    expect(kEntityDescriptors[EntityCategory.event]!.vocabularyKeys,
        {'choices[].actions[].type'});
  });

  test('les types, cibles et statuts d un effet d intention sont des '
      'enumerations imbriquees', () {
    final enumKeys = kEntityDescriptors[EntityCategory.enemy]!.enumKeys;
    expect(enumKeys['intents[].effects[].type'], [
      'damage',
      'armor',
      'apply_status',
      'lifesteal',
      'steal_gold',
      'bury',
      'break_armor',
      'summon',
      'heal',
      'wind_up',
      'countdown',
      'devour',
      'burst_sack',
      'reflect',
      'steal_card',
      'betray',
    ]);
    expect(enumKeys['intents[].effects[].target'], ['hero', 'self', 'ally', 'allies']);
    expect(enumKeys['intents[].effects[].statusId'], [
      'might',
      'poison',
      'weakness',
      'vulnerable',
      'freeze',
      'burn',
      'shock',
      'mark',
    ]);
    expect(enumKeys['intents[].when'], ['can_summon', 'has_target']);
    expect(enumKeys.containsKey('intents[].type'), isFalse);
  });

  test('select.rule est enumere sous la racine et sous phases[]', () {
    final enumKeys = kEntityDescriptors[EntityCategory.enemy]!.enumKeys;
    expect(enumKeys['intents[].effects[].select.rule'],
        ['most_wounded', 'strongest']);
    expect(enumKeys['phases[].intents[].effects[].select.rule'],
        enumKeys['intents[].effects[].select.rule']);
  });

  test('les cles enumerees des intentions valent sous phases[]', () {
    final enumKeys = kEntityDescriptors[EntityCategory.enemy]!.enumKeys;
    for (final suffix in const [
      'effects[].type',
      'effects[].target',
      'effects[].statusId',
      'when',
      'skipUnless',
      'needs',
      'forbids',
      'innocent.statusId',
    ]) {
      expect(enumKeys['phases[].intents[].$suffix'],
          enumKeys['intents[].$suffix'],
          reason: suffix);
      expect(enumKeys['phases[].intents[].$suffix'], isNotEmpty,
          reason: suffix);
    }
    expect(enumKeys.containsKey('phases[].intents[].type'), isFalse);
  });

  test('les cles d un boss : le saut d un pas, le besoin d un coup, les phases '
      'soeurs et l ouverture, qui ne se tire ni ne se saute', () {
    final enumKeys = kEntityDescriptors[EntityCategory.enemy]!.enumKeys;
    expect(enumKeys['intents[].skipUnless'], ['can_summon', 'has_others']);
    expect(enumKeys['intents[].needs'], ['armor']);
    expect(enumKeys['intents[].forbids'], ['attack', 'skill']);
    expect(enumKeys['intents[].innocent.statusId'],
        ['poison', 'weakness', 'vulnerable']);
    expect(enumKeys['phases[].when'], ['has_minion', 'no_minion']);
    for (final key in const ['facing', 'phases[].facing']) {
      expect(enumKeys[key], ['left', 'right', 'front'], reason: key);
    }
    expect(enumKeys['pieces[].layer'], ['behind', 'front']);
    expect(enumKeys['pieces[].when'], ['sheltered', 'exposed']);
    for (final suffix in const [
      'effects[].type',
      'effects[].target',
      'effects[].statusId',
      'effects[].select.rule',
      'needs',
      'forbids',
      'innocent.statusId',
    ]) {
      expect(enumKeys['phases[].opening[].$suffix'],
          enumKeys['intents[].$suffix'],
          reason: suffix);
      expect(enumKeys['phases[].opening[].$suffix'], isNotEmpty,
          reason: suffix);
    }
    for (final suffix in const ['when', 'skipUnless']) {
      expect(enumKeys.containsKey('phases[].opening[].$suffix'), isFalse,
          reason: suffix);
    }
  });

  test('les types, cibles et statuts d un trait et de sa riposte sont des '
      'enumerations imbriquees', () {
    final enumKeys = kEntityDescriptors[EntityCategory.enemy]!.enumKeys;
    expect(enumKeys['traits[].type'], [
      'dodge',
      'riposte',
      'pack',
      'unearth',
      'toll',
      'sack',
      'contracts',
      'mirror',
      'theft',
      'seduction',
      'crossing',
      'guarded',
      'rewind',
    ]);
    // La rive d une traversee : un coup vers le heros, et ce qui le suit.
    for (final key in const ['type', 'target', 'statusId']) {
      final admitted = enumKeys['traits[].landing.effects[].$key']!;
      expect(admitted, isNotEmpty, reason: key);
      expect(enumKeys['intents[].effects[].$key'], containsAll(admitted),
          reason: key);
    }
    expect(enumKeys['traits[].landing.effects[].type'],
        isNot(anyElement(isIn(const ['summon', 'heal', 'wind_up']))));
    expect(enumKeys['traits[].list[].hero.type'], ['might', 'mana', 'heal']);
    expect(enumKeys['traits[].list[].bearer.type'], ['might', 'hits', 'heal']);
    expect(enumKeys['traits[].effects[].type'], ['apply_status', 'damage']);
    expect(enumKeys['traits[].effects[].target'], ['hero']);
    expect(enumKeys['traits[].effects[].statusId'],
        ['poison', 'weakness', 'vulnerable', 'freeze', 'burn', 'shock']);
  });

  // `forge_slot_row.dart` lit `color` et `icon` par leur nom (`amberAccent`,
  // `flash_on_rounded`) et retombe en silence sur du gris et
  // `Icons.help_outline` : ce sont des vocabulaires du moteur, pas un hex.
  // Les types d'effet qu'une rune nomme ne sont connus que du registre de
  // strategies : des motifs d'elements (spec P-43 E1, A13).
  test('la couleur, l icone et les types d effet d une amelioration de forge '
      'sont des noms du moteur', () {
    final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
    expect(forge.vocabularyKeys, {
      'color',
      'icon',
      'eligibleEffects[]',
      'excludesEffects[]',
      'deltas[].effect',
      'deltas[].statusId',
    });
    expect(forge.hexColorKeys, isEmpty);
  });

  test('le type d un delta est lu sur le parseur (ADR-100 D1)', () {
    expect(
      kEntityDescriptors[EntityCategory.forgeUpgrade]!.enumKeys['deltas[].type'],
      CardDelta.typeNames,
    );
  });

  test('excludesRunes designe des runes, et manque au gabarit', () {
    final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
    expect(forge.referenceListKeys,
        {'excludesRunes': EntityCategory.forgeUpgrade});
    expect(forge.decodeTemplate().containsKey('excludesRunes'), isFalse);
  });

  test('requiresCost : hp seulement, absente du gabarit', () {
    final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
    expect(forge.enumKeys['requiresCost'], ForgeUpgradeData.requiresCostValues);
    expect(forge.decodeTemplate().containsKey('requiresCost'), isFalse);
  });

  test('eligibleTargets est une liste de CardTarget, au gabarit', () {
    final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
    final targets = [for (final t in CardTarget.values) t.name];
    expect(forge.enumListKeys['eligibleTargets'], targets);
    expect(forge.decodeTemplate()['eligibleTargets'], targets);
  });
}
