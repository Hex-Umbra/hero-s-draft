---
description: The staging (P-05 bestiary, wave 3 bis, second part of wave 3) — enemies stand bare on the location backdrop, with no window background and no tier frame (B101), the wave 2 frame data, code and images removed and only the tier mark (crest and gems, assets/data/tier_marks/, read from the manifest with no JSON) kept on the health bar; a combat entity is a sprite of two same-size PNGs, the creature and its separate shadow, anchored at its feet on the ground line, its silhouette, crown and hit mask read once from the alpha by a pure analysis (SpriteMetrics, EntityZone); one silhouette painter, SilhouetteFx, draws outline, halos, flash, shadow, creature and frost veil in the order of B127; the engine places enemies on an arc from their real width (placeOnArc, B104) and tightens it; since B184 (ADR-129, amending B104) the arc keeps its ends and adjusts its gaps when two neighbours touch, lining enemies side by side and shrinking them by one common factor only when even the adjusted arc no longer fits; one board scale s, rounded to the integer within 10% when the hero still clears the hand (B105, A23), smoothed otherwise; bar, tier mark, intent pips and three statuses stack above the silhouette (B102, B103), the hero has his bar, pair and resting tabs; both sheets enlarge the entity in place (B106, B113); the HUD has no panel (orb, seal, piles, compact top bar), signatures become Flame medallions around the hero, the hand rests half below the screen and rises on hover or touch (B108, B109, B117 to B127); one hover arbiter orders hand cards, medallions and entities; the layout rules are pure functions under lib/game/systems/ read by Flame and Flutter without mixing layers; amends ADR-123 (compositing and placement), ADR-121 and ADR-002; completes ADR-119, ADR-109 and ADR-114
---

# ADR-125 — La Mise en Scène : le Plateau sans Fond ni Cadre

### Statut

✅ Accepté — 2026-11-30 (P-05, le bestiaire ; décisions du propriétaire B94 à B117 au cadrage, §1.10,
et B118 à B127 sur la spec, §1.11, tranchées sur maquettes le 29/11). **Vague 3 bis du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), la mise en scène, seconde partie de
la vague 3, sous sa version et sur sa branche (B99) : livrée sur la branche
`feat/v0.6.3-langage-des-intentions`, en attente du test, de la PR, de la fusion et du tag du
propriétaire.** Rien n'en est dans `main`. **Testée et validée par le propriétaire le 2026-11-30
(46 sur 46) ; points 6 et 10 amendés par [ADR-126](ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md)**
(la main au repos à ×0,8, B128 ; la netteté garde sa propre marge).
[Cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1.10, §1.11) ;
[spec](../../docs/superpowers/specs/2026-11-29-p05-mise-en-scene-design.md) (arbitrages A1 à A32,
quatre tours, deux arrêts) ; plans [partie 1](../../docs/superpowers/plans/2026-11-29-p05-mise-en-scene-partie-1.md)
(D1 à D13, deux tours) et [partie 2](../../docs/superpowers/plans/2026-11-29-p05-mise-en-scene-partie-2.md)
(D1 à D26, trois tours) ; [compte rendu](../../docs/superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md)
(§1, §2 : S1 à S12). Partie 1 `782c5b79`..`856a221e`, partie 2 `77145f73`..`338fa75d`, sur la base
`82844357` ; note de version reprise pour la vague entière, `1e4db7ac`. Leurs motifs ne se recopient
pas ici.

**Amende [ADR-123](ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)** sur le compositing et
le placement — ses points 1 à 5 et 7 à 10 : plus de fond de fenêtre, de cadre, de gabarit ni de
rangée ; la zone, le contour et la fiche suivent la silhouette. Sa couture de lieu (point 6) reste,
sans les fonds de fenêtre ; son export et la fenêtre maximisée (point 11) aussi.
**Amende [ADR-121](ADR-121-l-interface-des-ennemis-en-combat.md)** : le panneau des intentions, les
languettes des ennemis et le déroulé des languettes disparaissent (B9 et B39 caduques), la fiche
agrandit l'entité sur place. **Amende [ADR-002](ADR-002-responsivite-dynamique-par-scalefactor.md)** :
le héros quitte `scaleFactor`, que gardent la main et le HUD. **Complète
[ADR-119](ADR-119-les-corrections-de-fin-de-vague-8.md)** (l'arbitre géométrique de la main, étendu aux
médaillons et aux entités), **[ADR-109](ADR-109-signatures-hors-du-deck.md)** et
**[ADR-114](ADR-114-les-evolutions-de-signature.md)** (la barre de signatures devient des médaillons et
un détail). Chacun de ces ADR ne change que de Statut.

