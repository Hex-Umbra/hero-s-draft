# Le journal de run chez les testeurs — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** le journal de run s'écrit dans le build release Windows, sous un interrupteur des Réglages activé par défaut, et un bouton exporte les journaux en un zip à envoyer sur Discord.

**Architecture :** une seule décision « enregistrer ? » prise par `RunJournalController.openRun` (build × dossier × interrupteur), un dossier de journal résolu au démarrage (dépôt en debug, dossier de données de l'application en release), des fonctions pures pour l'élagage, le filtrage et le zip, un service d'export derrière un seam de boîte de dialogue, et une section de l'écran Réglages qui ne fait qu'appeler.

**Tech Stack :** Flutter, Riverpod 2 (`Notifier`), `shared_preferences`, `path_provider` (nouvelle dépendance directe, déjà transitive), `archive` (nouvelle dépendance), `file_picker` 13 (`FilePicker.saveFile`).

**Spec :** [`docs/superpowers/specs/2026-12-10-export-journal-de-run-design.md`](../specs/2026-12-10-export-journal-de-run-design.md)

**Branche :** `feat/v0.6.8-export-journal` (déjà créée, le design y est committé). Travail dans le checkout principal, pas de worktree.

## Global Constraints

- `dart analyze` propre (zéro problème) à la fin de chaque tâche ; `flutter test` vert. Jamais `dart format`.
- `dart:io` reste importé **dans un seul fichier** de `lib/` : `lib/services/content_editor/content_file_system_io.dart`. Tout accès disque passe par `ContentFileSystem` (`contentFileSystemProvider`). La plateforme se teste avec `kIsWeb` et `defaultTargetPlatform` (`package:flutter/foundation.dart`).
- Le journal ne doit jamais arrêter ni ralentir le jeu : toute erreur disque, préférence ou export est avalée et tracée (`debugPrint('[journal] …')`), jamais relancée.
- Le zip ne contient que des noms de fichier nus, jamais un chemin (le chemin de `%APPDATA%` contient le nom d'utilisateur Windows).
- Textes visibles en français et en anglais (ARB `lib/l10n/app_fr.arb`, `app_en.arb`).
- Tests : des calculs, pas d'écran (D77, README du bestiaire §6.5). Aucun test de widget.
- Pas de code mort, pas d'import inutilisé, pas de bloc commenté.
- Version livrée : `0.6.8`, avec la vague 8 du bestiaire. Le bestiaire garde ses numéros : tier 4 = `0.6.8`, tier 5 = `0.6.9`, boss = `0.7.0` (corrigé le 10/12 ; le décalage d'un cran de la Task 6 est annulé).

## Review Focus

1. **L'interrupteur coupé en release** : aucun fichier créé, aucun calcul des trois points d'appel lourds (`takeDamage`, `playerStatusDamage`, `EncounterRecord.of`) — gardés par `state.active` (tâche 2).
2. **Le dossier de données introuvable** (`path_provider` qui lève, web) : le jeu démarre, le journal reste fermé, la section des Réglages est absente (tâches 2 et 5).
3. **Le zip ne fuit aucun chemin ni aucun fichier étranger** : `console_*.log`, `enregistrements.md`, un `run_*.jsonl.tmp` restent dehors ; entrées = noms nus (tâche 4).
4. **L'élagage ne touche que le dossier de release et que les `run_*.jsonl`**, en gardant les plus récents par nom (tâche 3).
5. **L'export annulé, vide ou en échec** rend un résultat distinct, jamais une exception (tâche 4).

---

### Task 1 : l'interrupteur, persistant, activé par défaut

**Files :**
- Modify : `lib/services/settings_service.dart` (deux méthodes statiques)
- Create : `lib/game/controllers/journal_recording_controller.dart`
- Modify : `lib/main.dart` (hydratation au démarrage, à côté de `audioSettingsHydrationProvider`)
- Test : `test/unit/journal/journal_recording_test.dart`

**Interfaces :**
- Produces :
  - `SettingsService.loadJournalRecording() → Future<bool>` (clé `journal_recording_v1`, booléen ; absent, illisible ou erreur → `true`)
  - `SettingsService.saveJournalRecording(bool enabled) → Future<void>` (avale ses erreurs)
  - `class JournalRecordingNotifier extends Notifier<bool>` : `build() → true`, `Future<void> hydrate()`, `void setEnabled(bool enabled)` (met l'état à jour tout de suite, puis sauvegarde)
  - `final journalRecordingProvider = NotifierProvider<JournalRecordingNotifier, bool>`
  - `final journalRecordingHydrationProvider = FutureProvider<void>` (appelle `hydrate()`)

- [ ] **Step 1 : écrire les tests qui échouent** (`SharedPreferences.setMockInitialValues`, comme `test/unit/audio/audio_settings_test.dart`)
  - `'sans valeur enregistree, l enregistrement est active'` : `setMockInitialValues({})` → `loadJournalRecording()` vaut `true`.
  - `'une valeur illisible retombe sur active'` : `{'journal_recording_v1': 'oui'}` → `true`.
  - `'coupe puis relu : reste coupe'` : `saveJournalRecording(false)` puis `loadJournalRecording()` vaut `false`.
  - `'setEnabled met l etat a jour et le persiste'` : conteneur, `setEnabled(false)` → `container.read(journalRecordingProvider)` vaut `false` et, après `pumpEventQueue()`, `loadJournalRecording()` vaut `false`.
- [ ] **Step 2 :** `flutter test test/unit/journal/journal_recording_test.dart` → échec de compilation (symboles absents).
- [ ] **Step 3 : implémenter** les deux méthodes (lecture par `prefs.get` puis `is bool`), le notifier et les deux providers ; dans `HerosDraftApp.build`, `ref.watch(journalRecordingHydrationProvider);` sous la ligne de l'audio.
- [ ] **Step 4 :** le même test → vert ; `dart analyze` propre.
- [ ] **Step 5 : commit** `feat(journal): un interrupteur d'enregistrement, active par defaut`

### Task 2 : la porte unique, le dossier de release, la version

**Files :**
- Modify : `pubspec.yaml` (`flutter pub add path_provider`)
- Modify : `lib/game/services/journal/journal_providers.dart`
- Modify : `lib/game/controllers/run_journal_controller.dart` (`openRun`)
- Modify : `lib/main.dart` (deux `ref.watch` de chauffe)
- Modify, les quinze gardes `if (kDebugMode)` du journal :
  `lib/game/controllers/combat/turn_phase_manager.dart` (~l. 215) ;
  `lib/game/controllers/combat_controller.dart` (~l. 94, 297, 362) ;
  `lib/game/controllers/hero_selection_controller.dart` (~l. 46, 60) ;
  `lib/game/controllers/run/map_progression_manager.dart` (~l. 43, 55) ;
  `lib/game/controllers/run/player_stats_manager.dart` (~l. 85, 166) ;
  `lib/game/controllers/run_controller.dart` (~l. 491, 635, 672) ;
  `lib/services/save_service.dart` (~l. 133, 139).
  Les autres `kDebugMode` de ces fichiers (traces `debugPrint`, `debugRunProvider`, deck vide) ne changent pas.
- Test : `test/unit/journal/journal_output_test.dart` (étendu), `test/unit/journal/run_journal_run_test.dart` (étendu)

**Interfaces :**
- Produces (dans `journal_providers.dart`) :
  - `@immutable class JournalFolder { const JournalFolder(this.path, {required this.prunable}); final String path; final bool prunable; }`
  - `JournalFolder? journalFolder({required bool debug, required String override, required String? projectRoot, required String? supportDirectory})` — debug : `journalDirectory(override:, projectRoot:)` avec `prunable: false`, ou `null` ; release : `'<supportDirectory>/run_journal'` (antislashs convertis en `/`) avec `prunable: true`, ou `null` si `supportDirectory` est nul. L'option `RUN_JOURNAL_DIR` n'agit qu'en debug.
  - `bool shouldRecordJournal({required bool debug, required bool enabled, required bool hasFolder})` — `debug || (enabled && hasFolder)`.
  - `String? versionFromPatchNotes(String raw)` — le champ `version` de la première entrée du tableau JSON ; `null` si vide, illisible ou mal formé.
  - `final journalSupportDirectoryProvider = FutureProvider<String?>` — `null` si `kIsWeb` ou si `contentFileSystemProvider` est nul ; sinon `(await getApplicationSupportDirectory()).path`, `null` sur toute erreur.
  - `final journalFolderProvider = Provider<JournalFolder?>` — `journalFolder(debug: kDebugMode, …, supportDirectory: ref.watch(journalSupportDirectoryProvider).valueOrNull)`.
  - `final journalRecordingGateProvider = Provider<bool>` — `shouldRecordJournal(debug: kDebugMode, enabled: ref.watch(journalRecordingProvider), hasFolder: ref.watch(journalFolderProvider) != null && ref.watch(contentFileSystemProvider) != null)`.
  - `journalSinksProvider` : debug → console, plus fichier si dossier et système de fichiers ; release → fichier seul si dossier et système de fichiers, sinon `[]`.
  - `final journalVersionLoaderProvider = FutureProvider<String?>` — `versionFromPatchNotes(await rootBundle.loadString('assets/data/patch_notes.json'))`, `null` sur erreur.
  - `journalVersionProvider` devient `Provider<String?>((ref) => ref.watch(journalVersionLoaderProvider).valueOrNull)` ; la lecture de `pubspec.yaml` disparaît.
- Consumes : `journalRecordingProvider` (tâche 1).

- [ ] **Step 1 : écrire les tests qui échouent**
  - `journal_output_test.dart`, `'le dossier : debug suit le depot, release le dossier de donnees'` : `journalFolder(debug: true, override: '', projectRoot: 'C:/r', supportDirectory: 'C:/s')` → `path == 'C:/r/run_journal'`, `prunable == false` ; `debug: false` mêmes valeurs → `path == 'C:/s/run_journal'`, `prunable == true` ; `debug: false, supportDirectory: null` → `null` ; `debug: false, supportDirectory: r'C:\s'` → `path == 'C:/s/run_journal'` ; `debug: false, override: 'D:/x'` → toujours `'C:/s/run_journal'`.
  - `'la porte : debug toujours, release selon l interrupteur et le dossier'` : les quatre combinaisons release (`enabled` × `hasFolder`) → seule `true, true` vaut `true` ; `debug: true, enabled: false, hasFolder: false` → `true`.
  - `'la version vient de la premiere note de patch'` : `'[{"version":"0.6.8"},{"version":"0.6.7"}]'` → `'0.6.8'` ; `'[]'`, `'{}'`, `'pas du json'`, `'[{"titre":"x"}]'` → `null`.
  - `run_journal_run_test.dart`, `'porte fermee : openRun n ecrit rien et laisse le journal ferme'` : `journalContainer(sink: sink, overrides: [journalRecordingGateProvider.overrideWithValue(false)])`, une run lancée comme dans les tests voisins, `openRun()` → `state.active == false`, `sink.events` vide ; puis un appel à `heroHit(raw: 5, absorbed: 0, hpLost: 5)` → toujours vide.
- [ ] **Step 2 :** `flutter test test/unit/journal` → les nouveaux tests échouent (symboles absents).
- [ ] **Step 3 : implémenter.** `flutter pub add path_provider`. Les fonctions et providers ci-dessus. En tête d'`openRun` : `if (!ref.read(journalRecordingGateProvider)) { _combat = null; state = const RunJournalState(); return; }`. Dans `main.dart` : `ref.watch(journalSupportDirectoryProvider); ref.watch(journalVersionLoaderProvider);`.
- [ ] **Step 4 : les quinze gardes.** Les deux appels à `openRun` et les deux à `closeRun` perdent leur garde (ces deux méthodes décident seules). Les onze autres : `if (kDebugMode)` → `if (ref.read(runJournalProvider).active)` (dans `save_service.dart`, `read(...)`). Retirer les `import … kDebugMode` devenus inutiles (l'analyseur les signale).
- [ ] **Step 5 :** `flutter test` (toute la suite : les tests tournent en debug, la porte y est ouverte, rien d'existant ne doit bouger) → vert ; `dart analyze` propre.
- [ ] **Step 6 : commit** `feat(journal): une seule porte, le dossier de release, la version des notes de patch`

### Task 3 : l'élagage aux 100 fichiers les plus récents

**Files :**
- Create : `lib/game/services/journal/journal_files.dart`
- Modify : `lib/game/controllers/run_journal_controller.dart` (`openRun`, après la porte)
- Test : `test/unit/journal/journal_files_test.dart`

**Interfaces :**
- Produces :
  - `const journalKeepCount = 100;`
  - `bool isJournalRunFile(String name)` — commence par `run_` et finit par `.jsonl`.
  - `List<String> journalRunFiles(List<String> names)` — les noms retenus par `isJournalRunFile`, triés du plus récent au plus ancien (ordre lexicographique décroissant : le nom porte `aaaa-mm-jj_hh-mm-ss`).
  - `List<String> journalFilesToPrune(List<String> names, {required int keep})` — `journalRunFiles(names).skip(keep)`.
  - `void pruneJournalFolder(ContentFileSystem fs, JournalFolder folder)` — sans effet si `!folder.prunable` ; sinon efface `journalFilesToPrune(fs.listDirectory(folder.path), keep: journalKeepCount - 1)` (la run qui s'ouvre fait la centième) ; chaque effacement dans son propre `try`, erreur tracée une fois.
- Consumes : `JournalFolder`, `journalFolderProvider` (tâche 2).

- [ ] **Step 1 : écrire les tests qui échouent**
  - `'seuls les run_*.jsonl comptent, du plus recent au plus ancien'` : `['console_2026-12-06_14-08-15_paladin_web.log', 'enregistrements.md', 'run_2026-12-06_14-08-15_paladin.jsonl', 'run_2026-12-07_09-00-00_mage.jsonl', 'run_x.jsonl.tmp']` → `['run_2026-12-07_09-00-00_mage.jsonl', 'run_2026-12-06_14-08-15_paladin.jsonl']`.
  - `'au-dela de keep, les plus anciens sont a effacer'` : cinq `run_2026-12-0<n>_…jsonl` (n = 1..5), `keep: 3` → les jours 2 et 1 ; `keep: 10` → `[]`.
  - `'un dossier non elague n est jamais touche'` : dossier temporaire réel (`Directory.systemTemp.createTemp`, `IoContentFileSystem`) avec 3 fichiers, `pruneJournalFolder(fs, JournalFolder(dir, prunable: false))` → 3 fichiers restent.
  - `'le dossier de release garde les journalKeepCount - 1 plus recents'` : 101 fichiers `run_…` + `notes.txt`, `prunable: true` → 99 `run_…` restent, les plus récents, et `notes.txt` reste.
- [ ] **Step 2 :** `flutter test test/unit/journal/journal_files_test.dart` → échec.
- [ ] **Step 3 : implémenter** ; dans `openRun`, juste après la porte : `final folder = ref.read(journalFolderProvider); final fs = ref.read(contentFileSystemProvider); if (folder != null && fs != null) pruneJournalFolder(fs, folder);` dans un `try` qui trace et continue.
- [ ] **Step 4 :** `flutter test test/unit/journal` → vert ; `dart analyze` propre.
- [ ] **Step 5 : commit** `feat(journal): garder les 100 journaux les plus recents en release`

### Task 4 : l'export en zip

**Files :**
- Modify : `pubspec.yaml` (`flutter pub add archive`)
- Create : `lib/game/services/journal/journal_export.dart`
- Test : `test/unit/journal/journal_export_test.dart`

**Interfaces :**
- Produces :
  - `String journalExportFileName(DateTime now)` — `herosdraft_journaux_<aaaa-mm-jj>.zip`.
  - `Uint8List zipJournalFiles(Map<String, List<int>> files)` — un `ZipEncoder` du paquet `archive`, une entrée par clé, la clé comme nom d'entrée (la clé est déjà un nom nu).
  - `abstract interface class JournalSaveDialog { Future<String?> save({required String fileName, required Uint8List bytes}); }` — chemin du fichier écrit, ou `null` si annulé.
  - `class FilePickerJournalSaveDialog implements JournalSaveDialog` — `FilePicker.saveFile(fileName:, bytes:, mimeType: 'application/zip', windowsOptions: const WindowsOptions(lockParentWindow: true))` ; rend `uri.toFilePath()` si `uri?.scheme == 'file'`, sinon `null`. Pas de dossier initial imposé : Windows propose son dossier par défaut.
  - `enum JournalExportOutcome { exported, cancelled, empty, failed }`
  - `class JournalExporter` — `JournalExporter({required ContentFileSystem fs, required String folder, required JournalSaveDialog dialog, required DateTime Function() clock, bool revealInExplorer = false})` ; `int get fileCount` (nombre de `journalRunFiles` du dossier) ; `Future<JournalExportOutcome> export()` : aucun fichier → `empty` ; lit chaque fichier (`fs.readBytes`), zippe, appelle `dialog.save` → `null` donne `cancelled` ; si `revealInExplorer`, `fs.run('explorer.exe', ['/select,<chemin en antislashs>'], workingDirectory: folder)` sans regarder le code de sortie (l'Explorateur rend 1 même quand il réussit) ; toute exception → `failed`, tracée.
  - `final journalSaveDialogProvider = Provider<JournalSaveDialog>((ref) => const FilePickerJournalSaveDialog())`
  - `final journalExporterProvider = Provider.autoDispose<JournalExporter?>` — `null` si le système de fichiers ou `journalFolderProvider` est nul ; `revealInExplorer: !kIsWeb && defaultTargetPlatform == TargetPlatform.windows`.
- Consumes : `journalRunFiles` (tâche 3), `journalFolderProvider` (tâche 2).

- [ ] **Step 1 : écrire les tests qui échouent** (dossier temporaire réel, `IoContentFileSystem`, un faux `JournalSaveDialog` qui garde `fileName` et `bytes` et rend un chemin ou `null`)
  - `'le nom du zip porte la date'` : `journalExportFileName(DateTime(2026, 12, 10, 18, 5))` → `'herosdraft_journaux_2026-12-10.zip'`.
  - `'le zip ne contient que les journaux, sous leur nom nu'` : dossier avec deux `run_…jsonl`, `console_…log`, `enregistrements.md` → export `exported` ; `ZipDecoder().decodeBytes(bytes)` donne exactement les deux noms de journaux, aucun ne contient `/` ni `\`, et le contenu de chacun est identique octet pour octet au fichier.
  - `'sans journal : empty, la boite ne s ouvre pas'` : dossier avec seulement `enregistrements.md` → `empty`, le faux dialogue n'a pas été appelé ; `fileCount == 0`.
  - `'boite annulee : cancelled'` : le faux dialogue rend `null` → `cancelled`.
  - `'une erreur de lecture : failed, jamais une exception'` : `IoContentFileSystem` dérivé dont `readBytes` lève → `failed`.
  - `'dossier absent : empty'` : chemin inexistant → `empty` (`listDirectory` rend `[]`).
- [ ] **Step 2 :** `flutter test test/unit/journal/journal_export_test.dart` → échec.
- [ ] **Step 3 : implémenter** (`flutter pub add archive`).
- [ ] **Step 4 :** le même test → vert ; `dart analyze` propre.
- [ ] **Step 5 : commit** `feat(journal): exporter les journaux en un zip`

### Task 5 : la section des Réglages

**Files :**
- Modify : `lib/ui/screens/settings_screen.dart`
- Modify : `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` (puis `flutter gen-l10n` si la génération n'est pas automatique au build)

**Interfaces :**
- Consumes : `journalRecordingProvider` (tâche 1), `journalExporterProvider`, `JournalExportOutcome` (tâche 4).
- Produces : les clés ARB `journalSection`, `journalRecordToggle`, `journalExportButton`, `journalExportEmpty`, `journalExportDone`, `journalExportCancelled`, `journalExportFailed`.

Textes (FR / EN) :
| clé | FR | EN |
|:---|:---|:---|
| `journalSection` | Journal de partie | Run log |
| `journalRecordToggle` | Enregistrer mes parties pour aider à équilibrer le jeu | Record my runs to help balance the game |
| `journalExportButton` | Exporter mes journaux de partie | Export my run logs |
| `journalExportEmpty` | Aucune partie enregistrée | No run recorded yet |
| `journalExportDone` | Journaux exportés | Run logs exported |
| `journalExportCancelled` | Export annulé | Export cancelled |
| `journalExportFailed` | L'export a échoué | The export failed |

- [ ] **Step 1 : la section.** Sous le `SwitchListTile` de l'audio, si `ref.watch(journalExporterProvider)` n'est pas nul : un titre `journalSection` (même style que `audioSection`), un `SwitchListTile` lié à `journalRecordingProvider` / `setEnabled`, un bouton `journalExportButton` désactivé quand `exporter.fileCount == 0`, avec `journalExportEmpty` en sous-titre dans ce cas. Le bouton appelle `export()` puis montre un `SnackBar` selon le résultat (`exported` → `journalExportDone`, `cancelled` → `journalExportCancelled`, `failed` → `journalExportFailed`). Garder le bouton inactif pendant un export en cours (un `ConsumerStatefulWidget` local ou un booléen d'état local : état d'écran, pas métier). Aucune logique d'export dans le widget.
- [ ] **Step 2 :** `dart analyze` propre ; `flutter test` vert.
- [ ] **Step 3 : vérifier à l'écran** (build web debug, ou Windows debug) : en debug la section apparaît (dossier du dépôt), l'interrupteur bascule et garde sa valeur après relance, le bouton exporte. Sur le web, la section est absente.
- [ ] **Step 4 : commit** `feat(reglages): la section du journal de partie`

### Task 6 : documentation et renumérotage du bestiaire

**Files :**
- Modify : `tool/run_journal/README.md` — « absent du release » remplacé : le release Windows enregistre sous l'interrupteur, dans `<dossier de données>/run_journal/`, 100 fichiers gardés, export par les Réglages ; ce qui reste debug (console, tiroir, cibles).
- Modify : `docs/chantiers/chantier_bestiaire/README.md` — *annulé le 10/12 par le propriétaire : le bestiaire garde ses numéros, et le README dit seulement que `0.6.8` porte aussi l'export.* Lignes des vagues 8 et 9 : `0.6.9` / `feat/v0.6.9-bestiaire-tier-4`, `0.6.10` / `feat/v0.6.10-bestiaire-tier-5` ; les plages qui finissent en `0.6.9` finissent en `0.6.10` ; une ligne dit que `0.6.8` est l'export du journal, hors bestiaire.
- Modify : `docs/INDEX.md` — le design et ce plan, à leur thème.

- [ ] **Step 1 :** les trois modifications ; `grep -n "0\.6\.8" docs/chantiers/chantier_bestiaire/README.md` ne montre plus le tier 4.
- [ ] **Step 2 : commit** `docs(journal): le journal chez les testeurs, et le bestiaire decale d'un cran`

### Tests manuels du propriétaire (avant la fusion)

Sur un **build release Windows** (`flutter run --release -d windows`, ou le zip produit par la CI ; si Smart App Control bloque l'exécutable local, le zip de la CI) :
- [x] **Validé.** 1. Première ouverture : l'interrupteur est activé. Une run de quelques combats crée `run_….jsonl` dans `%APPDATA%\…\run_journal\`, avec `"version":"0.6.8"` (après la note de patch) dans `run_start`.
- [x] **Validé.** 2. Exporter : la boîte s'ouvre, le zip s'enregistre, l'Explorateur s'ouvre dessus ; le zip contient les journaux sous leur nom nu.
- [x] **Validé.** 3. Couper l'interrupteur, relancer, jouer : aucun nouveau fichier ; l'export marche toujours.
- [x] **Validé.** 4. Glisser le zip dans Discord : il passe.

Résultats : **4 ✅ · 0 ❌ · 0 non testé**, validés par le propriétaire le 10/12.

### Après les tâches

La note de patch `0.6.8` par le skill `patch-notes-writer` (l'interrupteur et le bouton, en mots de joueur), puis `memory-bank-sync`, comme à chaque livraison.
