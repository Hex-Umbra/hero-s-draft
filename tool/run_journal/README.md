# Le journal de run

Un outil de développement qui sert aussi les testeurs : en debug il écrit dans le dépôt et la console ; dans le release Windows il écrit un fichier, sous l'interrupteur des Réglages (activé par défaut), et les Réglages exportent les journaux en un zip. Il écrit, pour chaque run, ce qui s'est passé (rencontres, tours, récompenses, économie, choix) et mesure sept critères de difficulté, plus l'économie, à chaque fin d'acte. Conception : [la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md) ; plan : [le plan](../../docs/superpowers/plans/2026-12-05-journal-de-run.md). Le release et l'export : [la spec](../../docs/superpowers/specs/2026-12-10-export-journal-de-run-design.md) ; [le plan](../../docs/superpowers/plans/2026-12-10-export-journal-de-run.md).

## Où est le fichier

`<racine du dépôt>/run_journal/run_<aaaa-mm-jj_hh-mm-ss>_<héros>.jsonl`, un fichier par run, une ligne JSON par événement, vidée sur le disque dès qu'elle est écrite. Le dossier est trouvé **depuis l'exécutable**, pas depuis le dossier courant. Pour le placer ailleurs : `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>`.

Dans le build web, il n'y a pas de fichier : seule la console reçoit le journal (en debug seulement ; en release web, rien).

**En release** (Windows en pratique) : `<dossier de données de l'application>/run_journal/` (`getApplicationSupportDirectory()`), fichier seul, sans console. L'interrupteur « journal de partie » des Réglages, activé par défaut, est lu à l'ouverture de chaque run : coupé, aucun fichier ne s'écrit. Seuls les 100 journaux `run_*.jsonl` les plus récents (par nom) sont gardés, à l'ouverture d'une run.

## L'export

Réglages → « Exporter mes journaux de partie » : une boîte d'enregistrement propose `herosdraft_journaux_<aaaa-mm-jj>.zip`, qui contient les journaux sous leur nom nu ; l'Explorateur s'ouvre ensuite sur le fichier. L'export marche aussi quand l'interrupteur est coupé.

## Lire les journaux : `analyse_journal.py`

```
python tool/run_journal/analyse_journal.py [chemins...] [-o page.html] [--ouvrir]
```

Il produit une page HTML autonome, qui s'ouvre dans n'importe quel navigateur. Il demande Python 3.10 ou plus récent, et rien d'autre que sa bibliothèque standard. Sans chemin, il lit `run_journal/` du dépôt et le dossier du release Windows (`%APPDATA%\com.example\roguelike_card_game\run_journal`). Un chemin peut être un `.jsonl`, un export de la console (`.log`), le zip d'un testeur ou un dossier. Les événements sont fusionnés par run et dédoublonnés par numéro d'ordre. Sans `-o`, la page est écrite dans `run_journal/rapports/`, que git ignore.

La page contient :

- **un sommaire des runs** : héros, passif, version, date, actes atteints et fin de la run ;
- **pour chaque run, deux graphiques** :
  - les PV et les dégâts moyens par ennemi, acte par acte, avec une ligne par type de combat (combat, élite, boss) ;
  - le nombre moyen d'ennemis par combat, acte par acte et par type.

  Le survol d'un point ou d'une colonne donne son détail. Quand la page contient plusieurs runs, les mêmes graphiques sont aussi tracés une fois pour toutes les runs réunies ;
- **pour chaque acte, le tableau de ses combats**. Chaque ligne donne :
  - les ennemis, leur tier, leurs PV et leurs dégâts ;
  - l'issue, les tours, les PV du héros, les PV perdus et soignés, et le pic.

  Les autres colonnes suivent le format du journal, que le script reconnaît aux clés de ses rencontres :
  - **avant la `0.6.7`** : niveau d'ennemi, multiplicateurs, places, prix et budget, rapport de puissance ;
  - **de la `0.6.7` à la `0.7.0`** (clé `m`) : m, k, XP et or de chaque ennemi, champion marqué ★, places, m de l'acte, récompense ;
  - **depuis la `0.7.1`** (clé `loop`) : les mêmes colonnes, sauf que le niveau de l'acte, sa boucle et sa place remplacent son m, et que le tier d'un promu s'écrit « 1 → 3 », son tier naturel puis celui sous lequel il est tiré ;
