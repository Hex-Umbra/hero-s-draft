# P-05 vague 3 bis — la mise en scène, partie 1 : les calculs et la donnée — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** poser, sans rien changer à ce que le joueur voit, tout ce que la bascule de la partie 2 lira : les calculs purs du plateau (métriques d'un sprite, masque et zone, échelle `s`, arc, profondeur, pile d'ornements, statuts montrés, facteur de la fiche, poses de la main, places du HUD), les textes d'intention et l'état des signatures déménagés dans la couche des calculs, les marques de tier exportées et chargées, le sprite de combat des héros et son ombre lus et gérés par l'éditeur — **le jeu reste celui de la première partie de la vague**.

**Architecture :** chaque calcul est une fonction pure sous `lib/game/systems/`, testée sans écran, sur le modèle de `hand_geometry.dart` (spec A1) ; aucun composant Flame, aucun widget ne la lit encore, hors deux rebranchements à comportement identique (`scaleFactorFor`, l'hystérésis de la main, D2 et D3). La donnée neuve a ses lecteurs dès cette partie : le chargeur et ses refus (`TierMarkCatalog`, la faute d'un tier sans marque, `combatSprite` et `combatShadow` obligatoires), l'éditeur (deux emplacements d'image). Rien n'est préchargé ni dessiné de neuf : `imagesToPreload` ne change pas (spec §2.1, §13).

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test` ; Aseprite 1.3.18.6 en ligne de commande et Python 3.14.3 (Pillow 13.0.0) pour l'export.

**Spec :** `docs/superpowers/specs/2026-11-29-p05-mise-en-scene-design.md` — §13, « Partie 1 », tâches 1.1 à 1.4, et ce qu'elles mettent en œuvre : décisions §1.1 et arbitrages A1, A2, A5, A7, A8, A9, A14 à A16, A21 à A23, A27, A30, A31 (§1.2) ; §4.1, §4.2, §4.4 ; §5.1 à §5.3, §5.5 à §5.7, §5.10, §5.11 ; §6.2 et §6.5 (leurs mesures) ; §7.2 (ses places) ; §9 ; §11 ; §12 ; « Pour le Review Focus du plan » ; et ses vérifications, `docs/superpowers/specs/2026-11-29-p05-mise-en-scene-design-verifications.md` §3 et §4.4. **Ne rouvrir aucun de ces arbitrages.**

Branche : `feat/v0.6.3-langage-des-intentions`, sans en créer, un commit par tâche. **Base de tests : 2124** (relevée par l'orchestrateur sur la branche). **Base de code : `82844357`**, la première partie de la vague ; `0ed68a34`, le commit où ce plan s'écrit, n'y ajoute que des documents (`git diff --stat 82844357 0ed68a34 -- lib test assets art_src tool pubspec.yaml` est vide, mesuré le 29/11). Toute référence `fichier:ligne` est lue le 29/11 sur `0ed68a34`. Total attendu à la fin : **2196**.

**Ordre d'exécution : 1 → 2 → 3 → 4 → 5 → 6.** La Task 2 lit `handScaleFor`, `hudUnitFor` et `boardTopGuard` de la Task 1 ; la Task 5 lit les options d'export de la Task 4 ; la Task 3 est indépendante des autres.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| `flutter test` | 2140 | 2186 | 2186 | 2191 | 2196 | 2196 |
| Tâche de la spec (§13) | 1.1 | 1.1 | 1.2 | 1.3 | 1.4 | — |

---

## Contraintes globales

Recopiées du fichier d'orchestration (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md` §3.5) ; elles valent pour chaque tâche :

