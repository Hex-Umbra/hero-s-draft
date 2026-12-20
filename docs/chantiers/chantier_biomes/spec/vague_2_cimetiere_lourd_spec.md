# Vague 2 — `0.7.2` — le Cimetière : fichier de lot

> Fichier de lot de la [fiche de la vague 2](../vague_2_cimetiere.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 20/12/2026 sur `feat/v0.7.2-cimetiere` (`8624dd40`). Décisions acquises : M1 à M48 et A1 à A13 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. M44 a accepté les cycles, les cas limites et les valeurs des trois pages de combat : [Fossoyeur](../../../presentations/2026-12-19_fossoyeur_combat/index.html), [Sonneur](../../../presentations/2026-12-19_sonneur_combat/index.html), [Roi](../../../presentations/2026-12-19_roi_combat/index.html). Ce fichier les reprend sans les rouvrir.
>
> **Deux parties.** Partie 1 : les mécanismes des trois boss, dans les données et la logique. Partie 2 : l'écran, les images, les créatures, et l'entrée du Cimetière. Les tâches de la partie 2 s'écrivent quand la partie 1 est faite.
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change rien au jeu livré*. Aucun fichier d'ennemi livré n'emploie un mécanisme neuf ; tout se prouve sur des ennemis de test. **Le Cimetière entre ensuite d'un seul commit** : un lieu sans boss, ou resté dans `pending` avec son dossier, fait échouer le chargement.

---

## 1. L'intention

Battre le boss de la Forêt mène ailleurs : un cimetière de nuit, ses morts, ses charognards, trois créatures neuves. Au bout, un boss parmi trois, et chacun s'en prend à une habitude : le Fossoyeur enterre la carte qu'on garde, le Sonneur punit celui qui joue beaucoup de cartes, le Roi exhumé tombe en os et se relève si on ne les brise pas. La Forêt change de décor : une pinède au matin.

## 2. Les décisions

### 2.1. Les questions au propriétaire, et ses réponses

**Répondu le 20/12 : les quatre recommandations.** Chaque réponse est une décision du cadrage, citée en tête ; les options non retenues sont en une ligne au §6. Le même jour, quatre choix de l'agent qui se voient en jeu lui ont été présentés, sans objection : ils portent « présenté le 20/12 » (C12, C14 et C15, C19, C33). **Restent à confirmer**, parce qu'ils se voient : C6, C8, C15 (*Ferveur*), C23, C24 et C29. Le choix écrit est la recommandation.

- **Q1 (P, M31) → M45 — le nom du lieu dans le titre de la carte, et une annonce à l'ouverture de l'acte** : « Le Cimetière — Acte 2 » au lieu de « Carte du Monde - Acte 2 », et le nom en grand, 2,9 s en tout ([maquette](../../../presentations/2026-12-20_nom_du_lieu/index.html)). Vaut pour tous les biomes. La carte a le même aspect dans tous les lieux : sans annonce, le voyage passerait inaperçu jusqu'au premier combat.
- **Q2 (P) → M46 — pour briser les os, le reste du tour de la chute, puis deux tours entiers** ; le sablier montre 2, 2, puis 1. La page du Roi dit « deux tours » : son calcul suivait déjà cette lecture, **mais ses étapes dessinées comptent le tour de la chute comme le premier des deux ; là-dessus, M46 l'emporte sur elles**. Les chiffres acceptés tiennent (7 tours, 48 % des PV perdus, relevé une fois sur deux) ; avec l'autre lecture, le héros moyen de l'acte 2 le voyait se relever à chaque fois, héros fort compris, et perdait 57 % de ses PV.
- **Q3 (P) → M47 — les mots du passage sous 50 %**, nom de phase / état / cri. Fossoyeur, ⚰️ : « la fosse ouverte » / « Fosse ouverte » / « La terre pèse plus lourd ! ». Sonneur, 🔔 : « le glas pressé » / « Glas pressé » / « Le glas se presse ! ». Les pages ne les montraient pas ; un boss doit en avoir (B309 ; `enemy_data.dart:548`).
- **Q4 (P, M38) → M48 — les valeurs des trois créatures**, à l'acte 1, celles du tableau.

| Tier 1 | PV | Par tour | Acte 2 : PV, coups | Ce qui l'équilibre |
|:---|:---:|:---|:---:|:---|
| Slime / Corbeau / Rat, pour comparer | 23 / 24 / 12 | 4 / 4 / 3 | 38, 7 / 40, 7 / 20, 5 | les repères ; moyenne du tier : 24 PV, 3,6 |
| **Main rampante** | 24 | 3 et Faiblesse 1 pour 1 tour, puis 4 | 40 ; 5 puis 7 | affaiblit un tour sur deux, comme le Squelette (tier 2) |
| **Âme errante** | 20 | 3, perce toute l'Armure | 33 ; 5 | peu de PV et un petit coup, mais rien ne l'arrête |
| **Crâne mordeur** | 20 | 2 × 2 | 33 ; 3 × 2 | 1 de moins que le Slime à l'acte 2, autant à l'acte 1 |

Critique 5 %, une place, comme presque tout le tier. Calcul sur les formules du jeu : M = 1,67 à l'acte 2.

### 2.2. Partie 1 — les mécanismes

T : tranchée par les huit filtres (orchestration §5). P : recommandation appliquée, *à confirmer par le propriétaire*. Les valeurs citées sont celles de l'acte 2, sauf mention.

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| C1 | La forme en donnée | T | Aucun nom de boss dans le code. **Un complément de coup**, `bury` ; **deux traits**, `unearth` et `toll` ; **un champ de coup**, `perBuried` ; **une clé de phase**, `keepStep` ; **un bloc d'ennemi**, `collapse`. Tout ennemi peut les porter ; chacun suit son voisin déjà en place (compléments, traits, phases, `afterTurns`) | 4, 5 |
| C2 | Ce que le chargement refuse | T | Clé inconnue ou valeur sous 1, partout ; `bury` sans coup avant lui ; `unearth` ou `perBuried` sans `bury` dans les intentions ; `toll` dont `every` n'a pas une valeur par phase, racine comprise, ou dont l'effet n'est pas un unique coup vers le héros ; `keepStep` hors d'un cycle, avec une `opening`, ou quand la liste quittée n'a pas la même longueur ; `collapse` sans pièce, à l'espèce inconnue, non `summonedOnly`, ou qui frappe, invoque ou éclôt. **Une espèce d'os n'écrit pas d'`intents`** : lu seul, un fichier ne sait pas qu'un `collapse` le nomme, donc `EnemyData` admet la clé absente sur un `summonedOnly` seulement (aujourd'hui exigée, `enemy_data.dart:335-341`), et **le registre tranche**, là où il relie les invoqués (`game_data_service.dart`) : sans intention et nommée par aucun `collapse`, faute ; nommée et avec intention, faute | 5 |
| C3 | Les familles d'échelle | T | `bury` : `asWritten`. `perBuried` : `attack`, un champ de la ligne `damage`. `unearth` : `hp`. Le glas : la ligne `damage`. PV des os et Armure du Roi : la courbe de PV du boss. La table refuse toujours une ligne manquante ou inconnue ; elle apprend seulement qu'un trait chiffré en est une, par une liste déclarée à côté de `castable` | 1 (M29), 4 |
| **Fossoyeur** | | | | |
| C4 | La marque | T | Posée **une fois la pioche finie**, si l'intention annoncée porte `bury` : une carte de la main, au hasard, cartes Statut comprises (M41). **À l'ouverture, la main se pioche avant que l'ennemi existe** (`game_screen.dart:296`) : la marque se pose alors en fin d'initialisation du combat. Main vide ou fosse pleine : aucune marque. Elle ne change plus du tour | 1 (M44) |
| C5 | L'enterrement | T | À la Pelletée, après son coup. **La main est déjà défaussée à cet instant** (`game_screen.dart:575`) : la carte marquée est reprise dans la défausse. **Sortie de la main avant la fin du tour, jouée ou non**, défaussée *ou épuisée*, elle a perdu sa marque : elle est sauvée. Gelé : rien ne part | 1 (M44) |
| C6 | Une seule fosse | **P** | Une fosse et une marque par combat, celles du premier porteur dans l'ordre du plateau. S'il meurt et que le combat continue, la fosse se vide dans la défausse : un mort ne garde pas une carte. *À confirmer par le propriétaire* | 7, 8 |
| C7 | Où vit la fosse | T | Dans l'état du **combat**, jamais sauvegardé, neuf à chaque combat. Le deck complet n'est pas touché : « tout revient à la fin » est vrai sans code. Le deck n'apprend que deux gestes : retirer une carte de la défausse, en rendre une en main, ou en défausse si la main est pleine | 5, 8 |
| C8 | Ce que disent l'annonce et la fiche | **P** | « Puis enterre la carte marquée ». **Quand rien ne partira** : « La fosse est pleine : il ne fait que frapper », ou « Aucune carte marquée » si la marquée est sortie de la main. La pastille pelle passe alors au gris. *À confirmer par le propriétaire* | 6 |
| C9 | + 7 par carte enterrée | T | La valeur se lit sur la fosse **à chaque instant** : la pastille baisse dès qu'une carte est déterrée (41 → 34). 7 est arrondi d'abord, multiplié ensuite : 20 + 3 × 7 = 41, comme sur la page | 1 (M44), 6 |
| C10 | Déterrer : ce qui compte | T | Les PV **et** l'Armure que le porteur perd pendant le tour du joueur, quelle qu'en soit la source ; jamais plus que ce qu'il avait. Ni le Feu ni le Poison de la phase ennemie. Le compte repart à zéro à chaque tour du joueur | 1 (M44), 6 : la jauge dit « ce tour » |
| C11 | Déterrer : quand | T | Une fois la carte jouée et les morts retirés, avant le glas ; aussi à la fin de l'ouverture du tour, après la marque, si une relique a déjà fait le compte. La dernière enterrée revient, une fois par tour, sans jamais être marquée ce tour-là | 1 (M44) |
| **Sonneur** | | | | |
| C12 | Ce que la cloche compte | T | Toute carte jouée, à 0 de mana comprise ; un effet répété compte une fois. **Une signature compte** : décidé pour tout ce qui écoute une carte (Q-P1 ; `combat_controller.dart:612-617`). *Présenté le 20/12* | 1 |
| C13 | Le seuil | T | 10, puis 8 sous 50 %. Celui que la cloche **montrait avant la carte** : la carte qui le fait passer sous 50 % ne déclenche pas le seuil neuf, le glas tombe à la suivante | 1 (M44) |
| C14 | Le moment du glas | T | Tout à la fin de la carte : effets, passifs, reliques, morts retirés, déterrement, puis le glas, sur l'Armure que la carte vient de donner. Porteur mort, héros mort ou combat fini : pas de glas. Gel : la cloche n'est pas une action, elle sonne. *Présenté le 20/12* | 1 (M44) |
| C15 | Le calcul du coup | T, *Ferveur* **P** | Celui de tout coup d'ennemi : Armure, Faiblesse du Sonneur, Vulnérable du héros. **Le héros peut en mourir pendant son tour** : le jeu le gère déjà (Poison de début de tour), l'écran de mort suit. *Présenté le 20/12*. **Absorbé par l'Armure, il déclenche *Ferveur*** (`run_controller.dart:541-546`) : 1 de Puissance en plein tour, utile aux cartes suivantes ; l'ôter ferait une exception au seul glas. *À confirmer par le propriétaire* | 5 |
| C16 | Le silence | T | Après un glas, compte à zéro ; les cartes suivantes du tour ne comptent pas. La cloche reprend au tour du joueur suivant | 1 (M44) |
| C17 | « Un tour sur deux » au passage | T | Une phase remet aujourd'hui le cycle au début (`phase_rules.dart:78-88`) : le Fossoyeur pourrait jouer deux Pelletées de suite, le Sonneur deux Clochettes. `keepStep` garde le pas du cycle. L'intention annoncée se joue toujours (B189). Les boss livrés ne l'écrivent pas et ne changent pas | 1 (M44, B189), 4 |
| **Roi** | | | | |
| C18 | La chute | T | À 0 PV la première fois, **au moment où l'on retire les morts**, le Roi quitte le plateau sans être vaincu : gardé à part dans l'état du combat, ni XP, ni or, ni relique, ni passif de mort. Statuts et charges effacés, dégâts en trop perdus. Vaut pour toute cause : carte, Feu, Poison, marque | 1 (M44) |
| C19 | Les os | T | De vrais ennemis, d'espèces `summonedOnly`, liés au Roi comme des invoqués : on les vise, une carte de zone les touche tous, ils prennent les statuts, et **un os brisé ne rapporte ni ne déclenche rien** (règle des invoqués, `combat_controller.dart:742`). Ils n'agissent jamais ; un Gel n'y retarde rien. *Présenté le 20/12* | 1 (M44), 4 |
| C20 | Leur entrée | T | Après la carte de la chute, qui ne les touche pas (même règle que B316). Crâne, côtes, épée, dans cet ordre, à la place du Roi. La limite de six ennemis ne les refuse jamais : un os absent serait un os déjà brisé | 1, 8 |
| C21 | Le compte | T | Relèvement à la fin de la phase ennemie, deux tours après celui de la chute : le reste de ce tour, puis deux tours entiers. Le compte lit les tours du combat, pas les actions des os. **La victoire passe d'abord** : un dernier os brisé par le Feu de cette phase empêche le relèvement | 1 (M44, M46) |
| C22 | Le Roi relevé | T | Même ennemi, même récompense ; ses PV max restent 119, il en retrouve la moitié, **60**, ou **30** sans crâne. Sans épée, coups divisés par deux **et sa Puissance de frappe aussi** : un coup unique ne descend jamais sous elle (`enemy_instance.dart:251`), l'Estoc resterait sinon à 8 au lieu de 4. Côtes entières : 11 d'Armure dès le relèvement, reposée à la fin de chaque phase ennemie. **Les os encore debout quittent alors le plateau**, sans récompense, ni passif, ni relique. Il annonce la Taille. Il ne retombe pas en os | 1 (M44) |
| C23 | La fin du combat | **P** | Une seule victoire et une seule récompense : à la seconde chute, ou au troisième os brisé, y compris dans le tour de la chute. **Au troisième os, le Roi est vaincu à cet instant, comme à sa seconde chute** : `onEnemyKilled`, passifs et reliques compris, une seule fois. Tant que quelqu'un est en chute, un plateau vide ne vaut pas victoire. *À confirmer par le propriétaire* | 1 (M44) |
| C24 | La cible | **P** | La sélection tombe avec le Roi. Aucun os n'est choisi d'office : le joueur décide lequel briser. *À confirmer par le propriétaire* | 6 |
| C25 | Le journal de run | T | Chaque glas est rangé dans « autre », comme tout coup reçu au tour du joueur. Le Roi n'y figure qu'une fois, dégâts de ses deux vies réunis ; chaque os a sa ligne | 8 |
| C26 | Aucun écran bloqué | T | Glas, chute, déterrement et relèvement se montrent sans verrouiller le joueur : le verrou de la carte en cours et celui de la phase ennemie suffisent. Aucune sortie de séquence n'est donc à garder | 8 |

### 2.3. Partie 2 — le Cimetière à l'écran et en donnée

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| C27 | La répartition | T | M37 à la lettre, dans la clé `locations` de chaque créature : neuf passent au Cimetière, trois sont partagées, les 22 autres restent en Forêt | 1 (M37) |
| C28 | Les valeurs des boss | T | Celles des pages, à l'acte 1. Fossoyeur 65 PV, Pelletée 4, Coup de pelle 14, + 5 par carte, fosse de 3, déterrer 12. Sonneur 60 PV, Clochettes 2 × 2, Bourdon 5, glas 18. Roi 42 PV, Taille 14, Estoc 6 perçant, os 8, Armure 4. **`baseDamage` = leur plus petit coup unique : 4, 5, 6** ; plus haut, il relèverait ce coup | 1 (M44), 2 |
| C29 | Les noms | **P** | **Sans article, dans les deux langues**, comme tous les ennemis livrés : « Fossoyeur », « Sonneur de glas », « Roi exhumé ». Le même champ sert la barre (`boss_card.dart:54`), le titre de la fiche (`enemy_sheet_view.dart:92`), la carte et **des phrases** (`intent_tooltip.dart:98`) : avec l'article, « L'intention de Le Fossoyeur » (`app_fr.arb:298`). Les maquettes l'écrivaient ; M44 porte sur les règles et les valeurs, pas sur ce mot. Les cris, écrits entiers, le gardent : « Le Roi se relève ! ». Anglais : Gravedigger (Shovelful, Spade Blow) ; Knell Ringer (Handbells, Great Bell, the knell) ; Exhumed King (Cleave, Thrust ; Skull, Ribs, Sword) ; Crawling Hand, Wandering Soul, Biting Skull. Phases : *the open grave / Open grave / The earth weighs heavier!* ; *the hurried knell / Hurried knell / The knell quickens!* Cris : *Buried! / Unearthed! / The knell tolls! / The skull shatters! / The King rises! / The King is defeated*. Deux cris que la page ne montre pas, sur le modèle du crâne : « Les côtes se brisent ! » / *The ribs shatter!*, « L'épée se brise ! » / *The sword shatters!* *À confirmer par le propriétaire* | 5, 6 |
| C30 | L'écran du Fossoyeur | T | De la page (cqw = 1 % de la largeur). La fosse à gauche : 21,5 %, haut 31,5 %, large de 18,5 % ; trois trous de 5 × 7,57 cqw ; jauge haute de 1,5 cqw, `#a8702c`, « N / 34 ce tour ». La marque : rond de 2,5 cqw, `#f0b45c`, sur le haut de la carte. Cris « Enterrée ! », « Déterrée ! », 2,4 cqw, à 47 % | 1 (M44) |
| C31 | L'écran du Sonneur | T | La cloche : 55 %, haut 27,5 %, large de 11,2 % ; compte « c/10 » de 3,1 cqw, `#fff3c9`, rouge `#ff8a6b` à la dernière carte avant le glas ; un point par carte, 0,75 cqw ; « se tait » sans points. Cri « Le glas sonne ! −13 PV », les PV vraiment perdus, 2,4 cqw, à 49,5 %. **Tout absorbé** : « Le glas sonne ! » seul | 1 (M44), 6 |
| C32 | L'écran des os | T | Ni nom ni barre de boss. Os centrés à 39,6, 50 et 60,4 %, larges de 10,4 cqw, bas à 51,8 % ; barre de 8,6 × 1,35 cqw ; un os brisé reste à sa place, gris, opacité 0,28, « Brisé ». Le Roi tombe sans le son ni l'effet d'une mort. Fiche d'un os : ce que le briser coûte au Roi, jamais « Invoqué » | 1 (M44), 6 |
| C33 | Le sablier quand les côtes sont brisées | T | Au-dessus des côtes, comme sur la page ; si elles sont brisées, au-dessus du premier os debout. Sans cela, le compte disparaîtrait quand il presse. *Présenté le 20/12* | 6 |
| C34 | Le nom du lieu, en donnée | T | `name_fr` et `name_en` prennent l'article : « La Forêt » / « The Forest », « Le Cimetière » / « The Graveyard ». Aucun écran ne les lit aujourd'hui ; seul un test nomme « Forêt » (`location_catalog_test.dart:331`). L'article ne se déduit pas (« Les Enfers ») : il s'écrit. Un lieu n'entre dans aucune phrase, un boss si (C29). **C'est le lieu joué qui se nomme** : tant que les autres biomes manquent, les actes 3 à 5 affichent « La Forêt ». Le titre passe par l'ARB, une clé à deux valeurs : « Acte » est en français en dur, même en anglais (`map_screen.dart:197`) | 1 (M45), 5 |
| C35 | L'annonce | T | De la maquette : nom en gras, 76 px, `#4A3728`, sur un halo `#F3DDB3`, réduit s'il dépasse (largeur − 500 px, 700 au plus ; largeur − 60 sous 700 px), au-dessus du centre. Fondu de 2,9 s : 0,3 d'attente, 0,35 de montée, 1,65 de pleine lecture, 0,6 de sortie. Elle ne prend aucun clic. **Une fois par acte, sans exception** : `RunState` gagne un booléen, `actAnnounced`. **Toute ouverture d'acte le met à faux, dans l'écriture qui change acte, biome et carte** (`map_progression_manager.dart:64-83`). L'annonce attend qu'aucun choix de niveau ne couvre la carte, puis, **dès qu'elle part, le met à vrai et appelle `checkpointProvider.bump()`** : fermer le jeu pendant le fondu ne la rejoue pas. Aller-retour JSON sous le même nom ; clé absente : faux. Conséquence : la première sauvegarde d'une run naît à sa première carte, et non au premier nœud fait. Debug : « aller à l'acte », « acte suivant » et le choix du biome ouvrent un acte, donc annoncent ; « Acte (sans régénérer la carte) », non ; une run de debug ne sauve rien | 1 (M45), 8 |
| C36 | Repos, boutique, événement (point 5 de la fiche) | T | **Rien à faire** : un lieu sans image pour un écran garde le fond d'aujourd'hui (`location_backdrop.dart:25-26`). Le jour où une image existera, la déposer dans le dossier du lieu suffira | 8 |
| C37 | Les images | T | Export par `export_jeu.py` depuis `art_src/`, rien de redessiné : sprites, ombres, trois têtes (cadres et éclaircissement écrits dans chaque brief), trois os, deux décors de 640 × 360. Les cartes de la fosse sont des calques du Fossoyeur : elles ne vont pas dans son sprite | 1, 7 |
| C38 | L'ordre d'entrée | T | Le décor de la Forêt, dans son propre commit. Puis **un seul commit** : dossier du lieu, créatures, boss, os, M37, `pending`, `sync_assets`, tests relevés. Avant lui, les écrans se jugent sur une copie jetable du dépôt, où ces données entrent d'abord | 1 (A9) |
| C39 | La marche « ajouter un biome » | T | Écrite une fois, au README du chantier, depuis la fiche de cette vague et ce que l'entrée réelle aura appris ; les vagues 3 à 5 y renvoient. Pas de contrôle neuf dans le code : le seul trou connu, un lieu sans créature ordinaire, se compte à la main | 7, 8 |
| C40 | Essayer sans jouer dix actes | T | Une run de debug suffit : « aller à l'acte », biome de l'acte et boss de fin d'acte y sont déjà (`debug_run_tab.dart:91`, `107`, `127`). Le cahier part de là, et garde trois étapes : **la Forêt à l'acte 1**, son décor neuf ; un passage réel de l'acte 1 à l'acte 2, sauvegarde rechargée comprise ; **un acte de 6 à 10**, où les biomes se mêlent (M18, M19) | 8 |

Hors de la vague : à 390 px de large, la barre du haut de la carte ne montre déjà aucun titre ; là, seule l'annonce dirait le nom.

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Le test qui le garde (`test/unit/`) |
|:---|:---|
| Un combat fini n'ouvre plus rien, et un héros mort ne rejoue pas | `combat_controller_test.dart:996` ; `summon_test.dart:240` |
| La victoire attend le dernier ennemi, invoqués compris | `summon_test.dart:271` ; `combat_controller_test.dart:1793` |
| Un invoqué ne rapporte rien et ne déclenche ni passif ni relique | `summon_test.dart:343` |
| L'intention annoncée se joue après un passage de phase ; la liste neuve part ensuite de son début, **sauf `keepStep`** | 🔒 `combat_controller_test.dart:2151` et `2175` (B189) |
| Un coup mortel ne fait pas passer la phase | 🔒 `combat_controller_test.dart:2259` ; `phase_rules_test.dart:60` (B195) |
| Ce qui entre pendant une carte n'en reçoit rien | 🔒 `phase_entrance_test.dart:446` (B316) |
| Une signature compte comme une carte jouée | 🔒 `combat_signature_test.dart:357` (A12), `331` (Q-P1) |
| Les piles : main pleine, remélange, épuisement | `deck_controller_test.dart:298` et `461` |
| L'œuf éclot à la fin de la phase, au bout de son compte | `hatching_test.dart:92` |
| Le coup sans son Armure ne part pas | `cancelled_blow_test.dart:105` |
| Chaque effet a sa famille, et chaque famille son effet. **La tâche 1 étend ce test aux traits chiffrés, dans les deux sens, sans rien y retirer** ; le refus d'une famille inconnue (`encounter_rules_data.dart:795-800`) reste | `encounter_rules_data_test.dart:221` |
| Un lieu sans boss est refusé | `location_catalog_test.dart:309` ; `enemy_boss_data_test.dart:257` |
| La boucle suit l'ordre écrit, et change de lieu, d'acte et de carte en une écriture | `run_biome_test.dart:135` et `174` |
| Une partie rechargée reprend son biome et sa boucle ; le lieu joué suit la run, chargée comprise | `run_biome_test.dart:231` et `302` |

Aucun test existant ne garde que **les 38 ennemis livrés jouent pareil après la partie 1** : la tâche 1 pose un filet, la tâche 5 le supprime.

## 4. Les risques

1. **Une victoire donnée pendant la chute du Roi.** `executeTurn` déclare le combat gagné dès que l'écran n'a plus de carte d'ennemi, sans lire l'état (`heros_draft_game.dart:1336-1337`) ; si l'écran retire le Roi avant de montrer les os, « fin de tour » gagne. Aucun test ne joue cette scène. → **tâche 8** : la décision se lit dans l'état ; essai à la main, « fin de tour » pressé dès la chute.
2. **Le Roi relevé trop fort ou trop faible sans que rien ne le dise** : le plancher de la Puissance (C22), les PV arrondis depuis 119 et non depuis 42. Un écart de 1 ou 4 se confond avec la difficulté. → **tâche 4**, et relecture des chiffres de la page en **tâche 5**.
3. **La marque absente ou fausse au premier tour** : la main est piochée avant que l'ennemi existe. Un test qui initialise dans l'ordre inverse passerait quand même. → **tâche 2** : le test rejoue l'ordre de `game_screen.dart`.
4. **La mort pendant une carte.** Le glas peut tuer pendant que la carte vole encore : l'écran de mort passerait avant le coup. → **tâche 7** : le glas se montre à l'impact de la carte, la mort après ; essai à la main avec 1 PV.
5. **Le Cimetière entré à moitié** : un dossier oublié dans `pubspec.yaml` charge en développement et disparaît du jeu construit. → **tâche 10** : `sync_assets --check`, puis une version construite, et non lancée depuis le dépôt.
6. **La bascule de l'acte 1 à l'acte 2**, la première où le lieu change vraiment : titre, annonce, têtes des boss, décor, ennemis doivent changer ensemble, et rester après un rechargement. Les tests gardent la donnée, pas ce que l'écran en montre. → **tâche 10** : battre le boss de la Forêt, vérifier les cinq, recharger, vérifier encore.

## 5. Les tâches

Chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert ; jamais `dart format`. **Pas de test d'écran**, même sous forme de fonction pure de position, de taille ou de texte ; **aucun chiffre livré affirmé** : les tests emploient leurs propres ennemis. Un test d'avant l'ADR-137 qui affirme un chiffre du jeu ne sert pas de modèle. Chaque attendu chiffré se vérifie dans le code, pas dans ce fichier.

### Tâche 1 — les données et leurs refus

- **Fichiers** : `enemy_intent.dart`, `enemy_trait.dart`, `enemy_data.dart`, `enemy_phase_data.dart`, un modèle neuf pour `collapse`, `encounter_rules_data.dart`, `encounters.json` (familles seulement), `game_data_service.dart` (lien aux espèces des os), `phase_rules.dart`, `entity_descriptor.dart` ; les lecteurs des genres : compléments (`intent_texts.dart`, `IntentPips` compris, `enemy_sheet_view.dart`) et traits (`combat_entity.dart:630`, `status_readout.dart:221`) ; textes fr et en. Aucun `IntentKind` neuf : `model_extensions.dart` ne bouge pas.
- **Comportement** : C1 à C3, C8 pour les textes, C17. `intents` quitte les clés exigées de l'éditeur (`entity_descriptor.dart:699`), qui l'offre toujours par son gabarit. Chaque mécanisme se lit, se réécrit à l'identique et se met à l'échelle ; sans effet en combat, hors `keepStep`. Poser le filet : pour chaque ennemi livré, données lues et intentions mises à l'échelle à trois actes, comparées à une photo prise avant la tâche.
- **Tests** : « chaque refus de `bury`, `toll`, `unearth`, `perBuried`, `keepStep` et `collapse` nomme l'ennemi et la clé » ; « un aller-retour garde chaque mécanisme, copies de l'ennemi comprises » ; « un trait chiffré sans famille est refusé, une famille sans effet ni trait aussi » (`encounter_rules_data_test.dart:221`, étendu) ; « sans `intents` : admis pour l'os d'un `collapse`, refusé pour tout autre ennemi, un invoqué compris » ; « le seuil du déterrement suit les PV, le supplément par carte suit l'attaque » ; 🔒 « avec `keepStep`, le cycle garde son pas au passage, et l'annoncée se joue (B189) ».
- **Vérification** : `flutter test test/unit/enemy_trait_test.dart test/unit/enemy_phase_data_test.dart test/unit/enemy_effect_family_test.dart test/unit/encounter_rules_data_test.dart`, puis le filet.

### Tâche 2 — la fosse et le déterrement

- **Fichiers** : `combat_state.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `deck_controller.dart`, `enemy_instance.dart` (nombre de cartes enterrées, calculé comme `preyPv`), `enemy_effect_strategies.dart`, une règle pure neuve dans `lib/game/systems/`.
- **Comportement** : C4 à C11. Le compte des dégâts se fait en un seul endroit, là où l'état du combat s'écrit ; le déterrement se résout à un seul autre, que la carte, la signature et l'ouverture du tour appellent.
- **Tests** : 🔒 « la marque se pose après la pioche, main d'ouverture comprise, dans l'ordre de l'écran de combat » ; 🔒 « sortie de la main avant la fin du tour, défaussée ou épuisée, elle est sauvée ; gardée, elle est enterrée » ; « une carte piochée ensuite n'est jamais marquée » ; « main vide ou fosse pleine : il frappe, rien ne part » ; 🔒 « gelé, il n'enterre rien » ; « le compte additionne PV et Armure, en un coup ou en dix, et ignore la phase ennemie » ; 🔒 « la dernière enterrée revient, une fois par tour, en défausse si la main est pleine » ; « le supplément suit la fosse à l'instant » ; « porteur mort, combat qui continue : la fosse revient en défausse » ; « après le combat, le deck est entier ».
- **Vérification** : `flutter test` sur le fichier neuf, `deck_controller_test.dart` et `combat_controller_test.dart`.

### Tâche 3 — le glas

- **Fichiers** : `enemy_instance.dart` (compte et silence), `combat_controller.dart` (après une carte), `turn_phase_manager.dart` (fin du silence), l'interpréteur des effets d'ennemi.
- **Comportement** : C12 à C16. L'ordre est celui de C14, sur un seul chemin pour la carte et la signature.
- **Tests** : 🔒 « le glas tombe à la carte du seuil, sur l'Armure qu'elle vient de donner » ; 🔒 « une signature et une carte gratuite comptent, un effet répété compte une fois » ; 🔒 « jamais deux glas dans un tour ; le compte se garde d'un tour à l'autre et repart de zéro après un glas » ; 🔒 « passé sous le seuil avec un compte déjà atteint, il tombe à la carte suivante » ; 🔒 « la carte qui l'achève ne le déclenche pas » ; « gelé, il sonne » ; « absorbé par l'Armure, il déclenche *Ferveur* une fois, au tour du joueur » ; « le héros tué par le glas : ni victoire, ni tour, ni pioche ensuite ».
- **Vérification** : `flutter test` sur le fichier neuf et `combat_signature_test.dart`.

### Tâche 4 — la chute, les os, le relèvement *(à risque, revue à part)*

- **Fichiers** : `combat_state.dart` (l'ennemi en chute : tour, os brisés), `combat_controller.dart` (retrait des morts), `turn_phase_manager.dart` (relèvement, Armure reposée), `enemy_instance.dart`, une règle pure neuve pour ce que coûte chaque os, `debug_actions.dart` (« tout tuer » doit finir le combat), `combat_tally.dart`.
- **Comportement** : C18 à C25. Le retrait des morts garde une seule entrée. Les os brisés restent lisibles dans l'état, dans leur ordre : l'écran en aura besoin.
- **Tests** : 🔒 « la première chute ne vaut ni victoire, ni récompense, ni passif, ni relique » ; « la même chute par une carte, le Feu, le Poison ou une marque » ; 🔒 « la carte de la chute ne touche aucun os, ses dégâts en trop sont perdus » ; « cinq autres ennemis sur le plateau : les trois os entrent » ; « un os brisé ne rapporte rien et ne déclenche ni passif ni relique » ; « un os n'annonce rien et ne fait rien, la phase ennemie passe sans lui » ; « au relèvement, les os debout partent, sans récompense ni déclenchement » ; 🔒 « relevé après deux tours entiers, quelle que soit la phase de la chute ; un os gelé n'y change rien » (M46) ; 🔒 « chaque os brisé retire sa part, et elle seule ; sans épée, aucun coup ne garde l'ancien plancher » ; 🔒 « les trois brisés : victoire aussitôt, le Roi vaincu une seule fois, une seule récompense, un seul déclenchement des passifs et reliques de mort, dans le tour de la chute comme par le Feu du dernier tour » ; 🔒 « la seconde chute est la dernière » ; « il revient sans statut, par la première intention de son cycle » ; « au journal, il n'a qu'une ligne ».
- **Vérification** : `flutter test` sur le fichier neuf, `summon_test.dart`, `phase_entrance_test.dart`, `combat_controller_test.dart` et `test/unit/journal`.

### Tâche 5 — l'épreuve de la partie 1

- **Fichiers** : aucun du jeu ; une copie jetable du dépôt ; le filet, supprimé.
- **Comportement** : dans la copie, les trois boss entrent aux valeurs de C28 et se jouent à l'acte 2 par la logique seule. Relever les chiffres des pages : 184 PV, 34, 6, 20, 41 puis 34 ; 170 PV, 25, 2 × 3, 7 ; 119 PV, 20, 8, trois os de 23, puis 60 ou 30, 10 et 4, 11 d'Armure. Tout écart remonte avant la partie 2. Puis le filet de la tâche 1 passe une dernière fois et disparaît.
- **Vérification** : `git status` propre hors du filet retiré ; suite entière.

### La partie 2, prévue

- **Tâche 6** — l'écran du Fossoyeur : marque, fosse, jauge, pastille vivante (C8, C30).
- **Tâche 7** — l'écran du Sonneur : cloche, cri, glas à l'impact de la carte, mort après (C31).
- **Tâche 8** — l'écran du Roi : chute, os, sablier, relèvement ; `executeTurn` lit l'état (C32, C33). Un os sans intention ne montre ni pastille, ni « L'intention de… n'est pas encore connue » (`intent_texts.dart:342`). *À risque, revue à part.*
- **Tâche 9** — le nom du lieu dans le titre, et l'annonce (C34, C35) ; `location_catalog_test.dart:331` suit l'article ; test 🔒 « annoncé, sauvé, rechargé : l'acte ne s'annonce plus ; l'acte suivant s'annonce » (M45) ; le décor neuf de la Forêt, dans son propre commit.
- **Tâche 10** — **le Cimetière entre, d'un seul commit** (C27 à C29, C37, C38). Tests relevés : `real_bundle_load_test`, `audio_catalogue_test`, `enemy_phase_data_test`, `enemy_intent_test` (il lit `intents.first` sur chaque ennemi livré, `:2208` : un os n'en a pas), `flame_image_prefix_test`. La bascule se joue ici (risque 6). *À risque, revue à part.*
- **Tâche 11** — la revue d'ensemble, qui relit aussi le cahier de tests manuels ; la version construite ; la marche « ajouter un biome » au README (C39).

## 6. Les options écartées

- **Q1** — A, rien que le décor : le voyage passe inaperçu. B, le titre seul : discret, en haut d'un écran que l'on ne regarde pas.
- **Q2** — B, deux tours dont celui de la chute : les os n'empêcheraient presque jamais le relèvement.
- **Q3** — B, d'autres mots ; un passage muet, qui amenderait B309, n'a pas été proposé.
- **Q4** — B, une Faiblesse à chaque tour de la Main ; C, l'Âme à 4 : plus dures que leurs voisines de tier 1.
- **C1** — une classe de code par boss : rien de réutilisable pour les neuf boss à venir.
- **C5** — enterrer la carte avant la défausse de la main : il faudrait changer la fin du tour pour tous les combats.
- **C7** — la fosse comme une pile du deck : sauvegardée et lue partout, pour une règle d'un seul combat.
- **C10** — ne compter que les PV : l'Armure du Fossoyeur, s'il en reçoit, effacerait l'effort sans le dire.
- **C12** — ignorer les signatures : contraire à Q-P1.
- **C14** — le glas avant les effets de la carte : une carte d'Armure ne protégerait pas du glas qu'elle déclenche.
- **C17** — réécrire la liste pour que la phase commence au bon coup : faux une fois sur deux.
- **C18** — laisser le Roi sur le plateau à 0 PV : chaque lecteur des ennemis devrait apprendre à l'ignorer.
- **C19** — une barre à trois morceaux, sans vrais ennemis : cible, zone et statuts à refaire.
- **C26** — figer le joueur pendant le glas : un verrou de plus à toujours bien rendre.
- **C29** — « Le Fossoyeur », comme sur les maquettes : il faudrait un second nom pour les phrases, sur tous les ennemis.
- **C35** — lire « aucun nœud choisi » au lieu d'un champ : recharger au début de l'acte rejouerait l'annonce, contre M45.
- **C38** — entrer le lieu, puis les boss : le chargement refuse l'état intermédiaire.
- **C39** — refuser au chargement un lieu sans créature ordinaire : M19 l'admet, les autres biomes y suppléent.

---

**Vérification, premier tour (20/12)** : 1 bloquant, 1 moyen, 8 mineurs, 3 de rédaction. L'annonce se sauvegarde (C35) ; un os n'écrit pas d'intention, et le registre le contrôle (C2) ; la fin du Roi est précisée (C22, C23) ; la bascule entre actes devient un risque ; six choix visibles passent en P. Un point n'a pas été suivi : `model_extensions.dart` ne change pas, faute de genre d'intention neuf.
