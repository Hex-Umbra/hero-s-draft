import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/tier_mark_data.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';
import 'tier_mark_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('les marques de tier', () {
    test(
        'un ennemi d un tier sans marque fait echouer le chargement, le message '
        'nomme l ennemi et le tier', () async {
      final bundle = FakeBundle({
        'assets/data/xp_curve.json': '{"xpPerLevelByAct":[100]}',
        'assets/data/effect_icons.json': '{}',
        'assets/data/tier_frames.json':
            '{"frames":[{"tier":2,"size":[96,128],"window":[16,16]}]}',
        'assets/data/frames/tier_2.png': '',
        'assets/data/tier_marks/tier_1.png': '',
        'assets/data/locations/forest/combat.png': '',
        'assets/data/locations/forest/window_1.png': '',
        'assets/data/locations/forest/window_2.png': '',
        'assets/data/locations/forest/window_3.png': '',
        'assets/data/enemies/rat/enemy.json':
            '{"maxHp":10,"baseDamage":1,"spritePath":"rat.png","shadowPath":"rat_shadow.png","tier":2,'
            '"intents":[{"effects":[{"type":"damage","value":1,"target":"hero"}]}]}',
      });

      await expectLater(
        loadGameDataRegistry(bundle),
        throwsA(predicate((e) {
          final message = e.toString();
          return message.contains('rat') &&
              message.contains('tier 2') &&
              message.contains('sans marque');
        })),
      );
    });

    test('un nom inconnu est une faute', () {
      final catalog = TierMarkCatalog.fromAssetKeys([
        'assets/data/tier_marks/tier_one.png',
        'assets/data/tier_marks/tier_0.png',
        'assets/data/tier_marks/marque.png',
      ]);

      expect(catalog.faults, hasLength(3));
      expect(catalog.faults[0], contains('tier_one.png'));
      expect(catalog.faults[1], contains('tier_0.png'));
      expect(catalog.faults[2], contains('marque.png'));
      expect(catalog.markFor(0), isNull);
    });

    test('un fichier qui n est pas un png en minuscules est une faute', () {
      final catalog = TierMarkCatalog.fromAssetKeys([
        'assets/data/tier_marks/tier_1.PNG',
        'assets/data/tier_marks/lisez_moi.txt',
      ]);

      expect(catalog.faults, hasLength(2));
      for (final fault in catalog.faults) {
        expect(fault, contains('.png en minuscules'));
      }
    });

    test('markFor rend le chemin du tier, null sans marque', () {
      expect(testTierMarks().markFor(3), 'assets/data/tier_marks/tier_3.png');
      expect(testTierMarks().markFor(6), isNull);
      expect(const TierMarkCatalog.empty().markFor(1), isNull);
      expect(const TierMarkCatalog.empty().faults, isEmpty);
    });

    test('les cinq marques livrees, aux tailles de la spec', () async {
      final registry = await loadGameDataRegistry(rootBundle);

      for (var tier = 1; tier <= 5; tier++) {
        final path = registry.tierMarks.markFor(tier);
        expect(path, isNotNull, reason: 'tier $tier');
        final bytes = await rootBundle.load(path!);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        final image = (await codec.getNextFrame()).image;

        expect((image.width, image.height), testTierMarkSizes[tier],
            reason: path);
      }
      expect(registry.tierMarks.markFor(6), isNull);
    });
  });
}
