import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/hero_selection_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/journal/journal_providers.dart';
import 'package:roguelike_card_game/game/systems/hero_selection.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_skills_link.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'journal_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;

  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  List<Override> data() => [
    gameDataLoaderProvider.overrideWith((ref) async => registry),
  ];

  // Une run posee a la main : le paladin, ses signatures, cinq cartes, 50 or.
  void poseRun(ProviderContainer container) {
    final paladin = registry.heroes.firstWhere((h) => h.id == 'paladin');
    container
        .read(runProvider.notifier)
        .hydrate(
          RunState(
            currentLevel: 1,
            heroClassId: 'paladin',
            heroStats: EntityStats(
              maxPv: 100,
              currentPv: 90,
              maxMana: 3,
              currentMana: 3,
              armure: 0,
              might: 0,
            ),
            signatures: [
              for (final s in paladin.getSignatures(registry)) SignatureInstance(s),
            ],
          ),
        );
    container.read(deckProvider.notifier).initializeStarterDeck([
      for (final card in registry.cards.take(5)) CardInstance(data: card),
    ]);
    container.read(inventoryProvider.notifier).reset(initialGold: 50);
  }

  void deckComplet(HeroSelectionNotifier notifier, HeroSelection Function() s) {
    notifier.toggleCard(s().draft.lot[0]);
    notifier.toggleCard(s().draft.lot[1]);
    for (var i = 0; i < 3; i++) {
      notifier.toggleCard(s().draft.neutrals[i]);
    }
  }

  group('RunJournal, la run', () {
    test('porte fermee : openRun n ecrit rien et laisse le journal ferme', () {
      final sink = MemoryJournalSink();
      final container = journalContainer(
        sink: sink,
        overrides: [journalRecordingGateProvider.overrideWithValue(false)],
      );
      poseRun(container);

      final journal = container.read(runJournalProvider.notifier);
      journal.openRun();
      journal.heroHit(raw: 5, absorbed: 0, hpLost: 5);

      expect(container.read(runJournalProvider).active, isFalse);
      expect(sink.events, isEmpty);
    });

    test('openRun ecrit run_start avec le heros, le passif, le deck et les '
        'signatures', () {
      final sink = MemoryJournalSink();
      final container = journalContainer(sink: sink);
      poseRun(container);

      container.read(runJournalProvider.notifier).openRun();

      expect(sink.events, hasLength(1));
      final e = sink.events.single;
      expect(e['type'], 'run_start');
      expect(e['seq'], 1);
      expect(e['run'], '20261205-140000-paladin');
      expect(e['hero'], 'paladin');
      expect(e['passive'], isNull);
      final deck = e['deck'] as List;
      expect(deck, hasLength(5));
      expect((deck.first as Map)['rarity'], isA<String>());
      expect(e['signatures'], isA<List>());
      expect((e['signatures'] as List), isNotEmpty);
      expect(e['resumed'], false);
      expect(e['gold'], 50);
      final state = container.read(runJournalProvider);
      expect(state.fileName, 'run_2026-12-05_14-00-00_paladin.jsonl');
      expect(state.eventCount, 1);
      expect(state.active, isTrue);
    });

    test('une run reprise ouvre un nouveau fichier marque reprise', () {
      final sink = MemoryJournalSink();
      final container = journalContainer(sink: sink);
      poseRun(container);

      container.read(runJournalProvider.notifier).openRun(resumed: true);

      expect(sink.events.single['resumed'], true);
      expect(container.read(runJournalProvider).resumed, isTrue);
    });

    test('ouvrir une run pendant qu une autre est ouverte la clot en '
        'abandon', () async {
      final sink = MemoryJournalSink();
      var seconds = 0;
      final container = journalContainer(
        sink: sink,
        clock: () => DateTime(2026, 12, 5, 14, 0, seconds++),
        overrides: data(),
      );
      await container.read(gameDataLoaderProvider.future);
      final selection = container.listen(heroSelectionProvider, (_, _) {});
      addTearDown(selection.close);
      final notifier = container.read(heroSelectionProvider.notifier);
      deckComplet(notifier, () => container.read(heroSelectionProvider));

      notifier.startRun();
      notifier.startRun();

      expect(sink.events.map((e) => e['type']), [
        'run_start',
        'run_end',
        'run_start',
      ]);
      expect(sink.events[1]['cause'], 'abandoned');
      expect(sink.fileNames.toSet(), hasLength(2));
    });

    test('un journal ferme n ecrit rien', () {
      final sink = MemoryJournalSink();
      final container = journalContainer(sink: sink);
      poseRun(container);

      container.read(runJournalProvider.notifier).closeRun(RunEndCause.death);
      container.read(runProvider.notifier).takeDamage(5);

      expect(sink.events, isEmpty);
      expect(container.read(runJournalProvider).active, isFalse);
    });
  });
}
