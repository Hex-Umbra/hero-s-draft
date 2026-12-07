# Journal de run — tests manuels

**Branche** : `feat/journal-de-run` · **Spec** : [2026-12-05-journal-de-run-design.md](../specs/2026-12-05-journal-de-run-design.md) · **Plan** : [2026-12-05-journal-de-run.md](../plans/2026-12-05-journal-de-run.md) · **Mode d'emploi** : [tool/run_journal/README.md](../../../tool/run_journal/README.md)
**Résultat** : release vérifié le 05/12 (0 occurrence). M1 à M6 **non vérifiés en jeu** : le build Windows de debug se construit et se lance (Smart App Control ne l'a pas bloqué le 05/12), mais la session de construction n'a pas eu accès à la fenêtre du jeu pour y jouer. À faire par le propriétaire.

**Repères.** Le journal n'existe que dans un build de debug. Le fichier est `<racine du dépôt>/run_journal/run_<aaaa-mm-jj_hh-mm-ss>_<héros>.jsonl` ; la console reçoit la même ligne, précédée de `[journal] `. Le tiroir de debug est au bord gauche de l'écran : poignée `JOURNAL` dans une run normale, `DEBUG` dans une run de debug.

## Vérification en release (Step 2)

`flutter build web --release`, puis `grep -c "\[journal\]" build/web/main.dart.js`.
Résultat (05/12) : **0** — aucune occurrence du préfixe dans le build release.

## M1 — Le fichier à la racine et la console

- **Ce qu'on fait** : lancer une run normale (pas la colonne DEBUG), jouer un combat.
- **Ce qu'on doit voir** : un fichier `run_journal/run_<…>.jsonl` à la racine du dépôt, qui grossit au fil du jeu ; chaque ligne se lit par `jsonDecode` ; les mêmes lignes dans la console, préfixées `[journal] `.
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire

## M2 — L'onglet seul et la poignée `JOURNAL` en run normale

- **Ce qu'on fait** : en run normale, sur la carte puis en combat, ouvrir le tiroir par sa poignée.
- **Ce qu'on doit voir** : la poignée dit `JOURNAL` ; le tiroir ne porte que l'onglet Journal, sans barre d'onglets ; en pied, le nom du fichier et le nombre d'événements.
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire

## M3 — L'onglet ajouté en run de debug, carte et combat

- **Ce qu'on fait** : lancer une run de debug (colonne DEBUG de l'accueil) ; ouvrir le tiroir sur la carte, puis en combat.
- **Ce qu'on doit voir** : la poignée dit `DEBUG` ; sur la carte, les onglets Heros, Run, Deck, Reliques et Journal ; en combat, Combat et Journal.
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire

## M4 — Le combat en cours suit les tours

- **Ce qu'on fait** : en combat, tiroir ouvert sur l'onglet Journal, jouer des cartes et finir des tours.
- **Ce qu'on doit voir** : `<type de nœud> · tour <n>` qui avance ; `budget … · prix …` ; une ligne par acteur (PV, Armure, intention ou Puissance) qui bouge avec les coups ; les dernières lignes du combat. À la fin du nœud, le bloc disparaît.
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire

## M5 — Le point d'acte de l'onglet égal à l'`act_end` du fichier

- **Ce qu'on fait** : jouer une run normale jusqu'à la fin de l'acte 1, puis comparer l'onglet à la ligne `act_end` du fichier.
- **Ce qu'on doit voir** : un événement `act_end` au passage d'acte ; l'onglet affiche `Acte 1`, une ligne par critère, les mêmes valeurs que le fichier (rapports à deux décimales, tours à une, parts en %), les pastilles (vert, orange, rouge) conformes aux verdicts du fichier, la cible à droite (`2–4`, `< 10 %`…).
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire

## M6 — Une run reprise depuis la sauvegarde

- **Ce qu'on fait** : quitter une run en cours de jeu, la reprendre depuis l'accueil, la jouer jusqu'à la fin de l'acte.
- **Ce qu'on doit voir** : un **nouveau** fichier ; son `run_start` porte `resumed: true` ; le point de l'acte repris est marqué `partial: true` dans le fichier et `Acte <n> — partiel` dans l'onglet.
- **Résultat (05/12)** : non vérifié — à faire par le propriétaire