- `dart analyze` rend `No issues found!` et `flutter test` est entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, ne rien commiter sur `main`, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- **Jamais `dart format`** ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (**`git add` par chemin, jamais `git add -A`**), les restaurer par `git restore` s'ils apparaissent modifiés. Ne jamais indexer `docs/.obsidian/workspace.json`.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit. **Aucune n'est prévue dans cette partie** : `git diff 82844357 -- lib/l10n` reste vide.
- Après une suppression ou un déplacement sous `assets/` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge — `flutter test` ne purge jamais ce dossier. Cette partie n'en supprime ni n'en déplace aucun ; elle en ajoute (Tasks 4 et 5).
- Tout texte joueur d'un JSON porte `_fr` et `_en` (aucun n'est ajouté) ; un id est le nom de son fichier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart` (un seul : `assets/data/tier_marks/`, Task 4).
- Les trois couches de `CLAUDE.md` ne se mélangent pas : les calculs neufs n'importent ni Flame ni widget ; Flame et Flutter les liront en partie 2. **Une exception nommée, celle d'A16** : `lib/game/systems/intent_texts.dart` (Task 3) importe `package:flutter/material.dart` pour `IconData`, `Icons` et `Color`, comme `status_readout.dart:1` aujourd'hui, sans aucun arbre de widgets. **Pas de code sans lecteur, hors l'intervalle borné de la spec §13** : les symboles publics des Tasks 1 et 2 n'ont que leurs tests pour lecteurs jusqu'à la partie 2, et la Task 6 les liste pour la boucle de sa vérification finale. Pas de code mort, pas de bloc commenté.
- **Aucun test d'écran neuf** (ADR-113, D77) : aucun `testWidgets(` ajouté ; les calculs, les données, les contrôleurs. Un test d'écran existant peut être retouché (Task 5, un ensemencement).
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/` : ils appartiennent à `patch-notes-writer`.
- **Le jeu reste identique** (spec §2.1, §13) : aucun asset neuf à l'écran, aucune clé ARB neuve, aucun préchargement neuf, aucune règle de combat touchée (`git diff 82844357 -- lib/game/controllers lib/game/services` reste vide). La partie 1 **ne retire rien** de ce que la partie 2 retirera : `board_scale.dart`, `enemy_row.dart`, la table des cadres, `EnemyIntentsPanel`, `signatureBandPlacement` restent, avec leurs tests.

## Review Focus

Les cinq modes d'échec de la partie 1 qu'aucun test du dépôt ne garde encore ; chacun a son test dans la tâche nommée. Les autres trous remontés par la vérification de la spec qui touchent la partie 1 sont confiés un à un à leur tâche, ligne « Trous confiés » ; ceux de la partie 2 ne sont pas écrits ici (la réponse au rédacteur les liste).

1. **La main qui retombe sous un pointeur que l'arbitre désigne** (§5.11, B119, V3-1, V4-1) : la zone qui retient la main doit contenir tout point où `pickHoveredCard` désigne une carte, pour chaque carte survolée possible et sans carte survolée, sur une, cinq et dix cartes ; (1218, 1065) dans une main de cinq, la quatrième survolée, désigne la cinquième et retient la main ; (900, 1075) ne remonte ni ne retient une main d'une carte, survolée ou non. → **Task 1**, `hand_geometry_test.dart`.
2. **L'arrondi d'A23 de part et d'autre de sa limite** : 1920 × 1009 doit rester ×1 net (B86) et 1920 × 985 se lisser parce que ×1 n'y tient pas ; la limite tombe entre 997 et 998 ; et `u = h/1080` s'écarte de `s` quand `s` s'arrondit (0,934 contre 1 en 1009). → **Task 2**, `board_unit_test.dart` ; **Task 1**, `hud_layout_test.dart` pour `u`.
3. **Les champs obligatoires du héros qui cassent tout ce qui construit une classe** : `required` au constructeur casserait 64 constructions de `HeroData` dans `test/` (mesuré le 29/11) ; obligatoires au chargement, ils font échouer les JSON de classe écrits par les tests (`fixtures.dart:74`, `:85`, `hero_data_identity_test.dart:5-15`, `might_target_test.dart:40-46`, `stat_rule_test.dart:139-145`) — `stat_rule_test.dart:165-172` resterait vert pour une mauvaise raison — et les ensemencements de l'éditeur en modification (`entity_validator_test.dart:690`, `:1098`, `content_editor_screen_test.dart:951`). → **Task 5** : un défaut au constructeur, l'obligation au chargement, et `un champ de combat absent fait echouer la lecture, nomme`.
4. **La faute d'un tier sans marque, à côté de celle des cadres** : un registre de test sans marques, un fichier de marque mal nommé, et les marques livrées à leurs tailles — la fixture des marques existe dès cette partie. → **Task 4**, `tier_marks_test.dart` et `tier_mark_fixture.dart`.
5. **Les tests existants que la partie 1 casse**, chacun réécrit dans la tâche qui le casse, assertions inchangées sauf mention : l'hystérésis de `hand_geometry_test.dart:72-86` (Task 1) ; `enemy_intent_test.dart:13`, `:15`, `:371-376` et `enemy_phase_characterization_test.dart:17`, `:19`, `:69-70`, le filet, dont `_measured` ne bouge pas (Task 3) ; `real_bundle_load_test.dart:83-99` étendu (Tasks 4 et 5) ; `entity_draft_test.dart:80-109`, `referential_integrity_test.dart:546-569`, `asset_path_convention_test.dart:38-47` (Task 5).

## Décisions du plan

Classe T, tranchées par l'arbre du §5 du fichier d'orchestration ; la D5 et la D6 se voient, et suivent la maquette que le propriétaire a tranchée.

- **D1 — La tâche 1.1 de la spec en deux** (*filtre 8* ; le skill : une tâche, un cycle de test qu'un relecteur peut refuser seul). Task 1 : la main et le HUD ; Task 2 : le plateau, qui lit la Task 1. Les tâches 1.2, 1.3, 1.4 deviennent les Tasks 3, 4, 5.
- **D2 — `handScaleFor(height)` porte la règle de `scaleFactorFor`** (*filtre 5*). `BoardUnit.of` (la hauteur de la main au repos) et `hudUnitFor` (`u`, A15) la lisent ; une couche pure ne peut lire `HerosDraftGame` (Flame). Elle vit dans `hand_geometry.dart` ; `HerosDraftGame.scaleFactorFor` (`heros_draft_game.dart:89`) la délègue, sans changer de valeur.
- **D3 — L'hystérésis de `pickHoveredCard` reçoit la pose de la carte courante** (*filtre 1* : §2.1, le jeu ne change pas ; *puis 5*). Le paramètre `hoverScale` devient `HandCardPose? currentPose` : `refreshHover` (`heros_draft_game.dart:357-381`) y passe la pose d'aujourd'hui agrandie à `max(scale, cardHoverScale)`, exactement ce que `hand_geometry.dart:88-95` calcule ; la partie 2 y passera la pose survolée (§5.11). Une seule règle, deux appelants, aucun mode.
- **D4 — Les mises en page des ornements s'appellent `EnemyStackLayout` et `HeroOrnamentLayout`** (*filtre 5*) : `EnemyCrest` est le nom du composant Flame de la spec §3. Elles rendent des rectangles en px réf, absolus, à partir de `crown`, `feet` et de la silhouette au repos, que la partie 2 portera à l'écran.
- **D5 — Le « +N » des languettes du héros** (*filtre 1* : B118, « la règle des ennemis », tranchée sur la maquette P1 qui pose « la pastille sous la troisième languette, centrée sur la colonne », `docs/presentations/2026-11-29_vague_3bis_questions_p/index.html:175` ; *puis 8*) : la pastille des ennemis, 38 × 22, centrée sur la colonne, son haut à la quatrième place (`crown.y + 70 + 3·52`, 6 sous la troisième languette, l'écart de deux languettes).
- **D6 — Le panneau des statuts cachés est centré sur les pieds** (*filtre 8*) : le texte de §5.7 (« les m icônes centrées dessus ») ; la maquette le décale de 2 px réf (`maquette_statuts.py:83`, de `cx − w/2 − 6` à `cx + w/2 + 10`).
- **D7 — `placeOnArc` reçoit la garde `g`** (*filtre 5*) : l'étape 4 de §5.3 la lit, la signature de la spec ne la nomme pas. L'algorithme est **imposé ligne à ligne** par §5.3 (quatre étapes numérotées, la règle de `maquette_placement.py:45-78`) : il est écrit en entier à la Task 2, seul bloc de code de ce plan. Une silhouette de hauteur nulle n'entre pas dans `k_v`. **En côte à côte, `k_v` se relit jusqu'à stabilité** (tranché par l'orchestrateur à la vérification du plan, *filtre 1* : seule l'itération tient la garantie de §5.6 ; spec §5.3, étape 4, amendée) : les places recalculées avec un `k` plus petit se rapprochent du centre, donc montent, et une entité hors du centre peut alors passer au-dessus de la garde — deux entités (136, 136, 450, 155) de chaque côté d'une entité (77, 77, 290, 147), une passe : `k` 0,7421, haut des pastilles à 49,8 < 56. On répète `k = min(k, k_v(places(k)))` tant que `k` baisse de plus de `1e-9`, **20 passes au plus** (`_arcMaxHeightPasses`, privée : seul `placeOnArc` la lit) ; la suite décroît et converge, en 7 passes sur ce cas (`k` 0,7276) et 5 quand les quatre de 450 passent à 780 (`k` 0,4132). **La borne peut être atteinte hors des cas mesurés** (balayage aléatoire du vérificateur : 0,4 à 1,2 % des cas en côte à côte, jusqu'à 158 passes sans borne) : le résidu, le haut des pastilles au-dessus de la garde, reste sous 0,01 px réf tant que les hauteurs restent sous 450, invisible ; au-delà (600), il atteint 1,5 px réf dans 2 cas sur 100 000. En mode arc, les places ne dépendent pas de `k` : une passe.
- **D8 — Les trois textes d'intention deviennent `IntentTexts`** (*filtre 5*), une classe statique de `intent_texts.dart`, à côté d'`IntentPip` et d'`IntentPips` ; leurs tests passent dans `intent_texts_test.dart`, et le groupe `intentsPanelMaxHeight` reste dans `enemy_intents_panel_texts_test.dart`, qui part avec le panneau (2.5).
- **D9 — L'export** (*filtre 8*) : `--calques` prend un ou plusieurs noms (`nargs="+"`), vérifiés contre la liste de tous les calques (`--all-layers --list-layers`) — un nom inconnu refuse l'export, rien n'est écrit —, et passe chacun à Aseprite par `--layer` (qui exporte un calque masqué : essayé le 29/11 sur une copie de `tier_1.aseprite` au calque « Gemmes » masqué) ; `--rogner` est `--trim` d'Aseprite, avant le contrôle de `--taille`. L'image reste un PNG indexé (mode `P`), comme les cadres livrés : B95 ne convertit aucune couleur, et le jeu la décode en RGBA.
- **D10 — `TierMarkCatalog` n'expose que `markFor` et `faults`** (*filtre 7*, spec §13 : la partie 1 n'ajoute que ce qu'un lecteur attend) ; la faute d'un ennemi sans marque est `tierMarkFaults`, sur le modèle de `tierFrameFaults` (`game_data_service.dart:242-255`). `imagesToPreload` ne lit pas les marques en partie 1.
- **D11 — `HeroData` refuse par une `FormatException` qui nomme la clé** (*filtre 5*) : `combatSprite` ou `combatShadow` absent ou non chaîne ; deux chemins d'image égaux (A30). Le constructeur garde `''` par défaut (le Review Focus de la spec).
- **D12 — Le test des sprites de combat livrés prouve que l'ombre n'est pas dans la créature** (*filtre 6*) : les rangées `H − 12` à `H − 1` du PNG de la créature sont transparentes et celles de l'ombre non (mesuré : ombre sur `H − 17` à `H − 9`, créature au plus `H − 13`).
- **D13 — La tolérance et l'erreur de l'arrondi vivent dans `board_unit.dart`** (tranché par l'orchestrateur à la vérification du plan, *filtre 5* : `game_constants.dart:1` importe Flame, qu'un calcul pur ne doit pas tirer ; spec §4.5 amendée). `boardSnapTolerance` et `boardSnapEpsilon` en sont la seule source pour `BoardUnit` ; `enemyFrameSnapTolerance` et `enemyFrameSnapEpsilon` (`game_constants.dart:102-103`) restent à `boardScaleFor` jusqu'à leur retrait en partie 2, avec lui.

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 29/11 sur `0ed68a34` :

- **Juste** : 64 constructions de `HeroData` et 32 d'`EnemyData` dans `test/` ; les tailles des cinq marques rognées, 12 × 12, 28 × 12, 32 × 16, 38 × 17, 44 × 18 (export essayé dans le dossier de travail, rien d'écrit sous `assets/`) ; les sprites des héros, 238 × 346, 229 × 346, 233 × 346, alpha 0 ou 255, créature de `y` 4 à `H − 13`, ombre de `H − 17` à `H − 9` ; les nombres de la main (haut de la pose survolée 752,3, de la pose remontée 835,6, bas 1068,4 ; pose survolée de x 860,2 à 1059,8 ; repos de x 918,4 à 1001,6) ; les places de l'arc (§5.3) et de la fiche (§5.10) ; la boucle des clés ARB, qui écrit ses neuf clés.
- **Faux, sans conséquence** : « un sprite est deux PNG RGBA » (§4.1) — Aseprite écrit un `.aseprite` indexé en PNG indexé (mode `P`, transparence comprise), comme `assets/data/frames/tier_1.png` aujourd'hui (D9).
- **À savoir** : le filet de la vague 3, `enemy_phase_characterization_test.dart`, que son plan déclarait figé, est retouché à la Task 3 — deux imports et deux noms qualifiés, rien de ses traces. La limite d'A23 en 1920 × H à dpr 1 tombe entre 997 (lissé, 0,923) et 998 (×1). La seule constante de la main qui change d'unité est la réserve des côtés : `2 × 409·u` remplace `W − 2 × 286` pour les poses neuves seulement.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `lib/game/systems/hand_geometry.dart` | 1 | `handScaleFor`, les poses remontée, au repos et survolée, la zone qui retient la main, la ligne d'annulation ; l'hystérésis sur `currentPose` (D3) |
| `lib/game/heros_draft_game.dart` | 1 | `:89` délègue à `handScaleFor` ; `:357-381` passe `currentPose` — comportement identique |
| `lib/game/systems/hud_layout.dart` *(neuf)* | 1 | `HudLayout`, `hudUnitFor`, `handHalfWidth`, `boardTopClearance`, `boardTopGuard` |
| `test/unit/hand_geometry_test.dart`, `test/unit/hud_layout_test.dart` *(neuf)* | 1 | +11, +5 |
| `lib/game/systems/sprite_metrics.dart` *(neuf)* | 2 | `SpriteMask`, `SpriteMetrics`, `EntityZone` |
| `lib/game/systems/board_unit.dart` *(neuf)* | 2 | `BoardUnit` |
| `lib/game/systems/arc_layout.dart` *(neuf)* | 2 | `ArcEntity`, `ArcMode`, `ArcPlacement`, `placeOnArc`, `arcBandHalfWidth`, `depthRanks` |
| `lib/game/systems/ornament_layout.dart` *(neuf)* | 2 | `EnemyStackLayout`, `HeroOrnamentLayout`, `statusIcons` |
| `lib/game/systems/inspection_fit.dart` *(neuf)* | 2 | `inspectionFactor` |
| `test/unit/{sprite_metrics,board_unit,arc_layout,ornament_layout,inspection_fit}_test.dart` *(neufs)* | 2 | +7, +10, +16, +8, +5. Le test d'`EntityZone.contains`, que la spec §12 range dans `entity_hover_test.dart`, est dans `sprite_metrics_test` : le test va avec son calcul ; `entity_hover_test` le reprendra en partie 2 avec `pickHoveredEntity` |
| `lib/ui/widgets/hud/intent_pips.dart` → `lib/game/systems/intent_texts.dart` | 3 | `IntentPip`, `IntentPips`, `IntentTexts` (`git mv`) |
| `lib/ui/widgets/hud/intent_pip_chip.dart` *(neuf)*, `lib/game/systems/signature_state.dart` *(neuf)* | 3 | `IntentPipChip` ; `SignatureTileState`, `signatureTileStateOf` |
| `lib/ui/widgets/hud/{enemy_intents_panel,enemy_sheet_panel,enemy_sheet_view,signature_bar}.dart`, `lib/tutorial/widgets/tutorial_enemy_intents_widget.dart` | 3 | Imports et noms rebranchés |
| `test/unit/intent_texts_test.dart`, `test/unit/signature_state_test.dart` *(neufs, déménagés)* ; `enemy_intents_panel_texts_test.dart`, `test/widget/signature_bar_test.dart`, `intent_pips_test.dart`, `enemy_intent_test.dart`, `enemy_phase_characterization_test.dart` | 3 | Tests déménagés, imports rebranchés — compte inchangé |
| `art_src/tools/export_jeu.py` | 4 | `--calques`, `--rogner` (A21) |
| `assets/data/tier_marks/tier_{1..5}.png` *(neufs)*, `pubspec.yaml` (`assets:`) | 4 | Les marques ; la ligne `- assets/data/tier_marks/` |
| `lib/models/data/tier_mark_data.dart` *(neuf)* ; `lib/models/data/game_data_registry.dart` ; `lib/services/game_data_service.dart` | 4 | `TierMarkCatalog` ; `tierMarks` ; le chargement et `tierMarkFaults` |
| `test/unit/tier_mark_fixture.dart`, `test/unit/tier_marks_test.dart` *(neufs)* ; `real_bundle_load_test.dart` | 4 | +5 |
| `lib/models/data/hero_data.dart` ; `assets/data/classes/{paladin,mage,berserker}/class.json` ; `.../combat.png`, `.../combat_shadow.png` *(six neufs)* ; `lib/services/content_editor/entity_descriptor.dart` | 5 | `combatSprite`, `combatShadow`, A30 ; les deux emplacements de l'éditeur |
| `hero_data_identity_test.dart`, `content_editor/entity_validator_test.dart`, `referential_integrity_test.dart` ; retouchés : `content_editor/fixtures.dart`, `content_editor/entity_descriptor_test.dart`, `content_editor/entity_draft_test.dart`, `might_target_test.dart`, `stat_rule_test.dart`, `asset_path_convention_test.dart`, `real_bundle_load_test.dart`, `test/widget/content_editor_screen_test.dart` | 5 | +3, +1, +1 |

---

### Task 1: La main et le HUD, en calculs purs

**Files :**
- Modify : `lib/game/systems/hand_geometry.dart` (ajouts ; `pickHoveredCard`, `:56-96`) ; `lib/game/heros_draft_game.dart:89`, `:357-381`
- Create : `lib/game/systems/hud_layout.dart` ; `test/unit/hud_layout_test.dart`
- Modify (test) : `test/unit/hand_geometry_test.dart` (le helper `pick`, `:72-86` ; onze tests ajoutés)

**Interfaces :**
- Produces — `hand_geometry.dart` (aucun import neuf) :
  - `double handScaleFor(double logicalHeight)` — `(logicalHeight / 800).clamp(0.85, 2.5)`, la règle de `heros_draft_game.dart:89`, que `HerosDraftGame.scaleFactorFor` délègue (D2).
  - Constantes : `raisedHandCenterLift = 0.1185` (part de H, A14), `restingHandScale = 0.5`, `handCancelShare = 0.7915`.
  - `List<HandCardPose> raisedHandPoses({required int count, required double screenWidth, required double screenHeight, required double cardWidth, required double fanHalfWidth})` — cercle de rayon `1.5·H`, centré en `(W/2, H + 1.5·H − 0.1185·H)` ; écart `handAngleStep(count:, availableWidth: 2·fanHalfWidth, cardWidth:, radius: 1.5·H)` ; carte `i` à l'angle `(i − (count − 1)/2)·écart`, en `x = cx + R·sin a`, `y = cy − R·cos a` ; `scale` 1. `cardWidth` est la largeur d'une carte en main, `140 × handScale × 0,88` ; `fanHalfWidth` vaut `handHalfWidth·u` (§5.11).
  - `List<HandCardPose> restingHandPoses({mêmes paramètres})` — les mêmes angles, cercle de rayon `0.75·H` centré en `(W/2, 1.75·H)`, `scale` 0,5 : la carte du milieu centrée sur le bord bas (§5.11).
  - `HandCardPose hoveredHandPose(HandCardPose raised, {required double lift, required double scale})` — `(raised.x, raised.y − lift)`, angle 0, `scale` donné ; la partie 2 passe `lift: 60·u`, `scale: GameConstants.cardHoverScale` (1,2).
  - `bool handRaises({required List<HandCardPose> resting, required double width, required double height, required double pointerX, required double pointerY})` — le point est dans une pose au repos.
  - `bool handRetains({required List<HandCardPose> raised, required List<HandCardPose> resting, HandCardPose? hovered, required double width, required double height, required double pointerX, required double pointerY})` — le point est dans une pose remontée, dans `hovered`, ou dans une pose au repos (B119) ; `width` et `height` sont ceux de la carte à `scale` 1.
  - `double handCancelY(double screenHeight)` — `0.7915 × screenHeight` (A14).
  - `int? pickHoveredCard({required List<HandCardPose> cards, required double pointerX, required double pointerY, required double width, required double height, int? current, HandCardPose? currentPose})` — la première boucle ne change pas ; l'hystérésis garde `current` si `cards[current]` est survolable et que `currentPose` contient le point ; `currentPose` nul : pas d'hystérésis (D3). Le doc-commentaire dit ce qu'est `currentPose` : la pose où se dessine la carte courante survolée.
- Produces — `HerosDraftGame` : `scaleFactorFor(height) => handScaleFor(height)` ; `refreshHover` passe `currentPose:` la pose de la carte courante dans `drawn`, à l'échelle `max(pose.scale, GameConstants.cardHoverScale)` — la valeur d'aujourd'hui, `hand_geometry.dart:90`.
- Produces — `hud_layout.dart` (importe `dart:ui` et `hand_geometry.dart`), en px réf × `u` :
  - `double hudUnitFor(double logicalHeight) => handScaleFor(logicalHeight) / handScaleFor(1080)` (A15).
  - `const double boardTopClearance = 56` (B93, A15) ; `double boardTopGuard({required double hudUnit, required double boardUnit}) => boardTopClearance * hudUnit / boardUnit` — `g`, en px réf de plateau.
  - Constantes de §7.2 : `hudOrbOffsetX = 495`, `hudOrbRadius = 70`, `hudSealRadius = 60`, `hudBaselineAboveBottom = 80`, `hudTurnCounterAboveBottom = 165`, `hudPileInset = 70`, `hudPileSize = Size(39, 54)`, `hudTopIconY = 28`, `hudTopIconRight = 48`, `hudTopIconPitch = 56`, `hudActLevelAnchor = Offset(20, 22)` ; `const double handHalfWidth = hudOrbOffsetX - hudOrbRadius - 16` (409).
  - `class HudLayout { final double u; final Offset orbCenter; final double orbRadius; final Offset sealCenter; final double sealRadius; final Offset turnCounterCenter; final Offset drawPileCenter; final Offset discardPileCenter; final Size pileSize; final List<Offset> topIconCenters; final Offset actLevelAnchor; factory HudLayout.of(Size screen); }` — orbe `(W/2 − 495u, H − 80u)`, rayon `70u` ; sceau `(W/2 + 495u, H − 80u)`, rayon `60u` ; compteur `(W/2 + 495u, H − 165u)` ; piles `(70u, H − 70u)` et `(W − 70u, H − 70u)`, `39u × 54u` ; icônes du haut `(W − 48u − 56u·k, 28u)`, k = 0, 1, 2 — pause, deck, son (`maquette_interfaces.py:142-146`) ; l'acte en `(20u, 22u)`.
- Rien de `lib/` ne lit encore les poses, la zone, `handCancelY`, `hudUnitFor`, `boardTopGuard`, `HudLayout` ni `handHalfWidth` : leurs lecteurs sont les tâches 2.1 à 2.6.

**Trous confiés à cette tâche :** Review Focus 1 et 5 (l'hystérésis) ; `u = h/1080` de 680 à 2000 (A15, V2) ; le haut de la carte survolée et la bande du bas (vérifications §4.4) ; une main de dix cartes bornée par `409·u`.

- [ ] **Step 1 : adapter le helper existant.** Dans `hand_geometry_test.dart`, `pick` (`:72-86`) passe `currentPose:` la pose `cards[current]` à `scale: max(scale, 1.2)`, nulle si `current` est nul ou hors de la liste, au lieu de `hoverScale: 1.2`. **Aucune assertion des sept tests de `pickHoveredCard` ne change.**
- [ ] **Step 2 : écrire les tests rouges.** Valeurs en 1920 × 1080 : `handScale` 1,35, carte 166,32 × 232,848 (`cardWidth = 140 × 1,35 × 0,88`), `fanHalfWidth` 409. Dans `hand_geometry_test.dart`, groupe `les poses de la main` (11) :
  1. `handScaleFor : h / 800 borne a 0,85 et 2,5` — 1080 → 1,35 ; 600 → 0,85 ; 2400 → 2,5.
  2. `la main remontee : la carte du milieu a 0,8815 H, rayon 1,5 H` — cinq cartes : écart 0,08, milieu (960, 952,02) à `1e-2`, la première (701,90 ; 972,71) d'angle −0,16, `scale` 1.
  3. `la main au repos : le meme eventail reduit de moitie sur le bord bas` — cinq cartes : milieu (960, 1080), la première (830,95 ; 1090,35), mêmes angles qu'au test 2, `scale` 0,5 ; la carte au repos dépasse du bord de 58,2 (`232,848 × 0,5 / 2`).
  4. `la pose survolee : x1,2, 60 u plus haut, droite` — `hoveredHandPose(milieu d'une carte, lift: 60, scale: 1.2)` : (960 ; 892,02), angle 0 ; haut 752,31, bas 1031,73, x de 860,21 à 1059,79.
  5. `l arbitre lit les poses au repos, puis les poses remontees` — une carte : (960, 1075) → `0` sur les poses au repos, `null` sur les remontées ; (960, 900) → `null` puis `0`.
  6. `le haut visible de la carte survolee garde le survol et la main` — une carte, `current: 0`, `currentPose` sa pose survolée : (960, 760) et (960, 834) → `0`, et `handRetains` vrai ; sans `currentPose`, `null`.
  7. `tout point designe ou qui remonte la main la retient, une cinq et dix cartes` — pour `count` ∈ {1, 5, 10} et chaque `hovered` ∈ {nul, 0 … count − 1}, sur la grille x = 0 à 1920 et y = 600 à 1080 au pas de 4 : si `pickHoveredCard(cards: remontées, current: hovered, currentPose: sa pose survolée)` n'est pas nul, ou si `handRaises`, alors `handRetains(hovered: sa pose survolée)` est vrai ; les points fautifs sont collectés, `expect(fautifs, isEmpty)`.
  8. `cinq cartes, la quatrieme survolee : (1218, 1065) designe la cinquieme et retient` — `pickHoveredCard(current: 3, currentPose: pose survolée de la 4e)` → `4` (la pose remontée de la cinquième, (1218,1 ; 972,7), angle 0,16) ; `handRetains` vrai.
  9. `une carte : (900, 1075) ne remonte ni ne retient, survolee ou non` — `handRaises` faux, `handRetains` faux avec et sans `hovered`, `pickHoveredCard` nul avec et sans `current: 0` ; contre-épreuves : (890, 1050) retient (pose remontée) ; (870, 1000) retient la carte survolée et pas sans survol.
  10. `dix cartes : l eventail borne par handHalfWidth` — écart 0,045 (> 0,04, la règle d'origine) ; `first.x − 83,16` ≈ 960 − 409 et `last.x + 83,16` ≈ 960 + 409, à `1e-6`.
  11. `la zone d annulation a 0,7915 H` — `handCancelY(1080)` → 854,82.

  `test/unit/hud_layout_test.dart` (5) :
  1. `u vaut h / 1080 de 680 a 2000, plafonne au-dela` — 680, 1009, 1080, 1440, 2000 → `h / 1080` à `1e-9` ; 2100 → `2,5 / 1,35`.
  2. `l orbe et le sceau sont symetriques par rapport au centre` — `HudLayout.of(Size(1920, 1080))` : orbe (465, 1000) rayon 70, sceau (1455, 1000) rayon 60 ; sur 1264 × 681, `orbCenter.dx + sealCenter.dx == 1264` et leurs `dy` égaux.
  3. `handHalfWidth vaut 409 : l orbe, son rayon et 16 de marge` — `handHalfWidth == 495 − 70 − 16`.
  4. `la garde du haut g = 56 u / s` — `boardTopGuard(hudUnit: 1, boardUnit: 1)` → 56 ; `(hudUnit: hudUnitFor(1009), boardUnit: 1)` → 52,32 à `1e-2`.
  5. `les piles, le compteur, les icones et l acte, en 1080p puis x u` — 1080p : compteur (1455, 915), piles (70, 1010) et (1850, 1010), 39 × 54, icônes (1872, 28), (1816, 28), (1760, 28), acte (20, 22) ; 1264 × 681 : chacune de ces mesures × `hudUnitFor(681)` depuis son ancre.
- [ ] **Step 3 : faire rougir.** `flutter test test/unit/hand_geometry_test.dart test/unit/hud_layout_test.dart` → échec de compilation (symboles absents).
- [ ] **Step 4 : implémenter** les signatures ci-dessus, puis les deux retouches de `heros_draft_game.dart`. La zone de `handRetains` et `handRaises` lit le `_contains` privé de `hand_geometry.dart`, chaque pose à son `scale`.
- [ ] **Step 5 : vérifier.** `flutter test test/unit/hand_geometry_test.dart test/unit/hud_layout_test.dart test/unit/heros_draft_game_targeting_test.dart test/unit/flame_image_prefix_test.dart` → vert ; `git diff -U0 82844357 -- lib/game/heros_draft_game.dart | grep '^@@'` → au plus trois blocs : un import `dart:math` en tête s'il le faut, `:89`, `:357-381` ; `dart analyze` → `No issues found!` ; `flutter test` → **2140** (2124 + 16).
- [ ] **Step 6 : commit.** `git add lib/game/systems/hand_geometry.dart lib/game/systems/hud_layout.dart lib/game/heros_draft_game.dart test/unit/hand_geometry_test.dart test/unit/hud_layout_test.dart` ; `feat(bestiaire): la main au repos et le HUD en calculs purs`.

### Task 2: Le plateau, en calculs purs

**Files :**
- Create : `lib/game/systems/sprite_metrics.dart`, `board_unit.dart`, `arc_layout.dart`, `ornament_layout.dart`, `inspection_fit.dart` ; leurs cinq tests sous `test/unit/`

**Interfaces :**
- Consumes (Task 1) : `handScaleFor(double)`, `hudUnitFor(double)`, `boardTopGuard({hudUnit, boardUnit})` ; `StatusReadout` et `StatusSide` (`status_readout.dart:13`, `:22`, `:63`), inchangés.
- Produces — `sprite_metrics.dart` (importe `dart:typed_data`, `dart:ui`), en pixels d'art :
  - `const int spriteGroundMargin = 12` (B94) ; `const int hitMaskRadius = 4` (A5).
  - `class SpriteMask { final int width; final int height; factory SpriteMask.fromRgba(Uint8List rgba, int width, int height); bool at(int x, int y); SpriteMask dilated(int radius); }` — un bit par pixel (alpha non nul) ; `at` est faux hors du canevas ; `dilated` : la dilatation carrée — un pixel est pris si un pixel du masque est à `radius` au plus sur chaque axe (A5, A24) ; séparable, lignes puis colonnes.
  - `class SpriteMetrics { final int canvasWidth; final int canvasHeight; final Rect box; final int ground; final int feetX; final int top; final int left; final int right; final int height; final SpriteMask mask; final SpriteMask hitMask; factory SpriteMetrics.fromRgba(Uint8List bytes, int width, int height); }` — §5.2 : `box` le rectangle des pixels d'alpha non nul (`Rect.fromLTRB(xmin, ymin, xmax + 1, ymax + 1)`), `ground = height − 12`, `feetX = width ~/ 2`, `top = box.top`, `left = feetX − box.left`, `right = box.right − feetX`, `height = ground − top`, `hitMask = mask.dilated(4)`, calculé une fois. Image vide : `box` `Rect.zero`, `top = ground`, `height`, `left`, `right` nuls. `bytes.length == width·height·4` est `assert`é.
  - `class EntityZone { final SpriteMask mask; final Offset origin; final double scale; final List<Rect> rects; const EntityZone({required this.mask, required this.origin, required this.scale, this.rects = const []}); bool contains(Offset point); }` — vrai dans un rectangle, ou si `mask.at(⌊(p.dx − origin.dx)/scale⌋, ⌊(p.dy − origin.dy)/scale⌋)` (§5.2).
- Produces — `board_unit.dart` (importe `dart:math`, `dart:ui`, `hand_geometry.dart`) :
  - `const double boardSnapTolerance = 0.10`, `const double boardSnapEpsilon = 1e-9` (les valeurs de `enemyFrameSnapTolerance` et `enemyFrameSnapEpsilon`, `game_constants.dart:102-103` ; leur seule source pour `BoardUnit`, D13 — `board_unit.dart` n'importe pas `game_constants.dart`) ; `const double heroFeetRefY = 940` (B109) ; `const double heroShadowBelowFeet = 4`.
  - `class BoardUnit { final double s; final bool crisp; const BoardUnit({required this.s, required this.crisp}); factory BoardUnit.of(Size screen, double devicePixelRatio); static bool crispAt(double physicalScale); Offset toScreen(Offset ref, {required double screenWidth, required double devicePixelRatio}); }` — §5.1 : `t = screen.height·dpr / 1080`, `n` l'entier le plus proche ; si `n ≥ 1`, `|t − n| ≤ 0,10·n + 1e-9` et `(940 + 4)·n/dpr ≤ screen.height − h/2` (`h = 196 × handScaleFor(screen.height) × 0,88 × 0,5`, la carte au repos), alors `s = n/dpr` et `crisp` vrai ; sinon `s = t/dpr`, `crisp` faux. `crispAt` : `|x − round(x)| ≤ 1e-9` et `round(x) ≥ 1`. `toScreen` : `(W/2 + (x − 960)·s, y·s)`, chaque coordonnée arrondie au pixel physique (`(v·dpr).roundToDouble() / dpr`, §5.3).
- Produces — `arc_layout.dart` (importe `dart:math`, `dart:ui`) : les constantes, `ArcEntity`, `ArcMode`, `ArcPlacement`, `arcBandHalfWidth`, `placeOnArc` du bloc ci-dessous, et `List<int> depthRanks(List<double> feetY)` — le rang de chaque entité, 0 aux pieds les plus hauts (le plus petit `y`), les égalités dans l'ordre de la liste (A6).
- Produces — `ornament_layout.dart` (importe `dart:ui`, `status_readout.dart`), en px réf absolus (D4) :
  - Constantes de §5.6 et §5.7 : `enemyBarSize = Size(176, 26)`, `enemyBarTopAboveCrown = 86`, `statusRowAboveCrown = 38`, `statusPitch = 46`, `pipHeight = 33`, `pipGap = 6`, `pipsAboveMark = 4`, `markPixelScale = 2`, `morePillSize = Size(38, 22)`, `morePillRadius = 11`, `morePillOffset = Offset(26, 22)`, `drawerBelowRow = 36`, `drawerHeight = 46`, `drawerPadding = 16`, `shownStatusCount = 3`.
  - `class EnemyStackLayout { final Rect bar; final Rect mark; final double pipsBottom; final double pipsTop; final double statusRowY; double get stack; factory EnemyStackLayout.of({required Offset crown, required Size markPixels}); List<Offset> iconCenters(int count); Rect get morePill; Rect drawer(int hiddenCount); List<Offset> drawerIconCenters(int hiddenCount); }` — la barre 176 × 26 centrée sur `crown.dx`, son haut à `crown.dy − 86` ; la marque `2·w × 2·h`, centrée, son bas sur le haut de la barre ; `pipsBottom = mark.top − 4`, `pipsTop = pipsBottom − 33` ; `statusRowY = crown.dy − 38` ; `stack = crown.dy − pipsTop` ; les icônes au pas de 46 centrées sur `crown.dx` ; `morePill` 38 × 22, son bord gauche à 26 du centre de la troisième icône, son milieu 22 sous la ligne ; `drawer(m)` `46m + 16 × 46`, centré sur `crown.dx` (D6), son haut 36 sous la ligne ; ses icônes au pas de 46, centrées, 22 sous son haut (`maquette_statuts.py:77-83`).
  - `({List<StatusReadout> shown, List<StatusReadout> hidden}) statusIcons(({List<StatusReadout> left, List<StatusReadout> right}) readout)` — les altérations (`right`) puis les bonus (`left`) ; les trois premières montrées, le reste caché ; les entrées passent telles quelles (§5.7).
  - Constantes de §5.6, §6.2, §6.5 : `heroBarSize = Size(220, 24)`, `heroBarTopAboveCrown = 40`, `heroStatPairOffset = Offset(-62, -62)`, `heroTabSize = Size(36, 46)`, `heroTabLeftInset = 44`, `heroTabRightGap = 8`, `heroTabsBelowCrown = 70`, `heroTabPitch = 52`, `medallionRadius = 40`, `medallionSideGap = 110`, `medallionAboveFeet = 120`, `medallionStackPitch = 100`.
  - `class HeroOrnamentLayout { final Rect bar; final Offset statPairOrigin; factory HeroOrnamentLayout.of({required Offset feet, required Offset crown, required Rect silhouette}); Rect tabSlot(StatusSide side, int index); Rect morePill(StatusSide side); Offset medallionCenter(int index); }` — barre centrée sur `feet.dx`, son haut à `crown.dy − 40` ; la paire Puissance / armure depuis `(feet.dx − 62, crown.dy − 62)` ; languette `index` à `x = silhouette.left − 44` (gauche) ou `silhouette.right + 8` (droite), `y = crown.dy + 70 + 52·index` ; `morePill` : D5 ; médaillon `index` : côté gauche si pair, droit sinon, `(silhouette.left − 110 | silhouette.right + 110, feet.dy − 120 − 100·(index ~/ 2))`. `silhouette` est celle **au repos** (§6.5).
- Produces — `inspection_fit.dart` : `double inspectionFactor({required double height, required double feetY, required double k, required double guard})` — `min(2·k, (feetY − guard − 8) / height)`, en px réf (§5.10) ; `const double inspectionTopMargin = 8`.
- Rien de `lib/` ne lit encore ces fichiers : leurs lecteurs sont les tâches 2.1 à 2.4.

**Trous confiés à cette tâche :** Review Focus 2 ; la dilatation carrée sur une hampe, une diagonale et une pointe, la hampe touchée à 4 et pas à 5 (A5, A24, vérifications §4.4) ; l'appui « au bout d'une arme, dans l'anneau de 4 px et juste au-delà », pour la part pure (§4.4) ; la garde `g` en 1920 × 1009 (A15) ; la fiche sous la réduction, `2·k` (A13) ; six ennemis et la meute, que le combat n'atteint pas (§12.1) — pour la part pure.

- [ ] **Step 1 : écrire les tests rouges.** Une aide de test par fichier construit des octets RGBA depuis un ensemble de pixels opaques.
  - `sprite_metrics_test.dart` (7) :
    1. `la boite, les pieds, le haut, les etendues et la hauteur` — canevas 20 × 30, opaque x 4 à 15, y 6 à 17 : `box` `Rect.fromLTRB(4, 6, 16, 18)`, `ground` 18, `feetX` 10, `top` 6, `left` 6, `right` 6, `height` 12.
    2. `le sol reste H - 12 meme quand une arme descend plus bas` — le même plus le pixel (10, 25) : `ground` 18, `box.bottom` 26, `height` 12.
    3. `une image vide : boite vide, hauteur nulle, rien ne se touche` — 10 × 10 transparent : `box.isEmpty`, `height` 0, `left` et `right` 0, aucun `mask.at` ni `hitMask.at` vrai.
    4. `une hampe d un pixel se touche a 4 pixels et pas a 5` — canevas 30 × 30, colonne x = 10, y 2 à 20 : `hitMask.at(14, 10)` vrai, `hitMask.at(15, 10)` faux, `mask.at(11, 10)` faux.
    5. `le vide entre deux ailes reste hors du masque` — blocs x 0 à 4 et x 15 à 19, y 5 à 9, canevas 20 × 15 : (10, 7) hors de `mask` et de `hitMask` ; (8, 7) dans `hitMask`.
    6. `la dilatation carree n a pas de trou : hampe, diagonale, pointe` — pour une hampe (x = 10, y 5 à 15), une diagonale ((i, i), i de 5 à 15) et une pointe (triangle de sommet (10, 3)), `dilated(2)` est égal, pixel par pixel, à la dilatation de Tchebychev calculée par force brute dans le test ; la hampe dilatée compte 75 pixels (5 × 15).
    7. `EntityZone lit le masque pose et ses rectangles` — masque 10 × 10 au seul pixel (3, 4), `origin` (100, 50), `scale` 2 : (107, 59) dedans, (105, 59) et (109, 59) dehors ; avec `rects: [Rect.fromLTWH(0, 0, 10, 10)]`, (5, 5) dedans.
  - `board_unit_test.dart` (10) — `BoardUnit.of(Size(w, h), dpr)` :
    1. `1920 x 1080 : x1, net` — `s` 1, `crisp`.
    2. `1920 x 1009, la fenetre maximisee : x1, net, et u vaut 0,934` — `s` 1, `crisp` ; `hudUnitFor(1009)` ≈ 0,93426 (B86, A23, A15).
    3. `1920 x 985 : 0,912, lisse, car x1 ne tient pas` — `s` ≈ 0,91204, `crisp` faux ; ×1 tiendrait la tolérance (|0,912 − 1| ≤ 0,1) mais l'ombre du héros (944) passerait sous la main au repos (931,9).
    4. `la limite : 998 tient x1, 997 non` — 1920 × 998 → `s` 1, `crisp` ; 1920 × 997 → ≈ 0,92315, lissé.
    5. `les ecrans lisses de la table` — 2560 × 1440 → 1,3333 ; 1440 × 813 à dpr 2 → 0,75278 ; 1440 × 900 à dpr 2 → 0,83333 ; 1264 × 681 → 0,63056 ; aucun `crisp`.
    6. `la 4K a dpr 2 : physique 2, net, s = 1` — 1920 × 1080 à dpr 2 → `s` 1, `crisp` ; 1920 × 1025 à dpr 2 (t = 1,898, à 10 % de 2) → `s` 1, `crisp`.
    7. `de 1996 a 2000 de haut a dpr 1 : x2, net` — 2000 et 1996 → `s` 2, `crisp` ; 1995 → ≈ 1,84722, lissé.
    8. `le seuil de 10 % est compris` — 1920 × 1188 (t = 1,1) → `s` 1, `crisp` ; 1920 × 1189 → ≈ 1,10093, lissé.
    9. `crispAt : net si l echelle physique est entiere a 1e-9` — 1, 2, `1 + 1e-10` vrais ; 1,71, 0,912, 0,5 faux.
    10. `toScreen : depuis le haut, cale sur le pixel physique` — 1080p : (960, 530) → (960, 530) ; 1264 × 681 : (960, 530) → (632, 334) ; 1440 × 813 à dpr 2 : (1000, 530) → (750, 399).
  - `arc_layout_test.dart` (16) — px réf ; étendues `ArcEntity(left:, right:, height:, stack:)` : Slime (77, 77, 136, 147), Gobelin (95, 95, 262, 147), Squelette (79, 79, 270, 147), Orc (136, 136, 290, 155) ; `bandHalfWidth` 770 et `guard` 56 sauf mention ; positions à `0,1` :
    1. `une entite au centre` — Slime → pieds (960, 530), `k` 1, `ArcMode.arc`.
    2. `trois aux trois places du milieu` — trois Slimes → (557,3 ; 575,6), (960, 530), (1362,7 ; 575,6).
    3. `cinq Slimes a 32 degres` — x 276,9, 557,3, 960, 1362,7, 1643,1 ; y 698,5, 575,6, 530, 575,6, 698,5 ; idem cinq Squelettes (277 − 79 ≥ 190).
    4. `six a 25,6 degres` — six Slimes → x 276,9, 487,9, 791,6, 1128,4, 1432,1, 1643,1 ; y 698,5, 594,9, 537,5, 537,5, 594,9, 698,5.
    5. `un Gobelin au bord resserre l arc a 31 degres` — Gobelin puis quatre Slimes → x 289,0, 568,6, 960, 1351,4, 1631,0.
    6. `un Orc au bord le resserre a 28 degres` — Orc puis quatre Slimes → x 329,9, 603,2, 960, 1316,8, 1590,1.
    7. `jamais sous 12 degres` — deux entités de hauteur 100 et de pile 147, d'étendues (688, 1) et (1, 688) → `ArcMode.arc`, x 880,6 et 1039,4 (12°) ; (695, 1) et (1, 695) → `ArcMode.sideBySide`, x 947 et 973.
    8. `deux Orcs voisins se touchent : tous cote a cote, pieds sur l ellipse` — cinq Orcs → `sideBySide`, `k` 1, x 368, 664, 960, 1256, 1552, y 641,9, 553,7, 530, 553,7, 641,9.
    9. `la reduction : six Orcs a 0,870` — `k` ≈ 1420 / 1632, x 308,3, 569,0, 829,7, 1090,3, 1351,0, 1611,7.
    10. `la hauteur reduit le groupe entier` — une entité (77, 77, 400, 147) → `k` 0,8175, pieds (960, 530) ; cinq (136, 136, 400, 155) → `sideBySide`, `k` 0,7975, places recalculées : x 478,2, 719,1, 960, 1200,9, 1441,8.
    11. `la bande bornee sur 1024 x 768` — `arcBandHalfWidth(1024, 768 / 1080)` → 720 ; `arcBandHalfWidth(1920, 1)` → 770 ; cinq Slimes dans la bande de 720 → 28°, x 329,9, 603,2, 960, 1316,8, 1590,1.
    12. `le Rat parmi quatre Orcs, place par sa largeur` — Orc, Orc, Rat (39, 39, 60, 147), Orc, Orc → `sideBySide`, x 465, 761, 960, 1159, 1455.
    13. `une meute rat, alpha, rat sur l arc` — (39, 39, 60, 147), (60, 60, 120, 147), (39, 39, 60, 147) → les trois places du milieu, comme le test 2.
    14. `une silhouette vide compte d une largeur nulle, hors de la hauteur` — (0, 0, 0, 147) seule → (960, 530), `k` 1.
    15. `depthRanks : du plus haut au plus bas, les egalites dans l ordre de l arc` — `[575.6, 530, 575.6, 698.5, 698.5]` → `[1, 0, 2, 3, 4]` ; liste vide → vide.
    16. `cote a cote, le haut des pastilles reste sous la garde, jusqu a stabilite` — (136, 136, 450, 155) ×2, (77, 77, 290, 147), (136, 136, 450, 155) ×2 → `sideBySide`, `k` ≈ 0,7276 à `1e-3`, x 559,1, 781,0, 960, 1139,0, 1360,9 ; pour chaque entité, `feet.dy − k·height − stack ≥ guard − 1e-6` (la deuxième et la quatrième à 56) ; de même quand les quatre de 450 passent à 780 : `k` ≈ 0,4132, chaque haut ≥ 56 − 1e-6.
  - `ornament_layout_test.dart` (8) — `crown` (0, 0) sauf mention :
    1. `la pile d un ennemi aux cinq tiers` — `markPixels` 12 × 12, 28 × 12, 32 × 16, 38 × 17, 44 × 18 → `stack` 147, 147, 155, 157, 159 ; `bar` `Rect.fromLTWH(-88, -86, 176, 26)` à chaque tier ; `mark.bottom == bar.top`, `mark.center.dx == 0`, `mark.height` 24, 24, 32, 34, 36 ; `pipsBottom == mark.top − 4` ; `statusRowY` −38, la ligne réservée sans statut.
    2. `les icones, le +N et le panneau des caches` — `iconCenters(3)` → (−46, −38), (0, −38), (46, −38) ; `morePill` `Rect.fromLTWH(72, -27, 38, 22)` ; `drawer(2)` `Rect.fromLTWH(-54, -2, 108, 46)` ; `drawerIconCenters(2)` → (−23, 20), (23, 20).
    3. `statusIcons : les alterations avant les bonus, trois montrees, le reste cache` — gauche [b1, b2], droite [d1, d2, d3] → `shown` [d1, d2, d3], `hidden` [b1, b2] ; gauche [b1], droite [d1] → `shown` [d1, b1], `hidden` vide.
    4. `statusIcons garde les entrees : 2/3 et Gele relus de StatusReadout` — sur `StatusReadout.of` (catalogue livré, comme `status_readout_test.dart:167-200`) : Gel à 2 sur un seuil de 3 → `shown.first.restValue` `'2/3'` ; ennemi gelé (`brokenPending`) → `'Gelé'` ; `identical` aux entrées de la lecture.
    5. `statusIcons : trois ou moins, rien de cache` — trois entrées → `hidden` vide ; aucune → deux listes vides.
    6. `la pile du heros` — `feet` (960, 940), `crown` (960, 610), `silhouette` `Rect.fromLTRB(845, 610, 1075, 940)` : `bar` `Rect.fromLTWH(850, 570, 220, 24)` ; `statPairOrigin` (898, 548).
    7. `les languettes du heros contre ses flancs, et le +N a la quatrieme place` — même héros : `tabSlot(left, 0)` `Rect.fromLTWH(801, 680, 36, 46)`, `tabSlot(left, 2)` haut 784 ; `tabSlot(right, 0)` gauche 1083 ; `morePill(left)` `Rect.fromLTWH(800, 836, 38, 22)` (centré sur 819, haut 680 + 156).
    8. `les medaillons de part et d autre, puis en alternant vers le haut` — `medallionCenter(0)` (735, 820), `(1)` (1185, 820), `(2)` (735, 720), `(3)` (1185, 720).
  - `inspection_fit_test.dart` (5) — `guard` 56 sauf mention :
    1. `x2 quand il tient` — Slime au centre (136, 530, k 1) → 2 ; les quatre aux bords (pieds 698,5) → 2 ; le héros (330, 940) → 2, soit 660 px réf.
    2. `le plafond au centre` — Gobelin 1,779, Squelette 1,726, Orc 1,607, à `1e-3`.
    3. `le plafond aux places a 32 degres` — pieds 575,6 : Gobelin 1,953, Squelette 1,895, Orc 1,764.
    4. `sous la reduction de l arc, le double de la taille affichee` — Slime, `k` 0,87 → 1,74.
    5. `la garde g = 56 u / s : en 1920 x 1009, l Orc au centre a 1,62` — `guard: boardTopGuard(hudUnit: hudUnitFor(1009), boardUnit: 1)` → ≈ 1,6196.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/sprite_metrics_test.dart test/unit/board_unit_test.dart test/unit/arc_layout_test.dart test/unit/ornament_layout_test.dart test/unit/inspection_fit_test.dart` → échec de compilation.
- [ ] **Step 3 : implémenter** les quatre autres fichiers aux signatures ci-dessus, et `arc_layout.dart` tel quel — l'algorithme de §5.3, écrit ligne à ligne par la spec (D7) :

```dart
import 'dart:math';
import 'dart:ui';

/// L'ellipse de l'arc, en px réf (spec P-05 vague 3 bis, §5.3) : centre,
/// demi-axes, l'écart minimal entre deux silhouettes, la demi-bande la plus
/// large (190 à 1730 en 16:9).
const double arcCenterX = 960;
const double arcCenterY = 830;
const double arcRadiusX = 760;
const double arcRadiusY = 300;
const double arcGap = 24;
const double arcMaxHalfBand = 770;

/// Les passes de la réduction par la hauteur en côte à côte (spec §5.3,
/// étape 4) : la suite des k décroît et converge. La borne peut être
/// atteinte (0,4 à 1,2 % des cas en côte à côte, au balayage) : le haut
/// des pastilles reste alors au plus 0,01 px réf au-dessus de la garde
/// sous 450 de hauteur, 1,5 px réf à 600, rarement.
const int _arcMaxHeightPasses = 20;

/// Une entité à placer : ses étendues de part et d'autre des pieds et sa
/// hauteur, en pixels d'art ; la hauteur de sa pile d'ornements, en px réf.
class ArcEntity {
  final double left;
  final double right;
  final double height;
  final double stack;

  const ArcEntity({
    required this.left,
    required this.right,
    required this.height,
    required this.stack,
  });
}

enum ArcMode { arc, sideBySide }

/// Les pieds de chaque entité en px réf, le facteur commun et le mode.
class ArcPlacement {
  final List<Offset> feet;
  final double k;
  final ArcMode mode;

  const ArcPlacement(this.feet, this.k, this.mode);
}

/// La demi-bande ouverte aux ennemis : 770, bornée à l'écran.
double arcBandHalfWidth(double screenWidth, double s) =>
    min(arcMaxHalfBand, screenWidth / (2 * s));

ArcPlacement placeOnArc(
  List<ArcEntity> entities, {
  required double bandHalfWidth,
  required double guard,
}) {
  final n = entities.length;
  if (n == 0) return const ArcPlacement([], 1, ArcMode.arc);
  final low = arcCenterX - bandHalfWidth;
  final high = arcCenterX + bandHalfWidth;

  // 1 et 2. Les places de l'arc, resserrées degré par degré tant qu'un bord
  // déborde ; deux voisines qui se touchent passent côte à côte.
  List<Offset>? feet;
  for (var step = n <= 5 ? 32.0 : 128 / (n - 1); step >= 12; step -= 1) {
    final angles = [
      for (var i = 0; i < n; i++) (i - (n - 1) / 2) * step * pi / 180,
    ];
    final xs = [for (final a in angles) arcCenterX + arcRadiusX * sin(a)];
    var apart = true;
    for (var i = 0; i < n - 1; i++) {
      if (xs[i + 1] - xs[i] <
          entities[i].right + entities[i + 1].left + arcGap) {
        apart = false;
      }
    }
    if (!apart) break;
    if (xs.first - entities.first.left >= low &&
        xs.last + entities.last.right <= high) {
      feet = [
        for (var i = 0; i < n; i++)
          Offset(xs[i], arcCenterY - arcRadiusY * cos(angles[i])),
      ];
      break;
    }
  }

  // 3. Côte à côte, réduits si le groupe ne tient pas dans la bande.
  final mode = feet == null ? ArcMode.sideBySide : ArcMode.arc;
  var k = 1.0;
  if (mode == ArcMode.sideBySide) {
    final widths = entities.fold<double>(0, (sum, e) => sum + e.left + e.right);
    final room = 2 * bandHalfWidth - arcGap * (n - 1);
    if (widths > room) k = room / widths;
  }
  var placed = feet ?? _sideBySide(entities, k);

  // 4. La hauteur : le haut des pastilles reste sous la garde du haut. Sur
  // l'arc, les places ne dépendent pas de k : une passe. Côte à côte, les
  // places recalculées montent vers le centre : on relit k_v sur elles
  // jusqu'à stabilité, en _arcMaxHeightPasses passes au plus.
  for (var pass = 0; pass < _arcMaxHeightPasses; pass++) {
    final heightK = _heightFactor(entities, placed, guard);
    if (heightK >= k - 1e-9) break;
    k = heightK;
    if (mode == ArcMode.arc) break;
    placed = _sideBySide(entities, k);
  }
  return ArcPlacement(List.unmodifiable(placed), k, mode);
}

/// k_v : le plus petit, sur les entités de hauteur non nulle, de
/// (y − garde − pile) / hauteur ; 1 au plus.
double _heightFactor(List<ArcEntity> entities, List<Offset> feet, double guard) {
  var heightK = 1.0;
  for (var i = 0; i < entities.length; i++) {
    final entity = entities[i];
    if (entity.height <= 0) continue;
    heightK = min(heightK, (feet[i].dy - guard - entity.stack) / entity.height);
  }
  return heightK;
}

/// Les silhouettes à l'échelle [k], rangées à [arcGap] l'une de l'autre, le
/// groupe centré, chaque pied sur l'ellipse.
List<Offset> _sideBySide(List<ArcEntity> entities, double k) {
  final total = entities.fold<double>(
        0,
        (sum, e) => sum + (e.left + e.right) * k,
      ) +
      arcGap * (entities.length - 1);
  var cursor = arcCenterX - total / 2;
  final feet = <Offset>[];
  for (final entity in entities) {
    final x = cursor + entity.left * k;
    final t = ((x - arcCenterX) / arcRadiusX).clamp(-1.0, 1.0);
    feet.add(Offset(x, arcCenterY - arcRadiusY * sqrt(1 - t * t)));
    cursor += (entity.left + entity.right) * k + arcGap;
  }
  return feet;
}
```

  `depthRanks` s'ajoute au même fichier, à sa signature.
- [ ] **Step 4 : vérifier.** Les cinq fichiers → `+46` ; `git grep -l -w -e SpriteMetrics -e EntityZone -e placeOnArc -e depthRanks -e BoardUnit -e statusIcons -e inspectionFactor -e EnemyStackLayout -e HeroOrnamentLayout -- lib` → seulement les cinq fichiers neufs ; `git status --short -- lib` → les cinq fichiers neufs, rien de modifié ; `dart analyze` → `No issues found!` ; `flutter test` → **2186** (2140 + 46).
- [ ] **Step 5 : commit.** `git add` des dix fichiers neufs, par chemin ; `feat(bestiaire): le plateau en calculs purs, metriques echelle arc pile et fiche`.

### Task 3: Les textes d'intention et l'état des signatures, dans la couche des calculs

Un déménagement, sans changement de comportement (A16, A11) : mêmes signatures, mêmes corps, mêmes tests ; seuls les fichiers, un nom de classe (D8) et les imports changent.

**Files :**
- Move : `lib/ui/widgets/hud/intent_pips.dart` → `lib/game/systems/intent_texts.dart` (`git mv`)
- Create : `lib/ui/widgets/hud/intent_pip_chip.dart` ; `lib/game/systems/signature_state.dart` ; `test/unit/intent_texts_test.dart` ; `test/unit/signature_state_test.dart`
- Modify : `lib/ui/widgets/hud/enemy_intents_panel.dart` (`:4` retiré — l'import de `model_extensions.dart` n'a plus de lecteur une fois `label` parti, son seul usage étant `.label(` à `:61` — ; `:7` devient l'import d'`intent_texts.dart` et d'`intent_pip_chip.dart` ; `:26-61` retirés, `:268-269`, `:298`, `:305`, `:340-386` retirés) ; `lib/ui/widgets/hud/enemy_sheet_panel.dart:6` ; `lib/ui/widgets/hud/enemy_sheet_view.dart:10` ; `lib/ui/widgets/hud/signature_bar.dart:23-38` (retirés, un import) ; `lib/tutorial/widgets/tutorial_enemy_intents_widget.dart:8`
- Modify (test) : `test/unit/enemy_intents_panel_texts_test.dart` (`:45-…` retirés, avec les imports qu'ils étaient seuls à lire) ; `test/widget/signature_bar_test.dart:5-29` (retiré) ; `test/unit/intent_pips_test.dart:7` ; `test/unit/enemy_intent_test.dart:13`, `:15`, `:371-376` ; `test/unit/enemy_phase_characterization_test.dart:17`, `:19`, `:69-70`

**Interfaces :**
- Produces — `lib/game/systems/intent_texts.dart` (importe `package:flutter/material.dart`, `../../l10n/app_localizations.dart`, `../../models/enemy_intent.dart`, `../../models/data/model_extensions.dart`) : `IntentPip` et `IntentPips` inchangés (`intent_pips.dart:9-75`) ; `abstract final class IntentTexts { static String compactValue(EnemyEffect effect); static String explanation(AppLocalizations l10n, {required EnemyIntent? intent, required String enemyName, String? skippedState}); static String label(AppLocalizations l10n, EnemyIntent? intent); }` — les corps de `enemy_intents_panel.dart:26-61`, doc-commentaires compris. `IntentPips._pip` lit `IntentTexts.compactValue`.
- Produces — `lib/ui/widgets/hud/intent_pip_chip.dart` : `IntentPipChip`, tel qu'à `enemy_intents_panel.dart:340-386`, `marginX` compris ; il importe `intent_texts.dart`.
- Produces — `lib/game/systems/signature_state.dart` (aucun import) : `enum SignatureTileState` et `SignatureTileState signatureTileStateOf({required bool interactive, required int turnsLeft, required bool affordable, required bool armed})`, tels qu'à `signature_bar.dart:23-38`.
- Lecteurs rebranchés, dès cette tâche : `EnemyIntentsPanel` (`IntentTexts.label`, `.explanation`, `IntentPips`, `IntentPipChip`) ; `EnemySheetPanel` (`IntentPipChip`, l'import de `enemy_intents_panel.dart` remplacé par `intent_pip_chip.dart`) ; `EnemySheetView` (`IntentPips`) ; le tutoriel (`IntentPips.visuals`, `EnemyIntentsPanel`, qui reste) ; `SignatureBar` (`signatureTileStateOf`).

**Trous confiés à cette tâche :** Review Focus 5, part intentions : `enemy_intent_test.dart:374-376` et `enemy_phase_characterization_test.dart:69-70` lisent `EnemyIntentsPanel` (spec, « Pour le Review Focus », et vérifications §4.4).

- [ ] **Step 1 : déménager.** `git mv` d'`intent_pips.dart`, puis les trois fonctions dans `IntentTexts`, `IntentPipChip` dans son fichier, l'énum et la fonction dans `signature_state.dart` ; les lecteurs de `lib/` rebranchés.
- [ ] **Step 2 : déménager les tests, assertions inchangées.** Les groupes `compactValue` (2) et `explanation` (4) d'`enemy_intents_panel_texts_test.dart` passent dans `intent_texts_test.dart`, sur `IntentTexts` ; le groupe `intentsPanelMaxHeight` (3) reste. Le premier test de `test/widget/signature_bar_test.dart` (`:5-29`) passe dans `test/unit/signature_state_test.dart` ; celui de `signatureBandPlacement` reste. Dans `intent_pips_test.dart`, `enemy_intent_test.dart` et le filet, l'import de `ui/widgets/hud/intent_pips.dart` (et d'`enemy_intents_panel.dart`) devient `game/systems/intent_texts.dart`, et `EnemyIntentsPanel.` devient `IntentTexts.` aux seules lignes `enemy_intent_test.dart:374-376` et `enemy_phase_characterization_test.dart:69-70`.
- [ ] **Step 3 : vérifier.**
  - `flutter test test/unit/intent_texts_test.dart test/unit/signature_state_test.dart test/unit/intent_pips_test.dart test/unit/enemy_intent_test.dart test/unit/enemy_phase_characterization_test.dart test/unit/enemy_intents_panel_texts_test.dart test/unit/enemy_sheet_view_test.dart test/widget/signature_bar_test.dart test/tutorial` → vert ; le filet rend `+21`.
  - `git diff -U0 82844357 -- test/unit/enemy_phase_characterization_test.dart | grep '^[-+][^-+]'` → les deux imports et les deux noms qualifiés, rien d'autre ; `git diff 82844357 -- test/unit/enemy_phase_characterization_test.dart | grep -c _measured` → `0`.
  - `git grep -n -e "EnemyIntentsPanel\.\(compactValue\|explanation\|label\)" -e "hud/intent_pips.dart" -- lib test` → rien ; `git grep -n "class IntentPipChip" -- lib` → `lib/ui/widgets/hud/intent_pip_chip.dart` seul ; `git grep -n "SignatureTileState signatureTileStateOf" -- lib` → `lib/game/systems/signature_state.dart` seul.
  - `dart analyze` → `No issues found!` ; `flutter test` → **2186** (compte inchangé : 6 et 1 tests déménagés).
- [ ] **Step 4 : commit.** `git add` par chemin (le `git mv` compris) ; `refactor(bestiaire): les textes d intention et l etat des signatures dans les calculs`.

### Task 4: L'export et les marques de tier

**Files :**
- Modify : `art_src/tools/export_jeu.py` (docstring `:1-8`, `main` `:37-64`)
- Create : `assets/data/tier_marks/tier_1.png` à `tier_5.png` (exportés) ; `lib/models/data/tier_mark_data.dart` ; `test/unit/tier_mark_fixture.dart` ; `test/unit/tier_marks_test.dart`
- Modify : `pubspec.yaml` (section `assets:`, par l'outil) ; `lib/models/data/game_data_registry.dart:15`, `:54-61`, `:81` ; `lib/services/game_data_service.dart:9`, `:182-207`, `:231`, et `tierMarkFaults` après `tierFrameFaults` (`:242`) ; `test/unit/real_bundle_load_test.dart:93-95`

**L'outil.** La tâche lance **Aseprite en ligne de commande**, par `export_jeu.py`, depuis `art_src/tools` (l'outil importe `aseprite_io`, qui trouve l'exécutable, `aseprite_io.py:14-31`). Présent sur cette machine, vérifié le 29/11 : `cd art_src/tools && python -c "import aseprite_io; print(aseprite_io.aseprite_exe())"` → `C:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe`, version `Aseprite 1.3.18.6-x64` ; Python 3.14.3 et Pillow 13.0.0 (que `aseprite_io` importe). Le dossier de travail `art_src/tools/.work/` est ignoré par git (`.gitignore:57`).

**Interfaces :**
- Produces — `export_jeu.py <source.aseprite> <cible.png> [--calques NOM [NOM …]] [--rogner] [--taille LxH]` (A21, D9) : sans `--calques`, comme aujourd'hui (les calques visibles, aplatis) ; avec, un nom absent de `--all-layers --list-layers` → `calque inconnu : <nom>`, code 1, rien d'écrit ; sinon `[exe, "-b", source] + ["--layer", nom]… + (["--trim"] si --rogner) + ["--save-as", staged]`. Il affiche `exportés :` puis les calques exportés, `laissés :` puis les autres (ou `aucun`), puis `<cible> : LxH` ; une taille autre que `--taille` → `taille refusée : …`, code 1, rien d'écrit. Le docstring dit les deux options et le PNG indexé (D9).
- Produces — `lib/models/data/tier_mark_data.dart` : `class TierMarkCatalog { final List<String> faults; const TierMarkCatalog.empty(); factory TierMarkCatalog.fromAssetKeys(Iterable<String> keys); String? markFor(int tier); }` — lit les clés `assets/data/tier_marks/<fichier>` ; `<fichier>` doit finir en `.png` (en minuscules), sinon `'<chemin> : une marque de tier est un .png en minuscules'` ; puis valoir `tier_<n>.png`, `n` entier ≥ 1 (`^tier_([1-9][0-9]*)\.png$`), sinon `'<chemin> : nom de fichier inconnu, attendu tier_<n>.png'`. `markFor` rend le chemin complet, ou `null` (A31). Sans marque du tout, aucune faute : seul un ennemi en demande une.
- Produces — `GameDataRegistry.tierMarks`, `const TierMarkCatalog.empty()` par défaut ; `imagesToPreload` **ne change pas** (D10, §2.1).
- Produces — `game_data_service.dart` : `List<String> tierMarkFaults({required List<EnemyData> enemies, required TierMarkCatalog marks})` — pour chaque ennemi dont le tier n'a pas de marque : `'assets/data/enemies/<id>/enemy.json : tier <n> sans marque dans assets/data/tier_marks/'` (§4.2). `loadGameDataRegistry`, après les lieux : `TierMarkCatalog.fromAssetKeys` sur `assetsMatching('assets/data/tier_marks/*')`, ses `faults` puis `tierMarkFaults` remontés par `loader.fault`, à côté de la table des cadres, qui reste lue (§13, 1.3) ; le registre reçoit `tierMarks:`. Le commentaire de tête de la fonction (`:91`, « onze sources ») ne compte pas les catalogues du manifeste : il ne change pas.
- Produces — `test/unit/tier_mark_fixture.dart` : `const Map<int, (int, int)> testTierMarkSizes = {1: (12, 12), 2: (28, 12), 3: (32, 16), 4: (38, 17), 5: (44, 18)};` (pixels de cadre, §4.2) et `TierMarkCatalog testTierMarks()` — les cinq clés `assets/data/tier_marks/tier_<n>.png`. Elle sert les `HerosDraftGame` des tests dès la tâche 2.1, à côté de `tier_frame_fixture.dart` jusqu'à son retrait (§4.5).

**Trous confiés à cette tâche :** Review Focus 4 ; la fixture des marques dès la partie 1 (vérifications §4.4) ; « Les marques des tiers 4 et 5 : pas en jeu, le test des marques » (§12.1).

- [ ] **Step 1 : écrire les tests rouges**, `tier_marks_test.dart` (5) :
  1. `un ennemi d un tier sans marque fait echouer le chargement, le message nomme l ennemi et le tier` — le `FakeBundle` de `tier_frames_test.dart:19-32`, son cadre passé au tier 2 (`{"tier":2,"size":[96,128],"window":[16,16]}` et `frames/tier_2.png`), plus `assets/data/tier_marks/tier_1.png` : la seule faute est la marque ; le message contient `rat`, `tier 2` et `sans marque`.
  2. `un nom inconnu est une faute` — `fromAssetKeys(['…/tier_one.png', '…/tier_0.png', '…/marque.png'])` → trois fautes, chacune nommant son fichier ; `markFor(0)` nul.
  3. `un fichier qui n est pas un png en minuscules est une faute` — `['…/tier_1.PNG', '…/lisez_moi.txt']` → deux fautes `.png en minuscules`.
  4. `markFor rend le chemin du tier, null sans marque` — `testTierMarks().markFor(3)` → `'assets/data/tier_marks/tier_3.png'` ; `markFor(6)` nul ; `TierMarkCatalog.empty().markFor(1)` nul et `faults` vide.
  5. `les cinq marques livrees, aux tailles de la spec` — `loadGameDataRegistry(rootBundle)` : pour `t` de 1 à 5, `tierMarks.markFor(t)` non nul, l'image décodée (`ui.instantiateImageCodec`, comme `tier_frames_test.dart:129-136`) mesure `testTierMarkSizes[t]` ; `markFor(6)` nul.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/tier_marks_test.dart` → échec de compilation.
- [ ] **Step 3 : l'export.** Écrire `--calques` et `--rogner`. Puis, depuis `art_src/tools`, cinq commandes, une par tier :
  `python export_jeu.py ../cadres/tier_1.aseprite ../../assets/data/tier_marks/tier_1.png --calques Écusson Gemmes --rogner --taille 12x12`
  et de même pour `tier_2` (`--taille 28x12`), `tier_3` (`32x16`), `tier_4` (`38x17`), `tier_5` (`44x18`). Sortie attendue de chacune : `exportés :` / `  Écusson` / `  Gemmes` / `laissés :` puis les calques laissés de son tier, un par ligne, dans l'ordre du fichier / `../../assets/data/tier_marks/tier_<n>.png : <L>x<H>`, code 0. Calques laissés, relevés le 29/11 par `--all-layers --list-layers` : tier 1, `Filet`, `Ronce` ; tier 2, `Filet`, `Ronce`, `Pousses` ; tier 3, `Filet`, `Ronce`, `Pousses`, `Baies` ; tiers 4 et 5, `Filet`, `Ronce`, `Pousses`, `Fleurons`, `Baies`. Contre-épreuves, rien d'écrit : `--calques Ecusson` → `calque inconnu : Ecusson`, code 1 ; `--taille 13x12` au tier 1 → `taille refusée : 12x12 au lieu de 13x12`, code 1. `git status --short -- art_src` → `export_jeu.py` seul.
- [ ] **Step 4 : déclarer.** `dart run tool/sync_assets.dart` → la ligne `- assets/data/tier_marks/` entre `assets/data/relics/` et `assets/placeholders/images/` ; `git diff -- pubspec.yaml` → cette ligne seule, `version:` intact ; `dart run tool/sync_assets.dart --check` → code 0.
- [ ] **Step 5 : implémenter** `TierMarkCatalog`, `tierMarks`, `tierMarkFaults` et le chargement ; la fixture. Étendre `real_bundle_load_test.dart` (`les images d entites sont declarees`, `:83-99`) : `assets/data/tier_marks/tier_$tier.png` pour les cinq tiers, à côté des cadres.
- [ ] **Step 6 : vérifier.** `flutter test test/unit/tier_marks_test.dart test/unit/tier_frames_test.dart test/unit/real_bundle_load_test.dart test/unit/game_data_loader_test.dart test/unit/game_data_registry_preload_test.dart test/unit/flame_image_prefix_test.dart` → vert, le dernier toujours à 16 images (aucun préchargement neuf) ; `git grep -n -w -e tierMarks -e TierMarkCatalog -- lib/game lib/ui` → rien ; `dart analyze` → `No issues found!` ; `flutter test` → **2191** (2186 + 5).
- [ ] **Step 7 : commit.** `git add art_src/tools/export_jeu.py assets/data/tier_marks pubspec.yaml lib/models/data/tier_mark_data.dart lib/models/data/game_data_registry.dart lib/services/game_data_service.dart test/unit/tier_mark_fixture.dart test/unit/tier_marks_test.dart test/unit/real_bundle_load_test.dart` ; `feat(bestiaire): les marques de tier exportees et chargees, sans etre dessinees`.

### Task 5: Le sprite de combat des héros

**Files :**
- Modify : `lib/models/data/hero_data.dart:14-16`, `:50-68`, `:86-107` ; `assets/data/classes/{paladin,mage,berserker}/class.json` ; `lib/services/content_editor/entity_descriptor.dart:625-630`, `:646-649`
- Create : `assets/data/classes/<id>/combat.png` et `combat_shadow.png` pour `paladin`, `mage`, `berserker` (exportés)
- Modify (test) : `test/unit/hero_data_identity_test.dart` (`base()`, `:5-15` ; trois tests) ; `test/unit/content_editor/fixtures.dart:74-81`, `:85-…` ; `test/unit/might_target_test.dart:40-46` ; `test/unit/stat_rule_test.dart:139-145` ; `test/unit/content_editor/entity_descriptor_test.dart:224-232`, `:287` ; `test/unit/content_editor/entity_draft_test.dart:80-109` ; `test/unit/content_editor/entity_validator_test.dart:690-691`, `:1098-1099` (et un test) ; `test/widget/content_editor_screen_test.dart:951-952` ; `test/unit/referential_integrity_test.dart:546-569` (et un test) ; `test/unit/asset_path_convention_test.dart:38-47` ; `test/unit/real_bundle_load_test.dart:87-89`

**Interfaces :**
- Consumes (Task 4) : `export_jeu.py --calques`.
- Produces — `HeroData` : `final String combatSprite;` et `final String combatShadow;` — le sprite de combat et son ombre, deux PNG de même taille (§4.1) ; `this.combatSprite = ''`, `this.combatShadow = ''` au constructeur (les 64 constructions de `test/` ne bougent pas) ; le doc-commentaire de `classCard` (`:14-15`) reste vrai jusqu'à la bascule et ne bouge pas ; celui des deux champs dit qu'aucun composant ne les dessine avant la tâche 2.1. `fromJson` (D11) : une clé absente ou non chaîne → `FormatException('`combatSprite` est exigé sur une classe : le sprite de combat')` (de même `combatShadow`, « son ombre ») ; puis, parmi `classCard`, `combatSprite`, `combatShadow` et `iconPath` s'il est donné, deux valeurs égales → `FormatException` nommant les deux clés et le chemin (A30).
- Produces — les trois `class.json` : `"combatSprite": "assets/data/classes/<id>/combat.png"`, `"combatShadow": "assets/data/classes/<id>/combat_shadow.png"`, après `classCard`.
- Produces — `EntityCategory.heroClass.assetKeys` : `'combatSprite': AssetSlot.image('combat.png')` et `'combatShadow': AssetSlot.image('combat_shadow.png')`, entre `classCard` et `iconPath` (§9) ; le commentaire `:646-649` les nomme avec `classCard`, calculés par l'écrivain. Une classe créée reçoit l'image magenta de remplacement aux deux (`entity_writer.dart:13`, `:220-230`) ; l'éditeur refuse une classe d'id `combat` par `construct` (`entity_descriptor.dart:645`, `entity_validator.dart:600-610`).
- **Pas de lecteur Flame** : `imagesToPreload` et `StateSyncSystem` (`state_sync_system.dart:59`) lisent toujours `classCard` (§13, 1.4).

**Trous confiés à cette tâche :** Review Focus 3 et 5 (part éditeur et donnée) ; « l'ombre dans le masque : le test des sprites livrés vérifie que l'ombre n'est pas dans le PNG de la créature », pour les héros (D12) ; les tests de l'éditeur que §9 casse (`entity_descriptor_test.dart:224-237`, `entity_draft_test.dart:83-96`, `shipped_entities_round_trip_test.dart:49`) — le dernier relit les trois `class.json` en modification et exige les six PNG sur le disque : il reste vert sans retouche.

- [ ] **Step 1 : écrire les tests rouges.**
  - `hero_data_identity_test.dart` — `base()` gagne les deux chemins de `gambler` ; trois tests :
    1. `combatSprite et combatShadow sont lus` — `'assets/data/classes/gambler/combat.png'` et `'…/combat_shadow.png'` ; et `HeroData(id: 'x', classCard: '', maxHp: 1, maxMana: 1).combatSprite == ''`.
    2. `un champ de combat absent fait echouer la lecture, nomme` — `base()..remove('combatSprite')` → `FormatException` dont le message contient `combatSprite` ; de même `combatShadow`.
    3. `deux chemins d image egaux sont refuses (A30)` — `classCard` égal à `combatSprite` (la classe d'id `combat`) → message contenant `classCard` et `combatSprite` ; `iconPath` égal à `combatShadow` → refusé aussi.
  - `entity_validator_test.dart`, à côté de `classDraftWithColor` (`:640-656`) : `une classe d id combat est refusee par le modele (A30)` — le même brouillon, `id: 'combat'`, en création → `faults.single.message` contient `le modèle refuse ce document` et `combatSprite`.
  - `referential_integrity_test.dart` : `chaque heros : sprite de combat et ombre de meme taille, rien de la creature sous son sol` — pour chaque héros du registre, les deux PNG décodés (`ui.instantiateImageCodec`) ont la même taille ; leurs alphas valent 0 ou 255 ; les rangées `H − 12` à `H − 1` de la créature sont transparentes, et celles de l'ombre portent au moins un pixel opaque (D12).
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/hero_data_identity_test.dart test/unit/content_editor/entity_validator_test.dart test/unit/referential_integrity_test.dart` → rouge.
- [ ] **Step 3 : l'export**, depuis `art_src/tools`, six commandes :
  `python export_jeu.py ../sprites/heros/paladin/paladin.aseprite ../../assets/data/classes/paladin/combat.png --calques Créature --taille 238x346`
  `python export_jeu.py ../sprites/heros/paladin/paladin.aseprite ../../assets/data/classes/paladin/combat_shadow.png --calques Ombre --taille 238x346`
  et de même pour `mage` (`229x346`) et `berserker` (`233x346`). Sortie attendue : `exportés :` / `  Créature` (ou `  Ombre`) / `laissés :` / `  Ombre` (ou `  Créature`) / `<cible> : <L>x346`, code 0. Les dossiers des classes sont déjà déclarés (`pubspec.yaml:47-52`) : `dart run tool/sync_assets.dart --check` → code 0, `pubspec.yaml` inchangé.
- [ ] **Step 4 : implémenter** `HeroData`, les trois `class.json`, les deux emplacements de l'éditeur.
- [ ] **Step 5 : réécrire ce que la donnée neuve casse**, chaque fois sur la même raison qu'avant :
  - les JSON de classe des tests gagnent les deux chemins de leur classe : `fixtures.dart` (`fixtureHero`, `fixtureConvertingHero`), `might_target_test.dart` (`classJson`), `stat_rule_test.dart` (`heroJson` — sans quoi `:165-172` passerait sur l'absence de `combatSprite`) ;
  - les ensemencements de classe en modification posent `combat.png` et `combat_shadow.png` à côté de `<id>.png` : `entity_validator_test.dart:690-691` (`seedClassWithTwoSignatures`) et `:1098-1099` (`barde`), `content_editor_screen_test.dart:951-952` (`mage`) — les trois seuls `File('$root/assets/data/classes/<id>/<id>.png')` suivis d'une écriture dans `test/` (relevé le 29/11) ; un autre test qui rougirait sur `image absente : …/combat.png` reçoit le même ensemencement ;
  - `entity_draft_test.dart:80-109` : pour une catégorie à images obligatoires, **chacune** vaut `imagePathOf('entite_de_test', clé)` et elles sont les dernières clés de `compose()`, dans l'ordre de `imageKeys` (la classe en a trois) ;
  - `entity_descriptor_test.dart:224-232` (`la classe : classCard, combatSprite et combatShadow obligatoires, iconPath optionnel`) : `imagePathOf('gambler', 'combatSprite')` → `'assets/data/classes/gambler/combat.png'`, `combatShadow` → `'…/combat_shadow.png'`, tous deux `isComputedImage` ; le commentaire `:287` les nomme ;
  - `referential_integrity_test.dart:546-569` : `combatSprite` vaut `assets/data/classes/<id>/combat.png` et `combatShadow` `…/combat_shadow.png`, les deux fichiers existent ;
  - `asset_path_convention_test.dart:38-47` : `check('classes', 'combatSprite')` et `check('classes', 'combatShadow')` ;
  - `real_bundle_load_test.dart:87-89` : `combat.png` et `combat_shadow.png` déclarés pour les trois classes.
- [ ] **Step 6 : vérifier.** `flutter test test/unit/hero_data_identity_test.dart test/unit/content_editor test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/real_bundle_load_test.dart test/unit/class_identity_test.dart test/unit/hero_display_order_test.dart test/unit/might_target_test.dart test/unit/stat_rule_test.dart test/widget/content_editor_screen_test.dart test/unit/flame_image_prefix_test.dart` → vert, le dernier toujours à 16 images ; `git grep -n -w -e combatSprite -e combatShadow -- lib/game lib/ui` → rien ; `git diff --stat 82844357 -- assets` → les cinq marques, les six PNG, les trois `class.json` ; `dart analyze` → `No issues found!` ; `flutter test` → **2196** (2191 + 5 : 3 dans `hero_data_identity_test`, 1 dans `entity_validator_test`, 1 dans `referential_integrity_test`).
- [ ] **Step 7 : commit.** `git add` par chemin (les six PNG, les trois `class.json`, `hero_data.dart`, `entity_descriptor.dart`, les tests retouchés) ; `feat(bestiaire): le sprite de combat des heros, lu et edite sans etre dessine`.

### Task 6: La vérification finale

**Files :** aucun, sauf correction d'un écart trouvé ici, par un commit de correction au nom de la tâche fautive.

- [ ] **Step 1 : les commandes.** `dart analyze` → `No issues found!` ; supprimer `build/unit_test_assets` (PowerShell : `Remove-Item -Recurse -Force build/unit_test_assets`), puis `flutter test` → `+2196: All tests passed!` ; `dart run tool/sync_assets.dart --check` → code 0.
- [ ] **Step 2 : le jeu est identique** (spec §2.1, §13).
  - Aucune clé ARB : `git diff 82844357 -- lib/l10n` → rien ; la boucle des lecteurs de §14 (`for k in $(grep -o -E '^  "[a-zA-Z0-9_]+"' lib/l10n/app_en.arb | tr -d ' "'); do git grep -q -E "\.$k([^A-Za-z0-9_]|$)" -- lib ':!lib/l10n' || echo "$k"; done`) → ses neuf clés, `pause nextAction goldCount enemyIntents cardDescStatusPoison cardDescStatusWeakness cardDescStatusVulnerable deckMergeConfirm rarityLevel`, ni plus ni moins.
  - Aucun préchargement neuf : `git diff 82844357 -- lib/models/data/game_data_registry.dart | grep -A6 'imagesToPreload'` → aucune ligne `+` dans son corps ; `git diff --stat 82844357 -- test/unit/flame_image_prefix_test.dart test/unit/game_data_registry_preload_test.dart` → rien, et le premier rend toujours ses 16 images.
  - Aucun asset neuf à l'écran : `git grep -n -w -e tierMarks -e TierMarkCatalog -e combatSprite -e combatShadow -- lib/game lib/ui lib/tutorial` → rien ; `git grep -l -w -e SpriteMetrics -e EntityZone -e placeOnArc -e depthRanks -e BoardUnit -e statusIcons -e inspectionFactor -e handHalfWidth -e raisedHandPoses -e restingHandPoses -e hoveredHandPose -e handRetains -e handRaises -e handCancelY -e HudLayout -e hudUnitFor -e boardTopGuard -e EnemyStackLayout -e HeroOrnamentLayout -e arcBandHalfWidth -- lib` → seulement leurs fichiers de déclaration sous `lib/game/systems/`.
  - Aucune règle ni aucun état : `git diff 82844357 -- lib/game/controllers lib/game/services` → rien ; `git diff --name-only 82844357 -- lib/models` → `lib/models/data/game_data_registry.dart`, `lib/models/data/hero_data.dart`, `lib/models/data/tier_mark_data.dart`.
  - La liste fermée de `lib/` : `git diff --name-status 82844357 -- lib` → les fichiers de la carte, ni plus ni moins (`R` pour `intent_pips.dart` → `intent_texts.dart`) ; `git diff -U0 82844357 -- lib/game/heros_draft_game.dart | grep '^@@'` → les blocs de la Task 1, et eux seuls.
- [ ] **Step 3 : les contrôles de la spec qui valent pour la partie 1** (§14).
  - `git diff 82844357 -- test | grep -c '^+.*testWidgets(' || true` → `0` ;
  - `git diff 82844357 -- assets/data/patch_notes.json site` → rien ; `git diff 82844357 -- pubspec.yaml` → la ligne `- assets/data/tier_marks/` seule ;
  - `git diff --stat 82844357 -- assets` → `tier_marks/tier_{1..5}.png`, `classes/*/combat.png`, `classes/*/combat_shadow.png`, `classes/*/class.json` ; `git diff --stat 82844357 -- art_src` → `art_src/tools/export_jeu.py` seul ;
  - la partie 1 ne retire rien : `git diff --name-status 82844357 -- lib test | grep '^D'` → rien (le déménagement d'`intent_pips.dart` est un `R`) ;
  - `git status --short` → rien que `docs/.obsidian/workspace.json` ; aucun `generated_plugin*` ni `GeneratedPluginRegistrant.swift` modifié.
- [ ] **Step 4 : rendre** le total de tests (2196), la sortie de chaque contrôle des Steps 2 et 3, et, pour la vérification finale de la partie 2 (§13), **la liste des symboles de la partie 1 à donner à sa boucle** : les treize de la spec — `SpriteMetrics EntityZone placeOnArc depthRanks BoardUnit statusIcons inspectionFactor handHalfWidth raisedHandPoses restingHandPoses TierMarkCatalog combatSprite combatShadow` — et les treize que ce plan ajoute — `hoveredHandPose handRetains handRaises handCancelY HudLayout hudUnitFor boardTopGuard EnemyStackLayout HeroOrnamentLayout arcBandHalfWidth pipGap morePillRadius medallionRadius` ; les trois derniers sont des constantes de `ornament_layout.dart` qu'aucun calcul de la partie 1 ne lit, que le dessin de la partie 2 lira (la pastille, le « +N », le médaillon).
