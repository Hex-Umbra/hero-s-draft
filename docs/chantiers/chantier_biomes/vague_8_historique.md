# Vague 8 — `0.7.8` — l'historique des runs

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026, **ses constats de code revérifiés le 31/12** sur la `0.7.7` publiée, **cadrage et maquette validés le 31/12 (M181 à M188)**.

**Poids** : moyen (ou lourd si le livre responsive de la chronique + l'archivage de l'abandon touchent S1/S2/S4/S5/S7 — à confirmer au triage). **Elle reste à part de la [vague 6](vague_6_finale.md)** (M124, 26/12), et passe après [le héros vainqueur](vague_7_heros_vainqueur.md) (M133).

## Ce qu'elle livre

- **L'archive** (M24, A13, M183 à M187) : toute run terminée ou abandonnée s'y inscrit — **victoire**, **défaite** (combat perdu inclus, M184) et **abandon** (partie écrasée depuis l'accueil, M183), la défaite et l'abandon sans score (M9). Elle est rangée à part de la partie en cours, sans limite de taille (M185), dans un format compact versionné conçu pour durer avant la `1.0.0` sans jamais s'écraser en silence (M187).
- **Son écran**, ouvert depuis le bouton « HISTORIQUE » de l'accueil (M188) : **tout en livre (« Le Livre des Chroniques », M181)**, dans le style du livre des scores (M123) — liste défilable des runs (plus récentes d'abord, compteurs, filtres Issue/Héros et tri, M188), détail complet sur double page + feuillet « Deck & Reliques » (M182), et suppression d'une run ou de tout l'historique avec confirmation (M186).

## Prérequis — avant l'ouverture

1. ✅ **La vague 6 livrée**, close le 28/12 : les champs de l'archive suivent ceux de l'écran des scores (O2, A13). ✅ La vague 7 aussi, le 30/12.
2. ✅ **L'écran validé sur [maquette](../../presentations/2026-12-31_vague_8_historique/index.html) et les questions de cadrage tranchées le 31/12 (M181 à M188)** : tout en livre, liste, aperçu, détail (victoire / défaite / abandon + Deck & Reliques), archive vide, 100 runs et contenu disparu.
3. **Aucun art.**

## Les décisions de cadrage (31/12, M181 à M188)

Toutes les questions ouvertes de la vague sont tranchées :

- **Style et agencement (M181)** : tout en livre (« Le Livre des Chroniques »), cohérent avec le livre des scores (M123), pour ne pas avoir à le refaire à la refonte globale. Liste défilable sur la page gauche, aperçu sur la page droite, puis double page complète au détail (une page à la fois sur écran étroit).
- **Détail d'une run (M182)** : feuillet 1 « Bilan » (héros, niveau, date, stats des scores, lieux de la dernière boucle ; à droite : score ligne par ligne + boss final libéré en victoire, ou arrêt/cause/passif/compteurs sans score en défaite ou abandon) + feuillet 2 « Deck & Reliques » (passif, liste des reliques avec rareté, deck final regroupé avec rareté et runes).
- **Run abandonnée (M183)** : archivée comme « Abandonnée » (sans score) quand le joueur confirme l'écrasement d'une sauvegarde depuis l'accueil (`HomeScreen._startNewGame`), en lisant la sauvegarde au dernier checkpoint avant `SaveService.clear`. Ignorée si la sauvegarde est illisible ou d'un build plus récent.
- **Combat perdu en défaite (M184)** : à la mort du héros, tours, cartes jouées, dégâts infligés et plus gros coup du combat en cours s'ajoutent aux stats avant l'archivage (sans compter le combat/nœud comme gagné ni toucher au score).
- **Limite de taille (M185)** : sans limite, format compact (id, noms bilingues, rareté, runes — jamais le `CardData` entier), mesuré au banc sur 100 et 500 runs.
- **Effacement (M186)** : supprimer une run depuis son détail + vider tout l'historique depuis la liste, toujours avec boîte de confirmation (`GameDialog`), sans toucher à la partie en cours.
- **Durée de vie et garde-fous (M187)** : clé dédiée et `schemaVersion` propre ; snapshots bilingues pour les contenus retirés/renommés ; jamais d'écrasement silencieux d'une archive d'un build plus récent ou corrompue.
- **Accueil et 100 runs (M188)** : bouton « HISTORIQUE » sur l'accueil ; dans le livre, compteurs (runs, victoires, meilleur score), filtres d'issue (Toutes / Victoires / Défaites / Abandonnées) et de héros (Tous / Paladin / Mage / Berserker), et tri (Plus récentes / Meilleur score).

## Le fichier de lot doit fixer

