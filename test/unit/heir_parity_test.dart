import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Les trois héros vainqueurs devenus boss, face au Premier Héros (biomes, vague
/// 7, H22) : leurs fichiers se comparent entre eux, sans citer un chiffre.
Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> _enemy(String id) =>
    _read('assets/data/enemies/$id/enemy.json');

/// Le fichier de chaque héritier, par sa classe.
final Map<String, Map<String, dynamic>> _heirs = {
  for (final folder in Directory('assets/data/enemies').listSync())
    if (_read('${folder.path}/enemy.json') case final json
        when json['heirOf'] != null)
      json['heirOf'] as String: json,
};

/// Les listes de coups de [json] : la première, puis une par phase.
List<List<Map<String, dynamic>>> _cycles(Map<String, dynamic> json) => [
      for (final holder in [json, ...(json['phases'] as List)])
        ((holder as Map<String, dynamic>)['intents'] as List).cast(),
    ];

/// [json] sans ce qui est propre à chaque boss : son identité, ses images, ses
/// mots, et de ses coups le nom et la scène.
Map<String, dynamic> _fightOf(Map<String, dynamic> json) {
  const own = {
    'id',
    'name_fr',
    'name_en',
    'feminine_fr',
    'heirOf',
    'taken',
    'spritePath',
    'shadowPath',
    'headPath',
    'dialogues',
  };
  Map<String, dynamic> bare(Map<String, dynamic> holder) => {
        for (final MapEntry(:key, :value) in holder.entries)
          if (!own.contains(key))
            key: switch (key) {
              'intents' => [
                  for (final intent in (value as List).cast<Map<String, dynamic>>())
                    {...intent}
                      ..remove('name_fr')
                      ..remove('name_en')
                      ..remove('scene'),
                ],
              'phases' => [
                  for (final phase in value as List)
                    bare(phase as Map<String, dynamic>),
                ],
              _ => value,
            },
      };
  return bare(json);
}

/// Ce qui dit quelle signature joue [intent] : ses noms et sa scène.
(Object?, Object?, Object?) _signature(Map<String, dynamic> intent) =>
    (intent['name_fr'], intent['name_en'], intent['scene']);

void main() {
  final first = _enemy('premier_heros');

  test('un héritier a le combat du Premier Héros, à ses intentions près', () {
    expect(_heirs, isNotEmpty);
    for (final MapEntry(key: heroClass, value: heir) in _heirs.entries) {
      expect(_fightOf(heir), _fightOf(first), reason: heroClass);
    }
  });

  test('un héritier n annonce qu une signature, celle de sa classe, aux coups du '
      'Premier Héros (M166)', () {
    expect(_heirs, isNotEmpty);
    final played = {for (final cycle in _cycles(first)) ...cycle.map(_signature)};
    for (final MapEntry(key: heroClass, value: heir) in _heirs.entries) {
      final names = {
        for (final file
            in Directory('assets/data/classes/$heroClass/skills').listSync())
          _read(file.path)['name_fr'],
      };
      final own = {for (final cycle in _cycles(heir)) ...cycle.map(_signature)};

      expect(own, hasLength(1), reason: heroClass);
      expect(names, contains(own.single.$1), reason: heroClass);
      expect(played, contains(own.single), reason: heroClass);
      expect(
        [for (final cycle in _cycles(heir)) for (final i in cycle) i['effects']],
        [for (final cycle in _cycles(first)) for (final i in cycle) i['effects']],
        reason: heroClass,
      );
    }
  });
}
