import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/checkpoint_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_location_providers.dart';
import 'package:roguelike_card_game/game/systems/biome_rules.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/location_data.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intent_fixtures.dart';
import 'shipped_data.dart';

/// Un petit monde : cinq biomes à l'ordre, trois lieux faits, deux en attente,
/// et deux boss par lieu fait.
const _order = ['bois', 'tombes', 'geole', 'braises', 'fosse'];
const _made = ['bois', 'tombes', 'geole'];

/// Le lieu qui joue chaque biome : le sien, ou le bois.
const _playedBy = {
  'bois': 'bois',
  'tombes': 'tombes',
  'geole': 'geole',
  'braises': 'bois',
  'fosse': 'bois',
};

final EncounterRulesData _rules = shippedEncounterRules(
  loop: {
    'order': _order,
    'pending': ['braises', 'fosse'],
    'standIn': 'bois',
  },
);

const _paladin = HeroData(
  id: 'paladin',
  nameEn: 'Paladin',
  classCard: 'paladin.png',
  maxHp: 100,
  maxMana: 3,
);

EnemyData _enemy(String id, {String? boss}) => EnemyData(
      id: id,
      maxHp: 30,
      baseDamage: 5,
      spritePath: '$id.png',
      boss: boss,
      intents: [attackIntent(5)],
    );

Set<String> _bossesOf(String? location) =>
    location == null ? const {} : {'${location}_1', '${location}_2'};

GameDataRegistry _world({bool withRules = true, bool withLocations = true}) =>
    GameDataRegistry(
      enemies: [
        _enemy('rat'),
        for (final id in _made)
          for (final boss in _bossesOf(id)) _enemy(boss, boss: id),
      ],
      heroes: const [],
      cards: const [],
      events: const [],
      passives: const [],
      relics: const [],
      forgeUpgrades: const [],
      encounterRules: withRules ? _rules : null,
      locations: withLocations
          ? LocationCatalog.fromAssetKeys([
              for (final id in _made) 'assets/data/locations/$id/combat.png',
            ])
          : const LocationCatalog.empty(),
    );

/// Un conteneur sur [registry], chargé ; le tirage des boucles suit [seed].
Future<ProviderContainer> _containerOf(
  GameDataRegistry registry, {
  int seed = 1,
}) async {
  final container = ProviderContainer(overrides: [
    gameDataLoaderProvider.overrideWith((ref) async => registry),
    biomeRandomProvider.overrideWithValue(Random(seed)),
  ]);
  addTearDown(container.dispose);
  await container.read(gameDataLoaderProvider.future);
  return container;
}

/// Une run neuve sur le petit monde, menée à l'acte [act].
Future<ProviderContainer> _runAt(int act, {int seed = 1}) async {
  final container = await _containerOf(_world(), seed: seed);
  container.read(runProvider.notifier).startNewRun(_paladin);
  _advanceTo(container, act);
  return container;
}

void _advanceTo(ProviderContainer container, int act) {
  while (container.read(runProvider).act < act) {
    container.read(runProvider.notifier).advanceToNextWorld();
  }
}

/// Les boss que nomme la carte de [run], un nom par nœud de boss.
List<String?> _mapBosses(RunState run) => [
      for (final node in run.mapNodes)
        if (node.type == MapNodeType.boss) node.bossId,
    ];

/// Le biome de l'acte, la carte et les deux providers disent le même lieu.
void _expectOnePlace(ProviderContainer container, {required String reason}) {
  final run = container.read(runProvider);
  final location = _playedBy[run.biome];
  expect(location, isNotNull, reason: reason);
  expect(_mapBosses(run).toSet(), _bossesOf(location), reason: reason);
  expect(container.read(currentLocationProvider)?.id, location, reason: reason);
  expect(
    container.read(currentBossIdsProvider).toSet(),
    _bossesOf(location),
    reason: reason,
  );
}