1. **Les champs d'une run archivée** (M182, M185, M187) : `runId`, date de fin, issue (`victory` / `defeat` / `abandoned`), héros (id + noms bilingues), niveau, passif actif (id + noms bilingues), biome/acte/étage d'arrêt, lieux de la dernière boucle (snapshots bilingues), cause d'arrêt (ennemi/boss du dernier combat en défaite), `finalBossClass` (vague 7), statistiques de `RunStats`, `RunScore` (victoire seule, avec `fromJson`), reliques et deck final en snapshot compact (id, noms bilingues, rareté, runes).
2. **Où et quand elle s'écrit** : une seule fois par run, avant que la partie en cours ne s'efface — à la mort (après verdict du combat + ajout des stats du combat perdu, M184), à la victoire (M142), et à l'écrasement confirmé sur l'accueil (M183, en lisant la sauvegarde sans hydrater les contrôleurs globaux). **Une run n'a aujourd'hui ni identifiant, ni date de début** : ajouter un `runId` sauvegardé avec la partie pour dédupliquer.
3. **Le format et sa version** (M187) : clé `shared_preferences` dédiée, `schemaVersion` propre, gestion des entrées corrompues et des archives écrites par un build plus récent.
4. **Ce que montre une run dont le contenu a changé** (M187) : carte renommée ou retirée, relique retirée, biome disparu — affichés depuis leur snapshot bilingue, avec marqueur discret.
5. **L'écran « Le Livre des Chroniques »** (M181, M182, M186, M188) : réutilisation des composants/couleurs de `lib/ui/widgets/scores/` (`BookColors`, `BookText`, `InkLine`, `DecorPicture`, etc.) avec une mise en page défilable et responsive (ordinateur, téléphone couché, téléphone debout), sans figer une liste de 100 runs dans un `FittedBox` non défilant ; état vide, 100 runs, confirmations d'effacement, textes en français et en anglais.

## Pièges

- **La mort et la victoire effacent la sauvegarde à l'instant où elles surviennent** (`lib/game/controllers/checkpoint_controller.dart`), avant tout écran. Pendant une carte, la mort attend le verdict : le Vol de vie peut relever le héros. L'archive doit s'écrire au même moment, pas à l'ouverture de l'écran de fin : un joueur qui ferme le jeu à cet instant perdrait sa run.
- **L'abandon depuis l'accueil (M183)** : `HomeScreen._startNewGame` efface la sauvegarde sans l'avoir chargée. Il faut lire le JSON sauvegardé en lecture pure (sans muter `runProvider` / `deckProvider` / `inventoryProvider` ni déclencher le journal de run), et **ne rien archiver** si la sauvegarde est corrompue ou écrite par un build plus récent.
- **Une run de debug n'écrit rien** (`SaveService` la refuse) : l'archive doit la refuser aussi, mais il faut pouvoir tester l'écran (ex. action de debug dédiée sans salir ou avec nettoyage explicite).
- **Tombés ensemble, le héros et le boss final** : c'est une victoire, et rien d'autre (M142). `isDead` et `isWon` sont alors vrais tous les deux.
- **Le temps de jeu n'est à jour que dans `RunController.timedState`** : lire `RunState.stats` à la mort perdrait la dernière séance. (En abandon depuis l'accueil, la durée est celle du dernier checkpoint sauvegardé.)
- **Le score ne se relit pas** : `RunScore` a un `toJson`, sans `fromJson`, et la sauvegarde ne l'écrit jamais.
- **Seuls les lieux de la boucle en cours sont connus** (`RunState.biomeOrder`) : ceux des boucles d'avant sont perdus.
- **Ne pas copier la mémoire du boss final** : illisible, elle repart vide sans le dire (`FinalBossMemoryService`). Pour l'archive, l'écriture suivante effacerait tout l'historique (M187).
- **Écrire deux fois la même run** : la mort par un statut et la mort par un coup passent par deux chemins, et une reprise de partie peut rejouer une fin.
- **Le stockage n'est pas fait pour une longue liste** : `shared_preferences` relit tout d'un bloc. Le risque est connu et accepté (M185) ; il se mesure avec une archive de 100 et 500 runs, deck compris.
- **Toutes les versions web partagent le même stockage** : une version plus ancienne du site peut rencontrer une archive plus récente et ne doit ni la corrompre ni l'écraser (M187).
- **Le `ScoreBook` actuel est un `FittedBox` à taille fixe** : pour le Livre des Chroniques (M181), la liste de 100 runs et le feuillet Deck & Reliques doivent défiler confortablement à toutes les tailles d'écran.

## À arbitrer

Aucune question de cadrage ne reste ouverte : M181 à M188 tranchent les quatre questions de la fiche et la durée de vie de l'archive.

## Ne pas absorber

La méta-progression (P-13), qui lira ces données plus tard ; les sauvegardes multiples ([ROADMAP](../../ROADMAP.md), « Plus tard ») ; un classement en ligne ; des graphiques ; la refonte de l'accueil.

## Tâche à risque

**Le moment de l'écriture** : une run terminée (mort, victoire) ou abandonnée (écrasement depuis l'accueil) s'archive une fois, et une seule, sans jamais écraser une archive plus récente ou illisible.

## Pour `memory-bank-sync`

Un ADR pour l'archive et son stockage ; la fiche de la sauvegarde ; **la ligne P-11 de la ROADMAP se clôt ici**. C'est la dernière vague : la clôture du chantier suit (README §7).

## Ce que le joueur voit

Depuis l'accueil, un bouton « HISTORIQUE » ouvre le Livre des Chroniques : toutes ses runs terminées ou abandonnées, filtrables et triables, avec leur bilan en double page (et le score des victoires), leurs lieux, leur deck final et leurs reliques.
