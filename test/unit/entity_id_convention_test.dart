import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Le nom de fichier EST l id (§6.1 de la spec), sauf pour `class.json` et
/// `enemy.json`, dont l id vient du repertoire parent.
///
/// La casse compte : le poste de dev est Windows (NTFS insensible a la
/// casse), la CI est `ubuntu-latest`, et les cibles web/Android sont
/// sensibles a la casse. Un fichier commite avec une casse divergente passe
/// en local et echoue en CI — et un renommage de pure casse est invisible
/// pour git sous Windows.
const _pattern = r'^[a-z0-9_]+$';

/// Les cinq documents de configuration, a plat dans `assets/data/` : ce ne
/// sont pas des entites (spec P-43 E3, §3.2, §8).
const _configDocuments = {
  'patch_notes.json',
  'audio.json',
  'xp_curve.json',
  'encounters.json',
  'effect_icons.json',
};

Iterable<File> _entityFiles() sync* {
  for (final entity in Directory('assets/data').listSync(recursive: true)) {
    if (entity is! File) continue;
    if (!entity.path.endsWith('.json')) continue;
    final name = entity.uri.pathSegments.last;
    if (_configDocuments.contains(name)) continue;
    yield entity;
  }
}

String _idOf(File file) {
  final segments = file.uri.pathSegments;
  final name = segments.last;
  if (name == 'class.json' || name == 'enemy.json') {
    return segments[segments.length - 2];
  }
  return name.substring(0, name.length - '.json'.length);
}

void main() {
  test('tous les ids d entites sont en snake_case ASCII minuscule', () {
    final regex = RegExp(_pattern);
    final offenders = <String>[];

    for (final file in _entityFiles()) {
      final id = _idOf(file);
      if (!regex.hasMatch(id)) offenders.add('${file.path} → $id');
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('le nom de fichier est l id, ou le repertoire parent pour class/enemy', () {
    final offenders = <String>[];

    for (final file in _entityFiles()) {
      final declared =
          (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['id'];
      if (declared == null) continue; // l injection le fournira
      if (declared != _idOf(file)) {
        offenders.add('${file.path} : declare "$declared", attendu "${_idOf(file)}"');
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('il y a bien 162 fichiers d entite', () {
    // 9 cartes neutres + 49 cartes de lot + 28 reliques (dont le Registre des primes, la
    // Sacoche du glaneur et la Meule, P-43 E3) + 7 evenements (dont le
    // Colporteur et le Remouleur) + 16 ameliorations de forge + 9 passifs +
    // 9 recompenses de niveau (dont Transcendance) + 3 class.json + 6 cartes
    // de classe + 23 enemy.json + 3 charges elementaires.
    expect(_entityFiles().length, 162,
        reason: '9 cartes neutres + 49 cartes de lot + 28 reliques + 7 evenements + 16 '
            'ameliorations de forge + 9 passifs + 9 recompenses de niveau + '
            '3 class.json + 6 cartes de classe + 23 enemy.json + 3 charges');
  });
}
