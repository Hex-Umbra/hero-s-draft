# Vague 3 — `0.6.3` — le langage des intentions — compte rendu

**Branche** : `feat/v0.6.3-langage-des-intentions` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B1, B6, B42, B62) · **Spec** : [langage des intentions](../specs/2026-11-27-p05-langage-des-intentions-design.md) ([vérifications](../specs/2026-11-27-p05-langage-des-intentions-design-verifications.md)) · **Plan** : [langage des intentions](../plans/2026-11-27-p05-langage-des-intentions.md) ([vérifications](../plans/2026-11-27-p05-langage-des-intentions-verifications.md))

*Ce compte rendu a été ouvert le 27/11, à la fin du plan. La méthode suivie est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lu pour ce chantier par son [README](../../chantiers/chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

**Le principe à vérifier** : le joueur ne doit rien voir de neuf. Les ennemis frappent, se renforcent et s'annoncent exactement comme en `0.6.2`.

**À tester d'abord**, par risque (le détail est au [cahier des tests manuels](2026-11-27-bestiaire-vague-3-tests-manuels.md), T1 à T24) :

1. **La phase ennemie** (T1 à T6) : son ordre ne vit plus dans le rendu, il vient du contrôleur. Trois choses sont à regarder avec plusieurs ennemis : le rythme, l'élan et le bruitage, et la main qui revient.
2. **L'onglet Ennemi de l'éditeur de contenu** (T7 à T10) : il écrit le nouveau format, sur deux niveaux de liste. Aucun test automatique ne couvre son formulaire.
3. **L'Orc** (T11, T12), dont le cycle est attaque, Puissance, attaque. **Le gel** (T13, T14) : aucun ennemi n'en pose, il ne s'atteint que par le menu de debug.

**Vu dans le jeu lancé**, sur le build web de debug, en 1280 × 800 et en 1920 × 1080, dans un Paladin, avec un Gobelin, un Orc et un Squelette. Le même combat a été rejoué sur la `0.6.2`. Le panneau, l'infobulle et la fiche y sont identiques au pixel près. Le cycle de l'Orc est complet (8, +2 de Puissance, 14, 10). La phase à deux ennemis tient son rythme à ±60 ms. La console ne montre aucune erreur : seuls restent les bruits de musique absente et de police manquante, déjà présents en `0.6.2`. **Rien n'a été vu sous Windows**, et ni un coup critique ennemi, ni la secousse du gel, ni l'animation de défense ne sont sortis.

**Les arbitrages que le joueur verra** : aucun. Tous sont de classe T, et le jeu est identique. **Faits sans vous** : rien en autonomie `continu`. La ligne de `CLAUDE.md` sur `lib/game/services/` est complétée, comme la spec le prévoyait (§12). Un écart voulu, qui ne touche qu'un outil de développement : un ennemi tué par le menu de debug pendant la phase ennemie ne s'élance plus (T4).

**Risques connus** : aucun du côté du joueur. Pour la vague 4, deux comportements par défaut sont à reprendre (§4).

**Rejouer l'essentiel** : `flutter test test/unit/enemy_phase_characterization_test.dart test/unit/enemy_phase_sequence_test.dart test/unit/enemy_intent_test.dart` · `dart analyze` · `bash .github/scripts/verify_version.sh 0.6.3`.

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

## 3. Les tests manuels

Le [cahier des tests manuels](2026-11-27-bestiaire-vague-3-tests-manuels.md) compte 24 tests, du plus risqué au moins risqué, et se termine par ce qui doit rester inchangé. Vous remplissez ses résultats et sa table des défauts. Le coup d'œil dans le jeu lancé est résumé au §0.

## 4. Trouvé périmé, et pour la file

- **Pour la fiche de la vague 4** : deux comportements par défaut, conformes à la spec, ne se voient pas encore. Pour tout effet qui n'est ni un coup ni une Armure, l'indice d'animation vaut `empower`, si bien qu'un Poison posé sur le héros montrerait l'animation de renfort de l'ennemi. Et la valeur de la pastille s'écrit « +N » pour tout effet qui n'est pas un coup. Une ligne neuve de `castable` demande aussi son genre `IntentKind` et ses lecteurs, gardés désormais par test (spec §7, ligne #5).
- **La fiche de la vague 4 dit « aucune reprise du format des intentions »**. Ce que la spec §7 attend d'elle n'en est pas une : ce sont les extensions prévues par le format (la borne passée à deux, des lignes de `castable`, un contexte de résolution).
- **Les prémisses de la fiche de la vague 3 trouvées fausses** : les seuils étaient écrits quatre fois et non trois ; `status_readout.dart` ne lit aucune intention ; aucun ennemi livré ne porte d'intention d'Armure ; `DamagePipeline` n'ajoute aucune Puissance (l'étape 1 de `_rules/03-3` est corrigée par la mémoire).
- **Antérieurs à la vague, vus au coup d'œil** : `assets/audio/music/` ne contient que `.gitkeep`, d'où des 404 et des `WebAudioError` sur le web ; l'avertissement « Could not find a set of Noto fonts », et un glyphe manquant devant « CRIT » en `0.6.2`.
- **Mineur laissé** : une intention ou un effet qui n'est pas un objet JSON lève une `TypeError` et non une `FormatException`. Le chargeur nomme le fichier, mais pas « `id`, intention i ».

## 5. Les leçons

1. **Le brief d'une tâche ne portait pas les décisions du plan.** Le script `task-brief` n'extrait que le texte de la tâche. D1, qui fixait la grille du filet, n'y était pas, et l'implémenteur a choisi la sienne. La revue l'a vu, et le filet a été remesuré avant d'être figé. *Amendement proposé : l'envoi de chaque tâche joint aux contraintes globales la section « Décisions du plan ».*
2. **Pour une vague « jeu identique », le filet mesuré sur l'ancien code a tenu.** La bascule, tâche à risque, l'a passé sans retouche. Le rejeu de la Task 3 dans un clone, au tour 1 du plan, a trouvé le seul bloquant : le filet lisait une API dont le type change. *Amendement proposé : le vérificateur du plan contrôle que le filet ne lit que des API stables sur toute la vague.*
3. **La revue d'ensemble a trouvé ce que quatre tours de vérification n'avaient pas vu** : une table d'extension (`castable`) liée à ses stratégies, mais pas à ses lecteurs. *Amendement proposé : une spec qui déclare un point d'extension en table nomme un test qui fait passer chaque ligne par tous ses lecteurs.*
4. **Le TDD n'a pas toujours été rouge d'abord** (Tasks 2 et 3), et un implémenteur a amendé son propre commit non poussé. Ces écarts sont tracés, et le filet couvrait la tâche à risque. *Amendement : rien de plus que le rappel « jamais d'amend », désormais dans chaque envoi.*
5. **Le coup d'œil rejoué sur la version précédente** a donné une preuve forte, une identité au pixel près, pour le prix d'un agent. *Amendement proposé : pour une vague dont le jeu ne doit pas changer, le coup d'œil rejoue les mêmes écrans sur le tag précédent.*

## 6. Les statistiques de la session

**Mesuré le 27/11/2026 à 16:10**, avant le commit de §3.8 — sessions : 1 · arrêts : 0 · durée : 3 h 00 de bout en bout (27/11 13:09 → 16:09), dont 1 h 38 de travail de l'orchestrateur · tours de spec : 2 · tours de plan : 2
Prix lus le 27/11 sur https://platform.claude.com/docs/en/about-claude/pricing · 1 € = 1,0957 $ (BCE, 27/11/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 51 min | 50 min | 1 h 00 | 19 min | 1 h 38 | 4 h 39 |
| Agents — Opus / Sonnet | 3 / 0 | 3 / 0 | 4 / 10 | 2 / 2 | Opus 5.5 | 12 / 12 |
| Appels au modèle | 246 | 211 | 313 | 121 | 113 | 1 004 |
| Jetons traités, dont hors cache | 58,36 M, dont 1,89 M | 48,52 M, dont 1,31 M | 39,50 M, dont 1,72 M | 25,24 M, dont 0,78 M | 35,27 M, dont 0,51 M | 206,89 M, dont 6,20 M |
| Sortie (minimum) | 275 229 | 259 198 | 219 647 | 103 435 | 106 286 | 963 795 |
| Coût API — $ / € | 24,87 / 22,69 | 19,86 / 18,13 | 14,93 / 13,62 | 9,01 / 8,22 | 12,31 / 11,23 | **80,97 / 73,90** |

La vague commence à sa porte d'entrée. « Spec » compte la rédaction, ses deux reprises et les deux tours ; « Plans », la rédaction, sa reprise et les deux tours ; « Implémentation », les cinq tâches, leurs revues et re-revues, la revue d'ensemble, sa passe de correction et le coup d'œil dans le jeu lancé ; « Fin de vague », la note de version, la mémoire, les tests manuels et la mesure elle-même, incomplète à sa propre lecture ; l'orchestrateur tournait encore à la mesure.

