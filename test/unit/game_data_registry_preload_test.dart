import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';

import 'phase_fixtures.dart';
import 'tier_mark_fixture.dart';

void main() {
  group('GameDataRegistry.imagesToPreload', () {
    test('rassemble les sprites de combat, les ombres et les sprites d '
        'ennemis sans doublon', () {
      final registry = GameDataRegistry(
        enemies: const [
          EnemyData(
            id: 'slime',
            maxHp: 18,
            baseDamage: 4,
            spritePath: 'enemy_slime.png',
            shadowPath: 'enemy_slime_shadow.png',
          ),
          EnemyData(
            id: 'slime_clone',
            maxHp: 18,
            baseDamage: 4,
            spritePath: 'enemy_slime.png',
            shadowPath: 'enemy_slime_shadow.png',
          ),
        ],
        heroes: const [
          HeroData(
            id: 'paladin',
            classCard: 'hero_paladin.png',
            combatSprite: 'paladin_combat.png',
            combatShadow: 'paladin_combat_shadow.png',
            maxHp: 100,
            maxMana: 3,
          ),
        ],
        cards: const [],
        events: const [],
        passives: const [],
        relics: const [],
        forgeUpgrades: const [],
      );

      expect(
        registry.imagesToPreload,
        unorderedEquals([
          'paladin_combat.png',
          'paladin_combat_shadow.png',
          'enemy_slime.png',
          'enemy_slime_shadow.png',
        ]),
      );
    });

    test('ignore les chemins vides', () {
      final registry = GameDataRegistry(
        enemies: const [
          EnemyData(id: 'ghost', maxHp: 1, baseDamage: 1, spritePath: ''),
        ],
        heroes: const [
          HeroData(
            id: 'nobody',
            classCard: '',
            maxHp: 1,
            maxMana: 1,
          ),
        ],
        cards: const [],
        events: const [],
        passives: const [],
        relics: const [],
        forgeUpgrades: const [],
      );

      expect(registry.imagesToPreload, isEmpty);
      expect(registry.creatureSprites, isEmpty);
    });

    test('prend le sprite de combat, ni la carte de classe ni l icone ; '
        'creatureSprites ne prend pas les ombres', () {
      final registry = GameDataRegistry(
        cards: const [],
        relics: const [],
        events: const [],
        passives: const [],
        forgeUpgrades: const [],
        heroes: const [
          HeroData(
            id: 'gambler',
            classCard: 'assets/data/classes/gambler/gambler.png',
            iconPath: 'assets/data/classes/gambler/icon.png',
            combatSprite: 'assets/data/classes/gambler/combat.png',
            combatShadow: 'assets/data/classes/gambler/combat_shadow.png',
            maxHp: 100,
            maxMana: 3,
          ),
        ],
        enemies: const [
          EnemyData(
            id: 'orc',
            maxHp: 1,
            baseDamage: 1,
            spritePath: 'assets/data/enemies/orc/sprite.png',
            shadowPath: 'assets/data/enemies/orc/sprite_shadow.png',
          ),
        ],
      );

      expect(
        registry.imagesToPreload,
        contains('assets/data/classes/gambler/combat.png'),
      );
      expect(
        registry.imagesToPreload,
        isNot(contains('assets/data/classes/gambler/gambler.png')),
      );
      expect(
        registry.imagesToPreload,
        isNot(contains('assets/data/classes/gambler/icon.png')),
      );
      expect(registry.creatureSprites, [
        'assets/data/classes/gambler/combat.png',
        'assets/data/enemies/orc/sprite.png',
      ]);
    });

    test('les sprites de phase et leurs ombres sont precharges, les sprites '
        'mesures', () {
      final registry = GameDataRegistry(
        cards: const [],
        relics: const [],
        events: const [],
        passives: const [],
        forgeUpgrades: const [],
        heroes: const [],
        enemies: [
          EnemyData(
            id: 'gargouille_test',
            maxHp: 60,
            baseDamage: 10,
            spritePath: 'gargouille.png',
            shadowPath: 'gargouille_shadow.png',
            phases: [
              // L'éveil écrit son sprite ; la phase suivante n'en écrit pas
              // et garde le sien (A12) : rien de plus à charger.
              phaseTest(below: 50, intents: [massue(13)]).withSprite(
                'gargouille_eveillee.png',
                'gargouille_eveillee_shadow.png',
              ),
              phaseTest(below: 25, intents: [massue(20)]),
            ],
          ),
          // Une phase qui reprend le sprite de la racine : aucun doublon.
          EnemyData(
            id: 'statue_test',
            maxHp: 60,
            baseDamage: 10,
            spritePath: 'gargouille.png',
            shadowPath: 'gargouille_shadow.png',
            phases: [
              phaseTest(below: 50, intents: [massue(13)]).withSprite(
                'gargouille.png',
                'gargouille_shadow.png',
              ),
            ],
          ),
        ],
      );

      expect(
        registry.imagesToPreload,
        unorderedEquals([
          'gargouille.png',
          'gargouille_shadow.png',
          'gargouille_eveillee.png',
          'gargouille_eveillee_shadow.png',
        ]),
      );
      expect(
        registry.creatureSprites,
        unorderedEquals(['gargouille.png', 'gargouille_eveillee.png']),
      );
    });

    test('la piece qui balance et le corps sans elle sont precharges, la piece '
        'mesuree', () {
      final registry = GameDataRegistry(
        cards: const [],
        relics: const [],
        events: const [],
        passives: const [],
        forgeUpgrades: const [],
        heroes: const [],
        enemies: const [
          EnemyData(
            id: 'sonneur_test',
            maxHp: 60,
            baseDamage: 5,
            spritePath: 'sonneur.png',
            shadowPath: 'sonneur_shadow.png',
            swing: (swingPath: 'cloche.png', stillPath: 'corps.png'),
          ),
        ],
      );

      expect(
        registry.imagesToPreload,
        unorderedEquals(
          ['sonneur.png', 'sonneur_shadow.png', 'cloche.png', 'corps.png'],
        ),
      );
      expect(
        registry.creatureSprites,
        unorderedEquals(['sonneur.png', 'cloche.png']),
      );
    });

    test('ajoute les cinq marques, jamais le decor d un lieu', () {
      final registry = GameDataRegistry(
        cards: const [],
        relics: const [],
        events: const [],
        passives: const [],
        forgeUpgrades: const [],
        heroes: const [],
        enemies: const [],
        tierMarks: testTierMarks(),
        locations: LocationCatalog.fromAssetKeys(const [
          'assets/data/locations/forest/combat.png',
        ]),
      );

      expect(
        registry.imagesToPreload,
        unorderedEquals([
          for (var tier = 1; tier <= 5; tier++) testMarkPath(tier),
        ]),
      );
    });
  });
}
