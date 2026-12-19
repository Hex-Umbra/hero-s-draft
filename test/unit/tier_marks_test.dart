import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/tier_mark_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'fake_bundle.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';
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
        'assets/data/tier_marks/tier_1.png': '',
        'assets/data/locations/forest/combat.png': '',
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

    // 🔒 M33 : un promu porte la marque du tier sous lequel il est tire, la plus
    // haute du catalogue au-dela.
    test('🔒 un promu a la marque de son tier tire, plafonnee (M33)', () {
      final marks = testTierMarks();
      expect(marks.shownFor(1, climbed: 0), testMarkPath(1));
      expect(marks.shownFor(1, climbed: 2), testMarkPath(3));
      expect(marks.shownFor(4, climbed: 1), testMarkPath(5));
      expect(marks.shownFor(5, climbed: 1), testMarkPath(5));
      expect(marks.shownFor(1, climbed: 9), testMarkPath(5));

      // Le plafond est celui du catalogue.
      final three = TierMarkCatalog.fromAssetKeys([
        for (final tier in [1, 2, 3]) testMarkPath(tier),
      ]);
      expect(three.shownFor(2, climbed: 4), testMarkPath(3));
    });

    test('une marque absente sous la plus haute reste nulle', () {
      final holed = TierMarkCatalog.fromAssetKeys([
        for (final tier in [1, 3]) testMarkPath(tier),
      ]);
      expect(holed.shownFor(1, climbed: 1), isNull);
      expect(const TierMarkCatalog.empty().shownFor(1, climbed: 0), isNull);
    });

    // 🔒 M35 : un invoque porte la marque de son propre tier, montee d'autant de
    // tiers que son invocateur en a gravis.
    test('🔒 l invoque d un promu a sa marque montee d autant (M35)', () {
      final container = ProviderContainer(
        overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
      );
      addTearDown(container.dispose);
      final combat = container.read(combatProvider.notifier);
      final marks = testTierMarks();
      String? markOf(EnemyInstance enemy) =>
          marks.shownFor(enemy.data.tier, climbed: enemy.promotion.tiers);

      // Le Meneur du tier 2 et son Rat du tier 1.
      for (final (climbed, summonerTier, summonedTier) in [
        (0, 2, 1),
        (2, 4, 3),
        (4, 5, 5),
      ]) {
        final summoner = CombatController.scaledEnemy(
          summonerTest,
          families: shippedEncounterRules().families,
          promotion: EnemyPromotion(tiers: climbed, hp: 1.7, attack: 2.1),
        ).copyWith(id: 'S');
        combat.updateState(CombatState(enemies: [summoner]));
        expect(combat.summon('S'), isTrue);

        final summoned = combat.currentState.enemies
            .singleWhere((enemy) => enemy.summonerId == 'S');
        expect(markOf(summoner), testMarkPath(summonerTier));
        expect(markOf(summoned), testMarkPath(summonedTier));
      }
    });
  });
}
