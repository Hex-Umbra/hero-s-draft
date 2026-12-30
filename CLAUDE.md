# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

"Hero's Draft" is a roguelike deckbuilder built with **Flutter**, using the **Flame** engine for game rendering and **Riverpod** for state management. It features turn-based combat, hero classes with unique passives, a procedural world map, relics, a shop, narrative events, and a full deckbuilding/forge loop. The game is **100% data-driven**: cards, enemies, heroes, relics, passives, events, forge upgrades, level-up rewards, and patch notes are all defined in JSON under `assets/data/` rather than hardcoded.

## Commands

- Install dependencies: `flutter pub get`
- Run the app: `flutter run`
- Run all tests: `flutter test`
- Run a single test file: `flutter test test/unit/combat_controller_test.dart`
- Run a single test by name: `flutter test --plain-name "test description"`
- Lint/analyze: `dart analyze` — **must be run and be clean (zero issues) after any code change**, before considering work done
- Build: `flutter build <apk|ios|web|windows|macos|linux>`

Lint rules come from `package:flutter_lints/flutter.yaml` (see `analysis_options.yaml`).

## Architecture

The codebase strictly separates three layers — never mix them:

- **Rendering (Flame)** — `lib/game/`
  - `HerosDraftGame` is the root game class orchestrating all Flame components.
  - `lib/game/components/` — `CardComponent`, `FloatingText`, `EffectIcon`, entity components (`entities/`), particle/shake/juice effects (`visual_effects/`), Flame-hosted widgets (`widgets/`).
  - `lib/game/systems/` — standalone game systems.
  - `lib/game/services/` (incl. `effects/` and `enemy_effects/`, the enemy-side interpreter of intent effects) — game-level services.
  - Flame components are visual/reactive only: they read Riverpod state and render it, they never own game logic.

