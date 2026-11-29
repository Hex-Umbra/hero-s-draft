# Vérifications — plan de la partie 2 de la mise en scène (vague 3 bis, `0.6.3`)

> Fichier tenu par l'orchestrateur (orchestration §3.4). Le plan, [`2026-11-29-p05-mise-en-scene-partie-2.md`](2026-11-29-p05-mise-en-scene-partie-2.md), s'écrit depuis la [spec](../specs/2026-11-29-p05-mise-en-scene-design.md) §13, tâches 2.1 à 2.9, sur le code que la [partie 1](2026-11-29-p05-mise-en-scene-partie-1.md) a laissé (`8ecd93df`). Base de tests : 2196 ; attendu 2155 depuis la correction du tour 1 (2154 au plan écrit ; la bascule retire 59 tests de la vague 2). Tâches à risque, écrites en entier : 2.1 (Tasks 2 à 5), 2.2 (Task 5), 2.3 (Task 6), 2.5 (Task 8). Autonomie `strict`.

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
| 1a | complet, sur pièces, un vérificateur neuf (sans rejeu) | 0 | 2 | 10 | 3 | Comptes justes à chaque palier ; B118 à B127 appliquées une à une ; les neuf points portés par la revue de la partie 1 ont leur tâche ; les couches tenues sauf P2-14 |

| 1b | rejeu des Tasks 1 à 5 dans un clone (`clone-p2`, branche `rejeu`, tête `0871d240`), un vérificateur neuf | 0 | 3 | 6 | 5 | Chaque tâche verte à son total (2197, 2199, 2202, 2206, 2138) après les écarts ; le test jetable de la Task 5 passe, et trois mutations prouvent qu'il garde la secousse (ADR-121), l'anneau de 4 px (A5) et la zone à l'échelle absolue ; couches tenues |

| 1c | rejeu des Tasks 6 à 8 sur le même clone (tête `7d162843`), un vérificateur neuf | 0 | 8 | 6 | 1 | Chaque tâche verte à son total (2153, 2154, 2152) après les écarts ; le jetable de la Task 6 passe, cinq mutations le rougissent ; celui de la Task 8 laisse survivre deux mutations (8.3, 8.5). **Tranchés par l'orchestrateur** : 7.1 (= P2-1) — le médaillon perd ses `HoverCallbacks`, l'arbitre du survol du jeu le désigne, seulement quand aucune carte de la main n'est désignée (filtre 5, la règle d'A27) ; 8.2 (= P2-14, remonté à moyen) — `CardTooltipAnchor` dans `hud_layout.dart`, pur (filtre 5) ; les autres selon la correction proposée. **Correction du tour 1** (1a, 1b, 1c) : le rédacteur, repris avec son contexte, appuyé sur les commits du clone. **Corrigés** : les 44 ; plan de 5366 à 5392 lignes, 71 blocs de code, tous dans les tâches à risque ; total final 2155 (Task 7 : +3 −1, le test de D25). **Contesté en partie, accepté** : P2-10 et le compte d'`enemy_sheet_view_test` (18 et 12 tests : le rapport JSON comptait `setUpAll` et `tearDownAll`), sans effet sur les totaux. **Décisions neuves, confirmées** : D25 (le médaillon ne reçoit le survol que de l'arbitre du jeu, `hoverAt`), D26 (`CardTooltipAnchor` dans `hud_layout.dart`). L'observation sur la `SafeArea` est vraie : `CombatHud` se pose entre le `GameWidget` et la `SafeArea`, sur le repère de Flame |
| 2 | différentiel, un vérificateur neuf, sur `git diff 201b8f8f 3a4879a4` ; D25, D26 et les corrections en prose rejoués dans des branches du clone | 0 | 2 | 3 | 1 | Le code des tâches à risque correspond ligne à ligne au code vert du clone ; E5 et 6.8 rejoués verts ; D25 réalisable (2155), D26 et la `SafeArea` réalisables (2153), les mutations 8.3 et 8.5 rougissent le jetable ; totaux justes. Moyens : le test 3 de D25 sans `cardAnimationSystem` ; `effectVisualsOrNull` lu par `effect_icon_table_test.dart:73`. Mineurs : le test de D25 ne garde pas le mécanisme (`isNot(isA<HoverCallbacks>())`) ; `pointerLeft` ne relâche pas le médaillon ; un grep de la Task 8 trop large. Rédaction : un doublon dans la boucle des lecteurs. La sonde M17 ne servait pas de témoin : une variante qui garde le défaut est écrite par le vérificateur. Correction : le rédacteur, repris |
| 3 | différentiel, un vérificateur neuf, sur `git diff 3a4879a4 7d3a3f02` ; le test 3 de D25 écrit dans une branche du clone (`v3-t7`) | 0 | 0 | 0 | 2 | **Prêt.** Le test de D25 passe (47) ; deux mutations le rougissent (les `HoverCallbacks` rendus au médaillon ; le relâchement retiré de `pointerLeft`) ; sans `cardAnimationSystem`, il rougit ; `flutter test` 2155. Task 10 : quatre lecteurs d'`effectVisualsOrNull`, tous retirés. Corrigés au passage par l'orchestrateur, sans nouveau tour : l'ordre de la phrase du test 3 (après `refreshMedallions()`) ; « deux attendus » et non trois en Task 10 |

### Tour 1c — les écarts du rejeu (Tasks 6 à 8)

