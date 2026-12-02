## 6. Stratégie de State Management (Riverpod v2.5.1)

### 6.1. Inventaire Complet des Providers

**Vérifié le 2026-12-02** — 26 providers de premier niveau, `grep -rhoE "^final [a-zA-Z_]+Provider" lib/ | sort -u | wc -l` (18 le 2026-09-05). La table en groupe certains par famille et n'en reprend qu'une partie : ceux du debug, de l'éditeur de contenu, du lieu et du catalogue des charges n'y figurent pas.

| Provider | Type | État | Auto-Dispose | Rôle |
|:---|:---|:---|:---|:---|
| `runProvider` | `NotifierProvider<RunController, RunState>` | `RunState` | Non | Progression globale, stats héros, carte, reliques |
| `deckProvider` | `NotifierProvider<DeckNotifier, DeckState>` | `DeckState` | Non | 5 piles de cartes, merge, upgrade |
| `combatProvider` | `NotifierProvider<CombatController, CombatState>` | `CombatState` | Non | Combat actif, ennemis, phases, intentions |
| `inventoryProvider` | `NotifierProvider<InventoryController, InventoryState>` | `InventoryState` | Non | Or, reliques, bonus boutique |
| `eventProvider` | `NotifierProvider<EventController, EventState>` | `EventState` | Non | Événement narratif actif, choix sélectionné |
| `shopProvider` | `NotifierProvider<ShopController, ShopState>` | `ShopState` | Non | L'étal de la boutique — cartes, copie du deck, soin, Miroir —, tiré une fois par nœud et oublié au changement de nœud courant ([`_patterns/02-5`](02-5-shopcontroller.md)) |
| `rewardProvider` | `NotifierProvider<RewardController, RewardState>` | `RewardState` | Non | Butins post-combat (or, XP, reliques, cartes) — et, vague 3, les cartes trouvées et les runes que monte le boss « XP » ([`_patterns/02-8`](02-8-rewardcontroller-pilote-des-recompenses-de-co.md)) |
| `checkpointProvider` / `autosaveOrchestratorProvider` | `NotifierProvider` / `Provider` | `int` | Non | Déclenche l'autosave à la résolution d'un nœud de carte (`checkpoint_controller.dart`) |
| `deckRandomProvider` | `Provider<Random>` | — | Non | Aléatoire de pioche injectable, pour les tests de séquence (`deck_controller.dart`) |
| `audioDirectorProvider` / `musicConductorProvider` / `audioBackendProvider` | `Provider` | — | Non | Résolution moment → son et scène → musique, et le backend derrière (`services/audio/audio_providers.dart`) — voir [`_patterns/16-00`](16-00-architecture-du-systeme-audio.md) |
| `audioSettingsProvider` / `audioSettingsHydrationProvider` | `NotifierProvider` / `FutureProvider` | `AudioSettings` | Non | Réglages audio persistés hors de `SaveService` |
| `notificationProvider` | `StateNotifierProvider` | `List<GameNotification>` | Non | File de toasts, **UI-locale** : seul `StateNotifier` restant du dépôt, sans état métier (`ui/widgets/notification_overlay.dart`). Au plus `NotificationNotifier.maxVisible` visibles à la fois, la plus ancienne partant la première : **5** depuis la vague 3, **4** avant — le pire cas réaliste de l'étape « or et XP » de la victoire, une élite à seconde carte avec un passage de niveau, gardé par `notification_notifier_test.dart` ([ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) |
| `xpCurveProvider` | `Provider<XpCurveData>` | — | Non | *Vague 3.* La courbe d'XP du registre chargé, surchargeable en test ; une `StateError` explicite si le registre n'en porte pas (`services/game_data_service.dart`) — voir [`_patterns/02-1`](02-1-runcontroller-superviseur-global.md) |
| `effectRegistryProvider` | `Provider<EffectRegistry>` | `EffectRegistry` | Non | Registre d'effets Riverpodisé instanciant les 6 stratégies concrètes d'effets |
| `heroSelectionProvider` | `NotifierProvider.autoDispose<HeroSelectionNotifier, HeroSelection>` | `HeroSelection` | **Oui — le seul du dépôt** | *Vague 4 bis du bestiaire, sur sa branche* ([ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)) : l'état de l'écran de sélection du héros — la classe, le passif coché, les cartes prises —, une valeur pure (`lib/game/systems/hero_selection.dart`) qui vit le temps de l'écran ; `AutoDisposeNotifier`, premier contrôleur à lire `gameDataLoaderProvider` (`requireValue`) ; `startRun()` rejoue `clearDeck`, `startNewRun`, `initializeStarterDeck` (`hero_selection_controller.dart`) |
| `gameDataLoaderProvider` | `FutureProvider<GameDataRegistry>` | `GameDataRegistry` | Non | Chargement asynchrone des entités du jeu, déclarées en `EntitySource` et appariées par motif de chemin — voir [`_patterns/17-00`](17-00-chargeur-de-donnees-generique-et-motifs-de-che.md). `patch_notes.json` reste hors de cette chaîne |

