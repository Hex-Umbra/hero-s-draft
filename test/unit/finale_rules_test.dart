import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/systems/biome_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/game/systems/tier_rules.dart';
import 'package:roguelike_card_game/models/act_stage.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/map_generator_service.dart';

import 'intent_fixtures.dart';
import 'journal/journal_test_support.dart';
import 'shipped_data.dart';

/// La finale au tirage et sur la carte (biomes, vague 6, W2, W3, W5, W7).
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];
const _cap = 5;

final EncounterRulesData _rules = EncounterRulesData.fromJson({
  ...shippedEncounterRulesJson(
    loop: {'order': _order},
    finale: {
      'location': 'vide',
      'levelBonus': 2,
      'summitNodes': 1,
      'promotionCap': _cap,
      'score': {
        'finalBoss': 1000,
        'loop': 1000,
        'boss': 100,
        'elite': 25,
        'enemy': 5,
      },
    },
  ),
  'levels': {
    'places': [1, 2, 2, 3, 3],
    'perLoop': 1,
  },
});

EnemyData _enemy(String id, int tier, List<String> locations, {String? boss}) =>
    EnemyData(
      id: id,
      maxHp: 10,
      baseDamage: 1,
      spritePath: 'x.png',
      tier: tier,
      locations: locations,
      boss: boss,
      intents: [attackIntent(5)],
    );

/// Un ennemi par tier et par biome de la boucle, et cinq ombres au Vide.
final List<EnemyData> _world = [
  for (final biome in _order)
    for (var tier = 1; tier <= 5; tier++) _enemy('$biome$tier', tier, [biome]),
  for (var tier = 1; tier <= 5; tier++) _enemy('ombre$tier', tier, ['vide']),
];

ActStage _void(int act) => BiomeRules.stageOf(_rules, act, location: 'vide');

/// Les ennemis tirés d'une place, [draws] fois, et leur tier voulu.
List<({EnemyData enemy, int tier})> _draws(
  ActStage stage, {
  required String? location,
  bool isElite = false,
  int draws = 2000,
}) {
  final random = Random(6);
  return [
    for (var i = 0; i < draws; i++)
      TierRules.drawOne(
        _rules,
        _world,
        stage: stage,
        isElite: isElite,
        location: location,
        placesLeft: 5,
        random: random,
      )!,
  ];
}

GameDataRegistry _registry() => GameDataRegistry(
      enemies: [
        ..._world,
        for (final id in [..._order, 'vide'])
          _enemy('boss_$id', 1, const [], boss: id),
      ],
      heroes: const [],
      cards: const [],
      events: const [],
      passives: const [],
      relics: const [],
      forgeUpgrades: const [],
      encounterRules: _rules,
      locations: LocationCatalog.fromAssetKeys([
        for (final id in [..._order, 'vide'])
          'assets/data/locations/$id/combat.png',
      ]),
    );

const _paladin = HeroData(
  id: 'paladin',
  nameEn: 'Paladin',
  nameFr: 'Paladin',
  descriptionEn: 'A holy knight',
  descriptionFr: 'Un saint chevalier',
  classCard: 'paladin.png',
  maxHp: 100,
  maxMana: 3,
  luck: 0,
  mastery: 0,
);

