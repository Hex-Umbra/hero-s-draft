import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';
import 'shipped_data.dart';
import 'test_portal.dart';

/// L'animation d'un décor de lieu (biomes, vague 5, V21, M107).
const _forest = 'assets/data/locations/forest';
const _sheet = '$_forest/combat_anim.png';

/// Une animation de poses de 10 × 5, [extra] fusionné par-dessus ; une clé
/// nulle en est retirée.
Map<String, dynamic> _animation([Map<String, dynamic> extra = const {}]) => {
      for (final MapEntry(:key, :value) in {
        'at': [4, 6],
        'size': [10, 5],
        'loop': [
          [0, 400],
          [2, 100],
          [0, 500],
        ],
        ...extra,
      }.entries)
        key: ?value,
    };

/// Le début d'un PNG de [width] × [height] : sa signature et son en-tête.
Uint8List _png(int width, int height) {
  final bytes = ByteData(33)
    ..setUint32(0, 0x89504E47)
    ..setUint32(4, 0x0D0A1A0A)
    ..setUint32(8, 13)
    ..setUint32(12, 0x49484452)
    ..setUint32(16, width)
    ..setUint32(20, height);
  return bytes.buffer.asUint8List();
}

/// Un boss du lieu [place].
String _bossOf(String place) => jsonEncode({
      'name_fr': 'Boss',
      'name_en': 'Boss',
      'boss': place,
      'maxHp': 10,
      'baseDamage': 1,
      'spritePath': 'boss.png',
      'shadowPath': 'boss_shadow.png',
      'headPath': 'boss_head.png',
      'intents': [
        {
          'effects': [
            {'type': 'damage', 'value': 1, 'target': 'hero'},
          ],
        },
      ],
    });

/// Un jeu réduit à deux lieux et à leurs boss : [animations] dans le fichier de
/// la forêt, [sheets] dans son dossier.
FakeBundle _bundle({
  Object? animations,
  Map<String, Uint8List> sheets = const {},
}) =>
    FakeBundle(
      {
        'assets/data/xp_curve.json': '{"xpPerLevelByAct":[100]}',
        'assets/data/effect_icons.json': '{}',
        'assets/data/encounters.json': jsonEncode(
          shippedEncounterRulesJson(
            loop: {
              'order': ['forest', 'dungeon'],
            },
          ),
        ),
        '$_forest/combat.png': '',
        '$_forest/location.json': jsonEncode({
          'name_fr': 'Forêt',
          'name_en': 'Forest',
          'animations': ?animations,
          'portal': testPortal(),
        }),
        'assets/data/locations/dungeon/combat.png': '',
        'assets/data/locations/dungeon/location.json': jsonEncode({
          'name_fr': 'Donjon',
          'name_en': 'Dungeon',
          'portal': testPortal(),
        }),
        'assets/data/enemies/cornu/enemy.json': _bossOf('forest'),
        'assets/data/enemies/geolier/enemy.json': _bossOf('dungeon'),
      },
      binaries: sheets,
    );

