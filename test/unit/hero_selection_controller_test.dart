import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/hero_selection_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/hero_selection.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Le controleur de l'ecran de selection du heros (spec 2026-12-02, §6.2) :
/// les gestes, le lancement de la run, la vie du fournisseur `autoDispose`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;

  // `setUpAll` : `GameDataRegistry` ecrit un singleton statique dans son
  // constructeur.
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  Future<ProviderContainer> open() async {
    final container = ProviderContainer(
      overrides: [
        gameDataLoaderProvider.overrideWith((ref) async => registry),
      ],
    );
    addTearDown(container.dispose);
    await container.read(gameDataLoaderProvider.future);
    return container;
  }

  // Sans ecouteur, le fournisseur `autoDispose` se libere par une tache
  // differee et un geste pourrait tomber sur un etat neuf.
  Future<ProviderContainer> openListened() async {
    final container = await open();
    final sub = container.listen(heroSelectionProvider, (_, _) {});
    addTearDown(sub.close);
    return container;
  }

  void deckComplet(HeroSelectionNotifier notifier, HeroSelection Function() s) {
    notifier.toggleCard(s().draft.lot[0]);
    notifier.toggleCard(s().draft.lot[1]);
    for (var i = 0; i < 3; i++) {
      notifier.toggleCard(s().draft.neutrals[i]);
    }
  }

  test('build rend la selection initiale', () async {
    final container = await open();

    final selection = container.read(heroSelectionProvider);

    expect(selection.hero.id, 'paladin');
    expect(selection.passive!.id, 'regen_armor');
    expect(selection.chosen, isEmpty);
  });

  test('toggleCard rend taken, returned, refused', () async {
    final container = await openListened();
    final notifier = container.read(heroSelectionProvider.notifier);
    HeroSelection s() => container.read(heroSelectionProvider);
    final lot = s().draft.lot;

    expect(notifier.toggleCard(lot[0]), CardToggle.taken);
    expect(notifier.toggleCard(lot[1]), CardToggle.taken);
    expect(notifier.toggleCard(lot[2]), CardToggle.refused);
    expect(notifier.toggleCard(lot[0]), CardToggle.returned);

    expect(s().chosen.map((c) => c.id), [lot[1].id]);
  });

  test('startRun incomplet leve et ne touche ni la run ni le deck', () async {
    final container = await openListened();
    final notifier = container.read(heroSelectionProvider.notifier);
    final run = container.read(runProvider);

    expect(notifier.startRun, throwsStateError);

    expect(identical(container.read(runProvider), run), isTrue);
    expect(container.read(deckProvider).masterDeck, isEmpty);
  });

  test('startRun complet : la classe, le passif, les signatures, les cinq '
      'cartes', () async {
    final container = await openListened();
    final notifier = container.read(heroSelectionProvider.notifier);
    HeroSelection s() => container.read(heroSelectionProvider);
    notifier.chooseHero(
      registry.heroes.firstWhere((h) => h.id == 'berserker'),
    );
    deckComplet(notifier, s);

    notifier.startRun();

    final run = container.read(runProvider);
    expect(run.heroClassId, 'berserker');
    expect(run.activePassive!.id, 'rage');
    expect(run.signatures.map((sig) => sig.data.id), [
      'reckless_strike',
      'rage_form',
    ]);
    expect(
      container.read(deckProvider).masterDeck.map((c) => c.data.id),
      s().deck.map((c) => c.id),
    );
  });

  test('startRun d une run de debug : le mode pose a l accueil devient '
      'effectif', () async {
    final container = await openListened();
    final notifier = container.read(heroSelectionProvider.notifier);
    container.read(debugRunProvider.notifier).requestDebugRun();
    deckComplet(notifier, () => container.read(heroSelectionProvider));

    notifier.startRun();

    expect(container.read(debugRunProvider).isDebugRun, isTrue);
  });

  test('le fournisseur vit tant qu on l ecoute et se vide ensuite', () async {
    final container = await open();
    final sub = container.listen(heroSelectionProvider, (_, _) {});
    container
        .read(heroSelectionProvider.notifier)
        .chooseHero(registry.heroes.firstWhere((h) => h.id == 'mage'));
    await container.pump();
    expect(container.read(heroSelectionProvider).hero.id, 'mage');

    sub.close();
    await container.pump();

    expect(container.exists(heroSelectionProvider), isFalse);
    expect(container.read(heroSelectionProvider).hero.id, 'paladin');
  });
}
