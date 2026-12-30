import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Le cache d'images de Flame n'inclut pas le prefixe dans ses cles
/// (`flame/lib/src/cache/images.dart:29-32`). Le jeu tourne donc avec un
/// prefixe vide et des chemins complets : le chemin EST la cle, et deux
/// cartes de classe de classes differentes ne peuvent plus se marcher dessus.
void main() {
  test('tout chemin d image des donnees est complet et designe un fichier existant', () {
    final offenders = <String>[];

    void check(
      String directory,
      String field, {
      List<Map<String, dynamic>> Function(Map<String, dynamic> entry)? within,
    }) {
      for (final file in Directory('assets/data/$directory')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))) {
        final entry = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        for (final holder in within?.call(entry) ?? [entry]) {
          final path = holder[field] as String?;
          // `as String?` + `continue` : un champ absent est ignore ici, pas
          // signale — ce n est donc pas une garde complete a soi seule. Elle
          // est compensee deux fois ailleurs : `HeroData.fromJson` caste
          // `classCard` en non-nullable (`hero_data.dart:73`), ce qui fait
          // echouer le chargement si le champ manque, et
          // `referential_integrity_test.dart:83` compare `classCard` a sa
          // valeur exacte attendue. Ce test-ci ne verifie qu une chose : un
          // chemin present est complet et designe un fichier existant.
          if (path == null) continue;
          if (!path.startsWith('assets/')) {
            offenders.add('${file.path} : "$path" n est pas un chemin complet');
          } else if (!File(path).existsSync()) {
            offenders.add('${file.path} : "$path" ne designe aucun fichier');
          }
        }
      }
    }

    check('classes', 'classCard');
    check('classes', 'combatSprite');
    check('classes', 'combatShadow');
    // `portraitSprite` est optionnel : seul le Paladin, montre de dos au
    // combat, en porte un.
    check('classes', 'portraitSprite');
    // `iconPath` est optionnel — les trois classes livrees n'en portent pas,
    // et la garde `path == null` ci-dessus les laisse donc passer. Ce qui est
    // controle ici, c'est le cas d'une classe **creee par l'outil** :
    // `ClassRecipe` ecrit toujours la cle, tandis que
    // `EntityWriter._placeClassIcon` sort en silence si le placeholder source
    // manque. Le `class.json` designerait alors un fichier inexistant, que
    // rien d'autre ne surveillait.
    check('classes', 'iconPath');
    check('enemies', 'spritePath');
    check('enemies', 'shadowPath');
    // Optionnels : la piece du sprite qui balance, et le corps sans elle.
    check('enemies', 'swingPath');
    check('enemies', 'stillPath');
    // L'allure par classe de heros, et son tourbillon (biomes, vague 5, V22).
    check('enemies', 'vortexPath');
    for (final key in const ['spritePath', 'shadowPath', 'headPath']) {
      check(
        'enemies',
        key,
        within: (entry) => [
          ...?(entry['byHeroClass'] as Map<String, dynamic>?)
              ?.values
              .cast<Map<String, dynamic>>(),
        ],
      );
    }
    // Le heros pris, que montre l'ecran des scores (biomes, vague 7, H17).
    check('enemies', 'path', within: (entry) => [
      ?entry['taken'] as Map<String, dynamic>?,
    ]);
    // Les pieces de decor, et le sac qui se lance (biomes, vague 3).
    List<Map<String, dynamic>> Function(Map<String, dynamic>) listed(
      String key,
    ) =>
        (entry) => [...?(entry[key] as List?)?.cast<Map<String, dynamic>>()];
    check('enemies', 'path', within: listed('pieces'));
    check('enemies', 'thrownPath', within: listed('traits'));
    check('enemies', 'burstPath', within: listed('traits'));
    // Les trois images de chaque Contrat (biomes, vague 4, F28).
    for (final key in const ['cardPath', 'heroSheetPath', 'bearerSheetPath']) {
      check(
        'enemies',
        key,
        within: (entry) => [
          for (final trait in listed('traits')(entry)) ...listed('list')(trait),
        ],
      );
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
