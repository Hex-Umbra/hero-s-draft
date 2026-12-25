import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';
import 'package:roguelike_card_game/services/content_editor/entity_draft.dart';
import 'package:roguelike_card_game/services/content_editor/entity_writer.dart';
import 'package:roguelike_card_game/services/content_editor/pending_import.dart';

import 'fixtures.dart';

void main() {
  late Directory sandbox;
  late String root;
  const fs = IoContentFileSystem();

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('entity_writer_');
    root = IoContentFileSystem.toSlashes(sandbox.path);

    // Le script est invoque depuis le bac a sable : il lui faut une copie, et
    // un pubspec a reecrire. Meme montage que `test/unit/sync_assets_test.dart`.
    Directory('$root/tool').createSync(recursive: true);
    File('tool/sync_assets.dart').copySync('$root/tool/sync_assets.dart');
    Directory('$root/assets/data/relics').createSync(recursive: true);

    // `environment:` evite l avertissement « has no lower-bound SDK
    // constraint » que `dart run` ecrirait sur stdout a chaque invocation.
    File('$root/pubspec.yaml').writeAsStringSync(
      'name: sandbox\r\n'
      'environment:\r\n'
      '  sdk: ^3.11.4\r\n'
      'flutter:\r\n'
      '  uses-material-design: true\r\n'
      '  assets:\r\n'
      '  fonts: []\r\n',
    );
  });

  tearDown(() => sandbox.deleteSync(recursive: true));

  EntityWriter writerHere() => EntityWriter(fs: fs, rootPath: root);

  test('le document porte l identifiant, la prose puis la mecanique', () async {
    await writerHere().write(fixtureRelicDraft());

    final raw =
        File('$root/assets/data/relics/talisman_de_fer.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    expect(decoded['id'], 'talisman_de_fer');
    expect(decoded['name_fr'], 'Talisman de fer');
    expect(decoded['trigger'], 'startOfCombat');
    // L'ordre des cles est celui des fichiers existants.
    expect(
      decoded.keys.take(5).toList(),
      ['id', 'name_en', 'name_fr', 'description_en', 'description_fr'],
    );
  });

  test('le JSON est indente de deux espaces et finit par une ligne', () async {
    await writerHere().write(fixtureRelicDraft());

    final raw =
        File('$root/assets/data/relics/talisman_de_fer.json').readAsStringSync();
    expect(raw, contains('\n  "id": "talisman_de_fer"'));
    expect(raw.endsWith('\n'), isTrue);
  });

  test('sync_assets est relance et le pubspec declare le repertoire',
      () async {
    final report = await writerHere().write(fixtureRelicDraft());

    expect(report.sync, isNotNull);
    expect(
      report.sync!.exitCode,
      0,
      reason: report.sync!.output,
    );
    expect(
      File('$root/pubspec.yaml').readAsStringSync(),
      contains('assets/data/relics/'),
    );
  });

  test('une creation est signalee comme telle', () async {
    final report = await writerHere().write(fixtureRelicDraft());
    expect(report.createdEntity, isTrue);
    expect(report.written, ['assets/data/relics/talisman_de_fer.json']);
  });

  test('une modification ne l est pas', () async {
    await writerHere().write(fixtureRelicDraft());
    final report =
        await writerHere().write(fixtureRelicDraft(isModification: true));

    expect(report.createdEntity, isFalse);
  });

  // Les cinq tests ci-dessus suivent tous le chemin heureux : rien n y fait
  // jamais echouer `fs.writeFile`, donc `_rollback` n y tourne jamais. Les
  // deux tests suivants l arment via un faux systeme de fichiers en memoire,
  // pour prouver que chacune de ses deux branches fait ce qu elle dit.

  test('une creation qui echoue en ecriture ne laisse aucun fichier',
      () async {
    final flaky = _FlakyFileSystem()..failNextWrite = true;
    final writer = EntityWriter(fs: flaky, rootPath: '/root');
    const path = '/root/assets/data/relics/talisman_de_fer.json';

    await expectLater(
      writer.write(fixtureRelicDraft()),
      throwsA(isA<FormatException>()),
    );

    // Le rollback doit avoir appele `deleteFile` : le simple fait que
    // l ecriture ait leve ne suffirait pas a l attester, puisque le faux
    // systeme ecrit avant de lever (comme le ferait un disque qui a deja
    // recu les octets).
    expect(flaky.fileExists(path), isFalse);
  });

  test(
      'une modification qui echoue en ecriture restaure le contenu '
      'precedent a l identique', () async {
    final flaky = _FlakyFileSystem();
    const path = '/root/assets/data/relics/talisman_de_fer.json';
    const original = '{\n  "id": "talisman_de_fer",\n  "trigger": "avant"\n}\n';
    flaky.files[path] = original;
    flaky.failNextWrite = true;
    final writer = EntityWriter(fs: flaky, rootPath: '/root');

    await expectLater(
      writer.write(fixtureRelicDraft(isModification: true)),
      throwsA(isA<FormatException>()),
    );

    // Comparaison de la chaine complete, et non de la seule existence : le
    // faux systeme a bien stocke le nouveau contenu avant de lever, donc si
    // le rollback ne restaurait pas exactement l ancien, ce serait ce
    // nouveau contenu — fautif — qui resterait en place.
    expect(flaky.files[path], original);
  });

  /// Monte une classe minimale dans le bac a sable, comme le depot la porte.
  void seedClass(String id, {List<String> skills = const []}) {
    Directory('$root/assets/data/classes/$id/skills').createSync(recursive: true);
    File('$root/assets/data/classes/$id/class.json').writeAsStringSync(
      jsonEncode({
        'id': id,
        'name_en': 'X',
        'name_fr': 'X',
        'description_en': 'x',
        'description_fr': 'x',
        'classCard': 'assets/data/classes/$id/$id.png',
        'maxHp': 100,
        'maxMana': 3,
        'skills': skills,
      }),
    );
  }

  /// Un brouillon de classe minimal, pour les tests de `writeAll` : le
  /// gabarit ne porte pas `skills`, comme celui livre par le descripteur — la
  /// premiere signature l ajoute.
  EntityDraft classDraft(String id, {bool isModification = false}) {
    final descriptor = kEntityDescriptors[EntityCategory.heroClass]!;
    return EntityDraft(
      descriptor: descriptor,
      id: id,
      isModification: isModification,
      bilingual: const {
        'name_fr': 'Le Flambeur',
        'name_en': 'The Gambler',
        'description_fr': 'Parie tout sur chaque carte.',
        'description_en': 'Bets everything on every card.',
      },
      mechanics: descriptor.template,
    );
  }

  EntityDraft signatureDraft(String id, String heroClass) {
    final descriptor = kEntityDescriptors[EntityCategory.signature]!;
    return EntityDraft(
      descriptor: descriptor,
      id: id,
      owner: heroClass,
      bilingual: const {
        'name_fr': 'Frappe',
        'name_en': 'Strike',
        'description_fr': 'Inflige 6 degats.',
        'description_en': 'Deal 6 damage.',
      },
      mechanics: descriptor.template,
    );
  }

  group('signature', () {
    test('ecrit la signature ET declare son identifiant dans skills', () async {
      seedClass('paladin', skills: ['smite']);

      final report =
          await writerHere().write(signatureDraft('coup_saint', 'paladin'));

      expect(
        File('$root/assets/data/classes/paladin/skills/coup_saint.json')
            .existsSync(),
        isTrue,
      );
      final classJson = jsonDecode(
        File('$root/assets/data/classes/paladin/class.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(classJson['skills'], ['coup_saint', 'smite']);
      expect(report.written, hasLength(2));
    });

    test('le dossier skills et le champ skills restent en bijection', () async {
      seedClass('paladin');
      await writerHere().write(signatureDraft('un', 'paladin'));
      await writerHere().write(signatureDraft('deux', 'paladin'));

      final onDisk = Directory('$root/assets/data/classes/paladin/skills')
          .listSync()
          .whereType<File>()
          // Meme filtre que `referential_integrity_test` : Windows y laisse
          // trainer Thumbs.db/desktop.ini, non couverts par .gitignore. Sans
          // lui ce test ne serait pas la meme garde que celle qu'il imite.
          .where((f) => f.path.endsWith('.json'))
          .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
          .toSet();
      final classJson = jsonDecode(
        File('$root/assets/data/classes/paladin/class.json').readAsStringSync(),
      ) as Map<String, dynamic>;

      // La forme exacte de l'assertion de `referential_integrity_test`.
      expect(onDisk, (classJson['skills'] as List).toSet());
    });

    test('une classe sans class.json ne laisse pas la signature derriere elle',
        () async {
      Directory('$root/assets/data/classes/fantome/skills')
          .createSync(recursive: true);

      await expectLater(
        writerHere().write(signatureDraft('orpheline', 'fantome')),
        throwsA(isA<StateError>()),
      );

      // Les deux fichiers, ou aucun : la signature a ete defaite.
      expect(
        File('$root/assets/data/classes/fantome/skills/orpheline.json')
            .existsSync(),
        isFalse,
      );
    });

    test('modifier une signature ne retouche pas skills', () async {
      seedClass('paladin');
      await writerHere().write(signatureDraft('coup_saint', 'paladin'));

      final before =
          File('$root/assets/data/classes/paladin/class.json').readAsStringSync();
      final report = await writerHere().write(
        EntityDraft(
          descriptor: kEntityDescriptors[EntityCategory.signature]!,
          id: 'coup_saint',
          owner: 'paladin',
          isModification: true,
          bilingual: const {
            'name_fr': 'Frappe renforcee',
            'name_en': 'Greater Strike',
            'description_fr': 'Inflige 9 degats.',
            'description_en': 'Deal 9 damage.',
          },
          mechanics: '{"cost": 2, "cooldown": 2, "type": "attack", '
              '"target": "singleEnemy", "effects": '
              '[{"type": "damage", "value": 9}]}',
        ),
      );

      expect(report.written, hasLength(1));
      expect(
        File('$root/assets/data/classes/paladin/class.json').readAsStringSync(),
        before,
      );
    });

    test('une carte portant une classe ne touche jamais skills', () async {
      // L'ecrivain ne valide rien : sa propre garde doit tenir la bijection
      // si un brouillon de carte arrive avec une classe.
      seedClass('paladin', skills: ['smite']);
      Directory('$root/assets/data/cards').createSync(recursive: true);
      final before =
          File('$root/assets/data/classes/paladin/class.json').readAsStringSync();
      final card = kEntityDescriptors[EntityCategory.card]!;

      final report = await writerHere().write(EntityDraft(
        descriptor: card,
        id: 'coup_bas',
        owner: 'paladin',
        bilingual: const {
          'name_fr': 'Coup bas',
          'name_en': 'Low Blow',
          'description_fr': 'Inflige 6 degats.',
          'description_en': 'Deal 6 damage.',
        },
        mechanics: card.template,
      ));

      expect(report.written, ['assets/data/cards/coup_bas.json']);
      expect(
        File('$root/assets/data/classes/paladin/class.json').readAsStringSync(),
        before,
      );
    });

    test('une signature deja declaree n est pas ajoutee deux fois', () async {
      seedClass('paladin', skills: ['coup_saint']);
      await writerHere().write(signatureDraft('coup_saint', 'paladin'));

      final classJson = jsonDecode(
        File('$root/assets/data/classes/paladin/class.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(classJson['skills'], ['coup_saint']);
    });

    test('une classe creee par l outil accueille sa premiere signature',
        () async {
      // Le premier vrai geste d un utilisateur : creer une classe, puis lui
      // donner sa premiere signature. Le gabarit de la classe ne
      // porte **pas** `skills` — c est le `?? const []` de l ecrivain qui
      // tient ce cas, et rien ne l exercait : `seedClass` ecrit toujours la
      // cle, y compris vide.
      final descriptor = kEntityDescriptors[EntityCategory.heroClass]!;
      await writerHere().write(
        EntityDraft(
          descriptor: descriptor,
          id: 'barde',
          bilingual: const {
            'name_fr': 'Le Barde',
            'name_en': 'The Bard',
            'description_fr': 'Oriente soutien',
            'description_en': 'Support oriented',
          },
          mechanics: descriptor.template,
        ),
      );

      final classJson = File('$root/assets/data/classes/barde/class.json');
      Map<String, dynamic> read() =>
          jsonDecode(classJson.readAsStringSync()) as Map<String, dynamic>;

      // La condition de depart du test, et non un decor : si le gabarit
      // gagnait un `skills`, ce test cesserait de couvrir ce qu il annonce.
      expect(read().containsKey('skills'), isFalse);

      await writerHere().write(signatureDraft('ballade', 'barde'));

      expect(read()['skills'], ['ballade']);
    });
  });

  group('categories en dossier', () {
    test('une classe nait avec un sous-dossier skills vide', () async {
      final descriptor = kEntityDescriptors[EntityCategory.heroClass]!;
      await writerHere().write(
        EntityDraft(
          descriptor: descriptor,
          id: 'barde',
          bilingual: const {
            'name_fr': 'Le Barde',
            'name_en': 'The Bard',
            'description_fr': 'Oriente soutien',
            'description_en': 'Support oriented',
          },
          mechanics: descriptor.template,
        ),
      );

      final skills = Directory('$root/assets/data/classes/barde/skills');
      // Sans ce dossier, `referential_integrity_test` **leve** au lieu
      // d'echouer : `listSync()` y est appele sans garde.
      expect(skills.existsSync(), isTrue);
      expect(skills.listSync(), isEmpty);
    });

    test('un ennemi nait dans son propre dossier', () async {
      final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
      await writerHere().write(
        EntityDraft(
          descriptor: descriptor,
          id: 'troll',
          bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
          mechanics: descriptor.template,
        ),
      );

      final written = File('$root/assets/data/enemies/troll/enemy.json');
      expect(written.existsSync(), isTrue);
      final decoded =
          jsonDecode(written.readAsStringSync()) as Map<String, dynamic>;
      // Le chemin du sprite est calcule, jamais saisi.
      expect(decoded['spritePath'], 'assets/data/enemies/troll/sprite.png');
    });

    test('un ennemi a phases se reecrit a l identique', () async {
      // Un fichier a phases, cles dans un ordre que ni le gabarit ni le modele
      // ne dictent : aucune cle perdue, aucune reordonnee (risque 5).
      const shipped = '{"id": "ogre", "name_fr": "Ogre", "name_en": "Ogre", '
          '"tier": 3, "maxHp": 60, "baseDamage": 10, "critChance": 0, '
          '"xp": 80, "gold": 30, '
          '"spritePath": "assets/data/enemies/ogre/sprite.png", '
          '"shadowPath": "assets/data/enemies/ogre/sprite_shadow.png", '
          '"intents": [{"name_fr": "Massue", "name_en": "Club", "effects": '
          '[{"type": "damage", "value": 10, "target": "hero"}]}], '
          '"phases": [{"below": 50, "icon": "💢", "name_fr": "la rage", '
          '"name_en": "rage", "state_fr": "En rage", "state_en": "Enraged", '
          '"shout_fr": "Rage !", "shout_en": "Rage!", '
          '"spritePath": "assets/data/enemies/ogre/rage.png", '
          '"shadowPath": "assets/data/enemies/ogre/rage_shadow.png", '
          '"intents": [{"effects": [{"type": "damage", "value": 13, '
          '"target": "hero", "pierce": 100}]}]}]}';
      final file = File('$root/assets/data/enemies/ogre/enemy.json');
      file.createSync(recursive: true);
      file.writeAsStringSync(shipped);

      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final document = jsonDecode(shipped) as Map<String, dynamic>;
      await writerHere().write(
        EntityDraft(
          descriptor: enemy,
          id: 'ogre',
          isModification: true,
          bilingual: const {'name_fr': 'Ogre', 'name_en': 'Ogre'},
          mechanics: jsonEncode({
            for (final entry in document.entries)
              if (!{'id', 'name_fr', 'name_en', 'spritePath', 'shadowPath'}
                  .contains(entry.key))
                entry.key: entry.value,
          }),
        ),
      );

      final written = jsonDecode(file.readAsStringSync());
      expect(written, document);
      expect(
        (written as Map<String, dynamic>)['phases'],
        document['phases'],
      );
      expect(
        jsonEncode((written['phases'] as List).single),
        jsonEncode((document['phases'] as List).single),
        reason: 'l ordre des cles d une phase est gardé',
      );
    });

    test('une allure par classe se reecrit a l identique, sans image a la '
        'racine', () async {
      const shipped = '{"id": "miroir", "name_fr": "Miroir", '
          '"name_en": "Mirror", "tier": 3, "maxHp": 60, "baseDamage": 10, '
          '"vortexPath": "assets/data/enemies/miroir/vortex.png", '
          '"byHeroClass": {"mage": {'
          '"spritePath": "assets/data/enemies/miroir/sprite_mage.png", '
          '"shadowPath": "assets/data/enemies/miroir/sprite_mage_shadow.png", '
          '"vortex": [55.7, 33.9]}}, '
          '"intents": [{"effects": [{"type": "damage", "value": 10, '
          '"target": "hero"}]}]}';
      final file = File('$root/assets/data/enemies/miroir/enemy.json');
      file.createSync(recursive: true);
      file.writeAsStringSync(shipped);
      final document = jsonDecode(shipped) as Map<String, dynamic>;
      await writerHere().write(
        EntityDraft(
          descriptor: kEntityDescriptors[EntityCategory.enemy]!,
          id: 'miroir',
          isModification: true,
          bilingual: const {'name_fr': 'Miroir', 'name_en': 'Mirror'},
          mechanics: jsonEncode({
            for (final entry in document.entries)
              if (!{'id', 'name_fr', 'name_en'}.contains(entry.key))
                entry.key: entry.value,
          }),
        ),
      );
      expect(jsonDecode(file.readAsStringSync()), document);
      expect(
        File('$root/assets/data/enemies/miroir/sprite.png').existsSync(),
        isFalse,
      );
    });

    test('un soutien se reecrit a l identique', () async {
      // Un effet vers un allie et sa cle `select`, sous la racine et sous une
      // phase, cles dans un ordre que le gabarit ne dicte pas.
      const shipped = '{"id": "shaman", "name_fr": "Chaman", '
          '"name_en": "Shaman", "tier": 4, "maxHp": 60, "baseDamage": 10, '
          '"critChance": 0, '
          '"spritePath": "assets/data/enemies/shaman/sprite.png", '
          '"shadowPath": "assets/data/enemies/shaman/sprite_shadow.png", '
          '"intents": [{"name_fr": "Soin", "name_en": "Heal", '
          '"when": "has_target", "effects": [{"type": "heal", "value": 12, '
          '"target": "ally", "select": {"rule": "most_wounded", '
          '"minLost": 25}}]}, {"name_fr": "Renfort", "name_en": "Boost", '
          '"when": "has_target", "effects": [{"type": "apply_status", '
          '"statusId": "might", "value": 2, "duration": 99, '
          '"target": "ally", "select": {"rule": "strongest"}}]}, '
          '{"effects": [{"type": "damage", "value": 10, "target": "hero"}]}], '
          '"phases": [{"below": 50, "icon": "💢", "name_fr": "la rage", '
          '"name_en": "rage", "state_fr": "En rage", "state_en": "Enraged", '
          '"shout_fr": "Rage !", "shout_en": "Rage!", '
          '"spritePath": "assets/data/enemies/shaman/rage.png", '
          '"shadowPath": "assets/data/enemies/shaman/rage_shadow.png", '
          '"intents": [{"when": "has_target", "effects": [{"type": "heal", '
          '"value": 20, "target": "ally", "select": {"rule": "most_wounded"}}'
          ']}, {"effects": [{"type": "damage", "value": 13, '
          '"target": "hero"}]}]}]}';
      final file = File('$root/assets/data/enemies/shaman/enemy.json');
      file.createSync(recursive: true);
      file.writeAsStringSync(shipped);

      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      final document = jsonDecode(shipped) as Map<String, dynamic>;
      await writerHere().write(
        EntityDraft(
          descriptor: enemy,
          id: 'shaman',
          isModification: true,
          bilingual: const {'name_fr': 'Chaman', 'name_en': 'Shaman'},
          mechanics: jsonEncode({
            for (final entry in document.entries)
              if (!{'id', 'name_fr', 'name_en', 'spritePath', 'shadowPath'}
                  .contains(entry.key))
                entry.key: entry.value,
          }),
        ),
      );

      final written = jsonDecode(file.readAsStringSync());
      expect(written, document);
      expect(jsonEncode(written['intents']), jsonEncode(document['intents']),
          reason: 'l ordre des cles d une intention est garde');
      expect(jsonEncode(written['phases']), jsonEncode(document['phases']));
    });

    test('l image de remplacement est deposee sous le nom attendu', () async {
      // Le bac a sable doit porter une copie du placeholder, comme le depot.
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_entity.png')
          .copySync('$root/assets/placeholders/images/placeholder_entity.png');

      final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
      await writerHere().write(
        EntityDraft(
          descriptor: descriptor,
          id: 'troll',
          bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
          mechanics: descriptor.template,
        ),
      );

      final sprite = File('$root/assets/data/enemies/troll/sprite.png');
      expect(sprite.existsSync(), isTrue);
      expect(sprite.lengthSync(), greaterThan(0));
    });

    test('une image deja presente n est jamais ecrasee', () async {
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_entity.png')
          .copySync('$root/assets/placeholders/images/placeholder_entity.png');
      Directory('$root/assets/data/enemies/troll').createSync(recursive: true);
      File('$root/assets/data/enemies/troll/sprite.png')
          .writeAsStringSync('image peinte a la main');

      final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
      await writerHere().write(
        EntityDraft(
          descriptor: descriptor,
          id: 'troll',
          bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
          mechanics: descriptor.template,
        ),
      );

      expect(
        File('$root/assets/data/enemies/troll/sprite.png').readAsStringSync(),
        'image peinte a la main',
      );
    });

    test('une categorie a plat ne recoit aucune image', () async {
      // Le placeholder doit etre **la**, comme dans les deux tests
      // ci-dessus : sans lui, `_placeImage` sort sur sa garde de source
      // absente quoi que dise le descripteur, et ce test passerait pour une
      // raison qui n est pas celle qu il annonce.
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_entity.png')
          .copySync('$root/assets/placeholders/images/placeholder_entity.png');

      await writerHere().write(fixtureRelicDraft());
      expect(Directory('$root/assets/data/relics').listSync(), hasLength(1));
    });
  });

  group('icone de classe', () {
    /// Le brouillon d'une classe creee dont le corps porte, ou non, `iconPath`
    /// — comme le rend `ClassRecipe` selon que l'emplacement a ete garde.
    EntityDraft createdClass(String id, {required bool withIcon}) {
      final descriptor = kEntityDescriptors[EntityCategory.heroClass]!;
      return EntityDraft(
        descriptor: descriptor,
        id: id,
        bilingual: const {
          'name_fr': 'Le Flambeur',
          'name_en': 'The Gambler',
          'description_fr': 'Parie tout sur chaque carte.',
          'description_en': 'Bets everything on every card.',
        },
        mechanics: jsonEncode({
          ...descriptor.decodeTemplate(),
          if (withIcon) 'iconPath': 'assets/data/classes/$id/icon.png',
        }),
      );
    }

    test('une classe creee recoit son icone de remplacement', () async {
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_icon.png')
          .copySync('$root/assets/placeholders/images/placeholder_icon.png');

      await EntityWriter(fs: fs, rootPath: root)
          .write(createdClass('gambler', withIcon: true));

      expect(
        File('$root/assets/data/classes/gambler/icon.png').existsSync(),
        isTrue,
      );
    });

    // « aucune » a retire la cle : deposer l'icone quand meme laisserait un
    // carre magenta que rien ne reference.
    test('une classe creee sans iconPath ne recoit pas d icone', () async {
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_icon.png')
          .copySync('$root/assets/placeholders/images/placeholder_icon.png');

      await EntityWriter(fs: fs, rootPath: root)
          .write(createdClass('gambler', withIcon: false));

      expect(
        File('$root/assets/data/classes/gambler/icon.png').existsSync(),
        isFalse,
      );
    });

    // La garde qui empeche une regression visible par les joueurs : les trois
    // classes livrees n'ont pas d'icone dessinee, et leur en deposer une ferait
    // afficher un carre magenta a la place de leur illustration dans le
    // dialogue de stats. Modifier une classe ne doit donc rien deposer.
    test('modifier une classe ne lui fabrique pas d icone', () async {
      Directory('$root/assets/placeholders/images').createSync(recursive: true);
      File('assets/placeholders/images/placeholder_icon.png')
          .copySync('$root/assets/placeholders/images/placeholder_icon.png');
      Directory('$root/assets/data/classes/paladin/skills')
          .createSync(recursive: true);
      File('$root/assets/data/classes/paladin/class.json')
          .writeAsStringSync('{}');

      await EntityWriter(fs: fs, rootPath: root)
          .write(classDraft('paladin', isModification: true));

      expect(
        File('$root/assets/data/classes/paladin/icon.png').existsSync(),
        isFalse,
      );
    });
  });

  group('writeAll', () {
    // signatureDraft(id, heroClass) : meme ordre que l helper deja present
    // plus haut dans ce fichier.
    test('writeAll ecrit tous les brouillons et ne synchronise qu une fois',
        () async {
      final fs = RecordingFileSystem(root);
      final report = await EntityWriter(fs: fs, rootPath: root).writeAll([
        classDraft('gambler'),
        signatureDraft('bluff', 'gambler'),
        signatureDraft('all_in', 'gambler'),
      ]);

      // Compte exact, verifie par trace : class.json, skills/bluff.json,
      // class.json (skills += bluff), skills/all_in.json, class.json (skills
      // += all_in). `_registerSignature` reecrit class.json a chaque
      // signature, jamais deux fois pour la meme signature.
      expect(report.written, hasLength(5));
      expect(
        fs.syncRuns,
        1,
        reason: 'un dart run par signature serait insupportable',
      );
    });

    // Le point entier de la transaction : sans pile partagee, les deux
    // premieres ecritures resteraient sur le disque et laisseraient une
    // classe a moitie creee — precisement l etat que
    // referential_integrity_test refuse.
    test('un echec en cours de route defait ce qui precede', () async {
      final flaky = FailingOnNthWrite(root, failAt: 3);
      final writer = EntityWriter(fs: flaky, rootPath: root);

      await expectLater(
        writer.writeAll([
          classDraft('gambler'),
          signatureDraft('bluff', 'gambler'),
          signatureDraft('all_in', 'gambler'),
        ]),
        throwsA(anything),
      );

      expect(
        File('$root/assets/data/classes/gambler/class.json').existsSync(),
        isFalse,
      );
      expect(
        File('$root/assets/data/classes/gambler/skills/bluff.json')
            .existsSync(),
        isFalse,
      );
    });

    test('writeAll signale une creation des qu une creation y figure',
        () async {
      final fs = RecordingFileSystem(root);
      final report = await EntityWriter(fs: fs, rootPath: root)
          .writeAll([classDraft('gambler')]);
      expect(report.createdEntity, isTrue);
    });
  });

  group('ressources importees', () {
    const audio = '{\n  "schemaVersion": 1,\n  "sounds": {\n'
        '    "clang": { "file": "sfx/clang.wav" }\n  },\n'
        '  "moments": {},\n  "music": {}\n}\n';

    late String sound;
    late String image;

    setUp(() {
      File('$root/assets/data/audio.json').writeAsStringSync(audio);
      Directory('$root/import').createSync();
      sound = '$root/import/nouveau.wav';
      File(sound).writeAsStringSync('octets du son');
      image = '$root/import/troll.png';
      File(image).writeAsStringSync('nouvelle');

      Directory('$root/assets/data/enemies/troll').createSync(recursive: true);
      File('$root/assets/data/enemies/troll/sprite.png')
          .writeAsStringSync('ancienne');
      File('$root/assets/data/enemies/troll/enemy.json')
          .writeAsStringSync('{}');
    });

    List<String> backups() => Directory('$root/assets')
        .listSync(recursive: true)
        .map((entity) => entity.path)
        .where((path) => path.endsWith('.editor-backup'))
        .toList();

    EntityDraft trollModification() {
      final enemy = kEntityDescriptors[EntityCategory.enemy]!;
      return EntityDraft(
        descriptor: enemy,
        id: 'troll',
        isModification: true,
        bilingual: const {'name_fr': 'Troll', 'name_en': 'Troll'},
        mechanics: enemy.template,
      );
    }

    PendingImport trollSprite() => PendingImport.image(
          descriptor: kEntityDescriptors[EntityCategory.enemy]!,
          id: 'troll',
          key: 'spritePath',
          sourcePath: image,
        );

    test('un son importe est copie et declare', () async {
      final report = await EntityWriter(fs: RecordingFileSystem(root), rootPath: root)
          .writeAll([fixtureRelicDraft()], imports: [
        PendingImport.sound(
            key: 'sfx', sourcePath: sound, soundId: 'talisman_clang'),
      ]);

      expect(
        File('$root/assets/audio/sfx/talisman_clang.wav').readAsStringSync(),
        'octets du son',
      );
      final sounds = (jsonDecode(
        File('$root/assets/data/audio.json').readAsStringSync(),
      ) as Map<String, dynamic>)['sounds'] as Map<String, dynamic>;
      expect(sounds['talisman_clang'], {'file': 'sfx/talisman_clang.wav'});
      expect(report.written, containsAll([
        'assets/audio/sfx/talisman_clang.wav',
        'assets/data/audio.json',
      ]));
    });

    test('une image importee remplace celle du nom impose', () async {
      await EntityWriter(fs: RecordingFileSystem(root), rootPath: root)
          .writeAll([trollModification()], imports: [trollSprite()]);

      expect(
        File('$root/assets/data/enemies/troll/sprite.png').readAsStringSync(),
        'nouvelle',
      );
      expect(backups(), isEmpty, reason: 'la sauvegarde est retiree au succes');
    });

    test('un echec apres les imports defait tout, sauvegarde comprise',
        () async {
      // Ecriture 1 : audio.json. Ecriture 2 : enemy.json, qui leve.
      final flaky = FailingOnNthWrite(root, failAt: 2);

      await expectLater(
        EntityWriter(fs: flaky, rootPath: root).writeAll(
          [trollModification()],
          imports: [
            trollSprite(),
            PendingImport.sound(
                key: 'sfx', sourcePath: sound, soundId: 'troll_cri'),
          ],
        ),
        throwsA(anything),
      );

      expect(
        File('$root/assets/data/enemies/troll/sprite.png').readAsStringSync(),
        'ancienne',
      );
      expect(File('$root/assets/audio/sfx/troll_cri.wav').existsSync(), isFalse);
      expect(File('$root/assets/data/audio.json').readAsStringSync(), audio);
      expect(File('$root/assets/data/enemies/troll/enemy.json').readAsStringSync(),
          '{}');
      expect(backups(), isEmpty);
    });

    // Tout est deja ecrit quand les sauvegardes sont retirees : une
    // suppression qui echoue (fichier verrouille sous Windows) ne doit pas
    // faire passer pour un echec un geste qui a reussi.
    test('une sauvegarde impossible a retirer ne fait pas echouer l ecriture',
        () async {
      final report = await EntityWriter(
        fs: _FailingBackupDelete(root),
        rootPath: root,
      ).writeAll([trollModification()], imports: [trollSprite()]);

      expect(report.written, contains('assets/data/enemies/troll/enemy.json'));
      expect(
        File('$root/assets/data/enemies/troll/sprite.png').readAsStringSync(),
        'nouvelle',
      );
    });

    test('une sauvegarde ratee ne laisse aucune copie partielle', () async {
      await expectLater(
        EntityWriter(fs: _FailingBackupCopy(root), rootPath: root)
            .writeAll([trollModification()], imports: [trollSprite()]),
        throwsA(anything),
      );

      expect(
        File('$root/assets/data/enemies/troll/sprite.png').readAsStringSync(),
        'ancienne',
      );
      expect(backups(), isEmpty);
    });
  });
}

/// Un faux systeme de fichiers en memoire : rien, cote disque reel, ne fait
/// echouer une ecriture a coup sur, alors que celui-ci peut etre arme pour le
/// faire une fois. `writeFile` stocke d abord son contenu — comme le ferait
/// un disque qui a deja recu les octets — puis leve, ce qui laisse au
/// rollback quelque chose de reel a defaire.
class _FlakyFileSystem implements ContentFileSystem {
  final Map<String, String> files = {};

  /// Arme : le prochain appel a [writeFile] leve, une seule fois — pour ne
  /// pas faire aussi echouer l ecriture de restauration du rollback.
  bool failNextWrite = false;

  @override
  String get startDirectory => '/sandbox';

  @override
  bool fileExists(String path) => files.containsKey(path);

  @override
  bool directoryExists(String path) => false;

  @override
  String readFile(String path) => files[path]!;

  @override
  Uint8List readBytes(String path) => Uint8List.fromList(utf8.encode(files[path]!));

  @override
  void writeFile(String path, String contents) {
    files[path] = contents;
    if (failNextWrite) {
      failNextWrite = false;
      throw const FormatException('ecriture simulee en echec');
    }
  }

  @override
  Future<void> appendFile(String path, String contents) async =>
      files[path] = (files[path] ?? '') + contents;

  @override
  void deleteFile(String path) => files.remove(path);

  @override
  void createDirectory(String path) {}

  @override
  void copyFile(String from, String to) => files[to] = files[from]!;

  @override
  List<String> listDirectory(String path) => const [];

  @override
  Future<ProcessOutcome> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async =>
      const ProcessOutcome(0, '');
}

/// Le vrai systeme de fichiers, augmente d un compteur de synchronisations.
///
/// Etend `IoContentFileSystem` plutot que de reimplementer l interface : seul
/// `run` a un comportement different, tout le reste doit rester le vrai
/// disque, comme dans le bac a sable des tests du chemin heureux.
class RecordingFileSystem extends IoContentFileSystem {
  RecordingFileSystem(this.root);

  final String root;

  /// Le nombre de fois ou `run` a ete appele — un `dart run
  /// tool/sync_assets.dart` par appel.
  int syncRuns = 0;

  @override
  String get startDirectory => root;

  @override
  Future<ProcessOutcome> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async {
    syncRuns++;
    return super.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
    );
  }
}

/// Le vrai systeme de fichiers, qui leve au n-ieme appel a [writeFile].
///
/// Sert a prouver que la pile de rollback de `writeAll` est **partagee**
/// entre brouillons : sans elle, un echec sur la signature d une
/// classe fraichement creee laisserait le `class.json` deja ecrit sur le
/// disque, et `referential_integrity_test` refuse precisement cet etat.
class FailingOnNthWrite extends IoContentFileSystem {
  FailingOnNthWrite(this.root, {required this.failAt});

  final String root;
  final int failAt;
  int _writes = 0;

  @override
  String get startDirectory => root;

  @override
  void writeFile(String path, String contents) {
    _writes++;
    // Comme _FlakyFileSystem : le contenu est ecrit avant de lever, comme le
    // ferait un disque qui a deja recu les octets — pour que le rollback ait
    // quelque chose de reel a defaire.
    super.writeFile(path, contents);
    if (_writes == failAt) {
      throw StateError('ecriture simulee en echec au $failAt-ieme appel');
    }
  }
}

/// Le vrai systeme de fichiers, qui refuse de supprimer une sauvegarde —
/// comme un fichier encore verrouille par un autre processus sous Windows.
class _FailingBackupDelete extends IoContentFileSystem {
  _FailingBackupDelete(this.root);

  final String root;

  @override
  String get startDirectory => root;

  @override
  void deleteFile(String path) {
    if (path.endsWith('.editor-backup')) {
      throw const FileSystemException('suppression de sauvegarde refusee');
    }
    super.deleteFile(path);
  }

  @override
  Future<ProcessOutcome> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async =>
      const ProcessOutcome(0, '');
}

/// Le vrai systeme de fichiers, qui leve pendant la copie d une sauvegarde.
///
/// Sert a prouver que `_copyAsset` ne laisse aucune copie partielle de
/// `.editor-backup` sur le disque quand cette copie echoue elle-meme : comme
/// les autres doubles, le fichier est ecrit avant de lever, pour que la garde
/// ait quelque chose de reel a nettoyer.
class _FailingBackupCopy extends IoContentFileSystem {
  _FailingBackupCopy(this.root);

  final String root;

  @override
  String get startDirectory => root;

  @override
  void copyFile(String from, String to) {
    if (to.endsWith('.editor-backup')) {
      File(to).writeAsStringSync('partiel');
      throw const FileSystemException('copie de sauvegarde simulee en echec');
    }
    super.copyFile(from, to);
  }

  @override
  Future<ProcessOutcome> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async =>
      const ProcessOutcome(0, '');
}