**Fusionné dans `main` le 2026-11-30 par la PR #64** (commit de fusion `6a4e8ee1`), avec la vague 3 entière, et tagué sur ce commit le même jour ; CI de `main` verte sur `1eabd370` et release verte — constaté le 2026-12-01 à la porte d'entrée de la vague 4 ([README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §4).

**Point 5 amendé par [ADR-129](ADR-129-les-mecanismes-du-tier-2.md)**, son point 11 (B184, qui amende
B104 ; tranchée le 2026-12-04 aux tests de la vague 5, fusionnée dans `main` le
2026-12-04 par la PR #67, taguée `v0.6.5`) : quand deux voisins se touchent, l'arc garde
ses bords et ses écarts s'ajustent ; le côte à côte ne vient que si même l'arc ajusté ne tient plus.
Là où le point 5 ci-dessous dit « puis côte à côte », ADR-129 fait foi.

**Complété le 2026-12-01 par [ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (livré sur la branche `feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du propriétaire) sur la ligne des statuts au-dessus de la tête : les traits d'un ennemi en tête, toujours montrés (B136, qui amende B103).

**Complété le 2026-12-02 par [ADR-128](ADR-128-l-ecran-de-selection-du-heros.md)** (même branche, même attente) : la règle de netteté de B105 sert au portrait de la sélection du héros (B158), par une fonction partagée, `nearestCrispScale`, que `BoardUnit.of` lit aussi — le combat inchangé.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : un boss se tient au centre de l'arc, sa barre, ses statuts et son intention en haut de l'écran (B292, B299, B309, qui amendent B102 et B103 pour lui) ; dans son combat, l'arc glisse.

**Complété le 2026-12-26 par [ADR-152](ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)** (vague 5 du chantier des biomes) : un décor peut porter une animation, que la donnée décrit ; le réglage qui réduit les animations se lit une fois en combat.

### Contexte

La vague 2 posait chaque ennemi dans une carte composée — fond, créature recadrée, cadre de ronce —,
rangée en ligne, à une échelle de cadre propre aux ennemis ; le héros restait une carte peinte, l'interface
gardait ses panneaux latéraux et sa barre de signatures. L'étude du plateau sans cadre (27/11) et les
sprites neufs sur la grille fine ×1 (B94 à B100, B114, B115) demandaient l'inverse : des créatures nues
sur le décor, en arc autour du héros, à un pixel d'écran par pixel d'art en 1080p. **Ce que font les
ennemis ne change pas** : `git diff 82844357...HEAD -- lib/game/controllers lib/game/services` ne rend
rien, et `EnemyInstance` ne gagne que `shadowPath` dans `toJson`.

### Décision

1. **Les ennemis sur le décor, sans fond ni cadre (B101).** Partent, avec leur donnée, leur code et leurs
   images : `tier_frames.json`, `assets/data/frames/`, `tier_frame_data.dart`, les `window_<n>.png` du
   lieu et `windowBackgrounds`, `window_background.dart`, `creature_fit.dart`, `board_scale.dart`,
   `enemy_row.dart`, `TargetOutline`, `ChargeHalo`, `HealthBarComponent`. Le décor par lieu reste ; celui
   de la forêt est l'arène des pins (B116). **Du cadre ne survit que la marque du tier**, l'écusson et les
   gemmes : `assets/data/tier_marks/tier_<n>.png`, lus dans le manifeste sans JSON par `TierMarkCatalog`
   (`lib/models/data/tier_mark_data.dart`) ; un nom inconnu, un fichier qui n'est pas un `.png` et **un
   ennemi dont le tier n'a pas de marque** sont refusés au chargement (`tierMarkFaults`), un tier sans
   marque à la naissance d'un ennemi lève une `StateError` (A31).

2. **Un sprite, deux PNG de même taille : la créature et son ombre à part (A3, A22).** Un ennemi porte
   `spritePath` et `shadowPath` (`sprite_shadow.png`) ; un héros `combatSprite` et `combatShadow`
   (`combat.png`, `combat_shadow.png`), obligatoires, `classCard` ne servant plus qu'hors du combat ; une
   classe dont deux chemins d'image sont égaux est refusée (A30). `art_src/tools/export_jeu.py` exporte
   les calques séparés (`--calques`, vérifié contre la liste des calques ; `--rogner` pour les marques).

3. **L'entité composée, ancrée au sol, sa silhouette lue sur l'alpha (A2, A4, A5).**
   `SpriteMetrics.fromRgba` (`lib/game/systems/sprite_metrics.dart`) lit une fois, au chargement du jeu,
   la boîte opaque, le sol à 12 pixels du bas du canevas (B94), l'axe des pieds, le pixel le plus haut,
   les étendues de part et d'autre des pieds et le masque — **l'ombre n'est jamais mesurée**. `CombatEntity`
   a la taille du canevas, son ancre aux pieds, et rend `feet`, `crown`, `bodyCenter`, `silhouetteRect`
   et `zone` : une `EntityZone`, le masque dilaté de 4 pixels d'art et les rectangles de la pile. Les
   textes flottants, particules, frappes et dômes partent de ces points, non plus d'un gabarit.

4. **Un seul peintre de silhouette (A17, A24 à A28).** `SilhouetteFx`
   (`lib/game/components/visual_effects/silhouette_fx.dart`) est la créature de son entité et ne décide
   rien : l'entité allume ses canaux, que `silhouetteLayers` (`silhouette_layers.dart`, pur) ordonne
   selon B127 — halo de la Foudre, halo ambre, contour, éclat d'armure, ombre, créature, voile de gel.
   Le contour fait 2 px réf à toute échelle, par dilatation carrée : cyan pour une cible possible, ambre
   et halo pour la cible choisie ou la fiche ouverte, rien au repos (B107). `FrostShell` ne garde que ses
   éclats et `FrostVignette`.

5. **L'arc posé par le moteur, d'après la largeur réelle (B104).** `placeOnArc`
   (`lib/game/systems/arc_layout.dart`) reçoit les étendues, la hauteur et la pile de chaque ennemi :
   les places d'une ellipse de centre (960, 830) et de demi-axes 760 × 300 en px réf, au pas de 32°
   resserré degré par degré jusqu'à 12° ; puis côte à côte, à 24 l'une de l'autre ; puis un facteur commun
   `k` qui réduit les silhouettes, jamais les écarts, et que la hauteur borne sous la garde du haut,
   relu jusqu'à stabilité en côte à côte (D7). `depthRanks` donne l'ordre de dessin (A6). `LayoutSystem`
   reste le seul écrivain de la place d'un ennemi, par `EnemyCard.place` ; les pieds du héros sont en
   (W/2, 940·s) (B109) ; plus large que 16:9, l'arc suit `s` depuis le haut (B124).

6. **Une seule échelle `s`, arrondie à 10 % près quand elle tient (B105, A23).** `BoardUnit.of`
   (`lib/game/systems/board_unit.dart`) prend `t` = hauteur physique / 1080 pixels physiques par pixel
   d'art ; l'entier `n` le plus proche est retenu, net, s'il est à 10 % de `t` au plus et que l'ombre du
   héros posée à `n` reste au-dessus de la main au repos ; sinon `t`, lissé. ×1 net en 1080p et dans la
   fenêtre maximisée de 1080p (1920 × 1009, B86 maintenue), ×2 net en 4K à 200 %, lissé en 1440p. Le
   filtrage se décide par dessin : net si l'échelle physique affichée (`s·k·dpr`, ou celle de la fiche)
   est entière. Les ornements sont à `2·s`, en vecteurs (A8). La tolérance vit dans `board_unit.dart`,
   sans import de Flame (D13). La main et le HUD gardent l'échelle `h/800` (`handScaleFor`), dont le HUD
   tire son unité `u` (A15).

7. **La pile sur la silhouette (B102, B103, B118).** Au-dessus d'un ennemi, `EnemyCrest`, de bas en
   haut : la ligne des statuts, réservée même vide — trois icônes, les altérations d'abord, puis « +N » —,
   la barre (`CombatHealthBar`, généralisée, A12), la marque du tier, les pastilles (une par effet, B6) ;
   la Puissance n'y est pas (B11). Les statuts cachés s'ouvrent au survol dans `StatusDrawer`, qui
   appartient à son ennemi avant toute autre zone (A20, A27) ; au doigt, le toucher ouvre la fiche. Le
   héros porte `HeroCrest` — sa barre verte, sa baisse animée (`HealthTrail`), Puissance et armure — et
   ses `StatusTabs` au repos contre ses flancs, trois puis « +N » ; **plus rien ne se déroule** (B39).

8. **Les deux fiches agrandissent sur place (B106, B113).** `HerosDraftGame.inspect(CombatEntity)` : une
   seule entité ouverte, ennemi ou héros, aux conditions de la vague 1. Elle grandit ancrée à ses pieds
   à `inspectionFactor` = min(2·k, hauteur libre sous la garde) (`inspection_fit.dart`), au-dessus du
   voile ; ses ornements se masquent jusqu'à la fin de son retour ; `inspectionShift` part. Le rappel
   `EntityInspection` (rectangle, part du voile, ennemi ou héros) pose `EnemySheetPanel` ou
   `HeroSheetPanel` (`HeroSheetView.of`, pur : la classe puis le niveau, B122). La fiche du héros ferme
   sur la fin du combat, la phase quittée ou la run morte — jamais sur l'absence d'un ennemi.

9. **L'interface sans panneau (B108, B120, B121, B125, B126).** Partent `CombatSidePanels`,
   `CombatBottomHud`, `TurnControlPanel`, `EnemyIntentsPanel`, `StatusEffectsPanel`, `PlayerHealthBar` et
   `SignatureBar`. `CombatHud` pose, aux places de `HudLayout.of` (px réf × `u`) : la barre du haut
   compacte, l'orbe du mana et la légende de la réserve, le sceau de fin de tour et son compteur, les
   avertissements, la pioche et la défausse ; seuls les trois boutons du haut et le disque du sceau
   prennent l'appui. **Les signatures deviennent des médaillons Flame** (`SignatureMedallion`) de part et
   d'autre du héros, aux états de `signatureTileStateOf` ; leur détail (`SignatureDetail`), l'infobulle
   d'une intention (`IntentTooltip`) et celle d'une carte, posée à côté du héros du côté opposé, sont
   sous `IgnorePointer`.

10. **La main au repos (B109, B117, B119).** `restingHandPoses` la range à moitié sous l'écran, à
    l'échelle ×0,5 ; `raisedHandPoses` la remonte, plus bas qu'avant ; la carte survolée sort ×1,2,
    60·u plus haut, droite (A14) ; la largeur de l'éventail est bornée par l'orbe et le sceau
    (`handHalfWidth`). `HandFrame` (`hand_frame.dart`) répond aux trois questions — quelle carte, la main
    remonte-t-elle, la retient-on — sur les mêmes poses. Elle remonte au survol ou au premier toucher
    d'une de ses cartes, se range hors de la zone qui la retient, et reste au repos au tour ennemi et sous
    une fiche.

11. **Un seul arbitre du survol.** `hoverAt` relit d'abord la main (`refreshHover` : la carte sous le
    pointeur, la main remontée ou rangée), puis un médaillon **seulement sous aucune carte** (D25), puis,
    sous aucune carte, les entités (`refreshEntityHover`, `pickHoveredEntity` sur les `EntityZone` dans
    l'ordre de dessin, le tiroir ouvert de la courante d'abord). L'appui (`enemyAt`) et le lâcher d'une
    carte lisent la même règle ; la carte focalisée est la première lue (S9) ; une carte survolée et un
    ennemi ne sont jamais désignés ensemble (S11).

12. **Les calculs purs sous `lib/game/systems/`, lus par Flame et par Flutter, sans mêler les couches
    (A1, A16, D26).** `board_unit`, `sprite_metrics`, `arc_layout`, `ornament_layout`, `inspection_fit`,
    `hand_geometry`, `hand_frame`, `hud_layout`, `silhouette_layers`, `health_trail`, `intent_texts` et
    `signature_state` n'importent ni Flame ni widget. `hud_layout` sert `CombatHud` et la main ;
    `intent_texts` sert `EnemyCrest`, `IntentPipChip`, `IntentTooltip` et la fiche. Aucun widget de
    `lib/ui/widgets/hud/` n'importe Flame ; Flame ne lit rien de `lib/ui/` — `GameScreen` lui passe les
    icônes d'effet par une fonction (`effectVisuals`). Trois rappels neufs (`onIntentTooltip`,
    `onSignatureTap`, `onSignatureDetail`) et deux setters (`armedSignatureId`, `signaturesInteractive`),
    **aucun état Riverpod neuf**. Un état poussé avant la fin du chargement des images est gardé et remis
    à `StateSyncSystem` à sa création (S10).

### Preuves dans le code

- Tests de calcul (ADR-113) : `board_unit_test.dart`, `arc_layout_test.dart`, `sprite_metrics_test.dart`,
  `ornament_layout_test.dart`, `inspection_fit_test.dart`, `hand_geometry_test.dart`, `hud_layout_test.dart`,
  `silhouette_layers_test.dart`, `health_trail_test.dart`, `tier_marks_test.dart`, `hero_data_identity_test.dart`,
  `hero_sheet_view_test.dart`, `intent_tooltip_test.dart`, `entity_hover_test.dart`, et les tests de
  chargement. **Aucun test d'écran neuf.** `heros_draft_game_targeting_test.dart` est le premier test du
  dépôt qui monte le jeu par des membres internes de Flame (compte rendu, §4).
- Retirés avec leur code : `board_scale_test.dart`, `enemy_row_test.dart`, `creature_fit_test.dart`,
  `window_background_test.dart`, `tier_frames_test.dart`, `target_outline_test.dart`.
- `lib/game/heros_draft_game.dart` (`hoverAt`, `refreshHover`, `refreshEntityHover`, `inspect`,
  `handFrame`, `refreshMedallions`), `lib/game/systems/layout_system.dart`,
  `lib/game/components/entities/` (`combat_entity.dart`, `enemy_card.dart`, `hero_card.dart`,
  `enemy_crest.dart`, `hero_crest.dart`, `status_drawer.dart`, `combat_health_bar.dart`),
  `lib/ui/widgets/hud/combat_hud.dart`, `lib/ui/screens/game_screen.dart`.

### Conséquences

- ✅ Un ennemi neuf ne demande que son sprite et son ombre : l'arc le place par sa largeur, la pile
  suit son pixel le plus haut, la zone son masque — aucun point d'ancrage dans `enemy.json` (B102).
- ✅ Une seule échelle sur le plateau ; les deux échelles qu'ADR-123 laissait cohabiter sont réunies,
  hors la main et le HUD, qui suivent `u`.
- ⚠️ Deux rats côte à côte porteront des barres plus larges qu'eux (vague 4) ; l'esquive et le butin
  n'ont pas d'icône (B55, B57).
- ⚠️ **Laissés pour plus tard** (compte rendu, §4) : le détail d'une signature déborde sous 400 px de
  haut, les cibles des icônes du haut se chevauchent sous 925 px — à reprendre avant le mobile ; des
  `Paint` et filtres d'image créés à chaque image, coût non mesuré ; des noms et docs périmés ; « Pioche »
  et « Défausse » en dur dans le tutoriel.
- ⚠️ Les filtres d'image se vérifient sur Windows et sur le web aux tests manuels, à écrire en fin de
  vague (§3.8 du compte rendu).
- `CLAUDE.md` nomme `tier_mark_data.dart` et `tier_marks/` ; son arbre ne liste pour un lieu que
  `combat.png`.
