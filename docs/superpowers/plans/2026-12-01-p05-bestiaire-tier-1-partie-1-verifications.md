# P-05 vague 4 — le tier 1, partie 1 — vérifications du plan

Ce fichier accompagne [le plan de la partie 1](2026-12-01-p05-bestiaire-tier-1-partie-1.md), écrit sur [la spec](../specs/2026-12-01-p05-bestiaire-tier-1-design.md) §10. L'orchestrateur le tient (ADR-108 D4) : les options écartées des décisions du plan, et le journal des tours de vérification.

## 1. Les options écartées

Toutes de classe T, aucune visible du joueur.

| # | Question | Options écartées | Filtre |
|:---|:---|:---|:---:|
| D1 | Comment l'ouverture et la réserve lisent `fitsOnBoard` | Deux boucles recopiées dans le contrôleur | 5, puis 8 |
| D2 | Le test `test/encounter_system_test.dart:335-428` (2 sur le plateau, 2 en réserve), où la règle A5 fait entrer les deux réservistes | Borner les entrants aux places libérées par les morts (contredit A5) ; garder le plateau de deux et changer les attentes | 1 (A5), puis 8 |
| D3 | Les messages de refus | — | 5 |
| D4 | Où se lit le rôle d'un effet | Un champ sur `EnemyEffect` | 5 |
| D5 | Le découpage du travail sur la table | Une tâche de format sans stratégies ni lecteurs (rouge sur les trois tests de parcours de la table) | 8 |
| D6 | Où vit le registre des coups, d'où viennent les jets des traits | Un second paramètre `Random` sur `EffectStrategy.resolve` ; un fichier neuf sous `effects/` ; un `Random()` en dur dans `_strike` | 5, puis 8 |
| D7 | Ce que rend `_strike` | Un booléen sur le registre seul | 8 |
| D8 | Le jet d'un trait | Deux corps d'une ligne | 5 |
| D9 | Comment les ennemis entièrement manqués parviennent aux passifs | L'événement `onDamagingCardPlayed` seul | 5 |
| D10 | Le nom `{status}` dans les phrases | `l10n.statusName` seul (il rend `freeze` brut) | 5 |
| D11 | `ofLoot` sans butin | Une entrée nulle | 8 |
| D12 | Ce que reçoit `ofTraits` | Une fonction de nom | 5 |
| D13 | Où `setTraitChance(null)` reprend la donnée d'origine | Une copie gardée sur l'instance | 5, puis 8 |
| D14 | La copie que force le debug | Un `EnemyData.copyWith` complet, sans autre lecteur | 7 |
| D15 | Où Flame lit la hausse du butin | `updateStats` (différé pendant les animations de carte) | 5 |

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, deux vérificateurs neufs en parallèle : les Tasks 1 et 6 rejouées dans un clone jetable (avec les signatures des Tasks 2 à 5), puis toutes les tâches hors du rejeu, sur `0ce15c96` — **à corriger** | 1 | 3 | 5 | 7 | Par le rédacteur repris avec son contexte. Le bloquant, vu par les deux : un `const Set<double>` qui ne compile pas (Task 1), une ligne. Les moyens, trouvés par mutation dans le clone : trois cas de test de la Task 6 qui ne gardaient pas ce qu'ils disent — le registre propre à chaque résolution de l'écho, le collecteur de B143 sur toutes les résolutions, B138 sur une charge ; un cas ajouté à chacun, aucun total ne change. Les mineurs : la fixture sans `ensureInitialized`, l'ordre des refus d'une intention, l'ouverture testée par `boardEntrants`, le parcours des ripostes livrées renvoyé à la partie 2, le commit de départ rejouable d'un sous-agent à l'autre. Le rejeu : le code de production de la Task 6 compile tel quel, 2182 tests existants verts sans retouche, la preuve du chemin des cartes tenue | D2 **confirmée** par le rejeu : 68 427 états atteignables comparés, même nombre d'entrants qu'en `0.6.3` ; l'état du test d'origine n'est jamais atteint en jeu |
| 2 | différentiel, vérificateur neuf, sur `fe6f1353`, les corrections des Tasks 1 et 6 rejouées dans le clone, chaque cas neuf rouge sous sa mutation — **prêt** | 0 | 0 | 0 | 1 | Au passage, par l'orchestrateur : la borne du bloc remplacé de `strategies.dart` (Task 6, Step 3) | — |
