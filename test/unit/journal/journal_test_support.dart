import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/services/journal/journal_providers.dart';
import 'package:roguelike_card_game/game/services/journal/journal_sinks.dart';
import 'package:roguelike_card_game/models/journal/difficulty_targets.dart';

import '../shipped_data.dart';

/// Une sortie en memoire : chaque ligne recue est decodee.
class MemoryJournalSink implements JournalSink {
  final List<Map<String, Object?>> events = [];
  final List<String> fileNames = [];

  @override
  void write(String fileName, String line) {
    fileNames.add(fileName);
    events.add(jsonDecode(line) as Map<String, Object?>);
  }
}

/// Un conteneur dont le journal ecrit dans [sink], avec une horloge fixe sauf
/// si [clock] en donne une autre ; [overrides] ajoute d'autres surcharges.
ProviderContainer journalContainer({
  MemoryJournalSink? sink,
  DifficultyTargets? targets,
  DateTime Function()? clock,
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      journalSinksProvider.overrideWithValue([sink ?? MemoryJournalSink()]),
      difficultyTargetsProvider.overrideWithValue(targets),
      journalClockProvider.overrideWithValue(
        clock ?? () => DateTime(2026, 12, 5, 14, 0, 0),
      ),
      shippedEncounterRulesOverride(),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}
