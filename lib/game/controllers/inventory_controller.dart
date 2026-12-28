import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/inventory_state.dart';
import '../../models/data/relic_data.dart';
import 'run_controller.dart';

class InventoryController extends Notifier<InventoryState> {
  @override
  InventoryState build() {
    return const InventoryState();
  }

  /// Remplace intégralement l'état par une sauvegarde chargée
  void hydrate(InventoryState savedState) {
    state = savedState;
  }

  /// Le seul gain d'or : il compte dans les statistiques de la run.
  void gainGold(int amount) {
    ref.read(runProvider.notifier).countGold(amount);
    state = state.copyWith(gold: state.gold + amount);
  }

  /// Rend au héros [amount] d'or qu'un voleur lui avait pris : c'était déjà le
  /// sien, et ce n'est pas un gain (biomes, vague 6, M161).
  void returnGold(int amount) =>
      state = state.copyWith(gold: state.gold + amount);

  bool spendGold(int amount) {
    if (state.gold < amount) return false;
    state = state.copyWith(gold: state.gold - amount);
    return true;
  }

  /// Retire jusqu'à [amount] d'or, sans passer sous 0 ; rend ce qui a été retiré.
  int loseGold(int amount) {
    final lost = amount < state.gold ? amount : state.gold;
    state = state.copyWith(gold: state.gold - lost);
    return lost;
  }

  void addRelic(RelicData relic) {
    state = state.copyWith(relics: [...state.relics, relic]);
    if (relic.trigger == RelicTrigger.startOfRun) {
      ref.read(runProvider.notifier).applyRelicEffect(relic);
    }
  }

  void buyShopExpansion() {
    state = state.copyWith(bonusShopCards: state.bonusShopCards + 1);
  }

  void removeRelics(List<String> relicIds) {
    final List<RelicData> newRelics = List.from(state.relics);
    for (final id in relicIds) {
      final index = newRelics.indexWhere((r) => r.id == id);
      if (index != -1) {
        newRelics.removeAt(index);
      }
    }
    state = state.copyWith(relics: newRelics);
  }

  void reset({
    int initialGold = 50,
    List<RelicData> initialRelics = const [],
    int initialBonusShopCards = 0,
  }) {
    state = InventoryState(
      gold: initialGold,
      relics: initialRelics,
      bonusShopCards: initialBonusShopCards,
    );
  }
}

final inventoryProvider =
    NotifierProvider<InventoryController, InventoryState>(InventoryController.new);
