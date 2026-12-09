import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';

const _forest = 'assets/data/locations/forest';

List<String> _forestKeys() => [
      '$_forest/combat.png',
    ];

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
      final catalog = LocationCatalog.fromAssetKeys(['$_forest/combat.png']);

      expect(catalog.faults, isEmpty);
      final forest = catalog.current!;
      expect(forest.id, 'forest');
      expect(forest.decorFor(DecorScreen.combat), '$_forest/combat.png');
      expect(forest.images, ['$_forest/combat.png']);
      expect(forest.decorFor(DecorScreen.rest), isNull);
    });

    test('aucun lieu est refuse', () {
      final catalog = LocationCatalog.fromAssetKeys(const []);

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains('aucun lieu'));
    });

    test('deux lieux sont refuses, le message nomme les deux dossiers', () {
      final catalog = LocationCatalog.fromAssetKeys([
        ..._forestKeys(),
        'assets/data/locations/dungeon/combat.png',
      ]);

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains('forest'));
      expect(catalog.faults.single, contains('dungeon'));
    });

    test('un lieu sans combat.png est refuse', () {
      final catalog = LocationCatalog.fromAssetKeys(['$_forest/rest.png']);

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains(_forest));
      expect(catalog.faults.single, contains('combat.png'));
    });

    test('un nom de fichier inconnu est refuse, nomme : window_1.png, sky.png, '
        'combat.jpg, combat.PNG', () {
      const cases = {
        'window_1.png': ['window_1.png', 'nom de fichier inconnu'],
        'sky.png': ['sky.png'],
        'combat.jpg': ['combat.jpg'],
        'combat.PNG': ['combat.PNG'],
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
      final catalog = LocationCatalog.fromAssetKeys([
        'assets/data/locations/Forest/combat.png',
      ]);

      expect(catalog.faults, hasLength(1));
      expect(catalog.faults.single, contains('Forest'));
    });

    test('un catalogue vide rend current nul', () {
      expect(const LocationCatalog.empty().current, isNull);
      expect(LocationCatalog.fromAssetKeys(const []).current, isNull);
    });

    test('rest.png depose habille le repos', () {
      final catalog = LocationCatalog.fromAssetKeys(
        [..._forestKeys(), '$_forest/rest.png'],
      );

      expect(catalog.faults, isEmpty);
      expect(catalog.current!.decorFor(DecorScreen.rest), '$_forest/rest.png');
    });

    test('le chargement refuse un second lieu et nomme son dossier', () async {
      final bundle = FakeBundle({
        'assets/data/xp_curve.json': '{"xpPerLevelByAct":[100]}',
        'assets/data/effect_icons.json': '{}',
        for (final key in _forestKeys()) key: '',
        'assets/data/locations/dungeon/combat.png': '',
      });

      await expectLater(
        loadGameDataRegistry(bundle),
        throwsA(predicate((e) => e.toString().contains('dungeon'))),
      );
    });

    test(
        'le lieu courant livre est la foret, son decor a la taille de B74',
        () async {
      final registry = await loadGameDataRegistry(rootBundle);
      final forest = registry.locations.current!;

      expect(forest.id, 'forest');
      expect(
        await _sizeOf(forest.decorFor(DecorScreen.combat)!),
        (640, 360),
      );
      expect(forest.images, [forest.decorFor(DecorScreen.combat)]);
    });
  });
}
