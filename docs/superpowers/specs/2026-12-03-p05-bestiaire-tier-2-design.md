# P-05 vague 5 — le tier 2 : plusieurs coups, l'invocation et la meute, le perce-armure, le choix d'intention, sept ennemis — Conception

Date : 2026-12-03
Statut : **Conception** — vague 5 du chantier du bestiaire (`0.6.5`), branche `feat/v0.6.5-bestiaire-tier-2`

Chantier ROADMAP : **P-05** « Bestiaire ». Les décisions font foi dans le
[cadrage du bestiaire](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1 (B1 à B179, dont §1.16,
B164 à B179, les réponses du 03/12 aux prérequis de cette vague) ; la fiche de la vague est
[`docs/chantiers/chantier_bestiaire/vague_5_tier_2.md`](../../chantiers/chantier_bestiaire/vague_5_tier_2.md) ; les maquettes tranchées sont
la [page des prérequis](../../presentations/2026-12-03_vague_5_prerequis/index.html) (Q1a à Q3m). Le socle est la
[spec du langage des intentions](2026-11-27-p05-langage-des-intentions-design.md) et
[ADR-124](../../../.obsidian_vault/_adr/ADR-124-le-langage-des-intentions.md), le plateau celle de la
[mise en scène](2026-11-29-p05-mise-en-scene-design.md) et
[ADR-125](../../../.obsidian_vault/_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), le tier 1 la
[spec de la vague 4](2026-12-01-p05-bestiaire-tier-1-design.md) et
[ADR-127](../../../.obsidian_vault/_adr/ADR-127-les-mecanismes-du-tier-1.md) ; la règle d'un combat fini est
[ADR-122](../../../.obsidian_vault/_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md). La méthode est celle du
[fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md),
§3 à §6, lu pour ce chantier ([README du chantier](../../chantiers/chantier_bestiaire/README.md), en tête).

> **Ce que le lot livre, en une phrase.** Une attaque peut porter **plusieurs coups**, résolus un à un ; un ennemi peut
> **briser l'armure** du héros sans toucher ses PV ; **Faiblesse et Vulnérable** se posent sur le héros comme le Poison ;
> un statut **vieillit à la fin du tour de son porteur**, et l'armure d'un ennemi retombe au début du sien ; un ennemi
> peut **invoquer** un ennemi du bestiaire, marqué d'invoqué — ni récompense, ni effet de mort —, à ses côtés, dans une
> place réservée ; un **trait de meute** donne de la Puissance tant que le lien vit ; une intention peut se **tirer au
> hasard** ou **sous condition** ; et sept ennemis entrent au tier 2, dont le Rat alpha et ses rats, avec leurs sprites.

Toute référence `fichier:ligne` de ce document a été lue le 2026-12-03 sur la branche à `e6c06af2`. La suite compte
**2337 tests** (chiffre de l'orchestrateur, non relancé ici), à re-mesurer au début de chaque plan.

**Les dix points de la fiche** (« La spec doit fixer »), et ce que la vague y ajoute :

| # | Point | Où |
|:---:|:---|:---|
| 1 | L'invocation, le marqueur d'invoqué, la meute qui compte pour deux places, le second alpha en réserve, l'invocation écrite pour toute famille | A14 à A22, §4.2, §5.4 |
| 2 | L'aura et le lien de meute ; ce qu'un rat libre n'y gagne pas | A23 à A25, §4.4, §5.5 |
| 3 | Le perce-armure : détruire, sa place dans le calcul, ce que la rune du héros en garde | A6 à A8, §5.2 |
| 4 | Plusieurs coups, chacun résolu à part | A1 à A5, §5.1 |
| 5 | Le choix d'intention : le tirage pondéré, la condition, ce que le panneau annonce | A26 à A29, §4.3, §5.6 |
| 6 | La durée d'un statut (B167) et l'armure d'un ennemi qui retombe (B168) | A11 à A13, §5.3 |
| 7 | Les ennemis : fichiers, sprites, valeurs, textes FR et EN ; le Squelette qui prend la Faiblesse | A31, A35, §4.6 |
| 8 | Ce que le joueur lit : l'invocation annoncée, l'aura et sa source, l'armure détruite, l'intention choisie | §6 |
| 9 | Les outils : l'éditeur de contenu, le menu de debug | §7 |
| 10 | Les tests (ADR-113) | §9 |
| + | Le prix de chaque ennemi par B130 et B179, calcul compris ; l'export des sept sprites ; `sync_assets` | §4.7, §4.8 |

---

## 1. Décisions

### 1.1. Les décisions acquises que le lot livre

| # | Ce que le lot en livre | Où |
|:---|:---|:---|
| **B164** | Sept ennemis au tier 2 : le Rat alpha, le Squelette repris, le Zombie enragé, le Loup des ombres, le Voleur des cryptes, le Golem d'argile, la Harpie | §4.6 |
| **B2, B131, B165** | Les familles et leurs signatures : Rat la meute ; Squelette la Faiblesse ; Zombie la contagion (du Poison à chaque coup) ; Loup la curée (plusieurs coups) ; Voleur briser l'armure ; Golem l'Armure ; Harpie le Vulnérable | §4.6 |
| **B48, B52** | Le Squelette évolue avec le tier 2 et reçoit son sprite neuf (`H7`) | §4.6, §4.8 |
| **B166, B70, B68** | Le choix d'intention : le Rat alpha porte la condition, le Loup le tirage pondéré ; une condition ne lit que l'état des ennemis, au tirage ; le cycle fixe reste le défaut | A26 à A28, §5.6 |
| **B167** | Un statut vieillit à la fin du tour de son porteur ; le Poison et les régénérations restent au début du tour | A11, §5.3 |
| **B168** | L'armure d'un ennemi retombe à 0 au début de son tour, comme celle du héros au sien | A12, A13, §5.3 |
| **B169** | « Brise-armure N » retire jusqu'à N d'armure au héros, et rien d'autre ; ignorer l'armure reste aux chevaliers ; la rune `piercing` ne change pas | A6 à A8, §5.2 |
| **B170, B54** | Une attaque en plusieurs coups, chaque coup à part, se lit « 3×2 », l'icône suit le total, la Puissance s'ajoute à chaque coup | A1 à A5, §5.1, §6.1 |
| **B171** | Une intention tirée ou conditionnelle s'annonce comme toute intention, sans marque ; la fiche dit sa règle ; une intention annoncée ne change plus | A29, §6.4, P1 |
| **B172** | L'invocation s'annonce un tour avant, pastille « Invocation +N » ; l'infobulle dit combien d'invoqués l'ennemi a déjà | A30, §6.1, §6.2 |
| **B173** | L'invoqué agit au tour ennemi suivant, entre avec le premier pas de son cycle annoncé, ne saute aucun pas | A21, §5.4 |
| **B174, B21, B30, B19** (à l'écran **B104**) | L'alpha prend 2 places dès son entrée ; la place de ses rats est réservée ; un seul chef de meute à l'écran, le second attend en réserve ; la réserve en file, inchangée ; sur l'arc, rien n'est réservé, les voisins glissent | A18, §5.4 |
| **B175, B23, B25, B130** | Le prix de l'alpha compte sa meute pleine ; invoquer prend l'action ; un rat tué se réinvoque au même prix ; un invoqué ne rapporte rien ; XP et or tirés du prix | A19, §4.7 |
| **B176, B22, B29, B24** | Le lien de meute : +1 Puissance à l'alpha par rat invoqué vivant, +1 à chaque rat invoqué tant que son alpha vit ; un rat libre n'y entre pas ; à la mort de l'alpha, ses rats restent, sans bonus | A23, §5.5 |
| **B177, B136, B142** | Le trait « Meute » 🐾 en tête des statuts, sa Puissance du moment en vert ; la section « Traits » de la fiche explique le lien | A25, §6.3, §6.4 |
| **B178** | Le marqueur d'invoqué : ni récompense, ni *Frénésie*, ni relique « à chaque ennemi abattu » ; la fiche le dit ; il compte parmi les vivants ; la règle vaut pour toute invocation | A17, §5.4, §6.4 |
| **B179, B129, B53** | Les valeurs du tier 2 à l'acte 1, niveau 1 ; 10 % de critique, 20 % pour le Loup | §4.6, §4.7 |
| **B18, B20, B26, B27, B50** | Le Rat alpha, tier 2 ; ses rats sont des Rats du bestiaire, placés de part et d'autre de lui ; l'invocation vaut pour toute famille (le Nécromancien du tier 3 invoquera le Squelette) ; la meute vient avec le tier 2 | A14, A20, §4.6 |
| **B6, B10, B31** | Une pastille par effet, à la couleur de son statut ; une infobulle par intention, une phrase ; la flèche violette de la Puissance | §6.1, §6.2 |
| **B56** | Le « +1 » reste reporté : aucune intention du tier 2 n'a trois effets | §2 |
| **B46, B51, B65** | Un mécanisme se construit avec l'ennemi qui s'en sert ; les sept sprites sont livrés (prérequis 2 rempli) | §2, §4.8 |
| **B58** | +6, une fois, au prix d'un ennemi qui porte un effet | §4.7 |
| **B99 à B117** (dont **B103, B104, B106, B107, B108, B113**) | L'arc, les statuts en icônes, la fiche qui s'agrandit, les pastilles au-dessus de la barre : rien ne change, hors l'ordre des cartes sur l'arc qui suit celui des ennemis (A20) | A20, §6 |
| **B184** (amende **B104**) | Tranchée par le propriétaire le 04/12, aux tests de la vague, après la livraison : quand deux voisins se touchent sur l'arc, l'arc garde ses bords et ses écarts s'ajustent ; le côte à côte ne vient que si même l'arc ajusté ne tient plus. Un rat invoqué ne range plus tout le groupe au centre | `arc_layout.dart` |
| **B138 à B140, B142 à B145** | Lus et tenus : l'esquive et la riposte ne concernent que les coups du héros, que ce lot ne touche pas | — |
| **B141** | Bornée à `0.6.4` (« en `0.6.4` ») : le nom propre d'une intention du tier 2 n'est pas une décision acquise — **P1, tranchée par B180** | P1, §6.2, §6.4 |

Lues et tenues sans être changées : **B60** (un tier tous les cinq actes, `maxTierAuthored` à 3), **B64** (la difficulté
reportée : l'échelle d'une valeur hors dégâts, le prix d'un effet et d'une invocation s'y réexaminent ; jusque-là, l'état
transitoire `0.6.4 → 0.6.6` du README §3), **B43** caduque pour le sprite (le Rat alpha repart de zéro).

### 1.2. Les arbitrages

Classe T sauf mention, passés par l'arbre de l'orchestration §5 (le cadrage et B1 à B179 tiennent lieu du brainstorm et
de D1 à D76 ; les filtres 2 et 3 sont sans objet). **« Visible »** marque ce qu'une décision B confie nommément à la spec
(icônes, couleurs, textes, noms anglais, ids) : le propriétaire le lit au test.

**Plusieurs coups**

**A1 — `hits` s'admet sur un `damage` vers le héros, et nulle part ailleurs** *(filtre 1 : B54, B170 ; puis 5)*.
C'est la clé des cartes (`card_data.dart:155`, refusée hors d'un `damage` par `CardEffect.fromJson`, `:178-192`) : un
seul langage (B1). Elle rejoint les clés admises d'un effet d'ennemi (`enemy_intent.dart:180-186`, qui la refusent
aujourd'hui). `"hits": 2` sur le Loup ; absente, un coup.

**A2 — Le plancher de la valeur effective ne vaut que pour un coup unique** *(filtre 1 : B170, B179)*. `effectiveEffect`
rend aujourd'hui `max(M', arrondi(v × M / dégâts de base) + (M' − M))` (`enemy_instance.dart:41-52`) : un coup de 3 d'un
Loup à 6 de base vaudrait 6, et « 3×2 » deviendrait « 6×2 ». Sur un coup multiple, chaque coup vaut
`arrondi(v × M / dégâts de base) + bonus de combat`, sans plancher ; B170 (« la Puissance s'ajoute à chaque coup ») et la
valeur de B179 (3×2) ne tiennent que comme cela. Le coup unique garde sa règle.

**A3 — Chaque coup se résout à part, dans la stratégie du coup** *(filtre 1 : B54 ; puis 4)*. `StrikeHeroStrategy`
(`enemy_effect_strategies.dart:19-39`) boucle sur `hits` : par coup, `DamagePipeline.calculate` (Faiblesse de l'ennemi,
critique tiré, Vulnérable du héros), `ChargeRules.noteHit` (la Foudre), `RunController.takeDamage` (l'armure, puis
*Ferveur*, `run_controller.dart:474-492`) ; `EnemyStrike.hpLost` additionne les PV perdus. La boucle s'arrête quand le
héros tombe. *Ferveur* part donc à chaque coup que l'armure encaisse.

**A4 — Aucun complément ne suit un coup multiple en `0.6.5`** *(filtre 7 ; B46)*. Aucun ennemi du tier 2 n'en écrit ;
le refus au chargement évite d'avoir à dire ce qu'un vol de vie ou un larcin lit après deux coups. Il se lève avec le
premier ennemi qui en a l'usage.

**A5 — La pastille « 3×2 »** *(visible ; filtre 1 : B170)*. La valeur est « coup×coups », l'écriture des cartes
(`card_compact_description.dart:72-74`) ; l'icône et la couleur sont celles du palier du total, `IntentKind.ofDamage`
(`enemy_intent.dart:294-295`) lu sur `valeur × coups` : 3×2 → l'éclair rose d'Attaque. Le libellé de l'infobulle est
« Attaque : 3×2 », la phrase dit le nombre de coups et les dégâts par coup (§6.2).

**Le perce-armure**

**A6 — « Brise-armure » est une ligne neuve de la table, `break_armor` vers le héros, en tête, payante** *(filtre 1 :
B169, B179 « le Voleur paie le +6 » ; puis 4)*. Sa stratégie retire `min(N, armure)` à l'armure du héros par
`updateHeroStats`, et rien d'autre : ni `DamagePipeline` (pas de critique, ni Faiblesse, ni Vulnérable), ni
`takeDamage` (pas de *Ferveur*, qui lit un coup encaissé), ni `noteHit`. Sans armure, elle ne fait rien. Sa valeur est
celle du fichier : `effectiveEffect` ne met à l'échelle que `damage` (A7 de la vague 3) — voir **P2**.

**A7 — Ce que le joueur lit d'un Brise-armure** *(visible ; filtre 1 : B169 ; puis 6)*. Pastille `remove_moderator`
en `deepOrangeAccent` (`0xFFFF6E40`), la proposition de la maquette, valeur nue « 8 » (un retrait, non un gain) ;
libellé « Brise-armure : 8 ». La couleur chaude range l'effet parmi les gestes hostiles, et le bouclier barré se
distingue du Vulnérable, de même couleur mais d'une autre icône et toujours second, derrière un coup. Sa mise en scène
— la ruée et le son d'attaque (`EnemyActionCue.strike`), le « −8 » bleu au bouclier qui vient sans code du diff des stats
du héros (`combat_entity.dart:671-681`) — est un choix que rien ne confie à la spec : **(B183)**.

**A8 — « Ignorer l'armure » n'est pas construit ; la rune `piercing` et le chemin des dégâts du héros ne changent pas**
*(filtre 1 : B169 ; puis 7)*. `StrikeHeroStrategy` n'en transmet aucun (`enemy_effect_strategies.dart:36`), alors que
`EntityStats.takeDamage` sait percer (`entity_stats.dart:230-261`) : c'est la couture des chevaliers, notée au compte
rendu pour leur vague.

**Faiblesse et Vulnérable**

**A9 — La ligne des statuts posés sur le héros s'étend à la Faiblesse et au Vulnérable** *(filtres 4, 5)*. La ligne
du Poison (`enemy_intent.dart:146-153`) admet `{poison, weakness, vulnerable}`, durée exigée, payante : même forme, même
lecteur (`IntentFollow.afflict`), même stratégie (`ApplyStatusStrategy`). La riposte, qui lit les lignes de statut vers
le héros (`enemy_trait.dart:111-116`), les admet du même coup ; aucun ennemi ne s'en sert.

**A10 — Leurs pastilles prennent l'icône et la couleur du statut** *(visible ; filtre 1 : B6 « à la couleur de son
statut » ; A15 de la vague 4)*. Faiblesse : `trending_down_rounded`, `purpleAccent` ; Vulnérable : `gps_fixed_rounded`,
`deepOrangeAccent` — celles de `effect_icons.json:13-14`, que la languette du héros montrera une fois le statut posé.
Les teintes claires de la maquette (`deepPurpleAccent[100]`, `redAccent[100]`) feraient deux couleurs pour un statut.

**La durée d'un statut et l'armure qui retombe**

**A11 — Où un statut vieillit** *(filtre 1 : B167 ; puis 5)*. Les statuts se partagent en deux familles, déclarées une
fois : les **périodiques** (le Poison et les quatre régénérations : `poison`, `might_regen`, `armor_regen`, `mana_regen`,
`hp_regen`) agissent et vieillissent au début du tour de leur porteur, comme aujourd'hui ; **tous les autres** vieillissent
à la fin de son tour — le héros dans la fermeture de son tour (`_closePhase(endsPlayerTurn: true)`,
`turn_phase_manager.dart:110-120`), les ennemis dans celle de la phase ennemie, avant le tirage des intentions
(`endEnemyTurn`, `:161-177`). Les charges restent exemptées. La Puissance que crée `might_regen` naît à **2** tours, non
plus 3 : elle était vieillie dans l'appel même qui la créait (`status_effect_processor.dart:50-74`, le commentaire le dit),
et garde ainsi sa durée d'aujourd'hui.

**A12 — L'armure d'un ennemi retombe à 0 dans `startEnemyTurn`, entre `_closePhase(endsPlayerTurn: true)` et la
première vague du Feu** (`turn_phase_manager.dart:118-119`) *(filtre 1 : B168 « comme celle du héros au sien »)*.
Celle du héros retombe au premier pas de son tour, avant reliques et statuts (`run_controller.dart:602-608`) ; celle
de l'ennemi, au premier pas du sien. Le Feu et le Poison de la phase trouvent donc l'ennemi découvert, comme le Poison
trouve le héros.

**A13 — Cette retombée est muette (B183)**. B168 fixe le moment de la retombée, non son affichage ; la spec
l'aligne sur le héros, en appui sur B15 (le voile, jauge de l'armure seule, disparaît à zéro). Le héros ne montre rien
quand son armure retombe (`hero_card.dart:31`, armé par `game_screen.dart:285`) ; un ennemi qui la perd montrerait
« −10 », le son et l'animation d'un coup encaissé (`combat_entity.dart:671-681`). `EnemyCard` reçoit le même drapeau,
armé par `_playEnemyPhase` avant `onStartEnemyTurn` (`heros_draft_game.dart:1243-1252`) et consommé par la mise à jour
suivante ; le voile d'armure (B15) tombe.

**L'invocation**

**A14 — Un effet `summon`, en tête, payant, qui nomme un ennemi du bestiaire** *(filtres 1 : B23, B26, B27 ; puis 4)*.
`{ "type": "summon", "enemyId": "rat", "value": 1, "max": 2, "target": "self" }` : `value` invoqués par lancer, `max`
invoqués vivants au plus. `enemyId` et `max` ne s'admettent que sur `summon` et vivent sur `EnemyEffect`, non sur
`CardEffect` : le chemin du héros ne bouge pas, et la forme reste celle qu'une carte pourrait reprendre (cadrage §2).
Tous les `summon` d'un ennemi nomment le même `enemyId` et le même `max`.

**A15 — L'invoqué se résout au chargement** *(filtre 5)*. Après les ennemis, `loadGameDataRegistry` relie chaque
invocation à l'`EnemyData` qu'elle nomme et lève par `loader.fault` un id inconnu ou un invoqué qui invoque lui-même —
le précédent de `tierMarkFaults` (`game_data_service.dart:196`). L'invocateur en garde une copie résolue, `EnemyData.summon`
(l'invoqué et `max`), qu'aucun fichier n'écrit : la composition, le prix et l'empreinte la lisent sans registre.
`EnemyData.fromJson` ne refuse aujourd'hui aucune clé de racine (`enemy_data.dart:95-165`) : il refuse désormais `summon`
à la racine d'un `enemy.json`, le champ étant résolu, non écrit ; l'aller-retour JSON de l'instance le porte à part
(§8).

**A16 — L'invoqué prend l'échelle de son combat** *(filtre 1 : B26 « un ennemi du bestiaire »)*. Il naît par
`CombatController.scaledEnemy` (`combat_controller.dart:168-207`) avec le niveau d'ennemi, l'acte et le type de nœud du
combat, que `CombatState` garde dès `initializeCombat` (aujourd'hui des variables locales, `:66-91`).

**A17 — Le marqueur est `EnemyInstance.summonerId`, l'id de l'instance qui l'a invoqué** *(filtre 1 : B25, B178)*.
`cleanDeadEnemies` (`combat_controller.dart:427-474`) n'appelle pas `onEnemyKilled` pour un invoqué (`:438`) et ne
l'ajoute pas à `defeatedEnemies` (`:468`), dont `RewardController.handleVictory` tire XP et or
(`reward_controller.dart:102-130`) : l'exclusion se fait à la source, une fois. Un invoqué reste dans `state.enemies` :
il retient la victoire (`:462`) et compte pour `ScaleSource.enemiesAlive` (`effect_resolver.dart:271-272`). Le
rappel `onEnemyKilled` de Flame (`heros_draft_game.dart:296`) n'est jamais appelé : rien à garder de ce côté.

**A18 — L'empreinte d'un invocateur** *(filtre 1 : B21, B30, B174, B19)*. À la composition et sur le plateau, un
invocateur compte `place + max × place de l'invoqué` places et `1 + max` ennemis (l'alpha : 2 places, 3 ennemis) ; un
invoqué dont l'invocateur vit compte 0 ; un invoqué orphelin compte sa place et 1. `fitsOnBoard` refuse en outre un
second chef de meute — un invocateur qui porte le trait `pack` — tant qu'un premier vit (B30 : « un seul chef de meute
à l'écran ») : il attend en réserve, et la file reste stricte (`encounter_system.dart:184-212`). La règle est bornée à
la meute en `0.6.5` ; celle d'un invocateur sans meute (le Nécromancien du tier 3) se fixera avec lui. La composition
borne les places tirées par cette empreinte (`:311-331`). Une seule règle, lue par l'ouverture, la réserve et la
composition.

**A19 — Le prix d'un invocateur compte ses invoqués pleins** *(filtre 1 : B175, B58, B130)*. `calculateCombatRating`
(`encounter_system.dart:214-249`) rend `prix propre + max × prix de l'invoqué`, l'un et l'autre aux mêmes multiplicateurs
du combat ; le prix propre se multiplie par la place de l'invocateur (1), non par son empreinte. Le +6 se paie une fois,
sur le prix propre.

**A20 — L'invoqué entre à côté de son invocateur, et Flame suit l'ordre de l'état** *(filtre 1 : B18, B174 ; puis 6)*.
Dans `state.enemies`, il s'insère contre son invocateur, du côté où celui-ci a le moins d'invoqués ; à égalité, à droite
**(B182)**. Aujourd'hui Flame ajoute toute carte neuve en fin de liste (`state_sync_system.dart:174`) et place
l'arc dans l'ordre de ses cartes (`layout_system.dart:51-60`) : `StateSyncSystem` réordonne `game.enemyCards` sur
l'ordre de `state.enemies` avant `repositionEnemies` (`:182`). Les cartes en mort différée (`isPendingDeath`,
`:112-118`), encore dans `game.enemyCards` sans être dans l'état, gardent leur place relative, hors du calcul de l'ordre.
Le voisinage du Feu, qui suit l'ordre de l'état
(`charge_rules.dart:214-228`), devient celui que le joueur voit.

**A21 — Un ennemi entré après le premier pas de la phase garde son intention** *(filtre 1 : B173 ; puis 4)*.
`enemyActions` fige déjà ses acteurs au premier pas (`turn_phase_manager.dart:210-227`) ; `endEnemyTurn` tire ensuite
l'intention de tous (`:166-168`), et l'invoqué sauterait son premier pas. La liste figée s'écrit dans `CombatState`
(`phaseActorIds`) ; `endEnemyTurn` ne tire que pour ces ennemis, puis l'efface ; nulle (un test qui n'a pas joué la
phase), elle tire pour tous, comme aujourd'hui. La règle couvre l'invoqué comme un entrant de la réserve venu en cours
de phase, ce qu'aucun chemin d'aujourd'hui n'atteint.

**A22 — Les gardes de l'invocation** *(filtre 1 : ADR-122, B171, B174)*. Une invocation ne fait rien si l'invocateur a
déjà `max` invoqués vivants ou si six ennemis sont sur le plateau (le debug peut y mettre six ennemis d'une place,
`debug_actions.dart:225`, `:234`) — deux gardes que `can_summon` lit aussi (A27) ; elle n'arrive jamais après la fin
du combat ou la mort du héros, `enemyActions` s'arrêtant avant (`turn_phase_manager.dart:219`). L'intention annoncée
ne change pas (B171) : elle se lance, et se garde.

**L'aura**

**A23 — Le lien de meute est un trait `pack`, et sa Puissance un champ calculé de l'instance** *(filtres 1 : B176,
B177 ; puis 4)*. L'alpha porte `{ "type": "pack", "value": 1 }`. À l'invocation, l'instance de l'invoqué reçoit le trait
de son invocateur (`EnemyData.withTraits`, `enemy_data.dart:62-79`) : un rat libre ne l'a pas (B177). Une seule règle
pure, `PackRules.refresh`, écrit sur chaque instance trois champs calculés, côte à côte : `auraMight` (l'invocateur qui
porte le trait, `value × ses invoqués vivants` ; l'invoqué qui le porte, `value` si son invocateur vit, 0 sinon, B24),
`livingSummons` (les invoqués vivants dont il est l'invocateur, lus par `summonerId`) et `packRole` (chef, membre ou
orphelin ; nul hors meute). Chaque écrivain de la liste des ennemis la relance : l'ouverture, les morts et la réserve,
l'invocation, et au debug `spawnEnemy` et `setTraitChance` (A24). Les lecteurs lisent l'instance, jamais la donnée :
l'infobulle reçoit le compte (`IntentTexts.explanation` ne reçoit aujourd'hui que l'intention et le nom,
`intent_texts.dart:127-133`) ; la fiche le lit sur l'instance qu'elle reçoit déjà (`enemy_sheet_view.dart:60-65`) ;
`StatusReadout.ofTraits`, qui ne reçoit que `data.traits` (`status_readout.dart:198-203`), reçoit l'instance
(`enemy_card.dart:224-229`, `enemy_sheet_view.dart:92`). `effectiveEffect` ajoute `auraMight` au bonus de combat (et au
plancher du coup unique), la fiche lit `EnemyInstance.effectiveMight` au lieu de `stats.effectiveMight`
(`enemy_sheet_view.dart:78`). Ni statut, ni « ⚡ » parmi les bonus : la Puissance de meute ne s'affiche qu'une fois, par
son trait. Le mécanisme #12 du catalogue, l'aura (un bonus en donnée qui dépend des alliés vivants), est livré sous sa
seule forme `pack` (B46) : une aura de soutien — un bonus qu'un ennemi porte à des alliés qu'il n'a pas invoqués —
étendrait la règle de `PackRules` à d'autres cibles que l'invocateur et ses invoqués ; elle n'est pas construite, et le
soutien du Chaman orc (tier 4) relève d'un autre mécanisme, « viser un allié » (#13, B68).

**A24 — Un trait ne porte plus forcément une chance** *(filtre 5)*. `EnemyTrait.chance` est exigée de tous
(`enemy_trait.dart:19`, `:48-51`) ; elle descend sur l'esquive et la riposte, et `pack` porte `value` à la place. Le
debug qui force la chance des traits (`debug_actions.dart:258-277`) ne touche que ceux qui en ont une, et garde le
reste : forcée, elle remplace chaque trait à chance par sa copie et laisse `pack` ; rendue « normale » (`null`), elle ne
reprend plus la donnée du registre telle quelle (`:270-274`), qui ôterait à un rat invoqué le `pack` reçu par
`withTraits`, mais celle-ci augmentée des traits que l'instance a reçus ; puis elle relance `PackRules.refresh` (A23).
L'onglet de debug ne montre ses boutons de chance que pour un ennemi dont un trait en porte une
(`debug_combat_tab.dart:129-147`, qui les montre aujourd'hui dès qu'un trait existe).

**A25 — Ce que le joueur lit de la meute** *(visible ; filtre 1 : B177, B178, B142)*. 🐾 « +N » en tête de la ligne des
statuts, en vert, sur l'alpha et chaque invoqué, N la Puissance du moment : « +0 » pour l'alpha seul (la maquette) comme
pour un rat orphelin, qui reste invoqué. La section « Traits » de la fiche écrit la règle (§6.4). Un invoqué y montre
aussi une entrée « 🔗 Invoqué » qui dit qu'il ne rapporte rien (B178 « sa fiche le dit ») : dans la fiche seulement,
par une entrée à part de `StatusReadout` que seule la fiche lit, hors de l'`ofTraits` de la carte, où une seconde icône prendrait l'une des trois places de la ligne au-dessus de
l'ennemi (B103, B136). L'emoji 🔗, qu'aucun statut ni trait n'emploie, est un choix visible de la spec
**(T visible : le §1.16 du cadrage lui confie les icônes)**. En `0.6.5`, tout invoqué reçoit `pack` : la section
« Traits » d'un invoqué n'existe donc jamais sans trait, et aucune branche ne la fait paraître pour lui seul (B142 :
pas de section sans trait) ; un invoqué sans meute se réglera avec le Nécromancien.

**Le choix d'intention**

**A26 — Deux clés d'intention, `weight` et `when` ; le mode se déduit** *(filtres 1 : B166 ; puis 4, 5)*. Une intention
admet `effects`, et désormais `weight` (un entier ≥ 1) ou `when` (une condition nommée). Toutes les intentions d'un
ennemi portent `weight` (tirage pondéré), ou toutes sauf la dernière portent `when` (la première dont la condition tient,
sinon la dernière), ou aucune ne porte rien (le cycle d'aujourd'hui). Tout mélange est refusé au chargement. Aucun
ennemi existant n'écrit l'une ou l'autre : leur comportement ne change pas.

**A27 — Une condition, `can_summon`** *(filtre 1 : B166 « sur l'état des ennemis »)*. Elle tient si l'intention qui la
porte contient un `summon`, que l'ennemi a moins de `max` invoqués vivants et que le plateau compte moins de six
ennemis (`EncounterSystem.boardEnemies`) — deux états des ennemis, que B166 admet —, lus dans `state.enemies` au moment
du tirage ; sur un plateau plein (le debug seul l'atteint), l'alpha n'annonce donc pas une invocation qui ne ferait
rien. Le tirage a lieu à l'entrée sur le plateau, et à la fin de la phase ennemie. Le nombre n'est pas réécrit dans la condition : il
est celui de l'invocation.

**A28 — Le dé du tirage est un fournisseur Riverpod** *(filtre 5)*. `intentRandomProvider`, un `Provider<Random>` que les
tests remplacent par une graine, sur le précédent de `deckRandomProvider` (`deck_controller.dart:414-416`). `rollIntent`
(`combat_controller.dart:489-496`) le lit en mode pondéré ; `intentStep` ne sert qu'au cycle.

**A29 — La fiche dit la règle d'une intention choisie** *(visible ; filtre 1 : B171)*. Sous la phrase de l'intention,
une ligne : « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3). » ; « Invoque tant qu'il a moins
de deux rats ; sinon, Morsure 6. » — le texte de la maquette acceptée et de B171, les options nommées par la clé de nom
de leur intention, l'invoqué par son pluriel **(B180)**. Chaque option se lit par la valeur effective de
l'instance, comme la pastille (`effectiveEffect`, `enemy_instance.dart:41-52`) : l'alpha avec deux rats dit « sinon,
Morsure 8 », et le palier d'une option suit l'acte. La pastille, elle, ne porte aucune marque.

**Le reste**

**A30 — L'invocation se lit** *(visible ; filtre 1 : B172)*. Pastille `group_add` en `0xFFE040FB` (le violet des bonus
ennemis, celui de la Puissance), valeur « +1 » ; libellé « Invocation : +1 » ; phrase « À son tour, Rat alpha invoquera un
Rat à ses côtés (il en a 0 sur 2). » L'action garde l'animation d'un bonus (`EnemyActionCue.empower`,
`enemy_action.dart:15-23`).

**A31 — Les ids et les noms anglais** *(visible ; filtre 5 : le précédent des slimes, `slime_givre`, `slime_orage`)*.
L'id reprend le nom français sans article ni préposition : `rat_alpha`, `zombie_enrage`, `loup_ombres`,
`voleur_cryptes`, `golem_argile`, `harpie` ; `squelette` ne change pas. Les noms anglais : *Alpha Rat*, *Raging Zombie*,
*Shadow Wolf*, *Crypt Thief*, *Clay Golem*, *Harpy* (§4.6).

**A32 — Les sprites s'exportent comme ceux du tier 1** *(filtre 5 : le plan de la partie 2 de la vague 4)*.
`art_src/tools/export_jeu.py`, calque `Créature` vers `sprite.png` et `Ombre` vers `sprite_shadow.png`, `--taille` à la
taille du canevas source ; puis `dart run tool/sync_assets.dart` (§4.8).

**A33 — Les douze lecteurs de `registry.enemies.first` ne changent pas** *(filtres 7, 8)*. Le chargeur trie par id
(`game_data_loader.dart:123`) ; `araignee_venimeuse` reste en tête devant les six ids neufs. Aucun épinglage dans ce lot :
le point D8 de la vague 4 reste ce qu'il est.

**A34 — Le Squelette sort de la règle de B130, comme l'Orc** *(filtre 1 : B179 « qui garde 50 XP et 15 or »)*. Avec sa
Faiblesse, il vaut 59,1, que B130 paierait 55 XP et 16 or ; il garde 50 et 15, et le test de B130 l'excepte.

**A35 — Le Squelette garde son id, son dossier et ses PV ; il gagne sa Faiblesse et son sprite** *(filtre 1 : B48, B52,
B179)*. Sa première intention devient « Attaque 8 + Faiblesse 1 (1 tour) » ; sa seconde reste « Attaque 10 ».

### 1.3. Les questions laissées ouvertes

**Classe P — quatre, tranchées le 04/12 par le propriétaire, « Tout recommandé » : B180 à B183** (cadrage, §1.17). Les options et les raisons restent ici pour mémoire :

- **P1 — Les noms des intentions, et le texte de la règle de la fiche** (B141, B166, B171, B179). Les tables de B166 et
  B179 écrivent des noms d'intention : « Morsures » et « Croc » (le Loup), « Brise-armure » (le Voleur), « Dague »,
  « Serres », « Coup lourd », « Morsure » (le Zombie) ; B166 fait mordre l'alpha (« sinon il mord »). La maquette
  acceptée de Q3e, celle que B171 tranche, montrait ces noms dans la règle de la fiche : « Choisit au hasard : Morsures
  3×2 (2 chances sur 3) ou Croc 9 (1 sur 3) » ; pour l'alpha, « Invoque tant qu'il a moins de deux rats »
  ([page des prérequis](../../presentations/2026-12-03_vague_5_prerequis/index.html), Q3e). B141, qui laissait la
  morsure de l'Araignée sans nom propre, est bornée à `0.6.4` (« en `0.6.4` ») et garde « la clé de nom d'une intention
  […] prévue par le format, sans lecteur » ; le format d'aujourd'hui la refuse (`enemy_intent.dart:27-33` n'admet
  qu'`effects`). (a) Aucun nom : la règle dit le libellé du genre, « Attaque : 3×2 (2 chances sur 3) ou Attaque : 9 (1
  chance sur 3) » ; (b) une clé de nom bilingue sur l'intention, lue par l'infobulle, la phrase, la fiche et sa règle ;
  (c) la même clé, lue par la seule règle de la fiche : la pastille, l'infobulle et la phrase gardent le libellé du
  genre. **Recommandé : (c)** — c'est ce que la maquette acceptée montrait, et là seulement ; (a) écrirait une règle que
  le propriétaire n'a pas vue, et (b) un nom partout où une intention se lit, que rien n'a montré. La clé : `name_fr` et
  `name_en` sur une intention, optionnelles, ensemble ou pas du tout ; seules les intentions qu'une règle cite les
  portent : celles du Loup (« Morsures » · *Bites*, « Croc » · *Fang*) et la morsure de l'alpha (« Morsure » · *Bite*).
  La « Dague », les « Serres », le « Coup lourd » et la « Morsure » du Zombie, intentions de cycles qu'aucune règle ne
  cite, restent sans clé : un nom sans lecteur. Une option sans nom se dit par le libellé de son genre. Les chances
  s'écrivent comme sur la maquette : « (2 chances sur 3) » pour la première option, « (1 sur 3) » pour les suivantes.
  **Le texte de la règle sous condition** suit B171 : « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » Il
  demande deux choses que rien ne fournit aujourd'hui : le pluriel du nom de l'invoqué, par deux clés de racine
  optionnelles sur le Rat, `name_plural_fr` et `name_plural_en` (« rats » · *rats*), lues par la seule règle, sans repli
  sur le nom singulier (« moins de deux Rat ») : le registre (A15) lève une faute quand l'invoqué d'une intention
  `can_summon` ne les porte pas ; et le nombre en lettres, par un pluriel ICU de la clé ARB (`{max, plural, =1{un} =2{deux} =3{trois} other{{max}}}`).
  **Écart signalé** : « ; sinon, Morsure 6 » est un ajout de la spec — ni B171 ni la maquette ne disaient la seconde
  branche, que la fiche doit pourtant nommer pour dire la règle entière. Sous (a), la règle deviendrait « Invoque tant
  qu'il a moins de deux rats ; sinon : Attaque : 6 », les clés de nom tombant, celles du pluriel restant. « Brise-armure »
  et « Invocation » ne sont pas des noms propres : ce sont des genres, nommés par B169 et B172.
- **P2 — L'échelle d'un Brise-armure.** (a) La valeur écrite à tout acte, comme l'Armure d'un ennemi (A7 de la vague 3) ;
  (b) la mise à l'échelle des dégâts, `v × M / dégâts de base` ; (c) le seul facteur d'acte. **Recommandé : (a)** — une
  règle pour tout effet qui n'est pas un coup, et la refonte de la difficulté (B64) reverra l'échelle des valeurs hors
  dégâts avec celle des doses. À l'acte 10, le Voleur brisera 8 quand sa Dague frappera 15 au niveau 1, 21 au niveau 10 (la mise à l'échelle des dégâts, mesurée pour les maquettes des questions).
- **P3 — Le côté du premier invoqué.** (a) À droite de l'alpha, le second à gauche (la maquette « après l'invocation ») ;
  (b) à gauche, le second à droite (la maquette « pire ») ; (c) du côté le plus près du centre de l'arc. **Recommandé :
  (a)** — c'est la maquette réaliste ; ensuite, le côté le moins garni, si bien qu'un rat réinvoqué reprend la place
  laissée vide (B18).

