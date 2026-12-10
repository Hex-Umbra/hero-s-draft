# Le journal de run

Un outil de développement qui sert aussi les testeurs : en debug il écrit dans le dépôt et la console ; dans le release Windows il écrit un fichier, sous l'interrupteur des Réglages (activé par défaut), et les Réglages exportent les journaux en un zip. Il écrit, pour chaque run, ce qui s'est passé (rencontres, tours, récompenses, économie, choix) et mesure sept critères de difficulté, plus l'économie, à chaque fin d'acte. Conception : [la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md) ; plan : [le plan](../../docs/superpowers/plans/2026-12-05-journal-de-run.md). Le release et l'export : [la spec](../../docs/superpowers/specs/2026-12-10-export-journal-de-run-design.md) ; [le plan](../../docs/superpowers/plans/2026-12-10-export-journal-de-run.md).

## Où est le fichier

`<racine du dépôt>/run_journal/run_<aaaa-mm-jj_hh-mm-ss>_<héros>.jsonl`, un fichier par run, une ligne JSON par événement, vidée sur le disque dès qu'elle est écrite. Le dossier est trouvé **depuis l'exécutable**, pas depuis le dossier courant. Pour le placer ailleurs : `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>`.

Dans le build web, il n'y a pas de fichier : seule la console reçoit le journal (en debug seulement ; en release web, rien).

**En release** (Windows en pratique) : `<dossier de données de l'application>/run_journal/` (`getApplicationSupportDirectory()`), fichier seul, sans console. L'interrupteur « journal de partie » des Réglages, activé par défaut, est lu à l'ouverture de chaque run : coupé, aucun fichier ne s'écrit. Seuls les 100 journaux `run_*.jsonl` les plus récents (par nom) sont gardés, à l'ouverture d'une run.

## L'export

Réglages → « Exporter mes journaux de partie » : une boîte d'enregistrement propose `herosdraft_journaux_<aaaa-mm-jj>.zip`, qui contient les journaux sous leur nom nu ; l'Explorateur s'ouvre ensuite sur le fichier. L'export marche aussi quand l'interrupteur est coupé.

## Ce qui reste réservé au debug

La console, l'onglet Journal du tiroir de debug et les cibles de difficulté : `difficulty_targets.json` n'est pas dans le build, donc en release `act_end` porte les valeurs mesurées sans verdict. La version écrite dans `run_start` est celle de la première entrée de `assets/data/patch_notes.json`.

## La console

Chaque événement est aussi écrit dans la console de debug, `[journal] ` suivi de **la ligne exacte du fichier**. C'est le repli quand Smart App Control bloque l'exécutable (build web en debug) : un seul format à lire, avec ou sans fichier.

## Les types d'événements

`run_start`, `encounter`, `turn_end`, `combat_end`, `choice`, `economy`, `act_end`, `run_end`. Leurs champs sont dans la table du plan (« Le format des événements ») et dans la spec, §5. Chaque ligne porte aussi un socle commun : numéro d'ordre, horodatage, identifiant de run, acte, niveau, nœud, type.

Si le jeu est tué en cours d'écriture, la dernière ligne peut être tronquée : **l'ignorer à la lecture**.

## Changer une cible, sans code

Les cibles sont dans `tool/run_journal/difficulty_targets.json`, lues au lancement du jeu (relancer pour une valeur changée).

- `criteria` : par critère, une entrée par **cellule** (`all`, un type de nœud `combat` / `elite` / `boss`, ou `last`), chacune avec `min` et/ou `max` (une borne absente ne borne pas de ce côté), plus la `margin` du critère : l'écart au-delà de la plage qui reste « à la limite » (orange) avant d'être « hors cible » (rouge). Une cellule marquée `"alert": true` ne donne jamais « hors cible » : tout écart donne le verdict « alerte » (orange, pastille d'avertissement). Les tours d'élite et de boss sont ainsi marqués.
- `acts` : pour un acte donné, remplace l'entrée **entière** d'un critère ; une cellule absente de la surcharge n'a plus de cible à cet acte. Les actes 1 et 2 ne surchargent que cinq critères, pour ne garder que la borne du « trop dur » : le maximum de l'usure, des tours et du pic, le minimum du rapport tuer / mourir, et « jamais agi » sans cible. `armor_absorbed` et `power_ratio` y gardent leur cible de base.
- `classes` : vide au départ. `classes.<id de la classe>` reprend les deux blocs `criteria` et `acts` ; une cible se cherche dans la classe et l'acte, puis la classe, puis l'acte, puis la base. La classe du run s'affiche dans l'onglet Journal. Remplir ce bloc est une décision du propriétaire.

## Ce que mesurent le pic et l'usure

- **Le pic** : le plus gros total des dégâts bruts, avant l'Armure, que le héros subit sur une seule phase ennemie, divisé par ses PV max. Le Feu et le Poison qui tombent à l'ouverture du tour du héros sont dans la phase du héros : hors du pic.
- **L'usure** : brute, la somme des PV perdus sous les coups après l'Armure, sans retirer les soins. Les PV payés pour une carte (`consumeResource`) n'usent pas : ils se notent à part (cellule `paid`, sans cible). L'usure nette d'avant, soins déduits, reste en cellule `net`, sans cible.

L'économie n'a pas de cible : ses valeurs sont affichées sans verdict.

## Ce que Claude fait en direct

Pendant une session de test, Claude suit le fichier de la run en cours (ou la console). Il se tait jusqu'à un `act_end`, puis publie dans la conversation le tableau des critères (le même que l'onglet Journal du tiroir de debug) et deux ou trois lignes d'explication.

## L'onglet Journal

Dans le tiroir de debug (bord gauche, 360 px) : le point du dernier acte, le combat en cours, puis le nom du fichier et le nombre d'événements. Dans une run normale, le tiroir ne porte que cet onglet, sa poignée dit `JOURNAL`.