Future<String> _refusalOf(FakeBundle bundle) async {
  try {
    await loadGameDataRegistry(bundle);
  } on Exception catch (e) {
    return e.toString();
  }
  fail('le chargement aurait dû être refusé');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la planche et sa boucle se lisent, pour l écran qui les porte',
      () async {
    final registry = await loadGameDataRegistry(_bundle(
      animations: {'combat': _animation()},
      sheets: {_sheet: _png(30, 5)},
    ));
    final forest = registry.locations.locations.last;
    final (:sheetPath, :animation) = forest.animationFor(DecorScreen.combat)!;

    expect(sheetPath, _sheet);
    expect((animation.left, animation.top), (4, 6));
    expect((animation.poseWidth, animation.poseHeight), (10, 5));
    expect(animation.loop, [
      (pose: 0, ms: 400),
      (pose: 2, ms: 100),
      (pose: 0, ms: 500),
    ]);
    expect(forest.animationFor(DecorScreen.rest), isNull);
  });

  test('sans animation, un lieu se charge comme avant', () async {
    final registry = await loadGameDataRegistry(_bundle());

    expect(
      registry.locations.locations.last.animationFor(DecorScreen.combat),
      isNull,
    );
  });

  test('la boucle tient chaque pose sa durée, puis reprend du début', () {
    final animation = DecorAnimation.fromJson(_animation());

    expect(animation.durationMs, 1000);
    for (final (ms, pose) in [
      (0.0, 0),
      (399.9, 0),
      (400.0, 2),
      (499.9, 2),
      (500.0, 0),
      (999.9, 0),
      (1000.0, 0),
      (1450.0, 2),
      (60450.0, 2),
    ]) {
      expect(animation.poseAt(ms), pose, reason: '$ms ms');
    }
  });

  test('le boss vaincu, la fermeture se joue une fois et tient sa fin', () {
    final animation = DecorAnimation.fromJson(_animation({
      'closing': [
        [1, 90],
        [2, 90],
      ],
    }));

    for (final (ms, pose) in [(0.0, 1), (89.9, 1), (90.0, 2), (60450.0, 2)]) {
      expect(animation.closedPoseAt(ms), pose, reason: '$ms ms');
    }
  });

  test('sans fermeture, la boucle continue', () {
    final animation = DecorAnimation.fromJson(_animation());

    expect(animation.closedPoseAt(1450), animation.poseAt(1450));
  });

  test('les poses se comptent de gauche à droite, puis rang après rang', () {
    final animation = DecorAnimation.fromJson(_animation());

    expect(animation.cornerOf(2, sheetWidth: 30), (20, 0));
    expect(animation.cornerOf(2, sheetWidth: 20), (0, 5));
    expect(animation.cornerOf(3, sheetWidth: 20), (10, 5));
  });

  test('la planche sans la boucle, ou la boucle sans la planche, est refusée',
      () async {
    final sheetOnly = await _refusalOf(_bundle(sheets: {_sheet: _png(30, 5)}));
    expect(sheetOnly, contains('1 erreur(s)'));
    expect(sheetOnly, contains(_sheet));
    expect(sheetOnly, contains('animations.combat'));

    final loopOnly =
        await _refusalOf(_bundle(animations: {'combat': _animation()}));
    expect(loopOnly, contains('1 erreur(s)'));
    expect(loopOnly, contains('combat_anim.png manquant'));
  });

  test('l animation d un écran sans décor est refusée', () async {
    final message = await _refusalOf(_bundle(
      animations: {'rest': _animation()},
      sheets: {'$_forest/rest_anim.png': _png(30, 5)},
    ));

    expect(message, contains('1 erreur(s)'));
    expect(message, contains('rest.png'));
  });

  test('une planche qui ne se découpe pas en poses, ou sans la pose demandée, '
      'est refusée', () async {
    for (final (label, bytes, fragment) in [
      ('largeur', _png(35, 5), '35 × 5'),
      ('hauteur', _png(30, 7), '30 × 7'),
      ('vide', _png(0, 0), '0 × 0'),
      ('deux poses', _png(20, 5), 'pose 2'),
      ('pas un PNG', Uint8List(40), 'PNG'),
      ('tronquée', Uint8List(3), 'PNG'),
    ]) {
      final message = await _refusalOf(_bundle(
        animations: {'combat': _animation()},
        sheets: {_sheet: bytes},
      ));

      expect(message, contains('1 erreur(s)'), reason: label);
      expect(message, contains(_sheet), reason: label);
      expect(message, contains(fragment), reason: label);
    }
  });

  test('une fermeture qui demande une pose absente est refusée', () async {
    final message = await _refusalOf(_bundle(
      animations: {
        'combat': _animation({
          'closing': [
            [3, 90],
          ],
        }),
      },
      sheets: {_sheet: _png(30, 5)},
    ));

    expect(message, contains('1 erreur(s)'));
    expect(message, contains('pose 3'));
  });

  test('un bloc fautif est refusé, sa clé nommée', () async {
    for (final (animations, fragment) in <(Object, String)>[
      ('oeil', 'animations'),
      (<String, dynamic>{}, 'animations'),
      ({'cave': _animation()}, 'cave'),
      ({'combat': 3}, 'animations.combat'),
      ({'combat': _animation({'fps': 12})}, 'fps'),
      for (final key in ['at', 'size', 'loop'])
        ({'combat': _animation({key: null})}, '`$key`'),
      ({'combat': _animation({'at': [4]})}, '`at`'),
      ({'combat': _animation({'at': [-1, 0]})}, '`at`'),
      ({'combat': _animation({'size': [0, 5]})}, '`size`'),
      ({'combat': _animation({'at': [631, 0]})}, 'hors du décor'),
      ({'combat': _animation({'at': [0, 356]})}, 'hors du décor'),
      ({'combat': _animation({'loop': <Object>[]})}, '`loop`'),
      ({'combat': _animation({'loop': [[0]]})}, '`loop`'),
      ({'combat': _animation({'loop': [[-1, 100]]})}, '`loop`'),
      ({'combat': _animation({'loop': [[0, 0]]})}, '`loop`'),
      ({'combat': _animation({'loop': [[0, 1.5]]})}, '`loop`'),
      ({'combat': _animation({'closing': <Object>[]})}, '`closing`'),
      ({'combat': _animation({'closing': [[-1, 90]]})}, '`closing`'),
    ]) {
      final message = await _refusalOf(_bundle(
        animations: animations,
        sheets: {_sheet: _png(30, 5)},
      ));

      expect(message, contains('1 erreur(s)'), reason: '$animations');
      expect(message, contains('$_forest/location.json'),
          reason: '$animations');
      expect(message, contains(fragment), reason: '$animations');
    }
  });

  test('un cadre au bord du décor est admis', () {
    final animation = DecorAnimation.fromJson(_animation({'at': [630, 355]}));

    expect((animation.left, animation.top), (630, 355));
  });
}
