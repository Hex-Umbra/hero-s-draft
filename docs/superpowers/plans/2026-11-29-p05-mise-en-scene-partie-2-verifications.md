# Vérifications — plan de la partie 2 de la mise en scène (vague 3 bis, `0.6.3`)

> Fichier tenu par l'orchestrateur (orchestration §3.4). Le plan, [`2026-11-29-p05-mise-en-scene-partie-2.md`](2026-11-29-p05-mise-en-scene-partie-2.md), s'écrit depuis la [spec](../specs/2026-11-29-p05-mise-en-scene-design.md) §13, tâches 2.1 à 2.9, sur le code que la [partie 1](2026-11-29-p05-mise-en-scene-partie-1.md) a laissé (`8ecd93df`). Base de tests : 2196 ; attendu 2154 (la bascule retire 59 tests de la vague 2). Tâches à risque, écrites en entier : 2.1 (Tasks 2 à 5), 2.2 (Task 5), 2.3 (Task 6), 2.5 (Task 8). Autonomie `strict`.

## 1. Les arbitrages du rédacteur

D1 à D22, de classe T, tranchés par l'arbre du §5 et consignés au plan (« Décisions du plan »), confirmés par l'orchestrateur le 29/11. Deux questions signalées P par le rédacteur, **reclassées T par l'orchestrateur** (filtre 1), D23 et D24 :

| N° | Question | Choix | Pourquoi ce n'est pas P |
|:---|:---|:---|:---|
| D23 (P-a) | La phrase d'effet d'une charge du héros, que seule la languette déroulée montrait | Elle part avec le déroulé (spec §4.5) ; `hint` ne la reprend pas | B103 supprime le déroulé ; B113 fixe le contenu de la fiche du héros ; B34 ne donne une ligne de description qu'à la Faiblesse et au Vulnérable ; B106, le contenu de la fiche ne change pas |
| D24 (P-b) | Trois textes d'illustration du tutoriel que la spec §8 ne cite pas (« carte Héros », « le panneau réel, normalement en bas à droite ») | Réécrits en Task 10, dans le vocabulaire des textes de §8 validés en B123 | B123 veut des visuels de la scène neuve ; les laisser la contredirait. Visibles du joueur : le §0 du compte rendu les signale |

**Prémisses re-mesurées par le rédacteur** : les lignes de `heros_draft_game.dart` que la spec cite ont bougé avec la partie 1 ; `enemy_sheet_view_test` compte 14 tests, `heros_draft_game_targeting_test` 34 ; seul `game_data_loader_test.dart:325-334` part ; `TierMarkCatalog` reçoit `paths` pour le préchargement ; les constantes de `CombatSidePanels` partent avec le panneau ; `workflow_creature.md:353` et `workflow_fond.md`, hors de la liste de la tâche 2.8, sont repris en Task 11 ; le sceau garde son dessin et prend l'appui par un disque (`ClipOval`), sans `sealContains`.

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé, contesté, tranché |
|:---|:---|---:|---:|---:|---:|:---|