- **P4 — La mise en scène des coups neufs** (K1, L1, L9, M1). Aucune décision ne confie ces choix visibles à la spec :
  le §1.16 du cadrage ne lui confie que les icônes et les couleurs, et B168 fixe le moment de la retombée, non son
  affichage. (i) **Plusieurs coups** : (a) une ruée, puis **un texte agrégé** — la somme des PV, et celle de l'armure,
  perdus sur toute l'intention —, coloré en critique si le dernier coup l'est, comme une carte à plusieurs coups du héros
  se lit aujourd'hui sur un ennemi. C'est ce que le code fait sans retouche : les coups se résolvent dans un même
  `onResolveEnemyIntent` (`heros_draft_game.dart:1282`), Flame n'applique qu'un état par image et écrase le précédent
  (`state_sync_system.dart:25-30`, `heros_draft_game.dart:810-817`), et le critique se lit sur `lastActionWasCrit`
  (`combat_entity.dart:699-701`), que pose le dernier `takeDamage` (`entity_stats.dart:236`, `:260`) ; seuls les bonus
  de la Foudre sortent coup par coup, par le journal `chargeHits` (`combat_entity.dart:546-560`). (b) Un texte par coup
  demanderait un journal des coups sur les stats du héros, sur le modèle de `chargeHits`, ou un pas d'action par coup :
  une reprise de la mise en scène, hors du lot. (ii) **Le Brise-armure** : (a) la ruée et le son d'attaque
  (`EnemyActionCue.strike`), puis le « −8 » bleu au bouclier, tiré sans code du diff des stats du héros
  (`combat_entity.dart:671-681`) (A7) ; (b) l'animation d'un bonus (`EnemyActionCue.empower`), sans ruée ni son
  d'attaque, le « −8 » bleu restant. (iii) **La retombée de l'armure d'un ennemi** : muette, comme celle du héros, le
  voile (B15) disparaissant à zéro ; sinon « −10 », le son et l'animation d'un coup encaissé (A13). **Recommandé : (i)
  (a), (ii) (a) et (iii) tels qu'écrits** — ce que le code fait déjà, ou ce que fait le héros ; la spec ne promet plus « les
  textes de chaque coup ».

