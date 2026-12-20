# Cadrage — les biomes et la finale : la forme d'une run

> **Statut** : cadrage ouvert le 18/12/2026 avec le propriétaire. Les décisions **M1 à M54** (§3) sont les siennes. M1 à M24 ont été redites et confirmées une à une ; **M25 à M36** viennent de sa relecture du [fichier de lot de la vague 1](../chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md), le 18/12, et amendent M15 et M22 ; **M37 à M39** viennent du cadrage de la répartition du Cimetière, le 19/12, et **M40 à M44** du cadrage de ses trois boss, les 19 et 20/12, **M45 à M50** de sa relecture du [fichier de lot de la vague 2](../chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md), le 20/12, **M51** de sa réponse à la sortie de la vague 2, le même jour, et **M52 à M54** du cadrage de la répartition du Donjon, le 21/12 ; M21 à M24 et les retouches de M5, M6, M8 et M10 viennent de ses deux relectures du même jour, qui ont aussi tranché quatre des questions ouvertes. Les choix de l'agent sont à part, au §4 (A1 à A13) ; le propriétaire a relu A1 à A12 et n'en a renversé qu'un (A5, devenu M21). Ce qui reste ouvert est au §6. Ce document n'est ni une spec ni un plan : il sera livré par vagues (§7), et chaque vague écrira son fichier de lot.
>
> **Il réunit quatre lignes de [`ROADMAP.md`](../ROADMAP.md)** : P-12 (les biomes), P-10 (la finale de séquence), P-11 (l'historique des runs, M24) et la partie « tiers par acte » du moteur de la difficulté de la vague 7 du bestiaire ([ADR-134](../../.obsidian_vault/_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-136](../../.obsidian_vault/_adr/ADR-136-la-difficulte-sans-budget.md)), que la difficulté par biome remplace. **Il remplace**, là où ils divergent, les §1 et §2 du [brainstorm du 27/07](27-07-2026_biomes_finale_sequence_historique_runs_Sonnet5.md), écrit pour un jeu à quatre ennemis et sans boss nommés ; son §3, l'historique des runs, sert de point de départ (A13).
>
> **Les lettres M** sont propres à ce cadrage (« monde ») ; elles ne renvoient à aucune autre série M.
>
> **Croise** : [Les boss](../../.obsidian_vault/_rules/02-5-2-les-boss.md) · [La difficulté](../../.obsidian_vault/_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) · [La génération de la carte](../../.obsidian_vault/_rules/02-1-generation-procedurale-de-carte.md) · [Le cadrage du bestiaire](21-11-2026_cadrage_bestiaire_P05_Fable5.md) · P-14, les variantes d'élite ([`ROADMAP.md`](../ROADMAP.md) §4)

---

## 1. Le but

**Donner une fin à une run, sans retirer le jeu sans fin.** Aujourd'hui, seule la mort termine une run. Le modèle est le téléporteur de *Risk of Rain 2* : au bout d'une boucle de cinq lieux, le joueur choisit d'entrer dans un portail vers le combat final, ou de continuer, plus loin et plus dur.

Pour y arriver, la run traverse des **biomes**, qui portent leurs ennemis, leurs boss et leur décor, et chaque acte reçoit un **niveau de difficulté**, donné par sa place dans la boucle. Ce niveau devient la nouvelle manière de régler la difficulté : il dit quels tiers d'ennemis on rencontre, et à quel point ils sont coriaces.

## 2. Ce que le code fait aujourd'hui

Mesures du 18/12/2026 sur `main` (`43eb62fb`).

| Constat | Où | Conséquence |
|:---|:---|:---|
| **Un acte ne finit jamais la run** : battre un nœud de boss génère la carte de l'acte suivant, toujours avec les mêmes boss | [`map_progression_manager.dart:54`](../../lib/game/controllers/run/map_progression_manager.dart#L54), `advanceToNextWorld` | Le portail, l'acte final et la victoire sont à créer de bout en bout |
| **Un seul lieu existe**, la forêt, et le code le suppose : le lieu courant est `locations.single` | [`location_data.dart:51`](../../lib/models/data/location_data.dart#L51) ; `currentLocationProvider` et `currentBossIdsProvider` dans [`game_data_service.dart:494`](../../lib/services/game_data_service.dart#L494) | Le lieu doit devenir une donnée de la run (l'acte en cours), et non du registre |
| Un lieu est un dossier, `assets/data/locations/<id>/`, qui ne contient que `combat.png` ; ses boss le désignent par `"boss": "<lieu>"`, et **un lieu sans boss fait échouer le chargement**. **Le chargeur refuse aussi** un second dossier de lieu (« un seul lieu est admis »), tout fichier qui n'est pas un PNG, et tout nom de fichier inconnu | [`_rules/02-5-2`](../../.obsidian_vault/_rules/02-5-2-les-boss.md) ; `LocationCatalog.fromAssetKeys` dans [`location_data.dart`](../../lib/models/data/location_data.dart) | Le dossier existe déjà, mais **son chargeur est à changer avant tout** : un second biome et le fichier de données d'A1 y sont aujourd'hui des fautes de chargement |
| **Aucun ennemi ordinaire ne déclare de lieu** : les 34 ennemis tirables (et la Couvée, qui n'entre qu'invoquée) sont communs à toute la run | `assets/data/enemies/*/enemy.json` | La répartition par biome est entièrement à faire |
| Les 34 par tier : **9 au tier 1** (hors Couvée), 7 au tier 2, 7 au tier 3, 6 au tier 4, 5 au tier 5 ; **3 boss**, tous de la forêt | idem | Le tier 1 est le plus fourni : c'est lui que la promotion (M15) garde en jeu le plus longtemps |
| **La force d'un ennemi vient de l'acte** : m(1) = 1, puis +0,2 par acte, la pente doublant aux actes **6, 11, 16, 21**. **C'est une seule liste**, `tiers.openingActs` (règle C1), qui pilote aussi l'ouverture des tiers 2 à 5, les crans **k** ajoutés aux familles d'effets « douces » (`openStepsAt`, lus dans `enemy_instance.dart`), et le contrôle de chargement qui refuse un ennemi d'un tier sans acte d'ouverture (`tierWeightFaults`) | `assets/data/encounters.json`, blocs `coefficient` et `tiers` ; [`_rules/02-6`](../../.obsidian_vault/_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §1 et §4 | **Une run qui s'arrêterait à l'acte 5 ne verrait que le tier 1**, et le tier 2 à l'élite. C'est ce que la difficulté par biome remplace. Retirer les tiers par acte retire l'entrée de ces trois usages : A7 dit ce qu'ils deviennent |
| L'élite voit ses tiers **trois actes en avance** (`nodeActOffsets.elite` = 3) ; son m est ×1,5 (PV et Armure), mais son ratio d'attaque est 0,8 (B226) : **ses coups ne font que ×1,2** d'un combat ordinaire | [`encounter_system.dart:150`](../../lib/game/systems/encounter_system.dart#L150) ; `nodeMultipliers`, `attackRatios` | L'avance de trois actes est remplacée par l'élite d'un tier au-dessus (M14) ; ses multiplicateurs restent (A8) |
| Le nombre d'ennemis par combat, les récompenses d'XP et d'or, et la force d'un boss (PV × m², coups × √m) **lisent aussi l'acte** | `encounters.json`, blocs `places`, `reward`, `boss` | L'acte reste une entrée de la difficulté (M12, M22) ; ce que ces trois-là liront désormais est ouvert (O4) |
| La carte d'un acte : 10 étages, un étage de repos avant le sommet, **trois nœuds de boss** au sommet, chacun avec sa récompense selon sa position | [`_rules/02-1`](../../.obsidian_vault/_rules/02-1-generation-procedurale-de-carte.md) | L'acte final n'a qu'un nœud au sommet (M6) |
| **Les décors de combat du cimetière et du donjon sont déjà validés** (24/11), sous `art_src/decors/`, mais pas encore dans `assets/` | `art_src/decors/graveyard/`, `art_src/decors/dungeon/` | Deux biomes sur quatre ont déjà leur décor ; aucun n'a de boss |
| Le journal de run (debug) a des cibles de difficulté **générales, et d'autres propres à un acte** | `tool/run_journal/difficulty_targets.json` | Les cibles propres à un acte seront à revoir quand la difficulté se lira par biome et par boucle |

## 3. Les décisions acquises

Toutes prises par le propriétaire le 18/12/2026, sauf M37 à M54, des 19, 20 et 21/12. **Une décision corrigée par une suivante est écrite sous sa forme en vigueur.**

### 3.1. La forme de la run

| N° | Décision |
|:---|:---|
| **M1** | **Une run est faite de boucles de cinq actes.** La première suit un ordre fixe, qui ne change jamais : acte 1 la **Forêt**, acte 2 le **Cimetière**, acte 3 le **Donjon**, acte 4 les **Enfers**, acte 5 les **Abysses**. |
| **M2** | **Un biome est un dossier**, avec ses ennemis, ses boss et son décor ; son niveau de difficulté lui vient de sa place dans la boucle (M10). Ajouter un biome revient à créer un dossier, comme pour un ennemi. |
| **M3** | **Après le boss de l'acte 5, le joueur a deux choix : continuer sa route, ou entrer dans le portail.** Le choix revient à la fin de chaque boucle, aux actes 10, 15, et ainsi de suite, jamais au milieu d'une boucle. Rien n'oblige à le prendre : continuer à l'infini reste possible. |
| **M4** | **À partir de l'acte 6, si le joueur continue, chaque acte tire son biome au hasard**, dans la limite de M21. Un biome pourra plus tard avoir des variantes ; le tirage se fait alors parmi tous les biomes et leurs variantes. |
| **M21** | **Un même biome ne revient jamais deux fois dans la même boucle**, et donc jamais deux actes de suite. Avec cinq biomes et cinq actes par boucle, **chaque boucle passe par les cinq biomes**, dans un ordre tiré au hasard à partir de la deuxième. Le passage d'une boucle à la suivante suit la même règle : le premier biome d'une boucle n'est jamais le dernier de la précédente. **Le niveau, lui, ne suit pas le biome mais la place** (M10) : il monte toujours au fil de la boucle, quel que soit l'ordre tiré. |
| **M5** | **Chaque biome a trois boss**, comme la Forêt ; le choix de trois boss au sommet de la carte reste la règle de tout acte ordinaire. **Chaque boss a son propre cadrage** (sprite, titre, mécaniques), comme ceux de la Forêt avant lui. |
| **M31** | **Le nom du lieu et son niveau ne s'affichent pas encore** : la question revient à la vague du Cimetière, sur maquette. **Répondue pour le nom : M45.** |
| **M45** | *Répond à M31.* **Le nom du lieu s'affiche dans le titre de la carte, et s'annonce en grand à l'ouverture de l'acte** (20/12) : « Le Cimetière — Acte 2 » à la place de « Carte du Monde - Acte 2 », puis une annonce d'environ trois secondes, une fois par acte, qui ne bloque rien. Vaut pour tous les biomes, sur la [maquette](../presentations/2026-12-20_nom_du_lieu/index.html). Le niveau de l'acte ne s'affiche toujours pas. Écartés : rien que le décor ; le titre seul. |

### 3.2. L'acte final et la fin de la run

| N° | Décision |
|:---|:---|
| **M6** | **Le portail mène à un acte final, dans un biome à part : le Vide.** C'est une carte complète de dix étages, qui suit les règles d'une carte ordinaire ; **son sommet ne porte qu'un seul nœud, le boss final.** (L'Astral reste une idée de biome caché, hors de ce programme, §5.) |
| **M7** | **Le boss final est toujours le même**, comme Mithrix dans *Risk of Rain 2*. Il devient plus fort à chaque boucle accomplie avant le portail. |
| **M8** | **Les dix étages du Vide sont peuplés de créatures du Vide**, qui n'existent nulle part ailleurs. **Il y en a cinq pour commencer, une par tier**, pour suivre le niveau du Vide d'une boucle à l'autre. |
| **M9** | **Battre le boss final termine la run sur l'écran des scores** : toutes les statistiques de la run, et un score. **Le nombre de boucles osées avant le portail entre dans le score** ; le reste du calcul se décidera en chemin (§6). **Perdre**, dans l'acte final comme ailleurs, arrête la run comme aujourd'hui, sans écran des scores. |
| **M23** | **Le boss final ne donne aucune récompense** : c'est la fin de la run. **L'avoir vaincu augmente le score**, et c'est tout. |
| **M24** | **L'historique des runs (P-11) entre dans ce programme** : finir une run et la mesurer par un score appellent à la garder. |

### 3.3. La difficulté portée par le biome

| N° | Décision |
|:---|:---|
| **M10** | **Chaque acte a un niveau de difficulté, donné par sa place dans la boucle, quel que soit le biome tiré** : place 1, niveau 1 ; places 2 et 3, niveau 2 ; places 4 et 5, niveau 3. **Chaque boucle accomplie ajoute un niveau à toutes les places** : la première place de la boucle 2 (acte 6) est de niveau 2, celle de la boucle 3 (acte 11) de niveau 3. Le niveau ne baisse donc jamais au fil d'une boucle : l'acte 6 ne s'ouvre pas au niveau 4 pour redescendre ensuite. En première boucle, l'ordre fixe (M1) met la Forêt au niveau 1, le Cimetière et le Donjon au niveau 2, les Enfers et les Abysses au niveau 3. **Le Vide est toujours le plus dur** : le niveau du dernier acte que le joueur a rencontré, **plus deux** (niveau 5 au sortir de la première boucle). |
| **M11** | **Le niveau tire les tiers.** Pour un acte de niveau *n* (M10), les chances de chaque tier se lisent dans une table, une ligne par boucle, relative à *n* : <br>• boucle 1 (actes 1 à 5) : tier *n − 1* à 75 %, tier *n* à 25 % ; <br>• boucle 2 (actes 6 à 10) : tier *n − 1* à 50 %, tier *n* à 35 %, tier *n + 1* à 15 % ; <br>• boucle 3 (actes 11 à 15) : tier *n − 1* à 40 %, tier *n* à 40 %, tier *n + 1* à 20 % ; <br>• et ainsi de suite (M27). <br>La part d'un tier inférieur au tier 1 revient au tier 1 : la Forêt de l'acte 1 tire 100 % de tier 1. **Les chances ne bougent pas à l'intérieur d'une boucle.** |
| **M12** | **Le niveau rend aussi les créatures plus coriaces**, et **l'acte compte aussi** : à niveau égal, l'acte 3 est un peu plus dur que l'acte 2. L'acte n'ajoute que de la force, jamais des chances de tier. Le ratio entre le niveau, le tier et l'acte est M22. |
| **M22** | **La force d'un ennemi, pour commencer : M = (niveau + tier + acte) / 3, arrondi à l'entier le plus proche**, qui multiplie ses statistiques de base. Les trois termes comptent autant ; on divise par trois parce qu'ils sont trois. À l'acte 1, dans la Forêt de niveau 1, un ennemi du tier 1 vaut (1 + 1 + 1) / 3 = **1** : ses statistiques de base, sans modificateur, comme aujourd'hui. Au niveau 3, tier 4, acte 7 : 14 / 3 = 4,67, arrondi à **5**. La formule se calibre ensuite au journal de run. **Amendée par M26 : M ne s'arrondit plus.** |
| **M13** | **Le système reste ouvert** : d'autres tiers, d'autres niveaux, d'autres lignes de boucle pourront s'ajouter, en donnée. |
| **M14** | **L'élite est toujours d'un tier au-dessus** de ce que le niveau de l'acte attend : elle tire sur la même table, décalée d'un tier vers le haut. Elle remplace l'avance de trois actes d'aujourd'hui. |
| **M26** | **M ne s'arrondit plus** (amende M22), **et la promotion a sa propre hausse** : chaque tier gravi multiplie les PV et l'Armure par 1,3, les coups par 1,45. Deux réglages en donnée, à calibrer. |
| **M27** | **Au-delà de la boucle 3, la dernière ligne de la table se répète** : 40 / 40 / 20. |
| **M28** | **L'élite de l'acte 1 est toujours de tier 2** : la part sous le tier 1 revient au tier 1, puis l'élite monte d'un tier. |
| **M29** | **Un boss a sa propre force, (niveau + acte) / 2, non arrondie** : PV et Armure à la puissance 1,5, coups à la racine. Le nombre d'ennemis par combat et la récompense continuent de lire l'acte seul. |
| **M30** | **Les cibles du journal de run restent rangées par acte, et seul l'acte 1 reste assoupli.** Le journal note aussi la boucle, la place, le niveau et le biome. |

**Ce que M22 donnait sur la première boucle, avec l'arrondi que M26 retire** (calcul de l'agent, pour lire la formule ; le tier est celui sous lequel l'ennemi est tiré, A7) :

| Acte | Biome (niveau de la place) | Tier tiré → M |
|:---:|:---|:---|
| 1 | Forêt (1) | tier 1 → **1** |
| 2 | Cimetière (2) | tiers 1 et 2 → **2** |
| 3 | Donjon (2) | tiers 1 et 2 → **2** |
| 4 | Enfers (3) | tiers 2 et 3 → **3** |
| 5 | Abysses (3) | tier 2 → **3** ; tier 3 → **4** |
| 6, par le portail | Vide (5) | tiers 4 et 5 → **5** ; tier 6 (un tier 5 promu, M17) → **6** |
| 6, si l'on continue | tout biome tiré (2) | tiers 1 et 2 → **3** ; tier 3 → **4** |

À surveiller aux tests : aujourd'hui m vaut 1,2 à l'acte 2 et 1,8 à l'acte 5, quand M y vaut 2, puis 3 ou 4 ; et le tier pèse deux fois, par ses statistiques de base, déjà plus hautes, et par son terme dans M. Le propriétaire tranchera aux tests, en regardant la formule avec ce que le héros gagne en face : ses récompenses, et ce que ses niveaux de statistiques lui apportent.

### 3.4. La promotion : aucun ennemi ne devient obsolète

| N° | Décision |
|:---|:---|
| **M15** | **Le plancher** est le tier le plus bas qu'un acte ordinaire puisse encore tirer : le niveau de la première place de la boucle, moins un. **Tout ennemi dont le tier naturel passe sous le plancher est promu au plancher** : il est tiré comme un ennemi de ce tier, et aussi fort que lui. En boucle 3 (première place au niveau 3, plancher au tier 2), le tier 1 devient tier 2 ; en boucle 4, les tiers 1 et 2 deviennent tier 3 ; et ainsi de suite. Les créatures d'un biome y restent donc : « les mêmes créatures, mais plus coriaces ». **Amendée par M25 : le plancher se lit à chaque acte, non à la première place de la boucle.** |
| **M16** | **Une promotion se fait soit par une hausse pure des statistiques, soit par un affixe accompagné d'une légère hausse des statistiques.** |
| **M17** | **Le haut de l'échelle se promeut de la même façon** : quand la table tire un tier qui n'existe pas (au-delà du tier 5), on prend un ennemi du tier le plus haut et on le promeut. |
| **M25** | **Le plancher se lit à chaque acte** (amende M15) : le tier le plus bas que *cet acte* tire en combat ordinaire, soit son niveau moins un, au moins 1. La première promotion se voit à l'acte 4. |
| **M32** | **L'élite garde le plancher de l'acte**, sans le monter d'un tier : elle ne tire pas de promu venu d'en bas. |
| **M33** | **La marque de tier d'un ennemi promu est celle du tier sous lequel il est tiré**, 5 au plus. |
| **M34** | **Quand le plancher dépasse l'échelle** (tier 6, dès l'acte 24), **M25 l'emporte sur M17** : toutes les créatures y sont promues et peuvent sortir. Les tiers encore au-dessus du plancher ne prennent que celles du tier le plus haut. |
| **M35** | **Un invoqué, un éclos ou un entrant porte sa marque de naissance, montée d'autant de tiers que son invocateur a gravis**, 5 au plus : il a reçu sa force. |

