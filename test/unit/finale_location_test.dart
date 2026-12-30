import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/decor_layers.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/portal_look.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';
import 'shipped_data.dart';
import 'test_portal.dart';

/// Le lieu de la finale (biomes, vague 6, W1, W4, W6) : hors de la boucle, à un
/// seul boss, au décor composé selon la run.
const _locations = 'assets/data/locations';
const _loop = ['forest', 'dungeon'];

Map<String, dynamic> _enemy(Map<String, dynamic> extra) => {
      'name_fr': 'Ombre',
      'name_en': 'Shade',
      'maxHp': 10,
      'baseDamage': 1,
      'spritePath': 'ombre.png',
      'shadowPath': 'ombre_shadow.png',
      'intents': [
        {
          'effects': [
            {'type': 'damage', 'value': 1, 'target': 'hero'},
          ],
        },
      ],
      ...extra,
    };

String _bossOf(String place) =>
    jsonEncode(_enemy({'boss': place, 'headPath': 'tete.png'}));

/// Un boss qu'est devenu un héros de la classe [heroClass].
String _heirOf(String heroClass, {String place = 'void'}) => jsonEncode(_enemy({
      'boss': place,
      'headPath': 'tete.png',
      'heirOf': heroClass,
      'taken': {
        'path': 'pris.png',
        'threads': [
          for (var i = 0; i < 7; i++) [i / 10, 0.5],
        ],
      },
    }));

/// Les classes du jeu d'essai.
final Map<String, String> _classes = {
  for (final id in ['mage', 'paladin'])
    'assets/data/classes/$id/class.json': jsonEncode({
      'name_fr': id,
      'name_en': id,
      'classCard': 'carte.png',
      'combatSprite': 'corps.png',
      'combatShadow': 'ombre.png',
      'maxHp': 100,
      'maxMana': 3,
      'mightTargets': ['attack'],
      'skills': <String>[],
    }),
};

/// Le boss qu'est devenue chacune de ces classes.
final Map<String, String> _heirs = {
  for (final id in ['mage', 'paladin'])
    'assets/data/enemies/ancien_$id/enemy.json': _heirOf(id),
};

String _creature({required int tier, List<String> locations = const ['void']}) =>
    jsonEncode(_enemy({'tier': tier, 'locations': locations}));

/// Une pièce de [side] pixels de côté, au coin ([side], 0).
Map<String, dynamic> _piece(int side) => {
      'at': [side, 0],
      'size': [side, side],
    };

/// Les calques des biomes [order], une place par biome.
Map<String, dynamic> _layers(List<String> order) => {
      for (final (b, biome) in order.indexed)
        biome: [
          for (final (p, _) in order.indexed)
            {
              'shadow': _piece(10 * b + p + 1),
              'statue': _piece(100 + 10 * b + p),
            },
        ],
    };

/// Les fichiers des pièces de [order].
Map<String, String> _pieceFiles(List<String> order) => {
      for (final biome in order)
        for (final (p, _) in order.indexed)
          for (final kind in ['ombre', 'statue'])
            '$_locations/void/pieces/${biome}_${p + 1}_$kind.png': '',
    };

Map<String, dynamic> _finale([Map<String, dynamic> extra = const {}]) => {
      'location': 'void',
      'levelBonus': 2,
      'summitNodes': 1,
      'promotionCap': 5,
      'score': {
        'finalBoss': 1000,
        'loop': 1000,
        'boss': 100,
        'elite': 25,
        'enemy': 5,
      },
      ...extra,
    };

/// Deux lieux en boucle et celui de la finale, un boss chacun, et une créature
/// de la finale au tier 1. [extra] s'y ajoute ou le remplace, [without] en
/// retire des fichiers.
FakeBundle _bundle({
  bool withFinale = true,
  Map<String, dynamic>? layers,
  Map<String, String> extra = const {},
  Set<String> without = const {},
}) =>
    FakeBundle(
      {
        'assets/data/xp_curve.json': '{"xpPerLevelByAct":[100]}',
        'assets/data/effect_icons.json': '{}',
        'assets/data/tier_marks/tier_1.png': '',
        'assets/data/tier_marks/tier_2.png': '',
        'assets/data/tier_marks/tier_3.png': '',
        'assets/data/encounters.json': jsonEncode(shippedEncounterRulesJson(
          loop: {'order': _loop},
          finale: withFinale ? _finale() : null,
        )),
        for (final id in [..._loop, 'void']) ...{
          '$_locations/$id/combat.png': '',
          '$_locations/$id/location.json': jsonEncode({
            'name_fr': id,
            'name_en': id,
            'portal': testPortal(),
            if (id == 'void') 'layers': ?layers,
          }),
          'assets/data/enemies/boss_$id/enemy.json': _bossOf(id),
        },
        'assets/data/enemies/ombre/enemy.json': _creature(tier: 1),
        ...extra,
      }..removeWhere((path, _) => without.contains(path)),
    );