**Aucune question de classe D.**

**Lectures tenues sans question**, que le compte rendu signalera :

- **_Ferveur_ gagne un tour.** Sa Puissance (« pendant 2 tours », `passives/fervor.json`) naît pendant la phase ennemie,
  quand l'armure encaisse : elle servait au tour suivant du héros, puis expirait ; avec B167, elle sert deux tours, comme
  son texte le dit. La page des prérequis donnait les quatre cartes de Faiblesse comme « seul changement d'équilibre » ;
  *Ferveur* en est un second. B167 s'applique tel qu'écrit ; si le propriétaire voulait garder à *Ferveur* son tour unique,
  ce serait un amendement de B167.
- **`might_regen` sur un ennemi cesse d'être sans effet** : sa Puissance d'un tour, retirée aujourd'hui dans l'appel qui la
  crée (`status_effect_processor.dart:126-151`), servira à son action. Aucun ennemi ne la porte.
- **Un entrant de la réserve venu en pleine phase** garderait lui aussi son intention (A21) ; aucun chemin ne l'atteint
  aujourd'hui.

---

## 2. Périmètre et état mesuré

**Dans le lot** : `hits` sur un coup d'ennemi, sa stratégie et sa lecture ; `break_armor` ; Faiblesse et Vulnérable
posés sur le héros ; le vieillissement des statuts en deux familles ; l'armure d'un ennemi qui retombe, sans bruit ;
`summon`, sa résolution, le marqueur, l'empreinte, le prix, la place, l'intention de l'invoqué, ses gardes ; le trait
`pack` et la Puissance de meute ; `weight`, `when`, `can_summon` et le dé ; les lecteurs — pastilles, phrases, statuts,
fiche ; l'éditeur et le debug ; sept ennemis, sept sprites, `sync_assets`.

