# Vague 2 — `0.7.2` — le Cimetière : fichier de lot

> Fichier de lot de la [fiche de la vague 2](../vague_2_cimetiere.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 20/12/2026 sur `feat/v0.7.2-cimetiere` (`8624dd40`). Décisions acquises : M1 à M49 et A1 à A13 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. M44 accepte les trois pages de combat : [Fossoyeur](../../../presentations/2026-12-19_fossoyeur_combat/index.html), [Sonneur](../../../presentations/2026-12-19_sonneur_combat/index.html), [Roi](../../../presentations/2026-12-19_roi_combat/index.html).
>
> **Deux parties.** Partie 1 : les mécanismes des trois boss, dans les données et la logique. Partie 2 : l'écran, les images, les créatures, et l'entrée du Cimetière. La partie 1 est faite, son épreuve (tâche 5) exceptée ; les tâches de la partie 2 sont écrites sur son code, `a31d7e98`.
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change rien au jeu livré*. **Le Cimetière entre ensuite d'un seul commit** : un lieu sans boss, ou resté dans `pending` avec son dossier, fait échouer le chargement.

---

## 1. L'intention

Battre le boss de la Forêt mène ailleurs : un cimetière de nuit, ses morts, ses charognards, trois créatures neuves. Au bout, un boss parmi trois : le Fossoyeur enterre la carte qu'on garde, le Sonneur punit celui qui joue beaucoup de cartes, le Roi exhumé tombe en os et se relève si on ne les brise pas. La Forêt change de décor.

## 2. Les décisions

### 2.1. Les questions au propriétaire, et ses réponses

**Répondu le 20/12 : les quatre recommandations**, devenues M45 à M48 , où sont les options écartées. Quatre choix visibles de l'agent lui ont été présentés le même jour (C12, C14 et C15, C19, C33), puis sept autres confirmés (M49). **Attendent sa réponse : C41 à C47**, des textes et des gestes que ni une page ni une décision ne fixe ; le choix écrit est la recommandation.

- **Q1 → M45** — le nom du lieu dans le titre de la carte, et une annonce à l'ouverture de l'acte ([maquette](../../../presentations/2026-12-20_nom_du_lieu/index.html)), pour tous les biomes.
- **Q2 → M46** — pour briser les os, le reste du tour de la chute, puis deux tours entiers ; le sablier montre 2, 2, puis 1. **M46 l'emporte sur les étapes dessinées de la page du Roi**, qui en montrent un de moins.
- **Q3 → M47** — les mots du passage sous 50 %, nom de phase / état / cri. Fossoyeur, ⚰️ : « la fosse ouverte » / « Fosse ouverte » / « La terre pèse plus lourd ! ». Sonneur, 🔔 : « le glas pressé » / « Glas pressé » / « Le glas se presse ! ».
- **Q4 → M48** — les valeurs des trois créatures, à l'acte 1, celles du tableau.

| Tier 1 | PV | Par tour | Acte 2 : PV, coups | Ce qui l'équilibre |
|:---|:---:|:---|:---:|:---|
| Slime / Corbeau / Rat, pour comparer | 23 / 24 / 12 | 4 / 4 / 3 | 38, 7 / 40, 7 / 20, 5 | les repères ; moyenne du tier : 24 PV, 3,6 |
| **Main rampante** | 24 | 3 et Faiblesse 1 pour 1 tour, puis 4 | 40 ; 5 puis 7 | affaiblit un tour sur deux, comme le Squelette (tier 2) |
| **Âme errante** | 20 | 3, perce toute l'Armure | 33 ; 5 | peu de PV et un petit coup, mais rien ne l'arrête |
| **Crâne mordeur** | 20 | 2 × 2 | 33 ; 3 × 2 | 1 de moins que le Slime à l'acte 2, autant à l'acte 1 |

Critique 5 %, une place, comme presque tout le tier. M = 1,67 à l'acte 2.

### 2.2. Partie 1 — les mécanismes

T : tranchée par les huit filtres (orchestration §5). P : confirmée par le propriétaire (M49), ou à confirmer (C41 à C47). Les valeurs citées sont celles de l'acte 2, sauf mention.

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| C1 | La forme en donnée | T | Aucun nom de boss dans le code. **Un complément de coup**, `bury` ; **deux traits**, `unearth` et `toll` ; **un champ de coup**, `perBuried` ; **une clé de phase**, `keepStep` ; **un bloc d'ennemi**, `collapse`. Tout ennemi peut les porter | 4, 5 |
| C2 | Ce que le chargement refuse | T | Clé inconnue ou valeur sous 1 ; `bury` sans coup avant lui, ou deux `max` différents ; `unearth` ou `perBuried` sans `bury` ; `toll` dont `every` n'a pas une valeur par phase, racine comprise, ou dont l'effet n'est pas un unique coup vers le héros ; `keepStep` hors d'un cycle, avec une `opening`, ou sur une liste d'une autre longueur ; `collapse` sans pièce, à l'espèce inconnue, répétée, non `summonedOnly`, ou qui frappe, invoque ou éclôt. **Une espèce d'os n'écrit pas d'`intents`** : `EnemyData` l'admet sur un `summonedOnly` seulement, et le registre tranche, seul à voir les `collapse` | 5 |
| C3 | Les familles d'échelle | T | `bury` : `asWritten`. `perBuried` : `attack`, un champ de la ligne `damage`. `unearth` : `hp`. Le glas : la ligne `damage`. PV des os et Armure du Roi : la courbe de PV du boss. La table refuse toujours une ligne manquante ou inconnue, trait chiffré compris (`EnemyTrait.scaled`) | 1 (M29), 4 |
| **Fossoyeur** | | | | |
| C4 | La marque | T | Posée **une fois la pioche finie**, si l'intention annoncée porte `bury` : une carte de la main, au hasard, cartes Statut comprises (M41). **À l'ouverture, la main se pioche avant que l'ennemi existe** (`game_screen.dart:296`) : la marque se pose alors en fin d'initialisation du combat. Main vide ou fosse pleine : aucune marque. Elle ne change plus du tour | 1 (M44) |
| C5 | L'enterrement | T | À la Pelletée, après son coup. **La main est déjà défaussée à cet instant** (`game_screen.dart:575`) : la carte marquée est reprise dans la défausse. **Sortie de la main avant la fin du tour, jouée ou non**, défaussée *ou épuisée*, elle a perdu sa marque : elle est sauvée. Gelé : rien ne part | 1 (M44) |
| C6 | Une seule fosse | **P** | Une fosse et une marque par combat, celles du premier porteur dans l'ordre du plateau. S'il meurt et que le combat continue, la fosse se vide dans la défausse | 7, 8 |
| C7 | Où vit la fosse | T | Dans l'état du **combat**, jamais sauvegardé, neuf à chaque combat. Le deck complet n'est pas touché : tout revient à la fin, sans code | 5, 8 |
| C8 | Ce que disent l'annonce et la fiche | **P** | « Puis enterre la carte marquée ». **Quand rien ne partira** : « La fosse est pleine : il ne fait que frapper », ou « Aucune carte marquée » si la marquée est sortie de la main. La pastille pelle passe alors au gris | 6 |
| C9 | + 7 par carte enterrée | T | La valeur se lit sur la fosse **à chaque instant** : la pastille baisse dès qu'une carte est déterrée (41 → 34). 7 est arrondi d'abord, multiplié ensuite | 1 (M44), 6 |
| C10 | Déterrer : ce qui compte | T | Les PV **et** l'Armure que le porteur perd pendant le tour du joueur, quelle qu'en soit la source ; jamais plus que ce qu'il avait. Ni le Feu ni le Poison de la phase ennemie. Le compte repart à zéro à chaque tour du joueur | 1 (M44), 6 : la jauge dit « ce tour » |
| C11 | Déterrer : quand | T | Une fois la carte jouée et les morts retirés, avant le glas ; aussi à la fin de l'ouverture du tour, après la marque, si une relique a déjà fait le compte. La dernière enterrée revient, une fois par tour, sans jamais être marquée ce tour-là | 1 (M44) |
| **Sonneur** | | | | |
| C12 | Ce que la cloche compte | T | Toute carte jouée, à 0 de mana comprise ; un effet répété compte une fois. **Une signature compte** (Q-P1) | 1 |
| C13 | Le seuil | T | 10, puis 8 sous 50 %. Celui que la cloche **montrait avant la carte** : franchi par une carte, le seuil neuf ne vaut qu'à la suivante | 1 (M44) |
| C14 | Le moment du glas | T | Tout à la fin de la carte : effets, passifs, reliques, morts retirés, déterrement, puis le glas, sur l'Armure que la carte vient de donner. Porteur mort, héros mort ou combat fini : pas de glas. Gel : la cloche n'est pas une action, elle sonne | 1 (M44) |
| C15 | Le calcul du coup | T, *Ferveur* **P** | Celui de tout coup d'ennemi : Armure, Faiblesse du Sonneur, Vulnérable du héros. **Le héros peut en mourir pendant son tour**, comme du Poison. **Absorbé par l'Armure, il déclenche *Ferveur*** ; l'ôter ferait une exception au seul glas | 5 |
| C16 | Le silence | T | Après un glas, compte à zéro ; les cartes suivantes du tour ne comptent pas. La cloche reprend au tour du joueur suivant | 1 (M44) |
| C17 | « Un tour sur deux » au passage | T | Une phase remet le cycle au début, d'où deux Pelletées de suite ; `keepStep` garde le pas. L'intention annoncée se joue toujours (B189). Les boss livrés ne l'écrivent pas | 1 (M44, B189), 4 |
| **Roi** | | | | |
| C18 | La chute | T | À 0 PV la première fois, **au moment où l'on retire les morts**, le Roi quitte le plateau sans être vaincu : gardé à part dans l'état du combat, ni XP, ni or, ni relique, ni passif de mort. Statuts et charges effacés, dégâts en trop perdus. Vaut pour toute cause : carte, Feu, Poison, marque | 1 (M44) |
| C19 | Les os | T | De vrais ennemis, d'espèces `summonedOnly`, liés au Roi comme des invoqués : **un os brisé ne rapporte ni ne déclenche rien**. Ils n'agissent jamais ; un Gel n'y retarde rien | 1 (M44), 4 |
| C20 | Leur entrée | T | Après la carte de la chute, qui ne les touche pas (même règle que B316). Crâne, côtes, épée, dans cet ordre, à la place du Roi. La limite de six ennemis ne les refuse jamais | 1, 8 |
| C21 | Le compte | T | Relèvement à la fin de la phase ennemie, deux tours après celui de la chute : le reste de ce tour, puis deux tours entiers. **La victoire passe d'abord** : un dernier os brisé par le Feu de cette phase empêche le relèvement | 1 (M44, M46) |
| C22 | Le Roi relevé | T | Même ennemi, même récompense ; ses PV max restent 119, il en retrouve la moitié, **60**, ou **30** sans crâne. Sans épée, coups divisés par deux **et sa Puissance de frappe aussi** : un coup unique ne descend jamais sous elle. Côtes entières : 11 d'Armure dès le relèvement, reposée à la fin de chaque phase ennemie. **Les os encore debout quittent alors le plateau**, sans récompense, ni passif, ni relique. Il annonce la Taille. Il ne retombe pas en os | 1 (M44) |
| C23 | La fin du combat | **P** | Une seule victoire et une seule récompense : à la seconde chute, ou au troisième os brisé, y compris dans le tour de la chute. **Au troisième os, le Roi est vaincu à cet instant, comme à sa seconde chute** : `onEnemyKilled`, passifs et reliques compris, une seule fois. En chute, un plateau vide ne vaut pas victoire | 1 (M44) |
| C24 | La cible | **P** | La sélection tombe avec le Roi. Aucun os n'est choisi d'office : le joueur décide lequel briser | 6 |
| C25 | Le journal de run | T | Chaque glas est rangé dans « autre ». Le Roi n'y figure qu'une fois, ses deux vies réunies ; chaque os a sa ligne | 8 |
| C26 | Aucun écran bloqué | T | Rien ne verrouille le joueur : le verrou de la carte en cours et celui de la phase ennemie suffisent. **Une seule exception : C47** | 8 |

### 2.3. Partie 2 — le Cimetière à l'écran et en donnée

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| C27 | La répartition | T | M37 à la lettre, dans la clé `locations` de chaque créature : neuf passent au Cimetière, trois sont partagées, 22 restent en Forêt | 1 (M37) |
| C28 | Les valeurs des boss | T | Celles des pages, à l'acte 1. Fossoyeur 65 PV, Pelletée 4, Coup de pelle 14, + 5 par carte, fosse de 3, déterrer 12. Sonneur 60 PV, Clochettes 2 × 2, Bourdon 5, glas 18. Roi 42 PV, Taille 14, Estoc 6 perçant, os 8, Armure 4. **`baseDamage` = leur plus petit coup unique : 4, 5, 6** ; plus haut, il relèverait ce coup. **Aucun `critChance`** : le glas tombe au chiffre annoncé | 1 (M44), 2 |
| C29 | Les noms | **P** | **Sans article, dans les deux langues**, comme tous les ennemis livrés : « Fossoyeur », « Sonneur de glas », « Roi exhumé ». Le même champ sert des phrases : « L'intention de Le Fossoyeur ». Les cris, écrits entiers, le gardent. *Anglais* : Gravedigger (Shovelful, Spade Blow) ; Knell Ringer (Handbells, Great Bell, the knell) ; Exhumed King (Cleave, Thrust ; Skull, Ribs, Sword) ; Crawling Hand, Wandering Soul, Biting Skull. Phases : *the open grave / Open grave / The earth weighs heavier!* ; *the hurried knell / Hurried knell / The knell quickens!* Cris : *Buried! / Unearthed! / The knell tolls! / The skull shatters! / The King rises! / The King is defeated*. Deux cris que la page ne montre pas : « Les côtes se brisent ! » / *The ribs shatter!*, « L'épée se brise ! » / *The sword shatters!* | 5, 6 |
| C30 | L'écran du Fossoyeur | T | De la page. cqw = 1 % de la largeur d'un écran 16:9, soit 19,2 px réf de HUD, à l'unité `hudUnit` ; les ancres restent en % de l'écran. La fosse à gauche : 21,5 %, haut 31,5 %, large de 18,5 % ; trois trous de 5 × 7,57 cqw ; jauge haute de 1,5 cqw, `#a8702c`, « N / 34 ce tour », absente en phase ennemie. La marque : rond de 2,5 cqw, `#f0b45c`, sur le haut de la carte. Cris « Enterrée ! », « Déterrée ! », 2,4 cqw, à 47 % | 1 (M44) |
| C31 | L'écran du Sonneur | T | La cloche : 55 %, haut 27,5 %, large de 11,2 % ; compte « c/10 » de 3,1 cqw, `#fff3c9`, rouge `#ff8a6b` à la dernière carte avant le glas ; un point par carte, 0,75 cqw ; « se tait » sans points. Cri « Le glas sonne ! −13 PV », les PV vraiment perdus, 2,4 cqw, à 49,5 %. **Tout absorbé** : « Le glas sonne ! » seul | 1 (M44), 6 |
| C32 | L'écran des os | T | Ni nom ni barre de boss. Os centrés à 39,6, 50 et 60,4 %, à l'échelle du Roi, leur bas à 51,8 % **du bas de l'écran** ; nom, sablier, barre empilés au-dessus, **sans marque de tier ni pastille** ; barre de 8,6 × 1,35 cqw ; un os brisé reste à sa place, gris, opacité 0,28, « Brisé ». Le Roi tombe sans le son ni l'effet d'une mort. Fiche d'un os : ce que le briser coûte au Roi, jamais « Invoqué » | 1 (M44), 6 |
| C33 | Le sablier quand les côtes sont brisées | T | Au-dessus des côtes, comme sur la page ; si elles sont brisées, au-dessus du premier os debout | 6 |
| C34 | Le nom du lieu, en donnée | T | `name_fr` et `name_en` prennent l'article : « La Forêt » / « The Forest », « Le Cimetière » / « The Graveyard ». Seul un test nomme « Forêt » (`location_catalog_test.dart:331`). Un lieu n'entre dans aucune phrase, un boss si (C29). **C'est le lieu joué qui se nomme** : tant que les autres biomes manquent, les actes 3 à 5 affichent « La Forêt ». Le titre passe par l'ARB, une clé à deux valeurs, à la place de « Acte » écrit en dur (`map_screen.dart:197`) | 1 (M45), 5 |
| C35 | L'annonce | T | De la maquette : nom en gras, 76 px, `#4A3728`, sur un halo `#F3DDB3`, réduit s'il dépasse (largeur − 500 px, 700 au plus ; largeur − 60 sous 700 px), au-dessus du centre. Fondu de 2,9 s : 0,3 d'attente, 0,35 de montée, 1,65 de pleine lecture, 0,6 de sortie. Elle ne prend aucun clic. **Une fois par acte, sans exception** : `RunState` gagne un booléen, `actAnnounced`. **Toute ouverture d'acte le met à faux, dans l'écriture qui change acte, biome et carte** (`map_progression_manager.dart:64-83`). L'annonce attend que la carte soit l'écran du dessus (`ModalRoute.isCurrent` : **elle reste montée et se reconstruit sous le combat**, où l'acte s'ouvre) et qu'aucun choix de niveau ne la couvre, puis, **dès qu'elle part, le met à vrai et appelle `checkpointProvider.bump()`** : fermer le jeu pendant le fondu ne la rejoue pas. Clé absente du JSON : faux. La première sauvegarde d'une run naît donc à sa première carte. En debug, tout ce qui régénère la carte annonce | 1 (M45), 8 |
| C36 | Repos, boutique, événement (point 5 de la fiche) | T | **Rien à faire** : un lieu sans image pour un écran garde le fond d'aujourd'hui (`location_backdrop.dart:25-26`) | 8 |
| C37 | Les images | T | Export par `export_jeu.py` depuis `art_src/` : sprites, ombres, trois têtes, trois os, deux décors de 640 × 360. **Un seul dessin manque : l'ombre de chaque os**, que le jeu exige (`shadowPath`) et que `roi_exhume_os.aseprite` n'a pas ; une ellipse par le code, comme celle du Roi | 1, 7 |
| C38 | L'ordre d'entrée | T | Le décor de la Forêt, dans son propre commit. Puis **un seul commit** : dossier du lieu, créatures, boss, os, M37, `pending`, `sync_assets`, tests relevés. Avant lui, les écrans se jugent sur une copie jetable du dépôt, où ces données entrent d'abord | 1 (A9) |
| C39 | La marche « ajouter un biome » | T | Écrite une fois, au README du chantier, depuis la fiche de cette vague et ce que l'entrée réelle aura appris ; les vagues 3 à 5 y renvoient. Pas de contrôle neuf : le seul trou connu, un lieu sans créature ordinaire, se compte à la main | 7, 8 |
| C40 | Essayer sans jouer dix actes | T | Une run de debug suffit : « aller à l'acte », biome de l'acte et boss de fin d'acte y sont déjà (`debug_run_tab.dart:91`, `107`, `127`). Le cahier part de là, et garde trois étapes : la Forêt à l'acte 1, son décor neuf ; un vrai passage à l'acte 2, rechargé ; un acte de 6 à 10, où les biomes se mêlent (M18, M19) | 8 |
| C41 | Les traits du Fossoyeur et du Sonneur | **P** | Écrits par la tâche 1, lus dans la barre, le tiroir et la fiche : ⛏️ « Déterrer : 34 » / *Unearth: 34* ; 🔔 « Glas » / *Knell* ; `traitTollHint` : les garder. `traitUnearthHint` se lit comme si le héros perdait les PV ; le récrire : « S'il perd {value} PV et Armure réunis pendant votre tour, il rend la dernière carte enterrée, une fois par tour. » / *If it loses {value} HP and Armor combined during your turn, it gives back the last buried card, once per turn.* | 6 |
| C42 | `perBuried` dans la phrase du coup | **P** | Après elle, infobulle et fiche : « Dont 7 par carte enterrée. » / *Includes 7 per buried card.* Le nombre annoncé les compte déjà | 6 |
| C43 | `collapse` dans la fiche | **P** | Avant la chute, 🦴 « Tombe en morceaux » / *Falls apart* : « À 0 PV la première fois, il se brise : Crâne, Côtes, Épée. Tous brisés, il est vaincu ; sinon il se relève après 2 tours entiers, à 50 % de ses PV. » / *The first time it drops to 0 HP, it breaks apart: Skull, Ribs, Sword. Break them all and it is defeated; otherwise it rises after 2 full turns with 50% of its HP.* Relevé, 🦴 « Relevé » / *Risen* : « Sa prochaine chute est la dernière. » / *Its next fall is its last.*, puis, côtes entières, « Il reprend 11 d'Armure à chaque tour. » / *It regains 11 Armor each turn.* | 6 |
| C44 | La fiche d'un os | **P** | Intention : « N'agit pas. » / *Does not act.* À la place d'« Invoqué », 🦴 « Une fois brisé » / *Once broken* : « Il se relèvera à 25 % de ses PV au lieu de 50 %. » / *It will rise with 25% of its HP instead of 50%.* ; « Il n'aura plus 11 d'Armure à chaque tour. » / *It will no longer regain 11 Armor each turn.* ; « Ses coups seront réduits à 50 %. » / *Its blows will be cut to 50%.* | 6 |
| C45 | L'anglais des repères | **P** | *The pit* ; *N / 34 this turn* ; *silent* ; *Broken* ; *The Graveyard — Act 2* ; *The knell tolls! −13 HP* | 5 |
| C46 | Les gestes | **P** | **Pelle** : porteur gelé, la marque de la carte grise aussi. Enterrée, la carte tombe dans son trou ; déterrée, elle en part vers la main, ou la défausse. **Glas** : la cloche balance, le Sonneur s'élance, l'écran tremble brièvement ; son `enemy_attack`, aucun son de cloche n'existant. **Roi** : à la chute, il s'efface en 0,4 s, les os tombent de sa hauteur, l'écran tremble ; au relèvement, les os s'effacent, il grandit depuis ses pieds en 0,4 s, l'écran tremble ; son `impact` aux deux | 6 |
| C47 | « Le Roi est vaincu » | **P** | Aujourd'hui, la récompense s'ouvre à l'instant où l'état change, avant même l'impact (`game_screen.dart:621`) : le cri de la page ne se verrait pas. Pour un ennemi à `collapse` seulement, elle attend l'impact, puis 1,2 s. Le même cri aux deux fins. **C'est un verrou** : P2 | 6 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Le test qui le garde (`test/unit/`) |
|:---|:---|
| Un combat fini n'ouvre plus rien, et un héros mort ne rejoue pas | `combat_controller_test.dart:997` ; `summon_test.dart:240` |
| La victoire attend le dernier ennemi, invoqués compris | `summon_test.dart:271` ; `combat_controller_test.dart:1794` |
| Un invoqué ne rapporte rien et ne déclenche ni passif ni relique | `summon_test.dart:343` |
| L'intention annoncée se joue après un passage de phase ; la liste neuve part ensuite de son début, **sauf `keepStep`** | 🔒 `combat_controller_test.dart:2152` et `2176` (B189), `2197` (`keepStep`) |
| Un coup mortel ne fait pas passer la phase | 🔒 `combat_controller_test.dart:2350` ; `phase_rules_test.dart:60` (B195) |
| Ce qui entre pendant une carte n'en reçoit rien | 🔒 `phase_entrance_test.dart:446` (B316) |
| Une signature compte comme une carte jouée | 🔒 `combat_signature_test.dart:357` (A12), `331` (Q-P1) |
| Les piles : main pleine, remélange, épuisement | `deck_controller_test.dart:298` et `492` |
| L'œuf éclot à la fin de la phase, au bout de son compte | `hatching_test.dart:92` |
| Le coup sans son Armure ne part pas | `cancelled_blow_test.dart:105` |
| Chaque effet a sa famille, et chaque famille son effet. Traits chiffrés compris | `encounter_rules_data_test.dart:222` |
| La fosse, le glas, la chute | 🔒 `pit_test.dart`, `toll_test.dart`, `collapse_test.dart` (M44, M46) |
| Un lieu sans boss est refusé | `location_catalog_test.dart:309` ; `enemy_boss_data_test.dart:257` |
| La boucle suit l'ordre écrit, et change de lieu, d'acte et de carte en une écriture | `run_biome_test.dart:135` et `174` |
| Une partie rechargée reprend son biome et sa boucle ; le lieu joué suit la run, chargée comprise | `run_biome_test.dart:231` et `302` |

Aucun test existant ne garde que **les 38 ennemis livrés jouent pareil après la partie 1** : le filet de la tâche 1 le garde, la tâche 5 le supprime.

## 4. Les risques

1. **Une victoire donnée pendant la chute du Roi.** `executeTurn` déclare le combat gagné dès que l'écran n'a plus de carte d'ennemi, sans lire l'état (`heros_draft_game.dart:1336-1337`) ; le Roi retiré avant les os, « fin de tour » gagne. → **tâche 8** : la décision se lit dans l'état ; essai à la main, « fin de tour » pressé dès la chute.
2. *Clos par la partie 1* : les chiffres du Roi relevé.
3. **Deux images du même instant.** L'état change au lâcher de la carte, l'écran à l'impact. Une fosse, une cloche ou un os lus sur l'état avancent avant le coup, et le Roi et ses os se voient ensemble. → **tâches 6 à 8** : tout se lit sur l'état *montré*.
4. **La mort pendant une carte.** Le glas peut tuer pendant que la carte vole encore : l'écran de mort passerait avant le coup. → **tâche 7** : le glas se montre à l'impact de la carte, la mort après ; essai à la main avec 1 PV.
5. **Le Cimetière entré à moitié** : un dossier oublié dans `pubspec.yaml` charge en développement et disparaît du jeu construit. → **tâche 10** : `sync_assets --check`, puis une version construite, et non lancée depuis le dépôt.
6. **La bascule de l'acte 1 à l'acte 2** : titre, annonce, têtes des boss, décor, ennemis doivent changer ensemble, et rester après un rechargement. → **tâche 10** : battre le boss de la Forêt, vérifier les cinq, recharger, vérifier encore.

## 5. Les tâches

Chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert ; jamais `dart format`. **Pas de test d'écran**, même sous forme de fonction pure de position, de taille ou de texte ; **aucun chiffre livré affirmé** : les tests emploient leurs propres ennemis. Un test d'avant l'ADR-137 ne sert pas de modèle.

### Tâches 1 à 4 — faites, 2 602 tests verts

- **Tâche 1, les données et leurs refus** (`7b086787`) : C1 à C3, C17 ; les formes JSON dans `task-1-report.md`. 🔒 « avec `keepStep`, le cycle garde son pas au passage, et l'annoncée se joue (B189) ».
- **Tâche 2, la fosse et le déterrement** (`36e8f402`) : C4 à C11 ; `CombatState.pit`, `PitRules`. 🔒 « la marque se pose après la pioche, main d'ouverture comprise, dans l'ordre de l'écran de combat » ; 🔒 « sortie de la main avant la fin du tour, défaussée ou épuisée, elle est sauvée ; gardée, elle est enterrée » ; 🔒 « gelé, il n'enterre rien » ; 🔒 « la dernière enterrée revient, une fois par tour, en défausse si la main est pleine ».
- **Tâche 3, le glas** (`cad7dbc4`) : C12 à C16 ; `EnemyInstance.bell`. 🔒 « le glas tombe à la carte du seuil, sur l'Armure qu'elle vient de donner » ; 🔒 « une signature et une carte gratuite comptent, un effet répété compte une fois » ; 🔒 « jamais deux glas dans un tour ; le compte se garde d'un tour à l'autre et repart de zéro après un glas » ; 🔒 « passé sous le seuil avec un compte déjà atteint, il tombe à la carte suivante » ; 🔒 « la carte qui l'achève ne le déclenche pas ».
- **Tâche 4, la chute, les os, le relèvement** (`a31d7e98`, revue à part, approuvée) : C18 à C25 ; `CombatState.fallen`, `CollapseRules`. 🔒 « la première chute ne vaut ni victoire, ni récompense, ni passif, ni relique » ; 🔒 « la carte de la chute ne touche aucun os, ses dégâts en trop sont perdus » ; 🔒 « relevé après deux tours entiers, quelle que soit la phase de la chute ; un os gelé n'y change rien » (M46) ; 🔒 « chaque os brisé retire sa part, et elle seule ; sans épée, aucun coup ne garde l'ancien plancher » ; 🔒 « les trois brisés : victoire aussitôt, le Roi vaincu une seule fois, une seule récompense, un seul déclenchement des passifs et reliques de mort, dans le tour de la chute comme par le Feu du dernier tour » ; 🔒 « la seconde chute est la dernière ».

### Tâche 5 — l'épreuve de la partie 1

- **Fichiers** : aucun du jeu ; une copie jetable du dépôt ; le filet, supprimé.
- **Comportement** : dans la copie, les trois boss entrent aux valeurs de C28 et se jouent à l'acte 2 par la logique seule. Relever les chiffres des pages, listés dans `task-5-brief.md`. Tout écart remonte avant la partie 2. Puis le filet de la tâche 1 passe une dernière fois et disparaît.
- **Vérification** : `git status` propre hors du filet retiré ; suite entière.

### Tâche 6 — l'écran du Fossoyeur

- **Fichiers** : un composant neuf pour la fosse et un tracé neuf pour la pelle, sur le modèle de `pierce_glyph.dart` ; `state_sync_system.dart`, `card_component.dart`, `intent_texts.dart`, `ornament_paint.dart`, `intent_pip_chip.dart`, `intent_tooltip.dart`, `enemy_sheet_view.dart` et son panneau, `pit_rules.dart`, ARB.
- **Comportement** : C8, C30, C42, C45, C46. **La pelle est dessinée sur la page** (chemin SVG `pelle`) : elle remplace `Icons.move_to_inbox_rounded`. Phrase et pastille lisent `state.pit`, que ni `IntentTexts.finished` ni `IntentPips.of` ne reçoivent : sans carte marquée, `intentPitFull` si la fosse est pleine, sinon `intentNoMarkedCard`, pastille grise. Porteur gelé, la pastille l'est déjà (`losesAction`). Fosse, jauge et pastille attendent l'impact, comme les ennemis ; la carte déterrée n'entre en main qu'en quittant son trou. La jauge, sur `effort` et `unearthThreshold`, plafonne sa barre, pas son nombre. La fosse ne prend aucun clic.
- **Tests** : dans `pit_test.dart`, « ce que l'annonce peut dire : la marquée partira, la fosse est pleine, aucune carte marquée ».
- **Vérification** : suite entière ; l'écran, sur la copie jetable où les boss de l'épreuve sont entrés.

### Tâche 7 — l'écran du Sonneur

- **Fichiers** : un composant neuf pour la cloche ; `enemy_card.dart`, `player_agency.dart` et ses deux appelants, `game_screen.dart`, ARB.
- **Comportement** : C31, C45, C46. La cloche se lit sur l'instance **montrée**, jamais sur l'état. Glas tombé : `next.bell.tolls > instance.bell.tolls` dans `_applyInstance`, le cri sur `lastHpLost` ; le nombre flottant du héros reste, comme à tout coup. Un compte au-dessus du seuil neuf se montre tel quel (« 9/8 »), en rouge. **L'écran de mort attend `isCardAnimating`**, et les sept lectures de `isDead` de `build` avec lui. Pas de verrou neuf : `playAnimation` finit par `onComplete` dans chacune de ses branches. Par une signature, rien ne vole : le glas et l'écran de mort arrivent ensemble. **Un héros mort ne lâche plus de carte** : `canPlayerAct` reçoit sa mort, au seul endroit que lisent l'écran et Flame.
- **Tests** : `champion_reveal_guard_test.dart:211`, sa table étendue : « un héros mort ne peut pas agir ».
- **Vérification** : ce test, puis la suite entière ; essai avec 1 PV, par une carte puis par une signature.

### Tâche 8 — l'écran du Roi *(à risque, revue à part)*

- **Fichiers** : une carte d'os neuve, à côté de `boss_card.dart` ; `state_sync_system.dart`, `layout_system.dart`, `heros_draft_game.dart`, `game_screen.dart`, `enemy_card.dart`, `status_readout.dart`, `intent_texts.dart`, `enemy_sheet_view.dart` et son panneau ; `enemy_collapse.dart`, `entity_descriptor.dart`, ARB.
- **Comportement** : C24, C32, C33, C43, C44, C46, C47.
  - **Les cris du Roi s'écrivent dans son JSON**, comme celui d'une phase : `rise` et `defeat` sur `collapse`, `broken` sur chaque pièce, chacun en `_fr` et `_en`, exigés. La tâche 1 refuse ces clés aujourd'hui.
  - **Chute ou mort** : l'id est dans `fallen`, ou dans `defeatedEnemies`. La chute se montre à l'impact, quand les os entrent, et non à la fin de la carte comme une mort. `hasRisen` sans carte : il se relève.
  - **Un os** a sa carte à lui : `_cardFor` lui donnerait la marque du tier 1 (`state_sync_system.dart:274`). Brisé, il reste en gris, hors des cibles, jusqu'au relèvement ou à la victoire. Au troisième, son entrée de `fallen` a disparu : lire l'état d'avant.
  - **Le sablier** montre `turnsLeftOn(turnCount)`.
  - **La fin de tour** : `enemyCards.isEmpty` (`heros_draft_game.dart:1336`) devient `isCombatEnded` de l'état, par un rappel que `GameScreen` branche : Flame ne lit aucun provider.
  - **Un os gelé** : ni tremblement ni pause, mais `onResolveEnemyIntent` reste appelé, qui dépense le gel.
- **Tests** : `boss_mechanisms_data_test.dart` : « un cri manquant est refusé, la clé nommée », l'aller-retour étendu. L'attente de C47, dans un objet sans widget : **« chaque sortie, une fois »** (P2) — la carte finie puis 1,2 s ; aucune carte en vol ; l'écran quitté.
- **Vérification** : ces tests, `collapse_test.dart`, la suite entière ; « fin de tour » pressé dès la chute, sur la copie.

### Tâche 9 — le nom du lieu, et le décor de la Forêt

- **Fichiers** : `run_controller.dart`, `map_progression_manager.dart`, `map_screen.dart`, un widget neuf pour l'annonce, `locations/forest/location.json`, ARB. **Dans son propre commit**, `locations/forest/combat.png`, par `python export_jeu.py ../decors/forest/arene/forest_arene_matin_detail.aseprite ../../assets/data/locations/forest/combat.png --taille 640x360`, depuis `art_src/tools/`.
- **Comportement** : C34, C35. Sans lieu, le titre reste « Carte du Monde ».
- **Tests** : 🔒 « annoncé, sauvé, rechargé : l'acte ne s'annonce plus ; l'acte suivant s'annonce » (M45), dans le groupe « la reprise » ; `actAnnounced` dans `run_state_persistence_test.dart` ; `location_catalog_test.dart:331` prend l'article.
- **Vérification** : ces trois fichiers et `checkpoint_autosave_test.dart`.

### Tâche 10 — le Cimetière entre, d'un seul commit *(à risque, revue à part)*

- **Fichiers** : `locations/graveyard/` ; neuf dossiers d'ennemis : trois créatures, trois boss, trois os ; `locations` des douze ennemis de M37 ; `encounters.json` (`pending`) ; `pubspec.yaml` ; `creature_boss_sprite.py`, `roi_exhume_os.aseprite`, le README des outils, `INDEX.md`.
- **Comportement** : C27 à C29, C37, C38, M47, M48. **Les JSON des boss et des os viennent de l'épreuve** (`.superpowers/sdd/vague_2_cimetiere_lourd_spec/epreuve/`), complétés des cris de la tâche 8. Depuis `art_src/tools/`, les images, une commande par sortie :
  - `python export_jeu.py ../sprites/<source>.aseprite ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <T>`, puis `sprite_shadow.png` avec `--calques Ombre`. `<source>` et `<T>` : `main_rampante/tier_1/main_rampante` 140x167, `ame_errante/tier_1/ame_errante` 114x187, `crane_mordeur/tier_1/crane_mordeur` 92x137, `fossoyeur/boss/fossoyeur` 398x439, `sonneur_glas/boss/sonneur_glas` 528x465, `roi_exhume/boss/roi_exhume` 360x477 ;
  - les têtes, la même, `--calques Créature`, vers `head.png` : Fossoyeur `--tete 110,80,280,250 --eclaircir 1.4`, Sonneur `--tete 186,4,352,170 --eclaircir 1.25`, Roi `--tete 90,2,262,174` ;
  - les os, de `roi_exhume/boss/roi_exhume_os`, `--taille 459x273`, découpés par `--tete`, au même cadre pour l'os et son ombre : `Crâne` `0,110,102,273`, `Côtes` `107,100,283,273`, `Épée` `284,4,425,273`. Leurs trois calques d'ombre se dessinent d'abord (C37) ;
  - le décor : `python export_jeu.py ../decors/graveyard/arene/graveyard_arene_abbaye_detail.aseprite ../../assets/data/locations/graveyard/combat.png --taille 640x360`.
- **Tests relevés** : `real_bundle_load_test` et `audio/audio_catalogue_test` (38 ennemis, puis 47) ; `flame_image_prefix_test` (97 images, puis 115) ; `enemy_intent_test.dart:2208`, qui lit `intents.first` : un os n'en a pas ; `enemy_phase_data_test`.
- **Vérification** : `dart run tool/sync_assets.dart`, puis `--check` ; la suite entière ; le risque 6, à la main.

### Tâche 11 — la revue d'ensemble

- **Fichiers** : le README du chantier (C39) ; `docs/superpowers/reports/2026-12-20-biomes-vague-2-tests-manuels.md`.
- **Comportement** : la marche « ajouter un biome » part de celle de la [fiche](../vague_2_cimetiere.md), complétée de l'article du nom, des exports, des tests relevés, et du compte à la main des créatures du lieu par tier (M39). La revue relit aussi le cahier (P7), chaque attendu vérifié dans le code (P10).
- **Vérification** : `flutter build web`, servi hors du dépôt : un acte 2 entier, ses images comprises.

**Le cahier, amorcé** : la bascule de l'acte 1 à l'acte 2, puis après rechargement ; l'annonce, une fois, jamais sous un choix de niveau ni sous le combat ; la marque au premier tour, gelé, fosse pleine ; la carte déterrée main pleine ; le glas absorbé, à 1 PV, par une signature, au passage sous 50 % ; le Roi tombé par une carte, une zone, le Feu, le Poison ; « fin de tour » dès la chute ; un os gelé ; les trois os brisés dans le tour, puis par le Feu du dernier ; chaque os debout au relèvement ; la fiche du Roi avant, après, et celle de chaque os ; 390 px de large, la fosse et le héros ; l'anglais ; un acte de 6 à 10.

## 6. Les options écartées

- **C1** — une classe de code par boss : rien de réutilisable pour les neuf boss à venir.
- **C35** — lire « aucun nœud choisi » au lieu d'un champ : recharger au début de l'acte rejouerait l'annonce, contre M45.
- **C43** — écrire « os » : le mécanisme sert tout ennemi.
- **C47** — le cri dans une notification, au-dessus du carrousel : loin des os, et après eux.
- **C38** — entrer le lieu, puis les boss : le chargement refuse l'état intermédiaire.
- **C39** — refuser au chargement un lieu sans créature ordinaire : M19 l'admet, les autres biomes y suppléent.

---

**Vérifié une fois le 20/12**, avant la partie 2 ; constats appliqués.
