# Vérifications — plan de la partie 1 de la mise en scène (vague 3 bis, `0.6.3`)

> Fichier tenu par l'orchestrateur (orchestration §3.4). Le plan, [`2026-11-29-p05-mise-en-scene-partie-1.md`](2026-11-29-p05-mise-en-scene-partie-1.md), s'écrit depuis la [spec](../specs/2026-11-29-p05-mise-en-scene-design.md) §13, tâches 1.1 à 1.4. Base de tests : 2124. Tâches à risque : aucune dans cette partie. Autonomie `strict`.

## 1. Les arbitrages du rédacteur

Toutes de classe T, tranchées par l'arbre du §5, confirmées par l'orchestrateur le 29/11.

| N° | Question | Choix | Filtre |
|:---|:---|:---|:---|
| D1 | Le découpage de la tâche 1.1 | Coupée en deux : la main et le HUD (Task 1), puis le plateau, qui la lit (Task 2) | 8 |
| D2 | `scaleFactorFor` | Devient `handScaleFor`, fonction pure à laquelle `HerosDraftGame` délègue | 5 |
| D3 | L'hystérésis de la main dès la partie 1 | `pickHoveredCard` lit `currentPose` à la place de `hoverScale`, à comportement identique | 1 (§2.1), puis 5 |
| D4 | Le nom des mises en page | `EnemyStackLayout` et `HeroOrnamentLayout` : `EnemyCrest` est déjà un composant Flame | 5 |
| D5 | La place du « +N » des languettes du héros | Une pastille 38 × 22 centrée sur la colonne, à la quatrième place, comme la maquette sur laquelle B118 a été tranchée | 1, puis 8 |
| D6 | Le panneau des statuts cachés | Centré, selon le texte de la spec §5.7 (la maquette le décale de 2 px réf) | 8 |
| D7 | La garde du haut dans l'arc | `placeOnArc` reçoit `g` ; `k_v` se calcule en une passe, sans les silhouettes vides | 5 |
| D8 | Les textes d'intention | Une classe `IntentTexts` ; leurs tests passent dans `intent_texts_test` ; `intentsPanelMaxHeight` reste dans son fichier | 5 |
| D9 | Les options d'`export_jeu.py` | `--calques` prend plusieurs noms, vérifiés contre la liste des calques ; `--rogner` est le `--trim` d'Aseprite ; le PNG reste indexé (B95) | 8 |
| D10 | L'interface de `TierMarkCatalog` | `markFor` et `faults` seulement ; `imagesToPreload` ne change pas | 7 (§13) |
| D11 | Une clé de classe manquante | Une `FormatException` qui la nomme ; le constructeur garde `''` par défaut | 5 |
| D12 | L'ombre des sprites de combat | Un test prouve qu'elle n'est pas dans le PNG de la créature | 6 |

**Prémisses re-mesurées par le rédacteur** : les PNG exportés sont indexés (mode `P`), pas RGBA comme la spec §4.1 le dit — sans conséquence, le jeu les décode en RGBA ; la fixture des marques existe dès la Task 4, mais `HerosDraftGame` ne les lit qu'en 2.1 ; le filet `enemy_phase_characterization_test.dart` est retouché à la Task 3 (deux imports, deux noms qualifiés, `_measured` intact) ; `content_editor_screen_test.dart:951` casse à la Task 5, qui le corrige.

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé, contesté, tranché |
|:---|:---|---:|---:|---:|---:|:---|