| Hors du lot | Où |
|:---|:---|
| Les phases (#15), viser un allié et le soutien (#13, le Chaman) ; l'aura hors de sa forme `pack` (#12, A23) | Vagues 6 et 8 |
| Ignorer l'armure (les chevaliers) ; le perce-armure dans le chemin des dégâts reçus par le héros | Leur vague (A8) |
| Un complément après un coup multiple | Son premier ennemi (A4) |
| Le nom d'une intention dans la pastille, l'infobulle et la phrase | P1 |
| Le « +1 » (B56) | La première intention à trois effets |
| Toute reprise de la mise en scène, hors l'ordre des cartes sur l'arc (A20) et la retombée muette (A13) ; un texte par coup d'un coup multiple | P4 |
| P-14, P-44 lot 2 ; tout ennemi hors de la table ; tout équilibrage des ennemis des vagues précédentes | — |
| La difficulté, l'échelle des valeurs hors dégâts, le prix d'une invocation | B64, vague 7 |
| `docs/ROADMAP.md`, les catalogues du chantier | §11 |

### 2.1. L'état mesuré

Les pièges de la fiche, relevés à l'audit du 23/11, re-mesurés :

| Affirmation | Mesure | Où |
|:---|:---|:---|
| Un rat réinvocable nourrit les effets « à chaque ennemi abattu » | **Vrai** : chaque mort appelle `onEnemyKilled`, qui déclenche les reliques (*Essence spirituelle*, *Croc vampirique*) et *Frénésie* ; chaque mort entre dans `defeatedEnemies` | `combat_controller.dart:434-441`, `:468` ; `run_controller.dart:514-521` |
| Une Faiblesse d'un tour posée en phase ennemie expire avant d'agir | **Vrai** : les statuts du héros vieillissent au début de son tour, Poison compris, après lui | `run_controller.dart:613-618` ; `status_effect_processor.dart:74` ; `entity_stats.dart:171-183` |
| Une carte neuve s'ajoute en fin de liste ; le Feu suit l'ordre de la liste | **Vrai** des deux côtés : l'état ajoute les entrants de la réserve en fin (`combat_controller.dart:445-453`), Flame ses cartes neuves (`state_sync_system.dart:174`) ; le Feu lit `i − 1` et `i + 1` | `charge_rules.dart:214-228` ; `layout_system.dart:51-60` |
| L'intention d'un invoqué sauterait un pas | **Vrai** : acteurs figés au premier pas, tirage de tous à la fin | `turn_phase_manager.dart:210-227`, `:161-177` |
| Le perce-armure est absent du chemin des dégâts reçus par le héros | **Vrai**, et tenu (B169, A8) | `enemy_effect_strategies.dart:36` ; `entity_stats.dart:230-261` |
| Une condition lirait une armure périmée | Sans objet : B166 ne lit que l'état des ennemis | A27 |
| La branche de tirage aléatoire est retirée | **Vrai** : `rollIntent` ne connaît que le cycle | `combat_controller.dart:489-496` |
| Douze tests lisent `registry.enemies.first` | **Vrai**, douze : `card_costs_test.dart:139`, `effect_resolver_test.dart:357`, `multi_hit_test.dart:175`, `:283`, `:307`, `rune_resolution_test.dart:55`, `:317`, `:493`, `scale_with_test.dart:185`, `tranche_2_cards_test.dart:35`, `tranche_3_cards_test.dart:39`, `:231` ; le tri par id garde l'Araignée en tête (A33) | `game_data_loader.dart:123` |

Et ce que la spec relit pour s'écrire :

| Sujet | Mesure | Où |
|:---|:---|:---|
| Le format d'une intention | `effects` seule clé admise ; deux effets au plus, un coup puis son complément | `enemy_intent.dart:11`, `:21-67` |
| Les clés d'un effet d'ennemi | `type`, `value`, `statusId`, `duration`, `target` | `enemy_intent.dart:180-186` |
| La table de ce qu'un ennemi lance | sept lignes ; le Poison seul parmi les statuts posés sur le héros | `enemy_intent.dart:130-174` |
| Un trait | `chance` exigée de tous, de 1 à 100 | `enemy_trait.dart:13-78` |
| Le prix | `(tier × 15 + PV / 4 + dégâts × 2 × (1 + crit)) + 6 · effet`, × place ; l'effet : un trait ou une ligne payante | `encounter_system.dart:214-249` ; `enemy_data.dart:80-87` |
| Le plateau | 5 places, 6 ennemis ; la file avance tant que sa tête tient | `encounter_system.dart:184-212` |
| La composition | les places bornées par `maxEnemies` (l'acte pour un combat normal) ; tier 2 dès l'acte 6 | `encounter_system.dart:56-82`, `:307-331` |
| L'échelle d'un ennemi | `scaledEnemy`, paramètres locaux à `initializeCombat` | `combat_controller.dart:66-91`, `:168-207` |
| L'armure qui retombe | seul le héros, au premier pas de son tour ; muette chez lui seul | `run_controller.dart:602-608` ; `hero_card.dart:31`, `:164-178` ; `game_screen.dart:285` |
| La phase ennemie à l'écran | Feu, statuts, puis une action par acteur, puis `onEndEnemyTurn` | `heros_draft_game.dart:1243-1290` |
| Les pastilles | une par effet ; l'icône d'un coup par son palier ; celle d'un complément par son statut | `intent_texts.dart:32-102` |
| La fiche | Puissance lue sur `stats.effectiveMight` ; traits par `StatusReadout.ofTraits` | `enemy_sheet_view.dart:78`, `:92` ; `status_readout.dart:196-232` |
| Le chargement | les ennemis par dossier ; les fautes croisées par `loader.fault`, levées ensemble | `game_data_service.dart:160-163`, `:196-201` |
| Les sprites livrés | sept `.aseprite`, deux calques chacun, `Ombre` et `Créature` ; canevas en §4.8 | `art_src/sprites/*/tier_2/` |
| Le Squelette en jeu | 166 × 286, deux intentions sans complément, 50 XP et 15 or | `assets/data/enemies/squelette/` |
| Numéro d'ADR | le dernier est ADR-128 : les suivants sont **ADR-129** et **ADR-130** | `.obsidian_vault/_adr/` |

---

## 3. Où vit chaque chose

| Quoi | Nature | Fichier | Arbitrages |
|:---|:---|:---|:---|
| `hits`, `break_armor`, `summon`, la ligne des statuts vers le héros, `weight`, `when`, leurs refus | Modèle | `lib/models/enemy_intent.dart` | A1, A4, A6, A9, A14, A26 |
| Le trait `pack`, la chance des seuls traits qui en ont | Modèle | `lib/models/enemy_trait.dart` | A23, A24 |
| `EnemyData.summon` (résolu), l'empreinte | Modèle | `lib/models/data/enemy_data.dart` | A15, A18 |
| `summonerId`, `auraMight`, `livingSummons`, `packRole`, `effectiveMight`, la valeur effective d'un coup multiple | Modèle | `lib/models/enemy_instance.dart` | A2, A17, A23 |
| L'échelle du combat, `phaseActorIds` | État | `lib/models/combat_state.dart` | A16, A21 |
| Les statuts périodiques, le vieillissement en deux familles | Modèle | `lib/models/status_effect.dart`, `lib/models/entity_stats.dart` | A11 |
| Le début et la fin de chaque tour | Contrôleur | `lib/game/controllers/combat/status_effect_processor.dart`, `turn_phase_manager.dart` | A11, A12, A21 |
| L'invocation, la place de l'invoqué, le tirage, les morts | Contrôleur | `lib/game/controllers/combat_controller.dart` | A16, A17, A20, A21, A28 |
| Le coup multiple, le Brise-armure, l'invocation lancée | Service | `lib/game/services/enemy_effects/enemy_effect_strategies.dart` | A3, A6, A22 |
| L'empreinte, le plateau, le prix | Calcul pur | `lib/game/systems/encounter_system.dart` | A18, A19 |
| La Puissance de meute, le compte et le rôle (`PackRules.refresh`), la condition `can_summon` | Calcul pur | `lib/game/systems/pack_rules.dart` *(nouveau)* | A23, A27 |
| Les pastilles, libellés, phrases, la règle de la fiche | Calcul pur | `lib/game/systems/intent_texts.dart`, `lib/models/data/model_extensions.dart` | A5, A7, A10, A29, A30 |
| Le trait 🐾 (`ofTraits`, sur l'instance) et l'entrée « Invoqué » (à part, lue par la seule fiche) | Calcul pur | `lib/game/systems/status_readout.dart` | A23, A25 |
| L'ordre des cartes sur l'arc, la retombée muette | Rendu | `lib/game/systems/state_sync_system.dart`, `lib/game/components/entities/enemy_card.dart`, `lib/game/heros_draft_game.dart` | A13, A20 |
| L'action d'un Brise-armure | Modèle | `lib/models/enemy_action.dart` | A7 |
| La résolution des invocations au chargement | Service | `lib/services/game_data_service.dart` | A15 |
| Le dé | Fournisseur | `lib/game/controllers/combat_controller.dart` | A28 |
| Les textes | ARB | `lib/l10n/app_fr.arb`, `app_en.arb` | §6.6 |
| Les sept ennemis | Données | `assets/data/enemies/<id>/` | §4.6 |

---

## 4. Données

### 4.1. Le fichier d'un ennemi

Ses clés de racine gagnent `name_plural_fr` et `name_plural_en`, optionnelles et ensemble, que seul le Rat écrit
(« rats » · *rats*, **B180**) ; `summon` y est refusée (A15) ; les traits admettent `pack`. Une intention admet
`weight` ou `when`, et `name_fr` et `name_en` (**B180**) ; un effet admet `hits`, `enemyId` et `max` sur les
types qui les lisent. L'alpha, entier :

```json
{
  "id": "rat_alpha",
  "name_en": "Alpha Rat",
  "name_fr": "Rat alpha",
  "maxHp": 24,
  "baseDamage": 6,
  "spritePath": "assets/data/enemies/rat_alpha/sprite.png",
  "shadowPath": "assets/data/enemies/rat_alpha/sprite_shadow.png",
  "tier": 2,
  "xp": 75,
  "critChance": 10,
  "gold": 20,
  "traits": [{ "type": "pack", "value": 1 }],
  "intents": [
    {
      "when": "can_summon",
      "effects": [{ "type": "summon", "enemyId": "rat", "value": 1, "max": 2, "target": "self" }]
    },
    {
      "name_fr": "Morsure",
      "name_en": "Bite",
      "effects": [{ "type": "damage", "value": 6, "target": "hero" }]
    }
  ]
}
```

Le Loup, ses intentions :

```json
"intents": [
  {
    "weight": 2,
    "name_fr": "Morsures",
    "name_en": "Bites",
    "effects": [{ "type": "damage", "value": 3, "hits": 2, "target": "hero" }]
  },
  {
    "weight": 1,
    "name_fr": "Croc",
    "name_en": "Fang",
    "effects": [{ "type": "damage", "value": 9, "target": "hero" }]
  }
]
```

Le Rat, à la partie 2, ses deux clés neuves, rien d'autre : `"name_plural_en": "rats"`, `"name_plural_fr": "rats"`.

### 4.2. La table de ce qu'un ennemi lance

`EnemyEffect.castable` gagne deux lignes et en étend une ; chacune demande son genre ou son complément, ses visuels et
sa stratégie (le commentaire de la table, `enemy_intent.dart:130-136`, le dit).

| Ligne | Cible | Rôle | Payante | Genre (`IntentKind`) | Stratégie |
|:---|:---|:---:|:---:|:---|:---|
| `damage` (+ `hits`) | `hero` | tête | non | le palier de `valeur × coups` | `StrikeHeroStrategy`, en boucle (A3) |
| `armor` | `self` | tête | non | `defend` | inchangée |
| `apply_status` `might` | `self` | tête | non | `buff` | inchangée |
| `apply_status` `{poison, weakness, vulnerable}`, durée exigée | `hero` | complément | oui | `afflict` | inchangée (A9) |
| `apply_status` `{freeze, burn, shock}` | `hero` | complément | oui | `afflict` | inchangée |
| `lifesteal`, `steal_gold` | | complément | oui | `drain`, `steal` | inchangées |
| **`break_armor`** *(neuve)* | `hero` | tête | oui | **`breakArmor`** | **`BreakArmorStrategy`** (A6) |
| **`summon`** *(neuve)*, `enemyId`, `max` | `self` | tête | oui | **`summon`** | **`SummonStrategy`** (A14, A22) |

`EnemyActionCue.of` (`enemy_action.dart:15-23`) range `break_armor` parmi les coups (`strike`) ; `summon` tombe dans
`empower`.

### 4.3. Une intention choisie

| Mode | Écriture | Tirage |
|:---|:---|:---|
| Cycle *(défaut)* | ni `weight` ni `when` | `intents[intentStep]`, puis le pas suivant |
| Tirage pondéré | `weight` sur toutes | une intention avec la probabilité `weight / somme`, par `intentRandomProvider` |
| Sous condition | `when` sur toutes sauf la dernière | la première dont la condition tient ; sinon la dernière |

Les conditions admises : `can_summon` seule (A27).

### 4.4. Un trait de meute

`{ "type": "pack", "value": 1 }` : `value`, un entier ≥ 1, est la Puissance que donne chaque lien. Sur l'invocateur,
`value` par invoqué vivant ; sur l'invoqué, `value` tant que son invocateur vit. Il paie le +6 comme tout trait
(`enemy_data.dart:80-87`) ; l'alpha le paie déjà par son invocation, une fois.

### 4.5. Les refus du chargement

Ajoutés à ceux d'aujourd'hui, dans l'ordre où ils se lisent :

- `hits` hors d'un `damage` vers le héros ; `hits` non entier ou < 1 (la règle des cartes) ;
- un complément après un `damage` de plus d'un coup (A4) ;
- `enemyId` ou `max` hors d'un `summon` ; un `summon` sans l'un ou l'autre ; `max` < 1 ; `value` < 1 ou > `max` ; un
  `summon` vers `hero` ;
- `break_armor` vers `self` ; `value` < 1 ;
- `weight` non entier ou < 1 ; `weight` sur une partie seulement des intentions ;
- `name_fr` sans `name_en`, ou l'inverse, ou l'un vide, sur une intention ; de même `name_plural_fr` et `name_plural_en`
  à la racine (P1) ;
- `summon` à la racine d'un `enemy.json` : le champ est résolu au registre, jamais écrit (A15) ;
- `when` hors de `can_summon` ; `when` sur la dernière intention ; `can_summon` sur une intention sans `summon` ; `weight`
  et `when` sur un même ennemi ;
- deux `summon` d'un même ennemi qui ne nomment pas le même `enemyId` et le même `max` ;
- sur un trait : `value` hors de `pack`, `chance` ou `effects` sur `pack`, `value` absente ou < 1 ;
- au registre (A15) : un `enemyId` inconnu ; un invoqué qui invoque ; l'invoqué d'une intention `can_summon` sans
  `name_plural_fr` et `name_plural_en` (P1).

### 4.6. Les sept ennemis

Tous de tier 2, d'une place, au critique uniforme de B129 (10 %), le Loup à 20 %. Valeurs de B179 ; noms anglais et ids
d'A31 ; l'icône de tier 2 de la barre, sans rien de neuf.

| Id | Nom FR · EN | PV · dégâts de base · crit | Intentions | Traits | Prix (§4.7) | XP · or |
|:---|:---|:---:|:---|:---:|:---:|:---:|
| `rat_alpha` | Rat alpha · Alpha Rat | 24 · 6 · 10 % | sous condition : Invocation +1 Rat (2 au plus), sinon Morsure 6 | `pack` 1 | 78,5 | 75 · 20 |
| `squelette` *(repris)* | Squelette · Skeleton | 22 · 8 · 10 % | Attaque 8 + Faiblesse 1 (1 tour) ; Attaque 10 | — | 59,1 | 50 · 15 (gardés, A34) |
| `zombie_enrage` | Zombie enragé · Raging Zombie | 26 · 5 · 10 % | Attaque 5 + Poison 2 (3 tours) ; Attaque 7 + Poison 1 (3 tours) | — | 53,5 | 50 · 15 |
| `loup_ombres` | Loup des ombres · Shadow Wolf | 18 · 6 · 20 % | tirage : Morsures 3×2 (poids 2) ou Croc 9 (poids 1) | — | 48,9 | 45 · 14 |
| `voleur_cryptes` | Voleur des cryptes · Crypt Thief | 20 · 6 · 10 % | Brise-armure 8 ; Attaque 6 | — | 54,2 | 50 · 15 |
| `golem_argile` | Golem d'argile · Clay Golem | 30 · 12 · 10 % | Armure +10 ; Attaque 12 | — | 63,9 | 60 · 17 |
| `harpie` | Harpie · Harpy | 20 · 6 · 10 % | Attaque 6 + Vulnérable 1 (2 tours) ; Attaque 7 | — | 54,2 | 50 · 15 |

Les effets s'écrivent comme au §4.1 : un Poison, une Faiblesse ou un Vulnérable par
`{ "type": "apply_status", "statusId": …, "value": …, "duration": …, "target": "hero" }` derrière le coup ; le Brise-armure
par `{ "type": "break_armor", "value": 8, "target": "hero" }` ; l'Armure par `{ "type": "armor", "value": 10,
"target": "self" }`. Le Loup se paie sur ses dégâts totaux : ses dégâts de base sont 6, ceux de « 3×2 ». Aucun autre
ennemi ne change, hors les deux clés de pluriel du Rat (P1). Les noms de la colonne « Intentions » ne s'écrivent en
donnée que pour le Loup et la morsure de l'alpha, que la règle de la fiche cite (P1).

### 4.7. Les prix

À l'acte 1, niveau 1, tous les multiplicateurs valent 1 : prix = `(tier × 15 + PV / 4 + dégâts × 2 × (1 + crit / 100)
+ 6 · effet) × place`. XP = le prix arrondi aux 5 du dessous ; or = 5 + XP / 5 (B130).

| Ennemi | Calcul | Prix | XP · or par B130 |
|:---|:---|:---:|:---:|
| Rat alpha (B175) | propre : 30 + 24/4 + 6 × 2 × 1,1 + 6 = 30 + 6 + 13,2 + 6 = **55,2** (le trait et l'invocation, +6 une fois) ; plus deux Rats : 2 × (15 + 2 + 3 × 2 × 1,05) × 0,5 = 2 × 11,65 = **23,3** | **78,5** | 75 · 20 |
| Squelette | 30 + 22/4 + 8 × 2 × 1,1 + 6 = 30 + 5,5 + 17,6 + 6 | **59,1** | 55 · 16 — **gardés à 50 · 15** (B179, A34) |
| Zombie enragé | 30 + 26/4 + 5 × 2 × 1,1 + 6 = 30 + 6,5 + 11 + 6 | **53,5** | 50 · 15 |
| Loup des ombres (B179) | 30 + 18/4 + 6 × 2 × 1,2 = 30 + 4,5 + 14,4 ; **sans +6** : ni trait, ni ligne payante (le tirage et les coups ne sont pas des effets) | **48,9** | 45 · 14 |
| Voleur des cryptes (B179) | 30 + 20/4 + 6 × 2 × 1,1 + 6 = 30 + 5 + 13,2 + 6 ; **le +6** : `break_armor` est payante | **54,2** | 50 · 15 |
| Golem d'argile | 30 + 30/4 + 12 × 2 × 1,1 = 30 + 7,5 + 26,4 ; l'Armure ne paie rien | **63,9** | 60 · 17 |
| Harpie | 30 + 20/4 + 6 × 2 × 1,1 + 6 = 30 + 5 + 13,2 + 6 | **54,2** | 50 · 15 |

L'alpha occupe 2 places et 3 ennemis à la composition (A18) : à l'acte 6, un combat normal a 6 places, et l'alpha y
laisse 4 places, dont 3 sur le plateau.

### 4.8. Les sprites

Toutes les commandes se lancent depuis `art_src/tools/`, comme à la vague 4 : `python export_jeu.py ../sprites/<source>
../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <LxH>`, puis la même avec `--calques Ombre` vers
`sprite_shadow.png`. `--taille` est le canevas de la source, mesuré dans son en-tête :

| Source (`art_src/sprites/`) | Id | `--taille` | Créature (brief) |
|:---|:---|:---:|:---|
| `rat/tier_2/rat_alpha.aseprite` | `rat_alpha` | `162x196` | 154 × 180, `H3 × L4` |
| `squelette/tier_2/squelette.aseprite` | `squelette` (remplace 166 × 286) | `183x316` | 175 × 300, `H7` |
| `zombie/tier_2/zombie.aseprite` | `zombie_enrage` | `188x286` | 180 × 270, `humanoide_moyen` |
| `loup/tier_2/loup.aseprite` | `loup_ombres` | `103x256` | 95 × 240, `H5 × L5` |
| `voleur/tier_2/voleur.aseprite` | `voleur_cryptes` | `217x286` | 209 × 270, `H6 × L6` |
| `golem/tier_2/golem.aseprite` | `golem_argile` | `200x286` | 192 × 270, `H6 × L6` |
| `harpie/tier_2/harpie.aseprite` | `harpie` | `184x226` | 176 × 210, `H4 × L5` |

Puis, depuis la racine, `dart run tool/sync_assets.dart` (six lignes `- assets/data/enemies/<id>/` neuves au `pubspec.yaml`,
rien d'autre) et `dart run tool/sync_assets.dart --check`. Le contrôle des sprites livrés applique aux ennemis la règle
des ennemis, tolérante (`allowEmptyShadow: true, maxBelowFloor: 11`, `referential_integrity_test.dart:686-701`) ; les
sept passent en outre un test neuf, `_spriteFaults` sans tolérance (`allowEmptyShadow: false`, `maxBelowFloor: 0`,
`:766-780` : créature au plus bas en `h − 13`, ombre dans les 12 dernières rangées) (§9) ; un sprite qui ne la passe pas arrête la tâche et remonte au propriétaire, sans retouche.

---

## 5. Le moteur

### 5.1. Plusieurs coups

La valeur effective d'un coup multiple : `chaque coup = arrondi(v × M / dégâts de base) + (M' − M) + aura`, sans
plancher (A2) ; le coup unique garde `max(M' + aura, arrondi(v × M / dégâts de base) + (M' − M) + aura)`. La pastille et
la phrase lisent la valeur d'un coup et `hits`.

`StrikeHeroStrategy` (A3) :

```text
pour chaque coup, tant que le héros vit :
  (dégâts, critique) = DamagePipeline.calculate(valeur d'un coup, lanceur, héros)
  héros = ChargeRules.noteHit(héros)                 // la Foudre, coup par coup
  pv avant ; RunController.takeDamage(dégâts, critique)  // armure, puis Ferveur
  strike.hpLost += pv avant − pv après
```

### 5.2. Le Brise-armure

`BreakArmorStrategy` : `retrait = min(valeur, armure du héros)` ; si `retrait > 0`, `updateHeroStats(armure − retrait)`.
Ni critique, ni pipeline, ni `takeDamage`. Les ennemis qui agissent ensuite dans la phase trouvent l'armure réduite.

### 5.3. La durée d'un statut et l'armure d'un ennemi

`StatusEffect` déclare l'ensemble des statuts périodiques ; `EntityStats` vieillit l'une ou l'autre famille, les charges
toujours exemptées. Le tour, désormais :

| Moment | Héros | Ennemis |
|:---|:---|:---|
| Début du tour du héros (`RunController.startTurn`) | armure à 0 ; reliques ; Poison et régénérations agissent **et vieillissent** ; `might_regen` crée sa Puissance à 2 tours | — |
| Fin du tour du héros (`startEnemyTurn`, `_closePhase(endsPlayerTurn: true)`) | **les autres statuts vieillissent** | — |
| Début de la phase ennemie (`startEnemyTurn`, puis `resolveEnemyStatuses`) | — | **armure à 0** (A12) ; le Feu ; Poison et régénérations agissent et vieillissent |
| Actions | — | une par acteur figé (A21) |
| Fin de la phase ennemie (`endEnemyTurn`) | — | **les autres statuts vieillissent** ; puis le tirage des acteurs |

Ce que cela donne : le Squelette pose Faiblesse 1 (1 tour) ; elle réduit les coups du héros à son tour suivant, puis
expire à la fin de celui-ci. Une carte qui pose Faiblesse 2 (2 tours) sur un ennemi affaiblit deux de ses actions. La
Harpie pose Vulnérable 1 (2 tours) : les ennemis qui frappent après elle, puis la phase suivante, comme aujourd'hui. Le
Poison de l'Araignée et du Zombie ne bouge pas. La Puissance de *Frénésie* gagnée en phase ennemie sert au tour du héros ;
celle de *Ferveur* sert deux tours (§1.3).

### 5.4. L'invocation

**Le lancer.** `SummonStrategy` relit le lanceur ; si la garde (A22) le permet, elle crée `value` invoqués par
`scaledEnemy(invoqué résolu, échelle du combat)`, chacun avec `summonerId` = l'id du lanceur, le trait de meute du
lanceur s'il en a un, et son intention tirée par `rollIntent` — le premier pas de son cycle, ou son tirage. Elle les
insère dans `state.enemies` à côté du lanceur (A20), puis recalcule la Puissance de meute (A23).

**La place dans la liste.** `c` = les invoqués vivants du lanceur à sa gauche, `d` à sa droite ; l'invoqué va à droite
si `d ≤ c` **(B182)**, sinon à gauche, collé au lanceur ou à son dernier invoqué de ce côté.

**L'empreinte** (A18) :

```text
charge(ennemi, plateau) :
  invoqué dont l'invocateur est sur le plateau → (0 place, 0 ennemi)
  invocateur                                    → (place + max × place de l'invoqué, 1 + max)
  sinon                                         → (place, 1)
tient(plateau, entrant) :
  Σ places ≤ 5, Σ ennemis ≤ 6, et pas de second chef de meute (invocateur au trait `pack`) tant qu'un premier vit
```

La composition décompte `place + max × place de l'invoqué` de ses places restantes ; l'ouverture et la réserve passent par
`tient`.

**La mort.** `cleanDeadEnemies` : pour un invoqué, ni `onEnemyKilled`, ni `defeatedEnemies` ; pour l'invocateur, ses
invoqués restent, orphelins. C'est le départ de l'empreinte de l'alpha (2 places, 3 ennemis) qui libère le plateau :
ses orphelins n'en reprennent qu'une part (1 place et 2 ennemis pour deux rats), si bien que la tête de la réserve (le
second alpha, s'il attend) peut entrer ; la Puissance de meute se recalcule ; la victoire attend que plateau et réserve soient vides,
invoqués compris.

**Les invariants que le plan garde par des tests** (ADR-122) :

1. Un combat gagné ou perdu ne rouvre aucun tour : aucune invocation après `_isCombatOver`
   (`turn_phase_manager.dart:22-28`), aucun tirage, aucune entrée de la réserve.
2. La victoire attend le dernier invoqué ; un invoqué vivant n'est jamais compté vaincu.
3. Une invocation ne porte jamais le plateau au-delà de six ennemis, ni l'invocateur au-delà de `max` invoqués vivants ;
   la place réservée la reçoit toujours en jeu normal.
4. L'invoqué n'agit pas dans la phase où il entre, et entre avec le premier pas de son cycle, qu'il joue à la phase
   suivante : aucun pas sauté (B173).
5. Un invoqué ne rapporte ni XP ni or, et sa mort ne déclenche ni relique ni passif ; un rat libre et l'alpha rapportent.
6. L'ordre des cartes de Flame est celui de `state.enemies`, après chaque invocation, mort ou entrée.
7. La réserve reste une file stricte ; un second alpha n'entre pas tant que le premier vit.

### 5.5. La Puissance de meute

`PackRules.auraOf(ennemi, plateau)` : `value × invoqués vivants` pour l'invocateur au trait, `value` ou 0 pour l'invoqué
au trait, 0 sans trait. `PackRules.refresh(plateau)` la pose sur chaque instance, avec `livingSummons` et `packRole`
(A23) ; l'appellent l'ouverture, `cleanDeadEnemies`, `SummonStrategy`, `DebugActions.spawnEnemy` et
`DebugActions.setTraitChance`. Avec deux rats, l'alpha annonce 8 et chaque rat 4 à
l'acte 1 ; seul, l'alpha annonce 6, et ses rats orphelins 3.

### 5.6. Le choix d'intention

`rollIntent(ennemi, plateau)` :

```text
cycle      → intents[intentStep], intentStep + 1 modulo
pondéré    → une intention tirée par intentRandomProvider, au poids
condition  → la première dont `when` tient sur le plateau, sinon la dernière
```

Le plateau est `state.enemies` au moment du tirage : à l'ouverture, à l'entrée depuis la réserve, à l'invocation, et dans
`endEnemyTurn` pour les acteurs de la phase. L'intention tirée ne change plus jusqu'à l'action (B171).

---

## 6. Ce que le joueur lit

### 6.1. Les pastilles

| Effet | Icône | Couleur | Valeur |
|:---|:---|:---|:---|
| Coup multiple | celle du palier de `valeur × coups` | celle du palier | « 3×2 » |
| Brise-armure | `remove_moderator` | `0xFFFF6E40` (`deepOrangeAccent`) | « 8 » |
| Invocation | `group_add` | `0xFFE040FB` | « +1 » |
| Faiblesse (complément) | `trending_down_rounded` | `purpleAccent` | « 1 » |
| Vulnérable (complément) | `gps_fixed_rounded` | `deepOrangeAccent` | « 1 » |

Un ennemi gelé garde ses pastilles grisées et barrées, comme aujourd'hui.

### 6.2. L'infobulle et la fiche — libellés et phrases

| Intention | Libellé | Phrase (infobulle) |
|:---|:---|:---|
| Loup, 3×2 | Attaque : 3×2 | À son tour, Loup des ombres attaquera le héros 2 fois, pour 3 dégâts par coup. |
| Voleur | Brise-armure : 8 | À son tour, Voleur des cryptes brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV. |
| Alpha | Invocation : +1 | À son tour, Rat alpha invoquera un Rat à ses côtés (il en a 0 sur 2). |
| Squelette | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. |

La phrase d'un complément est celle d'aujourd'hui (`intentAttackAfflictExplanation`) : elle ne dit pas la durée, comme
pour l'Araignée. La fiche reprend chaque phrase sans le « À son tour, X », par ses clés `sheetIntent…`.

### 6.3. Les statuts d'un ennemi

Le trait de meute : 🐾 « +N » en tête de la ligne, ton des traits (vert), jamais sous « +N » (B136). L'alpha seul :
« +0 » ; deux rats : « +2 » sur lui, « +1 » sur chacun ; l'alpha mort : « +0 » sur ses rats. Un rat libre n'a pas d'icône
de trait.

### 6.4. La fiche de l'ennemi

- **Puissance** : `EnemyInstance.effectiveMight`, meute comprise.
- **Intention** : sa phrase, puis, pour un ennemi au tirage ou sous condition, la ligne de sa règle (A29), chaque option
  à la valeur effective de l'instance **(B180)** :
  « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3). » ;
  « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » (« Morsure 8 » avec deux rats).
- **Traits** : « 🐾 Meute +2 — +1 Puissance par invoqué vivant (2 sur 2). Ses invoqués gagnent +1 Puissance tant qu'il
  vit. » pour l'alpha ; « 🐾 Meute +1 — +1 Puissance tant que son invocateur vit. » pour un rat ; « Son invocateur est
  tombé : la meute ne lui donne plus rien. » pour un orphelin. Le rôle et le compte se lisent sur l'instance (`packRole`,
  `livingSummons`, A23). Puis, pour tout invoqué, dans la fiche seulement : « 🔗 Invoqué — Ne rapporte ni XP ni or, et sa
  mort ne déclenche aucun effet « à chaque ennemi abattu ». » (A25, emoji en T visible). La section paraît dès qu'il y a
  un trait (B142) ; tout invoqué de `0.6.5` porte `pack`, si bien que l'entrée « Invoqué » s'y range toujours, sans
  branche qui ferait paraître la section pour elle seule.

### 6.5. Les textes flottants et les animations

Tout ce paragraphe applique P4, tranchée par B183.

- **Brise-armure** : la ruée et le son d'attaque, puis « −8 » bleu au bouclier sur le héros, le son et l'animation
  d'armure touchée, tirés du diff ; rien sans armure (A7).
- **L'armure d'un ennemi qui retombe** : rien (A13) ; le voile disparaît.
- **L'invocation** : l'alpha s'anime comme un bonus ; la carte du rat paraît par le chemin des entrants, ses voisins
  glissent sur l'arc (B174).
- **Plusieurs coups** : une ruée, puis **un texte agrégé** sur le héros — la somme de l'armure perdue sur l'intention
  (« −6 » bleu), puis celle des PV perdus —, en critique si le dernier coup l'est (`lastActionWasCrit`,
  `combat_entity.dart:699-701`), comme une carte à plusieurs coups du héros sur un ennemi ; les bonus de la Foudre,
  eux, sortent un par coup (`chargeHits`, `combat_entity.dart:546-560`). Aucun code de rendu neuf.

### 6.6. Les textes joueur

| Clé ARB | Français | Anglais |
|:---|:---|:---|
| `intentNameBreakArmor` | Brise-armure | Armor Break |
| `intentBreakArmor` | Brise-armure : {value} | Armor Break: {value} |
| `intentNameSummon` | Invocation | Summon |
| `intentSummon` | Invocation : +{value} | Summon: +{value} |
| `intentLabelHits` | {name} : {value}×{hits} | {name}: {value}×{hits} |
| `intentMultiAttackExplanation` | À son tour, {enemy} attaquera le héros {hits} fois, pour {value} dégâts par coup. (1 : « 1 dégât ») | On its turn, {enemy} will attack the hero {hits} times, for {value} damage per hit. |
| `sheetIntentMultiAttack` | Attaquera le héros {hits} fois, pour {value} dégâts par coup. | Will attack the hero {hits} times, for {value} damage per hit. |
| `intentBreakArmorExplanation` | À son tour, {enemy} brisera jusqu'à {value} d'Armure du héros, sans toucher ses PV. | On its turn, {enemy} will break up to {value} of the hero's Armor, without touching their HP. |
| `sheetIntentBreakArmor` | Brisera jusqu'à {value} d'Armure du héros, sans toucher ses PV. | Will break up to {value} of the hero's Armor, without touching their HP. |
| `intentSummonExplanation` | À son tour, {enemy} invoquera un {summoned} à ses côtés (il en a {current} sur {max}). ({value} > 1 : « {value} {summoned} ») | On its turn, {enemy} will summon a {summoned} at its side (it has {current} of {max}). |
| `sheetIntentSummon` | Invoquera un {summoned} à ses côtés (il en a {current} sur {max}). | Will summon a {summoned} at its side (it has {current} of {max}). |
| `sheetIntentRuleWeighted` | Choisit au hasard : {options}. | Picks at random: {options}. |
| `intentRuleOptionFirst` | {label} ({weight, plural, =1{1 chance} other{{weight} chances}} sur {total}) | {label} ({weight} in {total}) |
| `intentRuleOption` | {label} ({weight} sur {total}) | {label} ({weight} in {total}) |
| `intentRuleOr` | « ou » | « or » |
| `sheetIntentRuleConditional` | Invoque tant qu'il a moins de {max, plural, =1{un} =2{deux} =3{trois} other{{max}}} {summonedPlural} ; sinon, {label}. | Summons while it has fewer than {max, plural, =1{one} =2{two} =3{three} other{{max}}} {summonedPlural}; otherwise, {label}. |
| `traitPackTitle` | Meute +{value} | Pack +{value} |
| `traitPackLeaderHint` | +{per} Puissance par invoqué vivant ({current} sur {max}). Ses invoqués gagnent +{per} Puissance tant qu'il vit. | +{per} Might per living summon ({current} of {max}). Its summons gain +{per} Might while it lives. |
| `traitPackMemberHint` | +{per} Puissance tant que son invocateur vit. | +{per} Might while its summoner lives. |
| `traitPackOrphanHint` | Son invocateur est tombé : la meute ne lui donne plus rien. | Its summoner has fallen: the pack no longer grants anything. |
| `sheetSummonedTitle` | Invoqué | Summoned |
| `sheetSummonedHint` | Ne rapporte ni XP ni or, et sa mort ne déclenche aucun effet « à chaque ennemi abattu ». | Grants no XP or gold, and its death triggers no "on enemy killed" effect. |

Dans la règle de la fiche, `{label}` est « nom valeur » (« Morsures 3×2 », « Croc 9 ») pour une intention qui porte sa
clé de nom, sinon le libellé de son genre (« Attaque : 9 ») ; `{summonedPlural}` est le pluriel de l'invoqué
(`name_plural_*`), sans repli : son absence est une faute du registre (§4.5) **(B180)**. Les pluriels suivent ceux des clés voisines
(`{value, plural, =1{…} other{…}}`). « un {summoned} » vaut pour les invoqués
du programme connus, Rat et Squelette, tous deux masculins. Les noms des sept ennemis sont au §4.6 ; `flutter gen-l10n`
après chaque retouche d'un ARB.

---

## 7. Les outils

### 7.1. L'éditeur de contenu

Il lit la table `castable` (`entity_descriptor.dart:704-724`) : `break_armor` et `summon` y paraissent sans code, comme
`pack` parmi les genres de trait (`:714`), et `weakness`, `vulnerable` parmi les `statusId` des intentions (`:709-711`)
— et parmi ceux d'une riposte (`traits[].effects[].statusId`, `:721-723`), puisque `RiposteTrait.castable` dérive de la
ligne étendue (`enemy_trait.dart:111-116`). Les `enumKeys` gagnent une clé à la main : `intents[].when: ['can_summon']`.
`intents[].effects[].enemyId` reste du texte libre : un id inconnu est une faute croisée, levée au chargement du jeu
(A15), non dans l'éditeur ; de même `hits`, `max`, `weight`, et les clés de nom de P1 (`name_fr`, `name_en` d'une
intention, `name_plural_fr`, `name_plural_en` à la racine), dont `EnemyData.fromJson` refuse un membre sans l'autre —
ce ne sont pas des `bilingualBases` (`:696`), qui seraient exigées de tout ennemi. Les listes exactes
d'`entity_descriptor_test.dart:521-540` changent : types d'effet + `break_armor`, `summon` ; `statusId` des intentions
+ `weakness`, `vulnerable` ; genres de trait + `pack` ; `statusId` d'une riposte + `weakness`, `vulnerable` ; et
`intents[].when` à `['can_summon']`. Ses refus sont ceux de `EnemyData.fromJson`. L'aller-retour des fichiers livrés
réécrit les sept, et le Rat, à l'identique, clés neuves comprises.

