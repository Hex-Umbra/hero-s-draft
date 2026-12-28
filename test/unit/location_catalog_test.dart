import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';
import 'shipped_data.dart';
import 'test_portal.dart';

const _forest = 'assets/data/locations/forest';
const _dungeon = 'assets/data/locations/dungeon';

List<String> _keysOf(String folder) => [
      '$folder/combat.png',
      '$folder/location.json',
    ];

List<String> _forestKeys() => _keysOf(_forest);

/// Le fichier de la foret, [extra] fusionne par-dessus ; une cle nulle en est
/// retiree.
Map<String, dynamic> _forestFile([Map<String, dynamic> extra = const {}]) => {
      for (final MapEntry(:key, :value) in {
        'name_fr': 'Forêt',
        'name_en': 'Forest',
        'portal': testPortal(),
        ...extra,
      }.entries)
        key: ?value,
    };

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

/// Un ennemi ordinaire, sans biome.
final String _homeless = jsonEncode({
  ...jsonDecode(_bossOf('forest')) as Map<String, dynamic>,
}
  ..remove('boss')
  ..remove('headPath'));

/// Les regles de rencontre livrees, la boucle sur [order].
String _rulesWithLoop(List<String> order) => jsonEncode(
      shippedEncounterRulesJson(
        loop: {'order': order},
      ),
    );

/// Un jeu reduit a ses lieux : la foret et le donjon, un boss chacun. [extra]
/// s y ajoute ou le remplace, [without] en retire des fichiers.
FakeBundle _twoLocations({
  Map<String, String> extra = const {},
  Set<String> without = const {},
}) =>
    FakeBundle(
      {
        'assets/data/xp_curve.json': '{"xpPerLevelByAct":[100]}',
        'assets/data/effect_icons.json': '{}',
        'assets/data/encounters.json': _rulesWithLoop(['forest', 'dungeon']),
        '$_forest/combat.png': '',
        '$_forest/location.json': jsonEncode(_forestFile()),
        '$_dungeon/combat.png': '',
        '$_dungeon/location.json': jsonEncode({
          'name_fr': 'Donjon',
          'name_en': 'Dungeon',
          'portal': testPortal(),
        }),
        'assets/data/enemies/cornu/enemy.json': _bossOf('forest'),
        'assets/data/enemies/geolier/enemy.json': _bossOf('dungeon'),
        ...extra,
      }..removeWhere((path, _) => without.contains(path)),
    );

/// Le message du chargement refuse de [bundle].
Future<String> _refusalOf(FakeBundle bundle) async {
  try {
    await loadGameDataRegistry(bundle);
  } on Exception catch (e) {
    return e.toString();
  }
  fail('le chargement aurait du etre refuse');
}