- **State & business logic (Riverpod)** — `lib/game/controllers/`
  - `RunController` — run-wide state (health, mana, armor, buffs, map position, relics, the end-of-loop choice, the run's statistics, its victory and score); split into focused managers under `run/`: `player_stats_manager.dart`, `map_progression_manager.dart`, `gold_manager.dart`; `run/run_location_providers.dart` derives the current location and its bosses from the run's biome, the only place they are read from.
  - `DeckNotifier` (`deck_controller.dart`) — hand/draw/discard/exhaust pile management.
  - `CombatController` — turn flow, enemy intents, damage resolution; split into `combat/status_effect_processor.dart` and `combat/turn_phase_manager.dart`.
  - `RewardController` — post-combat rewards and relic choices.
  - `ShopController` — shop inventory/purchases.
  - `EventController` — random narrative event resolution.
  - `InventoryController` — relic inventory.
  - `CheckpointNotifier` (`checkpoint_controller.dart`) — `checkpointProvider` / `autosaveOrchestratorProvider`: triggers the autosave when a map node is resolved, and erases the save at the hero's death and at the victory, both judged once the card or action is fully resolved.
  - `FinalBossMemoryNotifier` (`final_boss_memory_controller.dart`) — what the final boss remembers from one run to the next. `FlashSettingNotifier` (`flash_setting_controller.dart`) — the player's flash setting; `flashPlayOf` (`lib/game/systems/flash_rules.dart`) is the only place that translates it.
  - All shared/business state lives in Riverpod 2.x `Notifier`s here (`extends Notifier<T>`, exposed via `NotifierProvider`; for state that lives only as long as one screen, `extends AutoDisposeNotifier<T>`, exposed via `NotifierProvider.autoDispose` — the first is `heroSelectionProvider`, `hero_selection_controller.dart`, which the screen must `ref.watch`) — never in UI widgets or Flame components, and never as global variables/singletons. The migration off `StateNotifier` is complete for the controllers; the only remaining `StateNotifier` is the UI-local toast queue in `lib/ui/widgets/notification_overlay.dart`, which holds no business state. Do not add new ones.

- **Data layer** — `lib/models/data/` holds models mapping 1:1 to the JSON assets (`card_data.dart`, `enemy_data.dart`, `hero_data.dart`, `relic_data.dart`, `passive_data.dart`, `signature_data.dart`, `event_data.dart`, `forge_upgrade_data.dart`, `level_up_reward_data.dart`, `charge_data.dart`, `audio_data.dart`, `xp_curve_data.dart`, `encounter_rules_data.dart` (the encounter rules of `encounters.json`: the loop of biomes, levels, tier table, strength, promotion, boss curve, reward, effect families, champion, and the optional finale), `enemy_scenes.dart` (an enemy's `scenes.json`), `effect_icon_table.dart`, `tier_mark_data.dart`, `location_data.dart`), aggregated via `game_data_registry.dart`. Two of them read images from the asset manifest: `location_data.dart` pairs each location's `location.json` (its names, its portal, its backdrops' animations and layers) with its images, and `tier_mark_data.dart` reads the tier marks without any JSON. The other files of the folder are no entity of their own: the blocks nested in an enemy's file (`enemy_phase_data.dart`, `enemy_hatching.dart`, `enemy_collapse.dart`, `enemy_parts.dart`, `enemy_piece.dart`, `enemy_innocence.dart`, `contract_data.dart`, `fault_price.dart`, `target_selector.dart`, `sprite_facing.dart`, `enemy_look.dart`, `gesture_table.dart`, `enemy_call.dart`, `enemy_dialogues.dart`) and an enemy's own values (`enemy_values.dart`); those of cards, signatures and passives (`card_delta.dart`, `signature_evolution_data.dart`, `passive_feeds.dart`, `stat_rule.dart`, `lot_rules.dart`); those of a location (`portal_look.dart`, `decor_layers.dart`, `decor_frame.dart`); and shared helpers (`bilingual_pair.dart`, `effect_kind.dart`, `hero_skills_link.dart`, `model_extensions.dart`). `lib/models/` (top level) holds runtime instances/state (`card_instance.dart`, `signature_instance.dart`, `enemy_instance.dart`, `combat_state.dart`, `status_effect.dart`, `act_stage.dart` (the one computation of an act's loop, place and level), `run_stats.dart`, `run_score.dart`, `rewind_state.dart`, `final_boss_memory.dart`, `flash_setting.dart`, etc.).

- **Services** — `lib/services/`
  - `gameDataLoaderProvider` (`game_data_service.dart`) — a `FutureProvider<GameDataRegistry>` that async-loads and caches all JSON asset data at startup. There is no `GameDataService` class; the provider *is* the entry point. `loadGameDataRegistry(bundle)` is the **single declaration of the game's entity sources**; production and the tutorial test registry both go through it.
  - `GameDataLoader` / `EntitySource` (`game_data_loader.dart`) — the generic loader. An `EntitySource` is an asset **path pattern** plus a `fromJson`: the pattern both selects the files and injects the fields the directory imposes, from the segments it captures (`*` matches exactly one segment, so segment count alone separates `classes/*/class.json` from `classes/*/skills/*.json`). Errors are accumulated across every category and raised once by `throwIfFailed()`. Two public helpers serve the sources that are not JSON entities: `assetsMatching(pattern)` returns the manifest keys a pattern matches and the segments it captures, without reading any file, and `fault(message)` adds a fault that `throwIfFailed()` raises with the others. The `bundle` is a parameter rather than a hardcoded `rootBundle` — that is the seam that makes the loader testable on a chosen asset tree.
  - `MapGeneratorService` plus `lib/services/map/` (`map_node_generator.dart`, `map_connection_builder.dart`, `map_content_placer.dart`, `map_validator.dart`) — procedural world-map generation, decomposed into generate → connect → place-content → validate stages.
  - `SaveService` (`lib/services/save_service.dart`) — serialises `RunState`/`DeckState`/`InventoryState`, three keys, into a single versioned JSON blob under one `shared_preferences` key. Never called mid-combat; refuses a finished run.
  - `FinalBossMemoryService` (`final_boss_memory_service.dart`) — the final boss's memory, under its own key, outside the run's save. `RunClock` (`lib/game/services/run_clock.dart`) measures the run's play time.

- **UI (Flutter)** — `lib/ui/`
  - `lib/ui/screens/` — Home, Splash, HeroSelection, Map, Game, Draft, BossCardDraft, Deck (`deck_screen.dart`), Shop, Event, Rest/RestCardSelection, RelicExchange, PatchNotes, CardDictionary, ForgeFusion, Portal (the end-of-loop choice, mounted by the Map screen in place of the map), Scores.
  - `lib/ui/widgets/` — reusable widgets, grouped by feature (`draft/`, `forge/`, `hud/` incl. `hud/dialogs/`, `map/` incl. `map/dialogs/`, `portal/`, `relic_carousel/`, `scores/`, `speech/`, `ui_card/`).
  - `lib/ui/theme/` — app-wide theme/design tokens (`app_theme.dart`).
  - UI widgets and Flame components must stay decoupled: no Flame references inside UI code, no Flutter widget trees inside Flame components.

- **Showcase site** — `site/` — a static site served from the VPS root, with no build step and no npm dependency. `site/_site/versions.json` is its source of truth; `site/_site/js/model.js` holds the pure logic and is tested with `node --test` run from `site/`. Deployed by `.github/workflows/site.yml`, never by hand. No link to the game code.

- **Tooling** — `tool/` — two scripts. `sync_assets.dart` regenerates `pubspec.yaml`'s `assets:` section from the real contents of `assets/`. Flutter's asset declarations are not recursive at any level, so every class and enemy folder needs its own line; an undeclared folder loads in development and silently vanishes from a build. `--check` exits 1 if the section has drifted. Covered by `test/unit/sync_assets_test.dart`. `simulations/d26_economy_sim.dart` is the deck-economy simulation behind the brainstorm v3 decisions (report: `docs/possible_upgrades/30-09-2026_simulation_D26_economie_Fable5.md`), with its last full output next to it as `d26_reference_output.md`. **It is a brainstorm-time instrument, frozen since ADR-108 (2026-10-13)**: no wave re-runs, realigns or diffs it, and a value it measured is amended like any other acquired decision, by the owner. It may stop running when a wave changes a schema it reads; the next brainstorm that needs it realigns it. Not a test, not declared in `pubspec.yaml`, must stay `dart analyze` clean. `tool/run_journal/` holds the debug-only run journal's difficulty targets (`difficulty_targets.json`), its [README](tool/run_journal/README.md) and `analyse_journal.py`, a standard-library Python script that turns journals (`.jsonl`, console `.log`, testers' zips) into one HTML page of per-act tables and charts, its calculations tested by `test_analyse_journal.py` (`python -m unittest discover tool/run_journal`); the journal's output goes to the gitignored `run_journal/` at the repo root.

- **Tutorial system** — `lib/tutorial/` (with `widgets/`) — onboarding/tutorial engine, separate from the main game loop.

- **Localization** — dual system:
  - `lib/l10n/` (ARB files) drives Flutter-widget-level UI strings via `flutter_localizations`/`intl`.
  - All game *content* (card/enemy/relic/event/passive text) is localized inline in the JSON data as bilingual key pairs, not via ARB. **Every JSON entry with user-facing text must include both `_fr` and `_en` variants**, and the corresponding Dart model in `lib/models/data/` must be updated whenever a JSON schema changes.
  - Supported locales: French and English.

- **Persistence** — `shared_preferences` for run state, settings and the final boss's memory (see `SaveService`, `lib/services/save_service.dart`).

## Data-Driven Content Workflow

**One entity, one file, and the directory carries the ownership.** A signature filed under `assets/data/classes/paladin/skills/` *is* a paladin signature — the loader injects that from the path, and a JSON claiming otherwise fails to load.

```
assets/data/
├── audio.json, patch_notes.json,   # flat: single configuration documents, not catalogues
│   xp_curve.json, effect_icons.json, encounters.json   # its optional "finale" names the finale's location, outside loop.order
├── cards/<id>.json                 # neutral cards; likewise relics/, events/,
│                                   #   forge_upgrades/, passives/, level_up_rewards/, charges/
├── cards/<passive>/<id>.json       # lot cards: the folder is the passive
├── tier_marks/tier_<n>.png         # the tier marks, one per tier: read from the asset manifest, no JSON
├── locations/<id>/{location.json, combat.png}   # one location (biome): its names and its combat backdrop;
│                                   #   any other non-PNG file fails the load, and so does a location without a boss.
│                                   #   An animated backdrop adds its sheet of poses, combat_anim.png, and its loop,
│                                   #   "animations": {"combat": {"at", "size", "loop"}} in location.json: one without the other fails the load;
│                                   #   an optional "closing" next to "loop" plays once when the boss falls.
│                                   #   "portal" (the colours of its opening) is required in every location.json.
│                                   #   A backdrop made of "layers" adds a pieces/ folder: one shadow and one statue per biome of the loop and per place
├── classes/<id>/{class.json, <id>.png, combat.png, combat_shadow.png, skills/<id>.json}
└── enemies/<id>/{enemy.json, sprite.png, sprite_shadow.png}   # an ordinary enemy lists its biomes in "locations"; a boss ("boss": "<location>") adds head.png instead
                                    #   any other image is named by its path in enemy.json: a phase's own sprite and its shadow,
                                    #   the scenery drawn apart from the creature ("pieces": a cage, a sack, a well), and the
                                    #   three images of each Contract (trait "contracts": "cardPath", "heroSheetPath", "bearerSheetPath").
                                    #   A boss made of parts ("parts": {"members": [...]}) has no intents of its own: each member
                                    #   is an enemy folder of its own, "summonedOnly": true, without "locations".
                                    #   An enemy that changes with the hero's class ("byHeroClass") names its images there, one block
                                    #   per class, every class required: "spritePath", "shadowPath", a boss's "headPath"; none of them at the
                                    #   root. An optional shared "vortexPath" at the root needs its place, "vortex": [x, y], in every block.
                                    #   An enemy played in image sequences adds a scenes/ folder: scenes.json and its .webp sheets, never described
                                    #   in enemy.json; an intent names its own scene ("scene"); not with "facing".
                                    #   "from": "<enemy>" at the root of scenes.json borrows every moment the file lacks from that enemy.
                                    #   A past winner turned final boss ("heirOf": "<class>", finale only, one per class) adds a "taken" block:
                                    #   the hero seized on the scores screen ("path") and the seven points its threads hold ("threads")
                                    #   "dialogues": what a boss says, by situation. The final boss's keys (traits "guarded" and "rewind", "stun",
                                    #   "call", "stopsBlow") are open to any enemy
```

To add or modify a card, signature (a file under `classes/<id>/skills/`), enemy, hero, relic, passive, event, forge upgrade, level-up reward or elemental charge:

1. **Create a file** in the right directory, shaped like a neighbouring entry. The filename **is** the `id` (`relics/iron_talisman.json` → `"id": "iron_talisman"`), in lowercase ASCII `snake_case` — enforced by `test/unit/entity_id_convention_test.dart`. For a class or an enemy it is a **folder** you create, image included, and the `id` comes from the folder name.
2. **Run `dart run tool/sync_assets.dart`** to regenerate `pubspec.yaml`'s `assets:` section — a new class or enemy folder needs its own line, and an undeclared one fails silently at build time.

A **location** (biome) is a folder too: `location.json` and `combat.png`, its `portal` block, at least one enemy whose `boss` names it, its pieces in the Void's backdrop (`locations/void/pieces/` depicts every biome of the loop, no more, no less), and its id added to `loop.order` in `encounters.json`, with its level at the same rank in `levels.places`: a folder that neither the order nor `finale.location` names fails the load, and so does an id without a folder. The finale's location stays out of the order, with exactly one boss without `heirOf`, plus one heir per hero class: a new class needs its own heir, or the load fails.

No business-logic code needs to change for pure content additions. Never write a field the directory imposes: `heroClass` in a signature file fails the load, and so do `heroClass`, `category` and `passive` in any card file. Only `id` may be restated, and only identically — it makes the file readable out of context.

`patch_notes.json` is the one exception to all of the above — it stays flat (array order *is* the semantics: index 0 is the current version) and is agent-managed; see below.

## Documentation Map

One question, one place. Never duplicate a fact across two of these — link instead.

| Question | Location |
|:---|:---|
| Where to start | `.obsidian_vault/_memory_bank/` — five short files, three of them indexes |
| Every document written on one subject | `docs/INDEX.md` — thematic index of `docs/`, links only, never facts |
| Why a decision was taken | `.obsidian_vault/_adr/` — one file per ADR, indexed by `_memory_bank/decisionLog.md` |
| A game rule | `.obsidian_vault/_rules/` — one sheet per system, indexed by `_memory_bank/productContext.md` |
| An architecture pattern | `.obsidian_vault/_patterns/` — one sheet per area, indexed by `_memory_bank/systemPatterns.md` |
| What is built, and the project metrics | `_memory_bank/progress.md` — every figure carries the date it was measured |
| What is being worked on right now | `_memory_bank/activeContext.md` — current focus plus the last three deliveries, nothing older |
| What is left to do | `docs/ROADMAP.md` — **the single planning source** |
| The programme in progress, wave by wave | `docs/chantiers/chantier_biomes/` — its `README.md` is authoritative for *how and when* the biomes programme (P-10, P-11, P-12, `0.7.1` → `0.7.8`) is delivered: waves, versions, opening gates, progress journal, art to produce, one fiche per wave. Its design decisions live in the biomes cadrage it cites (`docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md`, §3 and §4); its method is the light wave method, whose text stays in the closed bestiary programme's README (`docs/chantiers/chantier_bestiaire/README.md`, §6), inside the cycle of the orchestration file (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md`, §3 to §6). `docs/ROADMAP.md` links to it rather than repeating it (ADR-102). Each wave also leaves a technical report under `docs/superpowers/reports/` |
| What each wave of a programme brought to the game, and why | `docs/suivi_vagues_chantier/` — one file per programme delivered by waves, one short non-technical section per delivered wave, written by the wave itself. `_modele_suivi.md` is the template every such file follows: header, layout, what to write and how (brainstorm v3, D71) |
| What is designed but not built | `docs/superpowers/specs/` and `docs/superpowers/plans/`; for a programme delivered by waves, one lot file per wave under `docs/chantiers/chantier_<x>/spec/` (the light wave method, `docs/chantiers/chantier_bestiaire/README.md` §6) |
| What is explored but not decided | `docs/possible_upgrades/` |
| What the player sees | `assets/data/patch_notes.json` |
| Frozen history | `.obsidian_vault/_archive/` and `docs/archives/` — read-only |

The three index files are capped and deliberately short: they exist to be read whole, then to point you at the one sheet you actually need. Never inline a sheet's content back into its index.

`CLAUDE.md` is the authoritative agent instruction file for this repository.

## Repo-Specific Conventions

- **`patch_notes.json` is agent-managed**: never hand-edit it. It is maintained by the `patch-notes-writer` skill (`.claude/skills/patch-notes-writer/SKILL.md`), which prepends a new semver entry, writes player-facing French only, keeps `pubspec.yaml`'s `version:` field in sync with it, and adds the matching `current` entry to `site/_site/versions.json` while demoting the previous one to `stable`. Those three files carry the version number and must always move together in a single commit: `verify_version.sh` fails the release if any of them disagrees. The skill also refreshes three hardcoded fallback links, in `site/index.html` and `site/versions.html`, **and the version label spelled out in the "current" card of `site/index.html`** — refreshing only the `href`s leaves a card showing the old number while linking to the new one, a drift caught by hand at three consecutive releases before the skill was fixed. The check: `grep -rn '0\.<PREVIOUS_VERSION>' site/*.html` must return nothing.
- **The memory bank is agent-managed**: `.obsidian_vault/_memory_bank/`, `_adr/`, `_rules/` and `_patterns/` are maintained by the `memory-bank-sync` skill (`.claude/skills/memory-bank-sync/SKILL.md`). It re-measures every metric with a command before writing it, writes state rather than chronicle, keeps a version's closure facts (PR, merge commit, tag, CI) only in `progress.md`'s release history, archives rather than appends, and ends every pass with `node .claude/skills/memory-bank-sync/check.mjs` (caps in lines and bytes, index bijections, ADR numbering, cited paths). `.obsidian_vault/_archive/` is read-only.
- **The pixel-art creature chain is run by a skill**: `/workflow-creature` (`.claude/skills/workflow-creature/SKILL.md`) conducts the production of a creature sprite under `art_src/`, step by step, stopping for the owner's validation at each gate. The method lives in `art_src/docs/workflow_creature.md` and the commands in `art_src/tools/README.md`; the skill only orders the steps and says who decides. It stops at the sprite: the playable enemy under `assets/data/enemies/` is a separate request.
- **`.agents/`** holds exactly one file, `.agents/skills/game_designer.md`, defining a `game_designer` skill. The empty run-artifact directories of a past multi-agent workflow that this entry used to warn about are gone.
- Favor non-blocking animations in Flame code (`Effect`, `Future.delayed` inside `async` methods) — never block the game loop.
- Use `priority` on Flame components to manage z-ordering (e.g. background at `-100`, floating text high).
- Use `FutureProvider` for async resource loading through Riverpod.
- No dead code, unused imports, or commented-out blocks in committed code.
