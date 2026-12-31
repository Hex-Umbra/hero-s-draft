# Vague 8 — `0.7.8` — l'historique des runs

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026, **ses constats de code revérifiés le 31/12** sur la `0.7.7` publiée.

**Poids** : moyen, à confirmer au triage. **Elle reste à part de la [vague 6](vague_6_finale.md)** (M124, 26/12), et passe après [le héros vainqueur](vague_7_heros_vainqueur.md) (M133).

## Ce qu'elle livre

- **L'archive** (M24, A13) : toute run terminée s'y inscrit, victoire comme défaite, la défaite sans score (M9). Elle est rangée à part de la partie en cours.
- **Son écran**, ouvert depuis l'accueil : la liste des runs, les plus récentes d'abord, et le détail de chacune.

## Prérequis — avant l'ouverture

1. ✅ **La vague 6 livrée**, close le 28/12 : les champs de l'archive suivent ceux de l'écran des scores (O2, A13). ✅ La vague 7 aussi, le 30/12.
2. ⬜ **L'écran validé sur maquette, le seul prérequis qui manque.** À valider par le propriétaire : la liste, le détail, une archive vide, une archive de cent runs. L'écran des scores est une double page du livre (M123) : la maquette dira si le détail d'une run la reprend.
3. **Aucun art.**

## Les questions que la vague tranche

Aucune question ouverte du cadrage ne lui reste, une fois O2 tranchée par la vague 6. Trois naissent ici, pour le propriétaire :

- **Une run abandonnée s'archive-t-elle ?** A13 dit « toute run terminée, victoire comme défaite ». Commencer une nouvelle partie en écrase une sans la terminer. Si oui, la run est à lire dans la sauvegarde : l'accueil l'efface à la confirmation, sans l'avoir chargée (`lib/ui/screens/home_screen.dart`).
- **L'archive a-t-elle une limite ?** Le [brainstorm du 27/07](../../possible_upgrades/27-07-2026_biomes_finale_sequence_historique_runs_Sonnet5.md), §3.3, la voulait complète et sans limite. Le recommandé est de s'y tenir, et de mesurer.
- **Le joueur peut-il effacer une run, ou tout l'historique ?**

Une quatrième vient de la relecture du code, le 31/12 :

- **Une défaite compte-t-elle le combat perdu ?** Aujourd'hui, les tours, les cartes, les dégâts infligés et les ennemis ne s'ajoutent qu'à un combat **gagné** (`ScoreRules.afterCombat`), alors que les dégâts subis se comptent sur le moment. Une défaite archivée telle quelle montrerait les coups reçus au dernier combat, pas ceux qu'on y a donnés. Le recommandé est de compter ce combat à la mort, sans toucher au score.

## Le fichier de lot doit fixer

1. **Les champs d'une run archivée** : ceux de l'écran des scores, plus le héros, le biome et l'acte où elle s'est arrêtée (A13) ; le deck final et les reliques, proposés le 27/07 ; la classe du boss final affronté, connue depuis la vague 7 (`RunState.finalBossClass`).
2. **Où et quand elle s'écrit** : une seule fois par run, avant que la partie en cours ne s'efface. **Une run n'a aujourd'hui ni identifiant, ni date de début** : dire à quoi on reconnaît deux fois la même.
3. **Le format et sa version**, à part de ceux de la sauvegarde.
4. **Ce que montre une run dont le contenu a changé** : une carte renommée, une relique retirée, un biome disparu.
5. **L'écran** : la liste, le détail, l'état vide, l'entrée depuis l'accueil, les textes en français et en anglais.

## Pièges

- **La mort et la victoire effacent la sauvegarde à l'instant où elles surviennent** (`lib/game/controllers/checkpoint_controller.dart`), avant tout écran. Pendant une carte, la mort attend le verdict : le Vol de vie peut relever le héros. L'archive doit s'écrire au même moment, pas à l'ouverture de l'écran de fin : un joueur qui ferme le jeu à cet instant perdrait sa run.
- **Une run de debug n'écrit rien** (`SaveService` la refuse) : l'archive doit la refuser aussi, mais il faut pouvoir la tester.
- **Tombés ensemble, le héros et le boss final** : c'est une victoire, et rien d'autre (M142). `isDead` et `isWon` sont alors vrais tous les deux.
- **Le temps de jeu n'est à jour que dans `RunController.timedState`** : lire `RunState.stats` à la mort perdrait la dernière séance.
- **Le score ne se relit pas** : `RunScore` a un `toJson`, sans `fromJson`, et la sauvegarde ne l'écrit jamais.
- **Seuls les lieux de la boucle en cours sont connus** (`RunState.biomeOrder`) : ceux des boucles d'avant sont perdus.
- **Ne pas copier la mémoire du boss final** : illisible, elle repart vide sans le dire (`FinalBossMemoryService`). Pour l'archive, l'écriture suivante effacerait tout l'historique.
- **Écrire deux fois la même run** : la mort par un statut et la mort par un coup passent par deux chemins, et une reprise de partie peut rejouer une fin.
- **Le stockage n'est pas fait pour une longue liste** : `shared_preferences` relit tout d'un bloc. Le risque est connu et accepté depuis le 27/07 ; il se mesure avec une archive de plusieurs centaines de runs, deck compris.
- **Toutes les versions web partagent le même stockage** : une version plus ancienne du site peut lire, ou rencontrer, une archive plus récente.
- **« Les sauvegardes sont jetables avant la `1.0.0` »** vaut pour une partie en cours. Un historique effacé à chaque version perdrait son intérêt : la question de ce qu'on promet au joueur se pose au propriétaire, sans en faire un objectif de compatibilité.

## À arbitrer

Les quatre questions ci-dessus, et la promesse faite au joueur sur la durée de l'archive.

## Ne pas absorber

La méta-progression (P-13), qui lira ces données plus tard ; les sauvegardes multiples ([ROADMAP](../../ROADMAP.md), « Plus tard ») ; un classement en ligne ; des graphiques ; la refonte de l'accueil.

## Tâche à risque

**Le moment de l'écriture** : une run terminée s'archive une fois, et une seule, quelle que soit la façon dont elle finit.

## Pour `memory-bank-sync`

Un ADR pour l'archive et son stockage ; la fiche de la sauvegarde ; **la ligne P-11 de la ROADMAP se clôt ici**. C'est la dernière vague : la clôture du chantier suit (README §7).

## Ce que le joueur voit

Depuis l'accueil, la liste de ses runs terminées : avec quel héros, jusqu'où, comment elles ont fini, et le score de celles qu'il a gagnées.