### 6.2. Principes Appliqués

1. **Immuabilité d'état** : Tous les contrôleurs `Notifier` émettent de nouveaux objets d'état via `state = state.copyWith(...)`. Les listes et collections internes sont recréées à chaque modification (pas de mutation directe in-place) afin de garantir la réactivité de Riverpod et d'éviter les bugs de cache d'état.
2. **Découplage Interne et ref.read** : Au lieu d'injecter des dépendances via des paramètres de constructeur, les contrôleurs accèdent les uns aux autres à l'aide de `ref.read` en interne (par exemple, `ref.read(runProvider.notifier)` au sein de `CombatController`). Cela résout les problèmes de dépendances circulaires lors de l'initialisation des providers et allège considérablement la signature des contrôleurs. **Une exception, et une seule** : `ShopController.build` écoute `runProvider.select((run) => run.currentNodeId)` par **`ref.listen`**, pour oublier l'étal au changement de nœud — le premier Notifier du dossier à écouter un autre provider ; **`ref.watch` y lèverait l'assertion de Riverpod « Cannot use ref functions after the dependency of a provider changed »** au premier `ref.read` d'une méthode ([ADR-106](../_adr/ADR-106-fusion-egale-forge.md)).
3. **Immuabilité Stricte de `CardInstance`** : Les instances de cartes sont garanties 100% immuables. Tous les attributs sont marqués `final`. Les listes d'améliorations de la forge (`forgeUpgrades`) sont converties en listes non modifiables (`List<String>.unmodifiable`) lors de l'instanciation de `CardInstance`. Toute mutation donne obligatoirement lieu à une nouvelle carte via l'appel à `copyWith`.
4. **Pas de logique dans les vues** : Les widgets et écrans UI observent l'état via `ref.watch(provider)` pour reconstruire l'interface de manière réactive, et délèguent toutes les actions logiques en invoquant les méthodes des contrôleurs via `ref.read(provider.notifier).method()`.
5. **Providers persistants** : Tous les providers de run et de combat sont configurés sans `autoDispose` pour maintenir l'état du jeu à travers les transitions d'écrans du cycle de vie de l'application. **Une exception, d'une autre nature** (vague 4 bis du bestiaire, [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)) : `heroSelectionProvider`, `NotifierProvider.autoDispose` sur un `AutoDisposeNotifier`, porte l'état d'**un écran**, pas de la run — une sélection neuve à chaque ouverture. **Piège** : l'écran doit l'observer (`ref.watch` dans `build`) ; un `ref.read` dans un geste sans observateur le recrée vide. Son test l'écoute (`container.listen`), relâche l'écoute, `await container.pump()`, et constate qu'il s'est vidé.
6. **Riverpodisation de l'EffectRegistry** : Pour supprimer l'état statique global mutable d'`EffectRegistry`, celui-ci est désormais instancié de manière immutable et exposé par le provider `effectRegistryProvider`. Ce registre de stratégies concrètes d'effets est dynamiquement passé à `EffectResolver.resolveCard` à chaque exécution de carte.
7. **Suppression des Callbacks Obsolètes** : Les callbacks orphelins de `HerosDraftGame` (`onPlayerTakeDamage`, `onPlayerHeal`, `onPlayerGainArmor`) ont été entièrement nettoyés de l'instanciation de `HerosDraftGame` dans `GameScreen` pour respecter les principes de découplage de Riverpod.


### 6.3. Sérialisation

| Modèle | `fromJson`/`toJson` | Statut |
|:---|:---|:---|
| `CombatState`, `EnemyInstance`, `EnemyIntent`, `EntityStats`, `StatusEffect`, `MapNode` | ✅ Oui | Round-trip complet |
| `CardInstance`, `EventState`, `InventoryState`, `ShopState` | ❌ Non | Runtime uniquement |