Future<String> _refusalOf(FakeBundle bundle) async {
  try {
    await loadGameDataRegistry(bundle);
  } on Exception catch (e) {
    return e.toString();
  }
  fail('le chargement aurait dû être refusé');
}

/// Tous les ordres de [items].
List<List<String>> _permutations(List<String> items) => items.isEmpty
    ? [[]]
    : [
        for (final first in items)
          for (final rest in _permutations([
            for (final item in items)
              if (item != first) item,
          ]))
            [first, ...rest],
      ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('le bloc finale des règles', () {
    EncounterRulesData read(Object? finale) => EncounterRulesData.fromJson({
          ...shippedEncounterRulesJson(loop: {'order': _loop}),
          'finale': finale,
        });

    test('il est facultatif, et se lit', () {
      expect(shippedEncounterRules(loop: {'order': _loop}).finale, isNull);

      final finale = read(_finale()).finale!;
      expect(
        (
          finale.location,
          finale.levelBonus,
          finale.summitNodes,
          finale.promotionCap,
        ),
        ('void', 2, 1, 5),
      );
      final score = finale.score;
      expect(
        [score.finalBoss, score.loop, score.boss, score.elite, score.enemy],
        [1000, 1000, 100, 25, 5],
      );
    });

    test('un bloc fautif est refusé, sa clé nommée', () {
      for (final (finale, key) in <(Object?, String)>[
        (null, 'finale'),
        (_finale({'location': ''}), 'finale.location'),
        (_finale({'location': 'forest'}), 'finale.location'),
        (_finale({'levelBonus': -1}), 'finale.levelBonus'),
        (_finale({'summitNodes': 0}), 'finale.summitNodes'),
        (_finale({'promotionCap': 0}), 'finale.promotionCap'),
        (_finale({'score': 3}), 'finale.score'),
        (_finale({'score': {'boss': 100}}), 'finale.score'),
        (_finale({'portal': 1}), 'portal'),
      ]) {
        expect(
          () => read(finale),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', contains(key))),
          reason: '$finale',
        );
      }
    });
  });

  group('le lieu de la finale au chargement', () {
    test('un lieu de la finale se charge hors de l ordre', () async {
      final registry = await loadGameDataRegistry(_bundle());

      expect(registry.encounterRules!.loop.order, _loop);
      expect(
        [for (final location in registry.locations.locations) location.id],
        ['dungeon', 'forest', 'void'],
      );
    });

    test('un dossier que rien ne nomme reste une faute', () async {
      final message = await _refusalOf(_bundle(withFinale: false));

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('$_locations/void'));
    });

    test('une finale sans dossier est une faute', () async {
      final message = await _refusalOf(_bundle(
        without: {
          '$_locations/void/combat.png',
          '$_locations/void/location.json',
          'assets/data/enemies/boss_void/enemy.json',
        },
      ));

      expect(message, contains('"finale.location" sans dossier'));
    });

    test('la finale a exactement un boss', () async {
      final none = await _refusalOf(_bundle(
        without: {'assets/data/enemies/boss_void/enemy.json'},
      ));
      expect(none, contains('1 erreur(s)'));
      expect(none, contains('$_locations/void : aucun boss'));

      final two = await _refusalOf(_bundle(
        extra: {'assets/data/enemies/second/enemy.json': _bossOf('void')},
      ));
      expect(two, contains('1 erreur(s)'));
      expect(two, allOf(contains('boss_void'), contains('second')));

      // Un lieu de la boucle en porte autant qu'il veut.
      await loadGameDataRegistry(_bundle(
        extra: {'assets/data/enemies/second/enemy.json': _bossOf('forest')},
      ));
    });

    test('un héros vainqueur y est boss, à côté de celui d avant toute victoire',
        () async {
      final registry = await loadGameDataRegistry(_bundle(extra: {
        ..._classes,
        ..._heirs,
      }));

      expect(registry.finalBossOf('mage')!.id, 'ancien_mage');
      expect(registry.finalBossOf('paladin')!.id, 'ancien_paladin');
      expect(registry.finalBossOf(null)!.id, 'boss_void');
    });

    test('une classe sans héritier refuse de charger, un héritier sans classe '
        'aussi', () async {
      final missing = await _refusalOf(_bundle(
        extra: {..._classes, ..._heirs},
        without: {'assets/data/enemies/ancien_paladin/enemy.json'},
      ));
      expect(missing, contains('1 erreur(s)'));
      expect(missing, contains('la classe `paladin` n\'a pas son boss'));

      final orphan = await _refusalOf(_bundle(
        extra: {..._classes, ..._heirs},
        without: {'assets/data/classes/paladin/class.json'},
      ));
      expect(orphan, contains('1 erreur(s)'));
      expect(orphan, contains('`paladin`, dans `heirOf`, est une classe inconnue'));
    });

    test('un héritier hors de la finale, d une classe inconnue ou en double est '
        'refusé ; deux boss sans classe aussi', () async {
      const file = 'assets/data/enemies/ancien/enemy.json';
      const mage = 'assets/data/enemies/ancien_mage/enemy.json';
      for (final (extra, without, named) in <(
        Map<String, String>,
        Set<String>,
        String,
      )>[
        (
          {mage: _heirOf('mage', place: 'forest')},
          const {},
          'boss de la finale',
        ),
        ({file: _heirOf('barde')}, const {}, 'classe inconnue'),
        ({file: _heirOf('mage')}, const {}, 'a déjà son boss'),
        ({file: _bossOf('void')}, const {}, 'un seul boss sans `heirOf`'),
        (
          const {},
          const {'assets/data/enemies/boss_void/enemy.json'},
          'aucun trouvé',
        ),
      ]) {
        final message = await _refusalOf(
          _bundle(
            extra: {..._classes, ..._heirs, ...extra},
            without: without,
          ),
        );
        expect(message, contains('1 erreur(s)'), reason: named);
        expect(message, contains(named));
      }
    });

    test('une finale sans créature à elle est une faute', () async {
      final message = await _refusalOf(
        _bundle(without: {'assets/data/enemies/ombre/enemy.json'}),
      );

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('aucun ennemi de la finale'));
    });

    test('ses créatures ne masquent pas un trou de l échelle des tiers',
        () async {
      final message = await _refusalOf(_bundle(extra: {
        for (final tier in [1, 3])
          'assets/data/enemies/rat_$tier/enemy.json':
              _creature(tier: tier, locations: ['forest']),
        'assets/data/enemies/ombre/enemy.json': _creature(tier: 2),
      }));

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('tier 2'));
    });
  });

  group('le décor par calques', () {
    test('une pièce du décor manquante ou de trop est une faute', () async {
      final pieces = _pieceFiles(_loop);
      final layers = _layers(_loop);
      await loadGameDataRegistry(_bundle(layers: layers, extra: pieces));

      const missing = '$_locations/void/pieces/forest_2_ombre.png';
      final short = await _refusalOf(
        _bundle(layers: layers, extra: pieces, without: {missing}),
      );
      expect(short, contains('1 erreur(s)'));
      expect(short, contains(missing));

      for (final extra in [
        '$_locations/void/pieces/forest_3_ombre.png',
        '$_locations/void/autres/forest_1_ombre.png',
      ]) {
        final message = await _refusalOf(
          _bundle(layers: layers, extra: {...pieces, extra: ''}),
        );
        expect(message, contains('1 erreur(s)'), reason: extra);
        expect(message, contains(extra));
      }

      expect(
        await _refusalOf(_bundle(extra: {missing: ''})),
        contains(missing),
      );
    });

    test('les calques figurent les biomes de l ordre, tous et eux seuls',
        () async {
      for (final biomes in [
        ['forest'],
        ['forest', 'grenier'],
        [..._loop, 'void'],
      ]) {
        final message = await _refusalOf(
          _bundle(layers: _layers(biomes), extra: _pieceFiles(biomes)),
        );

        expect(message, contains('1 erreur(s)'), reason: '$biomes');
        expect(message, contains('`layers`'), reason: '$biomes');
      }
    });

    test('les statues suivent l ordre des lieux visités, sur les ombres', () {
      const biomes = ['bois', 'tombes', 'geole', 'braises', 'fosse'];
      final layers = DecorLayers.fromJson(_layers(biomes));
      final orders = _permutations(biomes);
      expect(orders, hasLength(120));

      final seen = <String>{};
      for (final order in orders) {
        final pieces = layers.piecesFor(order, root: 'vide');
        expect(
          [for (final piece in pieces) piece.path],
          [
            for (final kind in ['ombre', 'statue'])
              for (final (place, biome) in order.indexed)
                'vide/pieces/${biome}_${place + 1}_$kind.png',
          ],
        );
        // Chaque cadre est celui de sa pièce : sa largeur la désigne.
        expect(
          [for (final piece in pieces) piece.frame.width],
          [
            for (final (p, b) in order.indexed) 10 * biomes.indexOf(b) + p + 1,
            for (final (p, b) in order.indexed) 100 + 10 * biomes.indexOf(b) + p,
          ],
        );
        seen.add([for (final piece in pieces) piece.path].join());
      }
      expect(seen, hasLength(120));
    });

    test('sans lieu visité, le fond reste nu', () {
      expect(
        DecorLayers.fromJson(_layers(_loop)).piecesFor(const [], root: 'vide'),
        isEmpty,
      );
    });

    test('un bloc fautif est refusé, sa place nommée', () {
      Map<String, dynamic> broken(Object? place) => {
            'forest': [place],
          };
      final good = _piece(10);
      for (final (json, named) in <(Object?, String)>[
        (null, 'layers'),
        (<String, dynamic>{}, 'layers'),
        ({'forest': <Object>[]}, 'layers.forest'),
        (broken({'shadow': good}), 'statue'),
        (broken({'shadow': good, 'statue': good, 'x': good}), 'layers.forest'),
        (broken({'shadow': good, 'statue': 3}), 'statue'),
        (broken({'shadow': good, 'statue': {...good, 'z': 1}}), 'statue'),
        (
          broken({
            'shadow': good,
            'statue': {
              'at': [635, 0],
              'size': [10, 10],
            },
          }),
          'hors du décor',
        ),
      ]) {
        expect(
          () => DecorLayers.fromJson(json),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', contains(named))),
          reason: '$json',
        );
      }
    });
  });

  group('l ouverture d un lieu', () {
    test('elle se lit', () {
      final look = PortalLook.fromJson(testPortal());

      expect((look.light, look.shade), (0xFFD6E284, 0xFF183A38));
      for (final edge in [look.leftEdge, look.rightEdge, look.crack]) {
        expect(edge, hasLength(PortalLook.edgeCount));
      }
      expect(look.shards.single, (
        angle: 4.25,
        distance: 1.6,
        color: 0xFF12302F,
        size: 3,
        phase: 0.2,
        sway: 2.4,
      ));
    });

    test('un lieu sans elle ne se charge pas', () async {
      final message = await _refusalOf(_bundle(extra: {
        '$_locations/forest/location.json':
            '{"name_fr":"Forêt","name_en":"Forest"}',
      }));

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('$_locations/forest/location.json'));
      expect(message, contains('`portal`'));
    });

    test('un bloc fautif est refusé, sa clé nommée', () {
      for (final (extra, named) in <(Map<String, dynamic>, String)>[
        ({'light': null}, 'portal'),
        ({'glow': 1}, 'portal'),
        ({'light': 'vert'}, 'portal.light'),
        ({'shade': '#12'}, 'portal.shade'),
        ({'edges': <String, dynamic>{}}, 'portal.edges'),
        (
          {
            'edges': {
              ...testPortal()['edges'] as Map<String, dynamic>,
              'crack': [0.1],
            },
          },
          'portal.edges.crack',
        ),
        ({'shards': <Object>[]}, 'portal.shards'),
        ({'shards': [[1, 1, '#12302f', 0, 0.2, 1]]}, 'portal.shards'),
        ({'shards': [[1, 1, 'vert', 1, 0.2, 1]]}, 'portal.shards'),
      ]) {
        expect(
          () => PortalLook.fromJson(testPortal(extra)),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', contains(named))),
          reason: '$extra',
        );
      }
    });
  });
}
