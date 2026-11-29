# P-05 vague 3 bis — la mise en scène : le plateau sans fond ni cadre — Conception

Date : 2026-11-29
Statut : **Conception** — vague 3 bis du chantier du bestiaire (`0.6.3`, seconde partie de la vague du langage des
intentions, B99), branche `feat/v0.6.3-langage-des-intentions`

Chantier ROADMAP : **P-05** « Bestiaire ». Les décisions font foi dans le
[cadrage du bestiaire](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1 (B94 à B117, §1.10) ;
la fiche de la vague est [`docs/chantier_bestiaire/vague_3bis_mise_en_scene.md`](../../chantier_bestiaire/vague_3bis_mise_en_scene.md) ;
sa matière, l'[étude du plateau sans fond ni cadre](../../possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md),
le [rapport du code](../../possible_upgrades/27-11-2026_plateau_sans_cadre/rapports/rapport_code.md) et les maquettes de la
[présentation](../../possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html)
(diapositives 53 à 74), dont les scripts portent les mesures (`…/maquettes/`). La méthode est celle du
[fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md),
§3 à §6, lu pour ce chantier ([README du chantier](../../chantier_bestiaire/README.md), en tête).

> **Ce que le lot livre, en une phrase.** Rien ne change à ce que les ennemis font ; ils se posent nus sur le décor
> de forêt — l'arène des pins —, en arc autour du héros, à un pixel d'écran par pixel d'art en 1080p, placés par le
> moteur d'après la largeur de leur silhouette ; chacun porte au-dessus de la tête, de haut en bas, son intention, la
> marque de son tier, sa barre de PV et trois de ses statuts ; le ciblage suit leur silhouette ; ouvrir sa fiche
> l'agrandit sur place ; le héros, neuf lui aussi, a la même fiche ; l'interface n'a plus de panneau, la main se range
> à 50 % au bas de l'écran et remonte quand on la survole ou qu'on touche une de ses cartes.

Toute référence `fichier:ligne` de ce document a été lue le 2026-11-29 sur la branche à `82844357` (la première partie
de la vague livrée, l'art fusionné depuis `art/sprites-tier-1`). La suite compte **2124 tests**, `dart analyze` propre
(chiffres de l'orchestrateur, non relancés ici). **Trois unités** : le **pixel d'art** (un pixel du sprite) ; le
**pixel de 1080p**, noté « px réf », l'unité des maquettes — un px réf vaut `s` pixels logiques (§5.1) ; le **pixel de
cadre** de l'écusson et des gemmes, qui vaut 2 px réf. Les mesures des maquettes sont en px réf.

---

## 1. Décisions

### 1.1. Les décisions acquises que le lot livre

| # | Ce que le lot en livre | Où |
|:---|:---|:---|
| **B94** | Le sprite sur la grille fine ×1, son sol à 12 pixels du bas du canevas, son ombre dans un calque à part : le jeu les lit tels quels | §4.1, §5.2 |
| **B95** | L'écusson et les gemmes restent en Apollo : l'export ne convertit aucune couleur | §11 |
| **B96** | Ni nettoyage, ni netteté, ni liseré après la grille ; aucune épaisseur minimale : le jeu n'ajoute aucun liseré au repos, et le contour comme l'appui tiennent les traits d'un pixel (A5, A24) | §5.2, §6.3 |
| **B97, B100, B114, B115** | Le Slime, le Gobelin, le Squelette et l'Orc neufs, les trois héros neufs, validés dans l'arc, exportés | §11 |
| **B110** | Amendée par B115 : les héros sont refaits par la recette des ennemis dès la mise en scène, sans transitoire détouré | §4.1, §11 |
| **B99** | La seconde partie de la vague 3, sous `0.6.3`, sur la même branche | §13 |
| **B101** | Plus de fond de fenêtre ni de cadre : leur donnée, leur code et leurs images partent ; le décor par lieu reste | §4.3, §4.5 |
| **B102** | La barre au-dessus du pixel opaque le plus haut, centrée sur les pieds, l'écusson et les gemmes du tier ; l'intention au-dessus ; aucun point d'ancrage dans `enemy.json` | §5.2, §5.6 |
| **B103** | Trois icônes de statut entre la barre et la tête, les altérations d'abord, « +N », le reste au survol ; au doigt, le toucher ouvre la fiche | §5.7 |
| **B104** | L'arc, ses places, son resserrement, le rangement côte à côte à 24 px, la réduction à l'affichage ; la composition inchangée | §5.3 |
| **B105** | La créature à ×1 en 1080p, ailleurs à la hauteur de l'écran, lissée ; à 10 % près d'un entier, elle s'y arrondit et reste nette (A23) | §5.1 |
| **B106** | La fiche de l'ennemi : ×2 sur place, ancré aux pieds, ramené à la hauteur libre, contour ambre, voile ; barre, intention et statuts dans le panneau | §5.10 |
| **B107** | Le contour sur la silhouette : 2 pixels, cyan ; ambre avec un halo | §6.3 |
| **B108** | L'interface sans panneau, le mélange des diapositives 53 et 54 | §7 |
| **B109, B117** | La main au repos à 50 %, remontée au survol ou au toucher d'une de ses cartes ; le héros et l'arc descendus de 140 px, pieds du héros en y = 940 | §5.11, §7.2 |
| **B111, B112, B116** | Le décor de forêt du jeu est l'arène des pins, sur le gabarit de perspective | §11 |
| **B113** | La fiche du héros, symétrique ; le panneau des effets du héros disparaît | §5.10, §7.1 |

**Les décisions qu'elles amendent, sous leur forme en vigueur** :

| # | Forme en vigueur que le lot applique | Où |
|:---|:---|:---|
| **B6, B31, B56** | Une pastille par effet, à la couleur de son statut, la flèche violette de la Puissance ; posées au-dessus de chaque ennemi (B108) ; le « +1 » reste reporté | §5.6, §6.4 |
| **B9** | Caduque : plus de panneau des intentions | §7.1 |
| **B10** | Une infobulle par intention, une phrase, au survol et à l'appui long ; gelé : pastilles grisées et barrées | §6.4 |
| **B11** | La Puissance d'un ennemi ne s'affiche pas sur le plateau : l'intention la compte, la fiche l'écrit | §5.6 |
| **B12, B15, B16** | Les PV en blanc, l'armure en bleu à côté, le voile d'armure jauge de l'armure seule, son plein qui suit les gains | §5.6, §6.2 |
| **B13, B35, B36** | Toucher un ennemi sans carte ni signature en attente ouvre la fiche ; seulement au tour du joueur ; le voile estompe le plateau seul, les boutons et panneaux restent nets | §5.10, §7.5 |
| **B14, B32, B33** | Les charges sous leur seuil (« 2/3 »), la Foudre en jaune, l'ennemi gelé (« Gelé »), lus sur les icônes ; ceux du héros en languettes contre ses flancs | §5.7, §6.2 |
| **B34, B37, B38** | Le contenu de la fiche ; le tutoriel la dit en une phrase ; le panneau des effets du héros disparaît | §5.10, §8 |
| **B39** | Caduque : les statuts ne se déroulent plus | §5.7 |
| **B40, B89** | L'ennemi agrandi reste ancré à ses pieds ; le panneau se pose du côté où il y a la place | §5.10 |
| **B41** | 💎 et 💖 sur les languettes du héros, comme aujourd'hui | §6.2 |
| **B45, B62** | Amendées par B99 : la mise en scène est la seconde partie de la vague du langage des intentions, sous sa version, et demande des sprites | §13 |
| **B52** | Amendée par B100 et B114 : le Squelette et l'Orc sont des sprites neufs dès la mise en scène, avec le Slime et le Gobelin | §11 |
| **B78** | Amendée par B107 : le contour suit la silhouette, 2 pixels, cyan pour une cible possible, ambre avec un halo pour la cible choisie ou la fiche ouverte ; le liseré blanc reste absent | §5.8, §6.3 |
| **B79, B84** | Amendées par B106 : l'ennemi double à tout écran, ramené à la hauteur libre s'il ne tient pas ; sa barre et ses statuts passent dans le panneau, qui garde sa taille | §5.10 |
| **B80** | Amendée par B95 et B101 : le décor garde ses couleurs peintes, en 640 × 360 ; chaque créature a sa palette propre de 24 couleurs ; l'écusson et les gemmes restent en Apollo ; cadres et fonds de fenêtre disparaissent | §4.3, §11 |
| **B81, B82** | Amendées par B101 et B102 : la ronce n'est plus affichée ; l'écusson et les gemmes, leurs couleurs corrigées et leur progression passent sur la barre | §4.2, §5.6 |
| **B55, B57** | L'esquive et le butin seront des icônes parmi les statuts : **rien n'est construit** (vague 4) | §2 |
| **B66, B74, B76, B88** | La couture de lieu ne porte plus que le décor ; 640 × 360, couleurs peintes ; hors 16:9, le plus petit facteur qui couvre, jamais lissé | §4.3, §5.1 |
| **B72, B85** | Amendées par B105 pour la créature ; la fiche suit B106 | §5.1 |
| **B83, B91 (taille), B67, B73, B75, B77, B87** | Caduques | §4.5 |
| **B86** | La fenêtre Windows s'ouvre maximisée, inchangée : sa zone de jeu de 1920 × 1009 voit la créature à ×1, nette (A23) | §5.1 |
| **B90** | Amendée par B105 pour ses valeurs ; son arrondi à 10 % près d'un entier qui tient vaut pour la créature (A23) | §5.1 |
| **B92** | Plus de languettes sur les ennemis | §5.7 |
| **B93** | Amendée par B104 et B109 : les intentions restent sous les icônes du haut, la réduction à l'affichage règle le reste | §5.3 |
| **B3, B7, B17, B18, B21, B28, B30** | Lues et tenues sans être construites : la demi-place du Rat, la meute, six places — chacun se place par sa largeur | §5.3 |

### 1.2. Les arbitrages

Les questions de classe T, passées par l'arbre de l'orchestration §5 (le cadrage et B1 à B117 tenant lieu du brainstorm
et de D1 à D76 ; les filtres 2 et 3 sont sans objet). Les cinq que la fiche laisse à l'orchestrateur sont **A4**, **A5**,
**A6**, **A18** et **A19** ; les autres sont nées en écrivant.

**A1 — Chaque élément vit dans sa couche ; aucun état Riverpod neuf** *(T, filtre 5)*. Tout ce qui se calcule — les
métriques d'un sprite, le masque, l'arc, l'échelle, la pile d'ornements, les statuts montrés, le facteur de la fiche,
les poses de la main, les places du HUD — est une fonction pure sous `lib/game/systems/`, testée sans écran, sur le
modèle de `hand_geometry.dart`. **Flame dessine tout ce qui appartient au plateau** et que le voile de la fiche doit
estomper (B36) : les entités, leurs barres, les marques, les pastilles d'intention, les statuts, les languettes du
héros, les médaillons des signatures (A11). **Flutter garde ce qui est interface** : la barre du haut, l'orbe du mana,
le sceau et le compteur, les piles, les panneaux des deux fiches, les infobulles, le détail d'une signature. Flame
annonce à Flutter ce qu'il faut ouvrir et où, par des rappels sur le modèle de `onInspectionChanged`
(`heros_draft_game.dart:169`) ; Flutter dit à Flame ce qu'il a décidé par des setters, sur le modèle de
`awaitingEnemyTarget` (`heros_draft_game.dart:191-199`). La couche Flame ne lit aucun provider (`heros_draft_game.dart:106`).

**A2 — Les métriques d'un sprite se lisent sur son alpha, au chargement, dans Flame ; l'analyse est pure**
*(T, filtres 1 puis 5)*. B102 interdit un ancrage dans `enemy.json`, B104 dit « son alpha ». La lecture des octets
(`Image.toByteData`, format RGBA brut) est une entrée-sortie du rendu : `HerosDraftGame.onLoad`, juste après
`images.loadAll` (`heros_draft_game.dart:445`), lit chaque sprite d'entité et range ses métriques dans un cache par
chemin, que les entités lisent à leur création. L'analyse, `SpriteMetrics.fromRgba(bytes, width, height)`, ne connaît
que des octets. Déclarer les métriques dans la donnée aurait doublé un fait que l'image porte déjà.

**A3 — L'ombre est un fichier à part, déclaré à côté du sprite** *(T, filtres 1 puis 5)*. Le calque Ombre des sept
sprites est visible et opaque (mesuré, §2.2) : aplati dans l'asset comme le fait aujourd'hui `export_jeu.py`, il
entrerait dans le masque et le contour de B107 le suivrait — or la maquette retire l'ombre du contour
(`maquette_barre.py:96-104`, le calque dont le nom contient « mbre » ne compte pas dans le corps). Chaque sprite a donc
**deux PNG de même taille**, la créature et son ombre ; l'ombre se dessine sous la créature, ne compte ni dans le masque,
ni dans le contour, ni dans les teintes des coups, et suit l'échelle de l'entité. Écartées : l'ombre aplatie (le contour
la suivrait, contre B107) ; l'ombre dessinée par le code (de l'art écrit en Dart, qui perdrait une ombre retouchée à la
main) ; plus d'ombre du tout (visible, et les sprites ont été validés avec elle dans l'arc). Le chemin de l'ombre est un
champ (§4.1), comme celui du sprite, pour que l'éditeur la traite par son mécanisme d'assets (A22).

**A4 — L'ancre d'une entité est au sol ; les sursauts et la mort partent des pieds** *(T, filtres 1 puis 8)*. L'ancre
est le point `(⌊W/2⌋, H − 12)` du canevas du sprite, en pixels d'art : le milieu des pieds sur la ligne de sol de B94,
sur un pixel entier. B106 et B113 veulent l'agrandissement ancré aux pieds : la même ancre le donne sans calcul, et les
sursauts d'un coup (`combat_entity.dart:187-199`) comme la mort (`heros_draft_game.dart:549-558`,
`state_sync_system.dart:119-128`) se font depuis le sol — le sursaut grandit vers le haut, la mort s'écrase au sol.
Écartées : l'ancre au centre du corps, qui rendrait la descente de la fiche que ce lot retire (`_inspectionDrop`,
`enemy_card.dart:107-108`) ; un enfant « corps » animé à part, qui doublerait les échelles.

**A5 — L'appui suit un masque élargi de 4 pixels d'art, plus les rectangles des ornements** *(T, filtre 6)*. La zone d'une
entité devient : son masque alpha dilaté de 4 pixels d'art (dilatation carrée), à l'échelle affichée, plus les
rectangles de sa barre, de sa marque, de ses pastilles, de sa ligne de statuts et, ouvert, de son panneau des statuts
cachés. C'est ce que lisent le survol, l'appui et le lâcher d'une carte, comme la zone d'aujourd'hui
(`combat_entity.dart:96-116`, `heros_draft_game.dart:410-413`, `card_interaction_handler.dart:163-166`). 4 pixels, le
double du contour de B107 : une pointe ou une hampe de 6 à 7 pixels (diapositive 67) reste touchable, et le vide entre
deux ennemis ne vole pas l'appui. Écartées : la boîte opaque (dans l'arc, le vide d'une boîte proche volerait l'appui
d'un ennemi bien visible derrière) ; le masque exact (dur au doigt) ; 2 pixels (une pointe se touche à peine).

**A6 — L'ordre de dessin suit la profondeur** *(T, filtres 5 puis 8)*. Une entité ennemie a la priorité
`priorityEnemyDepthBase + rang`, `priorityEnemyDepthBase` valant **−40** : le rang 0 est l'ennemi aux pieds les plus
hauts (le plus loin), les égalités dans l'ordre de l'arc. Le héros, le plus proche, garde 0. La carte survolée ne passe
plus au-dessus de ses voisines (`priorityEntityHovered`, `game_constants.dart:15`, part) : elle n'a plus de languettes à
dérouler sur elles. `inDrawOrder`, `topmostWhere` et `pickHoveredEntity` (`entity_hover.dart:49-89`) restent les
arbitres : le dessiné par-dessus reçoit le pointeur. La bande négative tient au moins 40 entités, au-delà de ce que la
meute et la demi-place mettront à l'écran. Écartées : un conteneur des entités (la fiche ouverte devrait en sortir pour
passer au-dessus du voile, à 180) ; une priorité égale à l'ordonnée (elle passerait au-dessus de la main, à 10).

