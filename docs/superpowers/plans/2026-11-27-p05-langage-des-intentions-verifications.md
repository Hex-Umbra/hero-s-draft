# P-05 vague 3 — le langage des intentions — vérifications du plan

Ce fichier accompagne [le plan](2026-11-27-p05-langage-des-intentions.md). L'orchestrateur le tient (ADR-108 D4). Il garde trois choses : les questions que le rédacteur a tranchées en écrivant le plan, les questions posées au propriétaire, et le journal des tours de vérification. Le plan, lui, ne garde que les choix (D1 à D14). La source du plan est la [spec](../specs/2026-11-27-p05-langage-des-intentions-design.md), prête au tour 2. La base de tests est 2051, et le plan en attend 2121. Sa tâche à risque est la Task 3, la bascule.

## 1. Les arbitrages du rédacteur

Toutes ces questions sont de classe T. Le rédacteur les a tranchées et l'orchestrateur les confirme.

| # | Question | Choix |
|:---|:---|:---|
| D1, D2 | La forme du filet | 12 tests de base : un par ennemi et par type de combat (normal, élite, boss), chacun joué avec un critique à 0, puis à 100. S'y ajoutent 9 variantes sur l'Orc en élite, sauf les deux gels : l'Orc normal à 3 points, le boss à 6. La trace attendue est mesurée une seule fois, sur le code d'aujourd'hui |
| D3 | L'indice d'une intention dans un message de refus | Il compte depuis 0, comme le chemin `intents[0]` de l'éditeur |
| D4 | Les clés de racine d'une intention, et sa borne | Toute clé autre que `effects` est refusée. La borne s'écrit une seule fois : `EnemyIntent.maxEffects = 1` |
| D5 | `rollIntent` sur une liste vide | Il rend `copyWith(clearIntent: true)` |
| D6 | La légende du tutoriel | Deux fonctions pures : `IntentPips.visuals` et `TutorialEnemyIntentsWidget.attackRanges` |
| D7 | Les noms des fonctions de libellé | `label` et `title`, parce que `name` est déjà pris par `Enum` |
| D9 | La garde de cible des stratégies | Chaque stratégie vérifie sa cible par un `assert` |
| D10 | Une carte d'ennemi introuvable pendant la séquence | Rien ne s'anime et aucun bruitage ne joue, mais les délais restent |
| D11 | `onEnemyActions` | Un paramètre requis de `HerosDraftGame` |

## 2. Les questions du propriétaire

Aucune question P ni D n'est née en écrivant le plan.

## 3. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, vérificateur neuf, sur `15a29c2c`, la Task 3 rejouée dans un clone jetable (les Tasks 1 et 2 écrites avant elle : +2110 verts, le filet passe sans écart, deux retouches d'une ligne) | 1 | 0 | 6 | 5 | Les 12, par le rédacteur repris avec son contexte. Le bloquant : le filet lisait la longueur du cycle sur `EnemyData.intents`, dont le type change à la bascule, ce qui l'aurait forcé à être retouché ; il lit désormais une table littérale. Les mineurs : le compte des traces au Step 3, `'intents': ?intents`, deux recherches de la Task 5 qui trouvaient trop, `git status` pour les fichiers neufs, pas de worktree pour SDD. D10 (une carte introuvable) est confirmé sans effet sur le jeu, sauf un ennemi tué par le menu de debug pendant la phase, qui ne s'élance plus : outil de développement, classe T | — |
| 2 | différentiel, vérificateur neuf, sur `d3634cc5` — **prêt** | 0 | 0 | 0 | 0 | — : les 12 corrections tiennent (la table des cycles relue sur les quatre `enemy.json`, aucune autre API du filet ne change de type, la recherche de la Task 5 essayée dans un dépôt jetable), les totaux tâche par tâche 2072, 2096, 2110, 2121 | — |
