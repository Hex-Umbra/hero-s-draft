# P-05 vague 3 — le langage des intentions — vérifications de la spec

Ce fichier accompagne [la spec](2026-11-27-p05-langage-des-intentions-design.md). L'orchestrateur le tient (ADR-108 D4). Il garde trois choses : les options écartées de chaque arbitrage, les questions posées au propriétaire, et le journal des tours de vérification. La spec, elle, ne garde que les choix.

## 1. Les options écartées

| # | Question | Classe | Options écartées | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | Un interprète côté ennemi, ou un résolveur unique à lanceur ? | T | Un résolveur unique qui réécrit `EffectResolver` et les six stratégies du héros ; des cas « ennemi » ajoutés dans les stratégies du héros | 7 |
| A2 | La forme d'une intention | T | Une simple liste d'effets ; garder `type`/`value` et y ajouter des effets | 1 (B42 : rien ne migre deux fois) |
| A3 | La cible d'un effet | T | Une cible devinée d'après le type (règle cachée) ; une cible pour toute l'intention ; un champ `target` ajouté à `CardEffect` ; des valeurs vues du lanceur (`opponent`) | 4 |
| A4 | Ce qu'un ennemi peut porter | T | Accepter tout type d'effet de carte (un type inconnu ne ferait rien, sans erreur) ; une liste propre à chaque lecteur | 5, puis 7 |
| A5 | Le nombre d'effets par intention en `0.6.3` | T | Plusieurs effets permis, avec une phrase inventée pour les relier | 7, puis 8 |
| A6 | `hits`, `mightRatio`, `scaleWith` et les clés inconnues | T | Les accepter ; les ignorer sans erreur | 7 |
| A7 | L'échelle d'apparition | T | L'appliquer à tous les effets ; l'appliquer dès le chargement | 1 (B62) |
| A8 | Le nom affiché d'une intention | T | Un nom écrit dans la donnée, qui ne suivrait pas l'échelle ; les seuils dans `GameConstants` | 1 (B62) |
| A9 | La durée de la Puissance d'intention | T | Une durée par défaut de 99, propre aux ennemis | 5 |
| A10 | Le tirage au hasard de `rollIntent` | T | Le garder en Dart ; le réécrire en donnée | 4 |
| A11 | La séquence du tour ennemi | T | Une liste calculée à l'avance ; un curseur ajouté à `CombatState` ; la boucle laissée dans le rendu | 5, puis 8 |
| A12 | Le choix de l'animation | T | Le `switch` du rendu sur le type d'intention | 5 |
| A13 | Où vit le modèle | T | Le déplacer sous `lib/models/data/` | 7 |
| A14 | L'éditeur | T | Un vocabulaire ouvert, lu sur le disque | 5 |
| A15 | L'ancien format | T | Le lire en compatibilité ; l'ignorer sans erreur | 5 |
| A16 | Le nom `_enemyRipostePhase` | T | Le garder | 5 |
| A17 | Le découpage | T | Plusieurs plans | 7 |

## 2. Les questions du propriétaire

- **Réservée par la fiche, et non posée** : l'échelle des doses d'un statut ou d'une charge qu'un ennemi pose (fiche, point 2). La première réponse est la riposte (B71, vague 4). Le reste se traite au cadrage de la difficulté (B64). Le format laisse la question ouverte.
- Aucune question P n'est née en écrivant la spec, et aucune question D.

