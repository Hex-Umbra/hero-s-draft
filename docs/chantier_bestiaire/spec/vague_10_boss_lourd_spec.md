# Vague 10 — `0.7.0` — les boss : fichier de lot

> Fichier de lot de la [fiche de la vague 10](../vague_10_boss.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S4, S5, S7.** Écrit le 16/12 sur `feat/v0.7.0-boss` (`ab5ed805`). Décisions acquises : le [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, B288 à B318 ; maquettes dans [`2026-12-16_vague_10_boss/`](../../presentations/2026-12-16_vague_10_boss/).
>
> **Deux parties.** Partie 1 : réserve et tirage, courbe, mécanismes, barre, carte, outils, éprouvés sur des registres de test (§5). Partie 2 : les trois boss et la Couvée ; ses tâches s'écrivent après la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que des données, des images, leurs textes et des comptes de tests*, plus un seul changement de code, la fin du repli (A5). **Le jeu reste jouable à chaque tâche** : tant que la réserve est vide, un nœud de boss tire un ennemi ordinaire au m doublé, comme en `0.6.9`.

---

## 1. L'intention

Au bout de la carte, trois têtes de boss, et le choix de l'adversaire. La Mère des araignées pond des œufs qu'il faut casser avant l'éclosion, et dévore un petit quand elle faiblit ; le Roi des slimes se défait en slimes ; le Seigneur cornu perd son gros coup si l'on brise son écorce. Leur vie, leurs statuts et leur intention se lisent en haut de l'écran. Aucun effet animé neuf.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5), à confirmer. P : la décision B reprise.

### 2.1. La réserve, le tirage, la courbe

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Ce qui dit un boss, et de quel biome | T | `boss: "<lieu>"` dans `enemy.json`, un lieu du catalogue (inconnu : refusé). `tier` et `place` y sont refusés ; un boss échappe aux contrôles de tier et de marque (`game_data_service.dart:257`, `:272`). Remplace `boss_` (`encounter_system.dart:243`) | 1 (**B288**, **B307**), 5 |
| A2 | La Couvée | T | `summonedOnly: true`, tier 1 : elle n'entre qu'invoquée | 1 (**B290**) |
| A3 | Ni boss ni Couvée en combat ordinaire ou d'élite | T | **Un seul prédicat « tirable »**, lu en tête de `compose` (`encounter_system.dart:250`), repli compris ; l'appelant passe toujours tous les ennemis (`game_screen.dart:301-306`) | 1 (B288), 5 |
| A4 | Quand les boss sont mélangés, où le choix se garde | T | À la génération de la carte de chaque acte (`run_controller.dart:358`, `map_progression_manager.dart:56`) : les boss du lieu mélangés, un par nœud ; moins de trois boss : chacun une fois avant tout doublon. `bossId` sur `MapNode`, écrit et relu avec la carte (`map_node.dart:28-59`), nul sans aucun boss | 1 (**B306**) |
| A5 | Un `bossId` nul ou inconnu au combat | T | Partie 1 : **le repli**, le tirage de `0.6.9`. La partie 2 le supprime, avec `minPlace`, `nodeMultipliers.boss`, `attackRatios.boss` et `nodeActOffsets.boss` : un lieu sans boss devient une faute de chargement, et un `bossId` manquant se tire dans la réserve à l'entrée du combat. La récompense du nœud ne bouge pas | 1 (B307), 7, 8 |
| A6 | La courbe | P | `encounters.json`, bloc `boss` : `hpExponent` 2, `attackExponent` 0,5. L'instance d'un boss porte **m de l'acte, sans multiplicateur de nœud**, et les deux exposants (1 pour tout autre). PV et famille `hp`, Armure comprise : × m^`hpExponent` ; frappe et famille `attack` : × m^`attackExponent` ; ni `hpBonus`, ni ratio d'attaque. **Ses petits prennent les mêmes m, exposants et k.** Seuls points de calcul : `effectiveEffect` (`enemy_instance.dart:144-175`) et `scaledEnemy` (`combat_controller.dart:211`) | **B307** |
| A7 | Le Poison, les charges, la Faiblesse | T | La table des familles, sans ligne propre aux boss. Poison et Feu, amortis : √m, déjà la courbe de B307. Gel, Foudre, durée de la Faiblesse, doux : + k, **les tiers ouverts au-delà du premier, à l'acte même**, sans le décalage de 3 actes du nœud : 0 aux actes 1 à 5, 1 à l'acte 8 | 1 (B210, B307), 5 |
| A8 | Leurs valeurs propres | T | Un objet commun, « un ennemi du jeu, ses valeurs » : `{enemyId, maxHp, attack}`, lu par A14 et A18. `attack` remplace `baseDamage` et la valeur du `damage` ; refusé si l'espèce a deux coups de valeurs différentes. Charge, Poison, critique et traits restent ceux de l'espèce. Portées par l'instance, non par la donnée : le debug réécrit celle-ci (`debug_actions.dart:314-331`) | 1 (**B308**), 4 |
| A9 | La part des œufs, l'arrondi | T | **Un seul arrondi** : valeur de l'acte 1 × part × coefficient. La part touche PV et attaque, pas le Poison | 1 (**B295** : « PV et attaque ») |
| A10 | Le drapeau de boss | P | Il suit la donnée (ou le tiré du repli), et non plus le combat (`combat_controller.dart:176`) : un petit gèle à 3 et a le rang ordinaire, donc la riposte la plus basse des slimes | **B296**, **B317** |

Les valeurs de B308 aux actes 1, 3, 5 et 8 (m 1 ; 1,4 ; 1,8 ; 3), calculées par script sur `encounters.json` :

| | PV, Armure | Coups |
|:---|:---|:---|
| Mère | 120 · 235 · 389 · 1 080 | Toile 6 · 7 · 8 · 10 ; Morsure 12 · 14 · 16 · 21 ; furieuse 24 · 28 · 32 · 42 |
| Couvée ; araignée à 100 % | 10 · 20 · 32 · 90 ; 48 · 94 · 156 · 432 | 6 · 7 · 8 · 10 |
| araignée à 80 % ; à 60 % | 38 · 75 · 124 · 346 ; 29 · 56 · 93 · 259 | 5 · 6 · 6 · 8 ; 4 · 4 · 5 · 6 |
| Roi | 100 · 196 · 324 · 900 | coup 10 · 12 · 13 · 17 ; royal 26 · 31 · 35 · 45 |
| slime détaché | 14 · 27 · 45 · 126 | orage 6 · 7 · 8 · 10 ; givre, braise 5 · 6 · 7 · 9 |
| Seigneur | 110 · 216 · 356 · 990 ; Écorce 24 · 47 · 78 · 216 | Griffes 4 · 5 · 5 · 7 (× 3) ; Ramure 28 · 33 · 38 · 48 ; coup de 10 : 10 · 12 · 13 · 17 |

Une dose de 1 de Poison ou de Feu : 1 · 1 · 1 · 2. À l'acte 8, Gel 3, Foudre 2 et la durée de la Faiblesse + 1 ; sa valeur et la durée du Poison ne bougent pas.

### 2.2. Les phases et les actions neuves

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A11 | Le déclencheur d'une phase | T | Exactement un de `below` ou `afterTurns` (entier ≥ 1) ; une seule phase `afterTurns`, la dernière. Elle porte `becomes`, sans liste d'intentions | 1 (**B294**), 4 |
| A12 | Ce qui compte un tour | P | Les actions que l'ennemi joue : gelé, il n'en compte pas. Pondue en phase ennemie avec `afterTurns` 2, la Couvée éclôt à la fin de la deuxième phase suivante, après deux tours du joueur | **B294**, **B296** |
| A13 | Quand elle éclôt | T | Dans `endEnemyTurn` (`turn_phase_manager.dart:231`), avant le tirage : l'araignée annonce aussitôt et agit à la phase suivante ; un Festin du même tour mange l'œuf, quel que soit l'ordre du plateau. Rien sur un combat fini ; l'orpheline éclôt aussi | 1 (B294, **B299**, ADR-122) |
| A14 | Ce que l'éclosion change | P | `becomes` : les valeurs d'A8 et `shares` [100, 80, 60], une par phase quittée. Espèce, nom, sprite, critique, traits et PV max neufs, pleins PV, phase et pas à 0 ; **id, `summonerId`, statuts et charges gardés**, Puissance de base neuve : elle compte parmi les deux petits et ne rapporte rien | **B294**, **B295**, **B318**, B293 |
| A15 | Le compte à rebours | T | Un effet `countdown` → `self`, seul, sans montant (comme l'élan, vague 9), qui n'écrit rien : il montre les tours restants. Refusé sans phase `afterTurns` | 1 (**B293**), 4 |
| A16 | Deux phases au même seuil | T | `when: has_minion` puis `when: no_minion`, sœurs, même `below`, dans cet ordre ; hors d'une paire, les seuils décroissent strictement (`enemy_data.dart:349`). L'encoche et la ligne de fiche d'un seuil ne s'écrivent qu'une fois | 1 (**B297**), 4 |
| A17 | L'ouverture | T | `opening`, des intentions jouées une fois en tête de la phase ; puis `intents` boucle sans elle (aujourd'hui toute la liste se répète, `combat_controller.dart:580-583`). Les contrôles de l'élan la lisent | 1 (**B297**) |
| A18 | La phase qui agit quand elle commence | P | `onEnter`, des invocations aux valeurs d'A8, sans `max` ; chaque phase du Roi en nomme une, d'une espèce à elle. La règle « un seul `summon` » (`enemy_data.dart:248`) ne vaut plus que pour les intentions. Garde : combat non fini, six ennemis au plus | **B300** |
| A19 | Quand le slime entre | T | Dans l'écriture même qui franchit le seuil, au point unique du réglage (`combat_controller.dart:52-57`) : chaque seuil franchi, dans l'ordre, fait entrer le sien. Un coup mortel ne fait rien passer (B195) ; carte à deux coups, le premier franchit, le second tue : le slime reste. **Entré pendant une carte, il n'en reçoit rien** : ni coup suivant, ni éclaboussure (`strategies.dart:86-88`, qui relit les voisins), ni statut, ni écho ; la vague de Feu suivante le compte comme voisin. À l'écran, sa carte attend l'impact, avec le cri | 1 (**B300**, **B316**, B195), 5 |
| A20 | Quand il agit | T | Il tire son intention en entrant, et agit à la phase ennemie suivante. Entré **pendant** une phase ennemie (Feu, Poison), il est retiré de ses acteurs, figés après (`turn_phase_manager.dart:298-303`), où un renfort de la réserve reste : l'annonce se lit toujours avant le coup | 1 (**B300**, B173) |
| A21 | L'élément perdu, l'élan du Roi | P | La liste de la phase ne porte plus l'élément ; le coup annoncé au passage se joue quand même. Sous 25 %, l'élan de la vague 9, sans ajout | **B300** à **B302**, B189 |
| A22 | La Ponte sautée | T | `skipUnless: can_summon` sur une intention d'un cycle, distincte de `when` : fausse à l'annonce, le tirage passe à la suivante. Une intention sans condition au moins par liste. Annoncée puis plus possible, elle se joue à vide (B171) | 1 (**B293**) |
| A23 | Dévorer | T | `devour` → `ally`, `select: strongest`, sans montant, seul ; candidats : **ses propres petits vivants**. Il reprend le soutien (ADR-138) : cible annoncée, médaillon, cible morte remplacée. Son porteur n'est pas un soutien (`enemy_data.dart:154`). À force égale (deux Couvées), le plus à gauche | 1 (**B297**, **B298**, B239) |
| A24 | Ce qu'il rend | P | Les PV courants de la proie au moment du repas, réels, hors de toute famille, bornés aux PV max. **La proie quitte le plateau dans la même écriture**, sans `onEnemyKilled`, la meute recomptée : elle n'agit plus, libère sa place pour la Ponte, et le journal ne la compte pas dans les dégâts du héros. La pastille suit ce nombre | **B297** |
| A25 | Festin ou colère, au passage | T | Le choix lit les petits à PV > 0 dans l'écriture qui franchit le seuil ; l'action annoncée se joue d'abord. **À l'annonce de l'ouverture, une phase `has_minion` dont les petits sont tous morts cède à sa sœur** (`mere_seuil.png`). L'inverse n'existe pas : une Ponte déjà annoncée se joue, la colère reste (une phase ne recule pas) | 1 (**B297**, B189, B195) |
| A26 | Le Festin annoncé, plus de petit | P | Lu **quand elle agit**, morts par le Feu et le Poison de la phase compris : tour perdu, passage à la phase sœur (cri, icône), la Morsure furieuse s'annonce en fin de phase | **B298** |
| A27 | Gelée au tour du Festin | P | Elle le perd ; l'ouverture est consommée, le cycle reprend par la Ponte. Même si ses derniers petits meurent ce même tour | **B311**, **B312** |
| A28 | Le coup annulé | P | `needs: armor` sur une intention : elle ne part que s'il reste de l'Armure à la fin du tour du joueur. « Annulé » se recalcule à chaque écriture du tour du joueur, se fige dès la phase ennemie, s'efface au tirage : `_openEnemyPhase` (`turn_phase_manager.dart:115`), appelé aussi par `strikeNextMark` (`:137`), met l'Armure à 0 sans y toucher | **B303**, **B310** |
| A29 | La perforation, le Brise-armure | T | Une carte perçante traverse l'écorce sans la consommer (`entity_stats.dart:235`) : l'Armure reste, la Ramure part. Le Brise-armure ne vise que le héros : aucune carte ne le porte. Feu et Poison passent après la lecture | 1 (**B310**), 2 |
| A30 | Le coup qui couvre | T | `armor` → `self` devient aussi un complément admis derrière un coup unique ; aujourd'hui refusé (`enemy_intent.dart:92-108`). Il garde sa famille `hp` | 1 (**B305**), 4 |

### 2.3. L'écran, la carte, les outils

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A31 | La place | P | Le boss vivant à x 960, au sommet de l'ellipse ; ses voisins à ± 32° par rang, repoussés si les silhouettes et 24 px l'exigent, le groupe réduit si la bande déborde (`arc_layout.dart:7-12`). Au-dessus du boss, 10 px : 464 de haut au plus. Boss mort, l'arc ordinaire reprend. Le Roi et trois slimes : 557, 960, 1 363, 1 643 | **B292**, **B299** |
| A32 | De quel côté entre un slime | T | `besideSummoner` (`combat_controller.dart:191`), inchangé : orage à droite, givre à gauche, braise à droite. `roi_place_centre.png` montre l'orage à gauche, que B300 ne fixe pas | 1 (B182) |
| A33 | La barre | P | `barre.png`, option A, à l'unité du HUD : 600 × 28 à y 28, le nom au-dessus, les pastilles à droite, les statuts à gauche (cotes : `maquettes_boss.py:139-156`) : phase, altérations et bonus, puis l'Armure et sa valeur contre la barre ; **quatre montrés**, l'Armure comprise et jamais cachée, puis « +N » sous le bout gauche de la barre. Pas de marque de tier | **B309** |
| A34 | Les écrans étroits | T | Mesuré en 4:3 (1 440 px réf) : avec quatre statuts, le bloc commence à 230 ; « Acte 1 - Niveau : 3 » finit à 197, un libellé long à 233. La barre **se raccourcit** de ce qui manque, plancher 320 ; au-delà, le bloc entier se réduit : **quatre statuts restent toujours montrés** | 1 (**B309**), 8 |
| A35 | Le toucher, l'infobulle | T | Barre, statuts et pastilles sont dans la zone du boss ; l'infobulle s'ancre sous les pastilles, le tiroir sous la barre | 1 (**B309**), 5 |
| A36 | Le sprite et l'indice après l'éclosion | T | Une espèce nouvelle remet la phase montrée à 0 : sinon `_shout` (`enemy_card.dart:464`) lirait une phase que l'araignée n'a pas. Ni « + PV » flottant ni cri | 6 |
| A37 | Une phase muette | T | Icône, nom, état et cri facultatifs ensemble, pour la Couvée (`couvee_oeufs.png`) ; exigés sur un boss | 1 (B295, **B309**) |
| A38 | Les pastilles et le geste | P | Éclosion : sablier ambre `#FFBF40`, les tours restants. Festin : cœur rose, « +48 » ; sans proie, gris, « 0 ». Coup annulé : sa pastille grise et barrée, comme celle d'un gelé. Geste de renfort pour l'œuf et le Festin, d'attaque pour un coup ; un coup annulé ne fonce pas | `couvee_scene`, `mere_festin`, `mere_colere`, B291 |
| A39 | La fiche | T | Deux phases sœurs, une ligne : « Sous 50 % de ses PV : Festin s'il lui reste un petit, sinon Morsure furieuse » ; l'ouverture se cite avant le cycle | 5 (B197) |
| A40 | Les têtes | P | Une image par boss, `head.png` dans son dossier, découpée dans le sprite ; `headPath`, exigée sur un boss. Cadrage, taille, opacité : §2.5 | **B306**, **B314** |
| A41 | L'infobulle, la légende, le tutoriel | P | Titre : le nom du boss tel qu'en donnée, la récompense entre parenthèses ; texte d'aujourd'hui (`map_node_widget.dart:56-65`). La légende (`map_legend.dart:120-136`) et le tutoriel (`tutorial_node_types_widget.dart:90-114`, `tutorial_data.dart:93-112`) disent : la tête, l'adversaire ; la pastille, la récompense | **B306** |
| A42 | L'ombre, le décor, la musique, l'éditeur | T | Ombre : le calque `Ombre` des sources. Musique de boss déjà choisie (`game_screen.dart:598-604`), décor du lieu. L'éditeur (`entity_descriptor.dart:707-739`) gagne les clés neuves | 5, 7 |
| A43 | Le menu de debug | T | Onglet Run : choisir un boss l'écrit sur les nœuds de fin d'acte et pose la position au repos d'avant. Onglet Combat : le bouton de seuil (`debug_actions.dart:199-219`) vise le prochain seuil strictement plus bas ; « Éclore » pour une Couvée. L'ajout propose la Couvée, pas les boss | 7, 8 |
| A44 | Le journal | T | L'événement `encounter` porte déjà l'id du tiré (`encounter_record.dart:87-90`), donc le boss ; son `tier` devient nul, que `analyse_journal.py:485` écrit déjà « — » | 7 |

### 2.4. Partie 2 — les trois boss et la Couvée

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| C1 | Les dossiers | T | `mere_araignees`, `couvee`, `roi_slimes`, `seigneur_cornu` : les noms des sources | 5 |
| C2 | Les valeurs | P | Celles de B308. `baseDamage`, le plus petit coup unique de toutes ses listes, sinon la Puissance de frappe l'élèverait (`enemy_instance.dart:150`) : Mère 6, Roi 10, Seigneur 10 ; la Couvée n'a pas de coup. Aucun critique | **B308** |
| C3 | La Mère | P | Ponte (`skipUnless`, `max` 2), Toile (Faiblesse 1, 1 tour), Morsure (Poison 1, 3 tours, comme au calcul). Sous 50, deux sœurs : ouverture Festin, ou ouverture Morsure furieuse ; puis le même cycle | **B293**, **B297** |
| C4 | Le Roi | P | Coup et Foudre 1, coup et Gel 2, coup et Feu 1. Sous 75, 50 et 25 : un slime d'orage, de givre, de braise entre, son coup part ; sous 25, A21 | **B300** à **B302** |
| C5 | Le Seigneur | P | Griffes 4 × 3, Écorce, Ramure (`needs: armor`). Sous 50 : coup de 10 et Écorce, puis Ramure | **B304**, **B305** |
| C6 | La Couvée | P | Compte à rebours de 2 ; sous 67 puis 34, phases muettes à 4 puis 3 œufs ; `becomes` l'Araignée venimeuse | **B294**, **B295** |
| C7 | Les images | T | `export_jeu.py` aux canevas livrés : Mère 639 × 384, Roi 619 × 387, Seigneur 451 × 464, Couvée 174 × 94, 149 × 91, 126 × 77 ; trois têtes ; `sync_assets.dart` | 5 |
| C8 | L'équilibre | P | Aucun réglage avant le jeu ; les points faibles connus vont au cahier des tests manuels | **B308** |

### 2.5. Les quatre réponses du propriétaire

Posées sur [maquettes](../../presentations/2026-12-16_vague_10_questions_lot/index.html), tranchées le 16/12, toutes selon la recommandation ; les options écartées sont au §6. B316 à B318, nées de la vérification, sont en A19, A10 et A14.

- **B312** (D1) — La Mère gelée au tour du Festin, ses derniers petits morts ce même tour : le Gel l'emporte, ni repas ni colère, le cycle reprend par la Ponte. A26 le donne de lui-même.
- **B313** (P2) — 💧 au Roi à 75 et 50 %, cri « Il se divise ! » ; 🍖, 💢, 👑, 🌲 comme sur les maquettes ; les textes du §2.6. L'icône et l'état d'une phase restent après le repas : l'état de 🍖 est « Vorace ».
- **B314** (P3) — Les têtes à 84 px (102 au survol, la proportion d'aujourd'hui : 70 et 85), opacité pleine dès le début de l'acte, là où un nœud hors d'atteinte est à 20 % (`map_node_widget.dart:146-152`) ; l'anneau seul dit l'accès. Cadrages de `maquettes_carte.py:25-27`, la tête de la Mère éclaircie dans sa seule image. Sur les seuls nœuds de boss, l'infobulle s'ouvre aussi au survol de la souris.
- **B315** (P4) — L'écorce casse : un texte flottant « L'écorce cède ! », vert mousse, un cran sous le cri de phase, qu'un même coup peut lancer ; la pastille de la Ramure garde « 28 », gris et barré. Une Ramure annoncée sans Armure naît grise et barrée, sans texte. Le texte s'écrit sur l'intention, à côté de `needs`, jamais dans la règle.

### 2.6. Les textes (B313 à B315)

Mêmes règles d'écriture que la vague 9 (son §2.4).

| Où | Français | English |
|:---|:---|:---|
| Noms | Mère des araignées ; Roi des slimes ; Seigneur cornu ; Couvée (Couvées) | *Spider Mother* ; *Slime King* ; *Horned Lord* ; *Brood (Broods)* |
| Phases : nom ; état ; cri | la faim ; Vorace ; Affamée ! | *hunger* ; *Ravenous* ; *Starving!* |
| | la colère ; En colère ; En colère ! | *anger* ; *Angry* ; *Angry!* |
| | la division ; Divisé ; Il se divise ! | *splitting* ; *Split* ; *It splits!* |
| | il se dresse ; Dressé ; Le Roi se dresse ! | *it rises* ; *Risen* ; *The King rises!* |
| | l'éveil de la forêt ; Forêt éveillée ; La forêt s'éveille ! | *the waking forest* ; *Forest awake* ; *The forest awakens!* |
| Éclosion | Éclosion : 2 tours — Dans 2 tours, une Araignée venimeuse en sortira : 48 PV, attaque 6. Chaque œuf détruit l'affaiblit. | *Hatching: 2 turns — In 2 turns, a Venomous Spider will hatch: 48 HP, attack 6. Each egg destroyed weakens it.* |
| Festin, sans article à déduire | Festin : +48 PV — Dévorera un petit (Araignée venimeuse) et regagnera ses PV restants. Sans petit, Morsure furieuse : 24 dégâts. | *Feast: +48 HP — Will devour one of its young (Venomous Spider) and regain its remaining HP. With no young left, Furious Bite: 24 damage.* |
| Invocation, pour tous | … invoquera une Couvée à ses côtés (1 sur 2). Un champ facultatif `feminine_fr` choisit « un » ou « une » | *… will summon a Brood at its side (1 of 2).* |
| Coup annulé, ajouté à sa phrase | Annulé s'il ne lui reste plus d'Armure à la fin de votre tour. | *Cancelled if it has no Armor left at the end of your turn.* |
| — annulé ; l'écorce brisée (B315) | Sans Armure, ce coup ne partira pas. L'écorce cède ! | *Without Armor, this blow will not land. The bark gives way!* |
| Légende de la carte | La tête : le boss à affronter ; Récompense : Cartes, XP & Or x3, Relique | *The head: the boss to face ; Reward: Cards, XP & Gold x3, Relic* |
| Tutoriel, la ligne du boss | trois au sommet ; la tête montre l'adversaire, la pastille sa récompense : (texte d'aujourd'hui). Choisir le Boss, c'est choisir les deux. | *three at the summit; the head shows the foe, the badge its reward: (today's text). Choosing the Boss is choosing both.* |

Les coups nommés, lus par la règle de la fiche (B180, B286), des mots de B293, B297, B301, B302 et B304 : Ponte, Toile, Morsure venimeuse, Festin, Morsure furieuse ; Orage, Givre, Braise, Écrasement royal ; Griffes, Écorce, Ramure · *Laying, Web, Venomous Bite, Feast, Furious Bite ; Storm, Frost, Ember, Royal Crush ; Claws, Bark, Antlers*.

## 3. Ce qui ne doit pas changer

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Un combat fini ne rouvre aucun tour (ADR-122) | `combat_controller_test.dart` : le groupe de `:979` |
| Les phases | `phase_rules_test.dart` : « un coup mortel ne fait pas passer » (`:60`), « rien ne recule… » (`:70`) ; `combat_controller_test.dart` : « le Feu en debut de phase ennemie fait passer… » (`:2176`) |
| L'invocation | `summon_test.dart` : « B182 : premier a droite… » (`:183`), invariants 2, 3 et 5 (`:249`, `:261`, `:321`) |
| Les acteurs de la phase | `enemy_phase_sequence_test.dart` : « un ennemi entre apres le premier pas n agit pas » (`:129`), « un renfort tire par les statuts… » (`:156`) |
| Les soutiens | `support_rules_test.dart` : « le plus fort… » (`:62`), « settle : une cible vivante reste… » (`:157`) |
| L'Armure d'un tour, l'élan, le Gel | `combat_controller_test.dart` : `:685`, « gele au tour de l elan… » (`:2446`), « l ennemi gele ne resout rien… » (`:891`) |
| Les valeurs des 34 ennemis livrés | `enemy_effect_family_test.dart` : « famille PV… » (`:51`), « a m = 1 et k = 0… » (`:398`) ; `test/encounter_system_test.dart` : « le m d un noeud… » (`:243`) |
| La récompense du nœud | `test/encounter_system_test.dart` : « l XP d une composition vaut la recompense du noeud… » (`:540`) |
| L'arc sans boss | `arc_layout_test.dart` : « deux Orcs voisins se touchent… » (`:55`) |
| La carte, la sauvegarde | `map_generator_test.dart` : « quotas are balanced and respected » (`:133`) ; `save_service_test.dart` : « save then load round-trips… » (`:81`) |
| Un ennemi sans phase | `enemy_phase_data_test.dart` : « sans phases, l ennemi d aujourd hui » (`:325`) |

**Les règles réécrites, et elles seules** : `map_generator_test.dart:18` (« carry no boss enemy ») et `summon_test.dart:442` (le drapeau de boss du combat), tâches 1 et 2 ; `test/encounter_system_test.dart:877` et la moitié `boss_liche` de `:1003`, tâche 1 ; la ligne « armor en second » d'`enemy_intent_test.dart:1094`, tâche 6 ; son `hasLength(2)` de `:1799`, si le Festin est une ligne `ally`, tâche 5. En partie 2, avec le repli : les moitiés « boss » de `test/encounter_system_test.dart:243` et `:1003`, et les clés `boss` qu'`encounter_rules_data_test.dart` exige.

## 4. Les risques

1. **Le passage de la Mère** (la tâche à risque) : petits tués, gelés, éclos ou pondus entre le seuil et le repas. → **Tâche 5**, revue, sa table de cas avant le code.
2. **Une entrée perdue ou doublée** : le slime naît dans le réglage de l'état, où chaque écriture repasse. → **Tâche 3**.
3. **Un « annulé » effacé** par l'écriture qui ouvre la phase et met l'Armure à 0, parfois au pas d'une marque. → **Tâche 6**.
4. **La barre loin du sprite** : survol, fiche, tiroir et infobulle supposent une pile sur la tête ; aucun test d'écran. → **Tâche 7**, revue, puis les tests manuels.

## 5. Les tâches — partie 1

Chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert, après `rm -rf build/unit_test_assets` ; jamais `dart format`. Tests avant le code, sur des fixtures : aucun boss dans `assets/data/`, aucun chiffre livré affirmé. Chaque clé neuve est refusée hors format, l'ennemi nommé, et gardée par `withTraits` et `withSummon`. **Dans toute la partie 1, un nœud de boss joue le repli** (A5). Revue propre : **tâches 5 et 7**. « Vérification » : `flutter test` sur les fichiers nommés, `test/unit/<nom>_test.dart`, avant la suite entière.

### Tâche 1 — La réserve, le tirage, la carte sauvegardée

- **Fichiers** : `enemy_data.dart`, `map_node.dart`, `encounter_system.dart`, `game_data_service.dart`, `map_generator_service.dart`, `map_content_placer.dart`, `run_controller.dart`, `map_progression_manager.dart`, `combat_controller.dart`, `game_screen.dart`.
- **Comportement** : A1 à A5. Le boss du nœud ouvre seul le combat, avec toute la récompense ; sans registre chargé, `bossId` reste nul.
- **Tests** : lieu inconnu, `tier` sur un boss : refusés ; ni boss ni `summonedOnly` tiré au combat, à l'élite ou au repli ; trois boss, trois nœuds, trois ids ; deux boss, aucun oublié ; un nouvel acte retire ; `bossId` fait l'aller-retour de la sauvegarde, nul et inconnu compris.
- **Vérification** : `map_generator`, `map_content_placer`, `save_service`, `run_state_persistence`, `real_bundle_load`, et `test/encounter_system_test.dart`.

### Tâche 2 — La courbe et les valeurs des petits

- **Fichiers** : `encounters.json`, `encounter_rules_data.dart`, `enemy_instance.dart`, `encounter_system.dart`, `combat_controller.dart`, et le modèle neuf des valeurs propres (A8).
- **Comportement** : A6 à A10. L'invocation d'intention reste aux valeurs de la fiche.
- **Tests**, exposants et m posés en fixture : PV et Armure à m^e₁, coup à m^e₂, Poison amorti, Gel + k sans décalage d'acte ; la part et le coefficient en un seul arrondi (un cas où deux divergent) ; deux coups de valeurs différentes refusés ; dans un combat de boss, le boss rompt à 6 et son petit à 3, au rang ordinaire.
- **Vérification** : `enemy_effect_family`, `encounter_rules_data`, `summon`, `charge_rules`, `combat_controller`, et `test/encounter_system_test.dart`.

### Tâche 3 — La phase qui fait entrer un ennemi

- **Fichiers** : `enemy_phase_data.dart`, `enemy_data.dart`, `game_data_service.dart` (`resolveSummons`), `phase_rules.dart`, `combat_controller.dart`, `combat_state.dart`, `turn_phase_manager.dart`, `strategies.dart`, `effect_resolver.dart`, `state_sync_system.dart` ; pour A37, `status_readout.dart`, `enemy_sheet_view.dart`, `enemy_card.dart`.
- **Comportement** : A18 à A21, A37. Une seule écriture : meute et cibles se recomptent après l'entrant.
- **Tests** : une encoche, un entrant, sa place B182, son `summonerId` ; deux encoches, deux entrants dans l'ordre, d'espèces différentes ; coup mortel, aucun ; deux coups, franchir puis tuer, l'entrant reste et la victoire attend ; la même écriture rejouée n'en ajoute pas ; six ennemis, aucun ; passé par le Feu, l'entrant n'agit pas et garde son annonce ; entré au tour du joueur, il agit ; héros mort, rien ; né d'une éclaboussure, d'un coup de zone, d'une carte à écho : pleins PV, aucun statut ; un `onEnter` inconnu, ou qui invoque : refusé.
- **Vérification** : `enemy_phase_data`, `phase_rules`, `summon`, `enemy_phase_sequence`, `combat_controller`.

### Tâche 4 — L'éclosion

- **Fichiers** : ceux de la tâche 3, `enemy_instance.dart`, `enemy_intent.dart`, `encounters.json` (une famille par effet neuf), `enemy_effect_strategies.dart`, `enemy_card.dart`, `debug_actions.dart`, et les lecteurs exhaustifs d'un effet neuf : `intent_texts.dart`, `enemy_sheet_view.dart`, un texte minimal que la tâche 6 reprend.
- **Comportement** : A11 à A15, A36.
- **Tests** : posée en phase ennemie, elle éclôt à la fin de la deuxième suivante, et l'éclose agit à la phase d'après ; un Gel, un tour de plus ; la part suit la phase quittée ; id, statuts, charges et `summonerId` gardés, PV pleins ; l'orpheline éclôt ; tuée, ou combat fini, rien ; `afterTurns` avec `below`, non dernière, sans `becomes`, ou `becomes` inconnu ou qui invoque : refusés.
- **Vérification** : les mêmes, `enemy_intent`, `encounter_rules_data`.

### Tâche 5 — La Ponte sautée, le Festin, la colère (à risque, revue)

- **Fichiers** : ceux de la tâche 4, sauf `enemy_card.dart` ; `support_rules.dart`, `pack_rules.dart`, `combat_tally.dart`. `resolveSummons` exige aussi le pluriel d'un invoqué sous `skipUnless` (`game_data_service.dart:323-324`).
- **Comportement** : A16, A17, A22 à A27.
- **Tests**, une table de cas écrite d'abord, jouée par le contrôleur :
  1. un petit vivant : l'annoncée se joue, Festin, puis Ponte ; aucun : l'annoncée, Morsure furieuse, puis Ponte ;
  2. le dernier petit meurt entre le passage et l'annonce : colère ; la Ponte annoncée au passage pond en pleine colère : la colère reste ;
  3. Festin annoncé, la proie meurt, un autre vit : il est mangé, aux PV qu'il a ; tous meurent, par une carte ou par le Feu : tour perdu, colère ;
  4. gelée au Festin, petits vivants ou morts : ni repas ni colère, Ponte ;
  5. une carte de zone qui franchit le seuil et tue le dernier petit : même annonce dans les deux ordres du plateau ;
  6. l'œuf au dernier tour est mangé avant d'éclore, gelé ou non ; un petit gelé se mange ; une proie orpheline ou d'un autre lanceur n'est jamais visée ;
  7. le soin borné aux PV max ne ramène pas la phase ; la proie ne rapporte rien, n'agit pas si elle suit la Mère, et n'est pas un dégât du héros au journal ; une seule fois par combat ;
  8. deux petits : la Ponte est sautée ; un seul : elle part, après un Festin compris ; liste toute conditionnelle : refusée.
- **Vérification** : les mêmes, `support_rules`, `pack_rules`, `enemy_effect_resolver`.

### Tâche 6 — Le coup annulé, le coup qui couvre, leur lecture

- **Fichiers** : `enemy_intent.dart`, `enemy_instance.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `enemy_action.dart`, `intent_texts.dart`, `model_extensions.dart`, `status_readout.dart`, `enemy_sheet_view.dart`, `entity_descriptor.dart`, les deux ARB.
- **Comportement** : A28 à A30, A38, A39, A42 (l'éditeur) ; B315 ; les textes du §2.6 pour les mécanismes des tâches 3 à 6.
- **Tests** : Armure entamée, il part ; à 0, non, et le pas avance ; héros marqué, même résultat ; le Feu et le Poison de la phase n'annulent rien ; perforation totale, il part ; gelé au tour de l'Armure, annulé ; gelé au tour du coup, perdu une fois ; Armure brisée et seuil franchi du même coup, annulé puis la liste neuve ; seuil franchi par le Feu de la phase, il part ; un coup et son Armure se résolvent dans l'ordre et à leur famille ; l'éditeur relit chaque clé neuve.
- **Vérification** : `enemy_intent`, `combat_controller`, `enemy_phase_sequence`, `enemy_effect_resolver`, et `test/unit/content_editor`.

### Tâche 7 — Le boss au centre et sa barre (revue)

- **Fichiers** : `arc_layout.dart`, `layout_system.dart`, `ornament_layout.dart`, `hud_layout.dart`, `enemy_card.dart`, `enemy_crest.dart`, `combat_health_bar.dart`, `status_drawer.dart`, `state_sync_system.dart` (la marque exigée, `:199-206`), `heros_draft_game.dart`.
- **Comportement** : A31 à A35. Une encoche sous le texte des PV ne garde que sa pointe (B309). La barre passe sous la fiche et les bannières, et suit le gel, la mort et l'inspection du boss.
- **Tests** : aucun neuf (§6.5) ; l'arc sans boss reste vert. Au cahier manuel : chaque boss en 16:9, 4:3 et 21:9, avec quatre statuts.
- **Vérification** : la suite entière ; une capture du jeu par ratio, sur un boss de fixture, hors du commit.

### Tâche 8 — La carte et les outils

- **Fichiers** : `map_node_widget.dart`, `map_legend.dart`, `tutorial_node_types_widget.dart`, `tutorial_data.dart`, les deux ARB, `enemy_data.dart` (`headPath`), `entity_descriptor.dart`, `debug_actions.dart`, `debug_run_tab.dart`, `debug_combat_tab.dart`, `encounter_record.dart`.
- **Comportement** : A40, A41, A43, A44 ; B314. Sans `bossId`, le nœud garde son icône d'aujourd'hui.
- **Tests** : choisir un boss l'écrit sur les trois nœuds, rien hors d'une run debug ; le bouton de seuil saute la sœur ; un boss sans `headPath` refusé ; l'événement `encounter` d'un boss, sans tier.
- **Vérification** : `debug_actions`, `enemy_phase_data`, `test/unit/journal`, `test/unit/content_editor` ; `python -m unittest discover tool/run_journal`.

## 6. Les options écartées

- **A1** : garder le préfixe `boss_` : il ne dit pas le biome.
- **A4** : tirer à l'entrée du nœud : la tête doit se voir dès la carte (B306).
- **A7** : garder le décalage de 3 actes pour k : + 1 Gel dès l'acte 3, que B307 ne compte pas.
- **A19** : faire entrer le slime au nettoyage des morts : une encoche sans mort n'y passe pas.
- **A25** : choisir à l'annonce seulement : ni cri ni icône au passage (`mere_seuil.png`).
- **A26** : la colère dès la mort du dernier petit : elle l'emporterait sur le Gel, contre B312.
- **A28** : lire l'Armure quand il agit : elle est toujours à 0 en phase ennemie (B168).
- **B312** : la colère l'emporte ; elle amendait B311.
- **B313** : ⚡ puis ❄️, l'élément parti ; il se lirait comme une charge posée sur le Roi.
- **B314** : 70 px et 20 %, comme tout nœud ; 84 px, 50 % puis pleine.
- **B315** : le même texte et « 0 » ; la pastille seule.
- **B316** à **B318** : le slime subit la suite de la carte ; le rang d'élite du nœud ; l'araignée naît sans statut.
