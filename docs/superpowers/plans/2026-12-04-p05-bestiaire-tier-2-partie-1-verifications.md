# P-05 vague 5 — le tier 2, partie 1 — vérifications du plan

Ce fichier accompagne [le plan](2026-12-04-p05-bestiaire-tier-2-partie-1.md). L'orchestrateur le tient (ADR-108 D4) : les options écartées des arbitrages du plan, et le journal des tours de vérification.

## 1. Les options écartées

| # | Question | Classe | Options écartées | Choix | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| D1 | La forme des deux familles de statuts | T | Deux méthodes de vieillissement ; un paramètre facultatif qui vieillirait tout par défaut | `enum StatusFamily`, `tickStatuses(chargeIds, {required family})` | 5, 8 |
| D2 | Où vieillissent les statuts durables | T | `startTurn` et `resolveEnemyStatuses`, comme aujourd'hui | Dans `_closePhase` : le héros quand `endsPlayerTurn`, les ennemis sinon | 1, 5 |
| D3 | L'ordre de la retombée de l'armure d'un ennemi | T | Une écriture à part après `_closePhase` (le drapeau de la retombée muette serait consommé par la mise à jour du changement de phase) | Dans la même écriture que `turnPhase: enemy`, avant la fermeture et le Feu — équivalent à A12 de la spec, la fermeture de phase ne lisant ni n'écrivant l'armure (tour 1, A9) | 6, 8 |
| D4 | La règle « combat fini » que lit l'invocation | T | Copier le `_isCombatOver` privé | `CombatController.isCombatOver` public, que le gestionnaire de phase lit | 5 |
| D5 | Où l'invocation prend l'échelle du combat | T | Sur l'instance de l'invocateur ; la recalculer depuis la partie | `CombatScale` sur `CombatState` | 1, 5 |
| D6 | Quand naît `PackRules` | T | Entièrement à la Task 6 | À la Task 4 avec les invoqués vivants, étendu à la Task 6 | 8 |
| D7 | Ce que prennent `fitsOnBoard` et `boardEntrants` | T | `EnemyData`, où un invoqué et un orphelin se ressemblent | `EnemyInstance` ; la composition lit `footprint(EnemyData)` | 5 |
| D8 | Où se sérialise l'invocation résolue | T | Sous `data.summon`, que le chargement refuse | Sous une clé d'instance `'summon': {data, max}`, par `_dataJson` | 1 |
| D9 | Où se résolvent les invocations | T | Dans `EnemyData.fromJson`, qui ne voit pas les autres ennemis | Un `resolveSummons` pur dans `game_data_service.dart`, ses fautes par `loader.fault` | 5 |
| D10 | Comment Flame réordonne l'arc | T | Insérer la carte à l'ajout seulement | Un `arcOrder(cardIds, stateIds, pendingDeathIds)` pur, appliqué à chaque mise à jour avant `repositionEnemies` | 5 |
| D11 | La chance d'un trait | T | Une chance nullable sur `EnemyTrait` | `sealed ChanceTrait`, `PackTrait` hors d'elle | 5 |
| D12 | Le rôle de meute d'une instance jamais rafraîchie | T | Aucune entrée (rendrait rouge `enemy_intent_test.dart:794-815` en partie 2) | Chef si `data.summon != null`, sinon orphelin | 8 |
| D13 | Le plateau que lit le tirage | T | Un paramètre obligatoire | `rollIntent(enemy, {board})`, `state.enemies` par défaut | 5 |
| D14 | Le tirage pondéré | T | `nextDouble` | Un seul `nextInt(somme des poids)` sur les intentions dans l'ordre du fichier | 8 |
| D15 | La source du hasard | T | Un `Random()` dans le contrôleur | `intentRandomProvider`, sur le modèle de `deckRandomProvider` | 1 |
| D16 | Le compte des invoqués dans l'infobulle et la fiche | T | Lire l'instance dans `IntentTexts` | Un paramètre `summon`, construit par `IntentTexts.summonOf(instance, locale)` | 5 |
| D17 | La retombée muette dans Flame | T | Un test d'écran | Un drapeau sur `EnemyCard`, en miroir de `HeroCard`, gardé par le test manuel M7 | 5 (D77) |

### Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| O6 | Deux textes signalés visibles par le rédacteur : l'anglais d'`intentSummonExplanation` quand `value` > 1 ; la règle d'un tirage à trois options ou plus | T | Invisibles en `0.6.5` — l'alpha invoque un rat à la fois, le Loup a deux options : le plan les écrit comme la spec les donne, sans branche de plus | Une question P (rien que le joueur verra) ; une branche de pluriel (du code sans lecteur) | 7 |

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, deux vérificateurs neufs en parallèle sur `4342262e` : A rejoue les Tasks 1, 4 et 5 dans un clone jetable, trente-trois mutations (totaux mesurés 2337 → 2349 → 2380 sans les Tasks 2 et 3 → 2383, conformes au plan) ; B lit les Tasks 2, 3 et 6 à 9, le Review Focus, les décomptes et la couverture — **à corriger** (A, B) | 0 | 6 | 11 | 2 | Par le rédacteur repris avec son contexte. Les moyens : une famille de vieillissement mal choisie pour un test qui mêle Poison et charge (A1) ; deux rouges de B167 hors de la liste admise, les compteurs cachés des passifs (A2) ; des fixtures sans `shadowPath`, que l'aller-retour exige (A3) ; l'échelle du combat écrite sans test qui la voie (A4) ; un test de refus vert avant le code (B1) ; l'aura et le rôle de meute hors de l'aller-retour (B2). Les mineurs : la commande de contrôle d'`onEnemyKilled` (A5 = B3) ; l'égalité des intentions et des traits (A6, B10) ; un fichier et une réécriture omis (A7) ; la copie de `summon` sans test (A8) ; D3 rapproché d'A12 (A9) ; le drapeau de la retombée muette écrasable (A10) ; deux tests existants non nommés (B4) ; l'aura dans le bonus et le plancher (B5) ; un type et un texte (B6) ; la liste admise de la vérification finale (B7) ; une seule règle de place (B8) | A5 = B3 : deux commandes proposées, celle d'A retenue (une ligne, dans `cleanDeadEnemies`) |
| 2 | différentiel, vérificateur neuf, sur le plan corrigé (926 lignes) ; les moyens A1 à A4 rejoués dans le clone du tour 1 (2383, conforme), A4 par mutation — **à corriger** | 0 | 1 | 3 | 1 | Les dix-neuf corrections du tour 1 faites et justes, et celle que le rédacteur a ajoutée (Task 7, test 5 : les intentions lues par leur indice, les noms n'arrivant qu'à la Task 8). Le moyen : un test qui lit les PV du héros après l'attaque d'un ennemi à critique non nul, instable (4 échecs sur 20 dans le clone ; V2-1). Les mineurs : le test de l'aller-retour de la meute bâti sur des ennemis sans meute, qui ne garde rien (V2-2) ; un lanceur de test à critique à dire nul (V2-4) ; l'assistant `instance` né trop tard (V2-5). La rédaction : un compte de fichiers (V2-3) | V2-1 : deux corrections proposées, le critique mis à 0 retenu (l'assertion sur les PV prouve que l'invoqué agit) ; V2-5 : deux corrections proposées, l'assistant né à la Task 3 retenu |
| 3 | différentiel, vérificateur neuf, sur le plan corrigé (926 lignes) ; V2-1 rejoué dans le clone (le test de l'invoqué lancé vingt fois : vingt vertes ; les deux tests de la Task 1 dix fois chacun : verts) — **prêt**, deux mineurs | 0 | 0 | 2 | 0 | Les cinq corrections du tour 2 faites et justes, et le balayage du critique (aucun autre test ne lit des PV après un coup qui peut critiquer). Corrigé au passage par l'orchestrateur : l'assistant `instance` né à la Task 3 sans `summonerId`, que la Task 4 lui ajoute quand l'instance le gagne (V3-1) ; le rat du test de l'aller-retour de la meute construit avec son trait `pack`, le fichier n'ayant pas de contrôleur (V3-2) | — |
