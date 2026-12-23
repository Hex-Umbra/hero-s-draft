import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';
import 'package:roguelike_card_game/services/content_editor/entity_draft.dart';
import 'package:roguelike_card_game/services/content_editor/entity_validator.dart';
import 'package:roguelike_card_game/services/content_editor/pending_import.dart';

import 'fixtures.dart';

void main() {
  late Directory sandbox;
  late String root;
  const fs = IoContentFileSystem();

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('validator_');
    root = IoContentFileSystem.toSlashes(sandbox.path);
    Directory('$root/assets/data/relics').createSync(recursive: true);
  });

  tearDown(() => sandbox.deleteSync(recursive: true));

  EntityValidator validatorWith({dynamic registry}) => EntityValidator(
        fs: fs,
        rootPath: root,
        registry: registry ?? fixtureRegistry(),
      );

  group('famille 1 — identite', () {
    test('un identifiant vide est refuse', () {
      final faults = validatorWith().validate(fixtureRelicDraft(id: ''));
      expect(faults, isNotEmpty);
      expect(faults.first.field, 'id');
    });

    test('les majuscules et les accents sont refuses', () {
      for (final bad in ['Talisman', 'talisman-de-fer', 'épée', 'talisman ']) {
        final faults = validatorWith().validate(fixtureRelicDraft(id: bad));
        expect(faults, isNotEmpty, reason: 'accepte a tort : "$bad"');
        expect(faults.first.field, 'id');
      }
    });

    test('un fichier deja present interdit la creation', () {
      File('$root/assets/data/relics/talisman_de_fer.json')
          .writeAsStringSync('{}');

      final faults = validatorWith().validate(fixtureRelicDraft());
      expect(faults, isNotEmpty);
      expect(faults.first.message, contains('existe déjà'));
    });

    test('un fichier absent interdit la modification', () {
      final faults =
          validatorWith().validate(fixtureRelicDraft(isModification: true));
      expect(faults, isNotEmpty);
      expect(faults.first.message, contains('aucun fichier à modifier'));
    });

    test('un identifiant que le registre porte et que le disque ne montre pas '
        'est refuse', () {
      // Le cas que le controle disque **ne peut pas** voir : un identifiant
      // deja porte par une entite de la categorie, sous un chemin que ce bac
      // a sable ne contient pas. Une carte neutre homonyme d'une **signature**
      // n'est pas de ce ressort : les deux categories ont chacune leur
      // registre, et seul `referential_integrity_test` exige que leurs
      // identifiants soient disjoints.
      final descriptor = kEntityDescriptors[EntityCategory.card]!;
      final draft = EntityDraft(
        descriptor: descriptor,
        id: 'smite',
        bilingual: const {
          'name_fr': 'x',
          'name_en': 'x',
          'description_fr': 'x',
          'description_en': 'x',
        },
        mechanics: descriptor.template,
      );

      // Le chemin `assets/data/cards/smite.json` est libre…
      expect(File('$root/${draft.path}').existsSync(), isFalse);
      // …mais le registre porte deja la carte neutre `smite`.
      final faults = validatorWith(
        registry: fixtureRegistry(cards: [fixtureCard('smite')]),
      ).validate(draft);

      expect(faults, isNotEmpty);
      expect(faults.first.message, contains('smite'));
    });
  });

  group('une signature (spec P-43 E4, §8)', () {
    test('une signature neuve sans proprietaire est refusee, nommee owner',
        () {
      final counting = _TouchCountingFileSystem();
      final faults = EntityValidator(
        fs: counting,
        rootPath: root,
        registry: fixtureRegistry(),
      ).validate(fixtureSignatureDraft(owner: null));

      expect(faults, hasLength(1));
      expect(faults.single.field, 'owner');
      // Refusee a la famille 1, avant tout controle d'existence : le chemin
      // de repli `assets/data/skills/<id>.json` n'est celui d'aucune
      // signature, et le juger n'aurait aucun sens.
      expect(counting.touches, 0);
    });

    test('une signature homonyme d une signature du registre est refusee', () {
      final faults = validatorWith(
        registry: fixtureRegistry(signatures: [fixtureSignature('smite')]),
      ).validate(fixtureSignatureDraft(id: 'smite', owner: 'mage'));

      expect(faults, hasLength(1));
      expect(faults.single.field, 'id');
      expect(faults.single.message, contains('smite'));
    });

    test('une signature portant rarity ou isExhaust est refusee', () {
      final mechanics = {
        ...kEntityDescriptors[EntityCategory.signature]!.decodeTemplate(),
        'rarity': 'rare',
        'isExhaust': false,
      };
      final faults = validatorWith().validate(
        fixtureSignatureDraft(mechanics: jsonEncode(mechanics)),
      );

      expect(
        faults.map((f) => f.field),
        containsAll(['rarity', 'isExhaust']),
      );
    });

    Map<String, dynamic> templateWithEvolution(
      void Function(Map<String, dynamic> evolution) change,
    ) {
      final mechanics =
          kEntityDescriptors[EntityCategory.signature]!.decodeTemplate();
      change((mechanics['evolutions'] as List).first as Map<String, dynamic>);
      return mechanics;
    }

    test('une evolution au tier inconnu est refusee par les enumerations', () {
      final mechanics =
          templateWithEvolution((evolution) => evolution['tier'] = 'legendary');
      final faults = validatorWith().validate(
        fixtureSignatureDraft(mechanics: jsonEncode(mechanics)),
      );

      expect(faults, hasLength(1));
      expect(faults.single.field, 'evolutions[0].tier');
    });

    test('une icone d evolution qu aucun fichier n emploie est refusee', () {
      final mechanics = templateWithEvolution(
        (evolution) => evolution['icon'] = 'rocket_rounded',
      );
      final faults = validatorWith().validate(
        fixtureSignatureDraft(mechanics: jsonEncode(mechanics)),
      );

      expect(faults, hasLength(1));
      expect(faults.single.field, 'evolutions[0].icon');
    });

    test('une signature sans evolutions est refusee, la cle nommee', () {
      final mechanics =
          kEntityDescriptors[EntityCategory.signature]!.decodeTemplate()
            ..remove('evolutions');
      final faults = validatorWith().validate(
        fixtureSignatureDraft(mechanics: jsonEncode(mechanics)),
      );

      expect(faults, hasLength(1));
      expect(faults.single.field, 'evolutions');
      expect(faults.single.message, 'champ obligatoire absent');
    });

    test('une signature valide passe la construction, heroClass ajoute au '
        'document construit', () {
      final draft = fixtureSignatureDraft();

      // `SignatureData.fromJson` exige `heroClass` : la famille 7 ne passe
      // que si le validateur l'ajoute au document qu'il construit…
      expect(validatorWith().validate(draft), isEmpty);
      // …sans que le document ecrit le porte : le repertoire l'impose.
      expect(draft.compose().containsKey('heroClass'), isFalse);
    });

    test('un descripteur sans propriete de classe ne recoit pas heroClass', () {
      Map<String, dynamic>? constructed;
      final descriptor = EntityDescriptor(
        category: EntityCategory.relic,
        label: 'Relique de test',
        directory: 'relics',
        requiredKeys: const {},
        bilingualBases: const [],
        construct: (json) => constructed = json,
        template: '{}',
      );

      // Sans classe : une injection sans garde ajouterait une cle
      // `heroClass` valant null, que `containsKey` verrait.
      final faults = validatorWith().validate(EntityDraft(
        descriptor: descriptor,
        id: 'temoin',
        bilingual: const {},
        mechanics: '{}',
      ));

      expect(faults, isEmpty);
      expect(constructed, isNotNull);
      expect(constructed!.containsKey('heroClass'), isFalse);
    });

    test('une carte neutre portant une classe est refusee, nommee owner',
        () {
      // Seule une signature a un proprietaire : une carte portant une classe
      // serait ecrite a plat, puis inscrite dans les `skills` de la classe.
      final descriptor = kEntityDescriptors[EntityCategory.card]!;
      final faults = validatorWith().validate(EntityDraft(
        descriptor: descriptor,
        id: 'coup_bas',
        owner: 'mage',
        bilingual: const {
          'name_fr': 'x',
          'name_en': 'x',
          'description_fr': 'x',
          'description_en': 'x',
        },
        mechanics: descriptor.template,
      ));

      expect(faults, hasLength(1));
      expect(faults.single.field, 'owner');
    });
  });

  group('la carte de lot (A31)', () {
    final registry = fixtureRegistry(
      heroes: [fixtureHero('paladin'), fixtureConvertingHero('berserker')],
      passives: [
        fixturePassive('regen_armor', feeds: ['armor', 'cost:armor']),
        fixturePassive('rage',
            heroClass: 'berserker', feeds: ['cost:hp', 'cost:armor']),
      ],
    );

    EntityDraft lotDraft({
      EntityCategory category = EntityCategory.lotCard,
      String? owner,
      required String mechanics,
    }) =>
        EntityDraft(
          descriptor: kEntityDescriptors[category]!,
          id: 'carte_de_lot',
          owner: owner,
          bilingual: const {
            'name_fr': 'x',
            'name_en': 'x',
            'description_fr': 'x',
            'description_en': 'x',
          },
          mechanics: mechanics,
        );

    const armorSkill = '{"cost": 1, "type": "skill", "effects": '
        '[{"type": "armor", "value": 5}]}';

    // Le vocabulaire d'un type d'effet est celui des fichiers livres : le bac
    // a sable en porte un qui emploie `armor` et `draw`.
    setUp(() {
      Directory('$root/assets/data/cards').createSync(recursive: true);
      File('$root/assets/data/cards/vocabulaire.json').writeAsStringSync(
        '{"id": "vocabulaire", "cost": 1, "type": "skill", "effects": ['
        '{"type": "armor", "value": 5}, {"type": "draw", "value": 1}]}',
      );
    });

    test('sans proprietaire, refusee', () {
      final faults = validatorWith(registry: registry)
          .validate(lotDraft(mechanics: armorSkill));

      expect(faults, hasLength(1));
      expect(faults.single.field, 'owner');
    });

    test('un passif proprietaire inconnu est refuse', () {
      final faults = validatorWith(registry: registry)
          .validate(lotDraft(owner: 'zeal', mechanics: armorSkill));

      expect(faults, hasLength(1));
      expect(faults.single.field, 'owner');
      expect(faults.single.message, contains('zeal'));

      // Sans registre, ni le passif inconnu ni la famille ne se jugent ; la
      // forme du proprietaire, elle, reste exigee.
      final bare = EntityValidator(fs: fs, rootPath: root);
      expect(
        bare.validate(lotDraft(owner: 'zeal', mechanics: armorSkill)),
        isEmpty,
      );
      expect(
        bare.validate(lotDraft(mechanics: armorSkill)).single.field,
        'owner',
      );
    });

    test('une carte de lot qui ne touche pas feeds est refusee', () {
      expect(
        validatorWith(registry: registry)
            .validate(lotDraft(owner: 'regen_armor', mechanics: armorSkill)),
        isEmpty,
        reason: 'la meme carte, nourrissant son passif, est bonne',
      );

      final faults = validatorWith(registry: registry).validate(lotDraft(
        owner: 'regen_armor',
        mechanics: '{"cost": 1, "type": "skill", "effects": '
            '[{"type": "draw", "value": 1}]}',
      ));

      expect(faults, hasLength(1));
      expect(faults.single.message, contains('regen_armor'));
    });

    test('costs.armor sous une classe qui convertit l Armure est refuse', () {
      final faults = validatorWith(registry: registry).validate(lotDraft(
        owner: 'rage',
        mechanics: '{"costs": {"mana": 0, "armor": 4}, "type": "attack", '
            '"effects": [{"type": "damage", "value": 9}]}',
      ));

      expect(faults, hasLength(1));
      expect(faults.single.message, contains('berserker'));
    });

    test('une neutre a costs.hp est refusee par le modele (A8)', () {
      final faults = validatorWith(registry: registry).validate(lotDraft(
        category: EntityCategory.card,
        mechanics: '{"costs": {"mana": 0, "hp": 3}, "type": "attack", '
            '"effects": [{"type": "damage", "value": 9}]}',
      ));

      expect(faults, hasLength(1));
      expect(faults.single.message, contains('passive'));
    });
  });

  group('famille 2 — syntaxe', () {
    test('un corps illisible est refuse en nommant la cause', () {
      final faults =
          validatorWith().validate(fixtureRelicDraft(mechanics: '{ "a": }'));
      expect(faults, hasLength(1));
      expect(faults.first.message, contains('JSON invalide'));
    });

    test('un tableau n est pas un document d entite', () {
      final faults =
          validatorWith().validate(fixtureRelicDraft(mechanics: '[1, 2]'));
      expect(faults, hasLength(1));
      expect(faults.first.message, contains('objet JSON'));
    });
  });

  group('famille 3 — cles', () {
    test('une cle obligatoire absente est nommee', () {
      final faults = validatorWith().validate(
        fixtureRelicDraft(
          mechanics: '{"trigger": "startOfCombat", "rarity": "common"}',
        ),
      );
      // `effectType` et `value` manquent.
      expect(faults.map((f) => f.field), containsAll(['effectType', 'value']));
    });

    test('un champ impose par le repertoire est refuse', () {
      final descriptor = kEntityDescriptors[EntityCategory.card]!;
      final faults = validatorWith().validate(
        EntityDraft(
          descriptor: descriptor,
          id: 'coup_bas',
          bilingual: const {
            'name_fr': 'x',
            'name_en': 'x',
            'description_fr': 'x',
            'description_en': 'x',
          },
          mechanics: '{"cost": 1, "type": "attack", "heroClass": "paladin"}',
        ),
      );
      expect(faults.map((f) => f.field), contains('heroClass'));
    });

    test('id peut etre redeclare, mais seulement a l identique', () {
      final ok = validatorWith().validate(
        fixtureRelicDraft(
          mechanics: '{"id": "talisman_de_fer", "trigger": "startOfCombat", '
              '"effectType": "gain_armor", "value": 5, "rarity": "common"}',
        ),
      );
      expect(ok, isEmpty);

      final ko = validatorWith().validate(
        fixtureRelicDraft(
          mechanics: '{"id": "autre_chose", "trigger": "startOfCombat", '
              '"effectType": "gain_armor", "value": 5, "rarity": "common"}',
        ),
      );
      expect(ko.map((f) => f.field), contains('id'));
    });
  });

  group('famille 4 — enumerations', () {
    test('une rarete inconnue est refusee, et les valeurs admises listees', () {
      final faults = validatorWith().validate(
        fixtureRelicDraft(
          mechanics: '{"trigger": "startOfCombat", "effectType": "gain_armor", '
              '"value": 5, "rarity": "commune"}',
        ),
      );
      expect(faults, hasLength(1));
      expect(faults.first.field, 'rarity');
      expect(faults.first.message, contains('legendary'));
    });

    test('c est bien ce que fromJson laisse passer', () {
      // Le point de la famille 4. Le meme document construit sans lever :
      // `RelicRarity.values.firstWhere` n'a pas d'`orElse` pour `rarity`, mais
      // `CardRarity` en a un — la carte retombe en silence sur `common`.
      final descriptor = kEntityDescriptors[EntityCategory.card]!;
      final draft = EntityDraft(
        descriptor: descriptor,
        id: 'coup_bas',
        bilingual: const {
          'name_fr': 'x',
          'name_en': 'x',
          'description_fr': 'x',
          'description_en': 'x',
        },
        mechanics: '{"cost": 1, "type": "attack", "rarity": "commune"}',
      );

      // `fromJson` accepte, donc la famille 7 seule ne verrait rien…
      expect(() => descriptor.construct(draft.compose()), returnsNormally);
      // …et pourtant la famille 4 refuse.
      final faults = validatorWith().validate(draft);
      expect(faults, hasLength(1));
      expect(faults.first.field, 'rarity');
    });

    test('une liste enumeree est verifiee element par element', () {
      final descriptor = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
      final faults = validatorWith().validate(
        EntityDraft(
          descriptor: descriptor,
          id: 'affutage',
          bilingual: const {
            'name_fr': 'x',
            'name_en': 'x',
            'description_fr': 'x',
            'description_en': 'x',
          },
          mechanics: '{"eligibleCardTypes": ["attack", "sortilege"]}',
        ),
      );
      expect(faults, hasLength(1));
      expect(faults.first.field, 'eligibleCardTypes');
      expect(faults.first.message, contains('sortilege'));
    });
  });

  group('famille 5 — bilingue', () {
    test('une variante absente est refusee', () {
      final faults = validatorWith().validate(
        fixtureRelicDraft(
          bilingual: const {
            'name_fr': 'Talisman',
            'name_en': 'Talisman',
            'description_fr': 'Donne 5 armure.',
          },
        ),
      );
      expect(faults.map((f) => f.field), contains('description_en'));
    });

    test('une variante vide ou blanche est refusee', () {
      final faults = validatorWith().validate(
        fixtureRelicDraft(
          bilingual: const {
            'name_fr': 'Talisman',
            'name_en': '   ',
            'description_fr': 'Donne 5 armure.',
            'description_en': 'Gain 5 armor.',
          },
        ),
      );
      expect(faults.map((f) => f.field), contains('name_en'));
    });

    test('c est bien ce que fromJson laisse passer', () {
      // `RelicData.fromJson` retombe sur la chaine vide : la relique existe,
      // et elle est sans nom en jeu.
      final draft = fixtureRelicDraft(
        bilingual: const {
          'name_fr': 'Talisman',
          'name_en': 'Talisman',
          'description_fr': 'Donne 5 armure.',
        },
      );
      expect(
        () => draft.descriptor.construct(draft.compose()),
        returnsNormally,
      );
      expect(validatorWith().validate(draft), isNotEmpty);
    });

    test('un ennemi n exige pas de description', () {
      // La preuve que les bases bilingues sont par categorie et non
      // universelles : `EnemyData` n'a que des noms.
      final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
      final faults = validatorWith().validate(
        EntityDraft(
          descriptor: descriptor,
          id: 'troll',
          bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
          mechanics: descriptor.template,
        ),
      );
      expect(faults, isEmpty);
    });
  });

  group('famille 6 — references', () {
    // Aucun descripteur livre ne declare de reference unique depuis que la
    // classe ne nomme plus son passif (spec P-49, §3.4) : le mecanisme se
    // verifie sur un descripteur de test.
    final mentor = EntityDescriptor(
      category: EntityCategory.heroClass,
      label: 'Classe de test',
      directory: 'classes',
      folderFile: 'class.json',
      requiredKeys: const {},
      bilingualBases: const [],
      construct: (_) {},
      template: '{}',
      referenceKeys: const {'mentor': EntityCategory.passive},
    );

    EntityDraft draftWith(String mechanics) => EntityDraft(
          descriptor: mentor,
          id: 'barde',
          bilingual: const {},
          mechanics: mechanics,
        );

    test('une reference pendante est refusee', () {
      final faults = validatorWith(
        registry: fixtureRegistry(passives: [fixturePassive('regen_armor')]),
      ).validate(draftWith('{"mentor": "chant_inexistant"}'));
      expect(faults, hasLength(1));
      expect(faults.first.field, 'mentor');
    });

    test('une reference resolue passe', () {
      final faults = validatorWith(
        registry: fixtureRegistry(passives: [fixturePassive('regen_armor')]),
      ).validate(draftWith('{"mentor": "regen_armor"}'));
      expect(faults, isEmpty);
    });
  });

  group('famille 6 — listes de references', () {
    final passive = kEntityDescriptors[EntityCategory.passive]!;

    EntityDraft passiveDraft(
      Object? classes, {
      void Function(Map<String, dynamic> mechanics)? edit,
    }) {
      final mechanics = passive.decodeTemplate();
      if (classes != null) {
        mechanics['classes'] = classes;
      } else {
        mechanics.remove('classes');
      }
      edit?.call(mechanics);
      return EntityDraft(
        descriptor: passive,
        id: 'garde',
        bilingual: const {
          'name_fr': 'Garde',
          'name_en': 'Guard',
          'description_fr': 'Gagne 1 Armure.',
          'description_en': 'Gain 1 Block.',
        },
        mechanics: jsonEncode(mechanics),
      );
    }

    EntityValidator withClasses() => validatorWith(
          registry: fixtureRegistry(
            heroes: [fixtureHero('paladin'), fixtureHero('mage')],
          ),
        );

    test('sans classes, le passif est refuse', () {
      final faults = withClasses().validate(passiveDraft(null));
      expect(faults, hasLength(1));
      expect(faults.first.field, 'classes');
    });

    test('sans icone, le passif est refuse', () {
      final faults = withClasses().validate(
        passiveDraft(['paladin'], edit: (m) => m.remove('icon')),
      );
      expect(faults.any((f) => f.field == 'icon'), isTrue);
    });

    test('une Maitrise sans unite est refusee par le modele', () {
      final faults = withClasses().validate(
        passiveDraft(
          ['paladin'],
          edit: (m) => (m['mastery'] as Map<String, dynamic>).remove('unit_fr'),
        ),
      );
      expect(faults.any((f) => f.message.contains('mastery.unit_fr')), isTrue);
    });

    test('une classe existante passe', () {
      expect(withClasses().validate(passiveDraft(['paladin'])), isEmpty);
    });

    test('une classe inconnue est refusee', () {
      final faults =
          withClasses().validate(passiveDraft(['paladn']));
      expect(faults, hasLength(1));
      expect(faults.first.field, 'classes');
      expect(faults.first.message, contains('paladn'));
    });

    test('une liste vide est refusee', () {
      final faults = withClasses().validate(passiveDraft(<String>[]));
      expect(faults, hasLength(1));
      expect(faults.first.field, 'classes');
    });

    test('une valeur qui n est pas une liste est refusee', () {
      final faults = withClasses().validate(passiveDraft('paladin'));
      expect(faults, isNotEmpty);
      expect(faults.first.field, 'classes');
    });
  });

  group('famille couleur hex — themeColor', () {
    EntityDraft classDraftWithColor(String? hex, {String id = 'barde'}) {
      final mechanics = <String, dynamic>{
        'maxHp': 90,
        'maxMana': 3,
        'mightTargets': ['attack'],
      };
      if (hex != null) mechanics['themeColor'] = hex;
      return EntityDraft(
        descriptor: kEntityDescriptors[EntityCategory.heroClass]!,
        id: id,
        bilingual: const {
          'name_fr': 'Le Barde',
          'name_en': 'The Bard',
          'description_fr': 'Oriente soutien',
          'description_en': 'Support oriented',
        },
        mechanics: jsonEncode(mechanics),
      );
    }

    test('une classe d id combat est refusee par le modele (A30)', () {
      final faults = validatorWith()
          .validate(classDraftWithColor('#B71C1C', id: 'combat'));
      expect(faults.single.message, contains('le modèle refuse ce document'));
      expect(faults.single.message, contains('combatSprite'));
    });

    test('un hex valide est accepte', () {
      final faults = validatorWith().validate(classDraftWithColor('#B71C1C'));
      expect(faults, isEmpty);
    });

    test('un hex malforme est refuse', () {
      final faults = validatorWith().validate(classDraftWithColor('#XYZ'));
      expect(faults, isNotEmpty);
      expect(faults.first.field, 'themeColor');
    });

    test('themeColor absent est accepte : la cle est optionnelle', () {
      final faults = validatorWith().validate(classDraftWithColor(null));
      expect(faults, isEmpty);
    });
  });

  group('_signatures — bijection skills <-> skills/', () {
    /// Une classe sur le disque, avec deux signatures dans son dossier.
    void seedClassWithTwoSignatures() {
      Directory('$root/assets/data/classes/gambler/skills')
          .createSync(recursive: true);
      for (final id in const ['bluff', 'all_in']) {
        File('$root/assets/data/classes/gambler/skills/$id.json')
            .writeAsStringSync('{}');
      }
      File('$root/assets/data/classes/gambler/class.json')
          .writeAsStringSync('{}');
      // `classCard` est une image obligatoire : la modification exige qu elle
      // soit deja sur le disque (famille ressources).
      for (final name in const ['gambler', 'combat', 'combat_shadow']) {
        File('$root/assets/data/classes/gambler/$name.png')
            .writeAsBytesSync(const []);
      }
    }

    EntityDraft classDraft(String skillsJson) => EntityDraft(
          descriptor: kEntityDescriptors[EntityCategory.heroClass]!,
          id: 'gambler',
          bilingual: const {
            'name_fr': 'Le Parieur',
            'name_en': 'Gambler',
            'description_fr': 'Manipule les probabilites.',
            'description_en': 'Plays the odds.',
          },
          mechanics: '{"maxHp": 100, "maxMana": 3, '
              '"mightTargets": ["attack"], "skills": $skillsJson}',
          isModification: true,
        );

    test('un skills exact est accepte', () {
      seedClassWithTwoSignatures();
      final faults =
          validatorWith().validate(classDraft('["all_in", "bluff"]'));
      expect(faults, isEmpty);
    });

    test('une signature declaree mais absente du dossier est refusee', () {
      seedClassWithTwoSignatures();
      final faults = validatorWith()
          .validate(classDraft('["all_in", "bluff", "fantome"]'));
      expect(
        faults.map((f) => f.toString()).join(),
        allOf(
          contains('la signature "fantome"'),
          contains('absente de skills/'),
        ),
      );
    });

    // L'autre sens compte autant : une signature presente et non declaree
    // serait chargee sans que rien ne le dise, et
    // referential_integrity_test rougirait bien plus tard.
    test('une signature presente mais absente de skills est refusee', () {
      seedClassWithTwoSignatures();
      final faults = validatorWith().validate(classDraft('["bluff"]'));
      expect(
        faults.map((f) => f.toString()).join(),
        allOf(
          contains('la signature "all_in"'),
          contains('est dans skills/'),
        ),
      );
    });

    test('une classe creee, sans dossier skills/ ni champ skills, passe', () {
      final faults = validatorWith().validate(
        EntityDraft(
          descriptor: kEntityDescriptors[EntityCategory.heroClass]!,
          id: 'nouveau',
          bilingual: const {
            'name_fr': 'Nouveau',
            'name_en': 'New',
            'description_fr': 'Rien.',
            'description_en': 'Nothing.',
          },
          mechanics: '{"maxHp": 100, "maxMana": 3, '
              '"mightTargets": ["attack"]}',
        ),
      );
      expect(faults, isEmpty);
    });
  });

  group('famille 7 — construction', () {
    test('un type de mauvaise nature est attrape par le modele', () {
      final faults = validatorWith().validate(
        fixtureRelicDraft(
          mechanics: '{"trigger": "startOfCombat", "effectType": "gain_armor", '
              '"value": "cinq", "rarity": "common"}',
        ),
      );
      expect(faults, hasLength(1));
      expect(faults.first.message, contains('refuse'));
    });
  });

  test('tous les gabarits franchissent les sept familles', () {
    // Chaque categorie est testee avec sa prose minimale : un gabarit qui ne
    // passerait pas sa propre validation serait un piege servi a l'ouverture.
    // Une signature recoit une classe : sans proprietaire, elle est refusee
    // des la famille 1, avant que son gabarit ne soit juge.
    // Le gabarit d'un passif vise `paladin` (A5) : la classe doit exister. Le
    // gabarit d'une carte de lot est une attaque : son passif proprietaire
    // nourrit `attack`.
    final validator = validatorWith(
      registry: fixtureRegistry(
        heroes: [fixtureHero('paladin')],
        passives: [fixturePassive('regen_armor', feeds: ['attack'])],
      ),
    );
    for (final descriptor in kEntityDescriptors.values) {
      final draft = EntityDraft(
        descriptor: descriptor,
        id: 'entite_de_test',
        owner: switch (descriptor.ownerKind) {
          EntityOwnerKind.heroClass => 'paladin',
          EntityOwnerKind.passive => 'regen_armor',
          null => null,
        },
        bilingual: {
          for (final base in descriptor.bilingualBases) ...{
            '${base}_fr': 'texte',
            '${base}_en': 'text',
          },
        },
        mechanics: descriptor.template,
      );
      expect(
        validator.validate(draft),
        isEmpty,
        reason: '${descriptor.label} : ${validator.validate(draft)}',
      );
    }
  });

  group('vocabulaires et enumerations imbriquees', () {
    const prose = {
      'name_fr': 'x',
      'name_en': 'x',
      'description_fr': 'x',
      'description_en': 'x',
    };

    EntityDraft cardDraft(String mechanics) => EntityDraft(
          descriptor: kEntityDescriptors[EntityCategory.card]!,
          id: 'coup',
          bilingual: prose,
          mechanics: mechanics,
        );

    test('une valeur employee par un fichier passe', () {
      File('$root/assets/data/relics/amulette.json')
          .writeAsStringSync('{"effectType": "heal"}');
      final faults = validatorWith().validate(fixtureRelicDraft(
        mechanics: '{"trigger": "startOfCombat", "effectType": "heal", '
            '"value": 5, "rarity": "common"}',
      ));
      expect(faults, isEmpty);
    });

    test('une valeur inconnue du disque et du gabarit est refusee', () {
      final faults = validatorWith().validate(fixtureRelicDraft(
        mechanics: '{"trigger": "startOfCombat", "effectType": "heall", '
            '"value": 5, "rarity": "common"}',
      ));
      expect(faults.single.field, 'effectType');
    });

    test('un type d effet employe par une autre carte passe', () {
      // `draw` n'est pas au gabarit, qui ne porte que `damage` : seul le
      // fichier voisin l'admet.
      File('$root/assets/data/cards/pioche.json')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('{"effects": [{"type": "draw", "value": 1}]}');
      final faults = validatorWith().validate(cardDraft(
        '{"cost": 1, "type": "skill", '
        '"effects": [{"type": "draw", "value": 2}]}',
      ));
      expect(faults, isEmpty);
    });

    test('un type d effet de carte inconnu est refuse, avec son chemin', () {
      final faults = validatorWith().validate(cardDraft(
        '{"cost": 1, "type": "attack", '
        '"effects": [{"type": "skill", "value": 3}]}',
      ));
      expect(faults.single.field, 'effects[0].type');
    });

    test('un type d intention hors de la liste fermee est refuse', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final cases = <(String, String)>[
        ('un type inconnu', '{"type": "fly", "value": 5, "target": "hero"}'),
        ('draw', '{"type": "draw", "value": 1, "target": "hero"}'),
      ];
      for (final (label, effect) in cases) {
        final faults = validatorWith().validate(EntityDraft(
          descriptor: enemy,
          id: 'troll',
          bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
          mechanics: '{"maxHp": 30, "baseDamage": 5, '
              '"intents": [{"effects": [$effect]}]}',
        ));
        expect(faults.single.field, 'intents[0].effects[0].type',
            reason: label);
      }
    });

    test('un soutien fautif est refuse, nomme', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      List<ValidationFault> judge(String effect, {String? when}) =>
          validatorWith().validate(EntityDraft(
            descriptor: enemy,
            id: 'shaman',
            bilingual: const {'name_fr': 'Chaman', 'name_en': 'Shaman'},
            mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": '
                '[{${when == null ? '' : '"when": "$when", '}"effects": '
                '[$effect]}, {"effects": [{"type": "damage", "value": 5, '
                '"target": "hero"}]}]}',
          ));
      String heal(String select) => '{"type": "heal", "value": 12, '
          '"target": "ally"$select}';

      final sound = judge(
          heal(', "select": {"rule": "most_wounded", "minLost": 25}'),
          when: 'has_target');
      expect(sound, isEmpty, reason: sound.join(' ; '));

      final unknownRule =
          judge(heal(', "select": {"rule": "weakest"}'), when: 'has_target');
      expect(unknownRule.single.field,
          'intents[0].effects[0].select.rule');

      final noSelect = judge(heal(''), when: 'has_target');
      expect(noSelect.single.message, contains('le modèle refuse ce document'));
      expect(noSelect.single.message, contains('`shaman`'));

      final strongestMinLost = judge(
          heal(', "select": {"rule": "strongest", "minLost": 25}'),
          when: 'has_target');
      expect(strongestMinLost.single.message,
          contains('`minLost` ne se lit que sur `most_wounded`'));

      final unknownTarget = judge(
          '{"type": "heal", "value": 12, "target": "foes", '
          '"select": {"rule": "strongest"}}',
          when: 'has_target');
      expect(unknownTarget.single.field, 'intents[0].effects[0].target');

      final unknownWhen = judge(
          heal(', "select": {"rule": "strongest"}'),
          when: 'hp_low');
      expect(unknownWhen.single.field, 'intents[0].when');
    });

    test('une Puissance posee sur le heros est refusee par le modele', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final faults = validatorWith().validate(EntityDraft(
        descriptor: enemy,
        id: 'troll',
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": [{"effects": '
            '[{"type": "apply_status", "statusId": "might", "value": 2, '
            '"target": "hero"}]}]}',
      ));
      expect(faults.single.message, contains('le modèle refuse ce document'));
      expect(faults.single.message,
          contains('`apply_status` (`might`) vers `hero`'));
    });

    test('un type de trait inconnu et un vol d or de riposte sont refuses par '
        'les listes fermees', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      EntityDraft withTraits(String traits) => EntityDraft(
            descriptor: enemy,
            id: 'troll',
            bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
            mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": '
                '[{"effects": [{"type": "damage", "value": 5, '
                '"target": "hero"}]}], "traits": $traits}',
          );

      expect(
        validatorWith()
            .validate(withTraits('[{"type": "thorns", "chance": 20}]'))
            .single
            .field,
        'traits[0].type',
      );
      expect(
        validatorWith()
            .validate(withTraits('[{"type": "riposte", "chance": 20, '
                '"effects": [{"type": "steal_gold", "value": 5, '
                '"target": "hero"}]}]'))
            .single
            .field,
        'traits[0].effects[0].type',
      );
    });

    test('un porteur de parties se cree sans PV, frappe ni intentions, que tout '
        'autre ennemi ecrit', () {
      List<ValidationFault> judge(String mechanics) =>
          validatorWith().validate(EntityDraft(
            descriptor: kEntityDescriptors[EntityCategory.enemy]!,
            id: 'hydre',
            bilingual: const {'name_fr': 'Hydre', 'name_en': 'Hydra'},
            mechanics: mechanics,
          ));
      String parts(int rage) => '{"parts": {"members": ["gauche", "droite"], '
          '"rage": $rage, "shout_fr": "Rage !", "shout_en": "Rage!"}}';

      final sound = judge(parts(2));
      expect(sound, isEmpty, reason: sound.join(' ; '));
      expect(judge(parts(0)).single.message, contains('`rage`'));

      const intents = '"intents": [{"effects": [{"type": "damage", '
          '"value": 5, "target": "hero"}]}]';
      expect(judge('{"baseDamage": 5, $intents}').single.field, 'maxHp');
      expect(
        judge('{$intents}').map((f) => f.field),
        ['maxHp', 'baseDamage'],
      );
    });

    test('une riposte de deux effets est refusee par le modele', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      const freeze = '{"type": "apply_status", "statusId": "freeze", '
          '"value": 1, "duration": 1, "target": "hero"}';
      final faults = validatorWith().validate(EntityDraft(
        descriptor: enemy,
        id: 'troll',
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: '{"maxHp": 30, "baseDamage": 5, "intents": '
            '[{"effects": [{"type": "damage", "value": 5, '
            '"target": "hero"}]}], "traits": [{"type": "riposte", '
            '"chance": 20, "effects": [$freeze, $freeze]}]}',
      ));
      expect(faults.single.message, contains('le modèle refuse ce document'));
      expect(faults.single.message,
          contains('2 effets : une riposte en porte 1'));
    });

    group('un ennemi a phases', () {
      const phase = '{"below": 50, "icon": "💢", "name_fr": "la rage", '
          '"name_en": "rage", "state_fr": "En rage", "state_en": "Enraged", '
          '"shout_fr": "Rage !", "shout_en": "Rage!", "intents": '
          '[{"effects": [{"type": "damage", "value": 13, "target": "hero"}]}]}';

      List<ValidationFault> judge(String phases) {
        final enemy = kEntityDescriptors[EntityCategory.enemy]!;
        return validatorWith().validate(EntityDraft(
          descriptor: enemy,
          id: 'ogre',
          bilingual: const {'name_fr': 'Ogre', 'name_en': 'Ogre'},
          mechanics: '{"maxHp": 60, "baseDamage": 10, "intents": '
              '[{"effects": [{"type": "damage", "value": 10, '
              '"target": "hero"}]}], "phases": $phases}',
        ));
      }

      test('un ennemi a phases bien forme est admis', () {
        final faults = judge('[$phase]');
        expect(faults, isEmpty, reason: faults.join(' ; '));
      });

      test('un ennemi a phases fautif est refuse, nomme', () {
        // Le modele nomme l'ennemi et le chemin `phases[i]`, `i` des 0.
        final seuil = judge('[${phase.replaceFirst('"below": 50', '"below": 0')}]');
        expect(seuil.single.message, contains('le modèle refuse ce document'));
        expect(seuil.single.message, contains('`ogre`, `phases[0]`'));

        final croissants = judge('[$phase, '
            '${phase.replaceFirst('"below": 50', '"below": 60')}]');
        expect(croissants.single.message, contains('`ogre`, `phases[1]`'));

        // Une liste fermee vaut sous `phases[]` comme a la racine.
        final inconnu = judge('[${phase.replaceFirst('"damage"', '"fly"')}]');
        expect(inconnu.single.field, 'phases[0].intents[0].effects[0].type');
      });
    });

    test('un nom de couleur de forge inconnu du moteur est refuse', () {
      final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;
      EntityDraft withColor(String color) => EntityDraft(
            descriptor: forge,
            id: 'eclat',
            bilingual: prose,
            mechanics: '{"minFusionRank": 1, '
                '"color": "$color", '
                '"maxLevel": 1, "deltas": [{"type": "removeExhaust"}]}',
          );

      expect(validatorWith().validate(withColor('orange')).single.field,
          'color');
      // Le nom du gabarit passe dans une arborescence vide.
      expect(validatorWith().validate(withColor('amberAccent')), isEmpty);
    });
  });

  group('une rune de forge (spec P-43 E1, §6)', () {
    final forge = kEntityDescriptors[EntityCategory.forgeUpgrade]!;

    EntityDraft runeDraft(Map<String, dynamic> changes) => EntityDraft(
          descriptor: forge,
          id: 'eclat',
          bilingual: const {
            'name_fr': 'x',
            'name_en': 'x',
            'description_fr': 'x',
            'description_en': 'x',
          },
          mechanics: jsonEncode({...forge.decodeTemplate(), ...changes}),
        );

    EntityValidator withRunes() => validatorWith(
          registry: fixtureRegistry(forgeUpgrades: [fixtureRune('sharp')]),
        );

    test('excludesRunes vide est refuse par la famille 6', () {
      final faults = withRunes().validate(runeDraft({'excludesRunes': []}));
      expect(faults.single.field, 'excludesRunes');
    });

    test('excludesRunes inconnu est refuse par la famille 6, connu passe', () {
      final faults = withRunes().validate(runeDraft({
        'excludesRunes': ['sharpp'],
      }));
      expect(faults.single.field, 'excludesRunes');
      expect(faults.single.message, contains('sharpp'));

      expect(
        withRunes().validate(runeDraft({
          'excludesRunes': ['sharp'],
        })),
        isEmpty,
      );
    });

    test('maxLevel ou minFusionRank a 0 est refuse par la famille 7', () {
      for (final field in const ['maxLevel', 'minFusionRank']) {
        final faults = withRunes().validate(runeDraft({field: 0}));
        expect(faults.single.message, contains(field), reason: field);
      }
    });

    test('un type d effet inconnu d eligibleEffects est refuse, damage passe',
        () {
      final faults = withRunes().validate(runeDraft({
        'eligibleEffects': ['damge'],
      }));
      expect(faults.single.field, 'eligibleEffects[0]');

      expect(
        withRunes().validate(runeDraft({
          'eligibleEffects': ['damage'],
        })),
        isEmpty,
      );
    });
  });

  group('famille ressources', () {
    void seedAudio() => File('$root/assets/data/audio.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('{"sounds": {"clang": {"file": "sfx/clang.wav"}}}');

    EntityDraft relicWithSfx(Object? sfx) => fixtureRelicDraft(
          mechanics: jsonEncode({
            ...kEntityDescriptors[EntityCategory.relic]!.decodeTemplate(),
            'sfx': sfx,
          }),
        );

    String sourceFile(String name) {
      final file = File('$root/import/$name')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('octets');
      return IoContentFileSystem.toSlashes(file.path);
    }

    EntityValidator withImports(List<PendingImport> imports) => EntityValidator(
          fs: fs,
          rootPath: root,
          registry: fixtureRegistry(),
          imports: imports,
        );

    test('un son declare passe', () {
      seedAudio();
      expect(validatorWith().validate(relicWithSfx('clang')), isEmpty);
    });

    test('un son non declare ou vide est refuse', () {
      seedAudio();
      for (final (label, sfx) in const [('non declare', 'inconnu'), ('vide', '')]) {
        expect(validatorWith().validate(relicWithSfx(sfx)).single.field, 'sfx',
            reason: label);
      }
    });

    test('un son en attente d import passe', () {
      seedAudio();
      final faults = withImports([
        PendingImport.sound(
            key: 'sfx', sourcePath: sourceFile('neuf.wav'), soundId: 'neuf'),
      ]).validate(relicWithSfx('neuf'));
      expect(faults, isEmpty);
    });

    test('un import de son deja declare est refuse', () {
      seedAudio();
      final faults = withImports([
        PendingImport.sound(
            key: 'sfx', sourcePath: sourceFile('clang.wav'), soundId: 'clang'),
      ]).validate(relicWithSfx('clang'));
      expect(faults.map((f) => f.message).join(), contains('existe déjà'));
    });

    test('une extension refusee est refusee', () {
      seedAudio();
      final faults = withImports([
        PendingImport.sound(
            key: 'sfx', sourcePath: sourceFile('notes.txt'), soundId: 'notes'),
      ]).validate(relicWithSfx('notes'));
      expect(faults.map((f) => f.message).join(), contains('extension'));
    });

    test('un fichier source absent est refuse', () {
      seedAudio();
      final faults = withImports([
        PendingImport.sound(
            key: 'sfx', sourcePath: '$root/import/absent.wav', soundId: 'absent'),
      ]).validate(relicWithSfx('absent'));
      expect(faults.map((f) => f.message).join(), contains('introuvable'));
    });

    test('une image obligatoire absente est refusee en modification', () {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      File('$root/assets/data/enemies/troll/enemy.json')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('{}');
      File('$root/assets/data/enemies/troll/sprite_shadow.png')
          .writeAsBytesSync(const []);
      final faults = validatorWith().validate(EntityDraft(
        descriptor: enemy,
        id: 'troll',
        isModification: true,
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: enemy.template,
      ));
      expect(faults.single.field, 'spritePath');
    });

    // Une image optionnelle que le corps declare doit exister, comme une
    // obligatoire : sans quoi `iconPath` pointe un fichier absent, et le
    // dialogue de stats affiche un vide au lieu de retomber sur `classCard`.
    test('une image optionnelle declaree sans fichier est refusee en '
        'modification', () {
      final hero = kEntityDescriptors[EntityCategory.heroClass]!;
      Directory('$root/assets/data/classes/barde/skills')
          .createSync(recursive: true);
      File('$root/assets/data/classes/barde/class.json')
          .writeAsStringSync('{}');
      for (final name in const ['barde', 'combat', 'combat_shadow']) {
        File('$root/assets/data/classes/barde/$name.png')
            .writeAsBytesSync(const []);
      }

      final faults = validatorWith().validate(EntityDraft(
        descriptor: hero,
        id: 'barde',
        isModification: true,
        bilingual: const {
          'name_fr': 'Le Barde',
          'name_en': 'The Bard',
          'description_fr': 'Oriente soutien',
          'description_en': 'Support oriented',
        },
        mechanics: jsonEncode({
          ...hero.decodeTemplate(),
          'iconPath': 'assets/data/classes/barde/icon.png',
        }),
      ));

      expect(faults.single.field, 'iconPath');
      expect(faults.single.message,
          'image absente : assets/data/classes/barde/icon.png');
    });
  });

  group('les regles de stat d une classe', () {
    /// Un brouillon de classe dont seules les `statRules` varient.
    EntityDraft classeAvecRegles(String statRules) {
      Directory('$root/assets/data/classes').createSync(recursive: true);
      final descriptor = kEntityDescriptors[EntityCategory.heroClass]!;
      final template =
          jsonDecode(descriptor.template) as Map<String, dynamic>;
      template['statRules'] = jsonDecode(statRules);
      return EntityDraft(
        descriptor: descriptor,
        id: 'parieur',
        bilingual: const {
          'name_fr': 'Le Parieur',
          'name_en': 'Gambler',
          'description_fr': 'Manipule les probabilites.',
          'description_en': 'Plays the odds.',
        },
        mechanics: jsonEncode(template),
      );
    }

    test('la regle du Berserker passe', () {
      final faults = validatorWith().validate(classeAvecRegles(
        '[{"stat": "armor", "mode": "convert", "to": "status:might", "duration": 1}]',
      ));
      // Seules des fautes de ressource peuvent rester (l'image de classe
      // n'existe pas dans le bac a sable) : aucune sur les regles.
      expect(
        faults.where((f) => f.field?.startsWith('statRules') ?? false),
        isEmpty,
        reason: faults.join(' ; '),
      );
    });

    test('une valeur hors de sa liste fermee est refusee, son champ nomme', () {
      // (cas, regle, champ refuse). « convrt » est le cas exact que le §9.2
      // de la spec nomme. `statusMight` est le **nom Dart** de la valeur ; le
      // fichier ecrit `status:might`. Confondre les deux est l'erreur la plus
      // probable.
      final cases = <(String, String, String)>[
        (
          'un mode mal orthographie',
          '[{"stat": "armor", "mode": "convrt", "to": "status:might"}]',
          'statRules[0].mode',
        ),
        (
          'une ressource inconnue',
          '[{"stat": "puissance", "mode": "convert", "to": "status:might"}]',
          'statRules[0].stat',
        ),
        (
          'une cible inconnue',
          '[{"stat": "armor", "mode": "convert", "to": "statusMight"}]',
          'statRules[0].to',
        ),
      ];
      for (final (label, rules, field) in cases) {
        final faults = validatorWith().validate(classeAvecRegles(rules));
        expect(
          faults.where((f) => f.field == field),
          hasLength(1),
          reason: '$label : ${faults.join(' ; ')}',
        );
      }
    });

    // La borne de `ratio` vit dans `StatRule.fromJson`, que la famille 7
    // traverse : aucune copie dans le descripteur (spec P-43 E0, A5, §6.1).
    test('un ratio hors de ]0, 1], ou non numerique, est refuse', () {
      for (final ratio in const ['0', '1.5', '"0.5"']) {
        final faults = validatorWith().validate(classeAvecRegles(
          '[{"stat": "armor", "mode": "convert", "to": "status:might", '
          '"ratio": $ratio}]',
        ));
        expect(faults, hasLength(1), reason: 'ratio $ratio : $faults');
        expect(faults.single.message, contains('ratio'), reason: ratio);
      }
    });

    test('un ratio de 0,5 passe', () {
      final faults = validatorWith().validate(classeAvecRegles(
        '[{"stat": "armor", "mode": "convert", "to": "status:might", '
        '"duration": 1, "ratio": 0.5}]',
      ));
      expect(faults, isEmpty, reason: faults.join(' ; '));
    });
  });

  group('pendingIds — ce que la meme transaction va ecrire', () {
    /// Un passif qui vise une classe, valide ou pendante selon le registre.
    EntityDraft passifVisant(String classeId) {
      Directory('$root/assets/data/passives').createSync(recursive: true);
      final descriptor = kEntityDescriptors[EntityCategory.passive]!;
      final template = jsonDecode(descriptor.template) as Map<String, dynamic>;
      template['classes'] = [classeId];
      return EntityDraft(
        descriptor: descriptor,
        id: 'parieur',
        bilingual: const {
          'name_fr': 'Pari',
          'name_en': 'Wager',
          'description_fr': 'x',
          'description_en': 'x',
        },
        mechanics: jsonEncode(template),
      );
    }

    test('un passif qui vise une classe inconnue est refuse', () {
      final validator = EntityValidator(
        fs: fs,
        rootPath: root,
        registry: fixtureRegistry(heroes: [fixtureHero('paladin')]),
      );

      final faults = validator.validate(passifVisant('parieur'));

      expect(faults.where((f) => f.field == 'classes'), hasLength(1));
    });

    test('la meme classe, annoncee pendante, passe', () {
      // Le trou que `_signatures` decrit depuis P-30 : la classe que la
      // recette vient d'ecrire n'est pas dans le registre charge au
      // demarrage, et un controle par reference refuserait la sortie meme de
      // l'outil.
      final validator = EntityValidator(
        fs: fs,
        rootPath: root,
        registry: fixtureRegistry(heroes: [fixtureHero('paladin')]),
        pendingIds: const {
          EntityCategory.heroClass: {'parieur'},
        },
      );

      final faults = validator.validate(passifVisant('parieur'));

      expect(faults.where((f) => f.field == 'classes'), isEmpty,
          reason: faults.join(' ; '));
    });
  });

  group('les recompenses de niveau', () {
    EntityDraft recompense(Map<String, dynamic> surcharge) {
      Directory('$root/assets/data/level_up_rewards')
          .createSync(recursive: true);
      final descriptor = kEntityDescriptors[EntityCategory.levelUpReward]!;
      final template = jsonDecode(descriptor.template) as Map<String, dynamic>;
      template.addAll(surcharge);
      return EntityDraft(
        descriptor: descriptor,
        id: 'endurance',
        bilingual: const {
          'name_fr': 'Endurance',
          'name_en': 'Endurance',
          'description_fr': '+{amount} PV max',
          'description_en': '+{amount} max HP',
        },
        mechanics: jsonEncode(template),
      );
    }

    test('une stat inconnue est refusee', () {
      // `RewardStat` n'a pas de valeur `armure` : `fromJson` leve, et la
      // famille des enumerations le dit avant lui, en nommant le champ.
      final faults = validatorWith().validate(
        recompense(const {'stat': 'armure'}),
      );
      expect(faults.where((f) => f.field == 'stat'), hasLength(1),
          reason: faults.join(' ; '));
    });
  });
}

/// Le vrai disque, augmente d'un compteur d'acces : prouve qu'un refus est
/// rendu avant toute lecture.
class _TouchCountingFileSystem extends IoContentFileSystem {
  int touches = 0;

  @override
  bool fileExists(String path) {
    touches++;
    return super.fileExists(path);
  }

  @override
  bool directoryExists(String path) {
    touches++;
    return super.directoryExists(path);
  }

  @override
  String readFile(String path) {
    touches++;
    return super.readFile(path);
  }

  @override
  List<String> listDirectory(String path) {
    touches++;
    return super.listDirectory(path);
  }
}
