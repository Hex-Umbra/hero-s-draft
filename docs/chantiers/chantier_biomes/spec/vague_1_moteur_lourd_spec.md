# Vague 1 — `0.7.1` — le moteur des biomes : fichier de lot

> Fichier de lot de la [fiche de la vague 1](../vague_1_moteur.md) ([README](../README.md) §6). **Poids : lourd — S2, S4, S5, S6, S7.** Écrit le 18/12/2026 sur `feat/v0.7.1-moteur-des-biomes` (`8e2f89f6`). Décisions acquises : M1 à M36 et A1 à A13 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Les questions, en images : [`2026-12-18_vague_1_questions_lot/index.html`](../../../presentations/2026-12-18_vague_1_questions_lot/index.html).
>
> **Deux parties.** Partie 1 : le biome, donnée de la run. Partie 2 : la difficulté par niveau. Les décisions des deux sont ici ; les tâches, celles de la partie 1 seulement (§5).
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change aucun chiffre*. À graine égale, une rencontre sort identique à celle de `0.7.0` ; toute la bascule de la difficulté est dans la partie 2.

---

## 1. L'intention

La même forêt, mais une run qui monte autrement : les ennemis du tier 2 arrivent dès l'acte 2, ceux du tier 3 dès l'acte 4, l'élite est toujours d'un tier au-dessus. Passé l'acte 5, une boucle plus dure commence, où les créatures du début reviennent, plus coriaces. Sous le capot, chaque acte a son biome, gardé avec la run ; la Forêt tient la place des quatre autres. Aucun art.

## 2. Les décisions

### 2.1. Les questions au propriétaire, et ses réponses

**Répondu le 18/12 : toutes les recommandations, K1 à K5 compris.** L'option marquée **(retenue)** est la règle ; chaque réponse est une décision du cadrage, citée au titre. La vérification en a fait naître trois autres, répondues le même jour : M34 (L18), M35 (L23), M36 (L19). Les chiffres sortent de [`valeurs_vague_1.py`](../../../presentations/2026-12-18_vague_1_questions_lot/valeurs_vague_1.py), ou d'un script jetable posé sur ses fonctions ; « PV / coup » est une moyenne par ennemi.

#### Q1 (D, amende M15) → **M25** — Le plancher de la promotion

M15 fixe le plancher sur la première place de la boucle, mais la table monte à chaque place : dès l'acte 4, le tier 1 disparaît de quatre actes sur cinq.

| Créatures possibles en combat, sur 34 | acte 4 | 9 | 11 | 14 | 19 |
|:---|---:|---:|---:|---:|---:|
| (a) par boucle, comme M15 l'écrit | 14 | 18 | 29 | 11 | 5 |
| **(b) par acte (retenue)** | 23 | 34 | 29 | 34 | 34 |
| (c) par acte, à partir de la boucle 2 | 14 | 34 | 29 | 34 | 34 |

- **(b) (retenue)** : le plancher est le tier le plus bas que cet acte tire en combat, niveau − 1, au moins 1. Tout ennemi d'un tier inférieur y est promu. La première promotion se voit à l'acte 4.
- **Ce que (b) ne règle pas** : 34 créatures *possibles*, mais aux actes 14 et 15, puis à tout acte dès le 17, **60 % des tirages demandent un tier que seules les cinq créatures du tier 5 tiennent** (M17).

#### Q2 (D, amende M22) → **M26** — L'arrondi, et la force d'un promu