### 3.5. Les ennemis venus d'ailleurs

| N° | Décision |
|:---|:---|
| **M18** | **Une part des ennemis est tirée dans tous les biomes**, celui du lieu compris : 0 % en boucle 1, 10 % en boucle 2, puis 10 points de plus à chaque boucle. **À 100 %, tout le tirage se fait parmi tous les biomes** : le lieu ne décide plus que du décor et des boss. |
| **M19** | **Le tier est toujours tiré en premier** (M11, M14), puis la provenance (le biome ou tous les biomes), puis l'ennemi dans ce tier. Un ennemi venu d'ailleurs est donc toujours du tier attendu. **Quand le biome n'a aucun ennemi du tier tiré, on prend un ennemi de ce tier dans un autre biome** : aucun biome n'est tenu d'avoir un ennemi de chaque tier. **Les boss restent ceux du biome.** |
| **M36** | **Le repli de M19 vaut aussi quand les créatures de ce tier, dans le biome, sont trop grosses pour la place restante** : le tier tiré est toujours respecté. |

### 3.6. Le contenu

| N° | Décision |
|:---|:---|
| **M20** | **Les 34 ennemis existants se répartissent entre les cinq biomes**, et de nouveaux ennemis s'ajoutent là où un biome en manque. Chaque nouveau biome (Cimetière, Donjon, Enfers, Abysses) reçoit ses trois boss (M5) ; le Vide reçoit ses cinq créatures (M8) et le boss final. C'est le plus gros du chantier, et son chemin critique (§7). |
| **M37** | **Le Cimetière reçoit douze créatures existantes** (19/12). **Neuf n'appartiennent qu'à lui** : le Corbeau charognard (tier 1), le Squelette et le Zombie enragé (tier 2), la Squelette faucheuse et le Nécromancien novice (tier 3), le Chevalier spectral et le Docteur de la peste (tier 4), le Cavalier de la mort et la Liche mineure (tier 5). **Trois sont partagées avec la Forêt** (A10) : le Rat, le Voleur des cryptes et la Gargouille animée. La Forêt garde les 22 autres pour elle seule, soit 25 créatures en tout. Le sprite du Corbeau, sombre sur le décor de nuit, reste tel quel : il se juge en jeu. |
| **M38** | **Trois créatures nouvelles au Cimetière, toutes de tier 1** (19/12) : **la Main rampante**, un petit coup qui pose la Faiblesse ; **l'Âme errante**, un coup faible qui ignore l'Armure ; **le Crâne mordeur**, deux petites morsures par tour. Elles n'appartiennent qu'au Cimetière, et se jouent avec des effets qui existent déjà. |
| **M39** | **Tant que la Forêt remplace des biomes absents (A9), elle garde au moins trois créatures par tier** (19/12), partagées s'il le faut. La règle vaut pour les répartitions du Donjon et des Enfers ; elle tombe à la vague des Abysses, quand les cinq lieux existent. |
| **M40** | **Les trois boss du Cimetière** (19/12) : **le Fossoyeur**, qui enterre des cartes du héros, qu'un gros coup fait ressortir ; **le Sonneur de glas**, dont la cloche compte les cartes jouées et frappe au dernier coup ; **le Roi exhumé**, qui tombe en tas d'os à 0 PV et se relève si les os ne sont pas brisés à temps. **Leurs allures sont validées** sur les [esquisses](../presentations/2026-12-19_boss_cimetiere/index.html) dessinées par le code. Leurs règles, leurs phases et leurs valeurs : M41 à M44. |
| **M41** | *Complète M40.* **Le Fossoyeur enterre une carte marquée** (19/12) : au tour où il annonce la Pelletée, la marque tombe au hasard sur une carte de la main ; si le joueur ne la joue pas, elle part à la fosse. Écartées : la dernière carte jouée (le conseil de l'agent) ; une carte au hasard de la pioche. Le cycle, les cas limites et les valeurs sont la proposition de l'agent, acceptée (M44), sur la [maquette](../presentations/2026-12-19_fossoyeur_combat/index.html). |
| **M42** | *Complète M40.* **Le glas du Sonneur tombe aussitôt** (19/12) : au moment où le joueur joue la dernière carte du compte, en plein dans son tour, sur l'Armure qu'il a à cet instant. C'est le premier coup ennemi du jeu hors du tour ennemi. Écartés : à la fin du tour ; au tour suivant. Le cycle, les cas limites et les valeurs sont la proposition de l'agent, acceptée (M44), sur la [maquette](../presentations/2026-12-19_sonneur_combat/index.html). |
| **M43** | *Complète M40.* **Le Roi exhumé tombe en trois os** (20/12) : le crâne, l'épée et les côtes, chacun avec ses PV. Chaque os brisé lui manque s'il se relève ; les trois brisés à temps, le combat est gagné. Écartés : un seul tas ; un retour que rien n'empêche. Ce que coûte chaque os, le cycle, les cas limites et les valeurs sont la proposition de l'agent, acceptée (M44), sur la [maquette](../presentations/2026-12-19_roi_combat/index.html). |
| **M44** | *Complète M41 à M43.* **Les trois combats, tels que proposés par l'agent, sont acceptés** (20/12) : leur cycle, leurs cas limites et leurs valeurs de départ, écrits sur les pages du [Fossoyeur](../presentations/2026-12-19_fossoyeur_combat/index.html), du [Sonneur](../presentations/2026-12-19_sonneur_combat/index.html) et du [Roi](../presentations/2026-12-19_roi_combat/index.html). Ces valeurs sont calculées pour un héros moyen à l'acte 2, jamais jouées : le test du propriétaire peut les amender. À surveiller : un héros faible atteint rarement les 34 dégâts qui déterrent une carte et ne brise jamais les trois os à temps ; un deck de petites cartes souffre le plus du glas. |
| **M46** | *Précise M43 et M44.* **Le Roi reste en os pendant la fin du tour où il tombe, puis deux tours entiers** (20/12) : c'est ainsi que les chiffres de M44 ont été calculés, même si les étapes dessinées de la page montrent un tour de moins. Écarté : compter le tour de la chute, qui relèverait le Roi à chaque fois. |
| **M47** | **Les mots du passage sous 50 %** (20/12) : le Fossoyeur, « La terre pèse plus lourd ! » ; le Sonneur, « Le glas se presse ! ». |
| **M48** | *Complète M38.* **Les valeurs de départ des trois créatures**, à l'acte 1 (20/12) : la Main rampante, 24 PV, un coup de 3 et 1 de Faiblesse pour un tour, puis un coup de 4 ; l'Âme errante, 20 PV, un coup de 3 qui ignore l'Armure ; le Crâne mordeur, 20 PV, deux coups de 2. Écartées : une Faiblesse à chaque tour ; un coup perçant de 4. |
| **M49** | *Complète M41 à M44.* **Sept choix visibles des combats de boss** (20/12) : les noms sans article, « Fossoyeur », « Sonneur de glas », « Roi exhumé » (*Gravedigger*, *Knell Ringer*, *Exhumed King*) ; les cris des os, « Les côtes se brisent ! » et « L'épée se brise ! » ; l'annonce du Fossoyeur quand il n'enterrera rien, « La fosse est pleine : il ne fait que frapper » ou « Aucune carte marquée » ; s'il meurt et que le combat continue, la fosse se vide dans la défausse ; aucun os n'est visé d'office ; au troisième os brisé, le Roi est vaincu aussitôt, et les effets à la mort d'un ennemi partent une fois ; un glas absorbé par l'Armure déclenche *Ferveur*, au tour du joueur. |
| **M50** | *Complète M41 à M44 et M49.* **Les textes et les gestes des boss** (20/12), tels que le [fichier de lot de la vague 2](../chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md) les écrit (C41 à C47) et que la [maquette](../presentations/2026-12-20_gestes_des_boss/index.html) les montre : l'infobulle de « Déterrer » ; « Dont 7 par carte enterrée. » après le coup de pelle ; la fiche du Roi, avant sa chute et relevé ; celles de ses os ; les mots anglais des repères ; les gestes de la pelle, du glas et du Roi, la marque grise quand le Fossoyeur est gelé, et le son du coup ennemi pour le glas ; la récompense attend 1,2 s, pour que « Le Roi est vaincu » se lise. |
| **M51** | *Complète B276.* **Les dégâts du joueur passent avant tout autre** (20/12), la riposte comprise. En fin de tour, le Feu et le Poison posés sur les ennemis agissent avant la marque du Cavalier, qui frappe ensuite, toujours avant que les ennemis agissent : le dernier ennemi tué par eux, la marque ne frappe pas et le héros gagne. Une riposte n'inflige aucun dégât : elle n'est pas concernée. Renverse les choix A14 et A20 de la vague 9 du bestiaire. |
| **M52** | **Le Donjon reçoit dix créatures existantes** (21/12). **Quatre n'appartiennent qu'à lui** : le Kobold éclaireur (tier 1), le Chevalier déchu et l'Orc Furieux (tier 3), et le Chaman orc (tier 4), qui reste avec l'Orc qu'il soigne. **Six sont partagées** (A10) : avec la Forêt, le Gobelin (tier 1), le Golem d'argile (tier 2), le Bourreau et le Golem moine (tier 5) ; avec la Forêt et le Cimetière, le Voleur des cryptes (tier 2) et la Gargouille animée (tier 3). Ni le Rat ni le Rat alpha : le Rat vit déjà dans deux lieux, et le Rat alpha, trois places avec ses rats, ne sort jamais à l'acte 3, où un combat n'en a que deux. La Forêt garde 21 créatures, 7, 5, 3, 3 et 3 du tier 1 au tier 5 (M39). Écarté : le Gobelin au Donjon seul, qui laissait à la Forêt de l'acte 1 l'Araignée, le Rat et quatre Slimes. Trois sprites sombres sur ce décor, le Voleur, le Chevalier déchu et la Gargouille, se lisent et se jugent en jeu. Les tirages et les écrans sont sur la [page de la répartition](../presentations/2026-12-21_donjon_repartition/index.html). |
| **M53** | **Quatre créatures nouvelles au Donjon** (21/12), qui n'appartiennent qu'à lui et se jouent avec des effets qui existent déjà : **le Coffre mimique** (tier 1), qui prend son élan puis mord ; **le Forçat** (tier 1), qui frappe de sa chaîne et gagne de la Puissance un tour sur deux ; **l'Arbalétrier** (tier 2), qui pose une marque sur le héros puis tire ; **le Geôlier** (tier 4), qui invoque des Forçats. Les trois premières avancent au début de la run l'élan, la Puissance et la marque, réservés jusque-là aux tiers 3 à 5. Leurs valeurs, leurs intentions et leurs textes se fixent au fichier de lot de la vague 3, comme M48 pour le Cimetière. Écartés : la Moisissure des caves (une riposte de Poison) et la Chauve-souris, qui recoupaient des créatures existantes ; au tier 4, le Chevalier spectral ou le Docteur de la peste, partagés avec le Cimetière. |
| **M54** | **Le Donjon a au moins deux créatures à chaque tier**, partagées comprises (21/12) : 4, 3, 3, 2 et 2 du tier 1 au tier 5. C'est ce qui fait entrer le Geôlier (M53), le Chaman orc étant seul au tier 4. Le Cimetière la tient déjà (5, 3, 3, 2 et 2). |

## 4. Les choix de l'agent, à relire

Pris pour que le cadrage tienne. Le propriétaire a relu A1 à A12 le 18/12 et a remplacé l'ancien A5 par sa décision M21 ; A5, A7, A9 et A11 ont été réécrits ce jour-là pour suivre ses réponses, et A13 est né de M24. Chacun peut encore être renversé sans toucher aux décisions M.

| | Choix | Pourquoi |
|:---:|:---|:---|
| **A1** | **Le biome est le dossier `assets/data/locations/<id>/` d'aujourd'hui**, enrichi d'un fichier de données (ses noms bilingues), plutôt qu'un nouveau dossier `biomes/`. Un ennemi déclare ses biomes dans son `enemy.json`. | Le lieu existe déjà, avec son décor et ses boss ; deux mots pour la même chose seraient une source d'erreur. M2 dit « un dossier », pas lequel |
| **A2** | **L'ordre de la première boucle, les niveaux des places (M10), la table des tiers par boucle (M11), le décalage de l'élite (M14), la part tirée partout (M18) et la formule de force (M22, ses poids et son diviseur) vivent dans `encounters.json`**, chacun en un bloc. | C'est déjà là que vit toute la difficulté, et le propriétaire la calibre au journal sans toucher au code (B215) |
| **A3** | **La promotion commence par la hausse pure des statistiques**, pour tous les ennemis. Les affixes de M16 se branchent ensuite, avec P-14 : un ennemi pourra alors déclarer ses affixes de promotion en donnée. | Les affixes demandent un système de déclencheurs côté ennemi (P-14) : le mettre dans ce programme le doublerait |
| **A4** | **Le niveau et la boucle se calculent depuis l'acte**, sans nouveau compteur sauvegardé, sauf le biome de l'acte en cours, qui se garde avec la carte, comme le nom des boss. | La boucle vaut ⌈acte / 5⌉ ; le biome tiré au hasard, lui, doit survivre à une reprise de partie. *Précisé le 18/12 (K1 du lot de la vague 1) : l'ordre entier de la boucle se garde aussi* |
| **A5** | **Pour M21, les variantes d'un biome comptent comme ce biome** : deux variantes de la Forêt ne se suivent pas, et ne se partagent pas une boucle. | Une variante change le décor ou le détail, pas le lieu ; sans cette règle, les variantes rouvriraient les répétitions que M21 interdit |
| **A6** | **L'acte final compte comme un acte** pour la force des ennemis : pris à la fin de l'acte 5, il est l'acte 6, et donc de la boucle 2 pour la table des tiers (M11). | Confirmé dans le principe le 18/12 ; écrit ici parce que sa conséquence est chiffrée (M22 : l'acte est l'un de ses trois termes) |
| **A7** | **M (M22) prend la place de m partout où m se lit aujourd'hui** pour un ennemi ordinaire ou d'élite (PV, Armure, coups au travers des ratios d'attaque). **Le tier de M est celui sous lequel l'ennemi est tiré** : une élite (M14) et un ennemi promu (M15, M17) entrent dans M avec leur tier relevé, et c'est par là qu'ils deviennent plus coriaces (un promu y ajoute la hausse de M26). Les trois termes ont chacun un poids en donnée, et le diviseur aussi : 1, 1, 1 et 3 pour commencer. **k** (les crans des familles « douces ») continue de se lire depuis l'acte, sa liste d'actes gardant son nom de crans. Le contrôle de chargement d'un tier sans acte d'ouverture devient « les tiers se suivent sans trou, chacun avec un ennemi d'une place » *(K4 du lot de la vague 1, qui précise aussi k : K2, K3)*. | Les tiers n'ont aujourd'hui aucune force propre : M leur en donne une, ce qui suffit à la promotion par les statistiques (A3). Des poids en donnée laissent le journal recalibrer la formule sans toucher au code (M13). Les boss : M29 |
| **A8** | **L'élite garde ses multiplicateurs** (m ×1,5, attaque ×0,8, le champion ×1,5) en plus de son tier décalé (M14). | M14 remplace l'avance de trois actes, rien d'autre. Ces valeurs sont en donnée et se recalibrent au journal si l'élite devient trop dure |
| **A9** | **Tant qu'un des cinq biomes n'existe pas, la Forêt tient sa place** ; le niveau, lui, reste celui de la place (M10) : en première boucle, l'acte 2 est une Forêt de niveau 2, l'acte 4 une Forêt de niveau 3. Les boucles suivantes tirent leur ordre parmi les cinq biomes (M21), et la place d'un biome absent se joue de même en Forêt. L'ordre fixe de M1 entre donc dès la première vague, chaque place nommant son biome et son niveau ; chaque vague de biome ne fait que remplir sa place. Dans la première vague, **les 34 ennemis appartiennent tous à la Forêt**, seul biome ; chaque vague de biome reprend les siens (O7). | Sinon la première vague ne tirerait que du tier 1 aux actes 1 à 5, un recul sur aujourd'hui ; et M21 serait impossible à tenir tant que la Forêt est seule |
| **A10** | **Un ennemi peut appartenir à plusieurs biomes** : son `enemy.json` en donne la liste. | Un Squelette va aussi bien au Cimetière qu'au Donjon ; une liste ne coûte rien de plus qu'une valeur unique. Dans le tirage « tous les biomes », il compte une fois (K5 du lot de la vague 1). La répartition elle-même reste à faire, biome par biome (O7) |
| **A11** | **Dans le Vide, aucun ennemi ne vient d'ailleurs** : ni la part tirée partout (M18), ni le repli d'un autre biome (M19). **Le Vide a son propre plancher**, le tier le plus bas qu'il tire : ses créatures d'un tier inférieur y sont promues (M15). Au-delà du tier 5, sa créature du tier 5 est promue (M17). | Le Vide est au moins de niveau 5 : il ne tire jamais sous le tier 4. Sans ce plancher, ses créatures des tiers 1 à 3 (M8) ne paraîtraient jamais ; avec lui, les cinq se rencontrent, et le tier le plus bas en a quatre au choix |
| **A12** | **« Le dernier acte rencontré » (M10) est l'acte 5 de la boucle qui s'achève**, puisque le portail ne s'ouvre qu'en fin de boucle (M3) : le Vide vaut le niveau de la place 5, plus deux. Après la boucle 1, niveau 5 ; après la boucle 2, niveau 6 ; et ainsi de suite. | Le niveau du Vide ne dépend pas du hasard des tirages : la place 5 est toujours la plus haute de sa boucle (M10) |
| **A13** | **L'historique (M24) part du §3 du [brainstorm du 27/07](27-07-2026_biomes_finale_sequence_historique_runs_Sonnet5.md)** : toute run terminée s'archive, victoire comme défaite, la défaite sans score (M9) ; l'archive est rangée à part de la sauvegarde de la run en cours, qui s'efface à la fin d'une run ; un écran la consulte depuis l'accueil, dans le style de l'interface d'aujourd'hui. Ses champs suivent ceux de l'écran des scores (O2), plus le héros, le biome et l'acte où la run s'est arrêtée. | Le 27/07 avait déjà décidé l'archive complète et sa réserve de stockage ; garder les défaites donne au joueur la trace de toutes ses runs, pas seulement des rares victoires |

## 5. Hors de ce programme

- **L'Astral** : une idée gardée, celle d'un biome caché, ou que le joueur atteindrait d'une certaine manière. Rien n'en est décidé.
- **Le tutoriel** : il se joue en forêt, et ce programme l'ignore.
- **La méta-progression (P-13).**
- **Les affixes riches de P-14** (Ardent, Foudroyant, Glacial, Vampirique, Parfait) : la promotion s'y branchera (A3), mais ils restent un chantier à part.
- **Les refontes de l'interface** (accueil, carte en livre, I1 à I15) : le portail, l'écran des scores et celui de l'historique s'écrivent dans le style de l'interface d'aujourd'hui ; la refonte les reprendra.
- **La compatibilité des sauvegardes** : une partie d'avant ce programme peut être perdue, comme le veut la règle d'avant la `1.0.0`.

**Ce qui ferait échouer ce programme, même s'il marche techniquement** :
- un joueur obligé de finir sa run au portail, ou au contraire jamais tenté d'y entrer ;
- une run qui s'arrête à l'acte 5 sans avoir montré une vraie montée, de la Forêt aux Abysses ;
- des créatures du tier 1 qui disparaissent du jeu passé une boucle (c'est ce que M15 empêche) ;
- une difficulté qui lit le héros : depuis la vague 7, un combat ne lit ni la puissance, ni le niveau, ni le deck du héros, et ce programme garde cette règle.

## 6. Ce qui reste ouvert

| | Question | Quand |
|:---:|:---|:---|
| **O2** | La formule du score, au-delà des boucles osées et du boss final vaincu (M23), et la liste des statistiques de l'écran des scores, que reprend l'historique (A13) | Sur maquette, à la vague de la finale |
| **O3** | Comment le portail et le choix « continuer » apparaissent sur la carte, après le boss de l'acte 5 | Sur maquette, à la vague de la finale |
| **O4** | La force du boss final, qui se renforce à chaque boucle (M7). *Le reste est tranché : M29* | Au fichier de lot de la vague de la finale |
| **O7** | La répartition des 34 ennemis entre les biomes (M20), et les créatures nouvelles de chaque biome | Un biome à la fois, avant sa vague. **Le Cimetière est tranché** (M37, M38), **le Donjon aussi** (M52 à M54) ; la Forêt suit M39. Restent les Enfers et les Abysses |

**Tranchées le 18/12** : O1 (le Vide, M6), O5 (aucune récompense, M23), O6 (trois boss par biome, M5), O9 (le tutoriel hors programme, §5) ; O8 (les cibles du journal, M30) ; et en partie O4 (la formule, M22, et les boss ordinaires, M29) et O7 (les cinq créatures du Vide, M8).

## 7. La livraison

**Un programme par vagues, comme le bestiaire** : une vague, une version, et son fichier de lot (méthode allégée, [README du bestiaire](../chantiers/chantier_bestiaire/README.md) §6). **Une vague de biome ne s'ouvre qu'avec tout son art** (le décor, les sprites de ses ennemis nouveaux et de ses boss), comme une vague du bestiaire ne s'ouvrait qu'avec ses sprites, **et avec le cadrage de ses trois boss** (M5). L'art et ces cadrages sont donc le chemin critique : leur production doit précéder la vague de loin.

**Ordre proposé**, à fixer dans le README du chantier quand il s'ouvrira :

1. **Le moteur**, sur la seule Forêt : le chargeur des lieux ouvert à plusieurs biomes et à leurs données, le biome comme donnée de la run, l'ordre fixe de la première boucle avec la Forêt à chaque place (A9) et le tirage sans répétition ensuite (M21), la table des tiers par boucle, la part tirée partout, l'élite d'un tier au-dessus, la promotion, et la formule de force M22 à la place de m (A7). Il remplace les tiers par acte de la vague 7. Aucun art.
2. **Le Cimetière**, puis 3. **le Donjon** : leurs décors existent déjà ; il leur faut leurs boss et leurs créatures. Chacun prend sa place dans la boucle.
4. **Les Enfers**, puis 5. **les Abysses** : décor, créatures et boss à produire.
6. **La finale** : le portail, le Vide et ses cinq créatures, le boss final, l'écran des scores.
7. **L'historique des runs** (M24, A13) : l'archive, et son écran depuis l'accueil. Il vient après la finale, parce qu'il garde l'écran des scores ; s'il reste petit, il peut se fondre dans la vague de la finale.

La finale vient après les biomes parce que la boucle qu'elle conclut n'est complète qu'avec ses cinq biomes. Si le propriétaire veut une fin plus tôt, elle peut passer avant les Enfers et les Abysses : la Forêt tient leurs places (A9) tant qu'ils n'existent pas.
