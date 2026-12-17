### 18.1. Le Journal de Run — Événements, Point d'Acte et Cibles de Difficulté

*Fusionné dans `main` le 2026-12-07 par la PR #76 (`932081df`), hors des vagues ; conception :
[la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md) (approuvée le 05/12),
[le plan](../../docs/superpowers/plans/2026-12-05-journal-de-run.md), [tests
manuels](../../docs/superpowers/reports/2026-12-05-journal-de-run-tests-manuels.md) ; mode d'emploi :
[`tool/run_journal/README.md`](../../tool/run_journal/README.md). Complété par la vague 7 du bestiaire,
dans `main` depuis le 2026-12-09 — [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md),
point 10.*

> [!IMPORTANT]
> **Écrit aussi en release depuis la PR #81** (`ebc938fd`, dans `main`, hors des vagues ; [spec](../../docs/superpowers/specs/2026-12-10-export-journal-de-run-design.md)) : une seule porte,
> `journalRecordingGateProvider` — toujours ouverte en debug ; en release, si l'interrupteur des Paramètres
> (`journalRecordingProvider`, activé par défaut) est actif et qu'un dossier existe (`journalFolderProvider` :
> `run_journal` du dépôt en debug, celui des données de l'application en release, élagué aux 100 plus
> récents, `journal_files.dart`). Les Paramètres exportent les journaux en un zip (`journal_export.dart`), sans
> donnée personnelle ; rien sur le web. La console et les cibles (`difficultyTargetsProvider`) restent au debug. **Le journal mesure, il ne corrige pas** : il lit les contrôleurs,
> n'écrit jamais l'état du jeu, et aucun réglage de difficulté ne s'en déduit automatiquement.

**Le contrôleur** — `RunJournalController` (`lib/game/controllers/run_journal_controller.dart`,
`runJournalProvider`, un `Notifier<RunJournalState>`) écoute `combatProvider`, `runProvider`,
`inventoryProvider`, `deckProvider`, `eventProvider` et `shopProvider` par `ref.listen` et en tire les
événements ; les contrôleurs lui signalent aussi ce que l'état ne dit pas — la rencontre composée
(`encounter`), les cartes et signatures jouées, les coups reçus (`heroHit`), les PV payés (`hpPaid`, vague 7),
l'XP gagnée, le choix d'une récompense de niveau, la fin d'un nœud ou d'un acte, l'ouverture et la clôture
d'une run (`openRun`, `closeRun`, la sauvegarde comprise). Ses événements : `run_start`, `encounter`, `turn_end`, `combat_end`, `choice`, `economy`, `act_end`, `run_end`
(`JournalEvent`, `lib/models/journal/journal_event.dart`), chacun avec un socle commun — numéro d'ordre,
horodatage, identifiant de run, acte, niveau, nœud, type.

**Les sorties** — `journalSinksProvider` (`lib/game/services/journal/journal_providers.dart`) : un
`FileJournalSink`, une ligne JSON par événement dans
`<racine du dépôt>/run_journal/run_<date>_<héros>.jsonl`, le dossier trouvé depuis l'exécutable
(`journalDirectory`, surchargeable par `--dart-define=RUN_JOURNAL_DIR`), et un `ConsoleJournalSink`,
`[journal] ` suivi de la même ligne — le seul en build web. `journalClockProvider` et
`journalVersionProvider` (la version lue dans `pubspec.yaml`) se surchargent en test. Le dossier
`run_journal/` est ignoré par git (`.gitignore`).

**Le point d'acte, calculé une seule fois, par le jeu** — `ActReportRules.compute`
(`lib/game/systems/journal/act_report_rules.dart`, pur) juge chaque critère par cellule (`all`, `combat`,
`elite`, `boss`, `last`) contre `DifficultyTargets` (`lib/models/journal/difficulty_targets.dart`), lu au
lancement dans `tool/run_journal/difficulty_targets.json` par `difficultyTargetsProvider`. Le même
`ActReport` va dans l'événement `act_end` (pour Claude, qui le lit en direct) et dans l'onglet Journal du
tiroir de debug (`DebugJournalTab`, [`_patterns/18-00`](18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md)).
`CombatTally` compte un combat tour à tour, `CombatRecord` en garde le bilan, `NodeSnapshot` l'état du
héros à un nœud, `EncounterRecord` la rencontre composée.

| Critère (`Criterion`) | Ce qu'il mesure |
|:---|:---|
| `kill_death_ratio` | tours pour mourir sur tours pour tuer, d'un combat |
| `combat_turns` | les tours d'un combat — **en alerte** à l'élite et au boss depuis la vague 7 (B209) |
| `never_acted` | la part des combats gagnés avant toute action ennemie |
| `wear` | l'usure, **brute** depuis la vague 7 : les PV perdus sous les coups, après l'Armure, sans soins déduits, ticks de Poison et de Feu ennemis et marques compris (B213) ; les PV payés pour une carte en cellule `paid`, l'usure nette en cellule `net`, sans cible |
| `peak` | *vague 7* : le plus gros total de dégâts bruts, avant l'Armure, subi sur une phase ennemie, sur les PV max — jugé sur la moyenne des pics de l'acte ; une cellule « pic max », sans cible (B212, S13) |
| `armor_absorbed` | la part des dégâts bruts arrêtés par l'Armure |
| `power_ratio` | le rapport de puissance du héros — **sa formule vit ici depuis la vague 7** (`ActReportRules.playerPower`, `expectedPower`), le moteur n'en ayant plus besoin ; `priceToBudget` est parti |
| `economy` | l'or et les choix, affichés sans verdict |

**Les cibles, sans code** — `criteria` (par critère, par cellule, `min` et/ou `max`, une `margin` en
deçà de laquelle un écart reste « à la limite ») ; `acts` (une surcharge d'acte remplace l'entrée entière
d'un critère — les actes 1 et 2 ne surchargent que cinq critères, pour ne juger que le « trop dur »,
B221) ; **`classes`** (vague 7, B214 : vide, une cible se cherche dans la classe et l'acte, puis la classe,
puis l'acte, puis la base ; une clé inconnue est refusée ; la classe du run s'affiche dans l'onglet).
Les verdicts (`Verdict`) : `in`, `edge` (orange), `out` (rouge) et, depuis la vague 7, **`alert`** — une
cellule marquée `"alert": true` ne donne jamais « hors cible », tout écart y est orange avec une pastille
d'avertissement (A30, S14).

**La trace d'une rencontre** (vague 7, A34 ; lot 2, C18 — [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)) :
`EncounterRecord` et l'événement `encounter` écrivent `m` (celui de l'acte, avant le nœud), `reward` (la
récompense du nœud), `places` et, par ennemi, `id`, `tier`, `hp`, `damage`, `m`, `k`, `champion`, `xp`,
`gold` (`tier` nul pour un boss, que le rapport écrit « — », depuis la vague 10) ; l'onglet Journal du tiroir lit « m 1.60 » au lieu du budget — la même rencontre que
`CombatDebugLogger` imprime ([`_patterns/03-5`](03-5-combatdebuglogger-service-de-journalisation-m.md)).

Tests : `test/unit/journal/` (`difficulty_targets_test.dart`, `act_report_rules_test.dart`,
`journal_output_test.dart`, `run_journal_run_test.dart`, `run_journal_combat_test.dart`,
`run_journal_economy_test.dart`), `test/unit/combat_debug_logger_test.dart`.