### 7.2. Le menu de debug

Aucun bouton neuf : faire entrer un alpha par `spawnEnemy` (`debug_actions.dart:230-252`) suffit à essayer
l'invocation, la meute et la condition ; un Rat qu'on y fait entrer est libre. `spawnEnemy` relance `PackRules.refresh`
(A23) et garde son plafond de six ennemis (`:234`). `setTraitChance` (`:258-277`) ne force que les traits à chance ; sa
branche « normal » (`null`, `:270-274`) garde le `pack` qu'un invoqué a reçu au lieu de rendre la donnée du registre
telle quelle, puis relance `PackRules.refresh` (A24). L'onglet (`debug_combat_tab.dart:129-147`) ne montre ses boutons
de chance que pour un ennemi dont un trait en porte une : ni l'alpha ni ses rats n'en ont. Le commentaire de
`skipEnemyPhase` (`debug_actions.dart:377-379`) se complète : le raccourci saute aussi le vieillissement de fin de tour
du héros (B167) et la retombée de l'armure ennemie (B168), qui vivent dans `startEnemyTurn`.

---

## 8. La sauvegarde

Aucun changement : `SaveService` n'écrit jamais en combat, et rien de neuf ne survit à un combat. L'aller-retour JSON de
`EnemyInstance` et `CombatState` (`enemy_instance.dart:94-130`, `combat_state.dart:113-156`), que seuls les tests
lisent, porte `summonerId`, `auraMight`, `livingSummons`, `packRole`, l'échelle du combat et `phaseActorIds` ; et
l'invocation résolue de l'invocateur, sous une clé de l'instance, non sous la clé `summon` de sa donnée, que
`EnemyData.fromJson` refuse à la racine (A15) : un `enemy.json` ne peut pas l'écrire.