/// Une run de debug dans le Vide, à l'acte 6, au sortir de la première boucle.
Future<ProviderContainer> _inTheVoid({MemoryJournalSink? sink}) async {
  final container = journalContainer(sink: sink, overrides: [
    gameDataLoaderProvider.overrideWith((ref) async => _registry()),
    encounterRulesProvider.overrideWithValue(_rules),
    biomeRandomProvider.overrideWithValue(Random(2)),
  ]);
  await container.read(gameDataLoaderProvider.future);
  container.read(debugRunProvider.notifier).requestDebugRun();
  final run = container.read(runProvider.notifier)..startNewRun(_paladin);
  run.updateState(run.currentState.copyWith(act: 6, biome: 'vide'));
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('l acte de la finale', () {
    // M10, A12 : le dernier acte de la boucle accomplie, plus deux.
    test('le niveau du Vide est celui de la place 5 plus deux, à chaque boucle',
        () {
      for (var loop = 1; loop <= 4; loop++) {
        final last = stageAt(_rules, 5 * loop);
        final stage = _void(5 * loop + 1);

        expect(stage.level, last.level + 2, reason: 'boucle $loop');
        expect(stage.loop, loop);
        expect(stage.place, isNull);
        expect(stage.isFinale, isTrue);
      }
      expect([_void(6).level, _void(11).level], [5, 6]);
    });

    test('le même acte, dans la boucle, garde sa place et son niveau', () {
      for (final location in ['tombes', null]) {
        expect(
          BiomeRules.stageOf(_rules, 6, location: location),
          const ActStage(act: 6, loop: 2, place: 1, level: 2),
        );
      }
    });

    // A6 : l'acte 6 lit la ligne de la boucle 2.
    test('les tiers voulus suivent la ligne de l acte, relative à son niveau',
        () {
      for (final (act, line) in [(6, 1), (11, 2), (16, 2)]) {
        final stage = _void(act);
        expect(TierRules.tierSharesAt(_rules, stage), {
          for (final MapEntry(:key, :value) in _rules.tierTable[line].entries)
            stage.level + key: value,
        });
      }
    });
  });

  group('le tirage de la finale', () {
    // A11 : ni la part tirée partout, ni le repli d'un autre biome.
    test('rien d ailleurs ne sort dans le Vide, rien du Vide n en sort', () {
      for (final isElite in [false, true]) {
        for (final act in [6, 11, 51]) {
          for (final drawn
              in _draws(_void(act), location: 'vide', isElite: isElite)) {
            expect(drawn.enemy.locations, ['vide']);
          }
        }
        for (final act in [1, 5, 6, 30, 51]) {
          for (final location in ['bois', null]) {
            for (final drawn in _draws(
              stageAt(_rules, act),
              location: location,
              isElite: isElite,
            )) {
              expect(drawn.enemy.locations, isNot(contains('vide')));
            }
          }
        }
      }
    });

    // M121.
    test('toutes ses créatures répondent à tout tier voulu, à parts égales',
        () {
      for (final isElite in [false, true]) {
        for (final act in [6, 11, 21]) {
          final stage = _void(act);
          final drawn = _draws(
            stage,
            location: 'vide',
            isElite: isElite,
            draws: 20000,
          );
          final wanted =
              TierRules.tierSharesAt(_rules, stage, isElite: isElite);
          for (final MapEntry(key: tier, value: share) in wanted.entries) {
            for (var natural = 1; natural <= 5; natural++) {
              final seen = drawn.where(
                (d) => d.tier == tier && d.enemy.id == 'ombre$natural',
              );
              expect(
                seen.length / drawn.length,
                closeTo(share / 5, 0.015),
                reason: 'acte $act, tier $tier, ombre$natural',
              );
            }
          }
        }
      }
    });
  });

  group('la promotion de la finale (M145)', () {
    EncounterShare share(ActStage stage, int natural, int tier) =>
        EncounterSystem.scale(
          _rules,
          [(enemy: _enemy('ombre', natural, ['vide']), tier: tier)],
          stage: stage,
        ).single;

    test('la hausse s arrête au plafond, la force continue', () {
      final stage = _void(11);
      for (var natural = 1; natural <= 5; natural++) {
        final atCap = share(stage, natural, _cap);
        final beyond = share(stage, natural, _cap + 2);

        expect(atCap.promotion.tiers, _cap - natural);
        expect(beyond.promotion.tiers, _cap - natural);
        expect(beyond.promotion.hp, atCap.promotion.hp);
        expect(beyond.promotion.attack, atCap.promotion.attack);
        expect(beyond.coefficient, greaterThan(atCap.coefficient));
      }
    });

    test('hors de la finale, rien ne l arrête', () {
      expect(share(stageAt(_rules, 11), 1, 7).promotion.tiers, 6);
    });

    // Seule la finale tire un ennemi sous son tier.
    test('une ombre tirée sous son tier garde ses valeurs', () {
      final below = share(_void(6), 5, 4);

      expect(below.promotion.tiers, 0);
      expect(below.promotion.hp, 1);
      expect(below.promotion.attack, 1);
    });
  });

  group('le combat dans la finale', () {
    test('il retient l acte situé, que lit l ennemi ajouté au debug', () async {
      final container = await _inTheVoid();
      final combat = container.read(combatProvider.notifier)
        ..initializeCombat(
          1,
          MapNodeType.combat,
          _world,
          act: 6,
          location: 'vide',
        );
      expect(combat.currentState.scale.stage, _void(6));

      final ghost = _enemy('ombre', 1, ['vide']);
      combat.updateState(combat.currentState.copyWith(enemies: const []));
      DebugActions.spawnEnemy(container.read, ghost);

      expect(
        combat.currentState.enemies.single.coefficient,
        EncounterSystem.alone(_rules, ghost, stage: _void(6)).coefficient,
      );
    });

    test('le journal dit la boucle accomplie, aucune place, et le niveau',
        () async {
      final sink = MemoryJournalSink();
      final container = await _inTheVoid(sink: sink);
      container.read(runJournalProvider.notifier).openRun();
      container.read(combatProvider.notifier).initializeCombat(
            1,
            MapNodeType.combat,
            _world,
            act: 6,
            location: 'vide',
          );

      final e = sink.events.singleWhere((e) => e['type'] == 'encounter');
      expect((e['biome'], e['location']), ('vide', 'vide'));
      expect((e['loop'], e['loopPlace'], e['actLevel']), (1, null, 5));
    });
  });

  group('la carte de la finale', () {
    // M136 : une carte comme une autre, au sommet près.
    test('le sommet de la finale a un nœud, relié à tout l étage d avant', () {
      for (var i = 0; i < 50; i++) {
        final nodes = MapGeneratorService.generateMap(
          act: 6,
          bossIds: ['boss_vide'],
          finaleSummit: 1,
        );
        final summit =
            nodes.where((node) => node.type == MapNodeType.boss).single;
        final before = nodes.where((node) => node.floor == summit.floor - 1);

        expect(summit.floor, 9);
        expect(summit.bossId, 'boss_vide');
        expect(summit.bossRewardType, isNull);
        expect(before, isNotEmpty);
        for (final node in before) {
          expect(node.connections, contains(summit.id));
        }
      }
    });
  });

  group('l ordre des lieux visités, gardé dans la finale (W7)', () {
    test('le menu de debug n y échange pas les biomes', () async {
      final container = await _inTheVoid();
      final before = container.read(runProvider);

      DebugActions.chooseBiome(container.read, 'geole');

      expect(container.read(runProvider), same(before));
    });

    test('en sortir ouvre une boucle neuve, à son propre ordre', () async {
      final container = await _inTheVoid();
      final drawn = BiomeRules.orderOf(
        2,
        _rules.loop,
        previousLast: _order.last,
        random: Random(2),
      );
      expect(drawn, isNot(_order));

      DebugActions.advanceToNextAct(container.read);

      final run = container.read(runProvider);
      expect(run.biomeOrder, drawn);
      expect(run.biome, drawn[1]);
      expect(
        run.mapNodes.where((node) => node.type == MapNodeType.boss),
        hasLength(3),
      );
    });
  });
}
