# Étude de faisabilité, côté code : les ennemis sans fond ni cadre, en arc

*27/11/2026. Lecture seule. Code lu sur l'export de `main` (commit `3b97dbd7`, vague 2 `0.6.2` fusionnée), noté `main/` ci-dessous ; diff de la vague 3 lu par `git diff main...feat/v0.6.3-langage-des-intentions`. Maquettes : `docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html` (worktree) et ses scripts `…/maquettes/maquette_arc.py`, `maquette_barre.py`.*

---

## 0. En une page

- **Faisable, sans obstacle technique bloquant.** Flame sait tout ce qu'il faut : dessiner un sprite teinté (contour, lueur, gangue) avec un `Paint` à `ColorFilter`/`MaskFilter`, lire les pixels d'une image chargée (`Image.toByteData`) pour en tirer la boîte opaque, la ligne de sol et un masque d'appui. Aucune bibliothèque neuve, aucun shader.
- **Mais c'est une refonte du plateau, pas une retouche** : la vague 2 a construit toute la géométrie sur une fenêtre fixe de 64 × 96 au centre d'un canevas de cadre. La fenêtre est le repère de tout : la taille de la carte, son ancre, la rangée, le palier, la barre, les languettes, le contour, la gangue, le halo, les textes flottants, la fiche ouverte. Retirer la fenêtre, c'est changer ce repère partout.
- **Effort total estimé : 10 à 14 jours de développement** (en tailles S/M/L, §2), plus l'art hors code (sprites détourés de tous les ennemis livrés, trois héros détourés, cinq barres à ronce). Dans la méthode par vagues : **une vague entière**, plus lourde que la vague 2, sans doute en deux plans.
- **Environ 80 à 90 tests sur ~2 050 sont à supprimer ou à réécrire**, presque tous des tests de géométrie (palier, rangée, zones, languettes, fenêtre, fonds). La logique d'état (fiche, ciblage, survol, lecture des statuts, intentions) survit.
- **Ce qui devient mort** (§3) : les fonds de fenêtre en entier, la géométrie fenêtre/gabarit, la rangée et sa règle de palier, les languettes, le contour rectangulaire, le recadrage des anciennes peintures. **Un interrupteur n'est pas recommandé** : `CLAUDE.md` interdit le code mort, et deux mises en page vivantes doubleraient tous les tests. Git garde la vague 2 (tag `0.6.2`).
- **Deux préalables bloquants hors code** : (1) les quatre ennemis livrés dans `main` sont **d'anciennes peintures** de 1696 × 2528 avec leur fond peint (Gobelin, Orc, Slime, Squelette) — ils ne peuvent pas se poser nus sur le décor ; (2) le héros n'a qu'une illustration peinte (`classCard`), pas de sprite détouré.
- **Recouvrement avec la vague 3** : faible (quatre hunks dans `enemy_card.dart` et `heros_draft_game.dart`, contenu des panneaux d'intention). Il faut **partir de `main` après la fusion de la vague 3**, et **avant la vague 4** : la demi-place du Rat et les six cartes doivent s'écrire une seule fois, sur le placement définitif (B61, README du chantier).
- **Le deck de maquettes est périmé sur un point** : il dit « La vague 2 (0.6.2, le visuel) n'est pas commencée : rien n'est encore codé ». Elle est codée et fusionnée : changer d'avis coûte maintenant une partie de son code, ce que le deck présentait comme le risque à éviter.
- **Le plus gros angle mort des maquettes est le HUD** : elles n'en montrent aucun. La main abaissée tombe exactement sous `CombatBottomHud` (cristaux de mana et barre de PV du héros, en bas au centre), et les ennemis des bords de l'arc tombent sur la colonne des signatures (à gauche, mi-hauteur) et le bouton de fin de tour (à droite, mi-hauteur), tous deux peints par Flutter **par-dessus** Flame.

---

## 1. Aujourd'hui : qui fait quoi (état de `main`)

### 1.1. La carte d'un ennemi

`EnemyCard` (`main/lib/game/components/entities/enemy_card.dart`) est un `PositionComponent` de la taille du canevas de son cadre (`:248-254`), ancré au centre (`:258`), mis à l'échelle du palier `game.boardScale.frame` (`:54`, `:261`). Le centre du canevas **est** le centre de la fenêtre (`tierFrameFaults` refuse une fenêtre décentrée, `main/lib/services/game_data_service.dart:95-…`). Ses enfants, en pixels de cadre :

| Priorité | Enfant | Où | Code |
|:---:|:---|:---|:---|
| 0 | fond de fenêtre (`_backgroundSprite`) | la fenêtre | `enemy_card.dart:268-278` |
| 1 | la créature (`sprite`), recadrée par `creatureFitOf` | étirée dans la fenêtre 64 × 96 | `:280-293` |
| 2 | le cadre de tier (`_frameSprite`, `frames/tier_<n>.png`) | tout le canevas | `:295-301` |
| 3 | `TargetOutline` | autour de la fenêtre | `:303-304` |
| 4 / 5 | `FrostShell` / `ChargeHalo` | la fenêtre | `combat_entity.dart:365-409` |
| 6 | `StatusTabs` gauche et droite | contre le gabarit 88 × 120 | `combat_entity.dart:70-74` |
| 7 | `EnemyHealthBar` | au-dessus du gabarit | `enemy_card.dart:306-307`, `enemy_health_bar.dart:22-30` |

Les trois rectangles de référence sont des fonctions pures de `main/lib/game/systems/entity_hover.dart` : `enemyWindowRect` (`:8-13`), `enemyTemplateRect` (`:16-17`, la fenêtre + 12), `enemyZoneRect` (`:21-26`, du haut de la barre au bas du canevas). `CombatEntity` en tire `bodyLocalRect`, `anchorLocalRect` (le gabarit, « auquel s'ancrent la barre, les languettes, les textes et les effets », `combat_entity.dart:42-48`) et `windowLocalRect`.

Le filtrage (`enemy_card.dart:333-341`) : net sur un palier entier, lissé sous ×2 (B85) ; la créature lissée si c'est une ancienne peinture.

### 1.2. La règle d'échelle et la rangée (B90, B91, B93)

- `boardScaleFor` (`main/lib/game/systems/board_scale.dart:44-78`) : la cible 2,2 pixels d'écran par pixel de cadre pour 1080 de haut, plafonnée par trois rapports **tous exprimés en géométrie de fenêtre et de cadre** : la rangée de référence de six places (`referenceRowFrameWidth = 6 × 117 + 5 × 7 = 737`, `:31-32`), le bas du plus grand cadre au-dessus du héros (`frameBelowWindowCenter`, `:27`), la carte entière de la barre au bas du cadre (`barTopAboveWindowCenter`, `:21-23`). Arrondi à l'entier ≥ 2 à 10 % près (`GameConstants.enemyFrameSnapTolerance`, `game_constants.dart:100-103`). `BoardScale.creature = frame / 2` (`:16`).
- `enemyRowCenterYFor` (`board_scale.dart:84-96`) : la rangée à 0,21 de la hauteur, descendue pour garder le haut des barres sous 56 px (B93).
- `placeRow` (`main/lib/game/systems/enemy_row.dart:32-68`) : des centres sur une **ligne droite**, une place de 117 pixels de cadre (gabarit + une languette, B91, `:20-26`), un écart de 7 à 122, calés au pixel physique. L'écart est déjà un paramètre par place (`RowSlot.gap`, `:8-13`) : c'est la porte prévue pour la demi-place du Rat (« deux places à écart serré », `test/unit/enemy_row_test.dart:114-135`).
- `LayoutSystem.repositionEnemies` (`main/lib/game/systems/layout_system.dart:106-137`) applique : `enemyCards[i].place(Vector2(centers[i], rowY))`.
- `HerosDraftGame.onGameResize` (`main/lib/game/heros_draft_game.dart:451-473`) calcule le palier avant de redescendre la taille, avec pour plancher le haut de la carte du héros (`:457-460`).

### 1.3. La fiche ouverte (B40, B79, B84, B89)

Dans `EnemyCard` : `baseScale` doublé (`GameConstants.inspectionScale = 2.0`, `game_constants.dart:30`), descente qui garde le haut de la barre (`_inspectionDrop`, `enemy_card.dart:110-111`, « 77 pixels de cadre par palier »), décalage horizontal pour tenir dans l'écran (`inspectionShift`, `enemy_row.dart:82-97`, appelé `enemy_card.dart:119-133`), rectangle émis vers Flutter (`inspectionRect`/`_openRect`, `:192-211`) que `EnemySheetPanel` lit pour poser son cadre à côté (`main/lib/ui/widgets/hud/enemy_sheet_panel.dart:45-48`, `SheetPlacement.topLeftFor`, `enemy_sheet_view.dart:110-137`). L'état (ouvrir, garder, remplacer, fermer, pointeur retenu) vit dans `HerosDraftGame` (`heros_draft_game.dart:590-712`) et ne dépend pas de la géométrie.

### 1.4. Les languettes

`StatusTabs` (`main/lib/game/components/entities/status_tabs.dart`, 318 lignes) : deux languettes par carte, posées contre le gabarit (`_restX`, `:129-131`), qui se déroulent au survol (nom, valeur, durée, B14) et vers l'intérieur au bord de l'écran (`unfoldsInward`, `entity_hover.dart:32-41`, B39). Le contenu vient de `StatusReadout.of` (`main/lib/game/systems/status_readout.dart`, fonction pure, 18 tests) : **lui ne dépend d'aucune géométrie et survit tel quel**.

### 1.5. Le héros

`HeroCard` (`main/lib/game/components/entities/hero_card.dart`) : une carte de 120 × 160 (`:29-30`) à l'échelle `scaleFactor × 1,3` (`:33`, `:132`), centrée à 0,51 de la hauteur (`heros_draft_game.dart:86`, recopié en dur dans `state_sync_system.dart:61`). Le sprite est l'**illustration de classe peinte** `heroData.classCard` (1696 × 2528, `hero_data.dart:14-16`), étirée sur la carte (`hero_card.dart:138-141`). Un liseré blanc `borderInfo` (`:145-152`) qui vire cyan, et une lueur cyan rectangulaire au ciblage de soi (`:87-103`, piloté par `card_animation_system.dart:112-121`). Les mêmes languettes que l'ennemi (`:154-155`).

### 1.6. La main, l'appui, les intentions

- La main en éventail : `LayoutSystem.layoutHand` (`layout_system.dart:12-104`), centre du cercle à `size.y + R − 0,23 × size.y` (`:29-32`), soit le milieu de la carte centrale à 0,77 de la hauteur (831 px en 1080p). Le survol de la main est une fonction pure (`hand_geometry.dart`, `pickHoveredCard`) qui ne dépend pas de la hauteur.
- L'appui d'un ennemi : `CombatEntity.containsLocalPoint` lit la même zone que le survol (`combat_entity.dart:96-116`) — corps, barre, languettes. Le chevauchement de deux voisines est arbitré par l'ordre de dessin (`inDrawOrder`, `topmostWhere`, `pickHoveredEntity`, `entity_hover.dart:49-89`), utilisé par le survol (`heros_draft_game.dart:285-316`), le ciblage au doigt (`:403-406`) et le lâcher d'une carte glissée (`card_interaction_handler.dart:163-165`).
- Les intentions ne sont **pas** sur le plateau : elles sont dans le panneau Flutter en bas à droite (`combat_side_panels.dart:127-139`) et dans la fiche. La vague 3 change leur **contenu** (pastilles, phrases), pas leur place.

---

## 2. Les huit points, un par un

Tailles : **S** ≤ 1 jour, **M** 1 à 2,5 jours, **L** 3 jours et plus (développement, tests et relecture compris, hors art et hors documentation de vague).

### Point 1 — Plus de fond de fenêtre ni de cadre autour de l'ennemi

**Aujourd'hui** : `_backgroundSprite` et `_frameSprite` (`enemy_card.dart:241-243`, `:268-301`) ; le tirage du fond par `pickWindowBackground` (`main/lib/game/systems/window_background.dart:5-8`) dans `StateSyncSystem` (`state_sync_system.dart:26-27`, `:177-186`) ; les trois fonds lus par `LocationCatalog` (`main/lib/models/data/location_data.dart:24`, `:52-53`, `:103-109`) et préchargés (`location_data.dart:33`, `game_data_registry.dart:96-98`).

**Ce qui change** : la carte n'a plus de canevas de cadre. Sa taille devient celle du sprite (ou de sa boîte opaque), son ancre le **sol** de la créature (§ point 6), son contenu : la créature, la barre à ronce au-dessus, la rangée d'icônes dessous.

**Ce qui se supprime** : `window_background.dart` entier ; `windowBackground` et `_backgroundSprite` d'`EnemyCard` ; `_backgroundRandom` de `StateSyncSystem` ; `windowBackgrounds`, `_windowPattern`, `_windowNumbers` et la faute « trois fonds exactement » de `LocationCatalog` ; les trois `assets/data/locations/forest/window_<n>.png`. Coût visible nul : le compte rendu de la vague 2 note déjà que « le fond de forêt propre à chaque ennemi existe mais ne se voit pas : les peintures d'aujourd'hui le couvrent » (T21). B66 et B74 (un thème de fond par lieu) et B87 sont amendées.

**Taille : S (0,5 j).** Une suppression propre, une faute de chargement de moins.

**Risques** : la lisibilité sur un décor sombre (la Faucheuse dans le donjon) n'est plus garantie par le fond : c'est une question d'art ou de règle de dessin du décor (liseré permanent, zone claire derrière l'arc), pas de code — sauf si l'on choisit un liseré permanent calculé, qui réutiliserait le peintre de silhouette du point 7.

**Tests** : `window_background_test.dart` (3) supprimé ; `location_catalog_test.dart` : 4 à 5 des 14 (les fonds, `:35-53`, `:86-103`, `:173-190`) réécrits ; `game_data_registry_preload_test.dart` : 1 des 4 ajusté (`:104`).

### Point 2 — La marque du tier autour de la barre de PV

**Aujourd'hui** : `TierFrame` (`main/lib/models/data/tier_frame_data.dart:12-78`) = un canevas et l'offset d'une fenêtre de 64 × 96 ; `tier_frames.json` ; `frames/tier_<n>.png` ; `tierFrameFaults` (`game_data_service.dart:242-…`) vérifie que la fenêtre tient et est centrée. `EnemyHealthBar` (`enemy_health_bar.dart`, 112 lignes) : la barre, le voile d'armure, les PV, ancrés au-dessus du gabarit.

**Ce qui change** : **la table des cadres peut être gardée en changeant de sens** plutôt que supprimée. Un cadre de barre est exactement « un canevas, une fenêtre transparente au centre » — la fenêtre devient la barre (88 × 13 ou 14 pixels de cadre ; `maquette_barre.py:26` prend `BAR = (88, 14)`). Le modèle, son chargeur, son contrôle de centrage et son fixture survivent ; ce qui change : les constantes `enemyWindowWidth/Height` deviennent celles de la barre, les canevas des cinq tiers sont redessinés (plus larges que hauts), et le nom (`windowX/Y` → `barX/Y`). La barre et sa ronce deviennent **un seul composant** (`EnemyHealthBar` qui porte le sprite de la ronce en dessous d'elle), à l'échelle des pixels de cadre (×2 en 1080p, comme aujourd'hui), posé **au-dessus de la tête** de la créature.

**Ce qui se supprime** : le cadre autour de la créature, et la contrainte B77 « la marque du tier tient dans les 12 pixels au-dessus de la fenêtre ».

**Taille : M (1 à 1,5 j)**, hors art : les cinq images de barre à produire (`frame_tier.py` avec la barre pour fenêtre, ce que `maquette_barre.py:31-41` fait déjà en maquette).

**Risques** :
- **La hauteur de la barre au-dessus d'un sprite haut** : la maquette pose la barre au-dessus de la **boîte opaque** de la créature, pas de son canevas (`maquette_arc.py:72-73`). Pour la Faucheuse, la faux dépasse le crâne : la barre monte au-dessus de la lame (question ouverte du deck : « barre au-dessus du corps et arme derrière »). Le code doit donc connaître un **point d'ancrage de la barre** par sprite : calculé (haut de la boîte opaque) ou déclaré dans `enemy.json`. Voir §5, Q5.
- Au centre de l'arc, la ronce du Kobold « touche presque le haut de l'écran » (deck, étape 4) : il faut un garde-fou comme B93 (le haut de la barre sous 56 px), qui contraindra le palier ou l'arc.
- La largeur de la barre ne suit plus la créature : un Slime de 136 px de haut sous une barre de 176 px (88 × 2) avec sa ronce de tier 5, ou une Faucheuse large, restent à juger à l'œil.

**Tests** : `tier_frames_test.dart` (9) : la structure tient, les nombres changent ; 2 à 3 réécrits (`:116-160`, les cadres livrés et leur fenêtre transparente). `tier_frame_fixture.dart` : nouvelles géométries.

### Point 3 — Les statuts en rangée d'icônes sous les pieds

**Aujourd'hui** : `StatusTabs` (318 lignes), deux par carte, survol qui déroule, `unfoldsInward`, zone d'appui qui inclut les languettes (A17), recouvrement de deux languettes voisines arbitré par l'ordre de dessin (B91).

**Ce qui change** : un composant neuf (une `StatusRow`) : les icônes et leurs valeurs, bonus à gauche en vert, malus à droite en rouge, centrés sous le sol (`maquette_barre.py:117-149` : pas de 26 pixels de cadre par icône, 8 d'écart entre les deux groupes). `StatusReadout` fournit déjà tout (émoji, valeur au repos, ton, titre, sous-titre). La mise en ligne (largeur, retour à la ligne au-delà de N icônes) s'écrit en **fonction pure** sous `lib/game/systems/`, testable.

**Ce qui se supprime** : `status_tabs.dart` entier, `unfoldsInward`, `setHovered` et ses déroulés (`combat_entity.dart:118-149`), `priorityEntityHovered` (la carte survolée n'a plus rien à dérouler par-dessus ses voisines), `GameConstants.statusTab*` et `enemySlotTabWidth` (`game_constants.dart:70-76`).

**Taille : M (1,5 j)**, plus ce qu'implique la réponse sur le détail au survol (Q8).

**Risques** :
- **Le détail au survol disparaît** : aujourd'hui, à la souris, le déroulé donne nom, valeur et durée sans ouvrir la fiche (B14). Une rangée d'icônes sans boîte n'a pas de déroulé. Il faut décider ce qui le remplace : une infobulle par icône (un petit composant Flame, et un survol par icône, donc une zone par icône), ou rien (la fiche au toucher, comme au doigt aujourd'hui).
- **Beaucoup de statuts** : la maquette en tient quatre ; au-delà de six, la ligne déborde la place d'un ennemi (question ouverte du deck). Avec les tiers 4-5 (charges + bonus + altérations), c'est atteignable.
- **La rangée tombe dans la scène** : sous les ennemis des bords (sol à y ≈ 558 en 1080p), elle reste au-dessus du héros ; sous l'ennemi du centre (sol à y ≈ 390), elle passe au-dessus de la tête du héros (sommet à ≈ 532) : à vérifier qu'elle ne la touche pas quand elle passe sur deux lignes.

**Tests** : `combat_tap_forwarding_test.dart` (4) réécrit en entier ; `entity_hover_test.dart` : les tests de languettes (`:27-42`, `:70-126`, `:154-167`, `:176-222`), soit 8 à 9 des 19, supprimés. `status_readout_test.dart` (18) intact. Une poignée de tests neufs pour la mise en ligne.

### Point 4 — Le héros sans fond ni fenêtre

**Aujourd'hui** : §1.5.

**Ce qui change** :
- **Une donnée neuve** : le sprite de combat détouré de chaque classe. `classCard` reste l'illustration des écrans de sélection, de stats, de l'éditeur ; il faut un champ (par exemple `combatSprite`, fichier `classes/<id>/combat.png`) dans `class.json`, `HeroData` (`hero_data.dart`), le préchargement (`game_data_registry.dart:96`), le descripteur de l'éditeur de contenu (`entity_descriptor.dart:626`), et la convention de nommage des assets si elle l'exige. Trois images à produire (paladin, mage, berserker) ; la maquette a détouré le paladin par `comfy_masque.py`.
- `HeroCard` : la taille suit le rapport de l'image (aujourd'hui l'illustration est légèrement étirée, 0,67 contre 0,75), l'ancre passe au sol, la hauteur reste 268 px en 1080p (`160 × 1,35 × 1,3 ≈ 281` aujourd'hui), le pied descend (≈ 0,74 de la hauteur dans la maquette, `HERO_FEET = 800`, contre un centre à 0,51 aujourd'hui).
- `borderInfo` et la lueur rectangulaire disparaissent ; la surbrillance de soi passe par le peintre de silhouette (point 7). Les languettes du héros deviennent la même rangée d'icônes.

**Taille : S à M (1 j)**, hors art.

**Risques** : la position du héros fixe aussi le plancher du palier ennemi (`heros_draft_game.dart:457-460`) : elle est liée au point 6. Le doublon `0.51` de `state_sync_system.dart:61` est à supprimer au passage. Le Feu du héros (`FireBurst`, rayon `1,5 × size.x × scale.x`, `hero_card.dart:211-216`) et l'icône de buff (`:259-267`) s'ancrent sur la taille de la carte : à rebrancher sur la silhouette.

**Tests** : aucun test unitaire ne couvre `HeroCard` (D77) ; un test de chargement pour le champ neuf (`hero_data_identity_test` ou voisin).

### Point 5 — La main abaissée au bas de l'écran

**Aujourd'hui** : `layout_system.dart:29-32` (0,23), la carte focalisée levée de 60 (`:53`), l'agrandissement du survol 1,2 (`game_constants.dart:41`).

**Ce qui change dans Flame** : une constante (0,23 → ≈ 0,12 : la maquette pose le centre de la carte du milieu à 952 sur 1080, `maquette_arc.py:19`), et probablement une levée au survol (une carte agrandie au bord bas sort de l'écran). Les points de lancer des cartes (`card_animator.dart:219`, `:269`, à 0,45 de la hauteur) restent plausibles.

**Ce qui change dans Flutter — le vrai coût** : `CombatBottomHud` (`combat_bottom_hud.dart:41-46`) occupe le bas de l'écran au centre, 52 % de la largeur, 88 à 140 px de haut : cristaux de mana **et barre de PV du héros**. La main abaissée passe exactement dessous (le HUD Flutter est peint par-dessus le `GameWidget`, `game_screen.dart:599-604`). Il faut déplacer ce HUD : la barre de PV du héros au-dessus de sa tête, comme les ennemis (le composant de barre est déjà là), et le mana ailleurs. C'est une décision d'interface (Q2), pas un détail.

**Taille : S (0,5 j) pour Flame ; M (1 à 2 j) avec le déplacement du HUD.**

**Tests** : `hand_geometry_test.dart` (12) intact ; rien d'autre (la mise en page de la main n'a pas de test, et D77 exclut les tests d'écran).

### Point 6 — Ennemis deux fois plus grands, en arc autour du héros

C'est le cœur du coût.

**Aujourd'hui** : §1.2 — palier, rangée droite, tout en pixels de cadre autour d'une fenêtre fixe.

**Ce qui change** :

1. **Deux échelles au lieu d'une.** Les ornements (barre, ronce, icônes, textes) gardent l'échelle des pixels de cadre (×2 en 1080p, net, la règle B90/B91 d'arrondi à 10 % peut rester). La créature a sa propre échelle : **1 pixel d'écran par pixel d'art en 1080p** (la grille fine ×1). Coïncidence utile : c'est déjà `BoardScale.creature = frame / 2` (`board_scale.dart:16`) — un sprite livré au double de la résolution d'aujourd'hui (≈ 256 × 384 au lieu de 128 × 192) s'affiche « deux fois plus grand » sans rien changer à ce rapport. **Mais** dès que le palier est impair (×3 en 1440p, B91), la créature tombe à 1,5 pixel d'écran par pixel d'art : des pixels inégaux, ce que la grille fine voulait éviter. La règle d'échelle de la créature est à redécider (Q4).
2. **Le placement en arc**, fonction pure qui remplace `placeRow`, `rowCenterYFor`, `enemyRowCenterYFor` : les pieds sur une ellipse centrée au-dessus du héros. La maquette : centre (960, 690), demi-axes 760 × 300, angles −64°, −32°, 0, 32°, 64° (`maquette_arc.py:16-18`, `:57-59`), soit des pieds à x = 277, 557, 960, 1363, 1643 et y = 558, 436, 390, 436, 558 en 1080p ; le deck dit l'arc retenu « un peu aplati, +20 au centre, +36 aux bords ». À exprimer en parts de l'écran ou en unités du palier, pour 720p, 1440p, 16:10, 4K et la fenêtre maximisée.
3. **L'ordre de dessin par profondeur** : le plus lointain (le plus haut) d'abord (`maquette_arc.py:60`). Aujourd'hui tous les ennemis ont la priorité 0 et l'ordre d'ajout ; il faut une priorité de profondeur. `inDrawOrder` et `topmostWhere` savent déjà arbitrer un chevauchement par priorité : ils restent.
4. **L'ancre au sol et les métriques du sprite.** Le composant s'ancre aux pieds. Il faut, par sprite : la boîte opaque (pour la barre, les textes, le contour), la ligne de sol (pour l'ancre), et un masque d'appui (point 7). Calculables au chargement depuis l'alpha de l'image (fonction pure sur des octets, testable), ou déclarés dans `enemy.json` (Q5). La maquette prend une ligne de sol fixe, 183 sur 192 (`maquette_arc.py:66`), ce qui ne vaut que pour la grille d'aujourd'hui.
5. **Le palier réécrit** : `boardScaleFor` garde sa mécanique de cible et d'arrondi, mais ses trois plafonds (`board_scale.dart:49-63`) deviennent ceux de l'arc : l'arc et ses sprites les plus larges dans la largeur, la barre la plus haute (centre de l'arc) sous la barre du haut, les pieds des bords au-dessus de la tête du héros, la tête du héros au-dessus de la main.
6. **Tout ce qui s'ancrait au gabarit** se rebranche sur la silhouette (boîte opaque) : textes flottants (`combat_entity.dart:352`, `:487`, `:497`, `:518-525` ; `enemy_card.dart:456`, `:485`), particules au centre (`combat_entity.dart:239`, qui prend `position`, aujourd'hui le centre de la fenêtre et demain les pieds), la boule et l'éclair du Feu (`combat_visual_system.dart:53-54`, `:61-62`, `:73-74`), l'entaille du coup (`card_animator.dart:305-306`, `:314-315`), le point visé par les cartes (`card_animator.dart:220`, `:271`). Il faut des accesseurs explicites (sommet, centre du corps, sol) au lieu de `position` et `anchorLocalRect`. Une dizaine de sites, mécaniques mais nombreux.
7. **Les réactions aux coups** (`combat_entity.dart:156-235`) mettent à l'échelle autour de l'ancre : au sol, le sursaut ×1,22 et la mort (`ScaleEffect` vers 0, `heros_draft_game.dart:542-551`, `state_sync_system.dart:119-128`) se feront depuis les pieds — un changement de sensation, peut-être meilleur, à voir.
8. **La fiche ouverte** (§1.3) : doubler une Faucheuse de 366 px donne 732 px — la moitié haute de l'écran entier. Garder B79/B84 tel quel n'a plus de sens ; selon la réponse (Q7), soit la fiche n'agrandit plus (on supprime `inspectionScale`, `_inspectionDrop`, `inspectionShift`, la descente, une bonne part de `animateInspection` : une simplification nette), soit elle agrandit moins et il faut un recadrage vertical en plus du décalage horizontal de B89.

**Ce qui se supprime** : `RowSlot`, `slotOf`, `enemySlotWidth`, `placeRow`, `rowCenterYFor` (`enemy_row.dart`), `barTopAboveWindowCenter`, `frameBelowWindowCenter`, `referenceRowFrameWidth`, `enemyRowCenterYFor` (`board_scale.dart`), les constantes `enemyRow*`, `enemyTemplate*` (`game_constants.dart:59-90`), `bodyLocalRect`/`anchorLocalRect`/`windowLocalRect` dans leur sens actuel ; selon Q7, `inspectionShift` et la descente.

**Taille : L (3,5 à 4,5 j).**

**Risques** :
- **Six ennemis** (B30, la vague 4) : l'arc maquetté en tient cinq. Six angles répartis sur ±64° laissent aux bords un écart de pieds d'environ 210 px en 1080p (x = 277, 488, 792, 1128, 1432, 1643) pour des sprites de 200 à 300 px de large : ils se recouvrent. Il faut une règle selon le nombre (resserrer, aplatir, deux rangs) et selon les largeurs réelles, pas des angles fixes (Q3).
- **La demi-place du Rat** (B28, B72 « sa demi-place se lit par un écart plus serré ») : deux rats sur une même place de l'arc, côte à côte le long de la tangente. Le paramètre d'écart par place de `RowSlot.gap` se transpose ; la règle reste à écrire, une seule fois, sur l'arc.
- **Le chevauchement des grands sprites** : au centre, les ailes du Kobold et les voisins à ±32° (403 px entre pieds) se touchent presque ; entre ±32° et ±64° (280 px), les sprites larges se recouvrent déjà dans la maquette (la Faucheuse passe sur le Squelette). L'appui doit suivre ce qui se voit (point 7).
- **Le HUD latéral** : les ennemis des bords (pieds à x ≈ 277 et 1643, corps de y ≈ 200 à 558) tombent sur la colonne des signatures (à gauche, à mi-hauteur, tuiles de 220 px, `signature_bar.dart:101`, `:610`) et sur le bouton de fin de tour et ses avertissements (à droite, `top: H/2 − 85`, `turn_control_panel.dart:44-46`, `:130-132`). Flutter peint et prend l'appui par-dessus Flame : des ennemis à moitié cachés et inatteignables. La maquette ne montre pas ce HUD.
- **La taille du héros face aux ennemis** : le Kobold fait plus d'une fois et demie sa hauteur (deck, « ce qui reste à trancher »).

**Tests** : `board_scale_test.dart` (21) presque entièrement réécrit (les valeurs attendues viennent toutes de la rangée de 737 et du cadre de tier 5) ; `enemy_row_test.dart` (21) : 14 réécrits pour l'arc, 7 (`inspectionShift`, `:152-…`) supprimés ou réécrits selon Q7 ; `heros_draft_game_targeting_test.dart` (30) : l'assistant `_enemy` change de constructeur (toute la mise en place), 4 à 6 tests de géométrie réécrits (`:127-145` le palier en 1280 × 800, `:147-152` le canevas du tier 3, `:432-447` le décalage B89, la boucle `:468-483` « la carte ouverte au double, descente de 77 × palier » sur les cinq tiers), les ~24 tests d'état de la fiche et du ciblage survivent. Des tests neufs : l'arc (1 à 6 ennemis, demi-place, profondeur, calage au pixel), le palier neuf, les métriques d'un sprite.

### Point 7 — Le ciblage sur la silhouette

**Aujourd'hui** : `TargetOutline` (`target_outline.dart`, 76 lignes) trace un rectangle à l'extérieur de la fenêtre et une lueur rectangulaire floue ; `FrostShell` (`frost_shell.dart`) et `ChargeHalo` (`charge_halo.dart`) dessinent eux aussi des rectangles sur la fenêtre ; le héros a sa lueur rectangulaire (`hero_card.dart:87-103`).

**Ce qui change** : **un seul peintre de silhouette**, réutilisé cinq fois : contour cyan (cible possible), ambre avec halo (choisi, fiche ouverte), flash cyan d'un coup sur l'armure (`flashArmorHit`, `enemy_card.dart:413`), halo jaune de la Foudre chargée, gangue de gel, surbrillance du héros. En Flame : redessiner le sprite teinté (`Paint()..colorFilter = ColorFilter.mode(couleur, BlendMode.srcIn)`) décalé dans les huit directions pour un contour net de 2 pixels, ou avec un `MaskFilter.blur` pour une lueur, puis le sprite par-dessus. Une gangue devient un voile teinté masqué par l'alpha du sprite, qui monte du bas (un `clipRect` qui grandit). Pas de shader, pas de bibliothèque. Sans test automatique (rendu, D77) : au cahier des tests manuels.

**L'appui sur un sprite transparent** : c'est le risque technique principal. Trois options :
- la boîte opaque : simple, mais dans l'arc les boîtes se recouvrent largement (ailes, faux), et le vide d'une boîte proche volerait l'appui d'un ennemi lointain bien visible derrière ;
- **le masque alpha** (recommandé) : un `Uint8List` par sprite, lu une fois au chargement (`toByteData`, ≈ 100 000 octets pour 256 × 384), dilaté de quelques pixels pour qu'une hampe de 1 à 2 pixels (la lance du Kobold, deck) reste touchable ; plus les rectangles de la barre et de la rangée d'icônes. Fonction pure testable ;
- le masque seul sans dilatation : trop dur à toucher au doigt.

La zone change de type : aujourd'hui une liste de rectangles (`zone`, `combat_entity.dart:103`, lue par `pickHoveredEntity`, qui prend `List<List<Rect>>`, `entity_hover.dart:75-89`) ; demain un prédicat. Petit remaniement de signature, les trois chemins (survol, appui, lâcher) gardant l'ordre de dessin.

**Taille : M (2 j).**

**Risques** : le contour « exclut l'ombre au sol » (deck) — si les sprites portent une ombre, il faut la séparer (calque) ou la dessiner à part ; le flou `MaskFilter` sur le web (CanvasKit) est à vérifier visuellement ; l'opacité de mort (`OpacityEffect` qui n'estompe pas les enfants, défaut connu de la vague 2) touche aussi les peintres de silhouette s'ils sont des enfants.

**Tests** : `target_outline_test.dart` (2) supprimé ; tests neufs pour le masque (dilatation, point dans la hampe, point dans le vide d'une aile, arbitrage entre deux masques par profondeur).

### Point 8 — Ce que le code doit accepter des sprites neufs

Ce point est inclus dans 6 et 7 ; isolé : **S (0,5 j)**.

- **Des tailles variables** : supprimer `creatureFitOf` et `oldSpriteRect` (`main/lib/game/systems/creature_fit.dart`, le cas 128 × 192 « neuf » et le recadrage des peintures) ; le sprite se dessine entier, à l'échelle de la créature.
- **Un sol** et **un point d'ancrage de la barre** par sprite (Q5).
- **Une silhouette** : l'alpha de l'image, lu une fois.
- **Le filtrage** : `none` sur un palier net, comme aujourd'hui ; mais si la créature n'a pas la même échelle que les ornements (Q4), le critère « net » est à calculer pour chacune.
- **La sauvegarde** : `EnemyInstance` sérialise `spritePath` (`enemy_instance.dart:102`) ; rien ne change (et les sauvegardes sont jetables avant 1.0).

**Le blocage** : les quatre `sprite.png` de `main` (Gobelin, Orc, Slime, Squelette) mesurent 1694 ou 1696 × 2528 : ce sont **d'anciennes peintures, fond compris** (B75). Aucun sprite détouré n'est livré (catalogue des ennemis : tous ❌ ou 🟡). La scène ne peut pas sortir sans eux, sauf à garder un chemin « peinture dans une fenêtre », c'est-à-dire tout l'ancien système à côté du neuf (Q1).

---

## 3. Ce que la vague 2 a construit et qui deviendrait mort

| Construit par la vague 2 | Sort | Pourquoi |
|:---|:---|:---|
| `window_background.dart`, `windowBackgrounds`, `window_<1-3>.png`, `_backgroundSprite`, `_backgroundRandom` | **Supprimer** | Plus de fenêtre ; déjà invisible aujourd'hui (T21) |
| `TierFrame`, `tier_frames.json`, `tierFrameFaults`, `frames/` | **Garder, changer de sens** | Un cadre de barre est un canevas autour d'une fenêtre-barre centrée ; images redessinées |
| `enemyWindowRect`, `enemyTemplateRect`, `enemyZoneRect`, `unfoldsInward` | Supprimer | La fenêtre et le gabarit n'existent plus |
| `inDrawOrder`, `topmostWhere`, `pickHoveredEntity` | **Garder** (signature adaptée au prédicat) | L'arbitrage par ordre de dessin vaut encore plus dans l'arc |
| `RowSlot`, `slotOf`, `placeRow`, `rowCenterYFor`, `enemyRowCenterYFor` | Remplacer par l'arc | La rangée droite disparaît ; l'idée d'un écart par place se transpose |
| `boardScaleFor` | **Réécrire ses plafonds**, garder cible et arrondi | Les plafonds sont en géométrie de fenêtre |
| `decorFitFor`, `decorSpriteFor`, `LocationCatalog` (hors fonds) | Garder | Le décor devient le fond de toute la scène |
| `inspectionShift`, `_inspectionDrop`, `inspectionScale` | Selon Q7 | Doubler un grand sprite n'a plus de sens |
| `creatureFitOf`, `oldSpriteRect` | Supprimer, sauf chemin transitoire (Q1) | Plus de fenêtre où recadrer une peinture |
| `TargetOutline` rectangulaire | Remplacer par le peintre de silhouette | B78 amendée |
| `_refreshFiltering` (B85) | Garder, étendre à deux échelles | Toujours utile sous ×2 |
| Fenêtre Windows maximisée (B86) | Garder | Indépendant |

**Un interrupteur ?** Non recommandé. `CLAUDE.md` : « No dead code, unused imports, or commented-out blocks in committed code ». Un interrupteur entre la carte et la scène laisserait, quel que soit son état, une mise en page entière inatteignable en production, et doublerait la plupart des ~80 tests de géométrie. La vague 2 est fusionnée et taguée : son code reste dans l'historique git (`d45ae32f`, PR #62), c'est là qu'on irait le rechercher. **La seule coexistence défendable** est un chemin transitoire guidé par la donnée (une peinture reconnue à sa taille garde sa fenêtre et son fond), vivant tant qu'une peinture est livrée — mais il garde la géométrie fenêtre/gabarit entière à côté de la neuve : c'est l'option la plus chère (Q1).

---

## 4. Les règles et les recouvrements

### 4.1. La séparation des couches

Tout ce qui se calcule s'écrit comme la vague 2 l'a fait, en fonctions pures sous `lib/game/systems/` (des nombres en entrée, un résultat en sortie, aucun composant) : l'arc, le palier, les métriques d'un sprite tirées de ses octets, le masque et son test d'appui, la mise en ligne des icônes. Les composants Flame ne font que dessiner et reçoivent ces résultats ; ils ne lisent aucun provider (le jeu reçoit déjà `chargeCatalog`, `tierFrames`, `location` par injection, `heros_draft_game.dart:114-126`). La lecture des octets d'une image est une entrée-sortie du rendu : elle a sa place dans le jeu (un petit cache par chemin, à côté de `images`), l'analyse, elle, est pure. Si les métriques sont déclarées dans `enemy.json` plutôt que calculées (Q5), elles passent par `EnemyData` et le chargeur comme toute donnée, et l'éditeur de contenu doit les connaître.

### 4.2. Le recouvrement avec la vague 3

`git diff --stat main...feat/v0.6.3-langage-des-intentions` : 89 fichiers. Ceux que la refonte touche aussi :

| Fichier | Ce que la vague 3 y change | Risque |
|:---|:---|:---|
| `lib/game/components/entities/enemy_card.dart` | l'import `enemy_intent` → `enemy_action` ; retire `currentIntent`, `effectiveIntent`, `skipsAction` (`:41-43`) ; `buffAnimation(IntentType)` → `buffAnimation(EnemyActionCue)` (`:453-456`) | Faible en lignes, mais la refonte réécrit ce fichier : la rebaser sur la vague 3 |
| `lib/game/heros_draft_game.dart` | le callback `onEnemyActions` ; la boucle de la phase ennemie réécrite (`_enemyRipostePhase` → `_playEnemyPhase`, `:734-786`) | Faible : la refonte touche `onGameResize`, le survol, la fiche, pas la phase ennemie |
| `lib/ui/screens/game_screen.dart` | une ligne (`onEnemyActions`) | Nul, sauf si le HUD bas est déplacé (Q2) : conflit de voisinage possible |
| `lib/ui/widgets/hud/enemy_intents_panel.dart`, `enemy_sheet_view.dart`, `intent_pips.dart` | le contenu des intentions | Nul pour le plateau ; `SheetPlacement` est dans `enemy_sheet_view.dart` mais la vague 3 n'y touche pas |
| `test/unit/heros_draft_game_targeting_test.dart` | une ligne dans la construction du jeu | Faible |
| `test/unit/tier_frames_test.dart` | le JSON d'un ennemi de fixture (`intents` en effets) | Faible, même fichier que le point 2 |

**Conclusion** : aucun conflit de fond, mais deux fichiers centraux en commun. **Partir de `main` après la fusion de la vague 3.**

### 4.3. Le tutoriel

`tutorial_combat_overview_widget.dart:381-…` dessine en Flutter une « carte » d'ennemi (barre de PV au-dessus d'un corps de carte) : une illustration qui deviendrait fausse. Hors calcul, à reprendre à la main ; à noter dans la spec (§7 de chaque spec de vague).

---

## 5. Les questions que le code ne tranche pas (pour le propriétaire)

1. **Les quatre ennemis livrés sont d'anciennes peintures.** La scène attend-elle leurs sprites détourés (dont l'Orc, que le catalogue ne prévoit qu'au tier 3, vague 6), les détoure-t-on vite par masque comme le paladin de la maquette, ou garde-t-on un chemin transitoire « peinture dans sa fenêtre » (le plus cher, §3) ?
2. **Où vont le mana et la barre de PV du héros**, que la main abaissée recouvre (`CombatBottomHud`) ? La barre au-dessus de la tête du héros, comme les ennemis ? Et la colonne des signatures et le bouton de fin de tour, que les ennemis des bords de l'arc recouvrent : se déplacent-ils, ou l'arc se resserre-t-il pour les éviter ?
3. **La règle de placement selon le nombre d'ennemis** : un à six (B30), la demi-place du Rat (B28), la meute qui compte pour deux (vague 5, B21). Resserrer l'arc, l'aplatir, deux rangs ? Des angles fixes ou des places proportionnelles aux largeurs réelles ?
4. **L'échelle de la créature hors du 1080p** : la grille fine vise 1 pixel d'écran par pixel d'art en 1080p. En 1440p, le palier des ornements est ×3 (B91) et la créature tomberait à 1,5 : pixels inégaux, lissage, ou palier propre à la créature (×1 en 1440p, donc plus petite ; ×2 en 4K) ? B72 est à réécrire pour les créatures (le deck le dit).
5. **Le sol et l'ancrage de la barre** : calculés depuis l'alpha (le pixel opaque le plus bas, le plus haut), ou déclarés dans `enemy.json` ? Et pour une arme haute (la faux) : la barre au-dessus de l'arme ou au-dessus du corps, l'arme passant derrière ?
6. **L'appui** : pixel près (masque dilaté de quelques pixels) ou boîte opaque ? Dans un recouvrement, le plus proche gagne-t-il toujours (ordre de dessin) ?
7. **La fiche ouverte** : agrandit-elle encore l'ennemi (×2 de B79/B84 impossible pour un sprite de 366 px), moins (×1,5 ?), ou plus du tout (le voile, le contour ambre et le panneau suffisent) ? La réponse supprime ou garde `inspectionShift`, la descente, B40 et B89.
8. **Le détail des statuts au survol** (B14) : une infobulle par icône, ou plus rien hors de la fiche ? Et au-delà de quatre à six icônes : deux lignes, icônes resserrées, icônes plus petites ?
9. **Le survol d'un ennemi** : faut-il encore le faire passer par-dessus ses voisins (aujourd'hui pour dérouler ses languettes), au risque de casser la profondeur de l'arc ?
10. **Le héros** : un sprite de combat par classe (paladin, mage, berserker) : détourage de l'illustration actuelle ou vrai sprite en pixel art ? À quelle échelle face aux ennemis agrandis ?
11. **Les réactions aux coups et la mort depuis les pieds** (sursaut, rétrécissement vers le sol) : acceptées telles quelles, ou un autre point d'ancrage pour les effets (le centre du corps) ?
12. **Où se place la refonte dans le programme** : une vague neuve entre la vague 3 et le tier 1 (qui décale `0.6.4` à `0.7.0`), ou un préalable de la vague 4 ? B61 et le README demandent que la demi-place et les six cartes s'écrivent une seule fois, sur le placement définitif : la scène doit passer avant elles.
13. **Les décisions amendées** à écrire au cadrage : B66, B72, B73, B74, B77, B78, B79, B81/B82 (la ronce sur la barre), B84, B85, B87, B89, B90, B91, B92, B93, B14, B39, B40.

---

## 6. Conclusion

**Faisabilité : bonne.** Aucune limite de Flame ni de Flutter ; la vague 2 a écrit sa géométrie en fonctions pures, ce qui rend la réécriture localisée et testable ; l'état (fiche, ciblage, survol, statuts lus, intentions) ne bouge presque pas. Le coût n'est pas technique : c'est l'étendue (le repère de toute la géométrie change) et les décisions d'interface que les maquettes n'ont pas montrées (le HUD).

**Effort total : 10 à 14 jours de développement**, soit :

| Point | Taille | Jours |
|:---|:---:|---:|
| 1 Fond de fenêtre retiré | S | 0,5 |
| 2 Ronce sur la barre | M | 1 à 1,5 |
| 3 Rangée d'icônes | M | 1,5 à 2 |
| 4 Héros détouré | S-M | 1 |
| 5 Main abaissée (+ HUD bas déplacé) | S (+M) | 0,5 (+1 à 2) |
| 6 Arc, deux échelles, ancres | L | 3,5 à 4,5 |
| 7 Silhouette et appui au masque | M | 2 |
| 8 Sprites libres | S | inclus |
| Tests manuels, documentation de vague | — | 1 |

Hors code : les sprites détourés de tous les ennemis livrés, trois héros, cinq barres à ronce.

**L'ordre de travail le plus propre** :

1. Trancher les questions 1 à 7 sur maquettes (avec le HUD cette fois, et un arc de six), écrire les décisions B au cadrage.
2. Attendre la fusion de la vague 3 dans `main` ; ouvrir une branche de vague depuis là.
3. **Les fonctions pures d'abord**, avec leurs tests : métriques d'un sprite (boîte, sol, masque dilaté), arc (1 à 6, demi-place, profondeur), palier à deux échelles, mise en ligne des icônes. Aucun rendu ne change encore.
4. **La donnée** : `TierFrame` en cadre de barre, `combatSprite` du héros, suppression des fonds de fenêtre et de `creatureFitOf` (avec les sprites détourés livrés).
5. **Le peintre de silhouette** (contour, lueur, gangue, halo, surbrillance du héros) et l'appui au masque, sur les composants existants.
6. **La recomposition d'`EnemyCard` et de `HeroCard`** : ancre au sol, barre à ronce au-dessus, rangée d'icônes dessous ; suppression de `StatusTabs` ; rebranchement des textes et effets sur la silhouette.
7. **`LayoutSystem`** : l'arc à la place de la rangée, la main abaissée ; la fiche selon Q7.
8. **Le HUD Flutter** selon Q2.
9. Coup d'œil dans le jeu lancé (1080p, 720p, 1440p, 2880 × 1800, six ennemis par le menu de debug), cahier des tests manuels, note de version, mémoire.

Les étapes 3 et 4 peuvent former un premier plan sans effet visible ; 5 à 8 un second, qui bascule l'écran d'un coup.