**A7 — L'arc est une fonction pure, en px réf, puis porté à l'écran par `s`** *(T, filtres 1 puis 6)*. `placeOnArc`
reçoit, pour chaque ennemi dans l'ordre du combat, l'étendue de sa silhouette à gauche et à droite de ses pieds, sa
hauteur et la hauteur de ses ornements, et rend les pieds de chacun en px réf et un facteur commun `k ≤ 1` ; l'écran
reçoit `x = W/2 + (x_réf − 960)·s`, `y = y_réf·s`, calés sur le pixel physique (§5.3). **La hauteur entre dans le même
facteur** : un ennemi dont l'intention passerait sous les icônes du haut réduit le groupe entier, comme un groupe trop
large (B104 « réduits ensemble », B93 amendée « la réduction à l'affichage règle le reste »). Écartées : l'arc lu dans
le repère du décor (en 21:9, il poserait les pieds du héros sous le bas de l'écran) ; réduire la seule créature trop
haute (contre « ensemble »).

**A8 — Une seule échelle de plateau, `s` ; les ornements à 2·s** *(T, filtre 6)*. `s` est la taille d'un pixel d'art en
pixels logiques (B105, §5.1). Les ornements des entités — barre, marque, pastilles, statuts, languettes, médaillons,
textes — sont à 2 px réf par pixel de cadre, donc à l'échelle `2·s` : les proportions des maquettes valent sur tout
écran. Écartée : garder pour eux la règle de B90 et B91 (2,2 par 1080 pixels physiques, arrondie à 10 % près), que le
rapport proposait ; en 1440p, elle met les ornements à ×3 quand la créature est à 1,333, et la Puissance du héros
chevauche alors l'ombre de l'ennemi du centre de 7 pixels logiques (calculé, §5.6) ; écartés aussi les ornements en pixels
logiques fixes, pour la même raison. `boardScaleFor` et ses trois plafonds partent, avec la règle de B91 qu'ils portaient.

**A9 — La marque du tier est une image par tier, sans JSON** *(T, filtres 1 puis 5)*. `assets/data/tier_marks/tier_<n>.png`
: l'écusson et les gemmes du cadre du tier, rognés sur leurs pixels (§4.2). Son bas se pose sur le haut de la barre,
centré : c'est la relation exacte de l'écusson et de la fenêtre dans les cinq cadres (mesuré, §2.2). Rien d'autre n'est
à dire : `tier_frames.json`, `assets/data/frames/`, `TierFrame`, `TierFrameTable` et `tierFrameFaults` partent (B101 :
« les canevas de cadre disparaissent »). Le refus d'un tier d'ennemi sans sa marque reste, accumulé avec les autres
fautes, comme A7 de la vague 2. Écartées : garder la table en changeant de sens, fenêtre devenue barre (rapport §3,
écrit avant le retrait de la ronce, B102) ; garder le dossier `frames/`, qui nommerait faux ce qu'il range.

**A10 — Les pastilles d'intention sont dessinées par Flame ; leur infobulle par Flutter, à la demande de Flame**
*(T, filtres 1 puis 6)*. Posées au-dessus d'un ennemi (B108), elles appartiennent au plateau : le voile de la fiche les
estompe (B36), et elles suivent l'ennemi dans ses secousses, son élan et sa mort. Un composant Flame, enfant de
l'ennemi, les dessine d'après `IntentPips.of` (A16). Au survol de ses pastilles (souris) ou à l'appui long sur elles
(doigt), l'ennemi annonce `IntentTooltipRequest(enemyId, rect)` ; Flutter dessine l'infobulle d'aujourd'hui — son
libellé, sa phrase, son liseré (`enemy_intents_panel.dart:272`) — au-dessus du rectangle s'il tient, sinon dessous (§7.4). Écartées : une couche Flutter
qui suit les ennemis (elle resterait nette sous le voile, contre B36, et figée pendant leurs secousses) ; l'infobulle
écrite en Flame (le texte riche d'aujourd'hui à refaire).

**A11 — Les médaillons des signatures sont dessinés par Flame ; leur détail par Flutter** *(T, filtres 1 puis 6)*. La
diapositive 54, qui fait foi (B108), montre la main remontée **par-dessus** le médaillon de gauche, et le propriétaire
l'accepte. Flutter peint toujours au-dessus de Flame : un médaillon Flutter passerait sur la main et lui volerait le
pointeur. Les médaillons sont donc des composants Flame, à `priorityMedallion` (**9**, sous la main, à 10), et au-dessus du
voile tant qu'il est posé (`priorityMedallionUnveiled`, **185**), pour rester nets comme des boutons (B36). Ils
lisent leur état par la fonction pure d'aujourd'hui, `signatureTileStateOf` (`signature_bar.dart:27`), qui déménage
sous `lib/game/systems/` ; un toucher annonce la signature à `GameScreen`, qui garde son armement et son jeu
(`_armSignature`, `_playSignature`) ; au survol ou à l'appui long, le médaillon annonce `SignatureDetailRequest(id, rect)`
et Flutter dessine la tuile déployée d'aujourd'hui à côté. Écartées : des médaillons Flutter (contre la maquette 54, et
ils prendraient l'appui des cartes dessous) ; des médaillons Flutter cachés quand la main remonte (contre la maquette).

**A12 — La barre du héros est la barre de Flame des ennemis, généralisée** *(T, filtres 1 puis 4)*. Au-dessus de sa tête
(B108), elle appartient au plateau (B36). `EnemyHealthBar` devient `CombatHealthBar` : les PV, le voile dont la part lui
est donnée (`enemy_health_bar.dart:81-90`) — pour un ennemi `ArmorVeil` (B15, B16), pour le héros `armure / PV max`, la
règle de `PlayerHealthBar` aujourd'hui. **Les deux barres diffèrent comme la maquette les montre** : celle d'un ennemi
garde son dégradé rouge (`linear_progress_bar.dart:45-48`), son texte « 14/14 » et l'armure à côté (B12,
`enemy_health_bar.dart:91-110`) ; celle du héros garde le dégradé vert de `PlayerHealthBar`
(`player_health_bar.dart:237-241`) et sa baisse animée, écrit « 52 / 70 PV » (`maquette_interfaces.py:161-167`) par une
clé ARB neuve, `heroHpBar` (§7.6), au lieu du « PV » en dur (`player_health_bar.dart:285`), et **n'a pas d'armure à côté** :
l'armure est dans la paire Puissance / armure au-dessus d'elle (`maquette_interfaces.py:412-413`, §5.6). La barre reçoit
donc son dégradé, son texte et l'armure à côté ou non. `PlayerHealthBar` et `HealthBarComponent` (`health_bar.dart`, sans
lecteur depuis la vague 1, ADR-121) partent.

**A13 — Une seule fiche ouverte, ennemi ou héros, un seul rappel** *(T, filtres 5 puis 8)*. `inspectedEnemy`
(`heros_draft_game.dart:173-174`) devient `inspected`, une `CombatEntity`, et `EnemyInspection` (`:46-51`) devient
`EntityInspection` (l'ennemi par son id, ou le héros ; le rectangle de la silhouette agrandie ; la part du voile
d'armure, que Flame tient). Ouvrir, garder, remplacer, fermer et retenir le pointeur restent ceux d'aujourd'hui
(`:604-719`). L'agrandissement est **×2 de la taille affichée**, plafonné (§5.10) : sous la réduction de l'arc, l'ennemi
double sa taille réduite.

**A14 — Les mesures de la main sont celles des maquettes** *(T, mesures qui suivent l'échelle des maquettes)*. Remontée,
la carte du milieu est centrée à 0,1185·H au-dessus du bas de l'écran (952 sur 1080, `maquette_interfaces.py:23`), le
rayon de l'éventail inchangé (1,5·H, `layout_system.dart:17`) ; la carte survolée sort ×1,2, 60 px réf plus haut,
droite (diapositive 54). Au repos, l'éventail est le même réduit de moitié autour du milieu du bas de l'écran
(`maquette_interfaces.py:426`) : la carte du milieu est centrée sur le bord bas, et ne dépasse que de 58 px réf. La
réserve des côtés de l'éventail ne reflète plus des panneaux (`game_constants.dart:42-46`) mais l'orbe et le sceau
(§7.2). La zone d'annulation d'une carte glissée (`card_interaction_handler.dart:81`, 0,68·H) garde son écart à la
carte du milieu et descend avec la main, à 0,7915·H : sans quoi le héros, descendu, y serait presque entier.

**A15 — Le HUD Flutter est en px réf, à l'échelle de la main** *(T, filtre 6 puis 8)*. Chaque élément garde sa
mesure de la maquette, multipliée par `u = scaleFactor / scaleFactorFor(1080)` (`heros_draft_game.dart:89`), ancré à un
bord, à un coin ou au centre de l'écran. Sur toute hauteur logique `h` de 680 à 2000 (où `scaleFactor` n'est pas
plafonné), **`u` = `h` / 1080** : il vaut `s` hors arrondi, et s'en écarte quand A23 arrondit `s` — en 1920 × 1009,
`s` = 1 et `u` = 0,934 ; de 1996 à 2000 px de haut à dpr 1, `s` = 2 et `u` ≈ 1,85. Le HUD et la main grandissent donc
avec `u`, le plateau avec `s`, ensemble à 10 % près. Le seuil du haut de B93, `enemyRowTopClearance` (56 px logiques,
`game_constants.dart:90`), devient `boardTopClearance`, 56 px réf **du HUD**, le bas des icônes compactes, soit 56·`u`
px logiques ; le plateau le lit en px réf de plateau, **`g = 56·u/s`**, dans `k_v` (§5.3) et dans `inspectionFactor`
(§5.10) : le haut des pastilles suit le bas des icônes à tout arrondi. En 1080p, `g` = 56. Le 56 est celui de B93 ; la
maquette de la fiche pose le bas des icônes à 66 (`maquette_fiche.py:21`), que la spec ne reprend pas.

**A16 — Les fonctions d'intention déménagent dans la couche des calculs** *(T, filtre 5)*. `IntentPip`, `IntentPips`
(`intent_pips.dart:9-74`) et les trois fonctions de texte de `EnemyIntentsPanel` — `compactValue`, `explanation`,
`label` (`enemy_intents_panel.dart:28`, `:37`, `:58`) — passent dans `lib/game/systems/intent_texts.dart`, sans changer
de comportement : Flame (A10), la fiche, l'infobulle et le tutoriel les lisent. `IntentPipChip`
(`enemy_intents_panel.dart:342`), que `EnemySheetPanel` lit (`enemy_sheet_panel.dart:154`) et qui reste, déménage dans
son propre fichier, `lib/ui/widgets/hud/intent_pip_chip.dart`, à la même tâche (1.2). Le panneau, `EnemyIntentsPanel`,
a un second lecteur, l'illustration du tutoriel (`tutorial_enemy_intents_widget.dart:7`, `:139`) : il part avec la reprise
du tutoriel (2.7), non avec l'interface (2.5).

**A17 — Un seul peintre de silhouette** *(T, filtre 4)*. `SilhouetteFx`, enfant de chaque entité, dessine le sprite de la
créature teinté (`ColorFilter` en `srcIn`) — ses modes ne touchent jamais l'ombre, qu'il dessine aussi, sous la créature (A25) —, en quatre modes : **le contour**, la silhouette teinte dilatée
de 2 px réf, sous la créature (A24) ; **le halo**, la même silhouette dilatée puis floutée, pulsante ou fixe (A24) ;
**le voile**, la silhouette teinte par-dessus la créature, découpée par un rectangle qui monte du bas ; **l'éclat**, un
contour bref. Il dessine aussi la créature elle-même, entre les deux (A25), et ses modes se cumulent (A26). Il sert le
ciblage (B107), la fiche ouverte, le flash d'un coup sur l'armure (`enemy_card.dart:410` ; celui du héros,
`hero_card.dart:47-50`), le halo de la Foudre chargée, la gangue de gel (dont les éclats restent, `frost_shell.dart:36`)
et la surbrillance du héros. `TargetOutline`, `ChargeHalo` (A28), la bordure `borderInfo` et la lueur du héros
(`hero_card.dart:24`, `:88-103`) partent.

**A18 — Deux parties, les calculs d'abord** *(T, donnée par la fiche)* : §13. **A19 — Pas d'interrupteur** *(T, filtre 5)* :
deux mises en page vivantes laisseraient l'une inatteignable (`CLAUDE.md`, « No dead code ») et doubleraient les tests
de géométrie ; la vague 2 reste dans l'historique (`v0.6.2`).

**A20 — Les statuts cachés s'ouvrent au survol de l'ennemi, sur une couche haute** *(T, filtres 1 puis 6)*. B103 dit « au
survol » ; la diapositive 59 : « au survol, les deux autres apparaissent dessous, dans un petit panneau, peint
par-dessus tout, même par-dessus la barre du héros ». Le panneau est un composant de jeu à `priorityStatusDrawer`
(**5**, la valeur que libère A6) : au-dessus des ennemis et du héros, sous la main. Il s'ouvre quand l'ennemi est survolé,
n'importe où dans sa zone, comme les languettes se déroulaient au survol de la carte.

**A21 — L'export gagne deux options** *(T, filtre 8)*. `export_jeu.py` (`art_src/tools/README.md`, sa ligne) n'exporte que
les calques visibles aplatis. Il gagne `--calques <noms>` (n'aplatir que ceux-là, visibles ou non) et `--rogner` (rogner
l'image à ses pixels opaques, avant le contrôle de `--taille`). Un sprite s'exporte en deux commandes, la marque d'un tier
en une (§11).

**A22 — La donnée du héros et de l'ombre passe par les mécanismes d'aujourd'hui** *(T, filtre 5)*. Les champs neufs sont
des chemins, comme `classCard` et `spritePath`, obligatoires au chargement, et l'éditeur de contenu les connaît par
`AssetSlot.image` (`entity_descriptor.dart:626`, `:678`) : une entité créée par l'éditeur reçoit l'image de remplacement
magenta (`entity_writer.dart:13`), qui doit se voir.

**A23 — La créature s'arrondit à l'entier quand elle en est à 10 % près et qu'il tient** *(T, filtre 1 ; tranché par
l'orchestrateur)*. La fenêtre maximisée d'un écran 1080p laisse au jeu environ 1920 × 1009 pixels (mesuré à la vague 2,
[spec](2026-11-25-p05-cadres-et-decors-design.md) §2.2). B105 dit expressément que B86 « ne change pas », et B86 ouvre
la fenêtre maximisée pour qu'un écran 1080p voie le plateau net dès l'ouverture : l'échelle suivie à la lettre de la
hauteur (0,934, lissée) contredirait B86 ; l'échelle lue sur la hauteur du moniteur ne tiendrait plus l'arc dans une
fenêtre restaurée. L'arrondi de B90 — amendée par B105 pour ses valeurs, sans que son arrondi soit contredit — tient B86
et tous les exemples de B105 : la créature est à la hauteur de l'écran divisée par 1080, en pixels physiques, **arrondie à
l'entier le plus proche quand elle en est à 10 % près, que cet entier vaut au moins 1 et qu'il tient** ; nette alors,
lissée sinon. 1920 × 1009 donne ×1, net ; 1440p (1,333), 2880 × 1800 (1,506 dans Chrome, 1,667 en plein écran) restent
lissés ; 4K donne ×2, net. « Il tient » se lit comme dans B90 : l'ombre du héros reste au-dessus du haut de la main au
repos (§5.1). Écartées : B105 suivie à la lettre (contre B86) ; la hauteur du moniteur (l'arc ne tient plus dans une
fenêtre restaurée de 1280 × 720).

Les arbitrages **A24 à A32** sont nés de la correction du premier tour de vérification ; leurs options écartées sont au
compte rendu de la correction.

**A24 — Le contour et le halo sont une dilatation carrée de la silhouette, en px réf** *(T, filtres 1 puis 6)*. Le contour
de B107 suit la silhouette, traits d'un pixel compris (B96) : il est **la silhouette teinte dilatée par un carré de rayon
2 px réf, sous la créature**, qui n'en laisse voir que l'anneau — la recette de la maquette (`maquette_barre.py:108`,
`MaxFilter(5)` moins le corps). `SilhouetteFx` dessine le sprite teinté sous `Paint.imageFilter` =
`ImageFilter.dilate(radiusX: r, radiusY: r)`. Le halo ambre est la même silhouette sous
`ImageFilter.compose(outer: ImageFilter.blur(σ = 5 px réf), inner: ImageFilter.dilate(4 px réf))`, à l'alpha 150
(`maquette_barre.py:111-112`) ; celui de la Foudre suit la même recette, en jaune et pulsant. Les rayons sont donnés dans le
repère de l'entité, `r = 2·s / e`, `e` son échelle absolue (`s·k` au repos, `s·inspectionFactor` dans la fiche, §5.5) : l'anneau
garde 2 px réf à toute échelle, réduite par l'arc comme agrandie par la fiche, que la maquette cerne après l'agrandissement
(`maquette_fiche.py:76-80`). La silhouette décalée dans huit directions laissait des trous sur une hampe d'un pixel, une
diagonale, une pointe ; `MaskFilter.blur` sur une image floute son rectangle, et le halo redevenait rectangulaire
(`charge_halo.dart:53-59` et `hero_card.dart:90-100` floutent aujourd'hui un rectangle). La dilatation pure,
`SpriteMask.dilated(rayon)`, reste celle de `hitMask` (A5), que les tests vérifient sur la hampe, la diagonale et la
pointe ; l'anneau dessiné se regarde sur Windows et sur le web (M24).

**A25 — `SilhouetteFx` est le sprite de la créature** *(T, filtre 5)*. Une priorité vaut pour tout un composant : un enfant
ne peut pas dessiner sous la créature et sur elle à la fois. `SilhouetteFx` étend donc le `SpriteComponent` de la créature
et devient le `sprite` de l'entité : son `render` dessine les modes du dessous, **l'ombre**, la créature, puis ceux du
dessus. L'ombre passe ainsi par-dessus l'anneau et les halos, comme dans la maquette, qui cerne le corps puis compose le
sprite, ombre comprise, par-dessus (`maquette_barre.py:100-101`, `:188-189`) : opaque, elle cache l'anneau sous les pieds au
lieu d'être traversée par lui. `SilhouetteFx` dessine donc l'ombre (A3) — jamais teintée, jamais dilatée —, qui n'est plus
un enfant à part. Les teintes et l'opacité qui jouent aujourd'hui sur `sprite` (`combat_entity.dart:270-275`) gardent leur
cible, et ses modes suivent son opacité.

**A26 — Les modes se cumulent, des canaux indépendants** *(T, filtre 6)*. Chaque mode est un canal indépendant, que
l'entité allume et éteint : une Foudre chargée ciblée ou ouverte, un ennemi gelé ciblé portent deux canaux. Leur ordre se
voit : c'est P10 (provisoire), appliquée ici — du dessous au dessus, le halo jaune de la Foudre, le halo ambre, le contour
(cyan ou ambre), l'éclat d'un coup sur l'armure, l'ombre (A25), **la créature**, le voile de gel. L'ambre, l'état que le
joueur vient de choisir, passe sur le jaune ; le contour se lit sur les deux halos ; le voile, qui couvre la créature, reste
au-dessus d'elle comme la gangue aujourd'hui (`TargetOutline` à 3, `FrostShell` à 4 et `ChargeHalo` à 5 sont tous trois
sur la carte, `target_outline.dart:17`, `frost_shell.dart:19`, `charge_halo.dart:14`).

**A27 — Le survol prend le dessiné par-dessus, sauf dans le tiroir ouvert** *(T, filtre 6)*. Aujourd'hui, la carte survolée
garde le survol tant que le pointeur reste dans sa zone, parce qu'elle passe alors au-dessus de ses voisines
(`entity_hover.dart:70-74`, `:82-83`) ; le lâcher prend le dessiné par-dessus (`card_interaction_handler.dart:163-166`), et
l'appui aussi, que Flame donne au dernier dessiné. A6 retire ce passage au-dessus : la règle gardée ferait désigner au survol
un ennemi et à l'appui un autre. Le survol prend donc le dessiné par-dessus, comme l'appui et le lâcher, et **la courante ne
l'emporte que dans le rectangle de son tiroir ouvert** (A20), dessiné au-dessus de toutes les entités : pour le survol,
l'appui et le lâcher, ce rectangle appartient à son ennemi avant toute autre zone.

**A28 — `ChargeHalo` se fond dans `SilhouetteFx`** *(T, filtre 5)*. Le composant part. Restent sa couleur, que le « +N »
d'un coup de Foudre lit (`combat_entity.dart:351`), et sa pulsation (naissance, pouls, creux, fondu,
`charge_halo.dart:15-18`, `:29-38`) : elles deviennent les constantes du halo jaune de `SilhouetteFx`, que
`combat_entity.dart:351` lit à leur place. `charge_halo.dart` part, sans doublon.

**A29 — L'état des médaillons : ce que Flame tient, il le lit ; ce que `GameScreen` décide, il le pose** *(T, filtre 5)*. Le
médaillon a besoin de ce que `SignatureBar` reçoit aujourd'hui (`game_screen.dart:683-707`). Flame lit les signatures et
les stats du héros sur `currentRunState`, le combat sur `currentCombatState`, `chargeCatalog`, la couleur de la classe sur
`availableHeroes`. `GameScreen` pose deux setters, sur le modèle d'`awaitingEnemyTarget` (`heros_draft_game.dart:191-199`) :
`armedSignatureId` (la signature armée, ou nulle) et `signaturesInteractive` (`isPlayerActionable` et le combat en cours,
`game_screen.dart:568-570`). Le constructeur de `HerosDraftGame` reçoit le reste : `effectIcons` (l'icône, P3),
`onSignatureTap(id)` — `GameScreen` y garde `_playSignature`, `_armSignature`, `_disarmSignature` et le son de mana
insuffisant — et `onSignatureDetail(SignatureDetailRequest?)`.

**A30 — Les images d'une classe sont deux à deux distinctes** *(T, filtre 4)*. `classCard` vaut `{id}.png`
(`entity_descriptor.dart:626`) : une classe d'id `combat` ou `combat_shadow` partagerait son illustration avec son sprite ou
son ombre de combat, et l'éditeur n'y déposerait qu'un remplacement (`entity_writer.dart:220-230`). Plutôt que d'interdire
deux ids, `HeroData.fromJson` refuse une classe dont deux chemins d'image (`classCard`, `combatSprite`, `combatShadow`,
`iconPath`) sont égaux : le chargeur accumule la faute, l'éditeur la reçoit par `construct` (`entity_descriptor.dart:645`,
`entity_validator.dart:600-602`).

**A31 — Un ennemi dont le tier n'a pas de marque lève, comme aujourd'hui** *(T, filtre 5)*. `markFor(tier)` rend `null`
pour un tier sans marque — ce que donne un registre de test vide. `StateSyncSystem` lève alors un `StateError` à la
création de l'ennemi, comme pour un tier sans cadre aujourd'hui (`state_sync_system.dart:169-176`) : le chargement refuse ce
cas (§4.2), et un repli silencieux masquerait un bug de données (la règle écrite `state_sync_system.dart:50-52`). Les tests
qui montent des ennemis reçoivent les marques par leur fixture (§4.5).

**A32 — Les points de lancer et le repli d'une carte de zone suivent l'arc** *(T, filtre 6)*. Sans cible, la carte d'une
zone vise aujourd'hui (W/2, 0,25·H) (`card_animator.dart:270-272`), désormais au-dessus des têtes ; ses points de lancer,
(W/2, 0,45·H) (`:219`, `:269`, `:340`), tombent dans le corps de l'ennemi du centre. Le repli vise la moyenne des
`bodyCenter` des ennemis vivants ; les points de lancer passent au px réf (960, 570), entre les pieds de l'ennemi du centre
(530) et la tête du héros (610), porté à l'écran comme l'arc (§5.3). **Ce point est le haut de la barre du héros**
(`crown.y − 40` = 570, §5.6), sous ses deux nombres (538) : il est gardé en connaissance de cause. Le point de lancer est
le centre de la carte jouée, qui y vole avant de partir (`card_animator.dart:226-233`, `:280-287`, `:346-353`) : à la
taille de la main, 233 px réf de haut en 1080p (196 × 1,35 × 0,88), plus que l'écart de 80 entre les pieds du centre (530) et
la tête du héros (610), elle couvre l'un ou l'autre où qu'on la pose entre l'arc et le héros — à 570, la bande de 454 à
686 —, et aucun point n'y est libre. À 570, elle cache un instant la tête et la barre du héros et
les pieds de l'ennemi du centre ; à 0,45·H, elle cachait le corps de l'ennemi visé.

### 1.3. Les questions P laissées ouvertes

**Les questions de classe P, appliquées à titre provisoire** et marquées « (provisoire) » là où elles s'appliquent —
aucune n'est donnée par B94 à B117 ni par les maquettes. Chacune attend la réponse du propriétaire ; l'option appliquée
est la recommandation :

| # | Question | Options | Appliqué (provisoire) — la recommandation |
|:---|:---|:---|:---|
| **P1** | Les languettes du héros au-delà de trois par flanc (la diapositive 59 le pose « à confirmer », B103 ne le tranche pas) | toutes, la colonne descendant vers la main ; trois puis « +N », la règle des ennemis ; resserrées | **Trois par flanc puis « +N »** ; le détail est la fiche (B113) |
| **P2** | Ce qui fait redescendre la main, et ce que fait le premier toucher (B109 et B117 disent ce qui la remonte) | la main remontée tant qu'une carte la retient, ou jusqu'à un délai ; le premier toucher qui remonte seulement, ou qui remonte et focalise | **La main reste remontée tant qu'une carte est focalisée ou glissée, et, à la souris, tant que le pointeur reste sur l'une de ses cartes telle qu'elle se dessine — la survolée dans sa pose survolée — ou sur une pose au repos (§5.11). Au doigt, le premier toucher d'une carte de la main au repos la remonte et ne fait rien d'autre ; un appui hors d'une carte la redescend. Elle est au repos pendant le tour ennemi et sous une fiche ouverte** |
| **P3** | Ce que la maquette ne montre pas d'un médaillon | l'icône : celle du premier effet, celle du type de carte, l'émoji de la maquette ; le détail : la tuile déployée, une infobulle, rien | **L'icône du premier effet** (`EffectIconTable`) ; **la couleur et les états de la tuile d'aujourd'hui** (inactif estompé, recharge voilée avec son compte, coût en rouge sans mana, armé pulsant — `signature_bar.dart:597-605`) ; **au survol ou à l'appui long, la tuile déployée d'aujourd'hui**, à côté du médaillon, vers l'extérieur ; l'invite « Choisissez une cible » sous le médaillon armé ; au-delà de deux signatures, une de chaque côté en alternant, empilées de 100 px réf vers le haut |
| **P4** | Ce que la maquette ne montre pas de l'orbe et du sceau (les libellés des piles, eux, y sont : `maquette_interfaces.py:418-419`) | la légende sous l'orbe ou dans son infobulle ; les avertissements au-dessus du compteur ou à côté du sceau | **La légende de la réserve** (*Canalisation*) sous l'orbe ; **les avertissements de mana** au-dessus du compteur de tours, centrés sur le sceau |
| **P5** | Le haut de la fiche du héros (la maquette écrit « Acte 1 · Niveau 3 », que B113 ne liste pas) | le nom de la classe seul ; avec l'acte et le niveau de la carte ; avec le niveau du héros | **Le nom de la classe, puis le niveau du héros** (« Niv. 3 », `levelLabel`), comme la fiche d'un ennemi |
| **P6** | Les textes des cinq étapes du tutoriel qui décrivent l'ancien écran, et ses **quatre** visuels — trois illustrations et le schéma des languettes (§8) | les textes de §8 ; d'autres formulations ; les illustrations en schéma de la scène ou en capture du jeu | **Les textes de §8, en français et en anglais** — la fiche en une phrase (B37) — et les trois illustrations en schémas de la scène neuve, plus le schéma des languettes du héros |
| **P7** | Un écran plus large que 16:9, et d'abord la fenêtre maximisée de 1080p (1920 × 1009, rapport 1,903, le défaut de B86) : le décor y couvre par sa largeur et se rogne en haut et en bas (B88, `decor_fit.dart:24-30`) ; l'arc, posé depuis le haut par `s`, ne tombe plus sur son sol peint | **(a) l'arc par `s`** — en 1920 × 1009, les pieds de l'arc et du héros 36 px réf (35,5) sous leur sol peint, partout ; tout reste ×1 et net, l'Orc du centre tient avec 33 px réf de marge (`g` = 52,3), sa fiche ×1,62, l'ombre du héros 11 px au-dessus de la main au repos ; en 21:9 (2560 × 1080), les pieds du centre 3 px réf sous leur sol peint, ceux des bords 53 au-dessus, le héros 133 au-dessus de sa place peinte. **(b) le plateau calé sur le rognage du décor**, décalé de `Δ = (H − 1080·s)/2` — en 1920 × 1009, Δ = −35,5 : les pieds sur leur sol peint, l'ombre du héros 46 px au-dessus de la main ; le coût est en haut, où tout monte de 35,5 contre les icônes (`g` = 87,8) : la limite du centre au tier 3 tombe à 287 px réf, **l'Orc du centre (290) réduit tout le groupe à `k` = 0,990, qui se lisse** — le défaut de B86 perd le net dès qu'un Orc est au centre —, sa fiche passe à ×1,50 ; l'arrondi d'A23 tient alors plus bas (1920 × 985 deviendrait net) ; en 21:9, Δ = 0 : (b) y est (a), aucun décalage ne posant l'arc entier sur un décor agrandi de 4/3 quand le plateau ne l'est pas. *Écartée* : le décor calé en haut, rogné en bas seulement, qui amende B88 (« centré », filtre 1) | **(a) l'arc par `s`** : le sol de l'arène est libre et plat sous les pieds et à la place du héros (B111), aucun repère peint ne trahit 36 px, quand (b) lisse le plateau du cas par défaut ; contrôlé en M21 et M22 |
| **P8** | La place de l'infobulle d'une carte (`CombatTooltipOverlay`), qui couvre aujourd'hui, en 1080p, x 810–1110 et y 680–810 (`combat_tooltip_overlay.dart:20-29`) : le torse du héros au moment où une carte sur soi attend qu'on le touche, et le haut de la carte focalisée | sa place d'aujourd'hui ; fixe à gauche du héros, au-dessus de l'orbe ; à côté du héros, du côté opposé à la carte focalisée ; au-dessus de la carte focalisée (sur la tête du héros ou l'ennemi du centre) | **À côté du héros, du côté opposé à la carte focalisée** — à gauche pour la carte du milieu —, son bord intérieur à 16 px réf × `u` au-delà du médaillon de ce côté, son haut à `H − 360·u` (720 en 1080p : sous les pieds des bords de l'arc, au-dessus de l'orbe et du sceau) ; §7.4 |
| **P9** | Le sceau de fin de tour inactif (tour ennemi, animation d'une carte) et son second clic de confirmation quand il reste du mana, que ni la maquette ni P4 ne montrent | inactif : estompé, caché, ou inchangé mais sourd ; confirmation : l'avertissement seul, ou le sceau qui change aussi (pulsation, « Confirmer ? »), ou un second clic borné dans le temps | **Ce que le jeu fait aujourd'hui** : inactif, le sceau estompé et désaturé comme le bouton désactivé (`turn_control_panel.dart:141`), sans appui ; avec du mana, le premier clic montre l'avertissement de mana restant (ou de réserve, sous *Canalisation*) au-dessus du compteur (P4) sans changer le sceau, le second confirme, et une carte ou une signature payée retire l'avertissement (`game_screen.dart:428-436`, `:654-672`) ; §7.2 |
| **P10** | L'ordre dans lequel les effets cumulés d'une silhouette se superposent (A26) — une Foudre chargée sur un ennemi ciblé ou ouvert, un ennemi gelé ciblé —, que ni B32 ni B107 ne donnent. Aujourd'hui, le halo jaune passe au-dessus du contour (`TargetOutline` à 3, `ChargeHalo` à 5 : `target_outline.dart:17`, `charge_halo.dart:14`) | **l'ordre d'A26** : sous la créature, du dessous au dessus, le halo jaune, le halo ambre, le contour, l'éclat, puis l'ombre ; le voile de gel sur la créature · **l'ordre d'aujourd'hui** : le contour sous le halo jaune, le jaune au-dessus de l'ambre · le dernier allumé au-dessus des autres | **L'ordre d'A26** : l'ambre, l'état que le joueur vient de choisir, passe sur le jaune, et le contour de ciblage reste lisible sur les deux halos ; §6.3, M27 |

---

## 2. Périmètre

**Dans le lot** : les métriques, le masque et l'ombre d'un sprite ; l'arc, l'ordre de dessin, l'échelle ; l'entité
composée, ennemi et héros, ancrée au sol ; la barre, la marque, les pastilles et les statuts au-dessus d'un ennemi ; la
barre, la Puissance, l'armure et les languettes du héros ; le peintre de silhouette ; l'appui au masque ; les deux
fiches ; les médaillons ; l'interface sans panneau ; la main au repos et remontée ; les infobulles ; les sprites neufs,
leurs ombres, les marques, l'arène des pins ; l'export ; le tutoriel ; le retrait de ce que la vague 2 a construit et qui
ne sert plus.

| Hors du lot | Où |
|:---|:---|
| La demi-place du Rat, les six ennemis du tier 1, la sixième place à la composition (`combat_controller.dart:149` en tient cinq) | Vague 4 ; l'arc les reçoit (§5.3) |
| La meute, qui compte pour deux places (B21) | Vague 5 |
| Tout ennemi neuf (le Kobold, dont le sprite existe ; la Faucheuse), tout mécanisme (l'esquive, le butin, la riposte) | Vagues 4 à 10 |
| Toute reprise du langage des intentions (le « +1 », B56) | La première intention à trois effets |
| Le cimetière et le donjon dans le jeu ; le décor du repos et des autres écrans (B76) | Les lieux, après `0.7.0` ; hors vague |
| Une règle pour les créatures sombres ; le cadre des boss ; tout équilibrage | La première créature sombre ; les boss ; la vague 7 |
| La retouche des yeux de l'Orc (fiche, prérequis 2) | Art, à la main ; la même commande réexporte (§11) |
| La copie de sauvegarde du LoRA (B98) | Hors vague |

### 2.1. Les transitions

| Frontière | État | Réglé par |
|:---|:---|:---|
| Partie 1 → partie 2 | Les fonctions pures existent, lues par leurs tests seuls ; le héros porte `combatSprite` sans qu'il se dessine ; les marques se chargent sans se dessiner. **Le jeu est celui de la première partie** | La partie 2, sur la même branche, avant toute fusion (§13) |
| `0.6.3` → `0.6.4` | L'arc est écrit pour toute largeur et tout nombre d'ennemis ; le combat n'en pose que cinq. Deux rats côte à côte porteront des barres de 176 px réf plus larges qu'eux, qui se chevaucheront : à juger à la vague 4 | Vague 4 |
| `0.6.3` → `0.6.4` | Les statuts n'ont que des altérations, des bonus et des charges ; l'esquive et le butin (B55, B57) n'ont pas d'icône | Vague 4 |
| `0.6.3` → après `0.7.0` | Un seul lieu ; la couture ne porte plus que des décors | Les lieux |
| Sauvegardes | Aucune ne se transfère avant la `1.0.0` | §10 |

### 2.2. L'état mesuré

Les prémisses de la fiche, du rapport du code et de l'étude, re-mesurées le 29/11 :

| Prémisse | Mesure | Où |
|:---|:---|:---|
| Les quatre `sprite.png` sont d'anciennes peintures | Vrai : 1696 × 2528, le Squelette 1694 × 2528 ; les trois `classCard` aussi | en-têtes PNG |
| Les sprites neufs sont livrés dans `art_src/` | Vrai : Slime 162 × 152, Gobelin 198 × 278, Squelette 166 × 286, Orc 280 × 306, Paladin 238 × 346, Mage 229 × 346, Berserker 233 × 346 ; indexés, 25 couleurs (24 et la transparence) ; deux calques, Ombre puis Créature, **tous deux visibles** | `art_src/sprites/*/…/*.aseprite`, exportés calque par calque |
| Le sol à 12 pixels du bas (B94) | Vrai : la dernière rangée opaque de la créature est `H − 13`, la ligne de sol `H − 12` ; marge transparente de 4 pixels en haut, à gauche et à droite (5 à droite pour la Mage, 229 − 220 − 4) ; alpha 0 ou 255 seulement | idem |
| Les hauteurs validées | Vrai : Slime 136, Gobelin 262, Squelette 270, Orc 290, les trois héros 330 ; largeurs 154, 190, 158, 272, 230, 220, 225 | boîtes opaques |
| L'ombre est « dans son calque à part » | Vrai, mais **elle dépasse la silhouette** : une ellipse opaque d'une seule couleur sur les rangées `H − 17` à `H − 9`, 4 sous le sol, 5 au-dessus, sous les pieds (Slime : 369 pixels d'ombre hors de la créature) ; aplatie, elle entrerait dans le masque (A3) | idem |
| L'écusson et les gemmes sont dans `art_src/cadres/` | Vrai : calques « Écusson » et « Gemmes » des cinq cadres ; leur union est centrée sur le canevas, et **son bas tombe sur le haut de la fenêtre** aux cinq tiers ; rognée, elle mesure 12 × 12, 28 × 12, 32 × 16, 38 × 17, 44 × 18 pixels de cadre | `tier_<n>.aseprite`, exportés calque par calque |
| Le décor du jeu est l'arène des pins (B116) | Vrai : `forest_arene_pins_detail.aseprite`, 640 × 360, un calque « Décor », RGBA 32 bits | en-tête Aseprite |
| Les intentions sont dans un panneau Flutter | Vrai : `combat_side_panels.dart:127-139` ; le panneau des effets du héros `:114-125` | |
| Le héros est une carte peinte à `scaleFactor × 1,3` | Vrai : `hero_card.dart:29-33`, `:132`, centré à 0,51 de la hauteur, recopié en dur (`heros_draft_game.dart:86`, `state_sync_system.dart:61`) | |
| « Une dizaine de sites » s'ancrent à la carte | **Vingt sites, dans cinq fichiers** : `combat_entity.dart:239`, `:352`, `:369-375`, `:385-392`, `:487`, `:497`, `:518-525` ; `enemy_card.dart:453`, `:482` ; `hero_card.dart:211-216`, `:263` ; `combat_visual_system.dart:52-54`, `:60-62`, `:73-74` ; `card_animator.dart:220`, `:271-272`, `:305-306`, `:314-315`, `:399` (et `:433`), `:556` (et `:562`) | §5.12 |
| La main est centrée à 0,77·H | Vrai : le cercle de l'éventail a son centre en `H + 1,5·H − 0,23·H` (`layout_system.dart:29-32`) ; la main remontée le place à `0,8815·H` (A14) | |
| Le HUD prend l'appui au-dessus de Flame | Vrai : le `Stack` de `game_screen.dart:596-743` pose le HUD après le `GameWidget` (`:600-605`) | |

**Les prémisses trouvées fausses**, relevées pour l'orchestrateur :

- **« Au centre, une créature ne dépasse pas environ 298 pixels de haut »** (fiche, pièges ; étude §4.3) : mesuré sur
  l'arc d'avant B109, pieds du centre en y = 390 (`maquette_interfaces.py:62-63`, héros à 800), et avec la seule
  barre au-dessus de la tête (`creature_arc.py:32`, 36 px). Sur l'arc descendu, pieds en y = 530, avec la pile
  complète de B102 et B103 (§5.6), la limite est **327 px au tier 1, 319 au tier 3, 315 au tier 5** : les quatre ennemis
  du jeu tiennent au centre, l'Orc avec 29 px de marge.
- **« La hauteur reste 268 px en 1080p »** (rapport, point 4) : le héros est validé à 330 (fiche, prérequis 3).
- **« Le panneau des effets du héros disparaît »** : `StatusEffectsPanel` a un second lecteur, le tutoriel
  (`tutorial_elements_widget.dart:472`) ; le widget ne part qu'avec la reprise du tutoriel (§8).
- **« Un sprite … exporté … ses calques visibles aplatis »** (`art_src/docs/workflow_creature.md:512`) : l'ombre serait
  aplatie dans la créature (A3).
- **« La table des cadres : garder, changer de sens »** (rapport §3) : valait avec la ronce autour de la barre, que B102
  retire (A9).
- **`creature_arc.py`, l'outil qui a validé les sprites, pose la dernière rangée des pieds sur le point de l'arc**
  (`top = fy − (H − 13)`) : le jeu pose la ligne de sol, un pixel plus bas. Sans conséquence visible.
- **La maquette sur laquelle B109 est tranché** fait sortir la carte survolée ×1,2, 60 px plus haut, droite
  (diapositive 54) ; le jeu d'aujourd'hui la grossit sur place, inclinée (`card_animation_system.dart:40`) : la
  maquette fait foi (A14).

---

## 3. Où vit chaque chose

| Élément | Couche | Fichier | Pourquoi |
|:---|:---|:---|:---|
| Le sprite et l'ombre d'un ennemi | Donnée | `assets/data/enemies/<id>/sprite.png`, `sprite_shadow.png` ; `enemy.json` gagne `shadowPath` | A3, A22 |
| Le sprite et l'ombre d'un héros | Donnée | `assets/data/classes/<id>/combat.png`, `combat_shadow.png` ; `class.json` gagne `combatSprite`, `combatShadow` | A22 |
| La marque d'un tier | Donnée | `assets/data/tier_marks/tier_<n>.png` *(nouveau)* | A9 |
| Son catalogue | Données | `lib/models/data/tier_mark_data.dart` *(nouveau)* : `TierMarkCatalog`, remplace `tier_frame_data.dart` | Lu dans le manifeste, sans JSON |
| Le chargement et ses refus | Service | `lib/services/game_data_service.dart` | §4.4 |
| Les métriques, le masque, la zone | Calcul pur | `lib/game/systems/sprite_metrics.dart` *(nouveau)* : `SpriteMetrics`, `SpriteMask`, `EntityZone` | A2, A5 |
| L'arc, la profondeur | Calcul pur | `lib/game/systems/arc_layout.dart` *(nouveau)* : `placeOnArc`, `ArcPlacement`, `depthRanks` ; remplace `enemy_row.dart` | A6, A7 |
| L'échelle du plateau | Calcul pur | `lib/game/systems/board_unit.dart` *(nouveau)* : `BoardUnit` ; remplace `board_scale.dart` | A8, §5.1 |
| La pile d'ornements, les statuts montrés, les places du héros | Calcul pur | `lib/game/systems/ornament_layout.dart` *(nouveau)* | §5.6, §5.7, §6.2 |
| Le facteur de la fiche | Calcul pur | `lib/game/systems/inspection_fit.dart` *(nouveau)* | §5.10 |
| Les poses de la main | Calcul pur | `lib/game/systems/hand_geometry.dart` | §5.11 |
| Les places du HUD | Calcul pur | `lib/game/systems/hud_layout.dart` *(nouveau)* : lu par Flutter et par la réserve de la main | §7.2 |
| Les pastilles et leurs textes | Calcul pur | `lib/game/systems/intent_texts.dart` *(nouveau, déménagé)* | A16 |
| L'état d'un médaillon | Calcul pur | `lib/game/systems/signature_state.dart` *(nouveau, déménagé)* : `SignatureTileState`, `signatureTileStateOf` | A11 |
| L'entité composée | Flame | `combat_entity.dart`, `enemy_card.dart`, `hero_card.dart` | §6.1 |
| La barre | Flame | `lib/game/components/entities/combat_health_bar.dart` *(renommé de `enemy_health_bar.dart`)* | A12 |
| La pile au-dessus d'un ennemi | Flame | `lib/game/components/entities/enemy_crest.dart` *(nouveau)* : marque, pastilles, statuts | §6.2 |
| Les statuts cachés | Flame | `lib/game/components/entities/status_drawer.dart` *(nouveau)* | A20 |
| Les languettes du héros | Flame | `status_tabs.dart`, au repos seulement | §6.2 |
| Le peintre de silhouette | Flame | `lib/game/components/visual_effects/silhouette_fx.dart` *(nouveau)* ; `frost_shell.dart` garde ses éclats et `FrostVignette` | A17 |
| Les médaillons | Flame | `lib/game/components/signature_medallion.dart` *(nouveau)* | A11 |
| La fiche, l'arc posé, la main | Flame | `heros_draft_game.dart`, `layout_system.dart`, `card_animation_system.dart` | §5.10, §5.11 |
| Les deux panneaux de fiche | Flutter | `enemy_sheet_panel.dart` ; `hero_sheet_panel.dart`, `hero_sheet_view.dart` *(nouveaux)* | §7.5 |
| La pastille d'intention de la fiche | Flutter | `lib/ui/widgets/hud/intent_pip_chip.dart` *(déménagé de `enemy_intents_panel.dart:342`)* | A16 |
| L'infobulle d'une intention, le détail d'une signature | Flutter | `lib/ui/widgets/hud/intent_tooltip.dart` *(nouveau, le `Tooltip` d'aujourd'hui extrait)* ; `signature_detail.dart` *(renommé de `signature_bar.dart`, la tuile déployée seule)* | A10, A11 |
| L'orbe, le sceau, les piles, la barre du haut | Flutter | `mana_orb.dart`, `end_turn_seal.dart`, `draw_piles.dart` *(nouveaux)* ; `combat_top_bar.dart` | §7.2 |
| L'export | Outil | `art_src/tools/export_jeu.py` | A21 |

**Aucun champ neuf** sur `EnemyInstance`, `EntityStats`, `CombatState` ni `RunState`, hors l'instantané de la donnée
d'un ennemi que `EnemyInstance.toJson` écrit (§10).

---

## 4. Données

### 4.1. Le sprite d'une entité

Un sprite est **deux PNG RGBA de même taille**, la créature et son ombre, exportés de son `.aseprite` (§11). La taille
est libre ; le jeu n'en connaît que ce que l'alpha de la créature dit (§5.2).

| Entité | Champs | Fichiers |
|:---|:---|:---|
| Ennemi | `spritePath` (inchangé), `shadowPath` *(neuf, obligatoire)* | `enemies/<id>/sprite.png`, `enemies/<id>/sprite_shadow.png` |
| Héros | `classCard` (inchangé : sélection, stats, éditeur), `combatSprite`, `combatShadow` *(neufs, obligatoires)* | `classes/<id>/combat.png`, `classes/<id>/combat_shadow.png` |

`EnemyData` et `HeroData` (`hero_data.dart:16`, `:92`) lisent les champs neufs ; un champ absent fait échouer le
chargement de l'entité, comme `classCard`. `classCard` ne sert plus en combat : `HeroCard` le lisait
(`state_sync_system.dart:59`). Une classe dont deux chemins d'image sont égaux est refusée (A30) : une classe d'id
`combat` ou `combat_shadow` ne se charge pas. **`enemy.json` n'a pas de point d'ancrage** (B102).

### 4.2. La marque du tier

```
assets/data/tier_marks/
├── tier_1.png    # 12 × 12 pixels de cadre : l'écusson et la gemme verte
├── tier_2.png    # 28 × 12
├── tier_3.png    # 32 × 16
├── tier_4.png    # 38 × 17
└── tier_5.png    # 44 × 18
```

Les calques « Écusson » et « Gemmes » de `art_src/cadres/tier_<n>.aseprite`, rognés sur leurs pixels opaques. Le
fichier est la marque du tier que son nom donne ; aucun JSON. `TierMarkCatalog.fromAssetKeys(keys)` lit les clés
`assets/data/tier_marks/<fichier>` et rend `markFor(tier)`, ou `null` — qu'un ennemi né sur ce tier fait lever (A31).
**Refusés au chargement** : un nom autre que
`tier_<n>.png`, `n` entier ≥ 1 ; un fichier qui n'est pas un `.png` en minuscules ; **un ennemi dont le tier n'a pas de
marque**, le message nommant l'ennemi et son tier — la règle de `tierFrameFaults` (`game_data_service.dart:242-255`),
seule survivante de cette fonction. Les marques des tiers 4 et 5 sont exportées : le code reçoit les cinq tiers (B61).

### 4.3. Le lieu

`LocationCatalog` (`location_data.dart`) perd les fonds de fenêtre : `windowBackgrounds` (`:24`), `_windowPattern` et
`_windowNumbers` (`:52-53`), la faute « trois fonds exactement » (`:103-109`). Un `window_<n>.png` laissé dans le dossier
devient « nom de fichier inconnu », comme tout fichier que `DecorScreen` ne connaît pas. Le reste ne change pas : un seul
lieu, `combat.png` obligatoire, `DecorScreen`, `currentLocationProvider`. Le `combat.png` de la forêt devient l'arène des
pins (B116), à 640 × 360.

### 4.4. Le chargement

`loadGameDataRegistry` remplace `loadDocument('assets/data/tier_frames.json', …)` et `tierFrameFaults`
(`game_data_service.dart:185-207`) par `assetsMatching('assets/data/tier_marks/*')`, `TierMarkCatalog.fromAssetKeys` et
la faute d'un tier sans marque. `GameDataRegistry.tierFrames` (`game_data_registry.dart:57`) devient `tierMarks`, vide par
défaut pour les registres des tests. `imagesToPreload` (`:95-100`) rend les sprites et les ombres des ennemis, ceux de
combat des héros, les marques et les images du lieu : **`classCard` n'y est plus**, Flame ne le dessine plus.

### 4.5. Ce qui disparaît

| Quoi | Où |
|:---|:---|
| `tier_frames.json`, `assets/data/frames/`, sa ligne au `pubspec.yaml` (`:59`) | Données |
| `tier_frame_data.dart`, `tierFrameFaults` ; `tier_frame_fixture.dart`, remplacée par `tier_mark_fixture.dart`, qui fournit les marques dès 1.3, à côté des cadres jusqu'à 2.1 | Modèle, service, tests |
| Les trois `locations/forest/window_<n>.png` ; `windowBackgrounds` et sa faute | Données, `location_data.dart` |
| Les quatre peintures `enemies/<id>/sprite.png`, remplacées par les sprites neufs | Données |
| `window_background.dart`, `creature_fit.dart`, `board_scale.dart`, `enemy_row.dart` | Calculs purs |
| `enemyWindowRect`, `enemyTemplateRect`, `enemyZoneRect`, `unfoldsInward` (`entity_hover.dart:8-41`) | Calculs purs |
| `TargetOutline`, `ChargeHalo` et son fichier, `charge_halo.dart` (sa couleur et sa pulsation passent à `SilhouetteFx`, A28), `HealthBarComponent`, `PlayerHealthBar` | Composants |
| Les languettes des ennemis ; le déroulé des languettes (`combat_entity.dart:127-149`) | Composants |
| Le déroulé de `StatusTabs`, qui reste au repos, redessiné aux mesures de la maquette (36 × 46 px réf, lues dans `ornament_layout`, §6.2) : `_unfolded`, `_inward`, `setUnfolded`, `unfoldedWidth`, `_unfoldedRect` et le dessin déroulé de chaque entrée (`status_tabs.dart:67-68`, `:97-158`, `:213`, `:283-301`) ; `StatusReadout.subtitle` (`status_readout.dart:33`), que seul ce dessin lit (`status_tabs.dart:284`), et ses quatre écritures (`:82-83`, `:178`, `:187-189`) | Composants, calcul pur |
| `EnemyIntentsPanel`, avec la reprise du tutoriel, son second lecteur (2.7, A16) ; `CombatSidePanels`, `CombatBottomHud`, `TurnControlPanel`, la bande de `SignatureBar` (`signatureBandPlacement`, `_RenderSignatureBand`) et `CombatTopBar.bandTop` (`combat_top_bar.dart:10`), que seule la bande lit (`signature_bar.dart:46`) | Flutter |
| `StatusEffectsPanel`, avec la reprise du tutoriel (§8) | Flutter |
| Dans `GameScreen` : `screenWidth`, `isMobile`, `textScaleFactor`, `baseHudHeight`, `hudHeight`, `hudWidth` (`game_screen.dart:559-564`), que seul `CombatBottomHud` lit (`:628-629`) | Flutter |
| Dans `GameConstants` : `priorityEntityHovered`, `inspectionScale`, `handSideReserve`, `enemyHealthBarTop`, `enemyWindow*`, `enemyTemplate*`, `statusTab*`, `enemySlotTabWidth`, `enemyRow*`, `enemyFrameReferenceScale`, `enemyFrameReferenceHeight` (`game_constants.dart:15`, `:30`, `:46`, `:49`, `:59-101`) ; la tolérance et l'erreur de l'arrondi (`:102-103`) restent, pour `BoardUnit` (A23) | Constantes |
| Dans `HerosDraftGame` : `heroRowY` (`heros_draft_game.dart:86`), que seul le placement d'aujourd'hui lit (`:464`, `:471`) | Jeu |
| Dans `EnemyCard` : `frame`, `windowBackground`, `_backgroundSprite`, `_frameSprite`, `_smoothCreature`, `_inspectionDrop`, `_droppedPosition`, l'appel à `inspectionShift` (`enemy_card.dart:104-130`, `:228-243`) ; dans `StateSyncSystem`, `_backgroundRandom` et le tirage (`state_sync_system.dart:27`, `:169-186`) ; dans `HeroCard`, `cardWidth`, `cardHeight`, `boardScaleRatio`, `borderInfo` | Composants |
| Les clés ARB que le lot laisse sans lecteur : `drawPile`, `discardPile`, `sheetHp` (§7.6) ; `enemyIntentsTitle` (`enemy_intents_panel.dart:194`) ; les dix-sept de `StatusEffectsPanel` (`noStatusActive`, `playerEffects`, `statusArmorRegen`, `statusChargeCharged`, `statusChargeOpen`, `statusChargePoints`, `statusChargeWeakenNext`, `statusChargeWeakenNow`, `statusHpRegen`, `statusLifesteal`, `statusManaRegen`, `statusMight`, `statusMightRegen`, `statusPoison`, `statusTurns`, `statusVulnerable`, `statusWeakness`) ; les quatre du sous-titre des languettes (`tabTurns`, `tabChargeBonus`, `tabChargeWeakenNext`, `tabChargeWeakenNow`) | ARB, français et anglais |

---

## 5. Le moteur : les calculs

### 5.1. L'échelle — `BoardUnit`

`BoardUnit.of(screen, devicePixelRatio)` rend `s`, la taille logique d'un pixel d'art, et `crisp` (B105, A23). La cible
est `t = hauteur physique / 1080`, en pixels physiques par pixel d'art. Soit `n` l'entier le plus proche de `t` : si
`n ≥ 1`, si `|t − n| ≤ 0,10·n + 1e-9` (la tolérance et l'erreur admise de B90, `enemyFrameSnapTolerance` et
`enemyFrameSnapEpsilon`, `game_constants.dart:102-103`, qui passent à `BoardUnit`) et si `n` tient, l'échelle physique est
`n`, nette ; sinon elle est `t`, lissée. `s` = l'échelle physique / `dpr`. **`n` tient** quand le bas de l'ombre du héros,
`944·s` (ses pieds en 940 px réf, B109, et 4 rangées d'ombre), reste au-dessus du haut de la main au repos, `H − h/2`, `h`
la hauteur d'une carte de la main au repos (§5.11) : l'arrondi vers le haut ne pose jamais le héros sous la main.

| Zone de jeu | `t` | Échelle | |
|:---|:---:|:---:|:---|
| 1920 × 1080 | 1 | **1** | net |
| 1920 × 1009 (fenêtre maximisée, B86) | 0,934 | **1** | net ; l'ombre du héros à 944, la main au repos à partir d'environ 955 |
| 1920 × 985 | 0,912 | 0,912 | lissé : ×1 ne tiendrait pas (l'ombre du héros à 944, la main à partir d'environ 932) |
| 2560 × 1440 | 1,333 | 1,333 | lissé |
| 3840 × 2160 à 2 (logique 1920 × 1080) | 2 | **2** | net ; `s` = 1 |
| 2880 × 1800 dans Chrome à 2 (logique 1440 × 813) | 1,506 | 1,506 | lissé ; `s` = 0,753 |
| 2880 × 1800 en plein écran à 2 (logique 1440 × 900) | 1,667 | 1,667 | lissé |
| 1264 × 681 (fenêtre restaurée) | 0,631 | 0,631 | lissé |

Sur une échelle arrondie, le plateau se pose en px réf × `s` depuis le haut de l'écran, comme en 1080p : dans la fenêtre
maximisée, il est celui du plein écran, ses 71 px du bas en moins — la main au repos, à `scaleFactor`, s'y pose plus bas.
**Le décor, lui, ne se pose pas depuis le haut** : plus large que 16:9 (1,903), la fenêtre le voit couvrir par sa largeur,
centré, rogné de 35,5 px en haut et en bas (B88, `decor_fit.dart:24-30`). Les pieds de l'arc et du héros y tombent donc
36 px réf sous leur sol peint, sur tout l'arc (P7, provisoire : l'arc par `s`).

Le filtrage suit l'échelle physique de chaque dessin : une entité est nette si et seulement si son échelle physique
affichée, `s·k·f·dpr` (`k` la réduction de l'arc, `f = inspectionFactor / k` l'agrandissement de la fiche, 1 au repos :
dans la fiche, `s·inspectionFactor·dpr`, §5.5), est entière à `1e-9`
près — `FilterQuality.none` alors, `medium` sinon, pour la créature et son ombre ; la marque, à `2·s·dpr`, de même. `crisp`
dit seulement que `s·dpr` est entier ; une réduction de l'arc lisse le groupe même sur une échelle arrondie. Le filtrage se
relit à chaque `onGameResize` (comme `_refreshFiltering`, `enemy_card.dart:330-338`), à chaque placement de l'arc et à
chaque fin d'agrandissement — une échelle ×2 nette reste nette, ×1,71 se lisse. Les ornements sont à `2·s` (A8) ; leurs textes et leurs formes se dessinent en vecteurs.
Le décor garde `decorFitFor` (B88), le héros quitte `scaleFactor` (ADR-002), la main et le HUD le gardent (A15).

### 5.2. Les métriques d'un sprite — `SpriteMetrics`

`SpriteMetrics.fromRgba(Uint8List bytes, int width, int height)`, en pixels d'art :

| Mesure | Définition |
|:---|:---|
| `box` | Le rectangle des pixels d'alpha non nul de la créature |
| `ground` | `height − 12` (B94) : la ligne de sol, quelle que soit la dernière rangée opaque — une arme ou une queue peut descendre plus bas |
| `feetX` | `width ~/ 2` : l'axe des pieds |
| `top` | `box.top` : le pixel opaque le plus haut, arme comprise (B102) |
| `left`, `right` | `feetX − box.left`, `box.right − feetX` : l'étendue de la silhouette de part et d'autre des pieds, ce que lit l'arc |
| `height` | `ground − top` |
| `mask` | `SpriteMask`, un bit par pixel : alpha non nul |
| `hitMask` | `mask.dilated(4)` (A5) : la dilatation carrée — un pixel est pris si un pixel du masque est à 4 au plus sur chaque axe —, calculée une fois |

Une image entièrement transparente rend une boîte vide et `height` nulle : l'entité ne s'affiche pas et ne se touche pas
(le placement la compte d'une largeur nulle). L'image de remplacement de l'éditeur, opaque, rend sa boîte entière.
**L'ombre n'est jamais mesurée** : elle n'a pas de métriques.

**Les accesseurs** de `CombatEntity`, absolus, à l'échelle affichée, qui remplacent `anchorLocalRect`, `windowLocalRect` et
`bodyLocalRect` (`combat_entity.dart:40-48`) : **`feet`**, le point d'ancrage (A4) ; **`crown`**, `(feet.x, y du pixel le
plus haut)`, où s'empilent la barre et les textes ; **`bodyCenter`**, `(feet.x, milieu de crown et feet)`, où frappent les
cartes et partent les particules ; **`silhouetteRect`**, la boîte de la créature ; **`zone`**, une `EntityZone` (A5).

`EntityZone` est pure : un `SpriteMask` et la transformation qui le pose sur le canevas, plus une liste de rectangles ;
`contains(Offset)` les lit tous. `pickHoveredEntity` (`entity_hover.dart:75-89`) reçoit des `EntityZone` au lieu de
`List<List<Rect>>` ; sa règle devient celle d'A27.

### 5.3. L'arc — `placeOnArc`

En px réf (B104) : l'ellipse de centre `(960, 830)`, de demi-axes 760 et 300 — les pieds de `y = 530` au centre à
`y ≈ 700` aux bords (`decor_gabarit.py:37-39`) : 698,5 aux places extrêmes, à ±64°, que cinq et six entités partagent
(4 × 32° comme 5 × 25,6°) ; côte à côte, un pied ne descend plus bas que si une silhouette étroite touche le bord de la
bande — vers 748 pour une étendue de 39 px réf, au plus 830 où l'ellipse s'arrête ; la bande `[960 − b, 960 + b]`, `b = min(770, W / (2·s))` — 190 à 1730
en 16:9, bornée à l'écran sur un écran plus étroit ; l'écart minimal 24.

`placeOnArc(entities, bandHalfWidth)` reçoit, par entité dans l'ordre du combat, `left`, `right`, `height` (pixels d'art)
et `stack` (px réf, §5.6), et rend `ArcPlacement` : les pieds de chacune en px réf, le facteur commun `k`, le mode. La
règle est celle de `maquette_placement.py:45-78`, au traitement « réduire » retenu (B104) :

1. **Les places de l'arc.** `pas₀` = 32° jusqu'à cinq entités, `128 / (n − 1)` au-delà ; l'entité `i` à l'angle
   `(i − (n − 1)/2) · pas`, ses pieds en `x = 960 + 760·sin θ`, `y = 830 − 300·cos θ`. Elles tiennent si deux voisines sont
   à au moins `right_i + left_{i+1} + 24` et que les bords extrêmes restent dans la bande.
2. **Le resserrement.** Si deux voisines se touchent, on passe à 3. Sinon, tant que la bande déborde, le pas perd 1°,
   jusqu'à 12° ; au-delà, on passe à 3.
3. **Côte à côte.** Les silhouettes rangées à 24 l'une de l'autre, le groupe centré sur 960, chaque pied sur l'ellipse,
   `y = 830 − 300·√(1 − ((x − 960)/760)²)`, `(x − 960)/760` borné à [−1, 1]. Si le groupe ne tient pas dans la bande,
   `k = (largeur de bande − 24·(n − 1)) / Σ(left + right)` : les silhouettes rétrécissent, les écarts non.
4. **La hauteur** (A7). `k_v` = le plus petit, sur les entités, de `(y − g − stack) / height`, `g = 56·u/s` la garde du
   haut (A15 ; 56 en 1080p, 52,3 en 1920 × 1009) ; `k = min(1, k, k_v)`, et en mode côte à côte les places se recalculent
   avec ce `k`.

Une seule entité se pose au centre ; trois prennent les trois places du milieu (diapositive 55). Les rats de la vague 4 et
la meute de la vague 5 se posent par leur largeur, sans règle propre (diapositive 56). **L'écran** reçoit les pieds par
`W/2 + (x − 960)·s`, `y·s` (depuis le haut de l'écran : P7, provisoire), calés sur le pixel physique — arrondis à
`1/dpr` ; l'entité s'affiche à `s·k`, le fichier du
sprite garde sa taille ×1 (B104). Le héros a ses pieds en `(W/2, 940·s)` (B109).

**`depthRanks(feetY)`** rend le rang de chaque entité, du plus haut au plus bas, les égalités dans l'ordre de l'arc (A6).
`LayoutSystem.repositionEnemies` (`layout_system.dart:106-137`) appelle `placeOnArc`, pose chaque ennemi par
`EnemyCard.place` — un écart relatif, qui ne coupe pas une secousse (ADR-121, point 6) — et sa priorité de profondeur ; il
reste le seul écrivain de la place d'un ennemi.

En 1080p, avec les quatre ennemis du jeu (étendues de part et d'autre des pieds : Slime 77, Squelette 79, Gobelin 95,
Orc 136) et cinq au plus : les places à 32° tiennent quand les bords sont des Slimes ou des Squelettes (277 − 79 = 198 ≥ 190) ;
**un Gobelin au bord resserre l'arc à 31°, un Orc au bord à 28°** ; **deux Orcs voisins se touchent** aux places des bords
(280 entre leurs pieds, 296 demandés) et tout le groupe passe côte à côte — cinq Orcs : pieds en x = 368, 664, 960, 1256,
1552. La réduction ne s'atteint pas : il faudrait plus de 1540 px réf de silhouettes (§12.1).

### 5.4. L'ordre de dessin

| Priorité | Ce qui s'y dessine |
|:---|:---|
| −100 | Le décor (`priorityBackground`) |
| −50 | Le givre aux coins (`priorityFrostVignette`) |
| −40 à −1 | Les ennemis, par profondeur (A6) |
| 0 | Le héros |
| 5 | Les statuts cachés d'un ennemi survolé (A20) |
| 9 | Les médaillons (A11) |
| 10 et + | La main, inchangée (10 + i, survolée 100, focalisée 150) |
| 180 | Le voile de la fiche |
| 185 | Les médaillons, tant que le voile est posé |
| 190 | L'entité dont la fiche est ouverte, et pendant son retour |
| 200, 500 | Textes flottants et icônes, carte glissée — inchangés |

**La ligne de ciblage n'est pas à 300 dans le jeu** : `priorityTargetingLine` (300) la range parmi les enfants de
`CombatVisualSystem` (`combat_visual_system.dart:14-17`), composant du jeu à la priorité 0, ajouté avant les entités
(`heros_draft_game.dart:435-442`). Elle se dessine donc au rang 0, avant le héros : sous lui et sous la main comme
aujourd'hui, mais désormais au-dessus des ennemis, passés en priorités négatives (A6). Le lot ne la déplace pas.

Les enfants d'une entité, du dessous au dessus : `SilhouetteFx`, qui dessine ses modes du dessous, l'ombre, la créature
et le voile (A25, A26), puis les ornements. Les particules d'un coup passent à la priorité des textes flottants
(`combat_entity.dart:266` les posait à la priorité de l'entité + 10).

### 5.5. L'échelle d'une entité

L'échelle de repos d'un ennemi est `s·k` ; celle du héros `s`. `inspectionFactor` étant rapporté au sprite ×1, `k` compris
(§5.10), `baseScale` (`enemy_card.dart:55-56`) vaut **`s·inspectionFactor`** quand la fiche est ouverte — et non le repos ×
`inspectionFactor`, qui compterait `k` deux fois ; l'agrandissement relatif au repos est `f = inspectionFactor / k`. Les ornements, enfants de l'entité, portent une échelle qui compense `k` et
l'agrandissement de la fiche : ils restent à `2·s` (ils sont masqués de l'ouverture de la fiche à la fin de son retour,
§5.10) ; ils suivent les sursauts, comme aujourd'hui.

### 5.6. La pile au-dessus d'un ennemi

`ornament_layout.dart`, en px réf depuis `crown`, centrée sur `feet.x` (B102), de bas en haut :

| Élément | Mesure | Source |
|:---|:---|:---|
| La ligne des statuts | Centres à `crown.y − 38`, pas de 46 ; **réservée même vide** : la barre ne saute pas quand un statut paraît | `maquette_statuts.py:72`, `:107-111` |
| La barre | 176 × 26 (88 × 13 pixels de cadre, `enemyHealthBarHeight`), son haut à `crown.y − 86` ; rouge, « PV/PV max », l'armure à côté (A12) | `maquette_statuts.py:108` |
| La marque | La marque du tier à 2 px réf par pixel de cadre (24, 24, 32, 34, 36 px réf de haut), son bas sur le haut de la barre, centrée | §4.2, `maquette_barre.py:72-74` |
| Les pastilles | Une par effet (B6), côte à côte à 6 px réf, hauteur 33, leur bas à 4 px réf au-dessus de la marque | `maquette_interfaces.py:77-87` (×1,5), `maquette_placement.py:118` |

La pile mesure **147 px réf au tier 1, 155 au tier 3, 159 au tier 5** (`stack`, lu par l'arc) : le haut des pastilles
reste sous `boardTopClearance` (`g` = 56 en 1080p, A15) si la créature n'est pas plus haute que `pieds − g − stack` ; sinon
le groupe se réduit (§5.3). La Puissance d'un ennemi ne s'y affiche pas (B11).

**La pile au-dessus du héros**, en px réf depuis son `crown` : la barre 220 × 24, verte, « 52 / 70 PV », sans armure à côté
(A12), son haut à `crown.y − 40` ; la Puissance
puis l'armure au-dessus, centrées en `crown.y − 62`, à partir de `feet.x − 62` (`maquette_interfaces.py:412-413`). **En
1080p, le haut de ces deux nombres est à 538, 4 px réf sous le bas de l'ombre de l'ennemi du centre (534)** : ils ne se
touchent pas, la marge est mince — un test manuel la regarde (M7). Sous la règle d'échelle écartée en A8, ils se
chevaucheraient de 7 pixels logiques en 1440p (le haut des nombres à 705, le bas de l'ombre à 712).

### 5.7. Les statuts d'un ennemi

`statusIcons(readout)` rend ce qu'il faut montrer, sur `StatusReadout.of` (`combat_entity.dart:79-85`), sans rien
changer à cette lecture : **les altérations d'abord** (les entrées de droite), **puis les bonus** (B103) ; les trois
premières se montrent, chacune son émoji et sa valeur au repos — « 2/3 » pour une charge sous son seuil (B14), « Gelé »
pour l'ennemi gelé (B33), la Foudre chargée en jaune (B32), le ton de la lecture pour les autres ; au-delà, la pastille
« +N », N le nombre des autres.

| Élément | Mesure, px réf | Source |
|:---|:---|:---|
| Une icône | Émoji 22, sa valeur 16, cernée, en bas à droite (+13, +13) | `maquette_statuts.py:40-43` |
| « +N » | 38 × 22, rayon 11, son bord gauche à 26 de la dernière icône, son milieu 22 plus bas | `:46-48`, `:77` |
| Les statuts cachés | Un panneau de `46·m + 16` × 46, son haut 36 sous la ligne, les m icônes centrées dessus ; il couvre un moment le haut de la créature | `:80-83` |

Au survol de l'ennemi (souris), les statuts cachés s'ouvrent (A20) ; au doigt, le toucher ouvre la fiche, qui les montre
tous (B103, B13). Rien ne se déroule plus (B39 caduque).

### 5.8. Le ciblage

`EnemyCard._refreshBorderVisuals` (`enemy_card.dart:398-407`) garde son ordre et change de trait : fiche ouverte ou
ennemi choisi → **contour ambre de 2 pixels d'art et son halo** ; cible possible → **contour cyan de 2 pixels**, sans
halo, ni lueur pulsante (B107 ; aujourd'hui, la surbrillance pulse, `target_outline.dart:52-63`) ; au repos, rien. Le
flash d'un coup sur l'armure : un éclat cyan, rendu par la réaction (`combat_entity.dart:156-179`). Le héros : cible
possible d'une carte sur soi → contour cyan ; fiche ouverte → ambre et halo ; au repos, rien — il perd son liseré blanc.

### 5.9. L'appui, le survol, le lâcher

La zone d'A5 sert les trois chemins d'aujourd'hui, dans l'ordre de dessin d'A6 : le survol (`heros_draft_game.dart:292-323`),
l'appui (`containsLocalPoint`, `combat_entity.dart:113-116`, et `_livingEnemyAt`, `heros_draft_game.dart:410-413`), le
lâcher d'une carte (`card_interaction_handler.dart:163-166`). Le survol ne fait plus passer l'entité au-dessus de ses
voisines (A6) : il ouvre ses statuts cachés (A20) et, sur ses pastilles, l'infobulle (A10). Les trois chemins désignent
le même ennemi : le dessiné par-dessus, sauf dans le tiroir ouvert, qui appartient à son ennemi (A27). Le héros entre dans
l'appui (sa fiche, §5.10) ; son survol ne fait rien.

**Les pastilles au doigt** (A10, B10) : l'appui long sur elles ouvre l'infobulle et n'ouvre pas la fiche ; un toucher bref
y vaut un toucher sur l'ennemi. Sur la zone des pastilles, quand aucune carte ni signature n'attend de cible, la fiche
s'ouvre donc au relâché s'il n'y a pas eu d'appui long (`TapCallbacks.onLongTapDown`, `onTapUp`) ; le pointeur est retenu
dès l'appui, pour que le `Listener` de `GameScreen` (`game_screen.dart:589-595`) ne ferme pas la fiche de cet ennemi.
**Quand une carte est focalisée ou une signature armée**, la zone des pastilles agit à l'appui, comme le reste de la zone :
la carte se joue, la signature reçoit sa cible (`heros_draft_game.dart:611-637`). Ailleurs, l'appui ouvre la fiche comme
aujourd'hui (`enemy_card.dart:490-492`).

### 5.10. Les deux fiches

**Les conditions** ne changent pas : au tour du joueur (B35), quand aucune carte ni signature n'attend de cible (B13,
`heros_draft_game.dart:604-641`) ; un toucher ailleurs ferme (le `Listener`, A12 de la vague 1) ; la fin du tour, la mort
de l'ennemi, la fin du combat ferment (`closeInspectionIfStale`, `:695-702`). **Le héros** s'ouvre par le même chemin,
`_handlePlayerTargeting` (`:604-641`), aux mêmes conditions (B113) : la run vivante et le tour du joueur (`:605-609`) ;
une carte focalisée garde le toucher — sur soi, elle se joue (`hero_card.dart:106-125`), toute autre ne fait rien, comme
une carte qui ne vise pas d'ennemi sur un ennemi (`:611-627`) ; aucune signature armée (`:633-637`). Il ferme comme
l'ennemi, sauf la mort, qui n'est pas la sienne : `closeInspectionIfStale` ferme la fiche du héros sur la fin du combat, une
phase autre que celle du joueur ou la run morte — non sur son absence de `state.enemies` (`:700`), qui la fermerait au
premier état appliqué.

**L'agrandissement** (B106, B113) : l'échelle de l'entité ouverte, rapportée au sprite ×1, vaut
`inspectionFactor(height, feetY, k) = min(2·k, (feetY − g − 8) / height)`, en px réf — le double de la taille affichée,
ramené à la hauteur libre sous les icônes du haut, `g` la garde d'A15 (56 en 1080p, et non le 66 de la maquette,
`maquette_fiche.py:21`), avec la marge de 8 de la maquette (`maquette_fiche.py:74-75`). L'entité s'affiche donc à
`s·inspectionFactor` (§5.5). En 1080p,
au centre (pieds en 530) : Slime ×2, Gobelin ×1,78, Squelette ×1,73, Orc ×1,61 ; aux places à ±32° (pieds en 575,6) :
Slime ×2, Gobelin ×1,95, Squelette ×1,89, Orc ×1,76 ; aux bords, ×2 pour les quatre ; le héros, ×2 (660 px réf).
L'entité grandit sur place, ancrée à ses pieds (A4), en `inspectionSeconds` (0,15 s) ; plus de descente, plus de décalage :
`inspectionShift` part (B89 amendée) — un ennemi agrandi au bord peut sortir de l'écran, il reste ancré.

**Pendant la fiche** : le voile (`InspectionVeil`, 55 %) ; l'entité au-dessus de lui (190), son contour ambre et son halo ;
**ses ornements masqués** — sa barre, sa marque, ses pastilles, ses statuts « passent dans le panneau » (B106) —, et
rendus à la fin du retour, quand l'entité reprend sa taille de repos (`inspectionSeconds`, compté par
`enemy_card.dart:433-442`), non à la fermeture : pendant les 0,15 s du retour, l'échelle de compensation des ornements
(§5.5) serait fausse. Le rappel `EntityInspection` porte le rectangle de la silhouette agrandie, que `SheetPlacement.topLeftFor`
(`enemy_sheet_view.dart:107-135`) lit pour poser le panneau du côté où il y a la place, et la part du voile d'armure ; il
se réémet quand ce rectangle change (`heros_draft_game.dart:586-595`).

### 5.11. La main

`hand_geometry.dart` gagne deux poses, pures, `raisedHandPoses` et `restingHandPoses`. **Remontée** : l'éventail
d'aujourd'hui — son rayon de 1,5·H et ses écarts d'angle (`handAngleStep`) —, mais **plus bas**, le cercle centré en
`(W/2, H + 1,5·H − 0,1185·H)` : la carte du milieu passe de 0,77·H aujourd'hui (`layout_system.dart:29-32`) à 0,8815·H.
**Au repos** : le même éventail réduit de moitié autour du milieu du bas de l'écran — rayon 0,75·H, cercle centré en
`(W/2 ; 1,75·H)`, la carte du milieu centrée sur le bord bas, cartes à l'échelle `scaleFactor × 0,88 × 0,5`. **Ce qui
change d'aujourd'hui**, outre le centre : la carte survolée de la main remontée ne grossit plus sur place, inclinée
(`layout_system.dart:55-59`, `card_animation_system.dart:40-48`) ; elle sort ×1,2, 60·u px plus haut, droite (A14) ; et
la largeur de l'éventail est bornée par l'orbe et le sceau, `2 × 409·u` (§7.2), au lieu de `handSideReserve`. La
focalisation (60 px plus haut, ×1,25, `layout_system.dart:52-54`) et le glisser restent ceux d'aujourd'hui, sur la main
remontée.

**L'arbitre du survol**, `pickHoveredCard` (`hand_geometry.dart:72-96`), lit les cartes là où elles se dessinent : au repos,
les poses au repos ; remontée, les poses remontées, et **son hystérésis lit la pose survolée** — décalée de 60·u, ×1,2,
d'angle nul — et non la pose de base agrandie (`:88-95`), qui laisserait le haut visible de la carte survolée hors du
survol.

**Ce qui la remonte** : à la souris, le pointeur sur une carte de la main au repos (B109) ; au doigt, le toucher d'une de
ses cartes (B117). **Ce qui la redescend** — P2 (provisoire) : à la souris, le pointeur sorti de **la zone qui la
retient**, sans carte focalisée ni glissée ; cette zone est l'union des cartes de la main remontée telles qu'elles se
dessinent — la carte survolée dans sa pose survolée, 60·u plus haut et ×1,2 (en 1080p, son haut à 752,3, quand celui de
sa pose remontée est à 835,6) — et des poses au repos de toutes ses cartes. **La main n'oscille pas** parce que la zone qui
la remonte, les poses au repos, est incluse dans celle qui la retient : un pointeur qui vient de la remonter la retient, et
un pointeur sorti de la zone qui la retient ne la remonte pas. Hors de la largeur de l'éventail au repos, la bande entre le
bas de la main remontée et le bord de l'écran n'appartient ni à l'une ni à l'autre : le pointeur y range la main, qui y
reste rangée. Au doigt, un appui hors d'une carte de la main. Le premier toucher d'une carte au repos ne la focalise pas. La main est au repos pendant
le tour ennemi et sous une fiche ouverte. Le lâcher sous **0,7915·H** ramène la carte en main (A14).

### 5.12. Les effets rebranchés

| Site | Aujourd'hui | Demain |
|:---|:---|:---|
| `combat_entity.dart:239` | Particules en `position` | `bodyCenter` |
| `:352`, `:497` ; `enemy_card.dart:453`, `:482` ; `combat_visual_system.dart:73-74` ; `hero_card.dart:263` | Texte ou icône au haut du gabarit | Au-dessus de `crown`, au haut de la pile |
| `:487` | « −armure » sous le centre | `bodyCenter` |
| `:518-525` | « −PV » : sous le centre (ennemi), au-dessus (héros) | `bodyCenter` |
| `:369-375`, `:385-392` | Halo et gangue sur la fenêtre | `SilhouetteFx` (A17) |
| `combat_visual_system.dart:52-54` ; `hero_card.dart:211-216` | `FireBurst` en `position`, rayon sur la largeur du gabarit ou de la carte | `bodyCenter`, rayon 1,5 × largeur de `silhouetteRect` |
| `combat_visual_system.dart:60-62` | `Fireball` d'une `position` à l'autre | De `bodyCenter` à `bodyCenter` |
| `card_animator.dart:220`, `:271` | La carte jouée vise `position` | `bodyCenter` |
| `card_animator.dart:305-306`, `:314-315` | `SlashEffect` en `position`, taille du gabarit × 1,5 | `bodyCenter`, `silhouetteRect` × 1,5 |
| `card_animator.dart:399`, `:433` | Particules de soin du héros en `hero.position + (±40, 40)`, montant de 120 à 180 px logiques en dur | Autour de `bodyCenter`, leurs écarts à `s` |
| `card_animator.dart:556`, `:562` | Dôme d'armure du héros en `hero.position`, rayon 70 px logiques en dur | `bodyCenter`, rayon la moitié de la hauteur de `silhouetteRect` |
| `card_animator.dart:270-272` | Carte de zone sans cible : vise (W/2, 0,25·H) | La moyenne des `bodyCenter` des ennemis vivants (A32) |
| `card_animator.dart:219`, `:269`, `:340` | Points de lancer en (W/2, 0,45·H) | Le px réf (960, 570), porté à l'écran comme l'arc (A32) |

---

## 6. Le rendu Flame

### 6.1. L'entité composée

`EnemyCard` et `HeroCard` gardent leur nom et leur logique d'état (pastilles en attente, réactions, gel, fiche). Leur
taille devient celle du canevas du sprite, leur ancre `feet` (A4), leur échelle `s·k` ou `s` (§5.5). Leurs enfants :
`SilhouetteFx`, qui est la créature (`sprite`, entière, sans recadrage) et dessine ses modes dessous et dessus, et
l'ombre entre les deux (le PNG de `shadowPath` ou `combatShadow`, A25) ; les ornements. Les métriques viennent du cache du
jeu (A2), lu à la création. `EnemyCard` ne reçoit plus de cadre : `StateSyncSystem` lui donne la marque de son tier, et lève
comme aujourd'hui pour un tier sans marque (`state_sync_system.dart:169-176`, A31).

### 6.2. Les ornements

**Ennemi** — `EnemyCrest`, un composant, enfant de l'ennemi : `CombatHealthBar` (A12) et la marque (§5.6 ; `markFor` ne
rend jamais `null` ici, A31), les pastilles
(A10), la ligne des statuts (§5.7) ; `StatusDrawer` (A20), au niveau du jeu, posé sous la ligne de l'ennemi survolé. La
barre ne reçoit aucun appui : la zone le prend (ADR-123, point 8).

**Héros** — `CombatHealthBar` et ses deux nombres (§5.6) ; ses **languettes** (`StatusTabs`, B108), au repos seulement —
elles ne se déroulent plus (les diapositives 72 à 74, qui font foi, écartent les languettes déroulées pour la fiche) —,
**redessinées** à la taille de la maquette, 36 × 46 px réf, lue dans `ornament_layout` et non plus dans les constantes
`statusTab*` qui partent (§4.5), l'émoji en haut, la valeur dessous : les bonus contre le flanc gauche
(`silhouetteRect.left − 44`), les altérations contre le droit (`silhouetteRect.right + 8`), à partir de `crown.y + 70`, au
pas de 52 (`maquette_interfaces.py:195-205`) ; au-delà de trois, « +N » (P1, provisoire). Leur contenu reste celui de `StatusReadout`,
💎 et 💖 compris (B41).

### 6.3. Le peintre de silhouette

`SilhouetteFx` (A17, A25) est la créature de son entité et ne décide rien : l'entité lui dit quels canaux allumer — quel
contour, quel halo, quel voile, quel éclat —, qui se cumulent dans l'ordre d'A26 (P10, provisoire), l'ombre entre eux et
la créature (A25). Le contour : 2 px réf (B107), par
dilatation carrée (A24), à toute échelle de l'entité, dans la fiche comme sous la réduction de l'arc ; le halo de l'ambre :
la maquette (`maquette_barre.py:107-114` : dilatation de 4, flou de 5, alpha 150), par les mêmes filtres d'image ; le halo
de la Foudre, jaune, pulsant comme aujourd'hui, la couleur et la pulsation reprises de `ChargeHalo` (A28) ; le voile de
gel, bleu glace, qui monte en `FrostShell.riseSeconds`, ses opacités d'ennemi et de héros gardées
(`frost_shell.dart:12-17`). **Le voile relâché** (`releaseFrost`, `combat_entity.dart:411-417`) tient comme la gangue
aujourd'hui : ni le dégel ni une transition ne l'éteignent, il reste posé pendant les secousses du tour perdu
(`enemy_card.dart:464-486`) jusqu'à son `shatter()` ou à son fondu ; les éclats de `FrostShell` (`frost_shell.dart:36-52`)
naissent alors dans `silhouetteRect`, non plus dans la fenêtre. Les filtres d'image se vérifient sur Windows et sur le web
(CanvasKit) aux tests manuels (M24).

### 6.4. Les pastilles d'intention

`IntentBadge`, dans `EnemyCrest`, dessine `IntentPips.of(intent, skipped:, l10n:)` (A16) : par pastille, le fond sombre,
le liseré de sa couleur, son icône Material, sa valeur ; barrée et grisée pour un ennemi gelé (B10) ; la pastille d'attente
sans intention. Au survol, la pastille sous la souris prend le liseré de l'infobulle, comme aujourd'hui
(`enemy_intents_panel.dart:240-…`). L'infobulle : A10, §7.4.

### 6.5. Les médaillons

`SignatureMedallion`, au niveau du jeu, un par signature, en px réf : un disque de rayon 40, bordé de 3 ; l'icône au
centre (P3, provisoire) ; le coût dans un rond de 13 en haut à gauche ; le nom 14 px réf dessous (`maquette_interfaces.py:222-237`) ; aux
places `(silhouetteRect.left − 110, feet.y − 120)` et `(silhouetteRect.right + 110, feet.y − 120)` du héros
(`:415-416`), la première signature à gauche — sur sa silhouette **au repos**, que sa fiche n'agrandit pas : les
médaillons ne sautent pas quand elle s'ouvre. L'état (`signatureTileStateOf`, lu sur ce que Flame tient et sur les deux
setters d'A29), l'icône et le rendu : P3 (provisoire). Un toucher appelle `onSignatureTap`, et `GameScreen` joue ou arme la
signature comme aujourd'hui ; sans mana, le médaillon tremble et le son de mana insuffisant joue. La main remontée le
couvre (A11).

---

## 7. L'interface Flutter

### 7.1. Ce qui part

`CombatSidePanels` (les piles d'aujourd'hui, le panneau des effets du héros, le panneau des intentions —
`game_screen.dart:640-648`), `CombatBottomHud` (le mana et la barre du héros, `:627-637`, et `hudHeight`, `hudWidth`,
`:562-564`), `TurnControlPanel` (`:653-677`) et la bande de `SignatureBar` (`:683-708`). Le panneau des effets du héros
disparaît (B38, B113) ; son détail est la fiche.

### 7.2. La place de chaque élément, en 1080p

Mesures des diapositives 53 et 54 (`maquette_interfaces.py:398-427`), en px réf, × `u` sur les autres écrans (A15) :

| Élément | Place | Ancre | Appui |
|:---|:---|:---|:---|
| L'acte et le niveau | Texte de 20, ambre, à (20, 22), milieu gauche (`actLevel`) | Coin haut gauche | `IgnorePointer` |
| Pause, deck, son | Icônes de 26, sans fond, centrées à `x = W − 48 − 56·k`, `y = 28`, k = 0, 1, 2 (`:138-146`) ; elles finissent au-dessus de `boardTopClearance` | Coin haut droit | `IconButton`, sa cible de 48, comme aujourd'hui (`combat_top_bar.dart:39-71`) |
| L'orbe du mana | Disque de rayon 70 centré à `(W/2 − 495, H − 80)` ; « 2/3 » en 34 gras ; les cristaux (`ManaIndicator`) de 18 dessous (`:258-264`) ; la légende de la réserve sous l'orbe (P4, provisoire) | Centre bas | `IgnorePointer` |
| Le sceau de fin de tour | Le symétrique de l'orbe : centré à `(W/2 + 495, H − 80)`, rayon 60, « Fin de Tour » sur deux lignes (`endTurn`) (`:249-255`, `:421`) ; inactif et confirmation : P9 (provisoire) | Centre bas | Le disque seul, de rayon 60·u |
| Le compteur de tours | À `(W/2 + 495, H − 165)`, 16 (`turnCount`) | Centre bas | `IgnorePointer` |
| Les avertissements de mana | Au-dessus du compteur, centrés sur le sceau (P4, provisoire) | Centre bas | `IgnorePointer` |
| La pioche, la défausse | Paquets de 39 × 54 centrés à `(70, H − 70)` et `(W − 70, H − 70)`, le compte dessus, le libellé dessous, « Pioche » et « Défausse » (`:271-280`, `:418-419`) | Coins bas | `IgnorePointer` |

**L'appui** : un `Container` décoré du HUD prend le pointeur à Flame, qu'il couvre (`game_screen.dart:596-605`, le HUD
posé après le `GameWidget`). Chaque élément ne prend donc que l'appui de ce qu'il fait : les trois icônes et le disque du
sceau ; tout le reste est sous `IgnorePointer`, comme les bulles et les infobulles, qui n'ont aucun enfant d'appui (§7.4).

**Le sceau inactif et sa confirmation** — P9 (provisoire), ce que le jeu fait aujourd'hui : pendant le tour ennemi ou
l'animation d'une carte (`isPlayerActionable` faux, `game_screen.dart:568-570`), le sceau est estompé et désaturé, comme le
bouton désactivé (`turn_control_panel.dart:141`), et ne prend aucun appui ; avec du mana restant, le premier clic montre
l'avertissement de mana restant, ou de réserve sous *Canalisation*, au-dessus du compteur, sans changer le sceau ; le
second confirme ; une carte ou une signature payée retire l'avertissement (`game_screen.dart:428-436`, `:654-672`).

L'orbe et le sceau bornent la main : `hud_layout.dart` rend `handHalfWidth = 495 − 70 − 16 = 409` px réf, que la main lit
(§5.11) et qui remplace `handSideReserve`.

### 7.3. Ce que l'interface couvre encore de l'arc

En 1080p, **aucun élément permanent** ne couvre la bande des ennemis (x de 190 à 1730, des icônes du haut aux ombres des
pieds, y ≤ 704 sur l'arc, 834 au plus côte à côte, §5.3) : les icônes du haut finissent au-dessus de 56, l'orbe et le
sceau commencent à y = 930. Ne passent dessus que les éléments passagers : les infobulles, le détail d'une signature, les deux panneaux de fiche, la bannière de phase,
l'écran de mort, le tiroir de debug. Sur un écran plus étroit, la bande se borne à l'écran (§5.3) et rien ne change en
hauteur.

### 7.4. Les infobulles et le détail

**L'infobulle d'une intention** : `IntentTooltip`, le `Tooltip` d'aujourd'hui sorti de `_IntentPipRow`
(`enemy_intents_panel.dart:259-…`) — le libellé dans la couleur de la première pastille, barré pour un ennemi gelé, puis sa
phrase, largeur 280 au plus —, posé au-dessus du rectangle annoncé (A10) **s'il y tient sous les icônes du haut, sinon
dessous** : au centre de l'arc, le haut des pastilles est entre y = 56 et 85 (85 pour l'Orc), sans place au-dessus ; retiré quand le pointeur
quitte les pastilles, au relâché de l'appui long, et quand une fiche s'ouvre. **Le détail d'une signature** :
`SignatureDetail`, la tuile déployée d'aujourd'hui (l'en-tête, la liste des effets, les puces d'évolution, la recharge),
posée à côté du médaillon, vers l'extérieur (P3, provisoire).

**L'infobulle d'une carte** (`CombatTooltipOverlay`, `game_screen.dart:716-721`) garde son contenu. **Son appui** :
`IgnorePointer` toujours, et non plus seulement invisible (`combat_tooltip_overlay.dart:28-29`) — visible, elle prendrait
au doigt le toucher du héros qu'une carte sur soi attend. **Sa place** — P8 (provisoire) : aujourd'hui centrée, son bas à
270 du bas (`:20-29`), elle couvre en 1080p x 810–1110, y 680–810, le torse du héros et le haut de la carte focalisée ;
elle se pose **à côté du héros, du côté opposé à la carte focalisée** — à gauche pour la carte du milieu —, son bord
intérieur à 16·u au-delà du médaillon de ce côté, son haut à `H − 360·u`, 300·u de large au plus. Le rappel
`onShowTooltip` porte ce côté et le bord du médaillon, que Flame connaît.

Toutes les infobulles, les bulles et le détail d'une signature sont sous `IgnorePointer` : aucun n'a d'enfant d'appui.

### 7.5. Les panneaux des fiches

**L'ennemi** — `EnemySheetPanel` garde son contenu (B106 : « Le contenu de la fiche ne change pas » ; B34, B36) ; la ligne
des PV (`sheetHp`) devient **la barre** de l'ennemi, ses PV dedans, son voile d'armure de la part que le rappel porte
(B106, `maquette_fiche.py:40`). **Le héros** — `HeroSheetPanel`, sur le même modèle, 380 de large (`maquette_detail_heros.py:76`),
lit l'état de la run et du combat : le nom de la classe et le niveau du héros (P5, provisoire) ; sa barre ; l'armure et la Puissance ;
**ses altérations puis ses bonus**, chacun le nom, la valeur, la durée (B113, `SheetEntry`) ; **ses signatures**, chacune
« nom · coût Mana » et « prête » ou « dans N tours », comme la diapositive 73 (`maquette_detail_heros.py:96`). Une section vide ne s'affiche pas (B34).
`HeroSheetView.of` est pure, sur le modèle d'`EnemySheetView.of` (`enemy_sheet_view.dart:57-89`). Les deux panneaux
absorbent leurs appuis, se posent hors de la `SafeArea` (`game_screen.dart:736-742`) et restent nets (B36).

### 7.6. Les textes joueur

Les textes d'interface passent par les ARB (`lib/l10n/app_fr.arb`, `app_en.arb`), en français et en anglais ; aucun texte de
donnée JSON ne change.

| Clé | Français | Anglais | Statut |
|:---|:---|:---|:---|
| `drawPileLabel` *(neuve)* | « Pioche » | « Draw » | Le libellé sous la pioche (`maquette_interfaces.py:418`) |
| `discardPileLabel` *(neuve)* | « Défausse » | « Discard » | Le libellé sous la défausse (`:419`) |
| `heroHpBar` *(neuve)* | « {current} / {max} PV » | « {current} / {max} HP » | Le texte de la barre du héros, sur le plateau et dans sa fiche (A12, `maquette_interfaces.py:167`) |
| `signatureReady` *(neuve)* | « prête » | « ready » | L'état d'une signature dans la fiche du héros (`maquette_detail_heros.py:96`, diapositive 73) |
| `signatureRechargeIn` *(neuve)* | « dans {count, plural, =1{1 tour} other{{count} tours}} » | « in {count, plural, =1{1 turn} other{{count} turns}} » | La recharge d'une signature dans la fiche du héros (diapositive 73) |
| `drawPile`, `discardPile` | « Pioche: {count} », « Défausse: {count} » | — | **Retirées** : leur seul lecteur, `combat_side_panels.dart:85`, `:105`, part |
| `sheetHp` | « PV {current}/{max} » | — | **Retirée** : la barre la remplace dans la fiche (`enemy_sheet_view.dart:71`) ; la barre écrit « PV/PV max » comme sur le plateau |
| `enemyIntentsTitle`, les dix-sept de `StatusEffectsPanel`, `tabTurns`, `tabChargeBonus`, `tabChargeWeakenNext`, `tabChargeWeakenNow` | — | — | **Retirées** avec leur seul lecteur (§4.5) |

Restent lues telles quelles : `actLevel`, `endTurn` (sur deux lignes dans le sceau), `turnCount`, `levelLabel` (P5,
provisoire), `signatures`, `signatureTurnsLeft` (la tuile déployée), `signatureChooseTarget`, `sheetArmor`, `sheetMight`,
les clés des intentions et de la fiche. Les textes du tutoriel vivent dans `tutorial_data.dart`, bilingues (§8, P6,
provisoire). Toute clé que le lot laisse sans lecteur part (ADR-121, point 7) ; le contrôle final le vérifie (§14).

---

## 8. Le tutoriel

Le tutoriel décrit un écran qui disparaît : **cinq étapes** de `tutorial_data.dart` le racontent, **trois illustrations et le
schéma des languettes**, quatre visuels, le dessinent. Textes et visuels sont P6 (provisoire) ; chaque passage est donné en français, puis en anglais, et
remplace celui qu'il cite, le reste de l'étape inchangé.

- **Le deck de départ** (l'étape `starterDeck`, la barre de signatures « à gauche de l'écran », `:39-42`, `:47-51`) :
  *« Votre classe apporte en plus ses deux **signatures**, qui ne sont pas des cartes : jamais piochées, elles ne fusionnent
  pas. En combat, elles vous attendent en médaillons de part et d'autre de votre Héros, dès le premier tour ; jouer une
  signature coûte du Mana, puis elle se recharge quelques tours avant de revenir. »* — *"Your class also brings its two
  **signatures**, which are not cards: never drawn, they never merge. In combat they wait as medallions on either side of
  your Hero, from the first turn; playing a signature costs Mana, then it recharges for a few turns before it comes
  back."*
- **La vue d'ensemble du combat** (l'étape `combatOverview`, `:116-134`, tout le corps, dont la ligne `:131` nomme le
  panneau des intentions) : *« Les ennemis se tiennent en arc au-dessus de votre Héros, sur le décor. Chacun porte au-dessus
  de sa tête son intention, la marque de son tier, sa barre de PV et ses statuts. En bas : votre main, qui se range et
  remonte quand vous la survolez ou touchez une carte ; à gauche l'orbe du Mana, à droite le sceau de Fin de Tour et le
  numéro du tour ; vos signatures de part et d'autre du Héros ; la Pioche et la Défausse dans les coins ; en haut à droite,
  le Deck, la Pause et le son. »* — *"The enemies stand in an arc above your Hero, on the backdrop. Above its head, each
  carries its intent, the mark of its tier, its HP bar and its statuses. At the bottom: your hand, tucked away, which rises
  when you hover it or touch a card; on the left the Mana orb, on the right the End Turn seal and the turn number; your
  signatures on either side of your Hero; the Draw and Discard piles in the corners; top right, the Deck, Pause and
  sound."* **Illustration 1** (`tutorial_combat_overview_widget.dart`, les panneaux de gauche et de droite, `:211-…`,
  `:265-…`, et la carte d'ennemi dessinée) : un schéma de la scène — l'arc, le héros, la main, l'orbe, le sceau.
- **Les cartes et le Mana** (l'étape `cards`, la carte qui « se relève » et que le survol « ne fait qu'agrandir »,
  `:143-144`, `:155-157`) : *« • **Description complète** : votre main se range au bas de l'écran ; survolez-la ou touchez
  une carte, elle remonte. **Appuyez** alors sur la carte : elle se relève, son panneau de description s'ouvre à côté de
  votre Héros et les cibles valides s'illuminent. Le survol ne fait que la sortir de la main. »* — *"• **Full
  description**: your hand rests at the bottom of the screen; hover it or touch a card and it rises. Then **tap** the card:
  it rises, its description panel opens beside your Hero, and every valid target lights up. Hovering only lifts it out of
  the hand."*
- **Jouer des cartes et finir le tour** (l'étape `playCard`, « votre carte Héros au centre », `:170`, `:178`) : *« un
  ennemi pour les attaques, votre Héros pour les cartes qui vous visent »* — *"an enemy for attacks, your Hero for cards
  that affect you"*. **Illustration 2** (le mini-combat, `tutorial_play_card_widget.dart:324-…`, qui dessine le héros en
  carte libellée « HÉROS ») : le héros en silhouette, sur le sol de la scène ; son message, *« Glissez la carte sur votre
  Héros, ou touchez-le ! »* — *"Drag the card onto your Hero, or tap your Hero!"* —, au lieu de « la carte Héros au
  centre » (`:341-342`).
- **Les intentions ennemies** (l'étape `enemies`, `:249-283`) : le panneau en bas à droite (`:253-255`, `:267-269`)
  devient *« Les ennemis annoncent leur action avant que vous ne jouiez : leur intention s'affiche au-dessus de leur barre
  de PV. »* — *"Enemies announce what they will do before you play: their intent shows above their HP bar."* ; le sablier
  du panneau (`:259-260`, `:274-275`) devient *« Tant qu'un ennemi n'a pas encore d'intention, une pastille au sablier,
  **En attente...**, s'affiche à sa place. »* — *"Until an enemy has an intent, an hourglass pip, **Waiting...**, shows in
  its place."* ; la dernière phrase (`:263-265`, `:279-281`), languettes comprises, devient **la phrase unique de B37** :
  *« **Touchez un ennemi**, ou votre Héros, pour ouvrir sa fiche : il s'agrandit sur place, et la fiche donne ses PV, son
  Armure, sa Puissance, ses bonus, ses altérations et, pour un ennemi, son intention. »* — *"**Tap an enemy**, or your
  Hero, to open its sheet: it grows where it stands, and the sheet gives its HP, Armor, Might, buffs, debuffs and, for an
  enemy, its intent."* **Illustration 3** (`tutorial_enemy_intents_widget.dart:139`) : les pastilles au-dessus d'un ennemi
  schématique au lieu du panneau ; sa légende garde `IntentKind` et `IntentPips` (`:78`).
- **Les éléments** (`tutorial_elements_widget.dart:472`) montre les effets du héros par `StatusEffectsPanel` : il montre
  ses languettes à la place. `StatusTabs` étant un composant Flame (`status_tabs.dart:16`), le tutoriel, écrit en Flutter,
  les dessine en un **schéma des languettes**, le quatrième visuel, aux mesures de la maquette (36 × 46 px réf, §6.2), sur
  `StatusReadout.of` ; le widget part.

---

## 9. L'éditeur de contenu

`EntityCategory.heroClass` gagne deux images obligatoires, `'combatSprite': AssetSlot.image('combat.png')` et
`'combatShadow': AssetSlot.image('combat_shadow.png')` ; `EntityCategory.enemy`, `'shadowPath':
AssetSlot.image('sprite_shadow.png')` (`entity_descriptor.dart:626`, `:678`). Une entité créée reçoit l'image de
remplacement (`entity_writer.dart:13`) : un carré magenta qui se dessine, dont l'ombre magenta se voit aussi. Une classe
d'id `combat` ou `combat_shadow` aurait vu son illustration, `{id}.png`, tomber sur le même fichier qu'un emplacement de
combat, et l'éditeur n'y déposer qu'un remplacement (`entity_writer.dart:220-230`) : `HeroData.fromJson` la refuse, et
l'éditeur la refuse par `construct` (A30). Le gabarit d'un ennemi n'a pas de point d'ancrage (B102). Les marques ne sont pas
une catégorie de l'éditeur.

---

## 10. La sauvegarde

**Rien de neuf n'est sauvegardé, aucun `schemaVersion` ne change.** L'échelle, l'arc, la profondeur et la main se
recalculent ; la fiche et la main remontée sont des états d'affichage. `EnemyInstance.toJson` écrit un instantané de la
donnée (`enemy_instance.dart:100-118`), que `CombatState.fromJson` relit (`combat_state.dart:118`) et que `SaveService` ne
sauvegarde pas (jamais en combat) : il gagne `shadowPath`, pour que l'aller-retour tienne. Avant la `1.0.0`, une
sauvegarde ne se transfère pas d'une version à l'autre.

---

## 11. L'export

`python export_jeu.py <source.aseprite> <cible.png> [--calques <noms>] [--rogner] [--taille LxH]` (A21) ; aucune couleur
convertie.

| Source (`art_src/`) | Calques | Cible (`assets/data/`) | Taille |
|:---|:---|:---|:---|
| `sprites/slimes/tier_1/slime.aseprite` | Créature ; Ombre | `enemies/slime/sprite.png` ; `sprite_shadow.png` | 162 × 152 |
| `sprites/gobelin/tier_1/gobelin.aseprite` | idem | `enemies/gobelin/…` | 198 × 278 |
| `sprites/squelette/tier_2/squelette.aseprite` | idem | `enemies/squelette/…` | 166 × 286 |
| `sprites/orc/tier_3/orc.aseprite` | idem | `enemies/orc/…` | 280 × 306 |
| `sprites/heros/paladin/paladin.aseprite` | Créature ; Ombre | `classes/paladin/combat.png` ; `combat_shadow.png` | 238 × 346 |
| `sprites/heros/mage/mage.aseprite` | idem | `classes/mage/…` | 229 × 346 |
| `sprites/heros/berserker/berserker.aseprite` | idem | `classes/berserker/…` | 233 × 346 |
| `cadres/tier_<n>.aseprite` | Écusson, Gemmes, `--rogner` | `tier_marks/tier_<n>.png` | §4.2 |
| `decors/forest/arene/forest_arene_pins_detail.aseprite` | Décor | `locations/forest/combat.png` | 640 × 360 |

Les sprites sont exportés tels que le propriétaire les a validés : l'Orc garde ses yeux brun-orange tant que la retouche
à la main n'est pas faite ; la même commande réexporte. `dart run tool/sync_assets.dart` **ajoute**
`assets/data/tier_marks/` et **retire** `assets/data/frames/` ; les dossiers des classes, des ennemis et du lieu sont déjà
déclarés (`pubspec.yaml:47-61`). Après quoi `dart run tool/sync_assets.dart --check` passe.

---

## 12. Tests

**Sous [ADR-113](../../../.obsidian_vault/_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)** : les calculs,
les données, les contrôleurs ; **aucun test d'écran neuf**, tout ce qui se voit va au fichier de tests manuels. Base : 2124.

| Sujet | Fichier | Ce qu'il verrouille |
|:---|:---|:---|
| **Les métriques** | `sprite_metrics_test.dart` *(nouveau)* | Sur des octets construits : la boîte, `ground = H − 12` même quand une arme descend plus bas, `feetX`, `top`, `left`, `right`, `height` ; une image vide ; une hampe d'un pixel touchable à 4 pixels de distance et pas à 5 ; un point dans le vide entre deux ailes hors du masque ; la dilatation carrée, sur une hampe, une diagonale et une pointe, sans trou |
| **La zone** | `entity_hover_test.dart` | `EntityZone.contains` lit le masque posé et les rectangles ; `pickHoveredEntity` sur deux zones qui se chevauchent rend la dessinée par-dessus, comme `topmostWhere` pour l'appui et le lâcher ; la courante gardée dans le seul rectangle de son tiroir ouvert, et non plus dans toute sa zone (A27) ; `inDrawOrder`, `topmostWhere` inchangés ; les tests de la fenêtre, du gabarit et des languettes partent |
| **L'arc** | `arc_layout_test.dart` *(nouveau)* | 1 entité au centre (960, 530) ; 3 aux trois places du milieu ; 5 Slimes à 32° (pieds à x 277, 557, 960, 1363, 1643, y 530, 575,6, 698,5) ; 6 à 25,6° ; le resserrement degré par degré quand un bord déborde (un Gobelin au bord : 31° ; un Orc : 28°), jamais sous 12° ; le côte à côte à 24, groupe centré, pieds sur l'ellipse (cinq Orcs : 368, 664, 960, 1256, 1552) ; la réduction à `(bande − 24·(n − 1)) / Σ` (six Orcs : 0,870) ; la hauteur qui réduit le groupe ; la bande bornée sur 1024 × 768 ; **une silhouette étroite (le Rat) placée par sa largeur sans règle propre ; trois entités d'une meute (rat, alpha, rat) sur l'arc** ; `depthRanks` |
| **L'échelle** | `board_unit_test.dart` *(nouveau, remplace `board_scale_test.dart`)* | Les lignes de la table de §5.1, net et lissé : **1920 × 1009 → ×1, net** ; 1920 × 985 → 0,912, lissé, parce que ×1 ne tient pas ; 1440p → 1,333, lissé ; 4K → 2, net ; le seuil de 10 % compris, à `1e-9` près ; un `t` à 10 % près de 2 en 4K arrondi à 2 |
| **La pile** | `ornament_layout_test.dart` *(nouveau)* | Les mesures de §5.6 aux cinq tiers ; `stack` = 147, 147, 155, 157, 159 ; la ligne des statuts réservée vide ; la pile du héros ; les places des languettes et des médaillons du héros sur sa silhouette |
| **Les statuts montrés** | `ornament_layout_test.dart` | Altérations avant bonus ; trois montrés ; « +N » juste ; « 2/3 » et « Gelé » relus de `StatusReadout` ; le panneau des cachés |
| **La fiche** | `inspection_fit_test.dart` *(nouveau)* | ×2 quand il tient ; le plafond (l'Orc au centre ×1,61, à ±32° ×1,76 ; le héros ×2) ; le double de la taille affichée sous la réduction de l'arc (`2·k`) ; la garde `g` = 56·u/s (en 1920 × 1009, 52,3 : l'Orc au centre ×1,62) |
| **La fiche, l'état** | `heros_draft_game_targeting_test.dart` | Les tests d'état de la vague 1 restent, sur l'entité ouverte généralisée ; ouvrir la fiche du héros, aux mêmes conditions : pas au tour ennemi, pas la run morte, pas avec une carte focalisée qui ne vise pas soi (elle ne fait rien), pas avec une signature armée ; la carte focalisée sur soi joue la carte au lieu d'ouvrir ; la fiche du héros reste ouverte après un état appliqué et ferme sur la fin du combat, la phase ennemie ou la run morte ; les tests de géométrie (palier, canevas, descente, décalage) partent |
| **La main** | `hand_geometry_test.dart` | Les poses remontée et au repos ; la carte survolée ×1,2, 60 plus haut, droite ; l'arbitre sur les poses au repos puis remontées ; le haut visible de la carte survolée (y 752 à 835 en 1080p) garde le survol et garde la main remontée ; tout point qui remonte la main la retient ; un point à côté de la main au repos d'une seule carte, dans la bande du bas, ne la remonte ni ne la retient ; la zone d'annulation à 0,7915·H ; une main de dix cartes bornée par `handHalfWidth` (409·u) |
| **Le HUD** | `hud_layout_test.dart` *(nouveau)* | L'orbe et le sceau symétriques par rapport au centre ; `handHalfWidth` = 409 ; `u` = h / 1080 de 680 à 2000 de haut ; en 1920 × 1009, `s` = 1 et `u` = 0,934 |
| **Les intentions** | `intent_pips_test.dart`, `enemy_intents_panel_texts_test.dart` | Déménagés (A16), mêmes assertions ; les tests de `intentsPanelMaxHeight` partent avec le panneau |
| **Les médaillons** | `signature_state_test.dart` *(déménagé de `test/widget/signature_bar_test.dart`)* | La priorité des états, inchangée ; le test de `signatureBandPlacement` part |
| **La fiche du héros** | `hero_sheet_view_test.dart` *(nouveau)* | Altérations puis bonus, nom, valeur, durée ; signatures prêtes ou en recharge ; section vide absente |
| **Les marques** | `tier_marks_test.dart` *(nouveau, remplace `tier_frames_test.dart`)* | Sur un bundle de test : un ennemi d'un tier sans marque fait échouer le chargement, le message nomme l'ennemi et le tier ; un nom inconnu ; un non-PNG. Sur les vraies données : cinq marques, aux tailles de §4.2 |
| **Les lieux** | `location_catalog_test.dart` | Les tests des fonds partent ; un `window_1.png` devient un nom inconnu |
| **Les sprites livrés** | `referential_integrity_test.dart` | Chaque ennemi et chaque héros : sprite et ombre de même taille, alpha 0 ou 255, la créature au-dessus de la ligne de sol sauf une arme ; la règle des 128 × 192 et de l'ancienne peinture part |
| **La donnée** | `hero_data_identity_test.dart`, chargeur | `combatSprite` et `combatShadow` lus, obligatoires ; une classe à deux chemins d'image égaux refusée (A30) ; `shadowPath` ; l'aller-retour d'`EnemyInstance` |
| **Les chemins** | `real_bundle_load_test.dart`, `entity_id_convention_test.dart`, `flame_image_prefix_test.dart` | Le manifeste déclare les sprites, les ombres, les marques, le décor, plus `frames/` ni `window_<n>` (`:88-99`) ; `tier_frames.json` quitte `_configDocuments` (`:18-24`) ; le compte du cache (`:69`, 16) devient 20 — 7 sprites, 7 ombres, 5 marques, le décor |
| **L'appui** | `combat_tap_forwarding_test.dart` | Réécrit : la zone par le masque ; la barre et la pile n'ont pas d'appui propre |

Partent avec leur code : `creature_fit_test.dart` (3), `window_background_test.dart` (3), `enemy_row_test.dart` (21),
`board_scale_test.dart` (21), `tier_frames_test.dart` (9), `target_outline_test.dart` (2) ; une vingtaine d'autres se
réécrivent. Le plan tient le compte exact.

### 12.1. Ce qui s'atteint en jeu, et comment

Sans changer le menu de debug ([`_patterns/18-00`](../../../.obsidian_vault/_patterns/18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md)) :

| Élément | Comment l'atteindre |
|:---|:---|
| Les marques des tiers 1, 2, 3 | Acte 1 (Slime, Gobelin) ; onglet Run, acte 6 (Squelette), acte 11 (Orc) |
| **Les marques des tiers 4 et 5** | **Pas en jeu** (`encounter_system.dart:25`, `maxTierAuthored` = 3) : le test des marques |
| Un à cinq ennemis | Onglet Run, acte 5 ou plus |
| Le resserrement | Cinq ennemis, un Gobelin ou un Orc à un bord (actes 5 et 11) |
| Le côte à côte | Deux Orcs voisins, acte 11 ou plus, cinq ennemis |
| **Six ennemis, la réduction** | **Pas en jeu** (`combat_controller.dart:149` ; plus de 1540 px réf de silhouettes) : le test de l'arc |
| Les statuts, « +N », « 2/3 », « Gelé » | Onglet Combat, section Charges ; la Puissance de l'Orc (acte 11) ; quatre statuts ou plus sur un ennemi |
| Le voile d'armure d'un ennemi | **Pas en jeu** (ADR-121, dormant) |
| La fiche du héros, ses signatures en recharge | Toucher le héros ; jouer une signature puis toucher le héros |
| Le gel du héros, la Foudre chargée | Onglet Combat, section Charges |

### 12.2. Les tests manuels

Le fichier de tests manuels de la vague (`bestiaire-vague-3bis`) les reprend :

| # | Ce que fait le propriétaire | Ce qu'il doit voir |
|:---:|:---|:---|
| M1 | Un combat de l'acte 1, plein écran 1080p | La forêt-arène ; les ennemis nus sur le sol, en arc, leurs pieds posés, leur ombre dessous ; nets |
| M2 | Un à cinq ennemis (actes 1 à 5), puis cinq à l'acte 11 | Un au centre ; trois aux places du milieu ; cinq sur l'arc ; les plus proches devant les plus lointains ; un Gobelin ou un Orc au bord : l'arc se resserre, rien ne sort de l'écran ; deux Orcs voisins : tous rangés côte à côte, sans se toucher |
| M3 | Regarde un ennemi | De haut en bas : l'intention, la marque de son tier (une gemme verte, deux violettes, trois rouges), sa barre, ses statuts, sa tête ; tout centré sur ses pieds |
| M4 | Un ennemi à cinq statuts, survolé à la souris | Trois icônes, altérations d'abord, « +2 » en bas à droite ; au survol, les deux autres dessous, par-dessus tout |
| M5 | Survole puis appuie longuement (doigt) sur une pastille | L'infobulle d'aujourd'hui, une phrase ; au doigt, la fiche ne s'ouvre pas ; gelé, pastilles grisées et barrées |
| M6 | Touche un ennemi, puis celui du centre, puis celui du bord | Le voile ; l'ennemi grandit sur place, pieds fixes, contour ambre et halo, sans sa barre ni ses statuts au-dessus ; le panneau à côté, avec sa barre ; au centre, l'Orc ramené sous les icônes du haut |
| M7 | Regarde le héros, l'Orc au centre de l'arc | La Puissance et l'armure au-dessus de la barre du héros ne touchent pas l'ombre de l'Orc (4 px en 1080p) |
| M8 | Touche le héros ; sélectionne une carte sur soi et touche-le | Sa fiche, symétrique ; avec la carte, la carte se joue |
| M9 | Une carte qui vise un ennemi, puis une signature armée | Le contour cyan de 2 pixels sur chaque silhouette, sans lueur pulsante ; l'ennemi choisi en ambre ; la ligne de ciblage passe sur les ennemis, sous le héros et la main |
| M10 | Touche le bout d'une arme, le vide entre deux ennemis qui se chevauchent, la barre, une icône de statut | L'arme et les ornements désignent l'ennemi ; le vide, celui qu'on voit |
| M11 | Glisse une carte sur un ennemi lointain à moitié caché | Elle se joue sur celui qu'on voit sous le pointeur |
| M12 | Un coup, un gel, une Foudre chargée, un Feu, sur un ennemi et sur le héros | Sursaut depuis les pieds ; textes au-dessus de la tête ; gangue qui monte sur la silhouette ; halo jaune sur la silhouette ; boule de feu d'un corps à l'autre ; l'ombre ni teintée ni cernée, et sous les pieds l'ombre couvre l'anneau et les halos |
| M13 | Tue un ennemi | Il s'écrase vers ses pieds ; les autres se replacent |
| M14 | Regarde l'interface | Pas de panneau ; l'orbe à gauche, le sceau symétrique à droite, le compteur au-dessus ; les piles aux coins ; les icônes compactes en haut ; les médaillons de part et d'autre du héros |
| M15 | Approche la souris de la main, puis quitte-la ; sélectionne une carte et va vers un ennemi | Au repos, une demi-main à moitié sous l'écran ; elle remonte entière, la carte survolée ×1,2, sortie, droite ; elle redescend dès qu'on la quitte, sauf carte sélectionnée (P2, provisoire) |
| M16 | Au doigt (si le propriétaire a un écran tactile, ou dans Chrome en mode tactile) | Le premier toucher d'une carte remonte la main sans la sélectionner ; un toucher hors de la main la range (P2, provisoire) |
| M17 | Main remontée sur les médaillons ; joue une signature | La main couvre le médaillon de gauche ; main au repos, le médaillon se touche |
| M18 | Survole un médaillon ; appui long au doigt | La tuile déployée d'aujourd'hui à côté (P3, provisoire) |
| M19 | Ouvre une fiche, regarde les médaillons, l'orbe, le sceau | Nets au-dessus du voile ; le reste estompé |
| M20 | Glisse une carte et lâche-la bas, au niveau du héros | Elle revient en main sous la ligne de la main ; au-dessus, elle se joue |
| M21 | Fenêtre restaurée (1264 × 681), maximisée (1920 × 1009), plein écran ; 1440p ou 2880 × 1800 si disponible | Le plateau et le HUD suivent ensemble ; **net en plein écran 1080p et dans la fenêtre maximisée** (×1, la main au repos sous les pieds du héros) ; lissé dans la fenêtre restaurée, en 1440p et sur 2880 × 1800 ; dans la fenêtre maximisée, les pieds 36 px réf sous leur sol peint, à juger (P7, provisoire) ; le haut des pastilles de l'ennemi du centre sous le bas des icônes du haut |
| M22 | Un écran 16:10, et si possible 21:9 | L'arc dans l'écran ; en 21:9, l'écart au sol peint (P7, provisoire) |
| M23 | Le tutoriel : le deck de départ, la vue d'ensemble, les cartes, jouer des cartes, les éléments, les intentions | Les cinq textes et les trois illustrations et le schéma des languettes de la scène neuve ; la fiche dite en une phrase (P6, provisoire) |
| M24 | Sur Windows, puis dans le navigateur (web) | Le contour de 2 px réf et les halos, ambre et jaune, suivent la silhouette, jamais un rectangle, au repos comme dans la fiche ; sous les pieds, l'ombre passe par-dessus l'anneau et les halos (A25) |
| M25 | Ce qui ne doit pas changer | Ce que font les ennemis et les cartes ; les écrans hors combat ; la sélection de classe montre toujours l'illustration de la classe |
| M26 | Joue une carte de soin, puis une d'armure | Les particules de soin et le dôme sur le corps du héros, à sa taille |
| M27 | Une Foudre chargée sur un ennemi ciblé, puis ouvert ; un ennemi gelé ciblé | Les deux effets ensemble : le halo jaune sous l'ambre, le contour lisible, le voile de gel sur la créature (P10, provisoire) |
| M28 | Un ennemi gelé perd son tour | La gangue tient pendant les trois secousses, puis se brise en éclats autour de sa silhouette |
| M29 | Ouvre puis ferme une fiche | Les ornements de l'ennemi reviennent à la fin du retour, à leur taille |
| M30 | Un coup critique sur l'Orc du centre | Le sursaut grandit vers le haut depuis les pieds |
| M31 | Une fiche ouverte, ennemi ou héros, quand le tour finit ; puis quand l'ennemi ouvert meurt | La fiche se ferme |
| M32 | Survole une pastille, puis ouvre une fiche | L'infobulle d'intention se retire ; au centre de l'arc, elle se pose sous les pastilles |
| M33 | Le tour ennemi ; puis du mana restant et fin de tour, deux fois | Le sceau estompé, sans appui ; le premier clic montre l'avertissement, le second finit le tour (P9, provisoire) |
| M34 | Le héros à plus de trois bonus ; un médaillon armé, en recharge, sans mana ; la réserve de *Canalisation* | Trois languettes puis « +N » (P1) ; les états du médaillon (P3) ; la légende sous l'orbe, les avertissements au-dessus du compteur (P4) — tous provisoires |
| M35 | Sélectionne une carte sur soi, à gauche puis à droite de la main, et touche le héros | L'infobulle de la carte du côté opposé, hors du héros ; le héros se touche à travers elle (P8, provisoire) |

---

## 13. Le découpage

**Deux parties, deux plans, sur la même branche ; pas d'interrupteur (A19).** L'invariant qui justifie l'ordre : **la
bascule ne lit que des calculs déjà vérifiés et des données déjà chargées** — un écran faux ne mêle jamais un calcul faux à
un rendu neuf. La partie 1 laisse le jeu identique à la première partie de la vague ; la partie 2 le bascule, sans état
intermédiaire testé par le propriétaire : il teste la vague entière.

**Le code sans lecteur.** Entre les deux parties, les fonctions pures de la partie 1 n'ont que leurs tests pour lecteurs.
C'est un état de la branche, jamais de `main` : la fusion attend la partie 2 et le test du propriétaire. Trois garde-fous :
la partie 1 n'ajoute **que** ce que la table ci-dessous assigne à un lecteur de la partie 2 ; **elle ne retire rien** ; la
vérification finale de la partie 2 cherche, pour chaque symbole public de la partie 1, un lecteur hors de `test/` et hors
de son propre fichier. Les symboles sont les entrées que la spec nomme — `SpriteMetrics`, `EntityZone`, `placeOnArc`,
`depthRanks`, `BoardUnit`, `statusIcons`, `inspectionFactor`, `handHalfWidth`,
`raisedHandPoses`, `restingHandPoses`, `TierMarkCatalog`, `combatSprite`, `combatShadow` —, et ceux que le plan y ajoute,
qu'il ajoute à la liste ; depuis la racine, `for s in SpriteMetrics EntityZone placeOnArc depthRanks BoardUnit statusIcons inspectionFactor handHalfWidth raisedHandPoses restingHandPoses TierMarkCatalog combatSprite combatShadow; do [ "$(git grep -l -w "$s" -- lib | wc -l)" -ge 2 ] || echo "$s"; done` ne doit rien écrire
(au moins deux fichiers de `lib/` : sa déclaration et un lecteur ; `SpriteMask` et `ArcPlacement`, que l'inférence de type
laisse souvent sans nom chez leur lecteur, s'atteignent par ces entrées). Les données de la partie 1 ont, elles, leurs lecteurs
dès la partie 1 : le chargeur, ses refus, l'éditeur. Si l'orchestrateur ne veut pas de
cet intervalle, les mêmes tâches s'enchaînent dans un seul plan (la forme de la vague 2), l'invariant inchangé.

**Partie 1 — les calculs et la donnée, sans effet visible**

| # | Tâche | Lecteur en partie 2 |
|:---:|:---|:---|
| 1.1 | `sprite_metrics.dart`, `board_unit.dart`, `arc_layout.dart`, `ornament_layout.dart`, `inspection_fit.dart`, `hud_layout.dart`, les poses de `hand_geometry.dart` ; leurs tests | 2.1 à 2.6 |
| 1.2 | `intent_texts.dart` et `signature_state.dart`, déménagés, et `IntentPipChip` dans son fichier (A16) ; leurs lecteurs d'aujourd'hui rebranchés, sans changement, tests compris (`enemy_intent_test.dart:374-376`, `enemy_phase_characterization_test.dart:69-70`) | Lus dès 1.2 |
| 1.3 | `export_jeu.py`, ses deux options ; les marques exportées ; `TierMarkCatalog` et sa faute, à côté de la table des cadres, qui reste lue ; `tier_mark_fixture.dart` | 2.1 (le dessin) ; lues par le chargeur dès 1.3 |
| 1.4 | `combatSprite`, `combatShadow` : `HeroData`, les trois `class.json`, les six PNG, l'éditeur ; pas encore préchargés | 2.1 ; lus par le chargeur et l'éditeur dès 1.4 |

**Partie 2 — la bascule**

| # | Tâche | Dépend de |
|:---:|:---|:---|
| 2.1 | **L'entité composée** — *à risque* : les sprites des ennemis, leurs ombres, `shadowPath`, l'arène exportés ; le préchargement et le cache des métriques ; `EnemyCard` et `HeroCard` au sol, à `s`, la créature entière, l'ombre, `SilhouetteFx`, les ornements, la zone au masque ; les effets rebranchés (§5.12) ; partent les fenêtres, les cadres, `creature_fit`, `TargetOutline`, `ChargeHalo`, la bordure du héros, le déroulé de `StatusTabs`, les languettes des ennemis, la table des cadres et les fonds | 1.1, 1.3, 1.4 |
| 2.2 | **Le placement** — *à risque* : `repositionEnemies` sur l'arc, la profondeur, le héros en 940·s ; partent `enemy_row`, `board_scale` | 2.1 |
| 2.3 | **Les deux fiches** — *à risque* : l'entité ouverte généralisée, ×2 aux pieds, les ornements masqués, le rappel ; `EnemySheetPanel` et sa barre, `HeroSheetPanel` ; l'infobulle des intentions | 2.2 |
| 2.4 | Les médaillons et le détail des signatures | 2.2 |
| 2.5 | **L'interface Flutter** — *à risque* : la barre du haut compacte, l'orbe, le sceau, le compteur, les avertissements, les piles ; partent les panneaux, `CombatBottomHud`, `TurnControlPanel`, la bande de `SignatureBar`, `PlayerHealthBar` | 2.3, 2.4 |
| 2.6 | La main au repos et remontée, son déclencheur, sa réserve, la zone d'annulation | 2.5 |
| 2.7 | Le tutoriel, ses cinq textes et ses trois illustrations et le schéma des languettes ; `StatusEffectsPanel` et `EnemyIntentsPanel` partent avec leur dernier lecteur | 2.5 |
| 2.8 | La documentation de `art_src/` (`workflow_creature.md:512` et l'export d'un sprite en deux calques, `tools/README.md` pour `export_jeu.py`, la marque, l'arène) et les trois descriptions de `CLAUDE.md` que le lot rend fausses (§14) | 2.1 |
| 2.9 | La vérification finale | Toutes |

**Pourquoi ces tâches sont à risque** : le placement et les deux fiches changent tout ce qui se touche sur le plateau —
l'arc, l'agrandissement sur place, l'appui au masque, l'ordre de dessin ; l'interface Flutter bascule d'un coup, avec
l'appui de Flame dessous. Le plan les écrit en entier, et **leur vérificateur les rejoue sur des composants montés**, par
un test jetable (leçon de la vague 1, reprise à la vague 2) : voir « Pour le Review Focus du plan ».

---

## 14. Documentation et livraison

| Quoi | Où, par qui |
|:---|:---|
| **ADR « la mise en scène »** — l'entité au sol, sprite et ombre à part, ses métriques lues sur l'alpha (A2 à A4) ; l'arc en fonction pure et la réduction commune, largeur et hauteur (A7, B104) ; l'échelle unique, arrondie à l'entier à 10 % près quand il tient, et les ornements à 2·s (A8, A23, B105, B86, B90) ; l'ordre de dessin par profondeur (A6) ; l'appui au masque élargi (A5) ; la pile au-dessus de la tête (B102, B103) ; la marque du tier sans JSON (A9) ; le peintre de silhouette (A17) ; la fiche ouverte généralisée, ennemi ou héros (A13, B106, B113) ; les pastilles et les médaillons dessinés par Flame, leurs infobulles par Flutter (A10, A11) ; la main au repos (B109, B117) ; l'interface sans panneau (B108). **Remplace la part du compositing et du placement d'[ADR-123](../../../.obsidian_vault/_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)** (ses points 1 à 5, 7 à 10, et la table des cadres de son point 2) ; **amende [ADR-121](../../../.obsidian_vault/_adr/ADR-121-l-interface-des-ennemis-en-combat.md)** (le panneau des intentions, les languettes, la zone, la fiche) **et [ADR-002](../../../.obsidian_vault/_adr/ADR-002-responsivite-dynamique-par-scalefactor.md)** (le héros quitte `scaleFactor`, que gardent la main et le HUD) ; **complète [ADR-124](../../../.obsidian_vault/_adr/ADR-124-le-langage-des-intentions.md)** (les pastilles déménagées, dessinées au-dessus des ennemis). Le numéro suivant est ADR-125 | `memory-bank-sync` |
| Fiches `_patterns` : `05-3` (les composants des entités, la barre, la pile, le peintre, les médaillons), `05-3-1` (`CombatEntity`, ses accesseurs), `05-4` (la table de §5.4), `05-5` (la carte d'ennemi : canevas, fenêtre, gabarit — périmée), `05-6` (la main au repos et remontée), `05-12` (la barre des signatures devenue médaillons), `03-6` (`LayoutSystem` sur l'arc, les règles pures neuves), `04-00` (les rappels et les setters entre Flame et `GameScreen`), `08-00` (`scaleFactor`), `17-00` (la marque, `tier_frames.json` retiré) — un minimum, que le diff complétera | `memory-bank-sync` |
| `CLAUDE.md`, trois descriptions que le lot rend fausses : l'arbre de « Data-Driven Content Workflow » (`tier_frames.json` et `frames/` partent, `tier_marks/` arrive, `locations/<id>/` perd ses fonds, `classes/<id>/` gagne `combat.png` et `combat_shadow.png`, `enemies/<id>/` gagne `sprite_shadow.png`) ; la couche de données (`tier_frame_data.dart` devient `tier_mark_data.dart`, « the enemy frames are PNGs whose sizes and windows `tier_frames.json` … lists » tombe) ; la liste des documents plats | Le plan les met à jour ; le compte rendu le signale au propriétaire |
| `docs/ROADMAP.md` : la ligne **P-05**, et la ligne **P-08** (le cadre en PNG par tier), dont le cadre ne s'affiche plus | `memory-bank-sync`, à la fin de la vague — hors de cette spec |
| Le suivi non technique de la vague (`docs/suivi_vagues_chantier/bestiaire.md`) | L'orchestrateur, à la fin de la vague |
| La note de version | Celle de la vague, `0.6.3`, écrite à la fin par `patch-notes-writer` — hors de cette spec |

**Ce que le joueur voit en `0.6.3`** (avec la première partie, invisible) : les ennemis redessinés — le Slime, le Gobelin,
le Squelette, l'Orc — posés sur une forêt neuve, une clairière de pins, en arc autour du héros, les plus proches devant ;
au-dessus de chacun, ce qu'il va faire, la marque de son tier, sa barre de PV et ses statuts ; un héros neuf pour chaque
classe ; le ciblage qui suit la silhouette ; un ennemi qui grandit quand on ouvre sa fiche, et une fiche pour le héros ;
une interface sans panneau — l'orbe du mana, le sceau de fin de tour, les signatures en médaillons autour du héros, les
piles aux coins — et une main qui se range au bas de l'écran et remonte quand la souris la survole ou qu'un doigt touche
une de ses cartes. **À ne pas dire** : un changement de règle — aucun ennemi ne fait autre chose qu'en `0.6.2`.

**Ce que le vérificateur contrôle** :

- aucune règle de combat ne change : `git diff 82844357 -- lib/game/controllers lib/game/services` ne rend rien ;
- aucun modèle d'état ne change, hors l'instantané d'`EnemyInstance.toJson` : `git diff 82844357 -- lib/models` ne touche
  que `lib/models/data/` et `enemy_instance.dart` ;
- plus aucun lecteur des pièces retirées : `git grep -n -e TierFrame -e tier_frames -e windowBackground -e creatureFitOf -e placeRow -e boardScaleFor -e enemyZoneRect -e unfoldsInward -e TargetOutline -e EnemyIntentsPanel -e CombatSidePanels -e CombatBottomHud -e TurnControlPanel -e PlayerHealthBar -e signatureBandPlacement -e inspectionShift -e handSideReserve -e ChargeHalo -e StatusEffectsPanel -e bandTop -e heroRowY -e enemyHealthBarTop -e setUnfolded -- lib test` ne rend rien, ni `git grep -n -w -e isMobile -e textScaleFactor -- lib/ui/screens/game_screen.dart` ;
- chaque symbole de la partie 1 a un lecteur hors de `test/` : la boucle de §13 n'écrit rien ;
- chaque clé de `app_en.arb` a un lecteur dans `lib/` : la boucle
  `for k in $(grep -o -E '^  "[a-zA-Z0-9_]+"' lib/l10n/app_en.arb | tr -d ' "'); do git grep -q -E "\.$k([^A-Za-z0-9_]|$)" -- lib ':!lib/l10n' || echo "$k"; done`
  n'écrit que les neuf clés qu'elle écrit déjà à `82844357` (`pause`, `nextAction`, `goldCount`, `enemyIntents`,
  `cardDescStatusPoison`, `cardDescStatusWeakness`, `cardDescStatusVulnerable`, `deckMergeConfirm`, `rarityLevel`, mesuré le
  29/11), que le lot ne touche pas. Elle ne voit qu'un `.clé` : une clé dont le nom est aussi celui d'un autre membre y
  trouve un faux lecteur — `statusMight`, que l'énum `RuleTarget.statusMight` « lit » (`stat_gains.dart:104`,
  `model_extensions.dart:172`, `stat_rule.dart:60`). Elle ne s'ancre pas sur l'accès aux traductions, que le code écrit de
  plusieurs façons (`l10n.`, `localizations.`, `(l) => l.`, `card_component.dart:344`) ;
- les clés que le lot retire (§4.5, §7.6) sont absentes **par leur nom** des deux ARB :
  `grep -n -E '"@?(drawPile|discardPile|sheetHp|enemyIntentsTitle|noStatusActive|playerEffects|statusArmorRegen|statusChargeCharged|statusChargeOpen|statusChargePoints|statusChargeWeakenNext|statusChargeWeakenNow|statusHpRegen|statusLifesteal|statusManaRegen|statusMight|statusMightRegen|statusPoison|statusTurns|statusVulnerable|statusWeakness|tabTurns|tabChargeBonus|tabChargeWeakenNext|tabChargeWeakenNow)"' lib/l10n/app_fr.arb lib/l10n/app_en.arb`
  ne rend rien ;
- aucun test d'écran neuf (ADR-113) : `git diff 82844357 -- test | grep -c '^+.*testWidgets(' || true` affiche `0` ;
- `dart analyze` propre ; `flutter test` vert ; `dart run tool/sync_assets.dart --check` passe.

---

## Pour le Review Focus du plan

- **Le rejeu sur composants montés** (tâches 2.1 à 2.3, par un test jetable du vérificateur) : `HerosDraftGame` monté en
  1920 × 1080, 1920 × 1009 (×1, net, A23) et 1264 × 681 (0,631, lissé), cinq ennemis des tiers 1, 1, 2, 3, 3 ; mesurer les pieds (sur l'ellipse, calés
  sur le pixel physique), les priorités (par profondeur), la pile de chacun (le haut des pastilles sous `g·s` = 56·`u`), le héros
  (pieds en 940·s) ; fiche ouverte : l'échelle (le facteur de §5.10), les pieds immobiles, les ornements masqués, le
  rectangle du rappel ; un `onGameResize` à taille inchangée ne coupe ni l'agrandissement ni une secousse (ADR-121, point 6).
- **Le cache des métriques avant la première entité** : `HerosDraftGame.onLoad` ajoute `StateSyncSystem` avant de charger
  les images (`heros_draft_game.dart:440-445`) ; aucune entité ne doit naître avant que ses métriques soient lues.
- **L'appui long sur les pastilles** (§5.9) : l'enchaînement `onTapDown`, `onLongTapDown`, `onTapUp` de Flame, et la
  rétention du pointeur avant le `Listener` de `GameScreen`, qui ferme la fiche au même appui.
- **Les médaillons au-dessus et au-dessous du voile** : leur priorité change quand le voile se pose et s'efface ; la main
  est au repos sous une fiche (P2, provisoire).
- **L'ombre dans le masque** : le test des sprites livrés vérifie que l'ombre n'est pas dans le PNG de la créature ;
  `SpriteMetrics` ne reçoit jamais l'ombre.
- **Les ornements sous la réduction et la fiche** : leur échelle compense celle de l'entité — 2/`k` au repos, 2/`inspectionFactor` dans la fiche (§5.5) ; un sursaut les fait
  sauter avec l'entité, comme aujourd'hui.
- **Les particules et l'opacité de mort** : `spawnDamageParticles` posait les particules à la priorité de l'entité + 10
  (`combat_entity.dart:266`) — devenue négative, elles passeraient sous le héros ; l'`OpacityEffect` de mort n'estompe pas
  les enfants (défaut connu de la vague 2), dont `SilhouetteFx`, l'ombre comprise, et la pile.
- **Les tests existants que le lot casse**, à réécrire dans la tâche qui les casse : `flame_image_prefix_test.dart:69-75`
  (16 → 20, et `classCard` → `combatSprite`) ; `real_bundle_load_test.dart:80` et `:88-99` ; `entity_id_convention_test.dart:18-24` ;
  `game_data_registry_preload_test.dart:75-131` ; `game_data_loader_test.dart:325-350` ;
  `referential_integrity_test.dart:546-569` ; ceux de l'éditeur (`entity_descriptor_test.dart:224-237`,
  `entity_draft_test.dart:83-96`, `shipped_entities_round_trip_test.dart:49`) ; `enemy_sheet_view_test.dart:85`, `:100`
  (`sheetHp`) ; `enemy_intent_test.dart:374-376` et `enemy_phase_characterization_test.dart:69-70`, qui lisent
  `EnemyIntentsPanel`, dès la tâche 1.2 ; les `HerosDraftGame(...)` construits par les tests, qui reçoivent les marques au
  lieu des cadres, par `tier_mark_fixture.dart` dès la partie 1 ; `combat_tap_forwarding_test.dart` ; la boucle des cinq
  tiers de `heros_draft_game_targeting_test.dart`.
- **Les champs neufs obligatoires** : déclarés `required`, ils casseraient 64 constructions de `HeroData` et 32 d'`EnemyData`
  dans `test/` (mesuré le 29/11) — un défaut au constructeur, l'obligation au chargement (`fromJson`) ; l'aller-retour
  `EnemyInstance.toJson` / `fromJson` avec `shadowPath` est un test à créer.
- **Six ennemis sur composants montés**, construits directement (`combat_controller.dart:149` n'en laisse entrer que cinq),
  et la fenêtre de 1920 × 1009 : la réduction de l'arc, la garde `g`, le filtrage lissé sous `k` < 1 (§5.1) ; fiche
  ouverte sous `k` < 1, l'échelle de l'entité vaut `s·inspectionFactor`, non `s·k·inspectionFactor` (§5.5).
- **Le survol, l'appui et le lâcher sur deux zones qui se chevauchent** (A27) : le même ennemi par `topmostWhere`, sauf
  dans le tiroir ouvert ; et le survol entre la main remontée et un médaillon qu'elle couvre.
- **L'anneau du contour** (A24) sur une hampe, une diagonale, une pointe ; son épaisseur de 2 px réf sous la réduction et
  dans la fiche. **L'appui** sur un ennemi réduit puis agrandi, au bout d'une arme, dans l'anneau de 4 pixels et juste
  au-delà.
- **L'état des médaillons par setters** (A29) : `armedSignatureId` et `signaturesInteractive` posés par `GameScreen` à
  chaque reconstruction, sans état Riverpod neuf.
- **La fiche du héros** : pas au tour ennemi, ni avec une carte non-soi focalisée, ni avec une signature armée ; ouverte
  après un état appliqué (§5.10).
- **`hand_geometry_test`** sur le haut de la carte survolée, la bande du bas, et une main de dix cartes bornée par 409·`u` :
  le pointeur sur le haut de la carte survolée (y 752 à 835 en 1080p) garde la main remontée ; tout point qui remonte la
  main la retient ; un point à côté d'une main au repos d'une seule carte ne la remonte ni ne la retient (§5.11).
- **Les clés ARB retirées** : après le retrait, absentes par leur nom des deux fichiers, `statusMight` compris, que la
  boucle des lecteurs ne voit pas (§14).
- **L'ombre sur l'anneau** (A25) : en M12 et M24, sous les pieds, l'anneau et les halos passent sous l'ombre.
- **`build/unit_test_assets` ne se purge jamais** : les cadres, les fonds et les peintures y restent, sans lecteur, jusqu'à
  ce que le dossier soit vidé ; `real_bundle_load_test` compte ce qu'il y voit.
- **Les filtres d'image sur le web** : `ImageFilter.dilate` et `ImageFilter.blur` sous CanvasKit, pour le contour et les
  deux halos (A24, M24).
- **L'arrondi qui tient** (A23) : la condition lit la hauteur de la main au repos, qui suit `scaleFactor` et non `s` ;
  un test verrouille 1920 × 1009 (×1) et 1920 × 985 (lissé), de part et d'autre de la limite (vers 998 px de haut).
- **Les tests manuels M26 à M35**, nés du premier tour de vérification : le soin et le dôme, les effets cumulés, la gangue
  pendant les secousses, les ornements au retour de la fiche, le sursaut critique de l'Orc du centre, les fiches fermées,
  l'infobulle d'intention, le sceau (P9), P1, P3 et P4, l'infobulle d'une carte (P8) ; le HUD contre le plateau en 1009
  est en M21, les halos sur Windows et le web en M24.
