import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/services/content_editor/content_file_system_io.dart';
import 'package:roguelike_card_game/services/content_editor/editor_document.dart';
import 'package:roguelike_card_game/services/content_editor/entity_catalog.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';
import 'package:roguelike_card_game/services/content_editor/entity_draft.dart';
import 'package:roguelike_card_game/services/content_editor/entity_validator.dart';
import 'package:roguelike_card_game/services/content_editor/placeholder_filler.dart';

import '../phase_fixtures.dart';

/// **Chaque entite livree se modifie sans rien toucher.**
///
/// Charger un fichier de `assets/data/` en mode Modifier, puis Ecrire sans
/// rien changer, doit passer la validation et reecrire le meme document. Les
/// tests voisins jugent des bacs a sable ecrits a la main ; seul celui-ci voit
/// les donnees reelles — c'est lui qui a attrape la couleur de forge declaree
/// hex quand les huit fichiers livres portent des noms du moteur, et le
/// gabarit qui completait trente-deux fichiers livres a chaque ecriture.
void main() {
  const fs = IoContentFileSystem();
  final root = IoContentFileSystem.toSlashes(Directory.current.path);

  /// Le brouillon que l'ecran construit apres `_load`, tel que `_judge` le
  /// juge : prose dans ses champs, mecanique passee par `EditorDocument`.
  EntityDraft modifierDraft(
    EntityDescriptor descriptor,
    String relative,
    Map<String, dynamic> file,
  ) {
    final segments = relative.split('/');
    final id = descriptor.folderFile != null
        ? segments[segments.length - 2]
        : segments.last.substring(0, segments.last.length - '.json'.length);

    final prose = <String, String>{
      for (final base in descriptor.bilingualBases)
        for (final suffix in const ['fr', 'en'])
          '${base}_$suffix': switch (file['${base}_$suffix']) {
            final String text => text,
            _ => '',
          },
    };

    final seed = <String, dynamic>{
      for (final entry in file.entries)
        if (entry.key != 'id' &&
            !descriptor.isComputedImage(entry.key) &&
            !prose.containsKey(entry.key))
          entry.key: entry.value,
    };

    return fillPlaceholders(EntityDraft(
      descriptor: descriptor,
      id: id,
      // `classes/<classe>/skills/<id>.json` et `cards/<passif>/<id>.json` :
      // le proprietaire est le quatrieme segment des deux.
      owner: descriptor.ownerKind != null ? segments[3] : null,
      isModification: true,
      bilingual: prose,
      mechanics: EditorDocument(
        seed,
        requiredKeys: descriptor.requiredKeys,
        template: descriptor.decodeTemplate(),
      ).toMechanics(),
    ));
  }

  // Aucun ennemi livre ne porte encore les cles des boss (bestiaire, vague
  // 10) : des fixtures les portent toutes.
  test('Ennemi : chaque cle des boss se relit et se reecrit', () {
    final descriptor = kEntityDescriptors[EntityCategory.enemy]!;
    final king = {
      ...seigneurJson(),
      'facing': 'left',
      'pieces': [
        {
          'path': 'cage.png',
          'layer': 'front',
          'phases': [0, 1],
          'when': 'sheltered',
          'loot': {'from': 1, 'below': 30},
          'ground': 100,
        },
      ],
      'traits': [
        {'type': 'sack', 'thrownPath': 'lance.png', 'burstPath': 'creve.png'},
        {
          'type': 'riposte',
          'chance': 100,
          'effects': [
            {
              'type': 'apply_status',
              'statusId': 'burn',
              'value': 1,
              'fixed': true,
              'target': 'hero',
            },
          ],
          'perPhase': [1, 2],
        },
      ],
      'phases': [
        {
          ...(seigneurJson()['phases'] as List).single as Map<String, dynamic>,
          'cutsIntent': true,
          'opening': [
            {
              'shelter': true,
              'effects': [
                {'type': 'damage', 'value': 4, 'target': 'hero'},
                {'type': 'steal_gold', 'value': 5, 'target': 'hero'},
              ],
            },
            {
              'effects': [
                {
                  'type': 'damage',
                  'value': 4,
                  'perCoin': 50,
                  'target': 'hero',
                },
                {'type': 'burst_sack', 'target': 'self'},
              ],
            },
          ],
          'onEnter': [
            {'enemyId': 'slime', 'maxHp': 14, 'attack': 6},
          ],
        },
      ],
    };
    final egg = {...oeufJson(), 'summonedOnly': true, 'feminine_fr': true};
    // La tete d'un boss est un emplacement optionnel : l'ecrivain la derive de
    // l'id quand elle est la, comme `iconPath`.
    final files = [
      for (final file in [king, egg, mereJson()])
        {
          for (final entry in file.entries)
            entry.key: entry.key == 'headPath'
                ? 'assets/data/enemies/${file['id']}/head.png'
                : entry.value,
        },
    ];

    final written = jsonEncode(files);
    for (final key in const [
      'boss',
      'summonedOnly',
      'feminine_fr',
      'needs',
      'broken_fr',
      'broken_en',
      'skipUnless',
      'opening',
      'cutsIntent',
      'facing',
      'pieces',
      'thrownPath',
      'burstPath',
      'shelter',
      'perCoin',
      'fixed',
      'perPhase',
      'onEnter',
      'afterTurns',
      'becomes',
      'shares',
    ]) {
      expect(written, contains('"$key"'), reason: key);
    }
    expect(written, contains('"when":"has_minion"'));

    for (final file in files) {
      final id = file['id'] as String;
      final composed = modifierDraft(
        descriptor,
        'assets/data/enemies/$id/enemy.json',
        file,
      ).compose();
      // L'ecrivain calcule les images.
      Map<String, dynamic> withoutImages(Map<String, dynamic> json) => {
            for (final entry in json.entries)
              if (!descriptor.isComputedImage(entry.key)) entry.key: entry.value,
          };
      expect(withoutImages(composed), withoutImages(file), reason: id);
      expect(
        () => descriptor.construct({...file, ...composed}),
        returnsNormally,
        reason: id,
      );
    }
  });

  for (final descriptor in kEntityDescriptors.values) {
    test('${descriptor.label} : chaque fichier livre se modifie a l identique',
        () {
      final files = entityFiles(fs, root, descriptor);
      expect(files, isNotEmpty,
          reason: 'aucun fichier livre : le test ne prouverait rien');

      final validator = EntityValidator(fs: fs, rootPath: root);
      final failures = <String>[];
      for (final relative in files) {
        final file =
            jsonDecode(fs.readFile('$root/$relative')) as Map<String, dynamic>;
        final draft = modifierDraft(descriptor, relative, file);

        final faults = validator.validate(draft);
        if (faults.isNotEmpty) {
          failures.add('$relative refuse : ${faults.join(' ; ')}');
          continue;
        }
        final composed = draft.compose();
        // Egalite profonde, l'ordre des cles d'un objet excepte.
        if (!equals(file).matches(composed, <dynamic, dynamic>{})) {
          failures.add('$relative reecrit autrement :\n'
              '  livre  : ${jsonEncode(file)}\n'
              '  ecrit  : ${jsonEncode(composed)}');
        }
      }

      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
