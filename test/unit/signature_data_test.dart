import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';

Map<String, dynamic> valid() => {
      'id': 'smite',
      'heroClass': 'paladin',
      'name_en': 'Smite',
      'name_fr': 'Châtiment',
      'description_en': 'Deal 6 damage and gain 4 armor.',
      'description_fr': 'Inflige 6 degats et gagne 4 armure.',
      'cost': 1,
      'cooldown': 2,
      'type': 'attack',
      'target': 'singleEnemy',
      'animation': 'melee',
      'sfx': 'hit',
      'effects': [
        {'type': 'damage', 'value': 6},
        {'type': 'armor', 'value': 4},
      ],
      'evolutions': [
        {
          'id': 'ardor',
          'tier': 'minor',
          'name_fr': 'Ardeur',
          'name_en': 'Ardor',
          'description_fr': '+{val} % de critique',
          'description_en': '+{val}% critical chance',
          'deltas': [
            {'type': 'critBonus', 'valuePerLevel': 5},
          ],
          'icon': 'flare_rounded',
          'color': 'amber',
        },
      ],
    };

Matcher refusing(String key) => throwsA(
      isA<FormatException>().having((e) => e.message, 'message', contains(key)),
    );

void main() {
  test('getDescription rend la description de la langue', () {
    final s = SignatureData.fromJson(valid());
    expect(s.getDescription('fr'), 'Inflige 6 degats et gagne 4 armure.');
    expect(s.getDescription('en'), 'Deal 6 damage and gain 4 armor.');
  });

  test('cooldown absent, 0 ou negatif est refuse', () {
    final cases = <String, Map<String, dynamic> Function()>{
      'absent': () => valid()..remove('cooldown'),
      '0': () => valid()..['cooldown'] = 0,
      'negatif': () => valid()..['cooldown'] = -1,
    };
    for (final MapEntry(key: label, value: json) in cases.entries) {
      expect(() => SignatureData.fromJson(json()), refusing('cooldown'),
          reason: 'cooldown $label');
    }
  });

  test('cost absent ou negatif est refuse', () {
    expect(() => SignatureData.fromJson(valid()..remove('cost')),
        refusing('cost'));
    expect(() => SignatureData.fromJson(valid()..['cost'] = -1),
        refusing('cost'));
  });

  test('type status ou inconnu est refuse', () {
    expect(() => SignatureData.fromJson(valid()..['type'] = 'status'),
        refusing('type'));
    expect(() => SignatureData.fromJson(valid()..['type'] = 'inconnu'),
        refusing('type'));
  });

  test('rarity, isExhaust et category sont refuses, nommes', () {
    final cases = <String, Object>{
      'rarity': 'rare',
      'isExhaust': false,
      'category': 'global',
    };
    for (final MapEntry(key: key, value: value) in cases.entries) {
      expect(() => SignatureData.fromJson(valid()..[key] = value),
          refusing(key),
          reason: key);
    }
  });

  test('effects vide ou absent est refuse', () {
    expect(() => SignatureData.fromJson(valid()..['effects'] = []),
        refusing('effects'));
    expect(() => SignatureData.fromJson(valid()..remove('effects')),
        refusing('effects'));
  });

  test('heroClass absent est refuse', () {
    expect(() => SignatureData.fromJson(valid()..remove('heroClass')),
        refusing('heroClass'));
  });

  test('une prose absente ou vide est refusee, nommee', () {
    expect(() => SignatureData.fromJson(valid()..remove('name_en')),
        refusing('name_en'));
    expect(() => SignatureData.fromJson(valid()..['description_fr'] = ''),
        refusing('description_fr'));
  });

  test('target absente vaut singleEnemy', () {
    final s = SignatureData.fromJson(valid()..remove('target'));
    expect(s.target, CardTarget.singleEnemy);
  });
}