Arrondi, M efface la promotion (à l'acte 11, le tier 1 vaut 5 avant comme après) et **l'acte 3 n'est pas plus dur que l'acte 2** (tier 1 : 1,67 → 2 et 2,00 → 2), contre M12.

- **(a)** Garder l'arrondi.
- **(b)** Ne plus arrondir M : les PV et les coups s'arrondissent déjà, une fois, à la fin. Un tier gravi ne vaut alors que 13 % de force à l'acte 4, 6 % à l'acte 10, 3 % à l'acte 20.
- **(c) (retenue)** : ne plus arrondir M, **et donner à la promotion sa propre hausse** : par tier gravi, PV et Armure × 1,3, coups × 1,45, deux réglages en donnée. L'écart mesuré entre deux tiers, du tier 1 au tier 5, est de × 1,32 et × 1,48. Conforme à M16 et à A3 ; **amende aussi A7**, qui faisait passer la promotion par le seul terme de tier.

| PV / coup | acte 2 | 4 | 5 | 10 | 16 | 20 | 21 | 25 |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.7.0` | 29 / 4 | 38 / 6 | 43 / 6 | 89 / 20 | 327 / 71 | 631 / 132 | 866 / 187 | 1 644 / 361 |
| Le cadrage tel quel | 47 / 9 | 82 / 22 | 92 / 24 | 298 / 63 | 378 / 80 | 763 / 180 | 581 / 133 | 936 / 221 |
| **(b) de Q1 et (c)** | 41 / 8 | 95 / 20 | 106 / 23 | 286 / 63 | 406 / 88 | 937 / 256 | 695 / 171 | 1 485 / 452 |

- **La fin de run** : elle tombait à 0,57 fois les PV d'aujourd'hui à l'acte 25. Avec (c), elle reste à 0,90 fois les PV et 1,25 fois les coups ; seul le début de la boucle 5 reste un peu plus doux (acte 21 : 0,80 et 0,92).
- **Le début durcit beaucoup, quelle que soit l'option** : avec (c), à l'acte 4, PV × 2,5 et **coups × 3,6**. C'est le point à jouer en premier.
- **Une bosse au premier cran** : le tier 1 a déjà autant de PV que le tier 2. Promu au tier 2, il a en moyenne 31 PV de base contre 23 pour un natif, et frappe moins (5 contre 7). Dès le tier 3, promu et natif se valent **en moyenne** ; le Gobelin, le plus solide du tier 1, dépasse ses voisins (acte 12, promu au tier 3 : 450 PV, contre 317 à l'Orc).

#### Q3 (P) → **M27** — Les lignes de la table au-delà de la boucle 3

M11 dit « et ainsi de suite ».

- **(a) (retenue)** : la dernière ligne se répète, 40 / 40 / 20 ; le niveau monte déjà d'un cran par boucle. Une ligne s'ajoute en donnée.

#### Q4 (P) → **M28** — L'élite de l'acte 1

Elle est seule, et champion ; chaque carte en impose une, à l'étage du milieu.

| | Tiers tirés | Le champion : PV / coup |
|:---|:---|:---|
| **(a) (retenue)** : la part sous le tier 1 revient au tier 1, *puis* tout monte d'un tier | 100 % tier 2 | 54 à 90 / 12 à 29 (le Golem d'argile) ; en moyenne 68 / 17 |
| **(b)** tout monte d'un tier, *puis* le repli | 75 % tier 1, 25 % tier 2 | trois fois sur quatre, celui d'aujourd'hui : 27 à 94 / 4 à 9 ; en moyenne 54 / 6 |

M14 dit « **toujours** d'un tier au-dessus » : **(b) l'amende, et serait une décision D.** À savoir : le Mage a 60 PV, soit trois coups du Golem. Dès l'acte 2, les deux ordres donnent la même chose.

#### Q5 (P, O4) → **M29** — La force des boss

Un boss n'a pas de tier. S'il garde sa courbe d'aujourd'hui (PV × m², coups × √m), les autres ennemis doublent et pas lui : **aux actes 4 et 5, il a moins de PV que le champion d'élite qui le précède**, et ses coups décrochent.

| PV | acte 1 | 4 | 5 | 10 | 15 | 25 |
|:---|---:|---:|---:|---:|---:|---:|
| Champion d'élite moyen, neuf | 69 | 337 | 370 | 932 | 1 763 | 4 587 |
| (a) Boss, la courbe de m gardée | 110 | 282 | 356 | 1 588 | 6 692 | 111 236 |
| **(b) Boss, M de boss^1,5 (retenue)** | 110 | 720 | 880 | 2 037 | 3 479 | 7 040 |
| (c) Boss, M de boss² | 110 | 1 348 | 1 760 | 5 390 | 11 000 | 28 160 |

- **(b) (retenue)** : un M à lui, sans terme de tier, **(niveau + acte) / 2**, non arrondi ; PV et Armure à la puissance 1,5, coups à la puissance 0,5 (inchangée). À l'acte 1, rien ne change. Ses PV valent 2,35 fois ceux du champion en moyenne sur les actes 1 à 15, de 1,6 à 3,2 selon la place.
- **Ses coups** : le plus gros coup des trois boss (écrits 24, 26 et 28) vaut 45 à 52 à l'acte 4 avec (b), contre 30 à 35 avec (a) ; le champion moyen frappe à 55. À l'acte 10, 63 à 74 contre 169 : le décrochage est atténué, pas réglé. Un exposant en donnée le corrigera si le jeu le demande.
- **Le nombre d'ennemis et la récompense continuent de lire l'acte**, sans changement (même recommandation). Le boss final est à la vague 6.

#### Q6 (P, O8) → **M30** — Les cibles du journal de run

- **(a) (retenue)** : le mécanisme par acte reste ; **l'assouplissement de l'acte 2 disparaît**, parce que cet acte devient nettement plus dur (coups × 1,9), et celui de l'acte 1 reste. Le journal enregistre boucle, place, niveau et biome, pour que le calibrage tranche ensuite sur des runs.

#### Q7 (P) → **M31** — Le joueur lit-il le nom du lieu, ou son niveau, dès cette vague ?

**Non (retenue)** : un seul lieu existe, le même nom s'afficherait à chaque acte. La question revient à la vague 2, sur maquette.

#### Q8 (D, née en écrivant ; l'option (b) amende M15) → **M32** — Le plancher de l'élite

M15 le définit sur « un acte **ordinaire** ». L'élite tire un tier plus haut : elle ne rencontre donc jamais un promu venu d'en bas, et **aux actes 14 et 15, puis à tout acte dès le 17, une élite n'a que cinq créatures possibles**, celles du tier 5.

| Créatures possibles à l'élite, sur 34 | acte 1 | 4 | 6 | 9 | 14 | 16 | 19 |
|:---|---:|---:|---:|---:|---:|---:|---:|
| **(a) le plancher de l'acte (retenue)** | 7 | 13 | 20 | 11 | 5 | 11 | 5 |
| (b) le plancher monte d'un tier avec l'élite | 16 | 29 | 29 | 34 | 34 | 34 | 34 |

- **(a) (retenue)** : la lettre de M15. L'élite garde son sens dans les deux premières boucles : y voir les créatures du rang suivant. Le manque n'apparaît qu'après l'acte 13.

#### Q9 (P, née en écrivant) → **M33** — La marque de tier d'un ennemi promu

Sa marque, au-dessus de sa tête, lit aujourd'hui le tier de son fichier (`state_sync_system.dart:274-275`). Il n'en existe que cinq.

- **(a) (retenue)** : la marque du tier **sous lequel il est tiré**, plafonnée à la plus haute, 5. M15 le veut « aussi fort » que ceux de ce tier : la marque l'annonce.

### 2.2. Confirmés par le propriétaire le 18/12

Des choix qui précisent ou étendent un choix A sans le renverser, ou qui se voient à peine.

| # | Le choix | Ce qu'il précise |
|:---:|:---|:---|
| K1 | **L'ordre entier d'une boucle est tiré à son début**, et gardé dans la run et la sauvegarde avec le biome de l'acte en cours | A4 ne gardait que le biome de l'acte ; M21 a besoin de l'ordre |
| K2 | **k** garde ses crans (6, 11, 16, 21), lus **à l'acte même**, élite comprise. **Perdre l'avance de trois actes ne change rien** : l'élite tire désormais des tiers trop hauts pour k, qui y vaut 0 avec ou sans avance. Les effets « doux » (Gel, Foudre, Puissance, durée des affaiblissements) ne grandissent donc plus à l'élite | A7 |
| K3 | **Un promu lit k sur son tier naturel** : un ennemi du tier 1 gagne + 1 en boucle 2, + 2 en boucle 3, comme aujourd'hui en combat. Lu sur le tier tiré, k ne vaudrait plus 1 qu'à la première place de chaque boucle | A7, muet là-dessus |
| K4 | Le contrôle « un tier sans ligne dans la table » devient : **les tiers se suivent sans trou depuis le tier 1, et chacun a au moins un ennemi dont l'empreinte tient en une place** | A7. La table est relative au niveau : aucun tier ne peut y manquer de ligne, le contrôle écrit ne refuserait jamais rien |
| K5 | Un ennemi de deux biomes compte **une fois** dans le tirage « tous les biomes » | A10, M18 |

### 2.3. Partie 1 — le biome, donnée de la run

T : tranchée par les huit filtres (orchestration §5).

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| L1 | Le fichier d'un lieu | T | `assets/data/locations/<id>/location.json` : `name_fr` et `name_en` obligatoires, non vides ; `id` admis s'il est identique au dossier ; toute autre clé refusée. Lu par une `EntitySource`, comme les autres entités : l'injection de l'id et ses refus y sont déjà (`game_data_loader.dart:233`). `sync_assets.dart` n'a rien à changer : le dossier est déclaré entier (`pubspec.yaml:97`) | 1 (A1), 5 |
| L2 | Ce que le chargeur refuse encore | T | Aucun lieu ; un fichier autre que `location.json` et les PNG connus ; un lieu sans `combat.png`, sans `location.json`, ou **sans boss** (`game_data_service.dart:299-301`, gardée) ; un id hors `snake_case`. Tombe : « un seul lieu est admis » (`location_data.dart:67-69`) | 1 (A1, M5) |
| L3 | Les identifiants | T | `forest`, `graveyard`, `dungeon`, `hell`, `abyss`. `void` est réservé à la vague 6 : il n'est écrit dans aucune donnée avant elle | 5 |
| L4 | L'ordre, et le biome absent | T | Un bloc `loop` dans `encounters.json` : `order`, les cinq ids ; `pending`, ceux dont le biome n'est pas fait ; `standIn`, le remplaçant (`forest`). **Fautes de chargement** : un id de l'ordre sans dossier et hors de `pending` ; un id de `pending` qui a un dossier (chaque vague de biome l'en retire) ou hors de l'ordre ; un dossier que l'ordre ne nomme pas (il ne se jouerait jamais ; la vague 6 déclarera le Vide à part) ; un doublon ; un remplaçant sans dossier | 1 (A2, A9), 4 |
| L5 | Ce que la run garde | T | Deux champs de `RunState`, écrits et relus avec la sauvegarde : l'ordre de la boucle en cours, et **le biome de l'acte**, tel que l'ordre le nomme, absent compris (`graveyard`). Le remplacement se fait à la lecture. La boucle et la place se calculent depuis l'acte (A4), la longueur de la boucle étant celle de `order` | 1 (A4, K1) |
| L6 | Le tirage d'une boucle | T | Boucle 1 : l'ordre écrit. Les suivantes : à l'ouverture de leur première place, une permutation des cinq ids, équiprobable parmi celles dont le premier n'est pas le dernier de la boucle d'avant. La source de hasard est un paramètre | 1 (M1, M4, M21) |
| L7 | **Une seule source** | T | **Une fonction de résolution**, un id de biome → le lieu joué, seul endroit du remplacement. `LocationCatalog.current` (`location_data.dart:51`) et `GameDataRegistry.currentBossIds` (`game_data_registry.dart:98`) disparaissent : le registre ne sait plus ce qu'est « le lieu courant ». Les deux providers dérivent du biome de la run et quittent `game_data_service.dart` pour la couche des contrôleurs | 1 (A4), 5 |
| L8 | Les boss de la carte qui s'ouvre | T | `startNewRun` et `advanceToNextWorld` fixent **d'abord** le biome de l'acte qu'ils ouvrent, puis demandent **ses** boss au registre, sans passer par les providers : ceux-ci décrivent encore l'acte quitté (`map_progression_manager.dart:57-60`) et dépendraient de la run qui les lit. Biome, ordre, acte et carte s'écrivent en une fois | 1 (M5), 5 |
| L9 | Un biome nul ou inconnu | T | Une `RunState` faite à la main, un id sorti de l'ordre : le lieu est le remplaçant. Sans registre chargé, sans lieu, **ou sans `encounterRules`** (nullable, `game_data_registry.dart:48`) : ni ordre ni biome, sans lever ; les écrans gardent leur fond d'origine, et la carte n'a pas de boss | 1 (B76), 8 |
| L10 | Les biomes d'un ennemi | T | `locations` dans `enemy.json`, une liste non vide d'ids distincts — le mot du code, celui que `boss` désigne déjà. Refusée sur un boss et sur un `summonedOnly` (`enemy_data.dart:288-308`). **Son absence sur un ennemi ordinaire, un id sans dossier ou un biome de `pending` sont des fautes du registre**, à côté de `bossLocationFaults`, et non d'`EnemyData.fromJson` : des dizaines de fixtures lisent un ennemi sans registre. Un biome pas encore fait n'est pas admis : rien ne le jouerait | 1 (A1, A10), 5 |
| L11 | Les 34 ennemis | T | Chacun écrit `["forest"]`. La Couvée et les trois boss n'écrivent rien. **En partie 1, le tirage ne lit pas cette liste** : elle se charge et se contrôle, la partie 2 la branche | 1 (A9), 7 |
| L12 | Le préchargement | T | **Le risque de la fiche n'existe pas** : `HerosDraftGame` naît à chaque combat (`game_screen.dart:311`, ouvert par `map_screen.dart:462`), avec son propre cache, et `onLoad` attend le décor du lieu qu'on lui donne (`heros_draft_game.dart:780-784`). `imagesToPreload` cesse donc de citer le lieu (`game_data_registry.dart:121`) ; `LocationAssets.images`, sans lecteur, disparaît | 5, 8 |
| L13 | Le menu de debug | T | Onglet Run : « Acte suivant » et « Acte (sans regenerer la carte) » restent ; le second ne touche pas au biome, qui est celui de la carte. S'ajoutent **« Aller à l'acte »**, qui régénère la carte (une boucle neuve tire son ordre), et **le choix du biome**, parmi les cinq ids : il échange sa place avec celui de l'acte, pour que la boucle reste une permutation, et régénère la carte. Une ligne dit boucle, place, biome et lieu joué. « Aller à l'acte » clôt l'acte au journal de run comme `advanceToNextWorld` (`map_progression_manager.dart:55`) ; l'échange porte sur **la place de l'acte courant** ; vers une autre boucle, « le dernier de la boucle d'avant » est celui de l'ordre gardé | 7, 8 |
| L14 | Les vieilles sauvegardes | T | Rien n'est fait pour elles, aucun test n'en parle | 1 (cadrage §5) |

### 2.4. Partie 2 — la difficulté par niveau

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| L15 | Les blocs d'`encounters.json` | T | Un par réglage (A2) : les niveaux des places et la montée par boucle ; la table des tiers, une ligne par boucle, en décalages relatifs au niveau ; le décalage de l'élite ; la part tirée partout, par boucle ; la force (trois poids, un diviseur) ; la promotion (deux facteurs) ; la force du boss (ses poids, son diviseur, ses deux exposants) ; les crans de k et leur pas. Partent : `coefficient` et `tiers`. **Refus** : autant de niveaux que de places dans l'ordre, des niveaux qui ne baissent pas, des parts positives de somme 1, une part tirée partout de 0 à 1 | 1 (A2, M13) |
| L16 | Le niveau | P | 1, 2, 2, 3, 3 selon la place, + 1 par boucle accomplie | M10 |
| L17 | Le tier d'un ennemi | P | Le tier **voulu** se tire dans la ligne de la boucle ; la part sous le tier 1 revient au tier 1, puis l'élite monte d'un tier (Q4). Au-delà de la dernière ligne, elle se répète (Q3) | M11, M14 |
| L18 | Qui répond à un tier voulu | P | **Le tier effectif d'un ennemi = le plus grand de son tier naturel et du plancher de l'acte** (Q1, Q8). Répondent ceux dont le tier effectif est le tier voulu. **Un ennemi sous le plancher n'est jamais promu au-dessus du plancher** ; si personne ne répond, parce que le tier voulu dépasse l'échelle, répondent ceux du tier naturel le plus haut du jeu, promus jusqu'à lui (M17). **Plancher au-dessus de 5** (6 à l'acte 24, pour la première fois) : les 34 y sont promus et répondent au tier du plancher ; les tiers au-dessus ne prennent que les cinq du tier 5 | M25, M17, M34 |
| L19 | L'ordre du tirage, et une place trop petite | T | Par place, **M19 à la lettre** : le tier voulu, puis la provenance (le biome ou tous), puis l'ennemi, uniforme. L'empreinte filtre les candidats, comme aujourd'hui (`encounter_system.dart:293-297`). Aucun candidat du tier **dans le biome**, ou aucun qui tienne (M36) : les autres biomes, même tier. Aucun **nulle part** qui tienne : ce tier sort du tirage et les autres se partagent sa part, la règle d'aujourd'hui (`:341-343`). **Ce dernier cas n'arrive pas avec la donnée livrée** : K4 exige une créature d'une place par tier, et les empreintes livrées sont entières. Une créature d'une demi-place, que le chargeur admet, le rouvrirait : la vague qui en livre une le reprendra | 1 (M19), 4 |
| L20 | « Tous les biomes » | P | Ceux de l'ordre qui existent, celui du lieu compris ; 0 % en boucle 1, puis 10 points par boucle, 100 % au plus. Le Vide en est exclu par construction (A11) | M18 |
| L21 | La force d'un ennemi | P | M = (niveau + tier voulu + acte) / 3, **non arrondi** (Q2), à la place de m. Élite × 1,5, son ratio d'attaque 0,8 et champion × 1,5 inchangés (A8). **Elle dépend du tier : deux ennemis d'un même combat n'ont plus le même M** | M22, A7 |
| L22 | La hausse de la promotion | P | Facteur ^ (tier voulu − tier naturel), sur les PV et la famille `hp` d'un côté, la frappe et la famille `attack` de l'autre — les deux coefficients d'`EnemyInstance` (`enemy_instance.dart:100-129`), les familles `_byFamily` comprises (`:250-253`). **La vue d'escorte d'un champion** refait ce calcul à part (`champion_reveal.dart:212-223`) et prend la hausse aussi : un champion promu existe dès l'acte 9 (M17). Poison et Feu, amortis, suivent √M sans la hausse ; les doux suivent k (K3) | Q2, M16, A3 |
| L23 | Invoqués, entrants de phase, éclos | T | La force de leur invocateur, hausse comprise : le facteur se transmet partout où `coefficient` se transmet, **et avec lui les tiers gravis : leur marque est leur tier naturel, monté d'autant, 5 au plus (M35)** (`combat_controller.dart:98-106`, `:257-268`, `:435-445`) | 1 (B175, B307) |
| L24 | L'ennemi du debug, le Gobelin du tutoriel | T | Seuls à un nœud : M de l'acte, au tier effectif de L18. Le Gobelin à l'acte 1 vaut 1 et sort identique ; le tutoriel n'en lit d'ailleurs que l'XP (`tutorial_fixtures.dart:64`) | 1 (C17) |
| L25 | Le boss | P | Son M et sa courbe (Q5) ; k à l'acte même, ses petits à sa force | O4, B307 |
| L26 | La récompense | T | Sa table et ses nœuds ne bougent pas. Le partage reste au prorata du coefficient, champion compris, **sans la hausse de la promotion** : la somme du nœud ne change pas | 1 (Q5), 8 |
| L27 | Le journal de run | P | Le format change **une seule fois**, en partie 2. `encounter` porte biome, lieu joué, boucle, place et niveau, à la place du « m de l'acte » qui n'existe plus ; chaque ennemi, son tier naturel et le tier sous lequel il est tiré. `analyse_journal.py` lit l'ancien format et le neuf, **reconnu par sa clé `loop`** : il reconnaît aujourd'hui le format récent à la présence de `m` (`:185`), et lirait le neuf comme l'ancien. Les cibles : Q6 | O8 |

## 3. Ce qui ne doit pas changer

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| **Un combat ne lit jamais le héros** (cadrage §5) | Aucun test. `EncounterSystem.compose` ne reçoit ni héros ni deck (`encounter_system.dart:255-264`) : la revue de la partie 2 vérifie que sa signature n'y gagne rien de la run que l'acte et le biome |
| Le nombre de places lit l'acte seul | `test/encounter_system_test.dart` : `:283`, `:314` ; `encounter_rules_data_test.dart:104` |
| La récompense du nœud, et son partage | `test/encounter_system_test.dart` : `:514`, `:576` ; `encounter_rules_data_test.dart:84` ; `reward_controller_test.dart:247` |
| L'Autel d'échange, tous les cinq actes | `relic_exchange_test.dart:24` |
| Le Puits d'échange, tous les trois actes | `map_content_placer_test.dart:8`, `:24` |
| La courbe d'XP | `xp_curve_data_test.dart:32` ; `reward_controller_test.dart:274` |
| La boutique, dont les raretés lisent l'acte (`shop_controller.dart:75-122`) | `shop_controller_test.dart`, ses cas à l'acte 3 (dès `:320`) |
| Le butin, dont les raretés de relique lisent l'acte (`reward_controller.dart:138-146`) | Aucun test ne garde la règle (`reward_controller_test.dart:378` n'exige qu'une variété) ; le code n'est pas touché |
| Un boss de son lieu par nœud, seul, sa récompense entière | `boss_map_test.dart` : `:56`, `:241`, `:255` ; `boss_reserve_test.dart` : `:97`, `:117` |
| Ni boss ni invoqué au tirage | `boss_reserve_test.dart` : `:61`, `:67` |
| Le plateau, la réserve, l'empreinte, le champion au milieu | `test/encounter_system_test.dart` : `:1209`, `:1232`, `:1269`, `:686` |
| Un invoqué prend la force de son invocateur, un petit celle de son boss | `test/encounter_system_test.dart:664` ; `boss_curve_test.dart:236` |
| La carte : dix étages, repos avant le sommet, quotas | `map_generator_test.dart` : `:6`, `:18`, `:133`, `:156` |
| La sauvegarde, la carte et ses boss compris | `save_service_test.dart:81` ; `boss_map_test.dart:151` |
| La vue d'escorte d'un champion : ses valeurs à la force d'une escorte | `champion_reveal_test.dart` |
| Le Gobelin du tutoriel | `test/tutorial/tutorial_fixtures_test.dart:55` ; `test/encounter_system_test.dart:642` |

**Les tests réécrits, leur règle gardée quand elle tient. En partie 1** : dans `location_catalog_test.dart`, `:50` et `:112` (deux lieux refusés, la règle qui tombe), `:32`, `:43`, `:98`, `:103` et `:126` (`current` et `images` disparaissent), et la fixture des autres, qui gagne `location.json` ; `game_data_registry_preload_test.dart:189` (le décor sort de la liste) ; `boss_map_test.dart:230` et `:234` (`currentBossIds`), et sa fixture, qui gagne des règles et un ordre pour que `:241` et `:255` tiennent ; `real_bundle_load_test.dart:25` (un fichier de plus). **En partie 2**, ceux qui décrivent m et les tiers par acte : `test/encounter_system_test.dart`, les groupes de `:243` et `:336`, et, pour leurs seules valeurs de m ou de tier par acte, `:479`, `:576`, `:664`, `:828`, `:972`, `:958`, `:997`, `:1034`, `:1090`, `:1120` ; `boss_reserve_test.dart:109` ; `boss_curve_test.dart`, `:174`, `:236` ; `enemy_boss_data_test.dart:268` ; `champion_reveal_test.dart`, `:141`, `:256` ; `reward_controller_test.dart:198` ; `encounter_rules_data_test.dart`, `:46`, `:65`, `:73`, `:122`, `:366` ; `real_bundle_load_test.dart:220`. Un chiffre livré ne s'y réaffirme pas (bestiaire §6.5, règle 2).

## 4. Les risques

1. **Deux lieux pour un même acte** (la tâche à risque de la partie 1) : des boss tirés dans le biome qu'on quitte, un décor de l'autre, une reprise qui retire un ordre neuf. Invisible en jeu : il n'y a que la Forêt. → **Tâche 4**, revue, sur un monde fabriqué.
2. **La bascule du tirage et de la force** (la tâche à risque de la partie 2) : un lecteur oublié de l'ancien m, ou un facteur de promotion que l'invoqué perd. → une tâche revue de la partie 2, et le banc.
3. **Trois règles que personne ne peut voir** (M18, M19, M21) : fausses, elles ne paraîtraient qu'à la vague 2. → **Tâche 4** pour M21 ; la partie 2 pour M18 et M19.
4. **Un dossier ou un id mal écrit, joué en Forêt sans bruit** (A9). → **Tâche 2** : ses refus sont la seule défense.
5. **Un acte 4 injouable** : coups × 3,6, deux ennemis d'un coup. Aucun test ne le dit. → §5 bis, point 8, puis les tests manuels ; le propriétaire calibre en donnée.

## 5. Les tâches — partie 1

Chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert ; jamais `dart format`. **Les tests d'abord, sur des fixtures** : un petit monde de trois lieux pour un ordre de cinq ids, deux en attente. Aucun test d'écran, aucun chiffre livré affirmé. **🔒 marque un test qui garde une décision du propriétaire : personne ne le réécrit sans le dire** (P1). Revue propre : **tâche 4**. « Vérification » : ces fichiers d'abord, puis la suite entière.

### Tâche 1 — Le catalogue des lieux et leurs données

- **Fichiers** : `location_data.dart`, `game_data_service.dart`, `assets/data/locations/forest/location.json`, et `_idOf` d'`entity_id_convention_test.dart`, qui lit l'id dans le dossier pour `class.json` et `enemy.json` seulement.
- **Comportement** : L1, L2. Le catalogue admet plusieurs lieux, réunit les images du manifeste et les noms du fichier, et nomme chaque faute par son chemin. Le jeu ne livre que la Forêt (« Forêt », *Forest*). `current` reste jusqu'à la tâche 4.
- **Tests** : deux lieux se chargent ; sans `location.json`, sans un des deux noms, avec une clé inconnue, avec un `id` contraire au dossier, avec un autre fichier non PNG : refusé, le chemin nommé ; 🔒 un lieu sans boss reste refusé, parmi plusieurs (M5).
- **Vérification** : `location_catalog_test`, `enemy_boss_data_test`, `entity_id_convention_test`, `real_bundle_load_test`, `tier_marks_test`.

### Tâche 2 — La boucle en donnée

- **Fichiers** : `assets/data/encounters.json` et `encounter_rules_data.dart`, **ensemble** (une clé inconnue y est refusée) ; `game_data_service.dart` pour les fautes croisées ; une règle neuve sous `lib/game/systems/` : boucle et place d'un acte, tirage d'un ordre, résolution d'un biome.
- **Comportement** : L3, L4, L6, la résolution de L7, L9. Des règles pures, sans provider ni hasard caché.
- **Tests** : 🔒 la première boucle livrée suit l'ordre de M1 ; 🔒 sur des milliers de tirages, une boucle passe une fois par chacun des biomes, et son premier n'est jamais le dernier de la précédente (M21) ; tous les ordres permis sortent ; l'ordre tiré garde les absents ; 🔒 un absent se joue au remplaçant, un présent à son lieu (A9) ; la boucle et la place aux bords (actes 1, 5, 6, 10, 11) ; chaque faute de L4, l'id nommé.
- **Vérification** : `encounter_rules_data_test`, le test de la règle, `real_bundle_load_test`.

### Tâche 3 — Les biomes d'un ennemi

- **Fichiers** : `enemy_data.dart`, `game_data_service.dart`, `lib/services/content_editor/entity_descriptor.dart`, les 34 `enemy.json` des ennemis ordinaires.
- **Comportement** : L10, L11. Le champ survit aux copies d'un ennemi (`withTraits`, `withSummon`, `withEntrants`). Aucun autre champ d'un `enemy.json` ne change. L'éditeur de contenu garde la clé à l'enregistrement, et **son gabarit d'ennemi porte `["forest"]`** : sans elle, un ennemi créé ferait échouer le chargement suivant. Pas par `requiredKeys`, que les boss partagent.
- **Tests** : une liste vide, un doublon, autre chose qu'une liste, une liste sur un boss ou sur un invoqué seulement : refusés, l'ennemi nommé ; au registre, une liste absente, un lieu sans dossier, un biome en attente ; un ennemi de deux biomes se lit ; chaque ennemi tirable livré a un biome ; l'ennemi né du gabarit de l'éditeur passe le contrôle du registre.
- **Vérification** : `enemy_boss_data_test`, `real_bundle_load_test`, `referential_integrity_test`, `test/unit/content_editor`.

### Tâche 4 — Le biome dans la run (à risque, revue)

- **Fichiers** : `run_controller.dart`, `run/map_progression_manager.dart`, `game_data_registry.dart`, `location_data.dart`, les deux providers déplacés, `game_screen.dart`, `location_backdrop.dart`, `debug_run_tab.dart` (leurs lectures seulement).
- **Comportement** : L5, L7, L8, L9, L12. Les lecteurs du lieu passent tous par la résolution : les boss de la carte, le boss de secours à l'entrée du combat (`game_screen.dart:307`), le décor du combat (`:319`), celui des autres écrans (`location_backdrop.dart:25`), les boutons de boss du debug (`debug_run_tab.dart:23`).
- **Avant le code, la table des cas**, une ligne chacun : run neuve ; acte 2 ; acte 5 → 6 ; 10 → 11 ; un biome absent ; un biome présent ; reprise au milieu d'une boucle, puis acte suivant ; reprise à l'acte 5, puis 6 ; registre sans lieu ; registre sans règles.
- **Tests**, sur le monde fabriqué : 🔒 à chaque acte de la boucle 1, la carte porte les boss du lieu de sa place, ou ceux du remplaçant (M1, A9) — jamais ceux de l'acte quitté ; l'acte 6 ouvre une boucle neuve, l'acte 7 garde son ordre ; l'ordre et le biome font l'aller-retour de la sauvegarde, et **l'acte suivant d'une run reprise est celui qu'elle aurait eu** ; le provider du lieu suit la run quand l'acte change et quand une partie se charge ; sans registre, ni lieu ni boss.
- **Vérification** : `boss_map_test`, `save_service_test`, `game_data_registry_preload_test`, `debug_actions_test`, `shop_controller_test`.

### Tâche 5 — Le menu de debug

- **Fichiers** : `debug_actions.dart`, `debug_run_tab.dart`.
- **Comportement** : L13. Les deux actions neuves suivent la garde des autres (`debug_actions.dart:45`) et le chemin du jeu pour la carte : aucune génération à part.
- **Tests** : « Aller à l'acte » pose l'acte, la boucle et le biome de sa place, et vide la position ; choisir un biome garde une permutation et change les boss de la carte ; hors d'une run debug, rien n'est écrit.
- **Vérification** : `debug_actions_test`.

### Tâche 6 — Le banc de comparaison, partie 1 (P11)

- **Fichiers** : aucun dans le dépôt. Le banc vit dans le scratchpad ; `0.7.0` y est extraite par `git archive v0.7.0`.
- **Comportement** : le même banc sur les deux versions, mêmes graines, 2 000 rencontres par acte (1 à 25) et par type de nœud, boss compris. Il compare, ennemi par ennemi et dans l'ordre : id, PV, Puissance, m, k, champion, XP, or, et le nombre de places. **Zéro écart attendu.** Les cartes ne s'y comparent pas, leur hasard n'ayant pas de graine (`map_generator_service.dart:9`) : leurs tests les gardent.
- **Vérification** : le total des rencontres comparées et des écarts, rendu à l'orchestrateur ; `git status --short` sans trace du banc ; `dart run tool/sync_assets.dart --check` à 0.

**Fin de la partie 1** : le jeu se joue comme en `0.7.0`. Puis s'écrivent les tâches de la partie 2, celles-ci se condensant (P5).

### 5 bis. Ce que couvriront les tâches de la partie 2, dans l'ordre

1. **Les règles en donnée** : les blocs de L15 et leurs refus, à côté des anciens, sans lecteur.
2. **Le tirage** (L16 à L20) : tier, plancher, provenance, repli, sur le petit monde fabriqué ; 🔒 M11, M14, M15, M17, M18, M19 ; le contrôle K4.
3. **La force** (à risque, revue ; L21 à L26, K2, K3) : M, la hausse, les invoqués, le boss, et `champion_reveal.dart` ; tout ennemi bascule d'un coup. Un test : la vue d'escorte d'un champion promu vaut l'escorte du même tier tiré.
4. **Le retrait** : `coefficient`, `tiers`, le décalage d'actes de l'élite, les tests qui les décrivaient et le filet de bascule.
5. **La marque du tier** d'un promu (Q9) et de ses invoqués (M35).
6. **Le journal de run** (L27, Q6) : le format et les lecteurs du « m de l'acte » (`encounter_record.dart:86`, `:109` ; `run_journal_controller.dart:669` ; `combat_debug_logger.dart:44`, `:56` ; `debug_journal_tab.dart:229`), `analyse_journal.py` et ses tests, les cibles, son README.
7. **Le banc, partie 2** (P11) : sur des milliers de combats par acte, la part de chaque tier voulu et la force de chaque ennemi face à un calcul écrit à part, en Python, depuis les formules ; places et récompenses identiques à `0.7.0`.
8. **Le jeu lancé** : actes 1, 2, 4, 6 et 11, combat, élite et boss, une reprise ; les constats pour le cahier des tests manuels.

## 6. Les options écartées

- **L1** : des noms sans fichier, dans les ARB : le contenu du jeu se traduit dans sa donnée (`CLAUDE.md`).
- **L4** : remplacer en silence tout id sans dossier : une faute de frappe se jouerait en Forêt. Déduire les absents des dossiers : même défaut.
- **K1** : tirer un biome à la fois, avec la mémoire de ceux déjà vus : le même état à garder, et un tirage de plus à chaque acte.
- **L5** : ne garder que l'ordre, et lire le biome par l'acte : le menu de debug change l'acte sans la carte, dont les boss ne suivraient plus. Garder le lieu déjà remplacé : M21 perdrait le dernier biome de la boucle.
- **L8** : lire les boss par le provider après avoir écrit l'acte : deux écritures, et un instant où la carte et le lieu se contredisent.
- **L10** : `biomes`, un second mot pour la même chose (A1) ; un ennemi sans biome tirable partout : un oubli passerait inaperçu.
- **K3** : lire k sur le tier tiré : un promu aurait des doses plus faibles qu'aujourd'hui.
- **K4** : garder le contrôle tel qu'A7 l'écrit : il ne refuserait jamais rien.
- **L19** : refaire le tirage du tier quand aucune créature ne tient : la loi des tiers changerait avec les places restantes.
- **L26** : partager aussi au prorata de la hausse : deux coefficients à tenir, pour une somme identique.
- **L27** : le biome au journal dès la partie 1 : deux formats neufs pour une version.
