# Le journal de run

Un outil de développement, présent seulement dans un build de debug (`kDebugMode`) : il est absent du release. Il écrit, pour chaque run, ce qui s'est passé (rencontres, tours, récompenses, économie, choix) et mesure sept critères de difficulté à chaque fin d'acte. Conception : [la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md) ; plan : [le plan](../../docs/superpowers/plans/2026-12-05-journal-de-run.md).

## Où est le fichier

`<racine du dépôt>/run_journal/run_<aaaa-mm-jj_hh-mm-ss>_<héros>.jsonl`, un fichier par run, une ligne JSON par événement, vidée sur le disque dès qu'elle est écrite. Le dossier est trouvé **depuis l'exécutable**, pas depuis le dossier courant. Pour le placer ailleurs : `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>`.

Dans le build web, il n'y a pas de fichier : seule la console reçoit le journal.

## La console

Chaque événement est aussi écrit dans la console de debug, `[journal] ` suivi de **la ligne exacte du fichier**. C'est le repli quand Smart App Control bloque l'exécutable (build web en debug) : un seul format à lire, avec ou sans fichier.

## Les types d'événements

`run_start`, `encounter`, `turn_end`, `combat_end`, `choice`, `economy`, `act_end`, `run_end`. Leurs champs sont dans la table du plan (« Le format des événements ») et dans la spec, §5. Chaque ligne porte aussi un socle commun : numéro d'ordre, horodatage, identifiant de run, acte, niveau, nœud, type.

Si le jeu est tué en cours d'écriture, la dernière ligne peut être tronquée : **l'ignorer à la lecture**.

## Changer une cible, sans code

Les cibles sont dans `tool/run_journal/difficulty_targets.json`, lues au lancement du jeu (relancer pour une valeur changée).

- `criteria` : par critère, une entrée par **cellule** (`all`, un type de nœud `combat` / `elite` / `boss`, ou `last`), chacune avec `min` et/ou `max` (une borne absente ne borne pas de ce côté), plus la `margin` du critère : l'écart au-delà de la plage qui reste « à la limite » (orange) avant d'être « hors cible » (rouge).
- `acts` : pour un acte donné, remplace l'entrée **entière** d'un critère ; une cellule absente de la surcharge n'a plus de cible à cet acte.

L'économie n'a pas de cible : ses valeurs sont affichées sans verdict.

## Ce que Claude fait en direct

Pendant une session de test, Claude suit le fichier de la run en cours (ou la console). Il se tait jusqu'à un `act_end`, puis publie dans la conversation le tableau des sept critères (le même que l'onglet Journal du tiroir de debug) et deux ou trois lignes d'explication.

## L'onglet Journal

Dans le tiroir de debug (bord gauche, 360 px) : le point du dernier acte, le combat en cours, puis le nom du fichier et le nombre d'événements. Dans une run normale, le tiroir ne porte que cet onglet, sa poignée dit `JOURNAL`.