---

## 9. Tests

Des calculs, des données, des contrôleurs (ADR-113, D77) ; aucun test d'écran.

| Sujet | Fichier | Ce qu'il fixe |
|:---|:---|:---|
| Le format | `test/unit/enemy_intent_test.dart` | `hits`, `break_armor`, `summon`, la ligne étendue, `weight`, `when` : admis et refusés (§4.5), messages compris |
| Les traits | `test/unit/enemy_trait_test.dart` | `pack` lu et refusé ; la chance des seuls traits qui en ont ; aller-retour JSON |
| La valeur effective | `test/unit/enemy_intent_test.dart` ou un fichier voisin | coup multiple sans plancher ; meute dans le bonus et le plancher ; un Loup à 6 de base annonce 3×2 à l'acte 1 et 9 au Croc |
| Le coup multiple | `test/unit/enemy_effect_resolver_test.dart` (existant, qui teste déjà les stratégies) | un jet de critique et un `noteHit` par coup — deux `ChargeHit` sous la Foudre ; le critique à 0 % et à 100 % (`DamagePipeline.calculate` tire un `Random()` neuf, `damage_pipeline.dart:44`) ; *Ferveur* par coup encaissé ; `hpLost` additionné ; arrêt à la mort du héros ; le `lastActionWasCrit` du dernier coup (P4) |
| Le Brise-armure | idem | `min(N, armure)` retiré ; PV, *Ferveur*, critique intacts ; sans armure, rien |
| Le vieillissement | `test/unit/status_family_test.dart` *(nouveau)*, à côté des tests existants du processeur (`hp_regen_test.dart`, `mana_regen_test.dart`, `stat_gains_characterization_test.dart`) et du contrôleur | les deux familles ; Faiblesse 1 du Squelette sur le tour suivant du héros ; `edict` sur deux actions ; *Frénésie* en phase ennemie ; *Ferveur* deux tours ; `might_regen` du héros : même durée qu'aujourd'hui ; Puissance d'`armor_regen` inchangée |
| L'armure d'un ennemi | `test/unit/combat_controller_test.dart` | retombée à 0 avant le Feu ; protège le tour du héros qui suit le gain |
| Le plateau et le prix | `test/encounter_system_test.dart` | empreinte d'un invocateur de test ; invoqué à 0, orphelin à sa place ; second invocateur refusé ; file stricte ; prix = propre + max × invoqué |
| L'invocation | `test/unit/summon_test.dart` *(nouveau)* | les sept invariants de §5.4 sur un invocateur de test ; la place gauche-droite ; la réinvocation ; la garde des six |
| La meute | `test/unit/pack_rules_test.dart` *(nouveau)* | `auraOf` dans chaque cas ; recalcul à chaque écrivain ; rat libre sans trait |
| Le choix d'intention | `test/unit/combat_controller_test.dart` | pondéré sur graine (fréquences et suite exacte) ; condition à l'ouverture, en fin de phase, après une mort ; cycle inchangé |
| Les lecteurs | `test/unit/intent_texts_test.dart` | pastilles, libellés et phrases de §6, FR et EN ; la règle de la fiche, ses noms (P1) et ses valeurs effectives (l'alpha avec deux rats, le Loup à un acte haut) ; le compte de l'infobulle, « 0 sur 2 », « 1 sur 2 » ; 🐾 par `ofTraits` sur l'instance, et « Invoqué » par la seule entrée de la fiche |
| L'ordre de l'arc | un test de calcul sur l'ordre que `StateSyncSystem` applique | ordre de Flame = ordre de l'état |
| Le chargement | `test/unit/real_bundle_load_test.dart`, le registre | 17 ennemis ; `enemyId` inconnu et invoqué qui invoque levés ensemble |
| Les vraies données | `test/encounter_system_test.dart` | les prix de §4.7 ; B130 sur les dix-sept, l'Orc et le Squelette exceptés ; `carriesEffect` du Squelette devient vrai |
| Les sprites | `referential_integrity_test.dart`, `asset_path_convention_test.dart`, `sync_assets_test.dart` | les sept passent la règle des ennemis (tolérante : `allowEmptyShadow: true, maxBelowFloor: 11`, `referential_integrity_test.dart:686-701`), comme les onze |
| Les sept sprites, stricts | `referential_integrity_test.dart`, un test neuf *(nouveau)* sur les sept ids | `_spriteFaults` sans tolérance (`allowEmptyShadow: false`, `maxBelowFloor: 0`, `referential_integrity_test.dart:766-780`) : créature au plus bas en `h − 13`, ombre dans les 12 dernières rangées, appliqué aux sept seuls |
| L'éditeur | `shipped_entities_round_trip_test.dart`, `entity_descriptor_test.dart` | les listes exactes de §7.1 ; l'aller-retour à l'identique |
| Le debug | `test/unit/debug_actions_test.dart` | `setTraitChance(null)` sur un rat invoqué garde `pack` et relance la meute ; forcer la chance laisse `pack` intact |

**Les tests existants que la vague rend rouges**, chacun par sa seule cause :

| Partie | Tests | La cause |
|:---:|:---|:---|
| 1 | `charge_rules_test`, `effect_resolver_test`, `hp_regen_test`, `mana_regen_test`, `status_source_test`, `stat_gains_characterization_test`, `stat_rule_conversion_test`, `passives_paladin_test`, `passives_berserker_test`, `tranche_2_cards_test`, `tranche_3_cards_test` (`test/unit/`) — ceux qui appellent le vieillissement ou en lisent la durée | B167 et A11, rien d'autre : à mesurer en rouge avant d'écrire le code |
| 1 | Le filet de la vague 3 : les traces « orc elite faiblesse 1 » et « orc elite paladin ferveur » (`enemy_phase_characterization_test.dart:242`, `:268`, `:527`, `:565`) | B167 : chaque ligne qui bouge s'explique par la durée ; aucune autre |
| 1 | `enemy_intent_test.dart:751-778`, « chaque ligne de castable est lue par tous les lecteurs » | étendu à `summon` (invoqué résolu, compte) et à `break_armor`, lu « 8 » et non « +8 » ; un `damage` à `hits` 2 lu « 3×2 » |
| 1 | `enemy_intent_test.dart:794-815` (`ofTraits` et la fiche, `hasLength(enemy.traits.length)`) | `ofTraits` reçoit l'instance (A23) ; la longueur reste celle des traits, « Invoqué » n'y entrant pas |
| 1 | `test/unit/content_editor/entity_descriptor_test.dart:521-540` | les listes exactes de §7.1 |
| 2 | Le filet de la vague 3 : les traces du Squelette (`enemy_phase_characterization_test.dart:355-393`, `:664-702`) | se ré-enregistrent ; chaque ligne qui bouge s'explique par B179 et A35 (sa Faiblesse, son prix), aucune autre |
| 2 | `enemy_intent_test.dart:381-388`, le cycle exact du Squelette | A35 : « Attaque 8 + Faiblesse 1 (1 tour) » |
| 2 | `enemy_intent_test.dart:829-849`, les deux ensembles de garde | traits : + `rat_alpha` ; intentions à deux effets : + `squelette`, `zombie_enrage`, `harpie` |
| 2 | `test/encounter_system_test.dart:648-657` (les quatre ennemis d'aujourd'hui), `:659-685` (B130 sur les onze), `:767` (`carriesEffect`) | le Squelette passe de 53,1 à 59,1 et son `carriesEffect` à vrai ; B130 sur les dix-sept, l'Orc et le Squelette exceptés |
| 2 | `test/unit/real_bundle_load_test.dart:129`, `hasLength(11)` | 17 ennemis |

### 9.1. Ce qui s'atteint en jeu, et comment

Le tier 2 s'ouvre à l'acte 6 (`encounter_system.dart:56-61`). Le menu de debug y mène (`advanceToNextAct`), et y fait
entrer chacun des sept, l'alpha compris, sans attendre un tirage.

### 9.2. Les tests manuels

| # | Quoi |
|:---:|:---|
| M1 | Les sept dans l'arc, à leur taille, sur la forêt, le seul lieu du jeu (`assets/data/locations/` ne contient que `forest`) ; le Squelette neuf |
| M2 | L'alpha seul : « Invocation +1 », 🐾 +0 ; un rat entre à sa droite, n'agit pas, annonce « 4 » ; le second à gauche ; puis l'alpha mord 8 |
| M3 | Tuer un rat : l'alpha réinvoque au tour suivant, du côté vide ; ni Mana, ni PV, ni pioche de *Frénésie*, de l'*Essence* ou du *Croc* |
| M4 | Tuer l'alpha : ses rats restent, 🐾 +0, frappent 3 ; la récompense paie l'alpha seul |
| M5 | Le Loup : « 3×2 », une ruée puis un texte agrégé, l'armure puis les PV, en critique si le dernier coup l'est (P4) ; la règle de sa fiche, « Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3) » (P1) |
| M6 | Le Voleur : « −8 » bleu sur l'armure du héros, PV intacts ; l'ennemi suivant frappe le héros découvert |
| M7 | Le Golem : son Armure +10 tient pendant le tour du héros, retombe sans bruit à sa phase |
| M8 | Le Squelette, la Harpie, le Zombie : Faiblesse, Vulnérable, Poison sur le héros ; la Faiblesse réduit le tour suivant |
| M9 | *Ferveur* et une carte de Faiblesse : les durées nouvelles (§5.3) |
| M10 | Le violet de la Faiblesse à côté de la flèche de la Puissance, et l'orangé du Brise-armure à côté du Vulnérable : lisibles sur le plateau |