/// Le biome dans la run (biomes, vague 1, L5 à L9) : l'ordre de la boucle et
/// le biome de l'acte, la carte qui s'ouvre sur ses boss, et la reprise.
void main() {
  group('la boucle 1', () {
    test('une run neuve porte l ordre ecrit et son premier biome', () async {
      final container = await _runAt(1);

      final run = container.read(runProvider);
      expect(run.biomeOrder, _order);
      expect(run.biome, 'bois');
      _expectOnePlace(container, reason: 'acte 1');
    });

    // 🔒 M1, M5, A9 : l'ordre fixe, les boss du lieu de l'acte ou ceux du
    // remplaçant, jamais ceux de l'acte quitté.
    test('chaque acte porte les boss du lieu de sa place, ou du remplacant',
        () async {
      const places = {
        1: ('bois', 'bois'),
        2: ('tombes', 'tombes'),
        3: ('geole', 'geole'),
        4: ('braises', 'bois'),
        5: ('fosse', 'bois'),
      };
      final container = await _containerOf(_world());
      container.read(runProvider.notifier).startNewRun(_paladin);

      for (final MapEntry(key: act, value: (biome, location))
          in places.entries) {
        _advanceTo(container, act);

        final run = container.read(runProvider);
        expect(run.act, act);
        expect(run.biome, biome, reason: 'acte $act');
        expect(run.biomeOrder, _order, reason: 'acte $act');
        expect(_mapBosses(run), hasLength(3), reason: 'acte $act');
        expect(_mapBosses(run).toSet(), _bossesOf(location),
            reason: 'acte $act');
        _expectOnePlace(container, reason: 'acte $act');
      }
    });

    test('biome, ordre, acte et carte changent en une seule ecriture',
        () async {
      final container = await _containerOf(_world());
      final written = <RunState>[];
      container.listen(runProvider, (_, run) => written.add(run));

      container.read(runProvider.notifier).startNewRun(_paladin);
      expect(written, hasLength(1));
      expect((written.single.act, written.single.biome), (1, 'bois'));
      expect(written.single.biomeOrder, _order);
      expect(_mapBosses(written.single).toSet(), _bossesOf('bois'));

      written.clear();
      container.read(runProvider.notifier).advanceToNextWorld();
      expect(written, hasLength(1));
      expect((written.single.act, written.single.biome), (2, 'tombes'));
      expect(_mapBosses(written.single).toSet(), _bossesOf('tombes'));
    });
  });

  group('les boucles suivantes', () {
    // 🔒 M1, M4, M21, K1 : l'ordre entier se tire à l'ouverture de la boucle,
    // jamais deux fois le même biome de suite, et tient jusqu'à sa fin.
    test('les actes 6 et 11 tirent un ordre neuf, les autres gardent le leur',
        () async {
      for (var seed = 0; seed < 20; seed++) {
        final dice = Random(seed);
        final second = BiomeRules.orderOf(
          2,
          _rules.loop,
          previousLast: 'fosse',
          random: dice,
        );
        final third = BiomeRules.orderOf(
          3,
          _rules.loop,
          previousLast: second.last,
          random: dice,
        );
        final container = await _runAt(5, seed: seed);

        for (var act = 6; act <= 15; act++) {
          _advanceTo(container, act);

          final order = act <= 10 ? second : third;
          final run = container.read(runProvider);
          final reason = 'graine $seed, acte $act';
          expect(run.biomeOrder, order, reason: reason);
          expect(run.biome, order[(act - 1) % 5], reason: reason);
          _expectOnePlace(container, reason: reason);
        }
        expect(second.first, isNot('fosse'), reason: 'graine $seed');
        expect(third.first, isNot(second.last), reason: 'graine $seed');
      }
    });
  });

  group('la reprise', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    /// La run de [saved], enregistrée puis chargée dans un jeu neuf dont les
    /// boucles suivent [seed].
    Future<ProviderContainer> resume(
      ProviderContainer saved, {
      required int seed,
    }) async {
      await SaveService.save(saved.read);
      final fresh = await _containerOf(_world(), seed: seed);
      expect((await SaveService.load(fresh.read)).success, isTrue);
      return fresh;
    }

    // 🔒 K1 : une run reprise garde son ordre.
    test('au milieu d une boucle, la suite est celle que la run aurait eue',
        () async {
      for (var seed = 0; seed < 5; seed++) {
        final kept = await _runAt(7, seed: seed);
        final resumed = await resume(kept, seed: seed + 100);

        for (var act = 7; act <= 10; act++) {
          _advanceTo(kept, act);
          _advanceTo(resumed, act);

          final reason = 'graine $seed, acte $act';
          final run = resumed.read(runProvider);
          expect(run.act, act, reason: reason);
          expect(run.biomeOrder, kept.read(runProvider).biomeOrder,
              reason: reason);
          expect(run.biome, kept.read(runProvider).biome, reason: reason);
          _expectOnePlace(resumed, reason: reason);
        }
      }
    });

    // 🔒 M21 : le dernier biome de la boucle d'avant se relit avec la run.
    test('au dernier acte d une boucle, la suivante ne s ouvre pas sur lui',
        () async {
      for (var seed = 0; seed < 20; seed++) {
        final resumed = await resume(await _runAt(10, seed: seed), seed: seed);
        final last = resumed.read(runProvider).biome;

        _advanceTo(resumed, 11);

        final run = resumed.read(runProvider);
        expect(run.biomeOrder, unorderedEquals(_order), reason: 'graine $seed');
        expect(run.biome, run.biomeOrder.first, reason: 'graine $seed');
        expect(run.biome, isNot(last), reason: 'graine $seed');
        _expectOnePlace(resumed, reason: 'graine $seed');
      }
    });

    test('a l acte 5, l acte 6 est celui que la run aurait eu', () async {
      final kept = await _runAt(5, seed: 3);
      final resumed = await resume(kept, seed: 3);
      expect(resumed.read(runProvider).biome, 'fosse');

      _advanceTo(kept, 6);
      _advanceTo(resumed, 6);

      expect(
        resumed.read(runProvider).biomeOrder,
        kept.read(runProvider).biomeOrder,
      );
      expect(resumed.read(runProvider).biome, kept.read(runProvider).biome);
      _expectOnePlace(resumed, reason: 'acte 6');
    });

    // 🔒 M45 : une fois par acte. L'annonce se sauve d'elle-même : fermer le
    // jeu pendant qu'elle passe ne la rejoue pas.
    test('annonce, sauve, recharge : l acte ne s annonce plus ; l acte suivant '
        's annonce', () async {
      final announced = await _runAt(2);
      announced.read(autosaveOrchestratorProvider);
      expect(announced.read(runProvider).actAnnounced, isFalse);

      announced.read(runProvider.notifier).announceAct();
      await Future<void>.delayed(Duration.zero);

      final resumed = await _containerOf(_world());
      expect((await SaveService.load(resumed.read)).success, isTrue);
      expect(resumed.read(runProvider).act, 2);
      expect(resumed.read(runProvider).actAnnounced, isTrue);

      final written = <RunState>[];
      resumed.listen(runProvider, (_, run) => written.add(run));
      resumed.read(runProvider.notifier).advanceToNextWorld();
      expect(
        [for (final run in written) (run.act, run.actAnnounced)],
        [(3, false)],
      );
    });
  });

  group('le provider du lieu', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('suit la run quand l acte change', () async {
      final container = await _runAt(1);
      final seen = <String?>[];
      container.listen(
        currentLocationProvider,
        (_, location) => seen.add(location?.id),
      );

      for (var act = 2; act <= 4; act++) {
        _advanceTo(container, act);
        await container.pump();
      }

      expect(seen, ['tombes', 'geole', 'bois']);
    });

    test('suit la run quand une partie se charge', () async {
      await SaveService.save((await _runAt(3)).read);
      final container = await _runAt(1);
      expect(container.read(currentLocationProvider)?.id, 'bois');

      await SaveService.load(container.read);

      expect(container.read(currentLocationProvider)?.id, 'geole');
      expect(
        container.read(currentBossIdsProvider).toSet(),
        _bossesOf('geole'),
      );
    });

    test('reste au lieu de la carte quand l acte seul est ecrit', () async {
      final container = await _runAt(2);
      final run = container.read(runProvider.notifier);

      run.updateState(run.currentState.copyWith(act: 3));

      expect(container.read(currentLocationProvider)?.id, 'tombes');
    });
  });

  group('une run ou un registre incomplets', () {
    test('un biome nul ou inconnu se joue au remplacant', () async {
      final container = await _containerOf(_world());
      final run = container.read(runProvider.notifier);
      expect(container.read(runProvider).biome, isNull);
      expect(container.read(currentLocationProvider)?.id, 'bois');

      run.updateState(run.currentState.copyWith(biome: 'grenier'));

      expect(container.read(currentLocationProvider)?.id, 'bois');
      expect(container.read(currentBossIdsProvider).toSet(), _bossesOf('bois'));
    });

    test('une run sans ordre prend celui de sa boucle a l acte suivant',
        () async {
      for (final (act, biome) in [(2, 'geole'), (7, null)]) {
        final container = await _containerOf(_world());
        final run = container.read(runProvider.notifier);
        run.updateState(run.currentState.copyWith(act: act));

        run.advanceToNextWorld();

        final state = container.read(runProvider);
        expect(state.biomeOrder, unorderedEquals(_order), reason: 'acte $act');
        expect(state.biome, biome ?? state.biomeOrder[2], reason: 'acte $act');
        _expectOnePlace(container, reason: 'acte $act');
      }
    });

    for (final (name, registry) in [
      ('sans lieu', () => _world(withLocations: false)),
      ('sans regles de rencontre', () => _world(withRules: false)),
    ]) {
      test('un registre $name : ni ordre, ni biome, ni lieu, ni boss',
          () async {
        final container = await _containerOf(registry());

        _expectNowhere(container);
      });
    }

    test('un acte ouvert sans lieu oublie le biome de l acte quitte (L9)',
        () async {
      final container = await _containerOf(_world(withLocations: false));
      final run = container.read(runProvider.notifier);
      run.startNewRun(_paladin);
      run.updateState(run.currentState.copyWith(biome: 'tombes'));

      run.advanceToNextWorld();

      expect(container.read(runProvider).act, 2);
      expect(container.read(runProvider).biome, isNull);
    });

    test('sans registre charge : ni ordre, ni biome, ni lieu, ni boss', () {
      final container = ProviderContainer(overrides: [
        gameDataLoaderProvider.overrideWith(
          (ref) => Future<GameDataRegistry>.delayed(const Duration(days: 1)),
        ),
      ]);
      addTearDown(container.dispose);

      _expectNowhere(container);
    });
  });
}

/// Une run neuve, puis son acte suivant, sans lieu ni boss.
void _expectNowhere(ProviderContainer container) {
  final run = container.read(runProvider.notifier);
  for (final open in [
    () => run.startNewRun(_paladin),
    run.advanceToNextWorld,
  ]) {
    open();

    final state = container.read(runProvider);
    final reason = 'acte ${state.act}';
    expect(state.biomeOrder, isEmpty, reason: reason);
    expect(state.biome, isNull, reason: reason);
    expect(_mapBosses(state), [null, null, null], reason: reason);
    expect(container.read(currentLocationProvider), isNull, reason: reason);
    expect(container.read(currentBossIdsProvider), isEmpty, reason: reason);
  }
}
