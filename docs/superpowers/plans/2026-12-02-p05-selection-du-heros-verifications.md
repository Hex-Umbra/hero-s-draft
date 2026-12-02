# P-05 vague 4 bis — la sélection du héros — vérifications du plan

Ce fichier accompagne [le plan](2026-12-02-p05-selection-du-heros.md). L'orchestrateur le tient. Il garde les arbitrages de l'orchestrateur et le journal des tours de vérification.

## 1. Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| PO1 | Le son du bouton d'entrée, que l'écran neuf perdait (tour 1, S1) | T | Il joue `GameMoment.uiTap` comme aujourd'hui | Un bouton muet ; un son neuf | reprise du comportement d'aujourd'hui, puis 7 |
| PO2 | La hauteur des cartes de passif au-delà d'une rangée (tour 1, S3 ; D7 du plan) | T | A3 de la spec tient : la hauteur de la plus haute, toutes rangées confondues | Une hauteur par rangée (rouvre A3) | 1 (la spec) |
| PO3 | La règle d'arrondi du portrait, recopiée de `BoardUnit.of` (tour 1, R4) | T | La partager par une fonction pure si le combat n'en change pas, sinon garder la copie et la porter à la file | — | 5, puis 8 |

## 2. Le journal des tours

Base de tests du plan : 2284 (re-mesurée par le rédacteur et dans le clone du vérificateur R). Tâches à risque : la colonne du deck (Task 7) et le retrait des deux écrans (Task 9).

| Tour | Mode | Vérificateurs | Constats (bloquant / moyen / mineur / rédaction) | Corrigé | Contesté et tranché |
|:---|:---|:---|:---|:---|:---|
| 1 | complet | deux, indépendants (S : tout sauf le rejeu ; R : les Tasks 7 et 9 rejouées dans un clone, avec l'algorithme de la Task 5 sur les cas de la spec) | S 0/3/5/5, R 0/0/3/1 ; dédoublonnés **0/3/7/6**. Les moyens : le bouton d'entrée muet, le test sur le web confié à aucune tâche, la hauteur des cartes de passif qui rouvrait A3. Au rejeu : les deux tâches à risque compilent, `dart analyze` propre, `flutter test` vert (2284 plus les ajouts du clone) ; l'écran tourne à 100 %, à 125 %, dans la fenêtre restaurée et en 4K ; la liste de retrait est exacte et `lib/tutorial` intact | par le rédacteur repris | PO1 à PO3 |
| 2 | différentiel | un, neuf ; la règle d'arrondi partagée et `EqualHeightGrid` rejoués dans un clone | **0/0/1/2**, « prêt » — `board_unit_test` vert sans retouche, 109 tests du plateau verts ; l'intrinsèque d'`EqualHeightGrid` exacte (cartes de même hauteur, aucun débordement, remesure au changement) ; les mineurs : la largeur reçue est `constraints.maxWidth` ; la rédaction : deux références, D8 alignée sur la contrainte | au passage, par l'orchestrateur | — |
