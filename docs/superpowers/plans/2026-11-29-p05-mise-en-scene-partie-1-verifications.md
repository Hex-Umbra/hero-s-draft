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
| D7 | La garde du haut dans l'arc | `placeOnArc` reçoit `g` ; `k_v` se calcule sans les silhouettes vides, en une passe sur l'arc, jusqu'à stabilité en côte à côte (F1, tranché par l'orchestrateur) | 5, puis 1 |
| D8 | Les textes d'intention | Une classe `IntentTexts` ; leurs tests passent dans `intent_texts_test` ; `intentsPanelMaxHeight` reste dans son fichier | 5 |
| D9 | Les options d'`export_jeu.py` | `--calques` prend plusieurs noms, vérifiés contre la liste des calques ; `--rogner` est le `--trim` d'Aseprite ; le PNG reste indexé (B95) | 8 |
| D10 | L'interface de `TierMarkCatalog` | `markFor` et `faults` seulement ; `imagesToPreload` ne change pas | 7 (§13) |
| D11 | Une clé de classe manquante | Une `FormatException` qui la nomme ; le constructeur garde `''` par défaut | 5 |
| D12 | L'ombre des sprites de combat | Un test prouve qu'elle n'est pas dans le PNG de la créature | 6 |

**Prémisses re-mesurées par le rédacteur** : les PNG exportés sont indexés (mode `P`), pas RGBA comme la spec §4.1 le dit — sans conséquence, le jeu les décode en RGBA ; la fixture des marques existe dès la Task 4, mais `HerosDraftGame` ne les lit qu'en 2.1 ; le filet `enemy_phase_characterization_test.dart` est retouché à la Task 3 (deux imports, deux noms qualifiés, `_measured` intact) ; `content_editor_screen_test.dart:951` casse à la Task 5, qui le corrige.

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé, contesté, tranché |
|:---|:---|---:|---:|---:|---:|:---|
| 1 | complet, un vérificateur neuf | 0 | 1 | 4 | 2 | `placeOnArc` compilé tel quel et rejoué juste sur tous les cas de la spec ; la main recalculée juste ; l'export Aseprite rend les tailles attendues ; les comptes justes ; D3 prouvé à comportement identique. **Tranchés par l'orchestrateur** : F1 — l'itération de `k_v` jusqu'à stabilité, la spec §5.3 étape 4 amendée (filtre 1, la garantie de §5.6) ; F4 — les constantes de netteté dans `board_unit.dart`, la spec §4.5 amendée (filtre 5, sans import de Flame). Correction : le rédacteur, repris avec son contexte |
| 2 | différentiel, un vérificateur neuf, sur `git diff 91faa27c 44110f32` | 0 | 0 | 1 | 4 | **Prêt.** Le bloc neuf de `placeOnArc` compilé et rejoué : le cas de F1 tient (`k` = 0,72764 en 7 passes, aucun haut de pastilles sous 56), tous les cas du tour 1 inchangés, une passe sur l'arc. Les sept corrections tiennent ; les amendements de la spec cohérents avec le cadrage (B104). Corrigés au passage, sans nouveau tour : la borne de 20 passes atteignable hors des cas mesurés, avec un résidu sous 0,01 px réf sous 450 de haut, dit dans D7 et la spec (mineur) ; le cas du test 16 décrit juste ; la ligne D7 de ce fichier ; §4.5 de la spec, « la seule source pour `BoardUnit` » ; `arcMaxHeightPasses` privé (rédaction) |

### Tour 1 — les constats

| N° | Tâche | Constat | Gravité | Classe |
|:---|:---|:---|:---|:---|
| F1 | 2 (D7, spec §5.3) | En côte à côte, `k_v` calculé une fois laisse le haut des pastilles au-dessus de la garde quand une entité hors du centre est la contrainte (rejeu : k = 0,7421, bords à 49,8 < 56) ; hors de portée en 0.6.3, atteignable aux tiers 4 et 5 | moyen | T |
| F2 | 4 | Les calques laissés ne sont donnés que pour le tier 1 | mineur | T |
| F3 | 3 | L'import `model_extensions.dart` d'`enemy_intents_panel.dart:4` perd son lecteur | mineur | T |
| F4 | 2 | `boardSnapTolerance` et `boardSnapEpsilon` dupliquent `GameConstants` contre la spec §4.5 | mineur | T |
| F5 | 2 | `pipGap`, `morePillRadius`, `medallionRadius` sans lecteur ni place dans la liste de la Task 6 | mineur | T |
| F6 | contraintes | `intent_texts.dart` importe `material.dart` : l'exception d'A16 n'est pas dite | rédaction | T |
| F7 | carte | Le test d'`EntityZone.contains` dans `sprite_metrics_test`, la spec l'attend dans `entity_hover_test` | rédaction | T |
