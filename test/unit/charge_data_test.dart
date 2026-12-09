import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Un fichier de charge livré, tel que le disque le porte (id compris).
Map<String, dynamic> _file(String id) =>
    jsonDecode(File('assets/data/charges/$id.json').readAsStringSync())
        as Map<String, dynamic>;

/// Le fichier [id] livré, modifié par [edit].
Map<String, dynamic> _with(
  String id,
  void Function(Map<String, dynamic> json) edit,
) {
  final json = _file(id);
  edit(json);
  return json;
}

/// Le cas [cas] : [json] doit être refusé, et le message doit nommer [key].
void _refused(String cas, Map<String, dynamic> json, String key) {
  expect(
    () => ChargeData.fromJson(json),
    throwsA(
      isA<FormatException>().having((e) => e.message, 'message', contains(key)),
    ),
    reason: '$cas : attendu un refus qui nomme "$key"',
  );
}

void main() {
  test('une valeur inconnue ou interdite est refusee, nommee', () {
    final cas = <(String, Map<String, dynamic>, String)>[
      ('une cle inconnue', _with('freeze', (j) => j['foo'] = 1), 'foo'),
      (
        'une sorte de rupture inconnue',
        _with('freeze', (j) => (j['rupture'] as Map)['kind'] = 'stun'),
        'stun',
      ),
      (
        'un jeton inconnu',
        _with('freeze', (j) => j['description_fr'] = 'Inflige {damage}.'),
        'damage',
      ),
      (
        'un jeton d une autre sorte que la rupture du texte',
        _with('freeze', (j) => j['description_fr'] = 'Inflige {percent}.'),
        'percent',
      ),
      (
        'un jeton inconnu dans la phrase courte, qui passe par la meme liste',
        _with('shock', (j) => j['summary_fr'] = 'Inflige {damage}.'),
        'damage',
      ),
      (
        'skipAction comme rupture du heros, faute de heroRupture',
        _with('freeze', (j) {
          j.remove('heroRupture');
          j.remove('heroDescription_fr');
          j.remove('heroDescription_en');
        }),
        'heroRupture',
      ),
      (
        'une heroRupture qui vaut skipAction : l erreur nomme cette cle-la',
        _with('freeze', (j) => j['heroRupture'] = {'kind': 'skipAction'}),
        '"heroRupture" skipAction',
      ),
    ];
    for (final (nom, json, key) in cas) {
      _refused(nom, json, key);
    }

    final accepted = ChargeData.fromJson(_file('freeze'));
    expect(accepted.ruptureFor(ChargeBearer.hero).kind, RuptureKind.weakenDealt,
        reason: 'la rupture du heros livree du Gel est acceptee');
  });

  test('un nombre hors de ses bornes est refuse, nomme', () {
    final cas = <(String, Map<String, dynamic>, String)>[
      for (final key in ['threshold', 'bossThreshold', 'heroThreshold'])
        ('un seuil inferieur a 1 : $key', _with('freeze', (j) => j[key] = 0), key),
      (
        'une montee negative',
        _with('freeze', (j) => j['thresholdGrowth'] = -1),
        'thresholdGrowth',
      ),
      ('un declin negatif', _with('freeze', (j) => j['decay'] = -1), 'decay'),
      for (final percent in [0, 101])
        (
          'heroRupture.percent a $percent',
          _with('freeze',
              (j) => (j['heroRupture'] as Map)['percent'] = percent),
          'percent',
        ),
      (
        'bonusPerPoint a 0',
        _with('shock', (j) => (j['rupture'] as Map)['bonusPerPoint'] = 0),
        'bonusPerPoint',
      ),
      (
        'damagePerPoint negatif',
        _with('burn', (j) => (j['rupture'] as Map)['damagePerPoint'] = -1),
        'damagePerPoint',
      ),
      for (final percent in [-1, 101])
        (
          'belowThresholdPercent a $percent, hors de [0, 100]',
          _with('shock', (j) => j['belowThresholdPercent'] = percent),
          'belowThresholdPercent',
        ),
      (
        'un seuil de Feu de 2',
        _with('burn', (j) => j['threshold'] = 2),
        'threshold',
      ),
      (
        'un seuil du boss d un Feu de 2, meme regle',
        _with('burn', (j) => j['bossThreshold'] = 2),
        'bossThreshold',
      ),
      (
        'un seuil du heros d un Feu de 2, meme regle',
        _with('burn', (j) => j['heroThreshold'] = 2),
        'heroThreshold',
      ),
    ];
    for (final (nom, json, key) in cas) {
      _refused(nom, json, key);
    }

    expect(ChargeData.fromJson(_file('burn')).threshold, 3,
        reason: 'un seuil de Feu de 3 est accepte');
  });

  test('une cle absente, en trop ou incoherente avec les autres est refusee, '
      'nommee', () {
    final cas = <(String, Map<String, dynamic>, String)>[
      (
        'un nom sans sa paire _en',
        _with('freeze', (j) => j.remove('name_en')),
        'name_en',
      ),
      (
        'une description sans sa paire _fr',
        _with('freeze', (j) => j.remove('description_fr')),
        'description_fr',
      ),
      (
        'une phrase courte sans sa paire _en',
        _with('burn', (j) => j.remove('summary_en')),
        'summary_en',
      ),
      (
        'un parametre d une autre sorte',
        _with('burn', (j) => (j['rupture'] as Map)['bonusPerPoint'] = 2),
        'bonusPerPoint',
      ),
      (
        'un parametre de sa sorte absent',
        _with('burn', (j) => (j['rupture'] as Map).remove('explosionDamage')),
        'explosionDamage',
      ),
      (
        'belowThresholdPercent absent pour explode',
        _with('burn', (j) => j.remove('belowThresholdPercent')),
        'belowThresholdPercent',
      ),
      (
        'belowThresholdPercent absent pour amplifyHits',
        _with('shock', (j) => j.remove('belowThresholdPercent')),
        'belowThresholdPercent',
      ),
      (
        'belowThresholdPercent pour une autre sorte',
        _with('freeze', (j) => j['belowThresholdPercent'] = 50),
        'belowThresholdPercent',
      ),
      (
        'explode au moment threshold',
        _with('burn', (j) => j['breaksOn'] = 'threshold'),
        'breaksOn',
      ),
      (
        'une rupture qui dure au moment bearerTurn',
        _with('freeze', (j) => j['breaksOn'] = 'bearerTurn'),
        'breaksOn',
      ),
      (
        'brokenName_fr absent pour une rupture qui dure',
        _with('freeze', (j) => j.remove('brokenName_fr')),
        'brokenName',
      ),
      (
        'brokenName absent pour une rupture qui dure',
        _with('shock', (j) {
          j.remove('brokenName_fr');
          j.remove('brokenName_en');
        }),
        'brokenName',
      ),
      (
        'brokenName pour explode',
        _with('burn', (j) {
          j['brokenName_fr'] = 'Brûlé';
          j['brokenName_en'] = 'Burned';
        }),
        'brokenName',
      ),
      (
        'heroDescription absente malgre heroRupture',
        _with('freeze', (j) {
          j.remove('heroDescription_fr');
          j.remove('heroDescription_en');
        }),
        'heroDescription',
      ),
      (
        'heroDescription sans heroRupture',
        _with('burn', (j) {
          j['heroDescription_fr'] = 'Sur vous';
          j['heroDescription_en'] = 'On you';
        }),
        'heroDescription',
      ),
      (
        'heroDescription sans sa paire _en',
        _with('freeze', (j) => j.remove('heroDescription_en')),
        'heroDescription',
      ),
    ];
    for (final (nom, json, key) in cas) {
      _refused(nom, json, key);
    }
  });

  test('le seuil de depart par porteur', () {
    final freeze = ChargeData.fromJson(_file('freeze'));
    expect(freeze.startThreshold(ChargeBearer.enemy), 3);
    expect(freeze.startThreshold(ChargeBearer.boss), 6);
    expect(freeze.startThreshold(ChargeBearer.hero), 5);
    expect(freeze.ruptureFor(ChargeBearer.hero).kind, RuptureKind.weakenDealt);
    expect(freeze.ruptureFor(ChargeBearer.enemy).kind, RuptureKind.skipAction);

    final shock = ChargeData.fromJson(_file('shock'));
    for (final bearer in ChargeBearer.values) {
      expect(shock.startThreshold(bearer), 3);
    }
  });

  test('les jetons se remplissent, belowValue compris, la demie vers le haut',
      () {
    final burn = ChargeData.fromJson(_file('burn'));
    final fr = burn.describe('fr');
    expect(fr, contains('chaque tranche de 3 inflige 4 par point'));
    expect(fr, contains('12 dégâts et 1 Feu'));
    expect(fr, contains('le reste inflige 2 par point'));
    expect(burn.belowValue, 2);

    final shock = ChargeData.fromJson(_file('shock'));
    expect(shock.describe('en'), startsWith('Each hit taken deals +1 per point'));

    final odd = ChargeData.fromJson(
      _with('shock', (j) => (j['rupture'] as Map)['bonusPerPoint'] = 3),
    );
    expect(odd.belowValue, 2);
    expect(odd.describe('en'), startsWith('Each hit taken deals +2 per point'));

    expect(ChargeData.fromJson(_file('freeze')).belowValue, isNull);
    expect(halfUp(3, 50), 2);
    expect(halfUp(5, 50), 3);
    expect(halfUp(4, 50), 2);
  });

  test('ChargeCatalog : acces par id, ids, vide par defaut', () {
    final catalog = ChargeCatalog.of([
      for (final id in ['freeze', 'burn', 'shock']) ChargeData.fromJson(_file(id)),
    ]);
    expect(catalog['burn']!.id, 'burn');
    expect(catalog['unknown'], isNull);
    expect(catalog.isCharge('shock'), isTrue);
    expect(catalog.isCharge('poison'), isFalse);
    expect(catalog.ids, {'burn', 'freeze', 'shock'});
    expect(catalog.all, hasLength(3));
    expect(catalog.isEmpty, isFalse);
    expect(const ChargeCatalog.empty().isEmpty, isTrue);
  });

  test('chargeCatalogProvider rend le catalogue vide sans registre charge', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(chargeCatalogProvider).isEmpty, isTrue);
  });
}
