# Vague 3 — `0.6.3` — le langage des intentions — compte rendu

**Branche** : `feat/v0.6.3-langage-des-intentions` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B1, B6, B42, B62) · **Spec** : [langage des intentions](../specs/2026-11-27-p05-langage-des-intentions-design.md) ([vérifications](../specs/2026-11-27-p05-langage-des-intentions-design-verifications.md)) · **Plan** : [langage des intentions](../plans/2026-11-27-p05-langage-des-intentions.md) ([vérifications](../plans/2026-11-27-p05-langage-des-intentions-verifications.md))

*Ce compte rendu a été ouvert le 27/11, à la fin du plan. La méthode suivie est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lu pour ce chantier par son [README](../../chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

*Écrit à l'étape 3.8.*

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Langage des intentions | 7 commits (`10c78569..133b1de5`), écrits après le plan `3c314f89` ; la branche part de `3b97dbd7` | 2051 → **2124** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les options écartées sont dans les fichiers de vérifications de la spec et du plan.

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | Un interprète côté ennemi, ou un résolveur unique à lanceur ? | T | Un interprète côté ennemi : `EnemyEffectResolver` et ses trois stratégies, posés sur les couches pures déjà partagées. Le chemin des cartes du héros n'a aucun diff, ce que prouvent une liste fermée de fichiers et des plages bornées | 7 |
| A2, A3 | La forme d'une intention ; la cible d'un effet | T | `{effects: [...]}`, la liste `intents` restant le cycle ; `target` exigée sur chaque effet (`hero` ou `self`), dans un `EnemyEffect` qui enveloppe un `CardEffect` intact | 1 (B42), 4 |
| A4 à A6 | Ce qu'un ennemi peut porter ; le nombre d'effets ; les clés des cartes | T | La table `castable`, déclarée une seule fois, à trois lignes ; un seul effet par intention en `0.6.3`, borne que la vague 4 portera à deux (B56) ; `hits`, `mightRatio`, `scaleWith` et les clés inconnues refusés | 5, 6, 7 |
| A7, A8 | L'échelle d'apparition ; le nom affiché | T | La formule d'aujourd'hui, sur `damage` seul, dans `EnemyInstance.effectiveEffect` ; le nom tiré des effets par `IntentKind`, les seuils 6, 12 et 20 écrits une seule fois (ils l'étaient quatre fois) | 1 (B62) |
| A9, A10 | La durée de la Puissance ; le tirage au hasard de `rollIntent` | T | `"duration": 99` écrit dans le fichier ; le tirage supprimé, et un ennemi sans intention refusé au chargement | 5, 4 |
| A11, A12 | La séquence du tour ennemi ; le choix de l'animation | T | Un itérable paresseux `enemyActions()` dans le contrôleur, qui relit l'état à chaque pas ; la fonction pure `EnemyActionCue.of` | 5, 8 |
| A13 à A17 | Le modèle ; l'éditeur ; l'ancien format ; `_enemyRipostePhase` ; le découpage | T | Le modèle reste dans `lib/models/enemy_intent.dart` ; l'éditeur offre des listes fermées, lues dans `castable` ; l'ancien format est refusé, et le message le nomme ; la méthode devient `_playEnemyPhase` ; un plan de quatre tâches, plus la vérification | 5, 7 |
| — | L'échelle des doses d'un statut posé par un ennemi | P | Non tranchée : la fiche la réserve au propriétaire (B71, B64), et le format la laisse ouverte | — |
| D1 à D14 | Les décisions du plan | T | Voir la section « Décisions du plan » du plan. D1 : le filet couvre trois combats (normal au niveau 1 et à l'acte 1, élite au niveau 6 et à l'acte 7, boss au niveau 8 et à l'acte 10), chacun avec un critique à 0 puis à 100, et neuf variantes sur l'Orc. D10 : une carte introuvable n'anime rien, mais l'action se résout | 5, 8 |

**Aucun arrêt.** La spec a demandé deux tours de vérification : le premier a rendu 0 bloquant, 2 moyens, 7 mineurs et 5 de rédaction ; le second, différentiel, l'a jugée « prête », avec 6 mineurs et 5 de rédaction. Le plan a demandé deux tours aussi : le premier a rendu 1 bloquant (le filet aurait dû être retouché à la bascule), 6 mineurs et 5 de rédaction, et la Task 3 a été rejouée dans un clone ; le second, différentiel, l'a jugé « prêt », sans aucun constat.

**Les décisions de SDD** (le registre recopié avant sa suppression ; quatre tâches et la vérification finale ; une passe de correction en Task 1 ; une passe sur la revue d'ensemble) :

| # | Décision | Classe | Coût si elle est fausse |
|:---|:---|:---:|:---|
| S1 | Pas de worktree : le checkout principal, sur la branche. `finishing-a-development-branch` n'a pas été invoqué | T | — |
| S2 | Le brief de la Task 1 ne portait pas les décisions D1 à D14 du plan (un oubli de l'orchestrateur). Le filet, d'abord mesuré sur une grille à l'acte 2, a été remesuré sur la grille de D1 par un commit neuf, avant la Task 2 | T | — : le filet a été figé après la passe de correction |
| S3 | `_measured` reste une `Map<String,String>`, la trace jointe, au lieu de la `Map<String, List<String>>` de D2 : la garantie est la même | T | En cas d'échec, l'écart se lit sur une chaîne longue plutôt que sur une liste |
| S4 | Le filet porte deux commits, tous deux de la Task 1, et non un seul | T | Aucun : il n'a pas bougé depuis `cbe414a6` |
| S5 | La revue d'ensemble a rendu « prête à fusionner », avec un constat important : la table `castable` n'était liée à aucun lecteur, et une ligne ajoutée sans genre aurait fait planter le HUD, suite verte. Le correctif ajoute deux tests de parcours (chaque ligne de la table, chaque ennemi livré) et le §7 de la spec en est amendé. Trois mineurs ont été corrigés dans la même passe : `statusId` et `duration` sont refusés hors `apply_status`, les paliers d'attaque sont listés explicitement, les points d'extension sont commentés | T | Un refus de plus au chargement, qu'un auteur rencontrerait |
| S6 | Deux comportements par défaut sont laissés à la vague 4, sans code : l'indice `empower` et la valeur « +N » pour tout effet qui n'est pas un `damage` (§4) | T | La vague 4 les redécouvre |
| S7 | Les mineurs reportés par les revues de tâche sont tous triés par la revue d'ensemble, aucun ne bloque. Le seul qui se voit : un ennemi tué par le menu de debug pendant la phase ne s'élance plus (A11), noté au test manuel M6 | T | — |