- **sous chaque tableau, les critères de la fin d'acte et l'économie de l'acte**. Les pastilles viennent du journal. Quand le journal n'en a pas (release, build web), elles sont recalculées avec `difficulty_targets.json`, par la même règle que le jeu ;
- **puis les PV hors combat de l'acte**, par source (repos, boutique, événement, après combat, carte) : PV rendus, PV perdus, écart de PV max. Les journaux d'avant la `0.6.8` n'ont pas ces lignes.

Les calculs sont testés : `python -m unittest discover tool/run_journal`.

## Ce qui reste réservé au debug

La console, l'onglet Journal du tiroir de debug et les cibles de difficulté : `difficulty_targets.json` n'est pas dans le build, donc en release `act_end` porte les valeurs mesurées sans verdict. La version écrite dans `run_start` est celle de la première entrée de `assets/data/patch_notes.json`.

## La console

Chaque événement est aussi écrit dans la console de debug, `[journal] ` suivi de **la ligne exacte du fichier**. C'est le repli quand Smart App Control bloque l'exécutable (build web en debug) : un seul format à lire, avec ou sans fichier.

## Les types d'événements

`run_start`, `encounter`, `turn_end`, `combat_end`, `choice`, `economy`, `act_end`, `run_end`. Leurs champs sont dans la table du plan (« Le format des événements ») et dans la spec, §5. Chaque ligne porte aussi un socle commun : numéro d'ordre, horodatage, identifiant de run, acte, niveau, nœud, type.

Depuis la `0.7.1`, `encounter` n'a plus de `m` d'acte, et dit où se joue l'acte :

- `biome` : le biome que l'ordre de la run nomme ; `location` : le lieu qui le joue. Les deux sont égaux, sauf pour une run sans biome ou au biome inconnu, qui joue le premier de l'ordre ; de la `0.7.1` à la `0.7.4`, un biome pas encore fait se jouait aussi dans un autre lieu ;
- `loop` et `loopPlace` : la boucle et la place de l'acte, à partir de 1 ; dans la finale (`0.7.6`), `loop` est la boucle accomplie et `loopPlace` est nul ;
- `actLevel` : le niveau de l'acte. `level`, dans le socle commun, reste le niveau du héros.

Ces cinq clés sont toujours écrites, nulles quand l'acte ne se lit pas (sans registre, sans règles de rencontre ou sans lieu). Chaque ennemi garde `tier`, son tier naturel, et gagne `drawnTier`, le tier sous lequel il est tiré, sans plafond sauf dans la finale, où il s'arrête à `promotionCap` ; les deux sont nuls pour un boss. Le `m` d'un ennemi est sa force, sans la hausse de sa promotion ; ses `hp` et son `damage` la comptent.

Depuis la `0.7.6`, `run_end` a une cause de plus, `won` : la run gagnée, héros tombé avec le boss final compris. Elle y ajoute `score` (`total`, et une ligne par source : `source`, `count`, `points`) et `stats`, les compteurs de la run. Son dernier `combat_end` est une victoire sans `rewards`. Un `choice` de type `loop` dit ce que le héros a fait en fin de boucle, `continue` ou `enter` ; il porte l'acte fini et suit son `act_end`. Une mort pendant une carte ou une signature se juge une fois celle-ci résolue.

Dans le `turn_end` du héros, `manaSpent` compte tout le Mana dépensé pendant le tour du héros, l'obole payée au Passeur comprise. Une carte ou une signature que le héros refuse de jouer, séduite, ne laisse aucune trace : ni carte jouée, ni Mana.

