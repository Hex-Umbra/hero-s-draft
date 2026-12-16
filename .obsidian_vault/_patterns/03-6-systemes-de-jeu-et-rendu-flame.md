### 3.6. Systèmes de Jeu et Rendu Flame (`lib/game/systems/`)

Afin de décomposer la classe monolithique de rendu `HerosDraftGame`, ses tâches de synchronisation et de gestion d'animations/visuels de combat ont été isolées dans des composants de systèmes autonomes enregistrés auprès de Flame :

- **`StateSyncSystem`** (`state_sync_system.dart`) :
  - Composant gérant la réception et l'application synchrone séquentielle des états Riverpod (`RunState`, `DeckState`, `CombatState`) sur le thread Flame.
  - **Vague 3 bis, la mise en scène** (fusionnée dans `main` le 2026-11-30 par la PR #64 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : il n'est ajouté qu'après le chargement des images et des métriques des sprites ; les états poussés avant reçus par `HerosDraftGame` lui sont remis à sa création (S10). Il fait naître le héros sur son sprite de combat, à ses pieds (`heroFeet`), et chaque ennemi avec la marque de son tier (un tier sans marque lève une `StateError`) ; plus de fond de fenêtre tiré ; la run morte ferme toute fiche ; chaque état de run relit les médaillons.
  - Évite les collisions d'états graphiques en sérialisant l'application des données Riverpod pendant les phases critiques d'animations ou de transitions.
  - **Vague 5 du bestiaire** (fusionnée dans `main` le 2026-12-04 par la PR #67 — [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)) : il **réordonne `game.enemyCards` sur l'ordre de `state.enemies`** (`arcOrder`) avant `repositionEnemies` ; une carte neuve n'est plus seulement ajoutée en fin de liste : un invoqué paraît contre son invocateur, et le voisinage du Feu est celui que le joueur voit.
- **`CardAnimationSystem`** (`card_animation_system.dart`) :
  - Gère les animations physiques et graphiques des cartes en main (effets visuels de zoom, d'inclinaison dynamique/tilt au drag, de translation de pioche, de tremblements de mana insuffisant).
  - Centralise l'état visuel du survol (`hover`) et de focalisation : au survol, seule la `ScaleEffect` est retirée puis remise (`_scaleForHover`, `cardHoverScale` = 1,2). Quelle carte est survolée, c'est l'arbitre `HerosDraftGame.refreshHover` qui le décide ([ADR-119](../_adr/ADR-119-les-corrections-de-fin-de-vague-8.md)).
  - **Vague 3 bis, la mise en scène** (fusionnée dans `main` le 2026-11-30 par la PR #64 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : la carte survolée ne grossit plus sur place, inclinée ; elle rejoint sa pose de `HandFrame` en 0,1 s — déplacement, angle et échelle (`_moveToPose`, la pose survolée : 60·u plus haut, droite, ×1,2) ; une carte quittée revient à la sienne, remontée ou au repos ([`_patterns/05-6`](05-6-layout-de-main-en-arc.md)).
- **`CombatVisualSystem`** (`combat_visual_system.dart`) :
  - Gère le tracé des effets graphiques de combat, notamment la ligne de ciblage Bézier quadratique réactive et texturée (`TargetingLine`).
  - Gère l'apparition d'effets visuels lors des résolutions de dégâts ou d'utilisation de compétences (flashes sprite, explosions de particules Canvas, dômes de bouclier). Vague 3 bis : ils partent du `bodyCenter` des entités, leur rayon sur la largeur de `silhouetteRect`, leur texte au haut de la pile (`pileTop`).
  - **`playFireWave(FireWaveReport)`** (vague 7, fusionnée dans `main` le 2026-11-18 — [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)) : anime une vague de la chaîne du Feu à partir du seul compte rendu de l'état — éclair sur chaque porteur résolu, boule de feu vers chaque voisin, retenu jusqu'à l'impact ; appelé par `StateSyncSystem` quand `CombatState.fireWaveReport` change, avant que `HerosDraftGame` demande la vague suivante ([`_patterns/05-8`](05-8-rendu-vectoriel-direct-sur-canvas-auras-senso.md) §4).
- **`LayoutSystem`** (`layout_system.dart`) :
  - Calcule dynamiquement l'agencement géométrique des cartes dans la main du joueur en arc de cercle (`layoutHand`) — depuis la vague 3 bis, sur les poses de `HerosDraftGame.handFrame()`, au repos ou remontées.
  - Gère le repositionnement automatique et adaptatif des ennemis actifs sur le board (`repositionEnemies`) selon leur nombre, six au plus depuis la vague 4 du bestiaire. **Depuis B184** (vague 5, qui amende B104 — [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11), ce nombre ne fait plus passer au côte à côte : `placeOnArc` (`arc_layout.dart`) resserre l'arc degré par degré, ajuste ses écarts quand deux voisins se touchent, et ne range côte à côte que si même l'arc ajusté ne tient pas — relu dans le code le 2026-12-04. Vague 1 du bestiaire : il est le **seul écrivain de la position d'un ennemi**, par `EnemyCard.place` (un écart relatif, descente de la fiche comprise), et relit le survol des cartes de combat après chaque replacement, le pointeur pouvant rester immobile. **Vague 2** (fusionnée dans `main` par la PR #62 — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)) : il ne calcule plus rien, il appelle `placeRow` (`enemy_row.dart`) avec les places des cadres, le palier `boardScale.frame` et le rapport de pixels, et `rowCenterYFor` ; plus de `scaleMultiplier` ni de largeur par ennemi. **Vague 3 bis, la mise en scène** (fusionnée dans `main` le 2026-11-30 par la PR #64 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : il appelle `placeOnArc` (`arc_layout.dart`) sur les étendues, la hauteur et la pile de chaque ennemi, la demi-bande de l'écran (`arcBandHalfWidth`) et la garde du haut (`boardGuard`), écrit le facteur commun `boardK`, porte les pieds à l'écran par `BoardUnit.toScreen` et pose chaque ennemi avec son rang de `depthRanks` ; `placeRow` et `rowCenterYFor` ont disparu.

**Les règles pures d'affichage du combat** (vague 1 du bestiaire, sur la branche —
[ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md)) vivent à côté de ces systèmes,
sans composant ni écran, testées seules : `ArmorVeil` (`armor_veil.dart`, le plein et la part du
voile d'armure), `StatusReadout` et `statusEmoji` (`status_readout.dart`, ce qu'une entrée de statut
ou de charge écrit et de quel côté, lu par Flame et par la fiche Flutter), `pickHoveredEntity`,
`enemyBodyRect` et `unfoldsInward` (`entity_hover.dart`, l'arbitre du survol des cartes de combat,
sur le modèle de `pickHoveredCard` dans `hand_geometry.dart`).

**Les règles pures de la vague 2** (fusionnée dans `main` par la PR #62 — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)), sans composant ni écran, testées seules : `boardScaleFor` et `BoardScale` (`board_scale.dart`, la taille du pixel de cadre qui suit celle du héros, B90 et B91, et si elle tombe juste), `placeRow`, `slotOf`, `rowCenterYFor` et `inspectionShift` (`enemy_row.dart`, la rangée, ses centres sur des pixels physiques, le décalage vers l'intérieur d'une carte ouverte au bord), `creatureFitOf` (`creature_fit.dart`, le recadrage d'un ancien sprite par la taille de son image), `decorFitFor` (`decor_fit.dart`, le décor de 640 × 360 qui couvre l'écran), `pickWindowBackground` (`window_background.dart`) et `enemyZoneRect` (`entity_hover.dart`, qui remplace `enemyBodyRect`), avec `inDrawOrder` et `topmostWhere` (la carte dessinée par-dessus reçoit survol, appui et lâcher quand deux languettes se superposent, B91). `HerosDraftGame` pose le décor de combat (`_placeDecor`) et recalcule `boardScale` à chaque `onGameResize`.

**Les règles pures de la vague 3 bis** ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) — elles remplacent, sur la branche, `board_scale.dart`, `enemy_row.dart`, `creature_fit.dart`, `window_background.dart`, `enemyZoneRect` et `unfoldsInward`), sans composant ni écran, testées seules, n'important ni Flame ni widget :

| Fichier | Ce qu'il calcule | Lu par |
|:---|:---|:---|
| `board_unit.dart` | `BoardUnit.of` : l'échelle `s` du plateau, nette quand l'entier le plus proche est à 10 % près et que l'ombre du héros garde sa marge, `heroShadowClearance` (le quart d'une carte en main, ADR-126) ; `crispAt`, `toScreen` (B105, A23) | `HerosDraftGame`, `CombatEntity`, `LayoutSystem` |
| `sprite_metrics.dart` | `SpriteMetrics.fromRgba` (boîte, sol, pieds, haut, étendues, masque), `SpriteMask.dilated`, `EntityZone` (A2, A5) | le jeu au chargement, `CombatEntity` |
| `arc_layout.dart` | `placeOnArc`, `ArcPlacement`, `depthRanks`, `arcBandHalfWidth` (B104, A6, A7) ; *vague 5* : `arcOrder`, l'ordre des cartes sur l'arc, celui de `state.enemies`, les cartes en mort différée gardant leur place relative (A20) ; *B184, aux tests de la vague 5* : quand deux voisins se touchent, `placeOnArc` garde les places extrêmes du pas, donne à chaque paire son besoin plus une part égale du reste, pieds sur l'ellipse (`_footOnEllipse`), et ne passe côte à côte que si ce reste est négatif ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11) | `LayoutSystem`, `StateSyncSystem` |
| `pack_rules.dart` *(vague 5)* | `PackRules` : `auraOf`, `livingSummonsOf`, `roleOf`, `refresh` (la Puissance de meute, le compte des invoqués et le rôle posés sur chaque instance), `canSummon`, `hasRoomToSummon` ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)) | `CombatController`, `DebugActions`, `EncounterSystem`, la condition `can_summon` |
| `phase_rules.dart`, `phase_notch.dart` *(vague 6, sur sa branche)* | `PhaseRules` : `reached` (le seuil `PV × 100 < below × PV max`, sans recul, rien à 0 PV), `settle` (le réglage d'une liste d'ennemis, que pose le setter de `state`), `shownPhase` (un passage ne se montre que sur un état vivant), `notchFractions` (les seuils devant) ; `PhaseNotch.paint`, l'encoche ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)) | `CombatController`, `EnemyCard`, `CombatHealthBar`, `SheetHealthBar` |
| `support_rules.dart` *(vague 8)* | `SupportRules` : `selectorOf`, `alliesOf` (vivants, au plateau, sans les soutiens), `strikeOf` (le plus gros coup effectif), `pick`, `targetOf` (la cible à l'annonce, seuil compris), `settle` (la cible redésignée sans seuil, que pose le setter de `state` après `PhaseRules.settle`) ([ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)) | `CombatController`, la condition `has_target` |
| `mark_rules.dart` *(vague 9)* | `MarkRules` : `byDeadline` (la plus proche d'abord, l'ordre des languettes), `shownTurns` (jamais sous 1), `countDown`, `nextDue`, `strike` (l'Armure puis les PV), `endTurn` (un ennemi, en une écriture) ([ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) | `TurnPhaseManager`, `RunController.strikeNextMark`, `HeroCard` |
| `pierce_glyph.dart` *(vague 6, sur sa branche)* | `PierceGlyph` : l'icône du coup perçant, une flèche qui traverse un bouclier, un chemin pur sur une grille de 22 ([ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)) | `Glyph.pierce`, `IntentPipChip` |
| `ornament_layout.dart` | `EnemyStackLayout` (la pile d'un ennemi, sa hauteur que lit l'arc), `HeroOrnamentLayout` (barre, paire, languettes, médaillons du héros ; *vague 9* : `countdown`, le compte à rebours de la marque à droite de la barre), `pipRects` | `EnemyCrest`, `HeroCrest`, `StatusTabs`, les médaillons |
| `inspection_fit.dart` | `inspectionFactor` : l'agrandissement d'une fiche, min(2·k, hauteur libre) (B106) | `CombatEntity` |
| `hand_geometry.dart`, `hand_frame.dart` | les poses de la main au repos, remontée et survolée, `pickHoveredCard`, `handRaises`, `handRetains`, `HandFrame` | `HerosDraftGame`, `LayoutSystem`, `CardAnimationSystem` |
| `hud_layout.dart` | `HudLayout.of`, `hudUnitFor` (`u`), `boardTopGuard` (`g`), `handHalfWidth`, `CardTooltipAnchor` (A15, D26) | `CombatHud` et ses widgets, `GameScreen`, le jeu |
| `silhouette_layers.dart` | l'ordre des canaux du peintre (B127), le rayon d'un filtre à l'écran | `SilhouetteFx` |
| `health_trail.dart` | le remplissage d'une barre et sa traîne | `CombatHealthBar` |
| `intent_texts.dart` | `IntentPips`, les pastilles et leurs textes (déménagé de `lib/ui/widgets/hud/intent_pips.dart`, A16) | `EnemyCrest`, `IntentPipChip`, `IntentTooltip`, `EnemySheetView`, le tutoriel |
| `signature_state.dart` | `signatureTileStateOf`, les cinq états d'un médaillon (A11) | `SignatureMedallion` |
| `entity_hover.dart` | `pickHoveredEntity` sur des `EntityZone`, le tiroir ouvert de la courante d'abord ; `inDrawOrder`, `topmostWhere` (A27) | l'arbitre du survol, l'appui, le lâcher |

`decorFitFor` (`decor_fit.dart`) et `StatusReadout` restent ; `StatusReadout.subtitle`, que seul le déroulé des languettes lisait, est parti.

**Les règles pures de la vague 4** (fusionnée dans `main` le 2026-12-02 par la PR #66 — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), sans composant ni écran, testées seules :

| Fichier | Ce qu'il calcule | Lu par |
|:---|:---|:---|
| `enemy_trait_rules.dart` *(nouveau)* | `EnemyTraitRules.dodgeChance`, `riposteOf`, `rolls` : la chance d'esquive d'un ennemi (0 sans trait), sa riposte, le jet d'un trait (rien sous 1 %) — un porteur gelé garde ses traits (B144) | `DamagePipeline.dodges`, `DamageEffectStrategy._strike` |
| `encounter_system.dart` | `fitsOnBoard`, `boardEntrants` (cinq places, six ennemis) ; le prix d'un effet et la place, dans `calculateCombatRating` jusqu'à la vague 7, dans `basePrice` à son lot 1 ; le prix sorti au lot 2 ([ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)), la place compte au tirage et au plateau ([`_patterns/03-1`](03-1-encountersystem-generateur-de-combats-courbes.md)) | `CombatController` (ouverture et réserve), le tirage, le debug |
| `intent_texts.dart` | `IntentPips.followVisuals` (la pastille d'un complément), `compactValue` selon le rôle de la ligne, une phrase par complément (`IntentFollow`) | les mêmes lecteurs qu'à la vague 3 bis |
| `status_readout.dart` | `StatusReadout.ofTraits` et `ofLoot`, les tons `trait` et `loot` | `EnemyCard`, `EnemySheetView` |
| `ornament_layout.dart` | `statusIcons(…, traits:)` : les traits d'abord, toujours montrés, puis altérations et bonus, les trois premiers hors « +N » (B136) | `EnemyCard` |

**Les règles pures de la vague 4 bis** (la sélection du héros, fusionnée avec elle dans `main` le 2026-12-02 par la PR #66 — [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)), testées seules ; elles servent un écran Flutter, pas le jeu Flame :

| Fichier | Ce qu'il calcule | Lu par |
|:---|:---|:---|
| `hero_selection.dart` *(nouveau)* | `HeroSelection` (l'état de l'écran : `initial`, `withHero`, `withPassive`, `toggle` → `CardToggle`, `slots`, `deck`, `isComplete`, `lotCount`), `heroStats`, `signatureKind` (B152, B155, B163) | `HeroSelectionNotifier`, les widgets de `lib/ui/widgets/hero_selection/` |
| `hero_selection_layout.dart` *(nouveau)* | `heroSceneScale` (`k`), `showsThreeColumns` (≥ 0,6, B154), `portraitScaleAt`, `widePortraitScale`, `narrowPortraitScale`, `portraitFeet`, `snapToPhysical`, `portraitRect` (B158) | `HeroSelectionScreen`, `HeroSelectionScene`, `HeroPortrait` |
| `passive_card_texts.dart` *(nouveau)* | `passiveTriggerLabel`, `passiveMasteryLine` (la flèche ou la phrase, B161), `pickCountWord` | `PassiveCard`, `HeroDeckColumn` |
| `board_unit.dart` | `nearestCrispScale` : l'entier `n ≥ 1` à 10 % près de `t`, extrait de `BoardUnit.of`, qui le lit (PO3, le combat inchangé) | `BoardUnit.of`, `portraitScaleAt` |

**Les règles pures de la vague 7 du bestiaire** (dans `main` depuis le 2026-12-09 —
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md),
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md)), testées seules :

| Fichier | Ce qu'il calcule | Lu par |
|:---|:---|:---|
| `encounter_system.dart` *(réécrit)* | le m du nœud, la récompense du nœud, les places, l'acte de tier, la courbe de vie des tiers, k, `scale`, `alone`, `compose` (sans budget depuis le lot 2, [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)) ([`_patterns/03-1`](03-1-encountersystem-generateur-de-combats-courbes.md)) | `CombatController`, le debug, le tutoriel, le journal |
| `champion_reveal.dart` *(nouveau)* | `ChampionReveal.applies`, `plan` → `ChampionRevealPlan` (`markAt`, `stopPulseAt`, `swapProgress`, `growProgress`, `scaleAt`), `drawStartIndex`, `startOrder`, `escortView` → `EscortView` : le déroulé de la sélection, sans jamais écrire l'état | `ChampionRevealGuard`, `ChampionRevealEffect`, `EnemyCard` |
| `player_agency.dart` *(nouveau)* | `canPlayerAct` : le point unique « le joueur peut agir » — tour du joueur, combat en cours, garde baissée | `GameScreen`, `HerosDraftGame.playerCanAct` |
| `arc_layout.dart`, `layout_system.dart` | `ArcEntity` porte une taille, × `champion.reveal.growScale` (1,5 depuis `735518c5`) pour le champion grandi : sa créature et son emprise sur l'arc, jamais sa pile ; `EnemySwap` (`layout_system.dart`), l'échange de la sélection entre l'ordre affiché au départ et celui de l'état | `LayoutSystem`, `ChampionRevealEffect` |
| `ornament_layout.dart` | la couronne (`championCrownSize`, `championCrownGap`, `championCrownPulse`), l'anneau d'or de la barre, l'or de la marque en une constante (`championGold`, `championGoldDark`) | `EnemyCrest`, `ChampionAura` |