Future<(int, int)> _sizeOf(String path) async {
  final bytes = await rootBundle.load(path);
  final codec = await ui.instantiateImageCodec(
    bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
  );
  final image = (await codec.getNextFrame()).image;
  final size = (image.width, image.height);
  image.dispose();
  codec.dispose();
  return size;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocationCatalog', () {
    test('la foret : son decor de combat', () {
      final catalog = LocationCatalog.fromAssetKeys(_forestKeys());

      expect(catalog.faults, isEmpty);
      final forest = catalog.locations.single;
      expect(forest.id, 'forest');
      expect(forest.decorFor(DecorScreen.combat), '$_forest/combat.png');
      expect(forest.decorFor(DecorScreen.rest), isNull);
    });

    test('aucun lieu est refuse', () {
      final catalog = LocationCatalog.fromAssetKeys(const []);

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains('aucun lieu'));
    });

    test('plusieurs lieux sont admis, chacun avec son decor, tries par id', () {
      final catalog = LocationCatalog.fromAssetKeys(
        [..._forestKeys(), ..._keysOf(_dungeon)],
      );

      expect(catalog.faults, isEmpty);
      expect(
        [for (final l in catalog.locations) (l.id, l.decorFor(DecorScreen.combat))],
        [
          ('dungeon', '$_dungeon/combat.png'),
          ('forest', '$_forest/combat.png'),
        ],
      );
    });

    test('chaque lieu fautif est nomme, parmi plusieurs', () {
      final catalog = LocationCatalog.fromAssetKeys(
        ['$_dungeon/combat.png', '$_forest/location.json'],
      );

      expect(catalog.faults, hasLength(2));
      expect(catalog.faults[0], contains('$_dungeon : location.json'));
      expect(catalog.faults[1], contains('$_forest : combat.png'));
    });

    test('un lieu sans combat.png est refuse', () {
      final catalog = LocationCatalog.fromAssetKeys(
        ['$_forest/location.json', '$_forest/rest.png'],
      );

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains(_forest));
      expect(catalog.faults.single, contains('combat.png'));
    });

    test('un nom de fichier inconnu est refuse, nomme : window_1.png, sky.png, '
        'combat.jpg, combat.PNG, lieu.json', () {
      const cases = {
        'window_1.png': ['window_1.png', 'nom de fichier inconnu'],
        'sky.png': ['sky.png'],
        'combat.jpg': ['combat.jpg'],
        'combat.PNG': ['combat.PNG'],
        'lieu.json': ['$_forest/lieu.json'],
      };
      for (final MapEntry(key: file, value: fragments) in cases.entries) {
        final catalog = LocationCatalog.fromAssetKeys(
          [..._forestKeys(), '$_forest/$file'],
        );

        expect(catalog.faults, hasLength(1), reason: file);
        for (final fragment in fragments) {
          expect(catalog.faults.single, contains(fragment), reason: file);
        }
      }
    });

    test('un dossier de lieu hors snake_case est refuse', () {
      final catalog = LocationCatalog.fromAssetKeys(
        _keysOf('assets/data/locations/Forest'),
      );

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains('Forest'));
    });

    test('rest.png depose habille le repos', () {
      final catalog = LocationCatalog.fromAssetKeys(
        [..._forestKeys(), '$_forest/rest.png'],
      );

      expect(catalog.faults, isEmpty);
      expect(
        catalog.locations.single.decorFor(DecorScreen.rest),
        '$_forest/rest.png',
      );
    });

    test('le chargement admet deux lieux, leurs decors et leurs noms reunis',
        () async {
      final registry = await loadGameDataRegistry(_twoLocations());

      expect(
        [
          for (final l in registry.locations.locations)
            (l.id, l.nameFr, l.nameEn, l.decorFor(DecorScreen.combat)),
        ],
        [
          ('dungeon', 'Donjon', 'Dungeon', '$_dungeon/combat.png'),
          ('forest', 'Forêt', 'Forest', '$_forest/combat.png'),
        ],
      );
    });

    test('un id identique au dossier est admis', () async {
      final registry = await loadGameDataRegistry(_twoLocations(extra: {
        '$_forest/location.json': jsonEncode(_forestFile({'id': 'forest'})),
      }));

      expect(registry.locations.locations.last.id, 'forest');
    });

    test('un lieu sans location.json est refuse, son dossier nomme', () async {
      final message = await _refusalOf(
        _twoLocations(without: {'$_forest/location.json'}),
      );

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('$_forest : location.json'));
    });

    test('un location.json fautif est refuse, son chemin et sa cle nommes : un '
        'nom absent ou vide, une cle inconnue, un id contraire au dossier',
        () async {
      for (final (extra, key) in [
        ({'name_fr': null}, 'name_fr'),
        ({'name_en': null}, 'name_en'),
        ({'name_fr': ''}, 'name_fr'),
        ({'name_en': 3}, 'name_en'),
        ({'boss': 'cornu'}, 'boss'),
        ({'id': 'dungeon'}, 'id'),
      ]) {
        final message = await _refusalOf(_twoLocations(extra: {
          '$_forest/location.json': jsonEncode(_forestFile(extra)),
        }));

        expect(message, contains('1 erreur(s)'), reason: '$extra');
        expect(message, contains('$_forest/location.json'), reason: '$extra');
        expect(message, contains('"$key"'), reason: '$extra');
      }
    });

    test('un biome de l ordre sans dossier fait echouer le chargement, nomme',
        () async {
      final message = await _refusalOf(_twoLocations(extra: {
        'assets/data/encounters.json':
            _rulesWithLoop(['forest', 'dungeon', 'hell']),
      }));

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('`hell`'));
    });

    test('un ennemi ordinaire sans biome fait echouer le chargement, nomme',
        () async {
      final message = await _refusalOf(_twoLocations(extra: {
        'assets/data/tier_marks/tier_1.png': '',
        'assets/data/enemies/rat/enemy.json': _homeless,
      }));

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('assets/data/enemies/rat/enemy.json'));
      expect(message, contains('`locations`'));
    });

    test('un trou dans l echelle des tiers est refuse, le tier nomme (K4)',
        () async {
      final message = await _refusalOf(_twoLocations(extra: {
        'assets/data/enemies/errant/enemy.json': jsonEncode({
          ...jsonDecode(_homeless) as Map<String, dynamic>,
          'locations': ['forest'],
          'tier': 2,
        }),
      }));

      expect(message, contains('tier 1'));
    });

    test('un autre fichier non PNG fait echouer le chargement, nomme',
        () async {
      final message = await _refusalOf(
        _twoLocations(extra: {'$_forest/notes.txt': ''}),
      );

      expect(message, contains('1 erreur(s)'));
      expect(message, contains('$_forest/notes.txt'));
    });

    // 🔒 M5 : chaque biome a ses boss.
    test('un lieu sans boss reste refuse, parmi plusieurs, lui seul nomme',
        () async {
      for (final (boss, orphan, other) in [
        ('geolier', _dungeon, _forest),
        ('cornu', _forest, _dungeon),
      ]) {
        final message = await _refusalOf(
          _twoLocations(without: {'assets/data/enemies/$boss/enemy.json'}),
        );

        expect(message, contains('$orphan : aucun boss'));
        expect(message, isNot(contains(other)));
      }
    });

    test(
        'la foret livree porte ses noms, son decor a la taille de B74',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final forest =
          registry.locations.locations.firstWhere((l) => l.id == 'forest');

      expect((forest.nameFr, forest.nameEn), ('La Forêt', 'The Forest'));
      expect(
        await _sizeOf(forest.decorFor(DecorScreen.combat)!),
        (640, 360),
      );
    });
  });
}
