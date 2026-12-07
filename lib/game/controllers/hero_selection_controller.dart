import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/card_instance.dart';
import '../../models/data/card_data.dart';
import '../../models/data/hero_data.dart';
import '../../models/data/hero_skills_link.dart';
import '../../models/data/passive_data.dart';
import '../../services/game_data_service.dart';
import '../systems/hero_selection.dart';
import 'deck_controller.dart';
import 'run_controller.dart';
import 'run_journal_controller.dart';

/// L'etat de l'ecran de selection du heros (spec 2026-12-02, §6.2). Il ne vit
/// que le temps de l'ecran : une selection neuve a chaque ouverture (A4).
final heroSelectionProvider =
    NotifierProvider.autoDispose<HeroSelectionNotifier, HeroSelection>(
      HeroSelectionNotifier.new,
    );

class HeroSelectionNotifier extends AutoDisposeNotifier<HeroSelection> {
  @override
  HeroSelection build() =>
      HeroSelection.initial(ref.watch(gameDataLoaderProvider).requireValue);

  void chooseHero(HeroData hero) => state = state.withHero(hero);

  void choosePassive(PassiveData passive) =>
      state = state.withPassive(passive);

  /// Rend l'issue du geste ; la selection est gardee telle que `toggle` la rend.
  CardToggle toggleCard(CardData card) {
    final result = state.toggle(card);
    state = result.selection;
    return result.outcome;
  }

  /// Lance la run : la classe, son passif, ses signatures et les cartes prises.
  /// L'ordre des trois appels est celui de l'ecran d'avant. La navigation reste
  /// a l'ecran.
  void startRun() {
    if (!state.isComplete) {
      throw StateError('Le deck de depart n est pas complet.');
    }
    if (kDebugMode) {
      ref.read(runJournalProvider.notifier).closeRun(RunEndCause.abandoned);
    }
    ref.read(deckProvider.notifier).clearDeck();
    ref
        .read(runProvider.notifier)
        .startNewRun(
          state.hero,
          state.passive,
          state.hero.getSignatures(state.registry),
        );
    ref.read(deckProvider.notifier).initializeStarterDeck([
      for (final card in state.deck) CardInstance(data: card),
    ]);
    if (kDebugMode) ref.read(runJournalProvider.notifier).openRun();
  }
}