---

## 10. Le découpage

**Deux parties, deux plans.** L'invariant : **à la fin de la partie 1, aucun fichier sous `assets/data/` n'a changé,
chaque mécanisme est gardé par un test sur un ennemi de test, et les onze ennemis d'aujourd'hui jouent comme en `0.6.4`,
hors la durée des statuts (B167)** ; la partie 2 n'ajoute que des données, des images et ce qui en dépend.

| Partie | Contenu | Tâches à risque |
|:---|:---|:---|
| **1. Les mécanismes du tier 2** | Le vieillissement en deux familles et l'armure d'un ennemi (d'abord, seul : il change le jeu d'aujourd'hui) ; la ligne étendue et le Brise-armure ; le coup multiple ; les traits sans chance et `pack` ; l'invocation, l'empreinte, le prix, la place, `phaseActorIds`, l'ordre de l'arc ; la Puissance de meute ; `weight`, `when`, le dé ; les lecteurs et les textes ; l'éditeur et le debug ; leurs tests | **L'invocation** : la liste des ennemis, la place, l'ordre des actions, la victoire et la récompense (§5.4, sept invariants) ; **le vieillissement**, qui touche des cartes, deux passifs et le filet de la vague 3 |
| **2. Les ennemis** | Les sept sprites exportés et `sync_assets` ; puis les six dossiers neufs, le Squelette repris et les deux clés de pluriel du Rat (P1) ; les tests des vraies données, les comptes en dur, B130 avec ses deux exceptions ; les traces du Squelette ré-enregistrées (§9) | Aucune ; le plan relit chaque sprite dans l'arc avant le test |

Les tests existants que chaque partie rend rouges, et leur seule cause, sont au §9. Dans la partie 1, l'ordre
conseillé : le vieillissement d'abord, mesuré en rouge sur les onze fichiers de la partie 1 et sur le filet de la vague
3 (`enemy_phase_characterization_test.dart` trace la durée de la Puissance de l'Orc et la *Ferveur* du Paladin : chaque
ligne qui bouge s'explique par B167, aucune autre) ; puis ce qui ne touche qu'un ennemi de test, du plus simple au plus
lié ; l'invocation avant la meute, la meute avant la condition, qui lit les invoqués. Dans la partie 2, les sprites avant
les fichiers : le contrôle d'intégrité veut les deux images de chaque ennemi chargé. Les traces du Squelette dans le
filet se ré-enregistrent avec son fichier repris ; chaque ligne qui bouge s'explique par B179 et A35, aucune autre.

---

## 11. Documentation et livraison

| Quoi | Où, par qui |
|:---|:---|
| **ADR-129 « les mécanismes du tier 2 »** — plusieurs coups et leur plancher (A1 à A5) ; le Brise-armure (A6 à A8) ; Faiblesse et Vulnérable posés sur le héros (A9, A10) ; la durée des statuts en deux familles (A11, B167) ; l'armure d'un ennemi qui retombe (A12, A13, B168) ; l'invocation — l'effet `summon` et sa résolution, le marqueur, l'empreinte et le prix, la place et l'ordre de l'arc, l'intention de l'invoqué et `phaseActorIds`, les gardes (A14 à A22) ; la meute — le trait `pack`, la Puissance, le compte et le rôle sur l'instance, les traits sans chance (A23 à A25). **Complète ADR-127** (les traits, la place et le plateau) et **ADR-122** (les invariants de l'invocation) ; la table `castable` étendue (`break_armor`, `summon`, la ligne des statuts posés) **complète ADR-124** | `memory-bank-sync` |
| **ADR-130 « le choix d'intention »** — `weight`, `when`, `can_summon`, le dé, la règle dite par la fiche et les clés de nom de P1 (A26 à A29). **Complète ADR-124** (le format d'une intention) | `memory-bank-sync` |
| Fiches : [`_rules/02-5`](../../../.obsidian_vault/_rules/02-5-bestiaire.md) (dix-sept ennemis, coups multiples, Brise-armure, invocation, meute, choix d'intention) ; [`_rules/04-00`](../../../.obsidian_vault/_rules/04-00-alterations-d-etat-statuts.md) (le vieillissement en deux familles, B167 ; Faiblesse et Vulnérable posés par un ennemi) ; [`_rules/03-3`](../../../.obsidian_vault/_rules/03-3-pipeline-de-degats-centralise.md) (la valeur d'un coup multiple sans plancher, A2, et la boucle d'un coup par coup dans `StrikeHeroStrategy`, A3, qui périment sa valeur unique passée au pipeline) ; [`_rules/03-2`](../../../.obsidian_vault/_rules/03-2-gestion-de-l-armure.md) (l'armure d'un ennemi qui retombe, le Brise-armure) ; [`_rules/02-6`](../../../.obsidian_vault/_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) (l'empreinte, le prix d'un invocateur, un chef de meute à l'écran) ; [`_rules/03-14`](../../../.obsidian_vault/_rules/03-14-couts-combines-croissance-et-multi-coups.md) (les coups multiples d'un ennemi) ; les motifs du flux d'un tour (`_patterns/07-00`) et de `CombatController` (`_patterns/02-2`), si la re-mesure les trouve périmés | `memory-bank-sync` |
| [Le catalogue des ennemis](../../chantiers/chantier_bestiaire/catalogue_ennemis.md) et celui des mécanismes : les lignes du tier 2 renvoient à leurs données | L'orchestrateur, en fin de vague (O3 ; O4 et O5 de la vague 4) ; ce n'est pas une tâche |
| `docs/ROADMAP.md` | **Rien** : la ligne P-05 ne se ferme qu'à la clôture du chantier (O3 ; O4 et O5 de la vague 4) |
| La note de version | Celle de la vague, écrite à la fin par `patch-notes-writer` — hors de cette spec |

**Ce que le joueur voit en `0.6.5`** : à partir de l'acte 6, un chef de meute qui appelle ses rats un à un et les rend
plus forts tant qu'il vit ; des squelettes qui affaiblissent ; un zombie qui empoisonne à chaque morsure, une harpie qui
rend vulnérable, un voleur qui ronge l'armure, un golem qui se cuirasse un tour sur deux, un loup qui mord deux fois ou
frappe d'un coup, sans qu'on sache lequel avant son annonce. Une Faiblesse posée dure enfin ce qu'elle dit.

**Ce que le vérificateur contrôle** :

- sous `assets/data/`, à la partie 1, rien ; à la partie 2, six dossiers neufs, `squelette/` (son `enemy.json` et ses
  deux images) et `rat/enemy.json` (ses deux clés de pluriel, P1) ; `dart run tool/sync_assets.dart --check` passe ;
- aucun test d'écran neuf : `git diff e6c06af2 -- test | grep -c '^+.*testWidgets(' || true` affiche `0` ;
- `dart analyze` propre ; `flutter test` vert.

---

## Pour le Review Focus du plan

- **Une seule règle du plateau** : l'ouverture, la réserve et la composition lisent l'empreinte (A18) ; un `place` lu seul
  quelque part fait deux règles. Le debug garde ses six ennemis, et une invocation sur un plateau de six ne fait rien.
- **Le prix propre × place, la meute en plus** : l'alpha à 78,5, non 55,2 × 2 ni 157 ; le +6 une fois.
- **Le plancher** ne s'applique pas à un coup multiple : sans A2, le Loup annonce « 6×2 ».
- **`phaseActorIds` nul** tire pour tous : les tests qui appellent `endEnemyTurn` sans jouer la phase gardent leur
  comportement ; le champ s'efface à la fin de la phase ; un combat fini pendant la phase le laisse sans effet.
- **L'invoqué et `onEnemyKilled`** : l'exclusion se lit dans `cleanDeadEnemies`, et nulle part ailleurs ; un test avec
  *Frénésie* et le *Croc vampirique* le prouve.
- **La victoire** : `isCombatEnded` ne passe à vrai qu'avec plateau et réserve vides, invoqués compris ; une invocation
  n'arrive jamais après.
- **L'ordre de Flame** : `StateSyncSystem` ajoute en fin aujourd'hui (`state_sync_system.dart:174`) ; il réordonne avant
  `repositionEnemies` (`:182`), sur chaque mise à jour, non sur la seule invocation.
- **Le recalcul de la meute** à chaque écrivain de la liste, `setTraitChance` compris ; un test par écrivain.
  `effectiveEffect` à l'acte 1 : rat orphelin à 3, alpha seul à 6, rat d'un alpha vivant à 4, alpha avec deux rats à 8.
- **Le vieillissement** : la Puissance de `might_regen` naît à 2 ; celle d'`armor_regen` est créée après le tic et ne change
  pas ; les charges restent exemptées ; *Ferveur* gagne un tour, et le filet de la vague 3 le montre. Les onze fichiers
  de la partie 1 (§9) se mesurent en rouge d'abord ; chaque écart s'explique par B167 ou A11. Le Vulnérable 1 (2 tours)
  de la Harpie : un test de calcul sur la fin de la phase où il est posé, puis la phase suivante (§5.3).
- **La retombée muette** consomme son drapeau dans les deux branches de `EnemyCard.updateStats` (`enemy_card.dart:268-275`),
  comme le héros (`hero_card.dart:164-178`) ; la branche différée (`_pendingVisualInstance`, `holdVisualStats`) se
  vérifie au test manuel M7.
- **`EnemyTrait.chance`** descend : `EnemyTraitRules`, `StatusReadout.ofTraits`, le debug et l'éditeur la lisent. Au
  debug, `setTraitChance(null)` sur un rat invoqué garde `pack` ; aucun bouton de chance pour un ennemi sans trait à
  chance.
- **Les listes exactes** de `entity_descriptor_test.dart` changent avec la table et les genres de trait, `statusId` d'une
  riposte compris (`RiposteTrait.castable` dérive de la ligne étendue) ; `intents[].when` à `['can_summon']`.
- **La condition** ne lit que `state.enemies` ; jamais l'armure ni les statuts du héros (B166).
- **Le dé** : `intentRandomProvider` remplacé par une graine dans les tests, jamais un `Random()` dans le contrôleur.
- **Le Squelette** : son prix passe de 53,1 à 59,1 et son `carriesEffect` à vrai ; les tests des « quatre ennemis
  d'aujourd'hui » qui le lisent changent à la partie 2, pas avant.
- **`build/unit_test_assets`** ne se purge pas : le vider avant de croire un test des vrais assets, surtout pour le sprite
  remplacé du Squelette.
- **`flutter gen-l10n`** après chaque retouche d'un ARB ; parité FR/EN et placeholders des clés neuves
  (`localization_test.dart`), les pluriels ICU de la règle compris — `sheetIntentRuleConditional` et
  `intentRuleOptionFirst` en portent un au milieu de la phrase.
- **La mort de l'alpha**, de bout en bout : ses orphelins passent à leur place, le second alpha en attente entre. La mort
  d'un rat invoqué dont l'alpha vit ne libère rien : la tête de la réserve n'entre pas.
- **`can_summon` d'un second alpha** ne compte pas les orphelins du premier : la lecture se fait par `summonerId`. Elle
  lit aussi la garde des six ennemis (A27).
- **B171** : un rat tué pendant le tour du héros ne retire pas l'intention annoncée de l'alpha ; aucun nouveau tirage
  immédiat. La condition se tire aussi à l'ouverture (`initializeCombat`, avant que l'état existe).
- **Un alpha gelé** (B144) : sa meute compte, il n'invoque pas, son intention est retirée en fin de phase.
- **A16** : un rat invoqué en élite ou en boss prend les multiplicateurs du combat, cohérent avec le prix d'A19.
- **Les copies d'`EnemyData`** (`withTraits` et les autres) gardent `summon` et le pluriel du nom, le retour au registre
  de `setTraitChance(null)` compris. `withTraits` sur un invoqué qui a ses propres traits ajoute `pack` sans remplacer
  les autres.
- **B130 sur les dix-sept** : le prix de l'alpha passe par l'invocation résolue au registre (A15) ; un `EnemyData` de
  test sans invocation résolue paierait 55,2.
- **Les lecteurs lisent l'instance** : `ofTraits` (A23), le compte de l'infobulle (« 0 sur 2 », « 1 sur 2 » après une
  invocation, puis après la mort d'un rat, FR et EN), le rôle de la fiche. Les `hasLength(enemy.traits.length)`
  (`enemy_intent_test.dart:794-815`) tiennent face à « Invoqué », hors d'`ofTraits`, et au 🐾 « +0 » d'un orphelin.
- **La règle de la fiche** (P1) : ses options à la valeur effective, sur l'alpha avec deux rats (« Morsure 8 ») et sur le
  Loup à un acte haut ; une option sans clé de nom retombe sur le libellé de son genre.
- **Les lecteurs de `castable`** (`enemy_intent_test.dart:751-778`) : étendus à `summon` (invoqué résolu, compte), à
  `break_armor` (« 8 », non « +8 » : `compactValue` rend aujourd'hui `+$value`) et à un `damage` à `hits` 2 (« 3×2 »,
  palier du total).
- **Plusieurs coups à l'écran** (P4) : un texte agrégé, le critique du dernier coup ; deux `ChargeHit` sous la Foudre ;
  le critique testé à 0 % et à 100 % (`damage_pipeline.dart:44`). Aucun code de rendu neuf ; M5 le vérifie.
- **Le contrôle strict des sept sprites** (§4.8) est un test neuf ; la règle des ennemis reste tolérante pour les onze.
  Il passe sans aucune marge (la créature finit exactement en `h − 13`) : le re-mesurer sur les vrais exports
  d'`export_jeu.py`, après avoir vidé `build/unit_test_assets`.
- **`skipEnemyPhase`** saute aussi le vieillissement de fin de tour du héros et la retombée de l'armure ennemie : son
  commentaire se complète (`debug_actions.dart:377-379`).
- **L'aller-retour de l'instance** : `EnemyIntent.toJson` (`enemy_intent.dart:73-74`, qui n'écrit qu'`effects`) écrit
  désormais `weight`, `when` et `name_*` ; sinon l'aller-retour de l'instance (`enemy_instance.dart:108-130`, qui
  construit `data` à la main, sans `xp` ni `sfx`) remet un ennemi pondéré ou conditionnel en cycle sans faute.
  L'invoqué résolu se sérialise sous sa clé d'instance (`EnemyData` n'a pas de `toJson`). Un test d'aller-retour par
  mode.
- **Le rôle de meute par défaut** : `enemy_intent_test.dart:781-816` construit un `EnemyInstance` de l'alpha sans
  `PackRules.refresh` (`packRole` nul) ; `ofTraits` et la fiche rendent quand même l'entrée 🐾, sinon
  `hasLength(enemy.traits.length)` rougit à la partie 2. Le plan fixe le rôle par défaut.
- **`enemy_intent_test.dart:282-290`** (« clé `name` refusée sur une intention ») reste vert quand la liste des clés
  admises s'allonge de `weight`, `when`, `name_fr` et `name_en`.
- **B168 hors de la liste du §9** : d'autres tests jouent `startEnemyTurn` ou `endEnemyTurn` — `charge_symmetry_test`,
  `combat_signature_test`, `enemy_trait_rules_test`, `combat_controller_test` — et se mesurent avec elle.