| N° | Tâche | Constat | Gravité | Classe |
|:---|:---|:---|:---|:---|
| 6.3, 6.4 | 6 | Les tests 5 et 7 lèvent une exception : un héros, puis un ennemi, non chargés, lus par les réactions de coup et par `animateInspection` ; les charger à la main | moyen | T |
| 6.5 | 6 | `combat_tap_forwarding_test` « sous la reduction et dans la fiche… » rougit (`restPosition` à zéro) : `e.place(...)` | moyen | T |
| 6.8 | 6 | `HeroCard` garde `entityBaseScale => restScale` : sous la fiche, une secousse ramène le héros à ×1 | moyen | T |
| 7.1 | 7 | Le survol d'un médaillon couvert par la main ouvre son détail (= P2-1), prouvé par une sonde montée | moyen | T |
| 8.2 | 8 | `combat_tooltip_overlay.dart` importe `heros_draft_game.dart` (Flame) pour un `typedef` (= P2-14) | moyen | T |
| 8.3 | 8 | Le jetable ne garde pas le `ClipOval` du sceau : un point diagonal à ajouter | moyen | T |
| 8.5 | 8 | Le sceau inactif n'est gardé par aucun test : un pas `canEndTurn: false` | moyen | T |
| 6.1, 6.2, 6.6, 6.7, 8.1, 8.4 | 6, 8 | Trois `@override` en trop ; un import de `Vector2` ; la tolérance 1e-9 du jetable ; un grep sans `-w` ; `combat_tap_forwarding_test.dart:105` non listé ; un grep qui trouve un commentaire du tutoriel, et `game_constants.dart:50` | mineur | T |
| 6.9 | 6 | Deux doc-commentaires périmés | rédaction | T |

Une observation non prouvée, confiée au correcteur : `CombatHud` se pose dans la `SafeArea` mais se mesure sur la taille entière de l'écran.

### Tour 1b — les écarts du rejeu (Tasks 1 à 5)

| N° | Tâche | Constat | Gravité | Classe |
|:---|:---|:---|:---|:---|
| E5 | 3 | `FrostShell.shatter()` ajoute les éclats à lui-même puis se retire : aucun éclat ne se voit ; corrigé par `parent?.add(FrostShards(...))` | moyen | T |
| E9 | 5 | Les tolérances de 1e-9 ne tiennent pas, `Vector2` étant en Float32 : 1e-6 pour les échelles, 1e-3 pour les positions après un effet | moyen | T |
| E10 | 5 | `un prechargement qui echoue…` rouge : Flame laisse fuir l'erreur (`images.dart:197-201`) ; envelopper dans `runZonedGuarded` | moyen | T |
| E7 | 4 | Le getter `pipRects` d'`EnemyCrest` masque la fonction de même nom : import préfixé | mineur | T |
| E11 | 5 | Quatre imports deviennent inutilisés | mineur | T |
| E3 | 2 | `entity_validator_test.dart:1082-1095` (= P2-9) | mineur | T |
| E12 | 5 | `location_catalog_test` : trois tests à rebâtir sans les clés `window_n` | mineur | T |
| E13 | 5 | Les `subtitle` de `:233` et `:236` (= P2-10), `final one` inutilisé | mineur | T |
| E16 | 5 | Le jetable ne couvre pas l'agrandissement (`EnemyCard.snapScale`) ni le calage en y | mineur | T |
| E1, E2, E6, E14, E15 | 2 à 5 | `oldSpriteRect` (= P2-8) ; la sortie de l'export de l'arène ; `git grep --untracked` ; deux recherches trop larges ; les lignes de `hud_layout.dart` (= P2-12) | rédaction | T |

### Tour 1a — les constats (sur pièces)

| N° | Tâche | Constat | Gravité | Classe |
|:---|:---|:---|:---|:---|
| P2-1 | 7 | Le survol d'un médaillon couvert par la main remontée ouvre son détail sous une carte (Flame livre le survol à tous les composants sous le pointeur, `pointer_move_dispatcher.dart:22`) ; le plan ne règle que l'appui | moyen | T |
| P2-2 | 11 | Le grep du Step 1 ne peut rendre « rien » sans réécrire des passages historiques de `workflow_creature.md` et `tools/README.md` | moyen | T |
| P2-3 | 11 | Une citation de `CLAUDE.md` sans source ; « les cinq » fichiers au lieu de quatre | rédaction | T |
| P2-4 | 10 | `effectVisualsOrNull` reste sans lecteur après le retrait de `StatusEffectsPanel` | mineur | T |
| P2-5 | 10 | `tutorial_play_card_widget.dart:760`, « Hero card », hors des Files | mineur | T |
| P2-6 | 8 | Le grep `TurnControlPanel` trouve un commentaire du tutoriel que la Task 10 réécrit | mineur | T |
| P2-7 | 9 | Le grep `0\.68` trouve `level_up_curtain.dart:124` | mineur | T |
| P2-8 | 2 | `oldSpriteRect` ne part pas en Task 2 : c'est l'import de `creature_fit.dart` du test qui part | mineur | T |
| P2-9 | 2 | `entity_validator_test.dart:1082-1095` cassé par `shadowPath`, non listé | mineur | T |
| P2-10 | 5 | Trois attendus de `subtitle` non listés (`status_readout_test.dart:219`, `:233`, `:236`) ; 18 tests, pas 20 | mineur | T |
| P2-11 | 5 | `entity_hover_test.dart:27` ni gardé ni retiré | rédaction | T |
| P2-12 | 5, 6 | Numéros de ligne faux dans `hud_layout.dart` et `inspection_fit.dart` | mineur | T |
| P2-13 | 7 | La plage retirée de `signature_bar.dart` coupe `_medallionSize` et `_medallionGap`, que la tuile gardée lit : `:154-228` | mineur | T |
| P2-14 | 8 | `combat_tooltip_overlay.dart` importerait `heros_draft_game.dart` (Flame) pour un `typedef` | mineur | T |
| P2-15 | 5 | B124 appliquée mais jamais citée | rédaction | T |