## 3. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, vérificateur neuf, sur `725421fb` | 0 | 2 | 7 | 5 | Les 14, par le rédacteur repris avec son contexte. Les deux moyens : la preuve que le chemin du héros ne bouge pas, une liste incomplète de fichiers interdits remplacée par une liste fermée de fichiers permis et un diff borné dans les deux fichiers du contrôleur ; deux tests que A10 rendrait rouges et que l'inventaire ne voyait pas (`tier_frames_test`, `audio_source_models_test`). Les mineurs : l'Armure hors du filet, `EnemyActionCue` déplacé en tâche 4, la borne de A5 portée à deux en vague 4, le renfort tiré par les statuts, les extensions que la vague 4 attend du format, #3, #17 et #19, le type d'`intents` et `compactValue` | — |
| 2 | différentiel, vérificateur neuf, sur `a691a689` — **prête** | 0 | 0 | 6 | 5 | Les 11, au passage, par le rédacteur : la tâche 3 compilable (l'élan provisoire sur `IntentKind`), les imports du contrôleur, quatre fichiers et non deux qui portent aussi le chemin du héros (`game_screen.dart`, `heros_draft_game.dart` bornés), la preuve 3 réécrite (9 fichiers à diff vide, 8 où ne changent que les tests d'intention nommés), les assertions d'effet du test de la Défense gardées mot pour mot et celles du type réécrites sur `lead`, l'ordre du plateau « au premier pas » ; cinq retouches de rédaction | — |

## 4. Pour le Review Focus du plan

Remonté par les tours 1 et 2 ; le rédacteur du plan le reçoit.

- **Tour 2 — le renfort tiré par les statuts agit dans la phase** : le cas inverse de « un ennemi entré après le premier pas n'agit pas », à tester au premier pas.
- **Tour 2 — `test/unit/content_editor/shipped_entities_round_trip_test.dart`**, hors des 29 fichiers, relit les quatre `enemy.json` migrés par le gabarit de l'éditeur et compare en profondeur : il reste vert avec `intents[].effects[]`, et avec les `statusId` et `duration` de l'Orc, absents du gabarit.
- **Tour 2 — `compactValue(EnemyEffect)`** : `enemy_intents_panel_texts_test.dart:47-54` passe par `.lead`.
- **Tour 2 — `test/unit/enemy_phase_helper.dart`**, hors des 29 fichiers, gagne `runEnemyPhase` : à compter dans la preuve 3.

Tour 1 :

- **Le héros meurt au boss dans le filet** : le multiplicateur vaut environ 3,84 au niveau 8, acte 10, et avec un critique à 100 l'Orc fait plus de 100 de dégâts en quatre attaques ; `endEnemyTurn` ne fait rien sur un héros mort (`turn_phase_manager.dart:165`). Remettre ses PV à chaque tour, ou lui donner un `maxPv` large.
- **Les variantes du filet qui manquent** : la Foudre chargée (3 points, rupture active, +2 par point, coup noté ; modèle `charge_symmetry_test.dart:219-229`) ; un Paladin à l'Armure, dont *Ferveur* réagit aux dégâts absorbés (`run_controller.dart:483-491`), ses statuts relevés à chaque tour ; un ennemi à Puissance négative (le plancher `max(M', …)`) ; le Gel d'un boss, à 6 points (`bossThreshold`).
- **Le test de la séquence** : un renfort tiré par `resolveEnemyStatuses` agit dans la même phase ; un ennemi ajouté après le premier pas n'agit pas ; l'ordre sur plusieurs ennemis ; le héros tué par le premier ennemi, plus rien ensuite ; un combat fini pendant les statuts, aucune action.
- **Le seul garde de la Défense avant la bascule** est `combat_controller_test.dart:150-201` : ses assertions restent mot pour mot.
- **« Les seuils écrits une fois »** : la recherche `>= ?(6|12|20)` ne voit pas les bornes en texte de la légende du tutoriel (« < 6 », « 6–11 », « 12–19 », « ≥ 20 », `tutorial_enemy_intents_widget.dart:47-68`) ; une recherche sur ces chaînes, et un test que la légende calculée les rend à l'identique, tiret demi-cadratin et « ≥ » compris.
- **Les refus du chargement** : une intention à deux effets (A5), le message qui nomme l'ancien format (A15), une clé mal écrite comme `targte` (A6).
- **`dart analyze`** : l'import `dart:math` de `combat_controller.dart`, et les `!` et `?.` sur `intents` une fois la liste non nulle.
