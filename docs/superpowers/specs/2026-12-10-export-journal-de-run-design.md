# Le journal de run chez les testeurs : enregistrer et exporter — design

*2026-12-10. Suite de la vague 7 du bestiaire (la difficulté) : le calibrage s'arrête là faute de données, celles du propriétaire seul ne suffisent pas.*

## 1. Pourquoi

Le calibrage de la difficulté a besoin des runs des autres testeurs. Le journal de run existe déjà ([README](../../../tool/run_journal/README.md), [spec d'origine](2026-12-05-journal-de-run-design.md)), mais seulement dans un build de debug, et il écrit dans le dépôt. Les testeurs, eux, reçoivent sur Discord un lien vers le build web et un lien vers la release GitHub, d'où ils téléchargent le zip Windows.

Le but : un testeur qui joue la version Windows distribuée enregistre ses runs sans y penser, et quand le propriétaire les lui demande, il exporte un fichier en un bouton et le glisse dans Discord.

Succès : le propriétaire reçoit des fichiers qu'il lit avec les mêmes outils que ses propres journaux, et sait pour chaque run sur quelle version elle a été jouée.

### Version et livraison (décision du propriétaire, 10/12)

- Construit tout de suite, sur sa propre branche `feat/v0.6.8-export-journal`, et livré comme **`0.6.8`**, une release à part.
- Le bestiaire est décalé d'un cran : tier 4 en `0.6.9` (`feat/v0.6.9-bestiaire-tier-4`), tier 5 en `0.6.10` (`feat/v0.6.10-bestiaire-tier-5`). Les boss restent en `0.7.0`.
- Le renumérotage des tableaux de `docs/chantier_bestiaire/README.md` (lignes des vagues 8 et 9, et les plages de versions qui citent `0.6.9`) fait partie de cette livraison.

## 2. Objectifs, non-objectifs, anti-objectifs

**Objectifs**
- Le journal (les mêmes événements, le même format `.jsonl`) s'écrit dans le build release Windows.
- Un interrupteur dans les Paramètres, **activé par défaut**, permet au testeur de couper l'enregistrement (décision du propriétaire).
- Un bouton dans les Paramètres exporte les journaux en un seul fichier à envoyer.

**Non-objectifs**
- Aucun envoi automatique : pas de serveur, pas de réseau, pas de compte.
- Pas de build web : ni fichier ni bouton (le web n'a pas de système de fichiers ; le propriétaire a choisi la version Windows).
- Pas d'outil d'agrégation des journaux de plusieurs testeurs : il viendra avec les premiers fichiers reçus.
- Pas de nouveaux événements ni de changement du format des lignes.

**Anti-objectifs** (ce qui serait un échec même si ça marche)
- Un fichier exporté qui contient une donnée personnelle : nom d'utilisateur Windows (il est dans le chemin de `%APPDATA%`), nom de machine, chemin absolu.
- Le jeu qui plante, ralentit ou bloque parce que le disque refuse d'écrire : le journal ne doit jamais arrêter le jeu (c'est déjà sa règle en debug).
- Un disque qui se remplit sans fin.
- Un testeur qui doit fouiller dans des dossiers cachés pour trouver quoi envoyer.

## 3. Ce que voit le testeur

Dans **Paramètres**, une nouvelle section sous l'audio, intitulée par exemple « Journal de partie » :

1. Un interrupteur : « Enregistrer mes parties pour aider à équilibrer le jeu » — activé par défaut.
2. Un bouton : « Exporter mes journaux de partie ».
   - Il ouvre une boîte « Enregistrer sous » (dans le dossier que Windows propose de lui-même) avec le nom `herosdraft_journaux_<aaaa-mm-jj>.zip`.
   - Après l'enregistrement, l'Explorateur s'ouvre avec le fichier sélectionné, et un message confirme l'export.
   - S'il n'y a aucun journal, le bouton est grisé avec la mention « Aucune partie enregistrée ».

Il n'y a rien d'autre à faire : le testeur glisse le zip dans Discord. Une run complète pèse environ 200 Ko (mesuré sur les `run_*.jsonl` du 06/12) ; même au plafond du §4.5, le zip reste sous les 10 Mo de Discord.

Les deux textes existent en français et en anglais (fichiers ARB, comme le reste de l'écran).

## 4. Comportement

### 4.1 Quand le journal écrit

| Build | Enregistre ? | Où |
|:---|:---|:---|
| Debug (toutes plateformes) | toujours, l'interrupteur est ignoré | comme aujourd'hui : `<dépôt>/run_journal/` ou `RUN_JOURNAL_DIR`, plus la console |
| Release, plateforme avec système de fichiers (Windows en pratique) | si l'interrupteur est activé | le dossier de données de l'application (`getApplicationSupportDirectory()`), sous-dossier `run_journal/` |
| Release web | jamais | — |

- L'interrupteur est lu **à l'ouverture d'une run** (`openRun`, nouvelle run ou run reprise). Le changer pendant une run n'agit qu'à la run suivante : pas de fichier coupé au milieu.
- Le réglage est mémorisé dans `shared_preferences`, comme les réglages audio.
- En release, seul le fichier est écrit : ni console, ni tiroir de debug, ni onglet Journal.

### 4.2 La porte unique

Aujourd'hui, quinze appels au journal sont gardés par `if (kDebugMode)` dans les contrôleurs (`combat_controller`, `turn_phase_manager`, `run_controller`, `player_stats_manager`, `map_progression_manager`, `hero_selection_controller`, `save_service`), plus les trois `if (!kDebugMode)` de `journal_providers.dart`.

- **La décision d'enregistrer est prise une seule fois, par le journal, à l'ouverture de la run** (`openRun`) : build, plateforme, interrupteur. S'il ne doit pas enregistrer, il reste fermé.
- **Aux quinze appels, `kDebugMode` est remplacé par « le journal est-il ouvert ? »** (`state.active`, une lecture sans coût), pas supprimé. Raison : trois d'entre eux font un calcul avant d'appeler le journal, hors de sa protection contre les erreurs — un second `takeDamage` (`run_controller.dart`, ~l. 491), `playerStatusDamage` (~l. 635), `EncounterRecord.of` (`combat_controller.dart`, ~l. 94). Sans garde, ce calcul tournerait chez tous les joueurs, interrupteur coupé compris, et une erreur y atteindrait le jeu. *(Choix de Claude.)* Le constructeur peut aussi déplacer ces calculs dans le journal, sous sa protection, si c'est plus simple.
- `openRun` lui-même n'a pas de garde à l'appel : c'est lui qui décide.

Les gardes `kDebugMode` qui protègent autre chose que le journal (le tiroir de debug, les vérifications de deck vide…) ne changent pas.

### 4.3 La version

En release, `pubspec.yaml` n'existe pas. La version écrite dans `run_start` vient de **la première entrée de `assets/data/patch_notes.json`**, embarqué dans le jeu, que `verify_version.sh` garantit identique à `pubspec.yaml` au suffixe de build près. *(Choix de Claude : la même source en debug et en release, `journalVersionProvider` cesse de lire `pubspec.yaml`.)* Conséquence acceptée : les journaux de debug écrivaient `"0.6.7+1"`, ils écriront `"0.6.7"`.

### 4.4 Les cibles de difficulté

Le fichier `tool/run_journal/difficulty_targets.json` n'est pas dans le build. En release, `difficultyTargetsProvider` vaut `null` et `act_end` s'écrit avec ses valeurs mesurées, sans verdict. Le propriétaire recalcule les verdicts chez lui. Le code reçoit déjà des cibles nullables ; le constructeur vérifie que `act_end` sans cibles garde bien toutes ses valeurs.

### 4.5 Ce qu'on garde sur le disque

Au plus les **100 fichiers les plus récents** (par nom de fichier, qui porte la date) ; à chaque ouverture de run, les plus anciens sont effacés. *(Choix de Claude.)* On compte des fichiers et pas des runs : une run reprise (« Continuer » après relance) ouvre un fichier neuf, que rien dans le format ne relie au premier, et le format ne change pas. Un testeur qui joue par petites sessions laisse donc plusieurs fichiers par run ; 100 en couvre largement une vingtaine. Au pire 100 × ~200 Ko ≈ 20 Mo bruts, quelques Mo une fois zippés (le texte JSON se compresse fortement). Ne concerne que le dossier de release : le dossier du dépôt en debug n'est jamais élagué.

### 4.6 L'export

- Le zip contient les fichiers `run_*.jsonl` du dossier où le journal écrit (en debug, le dossier du dépôt : ses `console_*.log` et `enregistrements.md` n'y entrent pas), **sous leur seul nom de fichier**, sans chemin (anti-objectif : le chemin contient le nom d'utilisateur).
- La run en cours est incluse telle qu'elle est sur le disque (chaque ligne y est vidée dès son écriture) ; une dernière ligne tronquée est déjà ignorée à la lecture.
- Les doublons entre deux exports successifs sont acceptés : chaque ligne porte l'identifiant de run, le propriétaire dédoublonne.
- L'interrupteur coupé n'empêche pas d'exporter les journaux déjà écrits.
- Une erreur (dossier illisible, écriture refusée, boîte annulée) donne un message, jamais un plantage.

## 5. Contraintes

- Les règles du dépôt : `dart analyze` propre ; pas de logique dans les widgets (l'export et l'élagage vivent dans un service ou un contrôleur, l'écran ne fait qu'appeler) ; textes FR et EN.
- Tests (règle D77 et bestiaire README §6.5) : on teste les calculs, pas l'écran — l'élagage aux 100 fichiers les plus récents, la lecture de la version dans les notes de patch, la liste des entrées du zip (noms nus), la décision d'enregistrer (build × plateforme × interrupteur). Aucun test d'écran.
- La vérification de bout en bout demande un **build release Windows** (`flutter run --release` ou le zip de la CI) : en debug l'interrupteur est ignoré et le dossier est celui du dépôt, et le build web n'a ni fichier ni bouton. Si Smart App Control bloque l'exécutable local, le zip produit par la CI sur la branche sert au test. Le plan le prévoit dans les tests manuels.
- Le README `tool/run_journal/README.md` est mis à jour : il dit aujourd'hui « absent du release ».
- Une note de patch joueur, par le skill `patch-notes-writer`, annonce l'interrupteur et le bouton.

## 6. Laissé au constructeur

- Les paquets : très probablement `path_provider` (dossier de données) et `archive` (zip) ; `file_picker` est déjà là pour la boîte « Enregistrer sous ».
- Comment le dossier, obtenu de façon asynchrone, arrive jusqu'au `FileJournalSink`.
- La mise en page exacte de la section, dans le style des réglages audio existants.
- L'ouverture de l'Explorateur sur le fichier (`explorer /select,<chemin>` sous Windows ; ailleurs, rien).
