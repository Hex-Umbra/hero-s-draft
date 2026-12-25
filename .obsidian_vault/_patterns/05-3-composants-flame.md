### 5.3. Composants Flame (`lib/game/components/`)

> [!NOTE]
> **Le plateau décrit ici est celui de la mise en scène** (vague 3 bis du bestiaire, fusionnée dans `main` le 2026-11-30 par la PR #64 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)). La carte d'ennemi
> composée de la vague 2 ([ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md))
> a quitté `main` avec elle.

| Composant | Héritage | Rôle | Priorité Z |
|:---|:---|:---|:---|
| `CardComponent` | `PositionComponent` + `DragCallbacks` — le survol est décidé par l'arbitre unique de `HerosDraftGame` (`hoverAt`, `refreshHover`), sur `HandFrame` ([ADR-119](../_adr/ADR-119-les-corrections-de-fin-de-vague-8.md), ADR-125) | Carte en main : façade déléguant son rendu à `CardRenderer` et ses gestes à `CardInteractionHandler` | base=10+index, hover=100, focused=150, dragging=500 |
| `TargetingLine` | `PositionComponent` | Arc de ciblage : gradient vert→rouge, pattern pointillé animé, cercles pulsants sur cibles valides | 300, enfant de `CombatVisualSystem` (dessinée au rang 0) |
| `CombatEntity` | `PositionComponent` | Base commune du héros et d'un ennemi **au sol** : sa taille est le canevas de son sprite, son ancre ses pieds, son échelle `s·k` (ennemi) ou `s` (héros) ; *vague 6, sur sa branche* : ses `metrics` sont remplaçables, `wearSprite` change créature, ombre et mesures sur place, pieds fixes, le composant gardé ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)) ; ses enfants, `SilhouetteFx` puis le calque des ornements (`OrnamentLayer`, en px réf posé sur la couronne) ; ses points `feet`, `crown`, `bodyCenter`, `silhouetteRect` et sa `zone` — [`_patterns/05-3-1`](05-3-1-abstractions-graphiques-communes.md) | `restPriority` ; fiche ouverte 190 |
| `EnemyCard` | `CombatEntity` + `TapCallbacks` | Un ennemi nu sur le décor : sa créature et, au-dessus de sa tête, `EnemyCrest` ; posé par `place(feet, depth:)`, un écart relatif, seul `LayoutSystem` l'appelle ; contour par `SilhouetteFx` (fiche ouverte ou cible choisie : ambre et halo ; cible possible : cyan ; repos : rien) ; tient le plein du voile d'armure ; *vague 6, sur sa branche* : montre le passage de phase dans `_applyInstance`, avec l'impact, sur un état vivant — le sprite de la phase puis le cri, l'arc replacé ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)) | −40 + rang de profondeur ; fiche ouverte 190 |
| `BossCard` | `EnemyCard` | *Vague 10 du bestiaire* ([ADR-140](../_adr/ADR-140-les-boss.md)) : un boss sur le plateau — il tient le centre de l'arc (`holdsCenter`), sans pile sur sa tête ni marque de tier ; il pose sur le jeu sa barre, `BossCrest`, qui entre dans sa zone | comme `EnemyCard` |
| `BossCrest` | `Crest` | *Même vague* : la barre en haut de l'écran — le nom, `CombatHealthBar.boss` et ses encoches, quatre statuts Armure comprise puis « +N », les pastilles — posée par `BossBarLayout`, hors de son boss, dont elle ne suit aucun sursaut. `Crest`, la base abstraite, la partage avec `EnemyCrest` | 4 (`priorityBossBar`) |
| `BoneCard`, `BoneCrest` | `EnemyCard`, `Crest` | *Vague 2 des biomes* ([`_patterns/05-14`](05-14-la-fosse-la-cloche-et-la-chute.md)) : un os d'un ennemi tombé, hors de l'arc, et sa pile — nom, barre, sablier ; brisé, il reste en gris, hors des cibles | comme `EnemyCard` |
| `GravePitBoard`, `TollCounter` | `PositionComponent` | *Même vague* : la fosse à gauche du plateau, ses cartes et sa jauge ; le compte posé sur la cloche. Ni l'un ni l'autre ne prend d'appui | 3 |
| `PieceStack` ; `SackFlight`, `BurstSack` | — ; `SpriteComponent` | *Vague 3 des biomes* ([`_patterns/05-15`](05-15-le-regard-et-les-pieces-d-un-ennemi.md)) : les pièces de décor d'un ennemi, devant et derrière lui ; le sac en vol et le sac crevé | dans l'ennemi ; — |
| `PartedBody` ; `PartCard`, `PartCrest` | `EnemyCard` ; `EnemyCard`, `Crest` | *Vague 4 des biomes* ([`_patterns/05-16`](05-16-le-corps-la-balance-et-les-contrats.md)) : le corps d'un ennemi en parties, que rien ne vise ; un membre et sa pile | comme `EnemyCard` |
| `FaultScaleBoard` ; `ContractBoard`, `ContractCard`, `DebtStrike` | `PositionComponent` ; `CardComponent` ; `TextComponent` | *Même vague* : la balance autour du héros ; les Contrats suspendus, celui de la main, la dette qui tombe | -2 ; 3, main, 200 |
| `MechanismBoard` : `MirrorBoard`, `TheftBoard`, `SeductionBoard`, `FerryBoard` ; `DecorAnimationSprite` | `PositionComponent` ; `Component` | *Vague 5 des biomes* ([`_patterns/05-17`](05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md)) : ce qu'un mécanisme montre de son porteur, un par trait ; l'animation d'un décor, enfant du décor | 3 ; — |
| `BoardShout`, `DebrisBurst`, `ScreenShake` | `PositionComponent` (deux), `Component` | *Même vague* : le cri au milieu du plateau, la gerbe d'éclats, la secousse du dessin | 200 ; — |
| `HeroCard` | `CombatEntity` + `TapCallbacks` | Le héros, nu sur le sol comme les ennemis, pieds en (W/2, 940·s) : sa créature (`combatSprite`, son ombre `combatShadow`), `HeroCrest` au-dessus de sa tête, ses deux `StatusTabs` contre ses flancs ; il ouvre sa fiche au toucher (`HerosDraftGame.handleHeroTap`) | 0 ; fiche ouverte 190 |
| `SilhouetteFx` | `SpriteComponent` | **Le seul peintre de silhouette** : la créature de son entité, qui dessine dessous et dessus les canaux que l'entité allume — halo de la Foudre, halo ambre, contour de 2 px réf par dilatation carrée, éclat d'armure, ombre, créature, voile de gel (`FrostVeil`), dans l'ordre de `silhouetteLayers` (B127) ; ne décide rien | enfant |
| `EnemyCrest` | `Crest` (`PositionComponent`) | La pile au-dessus d'un ennemi, en px réf, la couronne en (0, 0) : de bas en haut la ligne des statuts (trois icônes, les traits puis, depuis la vague 6, l'icône de phase, puis les altérations, puis « +N »), `CombatHealthBar`, la marque du tier, les pastilles d'intention (une par effet, barrées pour un ennemi gelé ; *vague 8* : deux au plus, puis « +N » gris, `MorePillPainter`) ; *vague 8* : à droite de la barre, les médaillons du soutien qui la vise (`BarMedallionPainter.support`, `EnemyStackLayout.supportMark`, lus par `IntentPips.supportMarks`, cachés par `StateSyncSystem` pendant la sélection du champion — [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)) ; aucun appui | enfant des ornements |
| `HeroCrest` | `PositionComponent` | La pile au-dessus du héros : `CombatHealthBar` verte, puis sa Puissance et son armure ; *vague 9 du bestiaire* : à droite de la barre, le compte à rebours de la marque la plus proche (`setCountdown`, `BarMedallionPainter.countdown`), ambre, rouge au dernier tour, compté dans la zone du héros ([ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) ; aucun appui | enfant des ornements |
| `CombatHealthBar` | `PositionComponent` | La barre de PV d'une entité, en pixels de cadre à 2 px réf par pixel : rouge, « PV/PV max » et l'armure à côté pour un ennemi (le voile `LinearProgressBarComponent` que lit `ArmorVeil`) ; verte, « 52 / 70 PV », sa baisse animée par `HealthTrail`, pour le héros ; *vague 6* : l'encoche de chaque seuil de phase devant l'ennemi (`PhaseNotch`) ; aucun appui | enfant |
| `StatusTabs` | `PositionComponent` | Les languettes du **héros seul**, au repos, 36 × 46 px réf, bonus contre le flanc gauche, altérations et charges contre le droit, trois puis « +N » (B118), lues sur `StatusReadout` ; **ne se déroulent plus** (B39 caduque) | enfant des ornements |
| `StatusDrawer` | `PositionComponent` + `TapCallbacks` | Les statuts cachés de l'ennemi survolé, un panneau au niveau du jeu ; son rectangle appartient à son ennemi avant toute autre zone et lui rend l'appui (A27) | 5 |
| `SignatureMedallion` | `PositionComponent` | Le médaillon d'une signature, de part et d'autre du héros au repos : l'icône de son premier effet, son coût, son nom, les états de `signatureTileStateOf` ; le toucher passe par `HerosDraftGame.tapSignature`, le détail par `onSignatureDetail` | 9 ; 185 sous une fiche |
| `InspectionVeil` | `RectangleComponent` | Voile noir à 55 % sur toute la scène Flame quand une fiche est ouverte ; le HUD Flutter reste net (B36) | 180 |
| `FloatingText` | `PositionComponent` | Texte flottant de dégâts/soins : `MoveEffect` ascendant + `OpacityEffect` fade, auto-suppression ~1.5s ; part de `bodyCenter` ou du haut de la pile | 200 |
| `SlashEffect` | `BaseVisualEffect` | Effet visuel d'entaille à l'impact physique, en `bodyCenter`, à la taille de `silhouetteRect` × 1,5 | — |
| `ChampionRevealEffect` | `Effect` | *Vague 7 du bestiaire, sur sa branche* ([ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md)) : la sélection du champion d'élite — la roulette de la marque sur les entrants, l'échange de place (`HerosDraftGame.enemySwap`, que l'arc lit), la croissance (×1,5 depuis `735518c5`, ×1,15 avant), les valeurs d'escorte jusqu'à elle —, qui joue le plan pur `ChampionRevealPlan` et n'écrit jamais l'état du combat ; chacune de ses sorties rend la main une fois (`onEnd`) | — (un effet du jeu) |
| `ChampionAura` | `Component` + `ParentIsA<EnemyCard>` | *Même vague* : l'aura dorée au sol du champion, une ellipse dessinée, ses pinceaux en cache ; la couronne 👑 et l'anneau d'or de la barre se peignent dans `EnemyCrest` | −1, sous la créature de sa carte |

> [!IMPORTANT]
> **Une zone par entité, sur sa silhouette** (P-05 vague 3 bis, A5, A27 — ADR-125 ; elle remplace la zone
> du canevas et des languettes d'[ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)).
> `CombatEntity.zone` est une `EntityZone` (`lib/game/systems/sprite_metrics.dart`) : le masque de la
> créature dilaté de 4 pixels d'art, posé par la transformation de l'entité, plus le rectangle de sa
> pile. C'est la seule règle que lisent le survol (`pickHoveredEntity`, `HerosDraftGame.refreshEntityHover`),
> l'appui (`containsLocalPoint`, `enemyAt`) et le lâcher d'une carte ; là où deux zones se chevauchent,
> le dessiné par-dessus l'emporte, sauf dans le tiroir ouvert, qui appartient à son ennemi. La barre, la
> marque, les pastilles et les statuts ne renvoient aucun appui à leur entité. `TargetOutline`,
> `ChargeHalo`, `EnemyHealthBar`, `HealthBarComponent` et les languettes des ennemis ont disparu ; les
> textes des ornements se lisent par `CombatEntity.l10n` (`lookupAppLocalizations` sur `activeLocale`).

**Décomposition de `CardComponent`** :
Afin de nettoyer la classe `CardComponent` de ses centaines de lignes de dessin 2D et de gestion bas niveau des gestes, elle a été divisée en trois responsabilités :
- **`CardComponent`** (`lib/game/components/card_component.dart`) :
  - Classe façade principale qui coordonne les initialisations et les interactions de haut niveau (callbacks de jeu, effets de shake).
- **`CardRenderer`** (`lib/game/components/widgets/card_renderer.dart`) :
  - Encapsule tout le dessin 2D de la face avant de la carte (fond avec coins arrondis, dégradés selon le type de carte, liseré et halo de rareté de carte, et dessin des fentes de runes de forge avec wrapping Canvas).
  - Délègue le dessin des textes à `CardTextRenderer`.
- **`CardInteractionHandler`** (`lib/game/components/widgets/card_interaction_handler.dart`) :
  - Centralise la gestion des gestes du pointeur : calcul du glissement (`drag`) — dont le début fait oublier le pointeur au survol (`forgetPointer`) —, détection d'entrée dans la zone d'annulation (`cancel zone`, sous 0,7915·H) et détection de l'ennemi sous le point de lâcher, par la même zone que l'appui.

Les dessins communs des ornements — un texte cerné, un émoji ou une icône, une icône de statut, la
pastille « +N », le médaillon d'une barre (`BarMedallionPainter`, le soutien d'un ennemi et la marque du
héros) — vivent dans `lib/game/components/widgets/ornament_paint.dart`.