Depuis la `0.6.8`, `economy` a une quatrième ressource, `hp` : chaque mouvement des PV ou des PV max du héros **hors d'un combat ouvert** (repos, boutique, événement, montée de niveau, récompense d'après combat). Ses champs : `source`, `delta` (PV gagnés ou perdus), `balance` (PV après), `maxDelta` (écart de PV max) et `maxHp` (PV max après). Les PV d'un combat restent dans son `combat_end` ; ceux qui bougent pendant la récompense, avant la fin du nœud, ont la source `reward` et sont aussi dans le `hpEnd` de ce `combat_end`.

Si le jeu est tué en cours d'écriture, la dernière ligne peut être tronquée : **l'ignorer à la lecture**.

## Changer une cible, sans code

Les cibles sont dans `tool/run_journal/difficulty_targets.json`, lues au lancement du jeu (relancer pour une valeur changée).

- `criteria` : par critère, une entrée par **cellule** (`all`, un type de nœud `combat` / `elite` / `boss`, ou `last`), chacune avec `min` et/ou `max` (une borne absente ne borne pas de ce côté), plus la `margin` du critère : l'écart au-delà de la plage qui reste « à la limite » (orange) avant d'être « hors cible » (rouge). Une cellule marquée `"alert": true` ne donne jamais « hors cible » : tout écart donne le verdict « alerte » (orange, pastille d'avertissement). Les tours d'élite et de boss sont ainsi marqués.
- `acts` : pour un acte donné, remplace l'entrée **entière** d'un critère ; une cellule absente de la surcharge n'a plus de cible à cet acte. Les cibles se rangent par acte, pas par niveau ni par boucle. Seul l'acte 1 est assoupli, et sur cinq critères, pour ne garder que la borne du « trop dur » : le maximum de l'usure, des tours et du pic, le minimum du rapport tuer / mourir, et « jamais agi » sans cible. `armor_absorbed` et `power_ratio` y gardent leur cible de base. L'acte 2, assoupli jusqu'à la `0.7.0`, se juge depuis aux cibles de base : la page recalcule avec elles les pastilles d'un journal plus ancien qui n'en porte pas.
- `classes` : vide au départ. `classes.<id de la classe>` reprend les deux blocs `criteria` et `acts` ; une cible se cherche dans la classe et l'acte, puis la classe, puis l'acte, puis la base. La classe du run s'affiche dans l'onglet Journal. Remplir ce bloc est une décision du propriétaire.

## Ce que mesurent le pic et l'usure

- **Le pic** : le plus gros total des dégâts bruts, avant l'Armure, que le héros subit sur une seule phase ennemie, divisé par ses PV max. Le Feu et le Poison du héros restent hors du pic, dans `other` : depuis la `0.7.3`, ils tombent à la fin de la phase ennemie, sur l'Armure qui lui reste, et se lisent dans le `turn_end` des ennemis, où `ownStatusRaw` redit leur part de `other.raw`, la dette des Contrats comprise, que la page retire du pic ; avant, à l'ouverture du tour du héros, dans le sien.
- **L'usure** : brute, la somme des PV perdus sous les coups après l'Armure, sans retirer les soins. Les PV payés pour une carte (`consumeResource`) n'usent pas : ils se notent à part (cellule `paid`, sans cible). L'usure nette d'avant, soins déduits, reste en cellule `net`, sans cible.

L'économie n'a pas de cible : ses valeurs sont affichées sans verdict.

## Ce que Claude fait en direct

Pendant une session de test, Claude suit le fichier de la run en cours (ou la console). Il se tait jusqu'à un `act_end`, puis publie dans la conversation le tableau des critères (le même que l'onglet Journal du tiroir de debug) et deux ou trois lignes d'explication.

## L'onglet Journal

Dans le tiroir de debug (bord gauche, 360 px) : le point du dernier acte, le combat en cours, puis le nom du fichier et le nombre d'événements. Dans une run normale, le tiroir ne porte que cet onglet, sa poignée dit `JOURNAL`.
